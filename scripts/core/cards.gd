class_name Cards
extends RefCounted
## Aktionskarten (Konzept: KARRIERE.md, Abschnitt 8).
## Jede Aktionskarte hat einen Vorteil (pro) und einen Nachteil (con). Belastungskarten haben nur einen
## Nachteil und belegen einen Kartenplatz.
##
## phase: wann die Karte gespielt werden darf
##   "move"     Bewegungsphase, bevor die Einheit zieht
##   "start"    Bewegungsphase, bevor irgendeine Einheit gezogen hat
##   "weapons"  Waffenphase, bevor die Einheit erklärt
##   "physical" Nahkampfphase, bevor die Einheit erklärt
##   "any"      in jeder Phase, in der die Einheit am Zug ist (Reaktionen werden „vorbereitet“
##              und wirken beim nächsten passenden Wurf in dieser Runde)
##   "burden"   Belastungskarte, nicht spielbar
## needs: Ausrüstung am aktiven Mech: "jump", "missile", "energy", "ammo", "hand"
## exhaust: nach dem Ausspielen bis zum Kampfende weg

const CARDS := {
	"cover_fire": {"name": "Deckungsfeuer", "phase": "move",
		"pro": "Gegnerische Schüsse auf alle anderen Lanzenmitglieder haben diese Runde Zielwert +{n}.",
		"con": "Eigene Schüsse haben diese Runde Zielwert +2."},
	"salvage_window": {"name": "Bergungsfenster", "phase": "move", "exhaust": true,
		"pro": "Bei Sieg kosten Wracks in diesem Gefecht nur 2 statt 3 Bergungsrechte.",
		"con": "Eigene Schüsse haben diese Runde Zielwert +2. Nur einmal pro Gefecht mit Wrackbergung."},
	# --- Startdeck ---
	"steady": {"name": "Ruhige Hand", "phase": "weapons",
		"pro": "Alle eigenen Zielwerte −{n}.", "con": "Höchstens 2 Waffen feuern in dieser Runde."},
	"full_throttle": {"name": "Vollgas", "phase": "move",
		"pro": "Laufen +{n} Bewegungspunkte.", "con": "+3 Hitze."},
	"juke": {"name": "Haken schlagen", "phase": "move",
		"pro": "Bewegungszuschlag gegen dich +{n}.", "con": "Eigene Zielwerte +2 in dieser Runde."},
	"coolant": {"name": "Kühlmittel fluten", "phase": "any", "exhaust": true,
		"pro": "In der Hitzephase −{n} Hitze.", "con": "Verbraucht bis Kampfende."},
	"brace": {"name": "Abfangen", "phase": "any",
		"pro": "Nächste Pilotenprobe in dieser Runde −{n}.", "con": "Kein Nahkampf in dieser Runde."},
	"second_look": {"name": "Zweiter Blick", "phase": "any", "exhaust": true,
		"pro": "Der nächste eigene Treffer- oder Pilotenwurf dieser Runde, der misslingt, wird wiederholt.",
		"con": "Verbraucht bis Kampfende."},
	"target_lock": {"name": "Zielerfassung", "phase": "weapons", "shot": true,
		"pro": "Ein Schuss (deine stärkste Waffe): Trefferzone zweimal würfeln, die schwächere Zone zählt.",
		"con": "Dieser Schuss +2."},
	# --- Belohnungskarten: Feuer ---
	"alpha": {"name": "Alpha-Schlag", "phase": "weapons",
		"pro": "Alle Zielwerte −{n}, alle Waffen dürfen feuern.", "con": "Waffenhitze dieser Runde × 1,5."},
	"missile_lane": {"name": "Raketenkorridor", "phase": "weapons", "needs": "missile",
		"pro": "Clusterwurf +{n} für alle Raketenwerfer.", "con": "Jeder Werfer verbraucht 2 Schuss."},
	"overload": {"name": "Überladung", "phase": "weapons", "needs": "energy", "shot": true,
		"pro": "Deine stärkste Energiewaffe +{n} % Schaden.",
		"con": "Doppelte Hitze dieser Waffe; bei einer natürlichen 1 ist sie zerstört."},
	"headshot": {"name": "Kopfschuss", "phase": "weapons", "shot": true,
		"pro": "Trifft deine stärkste Waffe ein liegendes, abgeschaltetes oder bewegungsunfähiges Ziel, geht der Treffer in den Kopf.",
		"con": "Dieser Schuss +4."},
	"focus": {"name": "Sensoren fokussieren", "phase": "weapons", "shot": true,
		"pro": "Deine stärkste Waffe ignoriert Wald-Zuschläge.", "con": "Alle anderen Schüsse +2."},
	"save_ammo": {"name": "Munition schonen", "phase": "weapons", "needs": "ammo", "shot": true,
		"pro": "Deine stärkste Munitionswaffe verbraucht keinen Schuss.", "con": "Dieser Schuss +2."},
	# --- Bewegung ---
	"jet_overdrive": {"name": "Düsen überlasten", "phase": "move", "needs": "jump",
		"pro": "Springen +{n} Bewegungspunkte.", "con": "Nach dem Sprung W20: bei 1–5 fällt eine Sprungdüse aus."},
	"hold": {"name": "Stellung halten", "phase": "move",
		"pro": "Wenn du stehen bleibst: eigene Zielwerte −{n}.", "con": "Gegner −2 gegen dich."},
	"situational": {"name": "Lagebild", "phase": "start",
		"pro": "Müsste dein Team zuerst ziehen, zieht es diese Runde zuletzt.", "con": "Nächste Runde ziehst du nur 1 Karte."},
	"intercept": {"name": "Funk abhören", "phase": "weapons", "exhaust": true,
		"pro": "Du siehst, worauf die Gegner in dieser Runde schießen.", "con": "Verbraucht bis Kampfende."},
	# --- Nahkampf ---
	"ram": {"name": "Rammbock", "phase": "physical",
		"pro": "Faustschlag und Tritt +{n} % Schaden.", "con": "Dein schlagendes Glied nimmt 3 Schaden."},
	"shoulder_throw": {"name": "Schulterwurf", "phase": "physical", "needs": "hand",
		"pro": "Stoßen −{n}, das Ziel stürzt bei Treffer.", "con": "Danach machst du selbst eine Pilotenprobe."},
	# --- Technik und Pilot ---
	"field_repair": {"name": "Notreparatur", "phase": "any",
		"pro": "Am Rundenende bekommt deine am stärksten beschädigte Zone {n} Panzerung zurück.",
		"con": "Nächste Runde kein Laufen und kein Springen."},
	"dump_ammo": {"name": "Munition abwerfen", "phase": "any", "needs": "ammo",
		"pro": "Dein gefährlichstes Munitionsfach wird geleert und kann nicht mehr explodieren.", "con": "Die Munition ist weg."},
	"restart": {"name": "Reaktor-Neustart", "phase": "any",
		"pro": "Wirst du abgeschaltet, fährt der Reaktor sofort wieder hoch. Liegt sie auf der Hand, wirkt sie von selbst.",
		"con": "+5 Hitze in der Hitzephase."},
	"adrenaline": {"name": "Adrenalin", "phase": "any",
		"pro": "Der nächste Bewusstseinswurf in dieser Runde gelingt.", "con": "Nach dem Kampf +1 Verletzung."},
	# --- Besondere ---
	"maras_lesson": {"name": "Maras Lektion", "phase": "weapons",
		"pro": "Alle eigenen Zielwerte −{n}.", "con": "Kein Nachteil."},
	# Seit 3.0.0: aus Maras Faden in Akt II
	"maras_legacy": {"name": "Maras Vermächtnis", "phase": "weapons",
		"pro": "Alle eigenen Zielwerte −{n}, dazu 4 Kühlung in der Hitzephase.", "con": "Kein Nachteil."},
	# --- Belastungskarten ---
	"burden_gyro": {"name": "Wackliges Gyroskop", "phase": "burden",
		"pro": "", "con": "Laufen oder Springen braucht in dieser Runde eine Pilotenprobe. Weg, wenn das Gyroskop repariert ist."},
	"burden_patch": {"name": "Billig geflickt", "phase": "burden",
		"pro": "", "con": "Beim Ziehen verliert eine zufällige Zone 3 Panzerung. Weg nach ordentlicher Reparatur."},
	"burden_jam": {"name": "Klemmende Zufuhr", "phase": "burden",
		"pro": "", "con": "Beim Ziehen feuert eine zufällige Munitionswaffe in dieser Runde nicht."},
	"burden_nightmare": {"name": "Albtraum", "phase": "burden",
		"pro": "", "con": "Beim Ziehen: alle eigenen Proben +2 in dieser Runde. Weg bei weniger als 3 Verletzungen."},
	"burden_creditor": {"name": "Gläubiger im Nacken", "phase": "burden",
		"pro": "", "con": "Keine Wirkung, blockiert den Platz. Weg nach einer Sondertilgung von mindestens ₡ 20.000."},
	"burden_mara": {"name": "Erinnerung an Mara", "phase": "burden",
		"pro": "", "con": "Keine Wirkung, blockiert den Platz. Am Grab von Mara kann sie sich verwandeln."},
}

