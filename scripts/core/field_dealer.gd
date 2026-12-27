class_name FieldDealer
extends RefCounted

## Der Bestand gehört zur Etappe, unabhängig von Karrierewürfeln und späteren Umbauten.
const WEAPONS := ["w_sl", "w_ml", "w_ll", "w_srm4", "w_lrm10", "w_ac5", "w_ppc", "w_mg", "w_srm6"]
const MATERIAL := {"armor": "Panzerpunkte", "structure": "Strukturteile", "spares": "Ersatzteile"}


static func open(k: Career) -> Dictionary:
	var n := k.current()
	if k.game_over != "" or k.encounters >= k.visited.size() or not n.get("fought", false):
		return {}
	var stage := int(n.get("stage", 0))
	if n.get("dealer", {}).get("stage", -1) == stage:
		return n.dealer
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([k.rng.seed, k.act, n.id, stage, "dealer"])
	var stock := {}
	var level := int(k.cfg.stock)
	for id in MATERIAL:
		stock[id] = rng.randi_range(1, level)
	var guns := WEAPONS.duplicate()
	for i in level + 1:
		stock[guns.pop_at(rng.randi_range(0, guns.size() - 1))] = rng.randi_range(1, level)
	stock["heat_sink" if rng.randi() % 2 else "jump_jet"] = level
	var ammo := {}
	for pair in k.lance():
		for w in Mech.from_state(k.hangar[pair[1]]).weapons():
			if Defs.WEAPONS[w.id].get("ammo", false):
				ammo[Mech.ammo_pool(w.id)] = true
	# Auch ohne einsatzfähige Lanze immer Munition und ein passendes Fach.
	if ammo.is_empty():
		ammo["w_lrm10" if rng.randi() % 2 else "w_srm4"] = true
	var pool := ammo.keys()
	var first: String = pool[rng.randi_range(0, pool.size() - 1)]
	stock[Career.ammo_type(first)] = level
	var bin := "ammo_" + first.trim_prefix("w_")
	if rng.randi() % 2 and Defs.COMPONENTS.has(bin + "_half"):
		bin += "_half"
	if Defs.COMPONENTS.has(bin):
		stock[bin] = 1
	for id in stock.keys():
		if id in WEAPONS and Defs.WEAPONS[id].get("ammo", false):
			stock[Career.ammo_type(id)] = level
	n.dealer = {"stage": stage, "stock": stock, "closed": false}
	k.save()
	return n.dealer


static func price(id: String) -> int:
	if id == "spares":
		return Career.PRICE_SPARES
	if Career.SCRAP_PACK.has(id):
		return Career.SCRAP_PACK[id][1]
	if Career.AMMO_TYPES.has(id):
		return Career.AMMO_TYPES[id][2]
	if Defs.COMPONENTS[id].get("ammo", false):
		return roundi(Career.PRICE_AMMO_BIN * Career.item_tons(id))
	# Verkaufserlöse sind bis 150 % konfigurierbar. Auch dann kein Handelsgewinn.
	return ceili(Career.PARTS[id][1] * 1.6 / 100.0) * 100


static func weight(id: String) -> float:
	if id == "spares":
		return 0.0
	if Career.SCRAP_PACK.has(id) or Career.AMMO_TYPES.has(id):
		return 1.0
	return Career.stored_tons({"id": id, "shots": 0})


static func label(id: String) -> String:
	if id == "spares":
		return "3 Ersatzteile"
	if Career.SCRAP_PACK.has(id):
		return "%d %s" % [Career.SCRAP_PACK[id][0], MATERIAL[id]]
	if Career.AMMO_TYPES.has(id):
		return Career.ammo_amount_text(id, Career.AMMO_TYPES[id][1])
	if Defs.COMPONENTS[id].get("ammo", false):
		return Career.bin_label(id)
	return Defs.COMPONENTS[id].name


static func _can_swap(m: Mech, id: String) -> bool:
	for w in m.weapons():
		if id == "jump_jet" and w.zone not in Career.JUMP_ZONES:
			continue
		if w.zone == "KO" and Defs.COMPONENTS[id].get("ammo", false):
			continue
		if Defs.COMPONENTS[w.id].slots >= Defs.COMPONENTS[id].slots \
				and Career.comp_tons(w.id, m.tonnage) >= Career.comp_tons(id, m.tonnage):
			return true
	return false


static func fits(k: Career, id: String) -> String:
	if MATERIAL.has(id):
		return "Alle Mechs"
	var names := []
	var swap := []
	for i in k.hangar.size():
		var m := Mech.from_state(k.hangar[i])
		if Career.AMMO_TYPES.has(id):
			if m.weapons().any(func(w): return Defs.WEAPONS[w.id].get("ammo", false) and Career.ammo_type(w.id) == id):
				names.append(m.short_name)
		else:
			var tons := Career.refit_tons(m)
			if tons[1] - tons[0] + 0.001 >= Career.comp_tons(id, m.tonnage) and Defs.ZONES.any(func(z): return k.refit_check(i, z, id) == ""):
				names.append(m.short_name)
			elif _can_swap(m, id):
				swap.append(m.short_name)
	if not names.is_empty():
		return " · ".join(names)
	if not swap.is_empty():
		return "Platz durch Tausch · " + " · ".join(swap)
	return "Keine passende Waffe" if Career.AMMO_TYPES.has(id) else "Umbau nötig"


static func blocked(k: Career, id: String) -> String:
	var n := k.current()
	var d: Dictionary = n.get("dealer", {})
	if d.get("closed", true) or d.stage != n.get("stage", 0) or not n.get("fought", false) or k.encounters >= k.visited.size() or k.game_over != "":
		return "Handel beendet"
	if int(d.stock.get(id, 0)) <= 0:
		return "Ausverkauft"
	if weight(id) > k.storage_free() + 0.0001:
		return "Lager voll"
	if k.material_price(price(id), eligible(k, id)) > k.credits:
		return "Zu teuer"
	return ""


static func eligible(k: Career, id: String) -> bool:
	return Career.SCRAP_PACK.has(id) or (Career.AMMO_TYPES.has(id) and k.uses_ammo(id))


static func buy(k: Career, id: String) -> String:
	var reason := blocked(k, id)
	if reason != "":
		return reason
	k.pay_material(price(id), eligible(k, id))
	if id == "spares":
		k.spares += 3
	elif Career.SCRAP_PACK.has(id):
		k.add_scrap(id, Career.SCRAP_PACK[id][0])
	elif Career.AMMO_TYPES.has(id):
		k.add_ammo(id, Career.AMMO_TYPES[id][1])
	else:
		k.storage.append({"id": id, "shots": 0})
	k.current().dealer.stock[id] -= 1
	k.save()
	return "Gekauft · " + label(id)
