class_name CareerUI
extends RefCounted
## Bildschirme der Karriere: Prolog, Pfad, Ereignis, Werkstatt, Markt, Händler, Bergung, Kartenwahl, Rate,
## Game Over und Aktende. Baut auf den Hilfen in main.gd auf (Seiten, Fenster, Knöpfe).
## Die Spiellogik liegt in Career.

const FieldPanel = preload("res://ui/field_panel.gd")
const COL_ACCENT := Color("ffb63f")
const COL_INFO := Color("7fd1ff")
const COL_WARN := Color("e05a4f")
const COL_TEXT := Color("e9e4cd")
const COL_DIM := Color("b9b598")

## Prolog: {name} = Maras Mech (Startmech), {short} = Kurzname, {intro} = Text der Herkunft
const PROLOGUE := [
	["Hesper IV, 3025", "",
		"Eine arme Agrarwelt an der Grenze zur Peripherie. Ein kleiner Raumhafen, große Getreidesilos.\n\n{intro}"],
	["Mara Voss", "",
		"Mara ist Ausbilderin, MechKriegerin und das, was einer Mutter für dich am nächsten kommt.\n\n„Ruhig atmen. Erst zielen, dann denken.“ Das hat sie dir hundertmal gesagt, wenn du im Simulator saßt."],
	["Maras {short}", "",
		"{story}"],
	["Die Aschekrähen", "",
		"In der Nacht fällt die Piratenbande der Aschekrähen über den Raumhafen her. Kapitän Ruk will die Silos plündern.\n\nMara stellt sich mit ihrem {short} zwei Piratenmechs entgegen. Sie schaltet einen aus. Dann trifft ein Schuss die Kanzel."],
	["Neurohelm", "raider",
		"{art_cap} {short} steht beschädigt auf dem Vorfeld. Der {raider} der Piraten schießt auf die Silos, in denen sich die Familien der Hafenarbeiter verstecken.\n\nDu ziehst Mara aus dem Cockpit, setzt ihren Neurohelm auf und steigst ein."],
	["Bergungsrecht", "",
		"Was danach kommt, weißt du schon: Die Hafenverwaltung will {art} {short} verkaufen, um Maras Schulden zu begleichen.\n\nAber ein im Kampf geborgener Mech gehört dem, der ihn birgt. Du behältst {art} {short} und übernimmst Maras Schulden bei der Hafenbank: ₡ 300.000.\n\nIn Maras Werkstattcontainer liegt, was sie über die Jahre gesammelt hat: Panzerungsschrott, Strukturteile, Ersatzteile und etwas Munition. Nicht viel, aber es ist ein Anfang.\n\nZuerst musst du den {raider} stoppen."],
]

## Seit 2.1.0: wie Mara ihren Mech gefahren hat (Prologseite „Maras …“), je Startmech
const MARA_STORY := {
	"phoenixhawk": "Zwölf Jahre fährt Mara den Phoenix Hawk schon. Sie nennt ihn „Hüpfer“, weil er nie lange an einer Stelle steht: Sprungdüsen an, über den Hügel, der große Laser trifft, bevor der Gegner sich umgedreht hat.\n\n„Wer springt, wird schlechter getroffen“, sagt sie. „Und wer Hitze spart, schießt in der nächsten Runde noch.“",
	"vindicator": "Den Vindicator hat Mara einem Händler aus der Konföderation Capella abgekauft, mit Kratzern und einer Partikelkanone, die sie wie ein Scharfschützengewehr benutzt.\n\nSie bleibt auf Abstand, lässt die PPK aus der Ferne sprechen und springt nur, wenn jemand zu nah kommt. „Sechzehn Wärmetauscher“, sagt sie, „und trotzdem musst du zählen.“",
	"blackjack": "Maras Blackjack ist ein alter Wachmech: zwei leichte Autokanonen für die Ferne, vier mittlere Laser für alles, was näher kommt.\n\nSie hält Stellungen, statt sie zu stürmen. „Lass sie kommen“, sagt sie. „Auf drei Felder Entfernung bist du nicht mehr leicht, sondern ein Problem.“",
	"cicada": "Die Cicada ist dünn gepanzert und schneller als alles auf Hesper IV. Mara fährt sie wie einen Jagdhund: hinein, zwei Laser in den Rücken, wieder hinaus.\n\n„Panzerung hast du keine“, sagt sie. „Also lass dich nicht treffen. Bewegung ist deine Panzerung.“",
	"clint": "Der Clint gilt als hässlich, und Mara liebt ihn genau dafür. Autokanone im Arm, zwei Laser, Sprungdüsen: ein Mech für alles, aber für nichts zu gut.\n\n„Achte auf die Munition“, sagt sie und klopft auf das Fach im Torso. „Wenn die Kanone leer ist, bist du nur noch ein Clint mit zwei Lasern.“",
	"assassin": "Den Assassin hat Mara aus einem Schrottpark geholt. Er springt so weit, wie er läuft, und taucht auf, wo niemand ihn erwartet.\n\nMit Raketen und einem Laser ist er kein Schläger. „Such dir einen, der schon blutet“, sagt Mara. „Dann bist du weg, bevor die anderen umdrehen.“",
	"whitworth": "Der Whitworth ist langsam, aber zwei Langstreckenlafetten machen ihn zu einer kleinen Artillerie. Mara steht damit hinter einem Hügel und lässt es regnen.\n\n„Raketen treffen nie alle“, sagt sie, „aber sie treffen überall. Und wenn sie nah kommen, gibt es noch drei Laser.“",
	"hermes2": "Der Hermes II ist eigentlich ein Aufklärer, schnell genug für lange Patrouillen am Zaun. Mara schätzt die Autokanone im Torso und den Flammenwerfer am Arm.\n\nOhne Sprungdüsen bleibt sie in Bewegung und nutzt jede Deckung. „Der Flammenwerfer macht nicht viel Schaden“, sagt sie, „aber Piraten laufen trotzdem.“",
	"vulcan": "Der Vulcan sieht aus wie ein Gerippe. Gebaut wurde er gegen Infanterie: Flammenwerfer, Maschinengewehr, dazu eine leichte Autokanone und ein Laser.\n\nMara springt damit zwischen die Silos und ist da, wo der Ärger anfängt. „Gegen Mechs braucht er Geduld“, sagt sie. „Viele kleine Treffer sind auch Treffer.“",
	"hatchetman": "Der Hatchetman ist für den Kampf zwischen Häusern gebaut. Mara mag ihn, weil er nicht fragt, wie nah der Gegner ist: Autokanone auf Abstand, und wer zu nah kommt, lernt das Beil kennen.\n\n„Spring über die Silos, lande neben ihm und hol aus“, sagt sie. „Aber erst, wenn du sicher stehst.“",
	"sentinel": "Der Sentinel war einmal ein Wachmech des Sternenbunds. Mara fährt ihn wie einen Hütehund: schnell genug für jeden Leichten, mit einer leichten Autokanone für die Ferne und einer Kurzstreckenlafette für alles, was durch den Zaun will.\n\n„Er ist kein Held“, sagt sie. „Er ist immer da, wo er sein soll. Das reicht meistens.“",
}
const MARA_STORY_DEFAULT := "Mara fährt den {short} seit Jahren. Sie kennt jedes Geräusch seines Reaktors und jeden Ruck seiner Gelenke.\n\n„Lern deinen Mech kennen“, sagt sie. „Er verzeiht dir viel, wenn du weißt, was er kann.“"

var ui
var career: Career
## Symbol für ein Bergungsteil (seit 1.4.2)
const PICK := Career.PICK
## Symbole für kompakte Aktionen (seit 1.4.2)
const AMMO_ICON := {"lrm": "w_lrm", "srm": "w_srm", "ac2": "w_ac", "ac5": "w_ac", "ac10": "w_ac", "ac20": "w_ac", "mg": "w_mg"}
const STAFF_ICON := {"tech": "ui_tech", "medic": "ui_medic"}
const TYPE_TITLE := {"start": "ÜBERFALL", "contract": "KONTRAKT", "elite": "ELITE-KONTRAKT", "boss": "BOSS", "random": "HINTERHALT", "event": "HINTERHALT"}
var _preview_id := ""
var _path_scroll: ScrollContainer
var _path_y := -1
var _hangar_y := 0
var _scroll_positions := {}
var _at_dealer := false
var _dealer_y := 0
var _workshop_tab := 0
var _msg := ""
var _repair_zone := ""
## Rückweg, wenn der Schwarzmarkt aus der Werkstatt geöffnet wurde
var _market_back := Callable()


func _init(main_node) -> void:
	ui = main_node


# =====================================================================
# Start
# =====================================================================

func open_from_title() -> void:
	if Career.has_save():
		var vb: VBoxContainer = ui._open_overlay()
		_title(vb, "KARRIERE")
		var c := Career.new()
		c.load_game()
		var progress := "%d von %d Reihen · Schulden %s" % [c.visited.size(), c.rows.size(), Career.money(c.debt)]
		if c.act == 3:
			progress = "%d von 12 Stationen · %d · %s" % [c.encounters, c.home.year, c.world_name()]
		vb.add_child(_text("Akt %d · %s · %s\n%s" % [c.act, progress, Career.money(c.credits), CareerConfig.summary(c.cfg)]))
		_button(vb, "Fortsetzen", true, func(): continue_game())
		_button(vb, "Neue Karriere (der Speicherstand wird überschrieben)", false, func(): new_game())
		ui._ok_button(vb, "Abbrechen")
	else:
		new_game()


func new_game() -> void:
	show_setup(CareerConfig.preset("normal"), "normal")


## Seit 2.0.0: Voreinstellung wählen (Leicht, Normal, Hart, Eigene), bei „Eigene“ jeden Wert einzeln
func show_setup(cfg: Dictionary, preset: String, scroll_y := 0) -> void:
	ui.tutorial.step("career_new")
	var root: VBoxContainer = ui._menu_page(40)
	_page_title(root, "NEUE KARRIERE")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	root.add_child(row)
	for name in CareerConfig.PRESET_ORDER:
		var b := _small(row, CareerConfig.PRESET_NAMES[name], func():
			show_setup(cfg if name == "eigene" else CareerConfig.preset(name), name))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 56)
		if name == preset:
			ui._style_button(b, Color("584c30"), COL_ACCENT, 3)
	root.add_child(_text(CareerConfig.PRESET_TEXT[preset]))
	var sc := _scroll(root)
	var scroll := sc.get_parent() as ScrollContainer
	scroll.set_deferred("scroll_vertical", scroll_y)
	var areas: Dictionary = ui._section(sc, "SCHWIERIGKEIT", COL_INFO)
	var effective := CareerConfig.preset_of(cfg)
	areas.name.text = "Ehre ×" + str(Meta.PRESET_FACTOR[effective]).replace(".", ",")
	for area in CareerConfig.AREAS:
		var line := HBoxContainer.new()
		areas.body.add_child(line)
		var heading := _label(area, 18)
		heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(heading)
		var active := CareerConfig.area_level(cfg, area)
		for level in ["leicht", "normal", "hart"]:
			var b := _small(line, CareerConfig.PRESET_NAMES[level], func():
				show_setup(CareerConfig.apply_area(cfg, area, level), "eigene", scroll.scroll_vertical))
			b.name = area + "_" + level
			b.custom_minimum_size = Vector2(114, 54)
			if level == active:
				ui._style_button(b, Color("2d5947"), Color("62ca95"), 2)
		if active == "eigene":
			heading.text += " · Eigene"
	var group := ""
	var body: VBoxContainer = null
	for it in CareerConfig.ITEMS:
		var key: String = it[0]
		if it[2] != group:
			group = it[2]
			body = ui._section(sc, group.to_upper(), COL_INFO)["body"]
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 6)
		body.add_child(line)
		var changed: bool = cfg[key] != CareerConfig.defaults()[key]
		var l := _label("%s: %s" % [it[1], CareerConfig.value_text(key, cfg[key])], 18)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_color", COL_ACCENT if changed else COL_TEXT)
		line.add_child(l)
		if preset != "eigene":
			continue
		var dirs := [0] if it[7] in ["bool", "choice"] else [-1, 1]
		for dir in dirs:
			var b := _small(line, "ändern" if dir == 0 else ("−" if dir < 0 else "+"), func():
				var c2 := cfg.duplicate()
				CareerConfig.step(c2, key, dir)
				show_setup(c2, "eigene", scroll.scroll_vertical))
			b.custom_minimum_size = Vector2(96 if dir == 0 else 56, 48)
	_button(root, "Karriere starten · %s" % CareerConfig.PRESET_NAMES[CareerConfig.preset_of(cfg)], true, func(): _start_career(cfg))
	_button(root, "‹ Hauptmenü", false, func(): ui._show_title())


func _start_career(cfg: Dictionary) -> void:
	career = Career.new()
	career.new_game(-1, cfg)
	# Seit 3.5.0: Freischaltungen der Ehrenhalle; Legenden-XP werden dabei verbraucht
	var meta := Meta.load_meta()
	career.log_file = RunLog.start("karriere", "Neue Karriere · Karriere-Seed %d\nEinstellungen: %s%s" % [career.rng.seed, CareerConfig.summary(career.cfg),
		"\nEhrenhalle: " + str(meta.bonuses()) if not meta.bonuses().is_empty() else ""])
	RunLog.line("Konto | Start | Stand %d" % career.credits)
	career.apply_meta(meta.bonuses())
	if meta.legend_xp > 0:
		meta.legend_xp = 0
		meta.save()
	career.save()
	show_start_mech()


## Seit 2.1.0: Welchen Mech fuhr Mara? Angebote aus dem 40–45-t-Pool, bei 40 t mit Ausgleich
func show_start_mech() -> void:
	ui.tutorial.step("start_mech")
	var root: VBoxContainer = ui._menu_page(40)
	_page_title(root, "MARAS MECH")
	var offers: Array = career.start_offers if not career.start_offers.is_empty() else [Career.START_MECH]
	var q := _label("Welchen Mech fuhr Mara?" if offers.size() > 1 else "Diesen Mech fuhr Mara:", 24)
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	q.add_theme_color_override("font_color", COL_TEXT)
	root.add_child(q)
	var hint := _label("Er wird dein erster Mech. Die Kanzel ist getroffen, die Kopfpanzerung fehlt. Leichtere Mechs mit 40 t bringen einen Ausgleich.", 18)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_color_override("font_color", COL_DIM)
	root.add_child(hint)
	var sc := _scroll(root)
	for id in offers:
		var m := Mech.create(id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		sc.add_child(row)
		var img := TextureRect.new()
		img.texture = load(Defs.mech_image(id))
		img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		img.custom_minimum_size = Vector2(110, 130)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(img)
		var ws: Array = []
		for w in m.weapons():
			ws.append(Defs.COMPONENTS[w["id"]]["short"] + (" (hinten)" if w["rear"] else ""))
		var jm := m.jump_mp()
		var txt := "%s\n%s · %d t · Bewegung %d/%d/%s · Kühlung %d\nWaffen: %s" % [m.name, m.mech_class, m.tonnage,
			m.walk_mp(), m.run_mp(), str(jm) if jm > 0 else "–", m.cooling(), ", ".join(ws)]
		if Career.start_needs_comp(id):
			txt += "\nAusgleich: Geld oder Material"
		var b := _small(row, txt, func(): _pick_start_mech(id))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 130)
		var det := _small(row, "Details", func(): ui._show_details(m, int(career.cfg["psr_base"])))
		det.custom_minimum_size = Vector2(110, 130)


func _pick_start_mech(id: String) -> void:
	if Career.start_needs_comp(id):
		show_start_comp(id)
		return
	career.choose_start_mech(id)
	RunLog.line("Maras Mech: %s" % Defs.MECHS[id]["name"])
	show_origin()


## Ausgleich für einen 40-t-Startmech: Geld oder Material
func show_start_comp(id: String) -> void:
	var root: VBoxContainer = ui._menu_page(40)
	_page_title(root, "AUSGLEICH")
	var q := _label("Der %s wiegt nur 40 t, 5 t weniger als die schwersten Startmechs. Was hat Mara dafür beiseitegelegt?" % Defs.MECHS[id]["name"], 24)
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	q.add_theme_color_override("font_color", COL_TEXT)
	root.add_child(q)
	var sc := _scroll(root)
	for c in ["geld", "material"]:
		var b := _small(sc, "%s\n%s" % [Career.START_COMP[c]["name"], career.start_comp_text(id, c)], func():
			career.choose_start_mech(id, c)
			RunLog.line("Maras Mech: %s · Ausgleich: %s" % [Defs.MECHS[id]["name"], career.start_comp_text(id, c)])
			show_origin())
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, 96)
	_button(root, "‹ Zurück", false, func(): show_start_mech())


## Fragen zur Herkunft: erst wer du warst (Startmech), dann was Mara dir beigebracht hat
func show_origin(origin_id := "") -> void:
	ui.tutorial.step("origin")
	var root: VBoxContainer = ui._menu_page(40)
	_page_title(root, "HERKUNFT" if origin_id == "" else "AUSBILDUNG")
	var q := _label("Wer warst du, bevor die Aschekrähen kamen?" if origin_id == "" else "Was hat Mara dir vor allem beigebracht?", 24)
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	q.add_theme_color_override("font_color", COL_TEXT)
	root.add_child(q)
	if origin_id == "":
		var md: Dictionary = Defs.MECHS[career.start_mech]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		root.add_child(row)
		var img := TextureRect.new()
		img.texture = load(Defs.mech_image(career.start_mech))
		img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		img.custom_minimum_size = Vector2(90, 100)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(img)
		var ml := _label("Startmech: %s\n%s · %d t · ohne Kopfpanzerung" % [md["name"], md["class"], md["tonnage"]], 20)
		ml.add_theme_color_override("font_color", COL_INFO)
		ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ml.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(ml)
	var sc := _scroll(root)
	if origin_id == "":
		for id in career.origin_order():
			var o: Dictionary = Career.ORIGINS[id]
			var b := _small(sc, "%s\n%s\nVorteil: %s" % [o["name"], career.origin_text(id, "text"), career.origin_bonus(id)], func(): show_origin(id))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.custom_minimum_size = Vector2(0, 110)
	else:
		for id in Career.TRAINING_ORDER:
			var t: Dictionary = Career.TRAININGS[id]
			var b := _small(sc, "%s\n%s\n%s" % [t["name"], t["text"], career.training_bonus(id, origin_id)], func():
				career.apply_origin(origin_id, id)
				# Seit 3.5.0: Wunschkarte aus der Ehrenhalle
				var wish := career.wish_offer()
				if wish.is_empty():
					show_prologue(0)
				else:
					show_card_choice(wish, func():
						career.flags["wish_done"] = true
						career.save()
						show_prologue(0)))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.custom_minimum_size = Vector2(0, 96)
			b.disabled = id == "taktik" and career.pilots[0].tactics + int(origin_id == "soeldner") >= Career.TACTICS_MAX
		_button(root, "‹ Zurück", false, func(): show_origin())


func _prologue_text(text: String) -> String:
	var m := career.active_mech()
	var fem: bool = m.id in ["wasp", "locust"]
	var oid: String = career.origin if Career.ORIGINS.has(career.origin) else "techniker"
	var story: String = MARA_STORY.get(m.id, MARA_STORY_DEFAULT)
	return text.format({"story": story, "intro": career.origin_text(oid, "intro"), "raider": Defs.MECHS[career.intro_enemy()].name}).format({"name": m.name, "short": m.short_name,
		"art": "die" if fem else "den", "art_cap": "Die" if fem else "Der"})


func continue_game() -> void:
	career = Career.new()
	if not career.load_game():
		new_game()
		return
	var lp := RunLog.resume(career.log_file, "karriere", "Karriere fortgesetzt · Karriere-Seed %d\nEinstellungen: %s" % [career.rng.seed, CareerConfig.summary(career.cfg)])
	if lp != career.log_file:
		career.log_file = lp
		career.save()
	RunLog.line(career.log_state())
	var res := career.resume()
	if res.get("kind", "") == "finish" and career.current().has("salvage_pending"):
		show_salvage(career.current().salvage_pending, [])
		return
	if res.is_empty():
		show_path()
	else:
		_handle(res)


func show_prologue(page: int) -> void:
	if page >= PROLOGUE.size():
		show_path()
		return
	var root: VBoxContainer = ui._menu_page(50)
	var p: Array = PROLOGUE[page]
	var t := _label(_prologue_text(p[0]), 34)
	t.add_theme_color_override("font_color", COL_ACCENT)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(t)
	var img := TextureRect.new()
	img.texture = load(Defs.mech_image(career.intro_enemy() if p[1] == "raider" else (p[1] if p[1] != "" else career.active_mech().id)))
	img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	img.custom_minimum_size = Vector2(0, 340)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	root.add_child(img)
	var l := _label(_prologue_text(p[2]), 22)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", COL_TEXT)
	root.add_child(l)
	_spacer(root)
	var dots := _label("● ".repeat(page + 1) + "○ ".repeat(PROLOGUE.size() - page - 1), 18)
	dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dots.add_theme_color_override("font_color", COL_DIM)
	root.add_child(dots)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	root.add_child(row)
	var skip := _button(row, "Überspringen", false, func(): show_path())
	skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var next := _button(row, "Weiter" if page < PROLOGUE.size() - 1 else "Ins Cockpit", true, func(): show_prologue(page + 1))
	next.size_flags_horizontal = Control.SIZE_EXPAND_FILL


# =====================================================================
# Pfad-Bildschirm
# =====================================================================

