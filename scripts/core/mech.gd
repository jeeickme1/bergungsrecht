class_name Mech
extends RefCounted
## Ein Mech mit 8 Zonen, Panzerung, interner Struktur und Komponenten in Kritplätzen.
## Schaden erzeugt Ereignisse (events), die der Kampf anschließend auswertet.
## Dazu der Zustand im Gefecht: Team, Position, Hitze, Pilot, Bewegung des laufenden Zuges.

var id: String
var name: String
var short_name: String
var mech_class: String
var tonnage: int
## Fahrzeug (seit 1.3.0): Zonen VO/LS/RS/HE/TU, Antrieb tracked/wheeled/hover, keine Hitze, kein Nahkampf
var vehicle := false
var motive := ""
## Seit 3.0.0: konventionelle Infanterie (ein Fahrzeug-Sonderfall: Zone TR, Struktur = Soldaten)
var infantry := false
## Antriebsschaden: BP weniger, halbiert, bewegungsunfähig
var cruise_loss := 0
var motive_half := false
var engine_hit := false
var crew_dead := false
var v_destroyed := false
## Besatzung betäubt: so viele Runden ohne Bewegung und Feuer
var crew_stunned := 0
var turret_locked := false
var sensor_hits := 0
var commander_hit := false
var stabilizer: Dictionary = {}
## Wärmetauscher im Reaktor (nicht treffbar)
var engine_heat_sinks := 10
var base_walk: int
## Eindeutige Nummer im Gefecht, Team (0/1) und Anzeigename wie „B1 Warhammer“
var uid := 0
var team := 0
var label := ""
var gunnery := Defs.GUNNERY
var piloting := Defs.PILOTING
## Taktik des Piloten (seit 1.2.0): verstärkt Kartenwerte, ab 2 drei Karten, ab 4 eine Karte halten
var tactics := 0


## W20-Grundwerte: die Pilotenwerte sind direkt W20-Punkte (seit 0.10.0: 2 × Brettspielwert − 5)
func gunnery_base() -> int:
	return gunnery


func piloting_base() -> int:
	return piloting


## Modellkennung bleibt auch bei Rufnamen und Bossen eindeutig.
func model_code() -> String:
	if vehicle:
		return String(Defs.MECHS[id].short).left(7)
	if id == "timberwolf":
		return "MAD CAT"
	if id == "nova":
		return "NOVA"
	if id == "locustiic":
		return "LCT-IIC"
	return String(Defs.MECHS[id].name).rsplit(" ", true, 1)[-1]


## Seit 3.10.0: Pilotenmerkmal aus der Karriere (Metadatum „traits“)
func has_trait(id: String) -> bool:
	return has_meta("traits") and (get_meta("traits") as Array).has(id)


## Seit 3.10.0: Gezielter Schuss nach Total Warfare: nur auf Mechs, die abgeschaltet sind oder deren Pilot bewusstlos ist
func aimable() -> bool:
	return not vehicle and not infantry and not is_out() and (shutdown or unconscious)
## zone -> {armor, armor_max, rear, rear_max, structure, structure_max, destroyed,
##          comps: [{id, hits, destroyed, shots, rear}]}
var zones: Dictionary = {}
## Position auf der Hexkarte, Ausrichtung der Beine (0..5) und Torsodrehung (−1, 0, +1)
var pos := Vector2i.ZERO
var facing := 0
var twist := 0
var heat := 0
var prone := false
var shutdown := false
var unconscious := false
## Runden in Folge bewusstlos (Endphase); ab Defs.KO_ROUNDS gilt der Mech als besiegt
var unconscious_rounds := 0
var knocked_out := false
## Seit 3.4.0: Pilot ist ausgestiegen (Notausstieg); der Mech bleibt als Wrack stehen
var ejected := false
## Pilotentreffer (6 = tot)
var injuries := 0
var events: Array = []
## Seit 3.0.2: KI-Runden in Folge ohne eigenen Fernkampfangriff (ab 2 rückt die Einheit vor)
var ai_idle := 0

# --- Zustand im laufenden Zug ---
## Bewegung dieses Zuges: Art (Defs.Move) und betretene Felder
var move_mode := Defs.Move.STAND
var hexes_moved := 0
var has_moved := false
## Bewegung des Vorzugs (für die KI-Schätzung, solange der Mech noch nicht gezogen hat)
var last_mode := Defs.Move.STAND
var last_hexes := 0
var declared := false
## Hitze, die in der Hitzephase dazukommt (Bewegung, Waffen)
var heat_gen := 0
## Schaden in der laufenden Phase (ab 15 + Tonnage ÷ 5: Pilotenprobe, siehe Combat.psr_threshold)
var damage_phase := 0
## offene Pilotenproben am Phasenende: [[Grund, Zuschlag]], auto_fall = automatischer Sturz
var pending_psr: Array = []
var auto_fall := ""
## Arme, deren Waffen in diesem Zug gefeuert haben (kein Faustschlag/Stoßen damit)
var fired_zones: Dictionary = {}
## Wirkungen gespielter Aktionskarten in dieser Runde (Cards) und für die nächste Runde
var fx: Dictionary = {}
var fx_next: Dictionary = {}

var _rng: RandomNumberGenerator


