class_name Act3
extends RefCounted

const CHALLENGE_RIGHTS := 2
const BOSS := "Oberst Lehnert"
const YEARS := [3030, 3042, 3050]
const WORLDS := ["Hesper IV", "Valdris", "Ostara"]
## Vom Stützpunkt Voss aus. Die Pauschale umfasst auch die Rückreise.
const DAYS := [0, 7, 14]
const FARES := [0, 6000, 12000]
const EXTRA_TONS := 60
const FREIGHT_PAY := 4000
const ENVS := ["city", "ice", "desert"]
const KINDS := [
	{"name": "Garnison", "client": "Rat von Hesper", "pay": 48000, "rights": 2, "bonus": 42000,
		"missions": ["hold", "assassinate", "hold"], "titles": ["Die Pumpstation", "Sturm auf den Leitstand", "Die letzte Schicht"]},
	{"name": "Schutzvertrag", "client": "Freihändler von Valdris", "pay": 36000, "rights": 3, "bonus": 65000,
		"missions": ["escort", "evac", "escort"], "titles": ["Die Erzstraße", "Schichtwechsel", "Letzte Ausfahrt"]},
	{"name": "Überfall", "client": "Hafenbank Ostara", "pay": 18000, "rights": 5, "bonus": 52000,
		"missions": ["sabotage", "recon", "assassinate"], "titles": ["Zwei Sendemasten", "Die Vorratsliste", "Zugriff bei Nacht"]},
	{"name": "Sondereinsatz", "client": "Minenarbeiter-Union", "pay": 34000, "rights": 4, "bonus": 70000,
		"missions": ["evac", "sabotage", "hold"], "titles": ["Verschüttete", "Sprengkommando", "Räumung des Hafens"]}
]
const BRIEF := {
	"escort": "Am Rundenende höchstens zwei Felder vom goldenen Transporter entfernt stehen. Vier Etappen sichern. Zweimal ungeschützt neben Feinden und der Konvoi ist verloren.",
	"evac": "Eine Einheit holt die Verletzten am markierten Feld oder daneben ab. Sie muss den unteren Rand erreichen. Fällt sie aus, übernimmt eine andere Einheit am Ausfallort.",
	"sabotage": "Beende eine Bewegung neben jedem der beiden Sender oder darauf, um beide zu sprengen.",
	"defense": "Halte die Werkstatt Voss. Besetzen Gegner das Gebiet zwei Runden in Folge ohne Verteidiger, ist die Basis verloren. Schalte Oberst Lehnert aus."
}


## Angebot je Karriere, Periode und Auftraggeber. Öffnen und Verhandeln
## verändern weder den Karrierewürfel noch die angebotene Sonderprämie.
static func _terms(k: Career, d: Dictionary, index: int, freight: bool, command: bool) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash([k.rng.seed, k.home.period, d.client, "Fracht"])
	var period := int(k.home.period)
	var steps := [-1, 0, 1] if period == 2 else [-1, 0, 1, 3]
	d.limit_step = steps[r.randi_range(0, steps.size() - 1)]
	d.freight = freight and d.limit_step >= 0
	d.capacity = 0
	d.premium = 0
	d.party = Career.party_of(d.client)
	d.reputation = k.rep_of(d.party)
	if d.limit_step >= 0:
		var mission: String = d.missions[mini(d.limit_step, 2)]
		var offset := 25 if mission in ["hold", "escort"] else (-20 if mission == "recon" else 0)
		var tons := 110 + offset + 10 * period + 5 * index + 20 * r.randi_range(0, 3)
		# Selbst ein später ausgetauschter Kommandomech passt immer.
		d.capacity = maxi(100, tons)
		d.premium = 4000 + 100 * maxi(0, 190 - int(d.capacity))
		if d.freight:
			d.capacity += EXTRA_TONS
			d.pay -= FREIGHT_PAY
	var variation := r.randi_range(-1, 1)
	d.rights = maxi(1, d.rights + int(k.cfg.salvage) + variation)
	d.command = command and d.rights > 1
	if d.command:
		d.rights -= 1
		for key in ["missions", "titles"]:
			var first: String = d[key][0]
			d[key][0] = d[key][1]
			d[key][1] = first
	d.pay += 1000 * (r.randi_range(-3, 3) + period - 3 * variation)
	d.bonus += 1000 * (r.randi_range(-6, 6) + 2 * period)
	d.goal_step = r.randi_range(0, 1)
	var node := {"type":"contract", "id":"III_%d_0" % (period * 4 + d.goal_step),
		"client":d.client, "mission":d.missions[d.goal_step], "env":d.env}
	d.goal = k.bonus_of(node)
	if d.goal.id == "fast":
		d.goal.value = 8 + period
	d.spares = 1 + r.randi_range(0, 2) + int(d.limit_step == d.goal_step)
	d.extra_rep = int(d.reputation < 3 and (d.party == "rebel" or d.limit_step == d.goal_step))
	d.prize = ""
	d.chassis = ""
	var roll := r.randi_range(1, 100) - clampi(d.reputation, -2, 3)
	if roll <= 4 and period >= 1:
		d.chassis = "griffin1e" if period == 1 else "warhammer6l"
	elif roll <= 14 and k.home.invasion:
		d.prize = ["w_cl_erm", "double_sink"][r.randi_range(0, 1)]
	elif roll <= 24:
		d.prize = Arsenal.rare_weapon(r)
	elif roll <= 50:
		d.prize = ["heat_sink", "w_ml", "w_srm4", "w_lrm5"][index]


