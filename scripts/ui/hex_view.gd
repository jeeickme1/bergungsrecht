class_name HexView
extends Control
## Zeichnet die Hexkarte mit Gelände und allen Mechs (Teamfarbe, Nummer, Ausrichtung, Torsodrehung),
## dazu für den gewählten Mech Feuerbogen, erreichbare Felder und die Sichtlinie zum Ziel.
## Meldet angetippte Felder.
## Seit 2.0.0: Token-Bilder der Modelle, Zoom (zwei Finger, Mausrad) und Verschieben (ein Finger);
## im Standard so gezoomt, dass alle Kombattanten zu sehen sind.

signal hex_tapped(pos: Vector2i)
## Seit 1.0.1: Umgebungssymbol in der Ecke angetippt
signal env_tapped(env: String)
## Seit 3.2.0: grafische Wiedergabe fertig (oder übersprungen)
signal anim_done
## Seit 3.4.0: ein Ereignis der Wiedergabe beginnt
signal anim_event(e: Dictionary)

var map: HexMap
var units: Array = []
## Seit 2.5.0: für Auftragsmarken (Ziel, Aufklärungsfelder, Gebiet)
var combat: Combat
var selected_uid := -1
var aim_uid := -1
## Einheiten, die noch eine Eingabe brauchen (gelber Ring)
var pending: Dictionary = {}
## erreichbare Felder: Vector2i -> true
var reach: Dictionary = {}
## Reichweite einer angetippten fremden oder schon bewegten Einheit
var foe_reach: Dictionary = {}
## Umgebung (Defs.ENV): färbt den Boden
var env := "normal"
## Seit 3.12.0: Wappen der Truppe als Abzeichen auf den eigenen Einheiten ("" = keins)
var crest := ""
const ENV_TINT := {"desert": Color("c8a464"), "ice": Color("e4eef4"), "swamp": Color("3d4a2c"), "volcano": Color("5c3a2e"),
	"rain": Color("5d6f80"), "storm": Color("77786a"), "night": Color("10161f"), "mountains": Color("6b6458")}
## Umgebungssymbol oben links (Größe in Pixeln)
const ENV_ICON := 44.0
var _env_tex: Texture2D
var _env_tex_id := ""
var selected := Vector2i(-1, -1)
var selected_facing := -1
var los_state := "clear"   # clear, partial, blocked

const COL_CLEAR := Color("4f5a3f")
const COL_LIGHT := Color("3f6b34")
const COL_HEAVY := Color("26492a")
const COL_WATER := Color("2f5f8a")
const COL_STREET := Color("4a4d50")
const COL_RUBBLE := Color("5c5348")
## Gebäude nach Klasse (leicht bis gehärtet)
const COL_BUILDING := [Color("000000"), Color("9aa0a8"), Color("7b828c"), Color("5d646e"), Color("454b53")]

var _s := 20.0
var _origin := Vector2.ZERO

## Zoom: Faktor über dem Maßstab, bei dem die ganze Karte passt; Mitte der Ansicht in Kartenkoordinaten
var zoom := 1.0
var _center := Vector2.ZERO
var _base_s := 20.0
## true, sobald der Spieler selbst zoomt oder schiebt: dann passt sich die Ansicht nicht mehr selbst an
var user_zoomed := false
var _need_fit := true
## Rand um die Kombattanten beim Einpassen (Kartenkoordinaten, 1 Feld ≈ 1,5)
const FIT_MARGIN := 2.6
## Engster Zoom: etwa so viele Kartenkoordinaten in der Breite (≈ 3–4 Felder)
const MIN_VIEW_W := 5.5
## Ab dieser Fingerbewegung (Pixel) ist ein Druck kein Tippen mehr, sondern Verschieben
const DRAG_START := 18.0
const ALL_BTN := Vector2(132, 42)
var _touches: Dictionary = {}
var _pinch_d := 0.0
var _pinch_mid := Vector2.ZERO
var _multi := false
var _pressing := false
var _dragged := false
var _press_pos := Vector2.ZERO
var _last_drag := Vector2.ZERO
## Token-Bilder je Modell (müssen gehalten werden, bis gezeichnet ist)
var _tex: Dictionary = {}
## Seit 3.2.0: laufende Wiedergabe: [{k, a, t, start, dur, ...}], Zeit seit Beginn, Ende
var _anim: Array = []
var _anim_t := 0.0
var _anim_end := 0.0
var anim_playing := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	resized.connect(func():
		if not user_zoomed:
			_need_fit = true
		queue_redraw())


## Karte in Kartenkoordinaten (HexMap.center), samt Rand
func _map_rect() -> Rect2:
	var w := 1.5 * (map.width - 1) + 2.0
	var h := sqrt(3.0) * (map.height + 0.5)
	# etwas Rand, damit Token, Pfeile und Nummern am Kartenrand nicht abgeschnitten werden
	return Rect2(Vector2(-1.0, -sqrt(3.0) * 0.5), Vector2(w, h)).grow(0.55)


## Seit 2.0.2: oben ein Streifen für Umgebungssymbol und -beschreibung, die Karte beginnt darunter
const ENV_STRIP := 66.0


func _top() -> float:
	return ENV_STRIP if env != "normal" and Defs.ENV.has(env) else 0.0


## Kartenbereich ohne den Streifen oben
func _view() -> Vector2:
	return Vector2(size.x, maxf(1.0, size.y - _top()))


func _layout() -> void:
	if map == null:
		return
	var r := _map_rect()
	var v := _view()
	_base_s = maxf(0.01, minf(v.x / r.size.x, v.y / r.size.y))
	if _need_fit and size.x > 1 and size.y > 1:
		_need_fit = false
		_fit()
	elif not user_zoomed and size.x > 1 and _unit_outside():
		_fit()
	zoom = clampf(zoom, 1.0, max_zoom())
	_s = _base_s * zoom
	_clamp_center()
	_origin = Vector2(0, _top()) + v * 0.5 - _center * _s


