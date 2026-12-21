class_name TouchScroll
extends Control
## Seit 2.0.2: Scrollen mit dem Finger statt mit Scrollbalken.
## - Wischen geht überall in einer Liste, auch auf Knöpfen. Ab DRAG_START Pixeln Bewegung wird gescrollt,
##   der Knopf unter dem Finger löst dann nicht aus. Ein kurzes Tippen bleibt ein Knopfdruck.
## - Nach schnellem Wischen läuft die Liste mit Schwung nach.
## - Die Scrollbalken sind ausgeblendet. Beim Wischen zeigt ein schmaler Strich am Rand die Position
##   (nicht beim automatischen Mitlaufen des Protokolls).
## Liegt als letztes Kind über allem und lässt alle Eingaben durch (mouse_filter IGNORE); die Gesten
## werden in _input erkannt.

const DRAG_START := 14.0
## Abbremsen des Schwungs (je Sekunde, exponentiell)
const FRICTION := 4.0
const MIN_SPEED := 40.0
const MAX_SPEED := 6000.0
## So lange bleibt der Positionsstrich nach dem Scrollen sichtbar (Sekunden)
const SHOW_TIME := 0.9

## Ebenen von unten nach oben; gescrollt wird nur in der obersten sichtbaren
var layers: Array = []

var _sc: Control = null
var _press := Vector2.ZERO
var _ref := Vector2.ZERO
var _start_value := 0.0
var _dragging := false
var _velocity := 0.0
var _last_y := 0.0
var _last_t := 0
var _coast: Control = null
var _show_for: Control = null
var _show_t := 0.0
var _synth := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Für jede neue Liste: Balken ausblenden, eingebautes Ziehen abschalten (das übernimmt dieses Skript)
func setup(n: Node) -> void:
	if not is_instance_valid(n):
		return
	if n is ScrollContainer:
		var sc: ScrollContainer = n
		sc.scroll_deadzone = 100000
		if sc.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
			sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		if sc.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
			sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	elif n is RichTextLabel:
		var vb: VScrollBar = (n as RichTextLabel).get_v_scroll_bar()
		vb.modulate = Color(1, 1, 1, 0)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE


static func _vbar(c: Control) -> ScrollBar:
	if c is ScrollContainer:
		return (c as ScrollContainer).get_v_scroll_bar()
	if c is RichTextLabel:
		return (c as RichTextLabel).get_v_scroll_bar()
	return null


static func _scrollable(c: Control) -> bool:
	var b := _vbar(c)
	if b == null:
		return false
	if c is ScrollContainer and (c as ScrollContainer).vertical_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED:
		return false
	if c is RichTextLabel and not (c as RichTextLabel).scroll_active:
		return false
	return b.max_value - b.page > 1.0


static func scroll_value(c: Control) -> float:
	return _vbar(c).value


static func set_scroll(c: Control, v: float) -> void:
	var b := _vbar(c)
	b.value = clampf(v, 0.0, maxf(0.0, b.max_value - b.page))


## Oberste scrollbare Liste unter dem Punkt (Bildschirmkoordinaten)
func find_at(pos: Vector2) -> Control:
	var top: Control = null
	for l in layers:
		if is_instance_valid(l) and (l as Control).visible and (l as Control).get_child_count() > 0:
			top = l
	if top == null:
		return null
	return _walk(top, pos, null)


func _walk(n: Node, pos: Vector2, best: Control) -> Control:
	for ch in n.get_children():
		var c := ch as Control
		if c == null or not c.visible:
			continue
		if (c is ScrollContainer or c is RichTextLabel) and c.get_global_rect().has_point(pos) and _scrollable(c):
			best = c
		best = _walk(c, pos, best)
	return best


func _input(event: InputEvent) -> void:
	if _synth:
		return
	# Mausrad (am Rechner): scrollt wie gewohnt, der Strich zeigt die Position
	if event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		var w := find_at(event.position)
		if w != null:
			_show.call_deferred(w)
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_coast = null
			_velocity = 0.0
			_dragging = false
			_sc = find_at(event.position)
			_press = event.position
			_last_y = event.position.y
			_last_t = Time.get_ticks_msec()
		else:
			if _dragging and is_instance_valid(_sc):
				get_viewport().set_input_as_handled()
				# Schwung nur, wenn der Finger beim Loslassen noch in Bewegung war
				if Time.get_ticks_msec() - _last_t < 90 and absf(_velocity) > MIN_SPEED:
					_coast = _sc
				_show(_sc)
			_sc = null
			_dragging = false
		return
	if event is InputEventMouseMotion and _sc != null and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		if not is_instance_valid(_sc):
			_sc = null
			return
		var d: Vector2 = event.position - _press
		if not _dragging and absf(d.y) > DRAG_START and absf(d.y) > absf(d.x):
			_dragging = true
			_ref = event.position
			_start_value = scroll_value(_sc)
			_cancel_press()
		if _dragging:
			set_scroll(_sc, _start_value - (event.position.y - _ref.y))
			var now := Time.get_ticks_msec()
			var dt := (now - _last_t) / 1000.0
			if dt > 0.0:
				var inst: float = -(event.position.y - _last_y) / dt
				_velocity = clampf(lerpf(_velocity, inst, 0.6), -MAX_SPEED, MAX_SPEED)
			_last_y = event.position.y
			_last_t = now
			_show(_sc)
			get_viewport().set_input_as_handled()


## Der Knopf unter dem Finger soll nicht auslösen: Bewegung und Loslassen weit außerhalb nachschieben.
## Knöpfe lösen erst beim Loslassen aus, und nur, wenn der Finger noch auf ihnen liegt.
func _cancel_press() -> void:
	var far := Vector2(-100000, -100000)
	var mm := InputEventMouseMotion.new()
	mm.position = far
	mm.global_position = far
	mm.button_mask = MOUSE_BUTTON_MASK_LEFT
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.pressed = false
	mb.position = far
	mb.global_position = far
	_synth = true
	get_viewport().push_input(mm)
	get_viewport().push_input(mb)
	_synth = false


func _show(c: Control) -> void:
	_show_for = c
	_show_t = SHOW_TIME
	queue_redraw()


func _process(delta: float) -> void:
	if _coast != null:
		if not is_instance_valid(_coast) or not _coast.is_visible_in_tree():
			_coast = null
		else:
			var before := scroll_value(_coast)
			set_scroll(_coast, before + _velocity * delta)
			_velocity *= exp(-FRICTION * delta)
			if absf(_velocity) < MIN_SPEED or is_equal_approx(before, scroll_value(_coast)):
				_coast = null
			_show(_coast if _coast != null else _show_for)
	if _show_t > 0.0:
		_show_t -= delta
		queue_redraw()


func _draw() -> void:
	if _show_t <= 0.0 or not is_instance_valid(_show_for) or not _show_for.is_visible_in_tree():
		return
	var b := _vbar(_show_for)
	if b == null or b.max_value - b.page <= 1.0:
		return
	var inv := get_global_transform().affine_inverse()
	var r := _show_for.get_global_rect()
	var p0: Vector2 = inv * r.position
	var p1: Vector2 = inv * r.end
	var h := p1.y - p0.y
	var len := maxf(28.0, h * b.page / b.max_value)
	var y := p0.y + (h - len) * b.value / (b.max_value - b.page)
	var a := clampf(_show_t / 0.35, 0.0, 1.0) * 0.55
	var bar := Rect2(Vector2(p1.x - 7, y), Vector2(4, len))
	draw_rect(bar, Color(1, 1, 1, a))
