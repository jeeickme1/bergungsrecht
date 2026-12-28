class_name Defs
extends RefCounted
## Statische Spieldaten nach Classic BattleTech (Total Warfare, Hexkarte), Würfe auf W20 umgestellt.
## Alle Werte aus dem Brettspiel stehen hier als Daten, damit sie sich an einer Stelle ändern lassen.

# --- Würfe ------------------------------------------------------------------
## Alle Würfe sind W20. Eine Probe gelingt, wenn der Wurf den Zielwert erreicht oder übertrifft.
## Eine natürliche 20 gelingt immer, eine natürliche 1 misslingt immer (also 5 % bis 95 %).
## Zuschläge sind eigene W20-Werte (Weg B): ungefähr das Dreifache der Brettspielwerte,
## ein Punkt Zuschlag kostet 5 %.

## Pilotenwerte direkt in W20-Punkten (seit 0.9.0, kleiner = besser): Der Wert kommt unverändert in den
## Zielwert. Grün 6, Regulär 3, Veteran 0, Elite −3; jede Verbesserung senkt den Wert um 1 (5 %).
## (Bis 0.8: Brettspielwerte, umgerechnet mit 3 × Wert − 12; Schütze ist seit 0.9.0 um 3 schlechter.)
## Pilotenwerte in W20-Punkten (seit 0.10.0: 2 × Brettspielwert − 5), Standard Regulär 4/5
const GUNNERY := 3
const PILOTING := 5
const DIE := 20
## Ein Brettspielpunkt Zuschlag in W20 (seit 0.10.0 Faktor 2, vorher 3)
const STEP := 2


## Umrechnung alter Brettspielwerte (Speicherstände bis 0.8)
## Alte Speicherstände bis 0.8: Brettspielwert → W20-Punkte nach der Skala von 0.9 (Faktor 3)
static func skill_from_tabletop(value: int, gunnery: bool) -> int:
	return 3 * value - 12 + (3 if gunnery else 0)


## Brettspielwert (Schütze oder Steuern) → W20-Punkte seit 0.10.0
static func skill_v10(tabletop: float) -> int:
	return int(round(2.0 * tabletop - 5.0))


## Speicherstand 0.9 (Faktor 3) → 0.10 (Faktor 2): erst zurück auf den Brettspielwert
static func skill_from_v09(value: int, gunnery: bool) -> int:
	var tt := (float(value) + (9.0 if gunnery else 12.0)) / 3.0
	return skill_v10(tt)


static func success(roll: int, tn: int) -> bool:
	if roll >= DIE:
		return true
	if roll <= 1:
		return false
	return roll >= tn


## Erfolgschance in Prozent für einen Zielwert auf dem W20 (mindestens 5, höchstens 95).
static func chance(tn: int) -> float:
	return clampi(DIE + 1 - tn, 1, DIE - 1) * 100.0 / DIE


## Seit 3.4.0: Risiken bei einer Hitze am Ende des Zugs (Hitzevorschau): Abschalten und Munition
## in Prozent, dazu die Abzüge im nächsten Zug. "" bei harmloser Hitze.
static func heat_risk_text(h: int, has_ammo: bool) -> String:
	var parts: Array = []
	if h >= AUTO_SHUTDOWN_HEAT:
		parts.append("ABSCHALTUNG sicher")
	elif h >= 14:
		parts.append("Abschalten %d %%" % int(round(100.0 - chance(shutdown_tn(h)))))
	if has_ammo and h >= 19:
		parts.append("Munition %d %%" % int(round(100.0 - chance(ammo_tn(h)))))
	var pen: Array = []
	if heat_to_hit(h) > 0:
		pen.append("Schüsse +%d" % heat_to_hit(h))
	if heat_mp_loss(h) > 0:
		pen.append("Bewegung −%d" % heat_mp_loss(h))
	if not pen.is_empty():
		parts.append("dann " + ", ".join(pen))
	return "" if parts.is_empty() else " · " + " · ".join(parts)


static func chance_text(tn: int) -> String:
	return "%d %%" % int(round(chance(tn)))


## Nötiger Wurf als Text: „≥ 9“, „nur 20“ oder „≥ 2“ (die 1 misslingt immer)
static func need_text(tn: int) -> String:
	if tn > DIE:
		return "nur 20"
	return "≥ %d" % clampi(tn, 2, DIE)


## Wurf mit Kennzeichnung der natürlichen 1 und 20 für das Protokoll
static func roll_text(roll: int) -> String:
	if roll >= DIE:
		return "20 (natürlich)"
	if roll <= 1:
		return "1 (natürlich)"
	return str(roll)


## Bereichstabelle: [[bis Wurf, Ergebnis], ...] aufsteigend
static func band(table: Array, roll: int) -> Variant:
	for e in table:
		if roll <= e[0]:
			return e[1]
	return table[table.size() - 1][1]


# --- Teams ------------------------------------------------------------------

const TEAM_NAMES := ["Lanze A", "Lanze B"]


## Teamnamen und Kürzel je nach Steuerung: eigenes Team „Lanze“ (L1 …), KI-Team „Gegner“ (G1 …).
## Spielen zwei Menschen oder zwei KIs, heißen die Teams „Lanze A“ und „Lanze B“ (A1 …, B1 …).
static func team_names(human_flags: Array) -> Array:
	if human_flags.size() >= 2 and human_flags[0] != human_flags[1]:
		var me := 0 if human_flags[0] else 1
		var out := [[], []]
		out[me] = ["Lanze", "L"]
		out[1 - me] = ["Gegner", "G"]
		return out
	return [["Lanze A", "A"], ["Lanze B", "B"]]
const TEAM_COLORS := [Color("3d8bfd"), Color("d9483b")]
const MAX_PER_TEAM := 4

# --- Bewegung ---------------------------------------------------------------

enum Move { STAND, WALK, RUN, JUMP }
const MOVE_NAMES := ["Stehen", "Gehen", "Laufen", "Springen"]
const MOVE_DONE := ["steht", "geht", "läuft", "springt"]
## W20-Zuschlag des Schützen nach eigener Bewegung
const MOVE_ATTACKER_MOD := [0, 2, 4, 6]
## Aufstehen kostet 2 Bewegungspunkte
const STAND_UP_MP := 2
## Fail-safes: so viele Endphasen bewusstlos = besiegt; so viele Runden ohne Veränderung = Abbruch
const KO_ROUNDS := 3
const STALE_ROUNDS := 5


## Bewegungszuschlag des Ziels nach betretenen Feldern (Stufen wie im Brettspiel, W20-Werte).
static func tmm(hexes: int, jumped: bool) -> int:
	var m := 0
	if hexes >= 25:
		m = 6
	elif hexes >= 18:
		m = 5
	elif hexes >= 10:
		m = 4
	elif hexes >= 7:
		m = 3
	elif hexes >= 5:
		m = 2
	elif hexes >= 3:
		m = 1
	if jumped:
		m += 1
	return m * STEP


# --- Zuschläge (W20) ---------------------------------------------------------

## Reichweite kurz / mittel / weit
const RANGE_MOD := [0, 4, 8]
## je Feld unter der Mindestreichweite (ab dem Mindestfeld selbst)
const MIN_RANGE_MOD := 2
## je Waldpunkt (licht 1, dicht 2) dazwischen oder im Zielfeld
const WOODS_MOD := 2
const PARTIAL_COVER_MOD := 2
const PRONE_ATTACKER_MOD := 4
const PRONE_TARGET_ADJ_MOD := -4
const PRONE_TARGET_FAR_MOD := 2
const IMMOBILE_TARGET_MOD := -8
## Nebenziel im vorderen Bogen / seitlich oder hinten
const SECONDARY_MOD := [2, 4]
## Schäden am Schützen
const SENSOR_HIT_MOD := 4
const SHOULDER_MOD := 8
const ARM_ACTUATOR_MOD := 2
## Nahkampf: Zuschläge auf den Pilotenwert
const KICK_MOD := -4
const PUSH_MOD := -2
## Seit 2.2.0: Rammen und Todessprung (Total Warfare S. 148–150, im Spiel doppelt)
## Pilotenproben nach einem Treffer: gerammt +2, selbst gerammt +2, Todessprung getroffen +2, selbst gesprungen +4
const CHARGE_PSR := 4
const DFA_TARGET_PSR := 4
const DFA_SELF_PSR := 8
## Verfehlter Todessprung: automatischer Sturz wie aus 2 Stufen, auf den Rücken
const DFA_MISS_LEVELS := 2
## Beil: −1 im Brettspiel
const HATCHET_MOD := -2
const AXES := {
	"hatchet": {"tons": 15, "damage": 5, "price": 12000},
	"hatchet_light": {"tons": 20, "damage": 7, "price": 9000},
	"hatchet_heavy": {"tons": 12, "damage": 4, "price": 18000},
}


static func axe_damage(id: String, tons: int) -> int:
	return ceili(float(tons) / AXES[id].damage)

const PHYS_ACTUATOR_MOD := 4
const PHYS_HAND_FOOT_MOD := 2
## Pilotenproben
const PSR_GYRO_HIT := 6
const PSR_LEG_DESTROYED := 10
const PSR_HIP := 4
const PSR_LEG_ACTUATOR := 2
const PSR_DAMAGE_20 := 2
const PSR_WATER := -2
## Seit 2.3.0: Wasser betreten nach Tiefe (Brettspiel −1 / 0 / +1)
const PSR_WATER_DEPTH := [0, -2, 0, 2]
## Rumpfbruch: Treffer an einer Zone unter Wasser flutet sie bei W20 ≥ 18 (Brettspiel 2W6 ≥ 10)
const BREACH_ROLL := 18
## Untergetaucht: alle Wärmetauscher kühlen doppelt, höchstens so viel mehr
const WATER_COOL_MAX := 6

# --- Gebäude (seit 2.5.0, Total Warfare S. 166–179, vereinfacht) -------------
## Klasse 1–4: leicht, mittel, schwer, gehärtet. Festigkeit (Construction Factor) wie in Total Warfare.
const BUILDING_NAMES := ["", "leicht", "mittel", "schwer", "gehärtet"]
const BUILDING_CF := [0, 15, 40, 90, 120]
## Pilotenprobe beim Betreten: Brettspiel 0/+1/+2/+5, im Spiel doppelt
const BUILDING_PSR := [0, 0, 2, 4, 10]
## Geröll betreten: Pilotenprobe ohne Zuschlag
const RUBBLE_PSR := 0


## Zuschlag der Gebäudeprobe nach Feldern in diesem Zug (Brettspiel 1–2: 0, 3–4: +1, 5–6: +2, 7–9: +3, ab 10: +4)
static func building_moved_mod(steps: int) -> int:
	var tt := 0
	if steps >= 10:
		tt = 4
	elif steps >= 7:
		tt = 3
	elif steps >= 5:
		tt = 2
	elif steps >= 3:
		tt = 1
	return tt * STEP
const PSR_SHUTDOWN := 6
## je Höhenstufe beim Sturz
const PSR_FALL_LEVEL := 2


## Startfelder: Team 0 unten mit Blick nach Norden, Team 1 oben mit Blick nach Süden.
const START_COLUMNS := [7, 5, 9, 3, 11]


static func start_pos(team: int, index: int, map_w: int, map_h: int) -> Vector2i:
	var cols: Array = START_COLUMNS.duplicate()
	var x: int = clampi(cols[index % cols.size()], 0, map_w - 1)
	return Vector2i(x, map_h - 1 if team == 0 else 0)


# --- Umgebung (seit 1.0.0) --------------------------------------------------
## Umgebungseinflüsse nach Tactical Operations, auf W20 umgerechnet (1 Brettspielpunkt = STEP):
## heat = Hitze je Runde (negativ: zusätzliche Kühlung), tn = Fernkampf, far = zusätzlich ab mittlerer Reichweite,
## missile = Raketen zusätzlich, mud = Bewegungspunkte je Feld mehr, slip = Laufen verlangt eine Pilotenprobe,
## no_jump = Springen unmöglich, woods/water = Anteil Wald und Wasser beim Kartenbau
## mountains = Gebirge: mehr und höhere Hügel (bis Stufe 3)
const ENV_ORDER := ["normal", "desert", "ice", "rain", "swamp", "night", "storm", "volcano", "mountains", "city"]
const ENV := {
	"normal": {"name": "Gemäßigt", "text": "Keine Besonderheiten."},
	"desert": {"name": "Wüste", "heat": 2, "woods": 0.3, "water": 0.0,
		"text": "Hitze +2 je Runde, kaum Wald, kein Wasser."},
	"ice": {"name": "Eiswüste", "heat": -2, "woods": 0.3, "slip": true,
		"text": "Kälte: 2 Hitze mehr Kühlung je Runde. Glatter Boden: Wer läuft, macht eine Pilotenprobe."},
	"rain": {"name": "Starkregen", "tn": 2, "woods": 1.2,
		"text": "Fernkampf +2 (Sicht und Nässe)."},
	"swamp": {"name": "Sumpf", "mud": 1, "water": 3.0, "woods": 1.3,
		"text": "Jedes Feld kostet 1 Bewegungspunkt mehr, viel Wasser."},
	"night": {"name": "Nacht", "tn": 2, "far": 2,
		"text": "Fernkampf +2, auf mittlere und weite Reichweite noch einmal +2."},
	"storm": {"name": "Sturm", "missile": 2, "no_jump": true,
		"text": "Raketen +2, Springen unmöglich."},
	"volcano": {"name": "Vulkangebiet", "heat": 4, "woods": 0.4, "water": 0.0,
		"text": "Hitze +4 je Runde, kaum Wald, kein Wasser."},
	"mountains": {"name": "Gebirge", "mountains": true, "woods": 0.6, "water": 0.5,
		"text": "Viele Hügel bis Stufe 3, Krater, wenig Wald. Fahrzeuge kommen nur langsam voran."},
	"city": {"name": "Stadt", "city": true, "water": 0.0,
		"text": "Straßen und Gebäude. Gebäude verdecken die Sicht und fangen Treffer ab. Betreten kostet Bewegungspunkte und eine Pilotenprobe, Fahrzeuge bleiben auf der Straße."},
}


static func env_text(env: String) -> String:
	var e: Dictionary = ENV.get(env, ENV["normal"])
	return "%s: %s" % [e["name"], e["text"]]


# --- Hitze ------------------------------------------------------------------
## Hitzeskala des Brettspiels. Wärmetauscher im Reaktor sind sicher, die übrigen belegen Kritplätze
## (siehe MECHS.heat_sinks).

const AUTO_SHUTDOWN_HEAT := 30
## [ab Hitze, Zielwert W20]: Abschalten vermeiden und Munitionsexplosion vermeiden
const SHUTDOWN_CHECKS := [[26, 15], [22, 11], [18, 7], [14, 3]]
const AMMO_CHECKS := [[28, 11], [23, 7], [19, 3]]
## Reaktortreffer: +5 Hitze pro Zug und Treffer
const ENGINE_HIT_HEAT := 5


static func heat_to_hit(heat: int) -> int:
	if heat >= 24:
		return 4 * STEP
	if heat >= 17:
		return 3 * STEP
	if heat >= 13:
		return 2 * STEP
	if heat >= 8:
		return STEP
	return 0


static func heat_mp_loss(heat: int) -> int:
	return mini(heat / 5, 5)


static func shutdown_tn(heat: int) -> int:
	for pair in SHUTDOWN_CHECKS:
		if heat >= pair[0]:
			return pair[1]
	return 0


static func ammo_tn(heat: int) -> int:
	for pair in AMMO_CHECKS:
		if heat >= pair[0]:
			return pair[1]
	return 0


## Bewusstseinswurf nach Pilotentreffern (Zielwert W20), 6 Treffer = tot
static func consciousness_tn(hits: int) -> int:
	return [0, 1, 5, 9, 15, 17, 99][clampi(hits, 0, 6)]


# --- Zonen ------------------------------------------------------------------

const ZONES := ["KO", "LA", "LT", "MT", "RT", "RA", "LB", "RB"]

const ZONE_NAMES := {
	"KO": "Kopf",
	"LA": "Linker Arm",
	"LT": "Linker Torso",
	"MT": "Mittlerer Torso",
	"RT": "Rechter Torso",
	"RA": "Rechter Arm",
	"LB": "Linkes Bein",
	"RB": "Rechtes Bein",
	"VO": "Vorn",
	"LS": "Linke Seite",
	"RS": "Rechte Seite",
	"HE": "Heck",
	"TU": "Turm",
	"RO": "Rotor",
	"TR": "Trupp",
}

const ZONE_INWARD := {"LA": "LT", "RA": "RT", "LB": "LT", "RB": "RT", "LT": "MT", "RT": "MT"}

## Trefferzonentabellen (W20) nach Angriffsseite (HexMap.Side: vorn, links, rechts, hinten) als
## Bereiche [bis Wurf, Zone]. Von hinten gilt die Tabelle für vorn, Torsotreffer gehen auf die Heckpanzerung.
## Eine 1 trifft die erste Zone und gibt zusätzlich eine Krit-Chance auch durch intakte Panzerung.
## Eine 20 ist ein möglicher Kopftreffer: Bestätigungswurf ab HEAD_CONFIRM, sonst Mitteltorso.
const HIT_FRONT := [
	[1, "MT"], [4, "RA"], [6, "RB"], [9, "RT"], [11, "MT"], [14, "LT"], [16, "LB"], [19, "LA"], [20, "KO"],
]
const HIT_LEFT := [
	[1, "LT"], [3, "LB"], [7, "LA"], [9, "LB"], [12, "LT"], [14, "MT"], [16, "RT"], [18, "RA"], [19, "RB"], [20, "KO"],
]
const HIT_RIGHT := [
	[1, "RT"], [3, "RB"], [7, "RA"], [9, "RB"], [12, "RT"], [14, "MT"], [16, "LT"], [18, "LA"], [19, "LB"], [20, "KO"],
]
const HIT_TABLES := [HIT_FRONT, HIT_LEFT, HIT_RIGHT, HIT_FRONT]
const HEAD_CONFIRM := 11
## Krit-Wurf 20 (3 Krits, Gliedmaße abgerissen) braucht eine Bestätigung ab 11, sonst 2 Krits (seit 1.0.1: 2,5 % statt 5 %)
const CRIT_CONFIRM := 11
## Krit durch die Panzerung (Trefferwurf 1): Bestätigung ab 8 + Schütze des Angreifers (Regulär 3 → 11, 50 % → 2,5 %)
const TAC_CONFIRM_BASE := 8
## Faustschlag- und Trittabelle (W20) nach Angriffsseite
const PUNCH_TABLES := [
	[[3, "LA"], [7, "LT"], [10, "MT"], [14, "RT"], [17, "RA"], [20, "KO"]],
	[[7, "LT"], [10, "MT"], [17, "LA"], [20, "KO"]],
	[[7, "RT"], [10, "MT"], [17, "RA"], [20, "KO"]],
	[[3, "LA"], [7, "LT"], [10, "MT"], [14, "RT"], [17, "RA"], [20, "KO"]],
]
const KICK_TABLES := [
	[[10, "RB"], [20, "LB"]],
	[[20, "LB"]],
	[[20, "RB"]],
	[[10, "RB"], [20, "LB"]],
]
## Zonen mit Heckpanzerung
const REAR_ZONES := ["LT", "MT", "RT"]
## Fahrzeugzonen (seit 1.3.0): vorn, linke Seite, rechte Seite, Heck, Turm
const VZONES := ["VO", "LS", "RS", "HE", "TU", "RO", "TR"]
## Trefferzonen für Fahrzeuge je Angriffsseite (W20): [obere Grenze, Zone, "crit"|"motive"|""]
## Brettspiel 2W6: 2 Krit-Chance, 3–4 Antrieb, 5 und 9 Nachbarseite mit Antrieb, 6–8 Seite, 10–11 Turm, 12 Turm mit Krit-Chance
const VHIT := [
	[[1, "VO", "crit"], [4, "VO", "motive"], [6, "RS", "motive"], [15, "VO", ""], [17, "LS", "motive"], [19, "TU", ""], [20, "TU", "crit"]],
	[[1, "LS", "crit"], [4, "LS", "motive"], [6, "VO", "motive"], [15, "LS", ""], [17, "HE", "motive"], [19, "TU", ""], [20, "TU", "crit"]],
	[[1, "RS", "crit"], [4, "RS", "motive"], [6, "VO", "motive"], [15, "RS", ""], [17, "HE", "motive"], [19, "TU", ""], [20, "TU", "crit"]],
	[[1, "HE", "crit"], [4, "HE", "motive"], [6, "LS", "motive"], [15, "HE", ""], [17, "RS", "motive"], [19, "TU", ""], [20, "TU", "crit"]],
]
## Antriebswurf: Zuschlag je Angriffsseite (vorn, links, rechts, hinten)
const VMOTIVE_SIDE := [0, 4, 4, 2]
## Fahrzeug-Krits je Zone: [Art, Gewicht] (Brettspiel-Tabelle 6–12, Gewichte 5/6/5/4/3/2/1)
const VCRIT := {
	"VO": [["driver", 5], ["weapon_jam", 6], ["stabilizer", 5], ["sensors", 4], ["commander", 3], ["weapon", 2], ["crew_killed", 1]],
	"LS": [["cargo", 5], ["weapon_jam", 6], ["crew_stunned", 5], ["stabilizer", 4], ["weapon", 3], ["engine", 2], ["fuel", 1]],
	"RS": [["cargo", 5], ["weapon_jam", 6], ["crew_stunned", 5], ["stabilizer", 4], ["weapon", 3], ["engine", 2], ["fuel", 1]],
	"HE": [["weapon_jam", 5], ["cargo", 6], ["stabilizer", 5], ["weapon", 4], ["engine", 3], ["ammo", 2], ["fuel", 1]],
	"TU": [["stabilizer", 5], ["turret_jam", 6], ["weapon_jam", 5], ["turret_jam", 4], ["weapon", 3], ["ammo", 2], ["turret_off", 1]],
}
## Nahkampfschaden gegen Fahrzeuge (Hausregel)
const VEHICLE_MELEE_FACTOR := 2

