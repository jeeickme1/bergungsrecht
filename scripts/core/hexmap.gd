class_name HexMap
extends RefCounted
## Hexkarte wie eine Brettspielkarte (15 × 17 Felder, Hexe mit flacher Oberseite).
## Koordinaten: Vector2i(spalte, zeile), ungerade Spalten sind um ein halbes Feld nach unten versetzt.
## Richtungen (Ausrichtung): 0 = Nord, 1 = Nordost, 2 = Südost, 3 = Süd, 4 = Südwest, 5 = Nordwest.
## Reine Regeln, keine UI.

## Seit 2.5.0: Gebäude (betretbar, stürzen zu Geröll ein) und Geröll
enum T { CLEAR, LIGHT_WOODS, HEAVY_WOODS, WATER, BUILDING, RUBBLE }

const T_NAMES := ["Offen", "Lichter Wald", "Dichter Wald", "Wasser", "Gebäude", "Geröll"]
const DIR_NAMES := ["Nord", "Nordost", "Südost", "Süd", "Südwest", "Nordwest"]
const DIR_SHORT := ["N", "NO", "SO", "S", "SW", "NW"]
## Axiale Nachbarrichtungen (q, r) für flache Hexe
const AX_DIRS := [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0)]

## Trefferseite eines Angriffs (Brettspiel, Angriffsrichtung)
enum Side { FRONT, LEFT, RIGHT, REAR }
const SIDE_NAMES := ["vorn", "links", "rechts", "hinten"]

var width := 15
var height := 17
var terrain: PackedInt32Array
var level: PackedInt32Array
## Seit 2.3.0: Wassertiefe je Feld (1–3). Gilt nur für Wasserfelder; 0 heißt dort Tiefe 1.
## level ist bei Wasser die Oberfläche, der Grund liegt so viele Stufen tiefer.
var depth: PackedInt32Array
## Seit 2.5.0: Gebäude je Feld. bclass 1–4 (leicht, mittel, schwer, gehärtet), bheight Stufen über dem Boden,
## cf die aktuelle Baufestigkeit (Total Warfare: Construction Factor). Einheiten stehen immer im Erdgeschoss.
var bclass: PackedInt32Array
var bheight: PackedInt32Array
var cf: PackedInt32Array
## Seit 3.9.0: Feuer und Rauch (nach Tactical Operations, vereinfacht). fire = Runden, die ein Feld noch brennt
## (Gebäude brennen, bis sie einstürzen: FIRE_BUILDING), smoke = Rauchstärke 0–2 (1 licht, 2 dicht),
## wind = Richtung, in die der Wind weht (0–5 wie DIR_NAMES)
var fire: PackedInt32Array
var smoke: PackedInt32Array
var wind := 0
const FIRE_BUILDING := 99


func _init(w := 15, h := 17) -> void:
	width = w
	height = h
	terrain = PackedInt32Array()
	terrain.resize(w * h)
	level = PackedInt32Array()
	level.resize(w * h)
	depth = PackedInt32Array()
	depth.resize(w * h)
	bclass = PackedInt32Array()
	bclass.resize(w * h)
	bheight = PackedInt32Array()
	bheight.resize(w * h)
	cf = PackedInt32Array()
	cf.resize(w * h)
	fire = PackedInt32Array()
	fire.resize(w * h)
	smoke = PackedInt32Array()
	smoke.resize(w * h)


# --- Grundlagen -------------------------------------------------------------

func in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < width and p.y < height


func idx(p: Vector2i) -> int:
	return p.y * width + p.x


func t_at(p: Vector2i) -> int:
	return terrain[idx(p)]


func lvl(p: Vector2i) -> int:
	return level[idx(p)]


## Wassertiefe (0 = kein Wasser)
func depth_at(p: Vector2i) -> int:
	if not in_bounds(p) or terrain[idx(p)] != T.WATER:
		return 0
	return maxi(1, depth[idx(p)])


func is_building(p: Vector2i) -> bool:
	return in_bounds(p) and terrain[idx(p)] == T.BUILDING


## Höhe der Oberkante: Boden plus Gebäudehöhe (für Sichtlinie und Deckung)
func top_at(p: Vector2i) -> int:
	return lvl(p) + (bheight[idx(p)] if is_building(p) else 0)


