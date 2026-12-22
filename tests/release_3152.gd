extends SceneTree
## Mit temporärem HOME ausführen. Ausbildung schreibt nach user://.
var checks := 0
var failed := 0


func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(msg)


func settle(label := "") -> void:
	for i in 6:
		await process_frame
	if label != "" and OS.get_cmdline_user_args().has("--capture"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://" + label + ".png")


func units() -> void:
	for id in ["catapultk2", "hunchback4j", "hunter", "inf_foot_laser"]:
		var m := Mech.create(id)
		var pool := Defs.INFANTRY_CHOICES if m.infantry else (Defs.VEHICLE_CHOICES if m.vehicle else Defs.MECH_CHOICES)
		check(pool.count(id) == 1 and Defs.mech_image(id) != Defs.GENERIC_IMAGE, id + " im Angebot")
		check(m.can_act() and m.walk_mp() > 0 and not m.weapons().is_empty(), id + " einsatzbereit")
		for w in m.weapons():
			check(Defs.WEAPONS.has(w.id), "Waffe " + w.id)
	check(Mech.create("catapultk2").cooling() == 20, "Kühlung K2")
	check(Mech.create("hunchback4j").ammo_left("w_lrm10") == 24, "Munition 4J")
	check(Mech.create("hunter").ammo_left("w_lrm20") == 12, "Munition Hunter")
	var foot := Mech.create("inf_foot_laser")
	check(foot.troopers() == 28 and foot.jump_mp() == 0, "Laser-Fußzug")


func fixture() -> Combat:
	var c := Combat.new()
	var a := Mech.create("catapultk2")
	a.set_meta("init_pilot", 3)
	c.setup_custom(3152, [a, Mech.create("hunchback4j")], [Mech.create("hunter"), Mech.create("inf_foot_laser")],
		[true, true], {"env": "desert", "init_bonus": [1, 0], "boss": 0,
		"positions": [[Vector2i(9, 10), Vector2i(8, 11)], [Vector2i(6, 6), Vector2i(8, 7)]]})
	return c


func initiative() -> void:
	var c := fixture()
	check(c.turn_order.size() == 4 and c.slot_uids == c.turn_order, "Vier Einzelwürfe")
	var last := 0
	var order := c.turn_order.duplicate()
	for uid in order:
		var r: Dictionary = c.unit_rolls[uid]
		var m := c.unit(uid)
		check(r.die >= 1 and r.die <= 20 and r.total == r.die + r.bonus and r.total >= last, "W20 sortiert")
		last = r.total
		check(r.bonus == {"catapultk2":5, "hunchback4j":3, "hunter":1, "inf_foot_laser":0}[m.id], "Bonus nur für " + m.id)
		check(c.pending_human_units() == [m], "Bewegung nach UID")
		check(c.do_move(m, Defs.Move.STAND), "Bewegung gültig")
	var saved := Snapshot.load_combat(Snapshot.save_combat(c))
	check(saved.unit_rolls == c.unit_rolls and saved.turn_order == order, "Initiative bleibt im Spielstand")
	c = saved
	check(c.declare_attacks(c.unit(order[1]), -1, {}) != "", "Vorgreifen abgewiesen")
	for uid in order:
		var m := c.unit(uid)
		check(c.pending_human_units() == [m], "Feuer nach UID")
		check(c.declare_attacks(m, -1, {}) == "", "Feuer gültig")
	check(c.turn == 2 and c.unit_rolls != fixture().unit_rolls, "Neue Würfe in Runde zwei")
	var b := Combat.new()
	b.setup_custom(40, [Mech.create("wasp")], [Mech.create("atlas"), Mech.create("hunter")],
		[true, true], {"boss": 0, "reserve": {1:2}})
	check(b.retreat(0) != "" and not b.is_over(), "Rückzug im Bosskampf blockiert")
	var lone: Mech = b.team_units(0)[0]
	lone.heat = Mech.EJECT_HEAT
	check(b.eject_check(lone).contains("letzte"), "Letzter Notausstieg gesperrt")
	check(b.unit_rolls.size() == 2, "Keine Reserve in der ersten Runde")
	b._start_turn()
	check(b.unit_rolls.size() == 3, "Verstärkung würfelt beim Eintreffen")
	var d := Combat.new()
	d.setup_custom(42, [Mech.create("wasp"), Mech.create("atlas")], [Mech.create("hunter")],
		[true, true], {"decks": {0:["situational"]}, "draw":1, "init_bonus":[0,25]})
	var first: Mech = d.pending_human_units()[0]
	check(d.play_card(first, 0) == "" and d.turn_order.back() == first.uid and d.slot_uids == d.turn_order, "Lagebild verschiebt nur den Nutzer")
	check(d.retreat(0) == "" and d.is_over(), "Normaler Rückzug bleibt möglich")
	var melee := Combat.new()
	melee.setup_custom(22, [Mech.create("hunchback")], [Mech.create("hunchback")], [true, true],
		{"positions": [[Vector2i(7, 9)], [Vector2i(7, 8)]]})
	melee._begin_physical()
	check(melee.next_declarer() == melee.unit(melee.turn_order.front()), "Nahkampf nach UID")
	check(melee.declare_physical(melee.unit(melee.turn_order.back()), []) != "", "Kein vorzeitiger Nahkampf")


func mixed_control() -> void:
	var c := Combat.new()
	c.setup_custom(390, [Mech.create("hunchback4j"), Mech.create("catapultk2")],
		[Mech.create("inf_foot_laser"), Mech.create("hunter")], [true, false])
	var order := c.turn_order.duplicate()
	for step in 12:
		if c.turn != 1 or c.is_over():
			break
		var pending := c.pending_human_units()
		check(pending.size() == 1, "KI gibt an genau einen Spieler ab")
		if pending.size() != 1:
			return
		var m: Mech = pending[0]
		for uid in order:
			if uid == m.uid:
				break
			var u := c.unit(uid)
			check(u.has_moved if c.phase == Combat.Phase.MOVEMENT else u.declared, "Frühere Einheiten fertig")
		match c.phase:
			Combat.Phase.MOVEMENT: c.do_move(m, Defs.Move.STAND)
			Combat.Phase.WEAPONS: c.declare_attacks(m, -1, {})
			Combat.Phase.PHYSICAL: c.declare_physical(m, [])
	check(c.turn == 2, "Spieler und KI erreichen Runde zwei")
	c.release_hold()
	check(c.pending_human_units().size() == 1, "Eingabe nach Bericht")


func pilots(main) -> void:
	var ui: CareerUI = main.career_ui
	var k := Career.new()
	k.new_game(3152)
	ui.career = k
	k.rows[0][0].fought = true
	for i in 7:
		var p := Career.new_pilot("Pilot %d" % i)
		p.xp = 22
		k.pilots.append(p)
	for key in Career.TRAITS:
		check(ui._icon("trait_" + key) != null, "Merkmal " + key)
	ui.show_pilots(func(): pass)
	await settle("training")
	var btn: Button = main.menu_layer.find_child("Skill5_initiative", true, false)
	check(btn.icon != null and btn.text == "0", "Nur Symbol und Wert")
	var sc: Node = btn
	while not sc is ScrollContainer:
		sc = sc.get_parent()
	sc.scroll_vertical = 1240
	await settle()
	var pos: int = sc.scroll_vertical
	check(pos > 0, "Pilotenliste scrollbar")
	for key in ["initiative", "initiative", "guard"]:
		main.menu_layer.find_child("Skill5_" + key, true, false).pressed.emit()
		await settle("skill_" + key)
		var spend: Button = main.overlay.find_child("SpendXP", true, false)
		check(not spend.disabled, "XP verfügbar")
		spend.pressed.emit()
		await settle()
		check(sc.is_inside_tree() and sc.scroll_vertical == pos, "Position nach " + key)
	check(k.pilots[5].initiative == 2 and k.pilots[5].xp == 11 and k.pilots[5].role == "guard", "Kosten und Rolle")
	await settle("trained")


func tap(button: Button) -> void:
	for down in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = button.get_global_rect().get_center()
		click.pressed = down
		root.push_input(click, true)


func controls(main) -> void:
	var c := fixture()
	for uid in c.turn_order:
		c.do_move(c.unit(uid), Defs.Move.STAND)
	main.resume_career_combat(c)
	await settle("orders")
	check(not main.btn_retreat.visible, "Kein Rückzugsknopf im Bossgefecht")
	check(main.hex_view.size.x >= main.size.x * 0.94 and main.hex_view.size.y >= main.size.y * 0.5, "Karte im Mittelpunkt")
	check(main.btn_main.get_global_rect().end.y <= main.size.y, "Befehl sichtbar")
	var first: Mech = main._sel()
	var old: Array = main._order_context()
	main.btn_main.button_down.emit()
	main.aim_uid = -1
	main.btn_main.pressed.emit()
	check(not first.declared, "Veralteter Fingerdruck abgewiesen")
	main.aim_uid = old[4]
	tap(main.btn_main)
	var next: Mech = main._sel()
	check(first.declared and first != next and not next.declared, "Genau ein Befehl ausgeführt")
	tap(main.btn_main)
	check(not next.declared, "Doppeltipp abgefangen")
	# Die Sperre nutzt Echtzeit, unabhängig von der Dauer einzelner Render-Frames.
	var after := Time.get_ticks_msec()
	while Time.get_ticks_msec() - after < 385:
		await process_frame
	check(not main._accept_choice("old", old), "Alte Waffenliste abgewiesen")
	tap(main.btn_main)
	check(next.declared, "Nächster Befehl nach Sperrzeit")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	units()
	initiative()
	mixed_control()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	Settings.anim = 2
	await pilots(main)
	await controls(main)
	print("%d Prüfungen, %d Fehler" % [checks, failed])
	quit(1 if failed else 0)