func max_zoom() -> float:
	return maxf(1.0, size.x / MIN_VIEW_W / _base_s)


## Ansicht so einpassen, dass alle aktiven Einheiten mit etwas Rand zu sehen sind
func _fit() -> void:
	var box := Rect2()
	var first := true
	for u in units:
		var m: Mech = u
		if m.is_out():
			continue
		var c := HexMap.center(m.pos)
		if first:
			box = Rect2(c, Vector2.ZERO)
			first = false
		else:
			box = box.expand(c)
	if first:
		zoom = 1.0
		_center = _map_rect().get_center()
		return
	box = box.grow(FIT_MARGIN)
	var v := _view()
	zoom = clampf(minf(v.x / (box.size.x * _base_s), v.y / (box.size.y * _base_s)), 1.0, max_zoom())
	_center = box.get_center()


func _clamp_center() -> void:
	var r := _map_rect()
	var half := _view() * 0.5 / _s
	for i in 2:
		if r.size[i] <= half[i] * 2.0:
			_center[i] = r.get_center()[i]
		else:
			_center[i] = clampf(_center[i], r.position[i] + half[i], r.end[i] - half[i])


func _unit_outside() -> bool:
	var view := Rect2(Vector2(0, _top()), _view()).grow(-_s * 0.3)
	for u in units:
		var m: Mech = u
		if not m.is_out() and not view.has_point(hex_center(m.pos)):
			return true
	return false


## Neues Gefecht: Ansicht wieder selbst einpassen
func reset_view() -> void:
	user_zoomed = false
	_need_fit = true
	_touches.clear()
	_multi = false
	_pressing = false
	queue_redraw()


## Rundenbeginn: neu einpassen, solange der Spieler nicht selbst gezoomt hat
func new_round() -> void:
	if not user_zoomed:
		_need_fit = true
		queue_redraw()


## Knopf „Alle zeigen“
func show_all() -> void:
	user_zoomed = false
	_need_fit = true
	queue_redraw()


## Zoomen um einen Bildschirmpunkt, der dabei an seiner Stelle bleibt
func zoom_at(screen_pt: Vector2, factor: float) -> void:
	if map == null:
		return
	_layout()
	var mp := (screen_pt - _origin) / _s
	zoom = clampf(zoom * factor, 1.0, max_zoom())
	_s = _base_s * zoom
	_center = mp - (screen_pt - Vector2(0, _top()) - _view() * 0.5) / _s
	_clamp_center()
	user_zoomed = true
	queue_redraw()


func pan(delta: Vector2) -> void:
	if map == null:
		return
	_layout()
	_center -= delta / _s
	_clamp_center()
	user_zoomed = true
	queue_redraw()


func hex_center(p: Vector2i) -> Vector2:
	return _origin + HexMap.center(p) * _s


