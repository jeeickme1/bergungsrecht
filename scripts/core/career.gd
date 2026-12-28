class_name Career
extends RefCounted
## Karriere, Akt 1 (Konzept: KARRIERE.md). Reine Spiellogik ohne Oberfläche:
## Pfad, Stationen, Schulden, Hangar, Lager, Bergung, Werkstatt, Markt, Ereignisse, Speicherstand.
## Die Zahlen sind erste Werte (seit 0.7.0, Reparatur und Piloten seit 0.8.0) und werden nach Proberunden angepasst.

const SAVE_PATH := "user://career.json"
## Seit 1.4.0: 11 Stationen und der Boss (Raten nach Begegnung 4, 8 und 12)
const ROWS := 12
## Reihe mit fester Werkstatt mitten im Akt (Index, Reihe 5)
const WORKSHOP_ROW := 4
const BOSS_ROW := ROWS - 1
## Garantierter Werkstattstopp direkt vor jedem Finale.
const MARKET_ROW := BOSS_ROW - 1
## Mindestzahl Kämpfe auf jedem Weg (ohne den Start)
const MIN_FIGHTS := 5

# --- Geld -----------------------------------------------------------------
const START_DEBT := 300000
const RATE_EVERY := 4
const INTEREST := 0.05
const PRINCIPAL := 25000
const CREDITOR_LIMIT := 5000
const CREDITOR_PAYMENT := 20000

## Reparatur je Punkt: ohne Schrott wird das Material gekauft, mit Schrott zahlt man nur die Arbeit
const PRICE_ARMOR := 500
const PRICE_STRUCTURE := 1200
const LABOUR_ARMOR := 100
const LABOUR_STRUCTURE := 300
## Schrott: Punkte je Tonne im Lager, Kauf- und Verkaufspreise am Schwarzmarkt
const ARMOR_PER_TON := 16
const STRUCTURE_PER_TON := 10
const SCRAP_PACK := {"armor": [16, 5000], "structure": [10, 8000]}
const SCRAP_SELL := {"armor": 150, "structure": 300}
## Anteil, der sich aus einem besiegten Mech als Schrott bergen lässt
const SCRAP_ARMOR_SHARE := 0.5
const SCRAP_STRUCTURE_SHARE := 0.4
## Seit 3.12.0: Ersatzteile aus der Bergung: je zerstörter Zone und je kaputtem Bauteil 1, höchstens so viele je Mech
const SALVAGE_SPARES_MAX := 4
## Seit 3.12.0: zerstörte Zone unterwegs sofort neu aufbauen: 1 Ersatzteil je so viele Strukturpunkte
const ZONE_NOW_SPARE_PTS := 4
## Seit 3.12.0: ein erfülltes Bonusziel bringt Ersatzteile
const BONUS_SPARES := 2
const PRICE_REST := 5000
const PRICE_REMOVE_CARD := 10000
const PRICE_REMOVE_JAM := 8000
const PRICE_AMMO_BIN := 3000
const PRICE_JUNK_AMMO := 1000
const PRICE_CARD := 15000
const PRICE_SPARES := 6000
const PRICE_HATCHET: int = Defs.AXES.hatchet.price
const SPARE_VALUE := 2500
const CHEAP_FACTOR := 0.4
## Feldreparatur auf dem Pfad-Bildschirm: Panzerung und Struktur je Zone, doppelter Preis,
## Struktur nur mit Strukturschrott, keine Komponenten und keine zerstörten Zonen
const FIELD_FACTOR := 2
const MECH_SALE_PER_TON := 4000
## Lager: Startgröße, Ausbau in Stufen (Werkstatt und Schwarzmarkt)
const STORAGE_BASE := 75.0
const STORAGE_STEP := 25.0
const STORAGE_PRICES := [15000, 25000, 40000, 55000, 75000, 100000]
## Munitionsvorrat je Typ: [Name, Einheiten je Tonne, Preis je Tonne]. Raketen zählen einzeln
## (alle LSR teilen sich einen Typ, alle KSR einen), Autokanonen je Kaliber, MG in Schuss.
const AMMO_TYPES := {
	"lrm": ["LSR-Raketen", 120, 3000], "srm": ["KSR-Raketen", 100, 3000],
	"ac2": ["AK/2-Granaten", 45, 3000], "ac5": ["AK/5-Granaten", 20, 3000], "ac10": ["AK/10-Granaten", 10, 3000], "ac20": ["AK/20-Granaten", 5, 3000],
	"mg": ["MG-Munition", 200, 1500],
}
## Aufträge unterwegs: Dauer in Begegnungen; Arbeitslohn für Bauteile als Anteil des Werkstattpreises
## Je Bergungsteil mehr oder weniger im Vertrag ändert sich die Barzahlung um so viel
## Geld je Bergungsteil, auf das man verzichtet: Anteil am geschätzten Wert eines Teils (seit 0.10.0)
const SALVAGE_TRADE_SHARE := 0.6
const JOB_ZONE := 2
const JOB_COMP := 1
## Arbeitslohn eines Auftrags unterwegs: ein Viertel des Ersatzpreises (Hotfix 1.4.1, wie vor 1.4.0)
const JOB_LABOUR := 0.25
## Werkstatt: Liegt das Teil schon vor, zahlt man nur die Arbeit, die Hälfte des Ersatzpreises (seit 1.4.0)
const PART_LABOUR := 0.5
## Gliedmaßen (seit 1.4.0): Arme und Beine aus der Bergung, Gewicht als Anteil der Mech-Tonnage
const LIMB_ZONES := ["LA", "RA", "LB", "RB"]
const LIMB_TONS := {"A": 0.05, "B": 0.08}
const ACTUATORS := ["shoulder", "upper_arm", "lower_arm", "hand", "hip", "upper_leg", "lower_leg", "foot"]
## Diese Bauteile gibt es nur in der Werkstatt
const WORKSHOP_ONLY := ["reactor", "gyro", "cockpit", "sensors", "life_support"]

## Komponenten: [Gewicht in t, Verkaufswert am Schwarzmarkt, Reparatur/Ersatz in der Werkstatt]
const PARTS := {
	"w_funke": [1.0, 9000, 5500],
	"w_bogen": [1.0, 9000, 5500],
	"w_horizont": [1.0, 9000, 5500],
	"w_brand": [1.0, 9000, 5500],
	"w_sehne": [1.0, 9000, 5500],
	"w_fokus": [1.0, 9000, 5500],
	"w_adler": [1.0, 9000, 5500],
	"hatchet_light": [2.0, 4500, 4000], "hatchet_heavy": [4.0, 9000, 7000],
	"w_glut": [1.0, 9000, 5500], "w_frost": [5.0, 19000, 13000], "w_donner": [7.0, 30000, 21000],
	"w_cl_erm": [1.0, 15000, 11500], "w_cl_erl": [4.0, 30000, 24000],
	"w_lrm20_cl": [5.0, 33000, 26000], "double_sink": [1.0, 7000, 5000],
	"w_cl_er": [0.5, 8000, 6500], "w_cl_pulse": [2.0, 18000, 14000],
	"w_sl": [0.5, 2000, 1500], "w_ml": [1.0, 5000, 4000], "w_ll": [5.0, 12000, 10000],
	"w_ppc": [7.0, 20000, 16000], "w_ac5": [8.0, 12000, 10000], "w_ac2": [6.0, 10000, 8000], "w_ac10": [12.0, 18000, 15000],
	"w_ac20": [14.0, 25000, 20000], "w_mg": [0.5, 1000, 800], "w_srm2": [1.0, 2000, 1500],
	"w_srm4": [2.0, 6000, 5000], "w_srm6": [3.0, 8000, 6000], "w_lrm10": [5.0, 10000, 8000],
	"w_lrm5": [2.0, 5000, 4000], "w_lrm15": [7.0, 15000, 12000], "w_lrm20": [10.0, 22000, 18000],
	"w_flamer": [1.0, 3000, 2500], "hatchet": [3.0, 6000, 5000],
	"heat_sink": [1.0, 2000, 2000], "jump_jet": [0.5, 2000, 2000],
	"cockpit": [0.0, 0, 15000], "sensors": [0.0, 0, 8000], "life_support": [0.0, 0, 6000],
	"reactor": [0.0, 0, 30000], "gyro": [0.0, 0, 15000],
	"shoulder": [0.0, 0, 4000], "upper_arm": [0.0, 0, 2500], "lower_arm": [0.0, 0, 2500], "hand": [0.0, 0, 1500],
	"hip": [0.0, 0, 5000], "upper_leg": [0.0, 0, 3000], "lower_leg": [0.0, 0, 3000], "foot": [0.0, 0, 2000],
}
const AMMO_PART := [1.0, 1500, 0]

# --- Piloten --------------------------------------------------------------
## [Name, Schütze, Steuern] in W20-Punkten (seit 0.9.0; der Wert kommt direkt in den Zielwert)
## Pilotenstufen in W20-Punkten (seit 0.10.0: 2 × Brettspielwert − 5): Grün 5/6, Regulär 4/5, Veteran 3/4 im Brettspiel
const PILOT := {"green": ["Grün", 5, 7], "regular": ["Regulär", 3, 5], "veteran": ["Veteran", 1, 3]}
## Erfahrung: KILL_XP je besiegtem Mech, Sonder-XP aus Ereignissen. Jede Verbesserung senkt den Wert um 1 (5 %)
## und kostet mehr als die vorige: Schütze n-te Verbesserung n XP (zusammen 1, 3, 6, 10 …),
## Steuern günstiger max(1, n − 1) XP (1, 1, 2, 3 …).
const PILOT_START := {"gunnery": 4, "piloting": 5}
## Seit 3.12.0: Initiative gegnerischer Piloten nach Stufe
const ENEMY_INIT := {"green": 0, "regular": 0, "veteran": 1}
const SKILL_MIN := -3
const KILL_XP := 2
const SKILL_NAMES := {"gunnery": "Schütze", "piloting": "Steuern", "tactics": "Taktik", "initiative": "Initiative"}
## Seit 3.12.0: Initiative je Pilot 0–3, höher ist besser; kostet 2, 3, 4 XP
const INIT_MAX := 3
## Taktik (seit 1.2.0): Start 0, höher ist besser, kostet wie Steuern
const TACTICS_MAX := 5

# --- Herkunft (Fragen beim Start) -------------------------------------------
## Die Herkunft bringt einen kleinen Vorteil. Maras Mech (der Startmech) wird seit 2.1.0 vorher gewählt:
## drei zufällige Angebote aus allen Mechs mit 40–45 t (START_TONS), einstellbar (CareerConfig start_mech).
## Ohne Wahl (Tests, alte Spielstände) bleibt es der Phoenix Hawk.
const START_MECH := "phoenixhawk"
const START_TONS := [40, 45]
const START_OFFERS := 3
## Ausgleich für einen 40-t-Startmech (seit 2.1.0): Geld oder Material
const START_COMP_MONEY := 10000
const START_COMP_SPARES := 3
const START_CREDIT := 5000
const START_COMP := {
	"geld": {"name": "Maras Notgroschen", "text": "+₡ 10.000"},
	"material": {"name": "Maras Werkzeugkiste", "text": "+3 Ersatzteile und 5.000 ₡ Guthaben für Panzerung, Struktur oder passende Munition"},
}
## Symbol für ein Bergungsteil (seit 1.4.2)
const PICK := "◆"
## Seit 1.4.0: Maras Werkstattvorräte zum Start (Panzerungsschrott, Strukturteile, Ersatzteile, Munition in Tonnen je Typ)
const START_SUPPLIES := {"armor": 40, "structure": 10, "spares": 6, "ammo_tons": 1.0}
const ORIGIN_ORDER := ["techniker", "adel", "bauer", "miliz"]
const ORIGINS := {
	"techniker": {"name": "Maras Techniker", "bonus": "+3 Ersatzteile und 8 Panzerpunkte",
		"text": "Waisenkind vom Raumhafen. Mara hat dich aufgenommen, seitdem wartest du ihren alten {mech}.",
		"intro": "Du bist Techniker im Voss-Wachdienst, einer Truppe mit genau einem Mech: Maras altem {mech}, den du seit Jahren wartest."},
	"adel": {"name": "Spross eines verarmten Adelshauses", "bonus": "+₡ 10.000 aus dem Familienschmuck",
		"text": "Deiner Familie blieb nur ein alter {mech}. Ihr habt ihn dem Voss-Wachdienst überlassen, damit Mara dich darauf ausbildet.",
		"intro": "Deine Familie hat dem Voss-Wachdienst ihren letzten {mech} überlassen. Mara fährt ihn und bildet dich darauf aus."},
	"bauer": {"name": "Agro-Mech-Fahrer von den Feldern", "bonus": "+16 Panzerpunkte und 5 Strukturteile",
		"text": "Du hast schon als Kind Erntemechs gesteuert. Der Wachdienst kaufte der Miliz einen ausgemusterten {mech} ab, du hältst ihn am Laufen.",
		"intro": "Du bist Fahrer und Schrauber im Voss-Wachdienst. Mara fährt einen ausgemusterten {mech} der Planetenmiliz, den du am Laufen hältst."},
	"miliz": {"name": "Deserteur der Planetenmiliz", "bonus": "Start mit 2 XP",
		"text": "Du bist mit einem {mech} aus der Miliz geflohen. Mara hat dich versteckt und den Mech in ihren Wachdienst übernommen.",
		"intro": "Mara hat dich nach deiner Flucht aus der Miliz versteckt. Deinen {mech} fährt sie, bis du so weit bist."},
	# Seit 3.5.0: über die Ehrenhalle freizuschalten
	"soeldner": {"name": "Söldnerkind", "bonus": "Taktik +1", "unlock": "soeldner",
		"text": "Du bist zwischen Landungsschiffen aufgewachsen. Als die Truppe deiner Eltern zerbrach, nahm Mara dich und ihren {mech} auf.",
		"intro": "Du kennst das Söldnergeschäft von klein auf. Im Voss-Wachdienst fährt Mara den {mech}, du liest für sie die Lage."},
	"garde": {"name": "Techniker der Hausgarde", "bonus": "Ein Techniker kommt mit (Lohn wie üblich)", "unlock": "garde",
		"text": "Du hast in der Hausgarde Mechs gewartet. Als die Garde aufgelöst wurde, gingen du, ein Kollege und ein alter {mech} zu Mara.",
		"intro": "Du und dein alter Kollege aus der Hausgarde haltet den {mech} des Voss-Wachdiensts in Schuss. Mara fährt ihn."},
}
## Zweite Frage: was Mara dir beigebracht hat
const TRAINING_ORDER := ["zielen", "steuern", "taktik", "schrauben"]
const TRAININGS := {
	"zielen": {"name": "Ruhig zielen", "text": "„Erst zielen, dann denken.“", "bonus": "Schütze 3 statt 4"},
	"steuern": {"name": "Die Maschine fühlen", "text": "„Ein Mech fällt nicht, wenn du ihn nicht lässt.“", "bonus": "Steuern 4 statt 5"},
	# seit 2.0.0: der dritte Pilotenwert in der Charakterwahl
	"taktik": {"name": "Die Lage lesen", "text": "„Wer zuerst denkt, schießt zuletzt – und trifft.“",
		"bonus": "Taktik 1 statt 0: +1 auf jede Zahl deiner Aktionskarten"},
	"schrauben": {"name": "Selbst schrauben", "text": "„Wer seinen Mech nicht reparieren kann, verliert ihn.“",
		"bonus": "+3 Ersatzteile, +10 Strukturteile"},
}

# --- Stationen ------------------------------------------------------------
const TYPE_NAMES := {"start": "Kontrakt", "contract": "Kontrakt", "elite": "Elite-Kontrakt", "event": "Ereignis",
	"random": "Zufallsbegegnung", "workshop": "Werkstatt", "market": "Mechmarkt", "mechmarket": "Mechmarkt", "boss": "Boss"}
const TYPE_ICONS := {"start": "⚔", "contract": "⚔", "elite": "☠", "event": "!", "random": "?", "workshop": "🔧",
	"market": "⚙", "mechmarket": "⚙", "boss": "♛"}
const FIGHTS := ["start", "contract", "elite", "boss"]

const CLIENTS := ["Bauerngenossenschaft Hesper", "Hafenverwaltung", "Siloverband Nord", "Händlergilde Kessin",
	"Bürgermiliz Talgrund", "Minenkonsortium Ostgrat", "Familie Arvela"]
const CONTRACT_TITLES := ["Konvoi-Räuber stellen", "Gehöft verteidigen", "Pumpstation sichern",
	"Plünderer vertreiben", "Funkmast zurückholen", "Brückenkopf säubern", "Saatgutlager schützen"]
## Seit 2.5.0: Sonderaufträge in Kontrakten ab Reihe 2 (Anteil in der Einstellung „missions“)
const MISSIONS := ["assassinate", "recon", "hold"]
const MISSION_TITLES := {
	"assassinate": ["Kopfgeld auf einen Piratenhauptmann", "Den Anführer ausschalten", "Ein Verräter muss weg"],
	"recon": ["Piratenlager auskundschaften", "Funkrelais orten", "Nachschubwege erkunden"],
	"hold": ["Pumpstation halten", "Brückenkopf halten", "Siedlung verteidigen"],
}
## Belohnung im Verhältnis zum normalen Kontrakt; Aufklärung bringt mehr Geld und höchstens 1 Bergungsteil
const MISSION_REWARD := {"assassinate": 1.1, "recon": 1.4, "hold": 1.15}
const RECON_SALVAGE := 1
const HOLD_TURNS := 6
const HOLD_WAVE_TURN := 3
const HOLD_CENTER := Vector2i(7, 9)
const ELITE_TITLES := ["Aschekrähen-Vorposten", "Söldner der Aschekrähen", "Ruks Eintreiber"]

## Gegner nach Stärke der eigenen Lanze (seit 0.11.0): Anteil der Lanzenstärke je Reihe und höchste Tonnage
## Seit 1.4.3 flacher und leichter: Akt I bleibt bei leichten und mittleren Mechs (bis 55 t, Elite bis 65 t),
## schwerere Gegner und größere Gruppen kommen in späteren Akten. Budget je Reihe als Anteil der möglichen Kampfkraft.
const ROW_BUDGET := [0.5, 0.55, 0.6, 0.62, 0.65, 0.68, 0.72, 0.75, 0.78, 0.82, 0.85, 1.15]
const ROW_MAX_TONS := [30, 30, 35, 35, 40, 40, 45, 45, 50, 50, 55, 55]
## Begleiter des Bosses höchstens so schwer
const BOSS_ESCORT_TONS := 50
## Begleiter des Bosses zusammen mindestens dieser Anteil der eigenen (möglichen) Kampfkraft
const BOSS_ESCORT_SHARE := 0.7
## Vorschaden eines Gegners höchstens (seit 1.4.3, vorher 50 %)
const MAX_PREDAMAGE := 0.25
## Diese Mechs kommen als Gegner nicht vor
const ENEMY_EXCLUDE := ["urbanmech"]
## Fahrzeuge (seit 1.3.0): Kampfkraft je Tonne gegenüber einem Mech, Anteil an der Übermacht
const VEHICLE_FACTOR := 0.7
const VEHICLE_COUNT := 0.5
## Chance, dass ein weiterer Gegner im ersten Akt ein Fahrzeug ist
const VEHICLE_SHARE := 0.6
## Ein Wrack (zerstörter Mech) kostet so viele Bergungsteile
const WRECK_PICKS := 3

# --- Lanze, Hangar, Personal (seit 0.11.0) ---------------------------------
const MAX_LANCE := 4
const HANGAR_BASE := 4
const HANGAR_STEP := 2
const HANGAR_PRICES := [15000, 30000, 50000, 82000, 115000]
## Personal: Anwerben einmalig, Lohn mit jeder Rate
const STAFF := {
	"tech": {"name": "Techniker", "hire": 10000, "wage": 4000, "max": 2,
		"text": "Je Techniker: Aufträge unterwegs 1 Begegnung kürzer (mindestens 1), Feldreparatur 25 % billiger."},
	"medic": {"name": "Sanitäterin", "hire": 12000, "wage": 4000, "max": 1,
		"text": "Nach jeder Begegnung heilt jeder Pilot 1 Verletzung. Jede Ausfallzeit nach einer Verletzung ist 1 Begegnung kürzer."},
}
const PILOT_WAGE := 5000
const PILOT_HIRE := {"green": 15000, "regular": 35000}
const PILOT_NAMES := ["Dana Reyes", "Oskar Lind", "Mika Torvald", "Sela Brandt", "Ivo Kern", "Tamsin Holt",
	"Rurik Vey", "Lena Marsh", "Bao Tran", "Feodor Hask", "Noor Aziz", "Kade Sorrell"]
## Der zweite Pilot: der Pirat aus dem Piratenmech des ersten Kampfs
const SECOND_PILOT := "Jory Kast"

const BOSS_CARDS := {
	"coward": ["Feiger Hund", "Hat Ruk Schaden genommen, weicht er aus: Bewegungszuschlag gegen ihn +3, er hält Abstand."],
	"sharpshooter": ["Scharfschütze", "Ruks erste Salve im Kampf: alle seine Zielwerte −3."],
}

# --- Ereignisse -----------------------------------------------------------
const EVENTS := {
	"wounded_pirate": {"title": "Verletzter Pirat", "hint": "Rauch über einem Graben, daneben ein Wrack.",
		"text": "Im Graben neben seinem ausgebrannten Wrack liegt ein verletzter Aschekrähen-Pilot. Er hebt die Hände.",
		"choices": ["Gefangen nehmen (der Boss verliert eine Karte, +1 XP)", "Laufen lassen (er verspricht Hilfe bei der Sabotage)",
			"Wrack ausschlachten (+3 Ersatzteile)"]},
	"smuggler": {"title": "Schmuggler", "hint": "Ein Lastwagen ohne Kennung wartet am Wegrand.",
		"text": "Ein Schmuggler bietet Munition an. Er grinst zu viel.",
		"choices": ["Kaufen: alle Munitionsfächer voll (₡ 15.000)", "Ramsch kaufen: alle Fächer voll (₡ 4.000, dazu „Klemmende Zufuhr“)",
			"Ablehnen"]},
	"convoy": {"title": "Flüchtlingskonvoi", "hint": "Staub auf der Straße nach Süden.",
		"text": "Ein Konvoi aus Bauernfamilien flieht vor den Aschekrähen und bittet um Begleitschutz.",
		"choices": ["Begleiten (vielleicht ein Hinterhalt, danach eine Belohnungskarte und Hilfe beim Boss, +1 XP)", "Wegschicken"]},
	"wreck": {"title": "Altes Wrack", "hint": "Ein verrosteter Riese aus dem Ersten Nachfolgekrieg.",
		"text": "Halb im Boden versunken liegt ein Mech aus dem Ersten Nachfolgekrieg. Vielleicht ist noch etwas zu holen, vielleicht ist er vermint.",
		"choices": ["Durchsuchen (Glückssache)", "Liegen lassen"]},
	"bank": {"title": "Bankbote", "hint": "Ein Gleiter mit dem Wappen der Hafenbank.",
		"text": "Ein Bote der Hafenbank bietet an, die nächste Rate zu stunden. Der Zins steigt dafür dauerhaft.",
		"choices": ["Rate stunden (4 Begegnungen später fällig, Zinsen +2 %)", "Ablehnen"]},
	"maras_grave": {"title": "Maras Grab", "hint": "Der kleine Friedhof am Rand des Raumhafens.",
		"text": "Am Rand des Raumhafens liegt Maras Grab. Jemand hat frische Blumen gebracht. Du erinnerst dich an ihre Stimme im Funk: „Ruhig atmen. Erst zielen, dann denken.“",
		"choices": ["Innehalten („Erinnerung an Mara“ wird zu „Maras Lektion“)", "Weiterfahren"]},
	# Seit 3.0.0: Maras Faden (Akt II)
	"maras_thread": {"title": "Maras Faden", "hint": "Eine Bar am Raumhafen. Jemand fragt nach dem Namen Voss.",
		"text": "Ein alter Lademeister erkennt Maras Mech. Er hat mit ihr gedient, bevor sie nach Hesper ging. Mara hatte Beweise gegen Varga gesammelt; ihre Notizen liegen bei ihm. Er will Geld für die Überfahrt.",
		"choices": ["Notizen kaufen (₡ 10.000): Maras Karte wird stärker", "Zuhören, dann weiterziehen (+1 XP)"]},
}
const RANDOM_EVENTS := ["wounded_pirate", "smuggler", "convoy", "wreck", "bank"]

# --- Zustand --------------------------------------------------------------
var blueprints := {}
var rng := RandomNumberGenerator.new()
## Einstellungen dieser Karriere (seit 2.0.0, CareerConfig): gelten für die ganze Karriere
var cfg: Dictionary = CareerConfig.defaults()
var credits := 20000
var debt := START_DEBT
var interest := INTEREST
var encounters := 0
var rate_due_at := RATE_EVERY
var rows: Array = []        # Array von Arrays mit Stationen (Dictionary)
var position := ""          # id der aktuellen Station ("" = vor dem Start)
var visited: Array = []
## Mechs als Zustand (Mech.to_state), Index 0..; active zeigt auf den aktiven Mech
var hangar: Array = []
var active := 0
var hangar_slots := HANGAR_BASE
## angeworbenes Personal {"tech": Anzahl, "medic": Anzahl}
var staff := {"tech": 0, "medic": 0}
var storage: Array = []     # [{"id": comp_id, "shots": n}]
var spares := 0
var deck: Array = []
## Schrott für Reparaturen: Panzerung nach Art (bisher nur "standard"), Struktur in Punkten
var armor_scrap: Dictionary = {"standard": 0}
var structure_scrap := 0
## Munitionsvorrat im Lager: Typ (AMMO_TYPES) -> Einheiten
var ammo: Dictionary = {}
var storage_tons := STORAGE_BASE
var storage_level := 0
## Laufende Aufträge unterwegs: [{index, zone, kind, comp, done (Begegnung), text}]
var jobs: Array = []
## Herkunft des Piloten (ORIGINS), bestimmt Startwerte
var origin := ""
## Seit 3.5.0: Name der Truppe (Wahl beim Übergang in Akt II) und Freischaltungen der Metaebene für diese Karriere
var unit_name := ""
var meta_bon: Dictionary = {}
## Maras Mech (seit 2.1.0): Angebote beim Start und die Wahl
var start_offers: Array = []
var start_mech := START_MECH
## Piloten: [{name, gunnery, piloting, injuries, xp, xp_total, kills}], Index 0 ist der eigene Pilot
var pilots: Array = []
var injuries: int:
	get:
		return pilots[0]["injuries"] if not pilots.is_empty() else 0
	set(v):
		if not pilots.is_empty():
			pilots[0]["injuries"] = v
var wins := 0
## Seit 3.4.0: Chronik des Laufs (Kämpfe, Schaden, Geld, Gefallene)
var chron: Dictionary = {}
var flags: Dictionary = {}
## Seit 3.9.0: Erzfeinde (siehe Abschnitt „Erzfeinde“)
var rivals: Array = []
## Seit 3.3.0: Ruf pro Partei ("hesper", "varga", "rebel"), −3 bis +5
var rep: Dictionary = {}
var game_over := ""         # Grund, "" = läuft
var act_done := false
## Seit 3.0.0: Akt (1 oder 2) und der gewählte Weg in Akt II ("creditor" oder "rebel")
var act := 1
var act2_path := ""
var home: Dictionary = {}
const LEGACY := "user://vermaechtnis.save"
## Laufendes Gefecht: Station und Gegner
var pending_fight: Dictionary = {}
## Seit 3.1.0: Stand des laufenden Gefechts (Snapshot), damit es nach einem Neustart weiterläuft
var combat_snap: Dictionary = {}
var log_lines: Array = []
## Durchlauf-Protokoll dieser Karriere (seit 1.4.2, siehe RunLog)
var log_file := ""


# =====================================================================
# Neue Karriere
# =====================================================================

## config: Werte aus CareerConfig (leer = Normal)
func new_game(seed_value := -1, config: Dictionary = {}) -> void:
	blueprints = {}
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	cfg = CareerConfig.complete(config)
	credits = int(cfg["credits"])
	debt = int(cfg["debt"])
	interest = float(cfg["interest"])
	encounters = 0
	rate_due_at = int(cfg["rate_every"])
	position = ""
	visited.clear()
	hangar.clear()
	var com := Mech.create(START_MECH)
	com.zones["KO"]["armor"] = 0
	hangar.append(com.to_state())
	active = 0
	storage.clear()
	spares = 0
	deck = Cards.START_DECK.duplicate()
	armor_scrap = {"standard": 0}
	structure_scrap = 0
	ammo = {}
	storage_level = 0
	storage_tons = float(cfg["storage"])
	jobs = []
	pilots = [new_pilot("Lehrling", int(cfg["gunnery"]), int(cfg["piloting"]))]
	pilots[0]["tactics"] = int(cfg["tactics"])
	hangar_slots = int(cfg["hangar"])
	staff = {"tech": 0, "medic": 0}
	wins = 0
	flags = {}
	rep = {}
	chron = {}
	unit_name = ""
	meta_bon = {}
	game_over = ""
	act_done = false
	act = 1
	home = {}
	act2_path = ""
	pending_fight = {}
	combat_snap = {}
	log_file = ""
	start_mech = START_MECH
	_start_supplies()
	generate_path()
	start_offers = make_start_offers(rng.seed, int(cfg["start_mech"]))
	flags["preset"] = CareerConfig.preset_of(cfg)


## Seit 3.5.0: Freischaltungen der Metaebene auf die neue Karriere anwenden (direkt nach new_game).
## b: Meta.bonuses() – Stufen je Freischaltung und wartende Legenden-XP
func apply_meta(b: Dictionary) -> void:
	meta_bon = b.duplicate()
	storage_tons += 20.0 * int(b.get("lager", 0))
	var v := int(b.get("vorrat", 0))
	if v > 0:
		add_scrap("armor", 10 * v)
		add_scrap("structure", 3 * v)
		spares += v
	_book(10000 * int(b.get("geld", 0)), "Ehrenbaum")
	if int(b.get("angebot", 0)) > 0:
		start_offers = make_start_offers(rng.seed, int(cfg["start_mech"]), 1)
	var lx := int(b.get("legend_xp", 0))
	if lx > 0:
		add_xp(lx)
	# Seit 3.12.0: Knoten des Ehrenbaums
	if int(b.get("taktik", 0)) > 0:
		pilots[0]["tactics"] = int(pilots[0].get("tactics", 0)) + 1
	if int(b.get("veteran", 0)) > 0:
		for k in ["gunnery", "piloting"]:
			pilots[0][k] = int(pilots[0][k]) - 1
		pilots[0]["start_g"] = int(pilots[0]["start_g"]) - 1
		pilots[0]["start_p"] = int(pilots[0]["start_p"]) - 1
	_meta_morale(pilots[0])
	save()


## Seit 3.12.0: Ehrenknoten „Kameradschaft“: neue Piloten beginnen mit Moral +1
func _meta_morale(p: Dictionary) -> void:
	if int(meta_bon.get("kamerad", 0)) > 0 and not p.has("morale"):
		p["morale"] = 1


## Wunschkarte (Freischaltung): drei Karten aus dem Belohnungsstapel, fest je Karriere
func wish_offer() -> Array:
	if int(meta_bon.get("wunschkarte", 0)) <= 0 or flags.get("wish_done", false):
		return []
	var r := RandomNumberGenerator.new()
	r.seed = rng.seed + 3505
	var pool: Array = Cards.REWARD_POOL.duplicate()
	var out: Array = []
	for i in 3:
		if pool.is_empty():
			break
		var c: String = pool[r.randi_range(0, pool.size() - 1)]
		pool.erase(c)
		out.append(c)
	return out


## Maras Vorräte: Schrott, Ersatzteile und je eine Tonne Munition für die Waffen im Hangar
func _start_supplies() -> void:
	armor_scrap["standard"] = int(armor_scrap.get("standard", 0)) + int(cfg["armor"])
	structure_scrap += int(cfg["structure"])
	spares += int(cfg["spares"])
	ammo = {}
	for t in ammo_types_needed():
		add_ammo(t, int(AMMO_TYPES[t][1] * float(cfg["ammo_tons"])))


static func new_pilot(name: String, gunnery: int = PILOT_START["gunnery"], piloting: int = PILOT_START["piloting"]) -> Dictionary:
	return {"name": name, "gunnery": gunnery, "piloting": piloting, "tactics": 0, "injuries": 0,
		"xp": 0, "xp_total": 0, "kills": 0, "start_g": gunnery, "start_p": piloting}


## Angeschlagene 30-t-Piraten der Inneren Sphäre, eigener Wurf ohne Einfluss auf den Pfad.
const INTRO_RAIDERS := ["spider", "spider5k", "javelin", "javelin10f", "falcon", "valkyrie"]


func intro_enemy() -> String:
	if not rows.is_empty() and not rows[0].is_empty() and rows[0][0].get("type") == "start" and rows[0][0].has("enemies"):
		return rows[0][0].enemies[0].mech
	return INTRO_RAIDERS[hash([rng.seed, "spaceport"]) % INTRO_RAIDERS.size()]


func _start_note(mech_id: String) -> String:
	return "%s · rechtes Bein ohne Panzerung, Pilot verletzt. Dein %s hat keine Kopfpanzerung mehr." % [
		Defs.MECHS[intro_enemy()].name, Defs.MECHS[mech_id].short]


## Alle Mechs, die als Maras Mech in Frage kommen (40–45 t, keine Fahrzeuge)
static func start_pool() -> Array:
	var out: Array = []
	for id in Defs.MECH_CHOICES:
		var md: Dictionary = Defs.MECHS[id]
		if not md.get("vehicle", false) and int(md["tonnage"]) in START_TONS:
			out.append(id)
	return out


## Angebote zum Start: mode 0 = drei verschiedene, 1 = einer zufällig, 2 = Phoenix Hawk fest.
## Eigener Zufallsgenerator aus dem Karriere-Seed, damit der Pfad gleich bleibt.
static func make_start_offers(seed_value: int, mode: int, extra := 0) -> Array:
	if mode == 2:
		return [START_MECH]
	var r := RandomNumberGenerator.new()
	r.seed = seed_value + 2101
	var pool := start_pool()
	var out: Array = []
	var want := 1 if mode == 1 else START_OFFERS + extra
	while out.size() < mini(want, pool.size()):
		var id: String = pool[r.randi_range(0, pool.size() - 1)]
		if not id in out:
			out.append(id)
	return out


## Braucht dieser Startmech einen Ausgleich? (40 t statt 45 t)
static func start_needs_comp(mech_id: String) -> bool:
	return int(Defs.MECHS[mech_id]["tonnage"]) < START_TONS[START_TONS.size() - 1]


## Maras Mech festlegen (vor apply_origin): ohne Kopfpanzerung, Munition passend, Ausgleich bei 40 t.
## comp: "geld" oder "material" (nur bei 40 t, sonst egal)
func choose_start_mech(mech_id: String, comp := "") -> void:
	start_mech = mech_id
	var m := Mech.create(mech_id)
	m.zones["KO"]["armor"] = 0
	hangar = [m.to_state()]
	active = 0
	ammo = {}
	for t in ammo_types_needed():
		add_ammo(t, int(AMMO_TYPES[t][1] * float(cfg["ammo_tons"])))
	if start_needs_comp(mech_id):
		if comp == "material":
			spares += START_COMP_SPARES
			flags.material_credit = START_CREDIT
		else:
			_book(START_COMP_MONEY, "Startausgleich")
	_set_start_note()
	save()


func start_comp_text(_mech_id: String, comp: String) -> String:
	return START_COMP[comp].text


func material_credit() -> int:
	return int(flags.get("material_credit", 0))


func material_price(price: int, eligible := true) -> int:
	return maxi(0, price - material_credit()) if eligible else price


func pay_material(price: int, eligible := true) -> void:
	var cash := material_price(price, eligible)
	if price > cash:
		flags.material_credit = material_credit() - (price - cash)
	_book(-cash, "Material")


