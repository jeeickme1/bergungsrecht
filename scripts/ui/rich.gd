class_name Rich
## Formatierte Texte (seit 1.1.0): Waffen als Symbol, Umgebungen als Symbol, Fachbegriffe zum Antippen.
## Rich.fmt(text) wandelt Klartext in BBCode für RichTextLabel um; Rich.meta_info(meta) liefert den
## Erklärtext zu einem angetippten Eintrag ([Titel, Text]).

const ICON_DIR := "res://assets/icons/"
const WEAPON_ICON := {
	"w_cl_er": "w_laser1", "w_cl_pulse": "w_laser2", "w_sl": "w_laser1", "w_ml": "w_laser2", "w_ll": "w_laser3", "w_ppc": "w_ppc",
	"w_ac2": "w_ac", "w_ac5": "w_ac", "w_ac10": "w_ac", "w_ac20": "w_ac", "w_mg": "w_mg",
	"w_srm2": "w_srm", "w_srm4": "w_srm", "w_srm6": "w_srm",
	"w_lrm5": "w_lrm", "w_lrm10": "w_lrm", "w_lrm15": "w_lrm", "w_lrm20": "w_lrm",
	"w_flamer": "w_flamer",
}
const COL_TERM := "#8fd0ff"
const COL_WEAPON := "#e6e6e6"

