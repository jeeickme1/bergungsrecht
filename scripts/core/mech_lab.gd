class_name MechLab
extends RefCounted

## Die bestehenden Umbauaktionen laufen auf einer isolierten Kopie.
## Das Lager dient während der Planung auch als Ablage für ausgebaute Teile.
class Draft extends Career:
	var bench_slot: int

	func planning() -> bool:
		return true

	func save(_path := SAVE_PATH) -> void:
		pass

	func _book(amount: int, _reason: String) -> void:
		credits += amount

	func storage_free() -> float:
		# Eine zusätzliche Mechladung reicht für den kompletten Ausbau.
		return storage_tons + float(Defs.MECHS[hangar[bench_slot].id].tonnage)


var live: Career
var draft: Draft
var index: int
var field: bool
var history := []
var actions := []
const RESOURCES := ["storage", "spares", "ammo", "armor_scrap", "structure_scrap", "credits", "storage_tons"]


func _init(k: Career, slot: int, unterwegs: bool) -> void:
	live = k
	index = slot
	field = unterwegs
	draft = Draft.new()
	draft.bench_slot = slot
	draft.hangar = live.hangar.duplicate(true)
	draft.active = live.active
	draft.pilots = live.pilots.duplicate(true)
	draft.jobs = live.jobs.duplicate(true)
	history.append(_snapshot(live))
	_restore(history.front())


func _snapshot(k: Career) -> Dictionary:
	var state := {"mech": k.hangar[index]}
	for key in RESOURCES:
		state[key] = k.get(key)
	return state.duplicate(true)


func _restore(state: Dictionary) -> void:
	var copy := state.duplicate(true)
	draft.hangar[index] = copy.mech
	for key in RESOURCES:
		draft.set(key, copy[key])


func record(label: String) -> void:
	var state := _snapshot(draft)
	if history.back() != state:
		history.append(state)
		actions.append(label)


func undo() -> void:
	if not actions.is_empty():
		history.pop_back()
		actions.pop_back()
		_restore(history.back())


func problem() -> String:
	if index >= live.hangar.size() or live._job_busy(index) or live.prologue_lock() or not live.pending_fight.is_empty():
		return "Umbau derzeit gesperrt."
	if history.front() != _snapshot(live):
		return "Bestand verändert. Entwurf neu starten."
	if draft.credits < 0 or draft.credits > live.credits:
		return "Kosten prüfen."
	if draft.storage_used() > live.storage_tons + 0.001:
		return "Lager um %s t überfüllt." % Career._tons(draft.storage_used() - live.storage_tons)
	var m := Mech.from_state(draft.hangar[index])
	var old := Mech.from_state(live.hangar[index])
	var tons := Career.refit_tons(m)
	if tons[0] > tons[1] + 0.001:
		return "%s t zu schwer." % Career._tons(tons[0] - tons[1])
	for z in Defs.ZONES:
		if Career.zone_slots_used(m, z) > maxi(Career.SLOTS[z], Career.zone_slots_used(old, z)):
			return "Zu viele Kritplätze in " + Defs.ZONE_NAMES[z]
		var zone: Dictionary = m.zones[z]
		var original: Dictionary = old.zones[z]
		if zone.armor_max + zone.rear_max > maxi(Career.zone_armor_cap(m, z), original.armor_max + original.rear_max):
			return "Zu viel Panzerung in " + Defs.ZONE_NAMES[z]
	return ""


func commit() -> String:
	var why := problem()
	if why != "":
		return why
	var result := _snapshot(draft)
	live.hangar[index] = result.mech
	for key in RESOURCES:
		if key != "credits":
			live.set(key, result[key])
	live._book(draft.credits - live.credits, "MechLab")
	live.sync_burdens()
	live.save()
	return ""


## Nur Sollbestückung und Grenzwerte speichern, keine Munition, Schäden oder Ressourcen.
func store(slot: int) -> void:
	var m := Mech.from_state(draft.hangar[index])
	if not live.blueprints.has(m.id):
		live.blueprints[m.id] = {}
	live.blueprints[m.id][slot] = {"layout": m.layout(), "armor": m.armor_maxes()}
	live.save()


