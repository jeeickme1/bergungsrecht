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
	k.new_game(460)
	k.apply_meta({"veteran": 1, "taktik": 1, "soeldner": 1})
	k.choose_start_mech("clint", "material")
	return k


func dock(k: Career) -> void:
	k.act = 2
	k.act_done = true
	k.start_act3()


func market(k: Career) -> Dictionary:
	k.apply_origin("bauer", "zielen")
	var n: Dictionary = k.rows[0][0]
	k.enter(n.id)
	n.fought = true
	return FieldDealer.open(k)


func start_checks() -> void:
	var k := game()
	check(k.pilots[0].gunnery == 3 and k.training_bonus("zielen").contains("3 → 2"), "Veteran")
	check(k.training_bonus("taktik", "soeldner").contains("2 → 3"), "Söldnerkind")
	k.apply_origin("soeldner", "taktik")
	check(k.pilots[0].tactics == 3 and k.material_credit() == 5000 and k.spares == 9, "Ausbildung und Ausgleich")
	k = game()
	k.apply_origin("techniker", "zielen")
	check(k.armor_scrap_total() == 48 and k.spares == 12 and k.pilots[0].gunnery == 2, "Techniker")
	k = game()
	k.apply_origin("bauer", "schrauben")
	check(k.armor_scrap_total() == 56 and k.structure_scrap == 25, "Agro-Mech und Ausbildung")
	k = game()
	k.storage_tons = k.storage_used()
	check(k.origin_bonus("bauer").contains("0 Panzer") and k.training_bonus("schrauben", "bauer").contains("0 Struktur"), "Kein Platz")
	k.apply_origin("bauer", "schrauben")
	check(k.storage_used() <= k.storage_tons, "Lagergrenze")
	for area in CareerConfig.AREAS:
		for level in ["leicht", "hart"]:
			var cfg := CareerConfig.apply_area(CareerConfig.defaults(), area, level)
			check(CareerConfig.area_level(cfg, area) == level and CareerConfig.preset_of(cfg) == "eigene", area + level)
			for other in CareerConfig.AREAS:
				if area != other:
					check(CareerConfig.area_level(cfg, other) == "normal", "Unabhängig " + other)
	var cfg := CareerConfig.apply_area(CareerConfig.defaults(), "Versorgung", "hart")
	k.new_game(464, cfg)
	k.save()
	var copy := Career.new()
	check(copy.load_game() and copy.cfg == cfg and copy.flags.preset == "eigene", "Einstellungen gespeichert")
	var old := k.to_dict()
	old.cfg.erase("stock")
	old.cfg.erase("late_damage")
	copy.from_dict(old)
	check(copy.cfg.stock == 2 and not copy.cfg.late_damage and copy.cfg.salvage == -1, "Alte Profile")
	k.cfg.late_damage = true
	for i in 12:
		check(k._pick_enemy(5, "regular", 55, false, 6).damage <= 0.201, "Später Vorschaden")