static func goal_text(d: Dictionary) -> String:
	var data: Array = Career.BONUS[d.goal.id]
	var condition: String = data[1] % d.goal.value if "%d" in data[1] else data[1]
	var extras := ["%d Ersatzteile" % d.spares]
	if d.extra_rep:
		extras.append("+1 Ruf")
	if d.prize != "":
		extras.append(Defs.COMPONENTS[d.prize].name)
	if d.chassis != "":
		extras.append(Defs.MECHS[d.chassis].name)
	return "Zusatzauftrag · Einsatz %d · %s\nBei Sieg und Zielerfüllung · %s" % [d.goal_step + 1, condition, ", ".join(extras)]


static func _optional_reward(k: Career, d: Dictionary, out: Dictionary) -> void:
	k.spares += d.spares
	out.lines.append("Zusatzauftrag · %d Ersatzteile." % d.spares)
	if d.extra_rep > 0:
		var previous := k.rep_of(d.party)
		k.add_rep(d.party, d.extra_rep)
		out.lines.append("Zusätzlicher Ruf · %+d" % (k.rep_of(d.party) - previous))
	if d.chassis != "":
		if k.hangar.size() < k.hangar_slots:
			k.hangar.append(Mech.create(d.chassis).to_state())
			Meta.codex_record({"owned":[d.chassis]})
			out.lines.append("Sonderprämie · %s im Hangar." % Defs.MECHS[d.chassis].name)
			k.rescale_path()
		else:
			k._book(30000, "Ersatz für Sonderprämie")
			out.lines.append("Hangar voll · 30.000 ₡ statt Chassis.")
	elif d.prize != "":
		_deliver_part(k, {"id": d.prize, "shots": 0}, out, "Zusatzauftrag")


static func _deliver_part(k: Career, part: Dictionary, out: Dictionary, reason: String) -> void:
	if k.storage_free() >= Career.stored_tons(part):
		k.storage.append(part)
		out.lines.append("%s · %s im Lager." % [reason, Career.item_text(part)])
	else:
		var value := k.sell_value(part)
		k._book(value, reason)
		out.lines.append("Lager voll · %s für %s verkauft." % [Career.item_text(part), Career.money(value)])


static func offers(k: Career, freight := false, command := false) -> Array:
	var result := []
	if not k.at_base():
		return result
	var comm := HomeBase.level(k, "command")
	for i in (4 if comm >= 2 else 3):
		var d: Dictionary = KINDS[i].duplicate(true)
		var world: int = (i + int(k.home.period)) % 3
		d.world = WORLDS[world]
		d.days = DAYS[world]
		d.fare = FARES[world]
		d.env = ENVS[world]
		_terms(k, d, i, freight, command)
		d.bonus = roundi(d.bonus * (1.0 + d.reputation * 0.05 + (0.2 if comm >= 3 else 0.0)) / 500.0) * 500
		d.broken = false
		result.append(d)
	return result