static func create(template_id: String) -> Mech:
	var m := Mech.new()
	var t: Dictionary = Defs.MECHS[template_id]
	m.id = template_id
	m.name = t["name"]
	m.short_name = t["short"]
	m.mech_class = t["class"]
	m.tonnage = t["tonnage"]
	m.base_walk = t["walk"]
	if t.get("vehicle", false):
		m.vehicle = true
		m.motive = t["motive"]
		m.infantry = t.get("infantry", false)
		var vs := ceili(m.tonnage / 10.0)
		for z in Defs.VZONES:
			if not t["zones"].has(z):
				continue
			var vcomps: Array = []
			for c in t["zones"][z]["comps"]:
				var entry := {"id": c, "hits": 0, "destroyed": false, "shots": 0, "rear": false}
				if Defs.COMPONENTS[c].get("ammo", false):
					entry["shots"] = Defs.COMPONENTS[c]["shots"]
				vcomps.append(entry)
			var va: int = t["zones"][z]["armor"]
			var zs: int = int(t["zones"][z].get("troopers", vs))
			m.zones[z] = {"armor": va, "armor_max": va, "rear": 0, "rear_max": 0, "structure": zs, "structure_max": zs,
				"destroyed": false, "comps": vcomps}
		m.engine_heat_sinks = 99
		return m
	var zone_hs := 0
	var st: Dictionary = Defs.STRUCTURE[m.tonnage]
	for z in Defs.ZONES:
		var zt: Dictionary = t["zones"][z]
		var comps: Array = []
		for craw in zt["comps"]:
			var c: String = craw
			var rear := c.ends_with("@R")
			if rear:
				c = c.trim_suffix("@R")
			var entry := {"id": c, "hits": 0, "destroyed": false, "shots": 0, "rear": rear}
			if Defs.COMPONENTS[c].get("ammo", false):
				entry["shots"] = Defs.COMPONENTS[c]["shots"]
			zone_hs += sink_capacity(c)
			comps.append(entry)
		var s: int
		match z:
			"KO": s = st["KO"]
			"MT": s = st["MT"]
			"LT", "RT": s = st["ST"]
			"LA", "RA": s = st["ARM"]
			_: s = st["LEG"]
		var rear_armor: int = zt.get("rear", 0)
		m.zones[z] = {
			"armor": zt["armor"], "armor_max": zt["armor"],
			"rear": rear_armor, "rear_max": rear_armor,
			"structure": s, "structure_max": s,
			"destroyed": false, "comps": comps,
		}
	m.engine_heat_sinks = maxi(0, t["heat_sinks"] - zone_hs)
	return m


# --- Abfragen ---------------------------------------------------------------

func comp_hits(comp_id: String) -> int:
	var n := 0
	for z in zones:
		for c in zones[z]["comps"]:
			if c["id"] == comp_id:
				n += c["hits"]
	return n


func count_intact(comp_id: String) -> int:
	var n := 0
	for z in zones:
		for c in zones[z]["comps"]:
			if c["id"] == comp_id and not c["destroyed"]:
				n += 1
	return n


func has_intact(comp_id: String) -> bool:
	return count_intact(comp_id) > 0


func axe_in(arm: String) -> String:
	for id in Defs.AXES:
		if zone_has_intact(arm, id):
			return id
	return ""


func zone_has_intact(zone: String, comp_id: String) -> bool:
	for c in zones[zone]["comps"]:
		if c["id"] == comp_id and not c["destroyed"]:
			return true
	return false


func zone_comp_destroyed(zone: String, comp_id: String) -> bool:
	for c in zones[zone]["comps"]:
		if c["id"] == comp_id and c["destroyed"]:
			return true
	return false


func zone_has_comp(zone: String, comp_id: String) -> bool:
	for c in zones[zone]["comps"]:
		if c["id"] == comp_id:
			return true
	return false


## Intakte Waffen als Liste von {key, zone, id, rear, arc}. key = "Zone:Index" ist eindeutig.
func weapons() -> Array:
	var out: Array = []
	for z in zones:
		if zones[z]["destroyed"]:
			continue
		var comps: Array = zones[z]["comps"]
		for i in comps.size():
			var c: Dictionary = comps[i]
			if c["destroyed"] or not Defs.COMPONENTS[c["id"]].get("weapon", false):
				continue
			out.append({"key": "%s:%d" % [z, i], "zone": z, "id": c["id"], "rear": c["rear"],
				"arc": ("front" if turret_locked and z == "TU" else weapon_arc(z, c["rear"]))})
	return out


func weapon_by_key(key: String) -> Dictionary:
	for w in weapons():
		if w["key"] == key:
			return w
	return {}


## Feuerbogen: Arme "left"/"right", Heck "rear", sonst "front".
static func weapon_arc(zone: String, rear: bool) -> String:
	if rear:
		return "rear"
	match zone:
		"LA": return "left"
		"RA": return "right"
		"LS": return "lside"
		"RS": return "rside"
		"HE": return "rear"
		"TU": return "turret"
		"TR": return "turret"
	return "front"


func has_usable_weapon() -> bool:
	for w in weapons():
		if can_fire_weapon(w["id"]):
			return true
	return false


func torso_facing() -> int:
	return posmod(facing + twist, 6)


## Clan- und Standard-LSR-20 teilen sich die gleichen Munitionsfächer.
static func ammo_pool(weapon_id: String) -> String:
	return Defs.WEAPONS.get(weapon_id, {}).get("standard", weapon_id)


func ammo_left(weapon_id: String) -> int:
	weapon_id = ammo_pool(weapon_id)
	var n := 0
	for z in zones:
		for c in zones[z]["comps"]:
			if not c["destroyed"] and Defs.COMPONENTS[c["id"]].get("for", "") == weapon_id:
				n += c["shots"]
	return n


func use_ammo(weapon_id: String) -> void:
	weapon_id = ammo_pool(weapon_id)
	for z in zones:
		for c in zones[z]["comps"]:
			if not c["destroyed"] and Defs.COMPONENTS[c["id"]].get("for", "") == weapon_id and c["shots"] > 0:
				c["shots"] -= 1
				return


func total_ammo() -> int:
	var n := 0
	for z in zones:
		for c in zones[z]["comps"]:
			if not c["destroyed"] and Defs.COMPONENTS[c["id"]].get("ammo", false):
				n += c["shots"]
	return n


func can_fire_weapon(weapon_id: String) -> bool:
	if fx.get("jam", "") == weapon_id:
		return false
	if not Defs.WEAPONS[weapon_id].get("ammo", false):
		return true
	return ammo_left(weapon_id) > 0