## Sturz (W20): Ergebnis 0–5 nach Bereich, daraus neue Ausrichtung relativ zur alten und die Seite,
## auf die der Mech fällt
const FALL_BANDS := [[3, 0], [7, 1], [10, 2], [13, 3], [17, 4], [20, 5]]
const FALL_FACING := [0, 1, 2, 3, -2, -1]
const FALL_SIDE := [0, 2, 2, 3, 1, 1]

## Interne Struktur nach Tonnage (Brettspiel): Kopf, Mitteltorso, Seitentorso, Arm, Bein
const STRUCTURE := {
	20: {"KO": 3, "MT": 6, "ST": 5, "ARM": 3, "LEG": 4},
	25: {"KO": 3, "MT": 8, "ST": 6, "ARM": 4, "LEG": 6},
	30: {"KO": 3, "MT": 10, "ST": 7, "ARM": 5, "LEG": 7},
	45: {"KO": 3, "MT": 14, "ST": 11, "ARM": 7, "LEG": 11},
	50: {"KO": 3, "MT": 16, "ST": 12, "ARM": 8, "LEG": 12},
	70: {"KO": 3, "MT": 22, "ST": 15, "ARM": 11, "LEG": 15},
	35: {"KO": 3, "MT": 11, "ST": 8, "ARM": 6, "LEG": 8},
	55: {"KO": 3, "MT": 18, "ST": 13, "ARM": 9, "LEG": 13},
	60: {"KO": 3, "MT": 20, "ST": 14, "ARM": 10, "LEG": 14},
	65: {"KO": 3, "MT": 21, "ST": 15, "ARM": 10, "LEG": 15},
	75: {"KO": 3, "MT": 23, "ST": 16, "ARM": 12, "LEG": 16},
	80: {"KO": 3, "MT": 25, "ST": 17, "ARM": 13, "LEG": 17},
	85: {"KO": 3, "MT": 27, "ST": 18, "ARM": 14, "LEG": 18},
	40: {"KO": 3, "MT": 12, "ST": 10, "ARM": 6, "LEG": 10},
	95: {"KO": 3, "MT": 30, "ST": 20, "ARM": 16, "LEG": 20},
	90: {"KO": 3, "MT": 29, "ST": 19, "ARM": 15, "LEG": 19},
	100: {"KO": 3, "MT": 31, "ST": 21, "ARM": 17, "LEG": 21},
}

## Kritische Treffer (W20): 1–12 keiner, 13–17 einer, 18–19 zwei, 20 drei (Gliedmaße/Kopf: abgerissen)
const CRIT_BANDS := [[12, 0], [17, 1], [19, 2], [20, 3]]


static func crit_count(roll: int) -> int:
	return band(CRIT_BANDS, roll)


# --- Clustertabelle ---------------------------------------------------------
## Treffende Raketen nach Werfergröße und W20-Wurf. CLUSTER_BANDS: obere Grenze jeder Spalte.

const CLUSTER_BANDS := [2, 4, 6, 9, 12, 15, 17, 19, 20]
const CLUSTER := {
	2: [1, 1, 1, 1, 1, 2, 2, 2, 2],
	4: [2, 2, 2, 2, 3, 3, 3, 4, 4],
	5: [2, 2, 3, 3, 3, 3, 4, 4, 5],
	6: [2, 3, 3, 4, 4, 4, 5, 5, 6],
	10: [3, 4, 6, 6, 6, 6, 8, 8, 10],
	15: [5, 6, 9, 9, 9, 9, 12, 12, 15],
	20: [6, 9, 12, 12, 12, 12, 16, 16, 20],
}


static func cluster_hits(size: int, roll: int) -> int:
	for i in CLUSTER_BANDS.size():
		if roll <= CLUSTER_BANDS[i]:
			return CLUSTER[size][i]
	return CLUSTER[size][CLUSTER_BANDS.size() - 1]


## Durchschnittlich treffende Raketen (für die KI)
static func cluster_avg(size: int) -> float:
	var t := 0.0
	for r in range(1, DIE + 1):
		t += cluster_hits(size, r)
	return t / DIE


# --- Komponenten ------------------------------------------------------------
## slots: belegte Kritplätze (Gewicht beim Krit-Wurf), hits: Treffer bis zur Zerstörung
## Munition: for = Waffe, shots = Schuss pro Tonne, shot_damage = Schaden je Schuss (Explosion)

const COMPONENTS := {
	"cockpit": {"name": "Cockpit", "slots": 1, "hits": 1},
	"sensors": {"name": "Sensoren", "slots": 2, "hits": 2},
	"life_support": {"name": "Lebenserhaltung", "slots": 2, "hits": 1},
	"reactor": {"name": "Reaktor", "slots": 6, "hits": 3},
	"gyro": {"name": "Gyroskop", "slots": 4, "hits": 2},
	"shoulder": {"name": "Schulter", "slots": 1, "hits": 1},
	"upper_arm": {"name": "Oberarm", "slots": 1, "hits": 1},
	"lower_arm": {"name": "Unterarm", "slots": 1, "hits": 1},
	"hand": {"name": "Hand", "slots": 1, "hits": 1},
	"hip": {"name": "Hüfte", "slots": 1, "hits": 1},
	"upper_leg": {"name": "Oberschenkel", "slots": 1, "hits": 1},
	"lower_leg": {"name": "Unterschenkel", "slots": 1, "hits": 1},
	"foot": {"name": "Fuß", "slots": 1, "hits": 1},
	"heat_sink": {"name": "Wärmetauscher", "slots": 1, "hits": 1},
	"jump_jet": {"name": "Sprungdüse", "slots": 1, "hits": 1},
	## Seit 2.2.0: Beil (Nahkampfwaffe im Arm, Total Warfare S. 146): Schaden Tonnage ÷ 5, Gewicht Tonnage ÷ 15
	"hatchet_light": {"name": "Leichtbeil", "slots": 2, "hits": 1},
	"hatchet_heavy": {"name": "Spaltbeil", "slots": 4, "hits": 1},
	"hatchet": {"name": "Beil", "slots": 3, "hits": 1},
	"double_sink": {"name": "Clan-Doppelwärmetauscher", "slots": 2, "hits": 1},
	"w_cl_erm": {"name": "Clan-ER-Mittellaser", "short": "ER-ML", "slots": 1, "hits": 1, "weapon": true},
	"w_cl_erl": {"name": "Clan-ER-Schwerlaser", "short": "ER-SL", "slots": 1, "hits": 1, "weapon": true},
	"w_lrm20_cl": {"name": "Clan-LSR-20", "short": "C-LSR20", "slots": 4, "hits": 1, "weapon": true},
	"w_cl_er": {"name": "Clan-ER-Kleinlaser", "short": "ER-KL", "slots": 1, "hits": 1, "weapon": true},
	"w_cl_pulse": {"name": "Clan-Mittelpulslaser", "short": "MPL", "slots": 1, "hits": 1, "weapon": true},
	"w_sl": {"name": "Kleiner Laser", "short": "KL", "slots": 1, "hits": 1, "weapon": true},
	"w_funke": {"name": "Funke · ML ★", "short": "Funke ★", "slots": 1, "hits": 1, "weapon": true},
	"w_bogen": {"name": "Bogen · ML ★", "short": "Bogen ★", "slots": 1, "hits": 1, "weapon": true},
	"w_horizont": {"name": "Horizont · ML ★", "short": "Horizont ★", "slots": 1, "hits": 1, "weapon": true},
	"w_brand": {"name": "Brand · ML ★", "short": "Brand ★", "slots": 1, "hits": 1, "weapon": true},
	"w_sehne": {"name": "Sehne · ML ★", "short": "Sehne ★", "slots": 1, "hits": 1, "weapon": true},
	"w_fokus": {"name": "Fokus · ML ★", "short": "Fokus ★", "slots": 1, "hits": 1, "weapon": true},
	"w_adler": {"name": "Adler · ML ★", "short": "Adler ★", "slots": 1, "hits": 1, "weapon": true},
	"w_glut": {"name": "Glut · ML ★", "short": "Glut ★", "slots": 1, "hits": 1, "weapon": true},
	"w_frost": {"name": "Frost · GL ★", "short": "Frost ★", "slots": 2, "hits": 1, "weapon": true},
	"w_donner": {"name": "Donner · PPK ★", "short": "Donner ★", "slots": 3, "hits": 1, "weapon": true},
	"w_inf_mg": {"name": "Tragbare MG", "short": "Trag-MG", "slots": 0, "hits": 1, "weapon": true},
	"w_ml": {"name": "Mittelschwerer Laser", "short": "ML", "slots": 1, "hits": 1, "weapon": true},
	"w_ll": {"name": "Großer Laser", "short": "GL", "slots": 2, "hits": 1, "weapon": true},
	"w_ppc": {"name": "PPK", "short": "PPK", "slots": 3, "hits": 1, "weapon": true},
	"w_ac10": {"name": "Autokanone/10", "short": "AK/10", "slots": 7, "hits": 1, "weapon": true},
	"w_ac20": {"name": "Autokanone/20", "short": "AK/20", "slots": 10, "hits": 1, "weapon": true},
	"w_mg": {"name": "Maschinengewehr", "short": "MG", "slots": 1, "hits": 1, "weapon": true},
	"w_srm2": {"name": "KSR-2", "short": "KSR-2", "slots": 1, "hits": 1, "weapon": true},
	"w_srm4": {"name": "KSR-4", "short": "KSR-4", "slots": 1, "hits": 1, "weapon": true},
	"w_inf_rifle": {"name": "Gewehre", "short": "Gewehre", "slots": 0, "hits": 1, "weapon": true},
	"w_inf_laser": {"name": "Lasergewehre", "short": "Lasergew.", "slots": 0, "hits": 1, "weapon": true},
	"w_inf_srm": {"name": "Tragbare KSR", "short": "Trag-KSR", "slots": 0, "hits": 1, "weapon": true},
	"w_srm6": {"name": "KSR-6", "short": "KSR-6", "slots": 2, "hits": 1, "weapon": true},
	"w_lrm5": {"name": "LSR-5", "short": "LSR-5", "slots": 1, "hits": 1, "weapon": true},
	"w_lrm10": {"name": "LSR-10", "short": "LSR-10", "slots": 2, "hits": 1, "weapon": true},
	"w_lrm15": {"name": "LSR-15", "short": "LSR-15", "slots": 3, "hits": 1, "weapon": true},
	"w_lrm20": {"name": "LSR-20", "short": "LSR-20", "slots": 5, "hits": 1, "weapon": true},
	"w_ac5": {"name": "Autokanone/5", "short": "AK/5", "slots": 4, "hits": 1, "weapon": true},
	"w_ac2": {"name": "Autokanone/2", "short": "AK/2", "slots": 1, "hits": 1, "weapon": true},
	# seit 2.1.0 (Hermes II, Vulcan, Firestarter): Schaden 2, Hitze 3, Reichweite 1/2/3, keine Munition
	"w_flamer": {"name": "Flammenwerfer", "short": "FW", "slots": 1, "hits": 1, "weapon": true},
	"ammo_srm2": {"name": "KSR-2-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_srm2", "shots": 50, "shot_damage": 4},
	"ammo_srm2_half": {"name": "KSR-2-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_srm2", "shots": 25, "shot_damage": 4},
	"ammo_srm4": {"name": "KSR-4-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_srm4", "shots": 25, "shot_damage": 8},
	"ammo_srm4_half": {"name": "KSR-4-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_srm4", "shots": 12, "shot_damage": 8},
	"ammo_srm6": {"name": "KSR-6-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_srm6", "shots": 15, "shot_damage": 12},
	"ammo_srm6_half": {"name": "KSR-6-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_srm6", "shots": 7, "shot_damage": 12},
	"ammo_lrm5": {"name": "LSR-5-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_lrm5", "shots": 24, "shot_damage": 5},
	"ammo_lrm5_half": {"name": "LSR-5-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_lrm5", "shots": 12, "shot_damage": 5},
	"ammo_lrm10": {"name": "LSR-10-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_lrm10", "shots": 12, "shot_damage": 10},
	"ammo_lrm10_half": {"name": "LSR-10-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_lrm10", "shots": 6, "shot_damage": 10},
	"ammo_lrm15": {"name": "LSR-15-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_lrm15", "shots": 8, "shot_damage": 15},
	"ammo_lrm15_half": {"name": "LSR-15-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_lrm15", "shots": 4, "shot_damage": 15},
	"ammo_lrm20": {"name": "LSR-20-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_lrm20", "shots": 6, "shot_damage": 20},
	"ammo_lrm20_half": {"name": "LSR-20-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_lrm20", "shots": 3, "shot_damage": 20},
	"ammo_ac10": {"name": "AK/10-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_ac10", "shots": 10, "shot_damage": 10},
	"ammo_ac10_half": {"name": "AK/10-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_ac10", "shots": 5, "shot_damage": 10},
	"ammo_ac5": {"name": "AK/5-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_ac5", "shots": 20, "shot_damage": 5},
	"ammo_ac5_half": {"name": "AK/5-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_ac5", "shots": 10, "shot_damage": 5},
	"ammo_ac2": {"name": "AK/2-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_ac2", "shots": 45, "shot_damage": 2},
	"ammo_ac2_half": {"name": "AK/2-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_ac2", "shots": 22, "shot_damage": 2},
	"ammo_ac20": {"name": "AK/20-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_ac20", "shots": 5, "shot_damage": 20},
	"ammo_ac20_half": {"name": "AK/20-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_ac20", "shots": 2, "shot_damage": 20},
	"ammo_mg": {"name": "MG-Munition", "slots": 1, "hits": 1, "ammo": true, "for": "w_mg", "shots": 200, "shot_damage": 2},
	"ammo_mg_half": {"name": "MG-Munition (½ t)", "slots": 1, "hits": 1, "ammo": true, "tons": 0.5, "for": "w_mg", "shots": 100, "shot_damage": 2},
}

# --- Waffen -----------------------------------------------------------------
## Werte wie im Brettspiel. range = [kurz, mittel, weit] in Feldern, min = Mindestreichweite.
## Raketen: missiles = Werfergröße (Clustertabelle), damage pro Rakete, group = Schaden pro Treffergruppe.

const WEAPONS := {
	"w_cl_erm": {"damage": 7, "heat": 5, "range": [5, 10, 15], "standard": "w_ml"},
	"w_cl_erl": {"damage": 10, "heat": 12, "range": [8, 15, 25], "standard": "w_ll"},
	"w_lrm20_cl": {"damage": 1, "missiles": 20, "group": 5, "heat": 6, "range": [7, 14, 21], "ammo": true, "standard": "w_lrm20"},
	"w_cl_er": {"damage": 5, "heat": 2, "range": [2, 4, 6], "standard": "w_sl"},
	"w_cl_pulse": {"damage": 7, "heat": 4, "range": [4, 8, 12], "standard": "w_ml", "accuracy": 2 * STEP},
	"w_sl": {"damage": 3, "heat": 1, "range": [1, 2, 3]},
	"w_funke": {"damage": 5, "heat": 3, "range": [4, 6, 9], "standard": "w_ml"},
	"w_bogen": {"damage": 5, "heat": 3, "range": [3, 8, 9], "standard": "w_ml"},
	"w_horizont": {"damage": 5, "heat": 3, "range": [3, 6, 13], "standard": "w_ml"},
	"w_brand": {"damage": 7, "heat": 3, "range": [3, 6, 9], "standard": "w_ml"},
	"w_sehne": {"damage": 5, "heat": 3, "range": [3, 6, 9], "standard": "w_ml", "limb_bonus": 4},
	"w_fokus": {"damage": 5, "heat": 3, "range": [3, 6, 9], "standard": "w_ml", "accuracy": 1},
	"w_adler": {"damage": 5, "heat": 3, "range": [3, 6, 9], "standard": "w_ml", "accuracy": 2},
	"w_glut": {"damage": 6, "heat": 3, "range": [3, 6, 9], "standard": "w_ml"},
	"w_frost": {"damage": 8, "heat": 7, "range": [5, 10, 15], "standard": "w_ll"},
	"w_donner": {"damage": 10, "heat": 10, "range": [6, 12, 18], "min": 2, "standard": "w_ppc"},
	"w_inf_mg": {"damage": 0, "heat": 0, "range": [1, 2, 3], "infantry": "mg"},
	"w_ml": {"damage": 5, "heat": 3, "range": [3, 6, 9]},
	"w_ll": {"damage": 8, "heat": 8, "range": [5, 10, 15]},
	"w_ppc": {"damage": 10, "heat": 10, "range": [6, 12, 18], "min": 3},
	"w_ac10": {"damage": 10, "heat": 3, "range": [5, 10, 15], "ammo": true},
	"w_ac20": {"damage": 20, "heat": 7, "range": [3, 6, 9], "ammo": true},
	"w_mg": {"damage": 2, "heat": 0, "range": [1, 2, 3], "ammo": true},
	# Seit 3.0.0: Infanteriewaffen. Schaden nach Zahl der treffenden Soldaten (INF_DAMAGE), Reichweiten nach Total Warfare
	"w_inf_rifle": {"damage": 0, "heat": 0, "range": [1, 2, 3], "infantry": "rifle"},
	"w_inf_laser": {"damage": 0, "heat": 0, "range": [2, 4, 6], "infantry": "laser"},
	"w_inf_srm": {"damage": 0, "heat": 0, "range": [2, 4, 6], "infantry": "srm"},
	"w_srm2": {"damage": 2, "missiles": 2, "group": 2, "heat": 2, "range": [3, 6, 9], "ammo": true},
	"w_srm4": {"damage": 2, "missiles": 4, "group": 2, "heat": 3, "range": [3, 6, 9], "ammo": true},
	"w_srm6": {"damage": 2, "missiles": 6, "group": 2, "heat": 4, "range": [3, 6, 9], "ammo": true},
	"w_lrm5": {"damage": 1, "missiles": 5, "group": 5, "heat": 2, "range": [7, 14, 21], "min": 6, "ammo": true},
	"w_lrm10": {"damage": 1, "missiles": 10, "group": 5, "heat": 4, "range": [7, 14, 21], "min": 6, "ammo": true},
	"w_lrm15": {"damage": 1, "missiles": 15, "group": 5, "heat": 5, "range": [7, 14, 21], "min": 6, "ammo": true},
	"w_lrm20": {"damage": 1, "missiles": 20, "group": 5, "heat": 6, "range": [7, 14, 21], "min": 6, "ammo": true},
	"w_ac5": {"damage": 5, "heat": 1, "range": [6, 12, 18], "min": 3, "ammo": true},
	"w_ac2": {"damage": 2, "heat": 1, "range": [8, 16, 24], "min": 4, "ammo": true},
	"w_flamer": {"damage": 2, "heat": 3, "range": [1, 2, 3]},
}

