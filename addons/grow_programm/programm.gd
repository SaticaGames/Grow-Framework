class_name GrowProgramm
extends Control
# Das Grow-Programm: Tagebuch, Hilfe, Wissen, Rechner, Simulation, Versuche und Zucht in einem.
# Alles läuft auf dem Gerät. Keine KI, kein Internet, kein Konto.

const SEITEN := [["tagebuch", "Tagebuch"], ["hilfe", "Hilfe"], ["wissen", "Wissen"], ["rechner", "Rechner"], ["zelt", "Zelt"], ["labor", "Labor"]]
# Seiten, die sich einen Platz in der Leiste teilen.
const MAPPEN := {"hilfe": [["diagnose", "Was hat sie?"], ["reife", "Wie lange noch?"], ["rat", "Soll ich?"]], "wissen": [["nachschlag", "Nachschlagen"], ["harzbuch", "Harzbuch"]], "zelt": [["pflanze", "Zelt"], ["auswertung", "Auswertung"], ["chemie", "Chemie"]], "labor": [["bericht", "Berichte"], ["versuch", "Versuch"], ["zucht", "Zucht"]]}
const DATEI := "user://programm.json"
# So stehen die Seiten am PC in der Seitenleiste. Am Handy gelten SEITEN und MAPPEN.
const GRUPPEN := [["Meine Pflanzen", [["tagebuch", "Übersicht"]]], ["Hilfe", [["diagnose", "Was hat sie?"], ["reife", "Wie lange noch?"], ["rat", "Soll ich ...?"]]],
	["Nachschlagen", [["nachschlag", "Wissen"], ["harzbuch", "Harzbuch"], ["rechner", "Rechner"]]], ["Ausprobieren", [["pflanze", "Zelt"], ["auswertung", "Auswertung"], ["chemie", "Chemie"], ["bericht", "Grow-Berichte"], ["versuch", "Versuch"], ["zucht", "Zucht"]]]]
var seiten := {}
var rollen := {}
var knoepfe := {}          # Leiste am Handy
var eintraege := {}        # Seitenleiste am PC
var jetzt := ""
var _haupt: BoxContainer
var _platz: MarginContainer
var _unten: PanelContainer
var _links: PanelContainer
var _pflanzen: VBoxContainer       # die eigenen Pflanzen in der Seitenleiste
var _raender := []
var _mappen_reihen := []

func _ready() -> void:
	randomize()
	_fenster()
	var w := get_window()
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var d := _lies()
	ProgAussehen.setze(str(d.get("stil", "")))
	_baue(d)
	# Erst danach: Mitten im Umschalten würde Godot die Schrift mit dem alten Maßstab malen, also unscharf.
	get_viewport().size_changed.connect(_richte, CONNECT_DEFERRED)

# Anderes Aussehen: alles abbauen und mit denselben Daten neu aufbauen. Die Pflanze im Zelt bleibt.
func wechsle_stil(id: String) -> void:
	var d: Dictionary = JSON.parse_string(JSON.stringify(_alles()))
	var hoehe: int = rollen.tagebuch.scroll_vertical
	var darf := _bereit
	_bereit = false
	seiten.pflanze.abgeben()
	seiten.auswertung.abgeben()
	for k in get_children():
		remove_child(k)
		k.queue_free()
	for x in [seiten, rollen, knoepfe, eintraege, _raender, _mappen_reihen, _reiter, _mappe, _unter]: x.clear()
	jetzt = ""
	_teil = ""
	_finger = Vector2.INF
	_schwung = 0.0
	ProgAussehen.setze(id)
	_baue(d)
	_bereit = darf
	if _bereit: _sichere()
	# Wieder dort stehen, wo der Knopf war. Die Kästen brauchen dafür erst ihre Höhe.
	for i in 3: await get_tree().process_frame
	rollen.tagebuch.scroll_vertical = hoehe