static func sign_contract(k: Career, index: int, freight := false, command := false) -> bool:
	var available := offers(k, freight, command)
	if index < 0 or index >= available.size() or k.encounters != k.home.period * 4:
		return false
	var d: Dictionary = available[index]
	if d.fare > k.credits:
		return false
	k._book(-d.fare, "Flug nach " + d.world + " und zurück")
	k.home.travel_days = int(k.home.get("travel_days", 0)) + int(d.days)
	if d.days >= 7:
		for p in k.pilots:
			if p.get("down", 0) > 0:
				p.down = maxi(0, p.down - floori(d.days / 7.0))
				p.erase("down_fresh")
	k.home.contract = d
	var previous := k.node(k.position)
	for step in 4:
		var r := k.rows.size()
		var items: Array = []
		var stops := ["boss" if r == Career.BOSS_ROW else "contract"]
		if step == 2:
			stops = ["workshop"] if r == Career.MARKET_ROW else ["workshop", "mechmarket"]
		for col in stops.size():
			var n := {"row": r, "id": "III_%d_%d" % [r, col], "col": col, "count": stops.size(),
				"next": [], "type": stops[col], "client": d.client, "env": d.env, "map_seed": k.rng.randi()}
			if step == 2:
				n.interlude = Encounters.INTERLUDES[k.home.period]
				n.title = "Feldwerkstatt" if col == 0 else "Mechmarkt"
				if r == Career.MARKET_ROW:
					n.title = "Werkstatt und Mechmarkt"
			else:
				var idx := mini(step, 2)
				n.title = d.titles[idx]
				n.mission = d.missions[idx]
				n.base_reward = d.pay
				n.salvage = d.rights
				n.mandatory = true
				if step == d.limit_step:
					n.transport = d.capacity
					n.base_reward += d.premium
				if step == d.goal_step:
					n.bonus = d.goal.duplicate()
					n.special_goal = true
				if k.home.invasion and step < 2:
					n.clan = true
					if step == 0:
						n.title = "Erstkontakt · Fremde Signaturen"
						n.note = "3050 · Ein Späher der Clans markiert die Landezone. Der Locust IIC trägt acht ER-Kleinlaser. Halte mehr als sechs Felder Abstand."
					else:
						n.title = "Die zweite Welle"
						n.note = "Die Landungsschiffe sind durchgebrochen. Der Sternkommandant bietet an, die Spitze des Angriffs selbst zu übernehmen."
				if r == Career.BOSS_ROW:
					n.title = "Die Tore von Voss"
					n.client = "Rat von Hesper"
					n.env = "city"
					n.mission = "defense"
					n.reward = 90000
					n.note = "Haus Kurita nutzt die Unruhe der Invasion. Lehnert will die Werkstatt und ihre Ersatzteillager."
				k._fill_enemies(n)
			items.append(n)
		var ids := items.map(func(item): return item.id)
		if step == 0 and not previous.is_empty():
			previous.next = ids
		elif step > 0:
			for prior in k.rows.back():
				prior.next = ids
		k.rows.append(items)
	k.save()
	return true


static func opposition(k: Career, n: Dictionary) -> Array:
	if n.type == "boss":
		var size := k.available_count()
		var leader := {"mech": "awesome8v" if size >= 2 else "catapultk2", "boss": true,
			"pilot": "veteran", "damage": 0.0}
		var troops := k._enemies_for(n.row, false, "city", leader)
		if troops.size() > 2:
			troops.back().wave = true
		return troops
	var invasion: bool = n.get("clan", false) and k.era_available("locustiic")
	var group := _clan_patrol(k, n) if invasion else k._enemies_for(n.row, false, n.env, {}, int(n.get("transport", 0)))
	if n.mission == "assassinate":
		group[0].target = true
		group[0].pilot = "veteran"
	if not invasion and n.mission == "hold" and group.size() == 1:
		group.append({"mech": "inf_foot_srm", "pilot": "regular", "damage": 0.0})
	return group


## Der Transport begrenzt den Kampfwert. Das freiwillige Gebot ersetzt nur den
## Anführer, damit die Annahme keine Eskorte aus dem Budget verdrängt.
static func _clan_patrol(k: Career, n: Dictionary) -> Array:
	var budget: float = k.lance_strength(true) * Career.ROW_BUDGET[n.row] * 1.27 * float(k.cfg.enemy)
	var limit := int(n.get("transport", 0))
	if limit > 0 and k.lance_tons() > limit:
		budget *= float(limit) / k.lance_tons()
	var second: bool = n.row == 9
	var lead := "nova" if second and budget >= 90.0 else "locustiic"
	var group := [{"mech": lead, "pilot": "regular", "damage": 0.0}]
	var escorts := ["epona", "locustiic", "inf_clan_laser"] if second else ["nova", "epona", "inf_clan_laser"]
	for id in escorts:
		if id == lead:
			continue
		var escort := {"mech": id, "pilot": "regular", "damage": 0.0}
		if k.enemy_strength(group + [escort]) <= budget:
			group.append(escort)
	if second:
		n.vanguard = lead
		if n.get("challenge", false):
			group[0].mech = "timberwolf"
	return group