## Herkunftstext mit dem Namen von Maras Mech
func origin_text(origin_id: String, key: String) -> String:
	return str(ORIGINS[origin_id][key]).format({"mech": Defs.MECHS[start_mech]["name"]})


func _set_start_note() -> void:
	for r in rows:
		for n in r:
			if n["type"] == "start":
				n["note"] = _start_note(start_mech)


## Herkunft und Ausbildung anwenden (nach new_game und choose_start_mech): Pilotenwerte, Vorteile
## Herkünfte zur Wahl: die vier festen und seit 3.5.0 die freigeschalteten
func origin_order() -> Array:
	var out: Array = ORIGIN_ORDER.duplicate()
	for id in ["soeldner", "garde"]:
		if int(meta_bon.get(id, 0)) > 0:
			out.append(id)
	return out


func apply_origin(origin_id: String, training_id: String) -> void:
	origin = origin_id
	match origin_id:
		"techniker":
			spares += 3
			add_scrap("armor", 8)
		"adel": _book(10000, "Herkunft")
		"bauer":
			add_scrap("armor", 16)
			add_scrap("structure", 5)
		"miliz": add_xp(2)
		"soeldner": pilots[0]["tactics"] = int(pilots[0].get("tactics", 0)) + 1
		"garde": staff["tech"] = int(staff.get("tech", 0)) + 1
	match training_id:
		# Seit 3.12.0 relativ, damit der Ehrenknoten „Veteran“ erhalten bleibt
		"zielen": pilots[0]["gunnery"] = int(pilots[0]["gunnery"]) - 1
		"steuern": pilots[0]["piloting"] = int(pilots[0]["piloting"]) - 1
		"taktik": pilots[0]["tactics"] = mini(TACTICS_MAX, int(pilots[0].get("tactics", 0)) + 1)
		"schrauben":
			spares += 3
			add_scrap("structure", 10)
	_set_start_note()
	save()


## Pilot des Spielers: [Schütze, Steuern]
func player_skills() -> Array:
	return [pilots[0]["gunnery"], pilots[0]["piloting"]]


func pilot_text() -> String:
	var p: Dictionary = pilots[0]
	return "Schütze %d, Steuern %d, Taktik %d · Verletzungen %d/6 · %d XP" % [p["gunnery"], p["piloting"], int(p.get("tactics", 0)), p["injuries"], p["xp"]]


## Dieselbe Vergabe wie im Spiel, ohne Spielstand, Konto oder Zufallsfolge anzutasten.
func origin_bonus(id: String) -> String:
	if id == "garde":
		var pay := 0 if meta_bon.get("techniker", 0) > 0 else roundi(STAFF.tech.wage * float(cfg.wages) / 500.0) * 500
		return "Ein Techniker · %s Lohn je Abrechnung" % money(pay)
	if id == "bauer":
		var armor := mini(16, floori(storage_free() * ARMOR_PER_TON + 0.001))
		var structure := mini(5, floori((storage_free() - float(armor) / ARMOR_PER_TON) * STRUCTURE_PER_TON + 0.001))
		return "+%d Panzerpunkte und %d Strukturteile" % [armor, structure]
	if id == "techniker":
		return "+3 Ersatzteile und %d Panzerpunkte" % mini(8, floori(storage_free() * ARMOR_PER_TON + 0.001))
	return ORIGINS[id].bonus


func training_bonus(id: String, background := "") -> String:
	var p: Dictionary = pilots[0]
	match id:
		"zielen": return "Schütze %d → %d" % [p.gunnery, p.gunnery - 1]
		"steuern": return "Steuern %d → %d" % [p.piloting, p.piloting - 1]
		"taktik":
			var before := int(p.tactics) + int(background == "soeldner")
			if before >= TACTICS_MAX:
				return "Taktik %d · Höchstwert erreicht" % before
			return "Taktik %d → %d · +1 auf jede Kartenzahl" % [before, before + 1]
		"schrauben":
			var space := storage_free() - float({"bauer": 1.5, "techniker": 0.5}.get(background, 0.0))
			return "+3 Ersatzteile und %d Strukturteile" % clampi(floori(space * STRUCTURE_PER_TON + 0.001), 0, 10)
	return TRAININGS[id].bonus


## Wie viele Verbesserungen ein Wert schon hat (gegenüber dem Start)
static func skill_steps(p: Dictionary, skill: String) -> int:
	if skill == "tactics" or skill == "initiative":
		return int(p.get(skill, 0))
	var start: int = p.get("start_g" if skill == "gunnery" else "start_p", PILOT_START[skill])
	return start - int(p[skill])


## XP für die nächste Verbesserung (-1 = Bestwert erreicht)
static func skill_cost(p: Dictionary, skill: String) -> int:
	if skill == "initiative":
		var iv := int(p.get("initiative", 0))
		return -1 if iv >= INIT_MAX else iv + 2
	if skill == "tactics":
		var t := int(p.get("tactics", 0))
		return -1 if t >= TACTICS_MAX else maxi(1, t)
	if int(p[skill]) <= SKILL_MIN:
		return -1
	var n := maxi(1, skill_steps(p, skill) + 1)
	if skill == "gunnery":
		return n
	return maxi(1, n - 1)


## Seit 3.7.0: Vor dem ersten Kampf (Akt I, der Piratenmech greift an) wird weder repariert noch XP ausgegeben.
const PROLOGUE_MSG := "Erst nach dem ersten Kampf: Der Piratenmech greift gerade an, für Werkzeug und Training ist keine Zeit."


## Ältere Tests reparieren gleich nach new_game; sie schalten die Sperre hiermit ab
static var prologue_lock_off := false


func prologue_lock() -> bool:
	if act != 1 or prologue_lock_off:
		return false
	for r in rows:
		for n in r:
			if n["type"] == "start":
				return not n.get("fought", false)
	return false


func improve_skill(index: int, skill: String) -> String:
	if prologue_lock():
		return PROLOGUE_MSG
	var p: Dictionary = pilots[index]
	var cost := skill_cost(p, skill)
	if cost < 0:
		return "%s ist schon auf dem Bestwert." % SKILL_NAMES[skill]
	if p["xp"] < cost:
		return "Zu wenig Erfahrung: %d XP nötig, %d vorhanden." % [cost, p["xp"]]
	p["xp"] -= cost
	if skill == "tactics" or skill == "initiative":
		p[skill] = int(p.get(skill, 0)) + 1
	else:
		p[skill] -= 1
	save()
	return "%s verbessert sich auf %s %d (%d XP)." % [p["name"], SKILL_NAMES[skill], p[skill], cost]


func _book(amount: int, reason: String) -> void:
	if amount == 0:
		return
	credits += amount
	RunLog.line("Konto | %s | %+d | Stand %d" % [reason, amount, credits])


func add_xp(amount: int, index := 0) -> void:
	pilots[index]["xp"] += amount
	pilots[index]["xp_total"] += amount


func active_mech() -> Mech:
	return Mech.from_state(hangar[active])


func set_active_state(m: Mech) -> void:
	hangar[active] = m.to_state()


# =====================================================================
# Lanze, Hangar, Personal (seit 0.11.0)
# =====================================================================

## Mech eines Piloten (Index im Hangar oder -1). Der Hauptpilot fährt immer den aktiven Mech.
func pilot_mech(pi: int) -> int:
	if pi == 0:
		return active
	return int(pilots[pi].get("mech", -1))


## Welcher Pilot fährt diesen Mech? (-1 = keiner)
func pilot_of(hi: int) -> int:
	for i in pilots.size():
		if pilot_mech(i) == hi:
			return i
	return -1


## Einsatzbesprechung (seit 1.4.2): Mech mitnehmen oder im Hangar lassen.
## Mitnehmen setzt einen freien Piloten ein, Dalassen schickt den Piloten in die Kaserne. Der eigene Mech kommt immer mit.
func toggle_deploy(hi: int) -> String:
	var pi := pilot_of(hi)
	var going := false
	for e in lance():
		if e[1] == hi:
			going = true
	if going:
		if pi == 0:
			return "Du fährst immer mit."
		pilots[pi]["mech"] = -1
		rescale_path()
		save()
		return "%s bleibt im Hangar, %s in der Kaserne." % [Defs.MECHS[hangar[hi]["id"]]["short"], pilots[pi]["name"]]
	if not Mech.from_state(hangar[hi]).combat_ready():
		return "%s ist nicht einsatzbereit." % Defs.MECHS[hangar[hi]["id"]]["short"]
	if lance().size() >= MAX_LANCE:
		return "Die Lanze ist voll (%d Mechs)." % MAX_LANCE
	if pi < 0 or not pilot_ready(pi):
		pi = free_pilot()
		if pi < 0:
			return "Kein freier Pilot. Tippe auf den Piloten, um einen zu tauschen."
		pilots[pi]["mech"] = hi
	rescale_path()
	save()
	return "%s kommt mit, %s steuert." % [Defs.MECHS[hangar[hi]["id"]]["short"], pilots[pi]["name"]]


## Seit 3.0.2: Freier Pilot, zuerst einer ohne Mech, dann einer, dessen Mech nicht einsatzbereit ist.
func free_pilot() -> int:
	var fallback := -1
	for i in range(1, pilots.size()):
		if not pilot_ready(i):
			continue
		var hi := pilot_mech(i)
		if hi < 0 or hi >= hangar.size():
			return i
		if fallback < 0 and not Mech.from_state(hangar[hi]).combat_ready():
			fallback = i
	return fallback


## Seit 3.0.2: Vorschlag für die Einsatzbesprechung. Ein einsatzbereiter Mech steht ohne Piloten herum,
## während ein Pilot in einem kaputten Mech sitzt (oder keinen hat). Gibt {pi, hi, text} oder {} zurück.
func pilot_swap_hint() -> Dictionary:
	if lance().size() >= MAX_LANCE:
		return {}
	var pi := free_pilot()
	if pi < 0:
		return {}
	for hi in hangar.size():
		var po := pilot_of(hi)
		if (po >= 0 and pilot_ready(po)) or not Mech.from_state(hangar[hi]).combat_ready():
			continue
		var cur := pilot_mech(pi)
		var where := "ist ohne Mech"
		if cur >= 0 and cur < hangar.size():
			where = "sitzt im kaputten %s" % Defs.MECHS[hangar[cur]["id"]]["short"]
		return {"pi": pi, "hi": hi, "text": "%s %s. In den %s setzen?" % [pilots[pi]["name"], where, Defs.MECHS[hangar[hi]["id"]]["short"]]}
	return {}


## Pilot einem Mech zuweisen (-1 = keinen). Fährt ihn schon jemand, bekommt der den bisherigen Mech.
func assign_pilot(pi: int, hi: int) -> String:
	if pi == 0:
		return set_active(hi) if hi >= 0 else "Du brauchst einen Mech."
	var old := pilot_mech(pi)
	var other := pilot_of(hi) if hi >= 0 else -1
	if other == 0:
		return "Diesen Mech fährst du selbst."
	if other > 0:
		pilots[other]["mech"] = old
	pilots[pi]["mech"] = hi
	save()
	if hi < 0:
		return "%s bleibt in der Kaserne." % pilots[pi]["name"]
	return "%s fährt jetzt %s." % [pilots[pi]["name"], Defs.MECHS[hangar[hi]["id"]]["name"]]


## Wer in den nächsten Kampf zieht: [[Pilot, Hangar-Index], ...], Hauptpilot zuerst, höchstens MAX_LANCE.
## Nur einsatzbereite Mechs und Piloten mit weniger als 6 Verletzungen.
func lance() -> Array:
	var out: Array = []
	for pi in pilots.size():
		var hi := pilot_mech(pi)
		if hi < 0 or hi >= hangar.size() or not pilot_ready(pi):
			continue
		if not Mech.from_state(hangar[hi]).combat_ready():
			continue
		out.append([pi, hi])
		if out.size() >= MAX_LANCE:
			break
	return out


## Kampfkraft einer Einheit: Tonnage × Zustand × Schütze (je Punkt besser als 4: +8 %)
static func unit_strength(tons: float, condition: float, gunnery: int) -> float:
	return tons * condition * (1.0 + 0.08 * (4 - gunnery))


## potential (seit 1.4.3): alle Mechs der Lanze als heil gerechnet. Danach richten sich die Gegner,
## damit Reparieren nicht bestraft wird. Das Risiko rechnet mit dem echten Zustand.
func lance_strength(potential := false) -> float:
	var v := 0.0
	for e in lance():
		var m := Mech.from_state(hangar[e[1]])
		v += unit_strength(Defs.MECHS[m.id].get("power", m.tonnage), 1.0 if potential else m.condition(), int(pilots[e[0]]["gunnery"]))
	return maxf(v, 20.0)


## Kampfkraft der Gegner; eine Übermacht wiegt mehr (je Gegner mehr als eigene Mechs +20 %)
func enemy_strength(enemies: Array) -> float:
	var v := 0.0
	var count := 0.0
	for e in enemies:
		var d: Dictionary = Defs.MECHS[e["mech"]]
		var veh: bool = d.get("vehicle", false)
		# Seit 3.0.0: Infanterie und VTOL zählen mit ihrem Kampfwert („power“) statt der Tonnage
		var f := 1.0 if d.has("power") else (VEHICLE_FACTOR if veh else 1.0)
		v += unit_strength(d.get("power", d["tonnage"]), 1.0 - float(e["damage"]), PILOT[e["pilot"]][1]) * f
		count += VEHICLE_COUNT if veh else 1.0
	var extra := maxf(0.0, count - maxi(1, lance().size()))
	return v * (1.0 + 0.2 * extra)


## Wie viele Einheiten zählen die Gegner für die Übermacht? (Fahrzeuge halb)
static func enemy_count(enemies: Array) -> float:
	var n := 0.0
	for e in enemies:
		n += VEHICLE_COUNT if Defs.MECHS[e["mech"]].get("vehicle", false) else 1.0
	return n


func mech_cost(index: int) -> int:
	var tons := int(Defs.MECHS[hangar[index].id].tonnage)
	return tons * 10 + maxi(0, tons - 50) * 20


func fleet_cost() -> int:
	var total := 0
	for i in hangar.size():
		total += mech_cost(i)
	return total


func wages() -> int:
	var w := 0
	for i in range(1, pilots.size()):
		w += int(round(PILOT_WAGE * wage_factor(pilots[i])))
	for k in STAFF:
		w += int(staff.get(k, 0)) * int(STAFF[k]["wage"])
	# Seit 3.5.0: Freischaltung „Treuer Techniker“
	if int(meta_bon.get("techniker", 0)) > 0 and int(staff.get("tech", 0)) > 0:
		w -= int(STAFF["tech"]["wage"])
	return int(round(w * float(cfg["wages"]) / 500.0)) * 500


func pay_period() -> String:
	return "Vertrag" if act == 3 else "Rate"


## Lohn eines Piloten je Rate nach den Einstellungen
func pilot_wage() -> int:
	return int(round(PILOT_WAGE * float(cfg["wages"]) / 500.0)) * 500


## Feldreparatur: doppelter Preis, je Techniker 25 % weniger
func field_factor() -> float:
	return maxf(1.0, float(cfg["field"]) - 0.2 * int(meta_bon.get("feld", 0))) - 0.25 * int(staff.get("tech", 0))


## Dauer eines Auftrags unterwegs, je Techniker 1 Begegnung kürzer
func job_len(base: int) -> int:
	# Seit 3.12.0: Ehrenbaum „Schnellbau“ eine Begegnung kürzer
	return maxi(1, base - int(staff.get("tech", 0)) - int(meta_bon.get("schnell", 0)))


## Preisfaktor für Reparaturen: Einstellung, seit 3.12.0 mit Ehrenbaum „Werkstattrabatt“ (−10 %)
func repair_factor() -> float:
	var discount := 0.15 * mini(2, HomeBase.level(self, "shop"))
	return (1.0 - discount) * float(cfg["repair"]) * (0.9 if int(meta_bon.get("rabatt", 0)) > 0 else 1.0)


func hangar_upgrade_price() -> int:
	if act == 3:
		return -1
	var step := maxi(0, hangar_slots / HANGAR_STEP - 1)
	if act == 1 and hangar_slots >= 10:
		return -1
	return HANGAR_PRICES[step] if step < HANGAR_PRICES.size() else -1


func upgrade_hangar() -> String:
	var price := hangar_upgrade_price()
	if price < 0:
		return "Der Hangar ist voll ausgebaut."
	if credits < price:
		return "Zu teuer: %s." % money(price)
	_book(-price, "Hangar")
	hangar_slots += HANGAR_STEP
	save()
	return "Hangar ausgebaut auf %d Plätze für %s." % [hangar_slots, money(price)]


func hire_staff(kind: String) -> String:
	var d: Dictionary = STAFF[kind]
	if int(staff.get(kind, 0)) >= int(d["max"]):
		return "Mehr %s braucht die Truppe nicht." % d["name"]
	if credits < int(d["hire"]):
		return "Zu teuer: %s." % money(d["hire"])
	_book(-int(d["hire"]), "Personal")
	staff[kind] = int(staff.get(kind, 0)) + 1
	save()
	return "%s angeworben für %s. Lohn %s je %s." % [d["name"], money(d["hire"]), money(d["wage"]), pay_period()]


func dismiss_staff(kind: String) -> String:
	if int(staff.get(kind, 0)) <= 0:
		return ""
	staff[kind] = int(staff[kind]) - 1
	save()
	return "%s entlassen." % STAFF[kind]["name"]


## Bewerber an Markt oder Werkstatt: [{"name", "level", "gunnery", "piloting", "price"}]
func pilot_offers(n: Dictionary) -> Array:
	if not n.has("pilots_offer"):
		var out: Array = []
		var used := {}
		for p in pilots:
			used[p["name"]] = true
		for i in 2:
			var lvl := "green" if i == 0 or rng.randf() < 0.5 else "regular"
			var name: String = PILOT_NAMES[rng.randi_range(0, PILOT_NAMES.size() - 1)]
			if used.has(name):
				continue
			used[name] = true
			out.append({"name": name, "level": lvl, "gunnery": PILOT[lvl][1], "piloting": PILOT[lvl][2], "price": PILOT_HIRE[lvl]})
		n["pilots_offer"] = out
	return n["pilots_offer"]


## Nachwuchs aus der eigenen Truppe. Keine Ablöse, regulärer Sold ab der nächsten Rate.
func can_recruit(hi: int) -> bool:
	if act == 3 and pilots.size() >= HomeBase.capacity(self):
		return false
	if hi < 0 or hi >= hangar.size() or hi == active or not pending_fight.is_empty():
		return false
	var pi := pilot_of(hi)
	return pi < 0 or not pilot_ready(pi)


func recruit(hi: int) -> String:
	if not can_recruit(hi):
		return "Dieser Platz ist nicht frei."
	var number := int(flags.get("recruits", 0)) + 1
	flags["recruits"] = number
	var p := new_pilot("Rekrut-%02d" % number, 6 if act == 3 else PILOT["green"][1], 7 if act == 3 else PILOT["green"][2])
	if act == 3:
		p.cadet = true
	# Feste Anfangswerte, kein Neuwürfeln von Merkmalen durch Entlassen und Einsetzen.
	p["traits"] = []
	_meta_morale(p)
	var old := pilot_of(hi)
	if old > 0:
		pilots[old]["mech"] = -1
	p["mech"] = hi
	pilots.append(p)
	rescale_path()
	save()
	return "%s übernimmt den %s. Sold je %s %s." % [p["name"], Defs.MECHS[hangar[hi]["id"]]["short"], pay_period(), money(pilot_wage())]


func hire_pilot(n: Dictionary, index: int) -> String:
	if act == 3 and pilots.size() >= HomeBase.capacity(self):
		return "Kaserne voll. In der Basis ausbauen."
	var offers := pilot_offers(n)
	if index < 0 or index >= offers.size():
		return ""
	var o: Dictionary = offers[index]
	if credits < int(o["price"]):
		return "Zu teuer: %s." % money(o["price"])
	_book(-int(o["price"]), "Anwerbung")
	var p := new_pilot(o["name"], o["gunnery"], o["piloting"])
	_meta_morale(p)
	p["mech"] = -1
	for hi in hangar.size():
		if pilot_of(hi) < 0:
			p["mech"] = hi
			break
	pilots.append(p)
	offers.remove_at(index)
	rescale_path()
	save()
	return "%s heuert an (%s, Lohn %s je %s)%s." % [o["name"], PILOT[o["level"]][0], money(pilot_wage()), pay_period(),
		", fährt %s" % Defs.MECHS[hangar[p["mech"]]["id"]]["short"] if p["mech"] >= 0 else ", noch ohne Mech"]


func dismiss_pilot(pi: int) -> String:
	if pi <= 0 or pi >= pilots.size():
		return ""
	var name: String = pilots[pi]["name"]
	if home.has("successor_id") and _crew_id(pilots[pi]) == home.successor_id:
		return "Zuerst eine andere Nachfolge bestimmen."
	pilots.remove_at(pi)
	rescale_path()
	save()
	return "%s verlässt die Truppe." % name


## Gegner der noch offenen Kämpfe neu auswürfeln, wenn sich die Größe der Lanze geändert hat
## Seit 1.4.3: Gegner aller offenen Kampfstationen nach der aktuellen Lanze neu berechnen (deterministisch je Station).
## Aufgerufen nach jeder Begegnung, bei Änderungen der Lanze und vor dem Pfad-Bildschirm.
func rescale_path() -> void:
	_place_rivals()
	for r in rows:
		for n in r:
			if visited.has(n["id"]) or not n["type"] in ["contract", "elite", "boss"]:
				continue
			_fill_enemies(n)


# =====================================================================
# Pfad
# =====================================================================

func node(id: String) -> Dictionary:
	for r in rows:
		for n in r:
			if n["id"] == id:
				return n
	return {}


func current() -> Dictionary:
	return home.service if at_base() else node(position)


## Stationen, die von der aktuellen Position aus gewählt werden können
func reachable() -> Array:
	if rows.is_empty() or at_base() or act_done:
		return []
	if position == "":
		return [rows[0][0]]
	var out: Array = []
	for id in current().get("next", []):
		out.append(node(id))
	return out


## Seit 1.4.3: Details einer Station sind sichtbar, wenn sie direkt erreichbar oder schon besucht ist
func revealed(n: Dictionary) -> bool:
	var comm := HomeBase.level(self, "command")
	return bool(cfg["full_path"]) or visited.has(n["id"]) or can_enter(n["id"]) or comm >= 3 or (comm > 0 and n.row <= encounters + 1)


func can_enter(id: String) -> bool:
	for n in reachable():
		if n["id"] == id:
			return true
	return false


func generate_path() -> void:
	for attempt in 3000:
		_build_rows()
		if _path_ok():
			break
	for r in rows:
		for n in r:
			_fill_node(n)


func _build_rows() -> void:
	rows.clear()
	for r in ROWS:
		var count := 1
		# feste Werkstätten in Reihe 5 und 11 (zwei garantierte Besuche), sonst meist 3 Stationen, bis 5
		if r >= 1 and r < BOSS_ROW and r != WORKSHOP_ROW and r != MARKET_ROW:
			var x := rng.randf()
			count = 3
			if r == 1:
				count = 2 if x < 0.4 else 3
			elif x < 0.08:
				count = 2
			elif x > 0.85:
				count = 5
			elif x > 0.6:
				count = 4
		var row: Array = []
		for i in count:
			var n := {"id": "r%dn%d" % [r, i], "row": r, "col": i, "count": count, "next": [], "type": ""}
			row.append(n)
		rows.append(row)
	rows[0][0]["type"] = "start" if act == 1 else "contract"
	rows[WORKSHOP_ROW][0]["type"] = "workshop"
	rows[MARKET_ROW][0]["type"] = "workshop"
	rows[MARKET_ROW][0]["market"] = true
	if act == 2:
		# Seit 3.0.0: In Akt II ist das Landungsschiff Werkstatt und Markt zugleich
		for wr in [WORKSHOP_ROW, MARKET_ROW]:
			rows[wr][0]["ship"] = true
			rows[wr][0]["market"] = true
	rows[BOSS_ROW][0]["type"] = "boss"
	for r in ROWS - 1:
		_connect(rows[r], rows[r + 1])
	# Stationsarten der übrigen Reihen
	for r in range(1, BOSS_ROW):
		if r == WORKSHOP_ROW or r == MARKET_ROW:
			continue
		for n in rows[r]:
			n["type"] = _random_type(r)
	# Maras Grab: ein Ereignis in den Reihen 2 bis 10 (nicht in der Werkstattreihe)
	var r_mara := rng.randi_range(1, MARKET_ROW - 2)
	if r_mara >= WORKSHOP_ROW:
		r_mara += 1
	var nm: Dictionary = rows[r_mara][rng.randi_range(0, rows[r_mara].size() - 1)]
	nm["type"] = "event"
	nm["event"] = _mara_event()
	# Neue Pfade in Akt II behalten bei jeder Abzweigung eine Alternative zur Elite.
	if act == 2:
		for row in rows:
			for n in row:
				var exits: Array = n["next"]
				if not exits.is_empty() and exits.all(func(id): return node(id)["type"] == "elite"):
					var alternate := node(exits[0])
					alternate["type"] = "contract"
					alternate["bypass"] = true


## Verbindungen ohne Kreuzungen: eine Treppe von links unten nach rechts oben
func _connect(a: Array, b: Array) -> void:
	var i := 0
	var j := 0
	a[0]["next"].append(b[0]["id"])
	while i < a.size() - 1 or j < b.size() - 1:
		var step := rng.randi_range(0, 2)
		if i == a.size() - 1:
			step = 1
		elif j == b.size() - 1:
			step = 0
		if step == 0:
			i += 1
		elif step == 1:
			j += 1
		else:
			i += 1
			j += 1
		if not a[i]["next"].has(b[j]["id"]):
			a[i]["next"].append(b[j]["id"])


## Zufallsereignisse; in Akt II ohne den Bankboten der Hafenbank
func _random_events() -> Array:
	var pool := RANDOM_EVENTS.duplicate() if act == 1 else RANDOM_EVENTS.filter(func(e): return e != "bank")
	for id in Encounters.STORIES:
		if act in Encounters.STORIES[id].acts:
			pool.append(id)
	# Zufallsbegegnungen meiden auch schon geplante Ereignisse weiter oben auf der Karte.
	var fresh := pool.duplicate()
	for row in rows:
		for n in row:
			fresh.erase(n.get("event", ""))
	return fresh if not fresh.is_empty() else pool


## Maras Ereignis des Akts: das Grab in Akt I, ihr Faden in Akt II
func _mara_event() -> String:
	return "maras_grave" if act == 1 else Act2.MARA_EVENT


func _random_type(r: int) -> String:
	var x := rng.randf()
	if r <= 2:
		if x < 0.55:
			return "contract"
		if x < 0.8:
			return "event"
		return "random"
	if x < 0.45:
		return "contract"
	if x < 0.65:
		return "event"
	if x < 0.8:
		return "random"
	if x < 0.9:
		return "elite"
	# Seit 3.3.0: statt Schwarzmarkt der Mechmarkt (Handel gibt es in jeder Werkstatt)
	return "workshop" if r != MARKET_ROW - 1 and rng.randf() < 0.5 else "mechmarket"


func all_paths() -> Array:
	var out: Array = []
	_walk(rows[0][0], [], out)
	return out


func _walk(n: Dictionary, acc: Array, out: Array) -> void:
	var path := acc.duplicate()
	path.append(n)
	if n["next"].is_empty():
		out.append(path)
		return
	for id in n["next"]:
		_walk(node(id), path, out)


## Verteilungsregeln aus KARRIERE.md 4.4 (seit 1.4.0 über alle Wege zugleich gerechnet, nicht Weg für Weg):
## höchstens 3 Abzweige, keine zwei Elite-Kämpfe hintereinander, jeder Weg mit mindestens MIN_FIGHTS Kämpfen,
## 2 bis 3 Werkstätten und einer Geldquelle in den Reihen 2 bis 4
func _path_ok() -> bool:
	for r in range(1, BOSS_ROW):
		if rows[r].size() < 2:
			continue
		for n in rows[r]:
			if n["next"].size() > 3:
				return false
	var mara := 0
	for r in rows:
		for n in r:
			if n.get("event", "") == _mara_event():
				mara += 1
	if mara != 1:
		return false
	# je Station: [wenigste Kämpfe, wenigste Werkstätten, meiste Werkstätten, ein Weg ohne frühes Geld]
	var st := {}
	var s0: Dictionary = rows[0][0]
	st[s0["id"]] = [0, 0, 0, true]
	for r in rows:
		for n in r:
			if not st.has(n["id"]):
				return false
			var a: Array = st[n["id"]]
			for id in n["next"]:
				var c := node(id)
				var t: String = c["type"]
				var row: int = c["row"]
				if t == "elite" and n["type"] == "elite":
					return false
				var f: int = a[0] + (1 if t in ["contract", "elite", "boss"] else 0)
				var w: int = 1 if t == "workshop" else 0
				var no_money: bool = a[3] and not (row >= 1 and row <= 3 and t in ["contract", "elite", "market", "mechmarket"])
				if not st.has(id):
					st[id] = [f, a[1] + w, a[2] + w, no_money]
				else:
					var b: Array = st[id]
					st[id] = [mini(b[0], f), mini(b[1], a[1] + w), maxi(b[2], a[2] + w), b[3] or no_money]
	var e: Array = st.get(rows[BOSS_ROW][0]["id"], [0, 0, 0, true])
	return e[0] >= MIN_FIGHTS and e[1] >= 2 and e[2] <= 3 and not e[3]


## Inhalt einer Station auswürfeln (Gegner, Belohnung, Karte …)
func _fill_node(n: Dictionary) -> void:
	var r: int = n["row"]
	match n["type"]:
		"start":
			n["title"] = "Überfall auf den Raumhafen"
			n["client"] = "Voss-Wachdienst"
			n["enemies"] = [{"mech": intro_enemy(), "pilot": "green", "damage": 0.0, "state": "angeschlagen"}]
			n["reward"] = 0
			n["salvage"] = 2
			n["map"] = "spaceport"
			n["terrain"] = "Raumhafen mit Silos, wenig Wald"
			n["note"] = _start_note(start_mech)
		"contract":
			# Seit 2.5.0: Sonderauftrag mit eigenem Würfel je Station (der Pfad bleibt sonst gleich)
			var mr := RandomNumberGenerator.new()
			mr.seed = absi(hash("mission:%s:%d" % [n["id"], rng.seed]))
			n["mission"] = ""
			if r >= 1 and mr.randf() < float(cfg["missions"]):
				n["mission"] = MISSIONS[mr.randi_range(0, MISSIONS.size() - 1)]
			var titles: Array = MISSION_TITLES[n["mission"]] if n["mission"] != "" else CONTRACT_TITLES
			if act == 2 and n["mission"] == "":
				titles = Act2.CONTRACT_TITLES[act2_path]
			n["title"] = titles[rng.randi_range(0, CONTRACT_TITLES.size() - 1) % titles.size()]
			n["client"] = CLIENTS[rng.randi_range(0, CLIENTS.size() - 1)]
			if act == 2:
				var cl: Array = Act2.CLIENTS[act2_path]
				n["client"] = cl[mr.randi_range(0, cl.size() - 1)]
				# Seit 3.0.0: Feldzug, zwei Kämpfe hintereinander (eigener Würfel, der Pfad bleibt gleich)
				if r >= 1 and n["mission"] == "" and mr.randf() < Act2.CAMPAIGN_SHARE:
					n["campaign"] = true
					n["stage"] = 0
					n["title"] = Act2.CAMPAIGN_TITLES[mr.randi_range(0, Act2.CAMPAIGN_TITLES.size() - 1)]
				if r == 0:
					n["title"] = "Landung auf %s" % Act2.world(0)["name"]
			# Bergungsrecht ist Teil der Belohnung: jedes Teil weniger bringt Geld nach dem Wert der Bergung
			n["salvage"] = maxi(0, rng.randi_range(1, 4) + int(cfg["salvage"]))
			n["base_reward"] = 20000 + 2500 * rng.randi_range(0, 6) + 2500 * maxi(0, r - 3)
			if n["mission"] != "":
				n["base_reward"] = int(round(n["base_reward"] * MISSION_REWARD[n["mission"]] / 500.0)) * 500
			if n["mission"] == "recon":
				n["salvage"] = mini(n["salvage"], RECON_SALVAGE)
			if act == 2:
				n["base_reward"] = int(round(n["base_reward"] * 1.3 * (Act2.CAMPAIGN_REWARD if n.get("campaign", false) else 1.0) / 500.0)) * 500
		"elite":
			n["title"] = ELITE_TITLES[rng.randi_range(0, ELITE_TITLES.size() - 1)]
			n["client"] = CLIENTS[rng.randi_range(0, CLIENTS.size() - 1)]
			n["salvage"] = maxi(0, rng.randi_range(2, 5) + int(cfg["salvage"]))
			n["base_reward"] = 40000 + 5000 * rng.randi_range(0, 4)
			if act == 2:
				# Seit 3.0.0: In Akt II führt Brakk die Elite-Kämpfe an
				n["title"] = Act2.ELITE_TITLES[rng.randi_range(0, Act2.ELITE_TITLES.size() - 1) % Act2.ELITE_TITLES.size()]
				n["client"] = Act2.CLIENTS[act2_path][0]
				n["base_reward"] = int(n["base_reward"]) + 15000
				n["nemesis"] = true
		"boss":
			n["title"] = "Kapitän Ruk"
			n["client"] = "Hafenverwaltung"
			n["reward"] = 100000
			n["salvage"] = 4
			if act == 2:
				n["title"] = Act2.FINAL[act2_path]["title"]
				n["client"] = Act2.CLIENTS[act2_path][0]
				n["reward"] = 150000
		"event":
			if not n.has("event"):
				var evs := _random_events()
				n["event"] = evs[rng.randi_range(0, evs.size() - 1)]
			n["title"] = event_description(n.event).title
	if n["type"] in ["contract", "elite", "boss"]:
		n["map_seed"] = rng.randi()
		n["env"] = _random_env(r) if n["type"] != "boss" else ("normal" if act == 1 else "city")
		_fill_enemies(n)
	elif n.has("enemies"):
		n["risk"] = risk(n["enemies"])


## Ein Wurf pro Gegner, damit das Aufgebot bei gleicher Station und Lanze stabil bleibt.
## Höhere Pilotenwerte werden bereits bei der Auswahl der Einheit ins Budget eingerechnet.
func _enemy_pilot(row: int, elite: bool) -> String:
	var setting := float(cfg["skilled"])
	if act == 3:
		# Reguläre Piloten als Basis, über die Perioden mehr Veteranen.
		var chance := (0.15 + 0.025 * row) * (setting / 0.5)
		return "veteran" if rng.randf() < chance else "regular"
	var skilled := minf(1.0, setting + (Act2.SKILLED_BONUS if act == 2 else 0.0))
	if elite:
		return "veteran" if rng.randf() < skilled * 0.6 else "regular"
	if row < 3:
		return "green"
	# Erst in der zweiten Hälfte anziehen. Der Veteran ersetzt einen regulären Piloten.
	var late := clampf((row - 5) / 5.0, 0, 1)
	var roll := rng.randf()
	if act == 2 and roll < setting * 0.2 * late:
		return "veteran"
	return "regular" if roll < skilled + 0.2 * setting * late else "green"