func _hex_points(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 6:
		var a := deg_to_rad(60.0 * i)
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts


func _dir_vec(dir: int) -> Vector2:
	var a := deg_to_rad(dir * 60.0)
	return Vector2(sin(a), -cos(a))


func _unit(uid: int) -> Mech:
	for u in units:
		if (u as Mech).uid == uid:
			return u
	return null


func _draw() -> void:
	if map == null:
		return
	_layout()
	var font := get_theme_default_font()
	var fs := int(clampf(_s * 0.45, 9, 16))
	for y in map.height:
		for x in map.width:
			var p := Vector2i(x, y)
			var c := hex_center(p)
			var t := map.t_at(p)
			var col := COL_STREET if map.city and t == HexMap.T.CLEAR else COL_CLEAR
			match t:
				HexMap.T.LIGHT_WOODS: col = COL_LIGHT
				HexMap.T.HEAVY_WOODS: col = COL_HEAVY
				HexMap.T.WATER: col = COL_WATER
				HexMap.T.BUILDING, HexMap.T.RUBBLE: col = COL_RUBBLE if t == HexMap.T.RUBBLE else COL_STREET
			if ENV_TINT.has(env):
				col = col.lerp(ENV_TINT[env], 0.5 if env == "night" else 0.4)
			var l := map.lvl(p)
			var wd := map.depth_at(p)
			if wd >= 2:
				col = col.darkened(0.2 * (wd - 1))
			if l > 0:
				col = col.lightened(0.16 * l)
			elif l < 0:
				col = col.darkened(0.22 * -l)
			var pts := _hex_points(c, _s * 0.98)
			draw_colored_polygon(pts, col)
			if reach.has(p):
				draw_colored_polygon(pts, Color(0.5, 0.85, 1.0, 0.28))
			elif foe_reach.has(p):
				draw_colored_polygon(pts, Color(1.0, 0.35, 0.3, 0.22))
			var outline := pts.duplicate()
			outline.append(pts[0])
			draw_polyline(outline, Color(0, 0, 0, 0.45), 1.0)
			if t == HexMap.T.LIGHT_WOODS or t == HexMap.T.HEAVY_WOODS:
				var n := 2 if t == HexMap.T.LIGHT_WOODS else 4
				for i in n:
					var off := Vector2(cos(i * 2.1 + 0.4), sin(i * 2.1 + 0.4)) * _s * 0.42
					draw_circle(c + off, _s * 0.18, col.darkened(0.35))
			elif t == HexMap.T.BUILDING:
				_draw_building(p, c, font, fs)
			elif t == HexMap.T.RUBBLE:
				for i in 5:
					var off := Vector2(cos(i * 1.7 + 0.3), sin(i * 1.7 + 0.3)) * _s * (0.2 + 0.08 * i)
					var q := PackedVector2Array([c + off + Vector2(-_s * 0.12, _s * 0.08), c + off + Vector2(0, -_s * 0.12),
						c + off + Vector2(_s * 0.13, _s * 0.06)])
					draw_colored_polygon(q, Color("8b8172"))
			elif t == HexMap.T.WATER:
				for i in 2:
					var yy := c.y - _s * 0.15 + i * _s * 0.3
					draw_line(Vector2(c.x - _s * 0.35, yy), Vector2(c.x + _s * 0.35, yy), Color(1, 1, 1, 0.35), 1.5)
				# Seit 2.3.0: Tiefe ab 2 unten rechts (T2, T3)
				if wd >= 2:
					draw_string(font, c + Vector2(_s * 0.1, _s * 0.7), "T%d" % wd, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
						Color(0.75, 0.9, 1.0, 0.95))
			if l != 0:
				draw_string(font, c + Vector2(-_s * 0.75, -_s * 0.25), str(l), HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
					Color(1, 1, 0.8, 0.9) if l > 0 else Color(0.75, 0.85, 1.0, 0.9))
			if l < 0:
				draw_arc(c, _s * 0.55, 0, TAU, 18, Color(0, 0, 0, 0.35), 2.0)
			# Seit 3.9.0: Feuer
			if map.burning(p):
				_draw_fire(c)
	_draw_smoke()
	_draw_mission_area(font)
	# Zielfeld der Bewegung
	if selected.x >= 0:
		var sp := _hex_points(hex_center(selected), _s * 0.9)
		sp.append(sp[0])
		draw_polyline(sp, Color("ffd23f"), 3.0)
		if selected_facing >= 0:
			_draw_arrow(hex_center(selected), selected_facing, Color(1, 0.82, 0.25, 0.85), _s * 0.75)
	var sel := _unit(selected_uid)
	var aim := _unit(aim_uid)
	if sel != null and not sel.is_out():
		var pc := hex_center(sel.pos)
		_draw_arcs(sel, pc)
		if aim != null and not aim.is_out():
			_draw_arcs(aim, hex_center(aim.pos))
			var lc := Color("52b788")
			if los_state == "partial":
				lc = Color("ffd23f")
			elif los_state == "blocked":
				lc = Color("ff6b6b")
			draw_dashed_line(pc, hex_center(aim.pos), lc, 2.0, 8.0)
	for u in units:
		var m: Mech = u
		# Seit 3.7.0: Geflohene und Zurückgezogene haben das Schlachtfeld verlassen, kein Wrack
		if m.is_out() and not m.has_meta("fled"):
			_draw_wreck(m)
	for u in units:
		var m: Mech = u
		if not m.is_out():
			_draw_mech(m, font)
	_draw_target_mark()
	_draw_rival_marks()
	_draw_weather()
	_draw_env_icon()
	if user_zoomed:
		_draw_all_button(font)
	if anim_playing:
		_draw_anim(font)
	_draw_banner(font)


# --- Seit 3.12.0: Initiative-Banner zu Beginn jeder Runde ------------------

var banner_lines: Array = []
var banner_col := Color("ffd23f")
var banner_a := 0.0:
	set(v):
		banner_a = v
		queue_redraw()
var _banner_tw: Tween


## Banner oben auf der Karte zeigen; blendet nach ein paar Sekunden aus. Antippen der Karte geht weiter.
func show_banner(lines: Array, col: Color) -> void:
	banner_lines = lines
	banner_col = col
	if _banner_tw != null:
		_banner_tw.kill()
	banner_a = 1.0
	_banner_tw = create_tween()
	_banner_tw.tween_interval(2.6)
	_banner_tw.tween_property(self, "banner_a", 0.0, 0.8)


func _draw_banner(font: Font) -> void:
	if banner_a <= 0.01 or banner_lines.is_empty():
		return
	var fs0 := 26
	var fs1 := 17
	var w := 0.0
	for i in banner_lines.size():
		w = maxf(w, font.get_string_size(banner_lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs0 if i == 0 else fs1).x)
	# Zu breit für die Karte: Schrift verkleinern
	if w + 40 > size.x - 16:
		var f := (size.x - 56) / maxf(1.0, w)
		fs0 = int(fs0 * f)
		fs1 = maxi(11, int(fs1 * f))
		w *= f
	w = minf(size.x - 16, w + 40)
	var h := 22.0 + fs0 + (banner_lines.size() - 1) * (fs1 + 8)
	var r := Rect2(Vector2((size.x - w) / 2.0, 14), Vector2(w, h))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.1, 0.9 * banner_a)
	sb.border_color = Color(banner_col, banner_a)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	draw_style_box(sb, r)
	var y := r.position.y + 10 + fs0 * 0.85
	for i in banner_lines.size():
		var fs := fs0 if i == 0 else fs1
		var col := Color(banner_col, banner_a) if i == 0 else Color(0.85, 0.88, 0.9, banner_a)
		draw_string(font, Vector2(r.position.x + 10, y), banner_lines[i], HORIZONTAL_ALIGNMENT_CENTER, w - 20, fs, col)
		y += fs1 + 8


