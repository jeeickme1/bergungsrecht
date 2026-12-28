class_name Combat
extends RefCounted
## Ein Gefecht nach dem Grundspiel von Classic BattleTech (Total Warfare auf der Hexkarte):
## zwei Teams mit je 1–4 Mechs, jedes Team vom Spieler oder von der KI gesteuert.
##
## Ablauf eines Zuges:
##   1. Initiative: jedes Team wirft einen W20 (Gleichstand: neu). Der Verlierer bewegt zuerst.
##   2. Bewegung: die Teams ziehen abwechselnd je eine Einheit (bei ungleicher Zahl mehrere).
##   3. Waffenangriffe: alle Einheiten erklären ihre Angriffe, dann wird alles gleichzeitig
##      abgehandelt (auch zerstörte Mechs schießen noch). Danach Pilotenproben.
##   4. Nahkampf: Faustschlag, Tritt, Stoßen gegen Mechs auf Nachbarfeldern, ebenfalls gleichzeitig.
##   5. Hitze: Hitze aus Bewegung, Waffen und Reaktorschäden, Kühlung, Abschalten, Munition.
##   6. Endphase: bewusstlose Piloten können aufwachen.
## Alle Würfe sind W20 gegen einen Zielwert (natürliche 20 gelingt, 1 misslingt). Regeln und UI sind getrennt; die UI ruft die
## öffentlichen Aktionen auf, KI-Einheiten handeln danach automatisch (_advance).

signal changed

enum Phase { MOVEMENT, WEAPONS, PHYSICAL, OVER }
const PHASE_NAMES := ["Bewegung", "Waffenangriffe", "Nahkampf", "Gefecht beendet"]

const M := Defs.Move
const S := HexMap.Side

var rng := RandomNumberGenerator.new()
var map: HexMap
## alle Mechs beider Teams (Mech)
var units: Array = []
## Team 0/1 wird vom Spieler gesteuert (true) oder von der KI (false)
var human := [true, false]
var turn := 0
var phase := Phase.MOVEMENT
## Feste UID-Reihenfolge je Runde. Die drei alten Arrays werden nur für laufende
## Runden aus Spielständen bis 3.15.1 gelesen.
var turn_order: Array = []
var unit_rolls := {}
var init_rolls := [0, 0]
var init_dice := [0, 0]
var init_mods := [0, 0]
## Seit 3.12.0: fester Initiativebonus je Team (Ehrenbaum „Lagebild“, „Gefechtsführung“)
var init_bonus := [0, 0]
var init_loser := 0
## Reihenfolge der Bewegung: Team je Bewegungsschritt
var move_sequence: Array = []
var move_slot := 0
## Bewegliche Teilmenge von turn_order, vor 3.15.2 nur bereits ausgeführte Züge.
var slot_uids: Array = []
## erklärte Angriffe der laufenden Phase
var declarations: Array = []
var log_lines: Array = []
## Gewinner: -2 läuft noch, 0/1 Team, -1 unentschieden
var result := -2
var result_text := ""
## Protokollzeilen seit der letzten Eingabe, und ob dabei Angriffe abgehandelt wurden
var report_start := 0
var resolved_since_input := false
## Seit 3.0.2: Neuer Zug beginnt, ein KI-Gegner zöge zuerst, aber der Bericht ist noch offen.
## Die Gegnerbewegung wartet, bis die Oberfläche release_hold() ruft.
var hold_for_report := false
## Seit 3.2.0: Ereignisse für die grafische Wiedergabe (Schüsse, Schaden, Stürze, Ausfälle).
## Die Oberfläche holt sie mit take_anim() ab. Einträge: {"k": "shot"|"melee"|"dmg"|"fall"|"out", ...}
var anim: Array = []
var record_volley := false
var _shock := {}
## Seit 3.4.0: erlittener Schaden je Team (Chronik der Karriere)
var dmg_taken := [0, 0]
## Zuglimit (0 = keins), nur für Simulationen: danach endet das Gefecht unentschieden
var max_turns := 0
## Umgebung der Karte (Defs.ENV)
var env := "normal"
## Aktionskarten: uid -> Deck (nur Einheiten des Spielers in der Karriere)
var decks: Dictionary = {}
## Handkarten je Runde ohne Taktik-Bonus (seit 2.0.0 einstellbar, opts "draw")
var draw_base := 2
## Pilotenprobe ab psr_base + Tonnage ÷ 5 Schaden in einer Phase (seit 2.1.0)
const PSR_BASE := 15
var psr_base := PSR_BASE
## Wer wen ausgeschaltet hat: {Opfer-uid: Schützen-uid oder -1} (für die Erfahrung der Piloten)
var kill_by: Dictionary = {}
## Angreifer der gerade abgehandelten Attacke
var _cur_attacker := -1
## Boss: reicht es, ihn auszuschalten (uid, -1 = kein Boss), seine Karten und ihr Zustand
var boss_uid := -1
var boss_name := ""
var boss_cards: Array = []
var _boss_cond := 1.0
var _sharpshooter_used := false
## Verletzungen, die nach dem Kampf dazukommen (Adrenalin): uid -> Anzahl
var post_injuries: Dictionary = {}
## Text der letzten Karte mit Zusatzinformation (Funk abhören) für die Oberfläche
var last_card_info := ""
## Teamnamen und Kürzel (Defs.team_names), gesetzt beim Aufbau
var team_names: Array = ["Lanze A", "Lanze B"]
var team_short: Array = ["A", "B"]
## Runden ohne Waffenfeuer in Folge: die KI rückt dann entschlossener vor (kein ewiges Belauern)
var quiet_turns := 0
## Runden in Folge ohne Veränderung auf dem Schlachtfeld (Abbruch ab Defs.STALE_ROUNDS)
var stale_rounds := 0
var stalemate := false
## Team, das sich zurückgezogen hat (-1 = keines)
var retreated := -1
## Zu jeder Protokollzeile die uid der handelnden Einheit (-1 = allgemein)
var log_owner: Array = []
## Seit 2.0.1: Zeilen gehören dieser Einheit (Pilotenprobe, die ein Treffer ausgelöst hat)
var _owner_force := -1
## Reihenfolge, in der die Einheiten in diesem (und im vorigen) Zug aktiviert wurden
var activation: Array = []
var prev_activation: Array = []
## Seit 2.5.0: Auftragsart. "" = alle Gegner ausschalten, "assassinate" = Attentat (target_uid),
## "recon" = Aufklärung (objectives anfahren, dann über den eigenen Kartenrand), "hold" = Stellung halten
# UID je Pilot. Snapshot sichert die Beiträge auch mitten im Einsatz.
var engaged := {}
var mission_credit := {}
var first_contact := 0
var salvage_allowed := false
var salvage_window := false
var card_seen := {}
var hold_by := -1
var mission := ""
var target_uid := -1
var objectives: Array = []
var rescue_uid := -1
var convoy_leg := 0
var convoy_hits := 0
var occupied_rounds := 0
var hold_area: Array = []
var hold_turns := 0
## Gegner, die erst später kommen: [[Zug, Mech]]
var reserves: Array = []
var mission_failed := false
## Gebäude: Festigkeit zu Beginn der Phase (für Abfangen und Einsturz) und gesammelter Schaden der Phase
var _cf_phase := PackedInt32Array()
var _bld_pending := {}
var prev_init_loser := 0
var prev_turn_order: Array = []
var _last_field := ""
## Seit 3.7.0: Zwangsrückzug nach Total Warfare je Team (nur KI-Teams), Einheiten, die schon zu Beginn
## kampfunfähig waren (vorbeschädigt), sind ausgenommen
var withdraw := [false, false]
var _cripple_exempt: Dictionary = {}
## Seit 3.7.0: so oft darf der Spieler in diesem Gefecht die eigene Bewegung zurücknehmen (Ehrenhalle)
var undo_left := 0
## Seit 3.10.0: gezielte Schüsse: Schützen-uid → {"t": Ziel-uid, "zone": Zone}
var aims: Dictionary = {}
## Seit 3.9.0: Ankündigung der Erzfeinde (steht zu Beginn im Protokoll)
var rival_intro: Array = []
## Seit 3.7.0: Funksprüche je Einheit seit der letzten Ausgabe: uid → [Vorrang, Art, Zusatz]
var _radio_ev: Dictionary = {}


## team_skills: je Team [Schütze, Steuern] in W20-Punkten; leer = Standardpiloten (Regulär 3/5)
func setup(seed_value: int, team_a: Array, team_b: Array, human_flags := [true, false], team_skills: Array = [], env_id := "normal") -> void:
	var lists := [[], []]
	for team in 2:
		for id in (team_a if team == 0 else team_b):
			var m := Mech.create(id)
			if team_skills.size() > team:
				m.gunnery = team_skills[team][0]
				m.piloting = team_skills[team][1]
			lists[team].append(m)
	setup_custom(seed_value, lists[0], lists[1], human_flags, {"env": env_id})


## Seit 2.1.0: Schadensschwelle der Pilotenprobe nach Mechgröße: Basis + Tonnage ÷ 5 (abgerundet).
## Basis 15 → Locust 19, Phoenix Hawk 24, Atlas 35. In der Karriere einstellbar.
func psr_threshold(m: Mech) -> int:
	return psr_base + int(m.tonnage) / 5


## Gefecht mit fertigen Mechs (Karriere: beschädigt, eigene Piloten).
## opts: map_seed (int), map ("spaceport" = feste Karte des ersten Kampfes), positions ([[Vector2i…], [Vector2i…]]),
##       boss (Index in Team 1), boss_name, boss_cards (Array), decks ({Index in Team 0: [Karten-IDs]})
func setup_custom(seed_value: int, mechs_a: Array, mechs_b: Array, human_flags := [true, false], opts: Dictionary = {}) -> void:
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	human = human_flags.duplicate()
	var tn := Defs.team_names(human)
	team_names = [tn[0][0], tn[1][0]]
	team_short = [tn[0][1], tn[1][1]]
	map = HexMap.new()
	units.clear()
	decks.clear()
	kill_by.clear()
	engaged.clear()
	mission_credit.clear()
	first_contact = 0
	salvage_allowed = opts.get("salvage_allowed", false)
	salvage_window = false
	card_seen.clear()
	hold_by = -1
	post_injuries.clear()
	boss_uid = -1
	boss_cards = opts.get("boss_cards", []).duplicate()
	boss_name = opts.get("boss_name", "")
	env = opts.get("env", "normal")
	draw_base = int(opts.get("draw", 2))
	var ib = opts.get("init_bonus", [0, 0])
	init_bonus = (ib as Array).duplicate() if ib is Array else [int(ib), 0]
	psr_base = int(opts.get("psr_base", PSR_BASE))
	if not Defs.ENV.has(env):
		env = "normal"
	var ed: Dictionary = Defs.ENV[env]
	map.woods_factor = ed.get("woods", 1.0)
	map.water_factor = ed.get("water", 1.0)
	map.mud = ed.get("mud", 0)
	map.mountains = ed.get("mountains", false)
	map.city = ed.get("city", false)
	mission = opts.get("mission", "")
	target_uid = -1
	objectives = []
	rescue_uid = -1
	convoy_leg = 0
	convoy_hits = 0
	occupied_rounds = 0
	hold_area = []
	hold_turns = 0
	reserves = []
	mission_failed = false
	_bld_pending = {}
	var wd = opts.get("withdraw", [false, false])
	withdraw = (wd as Array).duplicate() if wd is Array else [false, bool(wd)]
	undo_left = int(opts.get("undo", 0))
	_cripple_exempt = {}
	_radio_ev = {}
	var reserve: Dictionary = opts.get("reserve", {})
	var positions: Array = opts.get("positions", [])
	var keep: Array = []
	var uid := 0
	for team in 2:
		var list: Array = mechs_a if team == 0 else mechs_b
		for i in list.size():
			var m: Mech = list[i]
			m.reset_for_battle()
			uid += 1
			m.uid = uid
			m.team = team
			m.label = "%s%d %s" % [team_short[team], i + 1, m.short_name]
			if positions.size() > team and (positions[team] as Array).size() > i:
				m.pos = positions[team][i]
			else:
				m.pos = Defs.start_pos(team, i, map.width, map.height)
			m.facing = 0 if team == 0 else 3
			for z in m.zones:
				m.zones[z].erase("breached")
			if team == 1 and reserve.has(i):
				reserves.append([int(reserve[i]), m])
				if m.crippled() != "":
					_cripple_exempt[m.uid] = true
				continue
			keep.append(m.pos)
			units.append(m)
			if team == 1 and opts.get("boss", -1) == i:
				boss_uid = m.uid
			if team == 1 and opts.get("target", -1) == i:
				target_uid = m.uid
			if team == 1 and opts.get("nemesis", -1) == i:
				m.set_meta("nemesis", true)
			# Seit 3.9.0: Erzfeind aus der Karriere (eigener Funk mit „«“, roter Ring auf der Karte)
			if team == 1 and opts.get("rivals", {}).has(i):
				var rv: Dictionary = opts["rivals"][i]
				m.set_meta("rival", str(rv["id"]))
				m.set_meta("radio", str(rv["callsign"]))
				rival_intro.append("☠ ERZFEIND: %s „%s“ im %s (%s). %s" % [rv["name"], rv["callsign"], m.name,
					"zum %d. Mal" % (int(rv["meet"]) + 1) if int(rv.get("meet", 0)) > 0 else "eine alte Rechnung", rv.get("taunt", "")])
			if m.crippled() != "":
				_cripple_exempt[m.uid] = true
			if team == 0 and opts.get("decks", {}).has(i):
				decks[m.uid] = Deck.new(opts["decks"][i], rng)
	if opts.get("map", "") == "spaceport":
		map.preset_spaceport()
	else:
		var mrng := RandomNumberGenerator.new()
		if opts.has("map_seed"):
			mrng.seed = opts["map_seed"]
		else:
			mrng.seed = rng.randi()
		map.generate(mrng, keep)
		# Seit 3.9.0: Wind für Feuer und Rauch (nach der Karte gezogen, die Karte bleibt gleich)
		map.wind = mrng.randi_range(0, 5)
	var boss := unit(boss_uid)
	if boss != null:
		_boss_cond = boss.condition()
	for o in opts.get("objectives", []):
		objectives.append({"pos": o, "done": false})
	if opts.has("hold"):
		var hc: Vector2i = opts["hold"]["center"]
		hold_area = [hc]
		for d in 6:
			hold_area.append(HexMap.neighbor(hc, d))
		hold_turns = int(opts["hold"]["turns"])
	_cf_phase = map.cf.duplicate()
	_log("Gefecht: %s gegen %s." % [_team_list(0), _team_list(1)])
	if env != "normal":
		_log("Umgebung: " + Defs.env_text(env))
	if mission != "":
		_log(mission_text())
	_start_turn()
	_advance()
	changed.emit()


func _team_list(team: int) -> String:
	var names: Array = []
	for m in team_units(team):
		names.append((m as Mech).short_name)
	return "%s (%s)" % [team_names[team], ", ".join(names)]


# =====================================================================
# Abfragen
# =====================================================================

## Höhe für die Sichtlinie: Mech 1 (zwei Stufen hoch), Fahrzeug 0 (eine Stufe)
## Höhe über dem Boden für die Sicht: stehender Mech 1 (zwei Stufen hoch), Fahrzeug und liegender Mech 0
## (eine Stufe hoch, Total Warfare: Unit Heights Table)
static func uh(m: Mech) -> int:
	if m.is_vtol():
		return Defs.VTOL_SIGHT
	return 0 if m.vehicle or m.prone else 1


# --- Gebäude und Aufträge (seit 2.5.0) ---------------------------------------

## Steht im Erdgeschoss eines Gebäudes (Fahrzeuge kommen nicht hinein)
func in_building(m: Mech) -> bool:
	return (not m.vehicle or m.infantry) and map.is_building(m.pos)


## Wie viel ein Gebäude je Treffer abfängt: Festigkeit zu Beginn der Phase ÷ 10, aufgerundet
func building_absorb(p: Vector2i) -> int:
	var i := map.idx(p)
	var base: int = map.cf[i]
	if i < _cf_phase.size():
		base = maxi(base, _cf_phase[i])
	return ceili(base / 10.0)


const MISSION_NAMES := {"escort": "Geleit", "evac": "Evakuierung", "sabotage": "Sabotage", "defense": "Basisverteidigung", "assassinate": "Attentat", "recon": "Aufklärung", "hold": "Stellung halten"}


## Kurzer Stand des Auftrags für Kopfzeile und Protokoll ("" ohne Sonderauftrag)
func mission_text() -> String:
	if Act3.BRIEF.has(mission):
		return Act3.BRIEF[mission]
	match mission:
		"assassinate":
			var t := unit(target_uid)
			if t == null:
				return "Attentat: Ziel nicht auf der Karte."
			return "Attentat: %s ausschalten, dann ziehen die übrigen Gegner ab." % t.label
		"recon":
			var n := 0
			for o in objectives:
				if o["done"]:
					n += 1
			if n < objectives.size():
				return "Aufklärung: %d von %d Feldern erkundet. Ein markiertes Feld gilt als erkundet, wenn eine eigene Einheit darauf oder daneben ihre Bewegung beendet." % [n, objectives.size()]
			return "Aufklärung: alle Felder erkundet. Jetzt eine Einheit an den unteren Kartenrand bringen, dann zieht die Lanze mit den Daten ab."
		"hold":
			var t := "Stellung halten: Runde %d von %d. Am Ende von Runde %d muss eine eigene Einheit im gelben Gebiet stehen." % [maxi(1, turn), hold_turns, hold_turns]
			if not reserves.is_empty():
				t += " Gegnerische Verstärkung kommt in Runde %d." % int(reserves[0][0])
			return t
	return ""


## Kurzfassung für die Kopfzeile
func mission_short() -> String:
	match mission:
		"escort":
			return "Geleit %d/4 · Abstand ≤ 2 · Schäden %d/2" % [convoy_leg, convoy_hits]
		"evac":
			if rescue_uid >= 0:
				return "%s · Verletzte zum unteren Rand bringen" % unit(rescue_uid).label
			return "Evakuierung · Verletzte am Kreuz abholen"
		"sabotage":
			return "Sender %d/2 · Auf oder neben den Zielen halten" % objectives.filter(func(o): return o.done).size()
		"defense":
			return "Voss · Besetzung %d/2 · Lehnert ausschalten" % occupied_rounds
		"assassinate":
			var t := unit(target_uid)
			return "Attentat: Ziel %s (rotes Fadenkreuz)" % (t.label if t != null else "?")
		"recon":
			var n := 0
			for o in objectives:
				if o["done"]:
					n += 1
			if n < objectives.size():
				return "Aufklärung: %d/%d Felder erkundet (◇ anfahren, darauf oder daneben halten)" % [n, objectives.size()]
			return "Aufklärung: alle Felder erkundet, jetzt an den unteren Kartenrand"
		"hold":
			var inside := false
			for u in team_units(0, true):
				if hold_area.has((u as Mech).pos):
					inside = true
			return "Halten: Runde %d/%d, eigene Einheit im gelben Gebiet: %s" % [maxi(1, turn), hold_turns, "ja" if inside else "nein"]
	return ""


func _finish_objective(won: bool, text: String) -> void:
	if result != -2:
		return
	result = 0 if won else 1
	phase = Phase.OVER
	mission_failed = not won
	result_text = text
	_log("═══ %s ═══" % text)


func _field_action(m: Mech) -> void:
	if m.team != 0 or m.is_out() or objectives.is_empty() or result != -2:
		return
	if mission == "sabotage":
		for o in objectives:
			if not o.done and HexMap.distance(m.pos, o.pos) <= 1:
				o.done = true
				mission_credit[m.uid] = true
				_log("%s sprengt einen Sender." % m.label)
		if objectives.all(func(o): return o.done):
			_finish_objective(true, "Beide Sender zerstört. Die Lanze zieht ab.")
	elif mission == "evac":
		if rescue_uid < 0 and HexMap.distance(m.pos, objectives[0].pos) <= 1:
			rescue_uid = m.uid
			objectives[0].done = true
			mission_credit[m.uid] = true
			_log("%s nimmt die Verletzten auf." % m.label)
		if rescue_uid == m.uid and m.pos.y == map.height - 1:
			_finish_objective(true, "Die Verletzten sind in Sicherheit.")


func _contract_round() -> void:
	if result != -2 or mission not in ["defense", "escort"]:
		return
	var friends := team_units(0, true)
	var foes := team_units(1, true)
	if friends.is_empty() or foes.is_empty():
		return
	if mission == "defense":
		var guarded := friends.any(func(u): return hold_area.has(u.pos))
		var invaded := foes.any(func(u): return hold_area.has(u.pos))
		occupied_rounds = occupied_rounds + 1 if invaded and not guarded else 0
		if occupied_rounds == 1:
			_log("Alarm! Die Werkstatt muss bis zum nächsten Rundenende befreit werden.")
		if occupied_rounds >= 2:
			_finish_objective(false, "Haus Kurita hat die Werkstatt besetzt.")
	elif convoy_leg < objectives.size():
		var marker: Dictionary = objectives[convoy_leg]
		for guard in friends:
			if HexMap.distance(guard.pos, marker.pos) <= 2:
				mission_credit[guard.uid] = true
				marker.done = true
				convoy_leg += 1
				_log("%s sichert den Konvoi · Etappe %d." % [guard.label, convoy_leg])
				if convoy_leg == objectives.size():
					_finish_objective(true, "Der Konvoi hat den Pass erreicht.")
				return
		if foes.any(func(u): return HexMap.distance(u.pos, marker.pos) <= 1):
			convoy_hits += 1
			_log("Der ungeschützte Transporter wurde getroffen.")
			if convoy_hits >= 2:
				_finish_objective(false, "Der Konvoi ist verloren.")


func _recon_check(m: Mech) -> void:
	if mission != "recon" or m.team != 0 or m.is_out():
		return
	for o in objectives:
		if not o["done"] and HexMap.distance(m.pos, o["pos"]) <= 1:
			o["done"] = true
			mission_credit[m.uid] = true
			_log("%s erkundet ein markiertes Feld (%s)." % [m.label, map.describe(o["pos"])])
	var all_done := true
	for o in objectives:
		if not o["done"]:
			all_done = false
	if all_done and m.pos.y == map.height - 1 and result == -2:
		mission_credit[m.uid] = true
		result = 0
		result_text = "Aufklärung abgeschlossen: %s bringt die Daten über den Kartenrand, die Lanze zieht ab." % m.label
		phase = Phase.OVER
		_log("═══ %s ═══" % result_text)


## Verstärkung betritt die Karte am gegnerischen Rand (freies, befahrbares Feld nahe der Startspalte)
func _arrive_reserves() -> void:
	var left: Array = []
	for rv in reserves:
		if int(rv[0]) > turn:
			left.append(rv)
			continue
		var m: Mech = rv[1]
		var want := Defs.start_pos(m.team, units.filter(func(u): return (u as Mech).team == m.team).size(), map.width, map.height)
		var best := Vector2i(-1, -1)
		var bd := 999
		for y in [0, 1] if m.team == 1 else [map.height - 1, map.height - 2]:
			for x in map.width:
				var p := Vector2i(x, y)
				if unit_at(p) != null or map.is_building(p) or map.depth_at(p) >= 1:
					continue
				if m.vehicle and map.enter_cost(p, p, false, m.motive) < 0:
					continue
				var d := HexMap.distance(p, want)
				if d < bd:
					bd = d
					best = p
		if best.x < 0:
			left.append(rv)
			continue
		m.pos = best
		m.facing = 3 if m.team == 1 else 0
		units.append(m)
		_log("Verstärkung: %s betritt die Karte." % m.label)
	reserves = left


