class_name HallTree
extends Control
## Seit 3.12.0: ein Zweig der Ehrenhalle als Baum. Spalten = Tiefe (Einstieg links), zwei Bahnen
## (oben/unten). Linien verbinden jeden Knoten mit seiner Voraussetzung. Antippen meldet node_pressed.

signal node_pressed(id: String)

const COL_W := 120.0
const NODE_W := 110.0
const NODE_H := 84.0
const ROW_H := 96.0

## Kurze Beschriftung mit Trennung für lange Namen (die Knoten sind schmal)
const SHORT := {"undo": "Zug zurück-\nnehmen", "soeldner": "Herkunft:\nSöldnerkind", "init2": "Gefechts-\nführung",
	"bergung": "Bergungs-\nexperte", "ersatz": "Ersatzteil-\nkenner", "rabatt": "Werkstatt-\nrabatt", "techniker": "Treuer\nTechniker",
	"garde": "Herkunft:\nHausgarde", "verstaerkung": "Verstärkung\nAkt II", "kamerad": "Kamerad-\nschaft", "taktik": "Taktik-\nlehrgang"}

var meta: Meta
var branch := ""
var _pos: Dictionary = {}   # id → Vector2i(Tiefe, Bahn)


func setup(m: Meta, br: String) -> void:
	meta = m
	branch = br
	_layout()
	for c in get_children():
		c.queue_free()
	var lanes := 1
	var depth := 0
	for id in _pos:
		lanes = maxi(lanes, _pos[id].y + 1)
		depth = maxi(depth, _pos[id].x + 1)
	custom_minimum_size = Vector2(depth * COL_W, lanes * ROW_H)
	for id in _pos:
		var b := Button.new()
		b.name = "Node_" + id
		b.position = _node_rect(id).position
		b.size = Vector2(NODE_W, NODE_H)
		b.clip_text = true
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", 13)
		b.text = _label(id)
		_style(b, id)
		b.pressed.connect(func(): node_pressed.emit(id))
		add_child(b)
	queue_redraw()


## Tiefe aus der Kette der Voraussetzungen; Bahn: Kinder des Einstiegs der Reihe nach, tiefere Knoten erben sie
func _layout() -> void:
	_pos.clear()
	var nodes: Array = Meta.branch_nodes(branch)
	var lane_of := {}
	var next_lane := 0
	for id in nodes:
		var req: String = Meta.UNLOCKS[id][4]
		var d := 0
		var r := req
		while r != "":
			d += 1
			r = Meta.UNLOCKS[r][4]
		var lane := 0
		if d == 1:
			lane = next_lane
			next_lane += 1
		elif d > 1:
			lane = int(lane_of.get(req, 0))
		lane_of[id] = lane
		_pos[id] = Vector2i(d, lane)
	# Einstieg mittig zwischen den Bahnen, wenn es zwei gibt
	if next_lane > 1:
		for id in _pos:
			if _pos[id].x == 0:
				_pos[id] = Vector2i(0, -1)


func _node_rect(id: String) -> Rect2:
	var p: Vector2i = _pos[id]
	var y := ROW_H * 0.5 if p.y < 0 else p.y * ROW_H
	return Rect2(Vector2(p.x * COL_W + 2, y + (ROW_H - NODE_H) / 2.0), Vector2(NODE_W, NODE_H))


func _label(id: String) -> String:
	var d: Array = Meta.UNLOCKS[id]
	var lv := meta.level(id)
	var mx := meta.max_level(id)
	var cost := meta.next_cost(id)
	var st := ""
	if cost < 0:
		st = "✔" + (" %d/%d" % [lv, mx] if mx > 1 else "")
	elif not meta.req_met(id):
		st = "✕ %d" % cost
	else:
		st = ("%d/%d · " % [lv, mx] if mx > 1 else "") + "%d Ehre" % cost
	return "%s\n%s" % [SHORT.get(id, d[0]), st]


## Zustand: gekauft (grün), teilweise (blau), kaufbar (gelb), zu teuer (grau), gesperrt (dunkel)
func node_state(id: String) -> String:
	var cost := meta.next_cost(id)
	if cost < 0:
		return "done"
	if not meta.req_met(id):
		return "locked"
	if meta.level(id) > 0:
		return "partial"
	return "open" if meta.honor >= cost else "far"


func _style(b: Button, id: String) -> void:
	var st := node_state(id)
	var bg := Color("232a33")
	var border := Color("52606d")
	var fc := Color("c9d1d9")
	match st:
		"done":
			bg = Color("23402c")
			border = Color("52b788")
		"partial":
			bg = Color("23364d")
			border = Color("7fd1ff")
		"open":
			border = Color("ffd23f")
			fc = Color("ffd23f")
		"locked":
			bg = Color("1a1e24")
			border = Color("2f3640")
			fc = Color("6b7580")
	for k in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg.lightened(0.08) if k == "pressed" else bg
		sb.border_color = border
		sb.set_border_width_all(2 if st != "open" else 3)
		sb.set_corner_radius_all(8)
		sb.set_content_margin_all(4)
		b.add_theme_stylebox_override(k, sb)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, fc)


func _draw() -> void:
	for id in _pos:
		var req: String = Meta.UNLOCKS[id][4]
		if req == "" or not _pos.has(req):
			continue
		var a := _node_rect(req)
		var b := _node_rect(id)
		var p0 := Vector2(a.end.x, a.get_center().y)
		var p1 := Vector2(b.position.x, b.get_center().y)
		var col := Color("52b788") if meta.level(req) > 0 else Color("3a4450")
		var mx := (p0.x + p1.x) / 2.0
		draw_polyline(PackedVector2Array([p0, Vector2(mx, p0.y), Vector2(mx, p1.y), p1]), col, 3.0, true)
