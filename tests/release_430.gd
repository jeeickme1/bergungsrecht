extends SceneTree
## Mit temporärem HOME ausführen. -- --capture speichert die MechLab-Ansichten.
var count := 0
var failed := 0


func check(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		failed += 1
		push_error(label)


func game() -> Career:
	var k := Career.new()
	k.new_game(430)
	k.rows[0][0].fought = true
	k.hangar = [Mech.create("phoenixhawk").to_state()]
	k.credits = 50000
	return k


func battle(a: Mech, b: Mech) -> Combat:
	var c := Combat.new()
	c.setup_custom(430, [a], [b], [true, true], {"positions": [[Vector2i(7, 10)], [Vector2i(7, 9)]]})
	c.map = HexMap.new()
	a.facing = 0
	b.facing = 0
	return c


func rear_hits() -> void:
	var a := Mech.create("locust")
	var b := Mech.create("centurion")
	var c := battle(a, b)
	for face in 6:
		b.facing = face
		for twist in [-1, 0, 1]:
			b.twist = twist
			for i in 6:
				a.pos = HexMap.neighbor(b.pos, (i + face) % 6)
				check((c.side_of(a, b) == HexMap.Side.REAR) == (i == 3), "Heckbogen %d/%d/%d" % [face, twist, i])
		for offset in [2, 3]:
			var edge := HexMap.neighbor(b.pos, (face + offset) % 6)
			a.pos = HexMap.neighbor(edge, (face + offset + 1) % 6)
			check(c.side_of(a, b) == (HexMap.Side.RIGHT if offset == 2 else HexMap.Side.LEFT), "Grenzlinie " + str(face))
	for z in ["LA", "RA", "LB", "RB"]:
		var m := Mech.create("centurion")
		var torso: Dictionary = m.zones[Defs.ZONE_INWARD[z]]
		var front: int = torso.armor
		var rear: int = torso.rear
		m.apply_damage(z, m.zones[z].armor + m.zones[z].structure + 2, c.rng, false, false, true)
		check(m.events.any(func(e): return e.type == "transfer" and e.rear and e.amount == 2), "Protokoll Übertrag")
		check(torso.armor == front and torso.rear == rear - 2, "Übertrag vom zerstörten Glied " + z)
		m.apply_damage(z, 1, c.rng, false, false, true)
		check(torso.armor == front and torso.rear == rear - 3, "Bereits zerstört " + z)
		m.apply_damage(z, 1, c.rng)
		check(torso.armor == front - 1, "Frontübertrag " + z)


func buildings() -> void:
	var a := Mech.create("locust")
	var t := Mech.create("centurion")
	var c := battle(a, t)
	var i := c.map.idx(t.pos)
	c.map.set_building(t.pos, 2, 2)
	c.map.damage_building(t.pos, 7)
	c._begin_weapons()
	c._cur_attacker = a.uid
	var rear: int = t.zones.MT.rear
	c._hit(t, HexMap.Side.REAR, 5, false, "", "MT")
	check(t.zones.MT.rear == rear - 1, "Gebäude vor Heckpanzerung")
	for dmg in [2, 2, 2, 2, 5, 5]:
		c._hit(t, 0, dmg, false, "", "MT")
	check(c.map.cf[i] == 33 and c._bld_pending[i] == 20, "Catapult K2 um 20:01:10")
	c._apply_building_damage()
	check(c.map.cf[i] == 13, "Phase gemeinsam abgerechnet")
	c._begin_weapons()
	c._cur_attacker = a.uid
	check(c.building_absorb(t.pos) == 2, "Neue Festigkeit nächste Phase")
	c._hit(t, 0, 8, true, "", "LB")
	check(c._bld_pending.is_empty(), "Vorgelagerte Deckung schont das Haus")
	c.map.set_building(t.pos, 2, 1)
	c.map.damage_building(t.pos, 8)
	c._begin_weapons()
	c._cur_attacker = a.uid
	for dmg in [5, 3]:
		c._hit(t, 0, dmg, true, "", "LB", false, 4)
	for dmg in [5, 8]:
		c._hit(t, 0, dmg, true, "", "LT")
	c._apply_building_damage()
	check(c.map.cf[i] == 16 and t.zones.LB.armor == t.zones.LB.armor_max, "Brakk um 20:14:48")
	c.map.set_building(t.pos, 1, 2)
	c.map.damage_building(t.pos, 11)
	c._begin_weapons()
	c._cur_attacker = a.uid
	var start := t.damage_phase
	for n in 9:
		c._hit(t, 0, 1, false, "", "MT")
	check(t.damage_phase == start and c._bld_pending[i] == 9, "Ostroc bis Phasenende geschützt")
	c._apply_building_damage()
	check(c.map.t_at(t.pos) == HexMap.T.RUBBLE and t.damage_phase == start + 2, "Einsturz um 20:02:23")


func option(k: Career, zone: String, id: String) -> Dictionary:
	return k.refit_options(0, zone).filter(func(o): return o.id == id)[0]


func lab_checks() -> void:
	var k := game()
	k.storage.append({"id": "w_brand", "shots": 0})
	var initial := k.to_dict().duplicate(true)
	k.save()
	var lab := MechLab.new(k, 0, false)
	var d := lab.draft
	lab.record(d.refit_install(0, "LA", option(d, "LA", "heat_sink")))
	check("schwer" in lab.commit() and d.credits < k.credits, "Übergewicht nur im Entwurf")
	var saved := Career.new()
	check(saved.load_game() and saved.credits == k.credits and saved.hangar == k.hangar, "Speicherstand unberührt")
	lab.undo()
	check(d.credits == k.credits and d.hangar == k.hangar, "Kauf zurücknehmen")
	lab.record(d.refit_install(0, "LA", option(d, "LA", "w_brand")))
	var old: Dictionary = d.active_mech().weapons().filter(func(w): return w.id == "w_ll")[0]
	lab.record(d.refit_remove(0, old.zone, int(old.key.get_slice(":", 1))))
	lab.record(d.refit_install(0, "LT", option(d, "LT", "heat_sink")))
	lab.record(d.refit_install(0, "LT", option(d, "LT", "ammo_mg_half")))
	lab.record(d.refit_armor(0, "MT", true, -1))
	check(lab.actions.size() == 5 and k.to_dict() == initial, "Alle fünf Aktionen isoliert")
	check(lab.problem() == "", "Freigabe nach Entlastung")
	lab.store(2)
	check(saved.load_game() and saved.blueprints == k.blueprints, "Bauplan nach Laden")
	var another := MechLab.new(saved, 0, false)
	check(another.load_plan(2) == "" and another.draft.hangar == d.hangar, "Bauplan reproduzierbar")
	saved.storage.clear()
	another = MechLab.new(saved, 0, false)
	check("Brand" in another.load_plan(2) and another.draft.hangar == saved.hangar and another.draft.credits == saved.credits, "Fehlende Teile ohne Teilumbau")
	k.credits += 1
	check("verändert" in lab.commit(), "Kein Überschreiben neuer Bestände")
	k.credits -= 1
	check(lab.commit() == "" and k.hangar == d.hangar and k.credits == d.credits and k.storage == d.storage, "Gemeinsame Freigabe")
	check(saved.load_game() and saved.hangar == k.hangar and saved.storage == k.storage, "Umbau dauerhaft")
	var full := game()
	full.storage_tons = full.storage_used()
	var overflow := MechLab.new(full, 0, false)
	overflow.draft.refit_remove(0, old.zone, int(old.key.get_slice(":", 1)))
	check("Lager" in overflow.commit() and full.storage.is_empty(), "Überfülltes Lager sperrt Freigabe")
	var gun := Mech.create("urbanmech60l")
	gun.zones.RT.comps.back().shots = 1
	check(MechLab.salvo(gun, 6).damage == 20 and MechLab.salvo(gun, 6).shots == 1, "Nur ein Schuss für drei Salven")
	check(MechLab.salvo(gun, 12).damage == 0, "Maximalreichweite")
	var volley := MechLab.salvo(Mech.create("commando3a"), 3)
	check(volley.shots == 6 and volley.heat > 0, "Gemeinsamer Munitionsvorrat und Hitze")


func gear() -> void:
	for id in ["hunchback4sp", "urbanmech60l", "commando3a", "locust1m"]:
		var path := Defs.mech_image(id)
		check(id in path and load(path) is Texture2D, "Eigenes Bild " + id)
	check(Mech.create("commando3a").ammo_left("w_srm6") == 15 and Mech.create("locust1m").ammo_left("w_lrm5") == 24, "Neue Modelle")
	check(Mech.create("scorpion_ml").ammo_left("w_mg") == 100 and Mech.create("inf_motor_mg").troopers() == 28, "Fahrzeug und Infanterie")
	var a := Mech.create("phoenixhawk")
	var t := Mech.create("centurion")
	var c := battle(a, t)
	var w: Dictionary = a.weapons().filter(func(x): return x.id == "w_ml")[0]
	var base: int = c.attack_tn(a, t, w).tn
	for id in ["w_fokus", "w_adler"]:
		w.id = id
		check(c.attack_tn(a, t, w).tn == base - Defs.WEAPONS[id].accuracy, "W20-Bonus " + id)
	check(Combat.range_band("w_funke", 4) == 0 and Combat.range_band("w_bogen", 8) == 1 and Combat.range_band("w_horizont", 13) == 2, "Reichweiten")
	for zone in ["LA", "MT", "KO"]:
		c._hit(t, 0, 5, false, "", zone, false, Defs.WEAPONS.w_sehne.limb_bonus)
		check(t.zones[zone].armor_max - t.zones[zone].armor == (9 if zone == "LA" else 5), "Sehne " + zone)
	var freq := {}
	for n in 10000:
		var id := Arsenal.rare_weapon(c.rng)
		freq[id] = freq.get(id, 0) + 1
	for id in Arsenal.BONUSES:
		check(freq[id] < 500 if id in Arsenal.PREMIUM else freq[id] > 900, "Seltenheit " + id)
	var depot := {}
	var stock := game()
	for i in 1000:
		var n := {"id": str(i)}
		var item := stock.axe_find(n)
		if not item.is_empty():
			depot[item.id] = item
	check(depot.size() == 2 and depot.hatchet_light.cost == 1 and depot.hatchet_heavy.cost == 1, "Beide Varianten im Depot")
	for id in Defs.AXES:
		var k := game()
		k.buy_hatchet(id)
		var d := MechLab.new(k, 0, false)
		d.draft.refit_install(0, "LA", option(d.draft, "LA", id))
		a = d.draft.active_mech()
		c = battle(a, Mech.create("locust"))
		c._begin_physical()
		check(c.physical_options(a).any(func(o): return o.kind == "hatchet" and o.damage == Defs.axe_damage(id, 45)), "Nahkampf " + id)
		var loot := battle(Mech.create("locust"), a)
		a.ejected = true
		check(k.salvage_list(loot).any(func(it): return it.get("id", "") == id), "Bergung " + id)


func contracts_and_bonus() -> void:
	var seen := {}
	var k := game()
	for seed_value in 32:
		k.new_game(500 + seed_value)
		var raider := k.intro_enemy()
		seen[raider] = true
		check(raider in Career.INTRO_RAIDERS and Defs.MECHS[raider].tonnage == 30 and k.rows[0][0].enemies[0].mech == raider, "Gleiche Klasse im Prolog")
	check(seen.size() == Career.INTRO_RAIDERS.size(), "Abwechslung im Prolog")
	k.enter(k.rows[0][0].id)
	check(not k.negotiable(k.current()), "Kein Vertrag im Prolog")
	var opener := k.prepare_fight(k.current())
	var fight := Combat.new()
	fight.setup_custom(510, opener.mine, opener.enemies, [true, true], opener.opts)
	var enemy: Mech = opener.enemies[0]
	check(enemy.id == k.intro_enemy() and enemy.zones.RB.armor == 0 and enemy.injuries == 2, "Angeschlagener Gegner")
	enemy.ejected = true
	fight.result = 0
	var result := k.after_fight(fight)
	check(k.hangar[1].id == enemy.id and not result.has("bonus_count"), "Beute im Prolog")
	k = game()
	var n := {"id": "test", "row": 4, "type": "contract", "title": "Hafen", "client": "", "env": "normal",
		"mission": "", "map_seed": 777, "base_reward": 35000, "reward": 55000, "salvage": 2, "next": []}
	k.rows = [[n]]
	k._fill_enemies(n)
	k.enter("test")
	check(k.negotiable(n) and k.shift_term(n, "bonus", "salvage") == "", "Vertrag Akt I")
	var start := k.credits
	var data := k.prepare_fight(n)
	check(k.credits > start and k.shift_term(n, "salvage", "advance") != "", "Vorschuss und Sperre")
	fight = Combat.new()
	fight.setup_custom(510, data.mine, data.enemies, [true, true], data.opts)
	for opponent in fight.team_units(1):
		opponent.ejected = true
	fight.result = 0
	result = k.after_fight(fight)
	check(result.picks == 4 and result.bonus_count in [1, 2, 3], "Bonus verbraucht keine verhandelten Punkte")
	var items := [{"kind":"mech", "src":1, "cost":2, "id":"locust", "state":Mech.create("locust").to_state()},
		{"kind":"part", "src":1, "cost":1, "id":"w_mg"},
		{"kind":"part", "src":2, "cost":2, "id":"w_adler"},
		{"kind":"part", "src":2, "cost":1, "id":"w_ml"},
		{"kind":"part", "src":2, "cost":1, "id":"w_sl"},
		{"kind":"part", "src":2, "cost":1, "id":"heat_sink"},
		{"kind":"part", "src":3, "cost":1, "id":"jump_jet"}]
	for amount in range(1, 4):
		k = game()
		k.take_salvage(items, [0, 3], amount, 59)
		var ids := k.storage.map(func(it): return it.id)
		check(ids.size() == amount + 1 and ids.count("w_ml") == 1 and "w_mg" not in ids and "w_adler" not in ids, "Keine Doppelbergung")
	k = game()
	k.storage_tons = k.storage_used() + 1.0
	k.take_salvage(items, [3], 3, 60)
	check(k.storage.size() == 1 and k.storage[0].id == "w_ml", "Spielerauswahl vor Bonus")


func settle(label := "") -> void:
	for i in 6:
		await process_frame
	if label != "" and OS.get_cmdline_user_args().has("--capture"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://" + label + ".png")


func screens() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	var ui: CareerUI = main.career_ui
	ui.career = game()
	ui.career.hangar = [Mech.create("hunchback4sp").to_state(), Mech.create("urbanmech60l").to_state(),
		Mech.create("commando3a").to_state(), Mech.create("locust1m").to_state()]
	ui.show_hangar()
	await settle("modelle")
	main._close_overlay()
	var damaged := Mech.create("hunchback4sp")
	damaged.zones.LT.rear = 0
	damaged.zones.RT.armor = 8
	damaged.zones.LA.armor = 0
	damaged.zones.LA.structure = 4
	damaged.zones.RB.armor = 6
	main._show_details(damaged)
	await settle()
	var diag: MechView = main.overlay.find_child("DamageDiagram", true, false)
	for z in MechView.SCHEME:
		var mid: Vector2 = MechView.SCHEME[z].get_center() + Vector2(0, 36)
		check(diag._point_zone(mid * diag._scale_view()) == z, "Antippen " + z)
	for i in 3:
		check(diag._point_zone(diag._back_rect(i).get_center() * diag._scale_view()) == Defs.REAR_ZONES[i], "Heck antippen")
	diag.zone_tapped.emit("LT")
	await settle("zustand")
	main._close_overlay()
	ui.career = game()
	var n := {"id": "test", "row": 4, "type": "contract", "title": "Hafen", "client": "Hafenverwaltung", "env": "normal",
		"mission": "", "map_seed": 777, "base_reward": 35000, "reward": 55000, "salvage": 2, "next": []}
	ui.career.rows = [[n]]
	ui.career._fill_enemies(n)
	ui.career.enter("test")
	ui.show_briefing(n)
	await settle("vertrag")
	var drops := []
	for i in 12:
		drops.append({"kind":"part", "src":i + 1, "id":"w_ml", "text":"Mittelschwerer Laser", "cost":1})
	ui.show_salvage({"lines":["Sieg am Raumhafen"], "salvage":drops, "picks":3, "bonus_count":2, "bonus_seed":23, "card":false}, [0])
	await settle("bergung")
	ui.career = game()
	ui.show_refit(0)
	await settle()
	main.menu_layer.find_child("StartLab", true, false).pressed.emit()
	await settle()
	var credit := ui.career.credits
	var original := ui.career.hangar.duplicate(true)
	for b in main.menu_layer.find_children("*", "Button", true, false):
		if b.text.begins_with("Ausbauen: Großer Laser"):
			b.pressed.emit()
			break
	await settle()
	for b in main.menu_layer.find_children("*", "Button", true, false):
		if b.text.begins_with("Neuer Wärmetauscher"):
			b.pressed.emit()
			break
	await settle("entwurf")
	check(ui._lab.actions.size() == 2 and ui.career.hangar == original, "Aktiver Entwurf")
	main.menu_layer.find_child("ReviewLab", true, false).pressed.emit()
	await settle("freigabe")
	main.menu_layer.find_child("SavePlan1", true, false).pressed.emit()
	await settle()
	main.menu_layer.find_child("ApplyLab", true, false).pressed.emit()
	await settle()
	check(ui._lab == null and ui.career.credits == credit - Career.PARTS.heat_sink[2] and ui.career.hangar != original, "Freigabe per Knopf")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	rear_hits()
	buildings()
	lab_checks()
	gear()
	contracts_and_bonus()
	await screens()
	print("%d Prüfungen, %d Fehler" % [count, failed])
	quit(1 if failed else 0)