func _enemies_for(row: int, elite: bool, env := "normal", leader := {}, transport := 0) -> Array:
	var own := maxi(1, lance().size())
	var budget: float = lance_strength(true) * ROW_BUDGET[row] * (1.3 if elite else 1.0) * float(cfg["enemy"])
	if act == 2:
		budget *= Act2.budget(row, ROWS)
	elif act == 3:
		budget *= 1.27 if row < BOSS_ROW else 1.12
		if transport > 0 and lance_tons() > transport:
			var ratio := float(transport) / lance_tons()
			budget *= ratio
			own = maxi(1, floori(own * ratio))
	var escort_budget := budget
	if not leader.is_empty():
		escort_budget -= enemy_strength([leader])
		if escort_budget <= 0.0:
			return [leader]
	var n := own
	if row >= 2 and rng.randf() < (0.4 if elite else 0.3):
		n += 1
	n = clampi(n, 1, MAX_LANCE)
	# Seit 1.3.0: im ersten Akt meist Mechs mit Fahrzeugbegleitung. Die erste Einheit ist ein Mech,
	# weitere sind oft Fahrzeuge; ein einzelner Gegner bekommt meist ein Fahrzeug dazu.
	var kinds: Array = [false]
	var veh_share := float(cfg["vehicles"])
	for i in n - 1:
		kinds.append(rng.randf() < veh_share)
	if n == 1 and row >= 1 and rng.randf() < veh_share:
		kinds.append(true)
	n = mini(kinds.size(), MAX_LANCE + 1)
	# Brakk besetzt den ersten Mechplatz und verbraucht sein Budget vor der Eskorte.
	if not leader.is_empty():
		kinds.pop_front()
		n -= 1
	var share := 0.0
	for k in kinds:
		share += VEHICLE_COUNT if k else 1.0
	var out: Array = []
	var max_t: int = max_tons(row) + (10 if elite else 0) + (35 if act == 3 else (Act2.EXTRA_TONS if act == 2 else 0))
	# Seit 3.12.0: in Akt II höchstens 20 t (Elite 30 t) schwerer als dein schwerster einsatzbereiter Mech
	if act == 2:
		max_t = mini(max_t, heaviest_ready() + (Act2.CAP_TONS_ELITE if elite else Act2.CAP_TONS))
	# Seit 3.0.0: Fahrzeugplätze können VTOL (Akt II) oder Infanterie (Akt II, in Akt I nur in der Stadt) sein
	var p_vtol := Act2.VTOL_SHARE if act >= 2 else 0.0
	var p_inf := 0.0
	if act >= 2:
		p_inf = Act2.INFANTRY_SHARE_CITY if env == "city" else Act2.INFANTRY_SHARE
	elif env == "city":
		p_inf = Act2.INFANTRY_SHARE_ACT1_CITY
	for i in n:
		var lvl := _enemy_pilot(row, elite)
		var part: float = escort_budget * ((VEHICLE_COUNT if kinds[i] else 1.0) / share)
		if kinds[i] and (p_vtol > 0.0 or p_inf > 0.0):
			var x := rng.randf()
			if x < p_inf:
				out.append(_pick_special(part, lvl, Defs.INFANTRY_CHOICES))
				continue
			if x < p_inf + p_vtol:
				out.append(_pick_special(part, lvl, Defs.VTOL_CHOICES))
				continue
		out.append(_pick_enemy(part, lvl, max_t, kinds[i], row))
	if not leader.is_empty():
		out.push_front(leader)
		_trim_escort(out, budget)
	return out


func _trim_escort(enemies: Array, budget: float) -> void:
	# Auch die Mindestgröße eines Fahrzeugs und der Übermachtzuschlag kosten Budget.
	while enemies.size() > 1 and enemy_strength(enemies) > budget:
		var weakest := 1
		for i in range(2, enemies.size()):
			if enemy_strength([enemies[i]]) < enemy_strength([enemies[weakest]]):
				weakest = i
		enemies.remove_at(weakest)


## Seit 3.0.0: Infanterie oder VTOL mit etwa dieser Kampfkraft (nach „power“, ohne Vorschaden)
func _pick_special(target: float, lvl: String, pool: Array) -> Dictionary:
	var f := unit_strength(1.0, 1.0, PILOT[lvl][1])
	var want := target / f
	var best: String = pool[0]
	var best_d := 9999.0
	for id in pool:
		if Defs.MECHS[id].get("clan", false) or not era_available(id):
			continue
		var d := absf(float(Defs.MECHS[id]["power"]) - want) + rng.randf() * 4.0
		if d < best_d:
			best_d = d
			best = id
	return {"mech": best, "pilot": lvl, "damage": 0.0}


## Schwerster Gegner einer Reihe (Kontrakt), nach der Einstellung „Schwerster Gegner“ (Normal 55 t) skaliert
## Seit 3.12.0: Tonnage deines schwersten einsatzbereiten Mechs mit Pilot (0 ohne Lanze)
func heaviest_ready() -> int:
	var t := 0
	for e in lance():
		t = maxi(t, int(Defs.MECHS[hangar[e[1]]["id"]]["tonnage"]))
	return t


func max_tons(row: int) -> int:
	var f := float(cfg["max_tons"]) / float(ROW_MAX_TONS[ROW_MAX_TONS.size() - 1])
	return maxi(20, int(round(ROW_MAX_TONS[row] * f / 5.0)) * 5)


## Umgebung einer Kampfstation: anfangs meist gemäßigt, später öfter widrig
func _random_env(row: int) -> String:
	if act == 2:
		# Seit 3.0.0: Jede Welt hat ihre eigenen Umgebungen
		var envs: Array = Act2.world(row)["envs"]
		if rng.randf() < Act2.WORLD_ENV_SHARE:
			return envs[rng.randi_range(0, envs.size() - 1)]
		return "normal"
	if rng.randf() < 0.65 - 0.06 * row:
		return "normal"
	var pool: Array = Defs.ENV_ORDER.slice(1)
	return pool[rng.randi_range(0, pool.size() - 1)]


## Ein Gegner mit etwa dieser Kampfkraft: passender Mech, Rest über Vorschaden (höchstens 50 %)
func _pick_enemy(target: float, lvl: String, max_t: int, vehicle := false, row := -1) -> Dictionary:
	var f := unit_strength(1.0, 1.0, PILOT[lvl][1]) * (VEHICLE_FACTOR if vehicle else 1.0)
	var want := target / f
	var cands: Array = []
	var best := ""
	var best_d := 9999.0
	for id in (Defs.VEHICLE_CHOICES if vehicle else Defs.MECH_CHOICES):
		# Clan-Aufgebote werden beim Erstkontakt separat gesetzt. Hauslanzen bleiben bei ihrer Technik.
		if id in ENEMY_EXCLUDE or not era_available(id) or Defs.MECHS[id].get("clan", false):
			continue
		var t: int = Defs.MECHS[id]["tonnage"]
		if t > max_t:
			continue
		if t >= want and t <= want / (1.0 - float(cfg["predamage"])):
			cands.append(id)
		var d := absf(t - want)
		if d < best_d:
			best_d = d
			best = id
	# leichte Fahrzeuge: lieber verschiedene, dafür angeschlagen
	if vehicle and cands.size() < 2 and want < 30.0:
		for id2 in Defs.VEHICLE_CHOICES:
			if era_available(id2) and not Defs.MECHS[id2].get("clan", false) and Defs.MECHS[id2]["tonnage"] <= mini(35, max_t) and not cands.has(id2):
				cands.append(id2)
	var id: String = cands[rng.randi_range(0, cands.size() - 1)] if not cands.is_empty() else best
	var tons: float = Defs.MECHS[id]["tonnage"]
	var pd := float(cfg["predamage"])
	if act == 1 and row >= 6 and row < BOSS_ROW and cfg.late_damage:
		pd = minf(pd, 0.2)
	var dmg := clampf(1.0 - want / tons, 0.0, pd)
	if dmg > 0.0:
		dmg = clampf(dmg + rng.randf_range(-0.05, 0.05), 0.0, pd)
	return {"mech": id, "pilot": lvl, "damage": snappedf(dmg, 0.01)}


## Gegner, Risiko, Belohnung und Gelände einer Kampfstation (auch nach einer Änderung der Lanze)
func _fill_enemies(n: Dictionary) -> void:
	if n.has("final_roster"):
		n["risk"] = risk(n["enemies"])
		return
	var r: int = n["row"]
	# Seit 1.4.3: eigener Würfel je Station. Neu berechnen ergibt bei gleicher Lanze dieselben Gegner,
	# eine andere Lanze ändert sie passend (kein Neuwürfeln durch Öffnen und Schließen).
	if not n.has("eseed"):
		n["eseed"] = absi(hash("%s:%s" % [n["id"], n.get("map_seed", 0)]))
		if int(n.get("stage", 0)) > 0:
			n["eseed"] = absi(hash("%s:%s:%d" % [n["id"], n.get("map_seed", 0), int(n["stage"])]))
	var keep := rng
	rng = RandomNumberGenerator.new()
	rng.seed = int(n["eseed"])
	match n["type"]:
		_ when act == 3:
			n["enemies"] = Act3.opposition(self, n)
		"contract":
			n["enemies"] = _enemies_for(r, false, n.get("env", "normal"))
			# Seit 3.0.0: Auf dem Rebellenweg lauert Brakk auch in Kontrakten
			if act == 2 and act2_path == "rebel" and r >= 2 and not n.get("bypass", false) and not n.get("campaign", false) and n.get("mission", "") == "" \
					and rng.randf() < Act2.BRAKK_CONTRACT_CHANCE:
				n["enemies"].append(_brakk_entry())
			match n.get("mission", ""):
				"hold":
					# Stellung halten: ein Gegner mehr, die zweite Hälfte kommt später (siehe prepare_fight)
					var extra: float = lance_strength(true) * ROW_BUDGET[r] * float(cfg["enemy"]) * 0.35
					n["enemies"].append(_pick_enemy(maxf(10.0, extra), "green", max_tons(r), rng.randf() < float(cfg["vehicles"]), r))
				"assassinate":
					# Attentat: der schwerste Mech ist das Ziel und hat einen besseren Piloten
					var best := -1
					for i in n["enemies"].size():
						var d: Dictionary = Defs.MECHS[n["enemies"][i]["mech"]]
						if d.get("vehicle", false):
							continue
						if best < 0 or d["tonnage"] > Defs.MECHS[n["enemies"][best]["mech"]]["tonnage"]:
							best = i
					if best >= 0:
						var e: Dictionary = n["enemies"][best]
						e["target"] = true
						e["pilot"] = {"green": "regular", "regular": "veteran"}.get(e["pilot"], e["pilot"])
		"elite":
			n["enemies"] = _enemies_for(r, true, n.get("env", "normal"), _brakk_entry() if n.get("nemesis", false) else {})
			if n.get("nemesis", false):
				var limit: float = lance_strength(true) * ROW_BUDGET[r] * 1.3 * float(cfg["enemy"]) * Act2.budget(r, ROWS)
				n["over_budget"] = enemy_strength([n["enemies"][0]]) > limit
		"boss" when act == 2:
			n["enemies"] = _final_enemies(r)
		"boss":
			var e: Array = [{"mech": "phoenixhawk", "pilot": "veteran", "damage": 0.0, "boss": true}]
			# Seit 1.4.3: Ruk plus Begleiter mit mindestens BOSS_ESCORT_SHARE der eigenen Kampfkraft,
			# so bleibt der Boss der härteste Kampf des Akts
			var own := lance_strength(true) * float(cfg["enemy"])
			var rest: float = maxf(own * ROW_BUDGET[r] - enemy_strength(e), own * BOSS_ESCORT_SHARE)
			# Seit 1.3.0: Ruks Leibwache fährt Panzer, ab drei Begleitern ist einer ein Mech.
			# Seit 1.4.3: so viele Begleiter wie eigene Mechs (vorher einer mehr), dafür kräftiger
			var k := maxi(1, lance().size())
			for i in k:
				var veh := not (k >= 3 and i == 0)
				var esc := _pick_enemy(maxf(10.0, rest / k), "green" if i == 0 else "regular", int(round(BOSS_ESCORT_TONS * float(cfg["max_tons"]) / 55.0)), veh)
				e.append(esc)
			n["enemies"] = e
	rng = keep
	_put_rival(n)
	_ready_boss_mechs(n)
	n["lance_n"] = lance().size()
	_update_opposition(n)


func _update_opposition(n: Dictionary) -> void:
	n["risk"] = risk(n["enemies"])
	if n["type"] == "contract" or n["type"] == "elite":
		var pv := salvage_pick_value(n["enemies"])
		var trade := int(round(pv * float(cfg["trade"]) / 500.0)) * 500
		n["pick_value"] = pv
		n["trade"] = trade
		var top := 4 if n["type"] == "contract" else 5
		var risk_bonus := (7500 if n["type"] == "contract" else 10000) * maxi(0, int(n["risk"]) - 2)
		n["reward"] = int(n["base_reward"]) + risk_bonus + (0 if act == 3 else trade * (top - int(n["salvage"])))
	if n.has("map_seed"):
		n["terrain"] = terrain_text(n["map_seed"], n["enemies"].size(), n.get("env", "normal"))


## Seit 3.0.0: Brakk mit dem Mech, der zu seinem nächsten Auftritt gehört (Veteran, unbeschädigt)
func _brakk_entry() -> Dictionary:
	var k := mini(int(flags.get("brakk", 0)), Act2.BRAKK_MECHS.size() - 1)
	return {"mech": Act2.BRAKK_MECHS[k], "pilot": "veteran", "damage": 0.0, "nemesis": true}


## Freie Piloten zählen auch dann, wenn ihr einsatzbereiter Mech gerade im Hangar bleibt.
func available_count() -> int:
	var ready := 0
	for i in pilots.size():
		if pilot_ready(i):
			ready += 1
	var machines := 0
	for state in hangar:
		if Mech.from_state(state).combat_ready():
			machines += 1
	return clampi(mini(ready, machines), 1, MAX_LANCE)


## Vor der Risikoberechnung auch Begleiter und Reserven instand setzen.
## Fahrzeuge, VTOL und Infanterie behalten ihre normalen Zustandsregeln.
static func _ready_boss_mechs(n: Dictionary) -> void:
	if n.type == "boss":
		for e in n.enemies:
			if not Defs.MECHS[e.mech].get("vehicle", false):
				e.damage = 0.0
				e.erase("state")


## Gleiche Ziehungen wie 3.12.1, danach nur die tatsächlich benötigten Gegner behalten.
func _final_enemies(r: int) -> Array:
	var e: Array = [{"mech": Act2.BRAKK_FINAL, "pilot": "veteran", "damage": 0.0, "boss": true}]
	var own := lance_strength(true) * float(cfg["enemy"])
	var rest: float = maxf(own * ROW_BUDGET[r] * Act2.BUDGET - enemy_strength(e), own * 0.8)
	var max_t := mini(max_tons(r) + Act2.EXTRA_TONS, heaviest_ready() + Act2.CAP_TONS_ELITE)
	for i in MAX_LANCE - 1:
		e.append(_pick_enemy(maxf(20.0, rest * 0.25), "regular", max_t, false))
	# Verstärkung: ein Kampfhubschrauber und ein Panzer
	var vtol := _pick_special(rest * 0.12, "regular", Defs.VTOL_CHOICES)
	vtol["wave"] = true
	var tank := _pick_enemy(maxf(15.0, rest * 0.13), "regular", max_t, true)
	tank["wave"] = true
	var count := available_count()
	var group := e.slice(0, count)
	if count == MAX_LANCE:
		group.append(vtol)
	if count >= 3:
		group.append(tank)
	return group


## Geschätzter Wert eines Bergungsteils bei diesen Gegnern (₡ 1.000 je Tonne im Schnitt, nach Zustand)
static func salvage_pick_value(enemies: Array) -> int:
	if enemies.is_empty():
		return 0
	var v := 0.0
	var k := 0
	for e in enemies:
		# Seit 3.0.0: Infanterie hinterlässt nichts Bergbares
		if Defs.MECHS[e["mech"]].get("infantry", false):
			continue
		v += float(Defs.MECHS[e["mech"]]["tonnage"]) * (1.0 - float(e["damage"]) * 0.5)
		k += 1
	if k == 0:
		return 0
	return int(round(v / k)) * 1000


## Risiko 1 bis 5: Kampfkraft der Gegner (mit Übermacht) im Verhältnis zur eigenen Lanze
func risk(enemies: Array) -> int:
	return _risk_level(enemy_strength(enemies) / lance_strength())


static func _risk_level(ratio: float) -> int:
	for b in [[0.55, 1], [0.8, 2], [1.05, 3], [1.35, 4]]:
		if ratio < b[0]:
			return b[1]
	return 5


func terrain_text(map_seed: int, enemy_count: int, env := "normal") -> String:
	var map := HexMap.new()
	map.woods_factor = Defs.ENV[env].get("woods", 1.0)
	map.water_factor = Defs.ENV[env].get("water", 1.0)
	map.mountains = Defs.ENV[env].get("mountains", false)
	map.city = Defs.ENV[env].get("city", false)
	var r := RandomNumberGenerator.new()
	r.seed = map_seed
	var keep: Array = [Defs.start_pos(0, 0, map.width, map.height)]
	for i in enemy_count:
		keep.append(Defs.start_pos(1, i, map.width, map.height))
	map.generate(r, keep)
	var woods := 0
	var heavy := 0
	var hills := 0
	var water := 0
	var bld := 0
	for i in map.terrain.size():
		match map.terrain[i]:
			HexMap.T.LIGHT_WOODS: woods += 1
			HexMap.T.HEAVY_WOODS: heavy += 1
			HexMap.T.WATER: water += 1
			HexMap.T.BUILDING: bld += 1
		if map.level[i] > 0:
			hills += 1
	if map.city:
		return "Stadt: Straßen, %d Gebäude, Parks" % bld
	var parts: Array = []
	if hills > 25:
		parts.append("viele Hügel")
	elif hills > 0:
		parts.append("Hügel")
	if heavy > 4:
		parts.append("dichter Wald")
	if woods + heavy > 22:
		parts.append("viel Wald")
	elif woods > 0:
		parts.append("lichter Wald")
	if water > 0:
		parts.append("ein Teich")
	return ", ".join(parts) if not parts.is_empty() else "offenes Gelände"


func enemy_text(e: Dictionary) -> String:
	var dmg: float = e["damage"]
	var state := "unbeschädigt"
	if dmg > 0.3:
		state = "schwer beschädigt"
	elif dmg > 0.12:
		state = "beschädigt"
	elif dmg > 0.0:
		state = "leicht beschädigt"
	state = e.get("state", state)
	var d: Dictionary = Defs.MECHS[e["mech"]]
	var veh: bool = d.get("vehicle", false)
	var kind := "Fahrzeug: " if veh else ""
	if d.get("infantry", false):
		return "Infanterie: %s, %d Mann (%s)" % [d["name"], d["zones"]["TR"]["troopers"], PILOT[e["pilot"]][0]]
	if d.get("motive", "") == "vtol":
		kind = "VTOL: "
	if e.get("nemesis", false):
		return "%s in einem %s (Veteran) – flieht unter halber Stärke" % [Act2.NEMESIS, d["name"]]
	var rv := rival(str(e.get("rival", "")))
	if not rv.is_empty():
		return "☠ ERZFEIND %s „%s“ in einem %s (%s) · Siege gegen ihn %d/%d" % [rv["name"], rv["callsign"], d["name"],
			PILOT[e["pilot"]][0], int(rv["wins"]), RIVAL_WINS]
	if e.get("boss", false) and act == 3:
		return "%s · %s (Veteran)" % [Act3.BOSS, d.name]
	if e.get("boss", false) and act == 2:
		return "%s in einem %s (Veteran)" % [Act2.NEMESIS, d["name"]]
	return "%s%s (%s), %s" % [kind, d["name"], PILOT[e["pilot"]][0], state]


## Beschreibung einer Station für das Vorschaufeld
func preview(n: Dictionary) -> String:
	# Seit 1.4.2 kurz: Gefahr, grobe Gegnerklassen und Gelände. Wetter, Besonderheiten und genaue Gegner
	# stehen erst in der Einsatzbesprechung (briefing_text).
	var lines: Array = []
	var t: String = n["type"]
	if not revealed(n) and t in ["contract", "elite", "boss", "event", "random"]:
		# Seit 1.4.3: Nur die Art ist bekannt. Details erst, wenn die Station direkt erreichbar ist.
		lines.append("%s %s%s" % [TYPE_ICONS[t], TYPE_NAMES[t].to_upper(), ": " + n["title"] if t == "boss" else ""])
		lines.append("Details erst, wenn die Station als Nächstes erreichbar ist. Die Gegner richten sich dann nach deiner Lanze.")
		if n.has("rival") and not rival(str(n["rival"])).is_empty():
			lines.append(rival_line(rival(str(n["rival"]))))
		return "\n".join(lines)
	match t:
		"start", "contract", "elite", "boss":
			var mis: String = n.get("mission", "")
			lines.append("%s %s%s: %s" % [TYPE_ICONS[t], ("FELDZUG" if n.get("campaign", false) else TYPE_NAMES[t].to_upper()),
				(" · " + Combat.MISSION_NAMES[mis].to_upper()) if mis != "" else "", n["title"]])
			var pty := party_of(str(n["client"]))
			lines.append("Auftraggeber: %s%s" % [n["client"], (" · Ruf bei %s %+d" % [PARTIES[pty], rep_of(pty)]) if pty != "" else ""])
			var bo := bonus_of(n)
			if not bo.is_empty():
				lines.append("Bonusziel: %s (+%d %%)" % [BONUS[bo["id"]][0], roundi(float(BONUS[bo["id"]][2]) * 100)])
			if n.get("campaign", false):
				lines.append("Zwei Kämpfe hintereinander ohne Werkstatt. Das Geld gibt es am Ende, Bergung nach jedem Kampf.")
			lines.append("Gegner: %s%s" % [rough_enemies(n["enemies"]), _brakk_note(n["enemies"])])
			for e in n["enemies"]:
				if not rival(str(e.get("rival", ""))).is_empty():
					lines.append(rival_line(rival(str(e["rival"]))))
			lines.append("Gelände: %s" % n.get("terrain", "?"))
			lines.append(_terms_line(n))
			lines.append("Risiko %s" % risk_dots(int(n["risk"])))
			if t == "elite":
				if n.get("over_budget", false):
					lines.append("Warnung · Brakk allein übersteigt das Budget für deine Lanze.")
				lines.append("Danach: neue Aktionskarte.")
		"event":
			lines.append("! EREIGNIS: %s" % n["title"])
			lines.append(event_description(n.event).hint)
		"random":
			lines.append("? ZUFALLSBEGEGNUNG")
			lines.append("Ereignis, Notruf, Hinterhalt oder fahrender Händler.")
		"workshop":
			if n.get("ship", false):
				lines.append("W LANDUNGSSCHIFF: Werkstatt, Markt, Quartiere")
				lines.append("Euer Schiff zwischen den Welten. " + ("Nächste Welt: %s." % Act2.world(int(n["row"]) + 2)["name"] if int(n["row"]) < 6 else "Hier landet ihr auf Valdris."))
			else:
				lines.append("W WERKSTATT")
			lines.append("Reparieren (Pz ₡ %d/P, Str ₡ %d/P), Umbau (kostenlos, nur neue Teile kosten), Pilot ausruhen (%s), Karte entfernen (%s)." %
				[PRICE_ARMOR, PRICE_STRUCTURE, money(PRICE_REST), money(PRICE_REMOVE_CARD)])
			lines.append("Handel: Munition, Ersatzteile, Schrott, Karten; Bergungsgut und Mechs verkaufen.")
			if n.row == MARKET_ROW:
				lines.append("Letzte Werkstatt vor dem Finale. Alle gegnerischen Mechs starten unbeschädigt.")
				if act == 3:
					lines.append("Der Mechmarkt ist direkt in der Werkstatt erreichbar.")
		"market", "mechmarket":
			lines.append("⚙ MECHMARKT")
			lines.append("Gebrauchte BattleMechs kaufen, eigene verkaufen. %s." % rep_text(market_party()))
	if encounters + 1 == rate_due_at and n["row"] == visited.size():
		if act == 3:
			lines.append("Danach fällig · Unterhalt und Löhne %s" % money(HomeBase.upkeep(self) + wages()))
		else:
			lines.append("Danach Rate fällig: %s" % money(rate() + wages() + fleet_cost()))
	return "\n".join(lines)


## Seit 3.0.0: Hinweis, wenn Brakk unter den Gegnern ist
static func _brakk_note(enemies: Array) -> String:
	for e in enemies:
		if e.get("nemesis", false):
			return " · BRAKK ist dabei"
	return ""


## Belohnung und Bergungsrecht in einer Zeile: „₡ 66.000 · ◆ 2 (je ◆ weniger +₡ 15.500)“
func _terms_line(n: Dictionary) -> String:
	var t := "%s · %s %d" % [money(n["reward"]), PICK, int(n["salvage"]) - int(use_loan(n))]
	if n.has("trade") and not negotiable(n):
		t += " (je %s weniger +%s)" % [PICK, money(n["trade"])]
	return t


static func risk_dots(r: int) -> String:
	return "●●●●●○○○○○".substr(5 - r, 5)


## Gewichtsklasse nach Tonnage (Brettspiel): L bis 35 t, M bis 55 t, S bis 75 t, ÜS ab 80 t
static func weight_class(tons: int) -> String:
	if tons <= 35:
		return "L"
	if tons <= 55:
		return "M"
	if tons <= 75:
		return "S"
	return "ÜS"


## Grobe Gegnerliste für die Vorschau: „2 Mechs (L, M) + 1 Fz (L)“
static func rough_enemies(enemies: Array) -> String:
	var mechs: Array = []
	var veh: Array = []
	var inf := 0
	var vtol := 0
	for e in enemies:
		var d: Dictionary = Defs.MECHS[e["mech"]]
		if d.get("infantry", false):
			inf += 1
			continue
		if d.get("motive", "") == "vtol":
			vtol += 1
			continue
		(veh if d.get("vehicle", false) else mechs).append(weight_class(d["tonnage"]))
	var order := ["L", "M", "S", "ÜS"]
	var sorter := func(a, b): return order.find(a) < order.find(b)
	mechs.sort_custom(sorter)
	veh.sort_custom(sorter)
	var parts: Array = []
	if not mechs.is_empty():
		parts.append("%d %s (%s)" % [mechs.size(), "Mech" if mechs.size() == 1 else "Mechs", ", ".join(mechs)])
	if not veh.is_empty():
		parts.append("%d Fz (%s)" % [veh.size(), ", ".join(veh)])
	if vtol > 0:
		parts.append("%d VTOL" % vtol)
	if inf > 0:
		parts.append("%d Inf" % inf)
	return " + ".join(parts)


## Einsatzbesprechung (seit 1.4.2): genaue Gegner, Umgebung mit Wirkung, Besonderheiten, Boss-Karten,
## Risiko und Übermacht mit der gerade gewählten Lanze
func briefing_text(n: Dictionary) -> String:
	var t: String = n["type"]
	var lines: Array = []
	lines.append("%s %s" % [TYPE_ICONS.get(t, "⚔"), n.get("title", "Kampf")])
	lines.append("Bei Einsatzbeginn")
	var mis: String = n.get("mission", "")
	var wave := reserve_turns(n)
	var later: Array = []
	for i in n["enemies"].size():
		var e: Dictionary = n["enemies"][i]
		var line := enemy_text(e) + (" · BOSS" if e.get("boss", false) else "") + (" · ZIEL" if e.get("target", false) else "")
		if wave.has(i):
			later.append("• Runde %d · %s" % [wave[i], line])
		else:
			lines.append("• " + line)
	lines.append("Reserve · keine" if later.is_empty() else "Reserve\n" + "\n".join(later))
	if n.get("over_budget", false):
		lines.append("Brakk übersteigt schon allein das Einsatzbudget.")
	for e in n["enemies"]:
		var rv := rival(str(e.get("rival", "")))
		if not rv.is_empty():
			lines.append("☠ %s „%s“ %s. %s" % [rv["name"], rv["callsign"], rv["grudge"],
				"Schlag ihn noch einmal: Dann ist er erledigt, es gibt %s Kopfgeld und seinen Mech als Trophäe." % money(rival_bounty(rv))
				if int(rv["wins"]) >= RIVAL_WINS - 1 else "Schlag ihn zweimal, dann ist er erledigt (Kopfgeld und sein Mech als Trophäe)."])
	lines.append("Gelände: %s" % n.get("terrain", "?"))
	var env: String = n.get("env", "normal")
	if env != "normal":
		# {env:…} wird in der Oberfläche zum Symbol
		lines.append("Umgebung: {env:%s} – %s" % [env, Defs.ENV[env].get("text", "")])
	else:
		lines.append("Umgebung: ruhig, keine Sondereffekte")
	if n.has("note"):
		lines.append("Besonderheit: %s" % n["note"])
	if t == "boss":
		lines.append("Alle gegnerischen Mechs starten unbeschädigt, auch die Verstärkung.")
		if act == 2 and flags.get("route", false):
			lines.append("Piratenfunk · VTOL zwei Runden später." if _has_vtol(n) else "Piratenfunk · Brakk verliert Scharfschütze.")
		for c in boss_cards(n):
			lines.append("Boss-Karte %s: %s" % [BOSS_CARDS[c][0], String(BOSS_CARDS[c][1]).replace("Ruk", boss_title())])
	if n.get("campaign", false):
		lines.append("Feldzug: Etappe %d von %d. Zwischen den Etappen keine Werkstatt; das Geld gibt es nach der letzten." %
			[int(n.get("stage", 0)) + 1, Act2.CAMPAIGN_STAGES])
	if n.has("reward"):
		lines.append(_terms_line(n))
	if negotiable(n):
		lines.append("Vertrag: %s%s" % [terms_text(n), " (unterschrieben)" if n.get("terms_locked", false) else ""])
	if act == 2 and t == "boss":
		lines.append(Act2.FINAL[act2_path]["intro"])
	var own := lance().size()
	var strength := lance_strength()
	if use_loan(n):
		own += 1
		strength += unit_strength(Defs.MECHS["falcon"]["tonnage"], 1.0, 4)
	var ratio := enemy_strength(n["enemies"]) / strength
	var r := _risk_level(ratio)
	lines.append("Risiko %s mit dieser Lanze%s" % [risk_dots(r),
		" · Übermacht %d gegen %d (Fz zählen halb)" % [n["enemies"].size(), own] if enemy_count(n["enemies"]) > maxi(1, own) else ""])
	if r == 5:
		lines.append("Kampfkraft inkl. Reserven · Gegner zu eigener Lanze ca. %.2f zu 1" % ratio)
	if n.has("transport"):
		lines.append("Transportlimit · %d t für die gesamte Lanze" % n.transport)
	if n.get("special_goal", false):
		lines.append(Act3.goal_text(home.contract))
	match mis:
		_ when Act3.BRIEF.has(mis):
			lines.append(Act3.BRIEF[mis])
		"assassinate":
			lines.append("Sieg: Attentat. Sobald das Ziel ausgeschaltet ist, ist der Kampf gewonnen. Die übrigen Gegner ziehen dann ab und lassen nur ihre Wracks zurück.")
		"recon":
			lines.append("Sieg: Aufklärung. 3 markierte Felder erkunden (die Bewegung darauf oder daneben beenden), dann eine Einheit an den eigenen Kartenrand unten bringen. Höchstens %d Bergungsteil, dafür mehr Geld." % RECON_SALVAGE)
		"hold":
			lines.append("Sieg: Stellung halten. Am Ende von Runde %d muss eine eigene Einheit im gelben Gebiet stehen. Ein Teil der Gegner kommt erst in Runde %d. Steht dort niemand, ist der Auftrag gescheitert: keine Belohnung, kein Game Over." % [HOLD_TURNS, HOLD_WAVE_TURN])
	if mis != "":
		lines.append("Alle Gegner auszuschalten gewinnt immer.")
	else:
		if t == "boss":
			lines.append("Sieg: Ruk ausschalten, seine Leibwache flieht dann." if act == 1 else "Sieg: Brakk ausschalten, seine Lanze flieht dann.")
		else:
			lines.append("Sieg: alle Gegner ausschalten%s." % (" (Brakk zählt, sobald er flieht)" if _brakk_note(n["enemies"]) != "" else ""))
	var bt := bonus_text(n)
	if bt != "":
		lines.append("Bonusziel: " + bt)
	return "\n".join(lines)


# =====================================================================
# Seit 3.4.0: Chronik am Ende eines Laufs
# =====================================================================

func _chron_add(key: String, v: int) -> void:
	chron[key] = int(chron.get(key, 0)) + v


## Zeilen der Chronik: Kämpfe, Schaden, Geld, bester Pilot, Gefallene, Weg
func chronicle_lines() -> Array:
	var out: Array = []
	var f := int(chron.get("fights", 0))
	if unit_name != "":
		out.append("Truppe: " + unit_name)
	out.append("Kämpfe: %d · gewonnen %d · Rückzüge %d · Bonusziele %d" % [f, wins, int(chron.get("retreats", 0)), int(chron.get("bonus", 0))])
	for rv in rivals:
		out.append("☠ Erzfeind %s „%s“: %s" % [rv["name"], rv["callsign"], "bezwungen" if rv["status"] == "defeated" else "%d/%d Siege, lauert noch" % [int(rv["wins"]), RIVAL_WINS]])
	out.append("Gegner besiegt: %d · Schaden ausgeteilt %d · eingesteckt %d" % [int(chron.get("kills", 0)), int(chron.get("dmg_out", 0)), int(chron.get("dmg_in", 0))])
	out.append("Verdient: %s · Restschuld %s · Mechs im Hangar %d" % [money(int(chron.get("earned", 0))), money(debt), hangar.size()])
	var best := ""
	var best_k := -1
	for p in pilots:
		if int(p["kills"]) > best_k:
			best_k = int(p["kills"])
			best = "%s (%d Abschüsse, Schütze %d, Steuern %d)" % [pilot_label(p), int(p["kills"]), int(p["gunnery"]), int(p["piloting"])]
	for fl in chron.get("fallen", []):
		if int(fl[1]) > best_k:
			best_k = int(fl[1])
			best = "%s (%d Abschüsse, gefallen)" % [fl[0], int(fl[1])]
	if best != "":
		out.append("Bester Pilot: " + best)
	for fl in chron.get("fallen", []):
		out.append("Gefallen: %s%s" % [fl[0], (" bei „%s“" % fl[2]) if String(fl[2]) != "" else ""])
	var counts := {}
	for id in visited:
		var nd := node(id)
		if nd.is_empty():
			continue
		var t: String = nd["type"]
		counts[t] = int(counts.get(t, 0)) + 1
	var parts: Array = []
	for t in ["contract", "elite", "random", "event", "workshop", "mechmarket", "boss"]:
		if counts.has(t):
			parts.append("%s %s %d" % [TYPE_ICONS.get(t, ""), TYPE_NAMES.get(t, t), counts[t]])
	if not parts.is_empty():
		out.append("Weg: " + " · ".join(parts))
	var dn: Array = []
	for id in flags.get("deeds", []):
		if Meta.DEEDS.has(id):
			dn.append(Meta.DEEDS[id][0])
	if not dn.is_empty():
		out.append("★ Ehrentaten: " + ", ".join(dn))
	if game_over != "":
		out.append("Ende: " + game_over)
	return out


# =====================================================================
# Seit 3.4.0: Bonusziele je Auftrag
# =====================================================================

## id: [Name, Text (mit %d für den Wert), Zuschlag auf die Belohnung]
const BONUS := {
	"no_loss": ["Keine Verluste", "kein eigener Mech scheidet aus", 0.10],
	"fast": ["Schneller Sieg", "Sieg bis Zug %d", 0.15],
	"unhurt": ["Unverletzt", "kein Pilot der Lanze wird getroffen", 0.10],
	"city": ["Gebäude schonen", "höchstens %d Gebäude stürzen ein", 0.10],
}
const BONUS_CITY_MAX := 2


## Bonusziel eines Kontrakts oder Elite-Auftrags (fest je Station, eigener Würfel). {} = keins.
func bonus_of(n: Dictionary) -> Dictionary:
	if not n["type"] in ["contract", "elite"] or n.get("client", "") == "niemand":
		return {}
	if n.has("bonus"):
		return n["bonus"]
	var br := RandomNumberGenerator.new()
	br.seed = hash("%d/%s/bonus" % [rng.seed, n["id"]])
	var pool: Array = ["no_loss", "unhurt"]
	var mis: String = n.get("mission", "")
	if mis != "hold" and mis != "recon":
		pool.append("fast")
	if n.get("env", "normal") == "city":
		pool.append("city")
	var id: String = pool[br.randi_range(0, pool.size() - 1)]
	var b := {"id": id, "value": 0}
	if id == "fast":
		b["value"] = clampi(5 + n.get("enemies", []).size(), 6, 10)
	elif id == "city":
		b["value"] = BONUS_CITY_MAX
	n["bonus"] = b
	return b