# --- Wasser (seit 2.3.0) ------------------------------------------------------

## Wassertiefe unter einem Mech (Fahrzeuge schwimmen oben: 0)
func water_depth(m: Mech) -> int:
	return 0 if m.vehicle else map.depth_at(m.pos)


## Ganz unter Wasser: ab Tiefe 2, liegend schon in Tiefe 1
func submerged(m: Mech) -> bool:
	var d := water_depth(m)
	return d >= 2 or (d >= 1 and m.prone)


## Liegt diese Zone unter Wasser? Untergetaucht alle, stehend in Tiefe 1 die Beine
func zone_underwater(m: Mech, z: String) -> bool:
	if submerged(m):
		return true
	return water_depth(m) >= 1 and z in ["LB", "RB"]


## Höhe, auf der der Mech steht (im Wasser auf dem Grund) – für den Nahkampf
func _mlvl(m: Mech) -> int:
	return map.lvl(m.pos) - water_depth(m)


func unit(uid: int) -> Mech:
	for u in units:
		if (u as Mech).uid == uid:
			return u
	return null


func unit_at(p: Vector2i) -> Mech:
	for u in units:
		var m: Mech = u
		if m.pos == p and not m.is_out():
			return m
	return null


func team_units(team: int, alive_only := false) -> Array:
	var out: Array = []
	for u in units:
		var m: Mech = u
		if m.team == team and (not alive_only or not m.is_out()):
			out.append(m)
	return out


func enemies_of(m: Mech) -> Array:
	return team_units(1 - m.team, true)


func is_over() -> bool:
	return result != -2


## In älteren Spielständen steht die Einheit erst nach ihrem Zug fest.
func _mark_slot(m: Mech) -> void:
	while slot_uids.size() <= move_slot:
		slot_uids.append(-1)
	slot_uids[move_slot] = m.uid


func mover_team() -> int:
	if phase != Phase.MOVEMENT or move_slot >= move_sequence.size():
		return -1
	return move_sequence[move_slot]


func can_move_now(m: Mech) -> bool:
	return phase == Phase.MOVEMENT and not is_over() and mover_team() == m.team and _move_eligible(m) \
		and (turn_order.is_empty() or slot_uids[move_slot] == m.uid) \
		and not m.has_moved


## Eigene Einheiten, die in der laufenden Phase noch eine Eingabe brauchen
func pending_human_units() -> Array:
	var out: Array = []
	if is_over():
		return out
	if phase in [Phase.WEAPONS, Phase.PHYSICAL] and not turn_order.is_empty():
		var next := next_declarer()
		if next != null and human[next.team]:
			out.append(next)
		return out
	for u in units:
		var m: Mech = u
		if not human[m.team]:
			continue
		match phase:
			Phase.MOVEMENT:
				if can_move_now(m):
					out.append(m)
			Phase.WEAPONS:
				if m.can_act() and not m.declared:
					out.append(m)
			Phase.PHYSICAL:
				if m.can_act() and not m.declared and not physical_options(m).is_empty():
					out.append(m)
	return out


func phase_text() -> String:
	if is_over():
		return "Gefecht beendet"
	var t := "Zug %d · %s" % [turn, PHASE_NAMES[phase]]
	if phase == Phase.MOVEMENT and mover_team() >= 0:
		t += " · %s zieht" % team_names[mover_team()]
	return t


## Seit 3.12.0: Initiativewert einer Einheit: Gewichtsklasse (leicht 3, mittel 2, schwer 1, überschwer 0;
## Fahrzeuge und VTOL 1, Infanterie 0), dazu der Pilot (Initiative 0–3) und das Merkmal „Blitzreflexe“ (+1)
const INIT_CLASS := [[35, 3], [55, 2], [75, 1], [999, 0]]


static func unit_init(m: Mech) -> int:
	var v := 0
	if m.infantry:
		v = 0
	elif m.vehicle:
		v = 1
	else:
		for c in INIT_CLASS:
			if m.tonnage <= int(c[0]):
				v = int(c[1])
				break
	v += int(m.get_meta("init_pilot", 0))
	if m.has_trait("blitz"):
		v += 1
	return v


## Kleine Summen legen zuerst fest. Ein unabhängiges Los entscheidet Gleichstände.
func _roll_order() -> void:
	turn_order = []
	unit_rolls = {}
	for u in units:
		var m: Mech = u
		if m.is_out():
			continue
		var die := _roll()
		var bonus := unit_init(m) + (int(init_bonus[m.team]) if m.team < init_bonus.size() else 0)
		unit_rolls[m.uid] = {"die": die, "bonus": bonus, "total": die + bonus, "tie": rng.randi()}
		turn_order.append(m.uid)
	turn_order.sort_custom(func(a, b):
		var x: Dictionary = unit_rolls[a]
		var y: Dictionary = unit_rolls[b]
		return x.total < y.total if x.total != y.total else x.tie < y.tie)
	_set_move_order()


func _set_move_order() -> void:
	move_sequence = []
	move_slot = 0
	slot_uids = []
	for uid in turn_order:
		var m := unit(uid)
		if _move_eligible(m):
			slot_uids.append(uid)
			move_sequence.append(m.team)
	init_loser = move_sequence.front() if not move_sequence.is_empty() else 0


func next_declarer() -> Mech:
	for uid in turn_order:
		var m := unit(uid)
		if m.declared or not m.can_act():
			continue
		if phase == Phase.PHYSICAL and physical_options(m).is_empty():
			continue
		return m
	return null


func initiative_line(m: Mech) -> String:
	var r: Dictionary = unit_rolls.get(m.uid, {})
	if r.is_empty():
		return m.label
	return "%s · %d %+d = %d" % [m.label, r.die, r.bonus, r.total]


## Nur für die laufende Runde eines älteren Spielstands.
func init_calc(team: int) -> String:
	if int(init_mods[team]) == 0:
		return "Wurf %d" % init_dice[team]
	return "Wurf %d %s %d = %d" % [init_dice[team], "+" if int(init_mods[team]) >= 0 else "−", absi(int(init_mods[team])), init_rolls[team]]


func initiative_text() -> String:
	var t := "Initiative · "
	if not turn_order.is_empty():
		t += " → ".join(turn_order.map(func(uid): return initiative_line(unit(uid))))
	else:
		t += "%s %s · %s %s" % [team_names[0], init_calc(0), team_names[1], init_calc(1)]
	if env != "normal":
		t += " · " + Defs.ENV[env]["name"]
	if map != null and map.any_fire():
		t += " · Feuer, Wind nach " + HexMap.DIR_NAMES[map.wind]
	return t


func report_lines() -> Array:
	return log_lines.slice(report_start)


## Neue Eingabe: Bericht ab hier sammeln
func begin_input() -> void:
	report_start = log_lines.size()
	resolved_since_input = false


# =====================================================================
# Zielwerte
# =====================================================================

## Reichweitenstufe: 0 kurz, 1 mittel, 2 weit, -1 = außer Reichweite
static func range_band(weapon_id: String, d: int) -> int:
	var r: Array = Defs.WEAPONS[weapon_id]["range"]
	if d > r[2]:
		return -1
	if d > r[1]:
		return 2
	if d > r[0]:
		return 1
	return 0


## Von welcher Seite trifft attacker das Ziel? (Beinausrichtung, unabhängig vom Feuerbogen)
func side_of(attacker: Mech, target: Mech) -> int:
	return HexMap.attack_side(target.pos, target.facing, attacker.pos)


static func target_tmm(t: Mech) -> int:
	return Defs.tmm(t.hexes_moved, t.move_mode == M.JUMP)


## Zielwert (W20) eines Waffenangriffs mit Aufschlüsselung.
## w: Eintrag aus Mech.weapons(). primary_uid: Hauptziel des Schützen (-1 = dieses Ziel).
## Rückgabe: {ok, tn, parts, why (Kurzgrund), partial, side}
func attack_tn(a: Mech, t: Mech, w: Dictionary, primary_uid := -1, los: Dictionary = {}) -> Dictionary:
	var wid: String = w["id"]
	var wd: Dictionary = Defs.WEAPONS[wid]
	var d := HexMap.distance(a.pos, t.pos)
	if not a.can_fire_ranged():
		return _no("Sensoren zerstört", "Sensoren zerstört: kein Fernkampf")
	if not a.can_fire_weapon(wid):
		return _no("leer", "Keine Munition mehr")
	var rb := range_band(wid, d)
	if rb < 0:
		return _no("zu weit", "Außer Reichweite (%d Felder, max. %d)" % [d, wd["range"][2]])
	if not HexMap.in_arc(a.pos, a.torso_facing(), t.pos, w["arc"]):
		return _no("Bogen", "Ziel nicht im Feuerbogen (%s)" % _arc_name(w["arc"]))
	if los.is_empty():
		los = map.line_of_sight(a.pos, t.pos, uh(a), uh(t))
	if los["blocked"]:
		return _no("keine Sicht", "Keine Sichtlinie: " + String(los["reason"]))
	# Seit 2.3.0: Untergetauchte sehen nur Untergetauchte; Beinwaffen im Wasser feuern nicht
	if submerged(a) != submerged(t):
		return _no("unter Wasser", "Keine Sicht: %s unter Wasser" % ("Schütze" if submerged(a) else "Ziel"))
	if not submerged(a) and zone_underwater(a, w["zone"]):
		return _no("unter Wasser", "Waffe im Bein unter Wasser")
	var parts: Array = [["Schütze", a.gunnery_base()]]
	if wd.has("accuracy"):
		parts.append([Defs.COMPONENTS[wid].short, -int(wd.accuracy)])
	var labels := ["Kurze Reichweite", "Mittlere Reichweite", "Weite Reichweite"]
	parts.append(["%s (%d Felder)" % [labels[rb], d], Defs.RANGE_MOD[rb]])
	if d <= 3 and a.get_meta("specialty", "") == "close":
		parts.append(["Nahschütze", -1])
	if env in ["night", "storm"] and a.has_trait("nachtauge"):
		parts.append(["Nachtauge", -1])
	if rb == 1 and a.move_mode == M.STAND and a.has_trait("ruhe"):
		parts.append(["Ruhige Atmung", -1])
	if a.move_mode == M.RUN and a.has_trait("bleifuss"):
		parts.append(["Bleifuß", 1])
	if rb == 2 and a.has_trait("scharfschuetze"):
		parts.append(["Scharfschütze", -1])
	if aimed_zone(a, t, w["id"]) == "KO":
		# TW: auf den Kopf +3 statt −4 für das bewegungsunfähige Ziel
		parts.append(["Gezielt auf den Kopf (statt bewegungsunfähig)", AIM_HEAD_MOD - Defs.IMMOBILE_TARGET_MOD])
	if wd.has("min") and d <= wd["min"]:
		parts.append(["Mindestreichweite %d" % wd["min"], (wd["min"] - d + 1) * Defs.MIN_RANGE_MOD])
	_add_common_mods(parts, a, t, d)
	if t.is_vtol():
		parts.append(["Ziel fliegt (VTOL)", Defs.VTOL_MOD])
	parts.append_array(los["parts"])
	var ed: Dictionary = Defs.ENV[env]
	if ed.get("tn", 0) != 0:
		parts.append([ed["name"], ed["tn"]])
	if ed.get("far", 0) != 0 and rb >= 1:
		parts.append(["%s, Entfernung" % ed["name"], ed["far"]])
	if ed.get("missile", 0) != 0 and wd.has("missiles"):
		parts.append(["%s, Raketen" % ed["name"], ed["missile"]])
	var dm := a.weapon_damage_mod(w["zone"])
	if dm != 0:
		parts.append(["Schäden (Sensoren/Arm)", dm])
	if primary_uid >= 0 and primary_uid != t.uid:
		var front := HexMap.in_arc(a.pos, a.torso_facing(), t.pos, "front")
		parts.append(["Nebenziel (%s)" % ("vorn" if front else "Seite/Heck"), Defs.SECONDARY_MOD[0 if front else 1]])
	_add_card_mods(parts, a, t, w)
	var tn := _sum(parts)
	return {"ok": true, "tn": tn, "parts": parts, "why": "", "partial": los["partial"], "side": side_of(a, t)}


## Zuschläge aus Aktionskarten (eigene und die des Ziels)
func _add_card_mods(parts: Array, a: Mech, t: Mech, w: Dictionary) -> void:
	var tm: int = a.fx.get("tn_mod", 0)
	if tm != 0:
		parts.append(["Karten (%s)" % ", ".join(a.fx.get("tn_names", [])), tm])
	if a.fx.get("hold", false) and a.move_mode == M.STAND:
		parts.append(["Stellung halten", -int(a.fx.get("hold_v", Defs.STEP))])
	if t.fx.get("tmm_bonus", 0) != 0:
		parts.append(["Ziel: %s" % t.fx.get("tmm_name", "Karte"), t.fx["tmm_bonus"]])
	if t.fx.get("hold", false) and t.move_mode == M.STAND:
		parts.append(["Ziel hält Stellung", -Defs.STEP])
	var shot: Dictionary = a.fx.get("shot", {})
	if not shot.is_empty():
		var mine: bool = shot["key"] == w["key"]
		match shot["card"]:
			"target_lock":
				if mine:
					parts.append(["Zielerfassung", Defs.STEP])
			"headshot":
				if mine:
					parts.append(["Kopfschuss", 2 * Defs.STEP])
			"save_ammo":
				if mine:
					parts.append(["Munition schonen", Defs.STEP])
			"focus":
				if mine:
					for i in range(parts.size() - 1, -1, -1):
						var lbl: String = parts[i][0]
						if lbl.begins_with("Wald") or lbl.begins_with("Ziel im"):
							parts.remove_at(i)
					parts.append(["Sensoren fokussiert (Wald entfällt)", 0])
				else:
					parts.append(["Sensoren fokussiert (andere Waffe)", Defs.STEP])


func _no(why: String, text: String) -> Dictionary:
	return {"ok": false, "tn": 99, "why": why, "parts": [[text, 0]], "partial": false, "side": 0}


static func _arc_name(arc: String) -> String:
	return {"front": "vorn", "left": "vorn/links", "right": "vorn/rechts", "rear": "hinten", "lside": "links", "rside": "rechts", "turret": "Turm, rundum"}[arc]


## Zuschläge für alle Angriffe: Bewegung beider Seiten, Hitze, Liegen, bewegungsunfähiges Ziel.
func _add_common_mods(parts: Array, a: Mech, t: Mech, d: int) -> void:
	# Seit 3.0.0: Infanterie schießt ohne Zuschlag für die eigene Bewegung (Total Warfare)
	var am: int = 0 if a.infantry else Defs.MOVE_ATTACKER_MOD[a.move_mode]
	if am != 0:
		parts.append(["Eigene Bewegung (%s)" % Defs.MOVE_NAMES[a.move_mode], am])
		if a.move_mode == M.JUMP and a.has_trait("springer"):
			parts.append(["Springer", -TRAIT_STEP])
	var tm := target_tmm(t)
	if tm != 0:
		parts.append(["Ziel bewegt (%d Felder%s)" % [t.hexes_moved, ", Sprung" if t.move_mode == M.JUMP else ""], tm])
	var hm := Defs.heat_to_hit(a.heat)
	if hm != 0:
		parts.append(["Eigene Hitze %d" % a.heat, hm])
		# Seit 3.10.0: Merkmale
		if a.has_trait("kaltbluetig"):
			parts.append(["Kaltblütig", -(hm / 2)])
		if a.has_trait("hitzkopf"):
			parts.append(["Hitzkopf", 1])
	if a.prone:
		parts.append(["Schütze liegt", Defs.PRONE_ATTACKER_MOD])
	if t.prone:
		parts.append(["Ziel liegt", Defs.PRONE_TARGET_ADJ_MOD if d <= 1 else Defs.PRONE_TARGET_FAR_MOD])
	if t.immobile_target():
		parts.append(["Ziel bewegungsunfähig", Defs.IMMOBILE_TARGET_MOD])


func _sum(parts: Array) -> int:
	var s := 0
	for p in parts:
		s += p[1]
	return s


## Alle Waffen von a gegen t, für die Anzeige: [{key, id, zone, name, short, heat, dmg_text, r (attack_tn)}]
## Auch bei Alpha-Schlag wird jede Waffe einzeln aufgerundet.
static func shot_heat(m: Mech, wid: String, card: String) -> int:
	var heat: float = Defs.WEAPONS[wid].heat
	if card == "overload":
		heat *= 2.0
	return ceili(heat * float(m.fx.get("heat_mult", 1.0)))


static func planned_heat(m: Mech, w: Dictionary) -> int:
	var shot: Dictionary = m.fx.get("shot", {})
	return shot_heat(m, w.id, shot.card if shot.get("key", "") == w.key else "")


func weapon_options(a: Mech, t: Mech, primary_uid := -1) -> Array:
	var out: Array = []
	var los := map.line_of_sight(a.pos, t.pos, uh(a), uh(t))
	for w in a.weapons():
		var wd: Dictionary = Defs.WEAPONS[w["id"]]
		var r := attack_tn(a, t, w, primary_uid, los)
		var dmg := ("%d×%d" % [wd["missiles"], wd["damage"]]) if wd.has("missiles") else str(wd["damage"])
		if wd.has("limb_bonus"):
			dmg += " (+4 Arm/Bein)"
		if wd.has("infantry"):
			dmg = "%d Soldaten" % a.troopers()
		out.append({"key": w["key"], "id": w["id"], "zone": w["zone"], "rear": w["rear"],
			"name": Defs.COMPONENTS[w["id"]]["name"], "short": Defs.COMPONENTS[w["id"]]["short"],
			"heat": planned_heat(a, w), "dmg_text": dmg, "r": r})
	return out


func breakdown_text(r: Dictionary) -> String:
	var lines: Array = []
	var parts: Array = r["parts"]
	for i in parts.size():
		var p: Array = parts[i]
		if r["tn"] >= 99:
			lines.append("  " + p[0])
		elif i == 0:
			lines.append("  %s: %d" % [p[0], p[1]])
		else:
			lines.append("  %s: %+d" % [p[0], p[1]])
	if r["tn"] < 99:
		lines.append("  = Zielwert %d → W20 %s → %s" % [r["tn"], Defs.need_text(r["tn"]), Defs.chance_text(r["tn"])])
	return "\n".join(lines)


# =====================================================================
# Bewegung
# =====================================================================

## Darf in dieser Bewegungsphase noch ziehen (handlungsfähig und überhaupt beweglich)
func _move_eligible(m: Mech) -> bool:
	if not m.can_act() or m.is_immobile():
		return false
	if m.prone and not m.can_stand():
		return false
	return m.walk_mp() > 0 or (m.jump_mp() > 0 and not m.prone)


func move_mp(m: Mech, mode: int) -> int:
	match mode:
		M.STAND: return 0
		M.JUMP: return 0 if m.prone or Defs.ENV[env].get("no_jump", false) or water_depth(m) >= 2 else m.mp_for(M.JUMP)
	var mp := m.mp_for(mode)
	if m.prone:
		mp = maxi(0, mp - Defs.STAND_UP_MP)
	return mp


## Liegt und hat weniger Bewegungspunkte, als das Aufstehen kostet (z. B. ein Bein verloren):
## darf mit allen Bewegungspunkten aufstehen, bleibt dann im Feld.
func stand_up_only(m: Mech) -> bool:
	return m.prone and m.can_stand() and m.walk_mp() > 0 and m.walk_mp() < Defs.STAND_UP_MP


func _occupied(except: Mech) -> Dictionary:
	var d := {}
	for u in units:
		var m: Mech = u
		if m != except and not m.is_out():
			d[m.pos] = true
	return d


func _enemy_hexes(m: Mech) -> Dictionary:
	var d := {}
	for e in enemies_of(m):
		d[(e as Mech).pos] = true
	return d


## Erreichbare Zustände: key Vector3i(x, y, facing) -> {mp, steps, water}
func move_options(m: Mech, mode: int) -> Dictionary:
	var out := {}
	match mode:
		M.STAND:
			out[Vector3i(m.pos.x, m.pos.y, m.facing)] = {"mp": 0, "steps": 0, "water": false}
		M.WALK, M.RUN:
			if m.mp_for(mode) <= 0:
				return out
			if stand_up_only(m):
				if mode == M.WALK:
					out[Vector3i(m.pos.x, m.pos.y, m.facing)] = {"mp": 0, "steps": 0, "water": false}
				return out
			out = map.reachable(m.pos, m.facing, move_mp(m, mode), mode == M.RUN, _enemy_hexes(m), _occupied(m), m.motive)
		M.JUMP:
			if m.prone or Defs.ENV[env].get("no_jump", false):
				return out
			if m.mp_for(M.JUMP) <= 0:
				return out
			for t in map.jump_targets(m.pos, m.mp_for(M.JUMP), _occupied(m)):
				var p: Vector2i = t["pos"]
				if m.vehicle and map.enter_cost(p, p, false, m.motive) < 0:
					continue
				for f in 6:
					out[Vector3i(p.x, p.y, f)] = {"mp": t["steps"], "steps": t["steps"], "water": map.t_at(p) == HexMap.T.WATER}
	return out


static func move_heat(mode: int, steps: int) -> int:
	match mode:
		M.WALK: return 1
		M.RUN: return 2
		M.JUMP: return maxi(3, steps)
	return 0


## Vorschau eines Zielzustands für die Oberfläche: Hitze, Modifikator, nächster Gegner
func move_preview(m: Mech, mode: int, key: Vector3i) -> Dictionary:
	var opts := move_options(m, mode)
	if not opts.has(key):
		return {}
	var o: Dictionary = opts[key]
	var p := Vector2i(key.x, key.y)
	var nearest: Mech = null
	var nd := 999
	for e in enemies_of(m):
		var d := HexMap.distance(p, (e as Mech).pos)
		if d < nd:
			nd = d
			nearest = e
	var res := {"mp": o["mp"], "steps": o["steps"], "heat": move_heat(mode, o["steps"]),
		"tmm": Defs.tmm(o["steps"], mode == M.JUMP), "psr": not m.vehicle and (m.move_needs_psr(mode) or o["water"] or m.prone or o.get("rubble", false)),
		"bld": o.get("bld", []).size() if not m.vehicle else 0}
	if nearest != null:
		res["nearest"] = nearest.label
		res["dist"] = nd
		res["los"] = map.line_of_sight(p, nearest.pos, uh(m), uh(nearest))
		res["incoming"] = HexMap.attack_side(p, key.z, nearest.pos)
	return res


func move_check(m: Mech) -> String:
	if is_over():
		return "Das Gefecht ist vorbei."
	if phase != Phase.MOVEMENT:
		return "Die Bewegungsphase ist vorbei."
	if m.has_moved:
		return "%s hat sich schon bewegt." % m.label
	if not _move_eligible(m):
		return "%s kann sich nicht bewegen." % m.label
	if not can_move_now(m):
		return "%s ist gerade nicht am Zug." % m.label
	return ""


## Seit 3.4.0: Notausstieg statt der Bewegung. "" = möglich, sonst der Grund.
func eject_check(m: Mech) -> String:
	if m == null or m.vehicle or m.infantry:
		return "Nur aus einem BattleMech kann man aussteigen."
	if boss_uid >= 0 and team_units(m.team, true).size() <= 1:
		return "Im Bosskampf kann die letzte Einheit nicht aussteigen."
	if not human[m.team]:
		return ""
	if not can_move_now(m):
		return "Aussteigen geht nur in der Bewegungsphase, statt zu ziehen."
	if m.eject_reason() == "":
		return "Der Mech ist nicht in Gefahr. Aussteigen geht erst bei Schaden an Kopf, Mitteltorso oder Reaktor, ab %d Pilotentreffern oder ab Hitze %d." % [3, Mech.EJECT_HEAT]
	return ""


