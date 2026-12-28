extends Control
## Startbildschirm, Einstellungen, Aufstellung und Gefechtsbildschirm (Hochformat), komplett im Code aufgebaut.
## Start: Karriere (noch gesperrt), Scharmützel, Einstellungen.
## Aufstellung (Scharmützel): zwei Teams mit je 1–4 Mechs, jedes Team Spieler oder KI.
## Gefecht: oben Phase und Initiative, darunter die Hexkarte, darunter die
## Aktionen der gewählten Einheit (Bewegung, Waffen, Nahkampf), Protokoll und Hauptknopf.
## KI-Einheiten handeln automatisch; nach jeder Abhandlung erscheint ein Bericht.

const M := Defs.Move
## Seit 3.2.0: Tempo der Wiedergabe für „An“ und „Schnell“

const COL_ACCENT := Color("ffb63f")
const COL_INFO := Color("7fd1ff")

var combat: Combat
## Aufstellung
var roster := [["warhammer", "wasp"], ["hunchback", "hunchback"]]
var human := [true, false]

## Auswahl im Gefecht
var sel_uid := -1
var aim_uid := -1
## Waffen-Key -> Ziel-uid für den gewählten Schützen
var assign: Dictionary = {}
## Umgebung im Scharmützel (Defs.ENV)
var skirmish_env := "normal"
var phys_sel: Array = []
var move_mode := -1
var move_opts: Dictionary = {}
var sel_hex := Vector2i(-1, -1)
var sel_facing := -1
var _sel_phase := -1
var _end_shown := false

var lbl_phase: Label
var lbl_sub: Label
var hex_view: HexView
var _heat_preview := {}
var touch_scroll: TouchScroll
## Runde, für die die Kartenansicht zuletzt eingepasst wurde
var _view_turn := -1
var _order_busy := false
var _order_until := 0
var _pressed_order: Array = []
var _reach_uid := -1
var _last_choice := ""
var _choice_until := 0
var _choice_start := 0
var actions: VBoxContainer
var log_box: RichTextLabel
var btn_main: Button
var btn_retreat: Button
## Zusätzlicher Abstand oben (Kameraloch im Display); auf Mobilgeräten mindestens die sichere Zone
var top_extra := 36
var overlay: Control
## Kurze Erklärung über allem (angetippte Waffe, Fachbegriff, Umgebung)
var tip_layer: Control
## Seit 3.1.0: geführte Hinweise
var tutorial: Tutorial
var menu_layer: Control
var card_bar: HBoxContainer
var battle_scroll: ScrollContainer
## Initiativeleiste für alle drei Phasen
var init_strip: HBoxContainer
## Seit 3.12.0: Einheit, die die Aktionskarten spielt (uid, -1 = Kommandant)
var card_uid := -1
## Karriere: Bildschirme und ob das laufende Gefecht dazugehört
var career_ui: CareerUI
var career_mode := false
## Bis hierhin ist das Kampfprotokoll ins Durchlauf-Protokoll geschrieben (seit 1.4.2)
var _log_sent := 0
## Während des Aufbaus nichts schreiben: erst die Kopfzeile mit dem Kampf-Seed
var _log_hold := false
## Seit 3.7.0: Stand vor der letzten eigenen Bewegung (Zug zurücknehmen, Ehrenhalle)
var _undo: Dictionary = {}


func _ready() -> void:
	var t := Theme.new()
	t.default_font_size = 22
	t.set_color("font_color", "Label", Color("e6e6e6"))
	_scrollbar_theme(t)
	theme = t
	Settings.ensure_loaded()
	RunLog.enabled = Settings.run_log
	get_tree().node_added.connect(_on_node_added)
	career_ui = CareerUI.new(self)
	top_extra = _compute_top_extra()
	_build_ui()
	_show_title()


# =====================================================================
# Aufstellung
# =====================================================================

## Scrollbalken: seit 2.0.2 gescrollt wird mit dem Finger (TouchScroll), die Balken sind ausgeblendet
## und nur noch schmal, damit Texte keinen Platz verlieren
func _scrollbar_theme(t: Theme) -> void:
	for cls in ["VScrollBar", "HScrollBar"]:
		var track := StyleBoxFlat.new()
		track.bg_color = Color(1, 1, 1, 0.07)
		track.set_corner_radius_all(3)
		track.set_content_margin_all(3)
		t.set_stylebox("scroll", cls, track)
		t.set_stylebox("scroll_focus", cls, track)
		for st in [["grabber", Color("6b7a8a")], ["grabber_highlight", Color("8a9aab")], ["grabber_pressed", COL_ACCENT]]:
			var g := StyleBoxFlat.new()
			g.bg_color = st[1]
			g.set_corner_radius_all(3)
			g.set_content_margin_all(3)
			t.set_stylebox(st[0], cls, g)


func _compute_top_extra() -> int:
	var extra := 36
	if OS.has_feature("mobile"):
		var safe := DisplayServer.get_display_safe_area()
		var scr := DisplayServer.screen_get_size()
		var vp := get_viewport().get_visible_rect().size
		if scr.y > 0 and vp.y > 0:
			extra = maxi(extra, int(ceil(safe.position.y * vp.y / scr.y)) - 20)
	return extra


## Leerer Menübildschirm, gibt die Spalte für den Inhalt zurück
func _menu_page(top := 34, campaign_act := 0) -> VBoxContainer:
	_close_overlay()
	_clear(menu_layer)
	menu_layer.visible = true
	var bg := ColorRect.new()
	bg.color = Color("12130f")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(bg)
	if campaign_act > 0:
		bg.draw.connect(func():
			CampaignArt.paint(bg, Rect2(Vector2.ZERO, bg.size), campaign_act, 0.5, 0.56))
		bg.resized.connect(bg.queue_redraw)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	margin.add_theme_constant_override("margin_top", top + top_extra)
	margin.add_theme_constant_override("margin_bottom", 14)
	menu_layer.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)
	_fit_page.call_deferred(root)
	return root


## Seit 3.10.2: Läuft eine Menüseite über den Bildschirm hinaus, kommt ihr Inhalt in einen Scrollbereich.
## Die Knöpfe am Ende (Weiter, Zurück …) bleiben unten stehen, damit man die Seite immer verlassen kann.
func _fit_page(root: VBoxContainer) -> void:
	await get_tree().process_frame
	if not is_instance_valid(root) or not root.is_inside_tree() or root.has_meta("fitted"):
		return
	# Der Rahmen wächst mit dem Inhalt mit; gemessen wird deshalb gegen den sichtbaren Bildschirm
	var view_bottom: float = get_viewport().get_visible_rect().size.y - 14
	if root.get_global_rect().end.y <= view_bottom + 1:
		return
	root.set_meta("fitted", true)
	var kids := root.get_children()
	var foot := kids.size()
	while foot > 0 and _is_footer(kids[foot - 1]):
		foot -= 1
	if foot == 0:
		foot = kids.size()
	var sc := ScrollContainer.new()
	sc.name = "PageScroll"
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	sc.add_child(body)
	for i in foot:
		var ch: Node = kids[i]
		root.remove_child(ch)
		body.add_child(ch)
	root.add_child(sc)
	root.move_child(sc, 0)


## Knopf oder Reihe aus Knöpfen am Seitenende
func _is_footer(n: Node) -> bool:
	if n is BaseButton:
		return true
	if n is BoxContainer and n.get_child_count() > 0:
		for ch in n.get_children():
			if not ch is BaseButton:
				return false
		return true
	return false


func _menu_button(text: String, sub: String, enabled: bool) -> Button:
	var b := Button.new()
	b.text = text + ("\n" + sub if sub != "" else "")
	b.custom_minimum_size = Vector2(0, 104)
	b.add_theme_font_size_override("font_size", 26)
	if enabled:
		_style_button(b, Color("1f3346"), COL_INFO, 3)
	else:
		_style_button(b, Color("1a1e23"), Color("2c333b"), 2)
		b.disabled = true
		b.add_theme_color_override("font_disabled_color", Color("5d666f"))
	return b


## Seit 3.10.0: Hauptmenü als Büro-Szene (F8); „Klassisches Menü“ in den Einstellungen zeigt die Knöpfe
func _show_title() -> void:
	if Settings.classic_menu:
		_show_title_classic()
	else:
		_show_office()


const OFFICE_INFO := {
	"career": "Dein Mech wartet im Hangar. Eine neue Karriere beginnen oder den Spielstand fortsetzen.",
	"skirmish": "Freies Gefecht wie ein Training: bis zu 4 gegen 4, jede Seite vom Spieler oder von der KI gesteuert.",
	"hall": "Ehre aus allen Karrieren, Freischaltungen, Ehrentaten und frühere Läufe.",
	"logs": "Durchläufe speichern oder kopieren, zum Beispiel für eine Fehlermeldung.",
	"settings": "Berichte, Piloten, Animationen und Tempo, Tutorial, Vibration und die Art des Hauptmenüs.",
}


func _show_office() -> void:
	_close_overlay()
	_clear(menu_layer)
	menu_layer.visible = true
	var ov := OfficeView.new()
	ov.name = "Office"
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.top_margin = top_extra
	ov.has_save = Career.has_save()
	var meta := Meta.load_meta()
	ov.honor = meta.honor
	ov.crest = meta.crest
	var saved := Career.new()
	if saved.load_game() and saved.act == 3 and saved.game_over == "":
		ov.base_levels = saved.home.levels
	for h in meta.hall:
		if ov.trophies.size() >= OfficeView.TROPHY_SLOTS.size():
			break
		var stage := int(h.get("act", 1))
		if h.get("end", "") == "Karriere abgeschlossen":
			ov.trophies.append("gold" if stage == 3 else "silver")
		elif stage >= 2:
			ov.trophies.append("silver" if stage == 3 else "bronze")
	ov.version = str(ProjectSettings.get_setting("application/config/version", ""))
	menu_layer.add_child(ov)
	# Kasten unten: was das gewählte Teil tut
	var panel := PanelContainer.new()
	panel.name = "OfficeInfo"
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.08, 0.085, 0.06, 0.96), Color("b18c4a")))
	panel.anchor_left = 0.0
	panel.anchor_right = 1.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 14
	panel.offset_right = -14
	panel.offset_bottom = -14
	panel.offset_top = -190
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	menu_layer.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	panel.add_child(vb)
	var head := _label("", 24)
	head.name = "OfficeTitle"
	head.add_theme_color_override("font_color", COL_ACCENT)
	vb.add_child(head)
	var body := _label("", 17)
	body.name = "OfficeText"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(body)
	var go := Button.new()
	go.name = "OfficeStart"
	go.custom_minimum_size = Vector2(0, 54)
	go.add_theme_font_size_override("font_size", 20)
	_style_button(go, Color("4a351c"), COL_ACCENT, 2)
	vb.add_child(go)
	var show_info := func(id: String):
		if id == "":
			head.text = "Büro des Lanzenchefs"
			body.text = "Wähle Mech, Helm, Vitrine, Aktenordner oder Terminal. Tippe erneut, um den Bereich zu öffnen."
			go.visible = false
			return
		head.text = String(OfficeView.SPOTS[id][0]) + (" · Fortsetzen möglich" if id == "career" and Career.has_save() else "")
		var txt: String = OFFICE_INFO[id]
		if id == "hall":
			txt = "%d Ehre. " % meta.honor + txt
		body.text = txt + "\nNochmal tippen zum Starten."
		go.text = "%s ▸" % OfficeView.SPOTS[id][0]
		go.visible = true
	show_info.call("")
	ov.selected_changed.connect(func(id): show_info.call(id))
	ov.activated.connect(_office_start)
	go.pressed.connect(func():
		if ov.selected != "":
			_office_start(ov.selected))
	RunLog.line("== Hauptmenü (Büro)")
	if not Settings.tutorial_asked:
		_ask_tutorial()


func _office_start(id: String) -> void:
	RunLog.line("▶ Büro: %s" % id)
	match id:
		"career": career_ui.open_from_title()
		"skirmish": _show_menu()
		"hall": career_ui.show_hall()
		"logs": _show_logs()
		"settings": _show_settings()


func _show_title_classic() -> void:
	var root := _menu_page(60)
	var title := _label("BERGUNGSRECHT", 44)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", COL_ACCENT)
	root.add_child(title)
	var sub := _label("Mech-Gefechte nach Classic BattleTech · W20", 17)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color("b9b598"))
	root.add_child(sub)
	var img := TextureRect.new()
	img.texture = load(Defs.mech_image("atlas"))
	img.custom_minimum_size = Vector2(0, 300)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	root.add_child(img)
	var career := _menu_button("Karriere", "Akt 1 · Hesper IV" + (" · Fortsetzen möglich" if Career.has_save() else ""), true)
	career.pressed.connect(func(): career_ui.open_from_title())
	root.add_child(career)
	var skirmish := _menu_button("Scharmützel", "freies Gefecht, bis zu 4 gegen 4", true)
	skirmish.pressed.connect(_show_menu)
	root.add_child(skirmish)
	# Seit 3.5.0: Metaebene
	var meta := Meta.load_meta()
	var hall := _menu_button("Ehrenhalle", "%d Ehre · Freischaltungen und frühere Läufe" % meta.honor, true)
	hall.pressed.connect(func(): career_ui.show_hall())
	root.add_child(hall)
	var logs := _menu_button("Protokolle", "Durchläufe speichern oder kopieren", true)
	logs.pressed.connect(_show_logs)
	root.add_child(logs)
	var settings := _menu_button("Einstellungen", "", true)
	settings.pressed.connect(_show_settings)
	root.add_child(settings)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(spacer)
	var ver := _label("Version %s" % ProjectSettings.get_setting("application/config/version", "?"), 15)
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ver.add_theme_color_override("font_color", Color("6b7580"))
	root.add_child(ver)
	# Seit 3.1.0: beim ersten Start fragen, ob das Tutorial laufen soll
	if not Settings.tutorial_asked:
		_ask_tutorial()


