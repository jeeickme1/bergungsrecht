extends SceneTree
## Wirtschaft über drei Akte mit vorgegebenen Siegen. Keine Prognose der KI-Siegquote.
## Echte Stations- und Vertragsabrechnung, feste Rücklage statt gewürfelter Schäden.

func fight(k: Career, n: Dictionary) -> int:
	var fights := 0
	while true:
		var f := k.prepare_fight(n)
		if f.kind != "fight":
			push_error("Vertrag nicht spielbar " + n.id)
			return -1000
		var c := Combat.new()
		c.setup_custom(n.get("map_seed", 492), f.mine, f.enemies, [true, true], f.opts)
		c.result = 0
		c.phase = Combat.Phase.OVER
		c.turn = 9
		var out := k.after_fight(c)
		k.pay_unused_picks(out, mini(2, out.picks))
		fights += 1
		if n.type != "start":
			k._book(-mini(k.credits, 22000), "Reparaturrücklage")
		if not k.campaign_next():
			break
	return fights


func simulate(seed_value: int, kind: int) -> bool:
	var k := Career.new()
	k.new_game(seed_value)
	k.choose_start_mech("clint", "material")
	k.apply_origin("techniker", "zielen")
	var service := 0
	var fights := 0
	var low := k.credits
	var act3_start := 0
	var bonuses := 0
	for act in range(1, 4):
		if act == 2:
			k.start_act2("rebel" if seed_value % 2 else "creditor")
		elif act == 3:
			if not k.start_act3():
				return false
			act3_start = k.credits
		for row in Career.ROWS:
			if k.at_base():
				if not Act3.sign_contract(k, kind):
					return false
			if act == 3 and row == Career.BOSS_ROW:
				Act3.choose_successor(k, 1)
			var choices := k.reachable()
			if choices.is_empty():
				return false
			var n: Dictionary = choices[0]
			for option in choices:
				if option.type == "contract":
					n = option
					break
			var res := k.enter(n.id)
			if res.get("kind") == "briefing":
				fights += fight(k, n)
			if k.rate_due_in() == 1:
				service += k.fleet_cost()
			k.finish_encounter()
			low = mini(low, k.credits)
			if k.game_over != "":
				print(k.game_over)
				return false
	for entry in k.home.history:
		bonuses += entry.bonus
	print("%d,%d,%d,%d,%d,%d,%d,%d" % [seed_value,kind,fights,service,low,act3_start,k.credits,bonuses])
	return fights > 0 and k.act_done and k.home.history.size() == 3


func _initialize() -> void:
	print("seed,vertrag,gefechte,mechunterhalt,minimum,vor_akt3,ende,praemien")
	var passed := 0
	for seed_value in [4920, 4921, 4922, 4923]:
		for kind in 3:
			passed += int(simulate(seed_value, kind))
	print("Abschlüsse %d/12" % passed)
	quit(int(passed != 12))