## Der Pilot steigt aus: Der Mech scheidet aus und bleibt stehen. Pilotenprobe für die Landung,
## misslingt sie, gibt es einen Pilotentreffer.
func eject(m: Mech) -> String:
	var err := eject_check(m)
	if err != "":
		return err
	begin_input()
	m.has_moved = true
	activation.append(m.uid)
	_mark_slot(m)
	move_slot += 1
	m.move_mode = M.STAND
	m.hexes_moved = 0
	_log("%s: Notausstieg (%s)! Der Schleudersitz feuert." % [m.label, m.eject_reason()])
	var ok := _psr(m, 0, "Landung")
	m.ejected = true
	if ok:
		_log("    Der Pilot landet sicher.")
	else:
		m.injuries = mini(6, m.injuries + 1)
		_log("    Harte Landung: 1 Pilotentreffer (%d/6)." % m.injuries)
	_advance()
	changed.emit()
	return ""


func do_move(m: Mech, mode: int, pos := Vector2i(-1, -1), facing := -1) -> bool:
	begin_input()
	var ok := _do_move(m, mode, pos, facing)
	if ok:
		_advance()
	changed.emit()
	return ok


func _do_move(m: Mech, mode: int, pos: Vector2i, facing: int) -> bool:
	var err := move_check(m)
	if err != "":
		_log(err)
		return false
	if mode == M.STAND:
		pos = m.pos
		facing = m.facing
	var key := Vector3i(pos.x, pos.y, facing)
	var opts := move_options(m, mode)
	if not opts.has(key):
		_log("%s: Ziel nicht erreichbar." % m.label)
		return false
	var o: Dictionary = opts[key]
	m.has_moved = true
	activation.append(m.uid)
	_mark_slot(m)
	move_slot += 1
	m.move_mode = mode
	m.hexes_moved = 0
	if m.prone and mode != M.STAND:
		m.heat_gen += move_heat(mode, 0)
		if not _psr(m, 0, "Aufstehen"):
			_fall(m, 0, "Aufstehen misslungen")
			_resolve_psrs()
			return true
		m.prone = false
		_log("%s steht auf." % m.label)
		m.heat_gen -= move_heat(mode, 0)
	var steps: int = o["steps"]
	m.hexes_moved = steps
	m.pos = pos
	m.facing = facing
	m.twist = 0
	m.heat_gen += move_heat(mode, steps)
	if mode == M.STAND:
		_log("%s bleibt stehen." % m.label)
	elif steps == 0:
		_log("%s bleibt im Feld · Blick %s." % [m.label, HexMap.DIR_NAMES[facing]])
	else:
		_log("%s %s %d %s · %s · Blick %s (Zielwert gegen ihn +%d)." % [m.label, Defs.MOVE_DONE[mode], steps,
			"Feld" if steps == 1 else "Felder", map.describe(pos), HexMap.DIR_NAMES[facing], Defs.tmm(steps, mode == M.JUMP)])
	if m.move_needs_psr(mode):
		m.pending_psr.append([("Laufen" if mode == M.RUN else "Springen") + " mit Schaden", 0])
	elif m.fx.get("gyro_psr", false) and (mode == M.RUN or mode == M.JUMP):
		m.pending_psr.append(["Wackliges Gyroskop", 0])
	if mode == M.RUN and steps > 0 and Defs.ENV[env].get("slip", false) and not m.vehicle:
		m.pending_psr.append(["Glatteis", 0])
	if mode == M.JUMP and m.fx.get("jet_risk", false):
		var jr := _roll()
		if jr <= 5:
			for z in m.zones:
				var done := false
				for c in m.zones[z]["comps"]:
					if c["id"] == "jump_jet" and not c["destroyed"]:
						c["destroyed"] = true
						c["hits"] = 1
						done = true
						break
				if done:
					break
			_log("%s: Düsen überlastet (Wurf %d): eine Sprungdüse fällt aus." % [m.label, jr])
		else:
			_log("%s: Düsen überlastet (Wurf %d): alles hält." % [m.label, jr])
	if o["water"] and mode != M.STAND and not m.vehicle:
		var wd := maxi(1, map.depth_at(m.pos)) if not m.vehicle else 1
		m.pending_psr.append(["Wasser betreten (Tiefe %d)" % wd, Defs.PSR_WATER_DEPTH[mini(wd, 3)]])
	if mode != M.STAND and not m.vehicle:
		for e in o.get("bld", []):
			_enter_building(m, e[0], int(e[1]))
			if m.is_out():
				break
		if o.get("rubble", false) and not m.is_out():
			m.pending_psr.append(["Geröll betreten", Defs.RUBBLE_PSR])
	_resolve_psrs()
	_recon_check(m)
	_field_action(m)
	return true


## Seit 2.5.0: Ein Mech betritt ein Gebäude (Total Warfare S. 167). Pilotenprobe mit Zuschlag nach Bauart und
## gelaufenen Feldern; misslingt sie, nimmt er Festigkeit ÷ 10 Schaden von vorn (kein Sturz). Das Gebäude nimmt
## immer Tonnage ÷ 10 Schaden und stürzt bei Festigkeit 0 ein.
func _enter_building(m: Mech, p: Vector2i, steps: int) -> void:
	if not map.is_building(p):
		return
	var i := map.idx(p)
	var k: int = map.bclass[i]
	var keep := _cur_attacker
	_cur_attacker = -1
	var mod: int = Defs.BUILDING_PSR[k] + Defs.building_moved_mod(steps)
	if not _psr(m, mod, "Gebäude betreten (%s, %d %s)" % [Defs.BUILDING_NAMES[k], steps, "Feld" if steps == 1 else "Felder"]):
		var dmg := ceili(map.cf[i] / 10.0)
		if dmg > 0:
			_log("  %s kracht durch die Mauern: %d Schaden." % [m.label, dmg])
			_grouped(m, S.FRONT, dmg, "full")
	var h: int = map.bheight[i]
	var bd := ceili(m.tonnage / 10.0)
	if map.damage_building(p, bd):
		_log("  Das Gebäude hält %s nicht aus (%d Schaden)." % [m.label, bd])
		_collapse(p, h, m)
	else:
		_log("  Gebäude: %d Schaden durch %s, Festigkeit noch %d/%d." % [bd, m.label, map.cf[i], Defs.BUILDING_CF[k]])
	_cur_attacker = keep


## Einsturz (Total Warfare S. 176): wer darin steht, nimmt Festigkeit zu Beginn der Phase ÷ 10 × (Stufen darüber + 1)
## in 5er-Gruppen (Mechs auf die Schlagtabelle von vorn). Das Feld ist danach Geröll.
func _collapse(p: Vector2i, h: int, extra: Mech = null) -> void:
	var i := map.idx(p)
	var base: int = _cf_phase[i] if i < _cf_phase.size() else 0
	var dmg := ceili(base / 10.0 * (h + 1))
	_log("⚠ Ein Gebäude (Höhe %d) stürzt ein und wird zu Geröll." % h)
	var victims: Array = []
	var u := unit_at(p)
	if u != null:
		victims.append(u)
	if extra != null and not victims.has(extra):
		victims.append(extra)
	var keep := _cur_attacker
	_cur_attacker = -1
	for v in victims:
		var vm: Mech = v
		if vm.is_out() or dmg <= 0:
			continue
		_log("  %s wird verschüttet: %d Schaden." % [vm.label, dmg])
		_grouped(vm, S.FRONT, dmg, "full" if vm.vehicle else "punch")
	_cur_attacker = keep


## Schaden der Phase an Gebäuden eintragen (nach allen Angriffen, Total Warfare)
func _apply_building_damage() -> void:
	if _bld_pending.is_empty():
		return
	var keys: Array = _bld_pending.keys()
	keys.sort()
	for i in keys:
		var p := Vector2i(int(i) % map.width, int(i) / map.width)
		var n: int = _bld_pending[i]
		var h: int = map.bheight[i]
		var who := unit_at(p)
		if map.damage_building(p, n):
			_collapse(p, h)
		elif map.is_building(p):
			_log("Gebäude%s: %d Schaden, Festigkeit noch %d/%d." % [(" um " + who.label) if who != null else "", n, map.cf[i],
				Defs.BUILDING_CF[map.bclass[i]]])
	_bld_pending.clear()


# =====================================================================
# Waffenangriffe
# =====================================================================

func set_twist(m: Mech, t: int) -> String:
	if phase != Phase.WEAPONS or m.declared or not m.can_act():
		return "Torsodrehung nur in der Waffenphase vor dem Angriff."
	if m.prone:
		return "Im Liegen nicht möglich."
	if m.vehicle:
		return "Fahrzeuge drehen keinen Torso (der Turm schwenkt von selbst)."
	m.twist = clampi(t, -1, 1)
	changed.emit()
	return ""


## Angriff erklären. assignments: Waffen-Key -> Ziel-uid. Leer = kein Angriff.
func declare_attacks(m: Mech, primary_uid: int, assignments: Dictionary) -> String:
	if phase == Phase.WEAPONS and not turn_order.is_empty() and m != next_declarer():
		return "Diese Einheit ist nicht an der Reihe."
	begin_input()
	var err := _declare_attacks(m, primary_uid, assignments)
	if err == "":
		_advance()
	changed.emit()
	return err


func _engage(m: Mech) -> void:
	if first_contact == 0:
		first_contact = turn
	if m.team == 0:
		engaged[m.uid] = true


func _declare_attacks(m: Mech, primary_uid: int, assignments: Dictionary) -> String:
	if phase != Phase.WEAPONS or is_over():
		return "Keine Waffenphase."
	if m.declared or not m.can_act():
		return "%s kann nicht (mehr) angreifen." % m.label
	var maxw: int = m.fx.get("max_weapons", 0)
	if maxw > 0 and assignments.size() > maxw:
		return "Ruhige Hand: höchstens %d Waffen in dieser Runde." % maxw
	var decl: Array = []
	var ammo_need := {}
	for key in assignments:
		var w := m.weapon_by_key(key)
		var t := unit(assignments[key])
		if w.is_empty() or t == null or t.team == m.team or t.is_out():
			return "Ungültige Zuweisung."
		var r := attack_tn(m, t, w, primary_uid)
		if not r["ok"]:
			return "%s auf %s: %s." % [Defs.COMPONENTS[w["id"]]["short"], t.label, r["why"]]
		if Defs.WEAPONS[w["id"]].get("ammo", false):
			var pool := Mech.ammo_pool(w.id)
			ammo_need[pool] = ammo_need.get(pool, 0) + 1
			if ammo_need[pool] > m.ammo_left(pool):
				return "Nicht genug Munition für %s." % Defs.COMPONENTS[w["id"]]["short"]
		decl.append({"kind": "weapon", "a": m.uid, "t": t.uid, "key": key, "wid": w["id"], "tn": r["tn"],
			"side": r["side"], "partial": r["partial"]})
		var az := aimed_zone(m, t, w["id"])
		if az != "":
			decl[-1]["aim"] = az
	if not decl.is_empty():
		_engage(m)
	m.declared = true
	aims.erase(m.uid)
	var shot: Dictionary = m.fx.get("shot", {})
	for d in decl:
		if not shot.is_empty() and shot["key"] == d["key"]:
			d["card"] = shot["card"]
		declarations.append(d)
		m.fired_zones[(d["key"] as String).split(":")[0]] = true
		# Munition wird beim Abfeuern verbraucht; die Abhandlung ist gleichzeitig, also schon hier
		if Defs.WEAPONS[d["wid"]].get("ammo", false):
			if d.get("card", "") == "save_ammo":
				_log("%s: Munition schonen – %s verbraucht keinen Schuss." % [m.label, Defs.COMPONENTS[d["wid"]]["short"]])
			else:
				m.use_ammo(d["wid"])
				if m.fx.get("double_ammo", false) and Defs.WEAPONS[d["wid"]].has("missiles"):
					m.use_ammo(d["wid"])
	if decl.is_empty():
		_log("%s greift nicht an." % m.label)
	else:
		var tgt := {}
		for d in decl:
			tgt[unit(d["t"]).label] = true
		var tw := ""
		if m.twist != 0:
			tw = " (Torso nach %s gedreht)" % ("rechts" if m.twist > 0 else "links")
		_log("%s erklärt %d Schuss auf %s%s." % [m.label, decl.size(), ", ".join(tgt.keys()), tw])
	return ""


## Seit 3.2.0: Ereignis für die Wiedergabe merken (höchstens 400, ältere fallen weg)
func _anim_add(e: Dictionary) -> void:
	anim.append(e)
	if anim.size() > 400:
		# Bei längerem KI-Spiel immer vor einer vollständigen Salve beginnen.
		var first := anim.size() - 400
		if record_volley:
			while first < anim.size() and anim[first].k != "volley":
				first += 1
		if first < anim.size():
			anim = anim.slice(first)


## Seit 3.2.0: Ereignisse seit dem letzten Abholen, danach ist die Liste leer
func take_anim() -> Array:
	var out := anim
	anim = []
	return out


func _resolve_weapons() -> void:
	resolved_since_input = true
	if declarations.is_empty():
		_log("Kein Waffenfeuer.")
		quiet_turns += 1
		return
	quiet_turns = 0
	_log("— Waffenfeuer —")
	_checkpoint("volley")
	for d in declarations:
		_resolve_shot(d)
		_checkpoint("impact")
	declarations.clear()
	_cur_attacker = -1
	if not _bld_pending.is_empty():
		_apply_building_damage()
		_checkpoint("settled")


## Ein Präsentationsstand enthält keine früheren Bilder. Die Regeln arbeiten
## immer auf dem Original weiter. Simulationen ohne Anzeige brauchen keine Bilder.
func _checkpoint(kind: String) -> void:
	if not record_volley:
		return
	var pending := anim
	anim = []
	var state := Snapshot.save_combat(self)
	anim = pending
	_anim_add({"k": kind, "snapshot": state})


static func shock_units(id: String) -> int:
	var base: String = Defs.WEAPONS.get(id, {}).get("standard", id)
	return {"w_ac2": 1, "w_ac5": 2, "w_ac10": 3, "w_ac20": 4}.get(base, 0)


func _resolve_shot(d: Dictionary) -> void:
	var a := unit(d["a"])
	var t := unit(d["t"])
	_cur_attacker = a.uid
	var wid: String = d["wid"]
	var wd: Dictionary = Defs.WEAPONS[wid]
	var short: String = Defs.COMPONENTS[wid]["short"] + " · " + HexMap.SIDE_NAMES[d.side]
	var card: String = d.get("card", "")
	a.heat_gen += shot_heat(a, wid, card)
	var roll := _roll()
	var hit := Defs.success(roll, d["tn"])
	_log("%s → %s: %s, Zielwert %d, Wurf %s – %s" % [a.label, t.label, short, d["tn"], Defs.roll_text(roll),
		"TREFFER" if hit else "daneben"])
	if not hit and a.fx.get("reroll", false):
		a.fx.erase("reroll")
		roll = _roll()
		hit = Defs.success(roll, d["tn"])
		_log("  Zweiter Blick: neuer Wurf %s – %s" % [Defs.roll_text(roll), "TREFFER" if hit else "daneben"])
	_anim_add({"k": "shot", "a": a.uid, "t": t.uid, "w": wid, "hit": hit})
	# Seit 3.9.0: Flammenwerfer setzen Wald und Gebäude in Brand, Energiewaffen bei einem Fehlschuss mit 1
	if wid == "w_flamer":
		_try_ignite(t.pos, FIRE_FLAMER_HIT if hit else FIRE_FLAMER_MISS, "Flammenwerfer")
	elif not hit and roll == 1 and wd.get("standard", wid) in ["w_sl", "w_ml", "w_ll", "w_ppc"] and map.t_at(t.pos) in [HexMap.T.LIGHT_WOODS, HexMap.T.HEAVY_WOODS]:
		_try_ignite(t.pos, FIRE_STRAY, "Fehlschuss %s" % short)
	if card == "overload" and roll == 1:
		_destroy_weapon(a, d["key"], "Überladung")
	if not hit:
		return
	if wd.has("infantry"):
		_inf_attack(a, t, wd, d)
		return
	if t.infantry:
		_hit_infantry(t, wid, wd, a)
		return
	if wd.has("missiles"):
		var cr := _roll()
		var bonus: int = a.fx.get("cluster_bonus", 0)
		var n := Defs.cluster_hits(wd["missiles"], mini(Defs.DIE, cr + bonus))
		_log("  Clusterwurf %d%s: %d von %d Raketen treffen." % [cr, (" +%d" % bonus) if bonus > 0 else "", n, wd["missiles"]])
		var total: int = n * wd["damage"]
		while total > 0:
			var g := mini(wd["group"], total)
			total -= g
			_hit(t, d["side"], g, d["partial"], "  ")
	else:
		var dmg: int = wd["damage"]
		if card == "overload":
			dmg = ceili(dmg * (1.0 + Cards.value("overload", a.tactics) / 100.0))
			_log("  Überladung: %d Schaden." % dmg)
		var forced := ""
		if card == "headshot" and (t.immobile_target() or t.prone):
			forced = "KO"
			_log("  Kopfschuss!")
		elif d.has("aim"):
			# Seit 3.10.0: gezielter Schuss (TW: 6–8 auf 2W6 ≈ 45 %, hier W20 ab 12; Scharfschütze ab 9)
			var need := AIM_NEED_SHARP if a.has_trait("scharfschuetze") else AIM_NEED
			var ar := _roll()
			if Defs.success(ar, need):
				forced = d["aim"]
				_log("  Gezielt auf %s: Wurf %s (nötig %d) – sitzt." % [Defs.ZONE_NAMES[forced], Defs.roll_text(ar), need])
			else:
				_log("  Gezielt auf %s: Wurf %s (nötig %d) – verzogen, normale Trefferzone." % [Defs.ZONE_NAMES[d["aim"]], Defs.roll_text(ar), need])
		var before := t.damage_phase
		_hit(t, d["side"], dmg, d["partial"], "  ", forced, card == "target_lock", wd.get("limb_bonus", 0))
		var impulse := shock_units(wid)
		if impulse > 0 and not t.vehicle and t.damage_phase > before:
			_shock[t.uid] = mini(6, int(_shock.get(t.uid, 0)) + impulse)
			_log("  %s · Erschütterung +%d (Summe %d/6)." % [t.label, impulse, _shock[t.uid]])


# --- Infanterie (seit 3.0.0) -----------------------------------------------

## Angriff eines Infanteriezugs: Wie viele Soldaten treffen (Clusterwurf auf 20, auf die Zugstärke
## umgerechnet), daraus der Schaden nach der Infanterie-Schadenstabelle, verteilt in 2er-Gruppen.
func _inf_attack(a: Mech, t: Mech, wd: Dictionary, d: Dictionary) -> void:
	var cr := _roll()
	var n := clampi(roundi(a.troopers() * Defs.cluster_hits(20, cr) / 20.0), 1, a.troopers())
	var dmg := Defs.inf_damage(wd["infantry"], n)
	_log("  Clusterwurf %d: %d von %d Soldaten treffen, %d Schaden." % [cr, n, a.troopers(), dmg])
	if t.infantry:
		_inf_loss(t, dmg, "  ")
		return
	while dmg > 0:
		var g := mini(2, dmg)
		dmg -= g
		_hit(t, d["side"], g, d["partial"], "  ")


## Treffer einer Fahrzeug- oder Mechwaffe auf Infanterie: Soldatenverluste nach Waffenart
func _hit_infantry(t: Mech, wid: String, wd: Dictionary, a: Mech) -> void:
	var n := 0
	var how := ""
	if wid == "w_mg":
		n = rng.randi_range(1, 6) + rng.randi_range(1, 6)
		how = "MG gegen Infanterie: 2W6"
	elif wid == "w_flamer":
		for i in 4:
			n += rng.randi_range(1, 6)
		how = "Flammenwerfer gegen Infanterie: 4W6"
	elif wd.has("missiles"):
		var cr := _roll()
		var hits := Defs.cluster_hits(wd["missiles"], cr)
		n = ceili(hits * int(wd["damage"]) / 5.0)
		how = "Clusterwurf %d: %d Raketen, Schaden ÷ 5" % [cr, hits]
	else:
		var dmg: int = wd["damage"]
		if a.fx.get("shot", {}).get("card", "") == "overload":
			dmg = ceili(dmg * (1.0 + Cards.value("overload", a.tactics) / 100.0))
		n = ceili(dmg / 10.0)
		how = "Direktfeuer: Schaden ÷ 10"
	_log("  %s → %d." % [how, n])
	_inf_loss(t, n, "  ")


## Verluste eines Zugs: im Freien (offenes Gelände, Straße, Geröll) doppelt, im Gebäude halb
func _inf_loss(t: Mech, n: int, indent: String) -> void:
	if n <= 0:
		return
	var tt := map.t_at(t.pos)
	var k := n
	if tt == HexMap.T.CLEAR or tt == HexMap.T.RUBBLE:
		k = n * 2
		_log("%s%s steht ohne Deckung: doppelte Verluste." % [indent, t.label])
	elif tt == HexMap.T.BUILDING:
		k = maxi(1, ceili(n / 2.0))
		_log("%s%s ist im Gebäude: halbe Verluste." % [indent, t.label])
	_damage(t, "TR", k, false, indent)


## Trefferzone auswürfeln (W20). Bei 20 Bestätigungswurf für den Kopf, sonst Mitteltorso.
## Rückgabe: [Zone, Wurf]
func _roll_location(side: int) -> Array:
	var roll := _roll()
	var zone: String = Defs.band(Defs.HIT_TABLES[side], roll)
	if zone == "KO":
		var c := _roll()
		if c < Defs.HEAD_CONFIRM:
			zone = "MT"
			_log("    Trefferwurf 20, Kopf-Bestätigung %d (nötig %d): Mitteltorso." % [c, Defs.HEAD_CONFIRM])
		else:
			_log("    Trefferwurf 20, Kopf-Bestätigung %d (nötig %d): KOPFTREFFER." % [c, Defs.HEAD_CONFIRM])
	return [zone, roll]


## Ein Treffer: Trefferzone auswürfeln, Teildeckung, Schaden, Krit-Chance bei einer 1.
## forced: feste Zone (Kopfschuss). lock: Zielerfassung, zwei Würfe, die schwächere Zone zählt.
func _hit(t: Mech, side: int, dmg: int, partial: bool, indent: String, forced := "", lock := false, limb_bonus := 0) -> void:
	if t.infantry:
		_inf_loss(t, ceili(dmg / 10.0), indent)
		return
	if t.vehicle:
		_vhit(t, side, dmg, indent)
		return
	var loc := [forced, 0] if forced != "" else _roll_location(side)
	if lock and forced == "":
		var loc2 := _roll_location(side)
		if _zone_strength(t, loc2[0], side) < _zone_strength(t, loc[0], side):
			loc = loc2
		_log("%s  Zielerfassung: %s gewählt." % [indent, Defs.ZONE_NAMES[loc[0]]])
	var zone: String = loc[0]
	var roll: int = loc[1]
	var bi := map.idx(t.pos)
	var shielded := _cur_attacker >= 0 and in_building(t)
	if partial and (zone == "LB" or zone == "RB"):
		# Bei vorgelagertem Gelände trifft der Schuss nicht das Haus des Ziels.
		if shielded and map.bheight[bi] == 1:
			_bld_pending[bi] = int(_bld_pending.get(bi, 0)) + dmg
			_log("%s%s: Teildeckung schützt das Bein. Gebäude nimmt %d Schaden." % [indent, t.label, dmg])
		else:
			_log("%s%s: Beintreffer geht in die Deckung." % [indent, t.label])
		return
	if limb_bonus > 0 and zone in ["LA", "RA", "LB", "RB"] and not t.zones[zone].destroyed:
		dmg += limb_bonus
		_log("%sSehne: +%d Schaden an Arm oder Bein." % [indent, limb_bonus])
	# Seit 2.5.0: Das Gebäude fängt je Treffer Festigkeit ÷ 10 ab und nimmt diesen Schaden selbst
	if shielded:
		var ab := mini(dmg, building_absorb(t.pos))
		if ab > 0:
			_bld_pending[bi] = int(_bld_pending.get(bi, 0)) + ab
			dmg -= ab
			_log("%s%s: Das Gebäude fängt %d Schaden ab (von %d, Rest %d)." % [indent, t.label, ab, dmg + ab, dmg])
		if dmg <= 0:
			return
	_damage(t, zone, dmg, side == S.REAR, indent)
	if roll == 1:
		_tac(t, zone, indent, 1)