## 10 Wärmetauscher im Reaktor, jeder intakte Zusatz-Wärmetauscher +1.
static func sink_capacity(id: String) -> int:
	return 2 if id == "double_sink" else int(id == "heat_sink")


func cooling() -> int:
	return engine_heat_sinks + count_intact("heat_sink") + 2 * count_intact("double_sink")


## Zusätzliche Kühlung im Wasser: Wärmetauscher unter Wasser kühlen doppelt,
## stehend in Tiefe 1 nur die in den Beinen, untergetaucht (ab Tiefe 2 oder liegend) alle; höchstens +6.
func water_cooling(submerged := false) -> int:
	if vehicle:
		return 0
	if prone or submerged:
		return mini(Defs.WATER_COOL_MAX, cooling())
	var n := 0
	for z in ["LB", "RB"]:
		for c in zones[z]["comps"]:
			if not c["destroyed"]:
				n += sink_capacity(c.id)
	return mini(6, n)


## Soldaten im Zug (Infanterie)
func troopers() -> int:
	return int(zones["TR"]["structure"]) if infantry and zones.has("TR") else 0


func is_vtol() -> bool:
	return motive == "vtol"


func reactor_hits() -> int:
	return comp_hits("reactor")


func is_destroyed() -> bool:
	if vehicle:
		if v_destroyed:
			return true
		for z in zones:
			if z != "TU" and zones[z]["destroyed"]:
				return true
		return false
	return zones["MT"]["destroyed"] or zones["KO"]["destroyed"] or reactor_hits() >= 3


## Ausgeschieden: zerstört, Pilot tot, beide Beine verloren oder Pilot zu lange bewusstlos
func is_out() -> bool:
	return is_destroyed() or pilot_dead() or legs_lost() or knocked_out or ejected or not can_fight()


## Kampffähig: mindestens eine Fernwaffe mit Munition (und Sensoren), oder Nahkampf möglich
## (ein Arm mit Schulter oder zwei Beine ohne Hüftschaden, und aufrecht oder fähig aufzustehen).
func can_fight() -> bool:
	if vehicle:
		return has_usable_weapon()
	if comp_hits("sensors") < 2:
		for z in zones:
			if zones[z]["destroyed"]:
				continue
			for c in zones[z]["comps"]:
				if c["destroyed"]:
					continue
				var cd: Dictionary = Defs.COMPONENTS[c["id"]]
				if cd.get("weapon", false) and (not Defs.WEAPONS[c["id"]].get("ammo", false) or ammo_left(c["id"]) > 0):
					return true
	if prone and not can_stand():
		return false
	for arm in ["LA", "RA"]:
		if not zones[arm]["destroyed"] and zone_has_intact(arm, "shoulder"):
			return true
	return not (zones["LB"]["destroyed"] or zones["RB"]["destroyed"] or zone_comp_destroyed("LB", "hip") \
		or zone_comp_destroyed("RB", "hip"))


func legs_lost() -> bool:
	if vehicle:
		return false
	return zones["LB"]["destroyed"] and zones["RB"]["destroyed"]


## Grund für das Ausscheiden (leer, solange der Mech im Spiel ist)
func out_reason() -> String:
	if has_meta("withdrew"):
		return "zurückgezogen"
	if has_meta("fled"):
		return "geflohen"
	if ejected and not is_destroyed() and not pilot_dead():
		return "Pilot ausgestiegen"
	if is_destroyed():
		if infantry:
			return "aufgerieben"
		if is_vtol() and zones.has("RO") and zones["RO"]["destroyed"]:
			return "Rotor zerstört, abgestürzt"
		return "zerstört"
	if pilot_dead():
		return "Besatzung tot" if vehicle else "Pilot tot"
	if vehicle and not can_fight():
		return "keine Waffe mehr"
	if legs_lost():
		return "beide Beine verloren"
	if knocked_out:
		return "Pilot zu lange bewusstlos"
	if not can_fight():
		return "kampfunfähig: keine Waffe, kein Nahkampf"
	return ""


## Seit 3.4.0: Grund, warum der Pilot aussteigen darf ("" = der Mech ist nicht in Gefahr).
## Nach Tactical Operations (Notausstieg), vereinfacht: Kopf, Mitteltorso oder Reaktor beschädigt,
## Pilot schwer verletzt oder die Hitze hoch.
func eject_reason() -> String:
	if vehicle or infantry:
		return ""
	if reactor_hits() > 0:
		return "Reaktor beschädigt"
	var ko: Dictionary = zones["KO"]
	if int(ko["structure"]) < int(ko["structure_max"]) or comp_hits("cockpit") > 0 or comp_hits("life_support") > 0:
		return "Kopf getroffen"
	var mt: Dictionary = zones["MT"]
	if int(mt["structure"]) < int(mt["structure_max"]):
		return "Mitteltorso offen"
	if injuries >= 3:
		return "Pilot schwer verletzt"
	if heat >= EJECT_HEAT:
		return "Hitze %d" % heat
	return ""


const EJECT_HEAT := 14