## Seit 2.5.0: Gebäude als Block, heller je Stufe, Höhe als Zahl, Festigkeit als Balken unten
func _draw_building(p: Vector2i, c: Vector2, font: Font, fs: int) -> void:
	var i := map.idx(p)
	var k: int = map.bclass[i]
	var h: int = map.bheight[i]
	var col: Color = COL_BUILDING[k].lightened(0.06 * (h - 1))
	if ENV_TINT.has(env):
		col = col.lerp(ENV_TINT[env], 0.5 if env == "night" else 0.3)
	var pts := _hex_points(c, _s * 0.78)
	draw_colored_polygon(pts, col)
	var ol := pts.duplicate()
	ol.append(pts[0])
	draw_polyline(ol, Color(0, 0, 0, 0.7), 2.0)
	# Fenster
	for wx in [-1, 1]:
		for wy in [-1, 1]:
			draw_rect(Rect2(c + Vector2(wx * _s * 0.28 - _s * 0.08, wy * _s * 0.22 - _s * 0.06), Vector2(_s * 0.16, _s * 0.12)),
				Color(0.1, 0.12, 0.15, 0.55))
	draw_string(font, c + Vector2(-_s * 0.5, fs * 0.36), str(h), HORIZONTAL_ALIGNMENT_CENTER, _s, fs, Color(1, 1, 1, 0.95))
	var full: int = Defs.BUILDING_CF[k]
	if full > 0 and map.cf[i] < full:
		var w := _s * 1.0
		var frac := float(map.cf[i]) / full
		var y := c.y + _s * 0.55
		draw_rect(Rect2(Vector2(c.x - w * 0.5, y), Vector2(w, _s * 0.12)), Color(0, 0, 0, 0.7))
		draw_rect(Rect2(Vector2(c.x - w * 0.5, y), Vector2(w * frac, _s * 0.12)), Color("ffb703") if frac > 0.4 else Color("ff6b6b"))


## Seit 2.5.0: Gebiet (Stellung halten) gelb, Aufklärungsfelder als Raute (erkundet grün)
func _draw_mission_area(font: Font) -> void:
	if combat == null:
		return
	for hp in combat.hold_area:
		var q: Vector2i = hp
		if not map.in_bounds(q):
			continue
		var pts := _hex_points(hex_center(q), _s * 0.98)
		draw_colored_polygon(pts, Color(1.0, 0.85, 0.2, 0.22))
		pts.append(pts[0])
		draw_polyline(pts, Color(1.0, 0.85, 0.2, 0.85), 2.0)
	for o in combat.objectives:
		var c := hex_center(o["pos"])
		var r := _s * 0.62
		var dia := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0), c + Vector2(0, -r)])
		var col := Color("52b788") if o["done"] else Color("ffb703")
		draw_polyline(dia, Color(0, 0, 0, 0.8), 5.0)
		draw_polyline(dia, col, 3.0)
		var fs := int(clampf(_s * 0.6, 10, 20))
		draw_string(font, c + Vector2(-r, fs * 0.36), "✓" if o["done"] else "?", HORIZONTAL_ALIGNMENT_CENTER, r * 2, fs, col)


## Seit 2.5.0: Attentat, das Ziel trägt ein rotes Fadenkreuz
func _draw_target_mark() -> void:
	if combat == null or combat.target_uid < 0:
		return
	var t := combat.unit(combat.target_uid)
	if t == null or t.is_out():
		return
	var c := hex_center(t.pos)
	var r := _s * 0.95
	draw_arc(c, r, 0, TAU, 36, Color(0, 0, 0, 0.8), 5.0, true)
	draw_arc(c, r, 0, TAU, 36, Color("ff4d4d"), 2.5, true)
	for d in 4:
		var v := Vector2.from_angle(d * PI / 2.0)
		draw_line(c + v * r * 0.8, c + v * r * 1.2, Color("ff4d4d"), 3.0)