## Fachbegriffe: Text beim Antippen. Im Text wird jeweils das erste Vorkommen markiert.
const GLOSSARY := {
	"Zielwert": "Mindestwurf mit dem W20. Pilotenwert plus alle Zuschläge; kleiner ist besser. Eine natürliche 20 gelingt immer, eine natürliche 1 misslingt immer. Jeder Punkt sind 5 %.",
	"Hitze": "Waffen, Laufen und Springen erzeugen Hitze, Wärmetauscher bauen sie am Rundenende ab. Ab 5 Hitze weniger Bewegung, ab 8 schlechtere Zielwerte, ab 14 droht das Abschalten, ab 19 eine Munitionsexplosion.",
	"Kühlung": "So viel Hitze bauen die Wärmetauscher je Runde ab. Im Wasser kühlen Wärmetauscher in den Beinen doppelt.",
	"KRITISCH": "Kritischer Treffer: Ein Bauteil in der Zone wird getroffen (Waffe, Aktuator, Wärmetauscher, Reaktor …). Gewürfelt wird, wenn Schaden die Struktur erreicht, oder bei einer 1 auf der Trefferzone (Krit durch die Panzerung, mit Bestätigungswurf). Krit-Wurf 13–17: ein Krit, 18–19: zwei, 20 mit Bestätigung: drei.",
	"Krit durch die Panzerung": "Trefferwurf 1 (im Brettspiel die 2): Auch durch intakte Panzerung wird auf Krits gewürfelt, wenn ein Bestätigungswurf gelingt (8 + Schütze des Angreifers, Regulär 50 %).",
	"Pilotenprobe": "Probe auf Steuern gegen Sturz (W20 ≥ Zielwert). Nötig bei viel Schaden in einer Phase (15 + Tonnage ÷ 5, z. B. Locust 19, Atlas 35), Treffern an Beinen oder Gyroskop, nach einem Tritt, auf Glatteis und beim Aufstehen.",
	"Bewegungszuschlag": "So schwer ist ein Ziel zu treffen, das sich bewegt hat: +2 bei 3–4 Feldern, +4 bei 5–6, +6 bei 7–9 und so weiter, Springen +2 extra.",
	"Hauptziel": "Das erste Ziel (★) ohne Zuschlag. Jede Waffe darf auf ein anderes Ziel feuern; jedes Nebenziel kostet +2 im vorderen Bogen, +4 seitlich oder hinten.",
	"Nebenziel": "Ein weiteres Ziel außer dem Hauptziel: +2 im vorderen Bogen, +4 seitlich oder hinten.",
	"Teildeckung": "Das Ziel steht hinter einem Hindernis eine Stufe höher: +2 auf den Zielwert, Treffer in die Beine gehen in die Deckung.",
	"Mindestreichweite": "PPK, Autokanonen und LSR treffen zu nahe Ziele schlechter: +2 je Feld unter der Mindestreichweite.",
	"Rammen": "Nach Gehen oder Laufen in ein Ziel direkt voraus rennen, ohne in dieser Runde zu feuern. Schaden: eigene Tonnage ÷ 10 × gelaufene Felder; du nimmst Zieltonnage ÷ 10. Beide machen eine Pilotenprobe +4, das Ziel wird ein Feld zurückgedrängt.",
	"Todessprung": "Nach einem Sprung auf ein Ziel im Nachbarfeld springen, ohne zu feuern. Schaden: eigene Tonnage ÷ 10 × 3 auf die Schlagtabelle; du nimmst Tonnage ÷ 5 auf die Beine und machst eine Pilotenprobe +8. Daneben: du stürzt wie aus 2 Stufen auf den Rücken.",
	"Beil": "Nahkampfwaffe im Arm (Hatchetman): wie ein Faustschlag mit diesem Arm, Zielwert −2, Schaden Tonnage ÷ 5. Braucht Unterarm und Hand.",
	"Wassertiefe": "Seen haben flache Ränder (Tiefe 1) und tiefe Mitten (T2, T3). Tiefe 1 kostet +1 Bewegungspunkt, ab Tiefe 2 +3; Laufen geht nicht. Ab Tiefe 2 (liegend schon ab 1) ist ein Mech ganz untergetaucht: alle Wärmetauscher kühlen doppelt (höchstens +6), er sieht und trifft nur andere Untergetauchte und kann nicht springen. In Tiefe 1 feuern Beinwaffen nicht.",
	"Gebäude": "Leicht, mittel, schwer oder gehärtet, 1–3 Stufen hoch (Zahl auf dem Dach). Sie verdecken die Sicht wie ein Hügel ihrer Höhe. Hineingehen kostet +1 bis +4 Bewegungspunkte und eine Pilotenprobe (+0/+2/+4/+10, mehr nach vielen Feldern); misslingt sie, gibt es Schaden, aber keinen Sturz. Springen und Fahrzeuge kommen nicht hinein. Wer drinsteht, dem fängt das Gebäude je Treffer Festigkeit ÷ 10 ab. Kein Nahkampf in ein Gebäude oder aus ihm heraus.",
	"Festigkeit": "Wie viel ein Gebäude aushält: leicht 15, mittel 40, schwer 90, gehärtet 120. Abgefangene Treffer und jeder Mech, der hineingeht (Tonnage ÷ 10), ziehen davon ab. Bei 0 stürzt es ein: wer drinsteht, nimmt Festigkeit ÷ 10 × (Höhe + 1) Schaden. Danach ist das Feld Geröll.",
	"Geröll": "Trümmer eines Gebäudes: +1 Bewegungspunkt und eine Pilotenprobe beim Betreten.",
	"Attentat": "Sonderauftrag: Sieg, sobald das markierte Ziel (rotes Fadenkreuz) ausgeschaltet ist. Die übrigen Gegner ziehen ab.",
	"Aufklärung": "Sonderauftrag: Die markierten Felder (◇) erkunden, indem eine eigene Einheit darauf oder daneben ihre Bewegung beendet. Danach eine Einheit an den eigenen Kartenrand unten bringen. Wenig Bergung, mehr Geld.",
	"Infanterie": "Zug aus Fußsoldaten (seit 3.0.0). Die Struktur sind die Soldaten. Schaden nach der Zahl der treffenden Soldaten. Gegen Infanterie: Direktfeuer Schaden ÷ 10, Raketen ÷ 5, MG 2W6, Flammenwerfer 4W6 Soldaten; im Freien doppelt, im Gebäude halb. Nahkampf nur mit Tritten. Ihre eigene Bewegung stört Infanterie beim Schießen nicht.",
	"VTOL": "Senkrechtstarter (seit 3.0.0): fliegt über Wald, Wasser und Gebäude (1 BP je Feld) und sieht aus 3 Stufen Höhe über den Wald. Zielwert gegen ihn +2, kein Nahkampf. Ein Treffer in der Turmspalte trifft den Rotor; ist er zerstört, stürzt das VTOL ab.",
	"Feldzug": "Akt II: zwei Kämpfe hintereinander ohne Werkstatt dazwischen. Bergung nach jedem Kampf, das Geld erst am Ende.",
	"Verhandlung": "Akt II: drei Punkte auf Vorschuss (ein Drittel sofort, Rest nach Einsatz), Bergung (+1 ◆ je Punkt) und Prämie (+15 % je Punkt bei Sieg) verteilen. Mit dem Einsatz ist der Vertrag fest.",
	"Stellung halten": "Sonderauftrag: Am Ende der letzten Runde muss eine eigene Einheit im gelben Gebiet stehen. Ein Teil der Gegner kommt später. Gelingt es nicht, ist der Auftrag gescheitert: keine Belohnung, aber kein Game Over.",
	"Rumpfbruch": "Jeder Treffer an einer Zone unter Wasser flutet sie mit 15 % (W20 ≥ 18), ohne Panzerung sofort. Alle Bauteile dort fallen aus, beim Seitentorso auch der Arm. Mitteltorso: Reaktor aus. Kopf: Mech verloren.",
	"versetzt": "Gestoßen, gerammt oder vom Todessprung getroffen: Die Einheit rückt ein Feld weiter. Geht es 2 oder mehr Stufen hinab, stürzt sie: Schaden × (Stufen + 1).",
	"Bergungsrecht": "So viele Teile darfst du nach dem Sieg aus den Wracks bergen: ganze Wracks, Arme und Beine, Waffen, Munition, Schrott. Jedes Teil weniger bringt mehr Geld vom Auftraggeber.",
	"Bergungsteil": "Ein Teil aus der Bergung. Für jedes Teil, auf das du beim Vertrag verzichtest, zahlt der Auftraggeber 60 % seines geschätzten Werts.",
	"Risiko": "Kampfkraft der Gegner im Verhältnis zu deiner Lanze, 1 bis 5 Punkte. Jeder Gegner mehr als eigene Mechs wiegt 20 % mehr.",
	"Übermacht": "Mehr Gegner als eigene Mechs. Jeder zusätzliche Gegner zählt in der Risikowertung 20 % mehr.",
	"Panzerungsschrott": "Panzerungspunkte aus der Bergung. Sie sparen beim Reparieren den Materialpreis der Panzerung.",
	"Strukturteile": "Struktur aus der Bergung. Nötig, um unterwegs Struktur zu reparieren oder eine Zone neu aufzubauen.",
	"Ersatzteile": "Ersetzen Bauteile (Aktuatoren, Wärmetauscher, Waffen, Sensoren …). Unterwegs nötig, in der Werkstatt spart jedes ₡2.500. Seit 3.12.0 bauen sie unterwegs auch zerstörte Zonen sofort neu auf (1 je 4 Strukturpunkte). Zu bekommen: Schrott aus der Bergung, erfüllte Bonusziele, Händler, Ereignisse.",
	"Taktik": "Dritter Pilotenwert des Kommandanten: Jede Stufe verstärkt jede Zahl auf den Aktionskarten der Lanze um 1. Ab Taktik 2 ziehst du 3 Karten, ab Taktik 4 hältst du eine Karte für die nächste Runde.",
	"Initiative": "Jede Einheit würfelt W20 plus Pilot, Klasse und Boni. Leicht +3, mittel +2, schwer oder Fahrzeug +1, überschwer oder Infanterie +0. Kleine Summen handeln zuerst. Die Reihenfolge gilt für Bewegung, Feuer und Nahkampf.",
	"Schütze": "Pilotenwert für Treffer, direkt im Zielwert (kleiner ist besser).",
	"Steuern": "Pilotenwert für Pilotenproben (kleiner ist besser).",
	"Fahrzeug": "Panzer nach Brettspielregeln: eine Stufe niedrig (leichter verdeckt, sieht schlechter über Hügel), steigt höchstens 1 Stufe je Feld, keine Hitze, Antriebsschaden kann es lahmlegen. Nahkampfschaden gegen Fahrzeuge zählt doppelt.",
	"Wrack": "Ein zerstörter Mech, als Chassis geborgen. Zerstörte Zonen werden in der Werkstatt neu aufgebaut, Arme und Beine passender Modelle lassen sich anbauen.",
	"Gliedmaße": "Arm oder Bein aus der Bergung. Passt an jede Variante desselben Modells (links und rechts sind gleich), mit Struktur und Aktuatoren, ohne Panzerung und Waffen. Anbauen kostet nur den Arbeitslohn.",
}