## Seit 3.7.0: Kampfunfähig nach Total Warfare (Forced Withdrawal, S. 258). Grund oder "" (nicht kampfunfähig).
## Mech: Seitentorso zerstört, 2 Reaktortreffer, Gyro- und Reaktortreffer, Sensoren aus, Strukturschaden in
## 3 Gliedmaßen oder in 2 Torsozonen ohne Frontpanzerung, 4 Pilotentreffer, keine Waffe mehr.
## Fahrzeug: eine Zone ohne Panzerung oder keine Waffe mehr. Infanterie: 75 % der Soldaten verloren.
func crippled() -> String:
	if infantry:
		var tr: Dictionary = zones["TR"]
		return "drei Viertel der Soldaten verloren" if int(tr["structure_max"]) - int(tr["structure"]) >= int(tr["structure_max"] * 0.75) else ""
	if vehicle:
		for z in zones:
			if int(zones[z]["armor_max"]) > 0 and int(zones[z]["armor"]) <= 0 and not zones[z]["destroyed"]:
				return "%s ohne Panzerung" % Defs.ZONE_NAMES.get(z, z)
		return "" if has_usable_weapon() else "keine Waffe mehr"
	if zones["LT"]["destroyed"] or zones["RT"]["destroyed"]:
		return "Seitentorso zerstört"
	var rh := reactor_hits()
	if rh >= 2:
		return "zwei Reaktortreffer"
	if rh >= 1 and comp_hits("gyro") >= 1:
		return "Reaktor und Gyroskop getroffen"
	if comp_hits("sensors") >= 2:
		return "Sensoren ausgefallen"
	var limbs := 0
	for z in ["LA", "RA", "LB", "RB"]:
		if zones[z]["destroyed"] or int(zones[z]["structure"]) < int(zones[z]["structure_max"]):
			limbs += 1
	if limbs >= 3:
		return "Strukturschaden an %d Gliedmaßen" % limbs
	var torsos := 0
	for z in ["LT", "MT", "RT"]:
		if int(zones[z]["structure"]) < int(zones[z]["structure_max"]) and int(zones[z]["armor"]) <= 0:
			torsos += 1
	if torsos >= 2:
		return "Torso an zwei Stellen offen"
	if injuries >= 4:
		return "Pilot schwer verletzt (%d Treffer)" % injuries
	if not has_usable_weapon():
		return "keine Waffe mehr"
	return ""


## Seit 3.4.0: Verlassener Mech nach verlorenem Kampf: Plünderer nehmen Panzerung, Waffen und Munition.
func strip_wreck() -> void:
	for z in zones:
		var zd: Dictionary = zones[z]
		zd["armor"] = 0
		zd["rear"] = 0
		for c in zd["comps"]:
			var cd: Dictionary = Defs.COMPONENTS[c["id"]]
			if cd.get("weapon", false) or cd.get("ammo", false):
				c["destroyed"] = true
				c["hits"] = int(cd.get("hits", 1))
				if c.has("shots"):
					c["shots"] = 0


## Seit 3.0.2: Notdürftig flicken (Werkstatt Voss nach dem Prolog). Struktur und Bauteile werden
## heil, die Panzerung bleibt, wie sie ist; zerstörte Zonen kommen ohne Panzerung zurück.
## Zerstörte Munitionsfächer bleiben leer.
func field_patch() -> void:
	for z in zones:
		var zd: Dictionary = zones[z]
		if zd["destroyed"]:
			zd["destroyed"] = false
			zd["armor"] = 0
			zd["rear"] = 0
		zd["structure"] = zd["structure_max"]
		for comp in zd["comps"]:
			if comp["destroyed"] and comp.has("shots"):
				comp["shots"] = 0
			comp["destroyed"] = false
			comp["hits"] = 0
	shutdown = false
	prone = false


## Einsatzbereit für ein neues Gefecht (Karriere): nicht zerstört, mit Beinen und Cockpit
func combat_ready() -> bool:
	if vehicle:
		return not is_destroyed() and can_fight()
	return not is_destroyed() and not legs_lost() and has_intact("cockpit") and can_fight()


## Kann in diesem Zug handeln (bewegen, schießen)
func can_act() -> bool:
	return not is_out() and not shutdown and not unconscious and crew_stunned <= 0


## Bewegungsunfähiges Ziel (−4): dauerhaft, abgeschaltet oder Pilot bewusstlos
func immobile_target() -> bool:
	return is_immobile() or shutdown or unconscious


func pilot_dead() -> bool:
	if vehicle:
		return crew_dead
	return injuries >= 6 or not has_intact("cockpit")


func is_immobile() -> bool:
	if vehicle:
		return engine_hit or base_walk - cruise_loss <= 0
	return comp_hits("gyro") >= 2 or (zones["LB"]["destroyed"] and zones["RB"]["destroyed"]) \
		or (zone_comp_destroyed("LB", "hip") and zone_comp_destroyed("RB", "hip"))


## Kann aufstehen: nicht mit zerstörtem Gyroskop oder ohne Beine.
## Reichen die Bewegungspunkte nicht (ein Bein: 1 BP), kostet das Aufstehen alle Bewegungspunkte.
func can_stand() -> bool:
	if vehicle:
		return false
	return comp_hits("gyro") < 2 and not (zones["LB"]["destroyed"] and zones["RB"]["destroyed"])


func can_fire_ranged() -> bool:
	if vehicle:
		return true
	return comp_hits("sensors") < 2


# --- Bewegung ---------------------------------------------------------------

func walk_mp() -> int:
	if is_immobile():
		return 0
	if vehicle:
		var vm := base_walk - cruise_loss
		return maxi(0, vm / 2 if motive_half else vm)
	if zones["LB"]["destroyed"] or zones["RB"]["destroyed"]:
		return 1
	var mp := base_walk - Defs.heat_mp_loss(heat)
	for z in ["LB", "RB"]:
		for c in zones[z]["comps"]:
			if c["destroyed"] and c["id"] in ["upper_leg", "lower_leg", "foot"]:
				mp -= 1
	var hips := 0
	for z in ["LB", "RB"]:
		if zone_comp_destroyed(z, "hip"):
			hips += 1
	if hips == 2:
		return 0
	if hips == 1:
		mp = ceili(mp / 2.0)
	return maxi(mp, 0)


func run_mp() -> int:
	if infantry:
		return 0
	if vehicle:
		return ceili(walk_mp() * 1.5)
	if zones["LB"]["destroyed"] or zones["RB"]["destroyed"]:
		return walk_mp()
	return ceili(walk_mp() * 1.5)


func jump_mp() -> int:
	if is_immobile():
		return 0
	return count_intact("jump_jet")


