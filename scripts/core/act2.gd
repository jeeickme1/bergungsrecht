class_name Act2
extends RefCounted
## Seit 3.0.0: Akt II (KARRIERE 22.3 und 30). Daten und Texte: Ruks Logbuch, die Wahl zwischen den
## beiden Wegen, zwei Welten, Brakk als wiederkehrender Gegner, Feldzüge, Vertragsverhandlung,
## Maras Faden und das Finale. Die Regeln dazu stehen in Career.

const CREDITOR := "Varga-Konsortium"
const NEMESIS := "Brakk"

## Die beiden Wege nach Akt I
const PATH_ORDER := ["creditor", "rebel"]
const PATHS := {
	"creditor": {"name": "Für Varga arbeiten", "short": "Vargas Auftrag",
		"text": "Varga bietet an, Maras Schuld gegen Aufträge zu verrechnen. Schmutzige Arbeit, aber du kommst nah an ihn heran.",
		"effect": "Keine Zinsen mehr. Ein Viertel jeder Belohnung geht direkt an Varga und tilgt die Schuld. Die Raten bleiben."},
	"rebel": {"name": "Gegen Varga kämpfen", "short": "Freihändler von Valdris",
		"text": "Die Freihändler von Valdris zahlen jeden, der Varga schadet. Solange der Schuldschein vor Gericht liegt, verlangt die Hafenbank keine Raten.",
		"effect": "Keine Raten mehr (Löhne bleiben), Belohnungen +20 %. Varga hetzt dir Brakk auf den Hals: Er taucht auch in Kontrakten auf."},
}

## Ruks Logbuch: Seiten der Übergangsgeschichte ({jory}, {mara}, {intel} setzt Career.logbook_pages ein)
const LOGBOOK := [
	["Ruks Logbuch", "Im Cockpit des Phoenix Hawk findest du Ruks Logbuch. Die meisten Einträge sind Beutelisten. Einer nicht:\n\n„Zahlung erhalten, V.-Konsortium, Ostara. Auftrag: Raumhafen Hesper. Werkstatt Voss zuerst.“"],
	["Werkstatt Voss zuerst", "Mara war kein Zufallsopfer. Jemand wollte ihre Werkstatt brennen sehen.\n\nDas Varga-Konsortium hält Maras Schuldschein bei der Hafenbank. Mit Maras Tod sollte ihr Land an Varga fallen. Dann kamst du.\n\n{mara}"],
	["Brakk", "Ruks Stellvertreter Brakk ist mit dem Rest der Aschekrähen entkommen. Er kennt deinen Mech, und er arbeitet jetzt für Varga.\n\n{intel}{jory}"],
]

## Zwei Welten mit eigenen Umgebungen. rows = erste und letzte Reihe des Pfads.
const WORLDS := [
	{"name": "Ostara", "first": 0, "last": 5, "envs": ["desert", "mountains", "storm", "night"],
		"text": "Eine Wüstenwelt mit Vargas Erzminen. Hitze, Staub, Gebirge."},
	{"name": "Valdris", "first": 6, "last": 11, "envs": ["city", "rain", "swamp", "night"],
		"text": "Eine Handelswelt mit Städten, Regen und Sumpf. Hier sitzt Varga."},
]
## Anteil der Kämpfe mit der Umgebung der Welt (sonst gemäßigt)
const WORLD_ENV_SHARE := 0.6

## Gegner in Akt II: Kampfkraft und Tonnage höher, mehr erfahrene Piloten
const BUDGET := 1.2
## Seit 3.12.0: Die Gegnerstärke steigt über den Akt von BUDGET_START (Reihe 0) auf BUDGET_END (letzte Reihe);
## BUDGET gilt nur noch für das Finale
const BUDGET_START := 1.0
const BUDGET_END := 1.3
## Seit 3.12.0: Der schwerste Gegner ist höchstens so viel schwerer als dein schwerster einsatzbereiter Mech
const CAP_TONS := 20
const CAP_TONS_ELITE := 30


static func budget(row: int, rows: int) -> float:
	return lerpf(BUDGET_START, BUDGET_END, clampf(float(row) / maxf(1.0, rows - 1.0), 0.0, 1.0))
const EXTRA_TONS := 20
const SKILLED_BONUS := 0.2
## Anteil VTOL und Infanterie unter den Fahrzeugplätzen (Akt II); Infanterie in der Stadt öfter
const VTOL_SHARE := 0.3
const INFANTRY_SHARE := 0.2
const INFANTRY_SHARE_CITY := 0.5
## Akt I: Infanterie nur in Stadtkontrakten
const INFANTRY_SHARE_ACT1_CITY := 0.35