func show_path() -> void:
	_at_dealer = false
	if career.game_over != "":
		show_game_over()
		return
	if career.act_done:
		show_act_end()
		return
	if career.act == 3:
		if career.at_base():
			_show_base()
		else:
			career.rescale_path()
			_show_orders()
		return
	ui.tutorial.step("path")
	var root: VBoxContainer = ui._menu_page(28)
	root.add_theme_constant_override("separation", 6)
	career.rescale_path()
	RunLog.line("== PFAD ==\n" + career.log_state())
	root.add_child(_header())
	# Seit 1.4.0: der Akt ist länger als der Bildschirm, der Pfad scrollt
	var psc := ScrollContainer.new()
	psc.name = "CampaignScroll"
	_path_scroll = psc
	var restore_y := _path_y
	_path_y = -1
	psc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	psc.custom_minimum_size = Vector2(0, 420)
	psc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(psc)
	var pv := PathView.new()
	pv.career = career
	pv.scroll = psc
	pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pv.custom_minimum_size = Vector2(0, PathView.ROW_H * career.rows.size() + 40)
	psc.add_child(pv)
	# Seit 1.4.2: zurück in Werkstatt oder Markt, solange keine neue Station betreten ist
	if career.can_return():
		var cn := career.current()
		var where := "zum Händler" if cn.get("trader", false) else ("zur Werkstatt" if cn["type"] == "workshop" else "zum Schwarzmarkt")
		var rb := _small(root, "‹ Zurück %s" % where, func(): _reopen())
		rb.custom_minimum_size = Vector2(0, 52)
	var sec: Dictionary = ui._section(root, "VORSCHAU", COL_INFO)
	var body: VBoxContainer = sec["body"]
	var text := _text("")
	text.custom_minimum_size = Vector2(0, 170)
	body.add_child(text)
	var accept := Button.new()
	accept.custom_minimum_size = Vector2(0, 66)
	accept.add_theme_font_size_override("font_size", 22)
	body.add_child(accept)
	var show_node := func(id: String):
		_preview_id = id
		pv.selected = id
		var n := career.node(id)
		text.text = Rich.fmt(career.preview(n))
		var ok := career.can_enter(id)
		accept.text = ("%s annehmen" % Career.TYPE_NAMES[n["type"]]) if ok else "Nicht erreichbar"
		accept.disabled = not ok
		ui._style_button(accept, Color("2d6a4f") if ok else Color("1c2228"), Color("52b788") if ok else Color("756947"), 2)
	pv.node_tapped.connect(show_node)
	pv.node_hovered.connect(show_node)
	accept.pressed.connect(func():
		if career.can_enter(_preview_id):
			_handle(career.enter(_preview_id)))
	var first: Dictionary = career.reachable()[0]
	if _preview_id == "" or not career.can_enter(_preview_id):
		_preview_id = first["id"]
	show_node.call(_preview_id)
	# zur aktuellen Reihe scrollen (unten = Start)
	var cur_row: int = int(first["row"])
	(func():
		await ui.get_tree().process_frame
		if is_instance_valid(psc):
			psc.scroll_vertical = restore_y if restore_y >= 0 else int(pv.row_y(cur_row) - psc.size.y * 0.6)).call()
	if _msg != "":
		var m := _msg
		_msg = ""
		ui._show_info("Hinweis", m)


func _header() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", ui._panel_style(Color("28281f"), COL_ACCENT))
	var body := VBoxContainer.new()
	panel.add_child(body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	var menu := _small(row, "⚙", func(): ui._show_title())
	menu.name = "CareerMenu"
	menu.tooltip_text = "Hauptmenü"
	menu.custom_minimum_size = Vector2(60, 56)
	menu.add_theme_font_size_override("font_size", 28)
	var title := _label("AKT %d · %s" % [career.act, career.world_name()] + (" · " + career.unit_name.to_upper() if career.unit_name != "" else ""), 19)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", COL_ACCENT)
	row.add_child(title)
	var balance := _label(Career.money(career.credits), 20)
	balance.add_theme_color_override("font_color", COL_ACCENT)
	row.add_child(balance)
	var stock := HBoxContainer.new()
	body.add_child(stock)
	for entry in [["armor", "Panzerung", career.armor_scrap_total()], ["spares", "Ersatzteile", career.spares], ["struct", "Struktur", career.structure_scrap]]:
		var icon := TextureRect.new()
		icon.texture = load("res://assets/icons/ui_" + entry[0] + ".svg")
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(28, 28)
		stock.add_child(icon)
		var count := _label("%s  %d" % [entry[1], entry[2]], 17)
		count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stock.add_child(count)
	var r := career.rate() + career.wages() + career.fleet_cost()
	var due := career.rate_due_in()
	var debt_l := _label("Schulden %s · Rate %s%s fällig in %d %s" % [Career.money(career.debt), Career.money(r),
		" inkl. Lohn und Unterhalt", due, "Begegnung" if due == 1 else "Begegnungen"], 17)
	if career.act == 2:
		debt_l.text = Act2.PATHS[career.act2_path]["short"] + " · " + debt_l.text
		if career.act2_path == "rebel":
			debt_l.text = "%s · Schulden %s (Raten ruhen) · Lohn und Unterhalt %s in %d %s" % [Act2.PATHS["rebel"]["short"], Career.money(career.debt),
				Career.money(career.wages() + career.fleet_cost()), due, "Begegnung" if due == 1 else "Begegnungen"]
	if career.act == 3:
		r = HomeBase.upkeep(career) + career.wages()
		debt_l.text = "Unterhalt %s · Löhne %s · fällig in %d %s" % [Career.money(HomeBase.upkeep(career)), Career.money(career.wages()), due, "Station" if due == 1 else "Stationen"]
	debt_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if career.credits < r:
		debt_l.add_theme_color_override("font_color", COL_WARN)
		debt_l.text += "\n⚠ Für die nächste Abrechnung fehlen noch %s." % Career.money(r - career.credits)
	body.add_child(debt_l)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	body.add_child(grid)
	var xp := 0
	for p in career.pilots:
		xp += int(p["xp"])
	_small(grid, "Truppe %d%s" % [career.pilots.size(), " · %d XP" % xp if xp > 0 else ""], func(): show_pilots(func(): show_path()))
	# Seit 3.9.0: Reparieren unterwegs über den Hangar (der Knopf „Feldreparatur“ ist weg)
	var open := 0
	for hi in career.hangar.size():
		open += int(career.repair_total(hi, true)["count"])
	var h_txt := "Hangar %d/%d · Lanze %d" % [career.hangar.size(), career.hangar_slots, career.lance().size()]
	if open > 0:
		h_txt += "\n%d Reparatur%s offen" % [open, "" if open == 1 else "en"]
	if not career.jobs.is_empty():
		h_txt += ("\n" if open == 0 else " · ") + "%d %s" % [career.jobs.size(), "Auftrag" if career.jobs.size() == 1 else "Aufträge"]
	var hb := _small(grid, h_txt, func():
		_hangar_y = 0
		show_hangar())
	hb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if open > 0 or not career.jobs.is_empty():
		hb.custom_minimum_size = Vector2(0, 64)
	_small(grid, "Lager %s/%s t" % [Career._tons(career.storage_used()), Career._tons(career.storage_tons)], func(): show_storage())
	_small(grid, "Deck %d" % career.deck.size(), func(): show_deck(false))
	if career.act == 3:
		_small(grid, "Ruf", func():
			var lines := []
			for id in Career.PARTIES:
				lines.append(career.rep_text(id))
			ui._show_text("Ruf", lines, false))
	else:
		_small(grid, "Sondertilgung", func(): show_payment())
	_small(grid, "Schwierigkeit", func():
		var lines := ["Ehre ×" + str(Meta.PRESET_FACTOR[career.flags.get("preset", "normal")]).replace(".", ",")]
		for area in CareerConfig.AREAS:
			lines.append(area + " · " + CareerConfig.PRESET_NAMES[CareerConfig.area_level(career.cfg, area)])
		lines.append(CareerConfig.summary(career.cfg))
		ui._show_text("Schwierigkeit", lines, false))
	return panel


# =====================================================================
# Stationen
# =====================================================================

## Ergebnis von Career.enter / resume umsetzen
func _handle(res: Dictionary) -> void:
	if res.get("kind", "") in ["workshop", "mechmarket"]:
		var stop := career.current()
		if stop.has("interlude") and not stop.get("interlude_done", false):
			if not res.get("lines", []).is_empty():
				_msg = "\n".join(res.lines)
			show_event(stop.interlude)
			return
	match res.get("kind", ""):
		"briefing":
			show_briefing(res["node"])
		"fight":
			start_fight(res)
		"combat_resume":
			# Seit 3.1.0: Kampf läuft nach dem Neustart weiter
			var c := career.restore_combat()
			if c == null:
				show_briefing(career.current())
			else:
				RunLog.line("=== GEFECHT FORTGESETZT · Zug %d ===" % c.turn)
				ui.resume_career_combat(c)
		"event":
			show_event(res["event"])
		"workshop":
			if not res.get("lines", []).is_empty():
				_msg = "\n".join(res["lines"])
			show_workshop()
		"market", "mechmarket":
			show_mechmarket()
		"trader":
			_market_back = Callable()
			show_market(true)
		"no_lance":
			show_path()
			ui._show_info("Keine Lanze", "Kein einsatzbereiter Mech mit Pilot. Erst im Hangar reparieren oder einem Piloten einen anderen Mech zuweisen.")
		"finish":
			finish()
		_:
			show_path()


## Werkstatt, Markt oder Händler wieder öffnen (seit 1.4.2)
func _reopen() -> void:
	var res := career.reopen()
	var kind: String = res.get("kind", "")
	if kind == "workshop":
		if not res.get("lines", []).is_empty():
			_msg = "\n".join(res["lines"])
		show_workshop()
	elif kind == "trader":
		_market_back = Callable()
		show_market(true)
	elif kind == "mechmarket" or kind == "market":
		show_mechmarket()
	else:
		show_path()


# =====================================================================
# Einsatzbesprechung (seit 1.4.2)
# =====================================================================

## Vor jedem Kampf: Umgebung und Gegner im Detail, welche Mechs mitkommen und wer sie steuert
const CLAN_INTEL := {
	"locustiic": ["Späher", "81e947"],
	"nova": ["12 ER-Mittellaser", "55aaff"],
	"timberwolf": ["2 Clan-LSR-20", "ff5656"],
}


func _clan_intel(parent: Control, models: Array, selected := "") -> void:
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 8)
	parent.add_child(strip)
	for id in models:
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		strip.add_child(col)
		var art := TextureRect.new()
		art.texture = load(Defs.mech_image(id))
		art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size.y = 120
		col.add_child(art)
		var title := _label(("✓ " if selected == id else "") + Defs.MECHS[id].short, 19)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_color_override("font_color", Color(CLAN_INTEL[id][1]))
		col.add_child(title)
		var detail := _label("%d t · %s" % [Defs.MECHS[id].tonnage, CLAN_INTEL[id][0]], 15)
		detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(detail)


func _clan_briefing(sc: Control, n: Dictionary) -> void:
	if not n.has("vanguard"):
		var intel: Dictionary = ui._section(sc, "CLAN-INVASION  ·  3050", COL_WARN)
		var models := []
		for unit in n.enemies:
			if CLAN_INTEL.has(unit.mech) and not models.has(unit.mech):
				models.append(unit.mech)
		_clan_intel(intel.body, models)
		return
	var sec: Dictionary = ui._section(sc, "HERAUSFORDERUNG", COL_WARN)
	sec.name.text = "Clan-Funk  ·  3050"
	var accepted: bool = n.get("challenge", false)
	_clan_intel(sec.body, [n.vanguard, "timberwolf"], n.enemies[0].mech)
	sec.body.add_child(_text("Der Sternkommandant bietet einen Kampf gegen seinen Timber Wolf an. Er ersetzt die Vorhut. Eskorte und Missionsziel bleiben gleich."))
	var row := HBoxContainer.new()
	sec.body.add_child(row)
	for choice in [false, true]:
		var text := "Annehmen  ·  +%d ◆ bei Sieg" % Act3.CHALLENGE_RIGHTS if choice else "Vorhut abfangen"
		var b := _small(row, ("✓  " if choice == accepted else "") + text, func():
			if Act3.set_challenge(career, n, choice):
				show_briefing(n))
		b.name = "ClanAccept" if choice else "ClanDecline"
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 56
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if choice == accepted:
			ui._style_button(b, Color("503032") if choice else Color("273e52"), COL_WARN if choice else COL_INFO, 2)


func show_briefing(n: Dictionary) -> void:
	ui.tutorial.step("briefing")
	career.briefing(n)
	var root: VBoxContainer = ui._menu_page(34)
	_page_title(root, "EINSATZBESPRECHUNG")
	var sc := _scroll(root)
	if n.get("clan", false):
		_clan_briefing(sc, n)
	var info: Dictionary = ui._section(sc, TYPE_TITLE.get(n["type"], "KAMPF"), COL_WARN if n["type"] in ["elite", "boss"] else COL_INFO)
	info["body"].add_child(_text(career.briefing_text(n)))
	if career.negotiable(n) and not n.get("terms_locked", false):
		_negotiation(sc, n)
	if n["type"] == "boss":
		var prep: Dictionary = ui._section(sc, "VORBEREITUNG", COL_ACCENT)
		prep["body"].add_child(_text("Wähle einen Plan. Er gilt ab Einsatzbeginn für dieses Gefecht."))
		var plans := career.preparations()
		for key in plans:
			var selected: bool = n.get("prep", "") == key
			var btn := _small(prep["body"], ("✓ " if selected else "") + plans[key], func():
				n["prep"] = key
				career.save()
				show_briefing(n))
			btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			btn.custom_minimum_size.y = 64
			if selected:
				ui._style_button(btn, Color("2d6a4f"), Color("52b788"), 2)
		if n.get("final_roster", 0) == 1 and career.lance().size() == 1:
			_small(prep["body"], ("✓ " if career.use_loan(n) else "") + "Falcon mit Leihpilot · kostet 1 ◆ bei Sieg", func():
				n["loan"] = not n.get("loan", false)
				career.save()
				show_briefing(n))
	var lance := career.lance()
	var in_lance := {}
	for e in lance:
		in_lance[e[1]] = true
	var ls: Dictionary = ui._section(sc, "LANZE", COL_ACCENT)
	ls["name"].text = "%d/%d" % [lance.size() + int(career.use_loan(n)), Career.MAX_LANCE]
	if career.paired():
		ls["body"].add_child(_text("Eingespielte Truppe · +1 Initiative"))
	ls["body"].add_child(_text("★ = du (Kommandant: Taktik für die Karten der Lanze). Pilot antippen zum Tauschen, ✓/✗ = Mech kommt mit oder bleibt im Hangar."))
	# Seit 3.0.2: freien Piloten in einen einsatzbereiten Mech setzen, mit einem Tipp
	var hint := career.pilot_swap_hint()
	if not hint.is_empty():
		var hb := _small(ls["body"], hint["text"], func():
			_msg = career.assign_pilot(int(hint["pi"]), int(hint["hi"]))
			career.rescale_path()
			career.save()
			show_briefing(n))
		hb.custom_minimum_size = Vector2(0, 56)
		hb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ui._style_button(hb, Color("3a3214"), COL_ACCENT, 3)
	for hi in career.hangar.size():
		var m := Mech.from_state(career.hangar[hi])
		var pi := career.pilot_of(hi)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		ls["body"].add_child(row)
		var img := TextureRect.new()
		img.texture = load(Defs.mech_image(m.id))
		img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		img.custom_minimum_size = Vector2(48, 56)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(img)
		var state := "dabei" if in_lance.has(hi) else ("nicht einsatzbereit" if not m.combat_ready() else
			("kein Pilot" if pi < 0 else (("%s %s" % [String(career.pilots[pi]["name"]).split(" ")[0], career.pilot_block(pi)]) if not career.pilot_ready(pi) else "Reserve (Lanze voll)")))
		var l := _text("%s%s · %d %%\n%s" % ["★ " if hi == career.active else "", m.short_name, int(m.condition() * 100), state])
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var pb := _small(row, (career.pilots[pi]["name"] if pi >= 0 else "– Pilot") + " ▸", func(): _pick_pilot(hi, func(): show_briefing(n)))
		pb.custom_minimum_size = Vector2(170, 52)
		pb.clip_text = true
		var go := in_lance.has(hi)
		var tb := _small(row, "✓" if go else "✗", func():
			_msg = career.toggle_deploy(hi)
			show_briefing(n))
		tb.custom_minimum_size = Vector2(56, 52)
		tb.disabled = hi == career.active
		if go:
			ui._style_button(tb, Color("2d6a4f"), Color("52b788"), 2)
	_msg_line(root)
	var start := _button(root, "Einsatz starten", true, func():
		var res := career.prepare_fight(n)
		if res.get("kind", "") == "fight":
			start_fight(res)
		else:
			_msg = "Kein einsatzbereiter Mech mit Pilot."
			show_briefing(n))
	start.disabled = lance.is_empty()
	if n.has("transport"):
		var weight := career.lance_tons()
		start.text = "Einsatz starten · %d / %d t" % [weight, n.transport]
		if weight > n.transport:
			start.disabled = true
			start.text = "Lanze verkleinern · %d / %d t" % [weight, n.transport]
	if n["type"] == "boss" and not n.has("prep"):
		start.text = "Zuerst Vorbereitung wählen"
		start.disabled = true


## Seit 3.0.0: Vertragsverhandlung. Drei Punkte auf Vorschuss, Bergung und Prämie verteilen.
func _negotiation(parent: Control, n: Dictionary) -> void:
	var sec: Dictionary = ui._section(parent, "VERHANDLUNG", COL_ACCENT)
	var t := career.terms(n)
	sec["name"].text = "%d Punkte" % Act2.NEG_POINTS
	sec["body"].add_child(_text("Vorschuss: je Punkt %d %% der Belohnung. Ein Drittel sofort, Rest bei Abrechnung nach einer umkämpften Runde, Missionsfortschritt oder Sieg. Bergung: je Punkt +1 %s. Grundrechte werden zuerst verbraucht. Zusätzliche Rechte werden zu 75 %% zurückgekauft. Prämie: je Punkt +%d %% bei Sieg." %
		[int(Act2.NEG_ADVANCE * 100), Career.PICK, int(Act2.NEG_BONUS * 100)]))
	for k in Act2.NEG_KEYS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		sec["body"].add_child(row)
		var l := _label("%s: %s" % [Act2.NEG_NAMES[k], "●".repeat(int(t[k])) + "○".repeat(Act2.NEG_POINTS - int(t[k]))], 20)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		for other in Act2.NEG_KEYS:
			if other == k:
				continue
			var b := _small(row, "+ von %s" % Act2.NEG_NAMES[other], func():
				_msg = career.shift_term(n, other, k)
				show_briefing(n))
			b.custom_minimum_size = Vector2(150, 48)
			b.disabled = int(t[other]) <= 0
	sec["body"].add_child(_text("Jetzt: " + career.terms_text(n)))


func start_fight(res: Dictionary) -> void:
	var n: Dictionary = res["node"]
	var intro := ""
	if n["type"] == "start":
		intro = "Zwischen den Silos wartet ein beschädigter " + Defs.MECHS[n.enemies[0].mech].name + ". Schütze deinen ungepanzerten Kopf. Deine Werte: " + career.pilot_text().split(" · ")[0] + ".\n\n• Wähle eine Bewegungsart und tippe ein Zielfeld an.\n• In der Waffenphase siehst du für jede Waffe den Zielwert (W20 ≥ Zielwert trifft).\n• Unten liegen deine 2 Aktionskarten. Eine davon darfst du pro Runde spielen (später mit jedem Mech deiner Lanze).\n\nWer schnell in die Flanke läuft, gewinnt."
	elif n["type"] == "boss" and career.act == 3:
		intro = "Haus Kurita greift an. " + Act3.BRIEF.defense
	elif Act3.BRIEF.has(n.get("mission", "")):
		intro = Act3.BRIEF[n.mission]
	elif n["type"] == "boss" and career.act == 2:
		intro = Act2.FINAL[career.act2_path]["intro"] + "\n\nSchalte Brakk aus, dann flieht seine Lanze."
	elif n["type"] == "boss":
		intro = "Kapitän Ruk wartet in seinem Phoenix Hawk. Schalte ihn aus, dann flieht seine Leibwache."
	ui.start_career_combat(res["mine"], res["enemies"], res["opts"], intro)


func show_event(ev: String) -> void:
	career.save()
	var d := career.event_description(ev)
	var root: VBoxContainer = ui._menu_page(50)
	_page_title(root, d["title"].to_upper())
	if not career.hangar.is_empty():
		root.add_child(FieldPanel.new(load(Defs.mech_image(career.active_mech().id)), true, career.act))
	var l := _label(d["text"], 22)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", COL_TEXT)
	root.add_child(l)
	_spacer(root, 20)
	for i in d["choices"].size():
		var reason := Encounters.blocked(career, ev, i)
		var label: String = d.choices[i] if Encounters.STORIES.has(ev) else career.xp_text(d.choices[i])
		var b := _button(root, label + (" · " + reason if reason != "" else ""), i == 0, func(): _event_result(ev, i))
		b.disabled = reason != ""
		ui._style_button(b, Color("403f30"), COL_ACCENT, 1)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 90
		for state in ["normal", "pressed", "hover"]:
			var plate := b.get_theme_stylebox(state) as StyleBoxFlat
			plate.border_width_left = 7
			plate.content_margin_left = 22
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_spacer(root)