## Bewegungspunkte je Bewegungsart, mit Aktionskarten (Vollgas, Düsen überlasten, Notreparatur)
func mp_for(mode: int) -> int:
	match mode:
		Defs.Move.WALK: return walk_mp()
		Defs.Move.RUN:
			if fx.get("no_run", false):
				return 0
			return run_mp() + (fx.get("run_bonus", 0) if run_mp() > 0 else 0)
		Defs.Move.JUMP:
			if fx.get("no_run", false):
				return 0
			return jump_mp() + (fx.get("jump_bonus", 0) if jump_mp() > 0 else 0)
	return 0


# --- Zielwert-Modifikatoren -------------------------------------------------

## Zuschlag für Fernkampf aus Schäden (Sensoren, Armaktuatoren der Waffenzone).
func weapon_damage_mod(zone: String) -> int:
	var m := 0
	if vehicle:
		m = sensor_hits * Defs.STEP + (Defs.STEP if commander_hit else 0)
		if stabilizer.has(zone):
			m += Defs.STEP
		return m
	if comp_hits("sensors") == 1:
		m += Defs.SENSOR_HIT_MOD
	if zone == "LA" or zone == "RA":
		# Schulter ersetzt alle anderen Armaktuator-Zuschläge (Angriffsmodifikatoren-Tabelle)
		if zone_comp_destroyed(zone, "shoulder"):
			return m + Defs.SHOULDER_MOD
		for c in zones[zone]["comps"]:
			if c["destroyed"] and c["id"] in ["upper_arm", "lower_arm"]:
				m += Defs.ARM_ACTUATOR_MOD
	return m


## Zuschlag für Pilotenproben (Gleichgewicht, Aufstehen).
func psr_mod() -> int:
	if vehicle:
		return 0
	var m := comp_hits("gyro") * Defs.PSR_GYRO_HIT
	for z in ["LB", "RB"]:
		if zones[z]["destroyed"]:
			m += Defs.PSR_LEG_DESTROYED
			continue
		# zerstörte Hüfte: andere Aktuatoren dieses Beins zählen nicht mehr
		if zone_comp_destroyed(z, "hip"):
			m += Defs.PSR_HIP
			continue
		for c in zones[z]["comps"]:
			if c["destroyed"] and c["id"] in ["upper_leg", "lower_leg", "foot"]:
				m += Defs.PSR_LEG_ACTUATOR
	return m


## Laufen mit beschädigter Hüfte oder Gyroskop verlangt eine Pilotenprobe,
## Springen zusätzlich mit beschädigten Beinaktuatoren oder zerstörtem Bein.
func move_needs_psr(mode: int) -> bool:
	if vehicle:
		return false
	if mode == Defs.Move.STAND or mode == Defs.Move.WALK:
		return false
	var gyro_hip := comp_hits("gyro") > 0 or zone_comp_destroyed("LB", "hip") or zone_comp_destroyed("RB", "hip")
	if mode == Defs.Move.RUN:
		return gyro_hip
	if mode == Defs.Move.JUMP:
		if gyro_hip or zones["LB"]["destroyed"] or zones["RB"]["destroyed"]:
			return true
		for z in ["LB", "RB"]:
			for c in zones[z]["comps"]:
				if c["destroyed"] and c["id"] in ["upper_leg", "lower_leg", "foot"]:
					return true
	return false


# --- Schaden ----------------------------------------------------------------

## Schaden auf eine Zone. direct = true: Panzerung wird übergangen (Munitionsexplosion).
## rear = true: Treffer von hinten, Torsozonen verlieren zuerst Heckpanzerung.
func apply_damage(zone: String, amount: int, rng: RandomNumberGenerator, direct := false, transfer := false, rear := false) -> void:
	if amount <= 0:
		return
	_rng = rng
	var target := zone
	while zones[target]["destroyed"] and Defs.ZONE_INWARD.has(target):
		target = Defs.ZONE_INWARD[target]
	var z: Dictionary = zones[target]
	if z["destroyed"]:
		return
	if vehicle:
		_vehicle_damage(target, amount)
		return
	if not transfer:
		damage_phase += amount
		if target == "KO":
			events.append({"type": "head_hit"})
	var rem := amount
	var use_rear: bool = rear and target in Defs.REAR_ZONES
	if not direct and (transfer or target != zone):
		events.append({"type": "transfer", "zone": target, "rear": use_rear, "amount": amount})
	if not direct:
		var key := "rear" if use_rear else "armor"
		var a := mini(z[key], rem)
		z[key] -= a
		rem -= a
	if rem <= 0:
		return
	var s := mini(z["structure"], rem)
	z["structure"] -= s
	rem -= s
	if z["structure"] <= 0:
		_destroy_zone(target)
		if rem > 0 and Defs.ZONE_INWARD.has(target):
			apply_damage(Defs.ZONE_INWARD[target], rem, rng, false, true, rear)
	else:
		roll_crits(target)


## Munition kocht durch Hitze: der Vorrat mit dem meisten Sprengstoff explodiert.
func cook_off(rng: RandomNumberGenerator) -> bool:
	_rng = rng
	var best: Dictionary = {}
	var best_zone := ""
	var best_dmg := 0
	for z in zones:
		for c in zones[z]["comps"]:
			if c["destroyed"] or not Defs.COMPONENTS[c["id"]].get("ammo", false):
				continue
			var dmg: int = c["shots"] * Defs.COMPONENTS[c["id"]]["shot_damage"]
			if dmg > best_dmg:
				best = c
				best_zone = z
				best_dmg = dmg
	if best.is_empty():
		return false
	best["hits"] += 1
	best["destroyed"] = true
	_on_comp_destroyed(best_zone, best, true)
	return true