func bonus_text(n: Dictionary) -> String:
	var b := bonus_of(n)
	if b.is_empty():
		return ""
	var d: Array = BONUS[b["id"]]
	var txt: String = d[1] % b["value"] if String(d[1]).contains("%d") else d[1]
	return "%s – %s (+%d %% Belohnung)" % [d[0], txt, roundi(float(d[2]) * 100)]


## Bonusziel erfüllt? own: eigene Einheiten des Gefechts
static func bonus_met(b: Dictionary, c: Combat, own: Array, hurt: bool) -> bool:
	match String(b.get("id", "")):
		"no_loss":
			for u in own:
				if (u as Mech).is_out():
					return false
			return true
		"fast":
			return c.turn <= int(b["value"])
		"unhurt":
			return not hurt
		"city":
			return c.map.collapsed <= int(b["value"])
	return false


## Stellung halten: Indizes der Gegner, die erst in Runde HOLD_WAVE_TURN kommen (die zweite Hälfte)
static func _hold_wave(n: Dictionary) -> Array:
	var out: Array = []
	if n.get("mission", "") != "hold":
		return out
	var k: int = n["enemies"].size()
	for i in range(ceili(k / 2.0), k):
		out.append(i)
	return out


## Aufklärung: drei Felder in der gegnerischen Hälfte, links, Mitte und rechts (fest je Karte)
static func recon_marks(map_seed: int) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = map_seed ^ 0x2EC0
	var out: Array = []
	for band in [[1, 4], [5, 9], [10, 13]]:
		out.append(Vector2i(r.randi_range(band[0], band[1]), r.randi_range(3, 8)))
	return out


static func _has_vtol(n: Dictionary) -> bool:
	for e in n.get("enemies", []):
		if e.get("wave", false) and Defs.MECHS[e["mech"]].get("motive", "") == "vtol":
			return true
	return false


func reserve_turns(n: Dictionary) -> Dictionary:
	var wave := {}
	for i in _hold_wave(n):
		wave[i] = HOLD_WAVE_TURN
	for i in n["enemies"].size():
		var e: Dictionary = n["enemies"][i]
		if e.get("wave", false):
			var delay: bool = flags.get("route", false) and Defs.MECHS[e["mech"]].get("motive", "") == "vtol"
			wave[i] = Act2.FINAL_WAVE_TURN + (2 if delay else 0)
	return wave


func boss_cards(n := {}) -> Array:
	if act == 3:
		return ["sharpshooter"]
	# Seit 3.0.0: Brakk kennt deinen Mech (Scharfschütze) und flieht im Finale nicht mehr
	if act == 2:
		return [] if flags.get("route", false) and not _has_vtol(n) else ["sharpshooter"]
	var out := ["coward"]
	if not flags.get("intel", false):
		out.append("sharpshooter")
	return out


# =====================================================================
# Station betreten
# =====================================================================

## Station wählen. Gibt zurück, was die Oberfläche zeigen soll:
## {"kind": "fight"|"event"|"workshop"|"market"|"trader", ...}
func enter(id: String) -> Dictionary:
	if act == 3 and (not can_enter(id) or encounters != visited.size() or (encounters == BOSS_ROW and home.successor == "")):
		return {}
	var n := node(id)
	if n["type"] in FIGHTS and lance().is_empty():
		return {"kind": "no_lance"}
	if n.get("over_budget", false):
		var alternatives := reachable().filter(func(other): return other["type"] != "elite")
		RunLog.line("Elite | %s | Brakk über Budget | Alternativen %d" % [id, alternatives.size()])
	position = id
	visited.append(id)
	match n["type"]:
		"start", "contract", "elite", "boss":
			return briefing(n)
		"event":
			return {"kind": "event", "event": n["event"]}
		"workshop":
			# Seit 3.3.0: jede Werkstatt hat Handel (früher Schwarzmarkt), also auch Karten
			if not n.has("offer"):
				n["offer"] = _card_offer(2)
			var done := advance_jobs(true)
			if not done.is_empty():
				done.push_front("Die Werkstatt erledigt deine laufenden Aufträge sofort:")
				save()
			return {"kind": "workshop", "lines": done}
		"market", "mechmarket":
			# alte Spielstände: eine Station „market“ öffnet den Mechmarkt
			mech_offers(n)
			return {"kind": "mechmarket"}
		"random":
			var x := rng.randf()
			if x < 0.5:
				var pool: Array = _random_events()
				var ev: String = pool[rng.randi_range(0, pool.size() - 1)]
				n["event"] = ev
				return {"kind": "event", "event": ev}
			if x < 0.8:
				n["title"] = "Hinterhalt"
				if x >= 0.6 and n.row >= 2 and cfg.missions > 0:
					var available := Encounters.SURPRISES.duplicate()
					for prev in visited:
						var mission: String = node(prev).get("mission", "")
						available = available.filter(func(d): return d[1] != mission)
					if available.is_empty():
						available = Encounters.SURPRISES
					var alert: Array = available[rng.randi_range(0, available.size() - 1)]
					n.title = alert[0]
					n.mission = alert[1]
					n.note = alert[2]
				n["client"] = "niemand"
				n["enemies"] = _enemies_for(n["row"], false)
				n["reward"] = 22000 if n.has("mission") else 15000
				n["salvage"] = 2
				n["map_seed"] = rng.randi()
				n["risk"] = risk(n["enemies"])
				return briefing(n)
			n["offer"] = _card_offer(3)
			n["trader"] = true
			return {"kind": "trader"}
	return {}


## Vor jedem Kampf (seit 1.4.2): Einsatzbesprechung. Dort wählt man Mechs und Piloten,
## danach startet prepare_fight das Gefecht.
func briefing(n: Dictionary) -> Dictionary:
	if n.type == "boss" and not n.get("serviced", false) and visited.size() == ROWS \
			and node(visited[-2]).get("type", "") != "workshop":
		# Auf alten Karten konnte die vorletzte Station noch ein Kampf oder Markt sein.
		if not n.has("offer"):
			n.offer = _card_offer(2)
		var done := advance_jobs(true)
		save()
		return {"kind": "workshop", "lines": done}
	if act >= 2 and n["type"] == "boss" and not n.has("final_roster"):
		_fill_enemies(n)
		n["final_roster"] = available_count()
	if n.type == "boss":
		_ready_boss_mechs(n)
		n.risk = risk(n.enemies)
	return {"kind": "briefing", "node": n}


## Zurück in Werkstatt, Schwarzmarkt oder zum Händler, solange noch keine neue Station betreten ist
func can_return() -> bool:
	if position == "" or encounters < visited.size() or game_over != "" or act_done:
		return false
	var n := current()
	return n["type"] in ["workshop", "market", "mechmarket"] or n.get("trader", false)


## Station wieder öffnen (zählt nicht als neue Begegnung). Die Werkstatt erledigt dabei laufende Aufträge.
func reopen() -> Dictionary:
	if not can_return():
		return {}
	var n := current()
	if n.get("trader", false):
		return {"kind": "trader", "reopen": true}
	if n["type"] == "workshop":
		var done := advance_jobs(true)
		if not done.is_empty():
			done.push_front("Die Werkstatt erledigt deine laufenden Aufträge sofort:")
			save()
		return {"kind": "workshop", "lines": done, "reopen": true}
	return {"kind": "mechmarket", "reopen": true}


## Nach dem Laden: die angefangene Station wieder öffnen ({} = Pfad-Bildschirm)
func resume() -> Dictionary:
	if position == "" or encounters >= visited.size():
		return {}
	var n := current()
	# Seit 3.1.0: ein laufendes Gefecht geht genau dort weiter, wo es war
	if not combat_snap.is_empty() and not pending_fight.is_empty() and pending_fight.get("node", "") == n["id"] \
			and not n.get("fought", false):
		return {"kind": "combat_resume"}
	if n.get("fought", false) or n.get("event_done", false) and not n.has("enemies"):
		return {"kind": "finish"}
	if n.has("enemies"):
		return briefing(n)
	if n.has("event"):
		return {"kind": "event", "event": n["event"]}
	if n.get("trader", false):
		return {"kind": "trader"}
	if n["type"] == "workshop":
		return {"kind": "workshop"}
	if n["type"] in ["market", "mechmarket"]:
		return {"kind": "mechmarket"}
	return {"kind": "finish"}


func _card_offer(k: int) -> Array:
	var out: Array = []
	var pool: Array = Cards.REWARD_POOL.duplicate()
	for i in k:
		if pool.is_empty():
			break
		var c: String = pool[rng.randi_range(0, pool.size() - 1)]
		pool.erase(c)
		out.append(c)
	return out


## Seit 3.1.0: Gefechtsstand sichern (nach jeder Eingabe). Schreibt den ganzen Spielstand.
func save_combat(c: Combat) -> void:
	if pending_fight.is_empty():
		return
	combat_snap = Snapshot.save_combat(c)
	save()


## Seit 3.1.0: gesichertes Gefecht wiederherstellen (null, wenn keins da oder unlesbar)
func restore_combat() -> Combat:
	if combat_snap.is_empty():
		return null
	var c := Snapshot.load_combat(combat_snap)
	if c == null:
		combat_snap = {}
	return c


const SPECIALTIES := {
	"scout": ["Späher", "+2 Initiative bei Aufklärung und Attentat"],
	"guard": ["Bollwerk", "Steuern −1 bei Stellung halten und Bosskämpfen"],
	"ace": ["Duellant", "Schütze −1 gegen Eliteaufgebote"],
	"close": ["Nahschütze", "Waffenangriffe aus bis zu drei Feldern Entfernung −1 auf den Zielwert"],
	"rescue": ["Einsatzretter", "Bei Geleit, Evakuierung und Sabotage +1 Initiative und Steuern −1"],
	"thermal": ["Wärmetechniker", "Ab 5 Hitze zu Rundenbeginn wird ein zusätzlicher Punkt Hitze abgebaut"],
}
const SPECIALTY_COST := 6
const BOND_WINS := 3


func specialize(pi: int, role: String) -> String:
	if prologue_lock():
		return PROLOGUE_MSG
	var p: Dictionary = pilots[pi]
	if p.has("role") or not SPECIALTIES.has(role) or p["xp"] < SPECIALTY_COST:
		return "Diese Spezialisierung ist nicht verfügbar."
	p["role"] = role
	p["xp"] -= SPECIALTY_COST
	save()
	return "%s · %s" % [p["name"], SPECIALTIES[role][0]]


# Laufende Nummern verhindern, dass ein neuer Pilot die Bindung eines Namensvetters erbt.
func _crew_id(p: Dictionary) -> int:
	if not p.has("crew_id"):
		flags["last_crew_id"] = int(flags.get("last_crew_id", 0)) + 1
		p["crew_id"] = flags["last_crew_id"]
	return int(p["crew_id"])


func bond(p: Dictionary, other: Dictionary) -> int:
	return int(p.get("bonds", {}).get(other.get("crew_id", -1), 0))


func _bond_win(crew: Array, lines: Array) -> void:
	for i in crew.size():
		var a: Dictionary = crew[i]
		for b in crew.slice(i + 1):
			var count := bond(a, b) + 1
			for member in [a, b]:
				if not member.has("bonds"):
					member["bonds"] = {}
			a["bonds"][_crew_id(b)] = count
			b["bonds"][_crew_id(a)] = count
			if count == BOND_WINS:
				lines.append("%s und %s sind eingespielt. Gemeinsam geben sie der Lanze +1 Initiative." % [a["name"], b["name"]])


func paired() -> bool:
	var team := lance()
	for a in team:
		for b in team:
			if bond(pilots[a[0]], pilots[b[0]]) >= BOND_WINS:
				return true
	return false


func sabotage_penalty() -> int:
	return 4 if flags.get("sapper") == act else 2


func preparations() -> Dictionary:
	return {
		"sabotage": "Funksabotage · Boss hat jede Runde −%d Initiative%s" %
			[sabotage_penalty(), " (Hilfe des Piraten)" if flags.get("sapper") == act else ""],
		"intel": "Aufklärung · +1 Initiative für die Lanze im Bosskampf",
		"repair": "Feldreparatur · bis zu %d Punkte Frontpanzerung pro eigenem Mech%s" %
			[16 if flags.get("mechanics") == act else 8, " (Hilfe des Konvois)" if flags.get("mechanics") == act else ""]
	}


func _patch_front(m: Mech, amount: int) -> void:
	for z in ["MT", "KO", "LT", "RT", "LB", "RB", "LA", "RA"]:
		var zone: Dictionary = m.zones[z]
		if zone["destroyed"]:
			continue
		var add := clampi(int(zone["armor_max"]) - int(zone["armor"]), 0, amount)
		zone["armor"] += add
		amount -= add
		if amount == 0:
			break


func use_loan(n: Dictionary) -> bool:
	return n.get("loan", false) and int(n.get("final_roster", 0)) == 1 and lance().size() == 1


## Gefecht vorbereiten: Mechs und Optionen für Combat.setup_custom
func prepare_fight(n: Dictionary) -> Dictionary:
	if act == 3 and (lance_tons() > int(n.get("transport", 999)) or (n.type == "boss" and home.successor == "")):
		return {"kind": "blocked"}
	sync_burdens()
	_ready_boss_mechs(n)
	var prep: String = n.get("prep", "") if n["type"] == "boss" else ""
	# Die Lanze: jeder einsatzbereite Pilot mit seinem Mech, Aktionskarten nur für den Hauptpiloten
	var mine: Array = []
	var lance_map: Array = []
	var main_idx := -1
	for e in lance():
		var m := Mech.from_state(hangar[e[1]])
		var p: Dictionary = pilots[e[0]]
		m.gunnery = p["gunnery"]
		m.piloting = p["piloting"]
		# Seit 3.12.0: Die Karten spielt die ganze Lanze; es zählt die Taktik des Kommandeurs (Hauptpilot)
		m.tactics = int(pilots[0].get("tactics", 0))
		m.injuries = p["injuries"]
		# Seit 3.12.0: Initiative des Piloten
		m.set_meta("init_pilot", int(p.get("initiative", 0)))
		# Seit 3.7.0: Funksprüche unter dem Rufnamen (sonst dem Vornamen)
		m.set_meta("radio", radio_name(p))
		# Seit 3.10.0: Merkmale und Moral
		m.set_meta("traits", traits_of(p))
		m.set_meta("specialty", p.get("role", ""))
		var mm := morale_mods(morale_of(p))
		m.gunnery += mm[0]
		m.piloting += mm[1]
		match p.get("role", ""):
			"scout":
				if n.get("mission", "") in ["recon", "assassinate"]:
					m.set_meta("init_pilot", int(m.get_meta("init_pilot")) + 2)
			"guard":
				if n.get("mission", "") == "hold" or n["type"] == "boss":
					m.piloting -= 1
			"ace":
				if n["type"] == "elite":
					m.gunnery -= 1
			"rescue":
				if n.get("mission", "") in ["escort", "evac", "sabotage"]:
					m.piloting -= 1
					m.set_meta("init_pilot", int(m.get_meta("init_pilot")) + 1)
		if prep == "repair":
			_patch_front(m, 16 if flags.get("mechanics") == act else 8)
		if e[0] == 0:
			main_idx = mine.size()
		mine.append(m)
		lance_map.append(e)
	if mine.is_empty():
		return {"kind": "no_lance"}
	if use_loan(n):
		var loan := Mech.create("falcon")
		loan.set_meta("radio", "Leihpilot")
		loan.gunnery = 4
		loan.piloting = 5
		mine.append(loan)
	var enemies: Array = []
	var frng := RandomNumberGenerator.new()
	frng.seed = hash(n["id"]) ^ rng.seed
	var boss_index := -1
	var opts_rivals := {}
	for i in n["enemies"].size():
		var e: Dictionary = n["enemies"][i]
		var m := Mech.create(e["mech"])
		m.gunnery = PILOT[e["pilot"]][1]
		m.piloting = PILOT[e["pilot"]][2]
		m.set_meta("init_pilot", ENEMY_INIT.get(e["pilot"], 0))
		if float(e["damage"]) > 0.0:
			m.predamage(frng, float(e["damage"]))
		if e.get("boss", false):
			boss_index = i
			if prep == "sabotage":
				m.set_meta("init_pilot", int(m.get_meta("init_pilot")) - sabotage_penalty())
		if e.get("nemesis", false) or (e.get("boss", false) and act == 2):
			m.short_name = Act2.NEMESIS
		if e.get("boss", false) and act == 3:
			m.short_name = Act3.BOSS
		# Seit 3.9.0: Erzfeind unter seinem Rufnamen
		var rv := rival(str(e.get("rival", "")))
		if not rv.is_empty():
			m.short_name = rv["callsign"]
			if not opts_rivals.has(i):
				opts_rivals[i] = {"id": rv["id"], "callsign": rv["callsign"], "name": rv["name"], "meet": int(rv["meets"]),
					"taunt": RIVAL_TAUNTS[absi(hash([rv["id"], int(rv["meets"])])) % RIVAL_TAUNTS.size()]}
		enemies.append(m)
	var opts := {"decks": {main_idx: deck.duplicate()}} if main_idx >= 0 else {}
	# Seit 3.12.0: Ehrenbaum „Volle Hand“ (+1 Karte) und „Lagebild“/„Gefechtsführung“ (Initiative)
	opts["draw"] = int(cfg["draw"]) + int(meta_bon.get("hand", 0))
	opts["init_bonus"] = [int(meta_bon.get("init1", 0)) + int(meta_bon.get("init2", 0)), 0]
	if paired():
		opts["init_bonus"][0] += 1
	if prep == "intel":
		opts["init_bonus"][0] += 1
	opts["salvage_allowed"] = n["type"] != "start" and n.get("mission", "") != "recon"
	opts["psr_base"] = int(cfg["psr_base"])
	# Seit 3.7.0: Zwangsrückzug der Gegner (nicht im ersten Kampf: der Piratenmech gehört zur Geschichte)
	opts["withdraw"] = [false, bool(cfg.get("withdraw", true)) and n["type"] != "start"]
	opts["undo"] = int(meta_bon.get("undo", 0))
	if not opts_rivals.is_empty():
		opts["rivals"] = opts_rivals
	if n["type"] == "start":
		var um: Mech = enemies[0]
		um.zones["RB"]["armor"] = 0
		for weapon in um.weapons():
			if Defs.WEAPONS[weapon.id].get("ammo", false):
				um.limit_ammo(weapon.id, 2)
		um.injuries = 2
		opts["map"] = "spaceport"
		opts["positions"] = [[Vector2i(7, 15), Vector2i(5, 15), Vector2i(9, 15), Vector2i(3, 15)].slice(0, mine.size()), [Vector2i(6, 3)]]
	else:
		opts["map_seed"] = n.get("map_seed", 0)
		opts["env"] = n.get("env", "normal")
	if boss_index >= 0:
		opts["boss"] = boss_index
		opts["boss_name"] = boss_title()
		opts["boss_cards"] = boss_cards(n)
	# Seit 3.0.0: Brakk flieht unter halber Stärke; Verstärkung im Finale; Vorschuss aus der Verhandlung
	var wave := reserve_turns(n)
	for i in n["enemies"].size():
		var e: Dictionary = n["enemies"][i]
		if e.get("nemesis", false):
			opts["nemesis"] = i
	if not wave.is_empty():
		opts["reserve"] = wave
	if negotiable(n) and not n.get("terms_locked", false):
		n["terms_locked"] = true
		var adv := advance_amount(n)
		if adv > 0:
			var first := roundi(adv / 3.0)
			_book(first, "Vorschuss Start")
			n["advance_paid"] = first
			n["advance_due"] = adv - first
	var mis: String = n.get("mission", "")
	if mis != "":
		opts["mission"] = mis
		match mis:
			"escort":
				opts.objectives = [Vector2i(7, 13), Vector2i(6, 11), Vector2i(7, 9), Vector2i(8, 7)]
			"evac":
				opts.objectives = [Vector2i(7, 7)]
			"sabotage":
				opts.objectives = [Vector2i(4, 6), Vector2i(10, 7)]
			"defense":
				opts.hold = {"center": Vector2i(7, 11), "turns": 0}
			"assassinate":
				for i in n["enemies"].size():
					if n["enemies"][i].get("target", false):
						opts["target"] = i
			"recon":
				opts["objectives"] = recon_marks(int(n.get("map_seed", 0)))
			"hold":
				opts["hold"] = {"center": HOLD_CENTER, "turns": HOLD_TURNS}
	pending_fight = {"node": n["id"], "enemies": n["enemies"], "lance": lance_map, "loan": use_loan(n)}
	combat_snap = {}
	return {"kind": "fight", "mine": mine, "enemies": enemies, "opts": opts, "node": n}


## Nach dem Gefecht: Zustand übernehmen, Belohnung, Bergungsliste.
## Gibt {"won": bool, "reward": int, "salvage": [...], "picks": n, "card": bool, "lines": [...]} zurück.
func after_fight(c: Combat) -> Dictionary:
	var n := node(pending_fight.get("node", position))
	var lmap: Array = pending_fight.get("lance", [[0, active]])
	var own: Array = c.team_units(0, false).slice(0, lmap.size())
	var main_unit: Mech = null
	for i in own.size():
		if i < lmap.size() and int(lmap[i][0]) == 0:
			main_unit = own[i]
	var kills_before := {}
	var inj_before := {}
	var names_before: Array = []
	for p in pilots:
		kills_before[p["name"]] = int(p["kills"])
		inj_before[p["name"]] = int(p["injuries"])
		names_before.append(p["name"])
	var fought: Array = []
	for i in own.size():
		if i < lmap.size():
			fought.append([String(pilots[int(lmap[i][0])]["name"]), own[i]])
	var out := _after_fight(c)
	if act == 3 and game_over == "":
		Act3.record_result(self, n, c.result == 0, out)
	if game_over == "":
		_rival_after(c, n, out)
		_pilots_after(c, out, fought, inj_before, names_before)
	_callsigns(kills_before, out)
	_fight_deeds(c, n, own, main_unit, out)
	return out


func _after_fight(c: Combat) -> Dictionary:
	# Seit 3.12.0: Mech-Kodex: gesehene und besiegte Gegner, eigene Mechs im Einsatz
	var cx := {"seen": [], "killed": [], "owned": []}
	for u in c.team_units(1, false):
		cx["seen"].append((u as Mech).id)
		if (u as Mech).is_out():
			cx["killed"].append((u as Mech).id)
	for u in c.team_units(0, false):
		cx["owned"].append((u as Mech).id)
	Meta.codex_record(cx)
	var n := node(pending_fight.get("node", position))
	var lmap: Array = pending_fight.get("lance", [[0, active]])
	var own: Array = c.team_units(0, false).slice(0, lmap.size())
	var out := {"won": c.result == 0, "reward": 0, "salvage": [], "picks": 0, "card": false, "lines": [], "xp": 0}
	var borrowed: bool = pending_fight.get("loan", false)
	var due := int(n.get("advance_due", 0))
	if due > 0:
		n.erase("advance_due")
		if c.result == 0 or not c.mission_credit.is_empty() or (c.first_contact > 0 and c.turn > c.first_contact):
			_book(due, "Vorschuss Einsatz")
			n["advance_paid"] += due
			out["lines"].append("Restvorschuss ausgezahlt · %s." % money(due))
		else:
			out["lines"].append("Ohne umkämpfte Runde oder Missionsfortschritt entfällt der Restvorschuss.")
	# Zustand übernehmen: Mechs so beschädigt, wie sie sind, Verletzungen je Pilot
	var refs: Array = []
	var dead: Array = []
	var main_unit: Mech = null
	var hurt := false
	for i in own.size():
		var m: Mech = own[i]
		var pi: int = lmap[i][0]
		var hi: int = lmap[i][1]
		var p: Dictionary = pilots[pi]
		refs.append(p)
		if m.injuries + int(c.post_injuries.get(m.uid, 0)) > int(p["injuries"]):
			hurt = true
		p["injuries"] = mini(6, m.injuries + int(c.post_injuries.get(m.uid, 0)))
		if m.pilot_dead() or int(p["injuries"]) >= 6:
			dead.append(p)
		if pi == 0:
			main_unit = m
		m.injuries = 0
		# Seit 3.4.0: Notausstieg. Gewonnen: der verlassene Mech wird geborgen. Verloren: Plünderer
		# nehmen Panzerung, Waffen und Munition, das Wrack schleppt Voss zurück.
		if m.ejected:
			if c.result == 0:
				out["lines"].append("%s: Der verlassene %s wird geborgen." % [p["name"], m.name])
			else:
				m.strip_wreck()
				out["lines"].append("%s: Der verlassene %s wird geplündert. Voss schleppt das Wrack zurück, ohne Panzerung, Waffen und Munition." % [p["name"], m.name])
		hangar[hi] = m.to_state()
	pending_fight = {}
	combat_snap = {}
	n["fought"] = true
	_chron_add("fights", 1)
	_chron_add("dmg_out", int(c.dmg_taken[1]))
	_chron_add("dmg_in", int(c.dmg_taken[0]))
	if c.retreated == 0:
		_chron_add("retreats", 1)
	# Erfahrung: wer den Gegner ausgeschaltet hat; ohne Schützen (Hitze) der Hauptpilot.
	# Seit 2.0.0 zählt jeder besiegte Gegner, auch bei Rückzug oder Niederlage.
	var kills := 0
	var gain := {}
	var brakk_seen := false
	for u in c.team_units(1, false):
		var em: Mech = u
		if em.has_meta("nemesis"):
			brakk_seen = true
		if not em.is_out() or (em.has_meta("fled") and not em.has_meta("withdrew")):
			continue
		kills += 1
		_chron_add("kills", 1)
		var by: int = c.kill_by.get(em.uid, int(em.get_meta("last_by", -1)))
		if borrowed and by == c.team_units(0, false).back().uid:
			continue
		var who: Dictionary = pilots[0]
		for i in own.size():
			if (own[i] as Mech).uid == by:
				who = refs[i]
		if dead.has(who):
			who = pilots[0]
		gain[who["name"]] = int(gain.get(who["name"], 0)) + int(cfg["kill_xp"])
		who["kills"] = int(who["kills"]) + 1
	if dead.has(pilots[0]):
		if bool(cfg["main_death"]):
			game_over = "Dein Pilot ist tot."
			return out
		# Einstellung (seit 2.0.0): der eigene Pilot überlebt schwer verletzt
		dead.erase(pilots[0])
		pilots[0]["injuries"] = 5
		out["lines"].append("Du wirst schwer verletzt aus dem Cockpit gezogen und überlebst knapp (Verletzungen 5/6).")
	# Ein aktiver Beitrag zählt auch bei einem geordneten Rückzug.
	var part := int(cfg["part_xp"])
	var crew: Array = []
	for i in refs.size():
		var p: Dictionary = refs[i]
		var uid: int = own[i].uid
		var objective := c.mission_credit.has(uid)
		if dead.has(p) or not (c.engaged.has(uid) or objective):
			continue
		crew.append(p)
		gain[p["name"]] = int(gain.get(p["name"], 0)) + part + (1 if objective else 0)
		if objective:
			out["lines"].append("%s · Missionsbeitrag +1 XP." % p["name"])
	if c.result == 0:
		_bond_win(crew, out["lines"])
	for p in dead:
		out["lines"].append("%s ist gefallen." % p["name"])
		var fl: Array = chron.get("fallen", [])
		fl.append([p["name"], int(p["kills"]), n.get("title", "")])
		chron["fallen"] = fl
		var di := pilots.find(p)
		pilots.remove_at(di)
	if not dead.is_empty():
		rescale_path()
	if brakk_seen:
		# Seit 3.0.0: Brakk kehrt zurück, jedes Mal besser ausgerüstet
		flags["brakk"] = int(flags.get("brakk", 0)) + 1
		var bm: Mech = null
		for u in c.team_units(1, false):
			if (u as Mech).has_meta("nemesis"):
				bm = u
		if bm != null and bm.has_meta("fled"):
			out["lines"].append("%s ist geflohen. Er kommt wieder, mit einem besseren Mech." % Act2.NEMESIS)
		elif bm != null and bm.is_out():
			out["lines"].append("Brakks Leute ziehen ihn aus dem Wrack. Er entkommt, aber sein Mech bleibt liegen.")
	# Seit 3.3.0: Ruf bei der Partei des Auftraggebers
	var party := party_of(str(n.get("client", ""))) if n["type"] in ["contract", "elite"] else ""
	if party != "":
		var dr := rep_change(n, c.result == 0, c.mission_failed or c.retreated == 0 or (c.result != 0 and main_unit != null and main_unit.ejected))
		if dr != 0:
			var before := rep_of(party)
			add_rep(party, dr)
			if rep_of(party) != before:
				out["lines"].append("Ruf bei %s: %+d (jetzt %+d)." % [PARTIES[party], rep_of(party) - before, rep_of(party)])
	if act == 3 and c.mission == "defense" and c.mission_failed:
		game_over = "Die Werkstatt Voss ist gefallen. Haus Kurita besetzt Hesper IV."
		return out
	if c.mission_failed:
		# Seit 2.5.0: Auftrag gescheitert (Stellung verloren): wie ein Rückzug, aber nie Game Over
		if kills > 0:
			out["lines"].append("Erfahrung: %d Gegner besiegt, je %d XP" % [kills, int(cfg["kill_xp"])])
		_give_xp(gain, out)
		out["retreat"] = true
		out["lines"].append("Auftrag gescheitert: keine Belohnung, keine Bergung. Mechs und Piloten behalten ihren Schaden.")
		out["lines"].append("Pilot: " + pilot_text())
		return out
	# Seit 3.4.0: Ist der Hauptpilot ausgestiegen und der Kampf verloren, zählt das wie ein Rückzug
	var bailed: bool = c.boss_uid < 0 and c.result != 0 and c.retreated != 0 and main_unit != null and main_unit.ejected
	if bailed and not bool(cfg["retreat"]):
		game_over = "Notausstieg: Du überlebst, aber ohne Sieg zahlt niemand. Deine Truppe löst sich auf."
		return out
	if bailed:
		if kills > 0:
			out["lines"].append("Erfahrung: %d Gegner besiegt, je %d XP" % [kills, int(cfg["kill_xp"])])
		_give_xp(gain, out)
		out["retreat"] = true
		out["lines"].append("Notausstieg: Der Kampf ist verloren, aber du lebst. Keine Belohnung, keine Bergung.")
		out["lines"].append("Pilot: " + pilot_text())
		return out
	if c.retreated == 0 and not bool(cfg["retreat"]):
		game_over = "Rückzug: Ohne Sieg zahlt niemand. Deine Truppe löst sich auf."
		return out
	if c.retreated == 0:
		# Rückzug: verloren, aber kein Game Over; keine Belohnung, keine Bergung, der Schaden bleibt
		if kills > 0:
			out["lines"].append("Erfahrung: %d Gegner besiegt, je %d XP" % [kills, int(cfg["kill_xp"])])
		_give_xp(gain, out)
		out["retreat"] = true
		out["lines"].append("Rückzug: Der Kampf ist verloren, aber die Karriere geht weiter. Keine Belohnung, keine Bergung. Mechs und Piloten behalten ihren Schaden.")
		out["lines"].append("Pilot: " + pilot_text())
		return out
	if c.result != 0:
		var me: Mech = main_unit
		if own.size() > 1:
			game_over = "Deine Lanze ist geschlagen."
		elif me == null:
			game_over = "Der Kampf ist verloren."
		elif me.is_destroyed():
			game_over = "Dein Mech ist zerstört."
		elif c.stalemate:
			game_over = "Stillstand: Der Kampf wurde abgebrochen und gilt als verloren."
		elif me.legs_lost():
			game_over = "Dein Mech hat beide Beine verloren."
		elif not me.can_fight():
			game_over = "Dein Mech ist kampfunfähig: keine Waffe, kein Nahkampf."
		elif me.knocked_out:
			game_over = "Dein Pilot war zu lange bewusstlos. Die Piraten schleppen dich ab."
		else:
			game_over = "Der Kampf ist verloren."
		if c.stalemate and own.size() > 1:
			game_over = "Stillstand: Der Kampf wurde abgebrochen und gilt als verloren."
		return out
	wins += 1
	var reward: int = n.get("reward", 0)
	var picks: int = n.get("salvage", 2)
	if borrowed:
		picks = maxi(0, picks - 1)
		out["lines"].append("Der Leihpilot nimmt den Falcon und einen Bergungsanteil zurück.")
	# Seit 3.12.0: Ehrenbaum „Bergungsexperte“
	if n["type"] in ["contract", "elite", "boss"]:
		picks += int(meta_bon.get("bergung", 0))
	if negotiable(n):
		var t := terms(n)
		out["negotiated"] = int(t["salvage"])
		picks += int(t["salvage"])
		reward = int(round(reward * (1.0 + Act2.NEG_BONUS * int(t["bonus"])) / 500.0)) * 500
	# Seit 3.0.0: Feldzug. Erst nach der letzten Etappe gibt es Geld; Bergung nach jeder Etappe.
	if n.get("campaign", false):
		n["stage_won"] = true
		if int(n.get("stage", 0)) < Act2.CAMPAIGN_STAGES - 1:
			out["lines"].append("Feldzug: Etappe %d von %d geschafft. Ohne Werkstatt geht es weiter; das Geld gibt es am Ende." %
				[int(n.get("stage", 0)) + 1, Act2.CAMPAIGN_STAGES])
			reward = 0
	if act == 2 and reward > 0:
		if act2_path == "rebel":
			reward = int(round(reward * Act2.REBEL_REWARD / 500.0)) * 500
		elif act2_path == "creditor":
			var share := mini(debt, int(round(reward * Act2.CREDITOR_SHARE / 500.0)) * 500)
			if share > 0:
				debt -= share
				reward -= share
				out["lines"].append("Varga behält %s ein. Restschuld %s." % [money(share), money(debt)])
	# Seit 3.4.0: Bonusziel
	var bonus := bonus_of(n)
	if not bonus.is_empty() and reward > 0:
		var bd: Array = BONUS[bonus["id"]]
		if bonus_met(bonus, c, own, hurt):
			var extra := int(round(reward * float(bd[2]) / 500.0)) * 500
			reward += extra
			out["bonus"] = extra
			spares += BONUS_SPARES
			out["lines"].append("Bonusziel „%s“ erfüllt: +%s und %d Ersatzteile." % [bd[0], money(extra), BONUS_SPARES])
		else:
			out["lines"].append("Bonusziel „%s“ verfehlt." % bd[0])
	_book(reward, "Siegprämie")
	out["reward"] = reward
	_chron_add("earned", reward)
	if n["type"] == "elite":
		_chron_add("elite", 1)
	if out.has("bonus"):
		_chron_add("bonus", 1)
	out["picks"] = picks
	out["trade"] = int(n.get("trade", 0))
	out["card"] = n["type"] == "elite" or n["type"] == "boss"
	if n.get("convoy_ambush", false):
		flags["mechanics"] = act
		out["card"] = true
		out["lines"].append("Konvoi gerettet · Die Mechaniker bringen zusätzliche Panzerplatten zum Bosskampf.")
	if n["type"] == "start":
		_intro_salvage(c, out)
	else:
		out["salvage"] = salvage_list(c)
		if kills > 0 and c.salvage_allowed:
			out.bonus_seed = hash([rng.seed, act, n.id, n.get("stage", 0), n.get("map_seed", 0), "bonus_salvage"])
			out.bonus_count = 1 + out.bonus_seed % 3
		if kills > 0 and c.salvage_allowed and picks >= 1:
			var axe := axe_find(n)
			if not axe.is_empty():
				out.salvage.push_front(axe)
		if kills > 0 and c.salvage_allowed and picks >= 2:
			var rare := rare_find(n)
			if not rare.is_empty():
				out.salvage.push_front(rare)
				out.lines.append("Seltener Fund · " + Defs.COMPONENTS[rare.id].name)
		if c.salvage_window:
			out["wreck_cost"] = WRECK_PICKS - 1
			out["lines"].append("Bergungsfenster · Wracks kosten je zwei Bergungsrechte.")
	if reward > 0:
		out["lines"].append("Belohnung: %s" % money(reward))
	out["lines"].append("Erfahrung: %d Gegner besiegt, je %d XP; aktiver Einsatz je %d XP" % [kills, int(cfg["kill_xp"]), part])
	_give_xp(gain, out)
	out["lines"].append("Pilot: " + pilot_text())
	return out


