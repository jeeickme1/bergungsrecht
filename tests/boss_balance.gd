extends SceneTree
## Feste Aufstellungen, auf v3.12.1 und v3.15.0 mit demselben Skript ausführbar.
## Ohne --fight nur Aufstellung. Mit --fight KI gegen KI (keine Piloteneingaben).

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	print("version,seed,act,difficulty,units,honor,career_start,boss_contact,enemies,strength_ratio,win,round")
	for j in 10:
		for act in [1, 2]:
			var difficulty: String = ["leicht", "normal", "hart"][j % 3]
			var count := 1 + j % 4
			var k := Career.new()
			k.cfg = CareerConfig.preset(difficulty)
			k.act = act
			k.act2_path = "rebel"
			k.rng.seed = 50000 + j
			var full: bool = j >= 5
			if full:
				var meta := Meta.new()
				for key in Meta.UNLOCKS:
					meta.unlocked[key] = meta.max_level(key)
				k.meta_bon = meta.bonuses()
			for i in count:
				var veteran := int(full and i == 0)
				var p := Career.new_pilot("Pilot%d" % i, 4 - veteran, 5 - veteran)
				p["mech"] = i
				if full:
					p["morale"] = 1
				k.pilots.append(p)
				k.hangar.append(Mech.create(["phoenixhawk", "hatchetman", "falcon", "centurion"][i]).to_state())
			var n := {"id": "boss", "type": "boss", "row": 11, "map_seed": 10000 + j, "env": "normal" if act == 1 else "city"}
			k._fill_enemies(n)
			var ratio := k.enemy_strength(n.enemies) / k.lance_strength()
			var win := ""
			var turns := ""
			if args.has("--fight"):
				var f := k.prepare_fight(n)
				var c := Combat.new()
				c.max_turns = 30
				c.setup_custom(30000 + j, f.mine, f.enemies, [false, false], f.opts)
				win = str(int(c.result == 0)) if c.is_over() else "offen"
				turns = str(c.turn)
			print("%s,%d,%d,%s,%d,%d,0,1,%d,%.4f,%s,%s" % [
				ProjectSettings.get_setting("application/config/version"), j, act, difficulty,
				count, int(full), n.enemies.size(), ratio, win, turns])
	quit()