## Krit durch die Panzerung mit Bestätigungswurf (8 + Schütze des Angreifers)
func _tac(t: Mech, zone: String, indent: String, roll: int) -> void:
	if t.zones[zone]["destroyed"] or t.is_out():
		return
	var att := unit(_cur_attacker)
	var need: int = Defs.TAC_CONFIRM_BASE + (att.gunnery if att != null else Defs.GUNNERY)
	var c := _roll()
	if c >= need:
		_log("%s  Trefferwurf %d, Bestätigung %d (nötig %d): Krit-Chance durch die Panzerung." % [indent, roll, c, need])
		t.roll_crits(zone, rng)
		_process_events(t)
	else:
		_log("%s  Trefferwurf %d, Bestätigung %d (nötig %d): kein Krit durch die Panzerung." % [indent, roll, c, need])


## Treffer auf ein Fahrzeug: eigene Trefferzonen, Antriebswurf, Krit-Chance bei 1 und 20 (Turm)
func _vhit(t: Mech, side: int, dmg: int, indent: String) -> void:
	if t.infantry:
		_inf_loss(t, ceili(dmg / 10.0), indent)
		return
	var roll := _roll()
	var entry: Array = Defs.VHIT[side][Defs.VHIT[side].size() - 1]
	for b in Defs.VHIT[side]:
		if roll <= int(b[0]):
			entry = b
			break
	var zone: String = entry[1]
	# Seit 3.0.0: Beim VTOL trifft die Turmspalte den Rotor; Antriebstreffer entfallen
	if t.is_vtol() and zone == "TU":
		zone = "RO"
	if zone == "TU" and (not t.zones.has("TU") or t.zones["TU"]["destroyed"]):
		zone = Defs.VHIT[side][3][1]
	_damage(t, zone, dmg, false, indent)
	if t.is_out():
		return
	match entry[2]:
		"crit":
			_tac(t, zone, indent, roll)
		"motive":
			if not t.is_immobile() and not t.is_vtol():
				_log("%s  %s: %s" % [indent, t.label, t.motive_hit(rng, Defs.VMOTIVE_SIDE[side])])
				_process_events(t)


## Wie viel eine Zone noch aushält (für Zielerfassung)
func _zone_strength(t: Mech, zone: String, side: int) -> int:
	var z := zone
	while t.zones[z]["destroyed"] and Defs.ZONE_INWARD.has(z):
		z = Defs.ZONE_INWARD[z]
	var zd: Dictionary = t.zones[z]
	var armor: int = zd["rear"] if side == S.REAR and z in Defs.REAR_ZONES else zd["armor"]
	return armor + zd["structure"]


func _destroy_weapon(m: Mech, key: String, why: String) -> void:
	var parts := key.split(":")
	var c: Dictionary = m.zones[parts[0]]["comps"][int(parts[1])]
	if not c["destroyed"]:
		c["destroyed"] = true
		c["hits"] = Defs.COMPONENTS[c["id"]]["hits"]
		_log("  %s: %s zerstört (%s)." % [m.label, Defs.COMPONENTS[c["id"]]["name"], why])


func _damage(t: Mech, zone: String, dmg: int, rear: bool, indent: String) -> void:
	if t.is_out():
		_log("%s%s ist schon ausgeschaltet." % [indent, t.label])
		return
	var rear_txt := " (Heck)" if rear and zone in Defs.REAR_ZONES else ""
	var att := unit(_cur_attacker)
	if att != null and att.team != t.team:
		t.set_meta("last_by", _cur_attacker)
	if t.infantry:
		_log("%s%s: %d Soldaten fallen (%d übrig)." % [indent, t.label, mini(dmg, t.troopers()), maxi(0, t.troopers() - dmg)])
	else:
		_log("%s%s: %d Schaden %s%s." % [indent, t.label, dmg, Defs.ZONE_NAMES[zone], rear_txt])
	var before := t.damage_phase
	_anim_add({"k": "dmg", "t": t.uid, "z": zone, "dmg": dmg, "a": _cur_attacker})
	dmg_taken[t.team] += dmg
	var zd0: Dictionary = t.zones[zone]
	var was_gone: bool = zd0["destroyed"]
	var st0 := int(zd0["structure"])
	t.apply_damage(zone, dmg, rng, false, false, rear)
	if not t.infantry:
		if t.zones[zone]["destroyed"] and not was_gone:
			_radio(t, 2, "zone", Defs.ZONE_NAMES[zone])
		elif int(t.zones[zone]["structure"]) < st0:
			_radio(t, 1, "hit")
	_process_events(t)
	_check_breach(t, zone, indent)
	# Seit 2.0.1: Die Folge steht am Treffer, der sie auslöst (Bericht)
	if _cur_attacker >= 0 and not t.vehicle and not t.prone and not t.is_out() and before < psr_threshold(t) and t.damage_phase >= psr_threshold(t):
		_note_psr(t, "%d Schaden in dieser Phase: Pilotenprobe am Ende der Phase" % t.damage_phase)


## Seit 2.3.0: Rumpfbruch. Ein Treffer an einer Zone unter Wasser flutet sie bei W20 ≥ 18,
## ohne Panzerung sofort (Total Warfare S. 121).
func _check_breach(t: Mech, zone: String, indent: String) -> void:
	if t.vehicle or t.is_out() or not zone_underwater(t, zone):
		return
	var zd: Dictionary = t.zones[zone]
	if zd["destroyed"] or zd.get("breached", false):
		return
	if int(zd["armor"]) <= 0:
		_flood(t, zone, "keine Panzerung mehr", indent)
		return
	var r := _roll()
	if r >= Defs.BREACH_ROLL:
		_flood(t, zone, "Wurf %d" % r, indent)


## Geflutete Zone: alle Bauteile fallen aus (Seitentorso: auch der Arm). Mitteltorso: Reaktor aus,
## Kopf: Mech zerstört und Pilot tot. Bleibt so, auch außerhalb des Wassers.
func _flood(m: Mech, zone: String, why: String, indent: String) -> void:
	m.zones[zone]["breached"] = true
	var names: Array = [Defs.ZONE_NAMES[zone]]
	var list: Array = [zone]
	if zone == "LT" or zone == "RT":
		var arm := "LA" if zone == "LT" else "RA"
		if not m.zones[arm]["destroyed"]:
			list.append(arm)
			names.append(Defs.ZONE_NAMES[arm])
	for z in list:
		for c in m.zones[z]["comps"]:
			if not c["destroyed"]:
				c["destroyed"] = true
				c["hits"] = maxi(1, int(c["hits"]))
	var extra := ""
	if zone == "MT":
		for c in m.zones["MT"]["comps"]:
			if c["id"] == "reactor":
				c["hits"] = 3
		extra = " Der Reaktor ist aus."
	elif zone == "KO":
		m.zones["KO"]["destroyed"] = true
		m.injuries = 6
		extra = " Die Kanzel läuft voll."
	_log("%s  ⚠ Rumpfbruch (%s): %s geflutet, alle Bauteile fallen aus.%s" % [indent, why, " und ".join(names), extra])


# =====================================================================
# Nahkampf
# =====================================================================

## Mögliche Nahkampfangriffe von m: [{key, kind, limb, target, tn, parts, ok, why, damage, table}]
func physical_options(m: Mech) -> Array:
	var out: Array = []
	if phase != Phase.PHYSICAL or not m.can_act() or m.prone or m.fx.get("no_physical", false) or m.vehicle:
		return out
	for e in enemies_of(m):
		var t: Mech = e
		if HexMap.distance(m.pos, t.pos) != 1:
			continue
		# Seit 2.5.0: kein Nahkampf in ein Gebäude hinein oder aus ihm heraus
		if in_building(m) or in_building(t):
			continue
		# Seit 3.0.0: VTOL sind außer Reichweite, Infanterie wird nur getreten
		if t.is_vtol():
			continue
		if t.infantry:
			out.append(_kick_option(m, t))
			continue
		for arm in ["LA", "RA"]:
			out.append(_punch_option(m, t, arm))
			if m.axe_in(arm) != "":
				out.append(_hatchet_option(m, t, arm))
		out.append(_kick_option(m, t))
		out.append(_push_option(m, t))
		out.append(_charge_option(m, t))
		out.append(_dfa_option(m, t))
	return out.filter(func(o): return o["ok"])


## Nahkampfangriffe auf Gegner im Nachbarfeld, die gerade nicht gehen, mit Grund (für die Anzeige)
func physical_blocked(m: Mech) -> Array:
	var out: Array = []
	if phase != Phase.PHYSICAL or not m.can_act() or m.vehicle:
		return out
	for e in enemies_of(m):
		var t: Mech = e
		if HexMap.distance(m.pos, t.pos) != 1:
			continue
		var opts: Array = []
		if m.prone:
			for k in [["punch_LA", "punch", "LA"], ["punch_RA", "punch", "RA"], ["kick", "kick", ""], ["push", "push", ""]]:
				opts.append({"key": "%s:%d" % [k[0], t.uid], "kind": k[1], "limb": k[2], "target": t.uid, "ok": false, "why": "liegt am Boden"})
		elif m.fx.get("no_physical", false):
			opts.append({"key": "none:%d" % t.uid, "kind": "all", "limb": "", "target": t.uid, "ok": false, "why": "Karte verbietet Nahkampf"})
		elif in_building(m) or in_building(t):
			opts.append({"key": "none:%d" % t.uid, "kind": "all", "limb": "", "target": t.uid, "ok": false,
				"why": "kein Nahkampf in ein Gebäude oder aus ihm heraus"})
		elif t.is_vtol():
			opts.append({"key": "none:%d" % t.uid, "kind": "all", "limb": "", "target": t.uid, "ok": false,
				"why": "Ziel fliegt: kein Nahkampf"})
		elif t.infantry:
			opts.append(_kick_option(m, t))
		else:
			for arm in ["LA", "RA"]:
				opts.append(_punch_option(m, t, arm))
				if m.axe_in(arm) != "":
					opts.append(_hatchet_option(m, t, arm))
			opts.append(_kick_option(m, t))
			opts.append(_push_option(m, t))
			# Rammen und Todessprung nur zeigen, wenn die Bewegung dazu passt (sonst zu viele Zeilen)
			if m.move_mode in [M.WALK, M.RUN] and m.hexes_moved > 0:
				opts.append(_charge_option(m, t))
			if m.move_mode == M.JUMP:
				opts.append(_dfa_option(m, t))
		for o in opts:
			if not o["ok"]:
				out.append(o)
	return out


func _phys_base(m: Mech, t: Mech, base: int, label: String) -> Array:
	var parts: Array = [["Pilot", m.piloting_base()]]
	if base != 0:
		parts.append([label, base])
	if m.has_trait("draufgaenger"):
		parts.append(["Draufgänger", -TRAIT_STEP])
	_add_common_mods(parts, m, t, 1)
	match map.t_at(t.pos):
		HexMap.T.LIGHT_WOODS: parts.append(["Ziel im lichten Wald", Defs.WOODS_MOD])
		HexMap.T.HEAVY_WOODS: parts.append(["Ziel im dichten Wald", 2 * Defs.WOODS_MOD])
	return parts


func _phys_result(key: String, kind: String, limb: String, t: Mech, parts: Array, dmg: int, table: String,
		why := "") -> Dictionary:
	var tn := _sum(parts) if why == "" else 99
	return {"key": key, "kind": kind, "limb": limb, "target": t.uid, "tn": tn, "parts": parts,
		"ok": why == "", "why": why, "damage": dmg, "table": table}


func _punch_option(m: Mech, t: Mech, arm: String) -> Dictionary:
	var key := "punch_%s:%d" % [arm, t.uid]
	var name := "Faustschlag " + ("links" if arm == "LA" else "rechts")
	var dl := _mlvl(t) - _mlvl(m)
	if submerged(m) != submerged(t):
		return _phys_result(key, "punch", arm, t, [], 0, "", "unter Wasser")
	if m.zones[arm]["destroyed"] or not m.zone_has_intact(arm, "shoulder"):
		return _phys_result(key, "punch", arm, t, [], 0, "", "Schulter/Arm zerstört")
	if m.fired_zones.has(arm):
		return _phys_result(key, "punch", arm, t, [], 0, "", "Armwaffen haben gefeuert")
	if dl < 0 or dl > 1:
		return _phys_result(key, "punch", arm, t, [], 0, "", "Ziel tiefer (nur Tritt)" if dl < 0 else "Ziel zu hoch")
	# Liegende Ziele: Faustschlag nur, wenn sie eine Stufe höher liegen (dann normale Schlagtabelle)
	if t.prone and dl != 1:
		return _phys_result(key, "punch", arm, t, [], 0, "", "Ziel liegt (nur Tritt)")
	if t.vehicle and dl != 1:
		return _phys_result(key, "punch", arm, t, [], 0, "", "Fahrzeug: Faustschlag nur eine Stufe höher (sonst Tritt)")
	if not HexMap.in_arc(m.pos, m.torso_facing(), t.pos, "left" if arm == "LA" else "right"):
		return _phys_result(key, "punch", arm, t, [], 0, "", "nicht im Bogen des Arms")
	var parts := _phys_base(m, t, 0, "")
	var dmg := ceili(m.tonnage / 10.0)
	for c in m.zones[arm]["comps"]:
		if c["destroyed"] and c["id"] in ["upper_arm", "lower_arm"]:
			parts.append([Defs.COMPONENTS[c["id"]]["name"] + " zerstört", Defs.PHYS_ACTUATOR_MOD])
			dmg = ceili(dmg / 2.0)
	if not m.zone_has_intact(arm, "hand"):
		parts.append(["Keine Hand", Defs.PHYS_HAND_FOOT_MOD])
	if t.vehicle:
		dmg *= Defs.VEHICLE_MELEE_FACTOR
	parts[0][0] = name + ": Pilot"
	# Treffertabelle nach Total Warfare (Different Levels Table): getroffen wird, was auf Armhöhe liegt
	var r := _phys_result(key, "punch", arm, t, parts, dmg, "full" if t.prone else ("kick" if dl == 1 else "punch"))
	r["twhy"] = "Ziel liegt eine Stufe höher" if t.prone else ("Ziel steht eine Stufe höher" if dl == 1 else "")
	return r


## Seit 2.2.0: Beil (Total Warfare S. 146): wie ein Faustschlag mit diesem Arm, Zielwert −2,
## Schaden Tonnage ÷ 5. Braucht Unterarm und Hand. Ersetzt den Faustschlag dieses Arms.
func _hatchet_option(m: Mech, t: Mech, arm: String) -> Dictionary:
	var key := "hatchet_%s:%d" % [arm, t.uid]
	var r := _punch_option(m, t, arm)
	r["key"] = key
	r["kind"] = "hatchet"
	if not r["ok"]:
		return r
	if not m.zone_has_intact(arm, "hand") or not m.zone_has_intact(arm, "lower_arm"):
		return _phys_result(key, "hatchet", arm, t, [], 0, "", "Unterarm oder Hand zerstört")
	var axe := m.axe_in(arm)
	var title: String = Defs.COMPONENTS[axe].name
	var parts := _phys_base(m, t, Defs.HATCHET_MOD, title)
	parts[0][0] = title + ": Pilot"
	if m.zone_comp_destroyed(arm, "upper_arm"):
		parts.append(["Oberarm zerstört", Defs.PHYS_ACTUATOR_MOD])
	var dmg := Defs.axe_damage(axe, m.tonnage)
	if t.vehicle:
		dmg *= Defs.VEHICLE_MELEE_FACTOR
	var h := _phys_result(key, "hatchet", arm, t, parts, dmg, r["table"])
	h["axe"] = title
	h["twhy"] = r.get("twhy", "")
	return h


func _kick_leg(m: Mech) -> String:
	var best := "RB"
	var best_n := 99
	for leg in ["RB", "LB"]:
		var n := 0
		for c in m.zones[leg]["comps"]:
			if c["destroyed"]:
				n += 1
		if n < best_n:
			best_n = n
			best = leg
	return best


func _kick_option(m: Mech, t: Mech) -> Dictionary:
	var key := "kick:%d" % t.uid
	var dl := _mlvl(t) - _mlvl(m)
	if submerged(m) != submerged(t):
		return _phys_result(key, "kick", "", t, [], 0, "", "unter Wasser")
	if m.zones["LB"]["destroyed"] or m.zones["RB"]["destroyed"]:
		return _phys_result(key, "kick", "", t, [], 0, "", "Bein zerstört")
	if m.zone_comp_destroyed("LB", "hip") or m.zone_comp_destroyed("RB", "hip"):
		return _phys_result(key, "kick", "", t, [], 0, "", "Hüfte zerstört")
	if dl > 0 or dl < -1:
		return _phys_result(key, "kick", "", t, [], 0, "", "Ziel höher (nur Faustschlag)" if dl > 0 else "Ziel zu tief")
	# Liegende Ziele und Fahrzeuge eine Stufe tiefer liegen unter den Füßen (Total Warfare, Different Levels Table)
	if dl == -1 and (t.prone or t.vehicle):
		return _phys_result(key, "kick", "", t, [], 0, "", "Ziel liegt eine Stufe tiefer" if t.prone else "Fahrzeug eine Stufe tiefer")
	if not HexMap.in_arc(m.pos, m.facing, t.pos, "front"):
		return _phys_result(key, "kick", "", t, [], 0, "", "nicht vor den Beinen")
	var leg := _kick_leg(m)
	var parts := _phys_base(m, t, Defs.KICK_MOD, "Tritt")
	var dmg := ceili(m.tonnage / 5.0)
	for c in m.zones[leg]["comps"]:
		if c["destroyed"] and c["id"] in ["upper_leg", "lower_leg"]:
			parts.append([Defs.COMPONENTS[c["id"]]["name"] + " zerstört", Defs.PHYS_ACTUATOR_MOD])
			dmg = ceili(dmg / 2.0)
		elif c["destroyed"] and c["id"] == "foot":
			parts.append(["Fuß zerstört", Defs.PHYS_HAND_FOOT_MOD])
	if t.vehicle:
		dmg *= Defs.VEHICLE_MELEE_FACTOR
	parts[0][0] = "Tritt: Pilot"
	var r := _phys_result(key, "kick", leg, t, parts, dmg, "full" if t.prone else ("punch" if dl == -1 else "kick"))
	r["twhy"] = "Ziel liegt" if t.prone else ("Ziel steht eine Stufe tiefer" if dl == -1 else "")
	return r


func _push_option(m: Mech, t: Mech) -> Dictionary:
	var key := "push:%d" % t.uid
	if t.vehicle:
		return _phys_result(key, "push", "", t, [], 0, "", "Fahrzeuge lassen sich nicht stoßen")
	for arm in ["LA", "RA"]:
		if m.zones[arm]["destroyed"] or not m.zone_has_intact(arm, "shoulder"):
			return _phys_result(key, "push", "", t, [], 0, "", "beide Arme nötig")
		if m.fired_zones.has(arm):
			return _phys_result(key, "push", "", t, [], 0, "", "Armwaffen haben gefeuert")
	if _mlvl(t) != _mlvl(m) or t.prone or submerged(m) != submerged(t):
		return _phys_result(key, "push", "", t, [], 0, "", "nur gleiche Höhe, Ziel stehend")
	if HexMap.neighbor(m.pos, m.torso_facing()) != t.pos:
		return _phys_result(key, "push", "", t, [], 0, "", "Ziel nicht direkt voraus")
	var parts := _phys_base(m, t, Defs.PUSH_MOD, "Stoßen")
	parts[0][0] = "Stoßen: Pilot"
	if m.fx.get("throw", false):
		parts.append(["Schulterwurf", -int(m.fx.get("throw_v", Defs.STEP))])
	return _phys_result(key, "push", "", t, parts, 0, "")


## Seit 2.2.0: Rammen (Total Warfare S. 148). Nach Gehen oder Laufen, ohne Waffenfeuer in dieser Runde,
## Ziel steht direkt vor dem Mech (ohne Torsodrehung). Schaden Tonnage ÷ 10 × Felder, selbst Zieltonnage ÷ 10.
func _charge_option(m: Mech, t: Mech) -> Dictionary:
	var key := "charge:%d" % t.uid
	if t.vehicle:
		return _phys_result(key, "charge", "", t, [], 0, "", "Fahrzeuge lassen sich nicht rammen")
	if t.prone:
		return _phys_result(key, "charge", "", t, [], 0, "", "Ziel liegt (nur Tritt oder Todessprung)")
	if not m.move_mode in [M.WALK, M.RUN] or m.hexes_moved < 1:
		return _phys_result(key, "charge", "", t, [], 0, "", "nur nach Gehen oder Laufen")
	if not m.fired_zones.is_empty():
		return _phys_result(key, "charge", "", t, [], 0, "", "Waffen haben gefeuert")
	if absi(_mlvl(t) - _mlvl(m)) > 1 or submerged(m) != submerged(t):
		return _phys_result(key, "charge", "", t, [], 0, "", "Höhenunterschied zu groß")
	if HexMap.neighbor(m.pos, m.facing) != t.pos:
		return _phys_result(key, "charge", "", t, [], 0, "", "Ziel nicht direkt vor dem Mech")
	var parts := _phys_base(m, t, 0, "")
	parts[0][0] = "Rammen: Pilot"
	_add_pilot_diff(parts, m, t)
	var dmg := ceili(m.tonnage / 10.0 * m.hexes_moved)
	var r := _phys_result(key, "charge", "", t, parts, dmg, "full")
	r["self"] = ceili(t.tonnage / 10.0)
	return r


## Seit 2.2.0: Todessprung (Total Warfare S. 149). Nach einem Sprung, ohne Waffenfeuer, Ziel im Nachbarfeld.
## Die Sprungkraft muss über das Ziel reichen (Feld + 2 Stufen bei stehendem Mech). Kein Geländezuschlag.
func _dfa_option(m: Mech, t: Mech) -> Dictionary:
	var key := "dfa:%d" % t.uid
	if m.move_mode != M.JUMP:
		return _phys_result(key, "dfa", "", t, [], 0, "", "nur nach einem Sprung")
	if not m.fired_zones.is_empty():
		return _phys_result(key, "dfa", "", t, [], 0, "", "Waffen haben gefeuert")
	if submerged(t) or water_depth(m) >= 2:
		return _phys_result(key, "dfa", "", t, [], 0, "", "unter Wasser")
	var need := map.lvl(t.pos) + (1 if t.prone or t.vehicle else 2) - map.lvl(m.pos)
	if need > m.jump_mp():
		return _phys_result(key, "dfa", "", t, [], 0, "", "Sprungkraft reicht nicht (%d nötig)" % need)
	var parts: Array = [["Todessprung: Pilot", m.piloting_base()]]
	_add_common_mods(parts, m, t, 1)
	_add_pilot_diff(parts, m, t)
	var dmg := ceili(m.tonnage / 10.0 * 3)
	var r := _phys_result(key, "dfa", "", t, parts, dmg, "front" if t.vehicle else ("rear" if t.prone else "punch"))
	r["self"] = ceili(m.tonnage / 5.0)
	r["twhy"] = "Fahrzeug: vordere Spalte" if t.vehicle else ("Ziel liegt: Heckspalte" if t.prone else "")
	return r


