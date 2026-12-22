extends SceneTree
## Interner Einstieg direkt vor der Basisverteidigung. Gleiche Lanze je Größe.
func _init() -> void:
	print("seed,units,opponents,strength_ratio,win,round,outcome")
	for j in 12:
		var k := Career.new()
		k.act = 3
		k.rng.seed = 42040 + j
		k.home = {"invasion":true, "successor":"Lena", "contract":{"name":"Garnison"}, "levels":{}}
		var count := j % 4 + 1
		for i in count:
			var p := Career.new_pilot("Pilot%d" % i, 3, 4)
			p.traits = []
			p.mech = i
			k.pilots.append(p)
			k.hangar.append(Mech.create(["warhammer", "centurion", "thunderbolt", "phoenixhawk"][i]).to_state())
		var n := {"type":"boss", "mission":"defense", "row":11, "id":"III_11_0", "map_seed":60000+j, "env":"city", "prep":"intel"}
		k.briefing(n)
		var data := k.prepare_fight(n)
		var c := Combat.new()
		c.max_turns = 30
		c.setup_custom(32000+j, data.mine, data.enemies, [false,false], data.opts)
		print("%d,%d,%d,%.3f,%d,%d,%s" % [j,count,n.enemies.size(),k.enemy_strength(n.enemies)/k.lance_strength(),
			int(c.result == 0),c.turn,"capture" if c.mission_failed else ("timeout" if c.turn > 30 else "combat")])
	quit()