# --- Mechs ------------------------------------------------------------------
## Datenblätter (Technikstand 3025) exakt aus den MegaMek-Dateien, die Flechs Sheets verwendet
## (https://helm-kore-fragment.s3.amazonaws.com/mtf/meks/<Name>.mtf, Quelle TRO 3039):
## Panzerung je Zone mit Heck (rear), Ausrüstung je Zone, Heckwaffen mit @R.
## heat_sinks = alle Wärmetauscher. Die im Reaktor (heat_sinks minus die in den Zonen) sind nicht
## treffbar; die in den Zonen belegen Kritplätze und fallen bei Treffern aus.
## Mehrplätzige Teile (Reaktor, Gyroskop, PPK, AK, LSR …) stehen einmal in der Liste, ihr Gewicht beim
## Krit-Wurf kommt aus COMPONENTS.slots.

const MECHS := {
	"wasp1w": {
		"name": "Wespe WSP-1W", "short": "Wespe 1W", "class": "Leicht", "tonnage": 20, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/wasp.svg",
		"zones": {
			"KO": {"armor": 4, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 6, "rear": 4, "comps": ["gyro", "reactor", "jump_jet", "jump_jet"]},
			"LT": {"armor": 6, "rear": 2, "comps": ["heat_sink", "heat_sink", "jump_jet", "w_sl", "w_sl"]},
			"RT": {"armor": 6, "rear": 2, "comps": ["heat_sink", "heat_sink", "jump_jet", "w_sl", "w_sl"]},
			"LA": {"armor": 4, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 4, "comps": ["shoulder", "upper_arm", "lower_arm", "w_sl", "w_sl"]},
			"LB": {"armor": 5, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "heat_sink"]},
			"RB": {"armor": 5, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "heat_sink"]},
		},
	},
	"locust1s": {
		"name": "Heuschrecke LCT-1S", "short": "Locust 1S", "class": "Leicht", "tonnage": 20, "walk": 8, "heat_sinks": 10,
		"image": "res://assets/mechs/locust.svg",
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 6, "rear": 2, "comps": ["gyro", "reactor", "w_ml", "ammo_srm2"]},
			"LT": {"armor": 6, "rear": 2, "comps": []},
			"RT": {"armor": 6, "rear": 2, "comps": []},
			"LA": {"armor": 3, "comps": ["shoulder", "upper_arm", "w_srm2"]},
			"RA": {"armor": 3, "comps": ["shoulder", "upper_arm", "w_srm2"]},
			"LB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"wasp": {
		"name": "Wespe WSP-1A", "short": "Wespe", "class": "Leicht", "tonnage": 20, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/wasp.svg",
		"zones": {
			"KO": {"armor": 4, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 6, "rear": 4, "comps": ["gyro", "reactor", "jump_jet", "jump_jet"]},
			"LT": {"armor": 6, "rear": 2, "comps": ["heat_sink", "heat_sink", "heat_sink", "jump_jet", "ammo_srm2"]},
			"RT": {"armor": 6, "rear": 2, "comps": ["heat_sink", "heat_sink", "heat_sink", "jump_jet"]},
			"LA": {"armor": 4, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 4, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 5, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "w_srm2"]},
			"RB": {"armor": 5, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet"]},
		},
	},
	"locust": {
		"name": "Heuschrecke LCT-1V", "short": "Heuschrecke", "class": "Leicht", "tonnage": 20, "walk": 8, "heat_sinks": 10,
		"image": "res://assets/mechs/locust.svg",
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 10, "rear": 2, "comps": ["gyro", "reactor", "w_ml", "ammo_mg"]},
			"LT": {"armor": 8, "rear": 2, "comps": []},
			"RT": {"armor": 8, "rear": 2, "comps": []},
			"LA": {"armor": 4, "comps": ["shoulder", "upper_arm", "w_mg"]},
			"RA": {"armor": 4, "comps": ["shoulder", "upper_arm", "w_mg"]},
			"LB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"hunchback": {
		"name": "Hunchback HBK-4G", "short": "Hunchback", "class": "Mittel", "tonnage": 50, "walk": 4, "heat_sinks": 13,
		"image": "res://assets/mechs/hunchback.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_sl", "sensors", "life_support"]},
			"MT": {"armor": 26, "rear": 5, "comps": ["gyro", "reactor", "heat_sink"]},
			"LT": {"armor": 20, "rear": 4, "comps": ["ammo_ac20", "ammo_ac20"]},
			"RT": {"armor": 20, "rear": 4, "comps": ["w_ac20"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"warhammer": {
		"name": "Warhammer WHM-6R", "short": "Warhammer", "class": "Schwer", "tonnage": 70, "walk": 4, "heat_sinks": 18,
		"image": "res://assets/mechs/warhammer.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 22, "rear": 9, "comps": ["gyro", "reactor", "ammo_mg"]},
			"LT": {"armor": 17, "rear": 8, "comps": ["w_ml", "w_sl", "w_mg"]},
			"RT": {"armor": 17, "rear": 8, "comps": ["w_srm6", "w_ml", "w_sl", "w_mg", "ammo_srm6"]},
			"LA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "heat_sink", "w_ppc"]},
			"RA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "heat_sink", "w_ppc"]},
			"LB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"commando": {
		"name": "Commando COM-2D", "short": "Commando", "class": "Leicht", "tonnage": 25, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/commando.svg",
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 8, "rear": 4, "comps": ["gyro", "reactor", "w_srm6"]},
			"LT": {"armor": 6, "rear": 3, "comps": ["heat_sink", "heat_sink", "ammo_srm6"]},
			"RT": {"armor": 6, "rear": 3, "comps": ["heat_sink", "heat_sink", "ammo_srm4"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_srm4"]},
			"LB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"commando3a": {
		"name": "Commando COM-3A", "short": "Commando 3A", "class": "Leicht", "tonnage": 25, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/commando3a.png",
		"zones": {
			"KO": {"armor": 4, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 6, "rear": 4, "comps": ["gyro", "reactor", "w_srm6"]},
			"LT": {"armor": 4, "rear": 3, "comps": []},
			"RT": {"armor": 4, "rear": 3, "comps": ["ammo_srm6"]},
			"LA": {"armor": 4, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 4, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_srm6", "w_flamer"]},
			"LB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"locust1m": {
		"name": "Locust LCT-1M", "short": "Locust 1M", "class": "Leicht", "tonnage": 20, "walk": 8, "heat_sinks": 10,
		"image": "res://assets/mechs/locust1m.png",
		"zones": {
			"KO": {"armor": 3, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 2, "rear": 1, "comps": ["gyro", "reactor", "w_ml", "ammo_lrm5"]},
			"LT": {"armor": 2, "rear": 1, "comps": []},
			"RT": {"armor": 2, "rear": 1, "comps": []},
			"LA": {"armor": 1, "comps": ["shoulder", "upper_arm", "w_lrm5"]},
			"RA": {"armor": 1, "comps": ["shoulder", "upper_arm", "w_lrm5"]},
			"LB": {"armor": 1, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 1, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"urbanmech60l": {
		"name": "UrbanMech UM-R60L", "short": "Urbi 60L", "class": "Leicht", "tonnage": 30, "walk": 2, "heat_sinks": 11,
		"image": "res://assets/mechs/urbanmech60l.png",
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 8, "rear": 4, "comps": ["gyro", "reactor", "jump_jet", "jump_jet"]},
			"LT": {"armor": 6, "rear": 3, "comps": ["heat_sink", "heat_sink"]},
			"RT": {"armor": 6, "rear": 3, "comps": ["heat_sink", "heat_sink", "ammo_ac20"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "w_sl"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "w_ac20"]},
			"LB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"urbanmech": {
		"name": "UrbanMech UM-R60", "short": "UrbanMech", "class": "Leicht", "tonnage": 30, "walk": 2, "heat_sinks": 11,
		"image": "res://assets/mechs/urbanmech.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 11, "rear": 8, "comps": ["gyro", "reactor", "jump_jet", "jump_jet"]},
			"LT": {"armor": 8, "rear": 4, "comps": ["heat_sink", "heat_sink"]},
			"RT": {"armor": 8, "rear": 4, "comps": ["heat_sink", "heat_sink", "ammo_ac10"]},
			"LA": {"armor": 10, "comps": ["shoulder", "upper_arm", "w_sl"]},
			"RA": {"armor": 10, "comps": ["shoulder", "upper_arm", "w_ac10"]},
			"LB": {"armor": 12, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 12, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"stinger": {
		"name": "Stinger STG-3R", "short": "Stinger", "class": "Leicht", "tonnage": 20, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/stinger.svg",
		"zones": {
			"KO": {"armor": 4, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 6, "rear": 4, "comps": ["gyro", "reactor", "ammo_mg"]},
			"LT": {"armor": 6, "rear": 2, "comps": ["heat_sink", "heat_sink", "heat_sink", "jump_jet", "jump_jet", "jump_jet"]},
			"RT": {"armor": 6, "rear": 2, "comps": ["heat_sink", "heat_sink", "heat_sink", "jump_jet", "jump_jet", "jump_jet"]},
			"LA": {"armor": 4, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_mg"]},
			"RA": {"armor": 4, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml", "w_mg"]},
			"LB": {"armor": 5, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 5, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"phoenixhawk": {
		"name": "Phoenix Hawk PXH-1", "short": "Phoenix Hawk", "class": "Mittel", "tonnage": 45, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/phoenixhawk.svg",
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 23, "rear": 5, "comps": ["gyro", "reactor", "ammo_mg"]},
			"LT": {"armor": 18, "rear": 4, "comps": ["jump_jet", "jump_jet", "jump_jet"]},
			"RT": {"armor": 18, "rear": 4, "comps": ["jump_jet", "jump_jet", "jump_jet"]},
			"LA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml", "w_mg"]},
			"RA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll", "w_ml", "w_mg"]},
			"LB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"jenner": {
		"name": "Jenner JR7-D", "short": "Jenner", "class": "Leicht", "tonnage": 35, "walk": 7, "heat_sinks": 10,
		"image": "res://assets/mechs/jenner.svg",
		"zones": {
			"KO": {"armor": 7, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 10, "rear": 3, "comps": ["gyro", "reactor", "jump_jet", "w_srm4"]},
			"LT": {"armor": 8, "rear": 4, "comps": ["jump_jet", "jump_jet"]},
			"RT": {"armor": 8, "rear": 4, "comps": ["jump_jet", "jump_jet", "ammo_srm4"]},
			"LA": {"armor": 4, "comps": ["shoulder", "upper_arm", "w_ml", "w_ml"]},
			"RA": {"armor": 4, "comps": ["shoulder", "upper_arm", "w_ml", "w_ml"]},
			"LB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"griffin": {
		"name": "Griffin GRF-1N", "short": "Griffin", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 12,
		"image": "res://assets/mechs/griffin.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 20, "rear": 7, "comps": ["gyro", "reactor", "heat_sink", "jump_jet"]},
			"LT": {"armor": 20, "rear": 6, "comps": ["jump_jet", "jump_jet"]},
			"RT": {"armor": 20, "rear": 6, "comps": ["jump_jet", "jump_jet", "w_lrm10", "ammo_lrm10", "ammo_lrm10"]},
			"LA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ppc"]},
			"LB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"catapult": {
		"name": "Catapult CPLT-C1", "short": "Catapult", "class": "Schwer", "tonnage": 65, "walk": 4, "heat_sinks": 15,
		"image": "res://assets/mechs/catapult.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 24, "rear": 11, "comps": ["gyro", "reactor", "w_ml", "w_ml"]},
			"LT": {"armor": 19, "rear": 8, "comps": ["jump_jet", "jump_jet", "w_ml", "ammo_lrm15"]},
			"RT": {"armor": 19, "rear": 8, "comps": ["jump_jet", "jump_jet", "w_ml", "ammo_lrm15"]},
			"LA": {"armor": 13, "comps": ["shoulder", "upper_arm", "w_lrm15"]},
			"RA": {"armor": 13, "comps": ["shoulder", "upper_arm", "w_lrm15"]},
			"LB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"marauder": {
		"name": "Marauder MAD-3R", "short": "Marauder", "class": "Schwer", "tonnage": 75, "walk": 4, "heat_sinks": 16,
		"image": "res://assets/mechs/marauder.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 35, "rear": 10, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 17, "rear": 8, "comps": ["ammo_ac5"]},
			"RT": {"armor": 17, "rear": 8, "comps": ["w_ac5"]},
			"LA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc", "w_ml"]},
			"RA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc", "w_ml"]},
			"LB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"atlas": {
		"name": "Atlas AS7-D", "short": "Atlas", "class": "Überschwer", "tonnage": 100, "walk": 3, "heat_sinks": 20,
		"image": "res://assets/mechs/atlas.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 47, "rear": 14, "comps": ["gyro", "reactor", "w_ml@R", "w_ml@R"]},
			"LT": {"armor": 32, "rear": 10, "comps": ["heat_sink", "w_lrm20", "w_srm6", "ammo_lrm20", "ammo_lrm20", "ammo_srm6"]},
			"RT": {"armor": 32, "rear": 10, "comps": ["w_ac20", "ammo_ac20", "ammo_ac20"]},
			"LA": {"armor": 34, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "heat_sink", "w_ml"]},
			"RA": {"armor": 34, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "heat_sink", "w_ml"]},
			"LB": {"armor": 41, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 41, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	# --- seit 0.8.0 (MegaMek-Dateien hinter Flechs Sheets, TRO 3039) ---
	"panther": {
		"name": "Panther PNT-9R", "short": "Panther", "class": "Leicht", "tonnage": 35, "walk": 4, "heat_sinks": 13,
		"image": "res://assets/mechs/panther.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 14, "rear": 7, "comps": ["gyro", "reactor", "w_srm4"]},
			"LT": {"armor": 10, "rear": 5, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "ammo_srm4"]},
			"RT": {"armor": 10, "rear": 5, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink"]},
			"LA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ppc"]},
			"LB": {"armor": 12, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 12, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"centurion": {
		"name": "Centurion CN9-A", "short": "Centurion", "class": "Mittel", "tonnage": 50, "walk": 4, "heat_sinks": 10,
		"image": "res://assets/mechs/centurion.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 18, "rear": 7, "comps": ["gyro", "reactor", "w_ml", "w_ml@R"]},
			"LT": {"armor": 13, "rear": 6, "comps": ["heat_sink", "w_lrm10", "ammo_lrm10", "ammo_lrm10"]},
			"RT": {"armor": 13, "rear": 6, "comps": ["heat_sink", "ammo_ac10", "ammo_ac10"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ac10"]},
			"LB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"rifleman": {
		"name": "Rifleman RFL-3N", "short": "Rifleman", "class": "Schwer", "tonnage": 60, "walk": 4, "heat_sinks": 10,
		"image": "res://assets/mechs/rifleman.svg",
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 22, "rear": 4, "comps": ["gyro", "reactor", "ammo_ac5"]},
			"LT": {"armor": 15, "rear": 2, "comps": ["w_ml"]},
			"RT": {"armor": 15, "rear": 2, "comps": ["w_ml"]},
			"LA": {"armor": 15, "comps": ["shoulder", "upper_arm", "w_ll", "w_ac5"]},
			"RA": {"armor": 15, "comps": ["shoulder", "upper_arm", "w_ll", "w_ac5"]},
			"LB": {"armor": 12, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
			"RB": {"armor": 12, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"awesome": {
		"name": "Awesome AWS-8Q", "short": "Awesome", "class": "Überschwer", "tonnage": 80, "walk": 3, "heat_sinks": 28,
		"image": "res://assets/mechs/awesome.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support", "w_sl"]},
			"MT": {"armor": 30, "rear": 19, "comps": ["gyro", "reactor", "heat_sink", "heat_sink"]},
			"LT": {"armor": 24, "rear": 10, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_ppc"]},
			"RT": {"armor": 24, "rear": 10, "comps": ["heat_sink", "heat_sink", "heat_sink", "w_ppc"]},
			"LA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_ppc"]},
			"LB": {"armor": 33, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 33, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	# --- seit 0.9.0 (MegaMek-Dateien hinter Flechs Sheets, TRO 3039) ---
	"spider": {
		"name": "Spider SDR-5V", "short": "Spider", "class": "Leicht", "tonnage": 30, "walk": 8, "heat_sinks": 10,
		"image": "res://assets/mechs/spider.svg",
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 8, "rear": 4, "comps": ["gyro", "reactor", "w_ml", "w_ml"]},
			"LT": {"armor": 6, "rear": 2, "comps": ["jump_jet", "jump_jet", "jump_jet", "jump_jet"]},
			"RT": {"armor": 6, "rear": 2, "comps": ["jump_jet", "jump_jet", "jump_jet", "jump_jet"]},
			"LA": {"armor": 5, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 5, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"wolverine": {
		"name": "Wolverine WVR-6R", "short": "Wolverine", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 12,
		"image": "res://assets/mechs/wolverine.svg",
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "w_ml", "sensors", "life_support"]},
			"MT": {"armor": 20, "rear": 8, "comps": ["gyro", "reactor", "jump_jet"]},
			"LT": {"armor": 20, "rear": 6, "comps": ["w_srm6", "ammo_srm6"]},
			"RT": {"armor": 20, "rear": 6, "comps": ["heat_sink"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ac5", "ammo_ac5"]},
			"LB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"thunderbolt": {
		"name": "Thunderbolt TDR-5S", "short": "Thunderbolt", "class": "Schwer", "tonnage": 65, "walk": 4, "heat_sinks": 15,
		"image": "res://assets/mechs/thunderbolt.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 30, "rear": 11, "comps": ["gyro", "reactor", "ammo_lrm15", "ammo_lrm15"]},
			"LT": {"armor": 24, "rear": 6, "comps": ["w_ml", "w_ml", "w_ml"]},
			"RT": {"armor": 24, "rear": 6, "comps": ["w_lrm15", "w_srm2", "ammo_srm2"]},
			"LA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_mg", "w_mg", "ammo_mg"]},
			"RA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll"]},
			"LB": {"armor": 29, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 29, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"battlemaster": {
		"name": "BattleMaster BLR-1G", "short": "BattleMaster", "class": "Überschwer", "tonnage": 85, "walk": 4, "heat_sinks": 18,
		"image": "res://assets/mechs/battlemaster.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 40, "rear": 11, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 28, "rear": 8, "comps": ["w_srm6", "w_ml", "w_ml", "w_ml@R", "ammo_mg", "ammo_srm6", "ammo_srm6"]},
			"RT": {"armor": 28, "rear": 8, "comps": ["heat_sink", "w_ml", "w_ml", "w_ml@R"]},
			"LA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_mg", "w_mg"]},
			"RA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ppc"]},
			"LB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	# --- seit 0.10.0 (MegaMek-Dateien hinter Flechs Sheets, TRO 3039) ---
	"valkyrie": {
		"name": "Valkyrie VLK-QA", "short": "Valkyrie", "class": "Leicht", "tonnage": 30, "walk": 5, "heat_sinks": 11,
		"image": "res://assets/mechs/valkyrie.svg",
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 14, "rear": 4, "comps": ["gyro", "reactor", "heat_sink", "jump_jet"]},
			"LT": {"armor": 12, "rear": 2, "comps": ["heat_sink", "heat_sink", "w_lrm10"]},
			"RT": {"armor": 12, "rear": 2, "comps": ["heat_sink", "heat_sink", "ammo_lrm10"]},
			"LA": {"armor": 9, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 9, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml"]},
			"LB": {"armor": 12, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 12, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"enforcer": {
		"name": "Enforcer ENF-4R", "short": "Enforcer", "class": "Mittel", "tonnage": 50, "walk": 4, "heat_sinks": 12,
		"image": "res://assets/mechs/enforcer.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 23, "rear": 4, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 17, "rear": 3, "comps": ["heat_sink", "heat_sink", "w_sl"]},
			"RT": {"armor": 17, "rear": 3, "comps": ["heat_sink", "heat_sink", "ammo_ac10"]},
			"LA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ll"]},
			"RA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ac10"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"dragon": {
		"name": "Dragon DRG-1N", "short": "Dragon", "class": "Schwer", "tonnage": 60, "walk": 5, "heat_sinks": 10,
		"image": "res://assets/mechs/dragon.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 27, "rear": 12, "comps": ["gyro", "reactor", "w_lrm10"]},
			"LT": {"armor": 16, "rear": 8, "comps": ["w_ml@R", "ammo_lrm10", "ammo_lrm10"]},
			"RT": {"armor": 16, "rear": 8, "comps": ["ammo_ac5", "ammo_ac5"]},
			"LA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ac5"]},
			"LB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"archer": {
		"name": "Archer ARC-2R", "short": "Archer", "class": "Schwer", "tonnage": 70, "walk": 4, "heat_sinks": 10,
		"image": "res://assets/mechs/archer.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 33, "rear": 10, "comps": ["gyro", "reactor", "w_ml@R", "w_ml@R"]},
			"LT": {"armor": 24, "rear": 6, "comps": ["w_lrm20", "ammo_lrm20", "ammo_lrm20"]},
			"RT": {"armor": 24, "rear": 6, "comps": ["w_lrm20", "ammo_lrm20", "ammo_lrm20"]},
			"LA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	# --- seit 0.11.0 (MegaMek-Dateien hinter Flechs Sheets, TRO 3039) ---
	"cicada": {
		"name": "Cicada CDA-2A", "short": "Cicada", "class": "Mittel", "tonnage": 40, "walk": 8, "heat_sinks": 10,
		"image": "res://assets/mechs/cicada.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 11, "rear": 6, "comps": ["gyro", "reactor", "w_sl"]},
			"LT": {"armor": 6, "rear": 3, "comps": ["w_ml"]},
			"RT": {"armor": 6, "rear": 3, "comps": ["w_ml"]},
			"LA": {"armor": 4, "comps": ["shoulder", "upper_arm"]},
			"RA": {"armor": 4, "comps": ["shoulder", "upper_arm"]},
			"LB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"shadowhawk": {
		"name": "Shadow Hawk SHD-2H", "short": "Shadow Hawk", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 12,
		"image": "res://assets/mechs/shadowhawk.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_srm2", "sensors", "life_support"]},
			"MT": {"armor": 23, "rear": 8, "comps": ["gyro", "reactor", "jump_jet", "ammo_srm2"]},
			"LT": {"armor": 18, "rear": 6, "comps": ["jump_jet", "w_ac5", "ammo_ac5"]},
			"RT": {"armor": 18, "rear": 6, "comps": ["heat_sink", "jump_jet", "w_lrm5", "ammo_lrm5"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"crusader": {
		"name": "Crusader CRD-3R", "short": "Crusader", "class": "Schwer", "tonnage": 65, "walk": 4, "heat_sinks": 10,
		"image": "res://assets/mechs/crusader.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 33, "rear": 8, "comps": ["gyro", "reactor", "ammo_srm6", "ammo_mg"]},
			"LT": {"armor": 24, "rear": 6, "comps": ["ammo_lrm15"]},
			"RT": {"armor": 24, "rear": 6, "comps": ["ammo_lrm15"]},
			"LA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_lrm15", "w_ml", "w_mg"]},
			"RA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_lrm15", "w_ml", "w_mg"]},
			"LB": {"armor": 21, "comps": ["hip", "upper_leg", "lower_leg", "foot", "w_srm6"]},
			"RB": {"armor": 21, "comps": ["hip", "upper_leg", "lower_leg", "foot", "w_srm6"]},
		},
	},
	"victor": {
		"name": "Victor VTR-9B", "short": "Victor", "class": "Überschwer", "tonnage": 80, "walk": 4, "heat_sinks": 15,
		"image": "res://assets/mechs/victor.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 30, "rear": 15, "comps": ["gyro", "reactor", "jump_jet", "jump_jet"]},
			"LT": {"armor": 20, "rear": 10, "comps": ["w_srm4", "ammo_srm4"]},
			"RT": {"armor": 20, "rear": 10, "comps": ["heat_sink", "ammo_ac20", "ammo_ac20", "ammo_ac20"]},
			"LA": {"armor": 15, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml", "w_ml"]},
			"RA": {"armor": 15, "comps": ["shoulder", "upper_arm", "w_ac20"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "jump_jet"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "jump_jet"]},
		},
	},
	# --- seit 1.0.0 (MegaMek-Dateien hinter Flechs Sheets, TRO 3039) ---
	"clint": {
		"name": "Clint CLNT-2-3T", "short": "Clint", "class": "Mittel", "tonnage": 40, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/clint.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 11, "rear": 4, "comps": ["gyro", "reactor", "w_ml"]},
			"LT": {"armor": 6, "rear": 4, "comps": ["jump_jet", "w_ml"]},
			"RT": {"armor": 6, "rear": 4, "comps": ["heat_sink", "jump_jet", "ammo_ac5"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ac5"]},
			"LB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"trebuchet": {
		"name": "Trebuchet TBT-5N", "short": "Trebuchet", "class": "Mittel", "tonnage": 50, "walk": 5, "heat_sinks": 10,
		"image": "res://assets/mechs/trebuchet.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 22, "rear": 7, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 11, "rear": 5, "comps": ["ammo_lrm15"]},
			"RT": {"armor": 11, "rear": 5, "comps": ["w_lrm15", "ammo_lrm15"]},
			"LA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_lrm15", "w_ml"]},
			"RA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml", "w_ml"]},
			"LB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"zeus": {
		"name": "Zeus ZEU-6S", "short": "Zeus", "class": "Überschwer", "tonnage": 80, "walk": 4, "heat_sinks": 17,
		"image": "res://assets/mechs/zeus.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 26, "rear": 9, "comps": ["gyro", "reactor", "heat_sink", "w_ml"]},
			"LT": {"armor": 18, "rear": 6, "comps": ["w_ll", "w_ml@R"]},
			"RT": {"armor": 18, "rear": 6, "comps": ["ammo_lrm15"]},
			"LA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ac5", "ammo_ac5"]},
			"RA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "w_lrm15"]},
			"LB": {"armor": 24, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 24, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"kingcrab": {
		"name": "King Crab KGC-0000", "short": "King Crab", "class": "Überschwer", "tonnage": 100, "walk": 3, "heat_sinks": 15,
		"image": "res://assets/mechs/kingcrab.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 39, "rear": 12, "comps": ["gyro", "reactor", "heat_sink"]},
			"LT": {"armor": 29, "rear": 10, "comps": ["w_lrm15", "ammo_ac20", "ammo_lrm15"]},
			"RT": {"armor": 29, "rear": 10, "comps": ["w_ll", "ammo_ac20"]},
			"LA": {"armor": 33, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ac20"]},
			"RA": {"armor": 33, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ac20"]},
			"LB": {"armor": 34, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
			"RB": {"armor": 34, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	# --- seit 2.0.0 (MegaMek-Dateien, helm-kore-fragment.s3.amazonaws.com/mtf/meks; TRO 3039/3050, alle vor 3025) ---
	"mongoose": {
		"name": "Mongoose MON-67", "short": "Mongoose", "class": "Leicht", "tonnage": 25, "walk": 8, "heat_sinks": 10,
		"image": "res://assets/mechs/mongoose.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support", "w_sl"]},
			"MT": {"armor": 12, "rear": 3, "comps": ["gyro", "reactor", "w_ml"]},
			"LT": {"armor": 10, "rear": 2, "comps": []},
			"RT": {"armor": 10, "rear": 2, "comps": []},
			"LA": {"armor": 8, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 8, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 12, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
			"RB": {"armor": 12, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	"hoplite": {
		"name": "Hoplite HOP-4C", "short": "Hoplite", "class": "Mittel", "tonnage": 55, "walk": 4, "heat_sinks": 16,
		"image": "res://assets/mechs/hoplite.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 26, "rear": 9, "comps": ["gyro", "reactor", "ammo_lrm5", "ammo_ac10"]},
			"LT": {"armor": 18, "rear": 8, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_lrm5"]},
			"RT": {"armor": 18, "rear": 8, "comps": ["w_ac10"]},
			"LA": {"armor": 18, "comps": ["shoulder", "upper_arm"]},
			"RA": {"armor": 18, "comps": ["shoulder", "upper_arm"]},
			"LB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"ostsol": {
		"name": "Ostsol OTL-4D", "short": "Ostsol", "class": "Schwer", "tonnage": 60, "walk": 5, "heat_sinks": 16,
		"image": "res://assets/mechs/ostsol.svg",
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 22, "rear": 6, "comps": ["gyro", "reactor", "w_ml@R", "w_ml@R"]},
			"LT": {"armor": 22, "rear": 4, "comps": ["w_ll", "w_ml"]},
			"RT": {"armor": 22, "rear": 4, "comps": ["w_ll", "w_ml"]},
			"LA": {"armor": 8, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 8, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"cyclops": {
		"name": "Cyclops CP-10-Z", "short": "Cyclops", "class": "Überschwer", "tonnage": 90, "walk": 4, "heat_sinks": 12,
		"image": "res://assets/mechs/cyclops.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 30, "rear": 11, "comps": ["gyro", "reactor", "w_srm4", "ammo_srm4"]},
			"LT": {"armor": 20, "rear": 8, "comps": ["w_lrm10", "ammo_ac20", "ammo_ac20", "ammo_lrm10"]},
			"RT": {"armor": 20, "rear": 8, "comps": ["w_ac20", "ammo_ac20", "ammo_ac20"]},
			"LA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 17, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 17, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	# Alternative (nicht gewählt): King Crab KGC-000 (Sternenbund, Rules Level 2) hat Ferro-Fibrous-Panzerung und CASE,
	# beides gibt es im Spiel nicht. Bewaffnung und Kritplätze wie KGC-0000, nur Panzerung anders (Summe 286):
	# KO 9 | MT 39/16 | LT 30/12 | RT 30/12 | LA 34 | RA 34 | LB 35 | RB 35
	# --- seit 1.1.0 (MegaMek-Dateien hinter Flechs Sheets, TRO 3039) ---
	"javelin": {
		"name": "Javelin JVN-10N", "short": "Javelin", "class": "Leicht", "tonnage": 30, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/javelin.svg",
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 8, "rear": 2, "comps": ["gyro", "reactor", "jump_jet", "jump_jet"]},
			"LT": {"armor": 8, "rear": 2, "comps": ["heat_sink", "w_srm6", "ammo_srm6"]},
			"RT": {"armor": 8, "rear": 2, "comps": ["heat_sink", "heat_sink", "w_srm6", "ammo_srm6"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"assassin": {
		"name": "Assassin ASN-21", "short": "Assassin", "class": "Mittel", "tonnage": 40, "walk": 7, "heat_sinks": 10,
		"image": "res://assets/mechs/assassin.svg",
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 12, "rear": 4, "comps": ["gyro", "reactor", "jump_jet"]},
			"LT": {"armor": 10, "rear": 2, "comps": ["jump_jet", "jump_jet", "jump_jet", "w_srm2", "ammo_srm2"]},
			"RT": {"armor": 10, "rear": 2, "comps": ["jump_jet", "jump_jet", "jump_jet", "w_lrm5", "ammo_lrm5"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml"]},
			"LB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"quickdraw": {
		"name": "Quickdraw QKD-4G", "short": "Quickdraw", "class": "Schwer", "tonnage": 60, "walk": 5, "heat_sinks": 13,
		"image": "res://assets/mechs/quickdraw.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 17, "rear": 8, "comps": ["gyro", "reactor", "jump_jet", "w_srm4"]},
			"LT": {"armor": 14, "rear": 7, "comps": ["jump_jet", "jump_jet", "w_lrm10", "ammo_lrm10"]},
			"RT": {"armor": 14, "rear": 7, "comps": ["jump_jet", "jump_jet", "w_ml@R", "w_ml@R", "ammo_srm4"]},
			"LA": {"armor": 11, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 11, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"stalker": {
		"name": "Stalker STK-3F", "short": "Stalker", "class": "Überschwer", "tonnage": 85, "walk": 3, "heat_sinks": 20,
		"image": "res://assets/mechs/stalker.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 36, "rear": 11, "comps": ["gyro", "reactor", "heat_sink", "heat_sink"]},
			"LT": {"armor": 25, "rear": 7, "comps": ["heat_sink", "w_ll", "w_srm6", "ammo_srm6"]},
			"RT": {"armor": 25, "rear": 7, "comps": ["heat_sink", "w_ll", "w_srm6", "ammo_srm6"]},
			"LA": {"armor": 23, "comps": ["shoulder", "upper_arm", "heat_sink", "w_lrm10", "w_ml", "w_ml", "ammo_lrm10"]},
			"RA": {"armor": 23, "comps": ["shoulder", "upper_arm", "heat_sink", "w_lrm10", "w_ml", "w_ml", "ammo_lrm10"]},
			"LB": {"armor": 25, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 25, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	# --- seit 1.2.0 (MegaMek-Dateien hinter Flechs Sheets, TRO 3039) ---
	"ostscout": {
		"name": "Ostscout OTT-7J", "short": "Ostscout", "class": "Leicht", "tonnage": 35, "walk": 8, "heat_sinks": 10,
		"image": "res://assets/mechs/ostscout.svg",
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 12, "rear": 4, "comps": ["gyro", "reactor", "w_ml"]},
			"LT": {"armor": 9, "rear": 2, "comps": ["jump_jet", "jump_jet", "jump_jet", "jump_jet"]},
			"RT": {"armor": 9, "rear": 2, "comps": ["jump_jet", "jump_jet", "jump_jet", "jump_jet"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"vindicator": {
		"name": "Vindicator VND-1R", "short": "Vindicator", "class": "Mittel", "tonnage": 45, "walk": 4, "heat_sinks": 16,
		"image": "res://assets/mechs/vindicator.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_ml", "sensors", "life_support"]},
			"MT": {"armor": 18, "rear": 9, "comps": ["gyro", "reactor", "jump_jet", "jump_jet"]},
			"LT": {"armor": 16, "rear": 6, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_lrm5", "ammo_lrm5"]},
			"RT": {"armor": 16, "rear": 6, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink"]},
			"LA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_sl"]},
			"RA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc"]},
			"LB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet"]},
			"RB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet"]},
		},
	},
	"grasshopper": {
		"name": "Grasshopper GHR-5H", "short": "Grasshopper", "class": "Schwer", "tonnage": 70, "walk": 4, "heat_sinks": 22,
		"image": "res://assets/mechs/grasshopper.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_lrm5", "sensors", "life_support"]},
			"MT": {"armor": 30, "rear": 13, "comps": ["gyro", "reactor", "w_ll"]},
			"LT": {"armor": 20, "rear": 10, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_ml"]},
			"RT": {"armor": 20, "rear": 10, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_ml", "ammo_lrm5"]},
			"LA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "heat_sink", "w_ml"]},
			"RA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "heat_sink", "w_ml"]},
			"LB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"banshee": {
		"name": "Banshee BNC-3E", "short": "Banshee", "class": "Überschwer", "tonnage": 95, "walk": 4, "heat_sinks": 16,
		"image": "res://assets/mechs/banshee.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_sl", "sensors", "life_support"]},
			"MT": {"armor": 40, "rear": 17, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 30, "rear": 10, "comps": ["w_ac5", "ammo_ac5"]},
			"RT": {"armor": 30, "rear": 10, "comps": ["w_ppc"]},
			"LA": {"armor": 21, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 21, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	# --- seit 1.3.0 (MegaMek-Dateien hinter Flechs Sheets, TRO 3039) ---
	"whitworth": {
		"name": "Whitworth WTH-1", "short": "Whitworth", "class": "Mittel", "tonnage": 40, "walk": 4, "heat_sinks": 10,
		"image": "res://assets/mechs/whitworth.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_ml", "sensors", "life_support"]},
			"MT": {"armor": 16, "rear": 7, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 12, "rear": 6, "comps": ["heat_sink", "heat_sink", "w_lrm10", "ammo_lrm10"]},
			"RT": {"armor": 12, "rear": 6, "comps": ["heat_sink", "heat_sink", "w_lrm10", "ammo_lrm10"]},
			"LA": {"armor": 12, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml"]},
			"RA": {"armor": 12, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml"]},
			"LB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"blackjack": {
		"name": "Blackjack BJ-1", "short": "Blackjack", "class": "Mittel", "tonnage": 45, "walk": 4, "heat_sinks": 11,
		"image": "res://assets/mechs/blackjack.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 18, "rear": 9, "comps": ["gyro", "reactor", "ammo_ac2"]},
			"LT": {"armor": 15, "rear": 6, "comps": ["heat_sink", "heat_sink", "w_ml"]},
			"RT": {"armor": 15, "rear": 6, "comps": ["heat_sink", "heat_sink", "w_ml"]},
			"LA": {"armor": 12, "comps": ["shoulder", "upper_arm", "w_ml", "w_ac2"]},
			"RA": {"armor": 12, "comps": ["shoulder", "upper_arm", "w_ml", "w_ac2"]},
			"LB": {"armor": 17, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 17, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"jagermech": {
		"name": "JagerMech JM6-S", "short": "JagerMech", "class": "Schwer", "tonnage": 65, "walk": 4, "heat_sinks": 10,
		"image": "res://assets/mechs/jagermech.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 16, "rear": 5, "comps": ["gyro", "reactor", "ammo_ac2"]},
			"LT": {"armor": 13, "rear": 3, "comps": ["w_ml", "ammo_ac5"]},
			"RT": {"armor": 13, "rear": 3, "comps": ["w_ml", "ammo_ac5"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "w_ac5", "w_ac2"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "w_ac5", "w_ac2"]},
			"LB": {"armor": 11, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 11, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"orion": {
		"name": "Orion ON1-K", "short": "Orion", "class": "Schwer", "tonnage": 75, "walk": 4, "heat_sinks": 10,
		"image": "res://assets/mechs/orion.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 36, "rear": 10, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 22, "rear": 10, "comps": ["w_lrm15", "w_srm4", "ammo_lrm15", "ammo_lrm15", "ammo_srm4"]},
			"RT": {"armor": 22, "rear": 10, "comps": ["w_ac10", "ammo_ac10", "ammo_ac10"]},
			"LA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml"]},
			"RA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml"]},
			"LB": {"armor": 32, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 32, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	# --- seit 1.4.0 (MegaMek-Dateien hinter Flechs Sheets, TRO 3039) ---
	"kintaro": {
		"name": "Kintaro KTO-18", "short": "Kintaro", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 10,
		"image": "res://assets/mechs/kintaro.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 26, "rear": 9, "comps": ["gyro", "reactor", "w_srm6"]},
			"LT": {"armor": 18, "rear": 7, "comps": ["ammo_lrm5", "ammo_srm6"]},
			"RT": {"armor": 18, "rear": 7, "comps": ["w_srm6", "ammo_srm6", "ammo_srm6"]},
			"LA": {"armor": 18, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_srm6", "w_ml", "w_lrm5"]},
			"RA": {"armor": 18, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 23, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 23, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"dervish": {
		"name": "Dervish DV-6M", "short": "Dervish", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 10,
		"image": "res://assets/mechs/dervish.svg",
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 20, "rear": 4, "comps": ["gyro", "reactor", "jump_jet"]},
			"LT": {"armor": 15, "rear": 4, "comps": ["w_lrm10", "ammo_lrm10"]},
			"RT": {"armor": 15, "rear": 4, "comps": ["w_lrm10", "ammo_lrm10"]},
			"LA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml", "w_srm2", "ammo_srm2"]},
			"RA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml", "w_srm2", "ammo_srm2"]},
			"LB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"ostroc": {
		"name": "Ostroc OSR-2C", "short": "Ostroc", "class": "Schwer", "tonnage": 60, "walk": 5, "heat_sinks": 15,
		"image": "res://assets/mechs/ostroc.svg",
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 22, "rear": 6, "comps": ["gyro", "reactor", "ammo_srm4"]},
			"LT": {"armor": 22, "rear": 4, "comps": ["w_ll", "w_ml"]},
			"RT": {"armor": 22, "rear": 4, "comps": ["w_ll", "w_ml", "w_srm4"]},
			"LA": {"armor": 8, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 8, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	"charger": {
		"name": "Charger CGR-1A1", "short": "Charger", "class": "Überschwer", "tonnage": 80, "walk": 5, "heat_sinks": 10,
		"image": "res://assets/mechs/charger.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_sl", "sensors", "life_support"]},
			"MT": {"armor": 25, "rear": 6, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 20, "rear": 5, "comps": ["w_sl"]},
			"RT": {"armor": 20, "rear": 5, "comps": ["w_sl"]},
			"LA": {"armor": 15, "comps": ["shoulder", "upper_arm", "lower_arm", "w_sl"]},
			"RA": {"armor": 15, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_sl"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	# --- seit 2.1.0, Daten aus MegaMek (TRO 3039, Technik von 3025) ---
	"hermes2": {
		"name": "Hermes II HER-2S", "short": "Hermes II", "class": "Mittel", "tonnage": 40, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/hermes2.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 17, "rear": 6, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 14, "rear": 5, "comps": ["heat_sink", "ammo_ac5"]},
			"RT": {"armor": 14, "rear": 5, "comps": ["w_ac5"]},
			"LA": {"armor": 11, "comps": ["shoulder", "upper_arm", "lower_arm", "w_flamer"]},
			"RA": {"armor": 11, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 14, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 14, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"vulcan": {
		"name": "Vulcan VL-2T", "short": "Vulcan", "class": "Mittel", "tonnage": 40, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/vulcan.svg",
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 10, "rear": 6, "comps": ["gyro", "reactor", "jump_jet", "jump_jet"]},
			"LT": {"armor": 8, "rear": 4, "comps": ["jump_jet", "jump_jet", "w_ml", "ammo_mg"]},
			"RT": {"armor": 8, "rear": 4, "comps": ["heat_sink", "jump_jet", "jump_jet", "w_ac2", "ammo_ac2"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "w_mg"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "w_flamer"]},
			"LB": {"armor": 10, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 10, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"hornet": {
		"name": "Hornet HNT-151", "short": "Hornet", "class": "Leicht", "tonnage": 20, "walk": 5, "heat_sinks": 10,
		"image": "res://assets/mechs/hornet.svg",
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 8, "rear": 4, "comps": ["gyro", "reactor", "jump_jet"]},
			"LT": {"armor": 8, "rear": 2, "comps": ["heat_sink", "heat_sink", "heat_sink", "ammo_lrm5"]},
			"RT": {"armor": 8, "rear": 2, "comps": ["heat_sink", "heat_sink", "heat_sink", "w_lrm5"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "w_sl"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "w_ml"]},
			"LB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"crab": {
		"name": "Crab CRB-20", "short": "Crab", "class": "Mittel", "tonnage": 50, "walk": 5, "heat_sinks": 16,
		"image": "res://assets/mechs/crab.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support", "w_sl"]},
			"MT": {"armor": 18, "rear": 7, "comps": ["gyro", "reactor", "w_ml"]},
			"LT": {"armor": 14, "rear": 5, "comps": ["heat_sink"]},
			"RT": {"armor": 14, "rear": 5, "comps": ["heat_sink"]},
			"LA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll"]},
			"RA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll"]},
			"LB": {"armor": 22, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 22, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"merlin": {
		"name": "Merlin MLN-1A", "short": "Merlin", "class": "Schwer", "tonnage": 60, "walk": 4, "heat_sinks": 18,
		"image": "res://assets/mechs/merlin.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 26, "rear": 11, "comps": ["gyro", "reactor", "ammo_lrm5", "ammo_mg_half"]},
			"LT": {"armor": 18, "rear": 8, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_flamer", "w_mg"]},
			"RT": {"armor": 18, "rear": 8, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_ppc", "w_lrm5"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml"]},
			"LB": {"armor": 19, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 19, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"strikermech": {
		"name": "Striker STC-2C", "short": "Striker STC", "class": "Überschwer", "tonnage": 80, "walk": 4, "heat_sinks": 15,
		"image": "res://assets/mechs/strikermech.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support", "w_ml"]},
			"MT": {"armor": 35, "rear": 10, "comps": ["gyro", "reactor", "w_ml", "w_ml"]},
			"LT": {"armor": 25, "rear": 8, "comps": ["heat_sink", "heat_sink", "w_ll", "ammo_ac5"]},
			"RT": {"armor": 25, "rear": 8, "comps": ["heat_sink", "w_ppc"]},
			"LA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ac5"]},
			"RA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	# --- Seit 3.0.0 (MegaMek, Rules Level 1) ---------------------------------------------
	"hunchback4p": {
		"name": "Hunchback HBK-4P", "short": "Hunchback 4P", "class": "Mittel", "tonnage": 50, "walk": 4, "heat_sinks": 23,
		"image": "res://assets/mechs/hunchback4p.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_sl", "sensors", "life_support"]},
			"MT": {"armor": 26, "rear": 5, "comps": ["gyro", "reactor", "heat_sink", "heat_sink"]},
			"LT": {"armor": 20, "rear": 4, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink"]},
			"RT": {"armor": 20, "rear": 4, "comps": ["heat_sink", "heat_sink", "w_ml", "w_ml", "w_ml", "w_ml", "w_ml", "w_ml"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"wolverine6k": {
		"name": "Wolverine WVR-6K", "short": "Wolverine 6K", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 14,
		"image": "res://assets/mechs/wolverine6k.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_ml", "sensors", "life_support"]},
			"MT": {"armor": 25, "rear": 10, "comps": ["gyro", "reactor", "heat_sink"]},
			"LT": {"armor": 20, "rear": 6, "comps": ["w_srm6"]},
			"RT": {"armor": 20, "rear": 6, "comps": ["ammo_srm6", "ammo_srm6"]},
			"LA": {"armor": 18, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 18, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll", "w_ml", "w_sl"]},
			"LB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
			"RB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	"hammerhands": {
		"name": "Hammerhands HMH-3D", "short": "Hammerhands", "class": "Schwer", "tonnage": 75, "walk": 3, "heat_sinks": 13,
		"image": "res://assets/mechs/hammerhands.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 30, "rear": 9, "comps": ["gyro", "reactor", "heat_sink", "jump_jet"]},
			"LT": {"armor": 20, "rear": 5, "comps": ["ammo_ac10"]},
			"RT": {"armor": 20, "rear": 5, "comps": ["w_srm6", "ammo_ac10", "ammo_srm6"]},
			"LA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ac10", "w_ml", "ammo_ac10"]},
			"RA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ac10", "w_ml", "ammo_ac10"]},
			"LB": {"armor": 23, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "jump_jet"]},
			"RB": {"armor": 23, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "jump_jet"]},
		},
	},
	"imp": {
		"name": "Imp IMP-2E", "short": "Imp", "class": "Überschwer", "tonnage": 100, "walk": 3, "heat_sinks": 30,
		"image": "res://assets/mechs/imp.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 40, "rear": 21, "comps": ["gyro", "reactor", "w_ml", "w_ml"]},
			"LT": {"armor": 30, "rear": 12, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_ppc", "w_ml", "ammo_lrm15"]},
			"RT": {"armor": 30, "rear": 12, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_ppc", "w_ml"]},
			"LA": {"armor": 25, "comps": ["shoulder", "upper_arm", "w_ml"]},
			"RA": {"armor": 25, "comps": ["shoulder", "upper_arm", "lower_arm", "w_lrm15"]},
			"LB": {"armor": 42, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 42, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"falcon": {
		"name": "Falcon FLC-4N", "short": "Falcon", "class": "Leicht", "tonnage": 30, "walk": 6, "heat_sinks": 12,
		"image": "res://assets/mechs/falcon.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 14, "rear": 3, "comps": ["gyro", "reactor", "heat_sink", "ammo_mg"]},
			"LT": {"armor": 12, "rear": 2, "comps": ["jump_jet", "jump_jet", "jump_jet", "w_mg@R"]},
			"RT": {"armor": 12, "rear": 2, "comps": ["jump_jet", "jump_jet", "jump_jet", "w_mg@R"]},
			"LA": {"armor": 8, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_sl"]},
			"RA": {"armor": 8, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml", "w_sl"]},
			"LB": {"armor": 13, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 13, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"sentinel": {
		"name": "Sentinel STN-1S", "short": "Sentinel", "class": "Mittel", "tonnage": 40, "walk": 6, "heat_sinks": 12,
		"image": "res://assets/mechs/sentinel.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 12, "rear": 7, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 10, "rear": 5, "comps": ["heat_sink", "ammo_ac2"]},
			"RT": {"armor": 10, "rear": 5, "comps": ["w_srm4", "w_sl", "ammo_srm4"]},
			"LA": {"armor": 8, "comps": ["shoulder", "upper_arm", "w_ac2"]},
			"RA": {"armor": 8, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 11, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
			"RB": {"armor": 11, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	"gladiator": {
		"name": "Gladiator GLD-4R", "short": "Gladiator", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 13,
		"image": "res://assets/mechs/gladiator.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 26, "rear": 5, "comps": ["gyro", "reactor", "jump_jet"]},
			"LT": {"armor": 19, "rear": 3, "comps": ["jump_jet", "jump_jet", "ammo_srm6"]},
			"RT": {"armor": 19, "rear": 3, "comps": ["heat_sink", "heat_sink", "jump_jet", "jump_jet"]},
			"LA": {"armor": 15, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml", "w_ml"]},
			"RA": {"armor": 15, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ppc", "w_srm6"]},
			"LB": {"armor": 19, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 19, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"annihilator": {
		"name": "Annihilator ANH-1A", "short": "Annihilator", "class": "Überschwer", "tonnage": 100, "walk": 2, "heat_sinks": 18,
		"image": "res://assets/mechs/annihilator.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 25, "rear": 10, "comps": ["gyro", "reactor", "w_ml", "w_ml"]},
			"LT": {"armor": 21, "rear": 9, "comps": ["heat_sink", "heat_sink", "heat_sink", "w_ac10", "ammo_ac10", "ammo_ac10"]},
			"RT": {"armor": 21, "rear": 9, "comps": ["heat_sink", "heat_sink", "heat_sink", "w_ac10", "ammo_ac10", "ammo_ac10"]},
			"LA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ac10", "w_ml"]},
			"RA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ac10", "w_ml"]},
			"LB": {"armor": 24, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 24, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"flea": {
		"name": "Flea FLE-4", "short": "Flea", "class": "Leicht", "tonnage": 20, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/flea.svg",
		"zones": {
			"KO": {"armor": 5, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 5, "rear": 2, "comps": ["gyro", "reactor", "w_flamer@R"]},
			"LT": {"armor": 3, "rear": 1, "comps": ["heat_sink", "heat_sink"]},
			"RT": {"armor": 3, "rear": 1, "comps": ["heat_sink", "heat_sink"]},
			"LA": {"armor": 3, "comps": ["shoulder", "upper_arm", "w_sl", "w_sl"]},
			"RA": {"armor": 3, "comps": ["shoulder", "upper_arm", "w_ll"]},
			"LB": {"armor": 3, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
			"RB": {"armor": 3, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	"hatchetman": {
		"name": "Hatchetman HCT-3F", "short": "Hatchetman", "class": "Mittel", "tonnage": 45, "walk": 4, "heat_sinks": 11,
		"image": "res://assets/mechs/hatchetman.svg",
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 14, "rear": 4, "comps": ["gyro", "reactor", "ammo_ac10", "ammo_ac10"]},
			"LT": {"armor": 14, "rear": 4, "comps": ["heat_sink", "heat_sink"]},
			"RT": {"armor": 14, "rear": 4, "comps": ["heat_sink", "heat_sink", "w_ac10"]},
			"LA": {"armor": 11, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 11, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "hatchet", "w_ml"]},
			"LB": {"armor": 11, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 11, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"granddragon": {
		"name": "Grand Dragon DRG-1G", "short": "Grand Dragon", "class": "Schwer", "tonnage": 60, "walk": 5, "heat_sinks": 12,
		"image": "res://assets/mechs/granddragon.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 27, "rear": 12, "comps": ["gyro", "reactor", "w_lrm10"]},
			"LT": {"armor": 16, "rear": 8, "comps": ["w_ml@R", "ammo_lrm10", "ammo_lrm10"]},
			"RT": {"armor": 16, "rear": 8, "comps": ["w_ml"]},
			"LA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml"]},
			"RA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc"]},
			"LB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"cataphract": {
		"name": "Cataphract CTF-1X", "short": "Cataphract", "class": "Schwer", "tonnage": 70, "walk": 4, "heat_sinks": 16,
		"image": "res://assets/mechs/cataphract.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support", "heat_sink"]},
			"MT": {"armor": 26, "rear": 9, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 16, "rear": 6, "comps": ["w_ml@R"]},
			"RT": {"armor": 16, "rear": 6, "comps": ["w_ac10", "w_ml@R", "ammo_ac10"]},
			"LA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc", "w_ml"]},
			"LB": {"armor": 22, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 22, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"firestarter": {
		"name": "Firestarter FS9-H", "short": "Firestarter", "class": "Leicht", "tonnage": 35, "walk": 6, "heat_sinks": 10,
		"image": "res://assets/mechs/firestarter.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 13, "rear": 6, "comps": ["gyro", "reactor", "w_flamer", "w_flamer@R"]},
			"LT": {"armor": 11, "rear": 5, "comps": ["jump_jet", "jump_jet", "jump_jet", "w_mg"]},
			"RT": {"armor": 11, "rear": 5, "comps": ["jump_jet", "jump_jet", "jump_jet", "w_mg", "ammo_mg"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml", "w_flamer"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml", "w_flamer"]},
			"LB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
			"RB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	"longbow": {
		"name": "Longbow LGB-0W", "short": "Longbow", "class": "Überschwer", "tonnage": 85, "walk": 4, "heat_sinks": 13,
		"image": "res://assets/mechs/longbow.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support", "w_sl"]},
			"MT": {"armor": 21, "rear": 10, "comps": ["gyro", "reactor", "ammo_lrm5", "ammo_lrm5"]},
			"LT": {"armor": 18, "rear": 7, "comps": ["w_lrm5", "ammo_lrm20", "ammo_lrm20"]},
			"RT": {"armor": 18, "rear": 7, "comps": ["w_lrm5", "ammo_lrm20", "ammo_lrm20"]},
			"LA": {"armor": 9, "comps": ["shoulder", "upper_arm", "w_lrm20"]},
			"RA": {"armor": 9, "comps": ["shoulder", "upper_arm", "w_lrm20"]},
			"LB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	# --- seit 3.1.0 (MegaMek-Dateien hinter Flechs Sheets, Varianten aus TRO 3025, generisches Token) ---
	"wasp1k": {
		"name": "Wasp WSP-1K", "short": "Wasp 1K", "class": "Leicht", "tonnage": 20, "walk": 6, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 5, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 7, "rear": 4, "comps": ["gyro", "reactor", "jump_jet", "jump_jet"]},
			"LT": {"armor": 7, "rear": 2, "comps": ["heat_sink", "heat_sink", "jump_jet", "w_mg", "ammo_mg"]},
			"RT": {"armor": 7, "rear": 2, "comps": ["heat_sink", "heat_sink", "jump_jet"]},
			"LA": {"armor": 5, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 5, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "jump_jet"]},
			"RB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "jump_jet"]},
		},
	},
	"griffin1s": {
		"name": "Griffin GRF-1S", "short": "Griffin 1S", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 16,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 20, "rear": 7, "comps": ["gyro", "reactor", "jump_jet"]},
			"LT": {"armor": 20, "rear": 6, "comps": ["jump_jet", "jump_jet", "w_lrm5"]},
			"RT": {"armor": 20, "rear": 6, "comps": ["jump_jet", "jump_jet", "ammo_lrm5"]},
			"LA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll", "w_ml", "w_ml"]},
			"LB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"crusader3d": {
		"name": "Crusader CRD-3D", "short": "Crusader 3D", "class": "Schwer", "tonnage": 65, "walk": 4, "heat_sinks": 14,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 33, "rear": 8, "comps": ["gyro", "reactor", "ammo_srm4"]},
			"LT": {"armor": 24, "rear": 6, "comps": ["heat_sink", "heat_sink", "ammo_lrm15"]},
			"RT": {"armor": 24, "rear": 6, "comps": ["heat_sink", "heat_sink", "ammo_lrm15"]},
			"LA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_lrm15", "w_ml"]},
			"RA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_lrm15", "w_ml"]},
			"LB": {"armor": 21, "comps": ["hip", "upper_leg", "lower_leg", "foot", "w_srm4"]},
			"RB": {"armor": 21, "comps": ["hip", "upper_leg", "lower_leg", "foot", "w_srm4"]},
		},
	},
	"awesome8t": {
		"name": "Awesome AWS-8T", "short": "Awesome 8T", "class": "Überschwer", "tonnage": 80, "walk": 3, "heat_sinks": 23,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_sl", "sensors", "life_support"]},
			"MT": {"armor": 30, "rear": 19, "comps": ["gyro", "reactor", "ammo_lrm15", "ammo_lrm15"]},
			"LT": {"armor": 24, "rear": 10, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_lrm15"]},
			"RT": {"armor": 24, "rear": 10, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_lrm15"]},
			"LA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll"]},
			"RA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "heat_sink", "w_ll"]},
			"LB": {"armor": 33, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 33, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	# --- seit 3.2.0 (MegaMek-Dateien hinter Flechs Sheets, Varianten aus TRO 3025, generisches Token) ---
	"jenner7f": {
		"name": "Jenner JR7-F", "short": "Jenner 7F", "class": "Leicht", "tonnage": 35, "walk": 7, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 7, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 15, "rear": 6, "comps": ["gyro", "reactor", "heat_sink", "jump_jet"]},
			"LT": {"armor": 11, "rear": 5, "comps": ["jump_jet", "jump_jet"]},
			"RT": {"armor": 11, "rear": 5, "comps": ["jump_jet", "jump_jet"]},
			"LA": {"armor": 11, "comps": ["shoulder", "upper_arm", "w_ml", "w_ml"]},
			"RA": {"armor": 11, "comps": ["shoulder", "upper_arm", "w_ml", "w_ml"]},
			"LB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"shadowhawk2d": {
		"name": "Shadow Hawk SHD-2D", "short": "Shadow Hawk 2D", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 14,
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "w_srm2", "sensors", "life_support"]},
			"MT": {"armor": 12, "rear": 6, "comps": ["gyro", "reactor", "jump_jet", "w_srm2"]},
			"LT": {"armor": 9, "rear": 5, "comps": ["jump_jet", "w_ac5", "ammo_ac5", "ammo_srm2"]},
			"RT": {"armor": 9, "rear": 5, "comps": ["heat_sink", "heat_sink", "heat_sink", "jump_jet", "w_lrm5", "ammo_lrm5", "ammo_srm2"]},
			"LA": {"armor": 5, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 5, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 5, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 5, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"warhammer6d": {
		"name": "Warhammer WHM-6D", "short": "Warhammer 6D", "class": "Schwer", "tonnage": 70, "walk": 4, "heat_sinks": 20,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 34, "rear": 10, "comps": ["gyro", "reactor", "heat_sink", "heat_sink"]},
			"LT": {"armor": 22, "rear": 8, "comps": ["heat_sink", "heat_sink", "w_ml", "w_sl"]},
			"RT": {"armor": 22, "rear": 8, "comps": ["heat_sink", "w_ml", "w_sl"]},
			"LA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc"]},
			"RA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc"]},
			"LB": {"armor": 30, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 30, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"battlemaster1d": {
		"name": "BattleMaster BLR-1D", "short": "BattleMaster 1D", "class": "Überschwer", "tonnage": 85, "walk": 4, "heat_sinks": 24,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 40, "rear": 11, "comps": ["gyro", "reactor", "heat_sink", "heat_sink"]},
			"LT": {"armor": 28, "rear": 8, "comps": ["heat_sink", "heat_sink", "heat_sink", "w_ml", "w_ml"]},
			"RT": {"armor": 28, "rear": 8, "comps": ["heat_sink", "heat_sink", "w_ml", "w_ml", "ammo_mg"]},
			"LA": {"armor": 27, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_mg", "w_mg"]},
			"RA": {"armor": 27, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ppc"]},
			"LB": {"armor": 31, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 31, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	# --- seit 3.3.0 (MegaMek-Dateien hinter Flechs Sheets, Varianten bis 3025, generisches Token) ---
	"stinger3g": {
		"name": "Stinger STG-3G", "short": "Stinger 3G", "class": "Leicht", "tonnage": 20, "walk": 6, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 8, "rear": 4, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 7, "rear": 3, "comps": ["heat_sink", "jump_jet", "jump_jet", "jump_jet"]},
			"RT": {"armor": 7, "rear": 3, "comps": ["heat_sink", "jump_jet", "jump_jet", "jump_jet"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 7, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 7, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"phoenixhawk1k": {
		"name": "Phoenix Hawk PXH-1K", "short": "Phoenix Hawk 1K", "class": "Mittel", "tonnage": 45, "walk": 6, "heat_sinks": 13,
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 23, "rear": 5, "comps": ["gyro", "reactor", "heat_sink", "w_sl"]},
			"LT": {"armor": 18, "rear": 4, "comps": []},
			"RT": {"armor": 18, "rear": 4, "comps": []},
			"LA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 14, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll", "w_ml"]},
			"LB": {"armor": 22, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
			"RB": {"armor": 22, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	"thunderbolt5se": {
		"name": "Thunderbolt TDR-5SE", "short": "Thunderbolt 5SE", "class": "Schwer", "tonnage": 65, "walk": 4, "heat_sinks": 17,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 30, "rear": 11, "comps": ["gyro", "reactor", "ammo_lrm10", "ammo_lrm10"]},
			"LT": {"armor": 24, "rear": 6, "comps": ["jump_jet", "jump_jet", "w_lrm10", "w_ml", "w_ml", "w_ml"]},
			"RT": {"armor": 24, "rear": 6, "comps": ["heat_sink", "heat_sink", "heat_sink", "jump_jet", "jump_jet"]},
			"LA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll"]},
			"LB": {"armor": 29, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 29, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"marauder3d": {
		"name": "Marauder MAD-3D", "short": "Marauder 3D", "class": "Schwer", "tonnage": 75, "walk": 4, "heat_sinks": 20,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 35, "rear": 10, "comps": ["gyro", "reactor", "heat_sink", "heat_sink"]},
			"LT": {"armor": 17, "rear": 8, "comps": ["heat_sink", "heat_sink"]},
			"RT": {"armor": 17, "rear": 8, "comps": ["w_ll"]},
			"LA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc", "w_ml"]},
			"RA": {"armor": 22, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc", "w_ml"]},
			"LB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 18, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	# --- seit 3.4.0 (MegaMek-Dateien, Varianten bis 3025, generisches Token) ---
	"commando1b": {
		"name": "Commando COM-1B", "short": "Commando 1B", "class": "Leicht", "tonnage": 25, "walk": 6, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 8, "rear": 4, "comps": ["gyro", "reactor", "w_srm2"]},
			"LT": {"armor": 6, "rear": 3, "comps": ["heat_sink", "heat_sink", "ammo_srm2"]},
			"RT": {"armor": 6, "rear": 3, "comps": ["heat_sink", "heat_sink"]},
			"LA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 6, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll"]},
			"LB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"hunchback4h": {
		"name": "Hunchback HBK-4H", "short": "Hunchback 4H", "class": "Mittel", "tonnage": 50, "walk": 4, "heat_sinks": 13,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_sl", "sensors", "life_support"]},
			"MT": {"armor": 26, "rear": 5, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 20, "rear": 4, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "ammo_ac10", "ammo_ac10"]},
			"RT": {"armor": 20, "rear": 4, "comps": ["w_ac10", "w_ml", "w_ml"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"dragon1c": {
		"name": "Dragon DRG-1C", "short": "Dragon 1C", "class": "Schwer", "tonnage": 60, "walk": 5, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 28, "rear": 12, "comps": ["gyro", "reactor", "w_lrm10"]},
			"LT": {"armor": 18, "rear": 10, "comps": ["w_ml@R", "ammo_lrm10", "ammo_lrm10"]},
			"RT": {"armor": 18, "rear": 10, "comps": ["ammo_ac2"]},
			"LA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml"]},
			"RA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ac2"]},
			"LB": {"armor": 28, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 28, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"atlasrs": {
		"name": "Atlas AS7-RS", "short": "Atlas RS", "class": "Überschwer", "tonnage": 100, "walk": 3, "heat_sinks": 20,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 47, "rear": 14, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 32, "rear": 10, "comps": ["heat_sink", "w_lrm15", "w_srm4", "ammo_lrm15", "ammo_lrm15", "ammo_srm4"]},
			"RT": {"armor": 32, "rear": 10, "comps": ["w_ac10", "ammo_ac10", "ammo_ac10"]},
			"LA": {"armor": 34, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "heat_sink", "w_ll"]},
			"RA": {"armor": 34, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "heat_sink", "w_ll"]},
			"LB": {"armor": 41, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 41, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	# --- seit 3.5.0 (MegaMek-Dateien, Varianten bis 3025, generisches Token) ---
	"locust1e": {
		"name": "Locust LCT-1E", "short": "Locust 1E", "class": "Leicht", "tonnage": 20, "walk": 8, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 10, "rear": 2, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 8, "rear": 2, "comps": []},
			"RT": {"armor": 8, "rear": 2, "comps": []},
			"LA": {"armor": 4, "comps": ["shoulder", "upper_arm", "w_ml", "w_sl"]},
			"RA": {"armor": 4, "comps": ["shoulder", "upper_arm", "w_ml", "w_sl"]},
			"LB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 8, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"centurional": {
		"name": "Centurion CN9-AL", "short": "Centurion AL", "class": "Mittel", "tonnage": 50, "walk": 4, "heat_sinks": 16,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 23, "rear": 9, "comps": ["gyro", "reactor", "w_ml", "w_ml@R"]},
			"LT": {"armor": 17, "rear": 7, "comps": ["w_lrm10", "ammo_lrm10", "ammo_lrm10"]},
			"RT": {"armor": 17, "rear": 7, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ll", "w_sl"]},
			"LB": {"armor": 24, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 24, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"catapultc4": {
		"name": "Catapult CPLT-C4", "short": "Catapult C4", "class": "Schwer", "tonnage": 65, "walk": 4, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 22, "rear": 7, "comps": ["gyro", "reactor", "w_sl", "w_sl"]},
			"LT": {"armor": 17, "rear": 6, "comps": ["jump_jet", "jump_jet", "ammo_lrm20", "ammo_lrm20"]},
			"RT": {"armor": 17, "rear": 6, "comps": ["jump_jet", "jump_jet", "ammo_lrm20", "ammo_lrm20"]},
			"LA": {"armor": 15, "comps": ["shoulder", "upper_arm", "w_lrm20"]},
			"RA": {"armor": 15, "comps": ["shoulder", "upper_arm", "w_lrm20"]},
			"LB": {"armor": 23, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 23, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	# Bis 3.9.0 versehentlich eine Doppelung des Banshee BNC-3E; seit 3.10.0 nicht mehr wählbar (nur für alte Spielstände),
	# ersetzt durch den Banshee BNC-3Q (banshee3q)
	"banshee3e": {
		"name": "Banshee BNC-3E", "short": "Banshee 3E", "class": "Überschwer", "tonnage": 95, "walk": 4, "heat_sinks": 16,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_sl", "sensors", "life_support"]},
			"MT": {"armor": 40, "rear": 17, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 30, "rear": 10, "comps": ["w_ac5", "ammo_ac5"]},
			"RT": {"armor": 30, "rear": 10, "comps": ["w_ppc"]},
			"LA": {"armor": 21, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 21, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	# --- seit 3.7.0 (MegaMek-Dateien hinter Flechs Sheets, Varianten aus TRO 3025, generisches Token) ---
	"spider5k": {
		"name": "Spider SDR-5K", "short": "Spider 5K", "class": "Leicht", "tonnage": 30, "walk": 8, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 8, "rear": 4, "comps": ["gyro", "reactor", "w_ml", "ammo_mg"]},
			"LT": {"armor": 6, "rear": 2, "comps": ["jump_jet", "jump_jet", "jump_jet"]},
			"RT": {"armor": 6, "rear": 2, "comps": ["jump_jet", "jump_jet", "jump_jet"]},
			"LA": {"armor": 5, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_mg"]},
			"RA": {"armor": 5, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_mg"]},
			"LB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"trebuchet5j": {
		"name": "Trebuchet TBT-5J", "short": "Trebuchet 5J", "class": "Mittel", "tonnage": 50, "walk": 5, "heat_sinks": 15,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 22, "rear": 7, "comps": ["gyro", "reactor", "jump_jet"]},
			"LT": {"armor": 15, "rear": 5, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink"]},
			"RT": {"armor": 15, "rear": 5, "comps": ["w_lrm15", "ammo_lrm15"]},
			"LA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 10, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ml", "w_ml"]},
			"LB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"orion1v": {
		"name": "Orion ON1-V", "short": "Orion 1V", "class": "Schwer", "tonnage": 75, "walk": 4, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 32, "rear": 9, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 20, "rear": 8, "comps": ["w_lrm15", "ammo_lrm15", "ammo_lrm15", "ammo_srm4", "ammo_srm4"]},
			"RT": {"armor": 20, "rear": 8, "comps": ["w_ac10", "ammo_ac10", "ammo_ac10"]},
			"LA": {"armor": 19, "comps": ["shoulder", "upper_arm", "lower_arm", "w_srm4", "w_ml"]},
			"RA": {"armor": 19, "comps": ["shoulder", "upper_arm", "lower_arm", "w_srm4", "w_ml"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"stalker3h": {
		"name": "Stalker STK-3H", "short": "Stalker 3H", "class": "Überschwer", "tonnage": 85, "walk": 3, "heat_sinks": 20,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 36, "rear": 11, "comps": ["gyro", "reactor", "heat_sink", "heat_sink"]},
			"LT": {"armor": 25, "rear": 7, "comps": ["heat_sink", "w_srm6", "ammo_srm6"]},
			"RT": {"armor": 25, "rear": 7, "comps": ["heat_sink", "w_srm6", "ammo_srm6"]},
			"LA": {"armor": 23, "comps": ["shoulder", "upper_arm", "heat_sink", "w_lrm20", "w_ml", "w_ml", "ammo_lrm20"]},
			"RA": {"armor": 23, "comps": ["shoulder", "upper_arm", "heat_sink", "w_lrm20", "w_ml", "w_ml", "ammo_lrm20"]},
			"LB": {"armor": 25, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 25, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	# --- seit 3.9.0 (MegaMek-Dateien hinter Flechs Sheets, Varianten aus TRO 3025, generisches Token) ---
	"javelin10f": {
		"name": "Javelin JVN-10F", "short": "Javelin 10F", "class": "Leicht", "tonnage": 30, "walk": 6, "heat_sinks": 12,
		"zones": {
			"KO": {"armor": 7, "comps": ["cockpit", "heat_sink", "sensors", "life_support"]},
			"MT": {"armor": 15, "rear": 4, "comps": ["gyro", "reactor", "jump_jet", "jump_jet"]},
			"LT": {"armor": 9, "rear": 4, "comps": ["heat_sink", "heat_sink", "w_ml", "w_ml"]},
			"RT": {"armor": 9, "rear": 4, "comps": ["heat_sink", "heat_sink", "w_ml", "w_ml"]},
			"LA": {"armor": 9, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 9, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 13, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 13, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"wolverine6m": {
		"name": "Wolverine WVR-6M", "short": "Wolverine 6M", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 14,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_ml", "sensors", "life_support"]},
			"MT": {"armor": 25, "rear": 8, "comps": ["gyro", "reactor", "jump_jet"]},
			"LT": {"armor": 20, "rear": 6, "comps": ["jump_jet", "jump_jet", "w_srm6"]},
			"RT": {"armor": 20, "rear": 6, "comps": ["heat_sink", "jump_jet", "jump_jet", "ammo_srm6"]},
			"LA": {"armor": 18, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 18, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll", "w_ml"]},
			"LB": {"armor": 19, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
			"RB": {"armor": 19, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	"warhammer6k": {
		"name": "Warhammer WHM-6K", "short": "Warhammer 6K", "class": "Schwer", "tonnage": 70, "walk": 4, "heat_sinks": 20,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 22, "rear": 9, "comps": ["gyro", "reactor", "heat_sink", "heat_sink"]},
			"LT": {"armor": 17, "rear": 8, "comps": ["heat_sink", "heat_sink", "heat_sink", "w_ml", "w_sl"]},
			"RT": {"armor": 17, "rear": 8, "comps": ["w_srm6", "w_ml", "w_sl", "ammo_srm6"]},
			"LA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc"]},
			"RA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc"]},
			"LB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"victor9a": {
		"name": "Victor VTR-9A", "short": "Victor 9A", "class": "Überschwer", "tonnage": 80, "walk": 4, "heat_sinks": 15,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 18, "rear": 9, "comps": ["gyro", "reactor", "jump_jet", "jump_jet"]},
			"LT": {"armor": 12, "rear": 6, "comps": ["heat_sink", "w_srm4", "w_mg", "ammo_srm4", "ammo_mg_half"]},
			"RT": {"armor": 12, "rear": 6, "comps": ["w_flamer", "w_flamer", "ammo_ac20", "ammo_ac20", "ammo_ac20"]},
			"LA": {"armor": 12, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml", "w_ml"]},
			"RA": {"armor": 12, "comps": ["shoulder", "upper_arm", "w_ac20"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "jump_jet"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "jump_jet"]},
		},
	},
	# --- seit 3.10.0 (MegaMek-Dateien hinter Flechs Sheets, Varianten aus TRO 3025, generisches Token) ---
	"panther8z": {
		"name": "Panther PNT-8Z", "short": "Panther 8Z", "class": "Leicht", "tonnage": 35, "walk": 4, "heat_sinks": 14,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 16, "rear": 6, "comps": ["gyro", "reactor", "heat_sink", "w_srm4"]},
			"LT": {"armor": 12, "rear": 4, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "ammo_srm4"]},
			"RT": {"armor": 12, "rear": 4, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink"]},
			"LA": {"armor": 12, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 12, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll"]},
			"LB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"shadowhawk2k": {
		"name": "Shadow Hawk SHD-2K", "short": "Shadow Hawk 2K", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 17,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 23, "rear": 8, "comps": ["gyro", "reactor", "jump_jet"]},
			"LT": {"armor": 18, "rear": 6, "comps": ["heat_sink", "jump_jet", "w_ppc"]},
			"RT": {"armor": 18, "rear": 6, "comps": ["heat_sink", "jump_jet", "w_lrm5", "ammo_lrm5"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"archer2k": {
		"name": "Archer ARC-2K", "short": "Archer 2K", "class": "Schwer", "tonnage": 70, "walk": 4, "heat_sinks": 12,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 29, "rear": 8, "comps": ["gyro", "reactor", "heat_sink"]},
			"LT": {"armor": 20, "rear": 5, "comps": ["w_lrm15", "ammo_lrm15", "ammo_lrm15"]},
			"RT": {"armor": 20, "rear": 5, "comps": ["w_lrm15", "ammo_lrm15", "ammo_lrm15"]},
			"LA": {"armor": 18, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll"]},
			"RA": {"armor": 18, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll"]},
			"LB": {"armor": 22, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 22, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"charger1l": {
		"name": "Charger CGR-1L", "short": "Charger 1L", "class": "Überschwer", "tonnage": 80, "walk": 5, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 10, "rear": 6, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 9, "rear": 5, "comps": ["w_ml"]},
			"RT": {"armor": 9, "rear": 5, "comps": ["w_ml"]},
			"LA": {"armor": 7, "comps": ["shoulder", "upper_arm", "lower_arm"]},
			"RA": {"armor": 7, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll"]},
			"LB": {"armor": 11, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 11, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"banshee3q": {
		"name": "Banshee BNC-3Q", "short": "Banshee 3Q", "class": "Überschwer", "tonnage": 95, "walk": 4, "heat_sinks": 12,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "w_sl", "sensors", "life_support"]},
			"MT": {"armor": 40, "rear": 17, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 30, "rear": 10, "comps": ["ammo_ac20", "ammo_ac20", "ammo_ac20", "ammo_ac20", "ammo_ac20", "ammo_ac20"]},
			"RT": {"armor": 30, "rear": 10, "comps": ["w_ac20"]},
			"LA": {"armor": 21, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 21, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"LB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 26, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	# --- seit 3.12.0 (MegaMek-Dateien hinter Flechs Sheets, Varianten aus TRO 3025, generisches Token) ---
	"commando1d": {
		"name": "Commando COM-1D", "short": "Commando 1D", "class": "Leicht", "tonnage": 25, "walk": 6, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 6, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 6, "rear": 2, "comps": ["gyro", "reactor", "w_srm6"]},
			"LT": {"armor": 5, "rear": 2, "comps": ["heat_sink", "heat_sink", "ammo_srm6"]},
			"RT": {"armor": 5, "rear": 2, "comps": ["heat_sink", "heat_sink"]},
			"LA": {"armor": 4, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 4, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ll"]},
			"LB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 6, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"centurionah": {
		"image": "res://assets/mechs/centurionah.png",
		"name": "Centurion CN9-AH", "short": "Centurion AH", "class": "Mittel", "tonnage": 50, "walk": 4, "heat_sinks": 10,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 18, "rear": 7, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 13, "rear": 6, "comps": ["w_lrm10", "ammo_lrm10", "ammo_lrm10"]},
			"RT": {"armor": 13, "rear": 6, "comps": ["ammo_ac20", "ammo_ac20"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "w_ac20"]},
			"LB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
			"RB": {"armor": 16, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	"quickdraw5a": {
		"name": "Quickdraw QKD-5A", "short": "Quickdraw 5A", "class": "Schwer", "tonnage": 60, "walk": 5, "heat_sinks": 17,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 17, "rear": 8, "comps": ["gyro", "reactor", "jump_jet", "w_srm4"]},
			"LT": {"armor": 14, "rear": 7, "comps": ["heat_sink", "jump_jet", "jump_jet", "w_ml", "w_ml"]},
			"RT": {"armor": 14, "rear": 7, "comps": ["jump_jet", "jump_jet", "w_ml@R", "w_ml@R", "ammo_srm4"]},
			"LA": {"armor": 11, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 11, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"crusader3k": {
		"name": "Crusader CRD-3K", "short": "Crusader 3K", "class": "Schwer", "tonnage": 65, "walk": 4, "heat_sinks": 16,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 33, "rear": 8, "comps": ["gyro", "reactor", "ammo_srm6"]},
			"LT": {"armor": 24, "rear": 6, "comps": ["heat_sink", "heat_sink", "heat_sink", "ammo_lrm10"]},
			"RT": {"armor": 24, "rear": 6, "comps": ["heat_sink", "heat_sink", "heat_sink", "ammo_lrm10"]},
			"LA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_lrm10", "w_ml"]},
			"RA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_lrm10", "w_ml"]},
			"LB": {"armor": 21, "comps": ["hip", "upper_leg", "lower_leg", "foot", "w_srm6"]},
			"RB": {"armor": 21, "comps": ["hip", "upper_leg", "lower_leg", "foot", "w_srm6"]},
		},
	},
	# 3.15.2 · Innere Sphäre, Quellen und Anpassungen in docs/KARRIERE.md
	"awesome8v": {
		"name": "Awesome AWS-8V", "short": "Awesome 8V", "class": "Überschwer", "tonnage": 80, "walk": 3, "heat_sinks": 28,
		"image": "res://assets/mechs/awesome.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support", "w_sl"]},
			"MT": {"armor": 30, "rear": 19, "comps": ["gyro", "reactor", "ammo_lrm15", "ammo_lrm15"]},
			"LT": {"armor": 24, "rear": 10, "comps": ["w_ll", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink"]},
			"RT": {"armor": 24, "rear": 10, "comps": ["w_lrm15", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink", "heat_sink"]},
			"LA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "heat_sink", "heat_sink"]},
			"RA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc"]},
			"LB": {"armor": 33, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 33, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"warhammer6l": {
		"name": "Warhammer WHM-6L", "short": "Warhammer 6L", "class": "Schwer", "tonnage": 70, "walk": 4, "heat_sinks": 18,
		"image": "res://assets/mechs/warhammer6l.png",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support", "heat_sink"]},
			"MT": {"armor": 22, "rear": 9, "comps": ["gyro", "reactor", "heat_sink", "heat_sink"]},
			"LT": {"armor": 17, "rear": 8, "comps": ["w_ml", "w_sl", "w_flamer"]},
			"RT": {"armor": 17, "rear": 8, "comps": ["w_ml", "w_sl", "w_flamer", "w_srm6", "ammo_srm6"]},
			"LA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc"]},
			"RA": {"armor": 20, "comps": ["shoulder", "upper_arm", "lower_arm", "w_ppc"]},
			"LB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 15, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"griffin1e": {
		"name": "Griffin „Sparky“ GRF-1E", "short": "Sparky", "class": "Mittel", "tonnage": 55, "walk": 5, "heat_sinks": 13,
		"image": "res://assets/mechs/griffin1e.png", "year": 3035,
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support", "heat_sink"]},
			"MT": {"armor": 24, "rear": 7, "comps": ["gyro", "reactor", "jump_jet", "heat_sink"]},
			"LT": {"armor": 20, "rear": 6, "comps": ["jump_jet", "jump_jet", "w_ml"]},
			"RT": {"armor": 20, "rear": 6, "comps": ["jump_jet", "jump_jet", "w_ml"]},
			"LA": {"armor": 18, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml", "w_ml"]},
			"RA": {"armor": 18, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ppc", "w_ml"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"nova": {
		"name": "Nova Prime", "short": "Nova", "class": "Mittel", "tonnage": 50, "walk": 5, "heat_sinks": 36,
		"clan": true, "power": 95, "image": "res://assets/mechs/nova.png",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 23, "rear": 8, "comps": ["gyro", "reactor", "jump_jet"]},
			"LT": {"armor": 16, "rear": 8, "comps": ["double_sink", "double_sink", "double_sink"]},
			"RT": {"armor": 16, "rear": 8, "comps": ["double_sink", "double_sink", "double_sink"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "double_sink", "w_cl_erm", "w_cl_erm", "w_cl_erm", "w_cl_erm", "w_cl_erm", "w_cl_erm"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "double_sink", "w_cl_erm", "w_cl_erm", "w_cl_erm", "w_cl_erm", "w_cl_erm", "w_cl_erm"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "jump_jet", "jump_jet"]},
		},
	},
	"timberwolf": {
		"name": "Timber Wolf Prime", "short": "Timber Wolf", "class": "Schwer", "tonnage": 75, "walk": 5, "heat_sinks": 34,
		"clan": true, "power": 130, "image": "res://assets/mechs/timberwolf.png",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 36, "rear": 9, "comps": ["gyro", "reactor", "w_mg"]},
			"LT": {"armor": 25, "rear": 7, "comps": ["w_lrm20_cl", "ammo_lrm20", "w_cl_pulse"]},
			"RT": {"armor": 25, "rear": 7, "comps": ["w_lrm20_cl", "ammo_lrm20", "w_mg", "ammo_mg"]},
			"LA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "double_sink", "w_cl_erl", "w_cl_erm"]},
			"RA": {"armor": 24, "comps": ["shoulder", "upper_arm", "lower_arm", "double_sink", "w_cl_erl", "w_cl_erm"]},
			"LB": {"armor": 32, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 32, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"locustiic": {
		"name": "Locust IIC", "short": "Locust IIC", "class": "Leicht", "tonnage": 25, "walk": 8, "heat_sinks": 20,
		"clan": true, "power": 55, "image": "res://assets/mechs/locustiic.png",
		"zones": {
			"KO": {"armor": 8, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 10, "rear": 2, "comps": ["gyro", "reactor", "w_cl_pulse"]},
			"LT": {"armor": 8, "rear": 2, "comps": ["heat_sink", "heat_sink"]},
			"RT": {"armor": 8, "rear": 2, "comps": ["heat_sink", "heat_sink"]},
			"LA": {"armor": 8, "comps": ["shoulder", "upper_arm", "w_cl_er", "w_cl_er", "w_cl_er", "w_cl_er"]},
			"RA": {"armor": 8, "comps": ["shoulder", "upper_arm", "w_cl_er", "w_cl_er", "w_cl_er", "w_cl_er"]},
			"LB": {"armor": 10, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
			"RB": {"armor": 10, "comps": ["hip", "upper_leg", "lower_leg", "foot"]},
		},
	},
	"catapultk2": {
		"name": "Catapult CPLT-K2", "short": "Catapult K2", "class": "Schwer", "tonnage": 65, "walk": 4, "heat_sinks": 20,
		"image": "res://assets/mechs/catapult.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support"]},
			"MT": {"armor": 24, "rear": 11, "comps": ["gyro", "reactor", "heat_sink", "ammo_mg"]},
			"LT": {"armor": 20, "rear": 8, "comps": ["heat_sink", "heat_sink", "w_ml", "w_mg"]},
			"RT": {"armor": 20, "rear": 8, "comps": ["heat_sink", "heat_sink", "heat_sink", "w_ml", "w_mg"]},
			"LA": {"armor": 18, "comps": ["shoulder", "upper_arm", "w_ppc"]},
			"RA": {"armor": 18, "comps": ["shoulder", "upper_arm", "w_ppc"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	"hunchback4sp": {
		"name": "Hunchback HBK-4SP", "short": "Hunchback 4SP", "class": "Mittel", "tonnage": 50, "walk": 4, "heat_sinks": 19,
		"image": "res://assets/mechs/hunchback4sp.png",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support", "w_sl"]},
			"MT": {"armor": 26, "rear": 5, "comps": ["gyro", "reactor", "ammo_srm6", "ammo_srm6"]},
			"LT": {"armor": 20, "rear": 4, "comps": ["heat_sink", "heat_sink", "heat_sink", "heat_sink", "w_srm6"]},
			"RT": {"armor": 20, "rear": 4, "comps": ["heat_sink", "heat_sink", "heat_sink", "w_srm6"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml", "w_ml"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml", "w_ml"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink"]},
		},
	},
	"hunchback4j": {
		"name": "Hunchback HBK-4J", "short": "Hunchback 4J", "class": "Mittel", "tonnage": 50, "walk": 4, "heat_sinks": 14,
		"image": "res://assets/mechs/hunchback.svg",
		"zones": {
			"KO": {"armor": 9, "comps": ["cockpit", "sensors", "life_support", "w_sl"]},
			"MT": {"armor": 26, "rear": 5, "comps": ["gyro", "reactor"]},
			"LT": {"armor": 20, "rear": 4, "comps": ["heat_sink", "heat_sink", "ammo_lrm10", "ammo_lrm10"]},
			"RT": {"armor": 20, "rear": 4, "comps": ["w_lrm10", "w_lrm10", "w_ml", "w_ml", "w_ml"]},
			"LA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"RA": {"armor": 16, "comps": ["shoulder", "upper_arm", "lower_arm", "hand", "w_ml"]},
			"LB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
			"RB": {"armor": 20, "comps": ["hip", "upper_leg", "lower_leg", "foot", "heat_sink", "heat_sink"]},
		},
	},
	# --- Fahrzeuge (seit 1.3.0), Daten aus MegaMek (mm-data, vehicles/3039u) ---
	"goblin": {
		"name": "Goblin Kettenpanzer", "short": "Goblin", "class": "Fahrzeug", "tonnage": 45, "vehicle": true,
		"first_act": 1, "motive": "tracked", "walk": 4, "heat_sinks": 10,
		"image": "res://assets/vehicles/goblin.svg",
		"zones": {
			"VO": {"armor": 30, "comps": ["w_mg"]},
			"LS": {"armor": 24, "comps": []},
			"RS": {"armor": 24, "comps": []},
			"HE": {"armor": 20, "comps": ["ammo_mg_half"]},
			"TU": {"armor": 30, "comps": ["w_ll"]},
		},
	},
	"edgar": {
		"name": "J. Edgar Schwebepanzer", "short": "J. Edgar", "class": "Fahrzeug", "tonnage": 25, "vehicle": true,
		"first_act": 1, "motive": "hover", "walk": 11, "heat_sinks": 10,
		"image": "res://assets/vehicles/edgar.svg",
		"zones": {
			"VO": {"armor": 30, "comps": []},
			"LS": {"armor": 19, "comps": []},
			"RS": {"armor": 19, "comps": []},
			"HE": {"armor": 12, "comps": ["ammo_srm2"]},
			"TU": {"armor": 24, "comps": ["w_ml", "w_srm2", "w_srm2"]},
		},
	},
	"condor": {
		"name": "Condor Schwebepanzer", "short": "Condor", "class": "Fahrzeug", "tonnage": 50, "vehicle": true,
		"first_act": 2, "motive": "hover", "walk": 8, "heat_sinks": 10,
		"image": "res://assets/vehicles/condor.svg",
		"zones": {
			"VO": {"armor": 30, "comps": ["w_mg"]},
			"LS": {"armor": 15, "comps": []},
			"RS": {"armor": 15, "comps": []},
			"HE": {"armor": 14, "comps": ["ammo_ac5", "ammo_mg_half"]},
			"TU": {"armor": 22, "comps": ["w_ac5", "w_ml", "w_ml"]},
		},
	},
	"hetzer10": {
		"name": "Hetzer AK/10 Radpanzer", "short": "Hetzer AK/10", "class": "Fahrzeug", "tonnage": 40, "vehicle": true,
		"first_act": 1, "motive": "wheeled", "walk": 4, "heat_sinks": 10,
		"image": "res://assets/vehicles/hetzer10.svg",
		"zones": {
			"VO": {"armor": 34, "comps": ["w_ac10"]},
			"LS": {"armor": 26, "comps": []},
			"RS": {"armor": 26, "comps": []},
			"HE": {"armor": 26, "comps": ["ammo_ac10", "ammo_ac10", "ammo_ac10", "ammo_ac10", "ammo_ac10"]},
		},
	},
	"pike": {
		"name": "Pike Kettenpanzer", "short": "Pike", "class": "Fahrzeug", "tonnage": 60, "vehicle": true,
		"first_act": 2, "motive": "tracked", "walk": 3, "heat_sinks": 10,
		"image": "res://assets/vehicles/pike.svg",
		"zones": {
			"VO": {"armor": 33, "comps": ["w_srm2", "w_srm2"]},
			"LS": {"armor": 25, "comps": []},
			"RS": {"armor": 25, "comps": []},
			"HE": {"armor": 25, "comps": ["ammo_srm2", "ammo_ac2", "ammo_ac2", "ammo_ac2", "ammo_ac2", "ammo_ac2"]},
			"TU": {"armor": 36, "comps": ["w_ac2", "w_ac2", "w_ac2"]},
		},
	},
	"partisan": {
		"name": "Partisan Kettenpanzer", "short": "Partisan", "class": "Fahrzeug", "tonnage": 80, "vehicle": true,
		"first_act": 2, "motive": "tracked", "walk": 3, "heat_sinks": 10,
		"image": "res://assets/vehicles/partisan.svg",
		"zones": {
			"VO": {"armor": 22, "comps": ["w_mg", "w_mg"]},
			"LS": {"armor": 18, "comps": []},
			"RS": {"armor": 18, "comps": []},
			"HE": {"armor": 16, "comps": ["ammo_mg_half", "ammo_ac5", "ammo_ac5"]},
			"TU": {"armor": 22, "comps": ["w_ac5", "w_ac5", "w_ac5", "w_ac5"]},
		},
	},
	"accarrier": {
		"name": "AK/2-Träger Kettenpanzer", "short": "AK/2-Träger", "class": "Fahrzeug", "tonnage": 60, "vehicle": true,
		"first_act": 2, "motive": "tracked", "walk": 3, "heat_sinks": 10,
		"image": "res://assets/vehicles/accarrier.svg",
		"zones": {
			"VO": {"armor": 12, "comps": ["w_ac2", "w_ac2", "w_ac2", "w_ac2", "w_ac2"]},
			"LS": {"armor": 12, "comps": []},
			"RS": {"armor": 12, "comps": []},
			"HE": {"armor": 12, "comps": ["ammo_ac2", "ammo_ac2", "ammo_ac2", "ammo_ac2"]},
		},
	},
	"patton": {
		"name": "Patton Kettenpanzer", "short": "Patton", "class": "Fahrzeug", "tonnage": 65, "vehicle": true,
		"first_act": 2, "motive": "tracked", "walk": 4, "heat_sinks": 10,
		"image": "res://assets/vehicles/patton.svg",
		"zones": {
			"VO": {"armor": 51, "comps": ["w_sl"]},
			"LS": {"armor": 46, "comps": []},
			"RS": {"armor": 46, "comps": []},
			"HE": {"armor": 38, "comps": ["w_flamer", "ammo_lrm5", "ammo_ac10", "ammo_ac10"]},
			"TU": {"armor": 51, "comps": ["w_lrm5", "w_ac10"]},
		},
	},
	"drillson": {
		"name": "Drillson Schwebepanzer", "short": "Drillson", "class": "Fahrzeug", "tonnage": 50, "vehicle": true,
		"first_act": 2, "motive": "hover", "walk": 9, "heat_sinks": 10,
		"image": "res://assets/vehicles/drillson.svg",
		"zones": {
			"VO": {"armor": 24, "comps": ["w_lrm10", "w_mg", "w_mg"]},
			"LS": {"armor": 19, "comps": []},
			"RS": {"armor": 19, "comps": []},
			"HE": {"armor": 18, "comps": ["ammo_srm2", "ammo_lrm10", "ammo_mg_half"]},
			"TU": {"armor": 24, "comps": ["w_srm2", "w_srm2", "w_ll"]},
		},
	},
	"ontos": {
		"name": "Ontos Kettenpanzer", "short": "Ontos", "class": "Fahrzeug", "tonnage": 95, "vehicle": true,
		"first_act": 3, "motive": "tracked", "walk": 3, "heat_sinks": 10,
		"image": "res://assets/vehicles/ontos.svg",
		"zones": {
			"VO": {"armor": 28, "comps": []},
			"LS": {"armor": 24, "comps": []},
			"RS": {"armor": 24, "comps": []},
			"HE": {"armor": 24, "comps": ["ammo_lrm5"]},
			"TU": {"armor": 28, "comps": ["w_lrm5", "w_lrm5", "w_ml", "w_ml", "w_ml", "w_ml", "w_ml", "w_ml", "w_ml", "w_ml"]},
		},
	},
	"lrmcarrier": {
		"name": "LSR-Träger Kettenpanzer", "short": "LSR-Träger", "class": "Fahrzeug", "tonnage": 60, "vehicle": true,
		"first_act": 3, "motive": "tracked", "walk": 3, "heat_sinks": 10,
		"image": "res://assets/vehicles/lrmcarrier.svg",
		"zones": {
			"VO": {"armor": 12, "comps": ["w_lrm20", "w_lrm20", "w_lrm20"]},
			"LS": {"armor": 12, "comps": []},
			"RS": {"armor": 12, "comps": []},
			"HE": {"armor": 12, "comps": ["ammo_lrm20", "ammo_lrm20", "ammo_lrm20", "ammo_lrm20"]},
		},
	},
	"laserharasser": {
		"name": "Harasser Laser Schwebepanzer", "short": "Harasser Laser", "class": "Fahrzeug", "tonnage": 25, "vehicle": true,
		"first_act": 1, "motive": "hover", "walk": 10, "heat_sinks": 10,
		"image": "res://assets/vehicles/laserharasser.svg",
		"zones": {
			"VO": {"armor": 5, "comps": []},
			"LS": {"armor": 5, "comps": []},
			"RS": {"armor": 5, "comps": []},
			"HE": {"armor": 4, "comps": []},
			"TU": {"armor": 5, "comps": ["w_ml", "w_ml"]},
		},
	},
	"hetzer": {
		"name": "Hetzer Sturmgeschütz", "short": "Hetzer", "class": "Fahrzeug", "tonnage": 40, "vehicle": true,
		"motive": "wheeled", "walk": 4, "heat_sinks": 10,
		"image": "res://assets/vehicles/hetzer.svg",
		"zones": {
			"VO": {"armor": 30, "comps": ["w_ac20"]},
			"LS": {"armor": 22, "comps": []},
			"RS": {"armor": 22, "comps": []},
			"HE": {"armor": 22, "comps": ["ammo_ac20", "ammo_ac20", "ammo_ac20", "ammo_ac20"]},
		},
	},
	"rommel": {
		"name": "Rommel Panzer", "short": "Rommel", "class": "Fahrzeug", "tonnage": 65, "vehicle": true,
		"first_act": 2, "motive": "tracked", "walk": 4, "heat_sinks": 10,
		"image": "res://assets/vehicles/rommel.svg",
		"zones": {
			"VO": {"armor": 38, "comps": ["w_sl"]},
			"LS": {"armor": 38, "comps": []},
			"RS": {"armor": 38, "comps": []},
			"HE": {"armor": 24, "comps": ["ammo_lrm5", "ammo_ac20", "ammo_ac20", "ammo_ac20", "ammo_ac20"]},
			"TU": {"armor": 38, "comps": ["w_lrm5", "w_ac20"]},
		},
	},
	"hunter": {
		"name": "Hunter Leichter Unterstützungspanzer", "short": "Hunter", "class": "Fahrzeug", "tonnage": 35, "vehicle": true,
		"motive": "tracked", "walk": 5, "heat_sinks": 10,
		"image": "res://assets/vehicles/hunter.svg",
		"zones": {
			"VO": {"armor": 32, "comps": ["w_lrm20"]},
			"LS": {"armor": 24, "comps": []},
			"RS": {"armor": 24, "comps": []},
			"HE": {"armor": 16, "comps": ["w_flamer", "ammo_lrm20", "ammo_lrm20"]},
		},
	},
	"scorpion_ml": {
		"name": "Scorpion Laserpanzer", "short": "Scorpion ML", "class": "Fahrzeug", "tonnage": 25, "vehicle": true,
		"motive": "tracked", "walk": 4, "heat_sinks": 10,
		"image": "res://assets/vehicles/scorpion.svg",
		"zones": {
			"VO": {"armor": 16, "comps": []},
			"LS": {"armor": 11, "comps": []},
			"RS": {"armor": 11, "comps": []},
			"HE": {"armor": 10, "comps": ["ammo_mg_half"]},
			"TU": {"armor": 16, "comps": ["w_mg", "w_ml", "w_ml"]},
		},
	},
	"scorpion": {
		"name": "Scorpion Leichter Panzer", "short": "Scorpion", "class": "Fahrzeug", "tonnage": 25, "vehicle": true,
		"motive": "tracked", "walk": 4, "heat_sinks": 10,
		"image": "res://assets/vehicles/scorpion.svg",
		"zones": {
			"VO": {"armor": 16, "comps": []},
			"LS": {"armor": 11, "comps": []},
			"RS": {"armor": 11, "comps": []},
			"HE": {"armor": 10, "comps": ["ammo_mg_half", "ammo_ac5"]},
			"TU": {"armor": 16, "comps": ["w_mg", "w_ac5"]},
		},
	},
	"galleon": {
		"name": "Galleon Leichter Panzer", "short": "Galleon", "class": "Fahrzeug", "tonnage": 30, "vehicle": true,
		"motive": "tracked", "walk": 6, "heat_sinks": 10,
		"image": "res://assets/vehicles/galleon.svg",
		"zones": {
			"VO": {"armor": 11, "comps": []},
			"LS": {"armor": 10, "comps": ["w_sl"]},
			"RS": {"armor": 10, "comps": ["w_sl"]},
			"HE": {"armor": 11, "comps": []},
			"TU": {"armor": 14, "comps": ["w_ml"]},
		},
	},
	"striker": {
		"name": "Striker Leichter Panzer", "short": "Striker", "class": "Fahrzeug", "tonnage": 35, "vehicle": true,
		"motive": "wheeled", "walk": 5, "heat_sinks": 10,
		"image": "res://assets/vehicles/striker.svg",
		"zones": {
			"VO": {"armor": 24, "comps": []},
			"LS": {"armor": 20, "comps": []},
			"RS": {"armor": 20, "comps": []},
			"HE": {"armor": 18, "comps": ["ammo_srm6", "ammo_srm6", "ammo_lrm10"]},
			"TU": {"armor": 22, "comps": ["w_lrm10", "w_srm6"]},
		},
	},
	"epona": {
		"name": "Epona Prime", "short": "Epona", "class": "Fahrzeug", "tonnage": 50, "vehicle": true,
		"clan": true, "motive": "hover", "walk": 9, "heat_sinks": 16, "power": 62,
		"image": "res://assets/vehicles/epona.svg",
		"zones": {
			"VO": {"armor": 21, "comps": []},
			"LS": {"armor": 20, "comps": []},
			"RS": {"armor": 20, "comps": []},
			"HE": {"armor": 18, "comps": ["ammo_srm4"]},
			"TU": {"armor": 17, "comps": ["w_cl_pulse", "w_cl_pulse", "w_cl_pulse", "w_cl_pulse", "w_srm4"]},
		},
	},
	"harasser": {
		"name": "Harasser Raketenplattform", "short": "Harasser", "class": "Fahrzeug", "tonnage": 25, "vehicle": true,
		"motive": "hover", "walk": 10, "heat_sinks": 10,
		"image": "res://assets/vehicles/pegasus.svg",
		"zones": {
			"VO": {"armor": 5, "comps": []},
			"LS": {"armor": 5, "comps": []},
			"RS": {"armor": 5, "comps": []},
			"HE": {"armor": 4, "comps": ["ammo_srm6", "ammo_srm6"]},
			"TU": {"armor": 5, "comps": ["w_srm6", "w_srm6"]},
		},
	},
	"pegasus": {
		"name": "Pegasus Schwebepanzer", "short": "Pegasus", "class": "Fahrzeug", "tonnage": 35, "vehicle": true,
		"motive": "hover", "walk": 8, "heat_sinks": 10,
		"image": "res://assets/vehicles/pegasus.svg",
		"zones": {
			"VO": {"armor": 26, "comps": ["w_ml"]},
			"LS": {"armor": 19, "comps": []},
			"RS": {"armor": 19, "comps": []},
			"HE": {"armor": 19, "comps": ["ammo_srm6"]},
			"TU": {"armor": 21, "comps": ["w_srm6", "w_srm6"]},
		},
	},
	"saladin": {
		"name": "Saladin Schwebepanzer", "short": "Saladin", "class": "Fahrzeug", "tonnage": 35, "vehicle": true,
		"motive": "hover", "walk": 8, "heat_sinks": 10,
		"image": "res://assets/vehicles/saladin.svg",
		"zones": {
			"VO": {"armor": 17, "comps": ["w_ac20"]},
			"LS": {"armor": 5, "comps": []},
			"RS": {"armor": 5, "comps": []},
			"HE": {"armor": 5, "comps": ["ammo_ac20", "ammo_ac20", "ammo_ac20"]},
		},
	},
	"vedette2": {
		"name": "Vedette AK/2", "short": "Vedette 2", "class": "Fahrzeug", "tonnage": 50, "vehicle": true,
		"motive": "tracked", "walk": 5, "heat_sinks": 10,
		"image": "res://assets/vehicles/vedette.svg",
		"zones": {
			"VO": {"armor": 20, "comps": ["w_mg"]},
			"LS": {"armor": 18, "comps": []},
			"RS": {"armor": 18, "comps": []},
			"HE": {"armor": 20, "comps": ["ammo_mg", "ammo_ac2", "ammo_srm2"]},
			"TU": {"armor": 20, "comps": ["w_ac2", "w_srm2"]},
		},
	},
	"vedette": {
		"name": "Vedette Mittelschwerer Panzer", "short": "Vedette", "class": "Fahrzeug", "tonnage": 50, "vehicle": true,
		"motive": "tracked", "walk": 5, "heat_sinks": 10,
		"image": "res://assets/vehicles/vedette.svg",
		"zones": {
			"VO": {"armor": 20, "comps": ["w_mg"]},
			"LS": {"armor": 18, "comps": []},
			"RS": {"armor": 18, "comps": []},
			"HE": {"armor": 20, "comps": ["ammo_mg", "ammo_ac5"]},
			"TU": {"armor": 20, "comps": ["w_ac5"]},
		},
	},
	"bulldog": {
		"name": "Bulldog Mittelschwerer Panzer", "short": "Bulldog", "class": "Fahrzeug", "tonnage": 60, "vehicle": true,
		"motive": "tracked", "walk": 4, "heat_sinks": 10,
		"image": "res://assets/vehicles/bulldog.svg",
		"zones": {
			"VO": {"armor": 24, "comps": ["w_mg"]},
			"LS": {"armor": 20, "comps": []},
			"RS": {"armor": 20, "comps": []},
			"HE": {"armor": 20, "comps": ["ammo_srm4", "ammo_srm4", "ammo_mg_half"]},
			"TU": {"armor": 20, "comps": ["w_srm4", "w_srm4", "w_ll"]},
		},
	},
	"manticore": {
		"name": "Manticore Schwerer Panzer", "short": "Manticore", "class": "Fahrzeug", "tonnage": 60, "vehicle": true,
		"motive": "tracked", "walk": 4, "heat_sinks": 10,
		"image": "res://assets/vehicles/manticore.svg",
		"zones": {
			"VO": {"armor": 42, "comps": ["w_ml"]},
			"LS": {"armor": 33, "comps": []},
			"RS": {"armor": 33, "comps": []},
			"HE": {"armor": 26, "comps": ["ammo_lrm10", "ammo_srm6"]},
			"TU": {"armor": 42, "comps": ["w_lrm10", "w_srm6", "w_ppc"]},
		},
	},
	"demolisher": {
		"name": "Demolisher Schwerer Panzer", "short": "Demolisher", "class": "Fahrzeug", "tonnage": 80, "vehicle": true,
		"motive": "tracked", "walk": 3, "heat_sinks": 10,
		"image": "res://assets/vehicles/demolisher.svg",
		"zones": {
			"VO": {"armor": 40, "comps": []},
			"LS": {"armor": 30, "comps": []},
			"RS": {"armor": 30, "comps": []},
			"HE": {"armor": 20, "comps": ["ammo_ac20", "ammo_ac20", "ammo_ac20", "ammo_ac20"]},
			"TU": {"armor": 40, "comps": ["w_ac20", "w_ac20"]},
		},
	},
	# --- Seit 3.0.0: VTOL (MegaMek, TRO 3039) und Infanterie (Total Warfare, Standardzüge) -----------
	"ferret": {
		"name": "Ferret Aufklärungs-VTOL", "short": "Ferret", "class": "VTOL", "tonnage": 5, "vehicle": true,
		"motive": "vtol", "walk": 15, "heat_sinks": 0, "power": 8,
		"image": "res://assets/vehicles/ferret.svg",
		"zones": {
			"VO": {"armor": 2, "comps": ["w_mg"]},
			"LS": {"armor": 1, "comps": []},
			"RS": {"armor": 1, "comps": []},
			"HE": {"armor": 2, "comps": ["ammo_mg_half"]},
			"RO": {"armor": 2, "comps": []},
		},
	},
	"warrior": {
		"name": "Warrior H-7 Kampfhubschrauber", "short": "Warrior", "class": "VTOL", "tonnage": 21, "vehicle": true,
		"motive": "vtol", "walk": 9, "heat_sinks": 0, "power": 26,
		"image": "res://assets/vehicles/warrior.svg",
		"zones": {
			"VO": {"armor": 6, "comps": ["w_srm4", "w_ac2"]},
			"LS": {"armor": 5, "comps": []},
			"RS": {"armor": 5, "comps": []},
			"HE": {"armor": 6, "comps": ["ammo_srm4", "ammo_ac2"]},
			"RO": {"armor": 2, "comps": []},
		},
	},
	"inf_motor_laser": {
		"name": "Motorisierter Laserzug", "short": "Mot. Laser", "class": "Infanterie", "tonnage": 6, "vehicle": true,
		"infantry": true, "motive": "motorized", "walk": 3, "heat_sinks": 0, "power": 22,
		"image": "res://assets/vehicles/inf_laser.svg",
		"zones": {"TR": {"armor": 0, "troopers": 28, "comps": ["w_inf_laser"]}},
	},
	"inf_motor_mg": {
		"name": "Motorisierter MG-Zug", "short": "Mot. MG", "class": "Infanterie", "tonnage": 6, "vehicle": true,
		"infantry": true, "motive": "motorized", "walk": 3, "heat_sinks": 0, "power": 21,
		"image": "res://assets/vehicles/inf_rifle.svg",
		"zones": {"TR": {"armor": 0, "troopers": 28, "comps": ["w_inf_mg"]}},
	},
	"inf_foot_mg": {
		"name": "Fußzug (MG)", "short": "MG-Zug", "class": "Infanterie", "tonnage": 3, "vehicle": true,
		"infantry": true, "motive": "foot", "walk": 1, "heat_sinks": 0, "power": 17,
		"image": "res://assets/vehicles/inf_rifle.svg",
		"zones": {"TR": {"armor": 0, "troopers": 28, "comps": ["w_inf_mg"]}},
	},
	"inf_foot_srm": {
		"name": "Fußzug (KSR)", "short": "KSR-Fußzug", "class": "Infanterie", "tonnage": 3, "vehicle": true,
		"infantry": true, "motive": "foot", "walk": 1, "heat_sinks": 0, "power": 19,
		"image": "res://assets/vehicles/inf_srm.svg",
		"zones": {"TR": {"armor": 0, "troopers": 24, "comps": ["w_inf_srm"]}},
	},
	"inf_clan_laser": {
		"name": "Clan-Fußtrupp (Lasergewehre)", "short": "C-Laser", "class": "Infanterie", "tonnage": 3, "vehicle": true,
		"clan": true, "infantry": true, "motive": "foot", "walk": 1, "heat_sinks": 0, "power": 17,
		"image": "res://assets/vehicles/inf_clan_laser.svg",
		"zones": {"TR": {"armor": 0, "troopers": 25, "comps": ["w_inf_laser"]}},
	},
	"inf_foot_laser": {
		"name": "Fußzug (Lasergewehre)", "short": "Laserzug", "class": "Infanterie", "tonnage": 3, "vehicle": true,
		"infantry": true, "motive": "foot", "walk": 1, "heat_sinks": 0, "power": 18,
		"image": "res://assets/vehicles/inf_rifle.svg",
		"zones": {"TR": {"armor": 0, "troopers": 28, "comps": ["w_inf_laser"]}},
	},
	"inf_rifle": {
		"name": "Schützenzug (Gewehre)", "short": "Schützen", "class": "Infanterie", "tonnage": 3, "vehicle": true,
		"infantry": true, "motive": "foot", "walk": 1, "heat_sinks": 0, "power": 16,
		"image": "res://assets/vehicles/inf_rifle.svg",
		"zones": {"TR": {"armor": 0, "troopers": 28, "comps": ["w_inf_rifle"]}},
	},
	"inf_jump_mg": {
		"name": "Sprungzug (MG)", "short": "MG-Spr.", "class": "Infanterie", "tonnage": 4, "vehicle": true,
		"infantry": true, "motive": "foot", "walk": 1, "heat_sinks": 0, "power": 18,
		"image": "res://assets/vehicles/inf_laser.svg",
		"zones": {"TR": {"armor": 0, "troopers": 21, "comps": ["w_inf_mg", "jump_jet", "jump_jet", "jump_jet"]}},
	},
	"inf_laser": {
		"name": "Sprungzug (Lasergewehre)", "short": "Sprungzug", "class": "Infanterie", "tonnage": 4, "vehicle": true,
		"infantry": true, "motive": "foot", "walk": 1, "heat_sinks": 0, "power": 16,
		"image": "res://assets/vehicles/inf_laser.svg",
		"zones": {"TR": {"armor": 0, "troopers": 21, "comps": ["w_inf_laser", "jump_jet", "jump_jet", "jump_jet"]}},
	},
	"inf_srm": {
		"name": "Motorisierter KSR-Zug", "short": "KSR-Zug", "class": "Infanterie", "tonnage": 6, "vehicle": true,
		"infantry": true, "motive": "motorized", "walk": 3, "heat_sinks": 0, "power": 22,
		"image": "res://assets/vehicles/inf_srm.svg",
		"zones": {"TR": {"armor": 0, "troopers": 24, "comps": ["w_inf_srm"]}},
	},
}

## Seit 3.0.0: Infanterie (Total Warfare, Infantry Damage Table): Schaden nach Zahl der treffenden Soldaten
## 1–30; er wird in 2er-Gruppen verteilt. Gegen Infanterie: Total Warfare, Non-Infantry Weapon Damage
## Against Infantry (Direktfeuer Schaden ÷ 10, Raketen ÷ 5, MG 2W6, Flammenwerfer 4W6; im Freien doppelt)
const INF_DAMAGE := {
	"mg": [0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13, 14],
	"rifle": [0, 1, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4, 5, 5, 6, 6, 6, 7, 7, 8, 8, 8, 9, 9, 10, 10, 10, 11, 11, 12],
	"laser": [0, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 6, 6, 6, 6, 7, 7, 7, 8, 8, 8, 8],
	"srm": [0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 11, 12, 12, 13, 13, 14, 14],
}
## Ziel fliegt (VTOL): Brettspiel +1, im Spiel doppelt. Sichthöhe eines VTOL über dem Boden.
const VTOL_MOD := 2
const VTOL_SIGHT := 3


static func inf_damage(kind: String, hits: int) -> int:
	if hits <= 0:
		return 0
	var tab: Array = INF_DAMAGE[kind]
	return tab[mini(hits, tab.size()) - 1]

## Auswahl im Menü (für beide Teams), nach Tonnage
## Fahrzeuge (seit 1.3.0), nach Tonnage
const MOTIVE_NAMES := {"tracked": "Kette", "wheeled": "Räder", "hover": "Luftkissen", "vtol": "VTOL", "foot": "zu Fuß",
	"motorized": "motorisiert"}
## Seit 3.0.0: Infanterie und VTOL (eigene Listen, nicht unter den Fahrzeugen der Gegnerwahl)
const VTOL_CHOICES := ["ferret", "warrior"]
const INFANTRY_CHOICES := ["inf_rifle", "inf_laser", "inf_srm", "inf_foot_laser", "inf_foot_srm", "inf_foot_mg", "inf_jump_mg", "inf_motor_mg", "inf_clan_laser", "inf_motor_laser"]

## Seit 3.0.2: generisches Token für Einheiten ohne eigenes Bild
const GENERIC_IMAGE := "res://assets/mechs/_generic.svg"


## Bildpfad einer Einheit: das eigene Bild, wenn es die Datei gibt, sonst das generische Token.
## Ein neues Bild genügt also als Datei assets/mechs/<id>.svg (danach importieren).
static func mech_image(id: String) -> String:
	var path := ""
	if MECHS.has(id):
		path = String(MECHS[id].get("image", ""))
		if path == "" and not MECHS[id].get("vehicle", false):
			path = "res://assets/mechs/%s.svg" % id
	if path != "" and ResourceLoader.exists(path):
		return path
	return GENERIC_IMAGE


const VEHICLE_CHOICES := ["laserharasser", "lrmcarrier", "ontos", "drillson", "patton", "accarrier", "partisan", "pike", "hetzer10", "condor", "edgar", "goblin", "scorpion", "galleon", "striker", "pegasus", "saladin", "vedette", "bulldog", "manticore", "demolisher", "hunter", "rommel", "hetzer", "harasser", "scorpion_ml", "epona", "vedette2"]

const MECH_CHOICES := ["locust", "locust1e", "stinger", "stinger3g", "wasp", "wasp1k", "flea", "hornet", "commando", "commando1b", "mongoose", "urbanmech", "javelin", "javelin10f", "spider", "spider5k", "valkyrie", "falcon", "jenner", "jenner7f",
	"panther", "panther8z", "ostscout", "firestarter", "cicada", "clint", "assassin", "whitworth", "hermes2", "vulcan", "sentinel", "phoenixhawk", "phoenixhawk1k", "vindicator", "blackjack", "hatchetman", "centurion", "centurional", "crab",
	"hunchback", "hunchback4p", "hunchback4h", "enforcer", "trebuchet", "trebuchet5j", "griffin", "griffin1s", "wolverine", "wolverine6k", "wolverine6m", "shadowhawk", "shadowhawk2d", "shadowhawk2k", "kintaro", "dervish", "hoplite", "gladiator", "rifleman", "dragon", "dragon1c", "granddragon", "merlin", "ostsol",
	"quickdraw", "ostroc", "catapult", "catapultc4", "thunderbolt", "thunderbolt5se", "crusader", "crusader3d", "jagermech", "archer", "archer2k", "cataphract", "warhammer", "warhammer6d", "warhammer6k", "grasshopper",
	"marauder", "marauder3d", "orion", "orion1v", "hammerhands", "awesome", "awesome8t", "victor", "victor9a", "zeus", "charger", "charger1l", "strikermech", "battlemaster", "battlemaster1d", "stalker", "stalker3h", "cyclops", "longbow", "banshee", "banshee3q", "kingcrab", "annihilator", "imp", "atlas", "atlasrs",
	"commando1d", "centurionah", "quickdraw5a", "crusader3k", "catapultk2", "hunchback4j", "awesome8v", "locustiic", "wasp1w", "locust1s", "urbanmech60l", "hunchback4sp", "commando3a", "locust1m", "nova", "timberwolf", "warhammer6l", "griffin1e"]