func load_plan(slot: int) -> String:
	var m := Mech.from_state(draft.hangar[index])
	var bp: Dictionary = live.blueprints.get(m.id, {}).get(slot, {})
	if bp.is_empty():
		return "Kein Bauplan für dieses Modell."
	var before := _snapshot(draft)
	var missing := _fit(bp, m)
	if not missing.is_empty():
		_restore(before)
		return "Fehlt oder gesperrt · " + ", ".join(missing)
	record("Bauplan %d geladen" % slot)
	return ""


func _fit(bp: Dictionary, m: Mech) -> Array:
	var need := {}
	var errors := []
	var layout := m.layout()
	var armor := m.armor_maxes()
	# Gleichartige Teile an Ort und Stelle lassen, damit Ladung und Schäden erhalten bleiben.
	for z in Defs.ZONES:
		var wanted: Array = bp.layout[z].duplicate()
		for i in range(layout[z].size() - 1, -1, -1):
			var id: String = layout[z][i]
			if wanted.has(id):
				wanted.erase(id)
			elif Career.refit_movable(id.trim_suffix("@R")):
				draft.refit_remove(index, z, i)
		need[z] = wanted
		for side in 2:
			var change: int = bp.armor[z][side] - armor[z][side]
			if change < 0:
				draft.refit_armor(index, z, side == 1, change)
	# Waffen vor Fächern einsetzen, damit der Kauf passender Fächer möglich ist.
	for bins in [false, true]:
		for z in Defs.ZONES:
			for raw in need[z]:
				var id: String = raw.trim_suffix("@R")
				if bool(Defs.COMPONENTS[id].get("ammo", false)) != bins:
					continue
				var choices := draft.refit_options(index, z, field).filter(func(o): return o.id == id)
				var reason := ""
				if choices.is_empty():
					reason = "fehlt"
				elif choices[0].why != "":
					reason = choices[0].why
				elif draft.credits < choices[0].cost:
					reason = "zu teuer"
				else:
					draft.refit_install(index, z, choices[0], field)
					if raw.ends_with("@R"):
						var fitted := Mech.from_state(draft.hangar[index])
						fitted.zones[z].comps.back().rear = true
						draft.hangar[index] = fitted.to_state()
				if reason != "":
					errors.append("%s (%s, %s)" % [Defs.COMPONENTS[id].name, z, reason])
	for z in Defs.ZONES:
		for side in 2:
			var change: int = bp.armor[z][side] - armor[z][side]
			if change > 0:
				draft.refit_armor(index, z, side == 1, change)
	var result := Mech.from_state(draft.hangar[index])
	var installed := result.armor_maxes()
	for z in Defs.ZONES:
		if installed[z] != bp.armor[z]:
			errors.append("Panzerung " + z)
	return errors


## Drei stehende Frontsalven, gemeinsamer Vorrat je Waffentyp. Keine Trefferannahme
## für Zonenboni. Jede Distanz beginnt mit derselben Ladung und null Hitze.
static func salvo(m: Mech, distance: int) -> Dictionary:
	var totals := {"damage": 0, "heat": 0, "shots": 0}
	var rounds := {}
	var weapons := m.weapons()
	for turn in 3:
		for w in weapons:
			if w.rear or Combat.range_band(w.id, distance) < 0:
				continue
			var d: Dictionary = Defs.WEAPONS[w.id]
			if d.get("ammo", false):
				var pool := Mech.ammo_pool(w.id)
				if not rounds.has(pool):
					rounds[pool] = m.ammo_left(w.id)
				if rounds[pool] <= 0:
					continue
				rounds[pool] -= 1
				totals.shots += 1
			totals.damage += d.damage * d.get("missiles", 1)
			totals.heat += d.heat
		totals.heat = maxi(0, totals.heat - m.cooling())
	return totals