static var _weapon_re: RegEx
static var _weapon_lookup := {}


static func _init_re() -> void:
	if _weapon_re != null:
		return
	var tokens: Array = []
	for id in WEAPON_ICON:
		if not Defs.COMPONENTS.has(id):
			continue
		for key in ["name", "short"]:
			var t: String = Defs.COMPONENTS[id].get(key, "")
			if t != "" and not _weapon_lookup.has(t):
				_weapon_lookup[t] = id
				tokens.append(t)
	tokens.sort_custom(func(a, b): return a.length() > b.length())
	var esc: Array = []
	for t in tokens:
		esc.append(_re_escape(t))
	_weapon_re = RegEx.new()
	_weapon_re.compile("(?<![\\p{L}\\d/\\-])(" + "|".join(esc) + ")(?![\\p{L}\\d/\\-])")


static func _re_escape(s: String) -> String:
	var out := ""
	for ch in s:
		if ch in ".^$*+?()[]{}|\\/-":
			out += "\\" + ch
		else:
			out += ch
	return out


## Größenangabe hinter dem Symbol: Kaliber oder Rohrzahl
static func weapon_suffix(id: String) -> String:
	var s: String = Defs.COMPONENTS[id]["short"]
	if s.begins_with("AK/"):
		return s.substr(3)
	if s.begins_with("LSR-") or s.begins_with("KSR-"):
		return s.substr(4)
	return ""