func _ask_tutorial() -> void:
	var vb := _open_overlay()
	var t := _label("Tutorial anzeigen?", 26)
	t.add_theme_color_override("font_color", COL_ACCENT)
	vb.add_child(t)
	var l := _label("Beim ersten Mal erklären kurze Hinweise jeden Bildschirm und das Gefecht, direkt im Spiel. Abschalten oder neu starten geht jederzeit in den Einstellungen.", 19)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(620, 0)
	vb.add_child(l)
	for yes in [true, false]:
		var b := Button.new()
		b.text = "Ja, mit Tutorial" if yes else "Nein, ohne Tutorial"
		b.custom_minimum_size = Vector2(0, 62)
		_style_button(b, Color("2d6a4f") if yes else Color("403f30"), Color("52b788") if yes else Color("6b7580"), 2)
		b.pressed.connect(func():
			Settings.tutorial_asked = true
			Settings.tutorial_on = yes
			Settings.save()
			_close_overlay())
		vb.add_child(b)


func _show_settings() -> void:
	# Seit 3.10.2: Beim Neuzeichnen nach einer Auswahl bleibt die Scrollposition erhalten
	var old_sc := menu_layer.find_child("SettingsScroll", true, false) as ScrollContainer
	var keep := old_sc.scroll_vertical if old_sc != null else 0
	var root := _menu_page()
	var title := _label("EINSTELLUNGEN", 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", COL_ACCENT)
	root.add_child(title)
	# Seit 3.10.2: Die Einträge scrollen, Titel und „Zurück“ bleiben stehen (vorher lief die Seite über den Bildschirm)
	var page := root
	var sc := ScrollContainer.new()
	sc.name = "SettingsScroll"
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(sc)
	root = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 10)
	sc.add_child(root)
	if keep > 0:
		_restore_scroll.call_deferred(sc, keep)
	var rep := _section(root, "BERICHTE", COL_INFO)
	rep["body"].add_child(_caption("Nach jeder Abhandlung (Feuer, Nahkampf, Hitze) ein Fenster mit allen Würfen zeigen. Aus: nur im Protokoll."))
	rep["body"].add_child(_choice_row(["An", "Aus"], 0 if Settings.show_reports else 1, func(i):
		Settings.show_reports = i == 0))
	for human_side in [true, false]:
		var sec := _section(root, "PILOTEN " + ("DER SPIELER" if human_side else "DER KI"), COL_INFO)
		var cur: int = Settings.player_pilots if human_side else Settings.ai_pilots
		sec["body"].add_child(_caption(Settings.pilot_text(cur) + ". Die Werte kommen direkt in den Zielwert (W20), jeder Punkt besser −1 (5 %). Ein Brettspielpunkt Zuschlag zählt 2."))
		var names: Array = Settings.PILOT_LEVELS.map(func(p): return p[0])
		sec["body"].add_child(_choice_row(names, cur, func(i):
			if human_side:
				Settings.player_pilots = i
			else:
				Settings.ai_pilots = i))
	# Seit 3.10.0: Büro-Szene oder klassische Knöpfe
	var mm := _section(root, "HAUPTMENÜ", COL_INFO)
	mm["body"].add_child(_caption("Büro: das Hauptmenü als Szene, Gegenstände antippen. Klassisch: große Knöpfe untereinander."))
	mm["body"].add_child(_choice_row(["Büro", "Klassisch"], 1 if Settings.classic_menu else 0, func(i):
		Settings.classic_menu = i == 1))
	var rl := _section(root, "PROTOKOLL", COL_INFO)
	rl["body"].add_child(_caption("Jeden Durchlauf mitschreiben: Knöpfe, Bildschirme, Meldungen und das Kampfprotokoll. Export im Hauptmenü unter „Protokolle“."))
	rl["body"].add_child(_choice_row(["An", "Aus"], 0 if Settings.run_log else 1, func(i):
		Settings.run_log = i == 0
		RunLog.enabled = Settings.run_log
		if not RunLog.enabled:
			RunLog.stop()))
	var an := _section(root, "ANIMATIONEN", COL_INFO)
	an["body"].add_child(_caption("Nach jeder Abhandlung Schüsse, Treffer und Schaden auf der Karte zeigen. Antippen der Karte überspringt."))
	an["body"].add_child(_choice_row(["An", "Aus"], 0 if Settings.anim < 2 else 1, func(i):
		Settings.anim = 0 if i == 0 else 2))
	# Seit 3.7.0: Tempo in fünf Stufen
	var sp_l := _label("Tempo: " + Settings.ANIM_SPEED_NAMES[Settings.anim_speed], 18)
	an["body"].add_child(sp_l)
	var sl := HSlider.new()
	sl.name = "AnimSpeed"
	sl.min_value = 0
	sl.max_value = Settings.ANIM_SPEEDS.size() - 1
	sl.step = 1
	sl.tick_count = Settings.ANIM_SPEEDS.size()
	sl.ticks_on_borders = true
	sl.value = Settings.anim_speed
	sl.custom_minimum_size = Vector2(0, 56)
	sl.value_changed.connect(func(v: float):
		Settings.anim_speed = int(v)
		sp_l.text = "Tempo: " + Settings.ANIM_SPEED_NAMES[Settings.anim_speed]
		Settings.save())
	an["body"].add_child(sl)
	var marks := HBoxContainer.new()
	for i in Settings.ANIM_SPEED_NAMES.size():
		var ml := _label(String(Settings.ANIM_SPEED_NAMES[i]).replace(" ", "\n"), 13)
		ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ml.horizontal_alignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][i]
		ml.add_theme_color_override("font_color", Color("b9b598"))
		marks.add_child(ml)
	an["body"].add_child(marks)
	var vi := _section(root, "VIBRATION", COL_INFO)
	vi["body"].add_child(_caption("Kurzes Vibrieren, wenn eine eigene Einheit getroffen wird, ein Krit sitzt, sie stürzt oder ausfällt."))
	vi["body"].add_child(_choice_row(["An", "Aus"], 0 if Settings.vibrate else 1, func(i):
		Settings.vibrate = i == 0))
	var tu := _section(root, "TUTORIAL", COL_INFO)
	tu["body"].add_child(_caption("Kurze Hinweise beim ersten Erreichen jedes Bildschirms und im Gefecht. %d von %d gesehen." % [
		Settings.tutorial_seen.size(), Tutorial.STEPS.size()]))
	tu["body"].add_child(_choice_row(["An", "Aus"], 0 if Settings.tutorial_on else 1, func(i):
		Settings.tutorial_on = i == 0
		Settings.tutorial_asked = true))
	var tr := Button.new()
	tr.text = "Tutorial neu starten"
	tr.custom_minimum_size = Vector2(0, 52)
	tr.add_theme_font_size_override("font_size", 18)
	_style_button(tr, Color("35352a"), COL_INFO, 2)
	tr.pressed.connect(func():
		Tutorial.restart()
		Settings.tutorial_asked = true
		Settings.save()
		_show_settings())
	tu["body"].add_child(tr)
	var rules := _section(root, "WÜRFEL", COL_INFO)
	rules["body"].add_child(_caption("Alle Würfe mit einem W20: Treffer, wenn der Wurf den Zielwert erreicht. Eine 20 trifft immer, eine 1 verfehlt immer. Zuschläge sind ungefähr dreimal so groß wie im Brettspiel."))
	var back := Button.new()
	back.text = "Zurück"
	back.custom_minimum_size = Vector2(0, 70)
	back.add_theme_font_size_override("font_size", 24)
	_style_button(back, Color("403f30"), Color("52b788"), 2)
	back.pressed.connect(_show_title)
	page.add_child(back)


## Scrollposition setzen, sobald der Inhalt angeordnet ist
func _restore_scroll(sc: ScrollContainer, v: int) -> void:
	await get_tree().process_frame
	if is_instance_valid(sc):
		sc.scroll_vertical = v


## Reihe von Auswahlknöpfen; on_pick(i) wird aufgerufen, danach gespeichert und neu gezeichnet
func _choice_row(names: Array, current: int, on_pick: Callable) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	for i in names.size():
		var b := Button.new()
		b.text = names[i]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 52)
		b.add_theme_font_size_override("font_size", 18)
		var act: bool = i == current
		_style_button(b, Color("584c30") if act else Color("35352a"), COL_ACCENT if act else Color("756947"), 3 if act else 2)
		b.pressed.connect(func():
			on_pick.call(i)
			Settings.save()
			_show_settings())
		row.add_child(b)
	return row


## Aufstellung für ein Scharmützel
func _show_menu() -> void:
	var root := _menu_page()
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	root.add_child(head)
	var back := Button.new()
	back.text = "‹ Menü"
	back.custom_minimum_size = Vector2(110, 50)
	back.add_theme_font_size_override("font_size", 18)
	_style_button(back, Color("403f30"), Color("756947"), 2)
	back.pressed.connect(_show_title)
	head.add_child(back)
	var title := _label("SCHARMÜTZEL", 32)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", COL_ACCENT)
	head.add_child(title)
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(110, 0)
	head.add_child(pad)
	var sub := _label("Zwei Teams mit je bis zu 4 Mechs · W20", 16)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color("b9b598"))
	root.add_child(sub)
	for team in 2:
		root.add_child(_team_panel(team))
	var envb := Button.new()
	envb.text = "Umgebung: %s\n%s" % [Defs.ENV[skirmish_env]["name"], Defs.ENV[skirmish_env]["text"]]
	envb.custom_minimum_size = Vector2(0, 64)
	envb.add_theme_font_size_override("font_size", 16)
	envb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_style_button(envb, Color("35352a"), COL_INFO, 2)
	envb.pressed.connect(func():
		var i := Defs.ENV_ORDER.find(skirmish_env)
		skirmish_env = Defs.ENV_ORDER[(i + 1) % Defs.ENV_ORDER.size()]
		_show_menu())
	root.add_child(envb)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(spacer)
	var start := Button.new()
	start.text = "Gefecht starten"
	start.custom_minimum_size = Vector2(0, 76)
	start.add_theme_font_size_override("font_size", 28)
	_style_button(start, Color("2d6a4f"), Color("52b788"), 2)
	start.disabled = roster[0].is_empty() or roster[1].is_empty()
	start.pressed.connect(_new_combat)
	root.add_child(start)


