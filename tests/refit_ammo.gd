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
	k.new_game(420)
	k.rows[0][0].fought = true
	k.position = k.rows[0][0].id
	k.hangar = [Mech.create("phoenixhawk").to_state()]
	k.ammo = {}
	return k


func option(k: Career, zone: String, id: String, field := true) -> Dictionary:
	for entry in k.refit_options(0, zone, field):
		if entry.id == id:
			return entry
	return {}


func bins() -> void:
	var types := 0
	for id in Defs.COMPONENTS:
		var cd: Dictionary = Defs.COMPONENTS[id]
		if not cd.get("ammo", false) or id.ends_with("_half"):
			continue
		types += 1
		var half: String = id + "_half"
		var small: Dictionary = Defs.COMPONENTS[half]
		check(small.shots == int(cd.shots) / 2 and small.shots > 0, "Kapazität " + half)
		check(Career.comp_tons(half, 45) == 0.5 and small.slots == 1, "Platz " + half)
		check(cd["for"] == small["for"] and cd.shot_damage == small.shot_damage, "Kompatibilität " + half)
		check(Career.bin_label(half).contains("0,5 t"), "Anzeige " + half)
		var k := game()
		var m := k.active_mech()
		var layout := m.layout()
		layout.MT[2] = half
		m.apply_layout(layout, m.armor_maxes())
		k.hangar[0] = m.to_state()
		var rounds: int = small.shots * Career.ammo_per_shot(half)
		var kind := Career.ammo_type(half)
		k.refit_remove(0, "MT", 2)
		check(k.ammo.get(kind, 0) == rounds, "Entladen " + half)
		var o := option(k, "LT", half)
		check(o.source == "storage" and o.cost == 0, "Wiedereinbau " + half)
		k.refit_install(0, "LT", o, true)
		k.reload(0)
		m = k.active_mech()
		check(m.ammo_left(cd["for"]) == small.shots and k.ammo[kind] == 0, "Nachladen " + half)
		m.use_ammo(cd["for"])
		check(m.ammo_left(cd["for"]) == small.shots - 1, "Verbrauch " + half)
	check(types == 12, "Alle zwölf Munitionsfächer")


func inventory() -> void:
	var k := game()
	var credits := k.credits
	k.storage_tons = k.storage_used()
	k.refit_remove(0, "MT", 2)
	check(k.active_mech().ammo_left("w_mg") == 200 and k.storage.is_empty() and k.ammo.is_empty(), "Kein Verlust bei vollem Lager")
	k.storage_tons += 1
	k.refit_remove(0, "MT", 2)
	check(k.storage.size() == 1 and k.ammo.mg == 200 and k.storage_free() == 0, "Keine doppelte Lagerlast")
	var load_k := Career.new()
	check(load_k.load_game(), "Lager laden")
	k = load_k
	check(not option(k, "KO", "ammo_mg").why.is_empty(), "Keine Munition im Kopf")
	check(option(k, "LT", "heat_sink").is_empty(), "Unterwegs keine neuen Wärmetauscher")
	check(option(k, "LT", "ammo_mg_half", false).cost == 1500, "Werkstattpreis")
	var old := option(k, "LT", "ammo_mg")
	k.refit_install(0, "LT", old, true)
	check(k.storage.is_empty() and k.credits == credits and k.active_mech().ammo_left("w_mg") == 0, "Leeres Fach kostenlos verschoben")
	k.reload(0)
	check(k.active_mech().ammo_left("w_mg") == 200 and k.ammo.mg == 0, "Volles Fach nachgeladen")
	k.refit_remove(0, "LT", 3)
	var before := k.credits
	k.credits = 1499
	k.refit_install(0, "LT", option(k, "LT", "ammo_mg_half"), true)
	check(k.credits == 1499 and k.ammo_bins(0).is_empty(), "Kein Kauf auf Kredit")
	k.credits = before
	for z in ["LT", "RT"]:
		var o := option(k, z, "ammo_mg_half")
		check(o.why == "" and o.cost == 1500, "Halbes MG-Fach " + z)
		k.refit_install(0, z, o, true)
		check(Career.zone_slots_free(k.active_mech(), z) == 8, "Platzbedarf " + z)
	check(Career.refill_price(k.ammo_gaps(), false) == 3000, "Zwei halbe Fächer nachkaufen")
	check(not option(k, "MT", "ammo_mg_half").why.is_empty(), "Gewichtsgrenze")
	# Ein zusätzlich ausgebauter Laser lässt Gewicht frei, aber der volle Arm bleibt gesperrt.
	var tight := game()
	tight.refit_remove(0, "MT", 2)
	tight.refit_remove(0, "LA", 4)
	for i in 2:
		tight.refit_install(0, "LB", option(tight, "LB", "ammo_mg_half"), true)
	var blocked := option(tight, "LB", "ammo_mg_half")
	check(Career.refit_tons(tight.active_mech())[0] == 44.0 and blocked.why.contains("0 Kritplätze frei"), "Gewicht frei, Bein belegt")
	tight.refit_install(0, "LB", blocked, true)
	check(Career.zone_slots_used(tight.active_mech(), "LB") == 6 and tight.credits == credits - 3000, "Volles Bein verhindert Abbuchung")
	tight.ammo.mg = 37
	tight.reload(0, "LB", 4)
	tight.refit_remove(0, "LB", 4)
	check(tight.ammo.mg == 37 and tight.active_mech().ammo_left("w_mg") == 0, "Teilladung vollständig zurückgegeben")
	k.reload(0)
	var saved := Career.new()
	check(saved.load_game() and saved.active_mech().ammo_left("w_mg") == 200 and saved.credits == credits - 3000, "Spielstand mit zwei halben Fächern")
	check(Career.refit_tons(saved.active_mech()) == [45.0,45.0], "Tonnage stimmt nach Laden")
	var dead := saved.active_mech()
	dead.zones.LT.comps[3].destroyed = true
	dead.zones.LT.comps[3].shots = 0
	saved.hangar[0] = dead.to_state()
	saved.refit_remove(0, "LT", 3)
	check(saved.storage.size() == 1 and saved.storage[0].id == "ammo_mg", "Kein intaktes Fach aus Schrott")


func screens() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	var ui: CareerUI = main.career_ui
	var k := game()
	ui.career = k
	ui._repair_zone = "MT"
	ui.show_refit(0, true)
	await settle()
	for b in main.menu_layer.find_children("*", "Button", true, false):
		if b.text.begins_with("Ausbauen: Fach MG"):
			b.pressed.emit()
			break
	await settle("slots")
	check(main.menu_layer.find_child("RefitSlots", true, false).show_slots, "Platzanzeige")
	for b in main.menu_layer.find_children("*", "Button", true, false):
		if b.text.begins_with("Fach MG · 0,5 t") and not b.disabled:
			b.pressed.emit()
			break
	await settle("half")
	check(main.menu_layer.find_child("FreeSlots", true, false).text.begins_with(str(Career.zone_slots_free(k.active_mech(), "MT")) + " von "), "Freie Plätze nach Einbau")
	for b in main.menu_layer.find_children("*", "Button", true, false):
		if b.text.contains("100 Schuss nachladen"):
			b.pressed.emit()
			break
	await settle()
	check(k.active_mech().ammo_left("w_mg") == 100 and k.ammo.mg == 100, "Halbes Fach aus dem Umbau nachgeladen")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	bins()
	inventory()
	await screens()
	print("%d Prüfungen, %d Fehler" % [count, failed])
	quit(1 if failed else 0)
