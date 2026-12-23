class_name Encounters
extends RefCounted

## Die Einträge in „options“ enthalten je eine Wahl, deren Ergebnis und die tatsächlichen Änderungen.
const STORIES := {
	"distress": {"acts": [1, 2], "title": "Ein Klopfen im Funk", "hint": "Dreimal kurz. Eine Pause. Dreimal kurz.",
		"text": "Aus einer verschütteten Förderkabine klopft jemand gegen die Funkantenne. Nur eure Ersatzwinde kommt tief genug. Der Vorarbeiter hat schon einen Scheck für den Abtransport des Erzes ausgestellt.",
		"options": [
			["Die Winde opfern", "Sechs Leute sehen das Tageslicht wieder. Die Geschichte macht in der Kaserne die Runde.", {"spares": -2, "morale": 1}],
			["Den Weg markieren und das Erz fahren", "Ihr gebt den Rettungskräften die Koordinaten und kassiert den Frachtlohn.", {"cash": 8500}]]},
	"range": {"acts": [1, 2], "title": "Schießplatz bei Nacht", "hint": "Leuchtende Zielscheiben auf einem Salzsee.",
		"text": "Auf dem Salzsee ziehen zwei alte Schlepper Zielscheiben an Stahlseilen. Eine Ausbilderin bietet an, eure Schussbilder auszuwerten. Sie will dafür den Rest der Nacht eure Mechaniker ausleihen.",
		"options": [
			["Training und Nachtschicht bezahlen", "Am Morgen schießt die ganze Truppe engere Gruppen.", {"cash": -6500, "crew_xp": 1}],
			["Die Schlepper warten", "Der Platzwart bezahlt euch mit zwei Kisten aus seinem Depot.", {"spares": 2}]]},
	"bunker": {"acts": [1, 2], "title": "Die letzte Form", "hint": "Ein alter Werkzeugmacher öffnet seinen Tresor.",
		"text": "Die Gussform für seine letzte Laserlinse ist gesprungen. Der Werkzeugmacher bietet euch das letzte funktionierende Stück an. Die Linse bündelt einen mittleren Laser zu einem engeren Strahl.",
		"options": [
			["Den Laser Glut kaufen · 6 statt 5 Schaden", "Auf dem Gehäuse ist die Seriennummer 001 eingeschlagen.", {"cash": -16500, "part": "w_glut"}],
			["Seine Kalibrierung studieren", "Der Alte zeichnet die Linsengeometrie auf einen Bierdeckel.", {"xp": 1}]]},
	"blackbox": {"acts": [1, 2], "title": "Die Stimme im Regen", "hint": "Ein versiegelter Flugschreiber funkt immer noch.",
		"text": "Auf der letzten Aufnahme singt ein Pilot seiner Tochter ein Schlaflied vor. Eine Versicherung bietet Geld für die ungekürzten Daten. Die Familie bittet um die Originalaufnahme.",
		"options": [
			["Die Aufnahme nach Hause schicken", "Der Funker legt still den Hörer auf. Heute speist ihr alle zusammen.", {"morale": 1}],
			["Den Flugschreiber übergeben", "Die Versicherung zahlt. Beim Abendessen bleiben viele Stühle leer.", {"cash": 14500, "morale": -1}]]},
	"water": {"acts": [1], "title": "Die trockene Schicht", "hint": "Vor der Pumpstation warten hundert leere Kanister.",
		"text": "Die Wasserpumpe am Raumhafen steckt fest. Ihr könnt den Antrieb einer eigenen Winde einbauen. Hinter dem Zaun winkt ein Händler mit einer alternativen Lösung.",
		"options": [
			["Den Antrieb spenden", "Wasser läuft über den Rand des ersten Kanisters. Der Rat merkt sich euren Namen.", {"spares": -2, "hesper": 1}],
			["Die Schläuche des Händlers verlegen", "Die ersten Tankwagen erreichen den Platz. Der Händler bezahlt euch.", {"cash": 6000}]]},
	"foundry": {"acts": [1], "title": "Voss’ Lehrstück", "hint": "In der Gießerei liegt ein offener Wärmetauscher.",
		"text": "Voss zeigt dir eine ausgediente Kühlschlange. „Entweder du lernst, wie sie aufgebaut ist, oder du nimmst sie heil mit.“",
		"options": [
			["Das Teil zerlegen", "Den Fehler in der dritten Windung findest du beim zweiten Versuch.", {"xp": 1, "spares": 1}],
			["Den Tauscher mitnehmen", "Voss legt das Prüfprotokoll mit in die Kiste.", {"part": "heat_sink"}]]},
	"ledger": {"acts": [2], "title": "Zwei Frachtbriefe", "hint": "Eine Lieferung, zwei Empfänger.",
		"text": "Auf dem Papier gehören die Generatoren Varga. Die Seriennummern wurden aber aus einer Klinik auf Valdris gemeldet. Beide Seiten wissen, dass du die Originale hast.",
		"options": [
			["Die Klinik informieren", "Die Operationssäle haben wieder Strom. Varga streicht euren Namen von der Gästeliste.", {"rebel": 1, "varga": -1, "spares": 3}],
			["Die Papiere an Varga verkaufen", "Die Generatoren verschwinden hinter dem Zolltor.", {"cash": 15500, "varga": 1, "rebel": -1}]]},
	"icecore": {"acts": [2], "title": "Kalter Kern", "hint": "Eine Kühlkiste unter dem Eis.",
		"text": "Ein Trupp Prospektoren hat einen großen Laser mit einem ungewöhnlich guten Kühlmantel geborgen. Für den Rückflug fehlen ihnen Ersatzteile.",
		"options": [
			["Frost eintauschen · 7 statt 8 Hitze", "Die Prospektoren heben ab. Ein kurzer Test bestätigt ihre Messwerte.", {"part": "w_frost", "spares": -5}],
			["Nur die Route verkaufen", "Die Lotsen bezahlen die Koordinaten der sicheren Passage.", {"cash": 9000}]]},
	"apprentices": {"acts": [3], "title": "Die erste Klasse", "hint": "Besuch aus der Berufsschule.",
		"text": "Voss möchte den ersten freien Nachmittag in der neuen Basis für einen Lehrgang nutzen. Gleichzeitig wartet ein Frachter auf einen bezahlten Lastentest.",
		"options": [
			["Gemeinsam am Simulator trainieren", "Diesmal dürfen die Jüngsten den Veteranen erklären, was schiefging.", {"crew_xp": 1}],
			["Den Lastentest fahren", "In drei Stunden steht die Ladung sicher im Frachtraum.", {"cash": 11000}]]},
	"obsolete": {"acts": [3], "title": "Alte Frequenzen", "hint": "Ein Relais sendet die Kennung von Voss.",
		"text": "Ein Außenposten bittet über die alte Werkstattfrequenz um Hilfe. Der Rat will dort eine ständige Funkwache. Die Besatzung würde lieber nach Hause.",
		"options": [
			["Die Funkwache automatisieren", "Jetzt sendet das Relais jede Stunde ein Lebenszeichen.", {"hesper": 1, "spares": -3}],
			["Die Besatzung ausfliegen", "Beim Rückflug bleibt kein Sitz frei.", {"morale": 1}]]},
	"border": {"acts": [3], "title": "Das letzte Shuttle", "hint": "Ein Flüchtlingstransport von der Grenze.",
		"text": "Eine Ingenieurin hat ihre Werkstatt vor der Invasion geräumt. Ihre PPK mit verkürzter Mindestreichweite steht noch an der Schleuse. Die Frachtgebühr übersteigt ihr Budget.",
		"options": [
			["Die PPK Donner übernehmen · Mindestreichweite 2 statt 3", "Im Deckel liegt ein handschriftlicher Schaltplan. Die Ingenieurin wünscht euch ruhige Hände.", {"part": "w_donner", "cash": -28500}],
			["Einen freien Platz anbieten", "Die Ingenieurin hilft bei der Wartung und gibt ihr Wissen weiter.", {"crew_xp": 1}]]}
}
const INTERLUDES := ["apprentices", "obsolete", "border"]
const SURPRISES := [
	["Rauch über der Raffinerie", "sabotage", "Zwei Sender leiten das Feuer einer Plündererbande. Sprenge sie, bevor die Raffinerie fällt."],
	["Die gestrandete Kolonne", "escort", "Ein ziviler Treck steckt zwischen den Fronten fest. Sichere den Weg durch das Tal."],
	["Verlorene Peilsender", "recon", "Ein Händler bezahlt für die Daten seiner verschollenen Scouts. Erkunde die markierten Felder und kehre zurück."]
]


