extends SceneTree
## Vergleich mit 4.1.0. Mit temporärem HOME und -- baseline, supply oder trial starten.
func _init() -> void:
	var mode := OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "supply"
	for veteran in [false, true]:
		for i in 4:
			var k := Career.new()
			k.new_game(4670 + i)
			if veteran:
				k.apply_meta({"veteran": 1, "vorrat": 1})
			k.choose_start_mech("clint", "material")
			k.apply_origin(["bauer", "techniker", "garde", "miliz"][i], "zielen")
			var bills := 0
			var dry := 0
			var fights := 0
			for r in 4:
				var n: Dictionary = k.rows[r][0]
				if r == 0:
					n.enemies[0].mech = "urbanmech"
				else:
					n = {"id":"bench%d" % r, "row":r, "type":"contract", "map_seed":600 + r, "env":"normal", "base_reward":30000, "salvage":2, "mission":"", "client":"Rat von Hesper"}
					k.rows[r] = [n]
					k._fill_enemies(n)
				if k.lance().is_empty():
					break
				k.position = n.id
				k.visited.append(n.id)
				var f := k.prepare_fight(n)
				var c := Combat.new()
				c.max_turns = 25
				c.setup_custom(46000 + i * 10 + r, f.mine, f.enemies, [false, false], f.opts)
				fights += 1
				var out := k.after_fight(c)
				if k.game_over != "":
					break
				if out.won:
					k.pay_unused_picks(out, 0)
				if mode != "baseline":
					var dealer = load("res://scripts/core/field_dealer.gd")
					dealer.open(k)
					if k.armor_scrap_total() < 12:
						dealer.buy(k, "armor")
					for t in k.ammo_types_needed():
						if k.ammo.get(t, 0) <= 0:
							dealer.buy(k, t)
				for hi in k.hangar.size():
					k.reload(hi)
					dry += int(k.reload_preview(hi)[1] > 0)
					var funds := k.credits
					k.repair(hi, "field")
					bills += funds - k.credits
				k.finish_encounter()
				if k.game_over != "":
					break
			print("early,",mode,",",int(veteran),",",i,",",fights,",",k.wins,",",k.chron.get("retreats", 0),",",bills,",",dry,",",int(k.game_over.contains("Pleite")),",",k.encounters,",",k.credits,",",k.armor_scrap_total(),",",k.structure_scrap,",",k.spares)
			if mode == "baseline":
				continue
			# Dieselben Lanzen und Karten ab Station 7, nur der Vorschaden ändert sich.
			for kind in ["contract", "elite"]:
				k.new_game(4670 + i)
				if veteran:
					k.apply_meta({"veteran": 1})
				k.cfg["late_damage"] = mode == "trial"
				var n := {"id":"late", "row":7, "type":kind, "env":"normal", "map_seed":4800+i, "mission":"", "base_reward":30000, "salvage":2}
				k._fill_enemies(n)
				var f := k.prepare_fight(n)
				var c := Combat.new()
				c.max_turns = 25
				c.setup_custom(4800+i, f.mine, f.enemies, [false, false], f.opts)
				print("late,",mode,",",int(veteran),",",i,",",kind,",",int(c.result == 0),",",n.enemies[0].damage)
	quit()