func _team_panel(team: int) -> Control:
	var col: Color = Defs.TEAM_COLORS[team]
	var names := Defs.team_names(human)
	var sec := _section(null, names[team][0].to_upper(), col)
	var body: VBoxContainer = sec["body"]
	sec["name"].text = "%d/%d Mechs" % [roster[team].size(), Defs.MAX_PER_TEAM]
	var ctrl := HBoxContainer.new()
	ctrl.add_theme_constant_override("separation", 6)
	body.add_child(ctrl)
	for h in [true, false]:
		var b := Button.new()
		b.text = "Spieler" if h else "KI"
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 50)
		b.add_theme_font_size_override("font_size", 19)
		var act: bool = human[team] == h
		_style_button(b, Color("584c30") if act else Color("35352a"), COL_ACCENT if act else Color("756947"), 3 if act else 2)
		b.pressed.connect(func():
			human[team] = h
			_show_menu())
		ctrl.add_child(b)
	for i in roster[team].size():
		var id: String = roster[team][i]
		var s := Mech.summary(id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		body.add_child(row)
		var img := TextureRect.new()
		img.texture = load(Defs.mech_image(id))
		img.custom_minimum_size = Vector2(44, 52)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(img)
		var l := _label("%s%d %s · %d t · %s\n%s" % [names[team][1], i + 1, s["name"],
			s["tonnage"], s["move"], s["weapons"]], 15)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.clip_text = true
		row.add_child(l)
		var rm := Button.new()
		rm.text = "✕"
		rm.custom_minimum_size = Vector2(56, 52)
		_style_button(rm, Color("3a2a2a"), Color("8a5a5a"), 2)
		rm.pressed.connect(func():
			roster[team].remove_at(i)
			_show_menu())
		row.add_child(rm)
	if roster[team].size() < Defs.MAX_PER_TEAM:
		var grid := GridContainer.new()
		grid.columns = 5
		grid.add_theme_constant_override("h_separation", 5)
		body.add_child(grid)
		for id in Defs.MECH_CHOICES + Defs.VEHICLE_CHOICES + Defs.VTOL_CHOICES + Defs.INFANTRY_CHOICES:
			var t: Dictionary = Defs.MECHS[id]
			var b := Button.new()
			var kind := ""
			if t.get("infantry", false):
				kind = " · Inf"
			elif t.get("motive", "") == "vtol":
				kind = " · VTOL"
			elif t.get("vehicle", false):
				kind = " · Fz"
			b.text = ("+ %s\n%d Mann%s" % [t["short"], t["zones"]["TR"]["troopers"], kind]) if t.get("infantry", false) \
				else ("+ %s\n%d t%s" % [t["short"], t["tonnage"], kind])
			b.custom_minimum_size = Vector2(130, 58)
			b.add_theme_font_size_override("font_size", 15)
			b.clip_text = true
			_style_button(b, Color("29291f"), col.darkened(0.3), 2)
			b.pressed.connect(func():
				roster[team].append(id)
				_show_menu())
			grid.add_child(b)
	return sec["panel"]


func _new_combat() -> void:
	if roster[0].is_empty() or roster[1].is_empty():
		return
	career_mode = false
	_begin_combat()
	RunLog.start("scharmuetzel", "Scharmützel: %s (%s) gegen %s (%s) · Umgebung %s · Piloten Spieler %s, KI %s" % [
		", ".join(roster[0]), "Spieler" if human[0] else "KI", ", ".join(roster[1]), "Spieler" if human[1] else "KI",
		skirmish_env, Settings.pilot_text(Settings.player_pilots), Settings.pilot_text(Settings.ai_pilots)])
	combat.setup(-1, roster[0], roster[1], human, Settings.team_skills(human), skirmish_env)
	# Seit 3.7.0: KI-Teams ziehen sich kampfunfähig zurück; Zug zurücknehmen aus der Ehrenhalle
	combat.withdraw = [not human[0], not human[1]]
	if human[0] != human[1]:
		combat.undo_left = Meta.load_meta().level("undo")
	RunLog.line("=== GEFECHT · Kampf-Seed %d ===" % combat.rng.seed)
	_log_hold = false
	hex_view.map = combat.map
	hex_view.env = combat.env
	hex_view.crest = Meta.load_meta().crest if career_mode else ""
	hex_view.units = combat.units
	hex_view.combat = combat
	hex_view.reset_view()
	_view_turn = combat.turn
	_after_action()


func _begin_combat() -> void:
	battle_scroll.scroll_vertical = 0
	menu_layer.visible = false
	_close_overlay()
	combat = Combat.new()
	combat.record_volley = Settings.anim < 2
	combat.changed.connect(_refresh)
	_log_sent = 0
	_log_hold = true
	_end_shown = false
	_undo = {}
	sel_uid = -1
	aim_uid = -1
	_sel_phase = -1
	_reset_selection()


## Gefecht der Karriere: fertige Mechs, Spieler gegen KI
func start_career_combat(mine: Array, enemies: Array, opts: Dictionary, intro: String) -> void:
	career_mode = true
	_begin_combat()
	combat.setup_custom(-1, mine, enemies, [true, false], opts)
	RunLog.line("=== GEFECHT · Kampf-Seed %d ===" % combat.rng.seed)
	_log_hold = false
	hex_view.map = combat.map
	hex_view.env = combat.env
	hex_view.crest = Meta.load_meta().crest if career_mode else ""
	hex_view.units = combat.units
	hex_view.combat = combat
	hex_view.reset_view()
	_view_turn = combat.turn
	_after_action()
	if intro != "" and not combat.is_over():
		_show_info("Einsatz", intro)


## Seit 3.1.0: gesichertes Gefecht der Karriere fortsetzen
func resume_career_combat(c: Combat) -> void:
	career_mode = true
	_begin_combat()
	combat.changed.disconnect(_refresh)
	combat = c
	combat.record_volley = Settings.anim < 2
	combat.changed.connect(_refresh)
	# Das Protokoll hat die bisherigen Zeilen schon
	_log_sent = combat.log_lines.size()
	_log_hold = false
	hex_view.map = combat.map
	hex_view.env = combat.env
	hex_view.crest = Meta.load_meta().crest if career_mode else ""
	hex_view.units = combat.units
	hex_view.combat = combat
	hex_view.reset_view()
	_view_turn = combat.turn
	_after_action()


# =====================================================================
# Aufbau Gefechtsbildschirm
# =====================================================================

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("12130f")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 28 + top_extra)
	margin.add_theme_constant_override("margin_bottom", 10)
	add_child(margin)
	# Die Befehlszeile bleibt fest. Auf kurzen Displays ist der Rest zusätzlich scrollbar.
	var frame := VBoxContainer.new()
	frame.add_theme_constant_override("separation", 5)
	margin.add_child(frame)
	battle_scroll = ScrollContainer.new()
	battle_scroll.name = "BattleScroll"
	battle_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	battle_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(battle_scroll)
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 5)
	battle_scroll.add_child(root)

	var head := PanelContainer.new()
	head.add_theme_stylebox_override("panel", _panel_style(Color("28281f"), Color("756947")))
	root.add_child(head)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 0)
	head.add_child(hv)
	lbl_phase = _label("", 22)
	lbl_phase.add_theme_color_override("font_color", COL_ACCENT)
	hv.add_child(lbl_phase)
	lbl_sub = _label("", 15)
	lbl_sub.add_theme_color_override("font_color", Color("c8c8c8"))
	lbl_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hv.add_child(lbl_sub)
	init_strip = HBoxContainer.new()
	init_strip.name = "InitStrip"
	init_strip.add_theme_constant_override("separation", 4)
	hv.add_child(init_strip)

	var maprow := HBoxContainer.new()
	maprow.add_theme_constant_override("separation", 6)
	var resize_map := func():
		maprow.custom_minimum_size.y = clampf(size.y * 0.54, 600, 960)
	resized.connect(resize_map)
	resize_map.call()
	root.add_child(maprow)
	hex_view = HexView.new()
	hex_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hex_view.hex_tapped.connect(_on_hex)
	hex_view.heat_gauge.pressed.connect(_heat_details)
	hex_view.anim_event.connect(_on_anim_event)
	maprow.add_child(hex_view)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size.y = 192
	root.add_child(sc)
	actions = VBoxContainer.new()
	actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_theme_constant_override("separation", 6)
	sc.add_child(actions)

	var lp := PanelContainer.new()
	lp.custom_minimum_size = Vector2(0, 40)
	lp.add_theme_stylebox_override("panel", _panel_style(Color("1b1b16"), Color("2a323c")))
	root.add_child(lp)
	log_box = RichTextLabel.new()
	log_box.scroll_active = false
	log_box.bbcode_enabled = true
	log_box.meta_clicked.connect(_on_meta)
	log_box.add_theme_font_size_override("normal_font_size", 14)
	lp.add_child(log_box)

	card_bar = HBoxContainer.new()
	card_bar.add_theme_constant_override("separation", 6)
	card_bar.visible = false
	root.add_child(card_bar)

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 6)
	frame.add_child(bottom)
	var blog := Button.new()
	blog.text = "Protokoll"
	blog.custom_minimum_size = Vector2(132, 64)
	blog.add_theme_font_size_override("font_size", 19)
	_style_button(blog, Color("403f30"), COL_INFO, 2)
	blog.pressed.connect(func(): _show_text("Protokoll", combat.log_lines.slice(maxi(0, combat.log_lines.size() - 250)), true))
	bottom.add_child(blog)
	btn_retreat = Button.new()
	btn_retreat.text = "Rückzug"
	btn_retreat.custom_minimum_size = Vector2(112, 64)
	btn_retreat.add_theme_font_size_override("font_size", 17)
	_style_button(btn_retreat, Color("3a2a2a"), Color("8a5a5a"), 2)
	btn_retreat.pressed.connect(_on_retreat)
	bottom.add_child(btn_retreat)
	btn_main = Button.new()
	btn_main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_main.custom_minimum_size = Vector2(0, 64)
	btn_main.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn_main.add_theme_font_size_override("font_size", 23)
	btn_main.button_down.connect(func(): _pressed_order = _order_context())
	btn_main.pressed.connect(_on_main)
	bottom.add_child(btn_main)

	menu_layer = Control.new()
	menu_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu_layer)
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)
	tip_layer = Control.new()
	tip_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	tip_layer.visible = false
	add_child(tip_layer)
	# Seit 2.0.2: Wischen statt Scrollbalken, liegt über allem
	touch_scroll = TouchScroll.new()
	add_child(touch_scroll)
	touch_scroll.layers = [margin, menu_layer, overlay, tip_layer]
	tutorial = Tutorial.new()
	add_child(tutorial)


# =====================================================================
# Auswahl
# =====================================================================

func _sel() -> Mech:
	return combat.unit(sel_uid) if combat != null else null


func _aim() -> Mech:
	return combat.unit(aim_uid) if combat != null else null


func _is_pending(m: Mech) -> bool:
	return m != null and combat.pending_human_units().has(m)


func _reset_selection() -> void:
	_reach_uid = -1
	assign = {}
	phys_sel = []
	move_mode = -1
	move_opts = {}
	sel_hex = Vector2i(-1, -1)
	sel_facing = -1


## Nach jeder Aktion: Bericht zeigen, nächste eigene Einheit wählen.
func _after_action() -> void:
	if combat == null:
		return
	var pending := combat.pending_human_units()
	var phase_changed := _sel_phase != combat.phase
	if phase_changed or not pending.has(_sel()):
		_reset_selection()
		if not pending.is_empty():
			_select_unit(pending[0])
	_sel_phase = combat.phase
	var show_rep := false
	var show_end := false
	if combat.resolved_since_input and not combat.is_over():
		combat.resolved_since_input = false
		show_rep = Settings.show_reports
	elif combat.is_over() and not _end_shown:
		_end_shown = true
		show_end = true
	# Seit 3.2.0: erst die grafische Wiedergabe (Schüsse, Schaden), dann Bericht oder Ende
	if hex_view.anim_playing:
		hex_view.stop_anim()
	var ev := combat.take_anim()
	var playback := Settings.anim < 2 and hex_view.is_visible_in_tree()
	var first := ev.find_custom(func(e): return e.k == "volley") if playback else -1
	if first == -1:
		_refresh()
	if Settings.anim >= 2 or not hex_view.is_visible_in_tree():
		_buzz_summary(ev)
	if Settings.anim < 2 and not ev.is_empty() and hex_view.is_visible_in_tree():
		hex_view.anim_done.connect(_after_anim.bind(show_rep, show_end), CONNECT_ONE_SHOT)
		hex_view.play_anim(ev, Settings.anim_factor())
		# Seit 3.7.0: während der Wiedergabe keine Eingabe (erst Wiedergabe, dann Bericht, dann Knöpfe)
		if hex_view.anim_playing:
			if first >= 0:
				_display_frame(ev[first])
			_build_actions()
			_build_cards()
			_update_main_button()
	else:
		_present(show_rep, show_end)
	# Seit 3.0.2: der neue Zug des Gegners beginnt erst, wenn der Bericht zu ist
	if combat.hold_for_report and not overlay.visible and not hex_view.anim_playing:
		combat.release_hold()
		_after_action()
		return
	# Seit 3.0.2: Stand nach jeder Eingabe sichern, damit der Kampf nach einem Neustart weiterläuft
	if career_mode and career_ui != null:
		career_ui.career.save_combat(combat)


## Seit 3.7.0: Zug zurücknehmen (Ehrenhalle). Vor jeder eigenen Bewegung wird der Stand gesichert;
## zurück geht es, solange im selben Zug noch nicht gewürfelt wurde (Zufallsstand unverändert).
func _undo_mark(s: Mech) -> void:
	if combat == null or combat.undo_left <= 0 or combat.human[0] == combat.human[1]:
		_undo = {}
		return
	_undo = {"snap": Snapshot.save_combat(combat), "state": combat.rng.state, "turn": combat.turn, "label": s.label}


func _can_undo() -> bool:
	if combat == null or _undo.is_empty() or combat.undo_left <= 0 or combat.is_over():
		return false
	if hex_view != null and hex_view.anim_playing:
		return false
	return combat.turn == int(_undo["turn"]) and combat.rng.state == int(_undo["state"]) \
		and combat.phase in [Combat.Phase.MOVEMENT, Combat.Phase.WEAPONS]


func _do_undo() -> void:
	if not _can_undo():
		return
	var c := Snapshot.load_combat(_undo["snap"])
	if c == null:
		_undo = {}
		return
	var label: String = _undo["label"]
	_undo = {}
	combat.changed.disconnect(_refresh)
	combat = c
	combat.record_volley = Settings.anim < 2
	combat.changed.connect(_refresh)
	_log_sent = combat.log_lines.size()
	combat.note_undo(label)
	hex_view.map = combat.map
	hex_view.env = combat.env
	hex_view.crest = Meta.load_meta().crest if career_mode else ""
	hex_view.units = combat.units
	hex_view.combat = combat
	sel_uid = -1
	_sel_phase = -1
	_reset_selection()
	_after_action()


## Seit 3.4.0: Vibration (H2). Dauer in ms für ein Ereignis an einer eigenen Einheit, 0 = keine.
func _buzz_ms(e: Dictionary) -> int:
	if combat == null or not e.has("t"):
		return 0
	var u := combat.unit(int(e["t"]))
	if u == null or not combat.human[u.team] or combat.human[0] == combat.human[1]:
		return 0
	match String(e["k"]):
		"dmg":
			return 20 + mini(int(e.get("dmg", 0)), 20) * 2
		"crit":
			return 90
		"fall":
			return 140
		"out":
			return 300
	return 0


func _display_frame(event: Dictionary) -> void:
	var visual := Snapshot.load_combat(event.snapshot)
	if visual == null:
		return
	# Festigkeit wird regeltechnisch erst nach der Salve verrechnet.
	for i in visual._bld_pending:
		visual.map.cf[i] = maxi(0, visual.map.cf[i] - int(visual._bld_pending[i]))
	hex_view.map = visual.map
	hex_view.units = visual.units
	hex_view.combat = visual
	# Dieselben Anzeigen nutzen. Karriere und Speichern behalten den Endstand.
	var actual := combat
	combat = visual
	_refresh()
	combat = actual


func _on_anim_event(e: Dictionary) -> void:
	if e.has("snapshot"):
		_display_frame(e)
		return
	var ms := _buzz_ms(e)
	if ms > 0 and Settings.vibrate:
		Input.vibrate_handheld(ms)


## Ohne Wiedergabe: einmal, so lange wie das stärkste Ereignis
func _buzz_summary(ev: Array) -> void:
	var ms := 0
	for e in ev:
		ms = maxi(ms, _buzz_ms(e))
	if ms > 0 and Settings.vibrate:
		Input.vibrate_handheld(ms)


func _present(show_rep: bool, show_end: bool) -> void:
	if show_rep:
		_show_report(combat.report_pages(), 0)
	if show_end:
		_show_end()


## Seit 3.2.0: Wiedergabe fertig oder übersprungen
func _after_anim(show_rep: bool, show_end: bool) -> void:
	if combat == null:
		return
	hex_view.units = combat.units
	hex_view.map = combat.map
	hex_view.combat = combat
	_present(show_rep, show_end)
	_refresh()
	_order_until = Time.get_ticks_msec() + 180
	if combat.hold_for_report and not overlay.visible:
		combat.release_hold()
		_after_action()


## Angetippte Einheit, die gerade nicht zieht (Gegner oder schon bewegt): wie weit sie
## nächste Runde kommt (Laufen und Springen), rot schraffiert auf der Karte.
func _foe_reach() -> Dictionary:
	var out := {}
	var s := combat.unit(_reach_uid)
	if s == null or s.is_out() or not move_opts.is_empty():
		return out
	if combat.phase == Combat.Phase.MOVEMENT and _is_pending(s):
		return out
	# eigene Einheiten nur in der Bewegungsphase (Hot-Seat: der andere Spieler), sonst nur Gegner
	if combat.human[s.team] and combat.phase != Combat.Phase.MOVEMENT:
		return out
	for mode in [M.RUN, M.JUMP]:
		if mode == M.JUMP and s.jump_mp() <= 0:
			continue
		var save_pos := s.pos
		for k in combat.move_options(s, mode):
			var p := Vector2i(k.x, k.y)
			if p != save_pos:
				out[p] = true
	return out


func _select_unit(m: Mech) -> void:
	sel_uid = m.uid
	_reset_selection()
	if combat.phase == Combat.Phase.WEAPONS and _is_pending(m):
		aim_uid = _default_target(m)
	elif combat.phase != Combat.Phase.WEAPONS:
		aim_uid = -1


