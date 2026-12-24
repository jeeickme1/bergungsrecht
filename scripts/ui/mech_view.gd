class_name MechView
extends Control
## Schematische Darstellung eines Mechs mit 8 antippbaren Zonen.
## Farbe: grün = Panzerung voll, gelb = Panzerung angeschlagen,
## orange/rot = nur noch Struktur, dunkel mit X = zerstört.
## Gelber Rahmen = Zone ist Ziel einer angekündigten Attacke.

signal zone_tapped(zone: String)

var mech: Mech
var highlight: Array = []
## Kleine Darstellung ohne Zahlen (Einheitenliste neben der Karte); reicht Klicks durch
var mini := false
## Im Umbau zeigt die Silhouette die noch nutzbaren Einbauplätze jeder Zone.
var show_slots := false

## Die gleichen Trefferflächen dienen als Schaltflächen für Reparatur und MechLab.
var detailed := false
const ARMOR := Color("58d8d1")
const FRAME := Color("ffbf64")
const DEAD := Color("f56955")
const GRID := Color("233038")
const INK := Color("0d151a")
const LABEL := Color("efedda")
const SCHEME := {
	"KO": Rect2(161, 5, 88, 62),
	"LT": Rect2(92, 72, 66, 116),
	"MT": Rect2(162, 72, 86, 145),
	"RT": Rect2(252, 72, 66, 116),
	"LA": Rect2(5, 62, 82, 195),
	"RA": Rect2(323, 62, 82, 195),
	"LB": Rect2(93, 220, 101, 178),
	"RB": Rect2(216, 220, 101, 178),
}


func _scale_view() -> Vector2:
	return size / (Vector2(620, 444) if detailed else Vector2(410, 404))


func _point_zone(point: Vector2) -> String:
	if mech.vehicle:
		for z in mech.zones:
			if _zone_rect(z).has_point(point):
				return z
		return ""
	var p := point / _scale_view()
	if detailed and p.x >= 420:
		for i in 3:
			if _back_rect(i).has_point(p):
				return Defs.REAR_ZONES[i]
	p.y -= 36 if detailed else 0
	for z in SCHEME:
		if SCHEME[z].has_point(p):
			return z
	return ""


func _back_rect(i: int) -> Rect2:
	return Rect2(430, 78 + i * 75, 171, 63)


func _caption(pos: Vector2, width: float, title: String, fs: int, color: Color) -> void:
	var font := get_theme_default_font()
	while fs > 11 and font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > width:
		fs -= 1
	draw_string(font, pos, title, HORIZONTAL_ALIGNMENT_CENTER, width, fs, color)


func _plate(bounds: Rect2, fill: Color, edge: Color, cut: float, selected := false) -> void:
	var a := bounds.position
	var b := bounds.end
	var points := PackedVector2Array([
		a + Vector2(cut, 0), Vector2(b.x - cut, a.y), Vector2(b.x, a.y + cut),
		b - Vector2(0, cut), b - Vector2(cut, 0), Vector2(a.x + cut, b.y),
		Vector2(a.x, b.y - cut), a + Vector2(0, cut)])
	draw_colored_polygon(points, fill)
	points.append(points[0])
	draw_polyline(points, Color("ffd455") if selected else edge, 4 if selected else 1.7, true)
	draw_line(points[0] + Vector2(1, 3), points[1] + Vector2(-1, 3), Color(1, 1, 1, 0.13), 2)


func _meter(x: float, y: float, width: float, value: int, maximum: int, tint: Color) -> void:
	var ratio := float(value) / maxi(1, maximum)
	draw_rect(Rect2(x, y, width, 7), INK)
	draw_rect(Rect2(x, y, width * ratio, 7), DEAD if ratio <= 0.25 else tint)
	for i in range(1, 4):
		draw_rect(Rect2(x + width * i / 4.0, y, 1, 7), INK)