# =====================================================================
# Seit 3.10.0: Pilotenmerkmale und Moral (R1), Ausfallzeit nach Verletzungen (R2)
# =====================================================================

## id → [Name, Wirkung, positiv]
const TRAITS := {
	"nachtauge": ["Nachtauge", "Bei Nacht und Sturm −1 auf den Schusszielwert", true],
	"ruhe": ["Ruhige Atmung", "Im Stand auf mittlere Reichweite −1 auf den Schusszielwert", true],
	"bleifuss": ["Bleifuß", "Nach dem Laufen +1 auf den Schusszielwert", false],
	"steher": ["Standfest", "Pilotenproben −2", true],
	"draufgaenger": ["Draufgänger", "Nahkampf −2, aber Pilotenproben +2", true],
	"scharfschuetze": ["Scharfschütze", "Gezielter Schuss sitzt ab W20 9 statt 12, weite Reichweite −1", true],
	"kaltbluetig": ["Kaltblütig", "Hitzezuschlag beim Zielen halbiert", true],
	"springer": ["Springer", "Schießen nach einem Sprung −2", true],
	"zaeh": ["Eiserner Schädel", "Bewusstseinswurf −3", true],
	"genuegsam": ["Genügsam", "Halber Lohn", true],
	"blitz": ["Blitzreflexe", "Initiative +1", true],
	"hitzkopf": ["Hitzkopf", "Hitzezuschlag beim Zielen +1", false],
	"wehleidig": ["Wehleidig", "Bewusstseinswurf +3", false],
	"teuer": ["Anspruchsvoll", "Lohn × 1,5", false],
}
const TRAITS_GOOD := ["steher", "draufgaenger", "scharfschuetze", "kaltbluetig", "springer", "zaeh", "genuegsam", "blitz", "nachtauge", "ruhe"]
const TRAITS_BAD := ["hitzkopf", "wehleidig", "teuer", "bleifuss"]
## Chance auf ein zweites, schlechtes Merkmal (nicht beim Hauptpiloten)
const TRAIT_BAD_CHANCE := 0.35
## Moral −3 bis +3
const MORALE_NAMES := {-3: "Am Ende", -2: "Mürrisch", -1: "Gedrückt", 0: "Ruhig", 1: "Zuversichtlich", 2: "Begeistert", 3: "Unaufhaltsam"}
## Ausfallzeit nach Verletzungen (gesamt nach dem Kampf): bis 2 → 1, bis 4 → 2, sonst 3 Begegnungen
const DOWN_BY_INJURIES := [[2, 1], [4, 2], [5, 3]]
## Runde ausgeben in der Werkstatt: je Pilot, Moral +1 für alle, einmal je Werkstatt
const PARTY_PRICE := 1500


## Merkmale eines Piloten (beim ersten Abruf fest ausgewürfelt: Karriere-Seed und Name)
func traits_of(p: Dictionary) -> Array:
	if not p.has("traits"):
		p["traits"] = roll_traits(String(p["name"]), not pilots.is_empty() and is_same(pilots[0], p))
	return p["traits"]


func roll_traits(name: String, main: bool) -> Array:
	if name == SECOND_PILOT:
		return ["draufgaenger"]
	var r := RandomNumberGenerator.new()
	r.seed = absi(hash([rng.seed, name, "traits"]))
	var out: Array = [TRAITS_GOOD[r.randi_range(0, TRAITS_GOOD.size() - 1)]]
	# Seit 3.12.0: Ehrenknoten „Gute Bewerber“: kein schlechtes Merkmal
	if not main and r.randf() < TRAIT_BAD_CHANCE and int(meta_bon.get("rekruten", 0)) <= 0:
		var bad: String = TRAITS_BAD[r.randi_range(0, TRAITS_BAD.size() - 1)]
		if not (out[0] == "genuegsam" and bad == "teuer"):
			out.append(bad)
	return out


static func traits_text(ts: Array, long := true) -> String:
	var parts: Array = []
	for t in ts:
		parts.append(("%s (%s)" % [TRAITS[t][0], TRAITS[t][1]]) if long else String(TRAITS[t][0]))
	return ", ".join(parts)


func wage_factor(p: Dictionary) -> float:
	var ts := traits_of(p)
	return 0.5 if ts.has("genuegsam") else (1.5 if ts.has("teuer") else 1.0)


static func morale_of(p: Dictionary) -> int:
	return int(p.get("morale", 0))


static func morale_name(v: int) -> String:
	return MORALE_NAMES[clampi(v, -3, 3)]


## Zuschläge der Moral auf [Schütze, Pilot]: kleiner ist besser
static func morale_mods(v: int) -> Array:
	match clampi(v, -3, 3):
		3: return [-2, -1]
		2: return [-1, 0]
		-2: return [1, 0]
		-3: return [2, 1]
	return [0, 0]


static func morale_effect(v: int) -> String:
	var mm := morale_mods(v)
	if mm == [0, 0]:
		return "keine Wirkung"
	var parts: Array = ["Schütze %+d" % mm[0]]
	if mm[1] != 0:
		parts.append("Pilot %+d" % mm[1])
	return ", ".join(parts)


func add_morale(p: Dictionary, d: int) -> int:
	var old := morale_of(p)
	p["morale"] = clampi(old + d, -3, 3)
	return int(p["morale"]) - old


## Kann der Pilot in den Kampf? Der Hauptpilot nur nicht mit 6 Verletzungen.
func pilot_ready(pi: int) -> bool:
	return pilot_block(pi) == ""


## Warum ein Pilot nicht mitkann ("" = er kann)
func pilot_block(pi: int) -> String:
	var p: Dictionary = pilots[pi]
	if int(p["injuries"]) >= 6:
		return "kampfunfähig verletzt"
	if pi == 0:
		return ""
	if int(p.get("down", 0)) > 0:
		return "fällt noch %d %s aus" % [p["down"], "Begegnung" if int(p["down"]) == 1 else "Begegnungen"]
	if morale_of(p) <= -3:
		return "verweigert den Einsatz (Moral am Ende)"
	return ""


## Eine Zeile je Pilot: Merkmale, Moral, Ausfall
func pilot_state_text(pi: int) -> String:
	var p: Dictionary = pilots[pi]
	var t := "Merkmale: %s\nMoral: %s (%s)" % [traits_text(traits_of(p)), morale_name(morale_of(p)), morale_effect(morale_of(p))]
	var b := pilot_block(pi)
	if b != "":
		t += "\n⚠ %s" % b
	return t


## Nach dem Kampf: Moral und Ausfallzeit. fought: [[Name, Mech], ...] der eingesetzten Piloten
func _pilots_after(c: Combat, out: Dictionary, fought: Array, inj_before: Dictionary, names_before: Array) -> void:
	var by_name := {}
	for p in pilots:
		by_name[p["name"]] = p
	var fallen := 0
	for nm in names_before:
		if not by_name.has(nm):
			fallen += 1
	var lost: bool = not out["won"] or out.get("retreat", false)
	var changes: Array = []
	var down_lines: Array = []
	for e in fought:
		var p: Dictionary = by_name.get(e[0], {})
		if p.is_empty():
			continue
		var m: Mech = e[1]
		var d := -1 if lost else 1
		if m.is_destroyed() or m.ejected:
			d -= 1
		if add_morale(p, d) != 0:
			changes.append(p)
		# Ausfallzeit (nicht der Hauptpilot: ohne dich zieht die Truppe nicht los)
		if is_same(p, pilots[0]) or int(p["injuries"]) <= int(inj_before.get(p["name"], 0)):
			continue
		var dn := 3
		for b in DOWN_BY_INJURIES:
			if int(p["injuries"]) <= int(b[0]):
				dn = int(b[1])
				break
		if int(staff.get("medic", 0)) > 0:
			dn -= 1
		if dn > int(p.get("down", 0)):
			p["down"] = dn
			p["down_fresh"] = true
			down_lines.append("%s fällt %d %s aus (Verletzungen %d/6%s)." % [p["name"], dn, "Begegnung" if dn == 1 else "Begegnungen", p["injuries"],
				", die Sanitäterin verkürzt um 1" if int(staff.get("medic", 0)) > 0 else ""])
	if fallen > 0:
		for p in pilots:
			if add_morale(p, -mini(2, fallen)) != 0 and not changes.has(p):
				changes.append(p)
	if not changes.is_empty():
		var parts: Array = []
		for p in changes:
			parts.append("%s: %s" % [String(p["name"]).split(" ")[0], morale_name(morale_of(p))])
		out["lines"].append("Moral: " + ", ".join(parts) + (" (Gefallene drücken auf alle)" if fallen > 0 else ""))
	out["lines"].append_array(down_lines)


## Nach jeder Begegnung: Ausfallzeit läuft ab, wer am Ende war, fängt sich wieder etwas
func _pilots_tick(lines: Array) -> void:
	for i in pilots.size():
		var p: Dictionary = pilots[i]
		if p.get("down_fresh", false):
			p.erase("down_fresh")
		elif int(p.get("down", 0)) > 0:
			p["down"] = int(p["down"]) - 1
			if int(p["down"]) == 0:
				lines.append("%s ist wieder einsatzbereit." % p["name"])
		if morale_of(p) <= -3:
			add_morale(p, 1)
			lines.append("%s hat sich etwas gefangen (Moral %s)." % [p["name"], morale_name(morale_of(p))])


## Runde ausgeben (Werkstatt, Landungsschiff): Moral +1 für alle, einmal je Station
func can_party() -> bool:
	var n := current()
	return not n.is_empty() and n["type"] == "workshop" and not n.get("party_done", false) and pilots.size() > 0


func party_price() -> int:
	return PARTY_PRICE * pilots.size()


func party() -> String:
	if not can_party():
		return "Hier gibt es keine Runde mehr."
	var price := party_price()
	if credits < price:
		return "Zu teuer: %s." % money(price)
	_book(-price, "Moral")
	current()["party_done"] = true
	for p in pilots:
		add_morale(p, 1)
	save()
	return "Du gibst eine Runde aus (%s): Moral aller Piloten +1." % money(price)


# =====================================================================
# Seit 3.9.0: Erzfeinde. Ein Gegner, der dir entkommt (Zwangsrückzug) oder dich vom Feld jagt, merkt sich
# deine Truppe und taucht später wieder auf, jedes Mal mit einem schwereren Mech und besserem Piloten.
# Zweimal besiegt ist er erledigt: Kopfgeld, sein Mech als kostenlose Trophäe, Ehrentat.
# =====================================================================

const RIVAL_FIRST := ["Kai", "Dorn", "Sela", "Marek", "Ivo", "Tamsin", "Rurik", "Vera", "Oskar", "Nadja", "Lasse", "Edda"]
const RIVAL_LAST := ["Morrow", "Kessler", "Varn", "Holt", "Draxler", "Sorensen", "Quill", "Brandt", "Okafor", "Lindqvist"]
const RIVAL_CALLSIGNS := ["Schlitzer", "Aasgeier", "Natter", "Kralle", "Schakal", "Stahlzahn", "Bluthund", "Hyäne", "Viper", "Sense"]
const RIVAL_TAUNTS := ["„Du hast mich laufen lassen. Fehler.“", "„Ich habe dein Gesicht nicht vergessen, Söldner.“",
	"„Diesmal bin ich vorbereitet.“", "„Erinnerst du dich an mich?“", "„Heute begleiche ich die Rechnung.“"]
## höchstens so viele lauern gleichzeitig; so viele Kämpfe liegen mindestens zwischen zwei neuen
const RIVAL_MAX := 2
const RIVAL_COOLDOWN := 3
## Chance, dass ein Gegner nach dem Zwangsrückzug zum Erzfeind wird (nach Rückzug oder Niederlage immer)
const RIVAL_CHANCE := 0.6
## so oft musst du ihn besiegen; Kopfgeld beim letzten Sieg
const RIVAL_WINS := 2
const RIVAL_BOUNTY := 20000
const RIVAL_BOUNTY_TON := 1000
## frühestens so viele Reihen voraus taucht er wieder auf
const RIVAL_AHEAD := 2


func rival(id: String) -> Dictionary:
	if id == "":
		return {}
	for rv in rivals:
		if rv["id"] == id:
			return rv
	return {}


func active_rivals() -> Array:
	return rivals.filter(func(rv): return rv["status"] == "active")


static func rival_bounty(rv: Dictionary) -> int:
	return RIVAL_BOUNTY + RIVAL_BOUNTY_TON * int(Defs.MECHS[rv["mech"]]["tonnage"])


## Kurzzeile für Vorschau und Truppe
func rival_line(rv: Dictionary) -> String:
	return "☠ ERZFEIND %s „%s“ · %s (%s) · Siege %d/%d" % [rv["name"], rv["callsign"], Defs.MECHS[rv["mech"]]["name"],
		PILOT[rv["pilot"]][0], int(rv["wins"]), RIVAL_WINS]


func _rival_rng(salt) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = absi(hash([rng.seed, salt]))
	return r


## Erzfeind in die Gegner einer Station: er ersetzt den schwersten gewöhnlichen Mech
func _put_rival(n: Dictionary) -> void:
	var rv := rival(str(n.get("rival", "")))
	if rv.is_empty() or rv["status"] != "active" or not n["type"] in ["contract", "elite"]:
		return
	var entry := {"mech": rv["mech"], "pilot": rv["pilot"], "damage": 0.0, "rival": rv["id"]}
	var best := -1
	for i in n["enemies"].size():
		var e: Dictionary = n["enemies"][i]
		var d: Dictionary = Defs.MECHS[e["mech"]]
		if d.get("vehicle", false) or d.get("infantry", false) or e.get("boss", false) or e.get("nemesis", false) or e.get("target", false) or e.has("rival"):
			continue
		if best < 0 or d["tonnage"] > Defs.MECHS[n["enemies"][best]["mech"]]["tonnage"]:
			best = i
	if best >= 0:
		n["enemies"][best] = entry
	else:
		n["enemies"].append(entry)


## Stationen, die von der aktuellen Position aus noch erreichbar sind
func _ahead() -> Dictionary:
	var out := {}
	if rows.is_empty():
		return out
	var todo: Array = [rows[0][0]["id"]] if position == "" else (current().get("next", []) as Array).duplicate()
	while not todo.is_empty():
		var id: String = todo.pop_back()
		if out.has(id):
			continue
		out[id] = true
		todo.append_array(node(id).get("next", []))
	return out


func _rival_spot_ok(n: Dictionary, ahead: Dictionary, min_row: int, rid: String) -> bool:
	if n.get("clan", false):
		return false
	return not n.is_empty() and ahead.has(n["id"]) and int(n["row"]) >= min_row and n["type"] in ["contract", "elite"] \
		and not visited.has(n["id"]) and not n.get("campaign", false) and n.get("mission", "") != "assassinate" \
		and not n.get("nemesis", false) and str(n.get("rival", rid)) == rid


## Jeder lauernde Erzfeind bekommt eine Station weiter vorn auf dem Pfad (bleibt, solange sie erreichbar ist)
func _place_rivals() -> void:
	if rows.is_empty():
		return
	var ahead := _ahead()
	var min_row := (int(current()["row"]) if position != "" else 0) + RIVAL_AHEAD
	# je nächster Wahlmöglichkeit: was von dort aus erreichbar ist
	var opt_reach: Array = []
	for o in reachable():
		var seen := {o["id"]: true}
		var todo: Array = (o.get("next", []) as Array).duplicate()
		while not todo.is_empty():
			var id: String = todo.pop_back()
			if seen.has(id):
				continue
			seen[id] = true
			todo.append_array(node(id).get("next", []))
		opt_reach.append(seen)
	for rv in rivals:
		var old := node(str(rv.get("node", "")))
		var mine: bool = not old.is_empty() and str(old.get("rival", "")) == rv["id"]
		if rv["status"] == "active" and mine and _rival_spot_ok(old, ahead, int(old["row"]), rv["id"]):
			continue
		if mine and not visited.has(old["id"]):
			old.erase("rival")
			_fill_enemies(old)
		rv["node"] = ""
		if rv["status"] != "active":
			continue
		var cands: Array = []
		var first := 99
		for r in rows:
			for n in r:
				if _rival_spot_ok(n, ahead, min_row, rv["id"]) and not n.has("rival"):
					cands.append(n)
					first = mini(first, int(n["row"]))
		# die nächsten drei Reihen, damit er bald wiederkommt; davon die Stationen, die von den meisten
		# nächsten Wahlmöglichkeiten aus erreichbar sind (ausweichen geht, aber er liegt nicht abseits), dann die nächste Reihe
		cands = cands.filter(func(n): return int(n["row"]) <= first + 2)
		if cands.is_empty():
			continue
		var best_cover := -1
		var best_row := 99
		var pick: Array = []
		for n in cands:
			var cover := 0
			for o in opt_reach:
				if (o as Dictionary).has(n["id"]):
					cover += 1
			var row := int(n["row"])
			if cover > best_cover or (cover == best_cover and row < best_row):
				best_cover = cover
				best_row = row
				pick = [n]
			elif cover == best_cover and row == best_row:
				pick.append(n)
		cands = pick
		var r2 := _rival_rng([rv["id"], int(rv["meets"]), act, position])
		var n: Dictionary = cands[r2.randi_range(0, cands.size() - 1)]
		n["rival"] = rv["id"]
		rv["node"] = n["id"]
		_fill_enemies(n)


## Schwererer Mech (5–15 t mehr) und besserer Pilot für die nächste Begegnung
func _rival_upgrade(rv: Dictionary, better_pilot := true) -> void:
	var t: int = Defs.MECHS[rv["mech"]]["tonnage"]
	var cands: Array = []
	for id in Defs.MECH_CHOICES:
		if not era_available(id) or Defs.MECHS[id].get("clan", false):
			continue
		var d: Dictionary = Defs.MECHS[id]
		if d.get("vehicle", false) or d.get("infantry", false) or d.get("motive", "") == "vtol":
			continue
		if int(d["tonnage"]) >= t + 5 and int(d["tonnage"]) <= t + 15:
			cands.append(id)
	if not cands.is_empty():
		rv["mech"] = cands[_rival_rng([rv["id"], "mech", int(rv["meets"])]).randi_range(0, cands.size() - 1)]
	if better_pilot:
		rv["pilot"] = {"green": "regular", "regular": "veteran"}.get(rv["pilot"], rv["pilot"])


## Nach dem Kampf: Erzfeinde abrechnen oder einen neuen merken
func _rival_after(c: Combat, n: Dictionary, out: Dictionary) -> void:
	var foes: Array = c.team_units(1, false)
	var met := false
	for i in foes.size():
		var m: Mech = foes[i]
		if not m.has_meta("rival"):
			continue
		var rv := rival(str(m.get_meta("rival")))
		if rv.is_empty():
			continue
		met = true
		rv["meets"] = int(rv["meets"]) + 1
		var won: bool = c.result == 0 and not c.mission_failed and m.is_out()
		if not won:
			_rival_upgrade(rv)
			out["lines"].append("☠ %s „%s“ hat überlebt. Er kommt wieder, im %s." % [rv["name"], rv["callsign"], Defs.MECHS[rv["mech"]]["name"]])
			continue
		rv["wins"] = int(rv["wins"]) + 1
		if int(rv["wins"]) < RIVAL_WINS:
			_rival_upgrade(rv)
			out["lines"].append("☠ %s „%s“ ist geschlagen (Sieg %d von %d), aber er entkommt. Er kommt stärker zurück, im %s." % [rv["name"], rv["callsign"],
				int(rv["wins"]), RIVAL_WINS, Defs.MECHS[rv["mech"]]["name"]])
			continue
		# Zweiter Sieg: erledigt. Kopfgeld, Trophäe, Ehrentat
		rv["status"] = "defeated"
		var bounty := rival_bounty(rv)
		_book(bounty, "Kopfgeld")
		out["reward"] = int(out["reward"]) + bounty
		_chron_add("earned", bounty)
		_chron_add("rivals", 1)
		out["lines"].append("☠ ERZFEIND BEZWUNGEN: %s „%s“ ist erledigt. Kopfgeld %s." % [rv["name"], rv["callsign"], money(bounty)])
		var src := i + 1
		var kept: Array = (out["salvage"] as Array).filter(func(it): return not (it["kind"] == "mech" and int(it["src"]) == src))
		var wreck: bool = m.zones["MT"]["destroyed"] or m.reactor_hits() >= 3
		var item := {"kind": "mech", "src": src, "id": m.id, "state": _wreck_state(m) if wreck else m.to_state(), "cost": 0, "trophy": true,
			"text": "Trophäe: %s von „%s“ · %d %% · kostenlos" % [m.name, rv["callsign"], int(m.condition() * 100)] + _hangar_note()}
		if wreck:
			item["wreck"] = true
		kept.push_front(item)
		out["salvage"] = kept
		out["lines"].append("Sein %s liegt als Trophäe in der Bergung, ohne %s zu kosten." % [m.name, PICK])
		add_deed("rival", out["lines"])
	if not met:
		_rival_birth(c, n, out)
	_place_rivals()


## Neuer Erzfeind: wer sich zurückgezogen hat, oder wer dich vom Feld gejagt hat (der schwerste Überlebende)
func _rival_birth(c: Combat, n: Dictionary, out: Dictionary) -> void:
	if n.get("clan", false) or not n["type"] in ["contract", "elite"] or active_rivals().size() >= RIVAL_MAX or not bool(cfg.get("rivals", true)):
		return
	var fights := int(chron.get("fights", 0))
	if fights - int(flags.get("rival_born", -99)) < RIVAL_COOLDOWN:
		return
	var lost: bool = c.result != 0 or c.retreated == 0 or c.mission_failed
	var foes: Array = c.team_units(1, false)
	var best := -1
	for i in foes.size():
		var m: Mech = foes[i]
		if m.vehicle or m.infantry or m.has_meta("nemesis") or m.uid == c.boss_uid:
			continue
		var ok: bool = m.has_meta("withdrew") or (lost and not m.is_out())
		if ok and (best < 0 or m.tonnage > (foes[best] as Mech).tonnage):
			best = i
	if best < 0:
		return
	var r2 := _rival_rng(["birth", fights, n["id"]])
	if not lost and r2.randf() >= RIVAL_CHANCE:
		return
	var m: Mech = foes[best]
	var used := {}
	for rv in rivals:
		used[rv["callsign"]] = true
	var cs := ""
	var start := r2.randi_range(0, RIVAL_CALLSIGNS.size() - 1)
	for k in RIVAL_CALLSIGNS.size():
		var x: String = RIVAL_CALLSIGNS[(start + k) % RIVAL_CALLSIGNS.size()]
		if not used.has(x):
			cs = x
			break
	if cs == "":
		return
	var pl := "regular"
	if best < (n["enemies"] as Array).size():
		pl = {"green": "regular"}.get(n["enemies"][best]["pilot"], n["enemies"][best]["pilot"])
	var title: String = n.get("title", "Kampf")
	var rv := {"id": "rv%d" % (rivals.size() + 1), "name": "%s %s" % [RIVAL_FIRST[r2.randi_range(0, RIVAL_FIRST.size() - 1)], RIVAL_LAST[r2.randi_range(0, RIVAL_LAST.size() - 1)]],
		"callsign": cs, "mech": m.id, "pilot": pl, "wins": 0, "meets": 0, "status": "active", "node": "", "act": act,
		"origin": title, "grudge": ("ist dir bei „%s“ entkommen" if m.has_meta("withdrew") else "hat dich bei „%s“ vom Feld gejagt") % title}
	rivals.append(rv)
	flags["rival_born"] = fights
	_rival_upgrade(rv, false)
	out["lines"].append("☠ NEUER ERZFEIND: %s „%s“ %s. Er merkt sich deine Truppe und taucht wieder auf, im %s. Zweimal besiegt, ist er erledigt." %
		[rv["name"], cs, rv["grudge"], Defs.MECHS[rv["mech"]]["name"]])


# =====================================================================
# Seit 3.7.0: Rufnamen und Ehrentaten
# =====================================================================

const CALLSIGNS := ["Funke", "Hagel", "Anker", "Dachs", "Kobold", "Bolzen", "Ruß", "Falke", "Nadel", "Hammer",
	"Krähe", "Mühle", "Riegel", "Schrot", "Wespe", "Zunder", "Kiesel", "Lotse", "Specht", "Kessel"]


## Name im Funk: Rufname, sonst der Vorname
static func radio_name(p: Dictionary) -> String:
	var cs: String = p.get("callsign", "")
	return cs if cs != "" else String(p["name"]).split(" ")[0]


## Name mit Rufnamen: Jory „Funke“ Kast
static func pilot_label(p: Dictionary) -> String:
	var cs: String = p.get("callsign", "")
	if cs == "":
		return p["name"]
	var parts := String(p["name"]).split(" ", false, 1)
	return "%s „%s“ %s" % [parts[0], cs, parts[1]] if parts.size() > 1 else "%s „%s“" % [p["name"], cs]


## Nach dem ersten Abschuss bekommt ein Pilot seinen Rufnamen (fest je Karriere und Name, keine doppelten)
func _callsigns(kills_before: Dictionary, out: Dictionary) -> void:
	var used := {}
	for p in pilots:
		if String(p.get("callsign", "")) != "":
			used[p["callsign"]] = true
	for p in pilots:
		if String(p.get("callsign", "")) != "" or int(p["kills"]) <= 0 or int(kills_before.get(p["name"], 0)) > 0:
			continue
		var start := absi(hash([rng.seed, p["name"]])) % CALLSIGNS.size()
		for k in CALLSIGNS.size():
			var cs: String = CALLSIGNS[(start + k) % CALLSIGNS.size()]
			if not used.has(cs):
				p["callsign"] = cs
				used[cs] = true
				out["lines"].append("Erster Abschuss: Die Truppe nennt %s ab jetzt „%s“." % [String(p["name"]).split(" ")[0], cs])
				break


## Ehrentat vormerken (einmal je Karriere). Gibt true zurück, wenn sie neu ist.
func add_deed(id: String, lines: Array) -> bool:
	var d: Array = flags.get("deeds", [])
	if d.has(id) or not Meta.DEEDS.has(id):
		return false
	d.append(id)
	flags["deeds"] = d
	lines.append("★ Ehrentat „%s“: +%d Ehre am Ende der Karriere." % [Meta.DEEDS[id][0], Meta.DEEDS[id][2]])
	return true


func has_deed(id: String) -> bool:
	return (flags.get("deeds", []) as Array).has(id)


## Ehrentaten aus einem Kampf
func _fight_deeds(c: Combat, n: Dictionary, own: Array, main_unit: Mech, out: Dictionary) -> void:
	var won: bool = c.result == 0 and not c.mission_failed and game_over == ""
	flags["streak"] = int(flags.get("streak", 0)) + 1 if won else 0
	var lines: Array = out["lines"]
	var kills := 0
	for u in c.team_units(1, false):
		var em: Mech = u
		if not em.is_out() or (em.has_meta("fled") and not em.has_meta("withdrew")):
			continue
		kills += 1
		var by := int(c.kill_by.get(em.uid, int(em.get_meta("last_by", -1))))
		if main_unit != null and by == main_unit.uid and int(em.tonnage) >= int(main_unit.tonnage) + 20 and not em.infantry:
			add_deed("david", lines)
		if not em.vehicle and not em.has_meta("fled") and (em.pilot_dead() or em.zones["KO"]["destroyed"]):
			add_deed("headhunter", lines)
	if kills >= 4:
		add_deed("pack", lines)
	if won:
		if int(c.dmg_taken[0]) == 0:
			add_deed("flawless", lines)
		if main_unit != null and main_unit.condition() < 0.3:
			add_deed("tough", lines)
		if int(flags["streak"]) >= 5:
			add_deed("streak", lines)
		if n.get("type", "") == "elite" and own.all(func(u): return not (u as Mech).is_out()):
			add_deed("elite_clean", lines)
	late_deeds(lines)


## Ehrentaten außerhalb des Kampfes: Geld, Schulden, Akt auf Hart (auch bei der Abrechnung geprüft)
func late_deeds(lines: Array = []) -> void:
	if credits >= 250000:
		add_deed("rich", lines)
	if debt <= 0:
		add_deed("debt_free", lines)
	if flags.get("preset", "") == "hart" and (act >= 2 or act_done):
		add_deed("hard_act", lines)


## Seit 3.7.0: Zeitsprung-Text passend zu dem, was aus Jory geworden ist
func time_jump_story() -> String:
	var jory := "Jory ist längst seiner Wege gegangen"
	for p in pilots:
		if p["name"] == SECOND_PILOT:
			jory = "%s führt die zweite Reihe" % pilot_label(p).trim_suffix(" Kast")
	for f in chron.get("fallen", []):
		if String(f[0]) == SECOND_PILOT:
			jory = "Jorys Platz am Funkgerät ist leer geblieben"
	return "Hesper IV, %d. Drei Jahre sind seit Ruks Ende vergangen. Aus dem Voss-Wachdienst ist eine Söldnertruppe geworden: Voss hält die Mechs in Schuss, %s, und dein Name hat auf dem Raumhafen Gewicht. Dann taucht in Ruks Logbuch ein Name auf, der nicht vergessen werden will: Varga." % [ACT2_YEAR, jory]


## XP gutschreiben und je Pilot eine Zeile ausgeben
func _give_xp(gain: Dictionary, out: Dictionary) -> void:
	var total := 0
	for p in pilots:
		var g := int(gain.get(p["name"], 0))
		if g > 0:
			add_xp(g, pilots.find(p))
			total += g
			out["lines"].append("  %s +%d XP" % [p["name"], g])
	out["xp"] = total


## Nach dem ersten Kampf: der Piratenmech gehört dir (seit 3.0.2 von Voss geflickt), dazu ein zweiter Pilot
func _intro_salvage(c: Combat, out: Dictionary) -> void:
	out["salvage"] = []
	out["picks"] = 0
	var um: Mech = Mech.from_state((c.team_units(1, false)[0] as Mech).to_state())
	var pilot_alive := not (c.team_units(1, false)[0] as Mech).pilot_dead()
	um.injuries = 0
	um.unconscious_rounds = 0
	um.knocked_out = false
	um.prone = false
	# Seit 3.0.2: Voss flickt den Piratenmech kostenlos bis zur Einsatzbereitschaft, ohne neue Panzerung
	um.field_patch()
	# Voss füllt alle vorhandenen Munitionsfächer wieder auf.
	for z in um.zones:
		for comp in um.zones[z]["comps"]:
			var acd: Dictionary = Defs.COMPONENTS[comp["id"]]
			if acd.get("ammo", false):
				comp["shots"] = int(acd["shots"])
	hangar.append(um.to_state())
	var jl := "regular" if int(meta_bon.get("jory", 0)) > 0 else "green"
	var p2 := new_pilot(SECOND_PILOT, PILOT[jl][1], PILOT[jl][2])
	p2["mech"] = hangar.size() - 1
	_meta_morale(p2)
	pilots.append(p2)
	out["lines"].append("Dein Bergungsrecht sichert dir den %s. Voss repariert Struktur und Bauteile kostenlos und füllt vorhandene Munitionsfächer auf. Um die Panzerung kümmerst du dich selbst." % um.name)
	if pilot_alive:
		out["lines"].append("Sein Pilot %s ergibt sich. Für einen Platz in der Truppe fährt er ab jetzt für dich: Grün, Schütze %d, Steuern %d, Lohn %s je Rate." %
			[SECOND_PILOT, p2["gunnery"], p2["piloting"], money(pilot_wage())])
	else:
		out["lines"].append("Sein Pilot hat den Kampf nicht überlebt. %s, Hafenarbeiter und Maras alter Freund, steigt ein: Grün, Schütze %d, Steuern %d, Lohn %s je Rate." %
			[SECOND_PILOT, p2["gunnery"], p2["piloting"], money(pilot_wage())])
	out["lines"].append("Ab jetzt ziehst du mit einer Lanze in den Kampf. Eine Aktionskarte je Runde kann jeder deiner Mechs spielen.")
	rescale_path()


# =====================================================================
# Bergung
# =====================================================================

func rare_find(n: Dictionary) -> Dictionary:
	# Separater Wurf, damit Laden und die Reihenfolge der Bergung den Fund nicht verändern.
	var r := RandomNumberGenerator.new()
	r.seed = hash([rng.seed, act, n.id, n.get("map_seed", 0), "rare"])
	if r.randf() >= (0.25 if n.type in ["elite", "boss"] else 0.08):
		return {}
	var id: String = Arsenal.rare_weapon(r)
	return {"id": id, "kind": "part", "src": 0, "cost": 2, "text": "%s · %s · %s" % [
		Defs.COMPONENTS[id].name, Arsenal.bonus(id), Arsenal.stats(id)]}


## Unabhängiger Depotfund, damit beide Varianten auch ohne umgebauten Gegner bergbar sind.
func axe_find(n: Dictionary) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = hash([rng.seed, act, n.id, n.get("map_seed", 0), "axes"])
	if r.randf() >= 0.06:
		return {}
	var id := "hatchet_light" if r.randf() < 0.5 else "hatchet_heavy"
	return {"id": id, "kind": "part", "src": 0, "cost": 1, "text": "%s · %s t Lager · %d Plätze · Hand + Unterarm" % [
		Defs.COMPONENTS[id].name, _tons(item_tons(id)), Defs.COMPONENTS[id].slots]}


