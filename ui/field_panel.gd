extends Control
## Gerahmte Illustration für Hangarkarten und Karriereereignisse.
const LIGHT = Color("f5edce")
const INK = Color("12130f")
const GOLD = Color("ffb63f")
var mech: Texture2D
var art_rect: Rect2
var encounter := false

func _init(art: Texture2D, is_event: bool):
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	custom_minimum_size = Vector2(0, 360) if is_event else Vector2(166, 136)
	mech = art
	var bounds := Rect2(art.get_image().get_used_rect())
	var factor := minf(440.0 / bounds.size.x, 384.0 / bounds.size.y)
	art_rect = Rect2(Vector2(360, 554) - Vector2(bounds.get_center().x, bounds.end.y) * factor, art.get_size() * factor)
	encounter = is_event

func _draw():
	var zoom := maxf(size.x / 720.0, size.y / 434.0)
	var canvas := Transform2D(0, Vector2.ONE * zoom, 0, size * 0.5 - Vector2(360,377) * zoom)
	var backdrop := Transform2D(0, Vector2(size.x / 720.0, size.y / 434.0), 0, Vector2(0, -160 * size.y / 434.0))
	draw_set_transform_matrix(backdrop)
	var rng := RandomNumberGenerator.new()
	rng.seed = 312
	draw_rect(Rect2(0,160,720,430),Color("373b33"))
	if encounter:
		draw_rect(Rect2(0,160,720,430),Color("b37442"))
		draw_circle(Vector2(536,287),79,Color("ffdb83"))
		for j in 3:
			var ridge := PackedVector2Array([Vector2(0,590)])
			for x in range(0,721,36):
				ridge.append(Vector2(x,310+j*79+rng.randi_range(-53,46)))
			ridge.append(Vector2(720,590))
			draw_colored_polygon(ridge,[Color("8b5638"),Color("623f2b"),Color("342e24")][j])
	else:
		for x in range(0,720,90):
			draw_line(Vector2(x,160),Vector2(x,550),INK,8)
			draw_line(Vector2(x,160),Vector2(x+90,410),Color("545544"),6)
		for x in [80,640]:
			draw_colored_polygon(PackedVector2Array([Vector2(x-30,180),Vector2(x+30,180),Vector2(x+170,570),Vector2(x-170,570)]),Color("ffefac22"))
			draw_rect(Rect2(x-32,173,64,9),LIGHT)
			for y in range(250,510,36):
				draw_line(Vector2(x-24,y),Vector2(x+24,y-18),INK,17)
				draw_line(Vector2(x-24,y-2),Vector2(x+24,y-20),Color("ac8338"),10)
	draw_rect(Rect2(0,540,720,50),Color("26251c"))
	for i in 430:
		var p := Vector2(rng.randf_range(0,720),rng.randf_range(163,587))
		draw_line(p,p+Vector2(rng.randf_range(2,12),-2),Color("fff2bc28"),2)
	draw_set_transform_matrix(backdrop * Transform2D(0, Vector2(1,0.12), 0, Vector2(360,554)))
	draw_circle(Vector2.ZERO,195,INK)
	draw_set_transform_matrix(canvas)
	var fit := minf(1, size.y / (434 * zoom))
	var center := Vector2(360,377)
	draw_texture_rect(mech,Rect2(center + (art_rect.position-center)*fit,art_rect.size*fit),false)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0,size.y-3,size.x,3),GOLD)
