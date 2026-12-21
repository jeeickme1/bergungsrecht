class_name Settings
extends RefCounted
## Einstellungen, gespeichert in user://settings.cfg.

const PATH := "user://settings.cfg"

## Pilotenstufen: [Name, Schütze, Steuern] in W20-Punkten (kleiner = besser)
const PILOT_LEVELS := [["Grün", 5, 7], ["Regulär", 3, 5], ["Veteran", 1, 3], ["Elite", -1, 1]]

## Bericht nach jeder Abhandlung als Fenster zeigen
static var show_reports := true
## Index in PILOT_LEVELS für die Piloten der KI und der Spieler
static var ai_pilots := 1
static var player_pilots := 1
## Durchlauf-Protokoll mitschreiben (seit 1.4.2)
static var run_log := true
## Seit 3.1.0: Tutorial (geführte Hinweise), schon gefragt, gesehene Schritte
static var tutorial_on := true
## Seit 3.2.0: grafische Wiedergabe: 0 = An, 2 = Aus (1 = „Schnell“ bis 3.6, wird beim Laden umgestellt)
static var anim := 0
## Seit 3.7.0: Tempo der Wiedergabe in Stufen (Index in ANIM_SPEEDS), Normal = 2
static var anim_speed := 2
const ANIM_SPEEDS := [0.5, 0.75, 1.0, 1.5, 2.5]
const ANIM_SPEED_NAMES := ["Sehr langsam", "Langsam", "Normal", "Schnell", "Sehr schnell"]
## Seit 3.4.0: Vibration bei Treffer, Krit, Sturz und Ausfall eigener Einheiten
static var vibrate := true
## Seit 3.10.0: klassisches Hauptmenü statt der Büro-Szene
static var classic_menu := false
static var tutorial_asked := false
static var tutorial_seen: Array = []
static var _loaded := false


static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return
	show_reports = cf.get_value("game", "show_reports", show_reports)
	ai_pilots = clampi(cf.get_value("game", "ai_pilots", ai_pilots), 0, PILOT_LEVELS.size() - 1)
	player_pilots = clampi(cf.get_value("game", "player_pilots", player_pilots), 0, PILOT_LEVELS.size() - 1)
	run_log = cf.get_value("game", "run_log", run_log)
	anim = clampi(cf.get_value("game", "anim", anim), 0, 2)
	if cf.has_section_key("game", "anim_speed"):
		anim_speed = clampi(int(cf.get_value("game", "anim_speed", anim_speed)), 0, ANIM_SPEEDS.size() - 1)
	elif anim == 1:
		# alte Einstellung „Schnell“ → An, sehr schnell
		anim = 0
		anim_speed = ANIM_SPEEDS.size() - 1
	vibrate = bool(cf.get_value("game", "vibrate", vibrate))
	classic_menu = bool(cf.get_value("game", "classic_menu", classic_menu))
	tutorial_on = cf.get_value("tutorial", "on", tutorial_on)
	tutorial_asked = cf.get_value("tutorial", "asked", tutorial_asked)
	tutorial_seen = cf.get_value("tutorial", "seen", []).duplicate()


static func save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("game", "show_reports", show_reports)
	cf.set_value("game", "ai_pilots", ai_pilots)
	cf.set_value("game", "player_pilots", player_pilots)
	cf.set_value("game", "run_log", run_log)
	cf.set_value("game", "anim", anim)
	cf.set_value("game", "anim_speed", anim_speed)
	cf.set_value("game", "vibrate", vibrate)
	cf.set_value("game", "classic_menu", classic_menu)
	cf.set_value("tutorial", "on", tutorial_on)
	cf.set_value("tutorial", "asked", tutorial_asked)
	cf.set_value("tutorial", "seen", tutorial_seen)
	cf.save(PATH)


static func pilot_text(level: int) -> String:
	var p: Array = PILOT_LEVELS[level]
	return "%s (Schütze %d, Steuern %d)" % [p[0], p[1], p[2]]


## [Schütze, Steuern] je Team für Combat.setup
static func team_skills(human_flags: Array) -> Array:
	var out: Array = []
	for team in 2:
		var p: Array = PILOT_LEVELS[player_pilots if human_flags[team] else ai_pilots]
		out.append([p[1], p[2]])
	return out


## Seit 3.7.0: Faktor für die Wiedergabe (1 = Normal)
static func anim_factor() -> float:
	return float(ANIM_SPEEDS[clampi(anim_speed, 0, ANIM_SPEEDS.size() - 1)])
