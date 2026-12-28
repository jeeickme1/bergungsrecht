class_name CareerConfig
extends RefCounted
## Einstellbare Karriere (seit 2.0.0): Voreinstellungen Leicht, Normal, Hart und Eigene.
## Die Werte stehen im Spielstand und gelten für die ganze Karriere. Kein UI-Code.

## [Schlüssel, Bezeichnung, Gruppe, Normalwert, kleinster, größter, Schritt, Format]
## Formate: int, money, pct (Anteil 0–1 als %), x (Faktor), t (Tonnen), bool, choice (Index in CHOICES)
const ITEMS := [
	["start_mech", "Startmech", "Start", 0, 0, 2, 1, "choice"],
	["kill_xp", "XP je besiegtem Gegner", "Erfahrung", 1, 0, 5, 1, "int"],
	["part_xp", "XP je aktivem Einsatz", "Erfahrung", 1, 0, 3, 1, "int"],
	["event_xp", "Sonder-XP aus Ereignissen", "Erfahrung", 1.0, 0.0, 3.0, 0.5, "x"],
	["credits", "Startgeld", "Start", 20000, 0, 100000, 5000, "money"],
	["armor", "Panzerungsschrott", "Start", 40, 0, 160, 8, "int"],
	["structure", "Strukturteile", "Start", 10, 0, 40, 5, "int"],
	["spares", "Ersatzteile", "Start", 6, 0, 30, 2, "int"],
	["ammo_tons", "Munition je Waffentyp", "Start", 1.0, 0.0, 4.0, 0.5, "t"],
	["storage", "Lager", "Start", 75, 35, 155, 20, "t"],
	["hangar", "Hangarplätze", "Start", 4, 2, 8, 2, "int"],
	["gunnery", "Schütze zu Beginn", "Start", 4, 1, 6, 1, "int"],
	["piloting", "Steuern zu Beginn", "Start", 5, 2, 7, 1, "int"],
	["tactics", "Taktik zu Beginn", "Start", 0, 0, 3, 1, "int"],
	["draw", "Handkarten je Runde", "Start", 2, 1, 4, 1, "int"],
	["debt", "Schulden", "Schulden", 300000, 100000, 600000, 50000, "money"],
	["rate_every", "Rate alle … Begegnungen", "Schulden", 4, 3, 6, 1, "int"],
	["interest", "Zins je Rate", "Schulden", 0.06, 0.0, 0.15, 0.01, "pct"],
	["principal", "Tilgung je Rate", "Schulden", 25000, 10000, 60000, 5000, "money"],
	["bankrupt", "Pleite = Game Over", "Schulden", true, false, true, 1, "bool"],
	["enemy", "Gegnerstärke", "Gegner", 1.1, 0.6, 1.6, 0.1, "pct"],
	["max_tons", "Schwerster Gegner im Kontrakt", "Gegner", 55, 35, 100, 5, "t"],
	["skilled", "Anteil erfahrener Gegner", "Gegner", 0.5, 0.0, 1.0, 0.1, "pct"],
	["vehicles", "Anteil Fahrzeuge", "Gegner", 0.6, 0.0, 1.0, 0.1, "pct"],
	["predamage", "Höchster Vorschaden", "Gegner", 0.25, 0.0, 0.5, 0.05, "pct"],
	["missions", "Anteil Sonderaufträge (Attentat, Aufklärung, Halten)", "Gegner", 0.45, 0.0, 1.0, 0.05, "pct"],
	["withdraw", "Zwangsrückzug kampfunfähiger Gegner", "Gegner", true, false, true, 1, "bool"],
	["rivals", "Erzfeinde (entkommene Gegner kehren zurück)", "Gegner", true, false, true, 1, "bool"],
	["salvage", "Bergungsrecht je Kontrakt (±)", "Bergung und Geld", 0, -1, 2, 1, "int"],
	["trade", "Geld je verzichtetem Teil", "Bergung und Geld", 0.6, 0.2, 1.0, 0.1, "pct"],
	["sell", "Verkaufspreise", "Bergung und Geld", 1.0, 0.5, 1.5, 0.1, "pct"],
	["wages", "Löhne", "Bergung und Geld", 1.0, 0.0, 2.0, 0.25, "pct"],
	["stock", "Händlerbestand nach Gefechten", "Versorgung", 2, 1, 3, 1, "int"],
	["late_damage", "Akt I ab Station 7 · höchstens 20 % Vorschaden", "Gegner", false, false, true, 1, "bool"],
	["repair", "Reparaturpreise", "Reparatur", 1.0, 0.5, 2.0, 0.25, "pct"],
	["field", "Aufschlag unterwegs", "Reparatur", 2.0, 1.0, 3.0, 0.5, "x"],
	["job_zone", "Neuaufbau unterwegs (Begegnungen)", "Reparatur", 2, 1, 4, 1, "int"],
	["job_comp", "Bauteil unterwegs (Begegnungen)", "Reparatur", 1, 1, 3, 1, "int"],
	["psr_base", "Pilotenprobe ab … + Tonnage ÷ 5 Schaden", "Härte", 15, 10, 25, 1, "int"],
	["main_death", "Tod des eigenen Piloten = Game Over", "Härte", true, false, true, 1, "bool"],
	["retreat", "Rückzug ohne Game Over", "Härte", true, false, true, 1, "bool"],
	["full_path", "Ganzer Pfad mit Details sichtbar", "Härte", false, false, true, 1, "bool"],
]

## Bezeichnungen der Auswahlwerte (Format choice)
const CHOICES := {
	"start_mech": ["3 Angebote", "Zufall", "Phoenix Hawk fest"],
}

