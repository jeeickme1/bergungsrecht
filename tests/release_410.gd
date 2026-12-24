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


func game() -> Career:
	var k := Career.new()
	k.new_game(410)
	k.rows[0][0].fought = true
	k.position = k.rows[0][0].id
	k.hangar[0] = Mech.create("phoenixhawk").to_state()
	return k


func encounters() -> void:
	var k := game()
	for id in Encounters.STORIES:
		for i in Encounters.STORIES[id].options.size():
			var story: Dictionary = Encounters.STORIES[id]
			k = game()
			k.act = story.acts[0]
			if k.act == 3:
				k.act_done = true
			var n := k.current()
			n["interlude" if k.act == 3 else "event"] = id
			k.credits = 50000
			k.spares = 10
			k.storage.clear()
			check(k.event_description(id).choices.size() == story.options.size(), "Angebote " + id)
			var result := k.event_choice(id, i)
			check(result.text.begins_with(story.options[i][1]) and k.credits == 50000 + story.options[i][2].get("cash", 0), "Wahl " + id)
			check(k.event_choice(id, i).text != result.text, "Keine doppelte Belohnung " + id)
	k = game()
	k.current().event = "bunker"
	k.credits = 0
	k.event_choice("bunker", 0)
	check(not k.current().get("event_done", false) and k.credits == 0, "Kein Kauf auf Kredit")
	check("bunker" not in k._random_events() and "icecore" not in k._random_events(), "Akt und Wiederholungen")
	var found := {}
	k.cfg.missions = 0.45
	for seed_value in 300:
		k.rng.seed = seed_value
		k.visited.clear()
		k.rows[3][0] = {"row": 3, "id": "test", "type": "random", "next": []}
		var n: Dictionary = k.rows[3][0]
		k.enter("test")
		if not n.has("mission") or found.has(n.mission):
			continue
		k.pilots[0].role = "rescue"
		check(n.note in k.briefing_text(n), "Einsatzbesprechung " + n.mission)
		var f := k.prepare_fight(n)
		var init: int = k.pilots[0].get("initiative", 0)
		check(f.opts.mission == n.mission and not f.opts.objectives.is_empty(), "Ziele " + n.mission)
		check(f.mine[0].get_meta("init_pilot") == init + int(n.mission != "recon"), "Einsatzretter " + n.mission)
		found[n.mission] = true
		k.pending_fight.clear()
		if found.size() == 3:
			break
	check(found.size() == 3, "Drei Notrufe erreichbar")


func arsenal() -> void:
	var k := game()
	var counts := []
	var rares := {}
	for kind in ["contract", "elite"]:
		var hits := 0
		for i in 1000:
			var n := {"type": kind, "id": str(i)}
			var r := k.rare_find(n)
			if not r.is_empty():
				hits += 1
				rares[r.id] = r
		counts.append(hits)
	check(counts[0] > 45 and counts[0] < 120 and counts[1] > 200 and counts[1] < 300, "Seltenheit")
	check(rares.size() == Arsenal.BONUSES.size(), "Alle Varianten verfügbar")
	k.storage.clear()
	k.take_salvage([rares.w_glut], [0])
	k.storage.append({"id": "w_donner", "shots": 0})
	var m := Mech.from_state(k.hangar[0])
	var w: Dictionary = m.weapons().filter(func(x): return x.id == "w_ml")[0]
	var slot := int(w.key.get_slice(":", 1))
	var credits := k.credits
	check(Arsenal.preview(k, 0, w.zone, slot, 1).why != "", "Übergewicht abgewiesen")
	while k.storage_free() >= 1.0:
		k.storage.append({"id": "w_ml", "shots": 0})
	var plan := Arsenal.preview(k, 0, w.zone, slot, 0)
	check(plan.why == "" and k.storage[0].id == "w_glut", "Vorschau verändert nichts")
	Arsenal.exchange(k, 0, w.zone, slot, 0)
	check(k.credits == credits and k.storage[0].id == "w_ml", "Tausch bei vollem Lager")
	var loaded := Career.new()
	check(loaded.load_game(), "Umbau gespeichert")
	k = loaded
	m = Mech.from_state(k.hangar[0])
	check(m.zones[w.zone].comps[slot].id == "w_glut", "Glut nach Laden")
	k.storage.clear()
	k.refit_remove(0, w.zone, slot)
	check(k.storage[0].id == "w_glut", "Glut nach Ausbau")
	for id in Arsenal.BONUSES:
		var d: Dictionary = Defs.WEAPONS[id]
		check(Career.item_tons(id) == Career.item_tons(d.standard) and Defs.COMPONENTS[id].slots == Defs.COMPONENTS[d.standard].slots, "Passform " + id)


