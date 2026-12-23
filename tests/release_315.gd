extends SceneTree
## Mit eigenem HOME starten. Tests schreiben Karriere, Metaebene und Protokoll nach user://.
var checks := 0
var failed := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(message)


func fixture(count := 2, kind := "contract", mission := "", difficulty := "normal") -> Career:
	var k := Career.new()
	k.new_game(315, CareerConfig.preset(difficulty))
	k.act = 2
	k.act2_path = "creditor"
	for i in range(1, count):
		var p := Career.new_pilot("Pilot%d" % i, 4, 5)
		p["mech"] = i
		k.pilots.append(p)
		k.hangar.append(Mech.create(["", "hatchetman", "falcon", "centurion"][i]).to_state())
	var n := {"id": "test", "row": 11 if kind == "boss" else 7, "type": kind, "client": "", "title": kind,
		"mission": mission, "map_seed": 777, "env": "city", "base_reward": 35000, "reward": 55000,
		"salvage": 3, "next": [], "nemesis": kind == "elite"}
	k.rows = [[n]]
	k._fill_enemies(n)
	k.enter("test")
	return k


func combat(k: Career) -> Combat:
	var f := k.prepare_fight(k.current())
	var c := Combat.new()
	c.setup_custom(112, f.mine, f.enemies, [true, true], f.opts)
	return c


func reload_career(k: Career) -> Career:
	k.save()
	var loaded := Career.new()
	check(loaded.load_game(), "Spielstand laden")
	return loaded


func bosses() -> void:
	for size in range(1, 5):
		var k := fixture(size, "boss")
		var n := k.current()
		var enemies: Array = n.enemies.duplicate(true)
		check(enemies.size() == [0, 1, 2, 4, 6][size], "Brakks Eskorte")
		check(k.reserve_turns(n).size() == maxi(0, size - 2), "Reserve")
		check(k.event_description("wounded_pirate").choices[0].contains("VTOL"), "Pirat Akt II")
		k.event_choice("wounded_pirate", 0)
		var f := k.prepare_fight(n)
		check(f.opts.get("reserve", {}) == k.reserve_turns(n), "Reserve wie im Briefing")
		check(f.opts.boss_cards.has("sharpshooter") == (size == 4), "Fallback ohne VTOL")
		if size == 4:
			check(k.briefing_text(n).contains("Runde 5") and f.opts.reserve.values().has(5), "VTOL verspätet")
		if size > 1:
			k.toggle_deploy(size - 1)
			k = reload_career(k)
			k._fill_enemies(k.current())
			check(k.current().enemies == enemies, "Abwahl und Neuladen")
		else:
			n.loan = true
			var c := combat(k)
			check(c.team_units(0).size() == 2, "Leihpilot")
			c.result = 0
			var out := k.after_fight(c)
			check(k.hangar.size() == 1 and k.pilots.size() == 1 and out.picks == 2, "Leihmech zurück")
		k = fixture(size, "elite")
		n = k.current()
		var budget: float = k.lance_strength(true) * Career.ROW_BUDGET[n.row] * 1.3 * k.cfg.enemy * Act2.budget(n.row, Career.ROWS)
		check(n.enemies[0].nemesis and (k.enemy_strength(n.enemies) <= budget or (n.enemies.size() == 1 and n.over_budget)), "Elitebudget")
	var k := fixture(2, "boss")
	var n := k.current()
	k.act = 1
	check(k.boss_cards().has("sharpshooter"), "Ruk ohne Hinweis")
	k.event_choice("wounded_pirate", 0)
	check(not k.boss_cards().has("sharpshooter"), "Ruk mit Hinweis")
	k.event_choice("wounded_pirate", 1)
	n.prep = "sabotage"
	var f := k.prepare_fight(n)
	check(f.enemies[0].zones.MT.armor == f.enemies[0].zones.MT.armor_max and
		f.enemies[0].get_meta("init_pilot") == Career.ENEMY_INIT.veteran - 4, "Funksabotage mit Hilfe")
	k.hangar[0].zones.MT.armor = 0
	k.flags.mechanics = 1
	n.prep = "repair"
	f = k.prepare_fight(n)
	check(f.mine[0].zones.MT.armor == 16 and k.hangar[0].zones.MT.armor == 0, "Feldreparatur ohne Stapeln")
	n.prep = "intel"
	check(k.prepare_fight(n).opts.init_bonus[0] == 1, "Aufklärung")


