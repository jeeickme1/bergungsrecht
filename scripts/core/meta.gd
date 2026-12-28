class_name Meta
extends RefCounted
## Seit 3.5.0: Metaebene über mehrere Karrieren. Eigene Datei, getrennt vom Karriere-Speicherstand;
## übersteht Game Over und neue Karrieren. Währung „Ehre“ (nicht „Ruf“: der gehört seit 3.3.0 den Parteien).
## Kein UI-Code.

const DEFAULT_FILE := "user://meta.cfg"
## Tests leiten auf eine eigene Datei um
static var file := DEFAULT_FILE

## id: [Name, Wirkung, Kosten je Stufe, Zweig, Voraussetzung (Knoten davor, "" = Einstieg)]
## Seit 3.12.0 ein Baum mit drei Zweigen; die ids der Freischaltungen aus 3.5.0/3.7.0 bleiben, gekaufte Stufen gelten weiter.
const UNLOCKS := {
	# Kommando
	"wunschkarte": ["Wunschkarte", "Zum Start eine von drei Aktionskarten ins Deck", [20], "kommando", ""],
	"undo": ["Zug zurücknehmen", "Je Gefecht einmal (Stufe 2: zweimal) die eigene Bewegung zurücknehmen, solange noch nicht gewürfelt wurde", [20, 30], "kommando", "wunschkarte"],
	"soeldner": ["Herkunft: Söldnerkind", "Neue Herkunft zur Wahl: Taktik +1", [20], "kommando", "wunschkarte"],
	"hand": ["Volle Hand", "Je Runde eine Aktionskarte mehr ziehen", [100], "kommando", "undo"],
	"taktik": ["Taktiklehrgang", "Dein Pilot beginnt mit Taktik +1", [80], "kommando", "soeldner"],
	"init1": ["Lagebild", "Initiative deiner Seite +1 in jedem Gefecht", [150], "kommando", "hand"],
	"init2": ["Gefechtsführung", "Initiative deiner Seite noch einmal +1 (zusammen +2)", [250], "kommando", "init1"],
	# Logistik
	"vorrat": ["Maras Vorräte", "+10 Panzerungsschrott, +3 Strukturteile und +1 Ersatzteil je Stufe", [10, 15, 20], "logistik", ""],
	"lager": ["Größeres Lager", "+20 t Lager je Stufe", [15, 30, 50], "logistik", "vorrat"],
	"feld": ["Feldwerkzeug", "Feldreparatur: Aufschlag 0,2 kleiner (Normal 2,0 → 1,8)", [25], "logistik", "vorrat"],
	"techniker": ["Treuer Techniker", "Der erste Techniker arbeitet ohne Lohn", [25], "logistik", "lager"],
	"ersatz": ["Ersatzteilkenner", "Jeder Schrottposten aus der Bergung bringt 1 Ersatzteil mehr", [60], "logistik", "feld"],
	"bergung": ["Bergungsexperte", "+1 %s Bergungsrecht in jedem Kontrakt, Elite- und Boss-Kampf" % "◆", [120], "logistik", "techniker"],
	"rabatt": ["Werkstattrabatt", "Alle Reparaturen 10 % billiger", [100], "logistik", "ersatz"],
	"schnell": ["Schnellbau", "Aufträge unterwegs dauern eine Begegnung weniger (mindestens 1)", [120], "logistik", "rabatt"],
	# Truppe
	"geld": ["Notgroschen", "+₡ 10.000 Startgeld je Stufe", [15, 25], "truppe", ""],
	"angebot": ["Vierter Startmech", "Ein viertes Angebot für Maras Mech", [15], "truppe", "geld"],
	"jory": ["Jory, regulär", "Jory Kast kommt als regulärer statt als grüner Pilot", [20], "truppe", "geld"],
	"garde": ["Herkunft: Techniker der Hausgarde", "Neue Herkunft zur Wahl: ein Techniker kommt mit", [20], "truppe", "jory"],
	"rekruten": ["Gute Bewerber", "Angeworbene Piloten haben kein schlechtes Merkmal", [60], "truppe", "garde"],
	"kamerad": ["Kameradschaft", "Alle Piloten beginnen mit Moral Zuversichtlich (+1)", [80], "truppe", "rekruten"],
	"verstaerkung": ["Verstärkung zu Akt II", "Beim Wechsel in Akt II kommt ein einsatzbereiter mittlerer Mech mit regulärem Pilot dazu", [150], "truppe", "angebot"],
	"veteran": ["Veteran", "Dein Pilot beginnt mit Schütze und Steuern je 1 besser", [250], "truppe", "verstaerkung"],
}
## Zweige in der Anzeige (links nach rechts) und ihre Knoten vom Einstieg zur Spitze
const BRANCHES := {"kommando": "KOMMANDO", "logistik": "LOGISTIK", "truppe": "TRUPPE"}
const BRANCH_ORDER := ["kommando", "logistik", "truppe"]
const UNLOCK_ORDER := ["wunschkarte", "undo", "soeldner", "hand", "taktik", "init1", "init2",
	"vorrat", "lager", "feld", "techniker", "ersatz", "bergung", "rabatt", "schnell",
	"geld", "angebot", "jory", "garde", "rekruten", "kamerad", "verstaerkung", "veteran"]

