class_name ProgReel
extends CanvasLayer
# Macht aus einem Grow-Bericht ein fertiges Reel, ohne das Programm zu verlassen.
#
# Im Browser: Die Leinwand wird für die Dauer der Aufnahme 1080 x 1920 groß, web/reel.js packt jedes
# Bild sofort als H.264 und baut eine MP4-Datei. Am PC ohne Browser: jedes Bild als JPEG in eine
# AVI-Datei im Ordner "Videos". Schnittprogramme öffnen sie, Instagram selbst nicht.
#
# Der Film läuft nach Bildern, nicht nach Zeit. Ein langsames Handy braucht länger, das Reel wird gleich.

signal fertig(wo: String)          # Pfad am PC, leer im Browser oder nach Abbruch

const GROSS := Vector2i(1080, 1920)
var film: FilmBericht
var abbruch := false
var _js: JavaScriptObject
var _uhr := 0.0
var _bezug := Vector2i.ZERO
var _name := ""
var _wort: Label               # Fortschritt am PC, im Browser macht das die Seite
var _balken: ColorRect
var _reihe: HBoxContainer
signal _zu

static func _browser() -> JavaScriptObject: return JavaScriptBridge.get_interface("growReel") if OS.has_feature("web") else null
# 1 geht, 0 noch nicht bekannt, -1 geht nicht
static func kann() -> int:
	if not OS.has_feature("web"): return 1
	var j := _browser()
	return int(j.kann) if j else -1

# art: {"nummer", "plan", "titel", "ruhig" (mehr Zeit zum Reden), "name"}
func mache(art: Dictionary) -> void:
	layer = 100
	_js = _browser()
	_name = "Reel_Bericht_%d" % int(art.nummer)
	_uhr = GrowZeit.minute
	if _js: _js.oeffne("Balduins Grow wird gerechnet ...")
	else: _tafel()
	film = FilmBericht.new()
	film.von_hand = true
	film.schluss_nach_film = false
	film.nummer = int(art.nummer)
	film.plan = art.get("plan", {})
	film.haken = str(art.get("titel", ""))
	film.name_im_bild = str(art.get("name", "SATICA"))
	if art.get("ruhig", false):
		film.ereignis_sekunden = 4.2
		film.ruhig_sekunden = 0.9
	film.size = Vector2(GROSS)
	var ziel: Node = self
	var vp: SubViewport
	if _js == null:
		vp = SubViewport.new()
		vp.size = GROSS
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(vp)
		ziel = vp
	ziel.add_child(film)
	await film.bereit
	if _weg(): return _ende("")
	var pfad := await _im_browser() if _js else await _als_avi(vp)
	_ende(pfad)

func _weg() -> bool: return abbruch or not is_inside_tree() or (_js != null and bool(_js.abbruch))

func _tafel() -> void:
	var g := ColorRect.new()
	g.color = ProgAussehen.GRUND
	g.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(g)
	var m := CenterContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	g.add_child(m)
	var v := GrowStil.an().stapel(16)
	v.custom_minimum_size.x = 480
	m.add_child(v)
	_wort = GrowStil.an().text("Balduins Grow wird gerechnet ...")
	_wort.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_wort)
	var spur := ColorRect.new()
	spur.color = ProgAussehen.SPUR
	spur.custom_minimum_size.y = 18
	v.add_child(spur)
	_balken = ColorRect.new()
	_balken.color = ProgAussehen.REGLER
	_balken.size = Vector2(0, 18)
	spur.add_child(_balken)
	_reihe = HBoxContainer.new()
	v.add_child(_reihe)
	_knopf("Abbrechen", func(): abbruch = true)

func _knopf(t: String, tu: Callable) -> void:
	var b := GrowStil.an().knopf(t, tu, "still", 0)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reihe.add_child(b)

func _melde(t: String, a: float) -> void:
	if _wort == null: return
	_wort.text = t
	_balken.size.x = (_balken.get_parent() as Control).size.x * a

func _im_browser() -> String:
	var w := get_window()
	_bezug = w.content_scale_size
	_js.groesse(true)
	w.content_scale_size = GROSS
	for i in 120:
		await get_tree().process_frame
		if w.size == GROSS: break
	for i in 4: await get_tree().process_frame      # Schrift und Bild in neuer Größe
	if w.size != GROSS:
		_js.scheitert("Die Bildgröße ließ sich nicht umstellen.")
		return ""
	var n := film.bilder()
	_js.beginne(n)
	for i in n:
		while not bool(_js.frei) and not _weg() and str(_js.fehler) == "": await get_tree().process_frame
		if _weg(): return ""
		if str(_js.fehler) != "":
			_js.scheitert(_js.fehler)
			return ""
		film.schritt()
		_js.bild = i                # reel.js greift dieses Bild ab, sobald es gemalt ist
		await get_tree().process_frame
	_js.schluss(_name + ".mp4", film.beschreibung, FilmBasis.zahl(film.gesamt))
	return ""