func _baue(d: Dictionary) -> void:
	GrowStil.setze(ProgBlick.mache_stil())
	RenderingServer.set_default_clear_color(ProgAussehen.GRUND)
	ProgBlick.breit = _passt_pc()
	var grund := ColorRect.new()
	grund.color = ProgBlick.GRUND
	grund.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(grund)
	_haupt = BoxContainer.new()
	_haupt.set_anchors_preset(Control.PRESET_FULL_RECT)
	_haupt.add_theme_constant_override("separation", 0)
	add_child(_haupt)
	_seitenleiste()
	_platz = MarginContainer.new()
	_platz.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_platz.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_haupt.add_child(_platz)
	_unten = PanelContainer.new()
	_unten.add_theme_stylebox_override("panel", ProgAussehen.leiste())
	_haupt.add_child(_unten)
	_gitter = GridContainer.new()
	_gitter.columns = SEITEN.size()
	_gitter.add_theme_constant_override("h_separation", 4)
	_unten.add_child(_gitter)
	var neu := {"tagebuch": ProgTagebuch, "reife": ProgReife, "rat": ProgRat, "pflanze": ProgPflanze, "auswertung": ProgAuswertung, "chemie": ProgChemie, "diagnose": ProgDiagnose, "nachschlag": ProgWissen, "harzbuch": ProgHarz, "bericht": ProgBericht, "rechner": ProgRechner, "versuch": ProgVersuch, "zucht": ProgZucht}
	for x in SEITEN:
		var id: String = x[0]
		var b := GrowStil.an().knopf(x[1], func(): zeige(id), "still", 60)
		b.add_theme_font_size_override("font_size", ProgAussehen.KLEIN)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_gitter.add_child(b)
		knoepfe[id] = b
		var rand := MarginContainer.new()
		_raender.append(rand)
		var r := GrowStil.an().rolle(rand)
		r.visible = false
		r.scroll_deadzone = 1000000      # das Wischen macht _input, auch über Knöpfen
		_platz.add_child(r)
		rollen[id] = r
		var teile: Array = MAPPEN.get(id, [[id, x[1]]])
		var v := GrowStil.an().stapel(12)
		rand.add_child(v)
		if teile.size() > 1:
			var g := GridContainer.new()
			g.columns = teile.size()
			g.add_theme_constant_override("h_separation", 6)
			v.add_child(g)
			_mappen_reihen.append(g)
			for t in teile:
				var u: String = t[0]
				var kn := GrowStil.an().knopf(t[1], func(): zeige(u), "still", 56)
				kn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				g.add_child(kn)
				_reiter[u] = kn
		for t in teile:
			var s: ProgBlick = neu[t[0]].new()
			s.visible = teile.size() == 1
			v.add_child(s)
			s.baue()
			seiten[t[0]] = s
			_mappe[t[0]] = id
		_unter[id] = teile[0][0]
	seiten.zucht.behalten.connect(func(e):
		seiten.pflanze.eigene.append(e)
		if seiten.pflanze._jetzt == "steuern": seiten.pflanze.zeige("steuern")
		if _bereit: _sichere())
	seiten.tagebuch.geaendert.connect(func():
		_fuelle_pflanzen()
		if _bereit: _sichere())
	seiten.tagebuch.gezeigt.connect(_markiere)
	seiten.tagebuch.frage_reife.connect(func(p):
		seiten.reife.fuer(p)
		zeige("reife"))
	seiten.tagebuch.frage_diagnose.connect(func(p):
		zeige("diagnose")
		seiten.diagnose.fuer(p))
	seiten.diagnose.buch = seiten.tagebuch.buch
	seiten.bericht.buch = seiten.tagebuch.buch
	seiten.harzbuch.buch = seiten.tagebuch.buch
	seiten.diagnose.plan_fertig.connect(func(p):
		zeige("tagebuch")
		seiten.tagebuch.zeige(int(p.id)))
	seiten.tagebuch.hasch_daraus.connect(func(p):
		zeige("harzbuch")
		seiten.harzbuch.aus_pflanze(p))
	for x in ["diagnose", "bericht", "harzbuch"]: seiten[x].geaendert.connect(func():
		_fuelle_pflanzen()
		if _bereit: _sichere())
	var aw: ProgAuswertung = seiten.auswertung
	aw.zelt = seiten.pflanze.sim
	seiten.chemie.zelt = seiten.pflanze.sim
	seiten.pflanze.lauf_fertig.connect(aw.behalte)
	seiten.pflanze.auswerten.connect(func(): zeige("auswertung"))
	aw.zum_zelt.connect(func(): zeige("pflanze"))
	aw.ins_zelt.connect(func(s, t):
		zeige("pflanze")
		seiten.pflanze.zeige_tag(s, t))
	aw.geaendert.connect(func(): if _bereit: _sichere())
	seiten.bericht.auswerten.connect(func(s, gegen):
		if gegen: aw.behalte(gegen)
		aw.behalte(s)
		aw.oeffne(s, gegen)
		zeige("auswertung"))
	for x in ["bericht", "auswertung"]: seiten[x].reel.connect(mache_reel)
	seiten.tagebuch.stil_gewaehlt.connect(wechsle_stil)
	_verteile(d)
	_bereit = true
	_richte()
	zeige("tagebuch")