## Seit 3.7.0: Ehrentaten. Jede zählt einmal je Karriere und bringt feste Ehre (ohne Faktor der Voreinstellung).
## id: [Name, Bedingung, Ehre]
const DEEDS := {
	"david": ["David gegen Goliath", "Mit deinem eigenen Mech einen Gegner ausschalten, der mindestens 20 t schwerer ist", 3],
	"flawless": ["Ohne Kratzer", "Einen Kampf gewinnen, ohne dass deine Lanze Schaden nimmt", 3],
	"pack": ["Ganze Lanze", "In einem Kampf 4 oder mehr Gegner besiegen", 3],
	"headhunter": ["Kopfjäger", "Einen Gegnermech durch Kopftreffer oder Pilotentreffer ausschalten", 2],
	"tough": ["Zäh wie Leder", "Einen Kampf gewinnen, obwohl dein Mech am Ende unter 30 % heil ist", 3],
	"streak": ["Siegesserie", "5 Kämpfe hintereinander gewinnen, ohne Rückzug dazwischen", 4],
	"elite_clean": ["Elitejäger", "Einen Elite-Kontrakt gewinnen, ohne dass eine eigene Einheit ausfällt", 4],
	"rich": ["Gut gepolstert", "₡ 250.000 auf einmal in der Kasse haben", 3],
	"debt_free": ["Schuldenfrei", "Die Schulden ganz tilgen", 8],
	"hard_act": ["Unbeugsam", "Einen Akt auf der Voreinstellung Hart schaffen", 8],
	"rival": ["Erzfeind bezwungen", "Einen Erzfeind zum zweiten Mal besiegen", 5],
}
const DEED_ORDER := ["headhunter", "flawless", "david", "tough", "pack", "streak", "elite_clean", "rich", "debt_free", "hard_act", "rival"]
## Seit 3.12.0: Ehre je Station, je Sieg und für geschaffte Akte
const STATION_HONOR := 0.5
const WIN_HONOR := 1
const ACT1_HONOR := 20
const ACT2_HONOR := 40
## Ehre je Voreinstellung
const PRESET_FACTOR := {"leicht": 0.5, "normal": 1.0, "hart": 1.5, "eigene": 0.75}
## Höchstens so viele Legenden-XP warten auf die nächste Karriere
const LEGEND_XP_MAX := 3
const HALL_MAX := 30