## Rammen und Todessprung: Unterschied der Steuern-Werte (besserer Pilot des Ziels erschwert den Angriff)
func _add_pilot_diff(parts: Array, m: Mech, t: Mech) -> void:
	var d := m.piloting - t.piloting
	if d != 0:
		parts.append(["Steuern %d gegen %d" % [m.piloting, t.piloting], d])


## Nahkampf erklären: keys aus physical_options. Tritt oder Stoßen schließen alles andere aus,
## zwei Faustschläge mit verschiedenen Armen sind erlaubt.
func declare_physical(m: Mech, keys: Array) -> String:
	if phase == Phase.PHYSICAL and not turn_order.is_empty() and m != next_declarer():
		return "Diese Einheit ist nicht an der Reihe."
	begin_input()
	var err := _declare_physical(m, keys)
	if err == "":
		_advance()
	changed.emit()
	return err


func _declare_physical(m: Mech, keys: Array) -> String:
	if phase != Phase.PHYSICAL or is_over():
		return "Keine Nahkampfphase."
	if m.declared:
		return "%s hat schon erklärt." % m.label
	var opts := {}
	for o in physical_options(m):
		opts[o["key"]] = o
	var chosen: Array = []
	var arms := {}
	for k in keys:
		if not opts.has(k):
			return "Angriff nicht möglich."
		var o: Dictionary = opts[k]
		if o["kind"] in ["punch", "hatchet"]:
			if arms.has(o["limb"]):
				return "Jeder Arm nur einmal."
			arms[o["limb"]] = true
		chosen.append(o)
	var kinds: Array = chosen.map(func(o): return o["kind"])
	if ("kick" in kinds or "push" in kinds or "charge" in kinds or "dfa" in kinds) and chosen.size() > 1:
		return "Tritt, Stoßen, Rammen oder Todessprung nur allein."
	# Total Warfare: je Ziel nur ein Rammen oder Todessprung; wer selbst rammt oder springt, ist kein Ziel dafür
	for o in chosen:
		if o["kind"] in ["charge", "dfa"]:
			for d in declarations:
				if d["kind"] in ["charge", "dfa"] and (d["target"] == o["target"] or d["a"] == o["target"]):
					return "%s ist schon an einem Rammen oder Todessprung beteiligt." % unit(o["target"]).label
	m.declared = true
	for o in chosen:
		var d: Dictionary = o.duplicate()
		d["a"] = m.uid
		d["side"] = side_of(m, unit(o["target"]))
		declarations.append(d)
	if not chosen.is_empty():
		_engage(m)
		_log("%s erklärt Nahkampf." % m.label)
	return ""


func _resolve_physical() -> void:
	if declarations.is_empty():
		return
	resolved_since_input = true
	_log("— Nahkampf —")
	for d in declarations:
		var a := unit(d["a"])
		var t := unit(d["target"])
		_cur_attacker = a.uid
		var names := {"punch": "Faustschlag", "kick": "Tritt", "push": "Stoßen", "charge": "Rammen", "dfa": "Todessprung", "hatchet": "Beil"}
		if a.is_out() or t.is_out():
			continue
		var roll := _roll()
		var hit := Defs.success(roll, d["tn"])
		_log("%s → %s: %s, Zielwert %d, Wurf %s – %s" % [a.label, t.label, d.get("axe", names[d["kind"]]), d["tn"], Defs.roll_text(roll),
			"TREFFER" if hit else "daneben"])
		if not hit and a.fx.get("reroll", false):
			a.fx.erase("reroll")
			roll = _roll()
			hit = Defs.success(roll, d["tn"])
			_log("  Zweiter Blick: neuer Wurf %s – %s" % [Defs.roll_text(roll), "TREFFER" if hit else "daneben"])
		_anim_add({"k": "melee", "a": a.uid, "t": t.uid, "w": d["kind"], "hit": hit})
		match d["kind"]:
			"punch", "kick", "hatchet":
				if hit:
					var side: int = d["side"]
					var tname: String = d["table"]
					var dmg: int = d["damage"]
					if a.fx.get("ram", false):
						dmg = ceili(dmg * (1.0 + float(a.fx.get("ram_pct", 50)) / 100.0))
						_log("  Rammbock: %d Schaden, %s nimmt selbst 3." % [dmg, Defs.ZONE_NAMES[d["limb"]]])
						_damage(a, d["limb"], 3, false, "  ")
					if t.vehicle:
						_vhit(t, side, dmg, "  ")
					else:
						var tlabel: String = {"punch": "Schlagtabelle", "kick": "Tritttabelle", "full": "normale Treffertabelle"}[tname]
						_log("  %s%s." % [tlabel, (": " + str(d["twhy"])) if str(d.get("twhy", "")) != "" else ""])
						if tname == "full":
							_hit(t, side, dmg, false, "  ")
						else:
							var table: Array = (Defs.PUNCH_TABLES if tname == "punch" else Defs.KICK_TABLES)[side]
							_damage(t, Defs.band(table, _roll()), dmg, side == S.REAR, "  ")
					if d["kind"] == "kick" and not t.prone and not t.vehicle and not t.is_out():
						t.pending_psr.append(["getreten", 0])
						_note_psr(t, "getreten: Pilotenprobe am Ende der Phase")
				elif d["kind"] == "kick" and not a.prone:
					a.pending_psr.append(["Tritt verfehlt", 0])
			"push":
				if hit:
					_push(a, t)
					if a.fx.get("throw", false) and not t.prone and not t.is_out():
						t.auto_fall = "Schulterwurf"
				if a.fx.get("throw", false) and not a.prone:
					a.pending_psr.append(["nach dem Schulterwurf", 0])
			"charge":
				if hit:
					_resolve_charge(a, t, d)
				else:
					_log("  %s rennt an %s vorbei." % [a.label, t.label])
			"dfa":
				_resolve_dfa(a, t, d, hit)
	declarations.clear()
	_cur_attacker = -1
	_apply_building_damage()


## Schaden in 5er-Gruppen. table: "full" (normale Tabelle, Seite side), "punch", "kick", "front" (Fahrzeug)
func _grouped(t: Mech, side: int, dmg: int, table: String) -> void:
	# Seit 3.0.0: Infanterie verliert je angefangene 10 Schaden einen Soldaten (nicht je Gruppe)
	if t.infantry:
		_inf_loss(t, ceili(dmg / 10.0), "  ")
		return
	while dmg > 0 and not t.is_out():
		var g := mini(5, dmg)
		dmg -= g
		if t.vehicle:
			_vhit(t, side, g, "  ")
		elif table == "full":
			_hit(t, side, g, false, "  ")
		else:
			var tab: Array = (Defs.PUNCH_TABLES if table == "punch" else Defs.KICK_TABLES)[side]
			_damage(t, Defs.band(tab, _roll()), g, side == S.REAR, "  ")


func _resolve_charge(a: Mech, t: Mech, d: Dictionary) -> void:
	var dmg: int = d["damage"]
	_log("  %d Schaden (%d t ÷ 10 × %d Felder) in 5er-Gruppen, normale Treffertabelle." % [dmg, a.tonnage, a.hexes_moved])
	_grouped(t, d["side"], dmg, "full")
	var own: int = d["self"]
	_log("  %s nimmt selbst %d Schaden (%d t ÷ 10)." % [a.label, own, t.tonnage])
	var keep := _cur_attacker
	_cur_attacker = -1
	_grouped(a, S.FRONT, own, "full")
	_cur_attacker = keep
	if not t.is_out():
		var old := t.pos
		if _displace(t, HexMap.dir_towards(a.pos, t.pos), "gerammt") and not a.is_out():
			a.pos = old
			_log("  %s rückt nach." % a.label)
		if not t.prone and not t.is_out():
			t.pending_psr.append(["gerammt", Defs.CHARGE_PSR])
			_note_psr(t, "gerammt: Pilotenprobe am Ende der Phase")
	if not a.prone and not a.is_out():
		a.pending_psr.append(["selbst gerammt", Defs.CHARGE_PSR])


func _resolve_dfa(a: Mech, t: Mech, d: Dictionary, hit: bool) -> void:
	var dir := HexMap.dir_towards(a.pos, t.pos)
	var old := t.pos
	if hit:
		var dmg: int = d["damage"]
		var tname: String = d["table"]
		_log("  %d Schaden (%d t ÷ 10 × 3) in 5er-Gruppen, %s." % [dmg, a.tonnage,
			{"punch": "Schlagtabelle", "rear": "normale Treffertabelle, Heckspalte", "front": "vordere Spalte"}[tname]])
		if tname == "rear":
			_grouped(t, S.REAR, dmg, "full")
		elif tname == "front":
			_grouped(t, S.FRONT, dmg, "full")
		else:
			_grouped(t, d["side"], dmg, "punch")
		var own: int = d["self"]
		_log("  %s landet hart: %d Schaden (%d t ÷ 5) auf die Beine." % [a.label, own, a.tonnage])
		var keep := _cur_attacker
		_cur_attacker = -1
		_grouped(a, S.FRONT, own, "kick")
		_cur_attacker = keep
		if not t.is_out():
			var moved := _displace(t, dir, "vom Todessprung getroffen")
			if not moved:
				moved = _displace(t, posmod(dir + 1, 6), "vom Todessprung getroffen") or _displace(t, posmod(dir - 1, 6), "vom Todessprung getroffen")
			if moved and not a.is_out():
				a.pos = old
				_log("  %s landet in %s." % [a.label, map.describe(old)])
			if not t.prone and not t.is_out() and not t.vehicle:
				t.pending_psr.append(["Todessprung getroffen", Defs.DFA_TARGET_PSR])
				_note_psr(t, "vom Todessprung getroffen: Pilotenprobe am Ende der Phase")
		if not a.prone and not a.is_out():
			a.pending_psr.append(["nach dem Todessprung", Defs.DFA_SELF_PSR])
		return
	# Verfehlt: das Ziel weicht in ein freies Nachbarfeld aus, der Springer landet dort und stürzt
	var best := Vector2i(-1, -1)
	for k in 6:
		var n := HexMap.neighbor(t.pos, k)
		if map.in_bounds(n) and unit_at(n) == null and n != a.pos and absi(map.lvl(n) - map.lvl(t.pos)) <= 1:
			if best.x < 0 or map.lvl(n) == map.lvl(t.pos):
				best = n
	if best.x >= 0 and not t.is_out():
		t.pos = best
		a.pos = old
		_log("  %s weicht nach %s aus, %s schlägt in %s auf." % [t.label, map.describe(best), a.label, map.describe(old)])
	if not a.is_out():
		_fall(a, Defs.DFA_MISS_LEVELS, "Todessprung verfehlt", S.REAR)


func _push(a: Mech, t: Mech) -> void:
	var old := t.pos
	if _displace(t, HexMap.dir_towards(a.pos, t.pos), "gestoßen"):
		a.pos = old
		_log("  %s rückt nach." % a.label)
	if not t.prone and not t.is_out():
		t.pending_psr.append(["gestoßen", 0])


## Seit 2.2.0: Versetzung nach Stoßen, Rammen oder Todessprung (Total Warfare S. 151).
## Ins freie Nachbarfeld in Richtung dir; höchstens 2 Stufen hinauf (Fahrzeuge 1), beliebig tief hinab.
## Ab 2 Stufen tiefer stürzt die Einheit (Schaden × (Stufen + 1)). Besetzte Felder: keine Versetzung.
func _displace(u: Mech, dir: int, why: String) -> bool:
	var dest := HexMap.neighbor(u.pos, dir)
	if not map.in_bounds(dest) or unit_at(dest) != null:
		_log("  %s kann nicht ausweichen." % u.label)
		return false
	if map.is_building(dest):
		_log("  %s kann nicht ausweichen (Gebäude)." % u.label)
		return false
	var drop := map.lvl(u.pos) - map.lvl(dest)
	if drop < -(1 if u.vehicle else 2):
		_log("  %s kann nicht ausweichen (Hang zu steil)." % u.label)
		return false
	if u.vehicle and map.enter_cost(dest, dest, false, u.motive) < 0:
		_log("  %s kann nicht ausweichen (Gelände unpassierbar)." % u.label)
		return false
	u.pos = dest
	_log("  %s wird nach %s versetzt (%s)%s." % [u.label, map.describe(dest), why, (", %d Stufen tiefer" % drop) if drop >= 2 else ""])
	# Seit 2.3.0: ins tiefe Wasser gestoßen = Sturz, ins flache eine Pilotenprobe
	var wdp := water_depth(u)
	if wdp >= 2 and drop < 2 and not u.prone and not u.is_out():
		_fall(u, 0, "ins tiefe Wasser gestoßen")
		u.pending_psr.clear()
	elif wdp == 1 and not u.prone and not u.is_out():
		u.pending_psr.append(["ins Wasser gestoßen", Defs.PSR_WATER_DEPTH[1]])
	if drop >= 2 and not u.is_out():
		if u.vehicle:
			var dmg := ceili(u.tonnage / 10.0) * (drop + 1)
			_log("  %s stürzt %d Stufen tief: %d Schaden." % [u.label, drop, dmg])
			var keep := _cur_attacker
			_cur_attacker = -1
			_grouped(u, S.FRONT, dmg, "full")
			_cur_attacker = keep
		else:
			# auch ein liegender Mech nimmt Sturzschaden
			u.prone = false
			_fall(u, drop, "%d Stufen tief gestürzt" % drop)
			u.pending_psr.clear()
	return true


# =====================================================================
# Ablauf
# =====================================================================

func _start_turn() -> void:
	prev_turn_order = turn_order
	prev_activation = activation
	prev_init_loser = init_loser
	activation = []
	turn += 1
	phase = Phase.MOVEMENT
	declarations.clear()
	aims.clear()
	for u in units:
		var m: Mech = u
		if m.has_moved:
			m.last_mode = m.move_mode
			m.last_hexes = m.hexes_moved
		m.move_mode = M.STAND
		m.hexes_moved = 0
		m.has_moved = false
		m.declared = false
		m.twist = 0
		m.heat_gen = 0
		m.damage_phase = 0
		m.pending_psr.clear()
		m.auto_fall = ""
		m.fired_zones.clear()
		m.fx = m.fx_next
		m.fx_next = {}
		if m.fx.has("extra_heat"):
			m.heat_gen += m.fx["extra_heat"]
	_arrive_reserves()
	_cf_phase = map.cf.duplicate()
	_roll_order()
	_log("══ Zug %d ══ %s" % [turn, initiative_text()])
	if turn == 1:
		for t in rival_intro:
			_log(t)
	for u in units:
		var m: Mech = u
		if not _move_eligible(m) and not m.is_out():
			var why := "abgeschaltet" if m.shutdown else ("Pilot bewusstlos" if m.unconscious else "bewegungsunfähig")
			_log("%s kann sich nicht bewegen (%s)." % [m.label, why])
	_draw_cards()
	_boss_turn_start()


# =====================================================================
# Aktionskarten
# =====================================================================

## Seit 3.12.0: Das Deck gehört der Lanze. Jede eigene Einheit kann die eine Karte der Runde spielen;
## das Deck hängt weiter am Hauptmech (Kommandeur, seine Taktik zählt).
func deck_of(m: Mech) -> Deck:
	if m == null:
		return null
	if decks.has(m.uid):
		return decks[m.uid]
	for uid in decks:
		var owner := unit(uid)
		if owner != null and owner.team == m.team:
			return decks[uid]
	return null


## Einheit, an der das Deck hängt (der Kommandeur)
func deck_holder(m: Mech) -> Mech:
	if m == null:
		return null
	if decks.has(m.uid):
		return m
	for uid in decks:
		var owner := unit(uid)
		if owner != null and owner.team == m.team:
			return owner
	return null


func card_record(m: Mech, id: String, action: String) -> void:
	if m != null:
		RunLog.line("Karte | R%d | %s | %s | %s" % [turn, m.get_meta("radio", m.label), id, action])


func card_available(m: Mech, index: int) -> void:
	var key := "%d/%d" % [m.uid, index]
	if not card_seen.has(key):
		card_seen[key] = true
		card_record(m, deck_of(m).hand[index], "spielbar")


func _draw_cards() -> void:
	card_seen.clear()
	for uid in decks:
		var m := unit(uid)
		var d: Deck = decks[uid]
		# Taktik 4: eine markierte Karte bleibt auf der Hand
		d.end_round(m != null and m.tactics >= Cards.TACTICS_HOLD)
		if not d.hand.is_empty():
			card_record(unit(hold_by) if hold_by >= 0 else m, d.hand[0], "gehalten")
		hold_by = -1
		if m == null:
			continue
		# Seit 3.12.0: Fällt der Kommandeur aus, zieht die Lanze weiter; Belastungen treffen den Ziehenden
		var drawer := m
		if m.is_out():
			drawer = null
			for u in team_units(m.team, true):
				drawer = u
				break
		if drawer == null:
			continue
		var n := 1 if m.fx.get("draw_one", false) else (draw_base + (1 if m.tactics >= Cards.TACTICS_DRAW3 else 0))
		var got := d.draw(n)
		if got.is_empty():
			continue
		_log("%s zieht: %s." % [drawer.label, ", ".join(got.map(func(c): return Cards.card_name(c)))])
		for c in got:
			card_record(drawer, c, "gezogen")
			_on_draw(drawer, c)


## Belastungskarten wirken beim Ziehen
func _on_draw(m: Mech, id: String) -> void:
	match id:
		"burden_gyro":
			m.fx["gyro_psr"] = true
		"burden_patch":
			var zs: Array = []
			for z in m.zones:
				if not m.zones[z]["destroyed"] and m.zones[z]["armor"] > 0:
					zs.append(z)
			if not zs.is_empty():
				var z: String = zs[rng.randi_range(0, zs.size() - 1)]
				m.zones[z]["armor"] = maxi(0, m.zones[z]["armor"] - 3)
				_log("  Billig geflickt: %s verliert 3 Panzerung." % Defs.ZONE_NAMES[z])
		"burden_jam":
			var ws: Array = []
			for w in m.weapons():
				if Defs.WEAPONS[w["id"]].get("ammo", false) and m.ammo_left(w["id"]) > 0 and not ws.has(w["id"]):
					ws.append(w["id"])
			if not ws.is_empty():
				var wid: String = ws[rng.randi_range(0, ws.size() - 1)]
				m.fx["jam"] = wid
				_log("  Klemmende Zufuhr: %s feuert diese Runde nicht." % Defs.COMPONENTS[wid]["short"])
		"burden_nightmare":
			_add_tn(m, Defs.STEP, "Albtraum")
			m.fx["psr_all"] = m.fx.get("psr_all", 0) + Defs.STEP


func _add_tn(m: Mech, v: int, name: String) -> void:
	m.fx["tn_mod"] = m.fx.get("tn_mod", 0) + v
	var names: Array = m.fx.get("tn_names", [])
	names.append(name)
	m.fx["tn_names"] = names


## Warum die Karte (Index in der Hand) gerade nicht gespielt werden kann; "" = spielbar
func card_check(m: Mech, index: int) -> String:
	var d := deck_of(m)
	if d == null or index < 0 or index >= d.hand.size():
		return "Keine Karte."
	var id: String = d.hand[index]
	var c: Dictionary = Cards.CARDS[id]
	if c["phase"] == "burden":
		return "Belastungskarte, nicht spielbar."
	if d.played:
		return "In dieser Runde wurde schon eine Karte gespielt."
	if is_over() or m.is_out() or not human[m.team]:
		return "Das Gefecht ist vorbei."
	if not Cards.equipment_ok(id, m):
		return "Dem Mech fehlt die nötige Ausrüstung."
	match c["phase"]:
		"move":
			if phase != Phase.MOVEMENT:
				return "Nur in der Bewegungsphase."
			if m.has_moved:
				return "Nur bevor die Einheit zieht."
		"start":
			if phase != Phase.MOVEMENT:
				return "Nur zu Beginn der Bewegungsphase."
			for u in units:
				if (u as Mech).has_moved:
					return "Es hat schon jemand gezogen."
		"weapons":
			if phase != Phase.WEAPONS:
				return "Nur in der Waffenphase."
			if m.declared:
				return "Nur bevor die Einheit ihre Waffen erklärt."
		"physical":
			if phase != Phase.PHYSICAL:
				return "Nur in der Nahkampfphase."
			if m.declared:
				return "Nur bevor die Einheit ihren Nahkampf erklärt."
	match id:
		"cover_fire":
			if team_units(m.team, true).size() < 2:
				return "Kein Verbündeter für Deckungsfeuer."
		"salvage_window":
			if not salvage_allowed or salvage_window:
				return "Kein weiteres Bergungsfenster in diesem Einsatz."
		"situational":
			if not turn_order.has(m.uid) or not slot_uids.has(m.uid) or turn_order.back() == m.uid:
				return "Diese Einheit kann ihren Zug nicht weiter aufschieben."
		"headshot":
			var any := false
			for e in enemies_of(m):
				if (e as Mech).immobile_target() or (e as Mech).prone:
					any = true
			if not any:
				return "Kein liegendes oder bewegungsunfähiges Ziel."
	if c.get("shot", false) and _card_shot_key(m, id) == "":
		return "Keine passende Waffe."
	return ""


## Waffe, auf die eine Einzelschuss-Karte wirkt: die stärkste passende
func _card_shot_key(m: Mech, id: String) -> String:
	var best := ""
	var best_dmg := -1.0
	for w in m.weapons():
		var wd: Dictionary = Defs.WEAPONS[w["id"]]
		if not m.can_fire_weapon(w["id"]):
			continue
		if id == "overload" and (wd.get("ammo", false)):
			continue
		if id == "save_ammo" and not wd.get("ammo", false):
			continue
		var dmg: float = wd["damage"] * wd.get("missiles", 1)
		if dmg > best_dmg:
			best_dmg = dmg
			best = w["key"]
	return best


## Waffe, auf die eine gespielte Einzelschuss-Karte wirkt (für die Anzeige)
func card_shot_text(m: Mech) -> String:
	var shot: Dictionary = m.fx.get("shot", {})
	if shot.is_empty():
		return ""
	var w := m.weapon_by_key(shot["key"])
	if w.is_empty():
		return ""
	return "%s wirkt auf %s (%s)" % [Cards.card_name(shot["card"]), Defs.COMPONENTS[w["id"]]["short"], Defs.ZONE_NAMES[w["zone"]]]


## Kartenwert für diesen Piloten (Grundwert + Taktik, seit 1.2.0)
static func cv(m: Mech, id: String) -> int:
	return Cards.value(id, m.tactics)


