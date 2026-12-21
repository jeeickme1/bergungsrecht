class_name RunLog
extends RefCounted
## Durchlauf-Protokoll (seit 1.4.2): schreibt jede Entscheidung und jeden Ablauf eines Durchlaufs
## (Karriere oder Scharmützel) als Textdatei nach user://logs. Gedachter Zweck: Testläufe exportieren
## und weitergeben. Kein UI-Code: Die Oberfläche meldet Knöpfe, Bildschirme und Meldungen hierher.

const DIR := "user://logs"
## So viele Protokolle bleiben liegen, ältere werden gelöscht
const KEEP := 15

## Mitschreiben an (Einstellung); aus = keine Dateien
static var enabled := true
## Datei des laufenden Durchlaufs ("" = keiner)
static var path := ""

static var _tags: RegEx


## Neues Protokoll beginnen. kind: "karriere" oder "scharmuetzel". Gibt den Pfad zurück ("" wenn aus).
static func start(kind: String, header := "") -> String:
	path = ""
	if not enabled:
		return ""
	DirAccess.make_dir_recursive_absolute(DIR)
	var d := Time.get_datetime_dict_from_system()
	var stamp := "%04d-%02d-%02d_%02d-%02d-%02d" % [d["year"], d["month"], d["day"], d["hour"], d["minute"], d["second"]]
	var p := "%s/%s_%s.txt" % [DIR, kind, stamp]
	var n := 2
	while FileAccess.file_exists(p):
		p = "%s/%s_%s_%d.txt" % [DIR, kind, stamp, n]
		n += 1
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_line("BERGUNGSRECHT %s · Protokoll %s · %s" % [ProjectSettings.get_setting("application/config/version", "?"),
		kind, stamp.replace("_", " ")])
	f.store_line("Gerät: %s %s · %s" % [OS.get_name(), OS.get_version(), OS.get_model_name()])
	if header != "":
		f.store_line(plain(header))
	f.store_line("Zeichen: ▶ = Knopf gedrückt · == = Bildschirm · ✉ = Meldung · │ = Kampfprotokoll")
	f.store_line("")
	f.close()
	path = p
	_prune()
	return p


## Ein gespeichertes Protokoll weiterschreiben (Karriere fortsetzen). Fehlt es, beginnt ein neues.
static func resume(p: String, kind: String, header := "") -> String:
	if enabled and p != "" and FileAccess.file_exists(p):
		path = p
		line("— fortgesetzt, Version %s —" % ProjectSettings.get_setting("application/config/version", "?"))
		return p
	return start(kind, header + "\n(Fortsetzung, das frühere Protokoll fehlt)")


static func stop() -> void:
	path = ""


## Eine Zeile (oder mehrere, durch \n getrennt) mit Uhrzeit anhängen
static func line(s: String) -> void:
	add_lines([s])


## Mehrere Zeilen in einem Zug anhängen; prefix steht vor jeder Zeile (z. B. fürs Kampfprotokoll)
static func add_lines(lines: Array, prefix := "") -> void:
	if path == "" or lines.is_empty():
		return
	var f := FileAccess.open(path, FileAccess.READ_WRITE)
	if f == null:
		return
	f.seek_end()
	var t := Time.get_time_dict_from_system()
	var stamp := "%02d:%02d:%02d " % [t["hour"], t["minute"], t["second"]]
	for s in lines:
		var parts := plain(str(s)).split("\n")
		for i in parts.size():
			f.store_line((stamp if i == 0 else "         ") + prefix + parts[i])
	f.close()


## Formatierung entfernen: BBCode-Tags, {env:id} wird zum Namen der Umgebung
static func plain(s: String) -> String:
	if _tags == null:
		_tags = RegEx.new()
		_tags.compile("\\[/?(b|i|u|s|color|url|img|font_size|center|right|left|code|hint|bgcolor|fgcolor|outline_color|outline_size|table|cell|indent|ul|ol|font|wave|shake)(=[^\\]]*)?\\]")
	var out := _tags.sub(s, "", true).replace("[lb]", "[").replace("[rb]", "]")
	for id in Defs.ENV:
		out = out.replace("{env:%s}" % id, "[%s]" % Defs.ENV[id]["name"])
	return out


## Alle Protokolle, neueste zuerst: [{path, name, size, time}]
static func list() -> Array:
	var out: Array = []
	var da := DirAccess.open(DIR)
	if da == null:
		return out
	for f in da.get_files():
		if not f.ends_with(".txt"):
			continue
		var p := DIR + "/" + f
		var fa := FileAccess.open(p, FileAccess.READ)
		var size := fa.get_length() if fa != null else 0
		out.append({"path": p, "name": f.get_basename(), "size": size, "time": FileAccess.get_modified_time(p)})
	out.sort_custom(func(a, b): return a["time"] > b["time"] or (a["time"] == b["time"] and a["name"] > b["name"]))
	return out


## Anzeigename: „Karriere · 10.12.2026 13:35:56“ aus karriere_2026-12-10_13-35-56
static func label(file_name: String) -> String:
	var parts := file_name.get_basename().split("_")
	if parts.size() < 3:
		return file_name
	var kinds := {"karriere": "Karriere", "scharmuetzel": "Scharmützel"}
	var d := parts[1].split("-")
	var out: String = kinds.get(parts[0], parts[0].capitalize())
	if d.size() == 3:
		out += " · %s.%s.%s %s" % [d[2], d[1], d[0], parts[2].replace("-", ":")]
	return out + (" (%s)" % parts[3] if parts.size() > 3 else "")


static func read(p: String) -> String:
	var f := FileAccess.open(p, FileAccess.READ)
	return f.get_as_text() if f != null else ""


## Ende eines Protokolls, höchstens max_chars Zeichen (Zwischenablage auf Android ist begrenzt)
static func tail(p: String, max_chars: int) -> String:
	var s := read(p)
	if s.length() <= max_chars:
		return s
	var cut := s.substr(s.length() - max_chars)
	var nl := cut.find("\n")
	var head := s.substr(0, s.find("\n") + 1)
	return head + "[… gekürzt: nur die letzten %d Zeichen …]\n" % max_chars + (cut.substr(nl + 1) if nl >= 0 else cut)


## Kopie in einen für andere Apps sichtbaren Ordner (Android: Download), gibt den Zielpfad zurück ("" = Fehler)
static func export_file(p: String, dest_dir := "") -> String:
	if dest_dir == "":
		dest_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		if dest_dir == "":
			dest_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	if dest_dir == "":
		return ""
	DirAccess.make_dir_recursive_absolute(dest_dir)
	var dest := "%s/%s" % [dest_dir, export_name(p)]
	return dest if write_to(p, dest) else ""


## Dateiname für den Export
static func export_name(p: String) -> String:
	return "bergungsrecht_%s.txt" % p.get_file().get_basename()


## Protokoll an einen frei gewählten Ort schreiben (seit 2.0.1; unter Android auch eine content://-Adresse
## aus dem Dateidialog des Systems)
static func write_to(p: String, dest: String) -> bool:
	var text := read(p)
	if text == "" or dest == "":
		return false
	var f := FileAccess.open(dest, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.close()
	return true


static func remove(p: String) -> void:
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(p)
	if p == path:
		path = ""


static func _prune() -> void:
	var all := list()
	for i in range(KEEP, all.size()):
		if all[i]["path"] != path:
			DirAccess.remove_absolute(all[i]["path"])