var honor := 0
var honor_total := 0
var runs := 0
var unlocked: Dictionary = {}
## Einträge der Ehrenhalle, neueste zuerst
var hall: Array = []
## XP für den Hauptpiloten der nächsten Karriere (je gefallenem Hauptpiloten 1)
var legend_xp := 0
## Seit 3.7.0: wie oft jede Ehrentat schon erreicht wurde (über alle Karrieren)
var deeds: Dictionary = {}
## Seit 3.12.0: Mech-Kodex über alle Karrieren: id → {"seen", "killed", "salvaged", "owned"}
var codex: Dictionary = {}
## Seit 3.12.0: gewähltes Wappen der Truppe (Crests)
var crest := "maras"
## Tests und Simulationen schalten das Mitschreiben ab
static var codex_enabled := true


static func load_meta() -> Meta:
	var m := Meta.new()
	var cf := ConfigFile.new()
	if cf.load(file) != OK:
		return m
	m.honor = int(cf.get_value("meta", "honor", 0))
	m.honor_total = int(cf.get_value("meta", "honor_total", 0))
	m.runs = int(cf.get_value("meta", "runs", 0))
	m.unlocked = cf.get_value("meta", "unlocked", {})
	m.hall = cf.get_value("meta", "hall", [])
	m.legend_xp = int(cf.get_value("meta", "legend_xp", 0))
	m.deeds = cf.get_value("meta", "deeds", {})
	m.codex = cf.get_value("meta", "codex", {})
	m.crest = Crests.valid(String(cf.get_value("meta", "crest", Crests.DEFAULT)))
	return m


func save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("meta", "honor", honor)
	cf.set_value("meta", "honor_total", honor_total)
	cf.set_value("meta", "runs", runs)
	cf.set_value("meta", "unlocked", unlocked)
	cf.set_value("meta", "hall", hall)
	cf.set_value("meta", "legend_xp", legend_xp)
	cf.set_value("meta", "deeds", deeds)
	cf.set_value("meta", "codex", codex)
	cf.set_value("meta", "crest", crest)
	cf.save(file)


static func delete_file() -> void:
	if FileAccess.file_exists(file):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))


func level(id: String) -> int:
	return int(unlocked.get(id, 0))


func max_level(id: String) -> int:
	return (UNLOCKS[id][2] as Array).size()


## Kosten der nächsten Stufe (-1 = ausgebaut)
func next_cost(id: String) -> int:
	var l := level(id)
	var costs: Array = UNLOCKS[id][2]
	return -1 if l >= costs.size() else int(costs[l])


## Knoten im Baum kaufbar? Die Voraussetzung (Knoten davor) muss mindestens Stufe 1 haben.
func req_met(id: String) -> bool:
	var req: String = UNLOCKS[id][4]
	return req == "" or level(req) > 0


static func branch_nodes(branch: String) -> Array:
	return UNLOCK_ORDER.filter(func(id): return UNLOCKS[id][3] == branch)


## Kosten aller Stufen aller Knoten
static func tree_total() -> int:
	var t := 0
	for id in UNLOCKS:
		for c in UNLOCKS[id][2]:
			t += int(c)
	return t


func buy(id: String) -> String:
	var c := next_cost(id)
	if c < 0:
		return "%s ist schon ganz freigeschaltet." % UNLOCKS[id][0]
	if not req_met(id):
		return "Erst „%s“ freischalten." % UNLOCKS[UNLOCKS[id][4]][0]
	if honor < c:
		return "Zu wenig Ehre: %d nötig, %d vorhanden." % [c, honor]
	honor -= c
	unlocked[id] = level(id) + 1
	save()
	return "%s freigeschaltet (Stufe %d)." % [UNLOCKS[id][0], level(id)]


## Was die nächste Karriere bekommt: Stufen der Freischaltungen und wartende Legenden-XP
func bonuses() -> Dictionary:
	var b := unlocked.duplicate()
	if legend_xp > 0:
		b["legend_xp"] = legend_xp
	return b