func play_card(m: Mech, index: int) -> String:
	var err := card_check(m, index)
	if err != "":
		return err
	var d := deck_of(m)
	card_available(m, index)
	var id := d.play(index)
	card_record(m, id, "gespielt")
	last_card_info = ""
	_log("%s spielt %s." % [m.label, Cards.card_name(id)])
	match id:
		"cover_fire":
			for ally in team_units(m.team, true):
				if ally != m:
					ally.fx["tmm_bonus"] = cv(m, id)
					ally.fx["tmm_name"] = "Deckungsfeuer"
			_add_tn(m, Defs.STEP, "Deckungsfeuer")
			m.fx["cover_fire"] = true
		"salvage_window":
			salvage_window = true
			_add_tn(m, Defs.STEP, "Bergungsfenster")
		"steady":
			_add_tn(m, -cv(m, id), "Ruhige Hand")
			m.fx["max_weapons"] = 2
		"maras_lesson":
			_add_tn(m, -cv(m, id), "Maras Lektion")
		"maras_legacy":
			_add_tn(m, -cv(m, id), "Maras Vermächtnis")
			m.fx["cool"] = int(m.fx.get("cool", 0)) + 4
		"full_throttle":
			m.fx["run_bonus"] = cv(m, id)
			m.heat_gen += 3
		"juke":
			m.fx["tmm_bonus"] = cv(m, id)
			m.fx["tmm_name"] = "Haken schlagen"
			_add_tn(m, Defs.STEP, "Haken schlagen")
		"coolant":
			m.fx["cool"] = cv(m, id)
		"brace":
			m.fx["psr_bonus"] = cv(m, id)
			m.fx["no_physical"] = true
		"second_look":
			m.fx["reroll"] = true
		"target_lock", "overload", "headshot", "focus", "save_ammo":
			m.fx["shot"] = {"key": _card_shot_key(m, id), "card": id}
			last_card_info = card_shot_text(m)
		"alpha":
			_add_tn(m, -cv(m, id), "Alpha-Schlag")
			m.fx["heat_mult"] = 1.5
		"missile_lane":
			m.fx["cluster_bonus"] = cv(m, id)
			m.fx["double_ammo"] = true
		"jet_overdrive":
			m.fx["jump_bonus"] = cv(m, id)
			m.fx["jet_risk"] = true
		"hold":
			m.fx["hold"] = true
			m.fx["hold_v"] = cv(m, id)
		"situational":
			turn_order.erase(m.uid)
			turn_order.append(m.uid)
			_set_move_order()
			deck_holder(m).fx_next["draw_one"] = true
			_log("  Lagebild: %s zieht und erklärt zuletzt." % m.label)
		"intercept":
			var lines: Array = []
			for dd in declarations:
				var a := unit(dd["a"])
				if a.team != m.team:
					lines.append("%s → %s: %s (Zielwert %d)" % [a.label, unit(dd["t"]).label,
						Defs.COMPONENTS[dd["wid"]]["short"], dd["tn"]])
			if lines.is_empty():
				lines.append("Kein Gegner schießt in dieser Runde.")
			for l in lines:
				_log("  Funk: " + l)
			last_card_info = "
".join(lines)
		"ram":
			m.fx["ram"] = true
			m.fx["ram_pct"] = cv(m, id)
		"shoulder_throw":
			m.fx["throw"] = true
			m.fx["throw_v"] = cv(m, id)
		"field_repair":
			m.fx["repair"] = true
			m.fx["repair_v"] = cv(m, id)
			m.fx_next["no_run"] = true
		"dump_ammo":
			var best: Dictionary = {}
			var best_v := 0
			for z in m.zones:
				for c in m.zones[z]["comps"]:
					var cd: Dictionary = Defs.COMPONENTS[c["id"]]
					if cd.get("ammo", false) and not c["destroyed"] and c["shots"] * cd["shot_damage"] > best_v:
						best_v = c["shots"] * cd["shot_damage"]
						best = c
			if not best.is_empty():
				_log("  %s abgeworfen (%d Schuss)." % [Defs.COMPONENTS[best["id"]]["name"], best["shots"]])
				best["shots"] = 0
		"restart":
			m.fx["restart"] = true
		"adrenaline":
			m.fx["adrenaline"] = true
	if id == "situational":
		_advance()
	changed.emit()
	return ""


## Reaktor-Neustart: gespielt oder auf der Hand, wenn der Mech abgeschaltet ist
func _try_card_restart(m: Mech) -> void:
	if not m.shutdown:
		return
	var d := deck_of(m)
	var armed: bool = m.fx.get("restart", false)
	if not armed and d != null and not d.played and d.hand.has("restart"):
		d.play(d.hand.find("restart"))
		_log("%s spielt Reaktor-Neustart." % m.label)
		armed = true
	if armed:
		m.fx.erase("restart")
		m.shutdown = false
		m.fx_next["extra_heat"] = m.fx_next.get("extra_heat", 0) + 5
		_log("%s: Reaktor-Neustart, der Reaktor läuft wieder (+5 Hitze nächste Runde)." % m.label)


# =====================================================================
# Boss
# =====================================================================

func _boss_turn_start() -> void:
	var b := unit(boss_uid)
	if b == null or b.is_out():
		return
	var cond := b.condition()
	if "coward" in boss_cards and cond < _boss_cond - 0.001 and turn > 1:
		b.fx["tmm_bonus"] = Defs.STEP
		b.fx["tmm_name"] = "Feiger Hund"
		b.fx["coward"] = true
		_log("%s (Feiger Hund): Er hat Schaden genommen und weicht aus." % b.label)
	_boss_cond = cond


## Lässt die KI handeln und schaltet Phasen weiter, bis eine Eingabe des Spielers nötig ist.
## Seit 3.0.2: anhalten, wenn im neuen Zug zuerst die KI zieht und ein Mensch mitspielt
func _should_hold() -> bool:
	if not (human[0] or human[1]) or move_sequence.is_empty():
		return false
	return not human[move_sequence[0]]


func release_hold() -> void:
	if not hold_for_report:
		return
	hold_for_report = false
	_advance()


func _advance() -> void:
	_advance_loop()
	_radio_flush()


func _advance_loop() -> void:
	if hold_for_report:
		return
	var guard := 0
	while guard < 100000:
		guard += 1
		if _check_end():
			return
		match phase:
			Phase.MOVEMENT:
				if move_slot >= move_sequence.size():
					_begin_weapons()
					continue
				var team: int = move_sequence[move_slot]
				var cands: Array = []
				for u in team_units(team, true):
					if can_move_now(u):
						cands.append(u)
				if cands.is_empty():
					move_slot += 1
					continue
				if human[team]:
					return
				cands.sort_custom(func(x, y): return (x as Mech).walk_mp() < (y as Mech).walk_mp())
				ai_move(cands[0])
			Phase.WEAPONS:
				if _advance_declarations():
					return
				_resolve_weapons()
				var before_checks := log_lines.size()
				_resolve_psrs()
				if log_lines.size() != before_checks:
					_checkpoint("settled")
				_begin_physical()
			Phase.PHYSICAL:
				if _advance_declarations():
					return
				_resolve_physical()
				_resolve_psrs()
				if _check_end():
					return
				_heat_phase()
				if _check_end():
					return
				_end_phase()
				if _check_end():
					return
				_radio_flush()
				_start_turn()
				if _should_hold():
					hold_for_report = true
					return
			Phase.OVER:
				return


## Erklärungen folgen der Initiative. Der Schaden bleibt je Phase gleichzeitig.
## Alte Spielstände beenden ihre laufende Runde in der alten Reihenfolge.
func _advance_declarations() -> bool:
	var waiting := false
	var order := turn_order if not turn_order.is_empty() else units.map(func(m): return m.uid)
	for uid in order:
		var m := unit(uid)
		if m.declared or not m.can_act():
			continue
		if phase == Phase.PHYSICAL and physical_options(m).is_empty():
			m.declared = true
			continue
		if human[m.team]:
			if not turn_order.is_empty():
				return true
			waiting = true
		elif phase == Phase.WEAPONS:
			ai_declare_weapons(m)
		else:
			ai_declare_physical(m)
	return waiting


func _begin_weapons() -> void:
	phase = Phase.WEAPONS
	declarations.clear()
	_cf_phase = map.cf.duplicate()
	for u in units:
		var m: Mech = u
		m.declared = false
		m.damage_phase = 0


func _begin_physical() -> void:
	phase = Phase.PHYSICAL
	declarations.clear()
	_cf_phase = map.cf.duplicate()
	for u in units:
		var m: Mech = u
		m.declared = false
		m.damage_phase = 0


## Seit 3.0.2: Hitzevorschau für die Endphase (wie _heat_phase). extra = zusätzliche Hitze,
## etwa gewählte Waffen. Gibt {gen, diss, next, reactor, idle} zurück; idle = Stand bei Stehen ohne Feuer.
func heat_forecast(m: Mech, extra := 0, destination := Vector2i(-1, -1)) -> Dictionary:
	if m.vehicle:
		return {"gen": 0, "diss": 0, "next": 0, "reactor": 0, "idle": 0}
	var base := Defs.ENGINE_HIT_HEAT * m.reactor_hits()
	var diss: int = m.cooling() + m.fx.get("cool", 0)
	if m.heat >= 5 and m.get_meta("specialty", "") == "thermal":
		diss += 1
	var eh: int = Defs.ENV[env].get("heat", 0)
	if eh > 0:
		base += eh
	elif eh < 0:
		diss -= eh
	# Für ein geplantes Ziel gehen wir von einer erfolgreichen Bewegung aus.
	var moving := destination.x >= 0
	var pos := destination if moving else m.pos
	var depth := map.depth_at(pos)
	if depth > 0:
		diss += m.water_cooling(depth >= 2 or (m.prone and not moving))
	if map.burning(pos):
		base += FIRE_HEAT
	var gen := base + m.heat_gen + extra
	return {"gen": gen, "diss": diss, "next": maxi(0, m.heat + gen - diss),
		"reactor": Defs.ENGINE_HIT_HEAT * m.reactor_hits(), "idle": maxi(0, m.heat + base - diss)}


## Seit 3.0.2: Hinweis bei Reaktorschaden: Hitze je Runde und ob auch Stehen nicht mehr reicht. "" ohne Reaktortreffer.
func reactor_text(m: Mech) -> String:
	if m.vehicle or m.reactor_hits() <= 0:
		return ""
	var f := heat_forecast(m)
	var t := "Reaktor %d/3: +%d Hitze je Runde · stehend ohne Feuer nächster Zug ≈ %d" % [m.reactor_hits(), f["reactor"], f["idle"]]
	# Schon im Stehen steigt die Hitze, oder nächsten Zug steht auch ohne Feuer eine Abschaltprobe an
	if f["reactor"] > f["diss"] or f["idle"] >= Defs.SHUTDOWN_CHECKS[-1][0]:
		t += "\n⚠ Abschalten droht auch im Stehen." + (" Rückzug erwägen." if boss_uid < 0 else "")
	return t


func _heat_phase() -> void:
	_cur_attacker = -1
	_log("— Hitze —")
	for u in units:
		var m: Mech = u
		if m.is_out():
			continue
		if m.vehicle:
			m.heat_gen = 0
			continue
		var forecast := heat_forecast(m)
		var gen: int = forecast.gen
		var diss: int = forecast.diss
		if m.fx.has("cool"):
			_log("%s: Kühlmittel geflutet (−%d)." % [m.label, m.fx["cool"]])
		if map.burning(m.pos):
			_log("%s steht im Feuer: +%d Hitze." % [m.label, FIRE_HEAT])
		var old := m.heat
		m.heat = forecast.next
		if gen > 0 or old > 0:
			_log("%s: Hitze %d + %d − %d Kühlung = %d." % [m.label, old, gen, diss, m.heat])
		m.heat_gen = 0
		if m.shutdown:
			if m.heat >= Defs.AUTO_SHUTDOWN_HEAT:
				pass
			elif m.heat < 14:
				m.shutdown = false
				_log("%s fährt den Reaktor wieder hoch." % m.label)
			else:
				var tn := Defs.shutdown_tn(m.heat)
				var r := _roll()
				if Defs.success(r, tn):
					m.shutdown = false
					_log("%s fährt den Reaktor wieder hoch (Wurf %s, nötig %s)." % [m.label, Defs.roll_text(r), Defs.need_text(tn)])
				else:
					_log("%s bleibt abgeschaltet (Wurf %s, nötig %s)." % [m.label, Defs.roll_text(r), Defs.need_text(tn)])
		elif m.heat >= Defs.AUTO_SHUTDOWN_HEAT:
			_log("%s überhitzt (%d) und schaltet automatisch ab!" % [m.label, m.heat])
			_shutdown(m)
		elif m.heat >= 14:
			var tn := Defs.shutdown_tn(m.heat)
			var r := _roll()
			if Defs.success(r, tn):
				_log("%s vermeidet das Abschalten (Wurf %s, nötig %s)." % [m.label, Defs.roll_text(r), Defs.need_text(tn)])
			else:
				_log("%s schaltet wegen Hitze ab (Wurf %s, nötig %s)!" % [m.label, Defs.roll_text(r), Defs.need_text(tn)])
				_shutdown(m)
		if m.heat >= 19 and m.total_ammo() > 0:
			var tn := Defs.ammo_tn(m.heat)
			var r := _roll()
			if not Defs.success(r, tn):
				_log("%s: Munition kocht durch (Wurf %s, nötig %s)!" % [m.label, Defs.roll_text(r), Defs.need_text(tn)])
				if m.cook_off(rng):
					_process_events(m)
			else:
				_log("%s: Munition hält (Wurf %s, nötig %s)." % [m.label, Defs.roll_text(r), Defs.need_text(tn)])
		if not m.has_intact("life_support") and m.heat >= 15 and not m.is_out():
			_pilot_hit(m, 2 if m.heat >= 26 else 1, "Lebenserhaltung ausgefallen, Hitze %d" % m.heat)
		_try_card_restart(m)
	_resolve_psrs()


func _shutdown(m: Mech) -> void:
	_radio(m, 2, "shutdown")
	if not m.prone and not _psr(m, Defs.PSR_SHUTDOWN, "Reaktor schaltet ab"):
		_fall(m, 0, "Abschaltung")
	m.shutdown = true


func _end_phase() -> void:
	for m in team_units(0, false):
		if m.fx.get("cover_fire", false) and first_contact > 0:
			engaged[m.uid] = true
	for u in units:
		var m: Mech = u
		if m.vehicle and m.crew_stunned > 0:
			m.crew_stunned -= 1
		if m.fx.get("repair", false) and not m.is_out():
			var best := ""
			var best_gap := 0
			for z in m.zones:
				var zd: Dictionary = m.zones[z]
				if not zd["destroyed"] and zd["armor_max"] - zd["armor"] > best_gap:
					best_gap = zd["armor_max"] - zd["armor"]
					best = z
			if best != "":
				var add := mini(int(m.fx.get("repair_v", 5)), best_gap)
				m.zones[best]["armor"] += add
				_log("%s: Notreparatur, %s +%d Panzerung." % [m.label, Defs.ZONE_NAMES[best], add])
	for u in units:
		var m: Mech = u
		if m.is_out() or not m.unconscious:
			continue
		var tn := Defs.consciousness_tn(m.injuries)
		var r := _roll()
		if m.fx.get("adrenaline", false):
			_use_adrenaline(m)
			r = Defs.DIE
		if Defs.success(r, tn):
			m.unconscious = false
			m.unconscious_rounds = 0
			_log("Pilot von %s kommt wieder zu sich (Wurf %s, nötig %s)." % [m.label, Defs.roll_text(r), Defs.need_text(tn)])
		else:
			m.unconscious_rounds += 1
			_log("Pilot von %s bleibt bewusstlos (Wurf %s, nötig %s, Runde %d/%d)." % [m.label, Defs.roll_text(r), Defs.need_text(tn),
				m.unconscious_rounds, Defs.KO_ROUNDS])
			if m.unconscious_rounds >= Defs.KO_ROUNDS:
				m.knocked_out = true
				m.set_meta("out_logged", true)
				_anim_add({"k": "out", "t": m.uid})
				_log("    ✖ %s gilt als besiegt (Pilot %d Runden bewusstlos)." % [m.label, Defs.KO_ROUNDS])
	_fire_phase()
	_nemesis_check()
	_withdraw_check()
	_hold_check()
	_contract_round()
	if result == -2:
		_stalemate_check()


## Seit 3.7.0: Zwangsrückzug (Total Warfare S. 258). Kampfunfähige Einheiten eines KI-Teams ziehen sich
## zum eigenen Kartenrand zurück. Ausgenommen: Boss, Brakk, Attentatsziel und wer schon so ins Gefecht kam.
func can_withdraw(m: Mech) -> bool:
	if m.team < 0 or m.team > 1 or not withdraw[m.team] or human[m.team]:
		return false
	return not (m.uid == boss_uid or m.uid == target_uid or m.has_meta("nemesis") or _cripple_exempt.has(m.uid))


func _withdraw_check() -> void:
	for u in units:
		var m: Mech = u
		if m.is_out() or m.has_meta("withdrawing") or not can_withdraw(m):
			continue
		var why := m.crippled()
		if why == "":
			continue
		m.set_meta("withdrawing", true)
		_log("⚑ %s ist kampfunfähig (%s) und zieht sich zum Kartenrand zurück." % [m.label, why])


## Seit 3.7.0: nach dem Zurücknehmen einer Bewegung (der Stand davor ist schon wiederhergestellt)
func note_undo(label: String) -> void:
	undo_left = maxi(0, undo_left - 1)
	begin_input()
	_log("↶ Bewegung von %s zurückgenommen (noch %d×)." % [label, undo_left])
	changed.emit()


## Kartenreihe, über die ein Team das Schlachtfeld verlässt (Team 1 oben, Team 0 unten)
func home_row(team: int) -> int:
	return 0 if team == 1 else map.height - 1


## Wer sich zurückzieht und den eigenen Kartenrand erreicht, verlässt das Schlachtfeld.
## Er zählt als besiegt (Erfahrung für den, der ihn zuletzt getroffen hat), hinterlässt aber kein Wrack.
func _withdraw_exit(m: Mech) -> void:
	if not m.has_meta("withdrawing") or m.is_out() or m.pos.y != home_row(m.team):
		return
	m.knocked_out = true
	m.set_meta("fled", true)
	m.set_meta("withdrew", true)
	m.set_meta("out_logged", true)
	kill_by[m.uid] = int(m.get_meta("last_by", -1))
	_anim_add({"k": "out", "t": m.uid})
	_log("⚑ %s verlässt das Schlachtfeld. Kein Wrack zum Bergen." % m.label)
	_radio(unit(kill_by[m.uid]), 3, "fled")
	_radio(m, 4, "flee")


# =====================================================================
# Seit 3.10.0: gezielter Schuss (N3) und Pilotenmerkmale (R1)
# =====================================================================

## Merkmale verschieben Zielwerte um so viel (W20)
const TRAIT_STEP := 2
## TW: Kopf +3 statt −4 (auf W20 umgerechnet wie die anderen Zuschläge)
const AIM_HEAD_MOD := 6
## W20-Wurf, ab dem die gewählte Zone sitzt (TW: 6–8 auf 2W6 ≈ 45 %)
const AIM_NEED := 12
const AIM_NEED_SHARP := 9
const AIM_ZONES := ["KO", "MT", "LT", "RT", "LA", "RA", "LB", "RB"]


## Kann m gezielt auf t schießen (Waffe egal)?
func can_aim(m: Mech, t: Mech) -> bool:
	return m != null and t != null and t.team != m.team and t.aimable() and not m.infantry


## Gezielten Schuss setzen (zone "" = aus). Gilt für alle direkten Waffen auf dieses Ziel.
func set_aim(m: Mech, t_uid: int, zone: String) -> String:
	var t := unit(t_uid)
	if zone == "":
		aims.erase(m.uid)
		changed.emit()
		return ""
	if not can_aim(m, t):
		return "Gezielt schießen geht nur auf einen Mech, der abgeschaltet ist oder dessen Pilot bewusstlos ist."
	if not AIM_ZONES.has(zone):
		return "Unbekannte Zone."
	aims[m.uid] = {"t": t_uid, "zone": zone}
	changed.emit()
	return ""


## Zone, auf die diese Waffe von m auf t zielt ("" = normal). Raketen, Flammenwerfer und MG zielen nie (TW: keine Raketenwerfer).
func aimed_zone(m: Mech, t: Mech, wid: String) -> String:
	var a: Dictionary = aims.get(m.uid, {})
	if a.is_empty() or int(a["t"]) != t.uid or not t.aimable():
		return ""
	if Defs.WEAPONS[wid].has("missiles"):
		return ""
	return a["zone"]


# =====================================================================
# Seit 3.9.0: Feuer und Rauch (nach Tactical Operations, vereinfacht, auf W20 umgerechnet)
# =====================================================================

## Zielwerte (W20) für das Zünden
const FIRE_FLAMER_HIT := 9
const FIRE_FLAMER_MISS := 13
const FIRE_STRAY := 13
const FIRE_WRECK := 11
## Ausbreitung: mit dem Wind und schräg dazu
const FIRE_SPREAD := 14
const FIRE_SPREAD_SIDE := 17
## Mech im brennenden Feld: Hitze in der Hitzephase; Fahrzeuge nehmen Schaden, Gebäude verlieren Festigkeit
const FIRE_HEAT := 5
const FIRE_VEHICLE_DMG := 2
const FIRE_BUILDING_CF := 5
## Umgebung: nass schwerer, trocken leichter (auf den Zielwert)
const FIRE_ENV := {"rain": 4, "storm": 4, "ice": 6, "swamp": 3, "desert": -3, "volcano": -4}


static func hex_name(p: Vector2i) -> String:
	return "%02d%02d" % [p.x + 1, p.y + 1]


## Feuer legen mit einem Wurf (W20 ≥ Zielwert). true = es brennt.
func _try_ignite(p: Vector2i, tn: int, why: String) -> bool:
	if map == null or not map.flammable(p) or map.burning(p):
		return false
	tn = clampi(tn + int(FIRE_ENV.get(env, 0)), 2, Defs.DIE)
	var r := _roll()
	if not Defs.success(r, tn):
		return false
	map.ignite(p)
	_log("Feuer: %s bei %s brennt (%s, Wurf %s, nötig %s). Wind nach %s." % [HexMap.T_NAMES[map.t_at(p)], hex_name(p), why,
		Defs.roll_text(r), Defs.need_text(tn), HexMap.DIR_NAMES[map.wind]])
	_anim_add({"k": "fire", "p": p})
	return true


func _fire_phase() -> void:
	if map == null or not map.any_fire():
		return
	var keep := _cur_attacker
	_cur_attacker = -1
	# Einheiten im Feuer (Mechs bekommen die Hitze schon in der Hitzephase)
	for u in units:
		var m: Mech = u
		if m.is_out() or not map.burning(m.pos):
			continue
		if m.infantry:
			var n := 1 + (_roll() - 1) / 4
			_log("%s im Feuer: %d Soldaten fallen." % [m.label, n])
			_damage(m, "TR", n, false, "  ")
		elif m.vehicle and not m.is_vtol():
			_log("%s im Feuer: %d Schaden." % [m.label, FIRE_VEHICLE_DMG])
			_vhit(m, S.FRONT, FIRE_VEHICLE_DMG, "  ")
	# Ausbreitung mit dem Wind (vom Stand zu Beginn dieser Phase aus)
	var lit: Array = []
	for i in map.fire.size():
		if map.fire[i] > 0:
			lit.append(Vector2i(i % map.width, i / map.width))
	for p in lit:
		for dd in [0, -1, 1]:
			var q := HexMap.neighbor(p, posmod(map.wind + dd, 6))
			if map.flammable(q) and not map.burning(q):
				_try_ignite(q, FIRE_SPREAD if dd == 0 else FIRE_SPREAD_SIDE, "Funkenflug von %s" % hex_name(p))
	# Abbrennen: Wald wird licht, dann offen; Gebäude verlieren Festigkeit bis zum Einsturz
	for p in lit:
		var i := map.idx(p)
		if map.fire[i] >= HexMap.FIRE_BUILDING:
			var h: int = map.bheight[i]
			if map.damage_building(p, FIRE_BUILDING_CF):
				_collapse(p, h)
			else:
				_log("Brennendes Gebäude bei %s: Festigkeit noch %d/%d." % [hex_name(p), map.cf[i], Defs.BUILDING_CF[map.bclass[i]]])
		elif map.burn_down(p):
			_log("Feuer bei %s ist aus, %s." % [hex_name(p), "der Wald ist licht" if map.t_at(p) == HexMap.T.LIGHT_WOODS else "nur Asche bleibt"])
	map.update_smoke()
	_cur_attacker = keep


