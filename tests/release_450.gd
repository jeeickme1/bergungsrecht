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


const CLANS := ["locustiic", "nova", "timberwolf", "epona", "inf_clan_laser"]


func hardware() -> void:
	var k := game(1, 450)
	var choices := Defs.MECH_CHOICES + Defs.VEHICLE_CHOICES + Defs.INFANTRY_CHOICES
	var images := []
	for id in CLANS + ["centurionah"]:
		var art := Defs.mech_image(id)
		check(choices.has(id) and art.get_file().get_basename() == id and not images.has(art), id + " · Bild und Auswahl")
		images.append(art)
		var m := Mech.create(id)
		check(m.combat_ready() and not m.weapons().is_empty(), id + " · einsatzbereit")
		if not m.vehicle:
			for z in m.zones:
				check(Career.zone_slots_used(m, z) <= Career.SLOTS[z], id + " · " + z)
		if id in CLANS:
			check(not k.era_available(id), id + " · Akt I")
	var nova := Mech.create("nova")
	check(nova.count_intact("w_cl_erm") == 12 and nova.jump_mp() == 5 and nova.cooling() == 36, "Nova Prime")
	nova.zones.LT.comps[0].destroyed = true
	check(Mech.from_state(nova.to_state()).cooling() == 34, "Doppelkühlung nach Schaden und Laden")
	var wolf := Mech.create("timberwolf")
	check(wolf.cooling() == 34 and wolf.ammo_left("w_lrm20_cl") == 12, "Timber Wolf Prime")
	wolf.use_ammo("w_lrm20_cl")
	check(wolf.ammo_left("w_lrm20_cl") == 11, "LSR-Verbrauch")
	var mixed := Mech.create("timberwolf")
	mixed.zones.LT.comps[0].id = "w_lrm20"
	mixed.limit_ammo("w_lrm20_cl", 1)
	check(MechLab.salvo(mixed, 12).shots == 1, "Gemeinsamer Munitionsvorrat im MechLab")
	mixed.use_ammo("w_lrm20")
	check(not mixed.can_fire_weapon("w_lrm20_cl"), "Gemeinsamer Munitionsvorrat im Kampf")
	k.hangar = [wolf.to_state()]
	check(k.refit_options(0, "LT").any(func(opt): return opt.id == "ammo_lrm20_half"), "LSR-Fächer")
	check(Mech.create("inf_clan_laser").troopers() == 25, "Fünf Gruppen")
	check(Mech.create("epona").count_intact("w_cl_pulse") == 4, "Epona")
	var c := Combat.new()
	c.setup_custom(450, [nova], [wolf], [true, true], {})
	wolf.ejected = true
	for part in ["w_cl_erm", "w_cl_erl", "double_sink", "w_lrm20_cl"]:
		check(k.salvage_list(c).any(func(it): return it.get("id", "") == part), "Bergung " + part)


func invasion(size: int) -> Career:
	var k := game(size, 450 + size)
	k.act = 2
	check(k._pick_special(17, "regular", Defs.INFANTRY_CHOICES).mech not in CLANS, "Infanterie vor 3050")
	check(not k.era_available("epona"), "Keine Epona in Akt II")
	k.act_done = true
	k.start_act3()
	for period in 2:
		check(not k.era_available("nova") and not k.era_available("timberwolf"), "Sperre bis 3050")
		check(Act3.sign_contract(k, 0), "Vertrag")
		for i in range(4 * period, 4 * period + 4):
			var n: Dictionary = k.rows[i][0]
			for enemy in n.get("enemies", []):
				check(enemy.mech not in CLANS, "Hausgegner " + n.id)
			k.visited.append(n.id)
			k.position = n.id
		k.encounters = k.visited.size()
		Act3.settle(k, {"lines": []})
	check(k.at_base() and k.home.year == 3050 and k.era_available("nova"), "Invasion")
	return k


func campaign() -> void:
	for size in range(1, 5):
		var k := invasion(size)
		check(Act3.sign_contract(k, (size - 1) % 3), "Invasionsvertrag")
		var first: Dictionary = k.rows[8][0]
		var second: Dictionary = k.rows[9][0]
		check(first.enemies[0].mech == "locustiic" and first.clan and second.clan, "Erstkontakt")
		for n in [first, second]:
			check(n.enemies.all(func(e): return e.mech in CLANS), "Nur Clans")
		check(k.rows[10][0].type == "workshop" and k.rows[11][0].enemies.all(func(e): return e.mech not in CLANS), "Finale Kurita")
		if size == 1:
			check(second.enemies.size() == 1 and second.vanguard == "locustiic", "Allein gegen Späher")
		else:
			check(second.vanguard == "nova", "Nova vor der zweiten Welle")
		check(not Act3.set_challenge(k, second, true), "Kein vorzeitiges Gebot")
		k.visited.append(first.id)
		k.position = first.id
		k.encounters += 1
		check(k.enter(second.id).kind == "briefing", "Briefing")
		var original: Array = second.enemies.duplicate(true)
		var picks: int = second.salvage
		Act3.set_challenge(k, second, true)
		Act3.set_challenge(k, second, true)
		check(second.enemies[0].mech == "timberwolf" and second.salvage == picks + 2, "Kein doppelter Bonus")
		check(second.enemies.slice(1) == original.slice(1), "Eskorte bleibt")
		Act3.set_challenge(k, second, false)
		check(second.enemies == original and second.salvage == picks, "Gebot zurücknehmen")
		Act3.set_challenge(k, second, true)
		var loaded := Career.new()
		check(loaded.load_game() and loaded.current().challenge, "Gebot gespeichert")
		for i in range(size - 1, 0, -1):
			if loaded.lance_tons() > second.get("transport", 999):
				loaded.toggle_deploy(i)
		var f := loaded.prepare_fight(loaded.current())
		check(f.enemies[0].id == "timberwolf" and not Act3.set_challenge(loaded, loaded.current(), false), "Start bindend")
		var c := Combat.new()
		c.setup_custom(450, f.mine, f.enemies, [true, true], f.opts)
		c.result = 0
		c.phase = Combat.Phase.OVER
		var reward := loaded.after_fight(c)
		check(reward.picks == picks + 2, "Zusätzliche Bergung bei Sieg")


func screens() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	var ui: CareerUI = main.career_ui
	var k := invasion(3)
	ui.career = k
	ui.show_path()
	await settle("basis")
	Act3.sign_contract(k, 0)
	k.visited.append(k.rows[8][0].id)
	k.position = k.rows[8][0].id
	k.encounters += 1
	var n: Dictionary = k.rows[9][0]
	k.enter(n.id)
	ui.show_briefing(n)
	await settle("vorhut")
	main.menu_layer.find_child("ClanAccept", true, false).pressed.emit()
	await settle("gebot")
	check(n.enemies[0].mech == "timberwolf", "Annehmen per Knopf")
	main.menu_layer.find_child("ClanDecline", true, false).pressed.emit()
	await settle()
	check(n.enemies[0].mech == "nova", "Ablehnen per Knopf")
	k.hangar = [Mech.create("centurionah").to_state(), Mech.create("locustiic").to_state(),
		Mech.create("nova").to_state(), Mech.create("timberwolf").to_state()]
	ui.show_hangar()
	await settle("hangar")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	hardware()
	campaign()
	await screens()
	print("%d Prüfungen, %d Fehler" % [count, failed])
	quit(1 if failed else 0)
