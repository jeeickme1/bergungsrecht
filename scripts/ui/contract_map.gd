class_name ContractMap
extends Control
## Die drei Planeten sind Schaltflächen. Verträge auf derselben Welt teilen sich den Marker.
signal selected(world: String)
const CENTERS := [Vector2(0.18, 0.53), Vector2(0.49, 0.27), Vector2(0.82, 0.53)]
const PALETTE := [Color("de934b"), Color("93d9ef"), Color("ce7958")]
var current := ""


func _ready() -> void:
	custom_minimum_size.y = 256
	resized.connect(queue_redraw)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("0d191f"))
	CampaignArt.paint(self, Rect2(Vector2.ZERO, size), 3, 0.24, 0.8)
	for i in 16:
		var x := i * size.x / 16.0
		draw_line(Vector2(x, 0), Vector2(x, size.y), Color("93bcc8", 0.18))
	for i in 7:
		var y := i * size.y / 7.0
		draw_line(Vector2(0, y), Vector2(size.x, y), Color("93bcc8", 0.18))
	for i in 3:
		draw_dashed_line(CENTERS[i] * size, CENTERS[(i + 1) % 3] * size, Color("a7cdd5"), 2, 6)
	var destination := Act3.WORLDS.find(current)
	if destination > 0:
		draw_dashed_line(CENTERS[0] * size, CENTERS[destination] * size, Color("ffce79"), 3, 10)
	var font := get_theme_default_font()
	for i in 3:
		var p: Vector2 = CENTERS[i] * size
		var col: Color = PALETTE[i]
		var active: bool = current == Act3.WORLDS[i]
		draw_circle(p, 40, Color("11242d"))
		draw_circle(p, 31, col.darkened(0.7))
		# Beleuchtete Halbkugel und schmale Wolkenbänder
		for row in range(-29, 30):
			var w := sqrt(900.0 - row * row)
			var tint := col.darkened(0.15 + 0.1 * sin(row * 0.6 + i))
			draw_line(p + Vector2(-w, row), p + Vector2(w * (0.56 - 0.01 * row), row), tint, 1.6)
		draw_arc(p, 31, 0, TAU, 56, col, 1.6, true)
		draw_arc(p, 40, 0, TAU, 60, Color("ffd16e") if active else Color("476471"), 3 if active else 1.5, true)
		if active:
			for d in 4:
				draw_arc(p, 48, d * PI / 2 - 0.28, d * PI / 2 + 0.28, 12, Color("ffc357"), 3, true)
		draw_rect(Rect2(p + Vector2(-64, 51), Vector2(128, 50)), Color("0b151a"))
		draw_string(font, p + Vector2(-64, 72), Act3.WORLDS[i], HORIZONTAL_ALIGNMENT_CENTER, 128, 18, Color("ffce79") if active else Color("bef0fc"))
		var route := "%d T · %s" % [Act3.DAYS[i], Career.money(Act3.FARES[i])] if i else "Heimatbasis"
		draw_string(font, p + Vector2(-64, 94), route, HORIZONTAL_ALIGNMENT_CENTER, 128, 15, Color("c1d5dc"))
	draw_rect(Rect2(Vector2.ZERO, size), Color("426277"), false, 2)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		for i in 3:
			if Rect2(CENTERS[i] * size - Vector2(70, 53), Vector2(140, 155)).has_point(event.position):
				accept_event()
				selected.emit(Act3.WORLDS[i])
				return