func _event_result(ev: String, choice: int) -> void:
	var out := career.event_choice(ev, choice)
	var root: VBoxContainer = ui._menu_page(50)
	_page_title(root, career.event_description(ev).title.to_upper())
	var l := _label(out["text"], 22)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", COL_TEXT)
	root.add_child(l)
	_spacer(root)
	if career.current().has("interlude"):
		_button(root, "Weiter zur Station", true, func(): _handle(career.resume()))
	elif out["fight"]:
		_button(root, "Zum Kampf", true, func(): _handle(career.convoy_ambush()))
	elif out["card"]:
		_button(root, "Karte wählen", true, func(): show_card_choice(career.reward_offer(), func(): finish()))
	else:
		_button(root, "Weiter", true, func(): finish())


func _final_market() -> bool:
	return career.act == 3 and career.current().get("row", -1) == Career.MARKET_ROW and career.current().get("type") == "workshop"


func show_workshop() -> void:
	ui.tutorial.step("workshop")
	var root: VBoxContainer = ui._menu_page(34)
	_page_title(root, "LANDUNGSSCHIFF" if career.current().get("ship", false) else "WERKSTATT")
	if _final_market():
		_small(root, "Mechmarkt öffnen", show_mechmarket).name = "FinalMechMarket"
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	root.add_child(tabs)
	# Seit 3.3.0: Handel (früher Schwarzmarkt) in jeder Werkstatt
	var names := ["Reparieren", "Truppe & Karten", "Umbau", "Handel"]
	for i in names.size():
		var b := _small(tabs, names[i], func():
			_workshop_tab = i
			show_workshop())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if i == _workshop_tab:
			ui._style_button(b, Color("584c30"), COL_ACCENT, 3)
	root.add_child(_money_line())
	var sc := _scroll(root)
	_remember_scroll(sc, "Werkstatt%d" % _workshop_tab)
	match _workshop_tab:
		0:
			for i in career.hangar.size():
				_repair_panel(sc, i)
			_supply_panel(sc, func(): show_workshop())
		1:
			_pilot_panel(sc)
		2:
			_refit_panel(sc)
		3:
			ui.tutorial.step("market")
			_market_body(sc, false, func(): show_workshop(), true)
	_msg_line(root)
	if career.current().get("type") == "boss":
		_button(root, "Zur Einsatzbesprechung", true, func():
			var n := career.current()
			n.serviced = true
			career.save()
			_handle(career.briefing(n)))
	else:
		_button(root, ("Zur Basis" if career.at_base() else "Zum Pfad") if career.encounters >= career.visited.size() else "Werkstatt verlassen", true, func(): finish())


func _repair_panel(parent: VBoxContainer, i: int) -> void:
	var sec: Dictionary = ui._section(parent, "AKTIV" if i == career.active else "HANGAR", COL_INFO if i == career.active else COL_DIM)
	sec["name"].text = career.mech_line(i)
	var body: VBoxContainer = sec["body"]
	var tot := career.repair_total(i, false)
	if tot["count"] == 0:
		body.add_child(_text("Alles heil."))
		return
	body.add_child(_text("%d Reparaturen offen. %s" % [tot["count"], career.scrap_text()]))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	body.add_child(grid)
	var z := _small(grid, "Nach Zonen reparieren …", func():
		_repair_zone = ""
		show_repair(i, false, func(): show_workshop()))
	z.custom_minimum_size = Vector2(318, 64)
	ui._style_button(z, Color("584c30"), COL_INFO, 2)
	var opts := [["Alles", "all", tot["all"]], ["Nur Panzerung", "armor", tot["armor"]],
		["Billig flicken (Panzerung, Belastungskarte)", "cheap", tot["cheap"]]]
	for o in opts:
		var b := _small(grid, "%s\n%s" % [o[0], Career.money(o[2])], func():
			_confirm_cost(int(o[2]), "%s: %s" % [career.mech_line(i).split(" · ")[0], o[0]], func():
				_msg = career.repair(i, o[1])
				show_workshop()))
		b.custom_minimum_size = Vector2(318, 64)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.disabled = o[2] <= 0 and o[1] != "all"


## Lager ausbauen und Munition kaufen (Werkstatt und Schwarzmarkt)
func _supply_panel(parent: VBoxContainer, again: Callable, upgrade := true) -> void:
	var sec: Dictionary = ui._section(parent, "LAGER UND MUNITION", COL_INFO)
	sec["name"].text = "Lager %s/%s t" % [Career._tons(career.storage_used()), Career._tons(career.storage_tons)]
	_sec_info(sec, "Lager und Munition", "Munition kaufst du tonnenweise in den Vorrat, je Typ (alle LSR, alle KSR, AK je Kaliber, MG). Jede Tonne braucht 1 t Platz im Lager.\n\nNachladen (↻) füllt die Munitionsfächer eines Mechs aus dem Vorrat. Das kostet nichts und geht auch unterwegs im Reparatur-Bildschirm. Die Zahl zeigt Schuss im Vorrat / fehlende Schuss.")
	var body: VBoxContainer = sec["body"]
	body.add_child(_text("%s t frei · Vorrat %s" % [Career._tons(career.storage_free()), career.ammo_text()]))
	if career.material_credit() > 0:
		body.add_child(_text("Materialguthaben %s · Preise nach Abzug" % Career.money(career.material_credit())))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	body.add_child(grid)
	for t in career.ammo_types_needed():
		var d: Array = Career.AMMO_TYPES[t]
		_act(grid, AMMO_ICON.get(t, "ui_crate"), "%s ×%d · %s" % [str(d[0]).split("-")[0], d[1], Career.money(career.material_price(d[2], career.uses_ammo(t)))], func():
			_msg = career.buy_ammo_type(t)
			again.call(), "", "", career.credits < career.material_price(d[2], career.uses_ammo(t)) or career.storage_free() < 0.999)
	for i in career.hangar.size():
		var pv := career.reload_preview(i)
		if pv[1] <= 0:
			continue
		var name: String = Defs.MECHS[career.hangar[i]["id"]]["short"]
		_act(grid, "ui_reload", "%s · %d/%d" % [name, pv[0], pv[1]], func():
			_msg = career.reload(i)
			again.call(), "", "", pv[0] <= 0)
	if upgrade:
		var price := career.storage_upgrade_price()
		var max_t := career.storage_tons + Career.STORAGE_STEP * (Career.STORAGE_PRICES.size() - career.storage_level)
		_act(body, "ui_crate", ("Lager → %s t · %s" % [Career._tons(career.storage_tons + Career.STORAGE_STEP), Career.money(price)]) if price > 0 else "Lager voll ausgebaut", func():
			_msg = career.upgrade_storage()
			again.call(), "Mehr Platz für Bergung, Munition und Bauteile: +%s t je Ausbau, höchstens %s t." % [Career._tons(Career.STORAGE_STEP), Career._tons(max_t)],
			"Lager ausbauen", price < 0 or career.credits < price)
		var hp := career.hangar_upgrade_price()
		var max_h := 10 if career.act == 1 else 12
		_act(body, "ui_hangar", ("Hangar → %d Plätze · %s" % [career.hangar_slots + Career.HANGAR_STEP, Career.money(hp)]) if hp > 0 else ("Ausbau an der Basis" if career.act == 3 else "Hangar in diesem Akt ausgebaut"), func():
			_msg = career.upgrade_hangar()
			again.call(), "Mehr Plätze für Mechs: +%d je Ausbau, höchstens %d. Ganze Mechs und Wracks aus der Bergung brauchen einen freien Platz." % [Career.HANGAR_STEP, max_h],
			"Hangar ausbauen", hp < 0 or career.credits < hp)


## Reparatur nach Zonen: Zonenschema antippen, darunter alles, was an der Zone zu tun ist.
## field: unterwegs (doppelter Preis, nur Panzerung und Struktur), back: zurück zum vorigen Bildschirm
func show_repair(index: int, field: bool, back: Callable) -> void:
	var root: VBoxContainer = ui._menu_page(34)
	_page_title(root, "REPARATUR UNTERWEGS" if field else "REPARATUR")
	var m := Mech.from_state(career.hangar[index])
	var info := _text("%s · %s" % [career.mech_line(index), "unterwegs: Panzerung und Struktur sofort zum höheren Preis (Struktur nur mit Strukturteilen); zerstörte Zonen und Bauteile als Auftrag mit Dauer, Zonen auf Wunsch sofort mit Ersatzteilen (%d im Lager)" % career.spares if field else "Werkstatt"])
	root.add_child(info)
	root.add_child(_money_line())
	var entries := career.repair_entries(index, field)
	var damaged := {}
	for e in entries:
		damaged[e["zone"]] = true
	if _repair_zone == "" or not Defs.ZONES.has(_repair_zone):
		_repair_zone = "MT"
		for z in Defs.ZONES:
			if damaged.has(z):
				_repair_zone = z
				break
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	root.add_child(row)
	var mv := MechView.new()
	mv.mech = m
	mv.highlight = [_repair_zone]
	mv.custom_minimum_size = Vector2(300, 210)
	mv.zone_tapped.connect(func(z):
		_repair_zone = z
		show_repair(index, field, back))
	row.add_child(mv)
	var legend := _text("Zone antippen. Gelber Rahmen: gewählte Zone.\n\nZu reparieren:\n" +
		("\n".join(damaged.keys().map(func(z): return "• " + Defs.ZONE_NAMES[z])) if not damaged.is_empty() else "nichts"))
	legend.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(legend)
	var sec: Dictionary = ui._section(root, Defs.ZONE_NAMES[_repair_zone].to_upper(), COL_INFO)
	var zd: Dictionary = m.zones[_repair_zone]
	var st := "ZERSTÖRT" if zd["destroyed"] else "Panzerung %d/%d%s · Struktur %d/%d" % [zd["armor"], zd["armor_max"],
		(" · Heck %d/%d" % [zd["rear"], zd["rear_max"]]) if zd["rear_max"] > 0 else "", zd["structure"], zd["structure_max"]]
	sec["name"].text = st
	var sc := _scroll(root)
	var mine: Array = entries.filter(func(e): return e["zone"] == _repair_zone)
	if mine.is_empty():
		sc.add_child(_text("Diese Zone ist heil."))
	for e in mine:
		var label: String = "%s · %s" % [e["text"], Career.money(e["cost"])]
		if not e["ok"]:
			label = "%s · %s" % [e["text"], e["why"]]
		elif int(e["job"]) > 0:
			label = "Auftrag geben: " + label
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 6)
		sc.add_child(line)
		var b := _small(line, label, func():
			_msg = career.repair_entry(index, e, field)
			show_repair(index, field, back))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, 58)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = not e["ok"] or career.credits < int(e["cost"])
		# Teilreparatur: 1 oder 2 Punkte
		if e["ok"] and e["kind"] in ["armor", "structure"]:
			for n in [1, 2]:
				if int(e["points"]) <= n:
					continue
				var part := _small(line, "+%d" % n, func():
					_msg = career.repair_entry(index, e, field, n)
					show_repair(index, field, back))
				part.custom_minimum_size = Vector2(64, 58)
	# Munitionsfächer der Zone
	for bin in career.ammo_bins(index):
		if bin["zone"] != _repair_zone:
			continue
		var have := int(career.ammo.get(bin["type"], 0)) / Career.ammo_per_shot(bin["id"])
		var rb := _small(sc, "%s nachladen: %d Schuss fehlen · Vorrat reicht für %d" % [Defs.COMPONENTS[bin["id"]]["name"], bin["missing"], have], func():
			_msg = career.reload(index, bin["zone"], bin["index"])
			show_repair(index, field, back))
		rb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		rb.custom_minimum_size = Vector2(0, 54)
		rb.disabled = have <= 0
	var running := career.jobs.filter(func(j): return int(j["index"]) == index)
	if not running.is_empty():
		var jt: Array = []
		for j in running:
			var left := maxi(1, int(j["done"]) - career.encounters)
			jt.append("• %s · fertig nach %d %s" % [j["text"], left, "Begegnung" if left == 1 else "Begegnungen"])
		sc.add_child(_text("Laufende Aufträge:\n" + "\n".join(jt)))
	var tot := career.repair_total(index, field)
	var bulk := HBoxContainer.new()
	bulk.add_theme_constant_override("separation", 6)
	root.add_child(bulk)
	var all := _small(bulk, ("Alles, was unterwegs geht" if field else "Alles reparieren") + "\n" + Career.money(tot["all"]), func():
		_confirm_cost(int(tot["all"]), "Alles reparieren", func():
			_msg = career.repair(index, "field" if field else "all")
			show_repair(index, field, back)))
	all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	all.custom_minimum_size = Vector2(0, 64)
	all.disabled = tot["count"] == 0
	var arm := _small(bulk, "Alle Panzerung\n" + Career.money(tot["armor"]), func():
		_msg = _armor_only_field(index) if field else career.repair(index, "armor")
		show_repair(index, field, back))
	arm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arm.custom_minimum_size = Vector2(0, 64)
	arm.disabled = tot["armor"] <= 0
	var pv := career.reload_preview(index)
	if pv[1] > 0:
		var rl := _small(bulk, "Alles nachladen\n%d/%d Schuss" % [pv[0], pv[1]], func():
			_msg = career.reload(index)
			show_repair(index, field, back))
		rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rl.custom_minimum_size = Vector2(0, 64)
		rl.disabled = pv[0] <= 0
	_msg_line(root)
	# Seit 3.12.0: zum vorigen oder nächsten Mech blättern, „Zurück“ führt dorthin, woher man kam (Hangar)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 6)
	root.add_child(nav)
	var n := career.hangar.size()
	if n > 1:
		var pv_b := _small(nav, "‹ " + Defs.MECHS[career.hangar[(index + n - 1) % n]["id"]]["short"], func():
			_repair_zone = ""
			show_repair((index + n - 1) % n, field, back))
		pv_b.custom_minimum_size = Vector2(150, 64)
	var bk := _button(nav, "Zurück", true, back)
	bk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if n > 1:
		var nx_b := _small(nav, Defs.MECHS[career.hangar[(index + 1) % n]["id"]]["short"] + " ›", func():
			_repair_zone = ""
			show_repair((index + 1) % n, field, back))
		nx_b.custom_minimum_size = Vector2(150, 64)


## Feldreparatur nur der Panzerung (alle Zonen)
func _armor_only_field(index: int) -> String:
	var lines: Array = []
	for e in career.repair_entries(index, true):
		if e["kind"] == "armor" and e["ok"]:
			lines.append(career.repair_entry(index, e, true))
	return lines.back() if not lines.is_empty() else "Nichts zu tun."


## Pilotenübersicht: Werte, Verletzungen, Erfahrung, Steigern
const PORTRAITS := preload("res://assets/ui/pilots.png")


func _portrait(p: Dictionary) -> AtlasTexture:
	var id := clampi(int(p.get("portrait", absi(hash([career.rng.seed, p.name])) % 16)), 0, 15)
	var cell := PORTRAITS.get_size() / 4.0
	var tex := AtlasTexture.new()
	tex.atlas = PORTRAITS
	tex.region = Rect2(Vector2(id % 4, id / 4) * cell, cell).grow(-3)
	tex.filter_clip = true
	return tex


func _pick_portrait(p: Dictionary, target: Button) -> void:
	var vb: VBoxContainer = ui._open_overlay()
	_title(vb, "PORTRÄT WÄHLEN")
	var grid := GridContainer.new()
	grid.columns = 4
	vb.add_child(grid)
	for id in 16:
		var b := _small(grid, "", func():
			p.portrait = id
			target.icon = _portrait(p)
			career.save()
			ui._close_overlay())
		b.name = "PortraitChoice%d" % id
		b.custom_minimum_size = Vector2(144, 144)
		b.icon = _portrait({"name": p.name, "portrait": id})
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.expand_icon = true
		if b.icon.region == target.icon.region:
			ui._style_button(b, Color("392f1b"), COL_ACCENT, 3)
	ui._ok_button(vb, "Abbrechen")


func _pilot_traits(body: VBoxContainer, i: int) -> void:
	var p: Dictionary = career.pilots[i]
	var row := HBoxContainer.new()
	body.add_child(row)
	var mood := Career.morale_of(p)
	var status := _text("Moral · %s (%s)" % [Career.morale_name(mood), Career.morale_effect(mood)])
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(status)
	for key in career.traits_of(p):
		var data: Array = Career.TRAITS[key]
		var b := _small(row, "", func(): ui._show_tip(data[0], data[1]))
		b.name = "Trait%d_%s" % [i, key]
		b.icon = _icon("trait_" + key)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(62, 54)
		ui._style_button(b, Color("222822"), COL_INFO if data[2] else COL_WARN, 2)
	var blocked := career.pilot_block(i)
	if blocked != "":
		var warning := _text("⚠ " + blocked)
		warning.add_theme_color_override("font_color", COL_WARN)
		body.add_child(warning)


func _skill_buttons(row: GridContainer, i: int, xp: Label) -> void:
	ui._clear(row)
	var p: Dictionary = career.pilots[i]
	xp.text = "%d XP verfügbar" % p.xp
	var skills := ["gunnery", "piloting", "initiative"]
	if i == 0:
		skills.insert(2, "tactics")
	for key in skills + Career.SPECIALTIES.keys():
		var specialty := Career.SPECIALTIES.has(key)
		var taken: bool = p.get("role", "") == key
		var text := ("✓" if taken else "") if specialty else str(p.get(key, 0))
		var b := _small(row, text, func(): _skill_info(i, key, row, xp))
		b.name = "Skill%d_%s" % [i, key]
		b.icon = _icon("skill_" + key)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.custom_minimum_size = Vector2(0, 110)
		var cost := Career.SPECIALTY_COST if specialty else Career.skill_cost(p, key)
		var available: bool = not career.prologue_lock() and cost >= 0 and p.xp >= cost and not (specialty and p.has("role"))
		ui._style_button(b, Color("203638") if specialty else Color("332e21"),
			COL_INFO if taken else (COL_ACCENT if available else Color("665f48")), 2)
		# Der Preis gehört zur selben Schaltfläche. Die Klickfläche bleibt durchgehend.
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			var plate := b.get_theme_stylebox(state) as StyleBoxFlat
			plate.content_margin_bottom = 30
		var price := _label("", 16)
		price.name = "Cost"
		price.mouse_filter = Control.MOUSE_FILTER_IGNORE
		price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		price.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		price.offset_top = -28
		price.offset_bottom = -4
		price.text = "Max." if cost < 0 else "%d XP" % cost
		if specialty and p.has("role"):
			price.text = "Aktiv" if taken else "–"
		price.add_theme_color_override("font_color", COL_ACCENT if available else (COL_INFO if taken else Color("c2c3bd")))
		b.add_child(price)
		if specialty and p.has("role") and not taken:
			b.modulate = Color(1, 1, 1, 0.5)


func _skill_info(i: int, key: String, row: GridContainer, xp: Label) -> void:
	var p: Dictionary = career.pilots[i]
	var specialty := Career.SPECIALTIES.has(key)
	var title: String = Career.SPECIALTIES[key][0] if specialty else Career.SKILL_NAMES[key]
	var vb: VBoxContainer = ui._open_overlay()
	vb.add_child(_label("%s · %s" % [Career.pilot_label(p), title], 23))
	var desc := {
		"gunnery": "Senkt den Zielwert für Schüsse um 1. Das erhöht die Trefferchance um bis zu 5 Prozentpunkte.",
		"piloting": "Senkt den Zielwert für Pilotenproben um 1, etwa beim Aufstehen oder nach schweren Treffern.",
		"tactics": "Verbessert die Karten der Lanze um 1 je Stufe, Prozentwerte um 10. Ab Stufe %d ziehst du drei Karten. Ab %d behältst du eine Karte." % [Cards.TACTICS_DRAW3, Cards.TACTICS_HOLD],
		"initiative": "Gibt dieser Einheit +1 auf ihren W20 je Stufe. Höhere Werte handeln später und können reagieren. Maximum %d." % Career.INIT_MAX,
	}
	var cost := Career.SPECIALTY_COST if specialty else Career.skill_cost(p, key)
	var info: String
	var action: String
	if specialty:
		info = Career.SPECIALTIES[key][1] + "\nEine Spezialisierung pro Pilot. Die Wahl ist dauerhaft."
		action = "Dauerhaft wählen"
		if p.has("role"):
			info += "\nGewählt · " + Career.SPECIALTIES[p.role][0]
			cost = -1
	else:
		var val := int(p.get(key, 0))
		info = "%s\nAktueller Wert %d" % [desc[key], val]
		action = "Auf %d verbessern" % (val + (1 if key in ["tactics", "initiative"] else -1))
		if cost < 0:
			info += " · Bestwert"
	var balance := "Verfügbar · %d XP" % p.xp
	if cost >= 0:
		balance += " · Kosten %d XP" % cost
		balance += " · Danach %d XP" % (p.xp - cost) if p.xp >= cost else " · Es fehlen %d XP" % (cost - p.xp)
	var l := _text("%s\n%s" % [info, balance])
	l.custom_minimum_size.x = 622
	vb.add_child(l)
	if cost >= 0:
		var b := _small(vb, "%s · %d XP" % [action, cost], func():
			if specialty:
				career.specialize(i, key)
			else:
				career.improve_skill(i, key)
			_skill_buttons(row, i, xp)
			ui._close_overlay())
		b.name = "SpendXP"
		b.disabled = career.prologue_lock() or p.xp < cost
	ui._ok_button(vb, "Schließen")