## Seit 3.0.0: Der wiederkehrende Gegner (Brakk) flieht, sobald sein Mech unter halber Stärke ist.
## Er zählt dann als besiegt, bringt aber weder Erfahrung noch Bergung.
func _nemesis_check() -> void:
	for u in units:
		var m: Mech = u
		if m.has_meta("nemesis") and not m.is_out() and m.condition() < 0.5:
			m.knocked_out = true
			m.set_meta("fled", true)
			m.set_meta("out_logged", true)
			_anim_add({"k": "out", "t": m.uid})
			_log("⚑ %s dreht ab und flieht vom Schlachtfeld: „Wir sehen uns wieder.“" % m.label)


## Seit 2.5.0: Stellung halten. Am Ende der letzten Runde muss eine eigene Einheit im Gebiet stehen.
func _hold_check() -> void:
	if mission != "hold" or result != -2:
		return
	var held: Mech = null
	for u in team_units(0, true):
		if hold_area.has((u as Mech).pos):
			held = u
			mission_credit[held.uid] = true
	if turn < hold_turns:
		return
	if team_units(0, true).is_empty():
		return
	phase = Phase.OVER
	if held != null:
		result = 0
		result_text = "Stellung gehalten: %d Runden, %s steht im Gebiet. Die Gegner ziehen ab." % [hold_turns, held.label]
	else:
		result = 1
		mission_failed = true
		result_text = "Die Stellung ist verloren: Am Ende von Runde %d steht keine eigene Einheit im Gebiet." % hold_turns
	_log("═══ %s ═══" % result_text)


## Fail-safe: Ändert sich Defs.STALE_ROUNDS Runden lang nichts (Stellungen, Schäden, Pilot, Liegen,
## Abschalten), wird das Gefecht abgebrochen. Gegen die KI zählt es als Niederlage des Spielers.
func _stalemate_check() -> void:
	var parts: Array = []
	for u in units:
		var m: Mech = u
		var sum := 0
		for z in m.zones:
			var zd: Dictionary = m.zones[z]
			sum += zd["armor"] * 7 + zd["rear"] * 11 + zd["structure"] * 13 + (1000 if zd["destroyed"] else 0)
			for c in zd["comps"]:
				sum += int(c["hits"]) * 3 + (17 if c["destroyed"] else 0) + int(c.get("shots", 0))
		parts.append("%d:%s:%d:%d:%s%s%s%s" % [m.uid, str(m.pos), sum, m.injuries, int(m.prone), int(m.unconscious), int(m.shutdown), int(m.is_out())])
	var sig := "|".join(parts)
	if sig == _last_field:
		stale_rounds += 1
	else:
		stale_rounds = 0
		_last_field = sig
	if stale_rounds < Defs.STALE_ROUNDS or result != -2:
		return
	stalemate = true
	phase = Phase.OVER
	if human[0] != human[1]:
		result = 1 if human[0] else 0
		result_text = "Stillstand: %d Runden ohne Veränderung. Das Gefecht wird abgebrochen und gilt als verloren." % Defs.STALE_ROUNDS
	else:
		result = -1
		result_text = "Stillstand: %d Runden ohne Veränderung. Das Gefecht wird abgebrochen, unentschieden." % Defs.STALE_ROUNDS
	_log("═══ %s ═══" % result_text)


func _check_end() -> bool:
	for u in units:
		var m: Mech = u
		if m.is_out() and not m.has_meta("out_logged"):
			m.set_meta("out_logged", true)
			_anim_add({"k": "out", "t": m.uid})
			kill_by[m.uid] = int(m.get_meta("last_by", -1))
			_log("    ✖ %s ist ausgeschaltet (%s)." % [m.label, m.out_reason()])
			if m.is_destroyed() and not m.infantry:
				_try_ignite(m.pos, FIRE_WRECK, "brennendes Wrack")
			_radio(m, 4, "eject" if m.ejected else "out")
			_radio(unit(kill_by[m.uid]), 3, "kill")
	if result != -2:
		phase = Phase.OVER
		return true
	if mission == "evac" and rescue_uid >= 0 and unit(rescue_uid).is_out():
		objectives[0] = {"pos": unit(rescue_uid).pos, "done": false}
		rescue_uid = -1
		_log("Träger ausgefallen · Verletzte erneut aufnehmen!")
	var alive := [team_units(0, true).size(), team_units(1, true).size() + reserves.size()]
	var tgt := unit(target_uid)
	if mission == "assassinate" and tgt != null and tgt.is_out() and alive[0] > 0:
		var shooter := unit(int(kill_by.get(tgt.uid, tgt.get_meta("last_by", -1))))
		if shooter != null and shooter.team == 0:
			mission_credit[shooter.uid] = true
		phase = Phase.OVER
		result = 0
		result_text = "Ziel ausgeschaltet: %s. Die übrigen Gegner ziehen ab." % tgt.label
		_log("═══ %s ═══" % result_text)
		return true
	var boss := unit(boss_uid)
	if boss != null and boss.is_out() and alive[0] > 0:
		phase = Phase.OVER
		result = 0
		result_text = "%s ist ausgeschaltet. Die übrigen Gegner fliehen." % (boss_name if boss_name != "" else boss.label)
		_log("═══ %s ═══" % result_text)
		return true
	if alive[0] > 0 and alive[1] > 0:
		if max_turns > 0 and turn > max_turns:
			phase = Phase.OVER
			result = -1
			result_text = "Zuglimit erreicht. Unentschieden."
			_log("═══ %s ═══" % result_text)
			return true
		return false
	phase = Phase.OVER
	if alive[0] == 0 and alive[1] == 0:
		result = -1
		result_text = "Beide Teams sind ausgeschaltet. Unentschieden."
	else:
		result = 0 if alive[0] > 0 else 1
		result_text = "Sieg für %s nach %d %s." % [team_names[result], turn, "Zug" if turn == 1 else "Zügen"]
	_log("═══ %s ═══" % result_text)
	return true


# =====================================================================
# Proben, Stürze, Pilot
# =====================================================================

## Pilotenprobe: W20 ≥ Pilot + Schäden + Zuschlag. Bewusstlose oder abgeschaltete Mechs scheitern.
func _psr(m: Mech, extra: int, why: String) -> bool:
	var tn: int = m.piloting_base() + m.psr_mod() + extra + m.fx.get("psr_all", 0)
	# Seit 3.10.0: Merkmale
	if m.has_trait("steher"):
		tn -= TRAIT_STEP
	if m.has_trait("draufgaenger"):
		tn += TRAIT_STEP
	if m.unconscious or m.shutdown:
		_log("%s: Pilotenprobe (%s) misslingt automatisch." % [m.label, why])
		return false
	var note := ""
	if m.fx.has("psr_bonus"):
		tn -= m.fx["psr_bonus"]
		m.fx.erase("psr_bonus")
		note = " (Abfangen)"
	var r := _roll()
	var ok := Defs.success(r, tn)
	_log("%s: Pilotenprobe (%s), Zielwert %d%s, Wurf %s – %s." % [m.label, why, tn, note, Defs.roll_text(r),
		"gehalten" if ok else "misslungen"])
	if not ok and m.fx.get("reroll", false):
		m.fx.erase("reroll")
		r = _roll()
		ok = Defs.success(r, tn)
		_log("  Zweiter Blick: neuer Wurf %s – %s." % [Defs.roll_text(r), "gehalten" if ok else "misslungen"])
	return ok


func _use_adrenaline(m: Mech) -> void:
	m.fx.erase("adrenaline")
	post_injuries[m.uid] = post_injuries.get(m.uid, 0) + 1
	_log("  Adrenalin: Der Bewusstseinswurf gelingt (nach dem Kampf +1 Verletzung).")


## Folge eines Treffers direkt beim Treffer vermerken; die Probe selbst steht später auf derselben Berichtsseite
func _note_psr(m: Mech, text: String) -> void:
	_log("      ⚠ %s: %s." % [m.label, text])
	if not m.has_meta("psr_by"):
		m.set_meta("psr_by", _cur_attacker)


## Offene Pilotenproben aller Mechs am Phasenende (automatische Stürze zuerst).
## Proben, die ein Treffer ausgelöst hat, landen im Bericht beim Schützen.
func _resolve_psrs() -> void:
	for u in units:
		var m: Mech = u
		_owner_force = int(m.get_meta("psr_by", -1)) if unit(int(m.get_meta("psr_by", -1))) != null else -1
		if m.has_meta("psr_by"):
			m.remove_meta("psr_by")
		_resolve_psr_one(m)
	_owner_force = -1
	_resolve_psrs_after()


func _resolve_psr_one(m: Mech) -> void:
	var shock := int(_shock.get(m.uid, 0))
	_shock.erase(m.uid)
	if m.is_out() or m.prone or m.vehicle:
		m.pending_psr.clear()
		m.auto_fall = ""
		m.damage_phase = 0
		return
	if m.auto_fall != "":
		var why := m.auto_fall
		m.auto_fall = ""
		m.pending_psr.clear()
		m.damage_phase = 0
		_log("%s fällt automatisch (%s)." % [m.label, why])
		_fall(m, 0, why)
		return
	if m.damage_phase >= psr_threshold(m):
		var extra := ceili(shock / 2.0)
		var reason := "%d Schaden in einer Phase" % m.damage_phase
		if shock > 0:
			reason += " · AK-Erschütterung %d/6 → +%d" % [shock, extra]
		m.pending_psr.append([reason, Defs.PSR_DAMAGE_20 + extra])
	m.damage_phase = 0
	var list: Array = m.pending_psr.duplicate()
	m.pending_psr.clear()
	for p in list:
		if not _psr(m, p[1], p[0]):
			_fall(m, 0, p[0])
			break


## Stürze können neue automatische Stürze auslösen (nur noch stehende Mechs betroffen)
func _resolve_psrs_after() -> void:
	for u in units:
		var m: Mech = u
		m.pending_psr.clear()
		m.damage_phase = 0
		if m.auto_fall != "" and not m.prone and not m.is_out():
			var why := m.auto_fall
			m.auto_fall = ""
			_fall(m, 0, why)
		m.auto_fall = ""


## force_side: Trefferseite vorgeben (verfehlter Todessprung: immer Rücken)
func _fall(m: Mech, levels: int, why: String, force_side := -1) -> void:
	if m.prone or m.is_out():
		return
	_anim_add({"k": "fall", "t": m.uid})
	m.prone = true
	m.twist = 0
	var fr: int = Defs.band(Defs.FALL_BANDS, _roll())
	var side: int = Defs.FALL_SIDE[fr] if force_side < 0 else force_side
	m.facing = posmod(m.facing + Defs.FALL_FACING[fr], 6)
	_radio(m, 2, "fall")
	var dmg := ceili(m.tonnage / 10.0) * (levels + 1)
	_log("%s stürzt (%s) und fällt nach %s: %d Schaden." % [m.label, why, ["vorn", "links", "rechts", "hinten"][side], dmg])
	# Sturzschaden zählt nicht für den, der zuletzt geschossen hat: der Abschuss bleibt bei dem,
	# der den Mech zuletzt getroffen hat (seit 2.0.0; vorher bekam oft der falsche Pilot die XP)
	var att_keep := _cur_attacker
	_cur_attacker = -1
	while dmg > 0 and not m.is_out():
		var g := mini(5, dmg)
		dmg -= g
		var zone: String = _roll_location(side)[0]
		_damage(m, zone, g, side == S.REAR, "  ")
	_cur_attacker = att_keep
	if not m.is_out() and not _psr(m, levels * Defs.PSR_FALL_LEVEL, "Pilot beim Sturz"):
		_pilot_hit(m, 1, "Sturz")


func _pilot_hit(m: Mech, n: int, why: String) -> void:
	if m.pilot_dead():
		return
	m.injuries = mini(m.injuries + n, 6)
	_log("  Pilot von %s verletzt (%s): %d/6." % [m.label, why, m.injuries])
	_radio(m, 2, "hurt")
	if m.injuries >= 6:
		_log("  !! Pilot von %s ist tot." % m.label)
		return
	if m.unconscious:
		return
	var tn := Defs.consciousness_tn(m.injuries)
	if m.has_trait("zaeh"):
		tn -= 3
	if m.has_trait("wehleidig"):
		tn += 3
	var r := _roll()
	if m.fx.get("adrenaline", false):
		_use_adrenaline(m)
		r = Defs.DIE
	if Defs.success(r, tn):
		_log("  Bewusstseinswurf %s (nötig %s): bleibt wach." % [Defs.roll_text(r), Defs.need_text(tn)])
		return
	m.unconscious = true
	m.unconscious_rounds = 0
	_log("  Bewusstseinswurf %s (nötig %s): Pilot von %s verliert das Bewusstsein!" % [Defs.roll_text(r), Defs.need_text(tn), m.label])
	if not m.prone:
		m.auto_fall = "Pilot bewusstlos"


func _process_events(m: Mech) -> void:
	var evs := m.events.duplicate()
	m.events.clear()
	for e in evs:
		match e["type"]:
			"transfer":
				_log("    %s: %d Schaden weiter an %s%s." % [m.label, e.amount, Defs.ZONE_NAMES[e.zone], " (Heck)" if e.rear else ""])
			"head_hit":
				_pilot_hit(m, 1, "Kopftreffer")
			"crit":
				var cname: String = Defs.COMPONENTS[e["comp"]]["name"]
				var maxh: int = Defs.COMPONENTS[e["comp"]]["hits"]
				var cnt := " (%d/%d)" % [e["hits"], maxh] if maxh > 1 else ""
				_log("    KRITISCH: %s %s %s%s." % [m.label, cname, "zerstört" if e["destroyed"] else "beschädigt", cnt])
				_anim_add({"k": "crit", "t": m.uid})
			"vcrit":
				_log("    KRITISCH: %s %s." % [m.label, e["text"]])
			"crit_confirm":
				_log("    Krit-Wurf 20, Bestätigung %d (nötig %d): %s." % [e["roll"], Defs.CRIT_CONFIRM, "3 Krits" if e["ok"] else "2 Krits"])
			"zone_destroyed":
				_log("    !! %s: %s zerstört." % [m.label, Defs.ZONE_NAMES[e["zone"]]])
			"blown_off":
				_log("    !! %s: %s abgerissen." % [m.label, Defs.ZONE_NAMES[e["zone"]]])
			"ammo_explosion":
				_log("    !! MUNITIONSEXPLOSION bei %s: %d Schaden." % [m.label, e["damage"]])
				_pilot_hit(m, 2, "Munitionsexplosion")
			"auto_fall":
				if not m.prone and m.auto_fall == "":
					m.auto_fall = e["why"]
					if _cur_attacker >= 0:
						_note_psr(m, "%s: stürzt am Ende der Phase" % e["why"])
			"fall_check":
				if not m.prone:
					m.pending_psr.append([e["why"], 0])
					if _cur_attacker >= 0:
						_note_psr(m, "%s: Pilotenprobe am Ende der Phase" % e["why"])
			"cockpit_destroyed":
				_log("    !! %s: Cockpit zerstört." % m.label)
	if not m.events.is_empty():
		_process_events(m)
	if m.is_destroyed() and not m.has_meta("out_logged"):
		m.set_meta("out_logged", true)
		_anim_add({"k": "out", "t": m.uid})
		_log("    ✖ %s ist zerstört." % m.label)
	elif m.pilot_dead() and not m.has_meta("out_logged"):
		m.set_meta("out_logged", true)
		_anim_add({"k": "out", "t": m.uid})
		_log("    ✖ %s ist ausgeschaltet (Pilot)." % m.label)
	elif m.legs_lost() and not m.has_meta("out_logged"):
		m.set_meta("out_logged", true)
		_anim_add({"k": "out", "t": m.uid})
		_log("    ✖ %s ist ausgeschaltet (beide Beine verloren)." % m.label)


# =====================================================================
# KI
# =====================================================================

## Feuerbereite Waffen für die schnelle Rechnung:
## [arc, wid, Schadensmod (Arm/Sensoren), erwarteter Schaden bei Treffer, Hitze, Reichweite, Minimum]
func _weapon_list(a: Mech) -> Array:
	var out: Array = []
	if not a.can_fire_ranged():
		return out
	for w in a.weapons():
		var wid: String = w["id"]
		if not a.can_fire_weapon(wid):
			continue
		var wd: Dictionary = Defs.WEAPONS[wid]
		var dmg: float = wd["damage"]
		if wd.has("missiles"):
			dmg = Defs.cluster_avg(wd["missiles"]) * wd["damage"]
		if wd.has("infantry"):
			dmg = Defs.inf_damage(wd["infantry"], roundi(a.troopers() * Defs.cluster_avg(20) / 20.0))
		out.append([w["arc"], wid, a.weapon_damage_mod(w["zone"]) - int(wd.get("accuracy", 0)), dmg, wd["heat"], wd["range"], wd.get("min", 0)])
	return out


## Erwarteter Schaden von a (Feld a_pos, Torsoausrichtung a_tf; < 0: Bogen egal) auf t (Feld t_pos).
## a_mod = Zuschlag eigene Bewegung, t_mod = Bewegungsmodifikator des Ziels.
func _quick_expected(a: Mech, t: Mech, a_pos: Vector2i, a_tf: int, t_pos: Vector2i,
		a_mod: int, t_mod: int, los: Dictionary, heat_budget: int, wl: Array) -> float:
	if los["blocked"]:
		return 0.0
	if a.infantry:
		a_mod = 0
	if t.is_vtol():
		t_mod += Defs.VTOL_MOD
	var d := HexMap.distance(a_pos, t_pos)
	var base: int = a.gunnery_base() + a_mod + t_mod + Defs.heat_to_hit(a.heat) + los["mod"] + int(Defs.ENV[env].get("tn", 0))
	if a.prone:
		base += Defs.PRONE_ATTACKER_MOD
	if t.prone:
		base += Defs.PRONE_TARGET_ADJ_MOD if d <= 1 else Defs.PRONE_TARGET_FAR_MOD
	if t.immobile_target():
		base += Defs.IMMOBILE_TARGET_MOD
	var arc_ok := {"front": true, "left": true, "right": true, "rear": true, "lside": true, "rside": true, "turret": true}
	if a_tf >= 0:
		for arc in arc_ok:
			arc_ok[arc] = HexMap.in_arc(a_pos, a_tf, t_pos, arc)
	var opts: Array = []
	for e in wl:
		if not arc_ok[e[0]]:
			continue
		var r: Array = e[5]
		if d > r[2]:
			continue
		var tn: int = base + e[2]
		if d > r[1]:
			tn += Defs.RANGE_MOD[2]
		elif d > r[0]:
			tn += Defs.RANGE_MOD[1]
		if d <= e[6]:
			tn += (e[6] - d + 1) * Defs.MIN_RANGE_MOD
		# Schüsse, die nur mit einer natürlichen 20 treffen, plant die KI nicht ein
		if tn > Defs.DIE:
			continue
		var ch := Defs.chance(tn)
		opts.append([e[3] * ch / 100.0, e[4]])
	opts.sort_custom(func(x, y): return x[0] > y[0])
	var total := 0.0
	var budget := heat_budget
	for o in opts:
		if o[1] <= budget or o[1] == 0:
			total += o[0]
			budget -= o[1]
	return total


## Bewegungsmodifikator, den die KI für einen Gegner annimmt
func _expected_tmm(e: Mech) -> int:
	if e.has_moved:
		return target_tmm(e) + e.fx.get("tmm_bonus", 0)
	return Defs.tmm(e.last_hexes, e.last_mode == M.JUMP)