## Seit 3.9.0: Erzfeind mit doppeltem roten Ring und Totenkopf
func _draw_rival_marks() -> void:
	if combat == null:
		return
	var font := get_theme_default_font()
	for u in combat.units:
		var m: Mech = u
		if not m.has_meta("rival") or m.is_out():
			continue
		var c := hex_center(m.pos)
		var r := _s * 0.92
		draw_arc(c, r, 0, TAU, 36, Color(0, 0, 0, 0.8), 6.0, true)
		draw_arc(c, r, 0, TAU, 36, Color("ff2d2d"), 3.0, true)
		draw_arc(c, r * 1.12, 0, TAU, 36, Color("ff2d2d", 0.6), 1.5, true)
		# Abzeichen oben links (wie auf dem Pfad): dunkelrot mit weißem Totenkopf
		var bp := c + Vector2(-r * 0.7, -r * 0.7)
		var br := clampf(_s * 0.3, 7.0, 13.0)
		draw_circle(bp, br, Color("8b1a1a"))
		draw_arc(bp, br, 0, TAU, 20, Color("ff4d4d"), 1.5, true)
		var fs := int(br * 1.4)
		var sw := font.get_string_size("☠", HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		draw_string(font, bp + Vector2(-sw.x / 2.0, fs * 0.36), "☠", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("ffffff"))


## Leichtes Wetter über der Karte (fest verteilt, damit nichts flackert)
func _draw_weather() -> void:
	if env == "normal" or env == "mountains":
		return
	var r := RandomNumberGenerator.new()
	r.seed = 4711
	var area := size
	match env:
		"rain", "storm":
			var n := 70 if env == "rain" else 110
			var col := Color("9fc3e6", 0.22) if env == "rain" else Color("c9d3dc", 0.26)
			var d := Vector2(-6, 18) if env == "rain" else Vector2(-14, 16)
			for i in n:
				var p := Vector2(r.randf() * area.x, r.randf() * area.y)
				draw_line(p, p + d, col, 1.5, true)
		"ice":
			for i in 90:
				var p := Vector2(r.randf() * area.x, r.randf() * area.y)
				draw_circle(p, r.randf_range(1.2, 2.6), Color(1, 1, 1, 0.35))
		"desert":
			for i in 120:
				var p := Vector2(r.randf() * area.x, r.randf() * area.y)
				draw_line(p, p + Vector2(10, 1), Color("e8cf9a", 0.18), 1.0)
		"volcano":
			for i in 50:
				var p := Vector2(r.randf() * area.x, r.randf() * area.y)
				draw_circle(p, r.randf_range(1.0, 2.2), Color("ff8a3d", 0.45))
		"swamp":
			for i in 14:
				var p := Vector2(r.randf() * area.x, r.randf() * area.y)
				draw_circle(p, r.randf_range(30, 60), Color("cfe0c0", 0.05))
		"night":
			# dunkler Rand, die Mitte bleibt lesbar
			var w := minf(area.x, area.y) * 0.12
			var c := Color(0, 0, 0, 0.28)
			draw_rect(Rect2(0, 0, area.x, w), c)
			draw_rect(Rect2(0, area.y - w, area.x, w), c)
			draw_rect(Rect2(0, w, w, area.y - 2 * w), c)
			draw_rect(Rect2(area.x - w, w, w, area.y - 2 * w), c)


## Umgebungssymbol oben links, antippbar
func _draw_env_icon() -> void:
	# Die Textur muss gehalten werden, bis gezeichnet ist (sonst wird sie freigegeben und erscheint weiß)
	if _env_tex_id != env:
		_env_tex_id = env
		_env_tex = Rich.env_icon(env)
	var tex := _env_tex
	if tex == null:
		return
	if _top() > 0:
		draw_rect(Rect2(0, 0, size.x, _top()), Color("11151a", 0.82))
	var c := Vector2(8, 8) + Vector2(ENV_ICON, ENV_ICON) * 0.5
	draw_circle(c, ENV_ICON * 0.62, Color(0, 0, 0, 0.6))
	draw_arc(c, ENV_ICON * 0.62, 0, TAU, 32, Color("7fd1ff", 0.8), 2.0, true)
	draw_texture_rect(tex, Rect2(Vector2(8, 8) + Vector2(ENV_ICON, ENV_ICON) * 0.1, Vector2(ENV_ICON, ENV_ICON) * 0.8), false)
	_draw_env_text()


## Seit 2.0.2: kurze Beschreibung der Umgebung neben dem Symbol (antippen zeigt sie groß)
func _draw_env_text() -> void:
	var e: Dictionary = Defs.ENV.get(env, {})
	if e.is_empty() or env == "normal":
		return
	var font := get_theme_default_font()
	var x0 := 8.0 + ENV_ICON * 1.25 + 6.0
	var maxw := size.x - x0 - 8.0
	if maxw < 80:
		return
	var pad := 6.0
	var fs1 := 15
	var fs2 := 13
	var name: String = e["name"]
	var text: String = e["text"]
	var w1 := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs1).x
	var w2 := minf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x, maxw - 2 * pad)
	var tw := maxf(w1, w2)
	var h2 := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, tw + 1, fs2).y
	var h1 := font.get_height(fs1)
	var box := Rect2(Vector2(x0, 4), Vector2(tw + 2 * pad, h1 + h2 + 2 * pad))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.62)
	sb.set_corner_radius_all(8)
	draw_style_box(sb, box)
	draw_string(font, box.position + Vector2(pad, pad + font.get_ascent(fs1)), name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs1, Color("7fd1ff"))
	draw_multiline_string(font, box.position + Vector2(pad, pad + h1 + font.get_ascent(fs2)), text, HORIZONTAL_ALIGNMENT_LEFT,
		tw + 1, fs2, -1, Color(0.92, 0.92, 0.92))


func _env_text_hit(p: Vector2) -> bool:
	return _top() > 0 and p.y < _top()


func _all_rect() -> Rect2:
	# unten rechts, oben steht die Umgebung
	return Rect2(size - ALL_BTN - Vector2(8, 8), ALL_BTN)


func _draw_all_button(font: Font) -> void:
	var r := _all_rect()
	draw_rect(r, Color(0, 0, 0, 0.68))
	draw_rect(r, Color("7fd1ff", 0.85), false, 2.0)
	draw_string(font, r.position + Vector2(0, r.size.y * 0.5 + 6), "Alle zeigen", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 17, Color.WHITE)


func _env_icon_hit(p: Vector2) -> bool:
	return env != "normal" and Rich.env_icon(env) != null and p.distance_to(Vector2(8, 8) + Vector2(ENV_ICON, ENV_ICON) * 0.5) <= ENV_ICON * 0.7


## Feuerbögen nach der Torso-Ausrichtung: durchgezogen der vordere Bogen (Torso, Kopf),
## gestrichelt die Grenze der Armbögen (Armwaffen schießen nach vorn und zu ihrer Seite).
func _draw_arcs(m: Mech, pc: Vector2) -> void:
	var tf := m.torso_facing()
	var col := Color(0.5, 0.7, 1.0, 0.45) if m.team == 0 else Color(1.0, 0.55, 0.5, 0.45)
	for side in [-1, 1]:
		var v := _dir_vec(tf).rotated(deg_to_rad(60.0 * side))
		draw_line(pc, pc + v * _s * 6.0, col, 2.0)
		var arm := "RA" if side > 0 else "LA"
		if _arm_has_weapon(m, arm):
			var va := _dir_vec(tf).rotated(deg_to_rad(120.0 * side))
			draw_dashed_line(pc, pc + va * _s * 5.0, Color(col, 0.6), 2.0, 6.0)


func _arm_has_weapon(m: Mech, zone: String) -> bool:
	if not m.zones.has(zone):
		return false
	for w in m.weapons():
		if w["zone"] == zone:
			return true
	return false