func paths() -> void:
	for path in ["rebel", "creditor"]:
		var k := Career.new()
		k.new_game(315)
		k.start_act2(path)
		var forced := 0
		for row in k.rows:
			for n in row:
				if not n.next.is_empty() and n.next.all(func(id): return k.node(id).type == "elite"):
					forced += 1
		check(forced == 0, "Ausweichpfad Akt II")
		k.enter(k.rows[0][0].id)
		check(k.briefing_text(k.current()).contains("Rückkauf"), "Vertrag Akt II")
	for won in [false, true]:
		var k := fixture()
		k.current().type = "event"
		k.convoy_ambush()
		var c := combat(k)
		if won:
			c.result = 0
		else:
			c.retreat(0)
		var out := k.after_fight(c)
		check(out.card == won and k.flags.has("mechanics") == won, "Konvoihilfe nur nach Rettung")


func money() -> void:
	for difficulty in ["normal", "hart"]:
		var k := fixture(2, "contract", "", difficulty)
		var start := k.credits
		var amount := k.advance_amount(k.current())
		var c := combat(k)
		k.save_combat(c)
		k = reload_career(k)
		c = k.restore_combat()
		check(c.retreat(0) == "", "Rückzug")
		var out := k.after_fight(c)
		check(k.credits == start + roundi(amount / 3.0) and out.xp == 0, "Sofortabbruch")
		check((k.game_over != "") == (difficulty == "hart"), "Schwierigkeit Rückzug")
	var k := fixture()
	var start := k.credits
	var amount := k.advance_amount(k.current())
	var c := combat(k)
	c._engage(c.team_units(0)[0])
	c.turn += 1
	k.save_combat(c)
	k = reload_career(k)
	c = k.restore_combat()
	c.retreat(0)
	var out := k.after_fight(c)
	check(k.credits == start + amount and out.xp == 1, "Geordneter Rückzug")
	for path in ["creditor", "rebel"]:
		for debt in [0, 200000]:
			k = fixture()
			k.act2_path = path
			k.debt = debt
			k.meta_bon = {"bergung": 1}
			k.current().campaign = true
			start = k.credits
			amount = k.advance_amount(k.current())
			c = combat(k)
			c.result = 0
			out = k.after_fight(c)
			check(out.reward == 0 and k.credits == start + amount, "Feldzug, erste Etappe")
			check(out.picks == 5 and out.negotiated == 1, "Bergung mit Ehrenbonus")
			check(Career.unused_value(out, 2) == roundi(2.75 * out.trade), "Grundrechte zuerst")
			check(Career.unused_value(out, 4) == roundi(0.75 * out.trade), "Bergung Rückkauf")
			k.pay_unused_picks(out, 4)
			start = k.credits
			k.pay_unused_picks(out, 4)
			check(k.credits == start and k.campaign_next(), "Einmaliger Rückkauf")
			c = combat(k)
			check(k.credits == start, "Kein zweiter Vorschuss")
			c.result = 0
			out = k.after_fight(c)
			check(out.reward > 0 and k.credits == start + out.reward, "Siegprämie")
			check((k.debt < debt) == (path == "creditor" and debt > 0), "Vargas Einbehalt")