## Beste Bewegung für m: eigener erwarteter Schaden gegen das beste Ziel minus erwarteter
## Schaden aller Gegner (Flanke und Rücken zählen stärker), Hitze und Sturzrisiko.
## Rückgabe: {mode, pos, facing, steps, twist, score}
func ai_best_move(m: Mech, in_weight := 0.5, pull := 0.0) -> Dictionary:
	var best := {"mode": M.STAND, "pos": m.pos, "facing": m.facing, "steps": 0, "twist": 0, "score": -INF}
	var foes: Array = enemies_of(m)
	if foes.is_empty():
		return best
	var my_wl := _weapon_list(m)
	var foe_wl := {}
	var foe_tmm := {}
	for e in foes:
		foe_wl[e] = _weapon_list(e)
		foe_tmm[e] = _expected_tmm(e)
	var los_cache := {}
	var in_cache := {}
	var out_cache := {}
	var withdrawing := m.has_meta("withdrawing")
	var budget_base := m.cooling() + 5 - m.heat if not m.vehicle else 999
	var stand_risk := 0.0
	var melee_val := 0.0
	if not m.vehicle and not (m.zones["LB"]["destroyed"] or m.zones["RB"]["destroyed"] or m.zone_comp_destroyed("LB", "hip") \
			or m.zone_comp_destroyed("RB", "hip")):
		melee_val = ceili(m.tonnage / 5.0) * Defs.chance(m.piloting_base() + Defs.KICK_MOD + Defs.STEP) / 100.0
	if m.prone:
		stand_risk = (1.0 - Defs.chance(m.piloting_base() + m.psr_mod()) / 100.0) * 4.0
	for mode in [M.STAND, M.WALK, M.RUN, M.JUMP]:
		if mode != M.STAND and m.mp_for(mode) <= 0:
			continue
		var opts := move_options(m, mode)
		var a_mod: int = Defs.MOVE_ATTACKER_MOD[mode]
		var psr_risk := 1.5 if m.move_needs_psr(mode) else 0.0
		if m.prone:
			psr_risk += stand_risk if mode != M.STAND else 3.0
		for k in opts:
			var o: Dictionary = opts[k]
			var p := Vector2i(k.x, k.y)
			var steps: int = o["steps"]
			var mh := move_heat(mode, steps) if not m.vehicle else 0
			var my_tmm := Defs.tmm(steps, mode == M.JUMP)
			var incoming := 0.0
			var near := 999
			for e in foes:
				var em: Mech = e
				var lk := Vector3i(p.x, p.y, em.uid)
				if not los_cache.has(lk):
					los_cache[lk] = [map.line_of_sight(p, em.pos, uh(m), uh(em)), map.line_of_sight(em.pos, p, uh(em), uh(m))]
				var ik := Vector4i(p.x, p.y, my_tmm, em.uid)
				if not in_cache.has(ik):
					in_cache[ik] = 0.0 if not em.can_act() else _quick_expected(em, m, em.pos, -1, p, Defs.MOVE_ATTACKER_MOD[M.WALK], my_tmm,
						los_cache[lk][1], 999, foe_wl[e])
				var side := HexMap.attack_side(p, k.z, em.pos)
				var sf := 1.7 if side == S.REAR else (1.15 if side != S.FRONT else 1.0)
				incoming += in_cache[ik] * sf
				near = mini(near, HexMap.distance(p, em.pos))
			# Seit 3.0.0: Infanterie verliert je 10 Schaden nur einen Soldaten; Deckung zählt doppelt
			if m.infantry:
				match map.t_at(p):
					HexMap.T.CLEAR, HexMap.T.RUBBLE: incoming *= 0.5
					HexMap.T.BUILDING: incoming *= 0.12
					_: incoming *= 0.25
			var best_out := 0.0
			var best_tw := 0
			for tw in ([0] if m.vehicle else [0, -1, 1]):
				var tf: int = posmod(k.z + tw, 6)
				var ck := Vector4i(p.x, p.y, tf * 4 + mode, mh)
				var val: float
				if out_cache.has(ck):
					val = out_cache[ck]
				else:
					val = 0.0
					for e in foes:
						var em: Mech = e
						var v := _quick_expected(m, em, p, tf, em.pos, a_mod, foe_tmm[e], los_cache[Vector3i(p.x, p.y, em.uid)][0],
							budget_base - mh, my_wl)
						if HexMap.attack_side(em.pos, em.facing, p) == S.REAR:
							v *= 1.3
						val = maxf(val, v)
					out_cache[ck] = val
				if val > best_out + 0.01:
					best_out = val
					best_tw = tw
			# Nahkampf: ein Gegner direkt vor den Beinen lässt sich treten (wichtig ohne Waffen)
			if melee_val > 0.0:
				for e in foes:
					var em: Mech = e
					if HexMap.distance(p, em.pos) == 1 and not em.is_vtol() and HexMap.in_arc(p, k.z, em.pos, "front") \
							and map.lvl(em.pos) - map.lvl(p) in [0, -1]:
						best_out = maxf(best_out, melee_val)
			var score := best_out - in_weight * incoming - (0.06 + 0.15 * mini(quiet_turns, 4) + pull) * near - psr_risk
			# Seit 3.0.2: Stellung halten, die Gegner drängen ins gelbe Gebiet, je später, desto stärker
			if mission in ["hold", "defense"] and m.team == 1 and not hold_area.is_empty():
				var dh := 999
				for hp in hold_area:
					dh = mini(dh, HexMap.distance(p, hp))
				score -= (0.15 + 0.35 * clampf(float(turn) / maxf(1.0, hold_turns), 0.0, 1.0)) * maxi(0, dh - 1)
				if mission == "defense":
					score += 2.8 if dh == 0 else -0.5 * dh
			if mission == "escort" and m.team == 1 and convoy_leg < objectives.size():
				score -= 0.5 * HexMap.distance(p, objectives[convoy_leg].pos)
			score -= 0.3 * maxi(0, m.heat + mh - m.cooling())
			# Seit 3.9.0: brennende Felder meiden
			if map.burning(p):
				score -= 4.0 if (m.vehicle or m.infantry) else 1.5 + 0.3 * FIRE_HEAT
			if o["water"] and not m.is_vtol():
				score += 0.15 * mini(m.heat, 6) - (1.0 if not m.move_needs_psr(mode) else 0.0)
			# Seit 2.5.0: Gebäude fangen Treffer ab, das Hineingehen kostet eine Pilotenprobe mit Schaden
			if not m.vehicle:
				if map.is_building(p):
					score += in_weight * incoming * minf(0.85, building_absorb(p) / 6.0)
				for be in o.get("bld", []):
					var bp: Vector2i = be[0]
					var fail := 1.0 - Defs.chance(m.piloting_base() + m.psr_mod() + Defs.BUILDING_PSR[map.bclass[map.idx(bp)]] \
						+ Defs.building_moved_mod(int(be[1]))) / 100.0
					score -= fail * ceili(map.cf[map.idx(bp)] / 10.0) * 0.8 + 0.3
				if o.get("rubble", false):
					score -= 0.5
			# Seit 2.3.0: tiefes Wasser kühlt, aber unter Wasser schießt niemand und der Rumpf kann brechen
			if not m.vehicle and map.depth_at(p) >= 2:
				score += 0.3 * mini(m.heat, 6) - best_out + in_weight * incoming - 4.0
			if my_wl.is_empty():
				score = -near * 1.0 - incoming * 0.2
			# Seit 3.7.0: Zwangsrückzug: so schnell wie möglich zum eigenen Kartenrand
			if withdrawing:
				var edge: int = absi(p.y - home_row(m.team))
				score = -3.0 * edge - 0.25 * incoming - psr_risk + 0.1 * best_out
			score -= 0.001 * mode
			if score > best["score"]:
				best = {"mode": mode, "pos": p, "facing": k.z, "steps": steps, "twist": best_tw, "score": score}
	return best


func ai_move(m: Mech) -> void:
	var w := 1.5 if m.fx.get("coward", false) else 0.5
	var pull := 0.0
	# Seit 3.0.2: Zwei Runden ohne eigenen Schuss (etwa nur noch eine schwache Waffe): vorrücken
	if m.ai_idle >= 2 and not _weapon_list(m).is_empty():
		w = minf(w, 0.15)
		pull = 0.25 * mini(m.ai_idle - 1, 3)
	var mv := ai_best_move(m, w, pull)
	if not _do_move(m, mv["mode"], mv["pos"], mv["facing"]):
		_do_move(m, M.STAND, m.pos, m.facing)
	_withdraw_exit(m)


## KI erklärt Waffenangriffe: beste Torsodrehung und bestes Hauptziel, Waffen ohne Schussfeld
## auf das Hauptziel gehen auf Nebenziele, Hitzebudget beachtet.
func ai_declare_weapons(m: Mech) -> void:
	var sharp := m.uid == boss_uid and "sharpshooter" in boss_cards and not _sharpshooter_used
	if sharp:
		_add_tn(m, -Defs.STEP, "Scharfschütze")
	_ai_declare_weapons(m)
	if declarations.any(func(d): return d["a"] == m.uid):
		m.ai_idle = 0
	else:
		m.ai_idle += 1
	if sharp:
		if m.declared and declarations.any(func(d): return d["a"] == m.uid):
			_sharpshooter_used = true
			_log("%s (Scharfschütze): Diese Salve −3." % m.label)
		else:
			_add_tn(m, 3, "Scharfschütze")


func _ai_declare_weapons(m: Mech) -> void:
	var best_plan := {}
	var best_val := 0.0
	var best_tw := 0
	var twists := [0] if m.prone or m.vehicle else [0, -1, 1]
	var budget := m.cooling() + 4 - m.heat - m.heat_gen if not m.vehicle else 999
	var foes: Array = enemies_of(m)
	var los := {}
	for e in foes:
		los[(e as Mech).uid] = map.line_of_sight(m.pos, (e as Mech).pos, uh(m), uh(e))
	for tw in twists:
		m.twist = tw
		for p in foes:
			var primary: Mech = p
			var cands: Array = []
			for w in m.weapons():
				var bestw := {}
				for e in foes:
					var t: Mech = e
					var r := attack_tn(m, t, w, primary.uid, los[t.uid])
					if not r["ok"] or r["tn"] > Defs.DIE:
						continue
					var wd: Dictionary = Defs.WEAPONS[w["id"]]
					var dmg: float = wd["damage"]
					if wd.has("missiles"):
						dmg = Defs.cluster_avg(wd["missiles"]) * wd["damage"]
					var ev := dmg * Defs.chance(r["tn"]) / 100.0
					if r["side"] == S.REAR:
						ev *= 1.3
					# Seit 3.0.2: Stellung halten, wer im gelben Gebiet steht, wird zuerst beschossen
					if mission in ["hold", "defense"] and m.team == 1 and hold_area.has(t.pos):
						ev *= 1.5
					if bestw.is_empty() or ev > bestw["ev"]:
						bestw = {"key": w["key"], "t": t.uid, "ev": ev, "heat": wd["heat"]}
				if not bestw.is_empty() and bestw["ev"] > 0.05:
					cands.append(bestw)
			cands.sort_custom(func(x, y): return x["ev"] / maxf(1.0, x["heat"]) > y["ev"] / maxf(1.0, y["heat"]))
			var plan := {}
			var val := 0.0
			var b := budget
			for c in cands:
				if c["heat"] > b and c["heat"] > 0:
					continue
				b -= c["heat"]
				plan[c["key"]] = c["t"]
				val += c["ev"]
			if val > best_val:
				best_val = val
				best_plan = {"primary": primary.uid, "assign": plan}
				best_tw = tw
	m.twist = best_tw
	# Seit 2.2.0: Rammen oder Todessprung lohnt mehr als die Waffen? Dann nicht feuern.
	var ram := _ai_best_ram(m)
	if ram > best_val * 1.5 and ram > 5.0:
		m.twist = 0
		_declare_attacks(m, -1, {})
		return
	if best_plan.is_empty():
		_declare_attacks(m, -1, {})
		return
	# Primärziel muss tatsächlich beschossen werden; sonst das meistbeschossene Ziel nehmen
	var assign: Dictionary = best_plan["assign"]
	var primary_uid: int = best_plan["primary"]
	if not assign.values().has(primary_uid):
		primary_uid = assign.values()[0]
	# Seit 3.10.0: Die KI zielt auf den Mitteltorso eines wehrlosen Mechs (Reaktor, Gyroskop)
	if can_aim(m, unit(primary_uid)):
		aims[m.uid] = {"t": primary_uid, "zone": "MT"}
	var err := _declare_attacks(m, primary_uid, assign)
	if err != "":
		_declare_attacks(m, -1, {})


## Erwarteter Nutzen von Rammen oder Todessprung: Schaden am Ziel minus eigener Schaden und Sturzgefahr
func _ai_ram_value(m: Mech, o: Dictionary) -> float:
	var p := Defs.chance(o["tn"]) / 100.0
	var ev: float = p * (float(o["damage"]) - float(o["self"]))
	# eigene Pilotenprobe danach: ein Sturz kostet Schaden und eine Runde am Boden
	var own := Defs.CHARGE_PSR if o["kind"] == "charge" else Defs.DFA_SELF_PSR
	var fall_p := 1.0 - Defs.chance(m.piloting_base() + m.psr_mod() + own) / 100.0
	var fall := float(ceili(m.tonnage / 10.0)) + 6.0
	if o["kind"] == "dfa":
		ev -= p * fall_p * fall + (1.0 - p) * (ceili(m.tonnage / 10.0) * (Defs.DFA_MISS_LEVELS + 1) + 6.0)
	else:
		ev -= p * fall_p * fall
	return ev


## Bestes Rammen oder bester Todessprung, die nach dieser Bewegung möglich wären (ohne zu feuern)
func _ai_best_ram(m: Mech) -> float:
	var best := 0.0
	if m.vehicle or m.prone or not m.can_act() or m.fx.get("no_physical", false):
		return best
	var fz := m.fired_zones
	m.fired_zones = {}
	for e in enemies_of(m):
		var t: Mech = e
		if HexMap.distance(m.pos, t.pos) != 1:
			continue
		for o in [_charge_option(m, t), _dfa_option(m, t)]:
			if o["ok"]:
				best = maxf(best, _ai_ram_value(m, o))
	m.fired_zones = fz
	return best


func ai_declare_physical(m: Mech) -> void:
	var opts := physical_options(m)
	var best_keys: Array = []
	var best_val := 0.4
	var punches := {}
	for o in opts:
		var ev: float = o["damage"] * Defs.chance(o["tn"]) / 100.0
		match o["kind"]:
			"kick":
				ev -= (1.0 - Defs.chance(o["tn"]) / 100.0) * 1.5
				if ev > best_val:
					best_val = ev
					best_keys = [o["key"]]
			"push":
				ev = Defs.chance(o["tn"]) / 100.0 * 1.0
				if ev > best_val:
					best_val = ev
					best_keys = [o["key"]]
			"charge", "dfa":
				ev = _ai_ram_value(m, o)
				if ev > best_val:
					best_val = ev
					best_keys = [o["key"]]
			"punch", "hatchet":
				if not punches.has(o["limb"]) or ev > punches[o["limb"]][1]:
					punches[o["limb"]] = [o["key"], ev]
	var pv := 0.0
	var pk: Array = []
	for arm in punches:
		pv += punches[arm][1]
		pk.append(punches[arm][0])
	if pv > best_val:
		best_keys = pk
	if _declare_physical(m, best_keys) != "":
		_declare_physical(m, [])


# =====================================================================
# Hilfen
# =====================================================================

## Ein W20
func _roll() -> int:
	return rng.randi_range(1, Defs.DIE)


func _log(s: String) -> void:
	log_lines.append(s)
	log_owner.append(_owner_of(s))


## Wem gehört eine Protokollzeile? Eingerückte Zeilen gehören zur Zeile davor.
func _owner_of(s: String) -> int:
	if _owner_force >= 0:
		return _owner_force
	if s.begins_with(" "):
		return log_owner.back() if not log_owner.is_empty() else -1
	var t := s.trim_prefix("Pilot von ")
	for u in units:
		var m: Mech = u
		if t.begins_with(m.label + " ") or t.begins_with(m.label + ":") or t.begins_with(m.label + "."):
			return m.uid
	return -1


# =====================================================================
# Seit 3.7.0: Funksprüche der eigenen Piloten (Rufname aus der Karriere als Metadatum „radio“)
# =====================================================================

const RADIO := {
	"kill": ["Der ist erledigt!", "Ziel ausgeschaltet.", "Einer weniger.", "Der steht nicht mehr auf."],
	"fled": ["Der hat genug, er haut ab.", "Lauf nur!", "Und tschüss."],
	"zone": ["{z} ist weg! Ich bleibe dran.", "Verliere {z}!", "{z} abgerissen, verdammt!"],
	"hit": ["Das ging durch die Panzerung!", "Treffer bis in die Struktur!", "Ich nehme Schaden!"],
	"fall": ["Bin unten!", "Ich liege, gebt mir Deckung!", "Boden! Stehe gleich wieder."],
	"hurt": ["Ich bin verletzt, mache weiter.", "Das hat gesessen …", "Mir dröhnt der Schädel!"],
	"shutdown": ["Reaktor aus! Ich koche!", "Abschaltung! Deckt mich!"],
	"eject": ["Ich steige aus!", "Raus hier!"],
	"out": ["Bin raus. Macht sie fertig!", "Ich kann nicht mehr. Viel Glück!"],
}


## Seit 3.9.0: Funk der Erzfeinde (im Protokoll mit „«“)
const RADIO_FOE := {
	"kill": ["Wieder einer für meine Liste.", "Liegen bleiben!", "Das war erst der Anfang."],
	"fled": ["Feigling!", "Lauf zu deinem Söldnerchef!"],
	"zone": ["Das zahlst du mir doppelt zurück!", "Kratzer. Mehr nicht.", "Du hast {z} erwischt? Glück."],
	"hit": ["Das spüre ich nicht mal!", "Mehr hast du nicht?", "Gut gezielt, Söldner. Ein Mal."],
	"fall": ["Ich stehe wieder auf, verlass dich drauf!", "Das bringt dir nichts!"],
	"hurt": ["Du hast Blut geleckt, was?", "Das merke ich mir!"],
	"shutdown": ["Verdammter Reaktor …"],
	"eject": ["Das ist noch nicht vorbei!", "Wir sehen uns wieder!"],
	"out": ["Das ist noch nicht vorbei!", "Ich komme wieder. Mit Freunden."],
	"flee": ["Nächstes Mal gehörst du mir!", "Wir sehen uns wieder, Söldner!", "Heute nicht. Aber bald."],
}


## Funkspruch vormerken: je Einheit und Ausgabe nur einer, der wichtigste zählt
func _radio(m: Mech, prio: int, kind: String, arg := "") -> void:
	if m == null or not m.has_meta("radio"):
		return
	var cur = _radio_ev.get(m.uid)
	if cur == null or int(cur[0]) < prio:
		_radio_ev[m.uid] = [prio, kind, arg]


## Vorgemerkte Funksprüche ins Protokoll (eingerückt unter der Einheit, ohne Würfel: fester Text je Zug)
func _radio_flush() -> void:
	if _radio_ev.is_empty():
		return
	for uid in _radio_ev:
		var m := unit(uid)
		if m == null:
			continue
		var e: Array = _radio_ev[uid]
		var foe := m.team == 1
		var set: Dictionary = RADIO_FOE if foe else RADIO
		if not set.has(e[1]):
			continue
		var opts: Array = set[e[1]]
		var line: String = String(opts[absi(hash([uid, turn, e[1]])) % opts.size()]).format({"z": e[2]})
		_owner_force = uid
		_log("%s %s: „%s“" % ["«" if foe else "»", m.get_meta("radio"), line])
		_owner_force = -1
	_radio_ev.clear()


# =====================================================================
# Seit 3.7.0: kompakter Bericht. Das Protokoll bleibt ausführlich, der Bericht fasst zusammen:
# Fehlschüsse auf ein Ziel in einer Zeile, Treffer mit ihrem Schaden in einer Zeile, Hitze kurz.
# =====================================================================

static var _re_shot: RegEx
static var _re_dmg: RegEx
static var _re_cluster: RegEx
static var _re_heat: RegEx


static func _init_compact() -> void:
	if _re_shot != null:
		return
	_re_shot = RegEx.create_from_string("^→ (.+?): (.+), Zielwert (-?\\d+), Wurf (\\d+)( \\(natürlich\\))? – (TREFFER|daneben)$")
	_re_dmg = RegEx.create_from_string("^\\s+(.+?): (\\d+) Schaden (.+?)\\.$")
	_re_cluster = RegEx.create_from_string("^\\s+Clusterwurf [^:]+: (\\d+) von (\\d+) Raketen treffen\\.$")
	_re_heat = RegEx.create_from_string("^Hitze (\\d+) \\+ (\\d+) − (\\d+) Kühlung = (\\d+)\\.$")


static func compact_lines(lines: Array) -> Array:
	_init_compact()
	var out: Array = []
	var i := 0
	while i < lines.size():
		var l: String = lines[i]
		var m := _re_shot.search(l)
		if m != null:
			var tgt := m.get_string(1)
			if m.get_string(6) == "daneben":
				var parts: Array = []
				while i < lines.size():
					var mm := _re_shot.search(String(lines[i]))
					if mm == null or mm.get_string(1) != tgt or mm.get_string(6) != "daneben":
						break
					parts.append("%s (%s/%s)" % [mm.get_string(2), mm.get_string(4), mm.get_string(3)])
					i += 1
				out.append("→ %s: daneben · %s" % [tgt, ", ".join(parts)])
				continue
			var s := "→ %s: %s TREFFER (%s/%s)" % [tgt, m.get_string(2), m.get_string(4), m.get_string(3)]
			var dmg: Array = []
			i += 1
			while i < lines.size():
				var nl: String = lines[i]
				var cm := _re_cluster.search(nl)
				if cm != null:
					s += " · %s/%s Raketen" % [cm.get_string(1), cm.get_string(2)]
					i += 1
					continue
				var dm := _re_dmg.search(nl)
				if dm != null and dm.get_string(1) == tgt:
					dmg.append("%s %s" % [dm.get_string(2), dm.get_string(3)])
					i += 1
					continue
				break
			if not dmg.is_empty():
				s += " · " + ", ".join(dmg)
			out.append(s)
			continue
		var hm := _re_heat.search(l)
		if hm != null:
			var old := int(hm.get_string(1))
			var nw := int(hm.get_string(4))
			if old == 0 and nw == 0:
				i += 1
				continue
			out.append("Hitze %d → %d (+%s, −%s)" % [old, nw, hm.get_string(2), hm.get_string(3)])
			i += 1
			continue
		out.append(l)
		i += 1
	# Abschnittsköpfe ohne Inhalt weglassen
	var res: Array = []
	for j in out.size():
		var t: String = out[j]
		if t.begins_with("— ") and (j + 1 >= out.size() or String(out[j + 1]).begins_with("— ")):
			continue
		res.append(t)
	return res


## Bericht seit der letzten Eingabe, aufgeteilt nach Einheiten in der Reihenfolge ihrer Aktivierung.
## Ergebnis: [{"uid", "title", "team", "lines"}]; zuletzt eine allgemeine Seite (Rundenwechsel, Ergebnis).
## Zeilen, die nur Ansagen sind (nicht in den Bericht)
static func _report_skip(l: String, head: String) -> bool:
	for k in [" erklärt ", " greift nicht an", " zieht: ", " spielt ", " bleibt stehen", " erklärt Nahkampf"]:
		if l.contains(k):
			return true
	# Bewegungszeilen vor dem ersten Abschnitt; Stürze und Proben bleiben
	if head == "" and not (l.contains("!!") or l.contains("Probe") or l.contains("stürzt") or l.contains("Schaden")):
		return true
	return false


func report_pages() -> Array:
	var lines := log_lines.slice(report_start)
	var owners := log_owner.slice(report_start)
	var cut := lines.size()
	for i in lines.size():
		if str(lines[i]).begins_with("══ Zug"):
			cut = i
			break
	var by_unit := {}
	var heads := {}
	var general: Array = []
	var head := ""
	for i in lines.size():
		var l: String = lines[i]
		var o: int = owners[i] if i < owners.size() else -1
		if i < cut and l.begins_with("— "):
			head = l
			continue
		if i >= cut or o < 0:
			general.append(l)
			continue
		# Ansagen (Bewegung, Kartenzug, Erklärungen) stehen nur im Protokoll; der Bericht zeigt Ergebnisse
		if _report_skip(l, head):
			continue
		if not by_unit.has(o):
			by_unit[o] = []
		if head != "" and heads.get(o, "") != head:
			heads[o] = head
			by_unit[o].append(head)
		var lab: String = unit(o).label if unit(o) != null else ""
		if lab != "" and l.begins_with(lab):
			l = l.substr(lab.length()).trim_prefix(":").strip_edges()
			if l != "" and l[0] >= "a" and l[0] <= "z":
				l = l[0].to_upper() + l.substr(1)
		else:
			# Folge bei einer anderen Einheit (Pilotenprobe nach einem Treffer): eingerückt unter dem Schuss
			for u in units:
				if (u as Mech).label != lab and l.begins_with((u as Mech).label):
					l = "  ↳ " + l
					break
		by_unit[o].append(l)
	var order: Array = (prev_turn_order if cut < lines.size() else turn_order).duplicate()
	if order.is_empty():
		# Kompatibilität mit alten Aktivierungslisten ohne Einzelinitiative.
		order = (prev_activation if cut < lines.size() else activation).duplicate()
		var loser := prev_init_loser if cut < lines.size() else init_loser
		for team in [loser, 1 - loser]:
			for u in team_units(team):
				if not order.has((u as Mech).uid):
					order.append((u as Mech).uid)
	var pages: Array = []
	for uid in order:
		if by_unit.has(uid):
			var m := unit(uid)
			var cl := compact_lines(by_unit[uid])
			if cl.is_empty():
				continue
			pages.append({"uid": uid, "title": m.label, "team": m.team, "lines": cl})
	if not general.is_empty():
		var title := "Allgemein"
		if cut < lines.size():
			title = str(lines[cut]).split(" ══")[0].trim_prefix("══ ")
		pages.append({"uid": -1, "title": title, "team": -1, "lines": general})
	return pages


## Rückzug des Teams: das Gefecht endet als Niederlage. Im Bossgefecht nicht möglich.
func retreat_check(team: int) -> String:
	if is_over():
		return "Das Gefecht ist vorbei."
	if not human[team]:
		return "Dieses Team steuert die KI."
	if boss_uid >= 0:
		return "%s lässt dich nicht entkommen. Hier gibt es keinen Rückzug." % (boss_name if boss_name != "" else "Der Boss")
	return ""


func retreat(team: int) -> String:
	var err := retreat_check(team)
	if err != "":
		return err
	retreated = team
	result = 1 - team
	phase = Phase.OVER
	result_text = "%s zieht sich zurück. Das Gefecht ist verloren." % team_names[team]
	_log("═══ %s ═══" % result_text)
	changed.emit()
	return ""