## Liste der bergbaren Teile aus den ausgeschalteten Gegnern. Ersatzteile werden sofort gutgeschrieben.
## Eintrag: {"kind": "mech"|"part"|"ammo", "src": Index des Gegners, "id", "shots", "state", "text", "cost"}
func salvage_list(c: Combat) -> Array:
	var out: Array = []
	var src := 0
	## Seit 3.12.0: Schrott je Gegner [Panzerung, Struktur, Ersatzteile], am Ende ein gemeinsamer Posten
	var scrap := {}
	for u in c.team_units(1, false):
		var m: Mech = u
		src += 1
		if not m.is_out():
			continue
		# Seit 3.0.0: Geflohene (Brakk) und Infanterie hinterlassen nichts
		if m.has_meta("fled") or m.infantry:
			continue
		if m.vehicle:
			scrap[src] = [_vehicle_salvage(m, src, out), 0, 1 if m.is_destroyed() else 0]
			continue
		if not m.zones["MT"]["destroyed"] and m.reactor_hits() < 3:
			out.append({"kind": "mech", "src": src, "id": m.id, "state": m.to_state(), "cost": 2,
				"text": "Mech: %s · %d %%" % [m.name, int(m.condition() * 100)] + _hangar_note()})
		else:
			# Seit 1.4.0: auch ein zerstörter Mech lässt sich als Wrack bergen (Chassis, braucht Hangarplatz)
			out.append({"kind": "mech", "wreck": true, "src": src, "id": m.id, "state": _wreck_state(m), "cost": WRECK_PICKS - (1 if c.salvage_window else 0),
				"text": "Wrack: %s · %d %% · %s" % [m.name, int(m.condition() * 100), _wreck_damage(m)] + _hangar_note()})
		# Seit 1.4.0: heile Arme und Beine als Gliedmaßen (Struktur und Aktuatoren, ohne Panzerung und Waffen)
		for z in LIMB_ZONES:
			var lz: Dictionary = m.zones[z]
			if lz["destroyed"] or int(lz["structure"]) <= 0:
				continue
			var limb := make_limb(m, z)
			out.append({"kind": "limb", "src": src, "item": limb, "cost": 1,
				"text": "%s · %s t" % [limb_short(limb), _tons(limb["tons"])]})
		var seen := {}
		var ammo_units := {}
		var armor_left := 0
		var structure_left := 0
		for z in m.zones:
			if not m.zones[z]["destroyed"]:
				armor_left += m.zones[z]["armor"] + m.zones[z]["rear"]
				structure_left += m.zones[z]["structure"]
		var a_pts := int(armor_left * SCRAP_ARMOR_SHARE)
		var s_pts := int(structure_left * SCRAP_STRUCTURE_SHARE)
		var sp := 0
		for z in m.zones:
			var zd: Dictionary = m.zones[z]
			if zd["destroyed"]:
				sp += 1
				continue
			for comp in zd["comps"]:
				var cd: Dictionary = Defs.COMPONENTS[comp["id"]]
				if comp["destroyed"] or comp["hits"] > 0:
					sp += 1
					continue
				if cd.get("ammo", false):
					if comp["shots"] > 0:
						var at := ammo_type(comp["id"])
						ammo_units[at] = int(ammo_units.get(at, 0)) + int(comp["shots"]) * ammo_per_shot(comp["id"])
				elif refit_movable(comp.id) and not seen.has(comp.id):
					seen[comp["id"]] = true
					out.append({"kind": "part", "src": src, "id": comp["id"], "cost": 1,
						"text": "%s · %s t · %s" % [cd["name"], _tons(PARTS[comp["id"]][0]), money(PARTS[comp["id"]][1])]})
		for at in ammo_units:
			out.append({"kind": "ammo", "src": src, "type": at, "units": ammo_units[at], "cost": 1,
				"text": ammo_amount_text(at, ammo_units[at])})
		scrap[src] = [a_pts, s_pts, mini(SALVAGE_SPARES_MAX, sp)]
	# Seit 3.12.0: aller Schrott eines Kampfs (Panzerung, Struktur, Ersatzteile) ist ein Posten für 1 ◆
	var tot := [0, 0, 0]
	for k in scrap:
		for j in 3:
			tot[j] += int(scrap[k][j])
	if tot[0] + tot[1] + tot[2] > 0:
		var extra := int(meta_bon.get("ersatz", 0))
		tot[2] += extra
		var bits: Array = []
		if tot[0] > 0:
			bits.append("%d P Panzerung" % tot[0])
		if tot[1] > 0:
			bits.append("%d P Struktur" % tot[1])
		if tot[2] > 0:
			bits.append("%d Ersatzteile" % tot[2])
		out.append({"kind": "scrap", "src": -1, "by_src": scrap, "armor": tot[0], "structure": tot[1], "spares": tot[2], "extra": extra, "cost": 1,
			"text": "Schrott vom Schlachtfeld: %s · %s t" % [", ".join(bits), _tons(float(tot[0]) / ARMOR_PER_TON + float(tot[1]) / STRUCTURE_PER_TON)]})
	return out


## Hinweis an Mech- und Wrack-Einträgen, wenn der Hangar voll ist
func _hangar_note() -> String:
	return " · Hangar voll" if hangar.size() >= hangar_slots else ""


## Was an einem Wrack fehlt
static func _wreck_damage(m: Mech) -> String:
	var parts: Array = []
	for z in m.zones:
		if m.zones[z]["destroyed"]:
			parts.append(z)
	if m.reactor_hits() >= 3:
		parts.append("Reaktor")
	return "weg: " + ", ".join(parts) if not parts.is_empty() else "ausgeschaltet"


## Zustand eines Wracks für den Hangar (Kampfzustand weg, Schäden bleiben)
static func _wreck_state(m: Mech) -> Dictionary:
	var w := Mech.from_state(m.to_state())
	return w.to_state()


## Bergung aus einem Fahrzeug: Waffen und Munition, kein Chassis und keine Strukturteile.
## Gibt den Panzerungsschrott zurück (seit 3.12.0 im gemeinsamen Schrottposten).
func _vehicle_salvage(m: Mech, src: int, out: Array) -> int:
	var armor_left := 0
	var seen := {}
	var ammo_units := {}
	for z in m.zones:
		var zd: Dictionary = m.zones[z]
		armor_left += zd["armor"]
		for comp in zd["comps"]:
			var cd: Dictionary = Defs.COMPONENTS[comp["id"]]
			if comp["destroyed"] or comp["hits"] > 0:
				continue
			if cd.get("ammo", false):
				if comp["shots"] > 0:
					var at := ammo_type(comp["id"])
					ammo_units[at] = int(ammo_units.get(at, 0)) + int(comp["shots"]) * ammo_per_shot(comp["id"])
			elif cd.get("weapon", false) and PARTS.has(comp["id"]) and not seen.has(comp["id"]):
				seen[comp["id"]] = true
				out.append({"kind": "part", "src": src, "id": comp["id"], "cost": 1,
					"text": "%s · %s t · %s" % [cd["name"], _tons(PARTS[comp["id"]][0]), money(PARTS[comp["id"]][1])]})
	for at in ammo_units:
		out.append({"kind": "ammo", "src": src, "type": at, "units": ammo_units[at], "cost": 1,
			"text": ammo_amount_text(at, ammo_units[at])})
	return int(armor_left * SCRAP_ARMOR_SHARE)


## Ausgewählte Bergung übernehmen. picks: Indizes in der Liste. Gibt Meldungen zurück.
## Ein ganzer Mech schließt die Einzelteile desselben Gegners aus.
## Vorschau und Bestätigung prüfen denselben Endzustand. Die Auswahl lebt nur im UI.
func salvage_plan(out: Dictionary, picks: Array, scrap: Array) -> Dictionary:
	var items: Array = out.salvage
	var sources := []
	var selected := []
	var weight := 0.0
	if out.get("taken", false) or not pending_fight.is_empty():
		return {"why": "Bergung nicht verfügbar."}
	for i in picks:
		if i < 0 or i >= items.size() or i in selected:
			return {"why": "Ungültige Auswahl."}
		selected.append(i)
		var it: Dictionary = items[i]
		if it.kind == "mech":
			if it.src in sources or it.state.id != it.id:
				return {"why": "Chassis nicht verfügbar."}
			sources.append(it.src)
	if picks_cost(items, picks) > out.picks:
		return {"why": "Zu wenige Bergungsrechte."}
	var needed := maxi(0, hangar.size() + sources.size() - hangar_slots)
	if scrap.size() != needed:
		return {"why": "%d Hangarplätze durch Zerlegen freigeben." % needed}
	var removed := []
	for index in scrap:
		if index in removed or disposal_block(index) != "":
			return {"why": "Dieser Hangarplatz ist gesperrt."}
		removed.append(index)
		weight += dismantle_preview(index).tons
	for i in picks:
		var it: Dictionary = items[i]
		if it.kind != "mech" and it.src in sources:
			return {"why": "Einzelteil gehört zum Chassis."}
		match it.kind:
			"part": weight += item_tons(it.id)
			"ammo": weight += float(it.units) / AMMO_TYPES[it.type][1]
			"limb": weight += stored_tons(it.item)
			"armor": weight += float(it.points) / ARMOR_PER_TON
			"structure": weight += float(it.points) / STRUCTURE_PER_TON
			"scrap":
				for src in it.by_src:
					if int(src) not in sources:
						weight += float(it.by_src[src][0]) / ARMOR_PER_TON + float(it.by_src[src][1]) / STRUCTURE_PER_TON
	if weight > storage_free() + 0.00001:
		return {"why": "Lager zu klein · %s t fehlen." % _tons(weight - storage_free())}
	return {"why": "", "weight": weight}


func commit_salvage(out: Dictionary, picks: Array, scrap: Array) -> Dictionary:
	if not is_same(current().get("salvage_pending"), out):
		return {"why": "Diese Bergung ist nicht mehr offen."}
	var plan := salvage_plan(out, picks, scrap)
	if plan.why != "":
		return plan
	var lines := []
	out.taken = true
	current().erase("salvage_pending")
	var order := scrap.duplicate()
	order.sort()
	order.reverse()
	for index in order:
		lines.append(dismantle_mech(index, false))
	lines.append_array(take_salvage(out.salvage, picks, out.get("bonus_count", 0), out.get("bonus_seed", 0), false))
	var paid := pay_unused_picks(out, picks_cost(out.salvage, picks), false)
	if paid != "":
		lines.append(paid)
	if not order.is_empty():
		rescale_path()
	save()
	return {"why": "", "lines": lines}


func take_salvage(items: Array, picks: Array, bonus_count := 0, bonus_seed := 0, persist := true) -> Array:
	var lines: Array = []
	var mech_src: Array = []
	for i in picks:
		if items[i]["kind"] == "mech":
			mech_src.append(items[i]["src"])
	lines.append_array(_store_items(items, picks, mech_src))
	# Erst die Auswahl einlagern. Nur noch verfügbare, vollständig passende Einzelposten ziehen.
	if bonus_count > 0:
		var pool := []
		for i in items.size():
			var item: Dictionary = items[i]
			if i in picks or item.src in mech_src or item.cost != 1 or item.kind not in ["part", "ammo", "limb"]:
				continue
			pool.append(i)
		var roll := RandomNumberGenerator.new()
		roll.seed = bonus_seed
		var extra := []
		var space := storage_free()
		while not pool.is_empty() and extra.size() < mini(3, bonus_count):
			var i: int = pool.pop_at(roll.randi_range(0, pool.size() - 1))
			var item: Dictionary = items[i]
			var tons: float
			match item.kind:
				"part": tons = item_tons(item.id)
				"limb": tons = stored_tons(item.item)
				"ammo": tons = float(item.units) / AMMO_TYPES[item.type][1]
			if tons <= space:
				extra.append(i)
				space -= tons
		lines.append("Zufallsbergung · %d von %d zusätzlichen Teilen" % [extra.size(), bonus_count])
		if not extra.is_empty():
			lines.append_array(_store_items(items, extra))
		if extra.size() < bonus_count:
			lines.append("Keine weiteren passenden Teile oder zu wenig Lagerplatz.")
	if persist:
		save()
	return lines


func _store_items(items: Array, picks: Array, mech_src := []) -> Array:
	var lines := []
	for i in picks:
		var it: Dictionary = items[i]
		match it["kind"]:
			"mech":
				if hangar.size() >= hangar_slots:
					lines.append("Kein Platz auf dem Tieflader für %s." % Defs.MECHS[it["id"]]["name"])
					continue
				hangar.append(it["state"])
				Meta.codex_record({"salvaged": [it["id"]]})
				lines.append("%s kommt auf den Tieflader." % Defs.MECHS[it["id"]]["name"])
			"ammo":
				if it["src"] in mech_src:
					continue
				var aname: String = AMMO_TYPES[it["type"]][0]
				var got := add_ammo(it["type"], int(it["units"]))
				if got <= 0:
					lines.append("Kein Platz im Lager für %s." % aname)
				elif got < int(it["units"]):
					lines.append("%s: nur %d von %d passen ins Lager." % [aname, got, it["units"]])
				else:
					lines.append("%s: %d ins Vorratslager." % [aname, got])
			"part":
				if it["src"] in mech_src:
					continue
				if storage_free() + 0.00001 >= PARTS[it["id"]][0]:
					storage.append({"id": it["id"], "shots": 0})
					lines.append("%s ins Lager." % Defs.COMPONENTS[it["id"]]["name"])
				else:
					lines.append("Kein Platz im Lager für %s." % Defs.COMPONENTS[it["id"]]["name"])
			"limb":
				if it["src"] in mech_src:
					continue
				var limb: Dictionary = it["item"]
				if storage_free() + 0.00001 >= float(limb["tons"]):
					storage.append(limb.duplicate(true))
					lines.append("%s ins Lager." % limb_text(limb))
				else:
					lines.append("Kein Platz im Lager für %s." % limb_text(limb))
			"scrap":
				# Seit 3.12.0: gemeinsamer Schrottposten; was zu einem ganz geborgenen Mech gehört, fällt weg
				var a := 0
				var st := 0
				var sp := int(it.get("extra", 0))
				for k in it["by_src"]:
					if int(k) in mech_src:
						continue
					a += int(it["by_src"][k][0])
					st += int(it["by_src"][k][1])
					sp += int(it["by_src"][k][2])
				var got_l: Array = []
				if a > 0:
					var ga := add_scrap("armor", a, "standard")
					got_l.append("Panzerung %d%s" % [ga, "" if ga >= a else " von %d" % a])
				if st > 0:
					var gs := add_scrap("structure", st)
					got_l.append("Struktur %d%s" % [gs, "" if gs >= st else " von %d" % st])
				if sp > 0:
					spares += sp
					got_l.append("%d Ersatzteile" % sp)
				if got_l.is_empty():
					lines.append("Vom Schrott ist nichts übrig.")
				else:
					lines.append("Schrott ins Lager: %s%s." % [", ".join(got_l), " (Lager voll)" if got_l.any(func(t): return String(t).contains(" von ")) else ""])
			"armor", "structure":
				if it["src"] in mech_src:
					continue
				var got := add_scrap(it["kind"], int(it["points"]), it.get("armor_type", "standard"))
				var sname := "Panzerungsschrott" if it["kind"] == "armor" else "Strukturteile"
				if got <= 0:
					lines.append("Kein Platz im Lager für %s." % sname)
				elif got < int(it["points"]):
					lines.append("%s: nur %d von %d Punkten passen ins Lager." % [sname, got, it["points"]])
				else:
					lines.append("%s: %d Punkte ins Lager." % [sname, got])
	return lines


## Zuerst werden Grundrechte und Ehrenboni verbraucht.
static func unused_value(out: Dictionary, used: int) -> int:
	var free := maxi(0, int(out.get("picks", 0)) - used)
	var extra := mini(free, int(out.get("negotiated", 0)))
	var trade := int(out.get("trade", 0))
	return (free - extra) * trade + extra * roundi(0.75 * trade)


func pay_unused_picks(out: Dictionary, used: int, persist := true) -> String:
	var amount := unused_value(out, used)
	if amount <= 0 or out.get("unused_paid", false):
		return ""
	out["unused_paid"] = true
	_book(amount, "Bergungsrechte")
	if persist:
		save()
	return "Ungenutztes Bergungsrecht · +%s." % money(amount)


## Anzahl Bergungsteile, die eine Auswahl kostet
func picks_cost(items: Array, picks: Array) -> int:
	var n := 0
	for i in picks:
		n += int(items[i]["cost"])
	return n


func storage_used() -> float:
	var t := 0.0
	for s in storage:
		t += stored_tons(s)
	return t + scrap_tons() + ammo_tons()


func armor_scrap_total() -> int:
	var n := 0
	for k in armor_scrap:
		n += int(armor_scrap[k])
	return n


func scrap_tons() -> float:
	return float(armor_scrap_total()) / ARMOR_PER_TON + float(structure_scrap) / STRUCTURE_PER_TON


## Schrott ins Lager legen, so weit Platz ist. Gibt die eingelagerten Punkte zurück.
func add_scrap(kind: String, points: int, armor_type := "standard") -> int:
	var per := ARMOR_PER_TON if kind == "armor" else STRUCTURE_PER_TON
	var fit := mini(points, int(floor(storage_free() * per + 0.001)))
	if fit <= 0:
		return 0
	if kind == "armor":
		armor_scrap[armor_type] = int(armor_scrap.get(armor_type, 0)) + fit
	else:
		structure_scrap += fit
	return fit


func scrap_text() -> String:
	return "Panzerungsschrott %d · Strukturteile %d · Ersatzteile %d" % [armor_scrap_total(), structure_scrap, spares]


func storage_free() -> float:
	return maxf(0.0, storage_tons - storage_used())


## Nächste Ausbaustufe des Lagers: Preis, -1 = voll ausgebaut
func storage_upgrade_price() -> int:
	var lvl := storage_level
	return STORAGE_PRICES[lvl] if lvl < STORAGE_PRICES.size() else -1


func upgrade_storage() -> String:
	var price := storage_upgrade_price()
	if price < 0:
		return "Das Lager ist voll ausgebaut."
	if credits < price:
		return "Zu teuer: %s." % money(price)
	_book(-price, "Lager")
	storage_level += 1
	storage_tons += STORAGE_STEP
	save()
	return "Lager ausgebaut auf %s t für %s." % [_tons(storage_tons), money(price)]


# --- Munitionsvorrat ---------------------------------------------------------

## Munitionstyp eines Munitionsfachs (Komponenten-ID) oder einer Waffe
static func ammo_type(comp_id: String) -> String:
	var wid: String = Defs.COMPONENTS[comp_id].get("for", comp_id)
	if wid.begins_with("w_lrm"):
		return "lrm"
	if wid.begins_with("w_srm"):
		return "srm"
	return wid.trim_prefix("w_")


## Vorratseinheiten je Schuss (Raketen je Salve, sonst 1)
static func ammo_per_shot(comp_id: String) -> int:
	var wid: String = Defs.COMPONENTS[comp_id].get("for", comp_id)
	return int(Defs.WEAPONS[wid].get("missiles", 1))


func ammo_tons() -> float:
	var t := 0.0
	for k in ammo:
		t += float(ammo[k]) / AMMO_TYPES[k][1]
	return t


static func ammo_amount_text(type: String, units: int) -> String:
	return "%s: %d · %s t" % [AMMO_TYPES[type][0], units, _tons(float(units) / AMMO_TYPES[type][1])]


## Munition ins Lager legen, so weit Platz ist. Gibt die eingelagerten Einheiten zurück.
func add_ammo(type: String, units: int) -> int:
	var fit := mini(units, int(floor(storage_free() * AMMO_TYPES[type][1] + 0.001)))
	if fit <= 0:
		return 0
	ammo[type] = int(ammo.get(type, 0)) + fit
	return fit


func uses_ammo(type: String) -> bool:
	for state in hangar:
		for w in Mech.from_state(state).weapons():
			if Defs.WEAPONS[w.id].get("ammo", false) and ammo_type(w.id) == type:
				return true
	return false


func buy_ammo_type(type: String) -> String:
	var price: int = AMMO_TYPES[type][2]
	if credits < material_price(price, uses_ammo(type)):
		return "Zu teuer."
	if storage_free() < 1.0 - 0.001:
		return "Kein Platz im Lager."
	pay_material(price, uses_ammo(type))
	add_ammo(type, AMMO_TYPES[type][1])
	save()
	return "1 t %s gekauft für %s." % [AMMO_TYPES[type][0], money(price)]


## Munitionstypen, die die Mechs im Hangar brauchen, und Typen im Vorrat
func ammo_types_needed() -> Array:
	var out: Array = []
	for st in hangar:
		var m := Mech.from_state(st)
		for z in Defs.ZONES:
			for c in m.zones[z]["comps"]:
				if Defs.COMPONENTS[c["id"]].get("ammo", false):
					var t := ammo_type(c["id"])
					if not out.has(t):
						out.append(t)
	for t in ammo:
		if int(ammo[t]) > 0 and not out.has(t):
			out.append(t)
	return out


func ammo_text() -> String:
	var parts: Array = []
	for t in AMMO_TYPES:
		if int(ammo.get(t, 0)) > 0:
			parts.append("%s %d" % [AMMO_TYPES[t][0], ammo[t]])
	return ", ".join(parts) if not parts.is_empty() else "kein Vorrat"


## Leere Munitionsfächer eines Mechs: [{zone, index, id, type, missing (Schuss)}]
func ammo_bins(index: int) -> Array:
	var out: Array = []
	var m := Mech.from_state(hangar[index])
	for z in Defs.ZONES:
		if m.zones[z]["destroyed"]:
			continue
		var cs: Array = m.zones[z]["comps"]
		for i in cs.size():
			var cd: Dictionary = Defs.COMPONENTS[cs[i]["id"]]
			if cd.get("ammo", false) and not cs[i]["destroyed"] and cs[i]["shots"] < cd["shots"]:
				out.append({"zone": z, "index": i, "id": cs[i]["id"], "type": ammo_type(cs[i]["id"]),
					"missing": cd["shots"] - cs[i]["shots"]})
	return out


## Fächer aus dem Vorrat nachladen (kostenlos, auch unterwegs). zone "" = alle Fächer.
func reload(index: int, zone := "", comp := -1) -> String:
	var m := Mech.from_state(hangar[index])
	var loaded := 0
	var short := {}
	for b in ammo_bins(index):
		if zone != "" and (b["zone"] != zone or (comp >= 0 and b["index"] != comp)):
			continue
		var per := ammo_per_shot(b["id"])
		var have := int(ammo.get(b["type"], 0))
		var shots := mini(int(b["missing"]), have / per)
		if shots < int(b["missing"]):
			short[b["type"]] = true
		if shots <= 0:
			continue
		ammo[b["type"]] = have - shots * per
		m.zones[b["zone"]]["comps"][b["index"]]["shots"] += shots
		loaded += shots
	hangar[index] = m.to_state()
	save()
	var t := "%d Schuss nachgeladen." % loaded if loaded > 0 else "Nichts nachgeladen."
	if not short.is_empty():
		var names: Array = []
		for k in short:
			names.append(AMMO_TYPES[k][0])
		t += " Zu wenig im Vorrat: %s." % ", ".join(names)
	return t


## Wie viel Munition die Fächer eines Mechs aus dem Vorrat bekommen könnten: [Schuss möglich, Schuss fehlend]
func reload_preview(index: int) -> Array:
	var pool := ammo.duplicate()
	var can := 0
	var miss := 0
	for b in ammo_bins(index):
		var per := ammo_per_shot(b["id"])
		var shots := mini(int(b["missing"]), int(pool.get(b["type"], 0)) / per)
		pool[b["type"]] = int(pool.get(b["type"], 0)) - shots * per
		can += shots
		miss += int(b["missing"])
	return [can, miss]


static func item_tons(id: String) -> float:
	if Defs.COMPONENTS[id].get("ammo", false):
		return Defs.COMPONENTS[id].get("tons", AMMO_PART[0])
	return PARTS[id][0]


## Gewicht eines Lagerstücks (Bauteil oder Gliedmaße)
static func stored_tons(item: Dictionary) -> float:
	if item["id"] == "limb":
		return float(item["tons"])
	# Im Lager zählt die ausgeladene Munition separat. Ein leeres Fach belegt dort keine zweite Tonne.
	if Defs.COMPONENTS[item.id].get("ammo", false):
		return float(item.shots * ammo_per_shot(item.id)) / AMMO_TYPES[ammo_type(item.id)][1]
	return item_tons(item["id"])


static func item_value(item: Dictionary) -> int:
	if item["id"] == "limb":
		return int(item["structure"]) * PRICE_STRUCTURE / 2
	var cd: Dictionary = Defs.COMPONENTS[item["id"]]
	if cd.get("ammo", false):
		return int(AMMO_PART[1] * stored_tons(item) + 200 * item_tons(item.id))
	return roundi(PARTS[item["id"]][1] * (1.5 if item.get("quality", "") == "Meisterstück" else 1.0))


## Seit 2.1.0: Bestand in Kurzform (Bergung): Schrott und Ersatzteile, Munition, Teile im Lager gruppiert
func stock_lines() -> Array:
	var out: Array = ["Panzerungsschrott %d · Strukturteile %d · Ersatzteile %d" % [armor_scrap_total(), structure_scrap, spares]]
	var am: Array = []
	for t in AMMO_TYPES:
		if int(ammo.get(t, 0)) > 0:
			am.append("%s %d" % [AMMO_TYPES[t][0], int(ammo[t])])
	out.append("Munition: " + (", ".join(am) if not am.is_empty() else "keine"))
	for group in stock_groups():
		out.append("%s × %d" % [item_text(storage[group.index]), group.count])
	return out


const CATEGORIES := ["Waffen", "Munition", "Module", "Mechkomponenten", "Sonstige Ausrüstung"]


static func stock_key(item: Dictionary) -> String:
	# Auch verschachtelte Gliedmaßen und unterschiedliche Füllstände unterscheiden.
	return JSON.stringify(item, "", true, true)


static func category(id: String) -> int:
	if Defs.WEAPONS.has(id) or Defs.AXES.has(id):
		return 0
	if Defs.COMPONENTS.get(id, {}).get("ammo", false):
		return 1
	if id in ["jump_jet", "heat_sink", "double_sink"]:
		return 2
	if id == "limb" or Defs.COMPONENTS.has(id):
		return 3
	return 4


func stock_groups() -> Array:
	var groups := {}
	for i in storage.size():
		var item: Dictionary = storage[i]
		var key := stock_key(item)
		if not groups.has(key):
			groups[key] = {"index": i, "count": 0, "category": category(item.id), "label": item_text(item)}
		groups[key].count += 1
	var result := groups.values()
	result.sort_custom(func(a, b):
		if a.category != b.category:
			return a.category < b.category
		return a.label.naturalnocasecmp_to(b.label) < 0)
	return result


static func item_text(item: Dictionary) -> String:
	var name := _item_label(item)
	if item.has("quality"):
		name += " · " + str(item.quality)
	if item.get("destroyed", false):
		name += " · zerstört"
	elif item.get("hits", 0) > 0:
		name += " · %d Treffer" % item.hits
	return name


static func _item_label(item: Dictionary) -> String:
	if item["id"] == "limb":
		return limb_text(item)
	var cd: Dictionary = Defs.COMPONENTS[item["id"]]
	if cd.get("ammo", false):
		if item.shots == 0:
			return "Leeres Fach · %s" % cd.name
		return "%s (%d Schuss)" % [cd["name"], item["shots"]]
	return cd["name"] + (" · " + Arsenal.bonus(item.id) if Arsenal.BONUSES.has(item.id) else "")


# =====================================================================
# Belohnungskarten, Deck
# =====================================================================

func reward_offer() -> Array:
	return _card_offer(3)


func add_card(id: String) -> void:
	deck.append(id)
	save()


func remove_card(index: int) -> void:
	deck.remove_at(index)
	save()


## Belastungskarten an den Zustand anpassen (Albtraum, Wackliges Gyroskop)
func sync_burdens() -> void:
	var want_nightmare := injuries >= 3
	if want_nightmare and not deck.has("burden_nightmare"):
		deck.append("burden_nightmare")
	elif not want_nightmare:
		deck.erase("burden_nightmare")
	var gyro_hit := active_mech().comp_hits("gyro") > 0
	if gyro_hit and not deck.has("burden_gyro"):
		deck.append("burden_gyro")
	elif not gyro_hit:
		deck.erase("burden_gyro")


# =====================================================================
# Schulden
# =====================================================================

func rate() -> int:
	# Seit 3.0.0: Auf dem Rebellenweg ruhen die Raten (der Schuldschein liegt vor Gericht)
	if act == 2 and act2_path == "rebel":
		return 0
	return int(round(debt * interest)) + mini(int(cfg["principal"]), debt)


func rate_due_in() -> int:
	return rate_due_at - encounters


## Station abgeschlossen. Gibt {"rate": Betrag oder 0, "paid": bool, "lines": []} zurück.
func finish_encounter() -> Dictionary:
	if act == 3 and (encounters >= visited.size() or game_over != "" or (current().type in FIGHTS and not current().get("fought", false))):
		return {"rate": 0, "paid": false, "lines": []}
	encounters += 1
	var out := {"rate": 0, "paid": true, "lines": advance_jobs()}
	_pilots_tick(out["lines"])
	rescale_path()
	if int(staff.get("medic", 0)) > 0:
		var healed := false
		for p in pilots:
			if int(p["injuries"]) > 0 and int(p["injuries"]) < 6:
				p["injuries"] = int(p["injuries"]) - 1
				healed = true
		if healed:
			sync_burdens()
			out["lines"].append("Die Sanitäterin versorgt die Piloten: je 1 Verletzung weniger.")
	if act == 3:
		Act3.settle(self, out)
		save()
		return out
	if encounters >= rate_due_at and game_over == "":
		var r := rate()
		var service := fleet_cost()
		var w := wages() + service
		out.lines.append("Mechunterhalt · %s für %d Maschinen" % [money(service), hangar.size()])
		out["rate"] = r + w
		if credits < r + w and not bool(cfg["bankrupt"]):
			# Einstellung (seit 2.0.0): keine Pleite; die Rate wandert auf die Schulden, der Gläubiger sitzt im Nacken
			out["paid"] = false
			debt += r + w - credits
			out["lines"].append("Rate nicht bezahlt: %s fehlen und kommen auf die Schulden. Restschuld %s." % [money(r + w - credits), money(debt)])
			# Seit 3.10.0: verspäteter Lohn drückt die Moral
			if wages() > 0:
				for p in pilots.slice(1):
					add_morale(p, -1)
				out["lines"].append("Die Löhne kommen zu spät: Moral aller Piloten −1.")
			_book(-mini(credits, r), "Schuldendienst")
			_book(-mini(credits, service), "Mechunterhalt")
			_book(-credits, "Löhne")
			rate_due_at += int(cfg["rate_every"])
			if not deck.has("burden_creditor"):
				deck.append("burden_creditor")
				out["lines"].append("„Gläubiger im Nacken“ kommt ins Deck.")
		elif credits < r + w:
			out["paid"] = false
			game_over = "Pleite: Die Rate von %s ist fällig%s, du hast nur %s. Die Hafenbank pfändet deinen Mech." % [money(r),
				" (dazu Löhne und Unterhalt %s)" % money(w) if w > 0 else "", money(credits)]
		else:
			_book(-r, "Schuldendienst")
			_book(-service, "Mechunterhalt")
			_book(-wages(), "Löhne")
			if r > 0:
				debt -= mini(int(cfg["principal"]), debt)
			rate_due_at += int(cfg["rate_every"])
			if r > 0:
				out["lines"].append("Rate bezahlt: %s%s. Restschuld %s." % [money(r), ", Löhne und Unterhalt %s" % money(w) if w > 0 else "", money(debt)])
			elif w > 0:
				out["lines"].append("Löhne und Unterhalt bezahlt: %s. Die Raten ruhen." % money(w))
			if r > 0 and credits < CREDITOR_LIMIT and not deck.has("burden_creditor"):
				deck.append("burden_creditor")
				out["lines"].append("Knapp bezahlt: „Gläubiger im Nacken“ kommt ins Deck.")
	var n := current()
	if game_over == "" and n.get("type", "") == "boss":
		act_done = true
		if act == 2:
			# Seit 3.0.0: Mit Vargas Sturz ist Maras Schuldschein nichtig
			debt = 0
	save()
	return out


# =====================================================================
# Akt II (seit 3.0.0)
# =====================================================================

## Ruks Logbuch mit den Folgen aus Akt I: [[Titel, Text], …]
func logbook_pages() -> Array:
	var jory := false
	for p in pilots:
		if p["name"] == SECOND_PILOT:
			jory = true
	var mara := "Du warst nie an ihrem Grab. Vielleicht findest du dort Ruhe, wo du die Wahrheit findest."
	if deck.has("maras_lesson"):
		mara = "An Maras Grab hast du Ruhe gefunden. Jetzt willst du Antworten."
	var intel := ""
	if flags.get("intel", false):
		intel = "Der Pirat, den du gefangen genommen hast, kannte Brakk: „Er flieht, wenn es eng wird. Aber er kommt immer zurück.“\n\n"
	var jt := "Jory liest den Namen zweimal. „Brakk hat damals die Silos angezündet“, sagt er. „Ich komme mit.“" if jory \
		else "Niemand aus Maras alter Truppe ist mehr da, um dir zu sagen, wer Brakk ist. Du wirst es selbst herausfinden."
	var out: Array = []
	for pg in Act2.LOGBOOK:
		out.append([pg[0], String(pg[1]).replace("{mara}", mara).replace("{intel}", intel).replace("{jory}", jt)])
	return out


## Akt II beginnen: Weg wählen, neuer Pfad über zwei Welten. Der Hangar, die Truppe und das Deck bleiben.
## Seit 3.5.0: Vorschläge für den Truppennamen
const UNIT_NAMES := ["Maras Erben", "Aschefalken", "Hesper-Garde", "Voss-Kompanie", "Die Bergungsrechtler", "Eiserne Ernte"]
## Zeitsprung zwischen Akt I und Akt II
const ACT2_YEAR := 3028


## Seit 3.5.0: Zeitsprung. Die Jahre heilen die Piloten, Voss erledigt alle Aufträge, jeder Pilot +1 XP.
func time_jump() -> Array:
	var lines: Array = []
	for p in pilots:
		p["injuries"] = 0
	var done := advance_jobs(true)
	for i in pilots.size():
		add_xp(1, i)
	lines.append("Drei Jahre vergehen. Alle Verletzungen sind verheilt, jeder Pilot hat 1 XP dazugewonnen.")
	if not done.is_empty():
		lines.append("Voss hat die laufenden Aufträge erledigt.")
	return lines


func start_act2(choice: String, name := "") -> void:
	act = 2
	act2_path = choice
	if name.strip_edges() != "":
		unit_name = name.strip_edges().left(28)
	time_jump()
	act_done = false
	position = ""
	visited.clear()
	encounters = 0
	rate_due_at = int(cfg["rate_every"])
	flags["act1_wins"] = wins
	if choice == "creditor":
		interest = 0.0
	_act2_reinforcement()
	generate_path()
	save()


## Seit 3.12.0: Ehrenknoten „Verstärkung zu Akt II“: ein einsatzbereiter mittlerer Mech (45–55 t) mit regulärem Pilot
const REINFORCE_TONS := [45, 55]


func _act2_reinforcement() -> void:
	if int(meta_bon.get("verstaerkung", 0)) <= 0 or flags.has("act2_reinforce"):
		return
	var r := RandomNumberGenerator.new()
	r.seed = hash([rng.seed, "verstaerkung"])
	var pool: Array = Defs.MECH_CHOICES.filter(func(id): return era_available(id) and not Defs.MECHS[id].get("clan", false) \
		and int(Defs.MECHS[id]["tonnage"]) >= REINFORCE_TONS[0] \
		and int(Defs.MECHS[id]["tonnage"]) <= REINFORCE_TONS[1])
	var id: String = pool[r.randi_range(0, pool.size() - 1)]
	if hangar.size() >= hangar_slots:
		hangar_slots += HANGAR_STEP
	hangar.append(Mech.create(id).to_state())
	var used := {}
	for p in pilots:
		used[p["name"]] = true
	var free: Array = PILOT_NAMES.filter(func(nm): return not used.has(nm))
	var name: String = free[r.randi_range(0, free.size() - 1)] if not free.is_empty() else "Verstärkung"
	var p := new_pilot(name, PILOT["regular"][1], PILOT["regular"][2])
	p["mech"] = hangar.size() - 1
	_meta_morale(p)
	pilots.append(p)
	flags["act2_reinforce"] = "Verstärkung: %s stößt mit einem %s zur Truppe (regulär, einsatzbereit)." % [name, Defs.MECHS[id]["name"]]


## Name der Welt zur aktuellen Reihe (Akt II), sonst Hesper IV
func at_base() -> bool:
	return act == 3 and not act_done and game_over == "" and home.contract.is_empty()


func boss_title() -> String:
	return ["", "Kapitän Ruk", Act2.NEMESIS, Act3.BOSS][act]


func era_available(id: String) -> bool:
	if Defs.MECHS[id].get("clan", false):
		return act == 3 and home.get("invasion", false) and int(home.get("year", 3050)) >= 3050
	if Defs.MECHS[id].has("year"):
		return act == 3 and int(home.get("year", 3030)) >= Defs.MECHS[id].year
	return act >= int(Defs.MECHS[id].get("first_act", 1))


func lance_tons() -> int:
	var total := 0
	for pair in lance():
		total += int(Defs.MECHS[hangar[pair[1]].id].tonnage)
	return total


func start_act3() -> bool:
	if act != 2 or not act_done or game_over != "":
		return false
	time_jump()
	for p in pilots:
		p.down = 0
	act = 3
	act_done = false
	position = ""
	rows = []
	visited = []
	encounters = 0
	rate_due_at = 4
	debt = 0
	interest = 0.0
	deck.erase("burden_creditor")
	sync_burdens()
	pending_fight = {}
	combat_snap = {}
	HomeBase.open(self)
	save()
	return true