## Ehre für einen Lauf: [Punkte, Zeilen mit der Rechnung]
static func honor_for(k: Career) -> Array:
	var lines: Array = []
	var pts := 0.0
	# Seit 3.12.0: weniger Ehre je Lauf (Stationen ½, Siege 1), mehr für geschaffte Akte
	var rows := (k.act - 1) * Career.ROWS + k.visited.size()
	pts += rows * STATION_HONOR
	lines.append("Stationen: %d × ½" % rows)
	pts += k.wins * WIN_HONOR
	lines.append("Siege: %d" % k.wins)
	var kills := int(k.chron.get("kills", 0))
	pts += kills
	lines.append("Besiegte Gegner: %d" % kills)
	var el := int(k.chron.get("elite", 0))
	if el > 0:
		pts += el * 2
		lines.append("Elite-Siege: %d × 2" % el)
	if k.act >= 2 or (k.act == 1 and k.act_done):
		pts += ACT1_HONOR
		lines.append("Akt I geschafft: %d" % ACT1_HONOR)
	if k.act > 2 or (k.act == 2 and k.act_done):
		pts += ACT2_HONOR
		lines.append("Akt II geschafft: %d" % ACT2_HONOR)
	if k.act == 3 and k.act_done:
		pts += 60
		lines.append("Ruhestand · 60 Ehre")
	var preset: String = k.flags.get("preset", "normal")
	var f: float = PRESET_FACTOR.get(preset, 1.0)
	var total := int(round(pts * f))
	if f != 1.0:
		lines.append("× %s für „%s“" % [str(f).replace(".", ","), CareerConfig.PRESET_NAMES.get(preset, preset)])
	# Seit 3.7.0: Ehrentaten zählen fest, ohne Faktor
	var dl: Array = []
	for id in k.flags.get("deeds", []):
		if DEEDS.has(id):
			total += int(DEEDS[id][2])
			dl.append("%s %d" % [DEEDS[id][0], DEEDS[id][2]])
	if not dl.is_empty():
		lines.append("Ehrentaten: " + ", ".join(dl))
	return [total, lines]


## Ehre aus den Ehrentaten eines Laufs
static func deed_honor(k: Career) -> int:
	var t := 0
	for id in k.flags.get("deeds", []):
		if DEEDS.has(id):
			t += int(DEEDS[id][2])
	return t


## Lauf abrechnen (einmal je Karriere): Ehre gutschreiben, Ehrenhalle, Legende bei gefallenem Hauptpiloten.
## Gibt die Ehre zurück (0, wenn schon abgerechnet).
func award(k: Career) -> int:
	if k.flags.get("meta_paid", false):
		return 0
	k.late_deeds()
	var h: Array = honor_for(k)
	var pts: int = h[0]
	honor += pts
	honor_total += pts
	runs += 1
	var fallen := k.game_over.contains("Pilot ist tot")
	if fallen:
		legend_xp = mini(LEGEND_XP_MAX, legend_xp + 1)
	for id in k.flags.get("deeds", []):
		deeds[id] = int(deeds.get(id, 0)) + 1
	hall.push_front({"date": Time.get_date_string_from_system(), "name": k.pilots[0]["name"] if not k.pilots.is_empty() else "",
		"unit": k.unit_name, "origin": k.origin, "preset": k.flags.get("preset", "normal"), "act": k.act,
		"rows": k.visited.size(), "wins": k.wins, "kills": int(k.chron.get("kills", 0)), "honor": pts,
		"end": k.game_over if k.game_over != "" else ("Karriere abgeschlossen" if k.act_done else ""), "fallen": fallen,
		"deeds": (k.flags.get("deeds", []) as Array).size()})
	if hall.size() > HALL_MAX:
		hall.resize(HALL_MAX)
	k.flags["meta_paid"] = true
	k.save()
	save()
	return pts


# --- Mech-Kodex (seit 3.12.0) ---------------------------------------------