var _bereit := false
var _reiter := {}      # Unterseite -> Knopf oben
var _mappe := {}       # Unterseite -> Platz in der Leiste
var _unter := {}       # Platz in der Leiste -> zuletzt gezeigte Unterseite
var _teil := ""        # die gezeigte Unterseite
var _gitter: GridContainer

# --- Reel -------------------------------------------------------------------------------------
var _filmt := false
func mache_reel(art: Dictionary) -> void:
	if _filmt: return
	_filmt = true
	seiten[_teil].zu()
	var r := ProgReel.new()
	add_child(r)
	# Im Browser gehört die ganze Leinwand dem Film. Am PC liegt nur die Fortschrittstafel darüber.
	if OS.has_feature("web"): _haupt.visible = false
	r.mache(art)
	await r.fertig
	_haupt.visible = true
	_filmt = false
	# Der Browser stellt die Leinwand erst zurück, wenn das Video gebaut ist. Danach meldet das Fenster sich selbst.
	_richte()
	seiten[_teil].auf()

# --- Fenster und Seitenleiste ------------------------------------------------------------------
# Am PC nicht in Handygröße starten. Wer das Fenster schon selbst gewählt hat, behält es.
func _fenster() -> void:
	if OS.has_feature("web") or OS.has_feature("mobile") or DisplayServer.get_name() == "headless": return
	var w := get_window()
	w.min_size = Vector2i(400, 600)
	if w.size != Vector2i(405, 720) and w.size != Vector2i(1080, 1920): return
	var platz := DisplayServer.screen_get_usable_rect(w.current_screen)
	if platz.size.x < 1500 or platz.size.y < 900:
		w.mode = Window.MODE_MAXIMIZED
		return
	w.size = Vector2i(1440, 860)
	w.position = platz.position + (platz.size - w.size) / 2

# Bildpunkte je Punkt: Am scharfen Bildschirm sind es zwei oder drei.
static func _dichte() -> float:
	if OS.has_feature("web"): return clampf(DisplayServer.screen_get_scale(), 1.0, 4.0)
	if OS.has_feature("windows"): return clampf(DisplayServer.screen_get_dpi() / 96.0, 1.0, 4.0)
	return 1.0

# Quer und breit genug für Seitenleiste und Spalten? Sonst gilt die Handy-Anordnung.
func _passt_pc() -> bool:
	var g := Vector2(get_window().size)
	return g.y <= g.x * 1.05 and g.x / (ProgAussehen.PC_KLEINSTE * _dichte()) >= ProgAussehen.PC_AB

# So viele Einheiten hat das Fenster am PC.
func _bezug_pc() -> Vector2i:
	var g := Vector2(get_window().size)
	var s := minf(g.x / ProgAussehen.BEZUG_PC.x, g.y / ProgAussehen.BEZUG_PC.y)
	return Vector2i(g / clampf(s, ProgAussehen.PC_KLEINSTE * _dichte(), ProgAussehen.PC_GROESSTE * _dichte()))

func _seitenleiste() -> void:
	_links = PanelContainer.new()
	_links.add_theme_stylebox_override("panel", ProgAussehen.leiste())
	_links.custom_minimum_size.x = ProgAussehen.LEISTE_BREIT
	_haupt.add_child(_links)
	var v := GrowStil.an().stapel(2)
	_links.add_child(GrowStil.an().rolle(v))
	for g in GRUPPEN:
		var t := GrowStil.an().text(g[0], ProgAussehen.LEISTE_LEISE, ProgAussehen.KLEIN, false, false)
		var r := MarginContainer.new()
		r.add_theme_constant_override("margin_left", 14)
		r.add_theme_constant_override("margin_top", 6 if v.get_child_count() == 0 else 16)
		r.add_child(t)
		v.add_child(r)
		for x in g[1]:
			var id: String = x[0]
			eintraege[id] = _eintrag(v, x[1], func():
				if id == "tagebuch":
					zeige(id)
					seiten.tagebuch.liste()
				else: zeige(id))
			eintraege[id].set_meta("bild", id)
			eintraege[id].add_theme_constant_override("h_separation", 12)
		if g[0] == GRUPPEN[0][0]:
			_pflanzen = GrowStil.an().stapel(2)
			v.add_child(_pflanzen)

func _eintrag(ziel: Node, t: String, tu: Callable) -> Button:
	var b := GrowStil.an().knopf(t, tu, "still", 38)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = true
	ziel.add_child(b)
	_faerbe_eintrag(b, false)
	return b