## Seit 3.9.0: Flammen im Feld (drei Zungen, rot-orange-gelb)
func _draw_fire(c: Vector2) -> void:
	draw_colored_polygon(_hex_points(c, _s * 0.9), Color(1.0, 0.35, 0.05, 0.22))
	for k in 3:
		var bx := c.x + (k - 1) * _s * 0.32
		var by := c.y + _s * 0.38
		var hgt := _s * (0.55 if k == 1 else 0.4)
		var w := _s * 0.17
		draw_colored_polygon(PackedVector2Array([Vector2(bx - w, by), Vector2(bx, by - hgt), Vector2(bx + w, by)]), Color("ff5a1f"))
		draw_colored_polygon(PackedVector2Array([Vector2(bx - w * 0.5, by), Vector2(bx, by - hgt * 0.55), Vector2(bx + w * 0.5, by)]), Color("ffd23f"))


## Seit 3.9.0: Rauch als graue Schwaden, dichter Rauch kräftiger
func _draw_smoke() -> void:
	if map.smoke.size() != map.width * map.height:
		return
	for i in map.smoke.size():
		var lv: int = map.smoke[i]
		if lv <= 0:
			continue
		var c := hex_center(Vector2i(i % map.width, i / map.width))
		var a := 0.22 if lv == 1 else 0.4
		for k in 3:
			var off := Vector2(cos(k * 2.1 + 1.0), sin(k * 2.1 + 1.0)) * _s * 0.3 + Vector2(0, -_s * 0.2)
			draw_circle(c + off, _s * (0.32 + 0.06 * k), Color(0.72, 0.72, 0.72, a))


func _draw_wreck(m: Mech) -> void:
	var c := hex_center(m.pos)
	var col: Color = Defs.TEAM_COLORS[m.team].darkened(0.6)
	draw_circle(c, _s * 0.5, col)
	var tex := _token_tex(m.id)
	if tex != null:
		var ih := _s * 0.8
		var iw := ih * tex.get_width() / maxf(1.0, tex.get_height())
		draw_texture_rect(tex, Rect2(c - Vector2(iw, ih) * 0.5, Vector2(iw, ih)), false, Color(0.3, 0.27, 0.25, 0.85))
	draw_line(c - Vector2(_s * 0.35, _s * 0.35), c + Vector2(_s * 0.35, _s * 0.35), Color(0, 0, 0, 0.8), 3.0)
	draw_line(c + Vector2(-_s * 0.35, _s * 0.35), c + Vector2(_s * 0.35, -_s * 0.35), Color(0, 0, 0, 0.8), 3.0)


func _token_tex(id: String) -> Texture2D:
	if not _tex.has(id):
		_tex[id] = load(Defs.mech_image(id)) if Defs.MECHS.has(id) else null
	return _tex[id]


func _draw_mech(m: Mech, font: Font) -> void:
	var c := hex_center(m.pos)
	var col: Color = Defs.TEAM_COLORS[m.team]
	var r := _s * 0.74
	var dim := m.shutdown or m.unconscious or (m.vehicle and m.crew_stunned > 0)
	var ring := Color(0, 0, 0, 0)
	if m.uid == selected_uid:
		ring = Color("ffffff")
	elif m.uid == aim_uid:
		ring = Color("ff6b6b")
	elif pending.has(m.uid):
		ring = Color("ffd23f")
	var box := Rect2(c - Vector2(r, r), Vector2(r, r) * 2)
	if m.vehicle:
		# Fahrzeug: eckig statt rund
		if ring.a > 0:
			draw_rect(box.grow(_s * 0.14), ring)
		draw_rect(box.grow(_s * 0.04), Color(0, 0, 0, 0.8))
		draw_rect(box, col.darkened(0.45))
		draw_rect(box.grow(-_s * 0.05), col, false, _s * 0.1)
	else:
		if ring.a > 0:
			draw_circle(c, r + _s * 0.16, ring)
		draw_circle(c, r + _s * 0.05, Color(0, 0, 0, 0.8))
		draw_circle(c, r, col.darkened(0.45))
		draw_arc(c, r - _s * 0.05, 0, TAU, 32, col, _s * 0.1, true)
	var tex := _token_tex(m.id)
	if tex != null:
		var ih := r * 1.62
		var iw := ih * tex.get_width() / maxf(1.0, tex.get_height())
		var mod := Color(0.45, 0.45, 0.45) if dim else Color.WHITE
		draw_texture_rect(tex, Rect2(c - Vector2(iw, ih) * 0.5 + Vector2(0, r * 0.02), Vector2(iw, ih)), false, mod)
	# Ausrichtung: weißer Pfeil am Rand
	var v := _dir_vec(m.facing)
	_draw_arrow(c + v * (r + _s * 0.08), m.facing, Color(0, 0, 0, 0.9), _s * 0.34)
	_draw_arrow(c + v * (r + _s * 0.08), m.facing, Color(1, 1, 1, 0.95), _s * 0.26)
	if m.twist != 0:
		# Torsodrehung: orangefarbener Pfeil am Rand in Torsorichtung
		var vt := _dir_vec(m.torso_facing())
		draw_line(c + vt * r * 0.55, c + vt * (r + _s * 0.12), Color("ff9f1c"), maxf(2.0, _s * 0.1))
		_draw_arrow(c + vt * (r + _s * 0.14), m.torso_facing(), Color("ff9f1c"), _s * 0.24)
	# Nummer als Abzeichen unten rechts
	var num := m.label.substr(1, 1)
	var bc := c + Vector2(r * 0.74, r * 0.74)
	var br := maxf(8.0, _s * 0.27)
	draw_circle(bc, br + 1.5, Color(0, 0, 0, 0.9))
	draw_circle(bc, br, col)
	var fs := int(clampf(br * 1.35, 10, 22))
	draw_string(font, bc + Vector2(-br, fs * 0.36), num, HORIZONTAL_ALIGNMENT_CENTER, br * 2, fs, Color.WHITE)
	if crest != "" and m.team == 0:
		# Seit 3.12.0: Wappen oben links
		var ch := maxf(14.0, _s * 0.55)
		var cp := c + Vector2(-r * 0.74, -r * 0.7)
		draw_circle(cp, ch * 0.62, Color(0, 0, 0, 0.75))
		CrestDraw.paint(self, cp, ch, crest)
	if m.prone:
		var k := r * 0.68
		draw_line(c - Vector2(k, k), c + Vector2(k, k), Color.BLACK, 4.0)
		draw_line(c + Vector2(-k, k), c + Vector2(k, -k), Color.BLACK, 4.0)
		draw_line(c - Vector2(k, k), c + Vector2(k, k), Color("ffd23f"), 2.0)
		draw_line(c + Vector2(-k, k), c + Vector2(k, -k), Color("ffd23f"), 2.0)