func _default_target(m: Mech) -> int:
	var best := -1
	var best_d := 999
	for e in combat.enemies_of(m):
		var t: Mech = e
		var d := HexMap.distance(m.pos, t.pos)
		if combat.map.line_of_sight(m.pos, t.pos, Combat.uh(m), Combat.uh(t))["blocked"]:
			d += 100
		if d < best_d:
			best_d = d
			best = t.uid
	return best


# =====================================================================
# Anzeige
# =====================================================================

func _refresh() -> void:
	if combat == null or lbl_phase == null or _order_busy:
		return
	if combat.record_volley and combat.anim.any(func(e): return e.k == "volley"):
		return
	_flush_combat_log()
	if combat.turn != _view_turn:
		_view_turn = combat.turn
		hex_view.new_round()
		_init_banner()
	lbl_phase.text = combat.phase_text()
	var boss := combat.boss_uid >= 0
	btn_retreat.text = "Notausstieg" if boss else "Rückzug"
	btn_retreat.visible = (combat.human[0] or combat.human[1]) and (
		not boss or (_sel() != null and combat.eject_check(_sel()) == ""))
	btn_retreat.disabled = combat.is_over()
	var pending := combat.pending_human_units()
	var sub := combat.mission_short() if combat.mission != "" else ""
	if combat.map.any_fire():
		sub += "  ·  Wind " + HexMap.DIR_NAMES[combat.map.wind]
	lbl_sub.text = combat.result_text if combat.is_over() else sub
	lbl_sub.visible = not lbl_sub.text.is_empty()
	_build_init_strip()
	_update_heat_gauge()
	_build_actions()
	_build_cards()
	var pd := {}
	for p in pending:
		pd[(p as Mech).uid] = true
	hex_view.pending = pd
	hex_view.selected_uid = sel_uid
	hex_view.aim_uid = aim_uid if combat.phase == Combat.Phase.WEAPONS else -1
	hex_view.reach = {}
	for k in move_opts:
		hex_view.reach[Vector2i(k.x, k.y)] = true
	hex_view.foe_reach = _foe_reach()
	hex_view.selected = sel_hex
	hex_view.selected_facing = sel_facing
	var s := _sel()
	var a := _aim()
	hex_view.los_state = "clear"
	if s != null and a != null:
		var los := combat.map.line_of_sight(s.pos, a.pos, Combat.uh(s), Combat.uh(a))
		hex_view.los_state = "blocked" if los["blocked"] else ("partial" if los["partial"] or los["woods"] > 0 else "clear")
	hex_view.queue_redraw()
	log_box.text = Rich.fmt(combat.log_lines.back(), false) if not combat.log_lines.is_empty() else ""
	_update_main_button()
	if not hex_view.anim_playing:
		_tutorial_combat()


## Seit 3.1.0: Tutorial-Schritte im Gefecht, je nach Lage
func _tutorial_combat() -> void:
	if tutorial == null or not Settings.tutorial_on or combat == null or combat.is_over():
		return
	if not (combat.human[0] or combat.human[1]):
		return
	tutorial.step("combat_start", hex_view)
	var s := _sel()
	if s == null or not _is_pending(s):
		return
	match combat.phase:
		Combat.Phase.MOVEMENT:
			if move_mode < 0:
				tutorial.step("move_mode", actions)
			elif move_mode != M.STAND and sel_hex.x < 0:
				tutorial.step("move_target", hex_view)
			var d := combat.deck_of(s)
			if d != null and not d.hand.is_empty():
				tutorial.step("cards", card_bar)
		Combat.Phase.WEAPONS:
			tutorial.step("weapons", actions)
			if not s.vehicle and s.heat >= 5:
				tutorial.step("heat", hex_view.heat_gauge)
		Combat.Phase.PHYSICAL:
			tutorial.step("physical", actions)
	if combat.turn >= 3 and combat.boss_uid < 0:
		tutorial.step("retreat", btn_retreat)


func _build_actions() -> void:
	_clear(actions)
	if hex_view != null and hex_view.anim_playing and combat != null:
		actions.add_child(_caption("Ablauf läuft … Karte antippen überspringt."))
		return
	if _can_undo():
		var ub := Button.new()
		ub.text = "↶ Letzte Bewegung zurücknehmen (noch %d×)" % combat.undo_left
		ub.custom_minimum_size = Vector2(0, 50)
		ub.add_theme_font_size_override("font_size", 16)
		_style_button(ub, Color("403f30"), COL_INFO, 2)
		ub.pressed.connect(_do_undo)
		actions.add_child(ub)
	var s := _sel()
	if s == null:
		actions.add_child(_caption("Einheit oben in der Zugleiste antippen."))
		return
	actions.add_child(_unit_header(s))
	if combat.is_over():
		return
	if not _is_pending(s):
		actions.add_child(_caption(_status_line(s)))
		return
	match combat.phase:
		Combat.Phase.MOVEMENT: _build_move_controls(s)
		Combat.Phase.WEAPONS: _build_weapon_controls(s)
		Combat.Phase.PHYSICAL: _build_physical_controls(s)


func _status_line(s: Mech) -> String:
	if s.is_out():
		return "%s ist ausgeschaltet." % s.label
	if not combat.human[s.team]:
		return "KI-Einheit · Zone antippen für Details."
	match combat.phase:
		Combat.Phase.MOVEMENT:
			if s.has_moved:
				return "Bewegt: %s %d Felder." % [Defs.MOVE_NAMES[s.move_mode], s.hexes_moved]
			if combat.mover_team() != s.team:
				return "Wartet, bis %s wieder ziehen darf." % combat.team_names[s.team]
			return "Kann sich in diesem Zug nicht bewegen."
		Combat.Phase.WEAPONS, Combat.Phase.PHYSICAL:
			return "Hat erklärt." if s.declared else "Kann nicht angreifen."
	return ""


func _unit_header(s: Mech) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var mv := MechView.new()
	mv.mech = s
	mv.mini = true
	mv.visible = not s.infantry
	mv.custom_minimum_size = Vector2(58, 60)
	row.add_child(mv)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 1)
	row.add_child(vb)
	var hrow := HBoxContainer.new()
	vb.add_child(hrow)
	var n := _label(("%s · Infanterie" % s.label) if s.infantry else ("%s · %s %d t" % [s.label, s.mech_class, s.tonnage]), 19)
	n.add_theme_color_override("font_color", Defs.TEAM_COLORS[s.team].lightened(0.35))
	n.clip_text = true
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hrow.add_child(n)
	var det := Button.new()
	det.text = "Details"
	det.add_theme_font_size_override("font_size", 15)
	det.custom_minimum_size = Vector2(88, 34)
	_style_button(det, Color("403f30"), COL_INFO, 2)
	det.pressed.connect(func(): _show_details(s))
	hrow.add_child(det)
	var status := ""
	if s.vehicle:
		status = "%d MP · %s" % [s.walk_mp(), s.vehicle_status()]
	else:
		status = "%d/%d/%d MP · Pilot %d/6 · H%d" % [
			s.walk_mp(), s.run_mp(), s.jump_mp(), s.injuries, s.heat]
		if not _heat_preview.is_empty():
			status += " → %d" % _heat_preview.next
		if s.prone:
			status += " · liegt"
		var reactor := combat.reactor_text(s)
		if reactor != "":
			status += " · " + reactor
	vb.add_child(_rich(status, 15, false))
	return row


## Detailfenster eines Mechs oder Fahrzeugs: Zonen, Bauteile, Waffen, Munition, Bewegung, Pilot (seit 1.1.0)
func _show_details(m: Mech, psr_base := -1, back := Callable()) -> void:
	if psr_base < 0:
		psr_base = combat.psr_base if combat != null else Combat.PSR_BASE
	var vb := _open_overlay()
	var t := _label("%s · %s" % [m.label if m.label != "" else m.short_name, m.name], 22)
	t.add_theme_color_override("font_color", COL_ACCENT)
	vb.add_child(t)
	var rt := RichTextLabel.new()
	_rich_setup(rt, 17)
	rt.text = details_bbcode(m, psr_base)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(628, 900)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(content)
	if not m.vehicle:
		var view := MechView.new()
		view.name = "DamageDiagram"
		view.mech = m
		view.detailed = true
		view.custom_minimum_size.y = 444
		content.add_child(view)
		var summary := _label("Zone antippen · Panzerung | Struktur · Heck rechts", 18)
		summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		summary.add_theme_color_override("font_color", COL_INFO)
		content.add_child(summary)
		view.zone_tapped.connect(func(z):
			view.highlight = [z]
			view.queue_redraw()
			var d: Dictionary = m.zones[z]
			summary.text = "%s · Panzerung %d/%d · Struktur %d/%d" % [Defs.ZONE_NAMES[z], d.armor, d.armor_max, d.structure, d.structure_max]
			if z in Defs.REAR_ZONES:
				summary.text += " · Heck %d/%d" % [d.rear, d.rear_max])
	content.add_child(rt)
	vb.add_child(sc)
	if back.is_valid():
		_ok_button(vb, "‹ Hangar", back)
	else:
		_ok_button(vb)


const _OK := "#7fd18b"
const _HALF := "#ffc857"
const _BAD := "#ff6b6b"


static func details_bbcode(m: Mech, psr_base := Combat.PSR_BASE) -> String:
	var L: Array = []
	var jm := m.jump_mp()
	var base_run := ceili(m.base_walk * 1.5)
	L.append("%s %d t · Bewegung jetzt %d/%d/%s (Werte %d/%d)" % [m.mech_class, m.tonnage, m.walk_mp(), m.run_mp(),
		str(jm) if jm > 0 else "–", m.base_walk, base_run])
	if not m.vehicle:
		L.append("Hitze %d · Kühlung %d%s" % [m.heat, m.cooling(), " · Reaktor %d/3 Treffer" % m.reactor_hits() if m.reactor_hits() > 0 else ""])
		L.append("Pilotenprobe ab %d Schaden in einer Phase (%d + %d t ÷ 5)" % [psr_base + int(m.tonnage) / 5, psr_base, m.tonnage])
	var st: Array = []
	st.append("Schütze %d · Steuern %d" % [m.gunnery, m.piloting])
	st.append(("Besatzung" if m.vehicle else "Pilot") + " %d/6 Treffer" % m.injuries)
	for f in [[m.prone, "liegt"], [m.shutdown, "abgeschaltet"], [m.unconscious, "bewusstlos"], [m.is_out(), "AUSGESCHALTET: " + m.out_reason()]]:
		if f[0]:
			st.append("[color=%s]%s[/color]" % [_BAD, Rich.escape(f[1])])
	L.append(" · ".join(st))
	if m.vehicle:
		L.append(Rich.escape(m.vehicle_status()))
	L.append("")
	L.append("[b]WAFFEN[/b]")
	for z in m.zones:
		var comps: Array = m.zones[z]["comps"]
		for c in comps:
			var cd: Dictionary = Defs.COMPONENTS[c["id"]]
			if not cd.get("weapon", false):
				continue
			var w: Dictionary = Defs.WEAPONS[c["id"]]
			var state := "[color=%s]bereit[/color]" % _OK
			if c["destroyed"] or m.zones[z]["destroyed"]:
				state = "[color=%s]zerstört[/color]" % _BAD
			elif w.get("ammo", false) and m.ammo_left(c["id"]) <= 0:
				state = "[color=%s]keine Munition[/color]" % _BAD
			elif w.get("ammo", false):
				state = "[color=%s]bereit, %d Schuss[/color]" % [_OK, m.ammo_left(c["id"])]
			var rg: Array = w["range"]
			L.append("%s %s · %s%s · %s · %d H · %d/%d/%d" % [Rich.weapon(c["id"], 22), cd["short"], Defs.ZONE_NAMES[z],
				" (Heck)" if c.get("rear", false) else "", state, w["heat"], rg[0], rg[1], rg[2]])
	L.append("")
	L.append("[b]ZONEN[/b]")
	for z in m.zones:
		var zd: Dictionary = m.zones[z]
		if zd["destroyed"]:
			L.append("[color=%s]%s: ZERSTÖRT[/color]" % [_BAD, Defs.ZONE_NAMES[z]])
			continue
		var arm := "Panzerung %d/%d" % [zd["armor"], zd["armor_max"]]
		if int(zd["rear_max"]) > 0:
			arm += " · Heck %d/%d" % [zd["rear"], zd["rear_max"]]
		var col := _OK if int(zd["structure"]) == int(zd["structure_max"]) else (_HALF if int(zd["structure"]) * 2 >= int(zd["structure_max"]) else _BAD)
		L.append("%s: %s · [color=%s]Struktur %d/%d[/color]" % [Defs.ZONE_NAMES[z], arm, col, zd["structure"], zd["structure_max"]])
		var parts: Array = []
		for c in zd["comps"]:
			var cd: Dictionary = Defs.COMPONENTS[c["id"]]
			if cd.get("weapon", false):
				continue
			var name: String = cd["name"]
			if cd.get("ammo", false):
				name += " (%d)" % c["shots"]
			if c["destroyed"]:
				parts.append("[color=%s]✗ %s[/color]" % [_BAD, name])
			elif int(c["hits"]) > 0:
				parts.append("[color=%s]%s %d/%d[/color]" % [_HALF, name, c["hits"], cd["hits"]])
			else:
				parts.append(name)
		if not parts.is_empty():
			L.append("   " + ", ".join(parts))
	return "\n".join(L)


# --- Bewegung ---

