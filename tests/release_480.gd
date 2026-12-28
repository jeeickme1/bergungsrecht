extends SceneTree

var count := 0
var failed := 0


func check(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		failed += 1
		push_error(label)


func duel(record: bool, target := "atlas", tn := 2) -> Combat:
	var c := Combat.new()
	var a := Mech.create("centurion")
	var b := Mech.create(target)
	c.setup_custom(480, [a], [b], [true, true], {"positions": [[Vector2i(7, 10)], [Vector2i(7, 9)]]})
	c.phase = Combat.Phase.WEAPONS
	c.record_volley = record
	c.rng.seed = 13
	for wid in ["w_ac10", "w_ac10", "w_ml"]:
		c.declarations.append({"a":a.uid, "t":b.uid, "wid":wid, "side":HexMap.Side.FRONT, "tn":tn, "partial":false})
	c._resolve_weapons()
	return c


func shock() -> void:
	for i in 4:
		check(Combat.shock_units(["w_ac2","w_ac5","w_ac10","w_ac20"][i]) == i + 1, "Kaliber")
	var c := duel(false)
	var b: Mech = c.units[1]
	check(c._shock.get(b.uid, 0) == 6, "Kappung")
	b.damage_phase = c.psr_threshold(b)
	c._resolve_psrs()
	check(c._shock.is_empty() and "AK-Erschütterung 6/6 → +3" in "\n".join(c.log_lines), "Protokoll und Rücksetzung")
	c = duel(false, "atlas", 40)
	check(c._shock.is_empty(), "Fehlschüsse")
	c = duel(false)
	c.units[1].damage_phase = 0
	c.units[1].pending_psr.append(["Wasser", 0])
	c._resolve_psrs()
	check("AK-Erschütterung" not in "\n".join(c.log_lines), "Keine fremden Proben")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	shock()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._close_overlay()
	main.career_ui.career = Career.new()
	Settings.tutorial_on = false
	Settings.anim = 0
	for target in ["atlas", "goblin", "locust"]:
		var actual := duel(true, target)
		var reference := duel(false, target)
		var first := Snapshot.load_combat(actual.anim[0].snapshot)
		var hits := actual.anim.filter(func(e): return e.k == "impact")
		check(hits.size() == 3 and first.units[1].damage_phase == 0, "Ungeschädigt vor Treffer")
		var one := Snapshot.load_combat(hits[0].snapshot)
		check(one.log_lines.size() > first.log_lines.size() and one.log_lines.size() < actual.log_lines.size(), "Protokoll in Schritten")
		check(actual.rng.state == reference.rng.state and actual.log_lines == reference.log_lines, "Regeln und Zufall unverändert")
		main.resume_career_combat(actual)
		var view: HexView = main.hex_view
		check(view.anim_playing and view.combat != actual and view.units[1].damage_phase == 0, "Kein Vorgriff")
		var impact := view._anim.filter(func(e): return e.k == "impact")[0] as Dictionary
		view._process(impact.start * 0.9)
		check(view.units[1].damage_phase == 0, "Flug")
		view._process(impact.start * 0.11)
		check(view.units[1].damage_phase == one.units[1].damage_phase and view.combat.log_lines == one.log_lines, "Einschlag")
		if target == "goblin":
			view._process(view._anim_end + 1.0)
		else:
			view.stop_anim()
		check(view.combat == actual and view.map == actual.map and view.units[1] == actual.units[1], "Überspringen")
		await process_frame
	print("%d Prüfungen, %d Fehler" % [count, failed])
	quit(int(failed > 0))