## Krit-Wurf für eine Zone (bei Schaden an der Struktur oder Trefferwurf 2).
func roll_crits(zone: String, rng: RandomNumberGenerator = null) -> void:
	if rng != null:
		_rng = rng
	if zones[zone]["destroyed"]:
		return
	var roll := _rng.randi_range(1, Defs.DIE)
	var n := Defs.crit_count(roll)
	if n == 0:
		return
	if vehicle:
		# Seit 3.0.0: Rotor und Infanterietrupp haben keine Krit-Tabelle
		if not Defs.VCRIT.has(zone):
			return
		for i in mini(n, 2):
			if not is_out():
				_vehicle_crit(zone)
		return
	if n >= 3:
		var c := _rng.randi_range(1, Defs.DIE)
		var ok := c >= Defs.CRIT_CONFIRM
		events.append({"type": "crit_confirm", "zone": zone, "roll": c, "ok": ok})
		if not ok:
			n = 2
	if n >= 3 and zone in ["LA", "RA", "LB", "RB", "KO"]:
		events.append({"type": "blown_off", "zone": zone})
		_destroy_zone(zone)
		return
	for i in n:
		if zones[zone]["destroyed"]:
			return
		_crit_one(zone)


func _crit_one(zone: String) -> void:
	var candidates: Array = []
	var total := 0
	for c in zones[zone]["comps"]:
		if c["destroyed"]:
			continue
		var w: int = Defs.COMPONENTS[c["id"]]["slots"]
		candidates.append([c, w])
		total += w
	if total == 0:
		return
	var r := _rng.randi_range(1, total)
	for pair in candidates:
		r -= pair[1]
		if r <= 0:
			_hit_comp(zone, pair[0])
			return


func _hit_comp(zone: String, c: Dictionary) -> void:
	var def: Dictionary = Defs.COMPONENTS[c["id"]]
	c["hits"] += 1
	var destroyed: bool = c["hits"] >= def["hits"]
	events.append({"type": "crit", "zone": zone, "comp": c["id"], "hits": c["hits"], "destroyed": destroyed})
	if destroyed:
		c["destroyed"] = true
		_on_comp_destroyed(zone, c, true)
	if c["id"] == "gyro" and destroyed:
		events.append({"type": "auto_fall", "why": "Gyroskop zerstört"})
	elif c["id"] in ["gyro", "hip", "upper_leg", "lower_leg", "foot"]:
		events.append({"type": "fall_check", "why": def["name"] + " getroffen"})


func _on_comp_destroyed(zone: String, c: Dictionary, by_crit: bool) -> void:
	var def: Dictionary = Defs.COMPONENTS[c["id"]]
	if def.get("ammo", false):
		var left: int = c["shots"]
		c["shots"] = 0
		if by_crit and left > 0:
			var dmg: int = left * def["shot_damage"]
			events.append({"type": "ammo_explosion", "zone": zone, "damage": dmg})
			apply_damage(zone, dmg, _rng, true, true)
	if c["id"] == "cockpit":
		events.append({"type": "cockpit_destroyed"})


func _destroy_zone(zone: String) -> void:
	var z: Dictionary = zones[zone]
	if z["destroyed"]:
		return
	z["destroyed"] = true
	z["armor"] = 0
	z["rear"] = 0
	z["structure"] = 0
	events.append({"type": "zone_destroyed", "zone": zone})
	for c in z["comps"]:
		if not c["destroyed"]:
			c["destroyed"] = true
			_on_comp_destroyed(zone, c, false)
	if zone == "LT":
		_destroy_zone("LA")
	elif zone == "RT":
		_destroy_zone("RA")
	elif zone == "LB" or zone == "RB":
		events.append({"type": "auto_fall", "why": Defs.ZONE_NAMES[zone] + " zerstört"})


# --- Zustand zwischen Gefechten (Karriere) ------------------------------------

## Dauerhafter Zustand: Schaden, Munition. Alles andere (Hitze, Position, Liegen) gilt nur im Gefecht.
## Umgebauter Mech (seit 1.0.0): Bestückung und Panzerungshöchstwerte weichen von der Vorlage ab
var custom := false


## Bestückung nach Zonen (Komponenten-IDs, "@R" = Heck) und Panzerungshöchstwerte [vorn, hinten]
func layout() -> Dictionary:
	var lay := {}
	for z in zones:
		var ids: Array = []
		for c in zones[z]["comps"]:
			ids.append(c["id"] + ("@R" if c.get("rear", false) else ""))
		lay[z] = ids
	return lay


func armor_maxes() -> Dictionary:
	var out := {}
	for z in zones:
		out[z] = [zones[z]["armor_max"], zones[z]["rear_max"]]
	return out


## Eigene Bestückung übernehmen; vorhandene Zustände bleiben, neue Teile sind heil
func apply_layout(lay: Dictionary, maxes: Dictionary) -> void:
	custom = true
	for z in zones:
		var comps: Array = []
		for craw in lay[z]:
			var c: String = craw
			var rear := c.ends_with("@R")
			if rear:
				c = c.trim_suffix("@R")
			var entry := {"id": c, "hits": 0, "destroyed": false, "shots": 0, "rear": rear}
			if Defs.COMPONENTS[c].get("ammo", false):
				entry["shots"] = Defs.COMPONENTS[c]["shots"]
			comps.append(entry)
		zones[z]["comps"] = comps
		if maxes.has(z):
			zones[z]["armor_max"] = int(maxes[z][0])
			zones[z]["rear_max"] = int(maxes[z][1])


func to_state() -> Dictionary:
	var zs := {}
	for z in zones:
		var zd: Dictionary = zones[z]
		var cs: Array = []
		for c in zd["comps"]:
			var part := [c["hits"], c["destroyed"], c["shots"]]
			if c.has("quality"):
				part.append(c.quality)
			cs.append(part)
		zs[z] = {"armor": zd["armor"], "rear": zd["rear"], "structure": zd["structure"], "destroyed": zd["destroyed"],
			"comps": cs}
	var st := {"id": id, "zones": zs}
	if custom:
		st["layout"] = layout()
		st["armor_max"] = armor_maxes()
	return st