static func set_challenge(k: Career, n: Dictionary, accepted: bool) -> bool:
	if not n.has("vanguard") or not k.era_available("timberwolf") or n.id != k.position \
			or n.get("fought", false) or not k.pending_fight.is_empty():
		return false
	n.challenge = accepted
	n.enemies[0].mech = "timberwolf" if accepted else n.vanguard
	n.salvage = int(k.home.contract.rights) + (CHALLENGE_RIGHTS if accepted else 0)
	k._update_opposition(n)
	k.save()
	return true


static func record_result(k: Career, n: Dictionary, won: bool, out: Dictionary) -> void:
	if not won and n.get("mandatory", false) and not k.home.contract.broken:
		k.home.contract.broken = true
		out.lines.append("Pflichtauftrag verloren · Die Vertragsprämie entfällt.")
	if won and n.get("special_goal", false) and out.has("bonus") and not n.get("goal_paid", false):
		n.goal_paid = true
		_optional_reward(k, k.home.contract, out)
	# Wer einen ungebrochenen Vertrag erfüllt, darf eine seltene Komponente behalten.
	if won and n.row % 4 == 3 and not k.home.contract.broken:
		var id: String = ["w_ppc", "w_lrm20", "w_cl_pulse"][k.home.period]
		_deliver_part(k, {"id": id, "shots": 0, "quality": "Meisterstück"}, out, "Vertragstreue")


static func settle(k: Career, out: Dictionary) -> void:
	if k.encounters % 4 != 0:
		return
	var d: Dictionary = k.home.contract
	var bonus := 0 if d.broken else int(d.bonus)
	var rent := HomeBase.upkeep(k)
	var wages := k.wages()
	k._book(bonus, "Vertragsabschluss")
	out.lines.append("%s · %s auf %s" % [d.name, "Vertragsbruch" if d.broken else "erfüllt", d.world])
	out.lines.append("Prämie %s · Unterhalt %s · Löhne %s" % [Career.money(bonus), Career.money(rent), Career.money(wages)])
	k.home.history.append({"name": d.name, "world": d.world, "bonus": bonus, "cost": rent + wages, "broken": d.broken,
		"days": d.get("days", 0), "fare": d.get("fare", 0), "command": d.get("command", false), "freight": d.get("freight", false)})
	if k.credits < rent + wages:
		out.paid = false
		k.game_over = "Pleite auf Hesper IV. Für Unterhalt und Löhne fehlen %s." % Career.money(rent + wages - k.credits)
		return
	k._book(-rent, "Basisunterhalt")
	k._book(-wages, "Löhne")
	HomeBase.homecoming(k, out.lines)
	k.home.period += 1
	k.rate_due_at += 4
	k.home.contract = {}
	if k.home.period == 3:
		if not k.pilots.any(func(p): return p.get("crew_id", -1) == k.home.get("successor_id", -2)):
			lines_of_succession(k, out.lines)
		k.act_done = true
		return
	k.home.year = YEARS[k.home.period]
	k.home.invasion = k.home.year >= 3050
	if k.home.invasion:
		out.lines.append("3050 · Die Clan-Invasion beginnt. Von der Grenze kommen Notrufe. Auf Hesper IV beobachtet Haus Kurita unsere Werkstatt.")
	else:
		out.lines.append("3042 · Nach Jahren im Garnisonsdienst kehrst du zu Voss zurück.")
	HomeBase.service(k)


static func lines_of_succession(k: Career, lines: Array) -> void:
	var fallen: String = k.home.successor
	k.home.successor = k.pilots[1].name if k.pilots.size() > 1 else "Werkstattleiter Voss"
	k.home.successor_id = k._crew_id(k.pilots[1]) if k.pilots.size() > 1 else -1
	lines.append("%s ist gefallen. %s übernimmt die Truppe." % [fallen, k.home.successor])


static func choose_successor(k: Career, pi: int) -> bool:
	if k.act != 3 or k.encounters != 11 or not k.pending_fight.is_empty():
		return false
	if pi == -1 and k.pilots.size() == 1:
		var apprentice := Career.new_pilot("Voss’ Lehrling", 6, 7)
		apprentice.mech = -1
		apprentice.cadet = true
		k.pilots.append(apprentice)
		pi = 1
	if pi < 1 or pi >= k.pilots.size():
		return false
	k.home.successor = k.pilots[pi].name
	k.home.successor_id = k._crew_id(k.pilots[pi])
	k.save()
	return true