func pilots() -> void:
	var k := fixture(2, "contract", "recon")
	k.add_xp(12)
	k.specialize(0, "scout")
	k.specialize(0, "ace")
	check(k.pilots[0].role == "scout" and k.pilots[0].xp == 6, "Einmalige Spezialisierung")
	var c := combat(k)
	var m: Mech = c.team_units(0)[0]
	check(m.get_meta("init_pilot") == 2, "Späher")
	m.pos = c.objectives[0].pos
	c._recon_check(m)
	c._recon_check(m)
	c.retreat(0)
	var out := k.after_fight(c)
	check(out.xp == 2 and k.current().advance_paid == k.advance_amount(k.current()), "Scan ohne Schuss")
	k = fixture(2, "contract", "hold")
	c = combat(k)
	check(c.reserves.size() == k.reserve_turns(k.current()).size(), "Verstärkung bei Stellung halten")
	c.team_units(0)[1].pos = c.hold_area[0]
	c._hold_check()
	c.retreat(0)
	out = k.after_fight(c)
	check(out.xp == 2 and k.pilots[1].xp == 2, "Stellung halten")
	k = fixture(2, "contract", "assassinate")
	c = combat(k)
	m = c.unit(c.target_uid)
	m.ejected = true
	m.set_meta("last_by", c.team_units(0)[1].uid)
	c._check_end()
	check(c.mission_credit.has(c.team_units(0)[1].uid), "Attentat")
	for i in 3:
		k._bond_win(k.pilots, [])
	k = reload_career(k)
	check(k.paired() and k.prepare_fight(k.current()).opts.init_bonus[0] == 1, "Bindung nach Neuladen")
	k.pilots[1].mech = -1
	check(not k.paired(), "Bindung nur bei gemeinsamer Aufstellung")


func cards() -> void:
	var k := fixture()
	k.deck = ["cover_fire", "salvage_window"]
	var c := combat(k)
	var m: Mech = c.team_units(0)[0]
	var d := c.deck_of(m)
	check(c.play_card(m, d.hand.find("cover_fire")) == "", "Deckungsfeuer")
	check(c.team_units(0)[1].fx.tmm_bonus == 2 and m.fx.tn_mod == 2, "Schutz und Malus")
	check(c.play_card(m, 0) != "", "Nur eine Karte je Runde")
	m.tactics = 4
	d.hold = "salvage_window"
	c._draw_cards()
	check(c.play_card(m, d.hand.find("salvage_window")) == "", "Bergungsfenster")
	c = Snapshot.load_combat(Snapshot.save_combat(c))
	var target: Mech = c.team_units(1)[0]
	target.zones.MT.destroyed = true
	target.ejected = true
	var items := k.salvage_list(c)
	check(c.salvage_window and items[0].wreck and items[0].cost == 2, "Bergungsfenster nach Laden")
	k = fixture()
	var start := k.credits
	k.buy_spares()
	k.special_payment(1000)
	k._book(45000, "Testguthaben")
	var file := FileAccess.open(RunLog.path, FileAccess.READ)
	var log_text := file.get_as_text()
	var balance := k.credits
	for line in Array(log_text.split("\n")).slice(0, -1):
		if "Konto | " in line and "Stand " in line:
			var columns := String(line).split(" | ")
			if columns[1] in ["Testguthaben", "Material", "Schuldendienst"]:
				balance -= int(columns[2])
	check(balance == start, "Buchungen und Saldo")
	for text in ["gezogen", "spielbar", "gehalten", "gespielt", "Vorschuss Start", "Vorschuss Einsatz", "Bergungsrechte", "Siegprämie"]:
		check(log_text.contains(text), "Protokoll " + text)


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	RunLog.start("test")
	bosses()
	paths()
	money()
	pilots()
	cards()
	RunLog.stop()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main._close_overlay()
	var ui: CareerUI = main.career_ui
	ui.career = fixture(1, "boss")
	ui.show_briefing(ui.career.current())
	await process_frame
	ui.show_pilots(func(): pass)
	await process_frame
	ui.show_event("wounded_pirate")
	await process_frame
	ui.career = fixture()
	ui.show_briefing(ui.career.current())
	await process_frame
	print("%d Prüfungen, %d Fehler" % [checks, failed])
	quit(1 if failed > 0 else 0)