func _draw_arrow(c: Vector2, dir: int, col: Color, len: float) -> void:
	var v := _dir_vec(dir)
	var n := Vector2(-v.y, v.x)
	var tip := c + v * len
	var pts := PackedVector2Array([tip, c - v * len * 0.35 + n * len * 0.45, c - v * len * 0.35 - n * len * 0.45])
	draw_colored_polygon(pts, col)


func _gui_input(event: InputEvent) -> void:
	if map == null:
		return
	# Seit 3.2.0: Antippen überspringt die Wiedergabe
	if anim_playing:
		if (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
			stop_anim()
			accept_event()
		return
	# Mehrere Finger: Zoom (Pinch) und Verschieben über den Mittelpunkt
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.index == 0:
				_touches.clear()
			_touches[event.index] = event.position
			if _touches.size() >= 2:
				_multi = true
				_start_pinch()
		else:
			_touches.erase(event.index)
			if _touches.size() >= 2:
				_start_pinch()
		accept_event()
		return
	if event is InputEventScreenDrag:
		_touches[event.index] = event.position
		if _touches.size() >= 2:
			var pts := _touches.values()
			var d: float = pts[0].distance_to(pts[1])
			var mid: Vector2 = (pts[0] + pts[1]) * 0.5
			if _pinch_d > 1.0:
				zoom_at(mid, d / _pinch_d)
				pan(mid - _pinch_mid)
			_pinch_d = d
			_pinch_mid = mid
		accept_event()
		return
	if event is InputEventMagnifyGesture:
		zoom_at(event.position, event.factor)
		accept_event()
		return
	if event is InputEventPanGesture:
		pan(-event.delta * 12.0)
		accept_event()
		return
	if event is InputEventMouseButton:
		if event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			zoom_at(event.position, 1.15 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.15)
			accept_event()
			return
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		if event.pressed:
			if _env_icon_hit(event.position) or _env_text_hit(event.position):
				env_tapped.emit(env)
				accept_event()
				return
			if user_zoomed and _all_rect().has_point(event.position):
				show_all()
				accept_event()
				return
			_pressing = true
			_dragged = false
			_press_pos = event.position
			_last_drag = event.position
			if _touches.size() < 2:
				_multi = false
			accept_event()
			return
		# Loslassen: Tippen, wenn weder verschoben noch mit zwei Fingern gezoomt wurde
		if _pressing and not _dragged and not _multi:
			_tap(event.position)
		_pressing = false
		if _touches.size() < 2:
			_multi = _touches.size() > 0 and _multi
		accept_event()
		return
	if event is InputEventMouseMotion and _pressing:
		if _multi or _touches.size() >= 2:
			_last_drag = event.position
			return
		if not _dragged and event.position.distance_to(_press_pos) > DRAG_START:
			_dragged = true
		if _dragged:
			pan(event.position - _last_drag)
		_last_drag = event.position
		accept_event()


func _start_pinch() -> void:
	var pts := _touches.values()
	_pinch_d = pts[0].distance_to(pts[1])
	_pinch_mid = (pts[0] + pts[1]) * 0.5


## Feld unter dem Bildschirmpunkt melden
func _tap(pos: Vector2) -> void:
	_layout()
	var best := Vector2i(-1, -1)
	var best_d := INF
	for y in map.height:
		for x in map.width:
			var p := Vector2i(x, y)
			var d := hex_center(p).distance_to(pos)
			if d < best_d:
				best_d = d
				best = p
	if best_d <= _s:
		hex_tapped.emit(best)


# =====================================================================
# Seit 3.2.0: grafischer Rundenablauf
# =====================================================================

## Seit 3.7.0 langsamer (vorher 0,42 / 0,26 / 0,95); das Tempo stellt der Regler in den Einstellungen
const ANIM_SHOT := 0.7
const ANIM_GAP := 0.45
const ANIM_FLOAT := 1.5

## Ereignisse aus Combat.take_anim() abspielen. speed 1 = normal, 0,5 = halb so schnell, 2,5 = sehr schnell.
func play_anim(events: Array, speed := 1.0) -> void:
	_anim = []
	var t := 0.0
	var last_shot := 0.0
	for e in events:
		var it: Dictionary = (e as Dictionary).duplicate()
		match String(e["k"]):
			"shot", "melee":
				if _unit(int(e["a"])) == null or _unit(int(e["t"])) == null:
					continue
				it["start"] = t
				it["dur"] = ANIM_SHOT / speed
				last_shot = t
				t += ANIM_GAP / speed
			"dmg":
				if _unit(int(e["t"])) == null:
					continue
				# Schaden erscheint, wenn der Schuss ankommt; mehrere Raketengruppen leicht versetzt
				var n := _anim.filter(func(x): return x["k"] == "dmg" and absf(float(x["start"]) - (last_shot + ANIM_SHOT * 0.7 / speed)) < 0.5 / speed).size()
				it["start"] = last_shot + (ANIM_SHOT * 0.7 + 0.08 * n) / speed
				it["dur"] = ANIM_FLOAT / speed
				it["n"] = n
			"crit":
				# Seit 3.4.0: nur für die Vibration, nichts zu zeichnen
				if _unit(int(e["t"])) == null:
					continue
				it["start"] = last_shot + ANIM_SHOT * 0.75 / speed
				it["dur"] = 0.01
			"fall", "out":
				if _unit(int(e["t"])) == null:
					continue
				it["start"] = maxf(t, last_shot + ANIM_SHOT / speed)
				it["dur"] = ANIM_FLOAT / speed
				t = float(it["start"]) + ANIM_GAP / speed
			_:
				continue
		_anim.append(it)
	if _anim.is_empty():
		anim_done.emit()
		return
	_anim_end = 0.0
	for it in _anim:
		_anim_end = maxf(_anim_end, float(it["start"]) + float(it["dur"]))
	_anim_t = 0.0
	anim_playing = true
	set_process(true)
	queue_redraw()


func stop_anim() -> void:
	if not anim_playing:
		return
	anim_playing = false
	_anim = []
	set_process(false)
	queue_redraw()
	anim_done.emit()


func _process(delta: float) -> void:
	if not anim_playing:
		set_process(false)
		return
	_anim_t += delta
	# Seit 3.4.0: Ereignis beginnt (für die Vibration)
	for it in _anim:
		if not it.has("fired") and float(it["start"]) <= _anim_t:
			it["fired"] = true
			anim_event.emit(it)
	queue_redraw()
	if _anim_t >= _anim_end:
		stop_anim()


static func _shot_color(wid: String) -> Color:
	if wid in ["w_sl", "w_ml", "w_ll"]:
		return Color("ff4d4d")
	if wid == "w_ppc":
		return Color("7fd4ff")
	if wid == "w_flamer":
		return Color("ff9a3c")
	if wid.begins_with("w_lrm") or wid.begins_with("w_srm"):
		return Color("ffb347")
	return Color("ffe066")


func _draw_anim(font: Font) -> void:
	var fs := int(clampf(_s * 0.7, 14, 30))
	for it in _anim:
		var p := (_anim_t - float(it["start"])) / float(it["dur"])
		if p < 0.0 or p > 1.0:
			continue
		var tgt := _unit(int(it["t"]))
		var to := hex_center(tgt.pos)
		match String(it["k"]):
			"shot":
				var src := _unit(int(it["a"]))
				var from := hex_center(src.pos)
				var wid := String(it["w"])
				var col := _shot_color(wid)
				var end := to
				if not it["hit"]:
					# daneben: am Ziel vorbei
					var dir := (to - from).normalized()
					end = to + dir.orthogonal() * _s * 0.9 + dir * _s * 0.8
				if wid in ["w_sl", "w_ml", "w_ll", "w_ppc"]:
					# Strahl: steht kurz und verblasst
					var a := 1.0 - p
					draw_line(from, end, Color(col, a), 3.0 + (2.0 if wid == "w_ll" or wid == "w_ppc" else 0.0))
					draw_line(from, end, Color(1, 1, 1, a * 0.7), 1.2)
				elif wid.begins_with("w_lrm") or wid.begins_with("w_srm"):
					for k in 4:
						var q := clampf(p * 1.3 - k * 0.08, 0.0, 1.0)
						var off := (end - from).orthogonal().normalized() * sin(q * PI) * _s * 0.25 * (k - 1.5)
						draw_circle(from.lerp(end, q) + off, maxf(2.0, _s * 0.08), col)
				else:
					var head := from.lerp(end, p)
					var tail := from.lerp(end, maxf(0.0, p - 0.25))
					draw_line(tail, head, col, 3.0)
			"melee":
				var src := _unit(int(it["a"]))
				var from := hex_center(src.pos)
				var mid := from.lerp(to, 0.35 + 0.4 * sin(p * PI))
				draw_line(from, mid, Color("ffffff", 1.0 - p * 0.5), 6.0)
				draw_circle(mid, _s * 0.18, Color("ffc857", 1.0 - p * 0.5))
			"dmg":
				var y := -_s * 0.5 - p * _s * 1.2 - float(it.get("n", 0)) * fs * 0.6
				var txt := "−%d" % int(it["dmg"])
				if String(it.get("z", "")) != "TR":
					txt += " " + String(it.get("z", ""))
				var col := Color("ff5a4f", 1.0 - maxf(0.0, p - 0.6) / 0.4)
				var pos := to + Vector2(-fs * 0.4, y)
				draw_string_outline(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, col.a))
				draw_string(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
				if p < 0.35:
					draw_arc(to, _s * (0.5 + p), 0, TAU, 24, Color("ff5a4f", 0.8 - p * 2.0), 3.0)
			"fall":
				var pos := to + Vector2(-fs * 1.2, _s * 0.9)
				var a := 1.0 - maxf(0.0, p - 0.6) / 0.4
				draw_string_outline(font, pos, "Sturz!", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, a))
				draw_string(font, pos, "Sturz!", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("ffb347", a))
			"out":
				var r := _s * (0.4 + p * 1.6)
				draw_arc(to, r, 0, TAU, 32, Color("ff7b39", 1.0 - p), 6.0 * (1.0 - p) + 1.0)
				draw_circle(to, _s * 0.6 * (1.0 - p), Color("ffd166", 0.7 * (1.0 - p)))

