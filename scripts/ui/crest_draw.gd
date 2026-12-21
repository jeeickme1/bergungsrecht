class_name CrestDraw
extends Control
## Seit 3.12.0: zeichnet ein Wappen (Schild mit Zeichen) aus Crests. Als Control (Auswahl, Hangar)
## oder über die statische Funktion paint() auf jede Zeichenfläche (Karte, Büro).

var crest := Crests.DEFAULT:
	set(v):
		crest = v
		queue_redraw()
var selected := false:
	set(v):
		selected = v
		queue_redraw()


func _draw() -> void:
	var h := minf(size.y, size.x * 1.2)
	paint(self, size / 2.0, h, crest)
	if selected:
		draw_rect(Rect2(Vector2.ZERO, size), Color("ffd23f"), false, 3.0)


## Schildumriss, Höhe 1, Breite 0,84, Mitte im Ursprung
const SHIELD := [Vector2(-0.42, -0.5), Vector2(0.42, -0.5), Vector2(0.42, 0.02), Vector2(0.36, 0.2), Vector2(0.22, 0.36),
	Vector2(0.0, 0.5), Vector2(-0.22, 0.36), Vector2(-0.36, 0.2), Vector2(-0.42, 0.02)]


static func _pts(pts: Array, c: Vector2, s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(c + (p as Vector2) * s)
	return out


## Wappen mit Mittelpunkt c und Höhe h zeichnen
static func paint(ci: CanvasItem, c: Vector2, h: float, id: String) -> void:
	var d: Array = Crests.CRESTS[Crests.valid(id)]
	var bg := Color(d[1])
	var fg := Color(d[2])
	var shield := _pts(SHIELD, c, h)
	ci.draw_colored_polygon(shield, bg)
	var outline := shield.duplicate()
	outline.append(shield[0])
	ci.draw_polyline(outline, bg.darkened(0.5), maxf(1.0, h * 0.05), true)
	ci.draw_polyline(_pts(SHIELD, c, h * 0.86), fg.darkened(0.15) * Color(1, 1, 1, 0.55) + Color(0, 0, 0, 0), maxf(1.0, h * 0.02), true)
	var s := h * 0.5
	var m := c + Vector2(0, -h * 0.03)
	match String(d[3]):
		"star":
			var st := PackedVector2Array()
			for i in 10:
				var r := 0.5 if i % 2 == 0 else 0.2
				var a := -PI / 2 + i * PI / 5
				st.append(m + Vector2(cos(a), sin(a)) * r * s)
			ci.draw_colored_polygon(st, fg)
		"chevron":
			ci.draw_colored_polygon(_pts([Vector2(-0.45, -0.1), Vector2(0, 0.3), Vector2(0.45, -0.1), Vector2(0.45, 0.12),
				Vector2(0, 0.52), Vector2(-0.45, 0.12)], m + Vector2(0, -h * 0.12), s), fg)
		"cross":
			ci.draw_rect(Rect2(m + Vector2(-0.1, -0.5) * s, Vector2(0.2, 1.0) * s), fg)
			ci.draw_rect(Rect2(m + Vector2(-0.42, -0.2) * s, Vector2(0.84, 0.2) * s), fg)
		"band":
			ci.draw_colored_polygon(_pts([Vector2(-0.82, -0.8), Vector2(-0.52, -0.8), Vector2(0.82, 0.62), Vector2(0.52, 0.62)], c, h * 0.5), fg)
		"bolt":
			ci.draw_colored_polygon(_pts([Vector2(0.1, -0.55), Vector2(-0.3, 0.05), Vector2(-0.02, 0.05), Vector2(-0.15, 0.55),
				Vector2(0.3, -0.08), Vector2(0.02, -0.08), Vector2(0.2, -0.55)], m, s), fg)
		"gear":
			var g := PackedVector2Array()
			for i in 32:
				var r := 0.46 if (i / 2) % 2 == 0 else 0.34
				var a := i * TAU / 32.0
				g.append(m + Vector2(cos(a), sin(a)) * r * s)
			ci.draw_colored_polygon(g, fg)
			ci.draw_circle(m, 0.16 * s, bg)
		"wings":
			ci.draw_colored_polygon(_pts([Vector2(0, 0.0), Vector2(-0.52, -0.38), Vector2(-0.38, 0.0), Vector2(-0.52, 0.06),
				Vector2(-0.1, 0.3)], m, s), fg)
			ci.draw_colored_polygon(_pts([Vector2(0, 0.0), Vector2(0.52, -0.38), Vector2(0.38, 0.0), Vector2(0.52, 0.06),
				Vector2(0.1, 0.3)], m, s), fg)
			ci.draw_colored_polygon(_pts([Vector2(0, -0.3), Vector2(0.1, -0.05), Vector2(0, 0.42), Vector2(-0.1, -0.05)], m, s), fg)
		"ring":
			ci.draw_arc(m, 0.32 * s, 0, TAU, 40, fg, maxf(2.0, 0.14 * s), true)
			ci.draw_circle(m, 0.08 * s, fg)
