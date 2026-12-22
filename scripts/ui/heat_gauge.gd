class_name HeatGauge
extends BaseButton
## Hitze des aktiven Mechs. Der weiße Strich bleibt am Istwert, die Spitze folgt der Prognose.

const WIDTH := 58.0
const LIMIT := Defs.AUTO_SHUTDOWN_HEAT
const COLD := Color("71d5ff")
const HOT := Color("ff964d")
var tag := ""
var current := 0
var projected := 0


func _init() -> void:
	name = "HeatGauge"
	hide()
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_CENTER_LEFT)
	offset_right = WIDTH
	offset_top = -201
	offset_bottom = 201


func update_values(unit_tag: String, heat: int, forecast: int) -> void:
	tag = unit_tag
	current = heat
	projected = forecast
	show()
	queue_redraw()


func _color(value: int) -> Color:
	if value >= 19:
		return Color("ff5750")
	if value >= 14:
		return HOT
	if value >= 5:
		return Color("ffd064")
	return Color("72d7ac")


func _label(text: String, y: float, fs: int, color: Color) -> void:
	draw_string(get_theme_default_font(), Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, WIDTH, fs, color)


func _draw() -> void:
	var delta := projected - current
	var change := HOT if delta > 0 else (COLD if delta < 0 else Color("c1caca"))
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("10181c")
	frame.border_color = Color("546364")
	frame.set_border_width_all(1)
	frame.set_corner_radius_all(7)
	draw_style_box(frame, Rect2(Vector2.ZERO, size))
	_label(tag, 20, 17, Color("fbd18c"))
	_label("Hitze", 41, 16, Color("cfdbdf"))
	_label(str(current), 69, 26, Color.WHITE)
	var base := size.y - 83
	var step := (base - 80) / LIMIT
	# Beim Abkühlen ist der frei werdende Abschnitt blau, beim Aufheizen orange.
	for i in LIMIT:
		var y := base - (i + 1) * step
		var col := Color("324043")
		if i < mini(current, projected):
			col = _color(i + 1)
		elif i < maxi(current, projected):
			col = change
		draw_rect(Rect2(24, y, 22, step - 1.5), col)
	for n in [5, 14, 19, LIMIT]:
		var y: float = base - n * step
		draw_string(get_theme_default_font(), Vector2(1, y + 5), str(n), HORIZONTAL_ALIGNMENT_RIGHT, 20, 14, _color(n))
	var line := base - mini(current, LIMIT) * step
	draw_line(Vector2(22, line), Vector2(47, line), Color.WHITE, 3.0)
	var tip := base - mini(projected, LIMIT) * step
	draw_colored_polygon(PackedVector2Array([Vector2(45, tip), Vector2(55, tip - 6), Vector2(55, tip + 6)]), change)
	_label("%+d" % delta if delta != 0 else "±0", base + 26, 19, change)
	_label("Neu", base + 47, 15, Color("cfdbdf"))
	_label(str(projected), base + 74, 26, _color(projected))