func _chassis(z: String) -> void:
	var r: Rect2 = SCHEME[z]
	var d: Dictionary = mech.zones[z]
	var ratio := float(d.armor) / maxi(1, d.armor_max)
	var edge := DEAD if d.destroyed else (FRAME if d.armor == 0 else ARMOR)
	var fill := Color("442526") if d.destroyed else Color("4c3222").lerp(Color("21464c"), ratio)
	var on := z in highlight
	var center := r.get_center()
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var offset := 1.0 if z.begins_with("L") else -1.0
	if z in ["LA", "RA"]:
		# Schulterkappe, Schwenkgelenk, Unterarm und Faust.
		_plate(Rect2(x, y, w, 53), fill, edge, 13, on)
		for j in 3:
			draw_line(Vector2(x + 24 + j * 12, y + 34), Vector2(x + 34 + j * 12, y + 17), edge, 5, true)
		_plate(Rect2(x + 14 + offset * 5, y + 56, w - 28, 24), GRID, edge.darkened(0.35), 6)
		_plate(Rect2(x + 3, y + 83, w - 6, 79), fill, edge, 10, on)
		_plate(Rect2(x + 13, y + 166, w - 26, 28), fill, edge, 6)
		for j in range(1, 4):
			draw_line(Vector2(x + 13 + 14 * j, y + 177), Vector2(x + 13 + 14 * j, y + 193), INK, 3)
		center.y = y + 121
	elif z in ["LB", "RB"]:
		# Hüfte, Knie, Schienbein und breiter Fuß.
		_plate(Rect2(x + 15 + offset * 7, y, w - 30, 43), fill, edge, 9, on)
		draw_circle(Vector2(center.x, y + 48), 14, INK)
		draw_circle(Vector2(center.x, y + 48), 9, edge.darkened(0.4))
		_plate(Rect2(x + 10, y + 60, w - 20, 84), fill, edge, 12, on)
		_plate(Rect2(x, y + 147, w, 28), fill, edge, 8)
		for j in 3:
			draw_rect(Rect2(x + 13 + 27 * j, y + 155, 21, 11), INK)
		center.y = y + 101
	else:
		_plate(r, fill, edge, 10, on)
		if z == "MT":
			for j in 3:
				draw_rect(Rect2(x + 13, y + 110 + j * 7, w - 26, 3), INK)
			center.y -= 10
		elif z != "KO":
			draw_rect(Rect2(x + 12, y + 10, w - 24, 6), INK)
			draw_rect(Rect2(x + 12, r.end.y - 16, w - 24, 6), INK)
	var width := minf(w - 12, 64.0)
	var left := center.x - width * 0.5
	if d.destroyed:
		_caption(Vector2(left, center.y + 7), width, z + " ×", 21, DEAD)
	elif show_slots:
		_caption(Vector2(left, center.y + 7), width, "%s %d" % [z, Career.zone_slots_free(mech, z)], 21, LABEL)
	else:
		_caption(Vector2(left, center.y - 10), width, z, 17 if detailed else 20, LABEL)
		_caption(Vector2(left, center.y + 10), width, "%d|%d" % [d.armor, d.structure], 17 if detailed else 18, LABEL)
		_meter(left, center.y + 13, width, d.armor, d.armor_max, ARMOR)
		_meter(left, center.y + 22, width, d.structure, d.structure_max, FRAME)
		if not detailed and z in Defs.REAR_ZONES:
			_caption(Vector2(left, center.y + 46), width, "H%d" % d.rear, 17, LABEL)
	if not d.destroyed and d.comps.any(func(c): return c.hits > 0 or c.destroyed):
		draw_circle(center + Vector2(width * 0.43, -16), 5, DEAD)


func _schematic() -> void:
	var scale_xy := _scale_view()
	draw_set_transform(Vector2.ZERO, 0, scale_xy)
	if detailed:
		draw_rect(Rect2(0, 0, 620, 444), INK)
		for x in range(12, 620, 20):
			draw_line(Vector2(x, 0), Vector2(x, 444), GRID)
		for y in range(12, 444, 20):
			draw_line(Vector2(0, y), Vector2(620, y), GRID)
		_caption(Vector2(0, 25), 410, "FRONT", 18, LABEL)
		_caption(Vector2(425, 25), 180, "HECK", 18, LABEL)
		draw_line(Vector2(416, 15), Vector2(416, 429), Color("647780"), 2)
		for i in 3:
			var z: String = Defs.REAR_ZONES[i]
			var zd: Dictionary = mech.zones[z]
			var r := _back_rect(i)
			_plate(r, Color("1c3038"), ARMOR if zd.rear > 0 else DEAD, 10, z in highlight)
			_caption(r.position + Vector2(0, 29), r.size.x, "%s   %d / %d" % [z, zd.rear, zd.rear_max], 21, LABEL)
			_meter(r.position.x + 14, r.position.y + 39, r.size.x - 28, zd.rear, zd.rear_max, ARMOR)
		for i in 3:
			var y := 339 + 34 * i
			draw_rect(Rect2(433, y - 11, 17, 9), [ARMOR, FRAME, DEAD][i])
			draw_string(get_theme_default_font(), Vector2(460, y), ["Panzerung", "Struktur", "Kritisch"][i], HORIZONTAL_ALIGNMENT_LEFT, 145, 18, LABEL)
		draw_set_transform(Vector2(0, 36 * scale_xy.y), 0, scale_xy)
	_plate(Rect2(112, 190, 186, 27), GRID, Color("66797d"), 10)
	for z in SCHEME:
		_chassis(z)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)


