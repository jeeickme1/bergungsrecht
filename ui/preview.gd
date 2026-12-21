extends "res://ui/field_panel.gd"

func _ready():
	chosen.connect(_select)
	_show_bay()

func _show_bay(other := false):
	configure(preload("res://assets/mechs/atlas.svg") if other else preload("res://assets/mechs/wasp.svg"), false,
		"Atlas   /   AS7-D" if other else "Wespe   /   WSP-1A",
		"100 t    •    Sturmmech    •    Einsatzbereit" if other else "20 t    •    Leichter Mech    •    Einsatzbereit",
		["Nächster Mech", "Zum Funkspruch"])

func _select(index):
	if encounter:
		_show_bay()
	elif index == 0:
		_show_bay(mech == preload("res://assets/mechs/wasp.svg"))
	else:
		configure(preload("res://assets/mechs/atlas.svg"),true,"Ein Signal im Staub",
			"Ein Bergungstrupp sitzt im Sandsturm fest. Sein Funker bittet um Ersatzteile. Am Horizont taucht ein Atlas auf.",
			["Ersatzteile abgeben    /    −2 Teile", "Den Atlas abfangen    /    Gefecht", "Weiterziehen"])