## Seit 3.4.0: eingestürzte Gebäude in diesem Gefecht (Bonusziel „Gebäude schonen“)
var collapsed := 0


## Gebäude anlegen (Klasse 1–4, Höhe in Stufen)
func set_building(p: Vector2i, klass: int, h: int) -> void:
	var i := idx(p)
	terrain[i] = T.BUILDING
	bclass[i] = klass
	bheight[i] = h
	cf[i] = Defs.BUILDING_CF[klass]
	depth[i] = 0


## Schaden am Gebäude. true = eingestürzt (das Feld ist danach Geröll).
func damage_building(p: Vector2i, n: int) -> bool:
	if not is_building(p) or n <= 0:
		return false
	var i := idx(p)
	cf[i] = maxi(0, cf[i] - n)
	if cf[i] > 0:
		return false
	terrain[i] = T.RUBBLE
	bheight[i] = 0
	if fire.size() > i:
		fire[i] = 0
	collapsed += 1
	return true


static func to_axial(p: Vector2i) -> Vector2i:
	return Vector2i(p.x, p.y - (p.x - (p.x & 1)) / 2)


static func from_axial(a: Vector2i) -> Vector2i:
	return Vector2i(a.x, a.y + (a.x - (a.x & 1)) / 2)


static func neighbor(p: Vector2i, dir: int) -> Vector2i:
	return from_axial(to_axial(p) + AX_DIRS[posmod(dir, 6)])


static func distance(a: Vector2i, b: Vector2i) -> int:
	var d := to_axial(a) - to_axial(b)
	return (absi(d.x) + absi(d.y) + absi(d.x + d.y)) / 2


## Mittelpunkt in Hex-Einheiten (Radius 1). Für Winkel und Darstellung.
static func center(p: Vector2i) -> Vector2:
	return Vector2(1.5 * p.x, sqrt(3.0) * (p.y + 0.5 * (p.x & 1)))


## Winkel von a nach b in Grad, 0 = Nord, im Uhrzeigersinn.
static func bearing(a: Vector2i, b: Vector2i) -> float:
	var v := center(b) - center(a)
	return fposmod(rad_to_deg(atan2(v.x, -v.y)), 360.0)


## Richtung (0..5), die am ehesten von a nach b zeigt.
static func dir_towards(a: Vector2i, b: Vector2i) -> int:
	return posmod(int(round(bearing(a, b) / 60.0)), 6)


# --- Feuerbögen und Trefferseite --------------------------------------------

## Winkel des Ziels relativ zur Ausrichtung des Schützen (0 = genau voraus).
static func rel_angle(from: Vector2i, facing: int, to: Vector2i) -> float:
	return fposmod(bearing(from, to) - facing * 60.0, 360.0)


## Feuerbogen einer Waffe: "front" (Torso/Kopf), "left"/"right" (Arme), "rear" (Heck).
static func in_arc(from: Vector2i, facing: int, to: Vector2i, arc: String) -> bool:
	if from == to:
		return true
	var fa := rel_angle(from, facing, to)
	match arc:
		"front": return fa >= 299.9 or fa <= 60.1
		"left": return fa >= 239.9 or fa <= 60.1
		"right": return fa >= 299.9 or fa <= 120.1
		"rear": return fa > 120.1 and fa < 239.9
		"lside": return fa >= 239.9 and fa <= 300.1
		"rside": return fa >= 59.9 and fa <= 120.1
		"turret": return true
	return false


## Von welcher Seite trifft ein Angriff aus attacker_pos das Ziel (Grundausrichtung des Ziels)?
static func attack_side(target_pos: Vector2i, target_facing: int, attacker_pos: Vector2i) -> int:
	if target_pos == attacker_pos:
		return Side.FRONT
	# Grenzlinien bei 150° und 210° gehören unabhängig von Rundungsfehlern zur Seite.
	var fa := snappedf(rel_angle(target_pos, target_facing, attacker_pos), 0.001)
	if fa > 90.0 and fa <= 150.0:
		return Side.RIGHT
	if fa > 150.0 and fa < 210.0:
		return Side.REAR
	if fa >= 210.0 and fa < 270.0:
		return Side.LEFT
	return Side.FRONT