## Fahrzeug (seit 1.3.0): vorn oben, Seiten links und rechts, Turm in der Mitte, Heck unten
const VLAYOUT := {
	"VO": Rect2(0.22, 0.00, 0.56, 0.22),
	"LS": Rect2(0.00, 0.24, 0.20, 0.52),
	"TU": Rect2(0.28, 0.30, 0.44, 0.40),
	"RS": Rect2(0.80, 0.24, 0.20, 0.52),
	"HE": Rect2(0.22, 0.78, 0.56, 0.22),
	# Seit 3.0.0: Rotor eines VTOL in der Mitte, Infanterietrupp als ein großes Feld
	"RO": Rect2(0.28, 0.30, 0.44, 0.40),
	"TR": Rect2(0.10, 0.10, 0.80, 0.80),
}

const COL_ARMOR_FULL := Color("3a8f5a")
const COL_ARMOR_LOW := Color("b8a03a")
const COL_STRUCT_FULL := Color("c46a1f")
const COL_STRUCT_LOW := Color("7a1f1f")
const COL_DESTROYED := Color("26292d")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE if mini else Control.MOUSE_FILTER_STOP


func _zone_rect(z: String) -> Rect2:
	if not mech.vehicle:
		var zone: Rect2 = SCHEME[z]
		return Rect2(zone.position * _scale_view(), zone.size * _scale_view())
	var r: Rect2 = VLAYOUT[z]
	return Rect2(r.position * size, r.size * size)


func _draw() -> void:
	if mech == null:
		return
	if not mech.vehicle and not mini:
		_schematic()
		return
	var font := get_theme_default_font()
	var fs := int(clampf(size.y * 0.085, 12.0, 22.0))
	for z in mech.zones:
		var r := _zone_rect(z).grow(-0.5 if mini else -2)
		var zd: Dictionary = mech.zones[z]
		var col: Color
		if zd["destroyed"]:
			col = COL_DESTROYED
		elif zd["armor"] > 0:
			col = COL_ARMOR_LOW.lerp(COL_ARMOR_FULL, float(zd["armor"]) / zd["armor_max"])
		else:
			col = COL_STRUCT_LOW.lerp(COL_STRUCT_FULL, float(zd["structure"]) / zd["structure_max"])
		draw_rect(r, col)
		if mini:
			if zd["destroyed"]:
				draw_line(r.position, r.end, Color("8a8a8a"), 1.0)
			continue
		if z in highlight:
			draw_rect(r, Color("ffd23f"), false, 4.0)
		else:
			draw_rect(r, Color(0, 0, 0, 0.6), false, 1.5)
		if zd["destroyed"]:
			draw_line(r.position, r.end, Color("8a8a8a"), 2.0)
			draw_line(Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), Color("8a8a8a"), 2.0)
		# Kritische Schäden: roter Punkt oben rechts
		var damaged := false
		for c in zd["comps"]:
			if c["hits"] > 0:
				damaged = true
		if damaged and not zd["destroyed"]:
			draw_circle(Vector2(r.end.x - 7, r.position.y + 7), 5.0, Color("ff3b3b"))
		var nums := "%d|%d" % [zd["armor"], zd["structure"]]
		if mech.infantry:
			_text(font, r, r.position.y + r.size.y * 0.5 - 2, "Trupp", fs)
			_text(font, r, r.position.y + r.size.y * 0.5 + fs + 4, "%d/%d Soldaten" % [zd["structure"], zd["structure_max"]], fs)
			continue
		if zd["rear_max"] > 0 and not zd["destroyed"] and r.size.y >= fs * 3.3:
			_text(font, r, r.position.y + fs + 3, z, fs)
			_text(font, r, r.position.y + fs * 2 + 6, nums, fs)
			_text(font, r, r.position.y + fs * 3 + 9, "H%d" % zd["rear"], int(fs * 0.9))
		elif r.size.y < fs * 2.4:
			var fs1 := int(fs * 0.85)
			_text(font, r, r.position.y + (r.size.y + fs1) * 0.5 - 2, "%s %s" % [z, nums], fs1)
		else:
			_text(font, r, r.position.y + fs + 4, z, fs)
			_text(font, r, r.position.y + fs * 2 + 8, nums, fs)


func _text(font: Font, r: Rect2, baseline: float, s: String, fs: int) -> void:
	# Schrift verkleinern, bis der Text in die Zone passt
	while fs > 8 and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 2:
		fs -= 1
	draw_string_outline(font, Vector2(r.position.x, baseline), s, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, 4, Color(0, 0, 0, 0.8))
	draw_string(font, Vector2(r.position.x, baseline), s, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, Color.WHITE)


var _press_zone := ""


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		# Seit 2.0.2 beim Loslassen auf derselben Zone (Wischen in Listen löst nichts aus)
		var hit := _point_zone(event.position)
		if event.pressed:
			_press_zone = hit
		elif hit != "" and hit == _press_zone:
			_press_zone = ""
			zone_tapped.emit(hit)
			accept_event()