static func effects(ev: String, choice: int) -> Dictionary:
	return STORIES[ev].options[choice][2]


static func blocked(k: Career, ev: String, choice: int) -> String:
	if not STORIES.has(ev):
		return ""
	var d := effects(ev, choice)
	if d.get("cash", 0) < 0 and k.credits < -int(d.cash):
		return "Zu wenig Geld"
	if d.get("spares", 0) < 0 and k.spares < -int(d.spares):
		return "Zu wenige Ersatzteile"
	if d.has("part") and k.storage_free() < Career.item_tons(d.part):
		return "Lager voll"
	return ""


static func summary(k: Career, d: Dictionary) -> String:
	var info := []
	for key in d:
		match key:
			"cash": info.append(("+" if d.cash > 0 else "−") + Career.money(absi(d.cash)))
			"spares": info.append("%+d Ersatzteile" % d.spares)
			"xp", "crew_xp": info.append("%+d XP%s" % [k.event_xp(d[key]), " je Pilot" if key == "crew_xp" else ""])
			"morale": info.append("%+d Moral je Pilot" % d.morale)
			"part": info.append("%s · %s t" % [Defs.COMPONENTS[d.part].name, Career._tons(Career.item_tons(d.part))])
			_: info.append("%+d Ruf bei %s" % [d[key], Career.PARTIES[key]])
	return " · ".join(info)


static func resolve(k: Career, ev: String, choice: int) -> String:
	var d := effects(ev, choice)
	if d.has("cash"):
		k._book(d.cash, STORIES[ev].title)
	k.spares += int(d.get("spares", 0))
	if d.has("part"):
		k.storage.append({"id": d.part, "shots": 0})
	for i in k.pilots.size():
		if d.has("morale"):
			k.add_morale(k.pilots[i], d.morale)
		if d.has("crew_xp") or (i == 0 and d.has("xp")):
			k.add_xp(k.event_xp(d.get("crew_xp", d.get("xp", 0))), i)
	for key in Career.PARTIES:
		if d.has(key):
			k.add_rep(key, d[key])
	return STORIES[ev].options[choice][1] + "\n\n" + summary(k, d)