func show_pilots(back: Callable) -> void:
	ui.tutorial.step("pilots")
	var root: VBoxContainer = ui._menu_page(40)
	_page_title(root, "TRUPPE")
	root.add_child(_text("Porträt antippen zum Wechseln. Symbole öffnen die Ausbildung. Goldener Rahmen · genug XP."))
	_small(root, "Erfahrung und Zusammenarbeit", func():
		ui._show_info("Erfahrung", "%d XP pro Abschuss, %d XP für aktiven Einsatz, dazu einmal +1 XP für Scannen, Datenrückkehr, Halten oder Zielabschuss. Nach drei gemeinsamen aktiven Siegen erhält die Lanze mit diesem Paar +1 auf jeden Initiativewurf. Dieser Bonus zählt einmal pro Lanze." % [int(career.cfg["kill_xp"]), int(career.cfg["part_xp"])]))
	var locked := career.prologue_lock()
	if locked:
		var lk := _text(Career.PROLOGUE_MSG)
		lk.add_theme_color_override("font_color", COL_WARN)
		root.add_child(lk)
	var sc := _scroll(root)
	for i in career.pilots.size():
		var p: Dictionary = career.pilots[i]
		var sec: Dictionary = ui._section(sc, Career.pilot_label(p).to_upper(), COL_INFO)
		sec["name"].text = "%d XP verfügbar" % p["xp"]
		var body: VBoxContainer = sec["body"]
		var pm := career.pilot_mech(i)
		var mech_name: String = Defs.MECHS[career.hangar[pm]["id"]]["name"] if pm >= 0 else "–"
		var identity := HBoxContainer.new()
		identity.add_theme_constant_override("separation", 12)
		body.add_child(identity)
		var portrait := Button.new()
		portrait.name = "Portrait%d" % i
		portrait.custom_minimum_size = Vector2(114, 114)
		portrait.expand_icon = true
		portrait.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		portrait.icon = _portrait(p)
		portrait.pressed.connect(func(): _pick_portrait(p, portrait))
		ui._style_button(portrait, Color("171b20"), COL_INFO, 2)
		identity.add_child(portrait)
		var bio := _text("Mech: %s\nVerletzungen: %d/6%s\nBesiegte Mechs: %d · Erfahrung gesamt: %d XP · Siege: %d" %
			[mech_name, p["injuries"], " (Albtraum ab 3)" if p["injuries"] >= 3 else "", p["kills"], p["xp_total"], career.wins])
		bio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		identity.add_child(bio)
		_pilot_traits(body, i)
		var pairs: Array = []
		for other in career.pilots:
			var count := career.bond(p, other)
			if count > 0:
				pairs.append("%s · %s" % [Career.radio_name(other), "eingespielt" if count >= Career.BOND_WINS else "%d/%d" % [count, Career.BOND_WINS]])
		if not pairs.is_empty():
			body.add_child(_text(", ".join(pairs)))
		var row := GridContainer.new()
		row.columns = 5
		body.add_child(row)
		_skill_buttons(row, i, sec["name"])
		if i > 0:
			var d := _small(body, "Entlassen (Lohn %s je %s)" % [Career.money(career.pilot_wage()), career.pay_period()], func():
				_confirm("PILOT ENTLASSEN", "%s entlassen? Wer geht, kommt nicht wieder." % career.pilots[i]["name"], "Ja, entlassen", func():
					_msg = career.dismiss_pilot(i)
					show_pilots(back)))
			d.custom_minimum_size = Vector2(0, 44)
	var st: Array = []
	for k in Career.STAFF:
		if int(career.staff.get(k, 0)) > 0:
			st.append("%s %d" % [Career.STAFF[k]["name"], career.staff[k]])
	sc.add_child(_text("Personal: %s · Löhne %s je %s (alle %d Begegnungen). Anwerben am Schwarzmarkt und in Werkstätten." %
		[", ".join(st) if not st.is_empty() else "keins", Career.money(career.wages()), career.pay_period(), 4 if career.act == 3 else int(career.cfg["rate_every"])]))
	# Seit 3.9.0: Erzfeinde
	if not career.rivals.is_empty():
		var rs: Dictionary = ui._section(sc, "☠ ERZFEINDE", COL_WARN)
		rs["name"].text = "%d lauern" % career.active_rivals().size()
		for rv in career.rivals:
			var where := ""
			if rv["status"] == "active":
				var rn := career.node(str(rv.get("node", "")))
				where = "\nLauert in Reihe %d (☠ auf dem Pfad)." % (int(rn["row"]) + 1) if not rn.is_empty() else "\nTaucht später wieder auf."
			var tl := _text(("%s\n%s „%s“ %s.%s" % [career.rival_line(rv), rv["name"], rv["callsign"], rv["grudge"], where]) if rv["status"] == "active"
				else "☠ %s „%s“: bezwungen (%s)." % [rv["name"], rv["callsign"], rv["grudge"]])
			if rv["status"] == "active":
				tl.add_theme_color_override("font_color", COL_WARN)
			rs["body"].add_child(tl)
	_msg_line(root)
	_button(root, "Zurück", true, back)


func _pilot_panel(parent: VBoxContainer) -> void:
	var sec: Dictionary = ui._section(parent, "PILOT", COL_INFO)
	sec["body"].add_child(_text(career.pilot_text()))
	_small(sec["body"], "Pilotenübersicht und Erfahrung …", func(): show_pilots(func(): show_workshop()))
	for pi in career.pilots.size():
		var p: Dictionary = career.pilots[pi]
		if int(p["injuries"]) <= 0 and int(p.get("down", 0)) <= 0:
			continue
		_small(sec["body"], "%s ausruhen: −1 Verletzung%s (%s)" % [p["name"], ", −1 Ausfall" if int(p.get("down", 0)) > 0 else "", Career.money(Career.PRICE_REST)], func():
			_msg = career.rest(pi)
			show_workshop())
	# Seit 3.10.0: Runde ausgeben hebt die Moral
	if career.can_party():
		var pb := _small(sec["body"], "Runde ausgeben: Moral aller +1 (%s)" % Career.money(career.party_price()), func():
			_msg = career.party()
			show_workshop())
		pb.disabled = career.credits < career.party_price()
	_staff_panel(parent, func(): show_workshop())
	var sec2: Dictionary = ui._section(parent, "KARTE ENTFERNEN", COL_INFO)
	sec2["body"].add_child(_text("%s je Karte, Klemmende Zufuhr %s. Manche Belastungen verschwinden nur mit ihrer Ursache." %
		[Career.money(Career.PRICE_REMOVE_CARD), Career.money(Career.PRICE_REMOVE_JAM)]))
	for i in career.deck.size():
		var id: String = career.deck[i]
		var b := _small(sec2["body"], "✕ " + Cards.card_name(id), func():
			_msg = career.buy_card_removal(i)
			show_workshop())
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if Cards.is_burden(id):
			ui._style_button(b, Color("3a2a2a"), Color("8a5a5a"), 2)


## Personal anwerben (Schwarzmarkt und Werkstätten): Piloten, Techniker, Sanitäterin
func _staff_panel(parent: VBoxContainer, again: Callable) -> void:
	var sec: Dictionary = ui._section(parent, "PERSONAL ANWERBEN", COL_INFO)
	sec["name"].text = "Löhne %s je %s" % [Career.money(career.wages()), career.pay_period()]
	var body: VBoxContainer = sec["body"]
	var n := career.current()
	var offers := career.pilot_offers(n)
	if offers.is_empty():
		body.add_child(_text("Hier sucht gerade kein Pilot Arbeit."))
	for i in offers.size():
		var o: Dictionary = offers[i]
		var ots := career.roll_traits(o["name"], false)
		var applicant := _act(body, "ui_pilot", "%s · %s S %d St %d · %s · %s" % [o["name"], Career.PILOT[o["level"]][0], o["gunnery"], o["piloting"], Career.traits_text(ots, false), Career.money(o["price"])], func():
			_msg = career.hire_pilot(n, i)
			again.call(), "%s, %s.\nSchütze %d, Steuern %d (kleiner ist besser).\nMerkmale: %s\nAnwerben %s, Lohn %s je {periode}.\nEr oder sie steuert einen Mech deiner Lanze. In der Einsatzbesprechung legst du fest, wer welchen Mech fährt.".replace("{periode}", career.pay_period()) % [
			o["name"], Career.PILOT[o["level"]][0], o["gunnery"], o["piloting"], Career.traits_text(ots), Career.money(o["price"]),
			Career.money(int(round(career.pilot_wage() * (0.5 if ots.has("genuegsam") else (1.5 if ots.has("teuer") else 1.0)))))],
			"Pilot " + o["name"], career.credits < int(o["price"]))
		applicant.icon = _portrait(o)
		applicant.add_theme_constant_override("icon_max_width", 68)
		applicant.custom_minimum_size.y = 84
	for k in Career.STAFF:
		var d: Dictionary = Career.STAFF[k]
		var have := int(career.staff.get(k, 0))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		body.add_child(row)
		var b := _act(row, STAFF_ICON.get(k, "ui_pilot"), "%s %d/%d · %s" % [d["name"], have, d["max"], Career.money(d["hire"])], func():
			_msg = career.hire_staff(k)
			again.call(), "%s\nAnwerben %s, Lohn %s je {periode}, höchstens %d.".replace("{periode}", career.pay_period()) % [d["text"], Career.money(d["hire"]), Career.money(d["wage"]), d["max"]],
			d["name"], have >= int(d["max"]) or career.credits < int(d["hire"]))
		b.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if have > 0:
			var x := _small(row, "Entlassen", func():
				_msg = career.dismiss_staff(k)
				again.call())
			x.custom_minimum_size = Vector2(120, 50)


func show_market(trader: bool) -> void:
	ui.tutorial.step("market")
	var root: VBoxContainer = ui._menu_page(34)
	_page_title(root, "FAHRENDER HÄNDLER" if trader else "MARKT")
	root.add_child(_money_line())
	var sc := _scroll(root)
	_remember_scroll(sc, "Markt")
	_market_body(sc, trader, func(): show_market(trader), false)
	_msg_line(root)
	if _market_back.is_valid():
		_button(root, "‹ Zurück zur Werkstatt", false, _market_back)
	_button(root, ("Zur Basis" if career.at_base() else "Zum Pfad") if career.encounters >= career.visited.size() else "Weiterziehen", true, func(): finish())


## Seit 3.3.0: Mechmarkt. Gebrauchte BattleMechs kaufen (Ruf bei der Partei gibt Rabatt), eigene verkaufen.
func show_mechmarket() -> void:
	ui.tutorial.step("mechmarket")
	var root: VBoxContainer = ui._menu_page(34)
	_page_title(root, "MECHMARKT")
	root.add_child(_money_line())
	var party := career.market_party()
	var info := _text("Händler für %s · %s · Hangar %d/%d" % [Career.PARTIES[party], career.rep_text(party).split(" · ")[1],
		career.hangar.size(), career.hangar_slots])
	root.add_child(info)
	var sc := _scroll(root)
	var n := career.current()
	var buy: Dictionary = ui._section(sc, "ANGEBOT", COL_ACCENT)
	buy["name"].text = career.rep_text(party).split(" · ")[0]
	_sec_info(buy, "Ruf", "Aufträge für %s verbessern deinen Ruf: Sieg +1, Elite-Sieg +2, Rückzug oder gescheiterter Auftrag −1 (von %d bis +%d). Je Rufpunkt kostet ein Mech %d %% weniger, bei schlechtem Ruf entsprechend mehr." % [
		Career.PARTIES[party], Career.REP_MIN, Career.REP_MAX, roundi(Career.REP_STEP * 100)])
	var offers := career.mech_offers(n)
	for i in offers.size():
		var o: Dictionary = offers[i]
		var m := Mech.from_state(o["state"])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		buy["body"].add_child(row)
		var img := TextureRect.new()
		img.texture = load(Defs.mech_image(m.id))
		img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		img.custom_minimum_size = Vector2(64, 72)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(img)
		var l := _text("%s · %d t · %d %%
%s" % [m.name, m.tonnage, int(m.condition() * 100), _weapon_short(m)])
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var price := career.mech_offer_price(o)
		var b := _small(row, "Verkauft" if o["sold"] else "Kaufen\n%s" % Career.money(price), func():
			_confirm("MECH KAUFEN", "%s für %s kaufen? Danach bleiben %s. Er braucht einen Piloten." % [m.name, Career.money(price), Career.money(career.credits - price)],
				"Ja, kaufen", func():
					_msg = career.buy_mech(n, i)
					show_mechmarket()))
		b.custom_minimum_size = Vector2(150, 64)
		b.disabled = o["sold"] or career.credits < price or career.hangar.size() >= career.hangar_slots
		if not b.disabled:
			ui._style_button(b, Color("2d6a4f"), Color("52b788"), 2)
	var sell: Dictionary = ui._section(sc, "VERKAUFEN", COL_INFO)
	if career.hangar.size() <= 1:
		sell["body"].add_child(_text("Nichts zu verkaufen (der eigene Mech bleibt)."))
	for i in career.hangar.size():
		if i == career.active:
			continue
		_act(sell["body"], "mech:" + str(career.hangar[i]["id"]), "%s · %s" % [career.mech_line(i), Career.money(career.mech_value(i))], func():
			_confirm("MECH VERKAUFEN", "%s für %s verkaufen? Das ist endgültig." % [career.mech_line(i), Career.money(career.mech_value(i))], "Ja, verkaufen", func():
				_msg = career.sell_mech(i)
				show_mechmarket()))
	_msg_line(root)
	if _final_market():
		_button(root, "Zurück zur Werkstatt", true, show_workshop).name = "FinalWorkshop"
	else:
		_button(root, ("Zur Basis" if career.at_base() else "Zum Pfad") if career.encounters >= career.visited.size() else "Weiterziehen", true, func(): finish())


func _weapon_short(m: Mech) -> String:
	var cnt := {}
	var order: Array = []
	for w in m.weapons():
		var sh: String = Defs.COMPONENTS[w["id"]]["short"]
		if not cnt.has(sh):
			order.append(sh)
		cnt[sh] = int(cnt.get(sh, 0)) + 1
	var parts: Array = []
	for sh in order:
		parts.append(sh if cnt[sh] == 1 else "%d × %s" % [cnt[sh], sh])
	return ", ".join(parts) if not parts.is_empty() else "keine Waffen"


## Seit 3.3.0: Inhalt des Markts, auch als Reiter „Handel“ der Werkstatt (dort ohne Lager und Personal,
## die stehen schon in den anderen Reitern)
func _market_body(sc: Control, trader: bool, again: Callable, in_workshop: bool) -> void:
	var n := career.current()
	var gaps := career.ammo_gaps()
	if not in_workshop:
		_supply_panel(sc, again, not trader)
	if not trader and not in_workshop:
		_staff_panel(sc, again)
	if not trader and not gaps.is_empty():
		_act(sc, "ui_junk", "Ramsch-Munition · %d %s · %s" % [gaps.size(), "Fach" if gaps.size() == 1 else "Fächer", Career.money(Career.refill_price(gaps, true))], func():
			_msg = career.buy_ammo(true)
			again.call(), "Füllt %d Munitionsfächer des aktiven Mechs für %s je Tonne. Halbe Fächer kosten die Hälfte. Dafür kommt die Belastungskarte „Klemmende Zufuhr“ in dein Deck." % [
			gaps.size(), Career.money(Career.PRICE_JUNK_AMMO)], "Ramsch-Munition")
	if not trader:
		var sp: Dictionary = ui._section(sc, "ERSATZTEILE UND SCHROTT", COL_INFO)
		_sec_info(sp, "Ersatzteile und Schrott", "Ersatzteile senken Bauteil-Reparaturen um je %s und sind unterwegs nötig.\n\nMit Schrott zahlst du bei Panzerung und Struktur nur die Arbeit: %s bzw. %s je Punkt statt %s bzw. %s. Strukturteile braucht man unterwegs für Struktur und Neuaufbau." %
			[Career.money(Career.SPARE_VALUE), Career.money(Career.LABOUR_ARMOR), Career.money(Career.LABOUR_STRUCTURE),
			Career.money(Career.PRICE_ARMOR), Career.money(Career.PRICE_STRUCTURE)])
		sp["body"].add_child(_text(career.scrap_text()))
		_act(sp["body"], "ui_spares", "3 Ersatzteile · %s" % Career.money(Career.PRICE_SPARES), func():
			_msg = career.buy_spares()
			again.call(), "", "", career.credits < Career.PRICE_SPARES)
		for kind in ["armor", "structure"]:
			var pack: Array = Career.SCRAP_PACK[kind]
			_act(sp["body"], "ui_armor" if kind == "armor" else "ui_struct", "%d P %s · %s" % [pack[0], "Panzerungsschrott" if kind == "armor" else "Strukturteile", Career.money(career.material_price(pack[1]))], func():
				_msg = career.buy_scrap(kind)
				again.call(), "", "", career.credits < career.material_price(pack[1]) or career.storage_free() < 0.999)
	var melee: Dictionary = ui._section(sc, "NAHKAMPFWAFFEN", COL_INFO)
	for id in Defs.AXES:
		var why := career.hatchet_purchase_blocked(id)
		var title: String = Defs.COMPONENTS[id].name
		var lines := ["Einbau in einen Arm mit intakter Hand und intaktem Unterarm. Ein Beil je Arm."]
		for state in career.hangar:
			var mech := Mech.from_state(state)
			lines.append("%s · %s t · %d Plätze · %d Schaden" % [mech.name, Career._tons(Career.comp_tons(id, mech.tonnage)),
				Defs.COMPONENTS[id].slots, Defs.axe_damage(id, mech.tonnage)])
		var label := "%s · %s · %s t Lagerplatz" % [title, Career.money(Defs.AXES[id].price), Career._tons(Career.item_tons(id))]
		var buy := _act(melee.body, "ui_hatchet", label + (" · " + why if why != "" else ""), func():
			_msg = career.buy_hatchet(id)
			again.call(), "\n".join(lines), title, why != "")
		buy.name = "BuyHatchet" if id == "hatchet" else "Buy_" + id
	var price := 12000 if trader else Career.PRICE_CARD
	var cs: Dictionary = ui._section(sc, "AKTIONSKARTEN", COL_INFO)
	_sec_info(cs, "Aktionskarten", "Gekaufte Karten kommen in dein Deck. Pro Runde ziehst du 2 (ab Taktik 2: 3) und spielst eine, mit einem beliebigen Mech deiner Lanze. Ein schlankes Deck bringt die besten Karten öfter. Tippe bei einer Karte auf „i“, um ihre Wirkung zu sehen.")
	var offer: Array = n.get("offer", [])
	if offer.is_empty():
		cs["body"].add_child(_text("Keine Karten mehr im Angebot."))
	for id in offer:
		_act(cs["body"], "ui_card", "%s · %s" % [Cards.card_name(id), Career.money(price)], func():
			_msg = career.buy_card(id, price)
			again.call(), Cards.text(id, int(career.pilots[0].get("tactics", 0))), Cards.card_name(id), career.credits < price)
	if not trader:
		var sell: Dictionary = ui._section(sc, "VERKAUFEN", COL_ACCENT)
		if career.storage.is_empty() and career.hangar.size() <= 1 and career.armor_scrap_total() + career.structure_scrap == 0:
			sell["body"].add_child(_text("Nichts zu verkaufen."))
		if career.armor_scrap_total() > 0:
			_act(sell["body"], "ui_armor", "Panzerungsschrott %d P · %s" % [career.armor_scrap_total(), Career.money(career.scrap_sell_value("armor"))], func():
				_msg = career.sell_scrap("armor")
				again.call())
		if career.structure_scrap > 0:
			_act(sell["body"], "ui_struct", "Strukturteile %d P · %s" % [career.structure_scrap, Career.money(career.scrap_sell_value("structure"))], func():
				_msg = career.sell_scrap("structure")
				again.call())
		var last := -1
		for group in career.stock_groups():
			if group.category != last:
				last = group.category
				sell.body.add_child(_text(Career.CATEGORIES[last].to_upper()))
			var i: int = group.index
			var it: Dictionary = career.storage[i]
			_act(sell["body"], Rich.WEAPON_ICON.get(it["id"], "ui_crate"), "%s × %d · je %s" % [group.label, group.count, Career.money(career.sell_value(it))], func():
				_msg = career.sell_item(i)
				again.call())
		for i in career.hangar.size():
			if i == career.active:
				continue
			_act(sell["body"], "mech:" + str(career.hangar[i]["id"]), "%s · %s" % [career.mech_line(i), Career.money(career.mech_value(i))], func():
				_confirm("MECH VERKAUFEN", "%s für %s verkaufen? Das ist endgültig." % [career.mech_line(i), Career.money(career.mech_value(i))], "Ja, verkaufen", func():
					_msg = career.sell_mech(i)
					again.call()))


# =====================================================================
# Nach dem Gefecht
# =====================================================================

func after_fight(c: Combat) -> void:
	var out := career.after_fight(c)
	if out.won and career.game_over == "":
		career.current().salvage_pending = out
	career.save()
	if out.get("retreat", false):
		show_retreat(out)
		return
	if not out["won"] or career.game_over != "":
		show_game_over()
		return
	show_salvage(out, [])


func show_retreat(out: Dictionary) -> void:
	var root: VBoxContainer = ui._menu_page(34)
	_page_title(root, "RÜCKZUG")
	var sc := _scroll(root)
	for l in out["lines"]:
		sc.add_child(_text(l))
	for e in career.lance():
		sc.add_child(_text("%s: %s" % [career.pilots[e[0]]["name"], career.mech_line(e[1])]))
	_button(root, "Weiter", true, func(): finish()).name = "AfterRetreat"


func show_salvage(out: Dictionary, picks: Array, scroll_y := 0, scrap := []) -> void:
	ui.tutorial.step("salvage")
	var root: VBoxContainer = ui._menu_page(34)
	_page_title(root, "SIEG")
	var sc := _scroll(root)
	var scroll := sc.get_parent() as ScrollContainer
	scroll.set_deferred("scroll_vertical", scroll_y)
	for l in out["lines"]:
		sc.add_child(_text(l))
	var items: Array = out["salvage"]
	var used := career.picks_cost(items, picks)
	# Seit 1.4.2: kurz und auf einen Blick, wie viele Bergungsteile (◆) noch frei sind
	var sec: Dictionary = ui._section(sc, "BERGUNG", COL_ACCENT)
	sec["name"].text = "%s %d/%d" % [PICK, used, out["picks"]]
	var free: int = int(out["picks"]) - used
	var big := _label("Noch %d von %d %s frei" % [free, out["picks"], PICK] if out["picks"] > 0 else "Kein Bergungsrecht", 22)
	big.add_theme_color_override("font_color", COL_ACCENT if free > 0 else COL_TEXT)
	sec["body"].add_child(big)
	if out.get("bonus_count", 0) > 0:
		sec.body.add_child(_text("Du verteilst alle ◆. Danach erhältst du bis zu %d zufällige Einzelposten der Kategorie 1 aus der restlichen Beute, soweit Platz ist." % out.bonus_count))
	sec["body"].add_child(_text("%s = 1 Bergungsteil · Mech %s · Wrack %s · Mech/Wrack ersetzen ihre Einzelteile\nLager %s t frei · Hangar %d/%d · Ersatzteile %d" %
		[PICK, PICK.repeat(2), PICK.repeat(int(out.get("wreck_cost", Career.WRECK_PICKS))), Career._tons(career.storage_free()), career.hangar.size(),
		career.hangar_slots, career.spares]))
	# Seit 2.1.0: was schon im Lager liegt, damit man beim Bergen weiß, was fehlt
	var st: Dictionary = ui._section(sc, "DEIN LAGER", COL_INFO)
	st["name"].text = "Lager %s/%s t" % [Career._tons(career.storage_used()), Career._tons(career.storage_tons)]
	var sl := _label("\n".join(career.stock_lines()), 17)
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sl.add_theme_color_override("font_color", COL_TEXT)
	st["body"].add_child(sl)
	_small(st["body"], "Ganzes Lager ansehen", func(): show_storage())
	if items.is_empty():
		sc.add_child(_text("Nichts Brauchbares übrig."))
	var mech_src: Array = []
	for i in picks:
		if items[i]["kind"] == "mech":
			mech_src.append(items[i]["src"])
	for i in items.size():
		var it: Dictionary = items[i]
		var on := picks.has(i)
		var blocked: bool = not on and (used + int(it["cost"]) > out["picks"] or (it["kind"] != "mech" and it["src"] in mech_src)
			or (it["kind"] == "mech" and picks.any(func(p): return items[p]["src"] == it["src"]))
)
		var label: String = it["text"]
		if (it["kind"] == "part" and Career.item_tons(it["id"]) > career.storage_free()) \
				or (it["kind"] == "limb" and float(it["item"]["tons"]) > career.storage_free()):
			label += " · Lager voll"
		# Kosten in Bergungsteilen vorn, damit man sofort sieht, was ein Eintrag verbraucht
		var origin := "G%d" % it.src if it.src > 0 else ("Depot" if it.src == 0 else "Schrott")
		var b := _small(sc, "%s %s  %s · %s" % ["☑" if on else "☐", PICK.repeat(int(it["cost"])), origin, label], func():
			var np := picks.duplicate()
			if on:
				np.erase(i)
			else:
				np.append(i)
			show_salvage(out, np, scroll.scroll_vertical, [] if it.kind == "mech" else scrap))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 56)
		# nie breiter als der Bildschirm: lange Einträge brechen um
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = blocked
		if blocked:
			b.modulate = Color(1, 1, 1, 0.4)
		if on:
			ui._style_button(b, Color("584c30"), COL_ACCENT, 3)
	# Seit 3.0.2: freie ◆ werden zum Tauschpreis ausgezahlt
	if free > 0 and int(out.get("trade", 0)) > 0:
		sec["body"].add_child(_text("Auszahlung für %d freie %s · %s" % [free, PICK, Career.money(Career.unused_value(out, used))]))
	var needed := maxi(0, career.hangar.size() + mech_src.size() - career.hangar_slots)
	if needed > 0:
		sc.add_child(_text("HANGAR · %d %s freigeben" % [needed, "Platz" if needed == 1 else "Plätze"]))
		for p in picks:
			if items[p].kind == "mech":
				sc.add_child(_text("Zugang · " + _compare_chassis(items[p].state)))
		for i in career.hangar.size():
			var blocked := career.disposal_block(i)
			var marker := "✓ Zerlegen" if i in scrap else ("★ Gesperrt" if blocked != "" else "Zerlegen?")
			var toggle := _small(sc, marker + " · " + _compare_chassis(career.hangar[i]), func():
				var next := scrap.duplicate()
				if i in next:
					next.erase(i)
				else:
					next.append(i)
				show_salvage(out, picks, scroll.scroll_vertical, next))
			toggle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			toggle.disabled = blocked != "" or (scrap.size() >= needed and i not in scrap)
			if i in scrap:
				sc.add_child(_text(_recovery_text(i)))
	var plan := career.salvage_plan(out, picks, scrap)
	if plan.why != "":
		root.add_child(_text(plan.why))
	var apply := func():
		if out.get("taken", false):
			return
		var result := career.commit_salvage(out, picks, scrap)
		if result.why != "":
			ui._show_info("Bergung", result.why)
			return
		var lines: Array = result.lines
		for line in lines:
			RunLog.line("Bergung · " + str(line))
		var after := func():
			if out["card"]:
				show_card_choice(career.reward_offer(), func(): finish())
			else:
				finish()
		if lines.is_empty():
			after.call()
		else:
			_info_page("BERGUNG", lines, after)
	var take := _button(root, "Bergung übernehmen · %d/%d ◆" % [used, out.picks], true, func():
		if scrap.is_empty():
			apply.call()
			return
		var names := scrap.map(func(i): return Defs.MECHS[career.hangar[i].id].name)
		_confirm("ENDGÜLTIG ZERLEGEN?", "%s ohne Erlös zerlegen und Auswahl bergen? Lager danach vor Bonus %s / %s t." % [
			", ".join(names), Career._tons(career.storage_used() + plan.weight), Career._tons(career.storage_tons)], "Zerlegen und bergen", apply))
	take.name = "TakeSalvage"
	take.disabled = plan.why != ""