func world_name() -> String:
	if act == 3:
		return "HESPER IV" if at_base() or act_done or encounters >= BOSS_ROW else String(home.contract.world).to_upper()
	if act == 1:
		return "HESPER IV"
	var row := 0
	if position != "":
		row = int(current().get("row", 0))
	return String(Act2.world(row)["name"]).to_upper()


## Vertragsverhandlung gibt es in Akt I und II für Kontrakte, Feldzüge und Elite-Kämpfe
func negotiable(n: Dictionary) -> bool:
	return act in [1, 2] and n.get("type", "") in ["contract", "elite"] and int(n.get("reward", 0)) > 0


func terms(n: Dictionary) -> Dictionary:
	var t: Dictionary = n.get("terms", Act2.NEG_DEFAULT)
	return t if Act2.terms_ok(t) else Act2.NEG_DEFAULT.duplicate()


## Einen Punkt von from nach to schieben (nur vor dem Einsatz). Gibt eine Meldung zurück ("" = ok).
func shift_term(n: Dictionary, from: String, to: String) -> String:
	if not negotiable(n):
		return "Kein verhandelbarer Vertrag."
	if n.get("terms_locked", false):
		return "Der Vertrag ist schon unterschrieben."
	var t := terms(n).duplicate()
	if int(t[from]) <= 0:
		return "Für %s ist kein Punkt mehr übrig." % Act2.NEG_NAMES[from]
	t[from] = int(t[from]) - 1
	t[to] = int(t[to]) + 1
	n["terms"] = t
	return ""


func advance_amount(n: Dictionary) -> int:
	if not negotiable(n):
		return 0
	return int(round(int(n["reward"]) * Act2.NEG_ADVANCE * int(terms(n)["advance"]) / 500.0)) * 500


func terms_text(n: Dictionary) -> String:
	var t := terms(n)
	var total := advance_amount(n)
	var first := roundi(total / 3.0)
	var trade := int(n.get("trade", 0))
	var advance := "%s sofort, %s nach Einsatz" % [money(first), money(total - first)]
	if n.get("terms_locked", false):
		advance = "%s erhalten" % money(int(n.get("advance_paid", 0)))
	return "Vorschuss %d (%s) · Bergung +%d %s · Prämie +%d %% bei Sieg\nRückkauf je %s · Grundrecht %s, verhandelt %s" % [
		int(t["advance"]), advance, int(t["salvage"]), PICK, int(t["bonus"]) * int(Act2.NEG_BONUS * 100),
		PICK, money(trade), money(roundi(0.75 * trade))]


## Feldzug: nach einer gewonnenen Etappe direkt die nächste (ohne Werkstatt). true = es geht weiter.
func campaign_next() -> bool:
	var n := current()
	if not n.get("campaign", false) or not n.get("fought", false) or not n.get("stage_won", false):
		return false
	if int(n.get("stage", 0)) >= Act2.CAMPAIGN_STAGES - 1:
		return false
	n["stage"] = int(n.get("stage", 0)) + 1
	n["fought"] = false
	n["stage_won"] = false
	n["map_seed"] = rng.randi()
	n.erase("eseed")
	_fill_enemies(n)
	save()
	return true


func special_payment(amount: int) -> String:
	amount = mini(amount, mini(credits, debt))
	if amount <= 0:
		return "Nichts zu tilgen."
	_book(-amount, "Schuldendienst")
	debt -= amount
	var t := "Sondertilgung %s. Restschuld %s." % [money(amount), money(debt)]
	if amount >= CREDITOR_PAYMENT and deck.has("burden_creditor"):
		deck.erase("burden_creditor")
		t += " „Gläubiger im Nacken“ ist weg."
	var dl: Array = []
	late_deeds(dl)
	if not dl.is_empty():
		t += "\n" + "\n".join(dl)
	save()
	return t


# =====================================================================
# Ereignisse
# =====================================================================

## Sonder-XP aus Ereignissen nach der Einstellung (seit 2.0.0)
func event_xp(base: int) -> int:
	return int(round(base * float(cfg["event_xp"])))


## Ereignistext mit der tatsächlichen Sonder-XP
func xp_text(t: String) -> String:
	return t.replace("+1 XP", "+%d XP" % event_xp(1))


## Aktabhängige Auswahltexte ohne Änderung der Ereignisvorlagen.
func event_description(ev: String) -> Dictionary:
	if Encounters.STORIES.has(ev):
		var story: Dictionary = Encounters.STORIES[ev]
		var choices := []
		for o in story.options:
			choices.append(o[0] + "\n" + Encounters.summary(self, o[2]))
		return {"title": story.title, "hint": story.hint, "text": story.text, "choices": choices}
	var d: Dictionary = EVENTS[ev].duplicate(true)
	if ev == "wounded_pirate" and act == 2:
		d["choices"][0] = "Anflugroute erfragen (VTOL zwei Runden später, sonst verliert Brakk Scharfschütze, +1 XP)"
	return d


## Entscheidung umsetzen. Gibt {"text": String, "fight": bool, "card": bool} zurück.
func event_choice(ev: String, choice: int) -> Dictionary:
	var out := {"text": "", "fight": false, "card": false}
	if Encounters.STORIES.has(ev):
		var n := current()
		var key := "interlude" if act == 3 else "event"
		var done := "interlude_done" if act == 3 else "event_done"
		if n.get(key, "") != ev or n.get(done, false) or choice < 0 or choice >= Encounters.STORIES[ev].options.size():
			out.text = "Diese Wahl steht nicht mehr zur Verfügung."
			return out
		var why := Encounters.blocked(self, ev, choice)
		if why != "":
			out.text = why
			return out
		n[done] = true
		out.text = Encounters.resolve(self, ev, choice)
		save()
		return out
	current()["event_done"] = true
	match ev:
		"wounded_pirate":
			match choice:
				0:
					add_xp(event_xp(1))
					if act == 2:
						flags["route"] = true
						out["text"] = "Du kennst die Anflugroute. Im Finale kommt der VTOL zwei Runden später. Ohne VTOL verliert Brakk „Scharfschütze“. (+1 XP)"
					else:
						flags["intel"] = true
						out["text"] = "Der Pirat redet. Ruk verliert die Karte „Scharfschütze“. (+1 XP)"
				1:
					flags["sapper"] = act
					out["text"] = "Er verrät dir den Funkcode des Bosses. Die Funksabotage senkt dessen Initiative um 4 statt 2."
				2:
					spares += 3
					out["text"] = "Du schlachtest das Wrack aus: +3 Ersatzteile."
		"smuggler":
			match choice:
				0:
					if credits < 15000:
						out["text"] = "Du hast nicht genug Geld. Der Schmuggler zuckt mit den Schultern."
					else:
						_book(-15000, "Material")
						_fill_all_ammo()
						out["text"] = "Alle Munitionsfächer sind voll."
				1:
					if credits < 4000:
						out["text"] = "Selbst für Ramsch reicht dein Geld nicht."
					else:
						_book(-4000, "Material")
						_fill_all_ammo()
						deck.append("burden_jam")
						out["text"] = "Alle Fächer voll, aber die Gurte sind verbogen: „Klemmende Zufuhr“ kommt ins Deck."
				2:
					out["text"] = "Du fährst weiter."
		"convoy":
			if choice == 0:
				out["card"] = true
				add_xp(event_xp(1))
				if rng.randf() < 0.5:
					out["fight"] = true
					out["text"] = "Auf halber Strecke schlagen Banditen zu! Bring den Konvoi durch, damit die Mechaniker dir beim Boss helfen. (+1 XP)"
				else:
					flags["mechanics"] = act
					out["text"] = "Der Konvoi kommt sicher an. Eine alte MechKriegerin zeigt dir einen Trick. Die Mechaniker versprechen dir vor dem Bosskampf zusätzliche Panzerplatten. (+1 XP)"
			else:
				out["text"] = "Der Konvoi zieht allein weiter."
		"wreck":
			if choice == 0:
				var r := rng.randi_range(1, 20)
				if r <= 6:
					var m := active_mech()
					for i in 2:
						var z: String = Defs.ZONES[rng.randi_range(0, Defs.ZONES.size() - 1)]
						m.zones[z]["armor"] = maxi(0, m.zones[z]["armor"] - 5)
					set_active_state(m)
					out["text"] = "Eine Sprengfalle! Dein Mech verliert Panzerung (W20: %d)." % r
				elif r <= 14:
					spares += 4
					out["text"] = "Brauchbare Teile: +4 Ersatzteile (W20: %d)." % r
				else:
					var pool := ["w_ml", "w_srm4", "w_lrm10", "w_ll", "heat_sink"]
					var id: String = pool[rng.randi_range(0, pool.size() - 1)]
					if storage_free() >= PARTS[id][0]:
						storage.append({"id": id, "shots": 0})
						out["text"] = "Ein Fund: %s, ins Lager (W20: %d)." % [Defs.COMPONENTS[id]["name"], r]
					else:
						spares += 3
						out["text"] = "Ein Fund, aber das Lager ist voll: +3 Ersatzteile (W20: %d)." % r
			else:
				out["text"] = "Du lässt das Wrack liegen."
		"bank":
			if choice == 0:
				rate_due_at += int(cfg["rate_every"])
				interest += 0.02
				out["text"] = "Die nächste Rate ist erst in %d Begegnungen fällig. Zins jetzt %d %%." % [rate_due_in(), int(round(interest * 100))]
			else:
				out["text"] = "Der Bote fliegt davon."
		"maras_thread":
			if choice == 0:
				if credits < 10000:
					out["text"] = "Du hast nicht genug Geld. Der Lademeister schüttelt den Kopf und trinkt aus."
				else:
					_book(-10000, "Ereignis")
					var li := deck.find("maras_lesson")
					var bi := deck.find("burden_mara")
					if li >= 0:
						deck[li] = "maras_legacy"
						out["text"] = "In Maras Notizen steht in ihrer Handschrift, was sie dir nie gesagt hat. „Maras Lektion“ wird zu „Maras Vermächtnis“."
					elif bi >= 0:
						deck[bi] = "maras_lesson"
						out["text"] = "Maras Notizen erzählen, wofür sie gekämpft hat. „Erinnerung an Mara“ wird zu „Maras Lektion“."
					else:
						add_xp(event_xp(2))
						out["text"] = "Maras Notizen zeigen dir Vargas Konten. Du verstehst endlich, was auf dem Spiel steht. (+2 XP)"
					flags["mara_thread"] = true
			else:
				add_xp(event_xp(1))
				out["text"] = "Er erzählt von Mara, wie sie jung war. Du gehst leichter, als du gekommen bist. (+1 XP)"
		"maras_grave":
			if choice == 0:
				var i := deck.find("burden_mara")
				if i >= 0:
					deck[i] = "maras_lesson"
					out["text"] = "Du bleibst lange. Als du gehst, hörst du ihre Stimme ganz ruhig. „Erinnerung an Mara“ wird zu „Maras Lektion“."
				else:
					out["text"] = "Du bleibst eine Weile und fährst dann weiter."
			else:
				out["text"] = "Du fährst vorbei, ohne anzuhalten."
	out["text"] = xp_text(out["text"])
	save()
	return out


func _fill_all_ammo() -> void:
	var m := active_mech()
	for z in Defs.ZONES:
		if m.zones[z]["destroyed"]:
			continue
		for comp in m.zones[z]["comps"]:
			if Defs.COMPONENTS[comp["id"]].get("ammo", false) and not comp["destroyed"]:
				comp["shots"] = Defs.COMPONENTS[comp["id"]]["shots"]
	set_active_state(m)


## Hinterhalt nach dem Konvoi-Ereignis: Gefecht in der aktuellen Station
func convoy_ambush() -> Dictionary:
	var n := current()
	n["convoy_ambush"] = true
	n["enemies"] = _enemies_for(n["row"], false)
	n["reward"] = 10000
	n["salvage"] = 2
	n["map_seed"] = rng.randi()
	n["risk"] = risk(n["enemies"])
	return briefing(n)


# =====================================================================
# Werkstatt
# =====================================================================

## Was an einem Mech zu reparieren ist, je Zone (siehe zone_repairs). field: Feldreparatur unterwegs.
func repair_entries(index: int, field := false) -> Array:
	var m := Mech.from_state(hangar[index])
	var out: Array = []
	for z in Defs.ZONES:
		out.append_array(zone_repairs(m, z, field, {}, index))
	return out


## Reparaturen einer Zone. Eintrag: {"zone", "kind": "zone"|"armor"|"structure"|"comp", "index" (Bauteil),
## "points", "scrap" (verbrauchter Schrott), "spares" (verbrauchte Ersatzteile), "part" (Teil aus dem Lager),
## "job" (Dauer in Begegnungen, 0 = sofort), "cost", "text", "ok", "why"}.
## Bauteile einer zerstörten Zone erscheinen erst, wenn die Zone neu aufgebaut ist.
## Unterwegs werden zerstörte Zonen und Bauteile zu Aufträgen mit Dauer (Material muss vorhanden sein).
## pool: {"armor", "structure", "spares"} statt der Lagerbestände (für Gesamtpreise).
## index: Mech im Hangar, damit laufende Aufträge erkannt werden (-1 = keiner).
func zone_repairs(m: Mech, z: String, field := false, pool := {}, index := -1) -> Array:
	if pool.is_empty():
		pool = _pool()
	var out: Array = []
	var zd: Dictionary = m.zones[z]
	if zd["destroyed"]:
		var e := _material_entry("zone", z, zd["structure_max"], field, pool)
		out.append(_mark_job(e, index))
		# Seit 3.12.0: unterwegs auf Wunsch sofort neu aufbauen, mit Ersatzteilen statt Strukturteilen
		if field:
			out.append(_mark_job(_zone_now_entry(z, int(zd["structure_max"]), pool), index))
		# Seit 1.4.0: passende Gliedmaße aus dem Lager anbauen statt neu aufbauen
		for si in storage.size():
			if limb_fits(storage[si], m, z):
				out.append(_mark_job(_limb_entry(m, z, si, field), index))
		return out
	var miss_a: int = (zd["armor_max"] - zd["armor"]) + (zd["rear_max"] - zd["rear"])
	if miss_a > 0:
		out.append(_material_entry("armor", z, miss_a, field, pool))
	var miss_s: int = zd["structure_max"] - zd["structure"]
	if miss_s > 0:
		out.append(_material_entry("structure", z, miss_s, field, pool))
	var cs: Array = zd["comps"]
	for i in cs.size():
		var comp: Dictionary = cs[i]
		if not comp["destroyed"] and comp["hits"] <= 0:
			continue
		var cd: Dictionary = Defs.COMPONENTS[comp["id"]]
		var full: int = roundi(PRICE_AMMO_BIN * item_tons(comp.id)) if cd.get("ammo", false) else PARTS[comp["id"]][2]
		var cost: int = full if comp["destroyed"] else full * comp["hits"] / maxi(1, cd["hits"])
		var what := "%s %s" % [cd["name"], "ersetzen" if comp["destroyed"] else "instand setzen (%d/%d Treffer)" % [comp["hits"], cd["hits"]]]
		var e := {"zone": z, "kind": "comp", "index": i, "points": 0, "scrap": 0, "spares": 0, "part": false,
			"job": 0, "cost": cost, "ok": true, "why": "", "text": what}
		if not field:
			if comp["destroyed"] and _stored_index(comp["id"]) >= 0:
				# Seit 1.4.0: Teil aus dem Lager, es bleibt nur die Arbeit (die Hälfte)
				e["part"] = true
				e["cost"] = int(cost * PART_LABOUR)
				e["text"] += " · Teil aus dem Lager"
			else:
				var use := mini(int(pool["spares"]), cost / SPARE_VALUE)
				e["spares"] = use
				e["cost"] = cost - use * SPARE_VALUE
				if use > 0:
					e["text"] += " · %d Ersatzteile" % use
		elif comp["id"] in WORKSHOP_ONLY:
			e["ok"] = false
			e["why"] = "nur in der Werkstatt"
		else:
			# Auftrag unterwegs: Teil aus dem Lager oder Ersatzteile, dazu Arbeitslohn
			e["job"] = job_len(int(cfg["job_comp"]))
			e["cost"] = int(cost * JOB_LABOUR)
			var need := maxi(1, ceili(float(cost) / SPARE_VALUE))
			if comp["destroyed"] and _stored_index(comp["id"]) >= 0:
				e["part"] = true
				e["text"] += " · Teil aus dem Lager"
			elif int(pool["spares"]) >= need:
				e["spares"] = need
				e["text"] += " · %d Ersatzteile" % need
			else:
				e["ok"] = false
				e["why"] = "braucht %d Ersatzteile oder das Teil im Lager" % need
			e["text"] += " · Auftrag, %d %s" % [e["job"], "Begegnung" if e["job"] == 1 else "Begegnungen"]
		out.append(_mark_job(e, index))
	# Einstellung Reparaturpreise (seit 2.0.0); seit 3.12.0 Ehrenbaum „Werkstattrabatt“ −10 %
	var rf := repair_factor()
	if rf != 1.0:
		for e in out:
			e["cost"] = int(round(int(e["cost"]) * rf))
	return out


# --- Gliedmaßen (seit 1.4.0) ------------------------------------------------

## Gliedmaße aus einer Zone eines Mechs: Struktur und Aktuatoren, ohne Panzerung und Waffen
static func make_limb(m: Mech, z: String) -> Dictionary:
	var zd: Dictionary = m.zones[z]
	var acts: Array = []
	for c in zd["comps"]:
		if c["id"] in ACTUATORS:
			acts.append([c["id"], int(c["hits"]), bool(c["destroyed"])])
	var tons := snappedf(maxf(0.5, m.tonnage * float(LIMB_TONS[z.substr(1, 1)])), 0.5)
	return {"id": "limb", "mech": m.id, "zone": z, "structure": int(zd["structure"]), "structure_max": int(zd["structure_max"]),
		"acts": acts, "tons": tons}


static func limb_text(limb: Dictionary) -> String:
	var kind := "Arm" if String(limb["zone"]).ends_with("A") else "Bein"
	var broken := 0
	for a in limb["acts"]:
		if a[2] or int(a[1]) > 0:
			broken += 1
	return "%s (%s) · Struktur %d/%d%s" % [kind, Defs.MECHS[limb["mech"]]["short"], limb["structure"], limb["structure_max"],
		" · %d Aktuator%s beschädigt" % [broken, "" if broken == 1 else "en"] if broken > 0 else ""]


## Kurzform für die Bergungsliste: „Arm (Javelin) · Str. 5/5 · 1 Akt. kaputt“
static func limb_short(limb: Dictionary) -> String:
	var kind := "Arm" if String(limb["zone"]).ends_with("A") else "Bein"
	var broken := 0
	for a in limb["acts"]:
		if a[2] or int(a[1]) > 0:
			broken += 1
	return "%s (%s) · Str. %d/%d%s" % [kind, Defs.MECHS[limb["mech"]]["short"], limb["structure"], limb["structure_max"],
		" · %d Akt. kaputt" % broken if broken > 0 else ""]


## Passt diese Gliedmaße an die zerstörte Zone? Gleiches Modell, Arm an Arm, Bein an Bein (links und rechts gleich)
static func limb_fits(item: Dictionary, m: Mech, z: String) -> bool:
	if item.get("id", "") != "limb" or not z in LIMB_ZONES or not m.zones[z]["destroyed"]:
		return false
	if Defs.MECHS[item["mech"]]["short"] != Defs.MECHS[m.id]["short"]:
		return false
	return String(item["zone"]).substr(1, 1) == z.substr(1, 1)


## Anbau kostet die halbe Neuanfertigung (Struktur und Aktuatoren), denn das Material liegt vor: nur Arbeit.
## Unterwegs ein Auftrag über eine Begegnung, ohne Strukturteile.
func limb_cost(m: Mech, z: String) -> int:
	var full: int = int(m.zones[z]["structure_max"]) * PRICE_STRUCTURE
	for c in m.zones[z]["comps"]:
		if c["id"] in ACTUATORS:
			full += int(PARTS[c["id"]][2])
	return int(full * PART_LABOUR)


## Seit 3.12.0: zerstörte Zone sofort neu aufbauen (unterwegs, nur auf Wunsch, nicht in „Alles reparieren“):
## Ersatzteile statt Strukturteile, Arbeit zum Preis der Feldreparatur
func _zone_now_entry(z: String, points: int, pool: Dictionary) -> Dictionary:
	var need := ceili(float(points) / ZONE_NOW_SPARE_PTS)
	var e := {"zone": z, "kind": "zone_now", "index": -1, "points": points, "scrap": 0, "spares": need, "part": false,
		"job": 0, "manual": true, "ok": true, "why": "",
		"cost": int(round(points * LABOUR_STRUCTURE * field_factor())),
		"text": "Sofort neu aufbauen, Struktur +%d · %d Ersatzteile" % [points, need]}
	if int(pool["spares"]) < need:
		e["ok"] = false
		e["why"] = "braucht %d Ersatzteile, vorhanden %d" % [need, int(pool["spares"])]
	return e


func _limb_entry(m: Mech, z: String, si: int, field: bool) -> Dictionary:
	var limb: Dictionary = storage[si]
	var e := {"zone": z, "kind": "limb", "index": si, "points": 0, "scrap": 0, "spares": 0, "part": false,
		"job": job_len(int(cfg["job_comp"])) if field else 0, "cost": limb_cost(m, z), "ok": true, "why": "",
		"text": "Gliedmaße anbauen: %s" % limb_text(limb)}
	if e["job"] > 0:
		e["text"] += " · Auftrag, %d %s" % [e["job"], "Begegnung" if e["job"] == 1 else "Begegnungen"]
	return e


## Läuft für diesen Eintrag schon ein Auftrag? Dann ist er gesperrt.
func _mark_job(e: Dictionary, index: int) -> Dictionary:
	if index < 0:
		return e
	for j in jobs:
		var same: bool = j["kind"] == e["kind"] and int(j["comp"]) == int(e["index"])
		# Neuaufbau und Anbau einer Gliedmaße schließen sich aus
		if j["kind"] in ["zone", "limb"] and e["kind"] in ["zone", "limb", "zone_now"]:
			same = true
		if int(j["index"]) == index and j["zone"] == e["zone"] and same:
			e["ok"] = false
			var left := maxi(1, int(j["done"]) - encounters)
			e["why"] = "in Arbeit, fertig nach %d %s" % [left, "Begegnung" if left == 1 else "Begegnungen"]
			e["busy"] = true
	return e


func _stored_index(comp_id: String) -> int:
	for i in storage.size():
		if storage[i]["id"] == comp_id:
			return i
	return -1


func _pool() -> Dictionary:
	return {"armor": armor_scrap_total(), "structure": structure_scrap, "spares": spares}


func _material_entry(kind: String, z: String, points: int, field: bool, pool: Dictionary) -> Dictionary:
	var armor := kind == "armor"
	var have: int = pool["armor"] if armor else pool["structure"]
	var use := mini(have, points)
	var buy := points - use
	var e := {"zone": z, "kind": kind, "index": -1, "points": points, "scrap": use, "spares": 0, "part": false,
		"job": 0, "ok": true, "why": ""}
	var factor := field_factor() if field else 1.0
	if field and kind == "zone":
		# Auftrag unterwegs: die ganze Struktur aus Strukturteilen, dauert JOB_ZONE Begegnungen, normaler Lohn
		e["job"] = 0 if HomeBase.level(self, "shop") == 3 else job_len(int(cfg["job_zone"]))
		factor = 1.0
		buy = 0
		if use < points:
			e["ok"] = false
			e["why"] = "braucht %d Strukturteile, vorhanden %d" % [points, have]
	elif field and kind == "structure":
		# unterwegs gibt es kein Strukturmaterial zu kaufen
		buy = 0
		e["points"] = use
		if use <= 0:
			e["ok"] = false
			e["why"] = "Unterwegs nur mit Strukturteilen."
	var labour := LABOUR_ARMOR if armor else LABOUR_STRUCTURE
	var price := PRICE_ARMOR if armor else PRICE_STRUCTURE
	e["cost"] = int(round((use * labour + buy * price) * factor))
	var what := {"armor": "Panzerung", "structure": "Struktur", "zone": "Zone neu aufbauen, Struktur"}[kind] as String
	e["text"] = "%s +%d" % [what, e["points"]]
	if use > 0:
		e["text"] += " · %d %s" % [use, "Panzerungsschrott" if armor else "Strukturteile"]
	if e["job"] > 0:
		e["text"] += " · Auftrag, %d Begegnungen" % e["job"]
	return e


## Eine Reparatur ausführen (Eintrag aus zone_repairs; wird frisch nachgerechnet).
## amount > 0: Panzerung oder Struktur nur um so viele Punkte (Teilreparatur).
## Aufträge (job > 0) werden bezahlt und das Material verbraucht; fertig sind sie nach job Begegnungen.
func repair_entry(index: int, entry: Dictionary, field := false, amount := 0) -> String:
	if prologue_lock():
		return PROLOGUE_MSG
	var m := Mech.from_state(hangar[index])
	var fresh: Dictionary = {}
	for e in zone_repairs(m, entry["zone"], field, {}, index):
		if e["kind"] == entry["kind"] and int(e["index"]) == int(entry["index"]):
			fresh = e
	if fresh.is_empty():
		return "Da gibt es nichts mehr zu reparieren."
	if not fresh["ok"]:
		return fresh["why"]
	if amount > 0 and fresh["kind"] in ["armor", "structure"] and amount < int(fresh["points"]):
		fresh = _material_entry(fresh["kind"], fresh["zone"], amount, field, _pool())
		fresh["cost"] = int(round(int(fresh["cost"]) * repair_factor()))
	var cost: int = fresh["cost"]
	if credits < cost:
		return "Zu teuer: %s nötig, du hast %s." % [money(cost), money(credits)]
	_book(-cost, "Reparatur")
	spares -= int(fresh["spares"])
	_use_scrap(fresh["kind"] == "armor", int(fresh["scrap"]))
	if fresh.get("part", false):
		storage.remove_at(_stored_index(m.zones[fresh["zone"]]["comps"][int(fresh["index"])]["id"]))
	if fresh["kind"] == "limb":
		fresh["limb"] = storage[int(fresh["index"])]
		storage.remove_at(int(fresh["index"]))
	if int(fresh["job"]) > 0:
		var what: String = fresh["text"].split(" · ")[0]
		var job := {"index": index, "zone": fresh["zone"], "kind": fresh["kind"], "comp": int(fresh["index"]),
			"done": encounters + int(fresh["job"]), "text": "%s, %s: %s" % [m.name, Defs.ZONE_NAMES[fresh["zone"]], what]}
		if fresh.has("limb"):
			job["limb"] = fresh["limb"]
		jobs.append(job)
		save()
		return "Auftrag erteilt (%s): %s, %s. Fertig nach %d %s." % [money(cost), Defs.ZONE_NAMES[fresh["zone"]], what,
			fresh["job"], "Begegnung" if int(fresh["job"]) == 1 else "Begegnungen"]
	_apply_entry(m, fresh)
	hangar[index] = m.to_state()
	var t := "%s: %s für %s." % [Defs.ZONE_NAMES[fresh["zone"]], fresh["text"], money(cost)]
	t += _after_repair(index)
	save()
	return t


## Aufträge abschließen, deren Zeit um ist (all: alle sofort, z. B. in der Werkstatt). Gibt Meldungen zurück.
func advance_jobs(all := false) -> Array:
	var lines: Array = []
	var keep: Array = []
	for j in jobs:
		if not all and encounters < int(j["done"]):
			keep.append(j)
			continue
		var idx: int = j["index"]
		if idx < 0 or idx >= hangar.size():
			continue
		var m := Mech.from_state(hangar[idx])
		_apply_entry(m, {"zone": j["zone"], "kind": j["kind"], "index": j["comp"], "limb": j.get("limb", {})})
		hangar[idx] = m.to_state()
		lines.append("Auftrag fertig: %s." % j["text"])
		_after_repair(idx)
	jobs = keep
	return lines


func jobs_text() -> Array:
	var out: Array = []
	for j in jobs:
		var left := maxi(1, int(j["done"]) - encounters)
		out.append("%s · fertig nach %d %s" % [j["text"], left, "Begegnung" if left == 1 else "Begegnungen"])
	return out


static func _apply_entry(m: Mech, e: Dictionary) -> void:
	var zd: Dictionary = m.zones[e["zone"]]
	match e["kind"]:
		"armor":
			var left: int = e["points"]
			var add_front := mini(left, zd["armor_max"] - zd["armor"])
			zd["armor"] += add_front
			zd["rear"] = mini(zd["rear_max"], zd["rear"] + left - add_front)
		"structure":
			zd["structure"] = mini(zd["structure_max"], zd["structure"] + int(e["points"]))
		"zone", "zone_now":
			zd["destroyed"] = false
			zd["structure"] = zd["structure_max"]
		"comp":
			var comp: Dictionary = zd["comps"][int(e["index"])]
			comp["destroyed"] = false
			comp["hits"] = 0
		"limb":
			# Gliedmaße anbauen: Struktur und Aktuatoren so, wie sie geborgen wurden, ohne Panzerung.
			# Waffen und andere Bauteile der zerstörten Zone bleiben kaputt.
			var limb: Dictionary = e["limb"]
			zd["destroyed"] = false
			zd["structure"] = mini(zd["structure_max"], int(limb["structure"]))
			zd["armor"] = 0
			zd["rear"] = 0
			var acts: Array = (limb["acts"] as Array).duplicate(true)
			for comp in zd["comps"]:
				if not comp["id"] in ACTUATORS:
					continue
				var found := -1
				for i in acts.size():
					if acts[i][0] == comp["id"]:
						found = i
						break
				if found >= 0:
					comp["hits"] = int(acts[found][1])
					comp["destroyed"] = bool(acts[found][2])
					acts.remove_at(found)
				else:
					comp["destroyed"] = true


func _use_scrap(armor: bool, n: int) -> void:
	if n <= 0:
		return
	if not armor:
		structure_scrap -= n
		return
	for k in armor_scrap:
		var take := mini(n, int(armor_scrap[k]))
		armor_scrap[k] = int(armor_scrap[k]) - take
		n -= take


## Nach einer ordentlichen Reparatur: „Billig geflickt“ verschwindet, wenn die Panzerung wieder voll ist
func _after_repair(index: int) -> String:
	var t := ""
	if index == active and deck.has("burden_patch"):
		var m := Mech.from_state(hangar[index])
		var full := true
		for z in Defs.ZONES:
			var zd: Dictionary = m.zones[z]
			if zd["armor"] < zd["armor_max"] or zd["rear"] < zd["rear_max"]:
				full = false
		if full:
			while deck.has("burden_patch"):
				deck.erase("burden_patch")
			t = " „Billig geflickt“ ist weg."
	sync_burdens()
	return t


## Summen für die Anzeige: {"all": Kosten aller möglichen Reparaturen, "armor": nur Panzerung, "count": Anzahl}
## Gesamtpreise. Rechnet die Reparaturen der Reihe nach durch, damit Schrott und Ersatzteile
## nur einmal zählen und Bauteile neu aufgebauter Zonen mitgerechnet werden.
func repair_total(index: int, field := false) -> Dictionary:
	var all := _plan(index, field, false)
	var arm := _plan(index, field, true)
	var pts := 0
	for e in repair_entries(index, field):
		if e["kind"] == "armor":
			pts += int(e["points"])
	return {"all": all[0], "count": all[1], "armor": arm[0], "cheap": int(pts * PRICE_ARMOR * CHEAP_FACTOR * float(cfg["repair"]))}


## [Kosten, Anzahl] aller (oder nur der Panzerungs-) Reparaturen, nacheinander ausgeführt
func _plan(index: int, field: bool, armor_only: bool) -> Array:
	var m := Mech.from_state(hangar[index])
	var pool := _pool()
	var cost := 0
	var count := 0
	for guard in 200:
		var next := {}
		for z in Defs.ZONES:
			for e in zone_repairs(m, z, field, pool, index):
				if e["ok"] and int(e["job"]) == 0 and not e.get("manual", false) and (not armor_only or e["kind"] == "armor"):
					next = e
					break
			if not next.is_empty():
				break
		if next.is_empty():
			break
		cost += int(next["cost"])
		count += 1
		var key := "armor" if next["kind"] == "armor" else "structure"
		pool[key] = int(pool[key]) - int(next["scrap"])
		pool["spares"] = int(pool["spares"]) - int(next["spares"])
		_apply_entry(m, next)
	return [cost, count]


## Sammelreparatur: kind "all", "armor", "structure", "parts", "field" (alles, was unterwegs geht),
## "cheap" (nur Panzerung zum Billigpreis, dafür „Billig geflickt“). Bricht ab, wenn das Geld ausgeht.
func repair(index: int, kind: String) -> String:
	if prologue_lock():
		return PROLOGUE_MSG
	if kind == "cheap":
		return _repair_cheap(index)
	var field := kind == "field"
	var paid := 0
	var done := 0
	var stop := ""
	for pass_i in 3:
		var any := false
		for e in repair_entries(index, field):
			if not e["ok"] or int(e["job"]) > 0 or e.get("manual", false):
				continue
			var want := false
			match kind:
				"all", "field": want = true
				"armor": want = e["kind"] == "armor"
				"structure": want = e["kind"] == "structure" or e["kind"] == "zone"
				"parts": want = e["kind"] == "comp"
			if not want:
				continue
			if credits < int(e["cost"]):
				stop = " Das Geld reicht nicht für alles."
				break
			var before := credits
			repair_entry(index, e, field)
			if credits != before or e["cost"] == 0:
				paid += before - credits
				done += 1
				any = true
		if not any or stop != "":
			break
	if done == 0:
		return "Da gibt es nichts zu reparieren." if stop == "" else "Zu teuer." + stop
	save()
	return "%d Reparaturen für %s.%s%s" % [done, money(paid), stop, _after_repair(index)]


func _repair_cheap(index: int) -> String:
	var m := Mech.from_state(hangar[index])
	var pts := 0
	for z in Defs.ZONES:
		var zd: Dictionary = m.zones[z]
		if zd["destroyed"]:
			continue
		pts += (zd["armor_max"] - zd["armor"]) + (zd["rear_max"] - zd["rear"])
	if pts <= 0:
		return "Die Panzerung ist heil."
	var cost := int(pts * PRICE_ARMOR * CHEAP_FACTOR * float(cfg["repair"]))
	if credits < cost:
		return "Zu teuer: %s." % money(cost)
	_book(-cost, "Reparatur")
	for z in Defs.ZONES:
		var zd: Dictionary = m.zones[z]
		if not zd["destroyed"]:
			zd["armor"] = zd["armor_max"]
			zd["rear"] = zd["rear_max"]
	hangar[index] = m.to_state()
	deck.append("burden_patch")
	sync_burdens()
	save()
	return "Billig geflickt für %s: die Karte „Billig geflickt“ kommt ins Deck." % money(cost)


func rest(pi := 0) -> String:
	var p: Dictionary = pilots[pi]
	if int(p["injuries"]) <= 0 and int(p.get("down", 0)) <= 0:
		return "%s ist unverletzt." % p["name"]
	if credits < PRICE_REST:
		return "Zu teuer."
	_book(-PRICE_REST, "Erholung")
	p["injuries"] = int(p["injuries"]) - 1
	if int(p.get("down", 0)) > 0:
		p["down"] = int(p["down"]) - 1
	sync_burdens()
	save()
	return "%s ruht sich aus: Verletzungen jetzt %d/6%s." % [p["name"], p["injuries"],
		", fällt noch %d %s aus" % [p["down"], "Begegnung" if int(p["down"]) == 1 else "Begegnungen"] if int(p.get("down", 0)) > 0 else ""]


func buy_card_removal(index: int) -> String:
	var id: String = deck[index]
	var price := PRICE_REMOVE_JAM if id == "burden_jam" else PRICE_REMOVE_CARD
	if id in ["burden_nightmare", "burden_gyro", "burden_creditor", "burden_patch"]:
		return "Diese Karte verschwindet nur, wenn ihre Ursache behoben ist."
	if credits < price:
		return "Zu teuer: %s." % money(price)
	_book(-price, "Karten")
	deck.remove_at(index)
	save()
	return "%s ist aus dem Deck entfernt (%s)." % [Cards.card_name(id), money(price)]


