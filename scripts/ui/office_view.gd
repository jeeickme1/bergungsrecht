class_name OfficeView
extends Control
## Seit 3.10.0: Hauptmenü als Szene im Büro des Lanzenchefs (F8).
## Das Bild (assets/ui/menu_office.png, Koordinaten 720 × 1280) enthält keinen Text. Die antippbaren Teile stehen hier
## als Flächen in Bildkoordinaten (0–1): Das Bild lässt sich ersetzen, solange die Teile an derselben Stelle liegen.
## Erster Tipp hebt ein Teil hervor (Signal selected_changed), der zweite auf dasselbe Teil startet (activated).

signal selected_changed(id: String)
signal activated(id: String)

const IMAGE := "res://assets/ui/menu_office.png"
const IMG_SIZE := Vector2(720, 1280)
## id → [Name, Fläche (0–1), Ankerpunkt der Beschriftung (0–1)]
const SPOTS := {
	"career": ["Karriere", Rect2(0.139, 0.112, 0.722, 0.326), Vector2(0.5, 0.435)],
	"skirmish": ["Scharmützel", Rect2(0.057, 0.46, 0.236, 0.162), Vector2(0.174, 0.475)],
	"hall": ["Ehrenhalle", Rect2(0.75, 0.45, 0.244, 0.35), Vector2(0.87, 0.46)],
	"logs": ["Protokolle", Rect2(0.09, 0.625, 0.26, 0.117), Vector2(0.23, 0.638)],
	"settings": ["Einstellungen", Rect2(0.397, 0.582, 0.261, 0.16), Vector2(0.52, 0.592)],
}
const ORDER := ["career", "skirmish", "hall", "logs", "settings"]
## Pokalplätze in der Vitrine (Bildpunkte), von oben nach unten
const TROPHY_SLOTS := [Vector2(591, 693), Vector2(662, 693), Vector2(591, 792), Vector2(662, 792),
	Vector2(591, 883), Vector2(662, 883), Vector2(591, 980), Vector2(662, 980)]

var has_save := false
## Pokale: je Lauf der Ehrenhalle "gold", "silver" oder "bronze" (höchstens 8)
var trophies: Array = []
var base_levels := {}
var honor := 0
## Seit 3.12.0: Wappen der Truppe auf der Brust des Mechs im Hangar
var crest := ""
var version := ""
var selected := ""
var top_margin := 0.0

var _tex: Texture2D
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_tex = load(IMAGE)
	set_process(true)


func _process(delta: float) -> void:
	_t += delta
	if selected != "" or has_save:
		queue_redraw()


## Maßstab und Lage des Bilds: ganz sichtbar, oben bündig (unter der Kameraaussparung), Rest Boden
func _scale() -> float:
	return minf(size.x / IMG_SIZE.x, (size.y - top_margin) / IMG_SIZE.y) if size.x > 0 else 1.0


func _origin() -> Vector2:
	var s := _scale()
	return Vector2((size.x - IMG_SIZE.x * s) / 2.0, top_margin)


func img_to_screen(p: Vector2) -> Vector2:
	return _origin() + p * _scale()


## Fläche eines Teils in Bildschirmkoordinaten
func spot_rect(id: String) -> Rect2:
	var r: Rect2 = SPOTS[id][1]
	var s := _scale()
	return Rect2(_origin() + r.position * IMG_SIZE * s, r.size * IMG_SIZE * s)


func spot_at(pos: Vector2) -> String:
	for id in ORDER:
		if spot_rect(id).has_point(pos):
			return id
	return ""


## Tipp auf ein Teil ("" = daneben): erster Tipp wählt, zweiter startet
func tap(id: String) -> void:
	if id == "":
		if selected != "":
			selected = ""
			selected_changed.emit("")
		queue_redraw()
		return
	if id == selected:
		activated.emit(id)
		return
	selected = id
	selected_changed.emit(id)
	queue_redraw()


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
		tap(spot_at(ev.position))
		accept_event()