static func from_state(st: Dictionary) -> Mech:
	var m := Mech.create(st["id"])
	if st.has("layout"):
		m.apply_layout(st["layout"], st.get("armor_max", {}))
	var zs: Dictionary = st["zones"]
	for z in m.zones:
		var zd: Dictionary = m.zones[z]
		var src: Dictionary = zs[z]
		zd["armor"] = int(src["armor"])
		zd["rear"] = int(src["rear"])
		zd["structure"] = int(src["structure"])
		zd["destroyed"] = bool(src["destroyed"])
		var cs: Array = src["comps"]
		for i in mini(cs.size(), (zd["comps"] as Array).size()):
			var c: Dictionary = zd["comps"][i]
			c["hits"] = int(cs[i][0])
			c["destroyed"] = bool(cs[i][1])
			c["shots"] = int(cs[i][2])
			if cs[i].size() > 3:
				c.quality = cs[i][3]
	return m


## Vor einem Gefecht: alles zurücksetzen, was nur im Gefecht gilt.
func reset_for_battle() -> void:
	heat = 0
	prone = false
	shutdown = false
	unconscious = false
	unconscious_rounds = 0
	knocked_out = false
	twist = 0
	events.clear()
	move_mode = Defs.Move.STAND
	hexes_moved = 0
	has_moved = false
	last_mode = Defs.Move.STAND
	last_hexes = 0
	declared = false
	heat_gen = 0
	damage_phase = 0
	pending_psr.clear()
	auto_fall = ""
	fired_zones.clear()
	fx.clear()
	fx_next.clear()


## Anteil der heilen Panzerung und Struktur (0..1)
func condition() -> float:
	var have := 0
	var full := 0
	for z in zones:
		var zd: Dictionary = zones[z]
		have += zd["armor"] + zd["rear"] + zd["structure"]
		full += zd["armor_max"] + zd["rear_max"] + zd["structure_max"]
	return float(have) / maxf(1.0, full)


## Gegner vorbeschädigen: Anteil der Panzerung zufällig entfernen (ohne Kritwürfe)
func predamage(rng: RandomNumberGenerator, fraction: float) -> void:
	var total := 0
	for z in zones:
		total += zones[z]["armor"] + zones[z]["rear"]
	var left := int(total * fraction)
	var guard := 0
	while left > 0 and guard < 500:
		guard += 1
		var z: String = zones.keys()[rng.randi_range(0, zones.size() - 1)]
		var key := "rear" if z in Defs.REAR_ZONES and rng.randf() < 0.25 else "armor"
		var take := mini(zones[z][key], mini(left, rng.randi_range(2, 6)))
		zones[z][key] -= take
		left -= take


## Munition einer Waffe auf n Schuss begrenzen (Vorgabe für Gefechte)
func limit_ammo(weapon_id: String, n: int) -> void:
	weapon_id = ammo_pool(weapon_id)
	for z in zones:
		for c in zones[z]["comps"]:
			if Defs.COMPONENTS[c["id"]].get("for", "") == weapon_id:
				var k := mini(c["shots"], n)
				c["shots"] = k
				n -= k


# --- Fahrzeuge (seit 1.3.0) -------------------------------------------------

## Schaden an einem Fahrzeug: Panzerung, dann Struktur. Zerstörte Zone (außer Turm) = Fahrzeug zerstört,
## der Rest verfällt. Schaden an der Struktur: Krit-Wurf.
func _vehicle_damage(zone: String, amount: int) -> void:
	var z: Dictionary = zones[zone]
	damage_phase += amount
	var a := mini(z["armor"], amount)
	z["armor"] -= a
	var rem := amount - a
	if rem <= 0:
		return
	var s := mini(z["structure"], rem)
	z["structure"] -= s
	if z["structure"] <= 0:
		_destroy_zone(zone)
		if zone == "TU":
			events.append({"type": "vcrit", "zone": zone, "text": "Turm abgeschossen"})
	else:
		roll_crits(zone)


## Krit-Tabelle für Fahrzeuge (Brettspiel, je Zone; Gewichte wie 2W6 auf 6–12)
func _vehicle_crit(zone: String) -> void:
	var table: Array = Defs.VCRIT[zone]
	var total := 0
	for e in table:
		total += int(e[1])
	var r := _rng.randi_range(1, total)
	var kind := ""
	for e in table:
		r -= int(e[1])
		if r <= 0:
			kind = e[0]
			break
	var text := ""
	match kind:
		"driver":
			cruise_loss += 1
			text = "Fahrer verletzt: −1 BP"
		"commander":
			commander_hit = true
			text = "Kommandant getroffen: Zielwerte +%d" % Defs.STEP
		"sensors":
			sensor_hits += 1
			text = "Sensoren getroffen: Zielwerte +%d" % Defs.STEP
		"stabilizer":
			stabilizer[zone] = true
			text = "Stabilisator %s: Waffen dort +%d" % [Defs.ZONE_NAMES[zone], Defs.STEP]
		"weapon_jam":
			var ws := _zone_weapons(zone)
			if not ws.is_empty():
				fx_next["jam"] = ws[_rng.randi_range(0, ws.size() - 1)]["id"]
				text = "Waffe klemmt: %s feuert nächste Runde nicht" % Defs.COMPONENTS[fx_next["jam"]]["name"]
			else:
				text = "Waffenhalterung getroffen, ohne Folgen"
		"weapon":
			var ws2 := _zone_weapons(zone)
			if not ws2.is_empty():
				var c: Dictionary = ws2[_rng.randi_range(0, ws2.size() - 1)]
				c["destroyed"] = true
				c["hits"] = 1
				text = "%s zerstört" % Defs.COMPONENTS[c["id"]]["name"]
			else:
				text = "Waffenhalterung getroffen, ohne Folgen"
		"crew_stunned":
			crew_stunned = 2
			text = "Besatzung betäubt: nächste Runde keine Bewegung, kein Feuer"
		"crew_killed":
			crew_dead = true
			text = "Besatzung getötet"
		"engine":
			engine_hit = true
			text = "Motor getroffen: bewegungsunfähig"
		"fuel":
			v_destroyed = true
			text = "Treibstofftank explodiert"
		"ammo":
			var any := false
			for z in zones:
				for c in zones[z]["comps"]:
					if Defs.COMPONENTS[c["id"]].get("ammo", false) and not c["destroyed"] and int(c["shots"]) > 0:
						any = true
			if any:
				v_destroyed = true
				text = "Munition explodiert"
			else:
				text = "Munitionslager getroffen, aber leer"
		"turret_jam":
			turret_locked = true
			text = "Turm blockiert: feuert nur nach vorn"
		"turret_off":
			if zones.has("TU") and not zones["TU"]["destroyed"]:
				_destroy_zone("TU")
				text = "Turm abgerissen"
			else:
				text = "ohne Folgen"
		_:
			text = "Laderaum getroffen, ohne Folgen"
	events.append({"type": "vcrit", "zone": zone, "text": text})