## Belohnungen: Rebellenweg +20 %, Gläubigerweg 25 % an Varga
const REBEL_REWARD := 1.2
const CREDITOR_SHARE := 0.25

## Feldzug: zwei Kämpfe hintereinander ohne Werkstatt, die Belohnung kommt am Ende
const CAMPAIGN_SHARE := 0.3
const CAMPAIGN_STAGES := 2
const CAMPAIGN_REWARD := 1.6
const CAMPAIGN_TITLES := ["Minenkorridor räumen", "Konvoi über die Pässe", "Brückenkopf halten und vorstoßen", "Lagerkette ausheben"]

## Vertragsverhandlung (KONZEPT 4): Punkte auf Vorschuss, Bergung und Prämie verteilen
const NEG_POINTS := 3
const NEG_KEYS := ["advance", "salvage", "bonus"]
const NEG_NAMES := {"advance": "Vorschuss", "salvage": "Bergung", "bonus": "Prämie"}
## Vorschuss: je Punkt dieser Anteil der Belohnung sofort (auch bei Rückzug). Prämie: je Punkt mehr bei Sieg.
const NEG_ADVANCE := 0.12
const NEG_BONUS := 0.15
const NEG_DEFAULT := {"advance": 1, "salvage": 1, "bonus": 1}

## Brakk: je Auftritt ein besserer Mech (Index = bisherige Auftritte), im Finale der letzte
const BRAKK_MECHS := ["shadowhawk", "dragon", "thunderbolt", "warhammer"]
const BRAKK_FINAL := "marauder"
## Auf dem Rebellenweg taucht er auch in Kontrakten auf (ab Reihe 2, mit dieser Chance)
const BRAKK_CONTRACT_CHANCE := 0.25

const CLIENTS := {"creditor": ["Varga-Konsortium", "Varga-Minenwache", "Hafenbank Ostara"],
	"rebel": ["Freihändler von Valdris", "Minenarbeiter-Union", "Bürgerwehr Valdris"]}
const CONTRACT_TITLES := {
	"creditor": ["Streikposten räumen", "Schuldner eintreiben", "Konkurrenzmine stilllegen", "Zollstation besetzen",
		"Vargas Lager bewachen", "Frachter sichern"],
	"rebel": ["Vargas Erztransport kapern", "Minenarbeiter schützen", "Zollstation befreien", "Lagerhaus sprengen",
		"Funkstation zerstören", "Schmugglerpfad freikämpfen"],
}
const ELITE_TITLES := ["Brakks Rudel", "Vargas Hauslanze", "Aschekrähen-Rest"]

const FINAL := {
	"creditor": {"title": "Vargas letzte Rechnung",
		"intro": "Varga braucht keine Zeugen mehr. Brakk und Vargas Hauslanze warten am Raumhafen von Valdris. Verstärkung ist unterwegs.",
		"end": "Brakk liegt im Staub. In seinem Cockpit findest du Vargas Befehl, dich zu beseitigen. Mit diesem Beweis und Ruks Logbuch geht die Hafenbank gegen Varga vor. Maras Schuldschein ist nichtig.\n\nDie Werkstatt Voss gehört dir. Diesmal ganz."},
	"rebel": {"title": "Sturm auf Vargas Depot",
		"intro": "Die Freihändler greifen Vargas Depot an. Brakk verteidigt es mit einer vollen Lanze, und aus der Stadt rückt Verstärkung an.",
		"end": "Vargas Depot brennt, Brakk ist geschlagen. Die Freihändler übernehmen die Minen, und vor Gericht zerfällt Vargas Schuldschein.\n\nAuf Hesper IV legst du Blumen auf Maras Grab. Die Werkstatt Voss gehört dir. Diesmal ganz."},
}
const FINAL_WAVE_TURN := 3

## Maras Faden: ein Ereignis je Akt II
const MARA_EVENT := "maras_thread"


## Welt einer Reihe in Akt II
static func world(row: int) -> Dictionary:
	for w in WORLDS:
		if row >= int(w["first"]) and row <= int(w["last"]):
			return w
	return WORLDS[WORLDS.size() - 1]


## Gültige Verteilung der Verhandlungspunkte: jeder Wert 0–3, Summe NEG_POINTS
static func terms_ok(t: Dictionary) -> bool:
	var s := 0
	for k in NEG_KEYS:
		var v := int(t.get(k, 0))
		if v < 0 or v > NEG_POINTS:
			return false
		s += v
	return s == NEG_POINTS
