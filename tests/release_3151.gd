extends SceneTree
## Mit temporärem HOME ausführen. Die Szenarien schreiben Spielstände nach user://.
var checks := 0
var failed := 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(msg)


func fixture() -> Career:
	var k := Career.new()
	k.new_game(3151)
	k.hangar.append(Mech.create("phoenixhawk").to_state())
	k.hangar.append(Mech.create("hatchetman").to_state())
	return k


func hangar() -> void:
	var k := fixture()
	var start := k.credits
	var salary := k.wages()
	k.recruit(1)
	check(k.pilots.size() == 2 and k.pilot_of(1) == 1 and k.pilot_ready(1), "Rekrut steigt ein")
	check(k.pilots[1].gunnery == 5 and k.pilots[1].piloting == 7, "Grünschnabel")
	check(k.credits == start and k.wages() == salary + k.pilot_wage(), "Nur laufender Sold")
	k.recruit(1)
	k.recruit(0)
	check(k.pilots.size() == 2, "Kein Überschreiben aktiver Piloten")
	k.pilots[1].down = 2
	k.recruit(1)
	check(k.pilot_of(1) == 2 and k.pilot_mech(1) == -1 and k.pilots[1].down == 2, "Vertretung")
	k.recruit(2)
	k.jobs = [{"index": 1}, {"index": 2}]
	var value := k.mech_value(1)
	k.sell_mech(1)
	check(k.credits == start + value and k.hangar.size() == 2, "Verkauf")
	check(k.jobs == [{"index": 1}] and k.pilot_mech(2) == -1 and k.pilot_mech(3) == 1, "Indizes nach Verkauf")
	k.dismantle_mech(0)
	k.sell_mech(-1)
	check(k.hangar.size() == 2, "Kommandant und ungültige Indizes geschützt")
	k = fixture()
	k.set_active(2)
	k.hangar[1].zones.LA.destroyed = true
	k.storage_tons = k.storage_used()
	var loot := k.dismantle_preview(1)
	var before := k.storage.size()
	var sp := k.spares
	var a := k.armor_scrap_total()
	var st := k.structure_scrap
	var ammo := k.ammo.duplicate()
	check(k.credits == start and k.hangar.size() == 3, "Vorschau unverbindlich")
	check(loot.parts.jump_jet == 6 and loot.parts.w_ml == 1, "Doppelte Ausrüstung, zerstörte Zone")
	check(not loot.ammo.is_empty(), "Munition gefunden")
	var arm := 0
	var structure := 0
	for z in k.hangar[1].zones.values():
		if not z.destroyed:
			arm += z.armor + z.rear
			structure += z.structure
	check(loot.armor == arm and loot.structure == structure, "Restpanzerung inklusive Rücken und Struktur")
	k.dismantle_mech(1)
	var count := 0
	for n in loot.parts.values():
		count += n
	check(k.credits == start and k.storage.size() == before + count, "Teile statt Geld")
	check(k.storage_free() == 0 and is_equal_approx(k.storage_used(), k.storage_tons + loot.tons), "Überladung")
	check(k.structure_scrap == st + structure and k.armor_scrap_total() == a + arm and k.spares == sp + loot.spares, "Materialbilanz")
	for kind in loot.ammo:
		check(k.ammo[kind] == ammo.get(kind, 0) + loot.ammo[kind], "Munitionsbilanz")
	var loaded := Career.new()
	check(loaded.load_game() and loaded.active == 1 and loaded.active_mech().id == "hatchetman", "Aktiver Index nach Laden")
	check(loaded.storage == k.storage and loaded.ammo == k.ammo, "Lager bleibt erhalten")
	loaded.dismantle_mech(0)
	loaded.dismantle_mech(0)
	check(loaded.hangar.size() == 1 and loaded.active == 0, "Letzter Mech bleibt erhalten")