func _zone_weapons(zone: String) -> Array:
	var out: Array = []
	for c in zones[zone]["comps"]:
		if not c["destroyed"] and Defs.COMPONENTS[c["id"]].get("weapon", false):
			out.append(c)
	return out


## Antriebsschaden (Trefferzone mit †): W20 + Zuschläge (Seite +4, Heck +2, Räder +4, Schweber +6)
## ≤ 6 nichts, 7–12 leicht (ohne Folgen), 13–17 −1 BP, 18–19 halbe BP, ab 20 bewegungsunfähig
func motive_hit(rng: RandomNumberGenerator, side_mod: int) -> String:
	var mod: int = side_mod + int({"wheeled": 2 * Defs.STEP, "hover": 3 * Defs.STEP}.get(motive, 0))
	var r := rng.randi_range(1, Defs.DIE)
	var tot: int = r + mod
	var text := ""
	if tot <= 6:
		text = "kein Antriebsschaden"
	elif tot <= 12:
		text = "leichter Antriebsschaden, ohne Folgen"
	elif tot <= 17:
		cruise_loss += 1
		text = "Antrieb beschädigt: −1 BP"
	elif tot <= 19:
		motive_half = true
		text = "schwerer Antriebsschaden: halbe BP"
	else:
		cruise_loss = base_walk
		text = "Antrieb zerstört: bewegungsunfähig"
	return "Antriebswurf %d%+d = %d: %s" % [r, mod, tot, text]


func vehicle_status() -> String:
	var st: Array = ["Antrieb: %s" % Defs.MOTIVE_NAMES.get(motive, motive)]
	if infantry:
		st.append("%d Soldaten" % troopers())
	if is_vtol():
		st.append("fliegt (Zielwert gegen ihn +%d)" % Defs.VTOL_MOD)
	if engine_hit:
		st.append("Motor getroffen")
	if cruise_loss > 0:
		st.append("−%d BP" % cruise_loss)
	if motive_half:
		st.append("halbe BP")
	if turret_locked:
		st.append("Turm blockiert")
	if crew_stunned > 0:
		st.append("Besatzung betäubt")
	if sensor_hits > 0 or commander_hit:
		st.append("Zielwerte +%d" % (sensor_hits * Defs.STEP + (Defs.STEP if commander_hit else 0)))
	return " · ".join(st)


# --- Anzeige ----------------------------------------------------------------

func zone_report(zone: String) -> String:
	var z: Dictionary = zones[zone]
	var lines: Array = []
	lines.append("%s" % Defs.ZONE_NAMES[zone])
	if z["destroyed"]:
		lines.append("ZERSTÖRT")
	else:
		lines.append("Panzerung %d/%d · Struktur %d/%d" % [z["armor"], z["armor_max"], z["structure"], z["structure_max"]])
		if z["rear_max"] > 0:
			lines.append("Heckpanzerung %d/%d" % [z["rear"], z["rear_max"]])
	lines.append("")
	if (z["comps"] as Array).is_empty():
		lines.append("(keine Komponenten)")
	for c in z["comps"]:
		var def: Dictionary = Defs.COMPONENTS[c["id"]]
		var state := "intakt"
		if c["destroyed"]:
			state = "zerstört"
		elif c["hits"] > 0:
			state = "%d/%d Treffer" % [c["hits"], def["hits"]]
		var extra := " (Heck)" if c["rear"] else ""
		if def.get("ammo", false):
			extra = " (%d Schuss)" % c["shots"]
		lines.append("• %s%s: %s" % [def["name"], extra, state])
	return "\n".join(lines)


## Kurzbeschreibung für das Auswahlmenü.
static func summary(template_id: String) -> Dictionary:
	var t: Dictionary = Defs.MECHS[template_id]
	var m := Mech.create(template_id)
	var weapons: Dictionary = {}
	var armor := 0
	for z in m.zones:
		armor += m.zones[z]["armor"] + m.zones[z]["rear"] + m.zones[z]["structure"]
		for c in m.zones[z]["comps"]:
			var d: Dictionary = Defs.COMPONENTS[c["id"]]
			if d.get("weapon", false):
				weapons[d["short"]] = weapons.get(d["short"], 0) + 1
	var wl: Array = []
	for k in weapons:
		wl.append(("%d× %s" % [weapons[k], k]) if weapons[k] > 1 else k)
	var jump := m.jump_mp()
	return {"short": t["short"],
		"name": t["name"], "class": t["class"], "tonnage": t["tonnage"],
		"move": ("%d/%d %s" % [m.walk_mp(), m.run_mp(), Defs.MOTIVE_NAMES.get(m.motive, "")]) if m.vehicle
			else "%d/%d/%s" % [m.walk_mp(), m.run_mp(), str(jump) if jump > 0 else "–"],
		"weapons": ", ".join(wl), "cooling": m.cooling(), "points": armor,
	}