# --- Sichtlinie ---------------------------------------------------------------

## Felder auf der Linie von a nach b (ohne a und b).
func line_between(a: Vector2i, b: Vector2i) -> Array:
	var n := distance(a, b)
	var out: Array = []
	if n <= 1:
		return out
	var ca := _cube(a)
	var cb := _cube(b)
	for i in range(1, n):
		var t := float(i) / n
		var c := ca.lerp(cb, t) + Vector3(1e-6, 2e-6, -3e-6)
		out.append(from_axial(_cube_round(c)))
	return out


static func _cube(p: Vector2i) -> Vector3:
	var a := to_axial(p)
	return Vector3(a.x, a.y, -a.x - a.y)


static func _cube_round(c: Vector3) -> Vector2i:
	var rx := roundf(c.x)
	var ry := roundf(c.y)
	var rz := roundf(c.z)
	var dx := absf(rx - c.x)
	var dy := absf(ry - c.y)
	var dz := absf(rz - c.z)
	if dx > dy and dx > dz:
		rx = -ry - rz
	elif dy > dz:
		ry = -rx - rz
	return Vector2i(int(rx), int(ry))


## Sichtlinie von Schütze (Feld a) auf Ziel (Feld b).
## Rückgabe: {blocked, reason, woods (Waldpunkte), mod (W20-Zuschlag aus Wald und Deckung), partial, parts: [[Text, Zuschlag]]}
## Mechs sind 2 Stufen hoch (Feldhöhe + 1). Ein Feld dazwischen blockiert, wenn es höher ist als
## beide Mechs. Wald dazwischen: licht 1 Punkt, dicht 2 Punkte, ab 3 Punkten blockiert; jeder Punkt
## kostet Defs.WOODS_MOD auf dem W20. Stehen die Mechs auf
## unterschiedlichen Stufen, zählt Wald nur in den Feldern direkt neben Schütze oder Ziel
## (Miniatures Rules: „within 2 inches of the attacker and defender“).
## Gelände direkt neben Schütze oder Ziel verdeckt, wenn es bis zu deren Sichthöhe reicht (Total Warfare, in beide Richtungen).
## Teildeckung: das letzte Feld vor dem Ziel liegt eine Stufe höher als das Ziel, der Schütze steht nicht höher, oder Ziel im Wasser.
## ha/hb: Höhe der Einheit über dem Boden für die Sicht (Mech 1 = zwei Stufen hoch, Fahrzeug 0 = eine Stufe).
func line_of_sight(a: Vector2i, b: Vector2i, ha := 1, hb := 1) -> Dictionary:
	var res := {"blocked": false, "reason": "", "woods": 0, "mod": 0, "partial": false, "parts": []}
	var la := lvl(a)
	var lb := lvl(b)
	var top := maxi(la + ha, lb + hb)
	var line := line_between(a, b)
	var woods := 0
	var smoke_n := 0
	# Seit 3.0.0: Ein VTOL (Sichthöhe 3) fliegt über dem Wald; Wald dazwischen zählt dann nicht
	var air := ha >= 3 or hb >= 3
	for i in line.size():
		var h: Vector2i = line[i]
		if not in_bounds(h):
			continue
		var hl := top_at(h)
		if hl > top:
			res["blocked"] = true
			res["reason"] = ("Gebäude (Höhe %d) verdeckt die Sicht" if is_building(h) else "Hügel (Stufe %d) verdeckt die Sicht") % hl
			return res
		# Total Warfare: Gelände direkt neben einer Einheit, das bis zu ihrer Sichthöhe reicht, verdeckt.
		# Das gilt in beide Richtungen: wer nicht gesehen wird, sieht auch nicht.
		if i == 0 and hl > la + ha:
			res["blocked"] = true
			res["reason"] = "Geländekante direkt vor dem Schützen verdeckt die Sicht"
			return res
		if i == line.size() - 1 and hl > lb + hb:
			res["blocked"] = true
			res["reason"] = "Ziel hinter der Geländekante verdeckt"
			return res
		# Seit 3.9.0: Rauch dazwischen zählt wie Wald (auch über dem Wald, Rauch steigt)
		smoke_n += smoke_at(h)
		var t := t_at(h)
		if t != T.LIGHT_WOODS and t != T.HEAVY_WOODS:
			continue
		if air:
			continue
		if la != lb and i != 0 and i != line.size() - 1:
			continue
		# Wald (2 Stufen hoch) muss bis über den Fuß des tieferen Mechs reichen
		if hl + 2 > mini(la, lb):
			woods += 1 if t == T.LIGHT_WOODS else 2
	var smoke_b := smoke_at(b)
	if woods + smoke_n >= 3:
		res["blocked"] = true
		res["reason"] = "zu viel Wald dazwischen" if smoke_n == 0 else ("zu viel Rauch dazwischen" if woods == 0 else "Wald und Rauch verdecken die Sicht")
		return res
	if woods > 0:
		res["parts"].append(["Wald dazwischen", woods * Defs.WOODS_MOD])
	if smoke_n > 0:
		res["parts"].append(["Rauch dazwischen", smoke_n * Defs.WOODS_MOD])
		woods += smoke_n
	if smoke_b > 0:
		res["parts"].append(["Ziel im Rauch", smoke_b * Defs.WOODS_MOD])
		woods += smoke_b
	var tb := t_at(b) if hb < 3 else T.CLEAR
	if tb == T.LIGHT_WOODS:
		res["parts"].append(["Ziel im lichten Wald", Defs.WOODS_MOD])
		woods += 1
	elif tb == T.HEAVY_WOODS:
		res["parts"].append(["Ziel im dichten Wald", 2 * Defs.WOODS_MOD])
		woods += 2
	res["woods"] = woods
	if tb == T.WATER and hb > 0:
		res["partial"] = true
	elif tb == T.BUILDING and hb > 0 and bheight[idx(b)] == 1:
		# Total Warfare: ein stehender Mech in einem Gebäude der Höhe 1 hat Teildeckung
		res["partial"] = true
	elif not line.is_empty() and in_bounds(line[line.size() - 1]):
		var last: Vector2i = line[line.size() - 1]
		# Teildeckung nur für stehende Mechs, und nur wenn der Schütze nicht von oben schießt
		if top_at(last) == lb + 1 and hb > 0 and hb < 3 and la + ha <= lb + hb:
			res["partial"] = true
	if res["partial"]:
		res["parts"].append(["Teildeckung (Beine geschützt)", Defs.PARTIAL_COVER_MOD])
	res["mod"] = woods * Defs.WOODS_MOD + (Defs.PARTIAL_COVER_MOD if res["partial"] else 0)
	return res