const CODEX_KEYS := ["seen", "killed", "salvaged", "owned"]


## Nur BattleMechs aus der Auswahl kommen in den Kodex
static func codex_ok(id: String) -> bool:
	return Defs.MECH_CHOICES.has(id)


## Ereignisse eintragen: ids je Schlüssel, z. B. {"seen": ["atlas"], "killed": ["atlas"]}. Speichert sofort.
static func codex_record(ev: Dictionary) -> void:
	if not codex_enabled:
		return
	var m := load_meta()
	var any := false
	for key in ev:
		for id in ev[key]:
			if not codex_ok(id):
				continue
			var e: Dictionary = m.codex.get(id, {})
			e[key] = int(e.get(key, 0)) + 1
			if key != "seen":
				e["seen"] = maxi(1, int(e.get("seen", 0)))
			m.codex[id] = e
			any = true
	if any:
		m.save()


func codex_known(id: String) -> bool:
	return int(codex.get(id, {}).get("seen", 0)) > 0


## Kodex-Eintrag aus den Daten: Beschreibung mit Rolle, Bewegung, Bewaffnung, Panzerung
static func codex_text(id: String) -> String:
	var t: Dictionary = Defs.MECHS[id]
	var sm := Mech.summary(id)
	var m := Mech.create(id)
	var dmg := 0
	var far := 0
	var near := 0
	for w in m.weapons():
		var wd: Dictionary = Defs.WEAPONS[w["id"]]
		var dm := int(wd.get("damage", 0))
		dmg += dm
		if int(wd["range"][2]) >= 15:
			far += dm
		elif int(wd["range"][2]) <= 9:
			near += dm
	var role := "Allrounder"
	if m.walk_mp() >= 6:
		role = "Späher"
	elif far > near * 1.5:
		role = "Feuerunterstützung"
	elif near > far * 1.5 and m.walk_mp() >= 5:
		role = "Jäger für den Nahkampf"
	elif near > far * 1.5:
		role = "Schläger für kurze Distanz"
	if int(t["tonnage"]) >= 80 and role == "Allrounder":
		role = "Linienbrecher"
	var arm := 0
	for z in m.zones:
		arm += int(m.zones[z]["armor"]) + int(m.zones[z]["rear"])
	var jump := m.jump_mp()
	var lines: Array = []
	lines.append("%s, %d t, %s. Rolle: %s." % [t["name"], t["tonnage"], String(t["class"]).to_lower(), role])
	lines.append("Bewegung %d/%d%s · Panzerung %d · Kühlung %d" % [m.walk_mp(), m.run_mp(), "/%d Sprung" % jump if jump > 0 else "", arm, m.cooling()])
	lines.append("Bewaffnung: %s (zusammen %d Schaden je Salve)" % [sm["weapons"], dmg])
	return "\n".join(lines)


func codex_count() -> int:
	var n := 0
	for id in Defs.MECH_CHOICES:
		if codex_known(id):
			n += 1
	return n


## Zeile für die Ehrenhalle
static func hall_text(e: Dictionary) -> String:
	var who: String = e.get("name", "")
	if String(e.get("unit", "")) != "":
		who += " · " + String(e["unit"])
	var nd := int(e.get("deeds", 0))
	var deed_txt := (" · ★ %d %s" % [nd, "Ehrentat" if nd == 1 else "Ehrentaten"]) if nd > 0 else ""
	return "%s · %s · %s · Akt %d, %d Stationen · %d Siege, %d Gegner · %d Ehre%s%s\n%s" % [e.get("date", ""), who,
		CareerConfig.PRESET_NAMES.get(e.get("preset", "normal"), "?"), int(e.get("act", 1)), int(e.get("rows", 0)),
		int(e.get("wins", 0)), int(e.get("kills", 0)), int(e.get("honor", 0)), deed_txt,
		" · ✝ gefallen" if e.get("fallen", false) else "", e.get("end", "")]
