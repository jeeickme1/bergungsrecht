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


func game(size: int, seed_value: int) -> Career:
	var k := Career.new()
	k.new_game(seed_value)
	k.credits = 500000
	k.cfg.predamage = 0.5
	k.rows[0][0].fought = true
	k.hangar = [Mech.create("centurion").to_state()]
	for i in range(1, size):
		var p := Career.new_pilot("Pilot%d" % i)
		p.mech = i
		k.pilots.append(p)
		k.hangar.append(Mech.create(["", "warhammer", "hatchetman", "hunchback"][i]).to_state())
	k.rescale_path()
	return k


func last_contract(k: Career) -> void:
	k.act = 2
	k.act_done = true
	k.start_act3()
	for period in 3:
		if period > 0:
			k.encounters = period * 4
			k.position = k.rows.back()[0].id
			Act3.settle(k, {"lines": []})
		check(Act3.sign_contract(k, 0), "Vertrag %d" % period)
		if period < 2:
			check(k.rows[period * 4 + 2].size() == 2, "Frühe Marktwahl unverändert")
	k.home.successor = "Werkstattleiter Voss"


func final_checks(k: Career) -> void:
	var boss: Dictionary = k.rows.back()[0]
	var stop: Dictionary = k.rows[-2][0]
	check(k.rows.size() == 12 and k.rows[-2].size() == 1 and stop.type == "workshop" and stop.next == [boss.id], "Werkstatt vor Finale %d" % k.act)
	check(k.rows[-3].all(func(n): return n.next == [stop.id]), "Alle Wege zur Werkstatt")
	check(boss.type == "boss" and boss.risk == k.risk(boss.enemies), "Risiko nach Vorschaden")
	check(boss.enemies.all(func(e): return Defs.MECHS[e.mech].get("vehicle", false) or e.damage == 0.0), "Vorschau ohne Mechschäden")
	for plan in ["sabotage", "intel", "repair"]:
		boss.prep = plan
		var f := k.prepare_fight(boss)
		var fresh := true
		for e in f.enemies:
			if not e.vehicle:
				fresh = fresh and e.to_state() == Mech.create(e.id).to_state()
		check(fresh, "Vollständige Mechs in Akt %d mit %s" % [k.act, plan])
		if plan == "sabotage":
			check(f.enemies[0].get_meta("init_pilot") == Career.ENEMY_INIT.veteran - 2, "Funksabotage")
		k.pending_fight.clear()


func paths() -> void:
	for size in range(1, 5):
		var k := game(size, 420 + size)
		check(k._path_ok(), "Pfadregeln Akt I")
		final_checks(k)
		k.start_act2("rebel" if size % 2 == 0 else "creditor", "Falken")
		check(k._path_ok() and k.rows[-2][0].ship, "Landungsschiff Akt II")
		final_checks(k)
		last_contract(k)
		final_checks(k)
	var mixed := {"type": "boss", "enemies": [{"mech": "urbanmech", "damage": 0.4, "wave": true},
		{"mech": "hetzer", "damage": 0.2}]}
	Career._ready_boss_mechs(mixed)
	check(mixed.enemies[0].damage == 0 and mixed.enemies[1].damage == 0.2, "Nur Mechs inklusive Reserve")
	mixed.type = "contract"
	mixed.enemies[0].damage = 0.4
	Career._ready_boss_mechs(mixed)
	check(mixed.enemies[0].damage == 0.4, "Normale Aufträge unverändert")


func equipment() -> void:
	var urbi := Mech.create("urbanmech60l")
	check(urbi.ammo_left("w_ac20") == 5 and urbi.model_code() == "UM-R60L", "UrbanMech")
	var hb := Mech.create("hunchback4sp")
	check(hb.weapons().size() == 7 and hb.ammo_left("w_srm6") == 30 and hb.cooling() == 19, "Hunchback")
	var harasser := Mech.create("harasser")
	check(harasser.vehicle and harasser.ammo_left("w_srm6") == 30 and harasser.base_walk == 10, "Harasser")
	var mg := Mech.create("inf_jump_mg")
	check(mg.troopers() == 21 and mg.count_intact("jump_jet") == 3 and mg.weapons()[0].id == "w_inf_mg", "MG-Sprungzug")


func screens(main) -> void:
	var ui: CareerUI = main.career_ui
	var k := game(2, 423)
	last_contract(k)
	k.visited = k.rows.slice(0, 10).map(func(row): return row[0].id)
	k.position = k.visited.back()
	k.encounters = 10
	ui.career = k
	var stop: Dictionary = k.rows[-2][0]
	var res := k.enter(stop.id)
	check(res.kind == "workshop" and stop.interlude == "border", "Begegnung vor letzter Werkstatt")
	k.event_choice(stop.interlude, 1)
	ui._handle(k.resume())
	await settle("werkstatt")
	main.menu_layer.find_child("FinalMechMarket", true, false).pressed.emit()
	await settle()
	main.menu_layer.find_child("FinalWorkshop", true, false).pressed.emit()
	await settle()
	check(k.encounters == 10 and k.current() == stop and k.visited.size() == 11, "Markt ohne Extrastation")
	k.finish_encounter()
	check(k.encounters == 11 and k.can_return(), "Vor Finale erneut öffnen")
	ui.show_path()
	await settle("plan")
	k = game(1, 421)
	var boss: Dictionary = k.rows.back()[0]
	k.rows[-2][0].type = "contract"
	k.visited = k.rows.slice(0, 11).map(func(row): return row[0].id)
	k.encounters = 11
	k.position = k.visited.back()
	boss.enemies[0].damage = 0.25
	check(k.enter(boss.id).kind == "workshop", "Zusätzliche Werkstatt auf alter Karte")
	var loaded := Career.new()
	check(loaded.load_game() and loaded.resume().kind == "workshop", "Alter Pfad nach Laden")
	ui.career = loaded
	ui._handle(loaded.resume())
	await settle()
	for b in main.menu_layer.find_children("*", "Button", true, false):
		if b.text == "Zur Einsatzbesprechung":
			b.pressed.emit()
			break
	await settle("boss")
	check(loaded.resume().kind == "briefing" and loaded.encounters == 11 and loaded.current().enemies[0].damage == 0.0, "Kein Extraschritt oder Vorschaden")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	equipment()
	paths()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	await screens(main)
	print("%d Prüfungen, %d Fehler" % [count, failed])
	quit(1 if failed else 0)