# --- Bewegung -----------------------------------------------------------------

## Bewegungskosten beim Betreten von to aus from (ohne Drehen). -1 = nicht möglich.
## Mechs: 1 MP + Gelände + 1 MP je Stufe Unterschied, höchstens 2 Stufen. Laufen nicht ins Wasser.
## Fahrzeuge (motive): höchstens 1 Stufe je Feld; Räder nicht in den Wald, Schweber nicht in den Wald,
## aber übers Wasser und ohne Schlamm; Ketten und Räder nicht ins Wasser.
func enter_cost(from: Vector2i, to: Vector2i, running: bool, motive := "") -> int:
	if not in_bounds(to):
		return -1
	# Seit 3.0.0: VTOL fliegen über alles (1 BP je Feld); Infanterie: höchstens 1 Stufe, kein Wasser,
	# Wald und Gebäude 1 BP extra (dichter Wald 2), motorisierte Züge meiden dichten Wald
	if motive == "vtol":
		return 1
	var dl := absi(lvl(to) - lvl(from))
	if motive == "foot" or motive == "motorized":
		if dl > 1:
			return -1
		var ti := t_at(to)
		match ti:
			T.WATER: return -1
			T.LIGHT_WOODS, T.BUILDING, T.RUBBLE: return 2 + dl
			T.HEAVY_WOODS: return -1 if motive == "motorized" else 3 + dl
		return 1 + dl
	if dl > (1 if motive != "" else 2):
		return -1
	var t := t_at(to)
	if motive != "":
		# Seit 2.5.0: Fahrzeuge fahren nicht in Gebäude (sie bleiben auf den Straßen)
		if t == T.BUILDING:
			return -1
		var woods := t == T.LIGHT_WOODS or t == T.HEAVY_WOODS
		match motive:
			"hover":
				if woods:
					return -1
				return 1 + dl
			"wheeled":
				if woods or t == T.WATER:
					return -1
			_:
				# Kette: kein Wasser, kein schwerer Wald
				if t == T.WATER or t == T.HEAVY_WOODS:
					return -1
	if t == T.WATER and running:
		return -1
	var c := 1 + dl + mud
	match t:
		T.LIGHT_WOODS: c += 1
		T.HEAVY_WOODS: c += 2
		T.WATER:
			# Schweber gleiten über die Oberfläche; Mechs: Tiefe 1 +1, ab Tiefe 2 +3 (Total Warfare)
			c += 1 if depth_at(to) <= 1 else 3
		T.BUILDING:
			# Total Warfare: leicht +1, mittel +2, schwer +3, gehärtet +4
			c += bclass[idx(to)]
		T.RUBBLE:
			c += 1
	return c


