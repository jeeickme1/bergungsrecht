class_name Tutorial
extends Control
## Seit 3.1.0: Tutorial als geführte Hinweise im echten Spiel (docs/KARRIERE.md 32.2 F1).
## Jeder Schritt erscheint einmal, wenn seine Stelle zum ersten Mal erreicht wird. Der Bildschirm
## wird abgedunkelt, ein Rahmen zeigt auf das Bedienelement, darunter oder darüber steht der Text.
## Gesehene Schritte und An/Aus stehen in den Einstellungen (user://settings.cfg).

## Reihenfolge = Reihenfolge im Spiel. [id, Titel, Text]
const STEPS := [
	["career_new", "Neue Karriere",
		"Wähle eine Voreinstellung. „Leicht“ verzeiht Fehler: weniger Schulden, schwächere Gegner, mehr Material. Unter „Eigene“ lässt sich jeder Wert einzeln einstellen."],
	["start_mech", "Maras Mech",
		"Das ist das Erbe deiner Mentorin Mara. Jeder Mech spielt sich anders: schnell und leicht, oder langsam mit viel Feuerkraft. Der Kopf hat keine Panzerung, das kostet dich die erste Reparatur."],
	["origin", "Herkunft und Ausbildung",
		"Die Herkunft gibt einen dauerhaften Vorteil. Die Ausbildung bestimmt Schütze (Treffen), Steuern (Stürze vermeiden) und Taktik (stärkere Aktionskarten). Bei Schütze und Steuern sind kleinere Werte besser. Bei Taktik ist ein hoher Wert gut."],
	["path", "Der Pfad",
		"Jede Reihe ist eine Station: Kontrakte (Kampf, Geld, Bergung), Werkstätten, Märkte, Ereignisse. Die Punkte ●○ zeigen das Risiko. Alle 4 Begegnungen ist eine Rate fällig, behalte sie oben im Blick. Nach jedem Gefecht bietet ein Händler Nachschub an. Im Hangar kannst du Mechs umbauen und unterwegs gegen Aufpreis reparieren."],
	["briefing", "Einsatzbesprechung",
		"Hier siehst du Gegner, Gelände und Wetter. Unten stellst du die Lanze zusammen: ✓/✗ nimmt einen Mech mit oder lässt ihn im Hangar, ein Tipp auf den Piloten tauscht ihn."],
	["combat_start", "Das Gefecht",
		"Ein Zug hat feste Phasen: Bewegung, Waffen, Nahkampf, Hitze. Jede Einheit würfelt einzeln. Wer höher würfelt, reagiert später. Oben zeigt die Zugleiste die Reihenfolge. Tippe auf eine Einheit für Details oder W20 für die Würfe. Zwei Finger zoomen, ein Finger verschiebt."],
	["move_mode", "Bewegen",
		"Wähle eine Bewegungsart. Gehen ist genau, Laufen bringt mehr Felder, aber +4 auf deine eigenen Schüsse. Springen ignoriert Gelände. Je weiter du ziehst, desto schwerer bist du zu treffen (Gegner +…)."],
	["move_target", "Zielfeld",
		"Tippe ein hellblaues Feld an. Danach wählst du die Blickrichtung. Der weiße Pfeil zeigt die Front, ein orangefarbener Pfeil die abweichende Torsorichtung. Schütze die dünne Heckpanzerung."],
	["weapons", "Waffen",
		"Tippe ein Ziel auf der Karte an. Jede Waffe zeigt ihren Zielwert: Der W20 muss ihn erreichen. Die Prozentzahl ist die Trefferchance. Der Balken links zeigt die Hitze nach der gewählten Salve und Kühlung."],
	["cards", "Aktionskarten",
		"Pro Runde ziehst du Karten und darfst eine davon spielen, mit einem beliebigen Mech deiner Lanze: Die Karte wirkt für die gewählte Einheit. Jede Karte hat einen Vorteil und einen Preis. Antippen zeigt sie im Detail."],
	["report", "Der Bericht",
		"Nach jeder Abhandlung zeigt der Bericht alle Würfe und Schäden, eine Seite je Einheit. Der Gegner zieht erst weiter, wenn du ihn schließt. In den Einstellungen lässt er sich abschalten."],
	["physical", "Nahkampf",
		"Steht ein Gegner direkt neben dir, kannst du schlagen oder treten. Ein Tritt kann ihn umwerfen, misslingt er, stürzt du vielleicht selbst."],
	["heat", "Hitze",
		"Der weiße Strich zeigt die aktuelle Hitze. Orange bedeutet Erwärmung, Blau Abkühlung. Tippe auf den Balken für die Rechnung. Ab 8 wird das Zielen schwerer, ab 14 droht Abschaltung, ab 19 eine Munitionsexplosion."],
	["retreat", "Rückzug",
		"Läuft es schlecht, bricht „Rückzug“ den Kampf ab: keine Belohnung und keine Bergung, aber Mech und Pilot bleiben dir erhalten. Gegen einen Boss geht das nicht. Ist dein Mech in Gefahr (Reaktor, Kopf, Mitteltorso, hohe Hitze), bietet dasselbe Fenster den Notausstieg an."],
	["salvage", "Bergung",
		"Mit den ◆ des Kontrakts nimmst du Teile der besiegten Gegner mit: Waffen, Munition, Panzerungsschrott, sogar ganze Mechs. Freie ◆ werden ausgezahlt."],
	["card_reward", "Neue Karte",
		"Nach Elite-Kämpfen und Bossen darfst du eine Karte ins Deck nehmen. Ein schlankes Deck bringt die besten Karten öfter auf die Hand, verzichten ist oft klug."],
	["workshop", "Werkstatt",
		"Hier reparierst du nach Zonen, kaufst Ersatz und baust Mechs um. Schrott aus dem Lager spart Material, ein Ersatzteil halbiert den Preis."],
	["pilots", "Piloten und Erfahrung",
		"Piloten sammeln Erfahrung für Siege und Einsätze. Tippe auf ein Symbol für die Wirkung und die XP-Kosten. Gold umrandete Fähigkeiten kannst du verbessern. Verletzte Piloten erholen sich mit der Zeit oder bei der Sanitäterin."],
	["market", "Handel",
		"Im Reiter „Handel“ der Werkstatt kaufst du Munition, Ersatzteile, Schrott und Karten und verkaufst Bergungsgut. Verkaufte Teile bringen weniger, als sie kosten. Plane für die nächste Rate."],
	["hall", "Ehrenhalle",
		"Am Ende jeder Karriere gibt es Ehre, auch nach einem Game Over. Hier schaltest du damit Vorteile für alle künftigen Karrieren frei und siehst deine früheren Läufe."],
	["mechmarket", "Mechmarkt",
		"Hier gibt es gebrauchte BattleMechs. Aufträge für eine Partei verbessern deinen Ruf bei ihr, und ihre Händler geben dann Rabatt. Ein gekaufter Mech braucht einen freien Hangarplatz und einen Piloten."],
]