func dealer_checks() -> void:
	var k := game()
	k.cfg.sell = 1.5
	for part in FieldDealer.WEAPONS + ["jump_jet", "heat_sink"]:
		check(FieldDealer.price(part) >= k.sell_value({"id":part, "shots":0}), "Handelspreis " + part)
	var d := market(k)
	check(d.stock.has("ac5") and d.stock.has("armor"), "Zum Clint passende Munition")
	check(d.stock.keys().any(func(id): return id in FieldDealer.WEAPONS), "Standardwaffe")
	var before := k.credits
	var qty: int = d.stock.ac5
	check(FieldDealer.buy(k, "ac5").contains("Gekauft") and k.credits == before and k.material_credit() == 2000, "Teilzahlung")
	check(FieldDealer.buy(k, "structure").contains("Gekauft") and k.credits == before - 6000 and k.material_credit() == 0, "Zuzahlung")
	var copy := Career.new()
	check(copy.load_game() and copy.credits == k.credits, "Konto gespeichert")
	check(FieldDealer.open(copy).stock.ac5 == qty - 1 and copy.material_credit() == 0, "Bestand gespeichert")
	var id: String = d.stock.keys().filter(func(x): return x in FieldDealer.WEAPONS)[0]
	k.storage_tons = k.storage_used()
	before = k.credits
	check(FieldDealer.buy(k, id) == "Lager voll" and k.credits == before, "Keine Abbuchung")
	k.storage_tons += 40
	k.credits = 100000
	for i in int(d.stock[id]):
		check(FieldDealer.buy(k, id).contains("Gekauft"), "Bauteil kaufen")
	before = k.credits
	check(FieldDealer.buy(k, id) == "Ausverkauft" and k.credits == before and k.storage.back().id == id, "Kein Nachfüllen")
	d.closed = true
	check(FieldDealer.buy(k, "armor") == "Handel beendet", "Geschlossen")
	k.current().stage = 1
	var other := FieldDealer.open(k)
	check(other.stage == 1 and not other.closed, "Nächste Etappe")
	k.game_over = "Ende"
	check(FieldDealer.open(k).is_empty(), "Kein Handel bei Karriereende")
	k = game()
	k.credits = 0
	k.buy_scrap("armor")
	check(k.credits == 0 and k.material_credit() == 0 and k.armor_scrap_total() == 56, "Werkstattguthaben")


func routes() -> void:
	var k := game()
	for id in ["warhammer6l", "griffin1e", "vedette2", "inf_motor_laser"]:
		var m := Mech.create(id)
		check(m.combat_ready() and Defs.mech_image(id) != Defs.GENERIC_IMAGE, id)
		check(k.era_available(id) == (id != "griffin1e"), "Zeitlinie " + id)
	check(Mech.create("warhammer6l").count_intact("w_flamer") == 2, "Flammenwerfer")
	check(Mech.create("griffin1e").jump_mp() == 5, "Sparky")
	dock(k)
	k.credits = 0
	check(not k.era_available("griffin1e") and Act3.offers(k)[0].fare == 0, "3030")
	check(not Act3.sign_contract(k, 2) and k.rows.is_empty() and k.at_base(), "Flug zu teuer")
	k.pilots[0].down = 2
	k.credits = 30000
	var before: Dictionary = Act3.offers(k)[2]
	var offer: Dictionary = Act3.offers(k, true, true)[2]
	check(offer.capacity == before.capacity + (60 if offer.freight else 0) and offer.pay == before.pay - (4000 if offer.freight else 0), "Fracht")
	check(offer.missions[0] == before.missions[1] and offer.rights == before.rights - 1, "Kommandorecht")
	check(Act3.sign_contract(k, 2, true, true), "Unterschrift")
	check(k.credits == 18000 and k.home.travel_days == 14 and k.pilots[0].down == 0, "Flug und Genesung")
	check(k.rows[0][0].mission == "recon" and k.rows[1][0].get("transport", 0) == (offer.capacity if offer.limit_step == 1 else 0) and k.rows[1][0].salvage == offer.rights, "Auftragsfolge")
	check(not Act3.sign_contract(k, 2) and k.credits == 18000, "Einmalige Buchung")
	var copy := Career.new()
	check(copy.load_game() and copy.home.contract == offer and copy.credits == k.credits, "Vertrag gespeichert")
	k.encounters = 4
	Act3.settle(k, {"lines":[]})
	check(k.home.history[0].fare == 12000 and k.era_available("griffin1e"), "3042")