## Alle mit Gehen/Laufen erreichbaren Zustände.
## Rückgabe: Dictionary key = Vector3i(x, y, facing) -> {mp, steps, water, bld, rubble}
## bld: betretene Gebäude als [Feld, Felder bis dahin], rubble: Geröll betreten (seit 2.5.0)
## steps = maximal betretene Felder (für den Bewegungsmodifikator), mp = dafür verbrauchte Punkte.
## Rückwärts nur beim Gehen und ohne Stufenwechsel. blocked: Felder, die nicht betreten werden
## dürfen (Gegner); occupied: Felder, auf denen die Bewegung nicht enden darf (alle anderen Mechs).
## Mindestbewegung: ein Feld vor oder zurück geht immer, wenn es die einzige Bewegung ist.
func reachable(start: Vector2i, facing: int, mp: int, running: bool, blocked: Dictionary = {},
		occupied: Dictionary = {}, motive := "") -> Dictionary:
	var layers: Array = []
	for i in mp + 1:
		layers.append({})
	var k0 := Vector3i(start.x, start.y, facing)
	layers[0][k0] = {"steps": 0, "water": false, "bld": [], "rubble": false}
	for cost in mp + 1:
		var layer: Dictionary = layers[cost]
		for k in layer:
			var st: Dictionary = layer[k]
			var p := Vector2i(k.x, k.y)
			var f: int = k.z
			for df in [-1, 1]:
				_relax(layers, cost + 1, mp, Vector3i(p.x, p.y, posmod(f + df, 6)), st["steps"], st["water"], st["bld"], st["rubble"])
			var moves := [f] if running else [f, f + 3]
			# Seit 3.0.0: Infanterie hat keine Ausrichtung, die Bewegung kostet; sie geht in jede Richtung
			var inf := motive == "foot" or motive == "motorized"
			if inf:
				moves = [0, 1, 2, 3, 4, 5]
			for d in moves:
				var q := neighbor(p, d)
				if blocked.has(q):
					continue
				if d != f and not inf and in_bounds(q) and lvl(q) != lvl(p):
					continue
				var c := enter_cost(p, q, running, motive)
				if c < 0:
					continue
				if cost == 0 and c > mp and mp > 0:
					c = mp
				var bl: Array = st["bld"]
				if t_at(q) == T.BUILDING:
					bl = bl.duplicate()
					bl.append([q, st["steps"] + 1])
				_relax(layers, cost + c, mp, Vector3i(q.x, q.y, (d % 6) if inf else f), st["steps"] + 1,
					st["water"] or t_at(q) == T.WATER, bl, st["rubble"] or t_at(q) == T.RUBBLE)
	var out := {}
	for cost in mp + 1:
		for k in layers[cost]:
			if occupied.has(Vector2i(k.x, k.y)):
				continue
			var st: Dictionary = layers[cost][k]
			if not out.has(k) or st["steps"] > out[k]["steps"]:
				out[k] = {"mp": cost, "steps": st["steps"], "water": st["water"], "bld": st["bld"], "rubble": st["rubble"]}
	return out