func _compare_chassis(state: Dictionary) -> String:
	var m := Mech.from_state(state)
	return "%s · %d t · %d %%\n%s" % [m.name, m.tonnage, roundi(m.condition() * 100), Arsenal.profile(m)]


func _recovery_text(i: int) -> String:
	var d := career.dismantle_preview(i)
	var parts := ["Kein Erlös · +%s t · %d Panzerung · %d Struktur · %d Ersatzteile" % [
		Career._tons(d.tons), d.armor, d.structure, d.spares]]
	var counts := {}
	for it in d.recovered:
		var label := Career.item_text(it)
		counts[label] = int(counts.get(label, 0)) + 1
	for label in counts:
		parts.append("%s × %d" % [label, counts[label]])
	for kind in d.ammo:
		parts.append(Career.ammo_amount_text(kind, d.ammo[kind]))
	var pi := career.pilot_of(i)
	if pi > 0:
		parts.append(career.pilots[pi].name + " wird frei")
	if career._job_busy(i):
		parts.append("Laufende Arbeiten verfallen")
	return " · ".join(parts)


func show_card_choice(offer: Array, then: Callable) -> void:
	ui.tutorial.step("card_reward")
	var root: VBoxContainer = ui._menu_page(40)
	_page_title(root, "NEUE AKTIONSKARTE")
	root.add_child(_text("Wähle eine Karte für dein Deck oder verzichte. Ein schlankes Deck bringt die besten Karten öfter auf die Hand."))
	for id in offer:
		var sec: Dictionary = ui._section(root, Cards.card_name(id).to_upper(), COL_INFO)
		sec["body"].add_child(_text(Cards.text(id, int(career.pilots[0].get("tactics", 0)))))
		_small(sec["body"], "Nehmen", func():
			RunLog.line("Karte genommen: %s" % Cards.card_name(id))
			career.add_card(id)
			then.call())
	_spacer(root)
	_button(root, "Verzichten", false, func():
		RunLog.line("Karte: verzichtet (Angebot: %s)" % ", ".join(offer.map(func(c): return Cards.card_name(c))))
		then.call())


func _trade_offer() -> void:
	var root: VBoxContainer = ui._menu_page(28)
	_page_title(root, "NACH DEM GEFECHT")
	root.add_child(_money_line())
	var sc := _scroll(root)
	var sec: Dictionary = ui._section(sc, "NACHSCHUB", COL_ACCENT)
	sec.body.add_child(_text("Ein Händler bietet vor dem Aufbruch Munition, Material und Standardausrüstung an. Der Besuch kostet keine Station."))
	sec.body.add_child(_text(career.scrap_text() + "\n" + career.ammo_text()))
	if career.rate_due_in() == 1:
		var due := (HomeBase.upkeep(career) if career.act == 3 else career.rate() + career.fleet_cost()) + career.wages()
		sec.body.add_child(_text("Bei der nächsten Abrechnung fällig · " + Career.money(due)))
	_button(root, "Händler", true, func():
		_dealer_y = 0
		_show_dealer()).name = "VisitDealer"
	_button(root, "Weiter", false, _leave_dealer).name = "SkipDealer"


func _show_dealer() -> void:
	var d := FieldDealer.open(career)
	if d.is_empty() or d.closed:
		return
	_at_dealer = true
	var root: VBoxContainer = ui._menu_page(28)
	_page_title(root, "FELDHÄNDLER")
	root.add_child(_money_line())
	root.add_child(_text("Lager %s / %s t · Materialguthaben %s" % [
		Career._tons(career.storage_used()), Career._tons(career.storage_tons), Career.money(career.material_credit())]))
	var sc := _scroll(root)
	var scroll := sc.get_parent() as ScrollContainer
	scroll.set_deferred("scroll_vertical", _dealer_y)
	for category in ["MATERIAL", "MUNITION", "UMBAU"]:
		var sec: Dictionary = ui._section(sc, category, COL_INFO)
		for id in d.stock:
			var group := "MATERIAL" if FieldDealer.MATERIAL.has(id) else ("MUNITION" if Career.AMMO_TYPES.has(id) else "UMBAU")
			if group != category:
				continue
			var why := FieldDealer.blocked(career, id)
			var price := FieldDealer.price(id)
			var cash := career.material_price(price, FieldDealer.eligible(career, id))
			var cost := Career.money(cash)
			if cash < price:
				cost = (cost + " + " if cash > 0 else "") + Career.money(price - cash) + " Guthaben"
			var text := "%d × %s · je %s\nLager +%s t · %s" % [d.stock[id], FieldDealer.label(id), cost, Career._tons(FieldDealer.weight(id)), FieldDealer.fits(career, id)]
			var b := _small(sec.body, text + (" · " + why if why != "" else ""), func():
				_dealer_y = scroll.scroll_vertical
				_msg = FieldDealer.buy(career, id)
				_show_dealer())
			b.name = "Trade_" + id
			b.disabled = why != ""
			b.custom_minimum_size.y = 68
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_msg_line(root)
	_small(root, "Hangar · Umbau und Nachladen", func():
		_dealer_y = scroll.scroll_vertical
		_hangar_y = 0
		show_hangar()).name = "DealerHangar"
	_button(root, "Weiter", true, _leave_dealer).name = "LeaveDealer"


func _leave_dealer() -> void:
	var d := FieldDealer.open(career)
	if d.is_empty() or d.closed:
		return
	d.closed = true
	_at_dealer = false
	finish()


## Station abschließen: Begegnung zählen, Rate abbuchen, weiter zum Pfad
func finish() -> void:
	# Eine wieder geöffnete Werkstatt (oder ein Markt) ist schon abgeschlossen: nur zurück zum Pfad
	if career.encounters >= career.visited.size():
		show_path()
		return
	var d := FieldDealer.open(career)
	if not d.is_empty() and not d.closed:
		_trade_offer()
		return
	# Seit 3.0.0: Feldzug, die nächste Etappe folgt ohne Werkstatt
	if career.campaign_next():
		_msg = "Feldzug: Weiter zur nächsten Etappe. Keine Werkstatt, nur Feldreparatur im Hangar."
		show_briefing(career.current())
		return
	var r := career.finish_encounter()
	if career.game_over != "":
		show_game_over()
		return
	if r["rate"] > 0 or not r["lines"].is_empty():
		var after := func():
			if career.act_done:
				show_act_end()
			else:
				show_path()
		_info_page("RATE FÄLLIG" if r["rate"] > 0 else ("ABRECHNUNG" if career.act == 3 and career.encounters % 4 == 0 else "UNTERWEGS"), r["lines"], after)
		return
	if career.act_done:
		show_act_end()
		return
	show_path()


func show_game_over() -> void:
	var root: VBoxContainer = ui._menu_page(80)
	_page_title(root, "GAME OVER")
	RunLog.line("✉ " + career.game_over)
	var l := _label(career.game_over, 24)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", COL_WARN)
	root.add_child(l)
	root.add_child(_text("Erreicht: Reihe %d von %d · %d Kämpfe gewonnen · Restschuld %s" % [career.visited.size(), career.rows.size(), career.wins, Career.money(career.debt)]))
	_chronicle(root)
	_honor_line(root)
	_spacer(root)
	Career.delete_save()
	_log_button(root)
	_button(root, "Neue Karriere", true, func(): new_game())
	_button(root, "Hauptmenü", false, func(): ui._show_title())


## Seit 3.5.0: Ehre für den Lauf gutschreiben (einmal) und anzeigen
func _honor_line(root: VBoxContainer) -> void:
	var meta := Meta.load_meta()
	var h: Array = Meta.honor_for(career)
	meta.award(career)
	var sec: Dictionary = ui._section(root, "EHRE", COL_ACCENT)
	sec["name"].text = "+%d" % int(h[0])
	sec["body"].add_child(_text("%s\nJetzt %d Ehre. Ausgeben in der Ehrenhalle im Hauptmenü.%s" % [" · ".join(h[1]), meta.honor,
		"\nDein Pilot wird in der Ehrenhalle geführt. Die nächste Karriere beginnt mit +1 XP." if career.game_over.contains("Pilot ist tot") else ""]))


## Seit 3.5.0: Ehrenhalle (Hauptmenü): Ehre ausgeben, frühere Läufe ansehen
func show_hall() -> void:
	ui.tutorial.step("hall")
	var meta := Meta.load_meta()
	var root: VBoxContainer = ui._menu_page(40)
	_page_title(root, "EHRENHALLE")
	root.add_child(_text("Ehre: %d · insgesamt verdient %d · %d %s%s" % [meta.honor, meta.honor_total, meta.runs, "Lauf" if meta.runs == 1 else "Läufe",
		" · nächste Karriere +%d XP (Legenden)" % meta.legend_xp if meta.legend_xp > 0 else ""]))
	var sc := _scroll(root)
	if FileAccess.file_exists(Career.LEGACY):
		_small(sc, "Vermächtnis · Ruhestand auf Hesper IV", func():
			var archived := Career.new()
			if archived.load_game(Career.LEGACY) and archived.act == 3 and archived.act_done:
				career = archived
				_retirement(true))
	# Seit 3.12.0: Freischaltungen als Baum mit drei Zweigen; ein Knoten braucht den Knoten davor
	var us: Dictionary = ui._section(sc, "FREISCHALTUNGEN · %d/%d EHRE AUSGEGEBEN" % [_honor_spent(meta), Meta.tree_total()], COL_ACCENT)
	_sec_info(us, "Ehre", "Ehre gibt es am Ende jeder Karriere, auch nach Game Over: je Station ½, je Sieg 1, je besiegtem Gegner 1, je Elite-Sieg 2 dazu, %d für Akt I, %d für Akt II, dazu die Ehrentaten. Leicht × 0,5, Hart × 1,5, Eigene × 0,75. Freischaltungen gelten für jede neue Karriere. Ein Knoten im Baum lässt sich erst kaufen, wenn der Knoten davor (Linie) freigeschaltet ist." % [Meta.ACT1_HONOR, Meta.ACT2_HONOR])
	var legend := _label("Gelb: kaufbar · Grün: freigeschaltet · Blau: weitere Stufe offen · ✕: Knoten davor fehlt. Antippen zeigt Details.", 15)
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend.add_theme_color_override("font_color", COL_DIM)
	us["body"].add_child(legend)
	for br in Meta.BRANCH_ORDER:
		var bl := _label(Meta.BRANCHES[br], 18)
		bl.add_theme_color_override("font_color", COL_INFO)
		us["body"].add_child(bl)
		var tree := HallTree.new()
		tree.name = "HallTree_" + br
		tree.setup(meta, br)
		tree.node_pressed.connect(func(id): _hall_node(meta, id))
		us["body"].add_child(tree)
	# Seit 3.12.0: Wappen und Mech-Kodex
	var cs: Dictionary = ui._section(sc, "WAPPEN DER TRUPPE · " + Crests.crest_name(meta.crest).to_upper(), COL_ACCENT)
	cs["body"].add_child(_text("Erscheint auf deinen Mechs im Gefecht, im Hangar und im Büro. Gilt für alle Karrieren."))
	cs["body"].add_child(_crest_grid(meta, func(): show_hall()))
	var ks: Dictionary = ui._section(sc, "MECH-KODEX · %d/%d BEKANNT" % [meta.codex_count(), Defs.MECH_CHOICES.size()], COL_ACCENT)
	ks["body"].add_child(_text("Jeder Mech, dem du begegnest, kommt in den Kodex: Daten, Rolle und wie oft du ihn gesehen, besiegt, geborgen oder geführt hast."))
	_small(ks["body"], "Kodex öffnen", func(): show_codex(0))
	# Seit 3.7.0: Ehrentaten, je Karriere einmal
	var ds: Dictionary = ui._section(sc, "EHRENTATEN", COL_ACCENT)
	_sec_info(ds, "Ehrentaten", "Jede Ehrentat zählt einmal je Karriere und bringt feste Ehre am Ende der Karriere, unabhängig von der Voreinstellung.")
	for id in Meta.DEED_ORDER:
		var dd: Array = Meta.DEEDS[id]
		var cnt := int(meta.deeds.get(id, 0))
		var dl := _label("%s %s · %d Ehre%s\n%s" % ["★" if cnt > 0 else "☆", dd[0], dd[2], (" · %d× erreicht" % cnt) if cnt > 0 else "", dd[1]], 16)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_color_override("font_color", COL_ACCENT if cnt > 0 else COL_DIM)
		ds["body"].add_child(dl)
	var hs: Dictionary = ui._section(sc, "FRÜHERE LÄUFE", COL_INFO)
	if meta.hall.is_empty():
		hs["body"].add_child(_text("Noch kein Lauf abgeschlossen."))
	for e in meta.hall:
		var l := _label(Meta.hall_text(e), 16)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_color", Color("e0a04f") if e.get("fallen", false) else COL_TEXT)
		hs["body"].add_child(l)
	_msg_line(root)
	_button(root, "‹ Hauptmenü", true, func(): ui._show_title())


func _honor_spent(meta: Meta) -> int:
	var t := 0
	for id in Meta.UNLOCKS:
		var costs: Array = Meta.UNLOCKS[id][2]
		for i in mini(meta.level(id), costs.size()):
			t += int(costs[i])
	return t


