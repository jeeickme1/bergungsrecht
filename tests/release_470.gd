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
	k.new_game(470)
	k.position = k.rows[0][0].id
	k.rows[0][0].fought = true
	k.credits = 2000000
	return k


func warehouse() -> void:
	var k := game()
	k.apply_meta({"lager": 1})
	check(k.storage_tons == 95 and k.storage_upgrade_price() == 15000, "Ehre unabhängig")
	var old := k.to_dict().duplicate(true)
	old.erase("storage_level")
	old.cfg.storage = 30
	old.storage_tons = 50.0
	k.from_dict(old)
	check(k.storage_tons == 120 and k.storage_level == 1, "Altbestand und Ehre")
	for i in 5:
		k.upgrade_storage()
	var loaded := Career.new()
	check(loaded.load_game() and loaded.storage_tons == 245 and loaded.storage_upgrade_price() == -1, "Kein doppelter Bonus")
	k.storage = [{"id":"w_donner","shots":0}, {"id":"w_ml","shots":0}, {"id":"w_ml","shots":0},
		{"id":"w_ml","shots":0,"quality":"Meisterstück"}, {"id":"ammo_mg_half","shots":3}, {"id":"ammo_mg_half","shots":0}]
	var groups := k.stock_groups()
	check(groups.size() == 5 and groups[1].count == 2 and groups[4].category == 1, "Bestand nach Qualität und Füllung")
	k.hangar[0] = Mech.create("panther").to_state()
	var w: Dictionary = k.active_mech().weapons().filter(func(a): return a.id == "w_ppc")[0]
	var slot := int(w.key.get_slice(":", 1))
	k.storage_tons = k.storage_used()
	var original := k.to_dict().duplicate(true)
	Arsenal.exchange(k, 0, w.zone, slot, 1)
	check(k.to_dict() == original, "Kein Platz für schwerere Rückgabe")
	Arsenal.exchange(k, 0, w.zone, slot, 0)
	check(k.storage[0].id == "w_ppc" and k.active_mech().zones[w.zone].comps[slot].id == "w_donner", "Donner bei vollem Lager")
	check(k.storage_free() == 0, "Endgewicht")


func fleet() -> void:
	var k := game()
	k.act = 2
	for i in 4:
		k.upgrade_hangar()
	check(k.hangar_slots == 12 and k.hangar_upgrade_price() < 0, "Zwölf Plätze")
	k.hangar.clear()
	for i in 12:
		k.hangar.append(Mech.create("atlas" if i >= 4 else "locust").to_state())
	check(k.fleet_cost() == 16800, "Kosten für alle Maschinen")
	var due := k.rate() + k.wages() + k.fleet_cost()
	k.rate_due_at = 1
	var before := k.credits
	k.finish_encounter()
	check(k.credits == before - due, "Unterhalt einmal fällig")
	HomeBase.open(k)
	check(HomeBase.level(k, "hangar") == 4, "Stufe übernehmen")


func salvage(main) -> void:
	var k := game()
	k.hangar.append(Mech.create("panther").to_state())
	k.hangar_slots = 2
	k.pilots.append(Career.new_pilot("Mira"))
	k.pilots[1].mech = 1
	var out := {"salvage":[{"kind":"mech","id":"atlas","state":Mech.create("atlas").to_state(),
		"src":1,"cost":2,"text":"Atlas"}],"picks":2,"lines":[],"card":false}
	k.current().salvage_pending = out
	var previous := k.to_dict().duplicate(true)
	check(k.salvage_plan(out, [0], [0]).why != "", "Kommandant geschützt")
	check(k.salvage_plan(out, [0,0], [1]).why != "", "Doppelte Auswahl")
	var preview := k.dismantle_preview(1)
	var ui: CareerUI = main.career_ui
	ui.career = k
	ui.show_salvage(out, [0], 0, [1])
	await settle("bergung")
	var button := main.menu_layer.find_child("TakeSalvage", true, false) as Button
	check(not button.disabled, "Übernahme erreichbar")
	button.pressed.emit()
	await settle()
	main._close_overlay()
	check(k.to_dict() == previous, "Abbruch ohne Änderung")
	k.storage_tons = k.storage_used()
	check(k.commit_salvage(out, [0], [1]).why != "" and not out.has("taken"), "Keine Verluste bei vollem Lager")
	k.storage_tons += preview.tons
	var total := k.credits
	var spares := k.spares
	check(k.commit_salvage(out, [0], [1]).why == "", "Exakter Platz")
	check(k.credits == total and k.pilots[1].mech == -1 and k.hangar[1].id == "atlas", "Pilot frei, kein Erlös")
	check(is_equal_approx(k.storage_used(), k.storage_tons) and k.spares == spares + preview.spares, "Material vollständig")
	check(k.commit_salvage(out, [0], [1]).why != "", "Keine zweite Bestätigung")
	var loaded := Career.new()
	check(loaded.load_game() and loaded.hangar == k.hangar and not loaded.current().has("salvage_pending"), "Zusammen gespeichert")
	ui.show_hangar()
	await settle("hangar")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	warehouse()
	fleet()
	for id in Defs.VEHICLE_CHOICES:
		var m := Mech.create(id)
		check(m.vehicle and not m.weapons().is_empty() and ResourceLoader.exists(Defs.mech_image(id)), id)
		for w in m.weapons():
			if Defs.WEAPONS[w.id].get("ammo", false):
				check(m.ammo_left(w.id) > 0, id + " Munition")
	await salvage(main)
	print("%d Prüfungen, %d Fehler" % [count, failed])
	quit(int(failed > 0))