## Seit 1.2.0: Grundwerte der Karten (W20-Punkte, Bewegungspunkte, Hitze, Panzerung oder Prozent).
## Jede Stufe Taktik des Piloten legt 1 drauf, bei Prozentwerten 10.
const VALUES := {"cover_fire": 2, "steady": 4, "maras_lesson": 4, "maras_legacy": 6, "full_throttle": 3, "juke": 4, "coolant": 10, "brace": 6,
	"alpha": 3, "missile_lane": 6, "overload": 50, "jet_overdrive": 3, "hold": 4, "ram": 50, "shoulder_throw": 4,
	"field_repair": 8}
const PERCENT := ["overload", "ram"]
## Taktik: ab dieser Stufe 3 Karten ziehen, ab dieser eine Karte in die nächste Runde halten
const TACTICS_DRAW3 := 2
const TACTICS_HOLD := 4

const START_DECK := ["steady", "steady", "full_throttle", "juke", "coolant", "brace", "second_look", "target_lock",
	"burden_mara"]

## Belohnungen (Wahl 1 aus 3)
const REWARD_POOL := ["cover_fire", "salvage_window", "alpha", "missile_lane", "overload", "headshot", "focus", "save_ammo", "jet_overdrive", "hold",
	"situational", "intercept", "ram", "shoulder_throw", "field_repair", "dump_ammo", "restart", "adrenaline",
	"steady", "coolant", "second_look", "target_lock"]