## Knoten der Ehrenhalle: Details und Kaufen
func _hall_node(meta: Meta, id: String) -> void:
	var d: Array = Meta.UNLOCKS[id]
	var vb: VBoxContainer = ui._open_overlay()
	_title(vb, String(d[0]).to_upper())
	vb.add_child(_text(d[1]))
	var lv := meta.level(id)
	var mx := meta.max_level(id)
	var cost := meta.next_cost(id)
	var info: Array = ["Zweig: %s" % String(Meta.BRANCHES[d[3]]).capitalize()]
	if mx > 1:
		info.append("Stufe %d/%d (Kosten %s)" % [lv, mx, " / ".join((d[2] as Array).map(func(c): return str(c)))])
	if String(d[4]) != "":
		info.append("Braucht: %s%s" % [Meta.UNLOCKS[d[4]][0], " ✔" if meta.req_met(id) else " (fehlt noch)"])
	info.append("Deine Ehre: %d" % meta.honor)
	vb.add_child(_text("\n".join(info)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	vb.add_child(row)
	if cost >= 0:
		var b := _button(row, "Freischalten · %d Ehre" % cost, true, func():
			_msg = meta.buy(id)
			ui._close_overlay()
			show_hall())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = not meta.req_met(id) or meta.honor < cost
	var c := _button(row, "Schließen", cost < 0, func(): ui._close_overlay())
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL


## Seit 3.12.0: Wappen zur Wahl (Raster), Antippen wählt und speichert
func _crest_grid(meta: Meta, after: Callable) -> Control:
	var grid := GridContainer.new()
	grid.name = "CrestGrid"
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for id in Crests.ORDER:
		var box := VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(box)
		var cd := CrestDraw.new()
		cd.crest = id
		cd.selected = meta.crest == id
		cd.custom_minimum_size = Vector2(0, 76)
		cd.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var btn := Button.new()
		btn.flat = true
		btn.custom_minimum_size = Vector2(0, 76)
		btn.pressed.connect(func():
			meta.crest = id
			meta.save()
			after.call())
		btn.add_child(cd)
		cd.set_anchors_preset(Control.PRESET_FULL_RECT)
		box.add_child(btn)
		var l := _label(Crests.crest_name(id), 13)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_color", COL_ACCENT if meta.crest == id else COL_DIM)
		box.add_child(l)
	return grid


## Seit 3.12.0: Mech-Kodex, nach Gewichtsklasse; unbekannte Mechs bleiben verdeckt
const CODEX_CLASSES := ["Leicht", "Mittel", "Schwer", "Überschwer"]


func show_codex(cls: int) -> void:
	var meta := Meta.load_meta()
	var root: VBoxContainer = ui._menu_page(40)
	_page_title(root, "MECH-KODEX")
	root.add_child(_text("%d von %d Mechs bekannt. Gesehen · ✖ besiegt · ⚙ geborgen · ★ geführt" % [meta.codex_count(), Defs.MECH_CHOICES.size()]))
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	root.add_child(tabs)
	for ci in CODEX_CLASSES.size():
		var n := Defs.MECH_CHOICES.filter(func(id): return Defs.MECHS[id]["class"] == CODEX_CLASSES[ci]).size()
		var k := Defs.MECH_CHOICES.filter(func(id): return Defs.MECHS[id]["class"] == CODEX_CLASSES[ci] and meta.codex_known(id)).size()
		var tb := _small(tabs, "%s %d/%d" % [CODEX_CLASSES[ci], k, n], func(): show_codex(ci))
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if ci == cls:
			ui._style_button(tb, Color("584c30"), COL_INFO, 2)
	var sc := _scroll(root)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	sc.add_child(grid)
	var ids: Array = Defs.MECH_CHOICES.filter(func(id): return Defs.MECHS[id]["class"] == CODEX_CLASSES[cls])
	ids.sort_custom(func(a, b): return [int(Defs.MECHS[a]["tonnage"]), Defs.MECHS[a]["name"]] < [int(Defs.MECHS[b]["tonnage"]), Defs.MECHS[b]["name"]])
	for id in ids:
		var known := meta.codex_known(id)
		var e: Dictionary = meta.codex.get(id, {})
		var txt := "??? · %d t" % int(Defs.MECHS[id]["tonnage"])
		if known:
			txt = "%s · %d t\ngesehen %d  ✖ %d  ⚙ %d  ★ %d" % [Defs.MECHS[id]["name"], int(Defs.MECHS[id]["tonnage"]), int(e.get("seen", 0)),
				int(e.get("killed", 0)), int(e.get("salvaged", 0)), int(e.get("owned", 0))]
		var b := _small(grid, txt, func(): _codex_entry(id))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 64)
		b.add_theme_font_size_override("font_size", 15)
		b.disabled = not known
	_button(root, "‹ Ehrenhalle", true, func(): show_hall())


func _codex_entry(id: String) -> void:
	var vb: VBoxContainer = ui._open_overlay()
	_title(vb, String(Defs.MECHS[id]["name"]).to_upper())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	vb.add_child(row)
	var img := TextureRect.new()
	img.texture = load(Defs.mech_image(id))
	img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	img.custom_minimum_size = Vector2(150, 180)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(img)
	var t := _text(Meta.codex_text(id))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(t)
	var e: Dictionary = Meta.load_meta().codex.get(id, {})
	vb.add_child(_text("Gesehen %d× · besiegt %d× · geborgen %d× · geführt %d×" % [int(e.get("seen", 0)), int(e.get("killed", 0)),
		int(e.get("salvaged", 0)), int(e.get("owned", 0))]))
	ui._ok_button(vb)


## Seit 3.4.0: Chronik des Laufs als Abschnitt
func _chronicle(root: VBoxContainer) -> void:
	var sec: Dictionary = ui._section(root, "CHRONIK", COL_INFO)
	for line in career.chronicle_lines():
		var l := _label(line, 17)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_color", COL_TEXT)
		sec["body"].add_child(l)
	RunLog.line("Chronik: " + " | ".join(career.chronicle_lines()))


func _show_base() -> void:
	var root: VBoxContainer = ui._menu_page(28)
	_page_title(root, "WERKSTATT VOSS  ·  %d" % career.home.year)
	root.add_child(_header())
	var sc := _scroll(root)
	var cost := HomeBase.upkeep(career) + career.wages()
	var sec: Dictionary = ui._section(sc, "HEIMATBASIS", COL_ACCENT)
	sec["name"].text = "Periode %d / 3" % (career.home.period + 1)
	if career.home.invasion:
		_clan_intel(sec.body, CLAN_INTEL.keys())
		sec.body.add_child(_text("Die Clans sind durchgebrochen. Unsere Aufklärung hat drei Mechtypen identifiziert. Haus Kurita zieht Truppen vor Hesper IV zusammen."))
	sec.body.add_child(_text("Nach vier Stationen sind %s für Unterhalt und Löhne fällig. Jede Ausbaustufe erhöht den Unterhalt um %s." % [Career.money(cost), Career.money(HomeBase.UPKEEP)]))
	var tools := GridContainer.new()
	tools.columns = 2
	sec.body.add_child(tools)
	_small(tools, "Werkstatt & Personal", show_workshop)
	_small(tools, "Mechmarkt", show_mechmarket)
	var hire := _small(sec.body, "Kadett anwerben · 6/7 · %s · Kaserne %d/%d" % [
		Career.money(HomeBase.CADET_PRICE), career.pilots.size(), HomeBase.capacity(career)], func():
			_msg = HomeBase.train(career)
			_show_base())
	hire.disabled = career.credits < HomeBase.CADET_PRICE or career.pilots.size() >= HomeBase.capacity(career)
	for key in HomeBase.MODULES:
		var data: Array = HomeBase.MODULES[key]
		var lv := HomeBase.level(career, key)
		var cap: int = data[1].size()
		var bar := "◆".repeat(lv) + "◇".repeat(cap - lv)
		var row := HBoxContainer.new()
		sc.add_child(row)
		var next: String = data[2][mini(lv, cap - 1)]
		var detail := _text("%s  %s\n%s%s" % [data[0], bar, "→ " if lv < cap else "", next])
		detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(detail)
		var cost_next: int = data[1][mini(lv, cap - 1)]
		var b := _small(row, Career.money(cost_next) if lv < cap else "Ausgebaut", func():
			_confirm("AUSBAU", "%s · %s\nEinmalig %s, künftig je Vertrag %s mehr." % [
				data[0], next, Career.money(cost_next), Career.money(HomeBase.UPKEEP)], "Ausbauen", func():
					_msg = HomeBase.upgrade(career, key)
					_show_base()))
		b.name = "Upgrade_" + key
		b.custom_minimum_size = Vector2(174, 62)
		b.disabled = lv >= cap or career.credits < cost_next
	_msg_line(root)
	_button(root, "Sternenkarte · Verträge", true, func(): _show_contracts(0))


func _show_contracts(index: int, freight := false, command := false) -> void:
	var root: VBoxContainer = ui._menu_page(32, 3)
	_page_title(root, "VERTRÄGE  ·  %d / 3" % (career.home.period + 1))
	var options := Act3.offers(career, freight, command)
	var d: Dictionary = options[index]
	var chart := ContractMap.new()
	chart.current = d.world
	chart.name = "ContractMap"
	chart.selected.connect(func(world):
		for step in range(1, options.size() + 1):
			var target := (index + step) % options.size()
			if options[target].world == world:
				_show_contracts(target, freight, command)
				return)
	root.add_child(chart)
	var sc := _scroll(root)
	_remember_scroll(sc, "Vertrag%d" % index)
	for i in options.size():
		var offer: Dictionary = options[i]
		var b := _small(sc, "%s%s    ·    %s    ·    %s je Sieg" % ["›  " if index == i else "", offer.world, offer.name, Career.money(offer.pay)],
			func(): _show_contracts(i, freight, command))
		b.custom_minimum_size.y = 58
		if i == index:
			ui._style_button(b, Color("453721"), COL_ACCENT, 3)
	var sec: Dictionary = ui._section(sc, d.name.to_upper(), COL_INFO)
	sec["name"].text = d.world + " · " + Defs.ENV[d.env].name
	var travel := "Vor Ort · kein Flug nötig" if d.days == 0 else "%d Tage · %s für Hin- und Rückflug · Ausfallzeit −%d" % [d.days, Career.money(d.fare), floori(d.days / 7.0)]
	sec.body.add_child(_text("%s\nGuthaben %s · nach Buchung %s" % [travel, Career.money(career.credits), Career.money(career.credits - d.fare)]))
	var freight_label := "Kein Transportlimit"
	if d.limit_step >= 0:
		freight_label = "%s · %d t im %d. Einsatz" % ["✓ Zusatzfracht" if d.freight else "Standardtransport", d.capacity, mini(3, d.limit_step + 1)]
	var capacity := _small(sec.body, freight_label,
		func(): _show_contracts(index, not freight, command))
	capacity.name = "Freight"
	capacity.disabled = d.limit_step < 0
	if d.limit_step >= 0:
		sec.body.add_child(_text("Lanze %d t · Zuschlag im begrenzten Einsatz %s. Zusatzfracht bringt %d t mehr für %s weniger je Vertragssieg." % [
			career.lance_tons(), Career.money(d.premium), Act3.EXTRA_TONS, Career.money(Act3.FREIGHT_PAY)]))
	sec.body.add_child(_text(Act3.goal_text(d)))
	if d.chassis != "":
		sec.body.add_child(_text("Bei vollem Hangar erhältst du stattdessen 30.000 ₡."))
	if d.prize != "":
		sec.body.add_child(_text("Bei vollem Lager erhältst du den Verkaufswert."))
	var order := _small(sec.body, "✓ Eigenes Kommando · Reihenfolge getauscht" if d.command else "Kommando beim Auftraggeber",
		func(): _show_contracts(index, freight, not command))
	order.name = "Command"
	order.disabled = not d.command and d.rights == 1
	sec.body.add_child(_text("Mit Kommandorecht tauschst du die ersten beiden Aufträge und gibst je Einsatz 1 ◆ ab."))
	var stages := [Combat.MISSION_NAMES[d.missions[0]], Combat.MISSION_NAMES[d.missions[1]],
		"Werkstatt und Markt" if career.home.invasion else "Werkstatt oder Markt",
		"Verteidigung von Voss" if career.home.period == 2 else Combat.MISSION_NAMES[d.missions[2]]]
	sec.body.add_child(_text("%s · Ruf %+d\n%s\n\nGrundsold %s je Sieg · %d ◆ je Einsatz\nAbschlussprämie %s · Kosten %s" % [
		d.client, d.reputation, " → ".join(stages), Career.money(d.pay), d.rights, Career.money(d.bonus),
		Career.money(HomeBase.upkeep(career) + career.wages())]))
	if career.home.period == 2:
		sec.body.add_child(_text("Zwei Einsätze gegen die Clans. Im zweiten kannst du den Timber Wolf herausfordern. Für die anschließende Verteidigung von Hesper IV zahlt der Rat 90.000 ₡."))
	sec.body.add_child(_text("Gegnerabhängiger Risikozuschlag je Sieg bis 22.500 ₡. Zusätzlich gibt es bei Vertragstreue ein Meisterstück."))
	var penalty := "Bei Rückzug oder verfehltem Pflichtziel entfallen Sold und Bergung dieses Einsatzes sowie die Abschlussprämie. Der Ruf sinkt. Zahlungsunfähigkeit beendet die Karriere."
	if not career.cfg.retreat:
		penalty += " In diesem Schwierigkeitsgrad beendet auch Rückzug die Karriere."
	sec.body.add_child(_text(penalty))
	var accept := _button(root, "Annehmen · %s · %s Flugkosten" % [d.world, Career.money(d.fare)], true, func():
		if Act3.sign_contract(career, index, freight, command):
			show_path())
	accept.name = "SignContract"
	if d.fare > career.credits:
		accept.text = "Für den Flug fehlen " + Career.money(d.fare - career.credits)
		accept.disabled = true
	_small(root, "‹ Heimatbasis", _show_base)


func _show_orders() -> void:
	var root: VBoxContainer = ui._menu_page(28, 3)
	_page_title(root, "EINSATZPLAN  ·  %d" % career.home.year)
	root.add_child(_header())
	var sc := _scroll(root)
	var d: Dictionary = career.home.contract
	var panel: Dictionary = ui._section(sc, d.name.to_upper(), COL_INFO)
	panel["name"].text = "Station %d / 4" % (career.encounters % 4 + 1)
	panel.body.add_child(_text("%s · %s" % [d.client, "Prämie verfallen" if d.broken else "Prämie " + Career.money(d.bonus)]))
	if d.has("days"):
		var limit := "Ohne Transportlimit"
		if d.capacity > 0:
			limit = "%d t im %d. Einsatz" % [d.capacity, mini(3, d.get("limit_step", 1) + 1)]
		panel.body.add_child(_text("%s · %d Reisetage · %s bezahlt\n%s · %s" % [d.world, d.days, Career.money(d.fare), limit, "Eigenes Kommando" if d.command else "Kommando beim Auftraggeber"]))
		if d.has("goal_step") and career.encounters % 4 <= d.goal_step:
			panel.body.add_child(_text(Act3.goal_text(d)))
	for row in range(career.home.period * 4, career.rows.size()):
		var options: Array = career.rows[row]
		var labels := []
		for item in options:
			labels.append(item.title if career.revealed(item) else Career.TYPE_NAMES[item.type])
		var line := _label("%s   %02d   %s" % ["✓" if row < career.encounters else ("›" if row == career.encounters else "·"), row + 1, " / ".join(labels)], 18)
		line.add_theme_color_override("font_color", COL_ACCENT if row == career.encounters else COL_DIM)
		panel.body.add_child(line)
	if career.can_return():
		_small(sc, "‹ Letzte Station erneut öffnen", _reopen)
	if career.encounters == Career.BOSS_ROW:
		var command: Dictionary = ui._section(sc, "NACHFOLGE", COL_ACCENT)
		command.body.add_child(_text("Wer soll die Truppe nach der Verteidigung von Voss übernehmen?"))
		var grid := GridContainer.new()
		grid.columns = 2
		command.body.add_child(grid)
		for pi in range(1, career.pilots.size()):
			var name: String = career.pilots[pi].name
			var b := _small(grid, ("✓ " if career.pilots[pi].get("crew_id", -1) == career.home.get("successor_id", -2) else "") + name, func():
				if Act3.choose_successor(career, pi):
					show_path())
			b.clip_text = true
		if career.pilots.size() == 1:
			_small(command.body, "Nachwuchs aus Voss’ Werkstatt ernennen", func():
				Act3.choose_successor(career, -1)
				show_path())
	for n in career.reachable():
		var info: Dictionary = ui._section(sc, n.title.to_upper(), COL_WARN if n.type == "boss" else COL_INFO)
		info.body.add_child(_text(career.preview(n)))
		if n.has("transport"):
			info.body.add_child(_text("Transportlimit · %d t" % n.transport))
		var go := _button(root, "Zur Einsatzbesprechung" if n.type in Career.FIGHTS else n.title, true, func():
			var state := career.enter(n.id)
			career.save()
			_handle(state))
		go.disabled = n.type == "boss" and career.home.successor == ""
		if go.disabled:
			go.text = "Zuerst Nachfolge bestimmen"
	_msg_line(root)


func _retirement(archive := false) -> void:
	var root: VBoxContainer = ui._menu_page(40)
	_page_title(root, "VERMÄCHTNIS" if archive else "RUHESTAND")
	var sc := _scroll(root)
	var k := career
	var sec: Dictionary = ui._section(sc, "HESPER IV  ·  3050", COL_ACCENT)
	sec.body.add_child(_text("Im Hof der Werkstatt steht wieder Maras altes Schild. Du legst die Schlüssel auf den Tisch. %s übernimmt das Kommando über %s." % [
		k.home.successor, k.unit_name if k.unit_name != "" else "deine Truppe"]))
	sec.body.add_child(_text("%s · %d Mechs · %d Piloten\n%s" % [Career.money(k.credits), k.hangar.size(), k.pilots.size(),
		", ".join(k.pilots.map(func(p): return Career.pilot_label(p)))]))
	var modules := []
	for id in HomeBase.MODULES:
		modules.append("%s %d" % [HomeBase.MODULES[id][0], HomeBase.level(k, id)])
	sec.body.add_child(_text(" · ".join(modules)))
	for id in Career.PARTIES:
		sec.body.add_child(_text(k.rep_text(id)))
	for record in k.home.history:
		sec.body.add_child(_text("%s · %s · %s" % [record.world, record.name,
			"gebrochen" if record.broken else Career.money(record.bonus) + " Prämie"]))
	_chronicle(sc)
	if not archive:
		_honor_line(sc)
		k.save(Career.LEGACY)
		k.save("user://vermaechtnis_%d.save" % k.rng.seed)
		_log_button(root)
	_button(root, "Ehrenhalle" if archive else "Hauptmenü", true, func():
		if archive:
			show_hall()
		else:
			ui._show_title())


func show_act_end() -> void:
	if career.act == 1:
		show_logbook(0)
		return
	if career.act == 3:
		_retirement()
		return
	var root: VBoxContainer = ui._menu_page(80)
	_page_title(root, "BRAKKS FALL")
	var l := _label(Act2.FINAL.get(career.act2_path, Act2.FINAL["rebel"])["end"], 22)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", COL_TEXT)
	root.add_child(l)
	root.add_child(_text("%d Kämpfe gewonnen · %s · Restschuld %s · %d Mechs im Hangar · Brakk %d-mal begegnet" % [career.wins,
		Career.money(career.credits), Career.money(career.debt), career.hangar.size(), int(career.flags.get("brakk", 0)) + 1]))
	_chronicle(root)
	_spacer(root)
	_button(root, "Akt III · Für die Zukunft", true, func():
		_info_page("ZWEI JAHRE SPÄTER  ·  3030", [
			"Die Hafenbank hat Maras Schuldschein entwertet. Im Staub von Hesper IV wartet Voss mit einem Angebot. „Der alte Hangar steht leer. Was hältst du davon, wenn ihr diesmal bleibt?“",
			"Du übernimmst die Werkstatt. Deine Truppe, der Hangar, das Lager und die Karten bleiben erhalten. Alle Piloten erholen sich und erhalten 1 XP.",
			"Drei Langzeitverträge sichern die Zukunft der Basis. Nach jedem Vertrag werden Löhne und Unterhalt fällig."
		], func():
			if career.start_act3():
				show_path()))


## Seit 3.0.0: Übergang nach Akt I. Ruks Logbuch (mit Folgen aus Akt I), danach die Wahl des Wegs.
func show_logbook(page: int) -> void:
	var pages := career.logbook_pages()
	if page >= pages.size():
		show_time_jump(career.unit_name if career.unit_name != "" else Career.UNIT_NAMES[0])
		return
	var root: VBoxContainer = ui._menu_page(50)
	_page_title(root, "AKT 1 GESCHAFFT" if page == 0 else String(pages[page][0]).to_upper())
	if page == 0:
		root.add_child(_text("Kapitän Ruk ist geschlagen, die Aschekrähen sind zerstreut. %d Kämpfe gewonnen · %s · Restschuld %s." %
			[career.wins, Career.money(career.credits), Career.money(career.debt)]))
		_chronicle(root)
	var t := _label(String(pages[page][0]), 28)
	t.add_theme_color_override("font_color", COL_ACCENT)
	root.add_child(t)
	var l := _label(String(pages[page][1]), 22)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", COL_TEXT)
	root.add_child(l)
	_spacer(root)
	_button(root, "Weiter", true, func(): show_logbook(page + 1))


## Seit 3.5.0: Zeitsprung zwischen den Akten und Name der Truppe
var _unit_pick := ""


func show_time_jump(name: String) -> void:
	_unit_pick = name
	var root: VBoxContainer = ui._menu_page(40)
	_page_title(root, "EINIGE JAHRE SPÄTER")
	var l := _label(career.time_jump_story(), 21)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", COL_TEXT)
	root.add_child(l)
	root.add_child(_text("Die Jahre heilen alle Verletzungen, Voss erledigt die offenen Aufträge, jeder Pilot bringt 1 XP mit."))
	var sec: Dictionary = ui._section(root, "NAME DER TRUPPE", COL_ACCENT)
	var le := LineEdit.new()
	le.text = name
	le.max_length = 28
	le.custom_minimum_size = Vector2(0, 58)
	le.add_theme_font_size_override("font_size", 22)
	le.text_changed.connect(func(t): _unit_pick = t)
	sec["body"].add_child(le)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	sec["body"].add_child(grid)
	for n in Career.UNIT_NAMES:
		var b := _small(grid, n, func(): show_time_jump(n))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 50)
	# Seit 3.12.0: Wappen der Truppe
	var meta := Meta.load_meta()
	var cs: Dictionary = ui._section(root, "WAPPEN · " + Crests.crest_name(meta.crest).to_upper(), COL_ACCENT)
	cs["body"].add_child(_crest_grid(meta, func(): show_time_jump(_unit_pick)))
	_spacer(root)
	_button(root, "Weiter", true, func():
		if _unit_pick.strip_edges() == "":
			_unit_pick = Career.UNIT_NAMES[0]
		show_path_choice())