# =====================================================================
# Schwarzmarkt und Händler
# =====================================================================

## Leere Munitionsfächer des aktiven Mechs: [[Zone, Index, ammo_id, fehlende Schuss]]
func ammo_gaps() -> Array:
	var out: Array = []
	var m := active_mech()
	for z in Defs.ZONES:
		if m.zones[z]["destroyed"]:
			continue
		var cs: Array = m.zones[z]["comps"]
		for i in cs.size():
			var cd: Dictionary = Defs.COMPONENTS[cs[i]["id"]]
			if cd.get("ammo", false) and not cs[i]["destroyed"] and cs[i]["shots"] < cd["shots"]:
				out.append([z, i, cs[i]["id"], cd["shots"] - cs[i]["shots"]])
	return out


static func refill_price(gaps: Array, junk: bool) -> int:
	var total := 0
	for gap in gaps:
		total += roundi((PRICE_JUNK_AMMO if junk else PRICE_AMMO_BIN) * item_tons(gap[2]))
	return total


func buy_ammo(junk: bool) -> String:
	var gaps := ammo_gaps()
	if gaps.is_empty():
		return "Alle Fächer sind voll."
	var price := refill_price(gaps, junk)
	if credits < price:
		return "Zu teuer: %s." % money(price)
	_book(-price, "Material")
	_fill_all_ammo()
	var t := "%d Fächer aufgefüllt für %s." % [gaps.size(), money(price)]
	if junk:
		deck.append("burden_jam")
		t += " Ramsch: „Klemmende Zufuhr“ kommt ins Deck."
	save()
	return t


func hatchet_purchase_blocked(id := "hatchet") -> String:
	if not Defs.AXES.has(id):
		return "Ungültiges Beil"
	if credits < Defs.AXES[id].price:
		return "Zu wenig Geld"
	if storage_free() + 0.001 < item_tons(id):
		return "Lager voll"
	return ""


func buy_hatchet(id := "hatchet") -> String:
	var why := hatchet_purchase_blocked(id)
	if why != "":
		return why
	_book(-Defs.AXES[id].price, Defs.COMPONENTS[id].name)
	storage.append({"id": id, "shots": 0})
	save()
	return "Beil im Lager. Im Umbau einen Arm mit Hand und Unterarm wählen."


func buy_spares() -> String:
	if credits < PRICE_SPARES:
		return "Zu teuer."
	_book(-PRICE_SPARES, "Material")
	spares += 3
	save()
	return "3 Ersatzteile gekauft."


func buy_scrap(kind: String) -> String:
	var pack: Array = SCRAP_PACK[kind]
	if credits < material_price(pack[1]):
		return "Zu teuer."
	var per := ARMOR_PER_TON if kind == "armor" else STRUCTURE_PER_TON
	if storage_free() * per < pack[0] - 0.001:
		return "Kein Platz im Lager."
	pay_material(pack[1])
	add_scrap(kind, pack[0])
	save()
	return "%d %s gekauft." % [pack[0], "Punkte Panzerungsschrott" if kind == "armor" else "Punkte Strukturteile"]


func sell_scrap(kind: String) -> String:
	var n := armor_scrap_total() if kind == "armor" else structure_scrap
	if n <= 0:
		return "Nichts zu verkaufen."
	var v: int = scrap_sell_value(kind)
	_book(v, "Materialverkauf")
	if kind == "armor":
		for k in armor_scrap:
			armor_scrap[k] = 0
	else:
		structure_scrap = 0
	save()
	return "Schrott verkauft für %s." % money(v)


func buy_card(id: String, price := PRICE_CARD) -> String:
	if credits < price:
		return "Zu teuer: %s." % money(price)
	_book(-price, "Karten")
	deck.append(id)
	var n := current()
	if n.has("offer"):
		n["offer"].erase(id)
	save()
	return "%s kommt ins Deck." % Cards.card_name(id)


func sell_item(index: int) -> String:
	var it: Dictionary = storage[index]
	var v := sell_value(it)
	_book(v, "Materialverkauf")
	storage.remove_at(index)
	save()
	return "%s verkauft für %s." % [item_text(it), money(v)]


# =====================================================================
# Seit 3.3.0: Ruf und Mechmarkt
# =====================================================================

const PARTIES := {"hesper": "Hesper", "varga": "Varga-Konsortium", "rebel": "Rebellen von Valdris"}
const REP_MIN := -3
const REP_MAX := 5
## Je Rufpunkt 5 % Rabatt, höchstens 25 %; negativer Ruf macht je Punkt 5 % teurer
const REP_STEP := 0.05
## Kaufpreis eines Mechs je Tonne (1,5 × Verkaufswert), mal Zustand und Ruf
const MECH_BUY_PER_TON := 6000
const MECH_OFFERS := 4


## Partei eines Auftraggebers ("" = keine, etwa ein Hinterhalt)
static func party_of(client: String) -> String:
	if client == "" or client == "niemand":
		return ""
	if client in Act2.CLIENTS["creditor"]:
		return "varga"
	if client in Act2.CLIENTS["rebel"]:
		return "rebel"
	return "hesper"


## Rufänderung nach einem Auftrag: Sieg +1 (Elite +2), Rückzug oder gescheitert −1;
## Zwischenetappen einer Kampagne zählen erst am Ende
static func rep_change(n: Dictionary, won: bool, failed: bool) -> int:
	if failed:
		return -1
	if won and not (n.get("campaign", false) and int(n.get("stage", 0)) < Act2.CAMPAIGN_STAGES - 1):
		return 2 if n["type"] == "elite" else 1
	return 0


func rep_of(party: String) -> int:
	return int(rep.get(party, 0))


func add_rep(party: String, d: int) -> void:
	if party == "":
		return
	rep[party] = clampi(rep_of(party) + d, REP_MIN, REP_MAX)


## Preisfaktor durch den Ruf: +3 → 0,85; −2 → 1,10
func rep_factor(party: String) -> float:
	return 1.0 - REP_STEP * rep_of(party)


## Partei der Mechhändler: in Akt I Hesper, in Akt II die Seite des gewählten Wegs
func market_party() -> String:
	if act == 3:
		return str(home.contract.get("party", "hesper"))
	if act == 2:
		return "varga" if act2_path == "creditor" else "rebel"
	return "hesper"


func rep_text(party: String) -> String:
	var r := rep_of(party)
	var f := rep_factor(party)
	var eff := "Normalpreis" if r == 0 else ("%d %% Rabatt" % roundi((1.0 - f) * 100) if r > 0 else "%d %% Aufschlag" % roundi((f - 1.0) * 100))
	return "Ruf bei %s: %+d · %s" % [PARTIES[party], r, eff]


## Angebot eines Mechmarkts: 4 gebrauchte BattleMechs, fest je Station (eigener Würfel)
func mech_offers(n: Dictionary) -> Array:
	if n.has("mechs"):
		return n["mechs"]
	var mr := RandomNumberGenerator.new()
	mr.seed = hash("%d/%s/mechs" % [rng.seed, n["id"]])
	var max_t := max_tons(int(n.get("row", 0))) + 10 + (35 if act == 3 else (Act2.EXTRA_TONS if act == 2 else 0))
	var pool: Array = []
	for id in Defs.MECH_CHOICES:
		if era_available(id) and int(Defs.MECHS[id]["tonnage"]) <= max_t:
			pool.append(id)
	var out: Array = []
	for i in MECH_OFFERS:
		if pool.is_empty():
			break
		var id: String = pool[mr.randi_range(0, pool.size() - 1)]
		pool.erase(id)
		var m := Mech.create(id)
		# gebraucht: Panzerung abgenutzt, 0–30 %
		var wear := mr.randf_range(0.0, 0.3)
		for z in m.zones:
			var zd: Dictionary = m.zones[z]
			zd["armor"] = int(round(int(zd["armor"]) * (1.0 - wear * mr.randf_range(0.5, 1.5))))
			zd["armor"] = clampi(int(zd["armor"]), 0, int(zd["armor_max"]))
		out.append({"id": id, "state": m.to_state(), "sold": false})
	n["mechs"] = out
	return out


func mech_offer_price(o: Dictionary) -> int:
	var m := Mech.from_state(o["state"])
	return int(round(m.tonnage * MECH_BUY_PER_TON * m.condition() * rep_factor(market_party()) / 500.0)) * 500


func buy_mech(n: Dictionary, i: int) -> String:
	var offers := mech_offers(n)
	if i < 0 or i >= offers.size() or offers[i]["sold"]:
		return "Nicht mehr im Angebot."
	var o: Dictionary = offers[i]
	if hangar.size() >= hangar_slots:
		return "Kein Platz im Hangar (%d/%d)." % [hangar.size(), hangar_slots]
	var price := mech_offer_price(o)
	if credits < price:
		return "Zu teuer: %s." % money(price)
	_book(-price, "Mechkauf")
	hangar.append((o["state"] as Dictionary).duplicate(true))
	o["sold"] = true
	Meta.codex_record({"owned": [o["id"]]})
	save()
	return "%s gekauft für %s. Er steht im Hangar." % [Defs.MECHS[o["id"]]["name"], money(price)]


func mech_value(index: int) -> int:
	var m := Mech.from_state(hangar[index])
	return int(m.tonnage * MECH_SALE_PER_TON * m.condition() * float(cfg["sell"]))


## Verkaufspreis eines Teils aus dem Lager nach den Einstellungen (seit 2.0.0)
func sell_value(item: Dictionary) -> int:
	return int(item_value(item) * float(cfg["sell"]))


## Erlös für allen Schrott einer Art
func scrap_sell_value(kind: String) -> int:
	var n := armor_scrap_total() if kind == "armor" else structure_scrap
	return int(n * SCRAP_SELL[kind] * float(cfg["sell"]))


func disposal_block(index: int) -> String:
	if index < 0 or index >= hangar.size():
		return "Kein Mech auf diesem Platz."
	if index == active or hangar.size() == 1:
		return "Wechsle zuerst mit dem Kommandanten in einen anderen Mech."
	if not pending_fight.is_empty():
		return "Während eines Gefechts bleibt der Hangar gesperrt."
	return ""


func sell_mech(index: int) -> String:
	var blocked := disposal_block(index)
	if blocked != "":
		return blocked
	var v := mech_value(index)
	var name: String = Defs.MECHS[hangar[index]["id"]]["name"]
	_book(v, "Mechverkauf")
	_remove_mech(index)
	return "%s verkauft für %s." % [name, money(v)]


## Vollständige Demontage des eigenen Mechs. Die Vorschau verändert kein Inventar.
func dismantle_preview(index: int) -> Dictionary:
	if disposal_block(index) != "":
		return {}
	var m := Mech.from_state(hangar[index])
	var parts := {}
	var recovered := []
	var rounds := {}
	var armor := 0
	var structure := 0
	var spare := 0
	var tons := 0.0
	for zone in m.zones.values():
		if zone["destroyed"]:
			continue
		armor += int(zone["armor"]) + int(zone["rear"])
		structure += int(zone["structure"])
		spare += 1 # brauchbare feste Mechanik je erhaltener Zone
		for c in zone["comps"]:
			var id: String = c["id"]
			if not refit_movable(id):
				continue
			if c["destroyed"] or int(c["hits"]) > 0:
				spare += 1
			elif Defs.COMPONENTS[id].get("ammo", false):
				var units := int(c["shots"]) * ammo_per_shot(id)
				if units > 0:
					var kind := ammo_type(id)
					rounds[kind] = int(rounds.get(kind, 0)) + units
					tons += float(units) / AMMO_TYPES[kind][1]
			else:
				parts[id] = int(parts.get(id, 0)) + 1
				var part := {"id": id, "shots": 0}
				if c.has("quality"):
					part.quality = c.quality
				recovered.append(part)
				tons += item_tons(id)
	tons += float(armor) / ARMOR_PER_TON + float(structure) / STRUCTURE_PER_TON
	return {"parts": parts, "recovered": recovered, "ammo": rounds, "armor": armor, "structure": structure, "spares": spare, "tons": tons}


func dismantle_mech(index: int, persist := true) -> String:
	var yield_items := dismantle_preview(index)
	if yield_items.is_empty():
		return disposal_block(index)
	var name: String = Defs.MECHS[hangar[index]["id"]]["name"]
	# Eigene Teile bleiben auch bei Überladung erhalten. Weitere Zukäufe und Bergung
	# mit Gewicht brauchen wie bisher freie Lagerkapazität.
	storage.append_array(yield_items.recovered)
	for kind in yield_items.ammo:
		ammo[kind] = int(ammo.get(kind, 0)) + int(yield_items.ammo[kind])
	armor_scrap["standard"] = int(armor_scrap.get("standard", 0)) + int(yield_items.armor)
	structure_scrap += int(yield_items.structure)
	spares += int(yield_items.spares)
	RunLog.line("Zerlegt | %s | %s" % [name, str(yield_items)])
	_remove_mech(index, persist)
	return "%s zerlegt. %s t Material und %d Ersatzteile eingelagert." % [name, _tons(yield_items.tons), yield_items.spares]


func _remove_mech(index: int, persist := true) -> void:
	hangar.remove_at(index)
	if active > index:
		active -= 1
	for pi in range(1, pilots.size()):
		var pm := int(pilots[pi].get("mech", -1))
		if pm == index:
			pilots[pi]["mech"] = -1
		elif pm > index:
			pilots[pi]["mech"] = pm - 1
	var keep: Array = []
	for j in jobs:
		if int(j["index"]) == index:
			continue
		if int(j["index"]) > index:
			j["index"] = int(j["index"]) - 1
		keep.append(j)
	jobs = keep
	if persist:
		rescale_path()
		save()


func set_active(index: int) -> String:
	var m := Mech.from_state(hangar[index])
	if not m.combat_ready():
		return "%s ist nicht einsatzbereit. Erst in der Werkstatt reparieren." % m.name
	var other := pilot_of(index)
	if other > 0:
		pilots[other]["mech"] = active
	active = index
	sync_burdens()
	save()
	return ("%s ist jetzt dein Mech." % m.name) + (" %s übernimmt deinen bisherigen." % pilots[other]["name"] if other > 0 else "")


# =====================================================================
# Umbau nach Brettspielregeln (seit 1.0.0; seit 3.12.0 jederzeit, unterwegs mit Lagerteilen und leeren Munitionsfächern)
# =====================================================================

## Kritplätze je Zone (Total Warfare)
const SLOTS := {"KO": 6, "MT": 12, "LT": 12, "RT": 12, "LA": 12, "RA": 12, "LB": 6, "RB": 6}
## Panzerung: 16 Punkte je Tonne
const ARMOR_PER_TON_REFIT := 16.0
## Arbeitslohn je Ein- oder Ausbau
## Seit 3.3.0: Umbau kostet keine Arbeit mehr, nur neu gekaufte Teile (vorher ₡ 2.000 je Ein- oder Ausbau)
const REFIT_LABOUR := 0
## Sprungdüsen nur in Torso und Beinen
const JUMP_ZONES := ["LT", "MT", "RT", "LB", "RB"]


## Bauteile, die man umbauen darf (Waffen, Munition, Wärmetauscher, Sprungdüsen)
static func refit_movable(comp_id: String) -> bool:
	if not Defs.COMPONENTS.has(comp_id):
		return false
	var cd: Dictionary = Defs.COMPONENTS[comp_id]
	return cd.get("weapon", false) or cd.get("ammo", false) or comp_id in ["heat_sink", "double_sink", "jump_jet"] or Defs.AXES.has(comp_id)


## Gewicht eines Bauteils in diesem Mech (Sprungdüsen je nach Tonnage)
static func comp_tons(comp_id: String, mech_tons: int) -> float:
	if comp_id == "jump_jet":
		return 0.5 if mech_tons <= 55 else (1.0 if mech_tons <= 85 else 2.0)
	if Defs.AXES.has(comp_id):
		return float(ceili(float(mech_tons) / Defs.AXES[comp_id].tons))
	if Defs.COMPONENTS[comp_id].get("ammo", false):
		return item_tons(comp_id)
	return PARTS[comp_id][0] if PARTS.has(comp_id) else 0.0


## Gewicht von beweglichen Teilen und Panzerung eines Aufbaus
static func _variable_tons(lay: Dictionary, maxes: Dictionary, mech_tons: int) -> float:
	var t := 0.0
	for z in Defs.ZONES:
		for craw in lay[z]:
			var c: String = String(craw).trim_suffix("@R")
			if refit_movable(c):
				t += comp_tons(c, mech_tons)
		t += float(maxes[z][0] + maxes[z][1]) / ARMOR_PER_TON_REFIT
	return t


## Tonnage: [belegt, gesamt]. Die Vorlage nutzt die Tonnage genau aus; Umbauten verschieben nur den variablen Teil.
static func refit_tons(m: Mech) -> Array:
	var stock := Mech.create(m.id)
	var base := float(m.tonnage) - _variable_tons(stock.layout(), stock.armor_maxes(), m.tonnage)
	return [base + _variable_tons(m.layout(), m.armor_maxes(), m.tonnage), float(m.tonnage)]


static func zone_slots_used(m: Mech, z: String) -> int:
	var n := 0
	for c in m.zones[z]["comps"]:
		n += int(Defs.COMPONENTS[c["id"]]["slots"])
	return n


static func zone_slots_free(m: Mech, z: String) -> int:
	if m.zones[z].destroyed:
		return 0
	return maxi(0, SLOTS[z] - zone_slots_used(m, z))


## Höchste Panzerung einer Zone: doppelte Struktur, Kopf 9; Torso vorn und hinten zusammen
static func zone_armor_cap(m: Mech, z: String) -> int:
	return 9 if z == "KO" else 2 * int(m.zones[z]["structure_max"])


## Im MechLab darf der Entwurf bis zur Freigabe übergewichtig sein.
func planning() -> bool:
	return false


## Kann dieses Bauteil in diese Zone? Gibt "" oder den Grund zurück.
func refit_check(index: int, z: String, comp_id: String) -> String:
	var m := Mech.from_state(hangar[index])
	if m.zones[z]["destroyed"]:
		return "Zone zerstört"
	if comp_id == "jump_jet" and not z in JUMP_ZONES:
		return "Sprungdüsen nur in Torso und Beinen"
	if comp_id == "jump_jet":
		var jets := 0
		for zz in Defs.ZONES:
			for c in m.zones[zz]["comps"]:
				if c["id"] == "jump_jet":
					jets += 1
		if jets >= m.base_walk:
			return "höchstens %d Sprungdüsen (Gehen)" % m.base_walk
	if Defs.COMPONENTS[comp_id].get("ammo", false) and z == "KO":
		return "keine Munition im Kopf"
	if Defs.AXES.has(comp_id):
		if not z in ["LA", "RA"] or not m.zone_has_intact(z, "hand") or not m.zone_has_intact(z, "lower_arm"):
			return "Beil braucht einen intakten Unterarm- und Handaktivator"
		for c in m.zones[z]["comps"]:
			if Defs.AXES.has(c.id):
				return "schon ein Beil in diesem Arm"
	var slots: int = Defs.COMPONENTS[comp_id]["slots"]
	var free := zone_slots_free(m, z)
	if slots > free:
		return ("1 Kritplatz frei, braucht %d" % slots) if free == 1 else "%d Kritplätze frei, braucht %d" % [free, slots]
	var tons := refit_tons(m)
	var w := comp_tons(comp_id, m.tonnage)
	if not planning() and tons[0] + w > tons[1] + 0.001:
		return "zu schwer: %s t frei, braucht %s t" % [_tons(tons[1] - tons[0]), _tons(w)]
	return ""


static func bin_label(id: String) -> String:
	var cd: Dictionary = Defs.COMPONENTS[id]
	return "Fach %s · %s t · max. %d Schuss" % [Defs.COMPONENTS[cd["for"]].short, _tons(item_tons(id)), cd.shots]


## Was sich in eine Zone einbauen lässt: Teile aus dem Lager, neue Wärmetauscher, Munitionsfächer für vorhandene Waffen.
## Unterwegs dürfen neben Lagerteilen auch leere Munitionsfächer eingebaut werden.
func refit_options(index: int, z: String, field := false) -> Array:
	var m := Mech.from_state(hangar[index])
	var out: Array = []
	var seen := {}
	for group in stock_groups():
		var i: int = group.index
		var id: String = storage[i]["id"]
		if not refit_movable(id) or storage[i].get("destroyed", false) or storage[i].get("hits", 0) > 0:
			continue
		seen[id] = true
		var text := "%s aus dem Lager · %s t" % [Defs.COMPONENTS[id].name, _tons(comp_tons(id, m.tonnage))]
		if Defs.COMPONENTS[id].get("ammo", false):
			text = bin_label(id) + " · Lager"
		elif Defs.AXES.has(id):
			text += " · %d Schaden · Hand + Unterarm" % Defs.axe_damage(id, m.tonnage)
		elif Arsenal.BONUSES.has(id):
			text += " · " + Arsenal.bonus(id)
		text += " × %d" % group.count
		if storage[i].has("quality"):
			text += " · " + storage[i].quality
		if Defs.COMPONENTS[id].get("ammo", false):
			text += " · %d Schuss" % storage[i].shots
		out.append({"id": id, "source": "storage", "stock_key": stock_key(storage[i]), "cost": REFIT_LABOUR, "why": refit_check(index, z, id), "text": text})
	if not field:
		out.append({"id": "heat_sink", "source": "new", "cost": REFIT_LABOUR + PARTS["heat_sink"][2], "why": refit_check(index, z, "heat_sink"),
			"text": "Neuer Wärmetauscher · 1 t"})
	var ammo_for := {}
	for w in m.weapons():
		if Defs.WEAPONS[w.id].get("ammo", false):
			ammo_for[Mech.ammo_pool(w.id)] = true
	for comp_id in Defs.COMPONENTS:
		var cd: Dictionary = Defs.COMPONENTS[comp_id]
		if cd.get("ammo", false) and ammo_for.has(cd["for"]) and not seen.has(comp_id):
			out.append({"id": comp_id, "source": "new", "cost": REFIT_LABOUR + roundi(PRICE_AMMO_BIN * item_tons(comp_id)),
				"why": refit_check(index, z, comp_id), "text": bin_label(comp_id) + " · neu"})
	return out


func _job_busy(index: int) -> bool:
	for j in jobs:
		if int(j["index"]) == index:
			return true
	return false


## Bauteil einbauen (Option aus refit_options)
func refit_install(index: int, z: String, opt: Dictionary, field := false) -> String:
	if _job_busy(index):
		return "An diesem Mech läuft noch ein Auftrag."
	if field and opt.source != "storage" and not Defs.COMPONENTS[opt.id].get("ammo", false):
		return "Dieses Teil gibt es nur in einer Werkstatt."
	var why := refit_check(index, z, opt["id"])
	if why != "":
		return "Geht nicht: " + why
	if credits < int(opt["cost"]):
		return "Zu teuer: %s." % money(opt["cost"])
	var m := Mech.from_state(hangar[index])
	var installed := {}
	if opt["source"] == "storage":
		var si := _stored_index(opt["id"])
		if opt.has("stock_key"):
			si = storage.find_custom(func(it): return it.id == opt.id and stock_key(it) == opt.stock_key)
		if si < 0:
			return "Das Teil ist nicht mehr im Lager."
		installed = storage.pop_at(si)
	_book(-int(opt["cost"]), "Umbau")
	var entry := {"id": opt["id"], "hits": 0, "destroyed": false, "shots": 0, "rear": false}
	if Defs.COMPONENTS[opt.id].get("ammo", false):
		entry.shots = int(installed.get("shots", 0))
	if installed.has("quality"):
		entry.quality = installed.quality
	m.zones[z]["comps"].append(entry)
	m.custom = true
	hangar[index] = m.to_state()
	sync_burdens()
	save()
	if int(opt["cost"]) <= 0:
		return "%s in %s eingebaut." % [Defs.COMPONENTS[opt["id"]]["name"], Defs.ZONE_NAMES[z]]
	return "%s in %s eingebaut für %s." % [Defs.COMPONENTS[opt["id"]]["name"], Defs.ZONE_NAMES[z], money(opt["cost"])]


## Bauteil ausbauen. Leere Fächer ins Lager, Schüsse in den Vorrat.
func refit_remove(index: int, z: String, ci: int) -> String:
	if _job_busy(index):
		return "An diesem Mech läuft noch ein Auftrag."
	var m := Mech.from_state(hangar[index])
	var c: Dictionary = m.zones[z]["comps"][ci]
	var id: String = c["id"]
	if not refit_movable(id):
		return "Dieses Bauteil gehört fest zum Mech."
	if credits < REFIT_LABOUR:
		return "Zu teuer: %s." % money(REFIT_LABOUR)
	var cd: Dictionary = Defs.COMPONENTS[id]
	var msg := ""
	if c.destroyed:
		msg = "Das zerstörte Teil ist Schrott (1 Ersatzteil)."
		spares += 1
	elif cd.get("ammo", false):
		var at := ammo_type(id)
		var units := int(c.shots) * ammo_per_shot(id)
		if units > floori(storage_free() * AMMO_TYPES[at][1] + 0.001):
			return "Zu wenig Lagerplatz für die Munition. Das Fach bleibt eingebaut."
		if units > 0:
			add_ammo(at, units)
		storage.append({"id": id, "shots": 0})
		msg = "Fach im Lager." if units == 0 else "Fach im Lager, Munition im Vorrat."
	elif storage_free() + 0.001 < item_tons(id):
		return "Kein Platz im Lager für %s." % cd["name"]
	else:
		var removed := {"id": id, "shots": 0}
		if c.has("quality"):
			removed.quality = c.quality
		storage.append(removed)
		msg = "Ins Lager."
	_book(-REFIT_LABOUR, "Umbau")
	m.zones[z]["comps"].remove_at(ci)
	m.custom = true
	hangar[index] = m.to_state()
	sync_burdens()
	save()
	return "%s aus %s ausgebaut. %s" % [cd["name"], Defs.ZONE_NAMES[z], msg]


## Panzerungshöchstwert einer Zone ändern (rear: Heckpanzerung). Mehr Panzerung kostet Tonnage und wird
## danach wie eine Reparatur aufgefüllt; weniger gibt die Punkte als Panzerungsschrott zurück.
func refit_armor(index: int, z: String, rear: bool, delta: int) -> String:
	if _job_busy(index):
		return "An diesem Mech läuft noch ein Auftrag."
	var m := Mech.from_state(hangar[index])
	var zd: Dictionary = m.zones[z]
	if zd["destroyed"]:
		return "Zone zerstört."
	if rear and not z in Defs.REAR_ZONES:
		return ""
	var key := "rear_max" if rear else "armor_max"
	var cur_key := "rear" if rear else "armor"
	var nv: int = int(zd[key]) + delta
	if nv < 0:
		return ""
	if delta > 0:
		if int(zd["armor_max"]) + int(zd["rear_max"]) + delta > zone_armor_cap(m, z):
			return "Höchstens %d Panzerung in %s." % [zone_armor_cap(m, z), Defs.ZONE_NAMES[z]]
		var tons := refit_tons(m)
		if not planning() and tons[0] + delta / ARMOR_PER_TON_REFIT > tons[1] + 0.001:
			return "Zu schwer: nur %s t frei." % _tons(tons[1] - tons[0])
	zd[key] = nv
	if int(zd[cur_key]) > nv:
		armor_scrap["standard"] = int(armor_scrap.get("standard", 0)) + int(zd[cur_key]) - nv
		zd[cur_key] = nv
	m.custom = true
	hangar[index] = m.to_state()
	save()
	return "%s%s: Panzerung höchstens %d." % [Defs.ZONE_NAMES[z], " (Heck)" if rear else "", nv]


## Zurück zur Werksausstattung? (nur Anzeige: weicht der Mech von der Vorlage ab)
static func refit_summary(m: Mech) -> String:
	var tons := refit_tons(m)
	return "%s t von %d t belegt, %s t frei · Kühlung %d · Sprung %d" % [_tons(tons[0]), m.tonnage,
		_tons(maxf(0.0, tons[1] - tons[0])), m.cooling(), m.count_intact("jump_jet")]


# =====================================================================
# Anzeige
# =====================================================================

static func money(v: int) -> String:
	var s := str(absi(v))
	var out := ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("−" if v < 0 else "") + "₡ " + s + out


static func _tons(t: float) -> String:
	return ("%.1f" % t).replace(".0", "").replace(".", ",")


## Zustand in einer Zeile fürs Protokoll (seit 1.4.2)
func log_state() -> String:
	var mechs: Array = []
	for hi in hangar.size():
		var m := Mech.from_state(hangar[hi])
		var pi := pilot_of(hi)
		mechs.append("%s%s %s (%s)" % ["★" if hi == active else "", Defs.MECHS[m.id]["short"],
			"%d %%" % int(m.condition() * 100) if m.combat_ready() else "kaputt", pilots[pi]["name"] if pi >= 0 else "–"])
	# Seit 3.0.2: eine begonnene Station zählt noch nicht als geschafft (vorher sprang die Reihe beim Fortsetzen)
	var done := visited.size() - (1 if not pending_fight.is_empty() else 0)
	return "Stand: Begegnung %d · Reihe %d/%d%s · %s · Schulden %s · Rate in %d · Lager %s/%d t · Schrott P %d, Str %d · Ersatzteile %d · Hangar: %s" % [
		encounters, done, rows.size(), " (Kampf läuft)" if not pending_fight.is_empty() else "", money(credits), money(debt), rate_due_in(), _tons(storage_used()), storage_tons,
		armor_scrap_total(), structure_scrap, spares, ", ".join(mechs)]


func mech_line(index: int) -> String:
	var m := Mech.from_state(hangar[index])
	var st := "nicht einsatzbereit" if not m.combat_ready() else "%d %% heil" % int(m.condition() * 100)
	return "%s · %d t · %s" % [m.name, m.tonnage, st]


# =====================================================================
# Speicherstand
# =====================================================================

func to_dict() -> Dictionary:
	return {"v": 8, "blueprints": blueprints, "home": home, "seed": rng.seed, "state": rng.state, "credits": credits, "debt": debt, "interest": interest,
		"encounters": encounters, "rate_due_at": rate_due_at, "rows": rows, "position": position, "visited": visited,
		"hangar": hangar, "active": active, "hangar_slots": hangar_slots, "staff": staff, "storage": storage, "spares": spares,
		"deck": deck, "pilots": pilots, "armor_scrap": armor_scrap, "structure_scrap": structure_scrap,
		"ammo": ammo, "storage_tons": storage_tons, "storage_level": storage_level, "jobs": jobs, "origin": origin,
		"start_mech": start_mech, "start_offers": start_offers,
		"wins": wins, "flags": flags, "rivals": rivals, "rep": rep, "chron": chron, "unit_name": unit_name, "meta_bon": meta_bon, "game_over": game_over, "act_done": act_done, "log_file": log_file, "cfg": cfg,
		"act": act, "act2_path": act2_path, "pending_fight": pending_fight, "combat": combat_snap}


func from_dict(d: Dictionary) -> void:
	blueprints = d.get("blueprints", {})
	rng.seed = d["seed"]
	rng.state = d["state"]
	credits = d["credits"]
	debt = d["debt"]
	interest = d["interest"]
	encounters = d["encounters"]
	rate_due_at = d["rate_due_at"]
	rows = d["rows"]
	position = d["position"]
	visited = d["visited"]
	hangar = d["hangar"]
	active = d["active"]
	var ver := int(d.get("v", 1))
	hangar_slots = int(d.get("hangar_slots", maxi(HANGAR_BASE, hangar.size())))
	staff = d.get("staff", {"tech": 0, "medic": 0})
	storage = d["storage"]
	spares = d["spares"]
	deck = d["deck"]
	wins = d["wins"]
	if d.has("pilots"):
		pilots = d["pilots"]
		armor_scrap = d["armor_scrap"]
		structure_scrap = d["structure_scrap"]
	else:
		# Speicherstand aus 0.7: Pilot aus Siegen und Verletzungen ableiten
		pilots = [new_pilot("Lehrling")]
		pilots[0]["injuries"] = d["injuries"]
		pilots[0]["gunnery"] = 4 if wins >= 1 else 5
		pilots[0]["piloting"] = 5 if wins >= 3 else 6
		armor_scrap = {"standard": 0}
		structure_scrap = 0
	flags = d["flags"]
	rivals = d.get("rivals", [])
	rep = d.get("rep", {})
	chron = d.get("chron", {})
	unit_name = str(d.get("unit_name", ""))
	meta_bon = d.get("meta_bon", {})
	game_over = d["game_over"]
	act_done = d["act_done"]
	act = int(d.get("act", 1))
	home = d.get("home", {})
	act2_path = str(d.get("act2_path", ""))
	pending_fight = d.get("pending_fight", {})
	combat_snap = d.get("combat", {})
	log_file = str(d.get("log_file", ""))
	cfg = CareerConfig.complete(d.get("cfg", {}))
	# bis 2.0: Startmech immer Phoenix Hawk
	start_mech = str(d.get("start_mech", START_MECH))
	start_offers = d.get("start_offers", [start_mech])
	# Pilotenwerte auf die Skala von 0.10 (Faktor 2) bringen
	for p in pilots:
		if ver < 3:
			p["gunnery"] = Defs.skill_v10(int(p["gunnery"]))
			p["piloting"] = Defs.skill_v10(int(p["piloting"]))
		elif ver == 3:
			p["gunnery"] = Defs.skill_from_v09(int(p["gunnery"]), true)
			p["piloting"] = Defs.skill_from_v09(int(p["piloting"]), false)
		if not p.has("start_g"):
			p["start_g"] = PILOT_START["gunnery"]
			p["start_p"] = PILOT_START["piloting"]
		# bis 1.1: kein Taktikwert
		if not p.has("tactics"):
			p["tactics"] = 0
		# bis 3.9: keine Merkmale (werden fest aus Seed und Name gewürfelt)
		traits_of(p)
	if ver >= 3:
		ammo = d["ammo"]
		storage_tons = d["storage_tons"]
		storage_level = int(d.get("storage_level", 0))
		if not d.has("storage_level"):
			var honor := int(meta_bon.get("lager", 0))
			var old_base := int(d.get("cfg", {}).get("storage", 30))
			storage_level = clampi(roundi((storage_tons - old_base - 10 * honor) / 10.0), 0, 3)
			cfg.storage = old_base + 45
			storage_tons = maxf(storage_tons, cfg.storage + 20 * honor + STORAGE_STEP * storage_level)
		jobs = d["jobs"]
		origin = d.get("origin", "")
	else:
		# bis 0.8: Munitionsfächer im Lager werden Vorrat
		ammo = {}
		var keep: Array = []
		for it in storage:
			if Defs.COMPONENTS[it["id"]].get("ammo", false):
				var at := ammo_type(it["id"])
				ammo[at] = int(ammo.get(at, 0)) + int(it["shots"]) * ammo_per_shot(it["id"])
			else:
				keep.append(it)
		storage = keep
		storage_tons = STORAGE_BASE
		jobs = []
		origin = ""


## Speichert mit Godot-Typen (var_to_str), damit Ganzzahlen Ganzzahlen bleiben
func save(path := SAVE_PATH) -> void:
	var temp := path + ".tmp"
	var f := FileAccess.open(temp, FileAccess.WRITE)
	if f == null:
		push_error("Speicherstand kann nicht angelegt werden.")
		return
	var written := f.store_string(var_to_str(to_dict()))
	f.close()
	if not written or DirAccess.rename_absolute(temp, path) != OK:
		push_error("Speichern fehlgeschlagen. Vorheriger Spielstand bleibt erhalten.")


static func has_save(path := SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var c := Career.new()
	return c.load_game(path) and c.game_over == "" and (not c.act_done or not c.flags.get("meta_paid", false))


func load_game(path := SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var d = str_to_var(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY or not d.get("v", 0) in [1, 2, 3, 4, 5, 6, 7, 8]:
		return false
	from_dict(d)
	return true


static func delete_save(path := SAVE_PATH) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