func _als_avi(vp: SubViewport) -> String:
	var ordner := OS.get_system_dir(OS.SYSTEM_DIR_MOVIES)
	if ordner == "" or not DirAccess.dir_exists_absolute(ordner): ordner = OS.get_user_data_dir()
	var pfad := ordner.path_join(_name + ".avi")
	var a := Avi.new()
	if not a.beginne(pfad, GROSS): return ""
	var n := film.bilder()
	for i in n:
		if _weg():
			a.schliesse()
			DirAccess.remove_absolute(pfad)
			return ""
		film.schritt()
		await RenderingServer.frame_post_draw
		a.bild(vp.get_texture().get_image())
		if i % 10 == 0: _melde("Reel wird gemalt: %d %%" % roundi(100.0 * i / n), float(i) / n)
	a.schliesse()
	var f := FileAccess.open(ordner.path_join(_name + "_Text.txt"), FileAccess.WRITE)
	if f: f.store_string(film.beschreibung)
	return pfad

func _ende(pfad: String) -> void:
	if _bezug != Vector2i.ZERO: get_window().content_scale_size = _bezug
	GrowZeit.minute = _uhr
	randomize()
	if _js == null and not abbruch and is_inside_tree():
		_melde("Fertig. Das Reel liegt in deinem Ordner Videos, der Text für Instagram daneben.\nFürs Handy oder als MP4: Mach es in der Browser-Version." if pfad != "" else "Das Video konnte nicht gespeichert werden.", 1.0)
		for k in _reihe.get_children(): k.queue_free()
		if pfad != "": _knopf("Ordner öffnen", func(): OS.shell_show_in_file_manager(pfad))
		_knopf("Schließen", func(): _zu.emit())
		await _zu
	fertig.emit(pfad)
	queue_free()

# Einfachste Videodatei: jedes Bild ein JPEG, 30 je Sekunde, kein Ton.
class Avi:
	var _f: FileAccess
	var _groessen := PackedInt32Array()
	var _orte := PackedInt32Array()
	var _movi := 0
	func beginne(pfad: String, g: Vector2i) -> bool:
		_f = FileAccess.open(pfad, FileAccess.WRITE)
		if _f == null: return false
		_wort("RIFF"); _zahl(0); _wort("AVI ")
		_wort("LIST"); _zahl(192); _wort("hdrl")
		_wort("avih"); _zahl(56)
		for x in [33333, 0, 0, 16, 0, 0, 1, 0, g.x, g.y, 0, 0, 0, 0]: _zahl(x)
		_wort("LIST"); _zahl(116); _wort("strl")
		_wort("strh"); _zahl(56); _wort("vids"); _wort("MJPG")
		for x in [0, 0, 0, 1, 30, 0, 0, 0, 0xffffffff, 0, 0, g.x | (g.y << 16)]: _zahl(x)
		_wort("strf"); _zahl(40)
		for x in [40, g.x, g.y, 1 | (24 << 16)]: _zahl(x)
		_wort("MJPG")
		for x in [g.x * g.y * 3, 0, 0, 0, 0]: _zahl(x)
		_wort("LIST"); _zahl(0); _movi = _f.get_position(); _wort("movi")
		return true
	func bild(b: Image) -> void:
		b.convert(Image.FORMAT_RGB8)
		var d := b.save_jpg_to_buffer(0.92)
		_orte.append(_f.get_position() - _movi)
		_groessen.append(d.size())
		_wort("00dc"); _zahl(d.size())
		_f.store_buffer(d)
		if d.size() % 2 == 1: _f.store_8(0)
	func schliesse() -> void:
		var ende := _f.get_position()
		_wort("idx1"); _zahl(_groessen.size() * 16)
		for i in _groessen.size():
			_wort("00dc"); _zahl(16); _zahl(_orte[i]); _zahl(_groessen[i])
		var ganz := _f.get_position()
		_f.seek(4); _zahl(ganz - 8)
		_f.seek(48); _zahl(_groessen.size())            # avih: Zahl der Bilder
		_f.seek(140); _zahl(_groessen.size())           # strh: Länge
		_f.seek(_movi - 4); _zahl(ende - _movi)
		_f.close()
	func _wort(t: String) -> void: _f.store_buffer(t.to_ascii_buffer())
	func _zahl(x: int) -> void: _f.store_32(x)