func show_path_choice() -> void:
	var root: VBoxContainer = ui._menu_page(40, 2)
	_page_title(root, "AKT 2: DEIN WEG")
	root.add_child(_text("Vargas Spur führt nach Ostara und Valdris. Euer Landungsschiff wartet am Raumhafen. Hangar, Truppe, Lager und Deck kommen mit. Die Wahl gilt für den ganzen Akt."))
	for k in Act2.PATH_ORDER:
		var d: Dictionary = Act2.PATHS[k]
		var sec: Dictionary = ui._section(root, String(d["name"]).to_upper(), COL_INFO)
		sec["body"].add_child(_text(d["text"]))
		var ef := _label(d["effect"], 17)
		ef.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ef.add_theme_color_override("font_color", COL_ACCENT)
		sec["body"].add_child(ef)
		_button(sec["body"], d["name"], k == "rebel", func():
			career.start_act2(k, _unit_pick)
			RunLog.line("== AKT 2: %s · Truppe „%s“ ==" % [d["name"], career.unit_name])
			var lines: Array = [Act2.world(0)["text"], "Erster Auftrag: %s." % career.rows[0][0]["title"],
				"Brakk ist irgendwo da draußen. In Elite-Kämpfen führt er die Gegner an und flieht, wenn sein Mech unter halbe Stärke fällt."]
			# Seit 3.12.0: Ehrenknoten „Verstärkung zu Akt II“
			if career.flags.has("act2_reinforce"):
				lines.append(String(career.flags["act2_reinforce"]))
			_info_page("AKT 2 · OSTARA", lines, func(): show_path()))
	_spacer(root)
	_button(root, "Später entscheiden (Hauptmenü)", false, func(): ui._show_title())


# =====================================================================
# Fenster vom Pfad-Bildschirm
# =====================================================================

## Seit 1.1.0: dasselbe Detailfenster wie im Gefecht (Zonen, Bauteile, Waffen, Bewegung)
func show_mech(index: int) -> void:
	var m := Mech.from_state(career.hangar[index])
	var pi := career.pilot_of(index)
	if pi >= 0:
		var p: Dictionary = career.pilots[pi]
		m.gunnery = p["gunnery"]
		m.piloting = p["piloting"]
		m.tactics = int(p.get("tactics", 0))
		m.injuries = p["injuries"]
	ui._show_details(m, int(career.cfg["psr_base"]), show_hangar)


func show_hangar() -> void:
	var vb: VBoxContainer = ui._open_overlay()
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	vb.add_child(head)
	# Seit 3.12.0: Wappen der Truppe im Hangar
	var cr := CrestDraw.new()
	cr.crest = Meta.load_meta().crest
	cr.custom_minimum_size = Vector2(40, 48)
	head.add_child(cr)
	var ht := _label("HANGAR · %d/%d Plätze" % [career.hangar.size(), career.hangar_slots], 26)
	ht.add_theme_color_override("font_color", COL_ACCENT)
	ht.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(ht)
	vb.add_child(_text("%d frei · Lanze %d/%d · ★ Kommando\nMechunterhalt %s in %d Stationen" % [career.hangar_slots - career.hangar.size(), career.lance().size(), Career.MAX_LANCE, Career.money(career.fleet_cost()), career.rate_due_in()]))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(628, mini(860, 610 * career.hangar.size() + 10))
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	sc.add_child(list)
	sc.name = "HangarScroll"
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	for i in career.hangar.size():
		list.add_child(_hangar_card(i))
	sc.set_deferred("scroll_vertical", _hangar_y)
	sc.get_v_scroll_bar().value_changed.connect(func(y): _hangar_y = int(y))
	ui._ok_button(vb)


## Seit 3.12.0: Karte eines Mechs im Hangar: Bild, Zustand als Balken, Pilot, offene Arbeiten, Knöpfe
func _hangar_card(i: int) -> Control:
	var m := Mech.from_state(career.hangar[i])
	var pi := career.pilot_of(i)
	var ready := m.combat_ready()
	var busy := career.jobs.filter(func(j): return int(j["index"]) == i)
	var tot := career.repair_total(i, true)
	var in_lance := career.lance().has([pi, i])
	var panel := PanelContainer.new()
	panel.name = "HangarCard%d" % i
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("202119")
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(10)
	sb.border_color = COL_ACCENT if i == career.active else (Color("52b788") if in_lance else Color("3a4450"))
	sb.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", sb)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 6)
	panel.add_child(outer)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	outer.add_child(row)
	var img := FieldPanel.new(load(Defs.mech_image(m.id)), false)
	img.custom_minimum_size = Vector2(0, 282)
	if not ready:
		img.modulate = Color(0.6, 0.6, 0.6)
	outer.add_child(img)
	outer.move_child(img, 0)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 3)
	row.add_child(info)
	var name_l := _label("%s%s · %d t" % ["★ " if i == career.active else "", m.name, m.tonnage], 21)
	name_l.add_theme_color_override("font_color", COL_ACCENT if i == career.active else COL_TEXT)
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(name_l)
	info.add_child(_text("%s · %s" % ["Aktiv" if in_lance else "Eingelagert", Career.money(career.mech_cost(i))]))
	var status := "einsatzbereit" + (" · in der Lanze" if in_lance else "")
	var scol := Color("52b788")
	if not busy.is_empty():
		var left := 99
		for j in busy:
			left = mini(left, maxi(1, int(j["done"]) - career.encounters))
		status = "Auftrag läuft · fertig in %d %s" % [left, "Begegnung" if left == 1 else "Begegnungen"]
		scol = COL_INFO
	elif not ready:
		status = "nicht einsatzbereit"
		scol = COL_WARN
	var st_l := _label(status, 16)
	st_l.add_theme_color_override("font_color", scol)
	info.add_child(st_l)
	var arm := [0, 0]
	var stc := [0, 0]
	for z in Defs.ZONES:
		var zd: Dictionary = m.zones[z]
		arm[0] += int(zd["armor"]) + int(zd["rear"])
		arm[1] += int(zd["armor_max"]) + int(zd["rear_max"])
		stc[0] += 0 if zd["destroyed"] else int(zd["structure"])
		stc[1] += int(zd["structure_max"])
	info.add_child(_stat_bar("Panzerung", arm[0], arm[1], Color("7fd1ff")))
	info.add_child(_stat_bar("Struktur", stc[0], stc[1], Color("f0a35e")))
	var pl := "Pilot: –"
	if pi >= 0:
		var p: Dictionary = career.pilots[pi]
		pl = "Pilot: %s · S %d · St %d · Moral %s" % [p["name"], p["gunnery"], p["piloting"], Career.morale_name(Career.morale_of(p))]
		if not career.pilot_ready(pi):
			pl += " · ⚠ " + career.pilot_block(pi)
	var pl_l := _label(pl, 16)
	pl_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pl_l.add_theme_color_override("font_color", COL_DIM)
	info.add_child(pl_l)
	if int(tot["count"]) > 0:
		var rl := _label("%d Reparatur%s offen · alles unterwegs %s" % [tot["count"], "" if int(tot["count"]) == 1 else "en", Career.money(tot["all"])], 16)
		rl.add_theme_color_override("font_color", COL_ACCENT)
		rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(rl)
	var btns := GridContainer.new()
	btns.columns = 4
	btns.add_theme_constant_override("h_separation", 6)
	outer.add_child(btns)
	_small(btns, "Details", func(): show_mech(i))
	var rb := _small(btns, "Reparieren" + (" · %d" % int(tot["count"]) if int(tot["count"]) > 0 else ""), func():
		# Seit 3.7.0: vor dem ersten Kampf gesperrt
		if career.prologue_lock():
			ui._show_info("Reparieren", Career.PROLOGUE_MSG)
			return
		ui._close_overlay()
		_remember_map()
		_repair_zone = ""
		show_repair(i, true, _back_to_hangar))
	if career.prologue_lock():
		rb.modulate = Color(1, 1, 1, 0.45)
	_small(btns, "Umbau", func():
		ui._close_overlay()
		_remember_map()
		_repair_zone = ""
		show_refit(i, true, _back_to_hangar)).name = "Refit%d" % i
	_small(btns, "Pilot …", func(): _pick_pilot(i))
	if i != career.active:
		var manage := GridContainer.new()
		manage.columns = 2
		manage.add_theme_constant_override("h_separation", 6)
		outer.add_child(manage)
		_small(manage, "Verkaufen · %s" % Career.money(career.mech_value(i)), func(): _confirm_disposal(i, false))
		_small(manage, "Zerlegen …", func(): _confirm_disposal(i, true))
		if career.can_recruit(i):
			_recruit_button(outer, i, _back_to_hangar)
	elif career.hangar.size() > 1:
		outer.add_child(_text("Für Verkauf oder Zerlegung zuerst über „Pilot …“ in einen anderen Mech wechseln."))
	return panel


func _confirm_disposal(i: int, dismantle: bool) -> void:
	var blocked := career.disposal_block(i)
	if blocked != "":
		ui._show_info("Hangar", blocked)
		return
	var vb: VBoxContainer = ui._open_overlay()
	var action := "Zerlegen" if dismantle else "Verkaufen"
	_title(vb, "MECH " + action.to_upper())
	var name: String = Defs.MECHS[career.hangar[i]["id"]]["name"]
	var lines: Array = ["%s wird endgültig aus dem Hangar entfernt." % name]
	var pi := career.pilot_of(i)
	if pi > 0:
		lines.append("%s bleibt in der Truppe und wird frei." % career.pilots[pi]["name"])
	if career._job_busy(i):
		lines.append("Laufende Arbeiten an diesem Mech verfallen ohne Erstattung.")
	if dismantle:
		var items := career.dismantle_preview(i)
		lines.append("Kein Geld. Du behältst die folgenden Teile.")
		lines.append("%d Panzerung · %d Struktur · %d Ersatzteile" % [items.armor, items.structure, items.spares])
		for id in items.parts:
			var icon := Rich.weapon(id) + " " if Rich.WEAPON_ICON.has(id) else ""
			lines.append("%d × %s%s" % [items.parts[id], icon, Defs.COMPONENTS[id]["name"]])
		for kind in items.ammo:
			lines.append(Career.ammo_amount_text(kind, items.ammo[kind]))
		var used: float = career.storage_used() + items.tons
		lines.append("Lager danach · %s von %s t" % [Career._tons(used), Career._tons(career.storage_tons)])
		if used > career.storage_tons + 0.001:
			lines.append("Lager überladen. Alle Teile bleiben erhalten. Für weitere Beute mit Gewicht musst du Platz schaffen.")
	else:
		lines.append("Du erhältst %s. Eingebaute Ausrüstung und Munition werden mitverkauft." % Career.money(career.mech_value(i)))
	# Waffennamen neben dem Symbol erhalten, auch bei langer Ausrüstungsliste.
	var summary := _text("")
	summary.text = "\n".join(lines)
	if lines.size() > 18:
		summary.fit_content = false
		summary.scroll_active = true
		summary.custom_minimum_size = Vector2(620, 560)
	vb.add_child(summary)
	var go := _button(vb, action + " bestätigen", false, func():
		_msg = career.dismantle_mech(i) if dismantle else career.sell_mech(i)
		_back_to_hangar())
	ui._style_button(go, Color("3a2a2a"), COL_WARN, 2)
	_small(vb, "Abbrechen", show_hangar)


func _recruit_button(parent: Control, hi: int, back: Callable) -> void:
	var green: Array = ["Grünschnabel", 6, 7] if career.act == 3 else Career.PILOT["green"]
	var recruit_btn := _small(parent, "Grünschnabel einsetzen · S %d / St %d · %s je %s" %
			[green[1], green[2], Career.money(career.pilot_wage()), career.pay_period()], func():
		var name: String = Defs.MECHS[career.hangar[hi]["id"]]["name"]
		var note := "Ein Rekrut aus deiner Truppe übernimmt den %s ohne Anwerbegebühr. Schütze %d, Steuern %d. Sold je %s %s." % [
			name, green[1], green[2], career.pay_period(), Career.money(career.pilot_wage())]
		if career.pilot_of(hi) > 0:
			note += " Der bisherige Pilot bleibt in der Kaserne."
		if career.lance().size() >= Career.MAX_LANCE:
			note += " Die Lanze ist voll. Für den Einsatz muss ein anderer Mech im Hangar bleiben."
		_confirm("REKRUT AUS DER TRUPPE", note, "Einsetzen", func():
			_msg = career.recruit(hi)
			back.call()))
	recruit_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui._style_button(recruit_btn, Color("34331d"), COL_ACCENT, 2)


func _remember_map() -> void:
	if not _at_dealer and is_instance_valid(_path_scroll) and _path_scroll.is_inside_tree():
		_path_y = _path_scroll.scroll_vertical


func _back_to_hangar() -> void:
	if _at_dealer:
		_show_dealer()
	else:
		_remember_map()
		show_path()
	show_hangar()


## Balken mit Beschriftung „Panzerung 120/152“
func _stat_bar(what: String, v: int, mx: int, col: Color) -> Control:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	var l := _label("%s %d/%d" % [what, v, mx], 15)
	l.custom_minimum_size = Vector2(170, 0)
	l.add_theme_color_override("font_color", COL_DIM)
	box.add_child(l)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = maxi(1, mx)
	bar.value = v
	bar.custom_minimum_size = Vector2(0, 14)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("0f1318")
	bg.set_corner_radius_all(4)
	var fg := StyleBoxFlat.new()
	var f := float(v) / maxf(1.0, mx)
	fg.bg_color = col if f > 0.5 else (Color("ffb63f") if f > 0.25 else COL_WARN)
	fg.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	box.add_child(bar)
	return box


## Pilot für einen Mech wählen; back: wohin danach (Standard: Pfad mit Meldung)
func _pick_pilot(hi: int, back := Callable()) -> void:
	var vb: VBoxContainer = ui._open_overlay()
	_title(vb, "PILOT FÜR %s" % Defs.MECHS[career.hangar[hi]["id"]]["short"].to_upper())
	if career.can_recruit(hi):
		_recruit_button(vb, hi, back if back.is_valid() else _back_to_hangar)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(628, mini(740, 96 * career.pilots.size()))
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var crew := VBoxContainer.new()
	crew.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(crew)
	for pi in career.pilots.size():
		var p: Dictionary = career.pilots[pi]
		var cur := career.pilot_mech(pi)
		var now := " · fährt %s" % Defs.MECHS[career.hangar[cur]["id"]]["short"] if cur >= 0 else " · ohne Mech"
		var blk := career.pilot_block(pi)
		var b := _small(crew, "%s%s (S %d · St %d · T %d · Verl. %d/6)%s\n%s · Moral %s%s" % ["★ " if pi == 0 else "", p["name"], p["gunnery"],
			p["piloting"], int(p.get("tactics", 0)), p["injuries"], now, Career.traits_text(career.traits_of(p), false),
			Career.morale_name(Career.morale_of(p)), " · ⚠ " + blk if blk != "" else ""], func():
			_msg = career.assign_pilot(pi, hi)
			ui._close_overlay()
			if back.is_valid():
				back.call()
				return
			_back_to_hangar())
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.icon = _portrait(p)
		b.add_theme_constant_override("icon_max_width", 66)
		b.custom_minimum_size.y = 82
		b.disabled = cur == hi
	var holder := career.pilot_of(hi)
	if holder > 0:
		_small(vb, "Niemand (%s steigt aus)" % career.pilots[holder]["name"], func():
			_msg = career.assign_pilot(holder, -1)
			ui._close_overlay()
			if back.is_valid():
				back.call()
			else:
				_back_to_hangar())
	_button(vb, "Zurück", false, func():
		if back.is_valid():
			ui._close_overlay()
			back.call()
		else:
			show_hangar())


func show_storage() -> void:
	var lines: Array = ["Frei %s t" % Career._tons(career.storage_free()), "Materialguthaben " + Career.money(career.material_credit()), "Belegt %s von %s t · Ersatzteile %d (wiegen nichts)" % [Career._tons(career.storage_used()), Career._tons(career.storage_tons), career.spares], ""]
	if career.storage_used() > career.storage_tons + 0.001:
		lines.append("Überladen · Für neue Beute zuerst Material verbrauchen oder verkaufen.")
	var categories := [[], [], [], [], []]
	for t in Career.AMMO_TYPES:
		if int(career.ammo.get(t, 0)) > 0:
			categories[1].append(Career.ammo_amount_text(t, career.ammo[t]))
	if career.armor_scrap_total() > 0:
		categories[3].append("Panzerungsschrott · %d Punkte · %s t" % [career.armor_scrap_total(), Career._tons(float(career.armor_scrap_total()) / Career.ARMOR_PER_TON)])
	if career.structure_scrap > 0:
		categories[3].append("Strukturteile · %d Punkte · %s t" % [career.structure_scrap, Career._tons(float(career.structure_scrap) / Career.STRUCTURE_PER_TON)])
	for group in career.stock_groups():
		var it: Dictionary = career.storage[group.index]
		var details := Arsenal.stats(it.id) if Arsenal.BONUSES.has(it.id) else Career._tons(Career.stored_tons(it)) + " t"
		categories[group.category].append("%s × %d · je %s · %s" % [group.label, group.count, details, Career.money(Career.item_value(it))])
	if career.spares > 0:
		categories[4].append("Ersatzteile × %d · ohne Gewicht" % career.spares)
	for cat in categories.size():
		lines.append(Career.CATEGORIES[cat].to_upper())
		categories[cat].sort_custom(func(x, y): return x.naturalnocasecmp_to(y) < 0)
		if categories[cat].is_empty():
			lines.append("Leer")
		for entry in categories[cat]:
			lines.append("• " + entry)
	lines.append("")
	if not career.jobs.is_empty():
		lines.append("")
		lines.append("Laufende Aufträge:")
		for j in career.jobs_text():
			lines.append("• " + j)
	lines.append("")
	lines.append("Lagervorräte verkaufst du im Handel. Über den Hangar kannst du Mechs verkaufen, zerlegen oder mit Teilen aus dem Lager umbauen.")
	ui._show_text("LAGER", lines, false, true)


func show_deck(_x: bool) -> void:
	var lines: Array = []
	var ids: Array = career.deck.duplicate()
	ids.sort()
	for id in ids:
		lines.append_array(Cards.text(id, int(career.pilots[0].get("tactics", 0))).split("\n"))
		lines.append("")
	ui._show_text("DECK (%d Karten)" % career.deck.size(), lines, false)


## Seit 3.4.0: Bestätigung vor teuren oder endgültigen Aktionen (H3)
const CONFIRM_COST := 30000


func _weapon_text(text: String) -> Label:
	var l := _label(text, 18)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", COL_TEXT)
	return l


func _confirm(title: String, text: String, ok_text: String, cb: Callable, literal := false) -> void:
	var vb: VBoxContainer = ui._open_overlay()
	_title(vb, title)
	vb.add_child(_weapon_text(text) if literal else _text(text))
	var go := _small(vb, ok_text, func():
		ui._close_overlay()
		cb.call())
	go.custom_minimum_size = Vector2(0, 62)
	ui._style_button(go, Color("3a2a2a"), COL_WARN, 2)
	ui._ok_button(vb, "Abbrechen")


## Teure Reparatur erst nach Rückfrage
func _confirm_cost(cost: int, what: String, cb: Callable) -> void:
	if cost < CONFIRM_COST and cost * 2 < career.credits:
		cb.call()
		return
	_confirm("REPARATUR", "%s für %s? Danach bleiben %s." % [what, Career.money(cost), Career.money(career.credits - cost)], "Ja, für %s" % Career.money(cost), cb)


func show_payment() -> void:
	var vb: VBoxContainer = ui._open_overlay()
	_title(vb, "SONDERTILGUNG")
	vb.add_child(_text("Restschuld %s, du hast %s. Tilgen senkt die Zinsen jeder folgenden Rate. Ab %s verschwindet „Gläubiger im Nacken“." %
		[Career.money(career.debt), Career.money(career.credits), Career.money(Career.CREDITOR_PAYMENT)]))
	for amount in [10000, 20000, 50000]:
		var b := _small(vb, "%s tilgen" % Career.money(amount), func():
			_msg = career.special_payment(amount)
			show_path())
		b.custom_minimum_size = Vector2(0, 58)
		b.disabled = career.credits < amount
	ui._ok_button(vb, "Abbrechen")


# =====================================================================
# Bausteine
# =====================================================================

func _info_page(title: String, lines: Array, then: Callable) -> void:
	var root: VBoxContainer = ui._menu_page(60)
	_page_title(root, title)
	var sc := _scroll(root)
	for l in lines:
		sc.add_child(_text(l))
	_button(root, "Weiter", true, then)


## Protokoll dieses Durchlaufs in den Download-Ordner (seit 1.4.2)
func _log_button(root: Control) -> void:
	if RunLog.path == "":
		return
	var p := RunLog.path
	_button(root, "Protokoll speichern (Download)", false, func(): ui._log_action(p, 0))


func _page_title(root: Control, text: String) -> void:
	RunLog.line("== %s ==" % text)
	var t := _label(text, 32)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", COL_ACCENT)
	root.add_child(t)


func _title(vb: Control, text: String) -> void:
	RunLog.line("== %s ==" % text)
	var t := _label(text, 24)
	t.add_theme_color_override("font_color", COL_ACCENT)
	vb.add_child(t)