func _build_move_controls(s: Mech) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	actions.add_child(row)
	for mode in [M.STAND, M.WALK, M.RUN, M.JUMP]:
		if mode == M.JUMP and s.vehicle and s.jump_mp() <= 0:
			continue
		if mode == M.RUN and s.infantry:
			continue
		var mp := combat.move_mp(s, mode)
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 56)
		b.add_theme_font_size_override("font_size", 15)
		var usable: bool = mode == M.STAND or not combat.move_options(s, mode).is_empty()
		if mode == M.STAND:
			b.text = "Stehen\n" + ("liegen bleiben" if s.prone else "kein Abzug")
			if s.vehicle and s.crew_stunned > 0:
				b.text = "Stehen\nBesatzung betäubt"
		else:
			b.text = "%s %d MP\nS+%d · H%s" % [Defs.MOVE_NAMES[mode], mp, Defs.MOVE_ATTACKER_MOD[mode],
				"1/F" if mode == M.JUMP else "+%d" % Combat.move_heat(mode, 0)]
			if s.vehicle:
				b.text = "%s %d MP\nS+%d" % [("Marsch" if mode == M.WALK else "Vollgas") if mode in [M.WALK, M.RUN] else Defs.MOVE_NAMES[mode], mp, Defs.MOVE_ATTACKER_MOD[mode]]
		var act: bool = mode == move_mode
		_style_button(b, Color("584c30") if act else Color("35352a"), COL_ACCENT if act else (COL_INFO if usable else Color("756947")), 4 if act else 2)
		b.disabled = not usable
		if not usable:
			b.modulate = Color(1, 1, 1, 0.35)
		b.pressed.connect(_on_move_mode.bind(mode))
		row.add_child(b)
	var info := _label(_move_info(s), 15)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_color_override("font_color", Color("cfe8ff"))
	actions.add_child(info)
	if combat.stand_up_only(s):
		var tn0 := s.piloting_base() + s.psr_mod()
		var up := Button.new()
		up.text = "Aufstehen (alle Bewegungspunkte, bleibt im Feld)\nPilotenprobe W20 %s · %s" % [Defs.need_text(tn0), Defs.chance_text(tn0)]
		up.custom_minimum_size = Vector2(0, 60)
		up.add_theme_font_size_override("font_size", 15)
		_style_button(up, Color("584c30"), COL_ACCENT, 2)
		up.pressed.connect(func():
			if combat.can_move_now(s):
				_undo_mark(s)
				combat.do_move(s, M.WALK, s.pos, s.facing)
				_after_action())
		actions.add_child(up)
		actions.add_child(_caption("Mit einem Bein reichen die Bewegungspunkte nicht für normales Aufstehen. Stehend kann sich der Mech danach jede Runde um eine Seite drehen oder ein Feld gehen."))
	elif s.prone and move_mode in [M.WALK, M.RUN]:
		var tn := s.piloting_base() + s.psr_mod()
		actions.add_child(_caption("Aufstehen kostet %d MP und eine Pilotenprobe (W20 %s, %s)." % [
			Defs.STAND_UP_MP, Defs.need_text(tn), Defs.chance_text(tn)]))
	if move_mode >= 0 and move_mode != M.STAND and sel_hex.x >= 0:
		var fr := HBoxContainer.new()
		fr.add_theme_constant_override("separation", 4)
		actions.add_child(fr)
		var l := _label("Blick:", 15)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fr.add_child(l)
		for f in 6:
			var ok := move_opts.has(Vector3i(sel_hex.x, sel_hex.y, f))
			var b := Button.new()
			b.text = HexMap.DIR_SHORT[f]
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 50)
			b.add_theme_font_size_override("font_size", 17)
			var act := f == sel_facing
			_style_button(b, Color("584c30") if act else Color("35352a"), COL_ACCENT if act else COL_INFO, 4 if act else 2)
			b.disabled = not ok
			if not ok:
				b.modulate = Color(1, 1, 1, 0.3)
			b.pressed.connect(func():
				sel_facing = f
				_refresh())
			fr.add_child(b)


func _move_info(s: Mech) -> String:
	if move_mode < 0:
		return "Bewegungsart wählen, dann ein hellblaues Feld, dann die Blickrichtung. Steht: %s." % combat.map.describe(s.pos)
	if move_mode == M.STAND:
		return "Bleibt stehen: kein eigener Abzug, Gegner +0 auf dich (außer liegend)."
	if sel_hex.x < 0:
		return "%s: Zielfeld antippen (hellblau = erreichbar)." % Defs.MOVE_NAMES[move_mode]
	var f := sel_facing if sel_facing >= 0 else 0
	var pv := combat.move_preview(s, move_mode, Vector3i(sel_hex.x, sel_hex.y, f))
	if pv.is_empty():
		return "Blickrichtung wählen."
	var txt := "%s · %d Felder (Gegner +%d) · Hitze +%d" % [combat.map.describe(sel_hex), pv["steps"], pv["tmm"], pv["heat"]]
	if pv.has("nearest"):
		var los: Dictionary = pv["los"]
		var lt := "Sicht frei"
		if los["blocked"]:
			lt = "keine Sicht"
		elif los["partial"]:
			lt = "Teildeckung"
		elif los["woods"] > 0:
			lt = "Wald +%d" % (los["woods"] * Defs.WOODS_MOD)
		txt += "\nNächster Gegner %s: %d Felder, %s" % [pv["nearest"], pv["dist"], lt]
		if sel_facing >= 0:
			txt += ", trifft dich von %s" % HexMap.SIDE_NAMES[pv["incoming"]]
	if pv["psr"]:
		txt += " · PILOTENPROBE"
	if int(pv.get("bld", 0)) > 0:
		txt += "\nGebäude betreten (%d): je eine Pilotenprobe, misslingt sie, gibt es Schaden (Festigkeit ÷ 10)." % pv["bld"]
	return txt


func _on_move_mode(mode: int) -> void:
	var s := _sel()
	if s == null or not combat.can_move_now(s):
		return
	_reach_uid = -1
	move_mode = mode
	sel_hex = Vector2i(-1, -1)
	sel_facing = -1
	if mode == M.STAND:
		move_opts = {}
	else:
		move_opts = combat.move_options(s, mode)
	_refresh()


# --- Waffen ---

func _weapon_heat(s: Mech) -> int:
	var total := 0
	for key in assign:
		var w := s.weapon_by_key(key)
		if not w.is_empty():
			total += Combat.planned_heat(s, w)
	return total


func _update_heat_gauge() -> void:
	_heat_preview = {}
	var m := _sel()
	if m == null or m.vehicle or m.is_out() or combat.is_over():
		hex_view.heat_gauge.hide()
		return
	var extra := 0
	var target := Vector2i(-1, -1)
	if combat.phase == Combat.Phase.MOVEMENT and move_mode > M.STAND and not m.has_moved:
		var key := Vector3i(sel_hex.x, sel_hex.y, sel_facing)
		if move_opts.has(key):
			target = sel_hex
			extra = Combat.move_heat(move_mode, move_opts[key].steps)
		elif move_mode != M.JUMP:
			extra = Combat.move_heat(move_mode, 0)
	elif combat.phase == Combat.Phase.WEAPONS and not m.declared:
		extra = _weapon_heat(m)
	_heat_preview = combat.heat_forecast(m, extra, target)
	_heat_preview.planned = extra
	hex_view.heat_gauge.update_values(m.label.get_slice(" ", 0), m.heat, _heat_preview.next)


func _heat_details() -> void:
	var m := _sel()
	if m == null or _heat_preview.is_empty() or hex_view.anim_playing or _order_busy:
		return
	var f := _heat_preview
	var lines := ["Aktuell %d · Erzeugung +%d · Kühlung −%d" % [m.heat, f.gen, f.diss],
		"Nächster Zug ≈ %d (%+d)%s" % [f.next, f.next - m.heat, Defs.heat_risk_text(f.next, m.total_ammo() > 0)],
		"", "Weißer Strich · aktuelle Hitze", "Orange · Erwärmung   Blau · Abkühlung",
		"Ab 14 droht Abschaltung, ab 19 eine Munitionsexplosion.",
		"Ab 30 schaltet der Mech automatisch ab."]
	_show_text("Hitze · " + m.label, lines, false)


func _build_weapon_controls(s: Mech) -> void:
	var foes := combat.enemies_of(s)
	# Seit 2.2.0: Rammen und Todessprung gehen nur ohne Waffenfeuer, darum schon hier darauf hinweisen
	if not s.vehicle and not s.prone:
		for e in foes:
			var t: Mech = e
			if HexMap.distance(s.pos, t.pos) != 1:
				continue
			for o in [combat._charge_option(s, t), combat._dfa_option(s, t)]:
				if o["ok"]:
					var rh := _label("%s auf %s möglich (%d Schaden, selbst %d, W20 %s): dafür jetzt keine Waffe abfeuern." % [
						"Rammen" if o["kind"] == "charge" else "Todessprung", t.label, o["damage"], o["self"], Defs.need_text(o["tn"])], 15)
					rh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					rh.add_theme_color_override("font_color", COL_ACCENT)
					actions.add_child(rh)
	var tr := GridContainer.new()
	tr.columns = 3 if foes.size() > 2 else 2
	tr.add_theme_constant_override("h_separation", 5)
	tr.add_theme_constant_override("v_separation", 5)
	actions.add_child(tr)
	for e in foes:
		var t: Mech = e
		var los := combat.map.line_of_sight(s.pos, t.pos, Combat.uh(s), Combat.uh(t))
		var b := Button.new()
		var n := 0
		for k in assign:
			if assign[k] == t.uid:
				n += 1
		b.text = "%s%s\n%d F · %s%s" % ["★ " if _primary() == t.uid else "", t.label, HexMap.distance(s.pos, t.pos),
			"k. Sicht" if los["blocked"] or combat.submerged(s) != combat.submerged(t) else HexMap.SIDE_NAMES[combat.side_of(s, t)],
			" · %d W" % n if n > 0 else ""]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 52)
		b.add_theme_font_size_override("font_size", 14)
		b.clip_text = true
		var act := t.uid == aim_uid
		_style_button(b, Color("3a1f1f") if act else Color("29291f"), COL_ACCENT if act else Defs.TEAM_COLORS[t.team].darkened(0.2), 4 if act else 2)
		b.pressed.connect(func():
			aim_uid = t.uid
			_refresh())
		tr.add_child(b)
	if not s.prone and not s.vehicle:
		var tw := HBoxContainer.new()
		tw.add_theme_constant_override("separation", 5)
		actions.add_child(tw)
		var l := _label("Torso:", 15)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tw.add_child(l)
		for t in [-1, 0, 1]:
			var b := Button.new()
			b.text = ["« links", "gerade", "rechts »"][t + 1]
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 42)
			b.add_theme_font_size_override("font_size", 16)
			var act: bool = s.twist == t
			_style_button(b, Color("584c30") if act else Color("35352a"), COL_ACCENT if act else COL_INFO, 3 if act else 2)
			b.pressed.connect(func():
				combat.set_twist(s, t)
				_prune_assign(s)
				_refresh())
			tw.add_child(b)
	var a := _aim()
	if a == null:
		return
	# Seit 3.10.0: gezielter Schuss auf einen wehrlosen Mech (abgeschaltet oder Pilot bewusstlos)
	if combat.can_aim(s, a):
		var cur: Dictionary = combat.aims.get(s.uid, {})
		var curz: String = String(cur.get("zone", "")) if int(cur.get("t", -1)) == a.uid else ""
		var need: int = Combat.AIM_NEED_SHARP if s.has_trait("scharfschuetze") else Combat.AIM_NEED
		var ac := _label("Gezielter Schuss auf %s (%s): Trifft eine Waffe, sitzt die Zone ab W20 %d, sonst normale Trefferzone. Kopf: Zuschlag statt Bonus. Raketen zielen nicht." % [
			a.label, "abgeschaltet" if a.shutdown else "Pilot bewusstlos", need], 14)
		ac.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ac.add_theme_color_override("font_color", COL_ACCENT)
		actions.add_child(ac)
		var ag := GridContainer.new()
		ag.name = "AimZones"
		ag.columns = 5
		ag.add_theme_constant_override("h_separation", 4)
		ag.add_theme_constant_override("v_separation", 4)
		actions.add_child(ag)
		var znames := {"": "Aus", "KO": "Kopf", "MT": "Torso M", "LT": "Torso L", "RT": "Torso R", "LA": "Arm L", "RA": "Arm R", "LB": "Bein L", "RB": "Bein R"}
		for z in [""] + Combat.AIM_ZONES:
			var zb := Button.new()
			zb.text = znames[z]
			zb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			zb.custom_minimum_size = Vector2(0, 40)
			zb.add_theme_font_size_override("font_size", 14)
			var on: bool = curz == z
			_style_button(zb, Color("3a1f1f") if on else Color("35352a"), COL_ACCENT if on else COL_INFO, 3 if on else 2)
			zb.pressed.connect(func():
				combat.set_aim(s, a.uid, z)
				_prune_assign(s)
				_refresh())
			ag.add_child(zb)
	# Wohin zeigen die Waffen gerade? Und welche Rolle hat das angezielte Ziel?
	var role := HBoxContainer.new()
	role.add_theme_constant_override("separation", 6)
	role.custom_minimum_size.y = 40
	actions.add_child(role)
	var prim := _primary_for_aim()
	var rl := _label("%s · %s" % [_unit_tag(a), "★ Hauptziel" if prim == a.uid else
		"Nebenziel (+%d)" % Defs.SECONDARY_MOD[0 if HexMap.in_arc(s.pos, s.torso_facing(), a.pos, "front") else 1]], 16)
	rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	role.add_child(rl)
	if prim != a.uid and assign.values().has(a.uid):
		var mk := Button.new()
		mk.text = "★ zum Hauptziel"
		mk.custom_minimum_size = Vector2(170, 40)
		mk.add_theme_font_size_override("font_size", 15)
		_style_button(mk, Color("403f30"), COL_ACCENT, 2)
		mk.pressed.connect(func():
			_make_primary(a.uid)
			_prune_assign(s)
			_refresh())
		role.add_child(mk)
	var opts := combat.weapon_options(s, a, _primary_for_aim())
	var grid := GridContainer.new()
	grid.columns = 2
	actions.add_child(grid)
	for o in opts:
		var r: Dictionary = o["r"]
		var key: String = o["key"]
		var on: bool = assign.has(key) and assign[key] == aim_uid
		var other: bool = assign.has(key) and assign[key] != aim_uid
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 16)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var where: String = o["zone"] + ("↩" if o["rear"] else "")
		var status: String = "W20 %s · %s" % [Defs.need_text(r["tn"]), Defs.chance_text(r["tn"])] if r["ok"] else r["why"]
		if Arsenal.BONUSES.has(o.id):
			status += " · " + Arsenal.bonus(o.id)
		if other:
			var ot := combat.unit(assign[key])
			status = "→ %s" % (_unit_tag(ot) if ot else "?")
		b.text = "%s %s · %s · %s Sch · %d H\n%s" % ["☑" if on else "☐", o["short"], where, o["dmg_text"], o["heat"], status]
		b.custom_minimum_size.y = 54
		b.icon = Rich.weapon_icon(o["id"]) if o.has("id") else null
		b.expand_icon = false
		b.add_theme_constant_override("icon_max_width", 26)
		b.clip_text = true
		var col := COL_ACCENT if on else (Color("8a7a3a") if other else (COL_INFO if r["ok"] else Color("756947")))
		_style_button(b, Color("2f3320") if on else Color("35352a"), col, 3 if on else 2)
		if not r["ok"] and not on and not other:
			b.modulate = Color(1, 1, 1, 0.45)
		b.pressed.connect(_on_weapon.bind(key, r["ok"], _order_context()))
		grid.add_child(b)
	if not _heat_preview.is_empty():
		var f := _heat_preview
		var hl := _label("Hitze %d · Erzeugung +%d (davon Waffen +%d) · Kühlung −%d → ≈ %d%s" % [
			s.heat, f.gen, f.planned, f.diss, f.next, Defs.heat_risk_text(f.next, s.total_ammo() > 0)], 15)
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hl.add_theme_color_override("font_color", Color("ffb347") if f.next >= 8 else Color("c8c8c8"))
		actions.add_child(hl)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	actions.add_child(row)
	var ball := Button.new()
	ball.text = "Alle möglichen"
	var bcalc := Button.new()
	bcalc.text = "Zielwert-Rechnung"
	for b in [ball, bcalc]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 50)
		b.add_theme_font_size_override("font_size", 16)
		_style_button(b, Color("403f30"), COL_INFO, 2)
		row.add_child(b)
	ball.pressed.connect(func():
		for o in combat.weapon_options(s, a, _primary_for_aim()):
			# Schüsse, die nur mit einer natürlichen 20 treffen, bleiben abgewählt (Hitze sparen)
			if o["r"]["ok"] and o["r"]["tn"] <= Defs.DIE and not assign.has(o["key"]):
				assign[o["key"]] = aim_uid
		_prune_assign(s)
		_refresh())
	bcalc.pressed.connect(func():
		var blocks: Array = ["%s → %s, %d Felder, Treffer von %s" % [s.label, a.label, HexMap.distance(s.pos, a.pos),
			HexMap.SIDE_NAMES[combat.side_of(s, a)]]]
		for o in combat.weapon_options(s, a, _primary_for_aim()):
			var wd: Dictionary = Defs.WEAPONS[o["id"]]
			blocks.append("%s (%s, Reichweite %d/%d/%d%s)\n%s" % [o["name"], Defs.ZONE_NAMES[o["zone"]], wd["range"][0],
				wd["range"][1], wd["range"][2], ", Minimum %d" % wd["min"] if wd.has("min") else "", combat.breakdown_text(o["r"])])
		_show_info("Zielwerte", "\n\n".join(blocks)))