const PRESET_ORDER := ["leicht", "normal", "hart", "eigene"]
const PRESET_NAMES := {"leicht": "Leicht", "normal": "Normal", "hart": "Hart", "eigene": "Eigene"}
const PRESET_TEXT := {
	"leicht": "Mehr Geld und Material, schwächere Gegner, weniger Schulden. Dein Pilot überlebt schwer verletzt statt zu sterben.",
	"normal": "So ist Akt I gedacht: hart, aber machbar. Seit 3.5.0 etwas härter (Gegner +10 %, Zins 6 %); die Freischaltungen der Ehrenhalle gleichen das aus.",
	"hart": "Weniger Material, stärkere Gegner, höhere Rate. Kein Fehler wird verziehen.",
	"eigene": "Alle Werte selbst festlegen. Ausgangspunkt ist die zuletzt gewählte Voreinstellung.",
}
## Abweichungen von Normal
const PRESETS := {
	"leicht": {"kill_xp": 2, "event_xp": 1.5, "credits": 40000, "armor": 64, "structure": 20, "spares": 10, "ammo_tons": 2.0,
		"debt": 200000, "interest": 0.03, "enemy": 0.8, "max_tons": 50, "skilled": 0.3, "predamage": 0.3, "trade": 0.8,
		"stock": 3, "job_zone": 1, "salvage": 1, "wages": 0.75, "principal": 20000, "sell": 1.1,
		"repair": 0.75, "field": 1.5, "main_death": false},
	"normal": {},
	"hart": {"part_xp": 0, "credits": 10000, "armor": 16, "structure": 5, "spares": 2, "ammo_tons": 0.5, "debt": 400000,
		"interest": 0.08, "enemy": 1.3, "max_tons": 60, "skilled": 0.7, "predamage": 0.15, "trade": 0.5, "sell": 0.8,
		"stock": 1, "job_zone": 3, "job_comp": 2, "salvage": -1, "wages": 1.25, "principal": 30000,
		"repair": 1.25, "field": 2.5, "retreat": false},
}


const AREAS := {
	"Kampf": ["enemy", "max_tons", "skilled", "predamage", "late_damage"],
	"Wirtschaft": ["credits", "debt", "interest", "principal", "wages", "sell", "trade"],
	"Versorgung": ["armor", "spares", "structure", "ammo_tons", "stock", "salvage", "repair", "field", "job_zone", "job_comp"],
	"Entwicklung": ["part_xp", "kill_xp", "event_xp"],
}


static func apply_area(cfg: Dictionary, area: String, level: String) -> Dictionary:
	var result := cfg.duplicate()
	var values := preset(level)
	for key in AREAS[area]:
		result[key] = values[key]
	return result


static func area_level(cfg: Dictionary, area: String) -> String:
	for level in ["leicht", "normal", "hart"]:
		if apply_area(cfg, area, level) == cfg:
			return level
	return "eigene"


static func item(key: String) -> Array:
	for it in ITEMS:
		if it[0] == key:
			return it
	return []


static func defaults() -> Dictionary:
	var d := {}
	for it in ITEMS:
		d[it[0]] = it[3]
	return d


## Werte einer Voreinstellung (unbekannt oder "eigene" = Normal)
static func preset(name: String) -> Dictionary:
	var d := defaults()
	for k in PRESETS.get(name, {}):
		d[k] = PRESETS[name][k]
	return d


## Fehlende Schlüssel (älterer Spielstand) mit Normalwerten auffüllen
static func complete(cfg: Dictionary) -> Dictionary:
	var d := defaults()
	for k in cfg:
		if d.has(k):
			d[k] = cfg[k]
	return d


## Einen Wert um Schritte verändern, innerhalb der Grenzen (Ja/Nein wird umgeschaltet)
static func step(cfg: Dictionary, key: String, dir: int) -> void:
	var it := item(key)
	if it.is_empty():
		return
	if it[7] == "bool":
		cfg[key] = not bool(cfg[key])
		return
	if it[7] == "choice":
		var n := int(it[5]) - int(it[4]) + 1
		cfg[key] = int(it[4]) + posmod(int(cfg[key]) - int(it[4]) + (dir if dir != 0 else 1), n)
		return
	var v: float = float(cfg[key]) + float(it[6]) * dir
	v = clampf(snappedf(v, float(it[6])), float(it[4]), float(it[5]))
	cfg[key] = int(round(v)) if typeof(it[3]) == TYPE_INT else v


static func value_text(key: String, v) -> String:
	var it := item(key)
	if it.is_empty():
		return str(v)
	match it[7]:
		"bool":
			return "ja" if bool(v) else "nein"
		"money":
			return Career.money(int(v))
		"pct":
			return "%d %%" % int(round(float(v) * 100))
		"x":
			return ("×%.1f" % float(v)).replace(".", ",").replace(",0", "")
		"t":
			return "%s t" % Career._tons(float(v))
		"choice":
			var names: Array = CHOICES.get(key, [])
			return names[int(v)] if int(v) >= 0 and int(v) < names.size() else str(v)
	return ("%+d" % int(v)) if key == "salvage" else str(v)


## Welche Voreinstellung passt genau? ("eigene", wenn keine)
static func preset_of(cfg: Dictionary) -> String:
	for name in ["normal", "leicht", "hart"]:
		if preset(name) == complete(cfg):
			return name
	return "eigene"


## Abweichungen von Normal in einer Zeile (fürs Protokoll und den Spielstand-Dialog)
static func summary(cfg: Dictionary) -> String:
	var name := preset_of(cfg)
	var diff: Array = []
	var d := defaults()
	for it in ITEMS:
		if cfg.get(it[0], it[3]) != d[it[0]]:
			diff.append("%s %s" % [it[1], value_text(it[0], cfg[it[0]])])
	return PRESET_NAMES[name] + ("" if diff.is_empty() else ": " + ", ".join(diff))
