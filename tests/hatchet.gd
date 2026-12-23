extends SceneTree
## Mit temporärem HOME ausführen. Die Käufe und Umbauten schreiben einen Spielstand.
var count := 0
var failed := 0


func check(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		failed += 1
		push_error(label)


func game() -> Career:
	var k := Career.new()
	k.new_game(424)
	k.rows[0][0].fought = true
	k.position = k.rows[0][0].id
	k.hangar = [Mech.create("phoenixhawk").to_state()]
	return k


func trade() -> void:
	var k := game()
	k.credits = Career.PRICE_HATCHET - 1
	k.buy_hatchet()
	check(k.storage.is_empty() and k.credits == Career.PRICE_HATCHET - 1, "Kein Kauf auf Kredit")
	k.credits = Career.PRICE_HATCHET
	k.storage_tons = k.storage_used() + 2.5
	k.buy_hatchet()
	check(k.storage.is_empty() and k.credits == Career.PRICE_HATCHET, "Kein Kauf ohne Lagerplatz")
	k.storage_tons += 0.5
	k.buy_hatchet()
	check(k.storage.size() == 1 and k.storage[0].id == "hatchet" and k.credits == 0, "Kauf mit passender Kapazität")
	check(is_zero_approx(k.storage_free()), "Lagerlast")
	check(Career.comp_tons("hatchet", 20) == 2 and Career.comp_tons("hatchet", 80) == 6, "Gewicht am Mech")


func salvage() -> void:
	var k := game()
	var enemy := Mech.create("hatchetman")
	var c := Combat.new()
	c.setup_custom(424, [k.active_mech()], [enemy], [true, true], {})
	enemy.ejected = true
	var items := k.salvage_list(c)
	var axes := items.filter(func(it): return it.get("id", "") == "hatchet")
	check(axes.size() == 1 and axes[0].cost == 1 and axes[0].src == 1, "Beil als ein Bergungsteil")
	k.take_salvage(axes, [0])
	check(k.storage.size() == 1 and k.storage[0].id == "hatchet", "Geborgenes Beil im Lager")
	for comp in enemy.zones.RA.comps:
		if comp.id == "hatchet":
			comp.destroyed = true
	check(not k.salvage_list(c).any(func(it): return it.get("id", "") == "hatchet"), "Kein zerstörtes Beil bergen")
	check("schwer" in k.refit_check(0, "LA", "hatchet"), "Tonnage prüfen")
	k.refit_remove(0, "RA", 4) # Großer Laser
	check(k.refit_check(0, "MT", "hatchet") != "", "Nur im Arm")
	var intact: Dictionary = k.hangar[0]
	for part in ["hand", "lower_arm"]:
		var damaged := Mech.from_state(intact)
		for comp in damaged.zones.LA.comps:
			if comp.id == part:
				comp.destroyed = true
		k.hangar[0] = damaged.to_state()
		check(k.refit_check(0, "LA", "hatchet") != "", "Arm braucht " + part)
		check(k.refit_check(0, "RA", "hatchet") == "", "Gegenarm bleibt frei")
	k.hangar[0] = intact
	var options := k.refit_options(0, "RA", true).filter(func(o): return o.id == "hatchet")
	check(options.size() == 1 and options[0].why == "" and options[0].cost == 0, "Unterwegs einbaubar")
	k.refit_install(0, "RA", options[0], true)
	check("schon" in k.refit_check(0, "RA", "hatchet"), "Kein zweites Beil im selben Arm")
	var saved := Career.new()
	check(saved.load_game() and saved.active_mech().zone_has_intact("RA", "hatchet"), "Beil nach Laden")
	var a := saved.active_mech()
	c = Combat.new()
	c.setup_custom(424, [a], [Mech.create("wasp")], [true, true], {"positions": [[Vector2i(7, 10)], [Vector2i(7, 9)]]})
	c.map.terrain.fill(HexMap.T.CLEAR)
	c.map.level.fill(0)
	c._begin_physical()
	check(c.physical_options(a).any(func(o): return o.kind == "hatchet" and o.damage == 9), "Nachgerüstetes Beil im Gefecht")
	saved.refit_remove(0, "RA", a.zones.RA.comps.size() - 1)
	check(saved.storage.any(func(it): return it.id == "hatchet"), "Beil nach Ausbau")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	trade()
	salvage()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	var ui: CareerUI = main.career_ui
	for trader in [false, true]:
		ui.career = game()
		if trader:
			ui.show_market(true)
		else:
			ui._workshop_tab = 3
			ui.show_workshop()
		for i in 5:
			await process_frame
		var b: Button = main.menu_layer.find_child("BuyHatchet", true, false)
		check(b != null and not b.disabled and b.icon != null, "Handel zeigt Beil")
		if b:
			b.pressed.emit()
			await process_frame
			check(ui.career.storage.size() == 1 and ui.career.storage[0].id == "hatchet", "Kauf im Handel")
	print("%d Prüfungen, %d Fehler" % [count, failed])
	quit(1 if failed else 0)