static func _relax(layers: Array, cost: int, mp: int, k: Vector3i, steps: int, water: bool, bld: Array = [], rubble := false) -> void:
	if cost > mp:
		return
	var layer: Dictionary = layers[cost]
	if not layer.has(k) or layer[k]["steps"] < steps:
		layer[k] = {"steps": steps, "water": water, "bld": bld, "rubble": rubble}


## Sprungziele: Felder bis Sprungweite (Luftlinie), Gelände egal, höchstens Sprungweite Stufen höher.
## Rückgabe: Array von {pos, steps}
func jump_targets(start: Vector2i, jmp: int, occupied: Dictionary = {}) -> Array:
	var out: Array = []
	if jmp <= 0:
		return out
	for y in height:
		for x in width:
			var p := Vector2i(x, y)
			var d := distance(start, p)
			# Total Warfare: per Sprung nicht in ein Gebäude (Dächer gibt es hier nicht)
			if d == 0 or d > jmp or occupied.has(p) or t_at(p) == T.BUILDING:
				continue
			if lvl(p) - lvl(start) > jmp:
				continue
			out.append({"pos": p, "steps": d})
	return out


# --- Erzeugung ----------------------------------------------------------------

## Zufällige Karte: Hügel, Waldstücke, ein Teich. Startfelder bleiben frei und eben.
## Umgebung (Defs.ENV): Anteil Wald und Wasser beim Kartenbau, Bewegungspunkte je Feld mehr
var woods_factor := 1.0
var water_factor := 1.0
var mud := 0
## Gebirge: mehr Hügel bis Stufe 3
var mountains := false
## Seit 2.5.0: Stadtkarte mit Straßen und Gebäuden
var city := false


func _clear_all() -> void:
	terrain.fill(T.CLEAR)
	level.fill(0)
	depth.fill(0)
	bclass.fill(0)
	bheight.fill(0)
	cf.fill(0)
	fire.fill(0)
	smoke.fill(0)


# --- Feuer und Rauch (seit 3.9.0) ---------------------------------------------

## Kann das Feld brennen? Wald und Gebäude
func flammable(p: Vector2i) -> bool:
	if not in_bounds(p):
		return false
	var t := t_at(p)
	return t == T.LIGHT_WOODS or t == T.HEAVY_WOODS or t == T.BUILDING


func burning(p: Vector2i) -> bool:
	return in_bounds(p) and fire.size() > idx(p) and fire[idx(p)] > 0


func smoke_at(p: Vector2i) -> int:
	return smoke[idx(p)] if in_bounds(p) and smoke.size() > idx(p) else 0


## Feuer legen: lichter Wald brennt 3 Runden, dichter 5, Gebäude bis zum Einsturz
func ignite(p: Vector2i) -> bool:
	if not flammable(p) or burning(p):
		return false
	var t := t_at(p)
	fire[idx(p)] = 3 if t == T.LIGHT_WOODS else (5 if t == T.HEAVY_WOODS else FIRE_BUILDING)
	update_smoke()
	return true


## Rauch neu berechnen: dichter Rauch im brennenden Feld, lichter Rauch ein Feld mit dem Wind
func update_smoke() -> void:
	smoke.fill(0)
	for i in fire.size():
		if fire[i] <= 0:
			continue
		smoke[i] = 2
		var p := Vector2i(i % width, i / width)
		var d := neighbor(p, wind)
		if in_bounds(d):
			smoke[idx(d)] = maxi(smoke[idx(d)], 1)


func any_fire() -> bool:
	for v in fire:
		if v > 0:
			return true
	return false


## Ein Wald brennt herunter: dicht wird licht, licht wird offen (verbrannt). Gibt true zurück, wenn es aus ist.
func burn_down(p: Vector2i) -> bool:
	var i := idx(p)
	if fire[i] <= 0 or fire[i] >= FIRE_BUILDING:
		return false
	fire[i] -= 1
	if fire[i] > 0:
		return false
	if terrain[i] == T.HEAVY_WOODS:
		terrain[i] = T.LIGHT_WOODS
	elif terrain[i] == T.LIGHT_WOODS:
		terrain[i] = T.CLEAR
	return true


