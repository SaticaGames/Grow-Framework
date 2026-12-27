class_name ProgFoto
# Fotos fürs Tagebuch. Verkleinert und ohne Ortsangaben: Beim Neuschreiben fallen die weg.
#
# Im Browser öffnet die Webseite die Auswahl (Funktion growFoto in index.html), auf dem PC das
# Fenster vom Betriebssystem. Die Bilder liegen in user://foto und verlassen das Gerät nicht.
const ORDNER := "user://foto"
const GROSS := 900

static func geht() -> bool:
	if OS.has_feature("web"): return _seite() != null and _seite().growFoto != null
	return DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE) or OS.has_feature("pc")
static func _seite() -> JavaScriptObject: return JavaScriptBridge.get_interface("window") if OS.has_feature("web") else null

# Holt ein Foto und ruft fertig mit dem Dateinamen auf, oder mit "" bei Fehler.
static func hole(wo: Node, fertig: Callable) -> void:
	if OS.has_feature("web"):
		var s := _seite()
		s.growFotoDaten = ""
		s.growFoto()
		# Warten, bis die Seite das Bild liefert. Nach fünf Minuten aufgeben.
		for i in 1500:
			await wo.get_tree().create_timer(0.2).timeout
			var d := str(s.growFotoDaten)
			if d == "": continue
			s.growFotoDaten = ""
			fertig.call("" if d == "fehler" else lege_ab_jpg(Marshalls.base64_to_raw(d)))
			return
		return
	var f := FileDialog.new()
	f.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	f.access = FileDialog.ACCESS_FILESYSTEM
	f.use_native_dialog = true
	f.filters = PackedStringArray(["*.jpg,*.jpeg,*.png,*.webp ; Bilder"])
	wo.add_child(f)
	f.file_selected.connect(func(p):
		var b := Image.load_from_file(p)
		fertig.call(lege_ab(b) if b else "")
		f.queue_free())
	f.canceled.connect(func(): f.queue_free())
	f.popup_centered_ratio(0.8)

static func lege_ab_jpg(daten: PackedByteArray) -> String:
	var b := Image.new()
	return lege_ab(b) if b.load_jpg_from_buffer(daten) == OK else ""

static func lege_ab(b: Image) -> String:
	if b == null or b.is_empty(): return ""
	DirAccess.make_dir_recursive_absolute(ORDNER)
	var k := float(GROSS) / maxf(b.get_width(), b.get_height())
	if k < 1.0: b.resize(maxi(1, int(b.get_width() * k)), maxi(1, int(b.get_height() * k)), Image.INTERPOLATE_LANCZOS)
	var n := "%d_%d.jpg" % [int(Time.get_unix_time_from_system()), randi() % 10000]
	return n if b.save_jpg(ORDNER + "/" + n, 0.82) == OK else ""

static func lade(n: String) -> Texture2D:
	var p := ORDNER + "/" + n.get_file()
	if n == "" or not FileAccess.file_exists(p): return null
	var b := Image.new()
	return ImageTexture.create_from_image(b) if b.load_jpg_from_buffer(FileAccess.get_file_as_bytes(p)) == OK else null

static func weg(n: String) -> void: if n != "": DirAccess.remove_absolute(ORDNER + "/" + n.get_file())
