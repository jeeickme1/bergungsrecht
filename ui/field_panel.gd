extends Control
## Daten und Aktionen liefert die Karriere. Keine Spielstände im Panel ändern.
signal chosen(index: int)

const INK = Color("12130f")
const LIGHT = Color("f5edce")
const GOLD = Color("ffb63f")
var mech: Texture2D
var art_rect: Rect2
var encounter := false

func configure(art: Texture2D, is_event: bool, heading: String, description: String, actions: Array):
	for child in get_children():
		remove_child(child)
		child.queue_free()
	mech = art
	var bounds := Rect2(art.get_image().get_used_rect())
	var factor := minf(440.0 / bounds.size.x, 384.0 / bounds.size.y)
	art_rect = Rect2(Vector2(360, 554) - Vector2(bounds.get_center().x, bounds.end.y) * factor, art.get_size() * factor)
	encounter = is_event
	_label("02    /    FUNKSPRUCH" if encounter else "01    /    WARTUNGSBUCHT", 36, 22, GOLD)
	_label("Entscheidung" if encounter else "Hangar", 70, 50, LIGHT)
	var scroll := ScrollContainer.new()
	add_child(scroll)
	scroll.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	scroll.offset_top = 622
	scroll.offset_left = 34
	scroll.offset_right = -34
	scroll.offset_bottom = -22
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 14)
	scroll.add_child(list)
	for line in [heading, description]:
		var label := Label.new()
		label.text = line
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 37 if line == heading else 26)
		label.add_theme_color_override("font_color", LIGHT if line == heading else Color("ccc8af"))
		list.add_child(label)
	for i in actions.size():
		var button := Button.new()
		button.text = actions[i]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size.y = 96
		button.add_theme_font_size_override("font_size", 27)
		for state in ["normal","hover","pressed","disabled"]:
			var plate := StyleBoxFlat.new()
			plate.bg_color = Color("403f30") if state == "normal" else Color("61583a")
			plate.border_color = GOLD if state != "disabled" else Color.GRAY
			plate.border_width_left = 7
			plate.corner_radius_top_right = 14
			plate.content_margin_left = 26
			plate.content_margin_right = 18
			plate.content_margin_top = 12
			plate.content_margin_bottom = 12
			button.add_theme_stylebox_override(state, plate)
			button.add_theme_color_override("font_"+state+"_color", LIGHT)
		button.pressed.connect(chosen.emit.bind(i))
		list.add_child(button)
	queue_redraw()

func _label(value, y, pixels, tint):
	var label := Label.new()
	label.position = Vector2(34,y)
	label.text = value
	label.add_theme_font_size_override("font_size",pixels)
	label.add_theme_color_override("font_color",tint)
	add_child(label)

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	if not mech: return
	var rng := RandomNumberGenerator.new()
	rng.seed = 312
	draw_rect(Rect2(0,160,720,430),Color("373b33"))
	if encounter:
		draw_rect(Rect2(0,160,720,430),Color("b37442"))
		draw_circle(Vector2(536,287),79,Color("ffdb83"))
		for j in 3:
			var ridge := PackedVector2Array([Vector2(0,590)])
			for x in range(0,721,36):
				ridge.append(Vector2(x,310+j*79+rng.randi_range(-53,46)))
			ridge.append(Vector2(720,590))
			draw_colored_polygon(ridge,[Color("8b5638"),Color("623f2b"),Color("342e24")][j])
	else:
		for x in range(0,720,90):
			draw_line(Vector2(x,160),Vector2(x,550),INK,8)
			draw_line(Vector2(x,160),Vector2(x+90,410),Color("545544"),6)
		for x in [80,640]:
			draw_colored_polygon(PackedVector2Array([Vector2(x-30,180),Vector2(x+30,180),Vector2(x+170,570),Vector2(x-170,570)]),Color("ffefac22"))
			draw_rect(Rect2(x-32,173,64,9),LIGHT)
			for y in range(250,510,36):
				draw_line(Vector2(x-24,y),Vector2(x+24,y-18),INK,17)
				draw_line(Vector2(x-24,y-2),Vector2(x+24,y-20),Color("ac8338"),10)
	draw_rect(Rect2(0,540,720,50),Color("26251c"))
	for i in 430:
		var p := Vector2(rng.randf_range(0,720),rng.randf_range(163,587))
		draw_line(p,p+Vector2(rng.randf_range(2,12),-2),Color("fff2bc28"),2)
	draw_set_transform(Vector2(360,554),0,Vector2(1,0.12))
	draw_circle(Vector2.ZERO,195,INK)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(mech,art_rect,false)
	draw_line(Vector2(0,591),Vector2(720,591),GOLD,4)
