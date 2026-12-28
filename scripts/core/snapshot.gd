class_name Snapshot
extends RefCounted
## Seit 3.1.0: Gefechtsstand speichern und wiederherstellen, damit ein Kampf nach dem Neustart
## der App genau dort weiterläuft, wo er war (gleicher Zufallsstand, gleiche Karten, gleiches Protokoll).
##
## Gespeichert werden alle Skriptvariablen von Combat, HexMap, Mech und Deck, dazu die Metadaten
## (etwa „nemesis“ oder „fled“). Jedes Objekt wird nur einmal abgelegt; weitere Verweise darauf
## (die Einheiten in Combat.units und in den Verstärkungen, der gemeinsame Würfel der Decks)
## werden als {"__ref": n} gespeichert. Das Ergebnis enthält nur Wörterbücher, Arrays und einfache
## Werte und lässt sich mit var_to_str speichern.

const VERSION := 1


static func save_combat(c: Combat) -> Dictionary:
	var reg := {}
	var objs: Array = []
	var root = _enc(c, reg, objs)
	return {"v": VERSION, "root": root, "objs": objs}


## Gibt null zurück, wenn der Stand nicht lesbar ist.
static func load_combat(d: Dictionary) -> Combat:
	if int(d.get("v", 0)) != VERSION or not d.has("objs") or not d.has("root"):
		return null
	var objs: Array = d["objs"]
	var made: Array = []
	for o in objs:
		if typeof(o) != TYPE_DICTIONARY:
			return null
		match String(o.get("k", "")):
			"combat": made.append(Combat.new())
			"mech": made.append(Mech.new())
			"map": made.append(HexMap.new())
			"deck": made.append(Deck.new())
			"rng": made.append(RandomNumberGenerator.new())
			_: return null
	for i in objs.size():
		var o: Dictionary = objs[i]
		var obj: Object = made[i]
		if o["k"] == "rng":
			var r: RandomNumberGenerator = obj
			r.seed = int(o["seed"])
			r.state = int(o["state"])
			continue
		var props: Dictionary = o["p"]
		for k in props:
			obj.set(k, _dec(props[k], made))
		var meta: Dictionary = o.get("m", {})
		for k in meta:
			obj.set_meta(k, _dec(meta[k], made))
	var ref = d["root"]
	if typeof(ref) != TYPE_DICTIONARY or not ref.has("__ref"):
		return null
	var c = made[int(ref["__ref"])]
	return c if c is Combat else null


static func _kind(v: Object) -> String:
	if v is Combat:
		return "combat"
	if v is Mech:
		return "mech"
	if v is HexMap:
		return "map"
	if v is Deck:
		return "deck"
	if v is RandomNumberGenerator:
		return "rng"
	return ""


static func _enc(v, reg: Dictionary, objs: Array):
	match typeof(v):
		# HexMap hält Gelände, Festigkeit und Rauch in referenzierten Arrays.
		# Auch beim Lesen kopieren, damit wiederholte Wiedergaben isoliert sind.
		TYPE_PACKED_INT32_ARRAY:
			return v.duplicate()
		TYPE_OBJECT:
			if v == null:
				return null
			var id: int = v.get_instance_id()
			if reg.has(id):
				return {"__ref": reg[id]}
			var kind := _kind(v)
			if kind == "":
				push_error("Snapshot: unbekanntes Objekt %s" % v)
				return null
			var idx := objs.size()
			reg[id] = idx
			objs.append({})
			var data := {"k": kind}
			if kind == "rng":
				data["seed"] = v.seed
				data["state"] = v.state
			else:
				var props := {}
				for p in v.get_property_list():
					if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
						props[p["name"]] = _enc(v.get(p["name"]), reg, objs)
				data["p"] = props
				var meta := {}
				for m in v.get_meta_list():
					meta[m] = _enc(v.get_meta(m), reg, objs)
				data["m"] = meta
			objs[idx] = data
			return {"__ref": idx}
		TYPE_ARRAY:
			var out: Array = []
			for x in v:
				out.append(_enc(x, reg, objs))
			return out
		TYPE_DICTIONARY:
			var out := {}
			for k in v:
				out[k] = _enc(v[k], reg, objs)
			return out
	return v


static func _dec(v, made: Array):
	match typeof(v):
		# HexMap hält Gelände, Festigkeit und Rauch in referenzierten Arrays.
		# Auch beim Lesen kopieren, damit wiederholte Wiedergaben isoliert sind.
		TYPE_PACKED_INT32_ARRAY:
			return v.duplicate()
		TYPE_ARRAY:
			var out: Array = []
			for x in v:
				out.append(_dec(x, made))
			return out
		TYPE_DICTIONARY:
			if v.size() == 1 and v.has("__ref"):
				return made[int(v["__ref"])]
			var out := {}
			for k in v:
				out[k] = _dec(v[k], made)
			return out
	return v