func generate(rng: RandomNumberGenerator, keep_clear: Array) -> void:
	if city:
		generate_city(rng, keep_clear)
		return
	_clear_all()
	# Hügel (Gebirge: mehr und bis Stufe 3)
	for i in rng.randi_range(4, 6) if mountains else rng.randi_range(2, 3):
		var c := Vector2i(rng.randi_range(2, width - 3), rng.randi_range(3, height - 4))
		var peak := rng.randi_range(2, 3) if mountains else rng.randi_range(1, 2)
		for y in height:
			for x in width:
				var p := Vector2i(x, y)
				var d := distance(c, p)
				var l := 0
				if d == 0:
					l = peak
				elif mountains and peak == 3 and d == 1:
					l = 2
				elif d <= 1 + rng.randi_range(0, 1) + (1 if mountains else 0):
					l = 1
				if l > lvl(p):
					level[idx(p)] = l
	# Krater (Stufe −1 bis −2): Einschläge alter Gefechte, im Gebirge häufiger
	var craters := rng.randi_range(0, 2) + (1 if mountains else 0)
	for i in craters:
		var c := Vector2i(rng.randi_range(2, width - 3), rng.randi_range(4, height - 5))
		if lvl(c) != 0:
			continue
		var deep := rng.randi_range(1, 2)
		level[idx(c)] = -deep
		for d in 6:
			var q := neighbor(c, d)
			if in_bounds(q) and lvl(q) == 0 and (deep == 2 or rng.randf() < 0.5):
				level[idx(q)] = -1
	# Waldstücke (Zufallsspaziergang)
	for i in int(round(rng.randi_range(5, 7) * woods_factor)):
		var p := Vector2i(rng.randi_range(0, width - 1), rng.randi_range(2, height - 3))
		var heavy := rng.randf() < 0.35
		for s in rng.randi_range(3, 6):
			if in_bounds(p):
				terrain[idx(p)] = T.HEAVY_WOODS if heavy and s < 3 else T.LIGHT_WOODS
			p = neighbor(p, rng.randi_range(0, 5))
	# Teich auf Stufe 0 (Sumpf: mehrere, Wüste: keiner)
	var ponds := 1 if water_factor >= 0.5 and water_factor < 1.5 else int(round(water_factor))
	for k in ponds:
		var w := Vector2i(rng.randi_range(2, width - 3), rng.randi_range(4, height - 5))
		for s in rng.randi_range(2, 4):
			if in_bounds(w) and lvl(w) == 0 and _no_crater_near(w):
				terrain[idx(w)] = T.WATER
			w = neighbor(w, rng.randi_range(0, 5))
	_keep_clear(keep_clear)
	# Seit 2.3.0: Seen mit tiefer Mitte (Tiefe 2–3) und flachem Rand (Tiefe 1). Normal in jeder zweiten
	# Karte einer, im Sumpf ein bis zwei, in der Wüste keiner. Erst nach dem Rest, damit die übrige Karte gleich bleibt.
	# Eigener Zufallsgenerator aus dem Zustand von rng: die Würfel des Gefechts bleiben dieselben
	var lr := RandomNumberGenerator.new()
	lr.seed = rng.state ^ 0x5EED2300
	var lakes := 0
	if water_factor >= 1.5:
		lakes = lr.randi_range(1, 2)
	elif water_factor >= 0.5:
		lakes = 1 if lr.randf() < 0.5 else 0
	for k in lakes:
		var c := Vector2i(lr.randi_range(3, width - 4), lr.randi_range(5, height - 6))
		var deep := 3 if lr.randf() < 0.35 else 2
		if lvl(c) != 0 or not _no_crater_near(c):
			continue
		terrain[idx(c)] = T.WATER
		depth[idx(c)] = deep
		for d in 6:
			var q := neighbor(c, d)
			if in_bounds(q) and lvl(q) == 0 and _no_crater_near(q):
				terrain[idx(q)] = T.WATER
				depth[idx(q)] = 2 if deep == 3 and lr.randf() < 0.3 else 1
	_keep_clear(keep_clear)


## Startfelder und Nachbarn frei und eben
func _keep_clear(keep_clear: Array) -> void:
	for k in keep_clear:
		var kp: Vector2i = k
		var area: Array = [kp]
		for d in 6:
			area.append(neighbor(kp, d))
		for a in area:
			if in_bounds(a):
				terrain[idx(a)] = T.CLEAR
				level[idx(a)] = 0
				depth[idx(a)] = 0
				bclass[idx(a)] = 0
				bheight[idx(a)] = 0
				cf[idx(a)] = 0


