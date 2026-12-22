extends SceneTree
## Mit temporärem HOME ausführen. Optional -- --capture für die Handyansichten.
var count := 0
var failed := 0


func check(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		failed += 1
		push_error(label)


func settle(label := "") -> void:
	for i in 6:
		await process_frame
	if label != "" and OS.get_cmdline_user_args().has("--capture"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://" + label + ".png")


func screens(main) -> void:
	var ui: CareerUI = main.career_ui
	var k := Career.new()
	k.new_game(608)
	ui.career = k
	ui.show_path()
	await settle("act1")
	k.rows[0][0].fought = true
	k.pilots[0].xp = 3
	k.pilots.append(Career.new_pilot("Mira Kern"))
	ui.show_pilots(func(): pass)
	await settle("xp")
	var skill: Button = main.menu_layer.find_child("Skill0_initiative", true, false)
	check(skill.get_node("Cost").text == "2 XP", "Initiative kostet 2 XP")
	skill.pressed.emit()
	await settle("xpinfo")
	main.overlay.find_child("SpendXP", true, false).pressed.emit()
	await settle()
	skill = main.menu_layer.find_child("Skill0_initiative", true, false)
	check(skill.get_node("Cost").text == "3 XP" and k.pilots[0].xp == 1, "Neue Kosten nach Kauf")
	var role: Button = main.menu_layer.find_child("Skill0_guard", true, false)
	check(role.get_node("Cost").text == "6 XP", "Kosten der Spezialisierung")
	k.pilots[0].initiative = Career.INIT_MAX
	k.pilots[0].role = "guard"
	ui.show_pilots(func(): pass)
	await settle()
	check(main.menu_layer.find_child("Skill0_initiative", true, false).get_node("Cost").text == "Max.", "Bestwert")
	check(main.menu_layer.find_child("Skill0_guard", true, false).get_node("Cost").text == "Aktiv", "Gewählte Spezialisierung")
	ui.show_event("wounded_pirate")
	await settle("event")
	ui.show_path_choice()
	await settle("choice")
	k.start_act2("rebel", "Aschefalken")
	ui.show_path()
	await settle("act2")
	k.act_done = true
	k.start_act3()
	ui._show_contracts(1)
	await settle("act3")
	Act3.sign_contract(k, 1)
	ui.show_path()
	await settle("orders")
	for act in range(1, 4):
		var r := CampaignArt.region(act, Vector2(690, 500))
		var w := CampaignArt.PANELS.get_width() / 3.0
		check(r.position.x >= (act - 1) * w and r.end.x <= act * w, "Bild im Akt %d" % act)


func battle(main) -> void:
	var c := Combat.new()
	var a := Mech.create("warhammer")
	var b := Mech.create("phoenixhawk")
	var tank := Mech.create("rommel")
	c.setup_custom(409, [a, b, tank], [Mech.create("hunchback"), Mech.create("centurion"), Mech.create("wasp")],
		[true, true], {"env": "desert", "positions": [[Vector2i(7, 10), Vector2i(5, 9), Vector2i(9, 10)],
			[Vector2i(7, 6), Vector2i(9, 7), Vector2i(5, 6)]]})
	c.map.terrain.fill(HexMap.T.CLEAR)
	c.map.level.fill(0)
	main.resume_career_combat(c)
	var mover: Mech = main._sel()
	check(not mover.vehicle, "Mech beginnt")
	mover.heat = 13
	main._on_move_mode(Defs.Move.RUN)
	var moves: Dictionary = main.move_opts
	check(not moves.is_empty(), "Lauf verfügbar")
	var key: Vector3i = moves.keys()[0]
	main._on_hex(Vector2i(key.x, key.y))
	await settle("movement")
	check(main.hex_view.heat_gauge.projected == c.heat_forecast(mover, 2, main.sel_hex).next, "Aktive Laufvorschau")
	mover.heat = 0
	main._reset_selection()
	for id in c.turn_order:
		c.do_move(c.unit(id), Defs.Move.STAND)
	for i in 6:
		c.units[i].facing = i
	a.twist = 1
	a.heat = 9
	a.heat_gen = 2
	b.heat = 11
	main._after_action()
	main._select_unit(a)
	main.aim_uid = c.units[3].uid
	for w in a.weapons():
		if w.id == "w_ppc":
			main.assign[w.key] = main.aim_uid
	main._refresh()
	await settle("heat")
	var view: HexView = main.hex_view
	var gauge := view.heat_gauge
	check(gauge.visible and gauge.current == 9 and gauge.projected == c.heat_forecast(a, 20).next, "Waffenhitze")
	check(gauge.projected > gauge.current and gauge.position.x == 0, "Hitze steigt links")
	check(gauge.get_rect().end.y < view.size.y, "Balken innerhalb der Karte")
	for i in 6:
		var v := HexMap.center(HexMap.neighbor(a.pos, i)) - HexMap.center(a.pos)
		check(view._dir_vec(i).is_equal_approx(v.normalized()), "Ausrichtung %d" % i)
	gauge.pressed.emit()
	await settle("explain")
	check(main.overlay.visible, "Hitze antippen")
	main._close_overlay()
	var pos := view.hex_center(a.pos)
	view.zoom_at(pos, 1.2)
	await settle()
	check(view.hex_center(a.pos).distance_to(pos) < 1 and gauge.position.x == 0, "Fester Zoomanker mit Hitze")
	view.show_all()
	a.fx.heat_mult = 1.5
	a.fx.shot = {"key":main.assign.keys()[0], "card":"overload"}
	main._refresh()
	check(main._weapon_heat(a) == 45 and gauge.projected == c.heat_forecast(a, 45).next, "Überladen und Alpha-Schlag")
	main._select_unit(b)
	main._refresh()
	await settle("cool")
	check(gauge.visible and gauge.current == 11 and gauge.projected < gauge.current, "Auswahl und Kühlung")
	main._select_unit(tank)
	main._refresh()
	check(not gauge.visible, "Fahrzeug ohne Hitze")
	c.map.fire[c.map.idx(a.pos)] = 2
	var f := c.heat_forecast(a)
	var dest := Vector2i(3, 5)
	c.map.terrain[c.map.idx(dest)] = HexMap.T.WATER
	c.map.depth[c.map.idx(dest)] = 2
	var water := c.heat_forecast(a, 1, dest)
	check(water.gen == f.gen + 1 - Combat.FIRE_HEAT and water.diss == a.cooling() + a.water_cooling(true), "Vorschau berücksichtigt Zielfeld")
	c._heat_phase()
	check(a.heat == f.next, "Hitzephase wie Vorschau")


func opponents() -> void:
	var k := Career.new()
	for setting in ["leicht", "normal", "hart"]:
		k.cfg = CareerConfig.preset(setting)
		for act in [1, 2, 3]:
			k.act = act
			k.rng.seed = 734
			var early := 0
			var late := 0
			for i in 2000:
				if k._enemy_pilot(3, false) != ("regular" if act == 3 else "green"):
					early += 1
			k.rng.seed = 734
			for i in 2000:
				if k._enemy_pilot(10, false) != ("regular" if act == 3 else "green"):
					late += 1
			check(late > early, "Erfahrung steigt in Akt %d · %s" % [act, setting])
			if act < 3:
				check(k._enemy_pilot(2, false) == "green", "Einstieg bleibt leicht")
	k.act = 3
	var previous := 0
	for setting in ["leicht", "normal", "hart"]:
		k.cfg = CareerConfig.preset(setting)
		k.rng.seed = 123
		var veterans := 0
		for i in 1000:
			if k._enemy_pilot(10, false) == "veteran":
				veterans += 1
		check(veterans > previous, "Akt III berücksichtigt " + setting)
		previous = veterans


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	Settings.anim = 2
	opponents()
	await screens(main)
	await battle(main)
	print("%d Prüfungen, %d Fehler" % [count, failed])
	quit(1 if failed else 0)