func _faerbe_eintrag(b: Button, an: bool) -> void:
	for z in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(z, ProgAussehen.eintrag(an, z))
	var f: Color = ProgAussehen.WAHL_LEISTE_SCHRIFT if an else b.get_meta("farbe", ProgAussehen.LEISTE_SCHRIFT)
	if b.has_meta("bild"): b.icon = ProgAussehen.bild(b.get_meta("bild"), f)
	for z in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(z, f)

# Die lebenden Pflanzen direkt in der Leiste. Farbe zeigt, wie eilig heute etwas ist.
func _fuelle_pflanzen() -> void:
	if not seiten.has("tagebuch"): return
	for k in _pflanzen.get_children():
		_pflanzen.remove_child(k)
		k.queue_free()
	for p in seiten.tagebuch.buch.lebende():
		var id := int(p.id)
		var l: Array = seiten.tagebuch.buch.heute_dran(p)
		var b := _eintrag(_pflanzen, "    " + p.name, func():
			zeige("tagebuch")
			seiten.tagebuch.zeige(id))
		b.set_meta("id", id)
		b.set_meta("farbe", [ProgAussehen.LEISTE_SCHRIFT, ProgAussehen.LEISTE_SCHRIFT, ProgAussehen.WAHL_LEISTE, ProgAussehen.LEISTE_EILIG][clampi(l[0][0] if not l.is_empty() else 0, 0, 3)])
	_markiere()

func _markiere() -> void:
	var offen: int = seiten.tagebuch._offen if seiten.has("tagebuch") and _teil == "tagebuch" else -1
	for x in eintraege: _faerbe_eintrag(eintraege[x], x == _teil and offen < 0)
	for b in _pflanzen.get_children(): _faerbe_eintrag(b, b.get_meta("id") == offen)

# Am Handy steht die Leiste unten, am PC gibt es eine Seitenleiste mit allen Seiten.
func _richte() -> void:
	if _filmt: return
	var breit := _passt_pc()
	var neu := breit != ProgBlick.breit
	ProgBlick.breit = breit
	var bezug := _bezug_pc() if breit else ProgAussehen.BEZUG_HANDY
	if get_window().content_scale_size != bezug: get_window().content_scale_size = bezug
	var frei := maxi(0, bezug.x - ProgAussehen.LEISTE_BREIT - 2 * ProgAussehen.RAND_PC - ProgAussehen.INHALT_MAX) if breit else 0
	_haupt.vertical = not breit
	_links.visible = breit
	_unten.visible = not breit
	for r in _mappen_reihen: r.visible = not breit
	for r in _raender:
		var x: int = ProgAussehen.RAND_PC if breit else ProgAussehen.RAND_HANDY
		for k in ["left", "right", "top", "bottom"]: r.add_theme_constant_override("margin_" + k, x + (frei if k == "right" else 0))
	if not neu: return
	for c in get_tree().get_nodes_in_group("prog_hoehe"): if is_ancestor_of(c): c.custom_minimum_size.y = c.get_meta("hoehen")[1 if breit else 0]
	for t in get_tree().get_nodes_in_group("prog_teiler"): if is_ancestor_of(t): ProgBlick.stelle_teiler(t)
	for x in seiten: seiten[x].umbau()

func _unhandled_key_input(ev: InputEvent) -> void:
	if not ev.pressed or ev.echo: return
	if ev.keycode == KEY_F and ev.ctrl_pressed:
		zeige("nachschlag")
		seiten.nachschlag.suche_an()
		get_viewport().set_input_as_handled()
	elif _teil == "pflanze" and not ev.ctrl_pressed and seiten.pflanze.taste(ev.keycode): get_viewport().set_input_as_handled()
	elif ev.keycode == KEY_F11 and not OS.has_feature("web"):
		var w := get_window()
		w.mode = Window.MODE_WINDOWED if w.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN

# id ist ein Platz in der Leiste (hilfe) oder eine Unterseite (reife).
func zeige(id: String) -> void:
	var teil: String = _unter[id] if _unter.has(id) else id
	var platz: String = _mappe[teil]
	if _teil == teil: return
	if _teil != "":
		seiten[_teil].zu()
		rollen[jetzt].visible = false
		if MAPPEN.has(jetzt): seiten[_teil].visible = false
	if platz != jetzt or MAPPEN.has(platz): rollen[platz].scroll_vertical = 0 if MAPPEN.has(platz) else rollen[platz].scroll_vertical
	jetzt = platz
	_teil = teil
	_unter[platz] = teil
	_schwung = 0.0
	seiten[teil].visible = true
	rollen[platz].visible = true
	seiten[teil].auf()
	for x in knoepfe:
		_faerbe_eintrag(knoepfe[x], x == platz)
		for z in ["normal", "hover", "pressed"]:
			var s: StyleBox = knoepfe[x].get_theme_stylebox(z)
			s.content_margin_left = 2
			s.content_margin_right = 2
		knoepfe[x].icon = ProgAussehen.bild(x, knoepfe[x].get_theme_color("font_color"))
	for x in _reiter: seiten[teil]._faerbe(_reiter[x], x == teil, 2)
	_markiere()

