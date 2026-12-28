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


func base_game() -> Career:
	var k := Career.new()
	k.new_game(492)
	k.act = 2
	k.act_done = true
	k.credits = 450000
	k.start_act3()
	k.home.levels.command = 2
	return k


func contracts() -> void:
	var k := base_game()
	var positions := {}
	var limits := {}
	var goals := {}
	var found := {}
	var budgets := {}
	for period in 3:
		k.home.period = period
		k.home.year = Act3.YEARS[period]
		k.home.invasion = period == 2
		for i in 40:
			k.rng.seed = 4920 + i
			var state := k.rng.state
			var offers := Act3.offers(k)
			var negotiated := Act3.offers(k, true, true)
			check(offers == Act3.offers(k) and k.rng.state == state, "Feste Konditionen")
			for j in offers.size():
				var d: Dictionary = offers[j]
				var other: Dictionary = negotiated[j]
				positions[d.limit_step] = true
				limits[d.capacity] = true
				goals[d.goal.id] = true
				budgets[d.pay] = true
				if d.chassis != "":
					check(k.era_available(d.chassis), "Chassis der Epoche")
					found.chassis = true
				if d.prize in ["w_cl_erm", "double_sink"]:
					check(period == 2, "Technik ab 3050")
					found.tech = true
				if d.prize in Arsenal.BONUSES:
					found.rare = true
				check(d.capacity == 0 or d.capacity >= 100, "Kommandomech passt")
				check(d.limit_step != 3 or period < 2, "Kein Limit am Finale")
				check(other.capacity == d.capacity + (60 if d.limit_step != -1 else 0), "Optionaler Frachtraum")
				check(other.rights >= 1 and other.prize == d.prize and other.chassis == d.chassis, "Kein Neuwürfeln")
	check(positions.size() == 4 and limits.size() > 5 and goals.size() == 4 and budgets.size() > 10, "Vielfalt")
	check(found.size() == 3, "Sonderfunde")
	for step in [-1, 0, 1, 3]:
		k = base_game()
		for i in 100:
			k.rng.seed = i
			var d: Dictionary = Act3.offers(k)[0]
			if d.limit_step != step:
				continue
			check(Act3.sign_contract(k, 0), "Unterzeichnen")
			var copy := Career.new()
			check(copy.load_game() and copy.home.contract == d, "Vertrag gespeichert")
			for row in [0, 1, 3]:
				var n: Dictionary = copy.rows[row][0]
				check(n.has("transport") == (row == step), "Position nach Laden")
				check(n.base_reward == d.pay + (d.premium if row == step else 0), "Erschwernis bezahlt")
			var target: Dictionary = copy.rows[d.goal_step][0]
			var out := {"bonus": 500, "lines":[]}
			var prior := copy.spares
			Act3.record_result(copy, target, true, out)
			Act3.record_result(copy, target, true, out)
			check(copy.spares == prior + d.spares, "Zusatzauftrag nur einmal")
			break
		check(not k.home.contract.is_empty(), "Fall erreicht")


func building(main) -> void:
	var c := Combat.new()
	var a := Mech.create("centurion")
	var b := Mech.create("atlas")
	c.setup_custom(492, [a], [b], [true,true])
	c.map = HexMap.new()
	var i := c.map.idx(b.pos)
	c.map.set_building(b.pos, 2, 2)
	c._begin_weapons()
	c.record_volley = true
	c._checkpoint("volley")
	c._cur_attacker = a.uid
	c._hit(b, 0, 10, false, "", "MT")
	c._checkpoint("impact")
	c._apply_building_damage()
	c._checkpoint("settled")
	var frames := c.take_anim().filter(func(e): return e.has("snapshot"))
	check(c.map.cf[i] == 36, "Regelwert")
	main.combat = c
	main._display_frame(frames[0])
	check(main.hex_view.map.cf[i] == 40, "Gebäude intakt")
	main._display_frame(frames[1])
	main._display_frame(frames[1])
	check(main.hex_view.map.cf[i] == 36 and c.map.cf[i] == 36, "Kein geteilter Schaden")
	main._display_frame(frames[2])
	check(main.hex_view.map.cf[i] == 36, "Festigkeit bleibt korrekt")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	contracts()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	building(main)
	var k := base_game()
	var ui: CareerUI = main.career_ui
	ui.career = k
	ui._show_contracts(0)
	await settle("vertraege")
	var accept: Button = main.menu_layer.find_child("SignContract", true, false)
	check(accept != null and not accept.disabled, "Vertrag erreichbar")
	accept.pressed.emit()
	await settle("einsatzplan")
	for id in ["w_ppc", "w_ml", "w_donner", "w_ml", "double_sink", "heat_sink", "ammo_ac10_half"]:
		k.storage.append({"id": id, "shots": 0})
	k.storage.append({"id":"w_ml", "shots":0, "quality":"Meisterstück"})
	ui.show_storage()
	await settle("lager")
	main._close_overlay()
	print("%d Prüfungen, %d Fehler" % [count, failed])
	quit(int(failed > 0))