const PHASE_NAMES := {"move": "Bewegung", "start": "Rundenbeginn", "weapons": "Waffen", "physical": "Nahkampf",
	"any": "jederzeit", "burden": "Belastung"}


static func card_name(id: String) -> String:
	return CARDS[id]["name"]


static func is_burden(id: String) -> bool:
	return CARDS[id]["phase"] == "burden"


## Wert einer Karte bei dieser Taktik (0 = keine Zahl)
static func value(id: String, tactics := 0) -> int:
	if not VALUES.has(id):
		return 0
	return int(VALUES[id]) + maxi(0, tactics) * (10 if id in PERCENT else 1)


## Vorteil mit eingesetzter Zahl
static func pro_text(id: String, tactics := 0) -> String:
	return String(CARDS[id]["pro"]).replace("{n}", str(value(id, tactics)))


static func text(id: String, tactics := 0) -> String:
	var c: Dictionary = CARDS[id]
	if c["phase"] == "burden":
		return "%s (Belastung)\n%s" % [c["name"], c["con"]]
	var t := "%s · %s\n+ %s\n− %s" % [c["name"], PHASE_NAMES[c["phase"]], pro_text(id, tactics), c["con"]]
	if tactics > 0 and VALUES.has(id):
		t += "\n(Taktik %d: +%d)" % [tactics, value(id, tactics) - value(id)]
	if c.has("needs"):
		t += "\nBraucht: " + {"jump": "Sprungdüsen", "missile": "Raketenwerfer", "energy": "Energiewaffe",
			"ammo": "Munitionswaffe", "hand": "Hand"}[c["needs"]]
	return t


## Hat der Mech die Ausrüstung, die die Karte braucht?
static func equipment_ok(id: String, m: Mech) -> bool:
	var need: String = CARDS[id].get("needs", "")
	match need:
		"jump": return m.jump_mp() > 0
		"hand": return m.zone_has_intact("LA", "hand") and m.zone_has_intact("RA", "hand")
		"missile", "energy", "ammo":
			for w in m.weapons():
				var wd: Dictionary = Defs.WEAPONS[w["id"]]
				if need == "missile" and wd.has("missiles"):
					return true
				if need == "energy" and not wd.get("ammo", false):
					return true
				if need == "ammo" and wd.get("ammo", false) and m.ammo_left(w["id"]) > 0:
					return true
			return false
	return true