func _draw() -> void:
	var s := _scale()
	var o := _origin()
	# Hintergrund: Wand oben, Boden unten (für Bildschirme, die höher sind als das Bild)
	draw_rect(Rect2(Vector2.ZERO, size), Color("15120f"))
	draw_rect(Rect2(0, 0, size.x, o.y + 10), Color("302e22"))
	if _tex != null:
		draw_texture_rect(_tex, Rect2(o, IMG_SIZE * s), false)
	var font := get_theme_default_font()
	# Titel oben auf der Leiste
	_text_c(font, "BERGUNGSRECHT", img_to_screen(Vector2(360, 47)), int(40 * s), Color("ffb63f"))
	_text_c(font, "Mech-Gefechte nach Classic BattleTech · W20", img_to_screen(Vector2(360, 84)), int(16 * s), Color("b9b598"))
	# Scheinwerfer im Hangar: Spielstand vorhanden
	if has_save:
		var pulse := 0.85 + 0.15 * sin(_t * 2.0)
		for lx in [250.0, 476.0]:
			var top := img_to_screen(Vector2(lx, 177))
			var cone := PackedVector2Array([top + Vector2(-8, 0) * s, top + Vector2(8, 0) * s,
				img_to_screen(Vector2(lx + 70, 520)), img_to_screen(Vector2(lx - 70, 520))])
			draw_colored_polygon(cone, Color(1.0, 0.9, 0.6, 0.06 * pulse))
			draw_circle(top, 7 * s, Color(1.0, 0.92, 0.65, 0.9))
	if crest != "":
		CrestDraw.paint(self, img_to_screen(Vector2(372, 330)), 36 * s, crest)
	if not base_levels.is_empty():
		var i := 0
		for id in HomeBase.MODULES:
			var p := img_to_screen(Vector2(155 + i * 102, 488))
			draw_rect(Rect2(p - Vector2(49, 17) * s, Vector2(98, 42) * s), Color("101b21", 0.94))
			_text_c(font, HomeBase.MODULES[id][0].left(9), p, maxi(10, int(13 * s)), Color("ffce79"))
			for j in 3:
				var col := Color("78dfb9") if j < int(base_levels.get(id, 0)) else Color("495563")
				draw_rect(Rect2(p + Vector2(-33 + 23 * j, 9) * s, Vector2(19, 6) * s), col)
			i += 1
	# Pokale in der Vitrine und die Ehre auf dem Schild
	for i in mini(trophies.size(), TROPHY_SLOTS.size()):
		_draw_trophy(img_to_screen(TROPHY_SLOTS[i]), s, String(trophies[i]))
	_text_c(font, "%d Ehre" % honor, img_to_screen(Vector2(627, 1019)), int(15 * s), Color("ffe7a8"))
	# Versionsschild am Schreibtisch
	if version != "":
		_text_c(font, "Version %s" % version, img_to_screen(Vector2(346, 1008)), int(16 * s), Color("2a1d0c"))
	# Beschriftungen der Teile, dezent
	for id in ORDER:
		var a: Vector2 = SPOTS[id][2]
		var label: String = SPOTS[id][0]
		if id == "career" and has_save:
			label += " · Fortsetzen"
		_chip(font, label, img_to_screen(a * IMG_SIZE), int(15 * s), id == selected)
	# Auswahl: leuchtender Rahmen
	if selected != "":
		var r := spot_rect(selected).grow(4 * s)
		var a2 := 0.55 + 0.45 * sin(_t * 5.0)
		draw_rect(r, Color(1.0, 0.82, 0.25, 0.10 * a2), true)
		draw_rect(r, Color(0, 0, 0, 0.7), false, 7.0 * s)
		draw_rect(r, Color(1.0, 0.82, 0.25, 0.6 + 0.4 * a2), false, 4.0 * s)


func _text_c(font: Font, t: String, c: Vector2, fs: int, col: Color) -> void:
	fs = maxi(fs, 9)
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, c + Vector2(-w / 2.0, fs * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


## Kleines Namensschild an einem Bildteil
func _chip(font: Font, t: String, c: Vector2, fs: int, on: bool) -> void:
	fs = maxi(fs, 10)
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var r := Rect2(c + Vector2(-w / 2.0 - 8, -fs * 0.75), Vector2(w + 16, fs * 1.5))
	draw_rect(r, Color(0.07, 0.065, 0.04, 0.93), true)
	draw_rect(r, Color("ffb63f") if on else Color("977744"), false, 1.5)
	draw_string(font, Vector2(r.position.x + 8, c.y + fs * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("ffb63f") if on else Color("ffe7b0"))


## Pokal: Sockel, Stiel, Schale mit Henkeln. base = Mitte der Standfläche
func _draw_trophy(base: Vector2, s: float, kind: String) -> void:
	var col: Color = {"gold": Color("e0b343"), "silver": Color("c7ced6"), "bronze": Color("b0703a")}.get(kind, Color("b0703a"))
	var dark := col.darkened(0.45)
	draw_rect(Rect2(base + Vector2(-14, -10) * s, Vector2(28, 10) * s), dark)
	draw_rect(Rect2(base + Vector2(-4, -30) * s, Vector2(8, 20) * s), col.darkened(0.2))
	var cup := PackedVector2Array([base + Vector2(-16, -64) * s, base + Vector2(16, -64) * s,
		base + Vector2(10, -38) * s, base + Vector2(0, -30) * s, base + Vector2(-10, -38) * s])
	draw_colored_polygon(cup, col)
	draw_colored_polygon(PackedVector2Array([cup[1], cup[2], cup[3], base + Vector2(5, -64) * s]), col.darkened(0.36))
	draw_polyline(cup + PackedVector2Array([cup[0]]), Color("1b170d"), 2 * s, true)
	draw_line(cup[0], cup[1], col.lightened(0.5), 3 * s)
	draw_rect(Rect2(base + Vector2(-9, -8) * s, Vector2(18, 5) * s), col.lightened(0.2))
	draw_circle(base + Vector2(0, -49) * s, 5 * s, dark)
	draw_circle(base + Vector2(0, -49) * s, 3 * s, col.lightened(0.6))
	draw_arc(base + Vector2(-16, -54) * s, 7 * s, PI * 0.5, PI * 1.5, 10, col, 3 * s)
	draw_arc(base + Vector2(16, -54) * s, 7 * s, -PI * 0.5, PI * 0.5, 10, col, 3 * s)
	draw_line(base + Vector2(-9, -60) * s, base + Vector2(-5, -42) * s, Color(1, 1, 1, 0.45), 2 * s)