func screens(main) -> void:
	var ui: CareerUI = main.career_ui
	var k := game()
	ui.career = k
	k.pilots[0].xp = 7
	k.pilots.append(Career.new_pilot("Mira Kern"))
	ui.show_pilots(func(): pass)
	await settle("crew")
	main.menu_layer.find_child("Portrait0", true, false).pressed.emit()
	await settle("portrait")
	main.overlay.find_child("PortraitChoice7", true, false).pressed.emit()
	await settle()
	var loaded := Career.new()
	check(loaded.load_game() and loaded.pilots[0].portrait == 7, "Porträt gespeichert")
	k.storage = [{"id": "w_glut", "shots": 0}, {"id": "w_donner", "shots": 0}]
	ui._swap_stock(0)
	await settle("stock")
	ui._swap_select(0, 0)
	await settle("swap")
	for b in main.menu_layer.find_children("*", "Button", true, false):
		if not b.disabled and "5 Sch" in b.text:
			b.pressed.emit()
			break
	await settle("confirm")
	var confirm: Button
	for b in main.overlay.find_children("*", "Button", true, false):
		if b.text == "Kostenlos tauschen":
			confirm = b
	check(is_instance_valid(confirm), "Tausch erreichbar")
	if confirm:
		confirm.pressed.emit()
		await settle("refit")
		check(k.storage[0].id == "w_ml", "Alte Waffe wieder im Lager")
	k.start_act2("rebel", "Aschefalken")
	k.act_done = true
	k.start_act3()
	Act3.sign_contract(k, 0)
	var n: Dictionary = k.rows[2][0]
	k.position = n.id
	k.visited = [k.rows[0][0].id, k.rows[1][0].id, n.id]
	k.encounters = 2
	ui._handle(k.resume())
	await settle("event")
	ui._event_result(n.interlude, 0)
	await settle()
	check(n.interlude_done and k.resume().kind == "workshop", "Werkstatt nach Ereignis")
	check(loaded.load_game() and loaded.current().interlude_done and loaded.resume().kind == "workshop", "Fortsetzen ohne erneutes Ereignis")
	ui._handle(k.resume())
	await settle("station")


func battle(main) -> void:
	var c := Combat.new()
	var a := Mech.create("phoenixhawk")
	var t := Mech.create("locust1s")
	c.setup_custom(409, [a, Mech.create("wasp1w"), Mech.create("warhammer"), Mech.create("hetzer")],
		[t, Mech.create("hunchback"), Mech.create("centurion"), Mech.create("inf_foot_mg")],
		[true, false], {"env": "night", "positions": [[Vector2i(7, 10), Vector2i(5, 9), Vector2i(9, 10), Vector2i(4, 8)],
			[Vector2i(7, 7), Vector2i(9, 7), Vector2i(5, 6), Vector2i(3, 5)]]})
	c.map.terrain.fill(HexMap.T.CLEAR)
	c.map.level.fill(0)
	a.facing = 0
	var w: Dictionary = a.weapons().filter(func(x): return x.id == "w_ml")[0]
	var base := c.attack_tn(a, t, w)
	a.set_meta("specialty", "close")
	a.set_meta("traits", ["nachtauge"])
	check(c.attack_tn(a, t, w).tn == base.tn - 2, "Nachtauge und Nahschütze")
	a.set_meta("traits", [])
	a.move_mode = Defs.Move.RUN
	var running := c.attack_tn(a, t, w)
	a.set_meta("traits", ["bleifuss"])
	check(c.attack_tn(a, t, w).tn == running.tn + 1, "Bleifuß")
	a.move_mode = Defs.Move.STAND
	t.pos.y -= 2
	var standing := c.attack_tn(a, t, w)
	a.set_meta("traits", ["ruhe"])
	check(c.attack_tn(a, t, w).tn == standing.tn - 1, "Ruhige Atmung")
	t.pos.y += 2
	a.set_meta("specialty", "thermal")
	a.heat = 5
	check(c.heat_forecast(a).diss == a.cooling() + 1, "Wärmetechniker")
	check(t.model_code() == "LCT-1S" and c.units[1].model_code() == "WSP-1W", "Modellcodes")
	main.resume_career_combat(c)
	await settle("combat")
	check(main._unit_tag(t) == "G1 LCT-1S", "Gegner mit Modellcode")
	main._init_banner()
	check(main.hex_view.banner_lines.size() == 3, "Zwei Reihen für acht Einheiten")
	await settle("order")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	Settings.anim = 2
	encounters()
	arsenal()
	await screens(main)
	await battle(main)
	print("%d Prüfungen, %d Fehler" % [count, failed])
	quit(1 if failed else 0)