## Ziel zum Hauptziel machen: seine Waffen kommen in der Zuweisung nach vorn
func _make_primary(uid: int) -> void:
	var first := {}
	var rest := {}
	for k in assign:
		if assign[k] == uid:
			first[k] = uid
		else:
			rest[k] = assign[k]
	assign = first
	assign.merge(rest)


## Hauptziel: das zuerst gewählte Ziel, auf das Waffen zeigen
func _primary() -> int:
	for k in assign:
		return assign[k]
	return -1


## Hauptziel, wenn auf das angezielte Ziel geschossen würde
func _primary_for_aim() -> int:
	var p := _primary()
	return aim_uid if p < 0 else p


func _on_weapon(key: String, ok: bool, context: Array) -> void:
	var s := _sel()
	if s == null or not _accept_choice(key, context):
		return
	if assign.has(key) and assign[key] == aim_uid:
		assign.erase(key)
	elif ok:
		assign[key] = aim_uid
	elif assign.has(key):
		assign.erase(key)
	_prune_assign(s)
	_finish_choice()


## Zuweisungen entfernen, die nach Drehung oder Zielwechsel nicht mehr möglich sind
func _prune_assign(s: Mech) -> void:
	for pass_i in 2:
		var primary := _primary()
		for k in assign.keys():
			var w := s.weapon_by_key(k)
			var t := combat.unit(assign[k])
			if w.is_empty() or t == null or not combat.attack_tn(s, t, w, primary)["ok"]:
				assign.erase(k)


# --- Nahkampf ---

func _build_physical_controls(s: Mech) -> void:
	var opts := combat.physical_options(s)
	actions.add_child(_caption("Tritt, Stoßen, Rammen oder Todessprung nur allein · zwei Faustschläge mit beiden Armen möglich"))
	for o in opts:
		var t := combat.unit(o["target"])
		var on: bool = phys_sel.has(o["key"])
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 54)
		b.add_theme_font_size_override("font_size", 16)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var name: String = String(o["parts"][0][0]).split(":")[0]
		var dmg := (" · %d Schaden" % o["damage"]) if o["damage"] > 0 else " · Ziel 1 Feld zurück"
		if o.has("self"):
			dmg += " (selbst %d)" % o["self"]
		b.text = "%s %s → %s%s · W20 %s · %s" % ["☑" if on else "☐", name, t.label, dmg, Defs.need_text(o["tn"]), Defs.chance_text(o["tn"])]
		b.clip_text = true
		_style_button(b, Color("2f3320") if on else Color("35352a"), COL_ACCENT if on else COL_INFO, 3 if on else 2)
		b.pressed.connect(_on_phys.bind(o, _order_context()))
		actions.add_child(b)
	var names := {"punch": "Faustschlag", "kick": "Tritt", "push": "Stoßen", "charge": "Rammen", "dfa": "Todessprung", "hatchet": "Beil", "all": "Nahkampf"}
	var blocked := combat.physical_blocked(s)
	if opts.is_empty() and blocked.is_empty():
		actions.add_child(_caption("Kein Gegner im Nachbarfeld."))
	for o in blocked:
		var t := combat.unit(o["target"])
		var nm: String = names[o["kind"]]
		if o["kind"] in ["punch", "hatchet"]:
			nm += " links" if o["limb"] == "LA" else " rechts"
		var l := _label("✗ %s → %s: %s" % [nm, t.label, o["why"]], 15)
		l.add_theme_color_override("font_color", Color("8a96a3"))
		actions.add_child(l)


func _on_phys(o: Dictionary, context: Array) -> void:
	var key: String = o["key"]
	if not _accept_choice(key, context):
		return
	if phys_sel.has(key):
		phys_sel.erase(key)
	else:
		var s := _sel()
		var by_key := {}
		for x in combat.physical_options(s):
			by_key[x["key"]] = x
		if not o["kind"] in ["punch", "hatchet"]:
			phys_sel = [key]
		else:
			var keep: Array = []
			for k in phys_sel:
				var x: Dictionary = by_key.get(k, {})
				if not x.is_empty() and x["kind"] in ["punch", "hatchet"] and x["limb"] != o["limb"]:
					keep.append(k)
			keep.append(key)
			phys_sel = keep
	_finish_choice()


# --- Hauptknopf ---

func _update_main_button() -> void:
	var s := _sel()
	var txt := "Warten …"
	var enabled := false
	var col := Color("2d6a4f")
	if hex_view.anim_playing:
		txt = "Ablauf läuft …"
	elif combat.is_over():
		txt = "Ergebnis / Neues Gefecht"
		enabled = true
	elif s != null and _is_pending(s):
		match combat.phase:
			Combat.Phase.MOVEMENT:
				if move_mode == M.STAND:
					txt = "Liegen bleiben" if s.prone else "Stehen bleiben"
					enabled = true
				elif move_mode >= 0 and sel_hex.x >= 0 and sel_facing >= 0:
					txt = "%s ausführen" % Defs.MOVE_NAMES[move_mode]
					enabled = true
				else:
					txt = "Ziel wählen"
			Combat.Phase.WEAPONS:
				enabled = true
				if assign.is_empty():
					txt = "Nicht schießen"
					col = Color("4a3a1d")
				else:
					txt = "Feuer erklären (%d %s)" % [assign.size(), "Waffe" if assign.size() == 1 else "Waffen"]
			Combat.Phase.PHYSICAL:
				txt = "Nahkampf erklären" if not phys_sel.is_empty() else "Kein Nahkampf"
				enabled = true
				if phys_sel.is_empty():
					col = Color("4a3a1d")
	elif not combat.pending_human_units().is_empty():
		txt = "Eigene Einheit wählen"
	btn_main.text = txt
	btn_main.disabled = not enabled
	_style_button(btn_main, col if enabled else Color("1c2228"), Color("52b788") if enabled else Color("756947"), 2)


# Der Knopf bleibt beim Wechsel der Einheit bestehen. Ein Druck gehört immer
# zum Zustand beim Aufsetzen des Fingers, auch wenn die Berechnung länger dauert.
func _order_context() -> Array:
	if combat == null:
		return []
	return [combat, combat.turn, combat.phase, sel_uid, aim_uid, combat.move_slot,
		move_mode, sel_hex, sel_facing, assign.duplicate(), phys_sel.duplicate()]


func _input(event: InputEvent) -> void:
	if hex_view != null and hex_view.anim_playing and not menu_layer.visible:
		if event is InputEventScreenTouch or event is InputEventMouseButton:
			if event.pressed and hex_view.get_global_rect().has_point(event.position):
				hex_view.stop_anim()
		get_viewport().set_input_as_handled()
		return
	if combat == null or menu_layer.visible or Time.get_ticks_msec() >= _order_until:
		return
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and event.pressed:
		get_viewport().set_input_as_handled()


func _accept_choice(key: String, context: Array) -> bool:
	var now := Time.get_ticks_msec()
	if _order_busy or now < _order_until or context != _order_context() or not _is_pending(_sel()):
		return false
	if key == _last_choice and now < _choice_until:
		return false
	_last_choice = key
	_choice_start = now
	return true


func _finish_choice() -> void:
	_refresh()
	var now := Time.get_ticks_msec()
	_choice_until = now + 160
	# Bei einer stockenden Anzeige können bereits weitere Berührungen in der
	# Warteschlange liegen. Schnelle, verschiedene Waffentipps normal zulassen.
	if now - _choice_start >= 100:
		_order_until = now + 160


func _on_main() -> void:
	var start := _pressed_order
	_pressed_order = []
	if combat == null or btn_main.disabled or _order_busy or Time.get_ticks_msec() < _order_until:
		return
	if start != _order_context() or overlay.visible or tip_layer.visible:
		return
	if combat.is_over():
		_show_end()
		return
	_order_busy = true
	_perform_order()
	_order_busy = false
	_after_action()
	# Erst nach KI, Neuzeichnen und Speichern beginnt die Sperrzeit.
	_order_until = Time.get_ticks_msec() + 320


func _perform_order() -> void:
	var s := _sel()
	if s == null or not _is_pending(s):
		return
	match combat.phase:
		Combat.Phase.MOVEMENT:
			if move_mode == M.STAND:
				_undo_mark(s)
				combat.do_move(s, M.STAND)
			elif move_mode >= 0 and sel_hex.x >= 0 and sel_facing >= 0:
				_undo_mark(s)
				combat.do_move(s, move_mode, sel_hex, sel_facing)
			else:
				return
		Combat.Phase.WEAPONS:
			var err := combat.declare_attacks(s, _primary(), assign.duplicate())
			if err != "":
				_show_info("Nicht möglich", err)
				return
		Combat.Phase.PHYSICAL:
			var err := combat.declare_physical(s, phys_sel.duplicate())
			if err != "":
				_show_info("Nicht möglich", err)
				return


# =====================================================================
# Karte antippen
# =====================================================================

func _on_hex(p: Vector2i) -> void:
	if combat == null:
		return
	RunLog.line("▶ Feld %02d%02d angetippt" % [p.x + 1, p.y + 1])
	var s := _sel()
	if combat.phase == Combat.Phase.MOVEMENT and s != null and move_mode > M.STAND and _has_any_facing(p):
		sel_hex = p
		sel_facing = _suggest_facing(s, p)
		_refresh()
		return
	var u := combat.unit_at(p)
	if u != null:
		if combat.phase == Combat.Phase.WEAPONS and s != null and _is_pending(s) and u.team != s.team:
			aim_uid = u.uid
		elif combat.phase == Combat.Phase.MOVEMENT and s != null and u.team != s.team and move_opts.is_empty():
			_reach_uid = -1 if _reach_uid == u.uid else u.uid
		elif u != s and _is_pending(u):
			_select_unit(u)
		else:
			_show_details(u)
			return
		_refresh()
		return
	lbl_sub.visible = true
	lbl_sub.text = "Feld %02d%02d: %s" % [p.x + 1, p.y + 1, combat.map.describe(p)]


func _has_any_facing(p: Vector2i) -> bool:
	for f in 6:
		if move_opts.has(Vector3i(p.x, p.y, f)):
			return true
	return false


## Vorschlag: Richtung zum nächsten Gegner, sonst die mit den meisten betretenen Feldern
func _suggest_facing(s: Mech, p: Vector2i) -> int:
	var nearest: Mech = null
	var nd := 999
	for e in combat.enemies_of(s):
		var d := HexMap.distance(p, (e as Mech).pos)
		if d < nd:
			nd = d
			nearest = e
	if nearest != null:
		var f := HexMap.dir_towards(p, nearest.pos)
		if move_opts.has(Vector3i(p.x, p.y, f)):
			return f
	var best := -1
	var best_f := -1
	for f in 6:
		var k := Vector3i(p.x, p.y, f)
		if move_opts.has(k) and move_opts[k]["steps"] > best:
			best = move_opts[k]["steps"]
			best_f = f
	return best_f


# =====================================================================
# Overlays
# =====================================================================

func _open_overlay() -> VBoxContainer:
	_clear(overlay)
	overlay.visible = true
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(660, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("29291f")
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(16)
	sb.border_color = Color("82734b")
	sb.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)
	return vb


func _close_overlay() -> void:
	if overlay == null:
		return
	overlay.visible = false
	_clear(overlay)
	if combat != null and combat.hold_for_report:
		combat.release_hold()
		_after_action.call_deferred()


func _ok_button(vb: VBoxContainer, text := "OK", back := Callable()) -> void:
	var ok := Button.new()
	ok.text = text
	ok.custom_minimum_size = Vector2(0, 62)
	_style_button(ok, Color("403f30"), COL_INFO, 2)
	ok.pressed.connect(back if back.is_valid() else _close_overlay)
	vb.add_child(ok)


func _show_info(title: String, text: String) -> void:
	_show_text(title, text.split("\n"), false)