func _money_line() -> Label:
	var l := _label("%s · Schulden %s · Rate in %d\nSchrott: Panzerung %d, Struktur %d · Ersatzteile %d" % [Career.money(career.credits),
		Career.money(career.debt), career.rate_due_in(), career.armor_scrap_total(), career.structure_scrap, career.spares], 17)
	if career.act == 3:
		l.text = "%s · Vertragskosten %s · %d Ersatzteile" % [Career.money(career.credits), Career.money(HomeBase.upkeep(career) + career.wages()), career.spares]
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", COL_DIM)
	return l


func _msg_line(root: Control) -> void:
	if _msg == "":
		return
	RunLog.line("✉ " + _msg)
	var l := _label(_msg, 17)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", COL_INFO)
	root.add_child(l)
	_msg = ""


func _remember_scroll(body: Control, context: String) -> void:
	var scroll := body.get_parent() as ScrollContainer
	var key := "%d/%d/%s/%s" % [career.rng.seed, career.act, career.position, context]
	scroll.set_deferred("scroll_vertical", int(_scroll_positions.get(key, 0)))
	scroll.get_v_scroll_bar().value_changed.connect(func(y): _scroll_positions[key] = int(y))


func _scroll(root: Control) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(sc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	sc.add_child(vb)
	return vb


func _spacer(root: Control, h := 0) -> void:
	var s := Control.new()
	if h > 0:
		s.custom_minimum_size = Vector2(0, h)
	else:
		s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(s)


func _label(text: String, size: int) -> Label:
	return ui._label(text, size)


## Fließtext, seit 1.1.0 formatiert: Fachbegriffe, Waffen- und Umgebungssymbole antippbar
func _text(text: String) -> RichTextLabel:
	if text.strip_edges() != "":
		RunLog.line("  " + text.replace("\n", "\n  "))
	var l: RichTextLabel = ui._rich(text, 17)
	l.add_theme_color_override("default_color", COL_TEXT)
	return l


## Kompakte Aktion (seit 1.4.2): Symbol und Kurztext, daneben „i“ mit der ausführlichen Beschreibung.
## icon: Datei in assets/icons ohne Endung oder "mech:<id>" für das Mechbild; info "" = kein „i“-Knopf
func _act(parent: Control, icon: String, text: String, cb: Callable, info := "", info_title := "", disabled := false) -> Button:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(row)
	var b := _small(row, text, cb)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(0, 54)
	b.disabled = disabled
	var tex := _icon(icon)
	if tex != null:
		b.icon = tex
		b.add_theme_constant_override("icon_max_width", 32)
		b.add_theme_constant_override("h_separation", 10)
	if info != "":
		var title := info_title if info_title != "" else text
		var ib := _small(row, "i", func(): ui._show_tip(title, info))
		ib.custom_minimum_size = Vector2(54, 54)
		ib.add_theme_font_size_override("font_size", 22)
		ib.tooltip_text = "Info: " + title
		ui._style_button(ib, Color("1f3346"), COL_INFO, 2)
	return b


## „i“-Knopf im Kopf eines Abschnitts für die lange Erklärung
func _sec_info(sec: Dictionary, title: String, info: String) -> void:
	var head: Control = sec["name"].get_parent()
	var ib := _small(head, "i", func(): ui._show_tip(title, info))
	ib.custom_minimum_size = Vector2(44, 34)
	ib.add_theme_font_size_override("font_size", 18)
	ib.tooltip_text = "Info: " + title
	ui._style_button(ib, Color("1f3346"), COL_INFO, 2)


func _icon(icon: String) -> Texture2D:
	if icon == "":
		return null
	if icon.begins_with("mech:"):
		var id := icon.substr(5)
		return load(Defs.mech_image(id)) if Defs.MECHS.has(id) else null
	var path := Rich.ICON_DIR + icon + ".svg"
	return load(path) if ResourceLoader.exists(path) else null


func _button(parent: Control, text: String, primary: bool, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 72)
	b.add_theme_font_size_override("font_size", 22)
	if primary:
		ui._style_button(b, Color("2d6a4f"), Color("52b788"), 2)
	else:
		ui._style_button(b, Color("403f30"), Color("756947"), 2)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _small(parent: Control, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 50)
	b.add_theme_font_size_override("font_size", 17)
	ui._style_button(b, Color("29291f"), Color("82734b"), 2)
	b.pressed.connect(cb)
	if parent is GridContainer:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(b)
	return b


# =====================================================================
# Umbau (Werkstatt, seit 1.0.0)
# =====================================================================

func _refit_panel(parent: VBoxContainer) -> void:
	var sec: Dictionary = ui._section(parent, "UMBAU NACH BRETTSPIELREGELN", COL_INFO)
	var body: VBoxContainer = sec["body"]
	body.add_child(_text("Waffen, Beile, Wärmetauscher, Sprungdüsen und Munitionsfächer ein- und ausbauen, Panzerung verteilen. Beile gibt es im Handel und bei der Bergung. Grenzen: Tonnage, Kritplätze je Zone, höchstens doppelte Struktur als Panzerung (Kopf 9). Reaktor, Gyroskop und Bewegung bleiben. Ein- und Ausbau kosten nichts; bezahlt werden nur neu gekaufte Teile. Eingebaut wird, was im Lager liegt (Bergung!), dazu neue Wärmetauscher und Munitionsfächer."))
	for i in career.hangar.size():
		var m := Mech.from_state(career.hangar[i])
		var b := _small(body, "%s%s\n%s" % ["★ " if i == career.active else "", m.name, Career.refit_summary(m)], func():
			_repair_zone = ""
			show_refit(i))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 60)


## Seit 3.12.0: field = unterwegs, back = wohin „Zurück“ führt (Standard: Werkstatt)
var _lab: MechLab


func _bench() -> Career:
	return _lab.draft if _lab != null else career


func _lab_bar(parent: Control, index: int) -> void:
	if _lab == null:
		var start := _button(parent, "MechLab · Umbau planen", true, func():
			_lab = MechLab.new(career, index, _refit_field)
			_msg = "Entwurf aktiv. Änderungen erst nach Freigabe."
			_show_refit(index))
		start.name = "StartLab"
		start.disabled = career._job_busy(index) or career.prologue_lock() or not career.pending_fight.is_empty()
		return
	var nav := HBoxContainer.new()
	parent.add_child(nav)
	var undo := _small(nav, "↶ Schritt", func():
		_lab.undo()
		_msg = "Letzte Änderung zurückgenommen."
		_show_refit(index))
	undo.name = "UndoLab"
	undo.disabled = _lab.actions.is_empty()
	var review := _small(nav, "Prüfen · %d" % _lab.actions.size(), func(): _lab_summary(index))
	review.name = "ReviewLab"
	ui._style_button(review, Color("2d6a4f"), Color("52b788"), 2)
	var discard := _small(nav, "Verwerfen", func():
		var leave := func():
			_lab = null
			_msg = "Entwurf verworfen."
			_show_refit(index)
		if _lab.actions.is_empty():
			leave.call()
		else:
			_confirm("ENTWURF VERWERFEN", "Gespeicherte Baupläne bleiben erhalten.", "Verwerfen", leave))
	for b in [undo, review, discard]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _lab_summary(index: int) -> void:
	var root: VBoxContainer = ui._menu_page(28)
	_page_title(root, "MECHLAB · FREIGABE")
	var planned := _lab.draft
	var before := Mech.from_state(career.hangar[index])
	var after := Mech.from_state(planned.hangar[index])
	var cost := career.credits - planned.credits
	var why := _lab.problem()
	var body := _scroll(root)
	body.add_child(_text(after.name + " · " + Career.refit_summary(after)))
	var stats: Dictionary = ui._section(body, "DREI FRONTSALVEN", COL_INFO)
	stats.body.add_child(_text("Jeweils Ist → Entwurf. Maximaler Gesamtschaden, Resthitze nach Kühlung und verbrauchte Schüsse. Ohne Bewegung, Zonenboni und Trefferwürfe."))
	var table := GridContainer.new()
	table.columns = 4
	stats.body.add_child(table)
	for title in ["Felder", "Schaden", "Hitze", "Schuss"]:
		var l := _label(title, 16)
		l.add_theme_color_override("font_color", COL_INFO)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		table.add_child(l)
	for distance in [3, 6, 12]:
		var old := MechLab.salvo(before, distance)
		var new := MechLab.salvo(after, distance)
		for key in ["", "damage", "heat", "shots"]:
			var l := _label(str(distance) if key == "" else "%d→%d" % [old[key], new[key]], 17)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			table.add_child(l)
	var costs: Dictionary = ui._section(body, "BESTAND NACH FREIGABE", COL_INFO)
	costs.body.add_child(_text("Kosten %s · Rest %s\nLager %s / %s t · %d Ersatzteile\nPanzerungsschrott %d · Struktur %d" % [
		Career.money(cost), Career.money(planned.credits), Career._tons(planned.storage_used()), Career._tons(career.storage_tons),
		planned.spares, planned.armor_scrap_total(), planned.structure_scrap]))
	var free := []
	for z in Defs.ZONES:
		free.append("%s %d" % [z, Career.zone_slots_free(after, z)])
	costs.body.add_child(_text("Freie Kritplätze · " + " · ".join(free)))
	if planned.reload_preview(index)[1] > 0:
		costs.body.add_child(_text("Fächer sind nicht voll. Im Entwurf bei Bedarf nachladen."))
	if after.condition() < 1.0:
		costs.body.add_child(_text("Schäden bleiben bestehen. Neue Panzerungsplätze in der Reparatur auffüllen."))
	var plans: Dictionary = ui._section(body, "BAUPLÄNE · " + after.model_code(), COL_INFO)
	plans.body.add_child(_text("Baupläne speichern die Bestückung und Panzerungsgrenzen für dieses Modell in der Karriere. Laden ändert nur den Entwurf."))
	for slot in range(1, 4):
		var line := HBoxContainer.new()
		plans.body.add_child(line)
		var existing: bool = career.blueprints.get(after.id, {}).has(slot)
		var store := _small(line, "%d · %s" % [slot, "Ersetzen" if existing else "Speichern"], func():
			var write := func():
				_lab.store(slot)
				_msg = "Bauplan %d gespeichert." % slot
				_lab_summary(index)
			if existing:
				_confirm("BAUPLAN ERSETZEN", "Bauplan %d für %s überschreiben?" % [slot, after.name], "Ersetzen", write)
			else:
				write.call())
		store.name = "SavePlan%d" % slot
		store.disabled = why != ""
		store.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var recall := _small(line, "Laden", func():
			var issue := _lab.load_plan(slot)
			if issue != "":
				ui._show_info("Bauplan %d" % slot, issue)
				return
			_msg = "Bauplan %d im Entwurf. Kosten und Ladung prüfen." % slot
			_lab_summary(index))
		recall.disabled = not existing
		recall.name = "LoadPlan%d" % slot
		recall.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not _lab.actions.is_empty():
		var steps: Dictionary = ui._section(body, "ÄNDERUNGEN", COL_INFO)
		for action in _lab.actions:
			steps.body.add_child(_text("• " + action))
	_msg_line(root)
	if why != "":
		var warning := _text(why)
		warning.add_theme_color_override("font_color", COL_WARN)
		root.add_child(warning)
	var accept := _button(root, "Freigeben · " + Career.money(cost), true, func():
		var error := _lab.commit()
		if error != "":
			ui._show_info("MechLab", error)
			return
		_lab = null
		_msg = "Umbau abgeschlossen."
		_show_refit(index))
	accept.name = "ApplyLab"
	accept.disabled = why != "" or _lab.actions.is_empty()
	_small(root, "‹ Entwurf bearbeiten", func(): _show_refit(index))


var _refit_field := false
var _refit_back := Callable()


func show_refit(index: int, field := false, back := Callable()) -> void:
	_lab = null
	_refit_field = field
	_refit_back = back
	_show_refit(index)


func _swap_stock(index: int) -> void:
	var shop := _bench()
	var root: VBoxContainer = ui._menu_page(28)
	_page_title(root, "WAFFENTAUSCH")
	var m := Mech.from_state(shop.hangar[index])
	root.add_child(_text(m.name + "\n" + Arsenal.profile(m)))
	root.add_child(_text("Waffe aus dem Lager wählen. Die alte Waffe geht direkt ins Lager. Die Vorschau zeigt eine stehende Frontsalve ohne Wetter und Karten."))
	var sc := _scroll(root)
	var stock := Arsenal.stock(shop)
	if stock.is_empty():
		sc.add_child(_text("Keine Waffen im Lager. Berge Waffen nach einem Sieg oder baue sie aus anderen Mechs aus. Sterne markieren seltene Varianten."))
	for i in stock:
		var item: Dictionary = shop.storage[i]
		var extra := Arsenal.bonus(item.id)
		var b := _small(sc, "%s\n%s" % [Career.item_text(item), Arsenal.stats(item.id)], func():
			_swap_select(index, i))
		b.custom_minimum_size.y = 74
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if extra != "":
			ui._style_button(b, Color("443320"), COL_ACCENT, 2)
	_small(root, "‹ Umbau", func(): _show_refit(index))


func _swap_select(index: int, stock_index: int) -> void:
	var shop := _bench()
	var root: VBoxContainer = ui._menu_page(28)
	_page_title(root, "WELCHE WAFFE ERSETZEN?")
	var item: Dictionary = shop.storage[stock_index]
	root.add_child(_weapon_text("Einbauen · " + Career.item_text(item) + "\n" + Arsenal.stats(item.id)))
	var sc := _scroll(root)
	var m := Mech.from_state(shop.hangar[index])
	for w in m.weapons():
		var slot := int(w.key.get_slice(":", 1))
		var plan := Arsenal.preview(shop, index, w.zone, slot, stock_index)
		var label := "%s%s · %s\n%s" % [Defs.ZONE_NAMES[w.zone], " (Heck)" if w.rear else "",
			Defs.COMPONENTS[w.id].name, Arsenal.stats(w.id) if plan.why == "" else plan.why]
		var b := _small(sc, label, func():
			_confirm("TAUSCH PRÜFEN", plan.text, "Tausch planen" if _lab != null else "Kostenlos tauschen", func():
				_msg = Arsenal.exchange(shop, index, w.zone, slot, stock_index)
				_repair_zone = w.zone
				_show_refit(index), true))
		b.disabled = plan.why != ""
		b.custom_minimum_size.y = 76
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_small(root, "‹ Waffenlager", func(): _swap_stock(index))


func _show_refit(index: int) -> void:
	var shop := _bench()
	var field := _refit_field
	var root: VBoxContainer = ui._menu_page(34)
	if _lab != null:
		_lab.record(_msg)
	_page_title(root, "MECHLAB · ENTWURF" if _lab != null else ("UMBAU UNTERWEGS" if field else "UMBAU"))
	var m := Mech.from_state(shop.hangar[index])
	root.add_child(_text("%s · %s" % [m.name, Career.refit_summary(m)]))
	if field and _lab == null:
		var fl := _text("Unterwegs kannst du Lagerteile einbauen und leere Munitionsfächer kaufen. Nachladen verbraucht Munition aus dem Vorrat.")
		fl.add_theme_color_override("font_color", COL_DIM)
		root.add_child(fl)
	if _lab == null:
		root.add_child(_money_line())
	else:
		root.add_child(_text("Kosten %s · Lager %s/%s t · Baupläne unter Prüfen" % [
			Career.money(career.credits - shop.credits), Career._tons(shop.storage_used()), Career._tons(career.storage_tons)]))
	if _repair_zone == "" or not Defs.ZONES.has(_repair_zone):
		_repair_zone = "RA"
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	root.add_child(row)
	var mv := MechView.new()
	mv.mech = m
	mv.show_slots = true
	mv.name = "RefitSlots"
	mv.highlight = [_repair_zone]
	mv.custom_minimum_size = Vector2(300, 210)
	mv.zone_tapped.connect(func(z):
		_repair_zone = z
		_show_refit(index))
	row.add_child(mv)
	var z := _repair_zone
	var zd: Dictionary = m.zones[z]
	var slots := Career.zone_slots_free(m, z)
	var total: int = Career.SLOTS[z]
	var legend := VBoxContainer.new()
	legend.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	legend.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(legend)
	var tip := _label("FREIE KRITPLÄTZE", 16)
	tip.add_theme_color_override("font_color", COL_INFO)
	legend.add_child(tip)
	legend.add_child(_label(Defs.ZONE_NAMES[z], 21))
	var count := _label("Zone zerstört" if zd.destroyed else "%d von %d frei" % [slots, total], 20)
	count.name = "FreeSlots"
	count.add_theme_color_override("font_color", Color("74dfc9") if slots > 0 else COL_WARN)
	legend.add_child(count)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 3)
	legend.add_child(bar)
	for i in total:
		var cell := ColorRect.new()
		cell.custom_minimum_size.y = 14
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.color = Color("64cfb8") if i < slots else Color("554d41")
		bar.add_child(cell)
	var cap := Career.zone_armor_cap(m, z)
	legend.add_child(_text("Panzerung %d/%d\nZone zum Wechseln antippen." % [int(zd.armor_max) + int(zd.rear_max), cap]))
	var sc := _scroll(root)
	_remember_scroll(sc, "Umbau%d%s" % [index, z])
	if _lab == null:
		_lab_bar(sc, index)
	var swap := _button(sc, "Waffentausch · %d Varianten im Lager" % Arsenal.stock(shop).size(), true, func(): _swap_stock(index))
	swap.name = "SwapWeapons"
	sc.add_child(_text(Arsenal.profile(m)))
	# Panzerung verteilen
	var sec: Dictionary = ui._section(sc, "PANZERUNG", COL_INFO)
	var rows: Array = [false]
	if z in Defs.REAR_ZONES:
		rows.append(true)
	for rear in rows:
		var ar := HBoxContainer.new()
		ar.add_theme_constant_override("separation", 6)
		sec["body"].add_child(ar)
		var l := _text("%s: %d/%d" % ["Heck" if rear else "Vorn", zd["rear" if rear else "armor"], zd["rear_max" if rear else "armor_max"]])
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ar.add_child(l)
		for d in [-4, -1, 1, 4]:
			var bb := _small(ar, "%+d" % d, func():
				_msg = shop.refit_armor(index, z, rear, d)
				_show_refit(index))
			bb.custom_minimum_size = Vector2(64, 44)
	# Bauteile der Zone
	var sec2: Dictionary = ui._section(sc, "BAUTEILE", COL_INFO)
	sec2.name.text = "1 Kritplatz frei" if slots == 1 else "%d Kritplätze frei" % slots
	if zd.destroyed:
		sec2.name.text = "Zone zerstört"
	var comps: Array = zd["comps"]
	for ci in comps.size():
		var c: Dictionary = comps[ci]
		var cd: Dictionary = Defs.COMPONENTS[c["id"]]
		var movable := Career.refit_movable(c["id"])
		var t := "%s%s · %d %s%s" % [cd["name"], " (Heck)" if c.get("rear", false) else "", cd["slots"], "Platz" if int(cd["slots"]) == 1 else "Plätze",
			" · zerstört" if c["destroyed"] else ""]
		if cd.get("ammo", false):
			t = "Fach %s · %d/%d Schuss · 1 Platz" % [Defs.COMPONENTS[cd["for"]].short, c.shots, cd.shots]
			if c.destroyed:
				t += " · zerstört"
		if movable:
			var b := _small(sec2["body"], "Ausbauen: %s · %s t" % [t, Career._tons(Career.comp_tons(c["id"], m.tonnage))], func():
				_msg = shop.refit_remove(index, z, ci)
				_show_refit(index))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if cd.get("ammo", false) and not c.destroyed and not zd.destroyed and c.shots < cd.shots:
				var available := int(shop.ammo.get(Career.ammo_type(c.id), 0)) / Career.ammo_per_shot(c.id)
				var amount := mini(available, cd.shots - c.shots)
				var rb := _small(sec2.body, "↻ %d Schuss nachladen" % amount if amount else "Keine passende Munition im Vorrat", func():
					_msg = shop.reload(index, z, ci)
					_show_refit(index))
				rb.disabled = amount == 0
		else:
			sec2["body"].add_child(_text("• " + t + " (fest)"))
	# Einbauen
	var sec3: Dictionary = ui._section(sc, "EINBAUEN", COL_INFO)
	for o in shop.refit_options(index, z, field):
		var why: String = o["why"]
		var needed: int = Defs.COMPONENTS[o.id].slots
		var space := "1 Platz" if needed == 1 else "%d Plätze" % needed
		var b := _small(sec3["body"], "%s · %s · %s%s" % [o["text"], space, Career.money(o["cost"]) if int(o["cost"]) > 0 else "kostenlos", " · " + why if why != "" else ""], func():
			_msg = shop.refit_install(index, z, o, field)
			_show_refit(index))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.disabled = why != "" or shop.credits < int(o["cost"])
	_msg_line(root)
	if _lab != null:
		_lab_bar(root, index)
		return
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 6)
	root.add_child(nav)
	var back := _refit_back
	var rp := _button(nav, "Reparieren", false, func():
		show_repair(index, field, func(): show_refit(index, field, back)))
	rp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var n := shop.hangar.size()
	if n > 1:
		var nx := _small(nav, Defs.MECHS[shop.hangar[(index + 1) % n]["id"]]["short"] + " ›", func():
			_repair_zone = ""
			_show_refit((index + 1) % n))
		nx.custom_minimum_size = Vector2(130, 64)
	var bk := _button(nav, "Zurück" if back.is_valid() else "Zurück zur Werkstatt", true, func():
		if back.is_valid():
			back.call()
			return
		_workshop_tab = 2
		show_workshop())
	bk.name = "BackFromRefit"
	bk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
