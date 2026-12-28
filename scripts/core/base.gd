class_name HomeBase
extends RefCounted

const MODULES := {
	"hangar": ["Hangar", [30000, 54000, 82000, 115000], ["6 Stellplätze", "8 Stellplätze", "10 Stellplätze", "12 Stellplätze"]],
	"shop": ["Werkstatt", [40000, 70000, 95000], ["Reparaturen −15 %", "Reparaturen −30 %", "Wiederaufbau ohne Wartezeit"]],
	"barracks": ["Kaserne", [22000, 40000, 60000], ["6 Piloten", "8 Piloten · Heimkehr +1 Moral", "10 Piloten · Ausfallzeit −1"]],
	"academy": ["Akademie", [24000, 40000, 64000], ["Nachwuchs +1 XP je Vertrag", "Nachwuchs +2 XP je Vertrag", "Nachwuchs +3 XP je Vertrag"]],
	"command": ["Kommandostand", [32000, 45000, 75000], ["Vorschau eine Station weiter", "Viertes Angebot", "Volle Vorschau · Prämie +20 %"]]
}
const CADET_PRICE := 5000
const UPKEEP := 3000


static func open(k: Career) -> void:
	k.home = {"levels": {}, "period": 0, "contract": {}, "history": [], "successor": "",
		"year": 3030, "service": {}, "invasion": false, "serial": 0}
	# Bereits bezahlte Stellplätze und das vorhandene Personal bleiben erhalten.
	for key in ["hangar", "barracks"]:
		var size := k.hangar_slots if key == "hangar" else k.pilots.size()
		k.home.levels[key] = clampi(ceili((size - 4) / 2.0), 0, MODULES[key][1].size())
	k.hangar_slots = maxi(k.hangar_slots, 4 + 2 * level(k, "hangar"))
	service(k)


static func service(k: Career) -> void:
	k.home.service = {"type": "workshop", "id": "voss_%d" % k.encounters,
		"row": mini(11, k.encounters), "offer": k._card_offer(3), "title": "Werkstatt Voss", "next": []}
	k.advance_jobs(true)


static func level(k: Career, key: String) -> int:
	return int(k.home.get("levels", {}).get(key, 0))


static func capacity(k: Career) -> int:
	return 4 + 2 * level(k, "barracks")


static func upkeep(k: Career) -> int:
	var total := 12000 + k.fleet_cost()
	for v in k.home.levels.values():
		total += UPKEEP * int(v)
	return total


static func upgrade(k: Career, key: String) -> String:
	var i := level(k, key)
	if not k.at_base() or not MODULES.has(key) or i >= MODULES[key][1].size():
		return "Ausbau nicht verfügbar."
	var cost: int = MODULES[key][1][i]
	if k.credits < cost:
		return "Zu wenig Guthaben."
	k._book(-cost, "Basis · " + MODULES[key][0])
	k.home.levels[key] = i + 1
	if key == "hangar":
		k.hangar_slots = maxi(k.hangar_slots, 6 + 2 * i)
	k.save()
	return "%s · Stufe %d" % [MODULES[key][0], i + 1]


static func train(k: Career) -> String:
	if not k.at_base() or k.pilots.size() >= capacity(k) or k.credits < CADET_PRICE:
		return "Ausbildung nicht möglich."
	k.home.serial += 1
	var p := Career.new_pilot("Kadett-%02d" % k.home.serial, 6, 7)
	p.mech = -1
	p.cadet = true
	k.pilots.append(p)
	k._book(-CADET_PRICE, "Nachwuchs")
	k.save()
	return "%s ist bereit. Im Hangar einen Mech zuweisen." % p.name


static func homecoming(k: Career, lines: Array) -> void:
	var xp := level(k, "academy")
	var beds := level(k, "barracks")
	for i in k.pilots.size():
		var p: Dictionary = k.pilots[i]
		if xp > 0 and p.get("cadet", false):
			k.add_xp(xp, i)
			lines.append("%s · +%d XP in der Akademie" % [p.name, xp])
		if beds >= 2:
			k.add_morale(p, 1)
		if beds >= 3:
			p.down = maxi(0, int(p.get("down", 0)) - 1)
