class_name Arsenal
extends RefCounted

## Zwei Bauteile direkt tauschen. Nur das Ergebnis muss in Mech und Lager passen.
const BONUSES := {
	"w_funke": "Nah +1",
	"w_bogen": "Mittel +2",
	"w_horizont": "Lang +4",
	"w_brand": "+2 Schaden",
	"w_sehne": "+4 gegen Arme und Beine",
	"w_fokus": "Treffer +1",
	"w_adler": "Treffer +2",
	"w_glut": "+1 Schaden",
	"w_frost": "−1 Hitze",
	"w_donner": "Mindestreichweite 2 statt 3"
}


## Stärkere Varianten sind einzeln nur ein Viertel so häufig.
const PREMIUM := ["w_brand", "w_sehne", "w_adler"]


static func rare_weapon(rng: RandomNumberGenerator) -> String:
	var pool := BONUSES.keys().filter(func(id): return id not in PREMIUM)
	if rng.randi_range(1, pool.size() * 4 + PREMIUM.size()) <= PREMIUM.size():
		pool = PREMIUM
	return pool[rng.randi_range(0, pool.size() - 1)]


static func bonus(id: String) -> String:
	return BONUSES.get(id, "")


static func stats(id: String) -> String:
	var w: Dictionary = Defs.WEAPONS[id]
	var damage := "%d×%d" % [w.missiles, w.damage] if w.has("missiles") else str(w.damage)
	return "%s Sch · %d H · %d/%d/%d%s · %s t" % [damage, w.heat, w.range[0], w.range[1], w.range[2],
		" (Min %d)" % w.min if w.has("min") else "", Career._tons(Career.item_tons(id))]


static func profile(m: Mech) -> String:
	var damage := 0
	var heat := 0
	for w in m.weapons():
		var d: Dictionary = Defs.WEAPONS[w.id]
		if w.rear or (d.get("ammo", false) and m.ammo_left(w.id) == 0):
			continue
		damage += int(d.damage) * int(d.get("missiles", 1))
		heat += int(d.heat)
	return "Frontsalve · max. %d Schaden · %d Hitze · nach Kühlung %+d" % [damage, heat, heat - m.cooling()]


static func stock(k: Career) -> Array:
	var choices := []
	var seen := []
	for i in k.storage.size():
		var item: Dictionary = k.storage[i]
		var id: String = item.id
		if not Defs.WEAPONS.has(id) or not Career.PARTS.has(id) or Career.stock_key(item) in seen:
			continue
		seen.append(Career.stock_key(item))
		if BONUSES.has(id):
			choices.push_front(i)
		else:
			choices.append(i)
	return choices


static func preview(k: Career, index: int, zone: String, slot: int, stock_index: int) -> Dictionary:
	if index < 0 or index >= k.hangar.size() or stock_index < 0 or stock_index >= k.storage.size():
		return {"why": "Auswahl nicht mehr verfügbar."}
	if k._job_busy(index) or k.prologue_lock() or not k.pending_fight.is_empty():
		return {"why": "Umbau derzeit gesperrt."}
	var m := Mech.from_state(k.hangar[index])
	if not m.zones.has(zone) or m.zones[zone].destroyed or slot < 0 or slot >= m.zones[zone].comps.size():
		return {"why": "Keine intakte Zone."}
	var old: Dictionary = m.zones[zone].comps[slot]
	var item: Dictionary = k.storage[stock_index]
	var id: String = item.id
	if old.destroyed or old.hits > 0 or (old.id == id and old.get("quality", "") == item.get("quality", "")) or not Defs.WEAPONS.has(old.id) or not Defs.WEAPONS.has(id) \
			or not Career.PARTS.has(old.id) or not Career.PARTS.has(id):
		return {"why": "Zwei unterschiedliche intakte Waffen wählen."}
	if item.get("destroyed", false) or item.get("hits", 0) > 0:
		return {"why": "Beschädigte Lagerwaffe."}
	var final_tons := k.storage_used() - Career.stored_tons(item) + Career.item_tons(old.id)
	if not k.planning() and final_tons > k.storage_tons + 0.001:
		return {"why": "Lager zu klein für die ausgebaute Waffe."}
	var previous_slots := Career.zone_slots_used(m, zone)
	var before := profile(m)
	var outgoing := {"id": old.id, "shots": 0}
	if old.has("quality"):
		outgoing.quality = old.quality
	old.id = id
	old.erase("quality")
	if item.has("quality"):
		old.quality = item.quality
	if Career.zone_slots_used(m, zone) > maxi(previous_slots, Career.SLOTS[zone]):
		return {"why": "Zu wenige Kritplätze."}
	var tons := Career.refit_tons(m)
	if not k.planning() and tons[0] > tons[1] + 0.001:
		return {"why": "%s t zu schwer." % Career._tons(tons[0] - tons[1])}
	m.custom = true
	var info := "%s%s\n%s · %s\n→ %s · %s\n\n%s\n→ %s\n%s" % [
		Defs.ZONE_NAMES[zone], " (Heck)" if old.rear else "", Career.item_text(outgoing), stats(outgoing.id),
		Career.item_text(item), stats(id), before, profile(m), Career.refit_summary(m)]
	if Defs.WEAPONS[id].get("ammo", false) and m.ammo_left(id) == 0:
		info += "\n⚠ Für diese Waffe ist keine Munition geladen."
	return {"why": "", "text": info, "mech": m.to_state(), "outgoing": outgoing}


static func exchange(k: Career, index: int, zone: String, slot: int, stock_index: int) -> String:
	var plan := preview(k, index, zone, slot, stock_index)
	if plan.why != "":
		return plan.why
	var name := Career.item_text(k.storage[stock_index])
	k.storage[stock_index] = plan.outgoing
	k.hangar[index] = plan.mech
	k.sync_burdens()
	k.save()
	return "%s eingebaut · %s im Lager." % [name, Career.item_text(plan.outgoing)]
