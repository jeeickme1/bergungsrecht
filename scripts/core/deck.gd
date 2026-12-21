class_name Deck
extends RefCounted
## Kartenstapel eines Piloten für ein Gefecht: Nachziehstapel, Hand, Ablage, verbrauchte Karten.
## Das dauerhafte Deck (Liste der Karten-IDs) gehört der Karriere; hier wird nur gespielt.

var draw_pile: Array = []
var hand: Array = []
var discard: Array = []
var exhausted: Array = []
## In dieser Runde schon eine Karte gespielt
var played := false
## Seit 1.2.0 (Taktik 4): diese Karte bleibt am Rundenende auf der Hand
var hold := ""
var _rng: RandomNumberGenerator


func _init(ids: Array = [], rng: RandomNumberGenerator = null) -> void:
	_rng = rng if rng != null else RandomNumberGenerator.new()
	draw_pile = ids.duplicate()
	_shuffle(draw_pile)


func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t


## Zieht n Karten (mischt die Ablage neu, wenn der Stapel leer ist). Gibt die gezogenen IDs zurück.
func draw(n: int) -> Array:
	var got: Array = []
	for i in n:
		if draw_pile.is_empty():
			if discard.is_empty():
				break
			draw_pile = discard.duplicate()
			discard.clear()
			_shuffle(draw_pile)
		var c = draw_pile.pop_back()
		hand.append(c)
		got.append(c)
	return got


## Karte aus der Hand ausspielen
func play(index: int) -> String:
	if index < 0 or index >= hand.size():
		return ""
	var id: String = hand[index]
	hand.remove_at(index)
	if Cards.CARDS[id].get("exhaust", false):
		exhausted.append(id)
	else:
		discard.append(id)
	played = true
	return id


## Rundenende: ungespielte Karten ablegen. allow_hold (Taktik 4): die mit hold markierte Karte bleibt.
func end_round(allow_hold := false) -> void:
	var keep := ""
	if allow_hold and hold != "" and hand.has(hold) and not Cards.is_burden(hold):
		keep = hold
		hand.erase(keep)
	discard.append_array(hand)
	hand.clear()
	if keep != "":
		hand.append(keep)
	hold = ""
	played = false


func size() -> int:
	return draw_pile.size() + hand.size() + discard.size() + exhausted.size()