func settle(label: String) -> void:
	for i in 6:
		await process_frame
	if OS.get_cmdline_user_args().has("--capture"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://" + label + ".png")


func button_with(parent: Node, prefix: String) -> Button:
	for child in parent.find_children("*", "Button", true, false):
		if child.text.begins_with(prefix):
			return child
	return null


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	Settings.tutorial_on = false
	var office: OfficeView = main.menu_layer.get_node("Office")
	office.trophies = ["gold", "silver", "bronze", "gold", "silver", "bronze", "gold", "silver"]
	office.queue_redraw()
	for id in OfficeView.ORDER:
		check(office.spot_at(office.spot_rect(id).get_center()) == id, "Menüziel " + id)
	await settle("office")
	hangar()
	var ui: CareerUI = main.career_ui
	ui.career = fixture()
	ui.show_hangar()
	await settle("hangar")
	check(main.overlay.find_child("HangarCard1", true, false) != null, "Hangarkarte")
	var sc: ScrollContainer = main.overlay.find_child("HangarCard1", true, false).get_parent().get_parent()
	sc.scroll_vertical = 570
	await settle("options")
	ui._confirm_disposal(1, true)
	await settle("dismantle")
	ui._pick_pilot(1)
	await settle("pilot")
	var hire: Button = button_with(main.overlay, "Grünschnabel einsetzen")
	hire.pressed.emit()
	await process_frame
	button_with(main.overlay, "Einsetzen").pressed.emit()
	await process_frame
	check(ui.career.pilot_of(1) == 1, "Rekrut aus dem Pilotenmenü")
	ui._confirm_disposal(2, false)
	button_with(main.overlay, "Abbrechen").pressed.emit()
	await process_frame
	check(ui.career.hangar.size() == 3, "Verkauf abbrechen")
	ui._confirm_disposal(2, true)
	button_with(main.overlay, "Zerlegen bestätigen").pressed.emit()
	await process_frame
	check(ui.career.hangar.size() == 2, "Demontage bestätigen")
	var k := ui.career
	k.hangar[0] = Mech.create("phoenixhawk1k").to_state()
	var n: Dictionary = k.rows[0][0]
	k.enter(n.id)
	var f := k.prepare_fight(n)
	var c := Combat.new()
	c.setup_custom(3151, f.mine, [Mech.create("hunchback"), Mech.create("vindicator")], [true, false],
		{"decks": {0: ["target_lock"]}, "draw": 1, "env": "desert",
		"positions": [[Vector2i(9, 10), Vector2i(8, 11)], [Vector2i(6, 6), Vector2i(8, 7)]]})
	var lead: Mech = c.team_units(0)[0]
	var wing: Mech = c.team_units(0)[1]
	lead.declared = true
	for enemy in c.team_units(1):
		enemy.declared = true
	c.phase = Combat.Phase.WEAPONS
	c.turn = 3
	var deck := c.deck_of(wing)
	deck.draw_pile.assign(["steady", "juke", "brace"])
	deck.discard.assign(["coolant", "hold", "steady", "brace", "juke", "alpha"])
	check(c.play_card(wing, 0) == "" and deck.hand.is_empty(), "L2 spielt die letzte Karte")
	main.resume_career_combat(c)
	main._select_unit(lead)
	main._refresh()
	await settle("empty")
	check(main.card_bar.size.y <= 64 and main.card_bar.get_child(1).text.contains("Stapel 3 · Ablage 7"), "Leere Hand bleibt einzeilig")
	check(main.btn_main.get_global_rect().end.y <= main.size.y and main.actions.get_parent().size.y >= 192, "Hauptknopf und Aktionen erreichbar")
	main._select_unit(wing)
	main.assign[wing.weapons()[0].key] = c.team_units(1)[1].uid
	main._refresh()
	await settle("wing")
	check(not main.btn_main.disabled and main.btn_main.text.begins_with("Feuer erklären"), "Waffenbefehl erreichbar")
	lead.injuries = 6
	main.sel_uid = lead.uid
	main.card_uid = lead.uid
	main._build_cards()
	check(main.card_uid == wing.uid and main.card_bar.visible, "Übernahme nach Pilotentod")
	c._draw_cards()
	main._build_cards()
	check(not deck.hand.is_empty() and main.card_bar.get_child(1) is Button, "Nachziehen trotz Ausfall")
	var battle: ScrollContainer = main.find_child("BattleScroll", true, false)
	battle.get_child(0).custom_minimum_size.y = main.size.y + 300
	await settle("scroll")
	check(TouchScroll._scrollable(battle), "Scrollreserve bei Überhöhe")
	check(main.touch_scroll.find_at(main.hex_view.get_global_rect().get_center()) == battle, "Wischgeste erreicht Scrollreserve")
	TouchScroll.set_scroll(battle, 200)
	check(battle.scroll_vertical == 200 and main.btn_main.get_global_rect().end.y <= main.size.y, "Feststehende Fußzeile")
	wing.ejected = true
	main._build_cards()
	check(not main.card_bar.visible, "Keine lebende Einheit")
	print("%d Prüfungen, %d Fehler" % [checks, failed])
	quit(1 if failed else 0)