func _no_crater_near(p: Vector2i) -> bool:
	for d in 6:
		var q := neighbor(p, d)
		if in_bounds(q) and lvl(q) < 0:
			return false
	return true


## Feste Karte des ersten Kampfes: Raumhafen von Hesper IV. Treibstoffsilos sind Felder auf Stufe 2
## (Deckung und Sichtsperre), dazwischen offenes Landefeld, am Rand ein Grünstreifen und ein Löschteich.
func preset_spaceport() -> void:
	_clear_all()
	for p in [Vector2i(4, 7), Vector2i(5, 7), Vector2i(9, 9), Vector2i(10, 9), Vector2i(7, 4), Vector2i(7, 12)]:
		level[idx(p)] = 2
	for p in [Vector2i(3, 8), Vector2i(6, 7), Vector2i(8, 9), Vector2i(11, 8), Vector2i(7, 5), Vector2i(7, 11)]:
		level[idx(p)] = 1
	for p in [Vector2i(0, 5), Vector2i(0, 6), Vector2i(1, 5), Vector2i(0, 11), Vector2i(1, 11), Vector2i(14, 3),
			Vector2i(13, 4), Vector2i(14, 12), Vector2i(13, 12)]:
		terrain[idx(p)] = T.LIGHT_WOODS
	terrain[idx(Vector2i(14, 13))] = T.HEAVY_WOODS
	for p in [Vector2i(2, 13), Vector2i(3, 13), Vector2i(2, 14)]:
		terrain[idx(p)] = T.WATER


## Seit 2.5.0: Stadt. Straßen im Raster (Spalten 2, 7, 12 und Zeilen 4, 8, 12), dazwischen Blöcke mit
## Gebäuden, Parks, Plätzen und Geröll. Die Ränder (Aufstellung) sind Vorstadt mit wenig Wald. Alles auf Stufe 0.
const CITY_STREETS_X := [2, 7, 12]
const CITY_STREETS_Y := [4, 8, 12]


func generate_city(rng: RandomNumberGenerator, keep_clear: Array) -> void:
	_clear_all()
	for y in height:
		for x in width:
			var p := Vector2i(x, y)
			if y <= 1 or y >= height - 2:
				if rng.randf() < 0.08:
					terrain[idx(p)] = T.LIGHT_WOODS
				continue
			if x in CITY_STREETS_X or y in CITY_STREETS_Y:
				continue
			var r := rng.randf()
			if r < 0.62:
				var k := 1
				var kr := rng.randf()
				if kr >= 0.95:
					k = 4
				elif kr >= 0.75:
					k = 3
				elif kr >= 0.35:
					k = 2
				var h := rng.randi_range(1, 2 if k == 1 else 3)
				set_building(p, k, h)
			elif r < 0.72:
				terrain[idx(p)] = T.LIGHT_WOODS
			elif r < 0.78:
				terrain[idx(p)] = T.RUBBLE
	_keep_clear(keep_clear)


func building_text(p: Vector2i) -> String:
	var i := idx(p)
	return "Gebäude, %s, Höhe %d, Festigkeit %d/%d" % [Defs.BUILDING_NAMES[bclass[i]], bheight[i], cf[i], Defs.BUILDING_CF[bclass[i]]]


func describe(p: Vector2i) -> String:
	var s: String = T_NAMES[t_at(p)]
	if t_at(p) == T.BUILDING:
		s = building_text(p)
	if t_at(p) == T.WATER:
		s += " (Tiefe %d)" % depth_at(p)
	if lvl(p) > 0:
		s += ", Stufe %d" % lvl(p)
	elif lvl(p) < 0:
		s += ", Krater Stufe %d" % lvl(p)
	if burning(p):
		s += ", BRENNT" + ("" if fire[idx(p)] >= FIRE_BUILDING else " (noch %d %s)" % [fire[idx(p)], "Runde" if fire[idx(p)] == 1 else "Runden"])
	elif smoke_at(p) > 0:
		s += ", %s Rauch" % ("dichter" if smoke_at(p) >= 2 else "lichter")
	return s