## Text in einem scrollbaren Fenster. follow_end: ans Ende scrollen (Protokoll).
## Bericht seitenweise: eine Seite je Einheit in der Reihenfolge ihrer Aktivierung, zuletzt Allgemeines
func _show_report(pages: Array, idx: int) -> void:
	if pages.is_empty():
		return
	if tutorial != null:
		tutorial.step("report")
	idx = clampi(idx, 0, pages.size() - 1)
	var pg: Dictionary = pages[idx]
	var vb := _open_overlay()
	var head := HBoxContainer.new()
	vb.add_child(head)
	var t := _label("Bericht · %s" % pg["title"], 22)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_color_override("font_color", COL_ACCENT if pg["team"] < 0 else Defs.TEAM_COLORS[pg["team"]].lightened(0.35))
	head.add_child(t)
	var n := _label("%d/%d" % [idx + 1, pages.size()], 18)
	n.add_theme_color_override("font_color", Color("b9b598"))
	head.add_child(n)
	var lines: Array = pg["lines"]
	var rt := RichTextLabel.new()
	_rich_setup(rt, 17)
	rt.custom_minimum_size = Vector2(628, 0)
	rt.text = Rich.fmt("\n".join(lines))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(628, mini(820, 26 * lines.size() + 30))
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.add_child(rt)
	vb.add_child(sc)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	vb.add_child(row)
	var prev := Button.new()
	prev.text = "‹ Zurück"
	prev.disabled = idx == 0
	var close := Button.new()
	close.text = "Schließen"
	var last := idx == pages.size() - 1
	var next := Button.new()
	next.text = "OK" if last else "Weiter ›"
	for b in [prev, close, next]:
		b.custom_minimum_size = Vector2(0, 62)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(b, Color("403f30"), COL_INFO if not b.disabled else Color("756947"), 2)
		row.add_child(b)
	_style_button(next, Color("2d6a4f"), Color("52b788"), 2)
	prev.pressed.connect(func(): _show_report(pages, idx - 1))
	close.pressed.connect(_close_overlay)
	next.pressed.connect(func():
		if last:
			_close_overlay()
		else:
			_show_report(pages, idx + 1))


## Rückzug: welches Team zieht sich zurück (gegen die KI das eigene, bei zwei Spielern das am Zug)
func _retreat_team() -> int:
	if combat.human[0] != combat.human[1]:
		return 0 if combat.human[0] else 1
	var s := _sel()
	if s != null:
		return s.team
	var pending := combat.pending_human_units()
	return (pending[0] as Mech).team if not pending.is_empty() else 0


func _on_retreat() -> void:
	if combat == null or combat.is_over():
		return
	var team := _retreat_team()
	var err := combat.retreat_check(team)
	# Seit 3.4.0: Notausstieg für den gewählten Mech
	var em := _sel()
	var eject_err := "Kein Mech gewählt."
	if em != null and em.team == team and not em.vehicle and not em.infantry:
		eject_err = combat.eject_check(em)
	if err != "" and eject_err != "":
		_show_info("Kein Rückzug", err + ("\n\nNotausstieg: " + eject_err if em != null and em.eject_reason() != "" else ""))
		return
	var vb := _open_overlay()
	var t := _label("Rückzug?" if err == "" else "Notausstieg?", 26)
	t.add_theme_color_override("font_color", Color("e05a4f"))
	vb.add_child(t)
	var txt := "Das Gefecht gilt als verloren."
	if career_mode:
		txt = "Keine Belohnung, keine Bergung. Mech und Pilot behalten ihren Schaden. Die Begegnung zählt für die nächste Rate."
		if career_ui.career.act == 3:
			txt = "Pflichtauftrag abgebrochen. Du verlierst den Sold und die Bergung dieses Einsatzes, Ruf und die Vertragsprämie."
		if not career_ui.career.cfg["retreat"]:
			txt += " Der Rückzug beendet diese Karriere."
	var l := _label("%s bricht den Kampf ab. %s" % [combat.team_names[team], txt], 19)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(628, 0)
	vb.add_child(l)
	var go := Button.new()
	go.text = "Rückzug antreten"
	go.custom_minimum_size = Vector2(0, 62)
	_style_button(go, Color("3a2a2a"), Color("e05a4f"), 2)
	go.pressed.connect(func():
		_close_overlay()
		combat.retreat(team)
		_after_action())
	vb.add_child(go)
	if err != "":
		l.text = err
		go.visible = false
	if eject_err == "":
		var el := _label("Notausstieg %s (%s): Der Schleudersitz rettet den Piloten (Pilotenprobe, sonst 1 Treffer). Der Mech scheidet aus und bleibt stehen. Gewinnt deine Seite, wird er geborgen, sonst plündern ihn die Gegner.%s" % [
			em.label, em.eject_reason(), " Verlierst du danach, zählt es in der Karriere wie ein Rückzug." if career_mode and combat.boss_uid < 0 else ""], 17)
		el.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		el.custom_minimum_size = Vector2(628, 0)
		vb.add_child(el)
		var ej := Button.new()
		ej.text = "Aussteigen: %s" % em.label
		ej.custom_minimum_size = Vector2(0, 62)
		_style_button(ej, Color("3a2a2a"), Color("e0a04f"), 2)
		ej.pressed.connect(func():
			_close_overlay()
			combat.eject(em)
			_after_action())
		vb.add_child(ej)
	_ok_button(vb, "Weiterkämpfen")


func _show_text(title: String, lines: Array, follow_end: bool, weapon_names := false) -> void:
	if not follow_end:
		RunLog.line("✉ %s: %s" % [title, "\n".join(lines)])
	var vb := _open_overlay()
	var t := _label(title, 22)
	t.add_theme_color_override("font_color", COL_ACCENT)
	vb.add_child(t)
	var rt := RichTextLabel.new()
	_rich_setup(rt, 17)
	rt.custom_minimum_size = Vector2(628, 0)
	rt.text = Rich.fmt("\n".join(lines), true, weapon_names)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(628, mini(960, 26 * lines.size() + 30))
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.add_child(rt)
	vb.add_child(sc)
	_ok_button(vb)
	if follow_end:
		await get_tree().process_frame
		sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)


func _show_end() -> void:
	_flush_combat_log()
	RunLog.line("=== GEFECHT ENDE: %s ===" % combat.result_text)
	if career_mode:
		_show_career_end()
		return
	var vb := _open_overlay()
	var won: int = combat.result
	var title := "UNENTSCHIEDEN" if won < 0 else "SIEG FÜR %s" % combat.team_names[won].to_upper()
	if combat.stalemate:
		title = "ABGEBROCHEN"
	elif combat.retreated >= 0:
		title = "RÜCKZUG"
	var t := _label(title, 36)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", COL_ACCENT if won < 0 else Defs.TEAM_COLORS[won].lightened(0.2))
	vb.add_child(t)
	var r := _label(combat.result_text, 20)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(r)
	var lines: Array = []
	for u in combat.units:
		var m: Mech = u
		var st := m.out_reason() if m.is_out() else "einsatzbereit"
		lines.append("%s: %s · Pilot %d/6" % [m.label, st, m.injuries])
	var l := _label("\n".join(lines), 17)
	vb.add_child(l)
	var again := Button.new()
	again.text = "Revanche (gleiche Aufstellung)"
	again.custom_minimum_size = Vector2(0, 64)
	_style_button(again, Color("2d6a4f"), Color("52b788"), 2)
	again.pressed.connect(_new_combat)
	vb.add_child(again)
	var menu := Button.new()
	menu.text = "Aufstellung ändern"
	menu.custom_minimum_size = Vector2(0, 64)
	_style_button(menu, Color("403f30"), Color("52b788"), 2)
	menu.pressed.connect(_show_menu)
	vb.add_child(menu)
	var title_btn := Button.new()
	title_btn.text = "Hauptmenü"
	title_btn.custom_minimum_size = Vector2(0, 64)
	_style_button(title_btn, Color("403f30"), Color("756947"), 2)
	title_btn.pressed.connect(_show_title)
	vb.add_child(title_btn)
	_ok_button(vb, "Schlachtfeld ansehen")


func _show_career_end() -> void:
	var vb := _open_overlay()
	var won: bool = combat.result == 0
	var t := _label("SIEG" if won else ("RÜCKZUG" if combat.retreated == 0 else "NIEDERLAGE"), 40)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", COL_ACCENT if won else Color("e05a4f"))
	vb.add_child(t)
	var r := _label(combat.result_text, 20)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(r)
	var go := Button.new()
	go.text = "Weiter zur Bergung" if won else "Weiter"
	go.custom_minimum_size = Vector2(0, 68)
	_style_button(go, Color("2d6a4f"), Color("52b788"), 2)
	go.pressed.connect(func():
		career_mode = false
		career_ui.after_fight(combat))
	vb.add_child(go)
	_ok_button(vb, "Schlachtfeld ansehen")


# =====================================================================
# Aktionskarten
# =====================================================================

func _init_banner() -> void:
	if combat == null or combat.is_over() or combat.turn < 1:
		return
	var order: Array = combat.turn_order.map(func(id): return _unit_tag(combat.unit(id)))
	if not order.is_empty():
		var lines := ["RUNDE %d" % combat.turn]
		var per_line := ceili(order.size() / 2.0) if order.size() > 4 else order.size()
		for i in range(0, order.size(), per_line):
			lines.append(" → ".join(order.slice(i, i + per_line)))
		hex_view.show_banner(lines, COL_ACCENT)


## Teamnummer und Modell einer Einheit für Leisten
func _unit_tag(m: Mech) -> String:
	return m.label.get_slice(" ", 0) + " " + m.model_code()


func _show_initiative() -> void:
	var lines := ["✓ erledigt · H Hitze · ! Ausfall · × ausgeschaltet"]
	if combat.turn_order.is_empty():
		lines.append("Alte Runde mit Seiteninitiative. Ab der nächsten Runde würfelt jede Einheit einzeln.")
		lines.append(combat.initiative_text())
	else:
		lines.append_array(["W20 + Bonus je Einheit. Niedrige Werte handeln zuerst.",
			"Bei Gleichstand entscheidet das Los.", "Gilt für Bewegung, Waffen und Nahkampf."])
		for uid in combat.turn_order:
			lines.append(combat.initiative_line(combat.unit(uid)))
	_show_text("Initiative", lines, false)


func _build_init_strip() -> void:
	_clear(init_strip)
	var dice := Button.new()
	dice.text = "W20"
	dice.custom_minimum_size = Vector2(68, 56)
	dice.add_theme_font_size_override("font_size", 17)
	_style_button(dice, Color("403f30"), COL_INFO, 2)
	dice.pressed.connect(_show_initiative)
	init_strip.add_child(dice)
	if combat.env != "normal":
		var weather := Button.new()
		weather.icon = Rich.env_icon(combat.env)
		weather.expand_icon = true
		weather.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		weather.custom_minimum_size.x = 58
		_style_button(weather, Color("20262a"), COL_INFO, 2)
		weather.pressed.connect(func(): _show_tip(Defs.ENV[combat.env]["name"], Defs.env_text(combat.env)))
		init_strip.add_child(weather)
	var ids := combat.turn_order.duplicate()
	for unit in combat.units:
		if not ids.has(unit.uid) and (combat.turn_order.is_empty() or not unit.is_out()):
			ids.append(unit.uid)
	var pending := combat.pending_human_units()
	for uid in ids:
		var m := combat.unit(uid)
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.add_theme_font_size_override("font_size", 16)
		var col: Color = Defs.TEAM_COLORS[m.team]
		var active := pending.has(m)
		var done := m.has_moved if combat.phase == Combat.Phase.MOVEMENT else m.declared
		var mark := "› " if active else ("✓ " if done else "")
		var value := str(combat.unit_rolls.get(uid, {}).get("total", "–"))
		var state := "H%d" % m.heat if not m.vehicle else ("%d" % m.troopers() if m.infantry else "Fzg")
		if m.is_out():
			state = "×"
		elif m.shutdown or m.unconscious:
			state = "!"
		elif m.prone:
			state = "liegt"
		b.text = "%s%s\n%s\n%s · %s" % [mark, m.label.get_slice(" ", 0), m.model_code(), value, state]
		b.add_theme_font_size_override("font_size", 13 if ids.size() >= 7 else 15)
		b.add_theme_constant_override("line_spacing", 0)
		_style_button(b, col.darkened(0.7 if done or m.is_out() else 0.45), COL_ACCENT if active else col, 3 if active else 1)
		b.pressed.connect(func():
			if active and m != _sel():
				_select_unit(m)
				_refresh()
			else:
				_show_details(m))
		init_strip.add_child(b)
		var mini := ids.size() <= 4 and not m.infantry
		for style in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			var plate := b.get_theme_stylebox(style) as StyleBoxFlat
			plate.content_margin_left = 2
			plate.content_margin_right = 40 if mini else 2
			plate.content_margin_top = 2
			plate.content_margin_bottom = 2
		if mini:
			var zones := MechView.new()
			zones.mini = true
			zones.mech = m
			zones.anchor_left = 1.0
			zones.anchor_right = 1.0
			zones.anchor_bottom = 1.0
			zones.offset_left = -40
			zones.offset_right = -5
			zones.offset_top = 9
			zones.offset_bottom = -9
			b.add_child(zones)


## Kartenleiste über dem Hauptknopf: die Handkarten der Lanze.
## Seit 3.12.0: jeder eigene Mech kann die Karte der Runde spielen; gespielt wird für die gewählte Einheit.
func _card_unit() -> Mech:
	var holder: Mech = combat.unit(combat.decks.keys()[0])
	var s := _sel()
	if s != null and not s.is_out() and combat.deck_of(s) != null and combat.human[s.team]:
		return s
	var c := combat.unit(card_uid) if card_uid >= 0 else null
	if c != null and not c.is_out() and combat.deck_of(c) != null:
		return c
	if holder == null or not holder.is_out():
		return holder
	for u in combat.team_units(holder.team, true):
		return u
	return null