const COL_ACCENT := Color("ffc857")

## Wird nach dem Schließen eines Schritts aufgerufen (für Tests)
signal closed(id: String)

var _queue: Array = []
var _current := ""
var _target: Control = null
var _panel: PanelContainer
var _title: Label
var _text: Label
var _dim: ColorRect
var _frame: Panel


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_dim = ColorRect.new()
	_dim.color = Color(0, 0, 0, 0.55)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)
	# Rahmen um das Bedienelement (über der Abdunklung)
	_frame = Panel.new()
	var fs := StyleBoxFlat.new()
	fs.bg_color = Color(1, 1, 1, 0.06)
	fs.border_color = COL_ACCENT
	fs.set_border_width_all(4)
	fs.set_corner_radius_all(6)
	_frame.add_theme_stylebox_override("panel", fs)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.visible = false
	add_child(_frame)
	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("1d2733")
	sb.border_color = COL_ACCENT
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(16)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_panel.add_child(vb)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 26)
	_title.add_theme_color_override("font_color", COL_ACCENT)
	vb.add_child(_title)
	_text = Label.new()
	_text.add_theme_font_size_override("font_size", 20)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(600, 0)
	vb.add_child(_text)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	vb.add_child(row)
	var stop := _btn("Tutorial beenden", Color("2a2f36"), Color("6b7580"))
	stop.pressed.connect(func():
		Settings.tutorial_on = false
		Settings.save()
		_queue.clear()
		_close())
	row.add_child(stop)
	var ok := _btn("Verstanden", Color("2d6a4f"), Color("52b788"))
	ok.pressed.connect(_close)
	row.add_child(ok)