# --- Wischen wie auf dem Handy ----------------------------------------------------------
# Auch wenn der Finger auf einem Knopf anfängt. Regler bleiben Regler.
var _finger := Vector2.INF
var _wischt := false
var _schwung := 0.0

# Esc geht eine Ebene zurück. Beim Schreiben schließt es zuerst nur das Feld, damit nichts verloren geht.
func _esc() -> void:
	var f := get_viewport().gui_get_focus_owner()
	if f is LineEdit and f != seiten.nachschlag._feld: f.release_focus()
	elif not (seiten.has(_teil) and seiten[_teil].zurueck()): return
	get_viewport().set_input_as_handled()

func _input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.keycode == KEY_ESCAPE:
		if ev.pressed and not ev.echo: _esc()
		return
	# Mit der Maus rollt man am Rad. Ziehen soll dort keine Klicks verschlucken.
	if ProgBlick.breit and not DisplayServer.is_touchscreen_available(): return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			_schwung = 0.0
			_wischt = false
			_finger = Vector2.INF
			var r: ScrollContainer = rollen.get(jetzt)
			if r and r.get_global_rect().has_point(ev.position) and ev.position.x < r.get_global_rect().end.x - 14.0 and not _auf_regler(ev.position): _finger = ev.position
		else:
			if _wischt: get_viewport().set_input_as_handled()
			_finger = Vector2.INF
			_wischt = false
	elif ev is InputEventMouseMotion and _finger != Vector2.INF:
		if not _wischt and absf(ev.position.y - _finger.y) > 14.0:
			# Den Knopf unter dem Finger loslassen, ohne ihn zu drücken. Erst wegbewegen: Beim Loslassen
			# zählt für Godot nur, ob der Finger bei der letzten Bewegung noch auf dem Knopf war.
			var raus := InputEventMouseMotion.new()
			raus.button_mask = MOUSE_BUTTON_MASK_LEFT
			raus.position = Vector2(-5000, -5000)
			raus.global_position = raus.position
			var weg := InputEventMouseButton.new()
			weg.button_index = MOUSE_BUTTON_LEFT
			weg.position = Vector2(-5000, -5000)
			weg.global_position = weg.position
			var f := _finger
			_finger = Vector2.INF
			get_viewport().push_input(raus, true)
			get_viewport().push_input(weg, true)
			_finger = f
			_wischt = true
		if _wischt:
			rollen[jetzt].scroll_vertical -= int(ev.position.y - _finger.y)
			_schwung = ev.position.y - _finger.y
			_finger = ev.position
			get_viewport().set_input_as_handled()

func _process(d: float) -> void:
	if _finger != Vector2.INF or absf(_schwung) < 0.8: return
	rollen[jetzt].scroll_vertical -= int(_schwung)
	_schwung *= pow(0.02, d)

func _auf_regler(o: Vector2) -> bool:
	for s in rollen[jetzt].find_children("*", "HSlider", true, false):
		if s.is_visible_in_tree() and s.get_global_rect().has_point(o): return true
	return false

func _alles() -> Dictionary:
	return {"stil": ProgAussehen.jetzt, "zucht": seiten.zucht.sichern(), "tagebuch": seiten.tagebuch.buch.speichern(), "harz": seiten.harzbuch.harz.speichern(), "grows": seiten.bericht.grows.speichern(), "laeufe": seiten.auswertung.speichern()}

func _sichere() -> void:
	var f := FileAccess.open(DATEI, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(_alles()))

func _lies() -> Dictionary:
	if not FileAccess.file_exists(DATEI): return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	return d if d is Dictionary else {}

func _verteile(d: Dictionary) -> void:
	if d.is_empty(): return
	if d.get("zucht") is Array: seiten.zucht.holen(d.zucht)
	if d.get("tagebuch") is Array:
		seiten.tagebuch.buch.laden(d.tagebuch)
		seiten.tagebuch.liste()
	seiten.harzbuch.harz.laden(d.get("harz", []))
	seiten.harzbuch.liste()
	seiten.auswertung.laden(d.get("laeufe", []))
	seiten.bericht.grows.laden(d.get("grows", []))
	seiten.bericht.uebersicht()
	_fuelle_pflanzen()