func screens() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	var ui: CareerUI = main.career_ui
	var k := game()
	ui.career = k
	ui.new_game()
	await settle()
	main.menu_layer.find_child("Kampf_hart", true, false).pressed.emit()
	await settle("setup")
	ui.show_path()
	await settle("akt1")
	check(main.menu_layer.find_child("CareerMenu", true, false) != null, "Menü")
	market(k)
	ui.finish()
	await settle("handel")
	main.menu_layer.find_child("VisitDealer", true, false).pressed.emit()
	await settle("dealer")
	main.menu_layer.find_child("Trade_ac5", true, false).pressed.emit()
	await settle()
	check(k.material_credit() == 2000, "Kauf per Knopf")
	main.menu_layer.find_child("DealerHangar", true, false).pressed.emit()
	await settle()
	check(main.overlay.visible, "Hangar")
	main.overlay.find_child("Refit0", true, false).pressed.emit()
	await settle()
	main.menu_layer.find_child("BackFromRefit", true, false).pressed.emit()
	await settle()
	check(main.overlay.visible, "Umbau zurück zum Händlerhangar")
	main._close_overlay()
	main.menu_layer.find_child("LeaveDealer", true, false).pressed.emit()
	await settle()
	check(k.encounters == 1, "Keine zusätzliche Station")
	k.hangar.append(Mech.create("centurion").to_state())
	k.hangar.append(Mech.create("warhammer6l").to_state())
	ui.show_path()
	await settle()
	var path: ScrollContainer = main.menu_layer.find_child("CampaignScroll", true, false)
	var bar := path.get_v_scroll_bar()
	path.scroll_vertical = int((bar.max_value - bar.page) * 0.6)
	var original_y := path.scroll_vertical
	check(original_y > 0 and original_y < bar.max_value - bar.page, "Karte gescrollt")
	print("Kartenposition ", original_y, " von ", bar.max_value - bar.page)
	ui.show_hangar()
	await settle()
	var hangar: ScrollContainer = main.overlay.find_child("HangarScroll", true, false)
	hangar.scroll_vertical = 580
	main.overlay.find_child("Refit1", true, false).pressed.emit()
	await settle()
	main.menu_layer.find_child("BackFromRefit", true, false).pressed.emit()
	await settle()
	check(main.overlay.find_child("HangarScroll", true, false).scroll_vertical == 580, "Hangarposition")
	check(main.menu_layer.find_child("CampaignScroll", true, false).scroll_vertical == original_y, "Kartenposition")
	main._close_overlay()
	k.start_act2("rebel", "Grenzwacht von Hesper IV")
	k.credits = 0
	k.unit_name = "Grenzwacht und freie Händler der äußeren Kolonien"
	ui.show_path()
	await settle("akt2")
	k.credits = 100000
	dock(k)
	ui.show_path()
	await settle("basis")
	ui._show_contracts(1)
	await settle()
	for key in ["Freight", "Command"]:
		main.menu_layer.find_child(key, true, false).pressed.emit()
		await settle()
	await settle("route")
	main.menu_layer.find_child("SignContract", true, false).pressed.emit()
	await settle("plan")
	check(k.home.contract.command and (k.home.contract.freight or k.home.contract.limit_step == -1), "Navigation Vertrag")
	k.hangar = [Mech.create("warhammer6l").to_state(), Mech.create("griffin1e").to_state()]
	ui.show_hangar()
	await settle("modelle")
	main._close_overlay()
	for retreat in [false, true]:
		k = game()
		k.apply_origin("miliz", "steuern")
		ui.career = k
		var n: Dictionary = k.rows[0][0]
		k.enter(n.id)
		var data := k.prepare_fight(n)
		var c := Combat.new()
		c.setup_custom(460, data.mine, data.enemies, [true, true], data.opts)
		if retreat:
			c.retreated = 0
			c.result = 1
		else:
			c.result = 0
		c.phase = Combat.Phase.OVER
		ui.after_fight(c)
		await settle()
		if retreat:
			main.menu_layer.find_child("AfterRetreat", true, false).pressed.emit()
		else:
			ui.continue_game()
			await settle()
			check(ui.career.current().has("salvage_pending"), "Bergung nach Laden")
			main.menu_layer.find_child("TakeSalvage", true, false).pressed.emit()
		await settle()
		check(main.menu_layer.find_child("VisitDealer", true, false) != null, "Nachschub nach Sieg oder Rückzug")
		ui.continue_game()
		await settle()
		main.menu_layer.find_child("SkipDealer", true, false).pressed.emit()
		await settle()
		check(ui.career.encounters == 1, "Überspringen")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	start_checks()
	dealer_checks()
	routes()
	await screens()
	print("%d Prüfungen, %d Fehler" % [count, failed])
	quit(1 if failed else 0)