func _btn(text: String, bg: Color, border: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 60)
	b.add_theme_font_size_override("font_size", 20)
	for st in ["normal", "hover", "pressed", "focus"]:
		var s := StyleBoxFlat.new()
		s.bg_color = bg if st != "pressed" else bg.lightened(0.15)
		s.border_color = border
		s.set_border_width_all(2)
		s.set_corner_radius_all(6)
		b.add_theme_stylebox_override(st, s)
	return b


static func step_data(id: String) -> Array:
	for s in STEPS:
		if s[0] == id:
			return s
	return []


## Zeigt den Schritt, falls das Tutorial an ist und er noch nicht gesehen wurde.
## target: Bedienelement, auf das der Rahmen zeigt (darf null sein).
func step(id: String, target: Control = null) -> bool:
	if not Settings.tutorial_on or Settings.tutorial_seen.has(id) or step_data(id).is_empty():
		return false
	if id == _current or _queue.any(func(q): return q[0] == id):
		return false
	if visible:
		_queue.append([id, target])
		return true
	_show(id, target)
	return true


func current() -> String:
	return _current if visible else ""


func _show(id: String, target: Control) -> void:
	var d := step_data(id)
	_current = id
	_target = target
	Settings.tutorial_seen.append(id)
	Settings.save()
	_title.text = d[1]
	_text.text = d[2]
	visible = true
	move_to_front()
	_layout.call_deferred()
	RunLog.line("Tutorial: %s" % d[1])


func _layout() -> void:
	var vp := get_viewport_rect().size
	var w := minf(vp.x - 40.0, 660.0)
	_text.custom_minimum_size = Vector2(w - 40.0, 0)
	_panel.size = Vector2(w, 0)
	_panel.reset_size()
	var h := _panel.get_combined_minimum_size().y
	var y := vp.y - h - 60.0
	var r := _target_rect()
	# Rahmen unten auf dem Bildschirm: Text oben, sonst unten
	if r.size != Vector2.ZERO and r.get_center().y > vp.y * 0.5:
		y = 90.0
	_panel.position = Vector2((vp.x - w) / 2.0, clampf(y, 40.0, vp.y - h - 20.0))
	_frame.visible = r.size != Vector2.ZERO
	if _frame.visible:
		_frame.position = r.position
		_frame.size = r.size


func _target_rect() -> Rect2:
	if _target == null or not is_instance_valid(_target) or not _target.is_visible_in_tree():
		return Rect2()
	var r := _target.get_global_rect()
	return Rect2(r.position - global_position, r.size).grow(6)


func _close() -> void:
	var was := _current
	visible = false
	_current = ""
	_target = null
	_frame.visible = false
	closed.emit(was)
	while not _queue.is_empty():
		var q: Array = _queue.pop_front()
		if Settings.tutorial_on and not Settings.tutorial_seen.has(q[0]):
			_show(q[0], q[1])
			return


## Alles zurücksetzen und wieder einschalten (Einstellungen: „Tutorial neu starten“)
static func restart() -> void:
	Settings.tutorial_on = true
	Settings.tutorial_seen = []
	Settings.save()
