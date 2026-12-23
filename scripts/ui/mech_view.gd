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

const LAYOUT := {
	"KO": Rect2(0.33, 0.00, 0.34, 0.17),
	"LA": Rect2(0.00, 0.19, 0.17, 0.44),
	"LT": Rect2(0.19, 0.19, 0.18, 0.40),
	"MT": Rect2(0.39, 0.19, 0.22, 0.46),
	"RT": Rect2(0.63, 0.19, 0.18, 0.40),
	"RA": Rect2(0.83, 0.19, 0.17, 0.44),
	"LB": Rect2(0.21, 0.67, 0.25, 0.33),
	"RB": Rect2(0.54, 0.67, 0.25, 0.33),
}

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
	var r: Rect2 = VLAYOUT[z] if mech != null and mech.vehicle else LAYOUT[z]
	return Rect2(r.position * size, r.size * size)


func _draw() -> void:
	if mech == null:
		return
	var font := get_theme_default_font()
	var fs := int(clampf(size.y * 0.085, 12.0, 22.0))
	for z in mech.zones:
		var r := _zone_rect(z).grow(-1 if mini else -2)
		var zd: Dictionary = mech.zones[z]
		if show_slots and not mech.vehicle:
			_draw_slots(font, z, r)
			continue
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


func _draw_slots(font: Font, z: String, r: Rect2) -> void:
	var free := Career.zone_slots_free(mech, z)
	var broken: bool = mech.zones[z].destroyed
	var bg := Color("244944") if free > 0 else Color("42352e")
	var edge := Color("62cbbb") if free > 0 else Color("ad856c")
	draw_rect(r, COL_DESTROYED if broken else bg)
	draw_rect(r, Color("ffd23f") if z in highlight else edge, false, 3.0 if z in highlight else 1.0)
	var number := "×" if broken else str(free)
	var mid := r.get_center().y
	if z == "KO":
		_text(font, r, mid + 6, z + "  " + number, 17)
	else:
		_text(font, r, mid - 5, z, 15)
		_text(font, r, mid + 20, number, 23)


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
		var hit := ""
		for z in mech.zones:
			if _zone_rect(z).has_point(event.position):
				hit = z
		if event.pressed:
			_press_zone = hit
		elif hit != "" and hit == _press_zone:
			_press_zone = ""
			zone_tapped.emit(hit)
			accept_event()
