extends SceneTree
## Mit temporärem HOME starten. Der Veteraneneinstieg ist ausschließlich eine Testvorrichtung.
var checks := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(what)


func veterans(seed_value := 400, count := 3) -> Career:
	var k := Career.new()
	k.new_game(seed_value)
	k.act = 2
	k.act2_path = "rebel"
	k.unit_name = "Aschefalken"
	k.act_done = true
	k.credits = 450000
	k.hangar = []
	k.pilots = []
	for i in count:
		var p := Career.new_pilot(["Mara Stein", "Lena Wolf", "Jan Reiter", "Ada Kern"][i], 3, 4)
		p.mech = i
		p.traits = []
		k.pilots.append(p)
		k.hangar.append(Mech.create(["warhammer", "centurion", "thunderbolt", "phoenixhawk"][i]).to_state())
	k.wins = 14
	k.rep = {"hesper": 1}
	return k


func reload_career(k: Career) -> Career:
	k.save()
	var other := Career.new()
	check(other.load_game(), "Karriere laden")
	return other


func pause_frame(label := "") -> void:
	for i in 5:
		await process_frame
	if label != "" and OS.get_cmdline_user_args().has("--capture"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://" + label + ".png")


func equipment() -> void:
	var k := Career.new()
	k.new_game(41)
	check(not k.era_available("rommel") and not k.era_available("locustiic"), "3025")
	k.act = 2
	check(k.era_available("rommel") and not k.era_available("locustiic"), "3028")
	k.act_done = true
	k.start_act3()
	check(not k.era_available("locustiic"), "Keine Clans in 3030")
	for id in ["awesome8v", "rommel", "locustiic", "inf_foot_srm"]:
		var m := Mech.create(id)
		check(m.can_act() and m.combat_ready() and Defs.mech_image(id) != Defs.GENERIC_IMAGE, id)
	check(Mech.create("locustiic").cooling() == 20, "Doppelkühlung")
	check(Mech.create("rommel").ammo_left("w_ac20") == 20, "Rommel Munition")
	check(Mech.create("inf_foot_srm").troopers() == 24, "KSR Fußzug")
	for i in 30:
		check(k._pick_enemy(25, "regular", 50).mech != "locustiic", "Keine vorzeitigen Clan-Gegner")


func objective(kind: String) -> Combat:
	var c := Combat.new()
	c.setup_custom(884, [Mech.create("wasp"), Mech.create("awesome8v")], [Mech.create("rommel")],
		[true, true], {"mission": kind, "objectives": [Vector2i(1, 8), Vector2i(11, 6)], "hold": {"center": Vector2i(7, 7), "turns": 0}})
	return c


func missions() -> void:
	var c := objective("escort")
	var guard: Mech = c.units[0]
	guard.pos = Vector2i(1, 8)
	c._contract_round()
	check(c.convoy_leg == 1 and c.result == -2, "Erste Konvoietappe")
	c = Snapshot.load_combat(Snapshot.save_combat(c))
	c.units[0].pos = Vector2i(11, 6)
	c._contract_round()
	check(c.result == 0, "Konvoi nach Laden")
	c = objective("escort")
	c.units[2].pos = Vector2i(1, 8)
	c._contract_round()
	c._contract_round()
	check(c.result == 1 and c.mission_failed, "Konvoi verloren")
	c = objective("evac")
	c.units[0].pos = Vector2i(1, 8)
	c._field_action(c.units[0])
	check(c.rescue_uid == c.units[0].uid, "Verletzte aufgenommen")
	c.units[0].injuries = 6
	c._check_end()
	check(c.rescue_uid == -1, "Übernahme nach Trägerausfall")
	c.units[1].pos = Vector2i(1, 8)
	c._field_action(c.units[1])
	c.units[1].pos = Vector2i(1, c.map.height - 1)
	c._field_action(c.units[1])
	check(c.result == 0, "Evakuierung")
	c = objective("sabotage")
	for o in c.objectives:
		c.units[0].pos = o.pos
		c._field_action(c.units[0])
	check(c.result == 0, "Sabotage")
	c = objective("defense")
	c.units[2].pos = Vector2i(7, 7)
	c._contract_round()
	check(c.occupied_rounds == 1 and not c.is_over(), "Warnung")
	c.units[0].pos = Vector2i(7, 6)
	c._contract_round()
	check(c.occupied_rounds == 0, "Befreiung")
	c.units[0].pos = Vector2i(2, 2)
	c._contract_round()
	c._contract_round()
	check(c.mission_failed, "Voss fällt")


func economy() -> void:
	var k := veterans()
	k.start_act3()
	k.credits = 3000000
	for key in HomeBase.MODULES:
		for i in HomeBase.MODULES[key][1].size():
			HomeBase.upgrade(k, key)
		var prev := k.credits
		HomeBase.upgrade(k, key)
		check(k.credits == prev and HomeBase.level(k, key) == HomeBase.MODULES[key][1].size(), "Ausbaulimit " + key)
	check(is_equal_approx(k.repair_factor(), 0.7) and k.hangar_slots == 12 and HomeBase.capacity(k) == 10, "Modulboni")
	check(Act3.offers(k).size() == 4, "Viertes Angebot")
	HomeBase.train(k)
	check(k.pilots.back().gunnery == 6 and k.pilots.back().piloting == 7, "Nachwuchs")
	Act3.sign_contract(k, 3)
	var before := k.credits
	k.storage_tons = 0
	Act3.record_result(k, k.rows[3][0], true, {"lines": []})
	check(k.credits > before and k.storage.is_empty(), "Volles Lager zahlt Meisterstück aus")
	var part := {"id": "w_ppc", "quality": "Meisterstück"}
	check("Meisterstück" in Career.item_text(part) and Career.item_value(part) == 1.5 * Career.PARTS.w_ppc[1], "Qualitätsaufschlag")
	k.encounters = 4
	k.credits = 0
	k.home.contract.broken = true
	Act3.settle(k, {"lines": []})
	check(k.game_over.contains("Pleite"), "Pleite")
	k = veterans(52, 1)
	k.start_act3()
	k.encounters = 11
	check(Act3.choose_successor(k, -1) and k.pilots.size() == 2, "Nachfolge für Solokarriere")
	k.pilots.remove_at(1)
	Act3.lines_of_succession(k, [])
	check(k.home.successor == "Werkstattleiter Voss", "Ausfall der Nachfolge")
	k = veterans()
	k.start_act3()
	k.toggle_deploy(1)
	k.recruit(1)
	check(k.pilots.back().cadet and k.pilots.back().gunnery == 6, "Interner Nachwuchs")


func campaign(main) -> void:
	var ui: CareerUI = main.career_ui
	var k := veterans()
	var save := k.to_dict()
	save.v = 7
	save.erase("home")
	k.from_dict(save)
	check(k.act == 2 and k.act_done and k.home.is_empty(), "Alte Karriere")
	k.save()
	check(Career.has_save(), "Übergang nach Neustart")
	ui.career = k
	ui.show_act_end()
	await pause_frame("transition")
	check(k.start_act3() and not k.start_act3(), "Einmaliger Übergang")
	check(k.debt == 0 and k.pilots.size() == 3 and k.hangar.size() == 3 and k.pilots[0].xp == 1, "Übernahme")
	for key in ["academy", "command", "shop"]:
		HomeBase.upgrade(k, key)
	HomeBase.train(k)
	check(k.home.year == 3030 and k.at_base(), "Heimatbasis")
	ui.show_path()
	await pause_frame("base")
	ui.show_workshop()
	await pause_frame("workshop")
	ui.show_mechmarket()
	await pause_frame("market")
	ui._show_contracts(1)
	await pause_frame("chart")
	for period in 3:
		check(k.at_base() and k.home.period == period, "Vertragswahl")
		check(k.home.invasion == (period == 2), "Zeitlinie")
		check(Act3.sign_contract(k, [1, 2, 0][period]) and not Act3.sign_contract(k, 0), "Ein Vertrag je Periode")
		check(k.rows.size() == (period + 1) * 4, "Vier Stationen")
		for step in 4:
			k = reload_career(k)
			ui.career = k
			check(k.resume().is_empty(), "Neustart am Einsatzplan")
			ui.show_path()
			if step == 0 or k.encounters == 11:
				await pause_frame("plan%d_%d" % [period, step])
			var n: Dictionary = k.reachable()[0]
			if k.encounters == 11:
				check(k.enter(n.id).is_empty(), "Nachfolger erforderlich")
				check(Act3.choose_successor(k, 1), "Nachfolge")
				check(k.dismiss_pilot(1).contains("Nachfolge"), "Nachfolge bleibt im Kader")
			if step == 3:
				check(Career.money(HomeBase.upkeep(k) + k.wages()) in k.preview(n), "Vollständige Kostenanzeige")
			var res := k.enter(n.id)
			if step == 2:
				check(res.kind == "workshop", "Werkstatt")
			else:
				check(res.kind == "briefing", "Briefing")
				if n.row == 8:
					check(n.enemies[0].mech == "locustiic", "Erstkontakt")
				if n.type == "boss":
					n.prep = "intel"
					ui.show_briefing(n)
					await pause_frame("finale")
				if n.has("transport") and k.lance_tons() > n.transport:
					check(k.prepare_fight(n).kind == "blocked", "Transportlimit")
					for i in range(k.hangar.size() - 1, 0, -1):
						if k.lance_tons() > n.transport and k.pilot_of(i) > 0:
							k.toggle_deploy(i)
				var f := k.prepare_fight(n)
				var c := Combat.new()
				c.setup_custom(44, f.mine, f.enemies, [true, true], f.opts)
				check(c.mission == n.mission, "Missionsübernahme")
				if n.type == "boss":
					check(c.retreat(0) != "" and c.boss_name == Act3.BOSS, "Basisboss")
				if n.row == 0:
					check(c.retreat(0) == "", "Vertragsbruch")
				else:
					c.result = 0
					c.phase = Combat.Phase.OVER
				k.after_fight(c)
				check(k.game_over == "", "Kampf überlebt")
				if n.row == 0:
					check(k.home.contract.broken and k.rep_of("rebel") == -1, "Bruch und Rufverlust")
			var cost := k.wages() + HomeBase.upkeep(k)
			var before := k.credits
			k.finish_encounter()
			var net := k.credits - before
			k.finish_encounter()
			check(k.encounters == period * 4 + step + 1 and k.credits == before + net, "Keine Doppelzahlung")
			if step == 3:
				check(net == k.home.history.back().bonus - cost, "Bilanz")
				check((period == 0) == (k.home.history.back().bonus == 0), "Vertragsprämie")
				check(k.pilots.back().xp == period + 1, "Akademie")
	check(k.act_done and k.home.successor == "Lena Wolf" and k.visited.size() == 12, "Ruhestand")
	ui.show_act_end()
	await pause_frame("retirement")
	var legacy := Career.new()
	check(legacy.load_game(Career.LEGACY) and legacy.home.history.size() == 3 and legacy.flags.meta_paid, "Vermächtnis")
	check(not Career.has_save() and Meta.load_meta().award(legacy) == 0, "Ehre einmalig")
	main._show_title()
	await pause_frame("office400")
	check(main.menu_layer.get_node("Office").trophies[0] == "gold", "Gold")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	equipment()
	missions()
	economy()
	await campaign(main)
	print("%d Prüfungen, %d Fehler" % [checks, failed])
	quit(1 if failed else 0)