func _build_cards() -> void:
	_clear(card_bar)
	card_bar.visible = combat != null and not combat.decks.is_empty()
	if not card_bar.visible:
		return
	var m: Mech = _card_unit()
	var d := combat.deck_of(m)
	if d == null:
		card_bar.visible = false
		return
	card_uid = m.uid
	var who := _caption(_unit_tag(m).replace(" ", "\n"))
	who.add_theme_font_size_override("font_size", 14)
	who.autowrap_mode = TextServer.AUTOWRAP_OFF
	who.custom_minimum_size = Vector2(46, 0)
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	who.add_theme_color_override("font_color", Defs.TEAM_COLORS[m.team])
	card_bar.add_child(who)
	if d.hand.is_empty():
		# Bei automatischem Umbruch konnte das HBox-Label auf einen Buchstaben schrumpfen.
		var state := "Karte gespielt" if d.played else "Hand leer"
		var shot := combat.card_shot_text(m)
		var empty := _caption("%s · Stapel %d · Ablage %d" % [shot if shot != "" else state, d.draw_pile.size(), d.discard.size()])
		empty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty.autowrap_mode = TextServer.AUTOWRAP_OFF
		empty.clip_text = true
		empty.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty.custom_minimum_size.y = 58
		card_bar.add_child(empty)
		return
	for i in d.hand.size():
		var id: String = d.hand[i]
		var b := Button.new()
		b.text = Cards.card_name(id) + (" ⏸" if d.hold == id else "")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 58)
		b.add_theme_font_size_override("font_size", 18)
		b.clip_text = true
		b.disabled = hex_view.anim_playing
		var ok := combat.card_check(m, i) == ""
		if ok:
			combat.card_available(m, i)
		if Cards.is_burden(id):
			_style_button(b, Color("3a2a2a"), Color("8a5a5a"), 2)
		elif ok:
			_style_button(b, Color("3a3214"), COL_ACCENT, 3)
		else:
			_style_button(b, Color("29291f"), Color("82734b"), 2)
		b.pressed.connect(func(): _show_card(m, i))
		card_bar.add_child(b)
	if d.played:
		var info := _caption("Karte gespielt")
		var st := combat.card_shot_text(m)
		if st != "":
			info.text = st
		info.custom_minimum_size = Vector2(160, 0)
		info.max_lines_visible = 2
		info.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		card_bar.add_child(info)


func _show_card(m: Mech, index: int) -> void:
	var d := combat.deck_of(m)
	if d == null or index >= d.hand.size():
		return
	var id: String = d.hand[index]
	var vb := _open_overlay()
	var t := _label(Cards.card_name(id), 26)
	t.add_theme_color_override("font_color", COL_ACCENT)
	vb.add_child(t)
	var l := _rich(Cards.text(id, m.tactics), 19)
	l.custom_minimum_size = Vector2(620, 0)
	vb.add_child(l)
	# Taktik 4: Karte für die nächste Runde halten
	if m.tactics >= Cards.TACTICS_HOLD and not Cards.is_burden(id):
		var held: bool = d.hold == id
		var hb := Button.new()
		hb.text = "Nicht mehr halten" if held else "Für die nächste Runde halten (Taktik %d)" % m.tactics
		hb.custom_minimum_size = Vector2(0, 52)
		_style_button(hb, Color("584c30"), COL_INFO, 2)
		hb.pressed.connect(func():
			d.hold = "" if held else id
			combat.hold_by = -1 if held else m.uid
			_close_overlay()
			_build_cards())
		vb.add_child(hb)
	var why := combat.card_check(m, index)
	if why == "" and id == "full_throttle" and combat.move_options(m, M.RUN).is_empty():
		why = "Wirkt nur beim Laufen, und Laufen ist gerade nicht möglich."
	elif why == "" and id == "full_throttle":
		vb.add_child(_caption("Wirkt nur beim Laufen. Beim Spielen wird Laufen gewählt."))
	if why != "":
		vb.add_child(_caption(why))
	else:
		var play := Button.new()
		play.text = "Spielen"
		play.custom_minimum_size = Vector2(0, 64)
		_style_button(play, Color("2d6a4f"), Color("52b788"), 2)
		play.pressed.connect(func():
			_close_overlay()
			var err := combat.play_card(m, index)
			if err != "":
				_show_info("Nicht möglich", err)
				return
			if combat.phase == Combat.Phase.MOVEMENT and _is_pending(m):
				# Seit 3.0.2: Bewegungsart und Zielfeld bleiben erhalten
				var keep_mode := move_mode
				var keep_hex := sel_hex
				var keep_facing := sel_facing
				_select_unit(m)
				# Vollgas wirkt nur beim Laufen: Laufen gleich vorwählen
				if id == "full_throttle" and not m.infantry and not combat.move_options(m, M.RUN).is_empty():
					keep_mode = M.RUN
				if keep_mode >= 0:
					_on_move_mode(keep_mode)
					if keep_mode != M.STAND and keep_hex.x >= 0:
						var still := false
						for k in move_opts:
							if k.x == keep_hex.x and k.y == keep_hex.y:
								still = true
						if still:
							sel_hex = keep_hex
							if move_opts.has(Vector3i(keep_hex.x, keep_hex.y, keep_facing)):
								sel_facing = keep_facing
			_after_action()
			if combat.last_card_info != "":
				_show_info(Cards.card_name(id), combat.last_card_info))
		vb.add_child(play)
	_ok_button(vb, "Zurück")


# =====================================================================
# Hilfen
# =====================================================================

## Abschnitt mit farbigem Rahmen und Titelleiste. Gibt {panel, body, name} zurück.
func _section(parent: Control, title: String, col: Color) -> Dictionary:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(Color("28281f"), col))
	if parent != null:
		parent.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	panel.add_child(vb)
	var head := HBoxContainer.new()
	vb.add_child(head)
	var tag := Label.new()
	tag.text = " " + title + " "
	tag.add_theme_font_size_override("font_size", 17)
	tag.add_theme_color_override("font_color", Color("12130f"))
	var tag_bg := StyleBoxFlat.new()
	tag_bg.bg_color = col
	tag_bg.set_corner_radius_all(4)
	tag_bg.set_content_margin_all(2)
	tag.add_theme_stylebox_override("normal", tag_bg)
	head.add_child(tag)
	var name_l := _label("", 17)
	name_l.add_theme_color_override("font_color", col.lightened(0.3))
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.add_child(name_l)
	return {"panel": panel, "body": vb, "name": name_l}


func _caption(text: String) -> Label:
	var l := _label(text, 15)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", Color("b9b598"))
	return l


func _panel_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(6)
	return sb


## Formatierter Text (Waffensymbole, Fachbegriffe zum Antippen)
func _rich(text: String, size := 18, terms := true) -> RichTextLabel:
	var rt := RichTextLabel.new()
	_rich_setup(rt, size)
	rt.text = Rich.fmt(text, terms)
	return rt


func _rich_setup(rt: RichTextLabel, size: int) -> void:
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rt.add_theme_font_size_override("normal_font_size", size)
	rt.add_theme_font_size_override("bold_font_size", size)
	rt.add_theme_color_override("default_color", Color("e6e6e6"))
	rt.meta_underlined = false
	rt.meta_clicked.connect(_on_meta)


## Angetippter Eintrag in einem formatierten Text
func _on_meta(meta) -> void:
	var info := Rich.meta_info(str(meta))
	if info[0] != "":
		_show_tip(info[0], info[1])


## Kurze Erklärung über allem; antippen schließt
func _show_tip(title: String, text: String) -> void:
	RunLog.line("ℹ %s" % title)
	_clear(tip_layer)
	tip_layer.visible = true
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed or ev is InputEventScreenTouch and ev.pressed:
			tip_layer.visible = false
			_clear(tip_layer))
	tip_layer.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tip_layer.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	panel.add_theme_stylebox_override("panel", _panel_style(Color("1d2a38"), COL_INFO))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(vb)
	var t := _label(title, 22)
	t.add_theme_color_override("font_color", COL_ACCENT)
	vb.add_child(t)
	var body := _label(text, 18)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(528, 0)
	vb.add_child(body)
	var hint := _caption("Antippen zum Schließen")
	vb.add_child(hint)


# =====================================================================
# Durchlauf-Protokoll (seit 1.4.2)
# =====================================================================

## Jeder Knopf, der in den Baum kommt, meldet sein Drücken ins Protokoll
func _on_node_added(n: Node) -> void:
	if n is ScrollContainer or n is RichTextLabel:
		_setup_scroll.call_deferred(n)
	if n is BaseButton and not n.has_meta("run_log"):
		n.set_meta("run_log", true)
		_hook_button.call_deferred(n)


func _setup_scroll(n: Node) -> void:
	if touch_scroll != null:
		touch_scroll.setup(n)


## Erst am Ende des Frames, wenn alle Verbindungen stehen: die Protokollzeile kommt vor alle anderen,
## damit „▶ Knopf“ vor dem steht, was der Knopf auslöst
func _hook_button(b) -> void:
	if not is_instance_valid(b):
		return
	var old: Array = b.pressed.get_connections()
	for c in old:
		b.pressed.disconnect(c["callable"])
	b.pressed.connect(func(): RunLog.line("▶ " + _button_name(b)))
	for c in old:
		b.pressed.connect(c["callable"], c["flags"])


func _button_name(b: BaseButton) -> String:
	var t := ""
	if b is Button:
		t = (b as Button).text.strip_edges().replace("\n", " / ")
	if t == "":
		t = b.tooltip_text if b.tooltip_text != "" else "(Knopf ohne Text: %s)" % b.name
	return t + (" [gesperrt]" if b.disabled else "")


func _flush_combat_log() -> void:
	if combat == null or _log_hold or _log_sent >= combat.log_lines.size():
		return
	RunLog.add_lines(combat.log_lines.slice(_log_sent), "│ ")
	_log_sent = combat.log_lines.size()


## Liste der Protokolle mit Speichern (Download-Ordner) und Kopieren (Zwischenablage)
func _show_logs() -> void:
	var root := _menu_page()
	var title := _label("PROTOKOLLE", 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", COL_ACCENT)
	root.add_child(title)
	var info := _caption("Jeder Durchlauf wird mitgeschrieben (abschaltbar in den Einstellungen). „Speichern“ legt eine Textdatei in den Download-Ordner, „Kopieren“ legt den Text in die Zwischenablage (bei langen Protokollen nur das Ende). Die letzten %d bleiben erhalten." % RunLog.KEEP)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(info)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(sc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	sc.add_child(vb)
	var all := RunLog.list()
	if all.is_empty():
		vb.add_child(_caption("Noch keine Protokolle."))
	for e in all:
		var sec := _section(vb, RunLog.label(e["name"]), COL_INFO)
		var cur: bool = e["path"] == RunLog.path
		sec["body"].add_child(_caption("%d KB%s" % [maxi(1, int(e["size"] / 1024.0)), " · läuft gerade" if cur else ""]))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		sec["body"].add_child(row)
		for spec in [["Speichern", 0], ["Kopieren", 1], ["Ende ansehen", 2]]:
			var b := Button.new()
			b.text = spec[0]
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 56)
			b.add_theme_font_size_override("font_size", 18)
			_style_button(b, Color("1f3346"), COL_INFO, 2)
			var p: String = e["path"]
			var what: int = spec[1]
			b.pressed.connect(func(): _log_action(p, what))
			row.add_child(b)
	var back := Button.new()
	back.text = "Zurück"
	back.custom_minimum_size = Vector2(0, 70)
	back.add_theme_font_size_override("font_size", 24)
	_style_button(back, Color("403f30"), Color("52b788"), 2)
	back.pressed.connect(_show_title)
	root.add_child(back)


## 0 = in den Download-Ordner speichern, 1 = in die Zwischenablage, 2 = Ende im Fenster zeigen
func _log_action(p: String, what: int) -> void:
	match what:
		0:
			# Seit 2.0.1: Ort im Dateidialog des Systems wählen; ohne Dialog in den Download-Ordner
			if DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
				var err := DisplayServer.file_dialog_show("Protokoll speichern", OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS),
					RunLog.export_name(p), false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, PackedStringArray(["*.txt;Text;text/plain"]),
					func(ok: bool, paths: PackedStringArray, _filter: int): _log_saved.call_deferred(p, ok, paths))
				if err == OK:
					return
			_log_saved(p, true, PackedStringArray())
		1:
			DisplayServer.clipboard_set(RunLog.tail(p, 150000))
			_show_tip("Protokoll", "In der Zwischenablage. Lange Protokolle sind gekürzt; vollständig über „Speichern“.")
		_:
			var lines := RunLog.read(p).split("\n")
			_show_text_raw(p.get_file(), lines.slice(maxi(0, lines.size() - 200)))


## Ergebnis des Speicherdialogs; ohne gewählten Pfad wird in den Download-Ordner gespeichert
func _log_saved(p: String, ok: bool, paths: PackedStringArray) -> void:
	if not ok:
		return
	var dest := ""
	if not paths.is_empty() and RunLog.write_to(p, paths[0]):
		dest = paths[0]
		if dest.begins_with("content://"):
			dest = RunLog.export_name(p)
	else:
		dest = RunLog.export_file(p)
		if dest != "" and not paths.is_empty():
			dest += "\n(Am gewählten Ort ging es nicht, deshalb im Download-Ordner.)"
	_show_tip("Protokoll", ("Gespeichert: " + dest) if dest != "" else "Speichern ging nicht. Nimm „Kopieren“ und füge den Text z. B. in eine Mail oder Notiz ein.")


## Rohtext ohne Formatierung und ohne Protokollzeile (sonst schriebe das Ansehen ins Protokoll)
func _show_text_raw(title: String, lines: Array) -> void:
	var vb := _open_overlay()
	var t := _label(title, 20)
	t.add_theme_color_override("font_color", COL_ACCENT)
	vb.add_child(t)
	var l := _label("\n".join(lines), 14)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(628, 0)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(628, 960)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.add_child(l)
	vb.add_child(sc)
	_ok_button(vb)
	await get_tree().process_frame
	sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)


func _label(text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	return l


func _clear(node: Node) -> void:
	for ch in node.get_children():
		node.remove_child(ch)
		ch.queue_free()


func _style_button(b: Button, bg: Color, border: Color, width: int) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(3)
	sb.corner_radius_top_right = 12
	sb.set_content_margin_all(6)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var plate := sb.duplicate() as StyleBoxFlat
		if state.begins_with("hover"):
			plate.bg_color = bg.lightened(0.08)
		if state.ends_with("pressed"):
			plate.bg_color = bg.darkened(0.22)
		b.add_theme_stylebox_override(state, plate)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.8))
