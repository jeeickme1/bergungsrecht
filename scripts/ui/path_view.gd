class_name PathView
extends Control
## Zeichnet den Pfad der ersten beiden Akte von unten (Start) nach oben (Boss).
## Erreichbare Stationen leuchten, die eigene Position blinkt, besuchte Stationen sind abgedunkelt.
## Antippen (oder Maus darüber am Desktop) meldet eine Station.

signal node_tapped(id: String)
signal node_hovered(id: String)

var career: Career
var selected := ""
var scroll: ScrollContainer

const COLORS := {"start": Color("8fbf6a"), "contract": Color("8fbf6a"), "elite": Color("e05a4f"),
	"event": Color("7fd1ff"), "random": Color("b58cf0"), "workshop": Color("e0a84f"), "market": Color("ffd23f"), "mechmarket": Color("ffd23f"),
	"boss": Color("ff6f59")}
const RADIUS := 30.0
## Höhe einer Reihe; seit 1.4.0 (12 Reihen) scrollt der Pfad
const ROW_H := 92.0

var _blink := 0.0
var _hover := ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)


func _process(delta: float) -> void:
	_blink += delta
	if is_visible_in_tree():
		queue_redraw()


func row_y(row: int) -> float:
	var rows := maxi(2, career.rows.size()) if career != null else Career.ROWS
	var top := RADIUS + 24.0
	var bottom := size.y - RADIUS - 10.0
	return bottom - (bottom - top) * float(row) / float(rows - 1)


func node_pos(n: Dictionary) -> Vector2:
	var y := row_y(int(n["row"]))
	var count: int = n["count"]
	var x := size.x * (float(n["col"]) + 1.0) / (count + 1.0)
	# leichte Versetzung je Reihe, damit der Pfad nicht wie ein Raster aussieht
	if count > 1:
		x += (12.0 if int(n["row"]) % 2 == 0 else -12.0)
	return Vector2(x, y)


func _draw() -> void:
	if career == null:
		return
	# Die Stationen scrollen über der Landschaft. Der Ausschnitt wandert nur leicht mit.
	var top := float(scroll.scroll_vertical) if scroll else 0.0
	var height := minf(size.y, scroll.size.y) if scroll else size.y
	var fraction := top / maxf(1, size.y - height)
	var focus := (0.32 if career.act == 1 else 0.22) + fraction * 0.16
	CampaignArt.paint(self, Rect2(0, top, size.x, height), career.act, focus, 0.62)
	var reach := {}
	for n in career.reachable():
		reach[n["id"]] = true
	var font := get_theme_default_font()
	# Verbindungen
	for r in career.rows:
		for n in r:
			var p := node_pos(n)
			for id in n["next"]:
				var m := career.node(id)
				var on_path: bool = career.visited.has(n["id"]) and (career.visited.has(id) or (n["id"] == career.position and reach.has(id)))
				var col := Color("ffce56") if on_path else Color("c4d6db", 0.82)
				var weight := 4.5 if on_path else 2.5
				draw_line(p, node_pos(m), Color("080f16", 0.86), weight + 4, true)
				draw_line(p, node_pos(m), col, weight, true)
	# Stationen
	for r in career.rows:
		for n in r:
			var p := node_pos(n)
			var t: String = n["type"]
			var col: Color = COLORS[t]
			var visited: bool = career.visited.has(n["id"])
			var rad := RADIUS * (1.25 if t == "boss" else 1.0)
			var bg := Color("1a2028")
			if visited:
				col = col.darkened(0.55)
			draw_circle(p, rad, bg)
			if reach.has(n["id"]):
				var pulse := 0.5 + 0.5 * sin(_blink * 4.0)
				draw_arc(p, rad + 6.0, 0, TAU, 40, Color(col, 0.4 + 0.5 * pulse), 4.0, true)
			if n["id"] == selected:
				draw_arc(p, rad + 11.0, 0, TAU, 40, Color("ffffff"), 3.0, true)
			elif n["id"] == _hover:
				draw_arc(p, rad + 11.0, 0, TAU, 40, Color("ffffff", 0.5), 2.0, true)
			draw_arc(p, rad, 0, TAU, 40, col, 3.0, true)
			var icon := _icon(n)
			var fs := 30 if t == "boss" else 26
			var tw := font.get_string_size(icon, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
			draw_string(font, p + Vector2(-tw.x / 2.0, fs * 0.36), icon, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col.lightened(0.2))
			# Seit 3.9.0: Erzfeind lauert hier (roter Totenkopf oben links)
			if n.has("rival") and not visited and not career.rival(str(n["rival"])).is_empty():
				var bp := p + Vector2(-rad * 0.8, -rad * 0.8)
				draw_circle(bp, 13.0, Color("8b1a1a"))
				draw_arc(bp, 13.0, 0, TAU, 24, Color("ff4d4d"), 2.0, true)
				var sw := font.get_string_size("☠", HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
				draw_string(font, bp + Vector2(-sw.x / 2.0, 6.5), "☠", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ffffff"))
			if n["id"] == career.position:
				var on := fmod(_blink, 1.0) < 0.65
				if on:
					draw_circle(p + Vector2(rad * 0.75, -rad * 0.75), 8.0, Color("ffd23f"))
	# Rate fällig nach jeder vierten Begegnung (Reihe 4, 8, 12)
	var every := int(career.cfg["rate_every"])
	for r in range(every - 1, career.rows.size(), every):
		var yr := row_y(r)
		draw_rect(Rect2(0, yr - RADIUS - 24, 54, 25), Color("251517", 0.94))
		draw_string(font, Vector2(6, yr - RADIUS - 6), "Rate", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ff9585"))


## Zeichen ohne Emoji, damit jede Schrift sie darstellen kann
func _icon(n: Dictionary) -> String:
	if n.get("campaign", false):
		return "»"
	match n["type"]:
		"start", "contract": return "⚔"
		"elite": return "☠"
		"event": return "!"
		"random": return "?"
		"workshop": return "W"
		"market", "mechmarket": return "⚙"
		"boss": return "♛"
	return "·"


func _node_at(pos: Vector2) -> String:
	if career == null:
		return ""
	for r in career.rows:
		for n in r:
			if node_pos(n).distance_to(pos) <= RADIUS + 12.0:
				return n["id"]
	return ""


var _press_id := ""


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var h := _node_at(event.position)
		if h != _hover:
			_hover = h
			if h != "":
				node_hovered.emit(h)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		# Seit 2.0.2 beim Loslassen auf derselben Station: Wischen über den Pfad wählt nichts aus
		var id := _node_at(event.position)
		if event.pressed:
			_press_id = id
		elif id != "" and id == _press_id:
			_press_id = ""
			selected = id
			node_tapped.emit(id)
			accept_event()