## Waffe als Symbol (antippbar)
static func weapon(id: String, size := 20) -> String:
	if not WEAPON_ICON.has(id):
		return Defs.COMPONENTS[id]["name"] if Defs.COMPONENTS.has(id) else id
	return "[url=w:%s][img=%dx%d]%s%s.svg[/img]%s[/url]" % [id, size, size, ICON_DIR, WEAPON_ICON[id], weapon_suffix(id)]


static func weapon_icon(id: String) -> Texture2D:
	id = Defs.WEAPONS.get(id, {}).get("standard", id)
	return load(ICON_DIR + WEAPON_ICON[id] + ".svg") if WEAPON_ICON.has(id) else null


## Umgebung als Symbol mit Namen (antippbar); Normal ohne Symbol
static func env(id: String, size := 22, with_name := true) -> String:
	if id == "normal" or not Defs.ENV.has(id):
		return Defs.ENV.get(id, {"name": "Normal"})["name"] if with_name else ""
	return "[url=e:%s][img=%dx%d]%senv_%s.svg[/img]%s[/url]" % [id, size, size, ICON_DIR, id, " " + Defs.ENV[id]["name"] if with_name else ""]


static func env_icon(id: String) -> Texture2D:
	if id == "normal" or not Defs.ENV.has(id):
		return null
	return load(ICON_DIR + "env_" + id + ".svg")


static func escape(text: String) -> String:
	return text.replace("[", "[lb]")


## Klartext → BBCode. terms: Fachbegriffe markieren (erstes Vorkommen).
static func fmt(text: String, terms := true, weapon_names := false) -> String:
	_init_re()
	var s := escape(text)
	# Umgebungsmarke aus dem Spielkern: {env:snow} → Symbol mit Namen
	var em := RegEx.create_from_string("\\{env:([a-z_]+)\\}")
	for m in em.search_all(s):
		s = s.replace(m.get_string(0), env(m.get_string(1)))
	if terms:
		for term in GLOSSARY:
			var i := _find_word(s, term)
			if i >= 0:
				s = s.substr(0, i) + "[url=g:%s][color=%s]%s[/color][/url]" % [term, COL_TERM, term] + s.substr(i + term.length())
	var out := ""
	var pos := 0
	for m in _weapon_re.search_all(s):
		# nicht innerhalb eines schon gesetzten Tags ersetzen
		var before := s.substr(0, m.get_start())
		if before.count("[url=") > before.count("[/url]"):
			continue
		out += s.substr(pos, m.get_start() - pos) + weapon(_weapon_lookup[m.get_string(1)])
		if weapon_names:
			out += " " + m.get_string(1)
		pos = m.get_end()
	out += s.substr(pos)
	return out


## Erstes Vorkommen als ganzes Wort (keine Buchstaben davor oder danach), nicht innerhalb von Tags
static func _find_word(s: String, word: String) -> int:
	var from := 0
	while true:
		var i := s.find(word, from)
		if i < 0:
			return -1
		var a := s.substr(i - 1, 1) if i > 0 else " "
		var b := s.substr(i + word.length(), 1)
		var inside := s.substr(0, i).count("[url=") > s.substr(0, i).count("[/url]")
		if not _is_letter(a) and not _is_letter(b) and not inside:
			return i
		from = i + 1
	return -1


static func _is_letter(c: String) -> bool:
	if c == "":
		return false
	var u := c.unicode_at(0)
	return (u >= 65 and u <= 90) or (u >= 97 and u <= 122) or u >= 192


## Erklärung zu einem angetippten Eintrag: [Titel, Text]
static func meta_info(meta: String) -> Array:
	var kind := meta.substr(0, 1)
	var key := meta.substr(2)
	match kind:
		"g":
			return [key, GLOSSARY.get(key, "")]
		"e":
			return [Defs.ENV[key]["name"], Defs.env_text(key)]
		"w":
			var c: Dictionary = Defs.COMPONENTS[key]
			var w: Dictionary = Defs.WEAPONS[key]
			var dmg := "%d Schaden" % w["damage"]
			if w.has("missiles"):
				dmg = "%d Raketen zu je %d Schaden (Clustertabelle)" % [w["missiles"], w["damage"]]
			var rg: Array = w["range"]
			var lines := ["%s (%s)" % [c["name"], c["short"]], dmg, "Hitze %d" % w["heat"],
				"Reichweite: kurz bis %d, mittel bis %d, weit bis %d Felder" % rg]
			if w.has("min"):
				lines.append("Mindestreichweite %d Felder" % w["min"])
			for aid in Defs.COMPONENTS:
				if Defs.COMPONENTS[aid].get("for", "") == key:
					lines.append("Munition: %d Schuss je Tonne" % Defs.COMPONENTS[aid]["shots"])
					break
			lines.append("%d Kritplatz%s" % [c["slots"], "" if int(c["slots"]) == 1 else "e"])
			return [c["name"], "\n".join(lines)]
	return ["", ""]
