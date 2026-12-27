class_name GrowProgramm
extends Control
# Das Grow-Programm: Tagebuch, Hilfe, Wissen, Rechner, Simulation, Versuche und Zucht in einem.
# Alles läuft auf dem Gerät. Keine KI, kein Internet, kein Konto.

const SEITEN := [["tagebuch", "Tagebuch"], ["hilfe", "Hilfe"], ["wissen", "Wissen"], ["rechner", "Rechner"], ["pflanze", "Zelt"], ["labor", "Labor"]]
# Seiten, die sich einen Platz in der Leiste teilen.
const MAPPEN := {"hilfe": [["diagnose", "Was hat sie?"], ["reife", "Wie lange noch?"], ["rat", "Soll ich?"]], "wissen": [["nachschlag", "Nachschlagen"], ["harzbuch", "Harzbuch"]], "labor": [["bericht", "Berichte"], ["versuch", "Versuch"], ["zucht", "Zucht"]]}
const DATEI := "user://programm.json"
var seiten := {}
var rollen := {}
var knoepfe := {}
var jetzt := ""
var _haupt: BoxContainer
var _platz: MarginContainer

func _ready() -> void:
	randomize()
	GrowStil.setze(ProgBlick.mache_stil())
	var w := get_window()
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var grund := ColorRect.new()
	grund.color = ProgBlick.GRUND
	grund.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(grund)
	_haupt = BoxContainer.new()
	_haupt.set_anchors_preset(Control.PRESET_FULL_RECT)
	_haupt.add_theme_constant_override("separation", 0)
	add_child(_haupt)
	_platz = MarginContainer.new()
	_platz.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_platz.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_haupt.add_child(_platz)
	var leiste := PanelContainer.new()
	leiste.add_theme_stylebox_override("panel", GrowStil.an().kasten(Color("0b0e0b"), 8, 8))
	_haupt.add_child(leiste)
	_gitter = GridContainer.new()
	_gitter.add_theme_constant_override("h_separation", 4)
	_gitter.add_theme_constant_override("v_separation", 6)
	leiste.add_child(_gitter)
	var neu := {"tagebuch": ProgTagebuch, "reife": ProgReife, "rat": ProgRat, "pflanze": ProgPflanze, "diagnose": ProgDiagnose, "nachschlag": ProgWissen, "harzbuch": ProgHarz, "bericht": ProgBericht, "rechner": ProgRechner, "versuch": ProgVersuch, "zucht": ProgZucht}
	for x in SEITEN:
		var id: String = x[0]
		var b := GrowStil.an().knopf(x[1], func(): zeige(id), "still", 60)
		b.add_theme_font_size_override("font_size", 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_gitter.add_child(b)
		knoepfe[id] = b
		var rand := MarginContainer.new()
		for k in ["left", "right", "top", "bottom"]: rand.add_theme_constant_override("margin_" + k, 14)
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
	seiten.tagebuch.geaendert.connect(func(): if _bereit: _sichere())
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
	for x in ["diagnose", "bericht", "harzbuch"]: seiten[x].geaendert.connect(func(): if _bereit: _sichere())
	_hole()
	_bereit = true
	get_viewport().size_changed.connect(_richte)
	_richte()
	zeige("tagebuch")

var _bereit := false
var _reiter := {}      # Unterseite -> Knopf oben
var _mappe := {}       # Unterseite -> Platz in der Leiste
var _unter := {}       # Platz in der Leiste -> zuletzt gezeigte Unterseite
var _teil := ""        # die gezeigte Unterseite
var _gitter: GridContainer

# Hochkant kommt die Leiste nach unten, quer nach links.
func _richte() -> void:
	var g := Vector2(get_window().size)
	var hoch := g.y > g.x * 1.05
	get_window().content_scale_size = Vector2i(540, 960) if hoch else Vector2i(1180, 720)
	_haupt.vertical = hoch
	_gitter.columns = 6 if hoch else 1
	_haupt.move_child(_haupt.get_child(0) if _haupt.get_child(0) != _platz else _haupt.get_child(1), 1 if hoch else 0)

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
	for x in knoepfe: seiten[teil]._faerbe(knoepfe[x], x == platz, 2)
	for x in _reiter: seiten[teil]._faerbe(_reiter[x], x == teil, 2)

# --- Wischen wie auf dem Handy ----------------------------------------------------------
# Auch wenn der Finger auf einem Knopf anfängt. Regler bleiben Regler.
var _finger := Vector2.INF
var _wischt := false
var _schwung := 0.0

func _input(ev: InputEvent) -> void:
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
			# Den Knopf unter dem Finger loslassen, ohne ihn zu drücken.
			var weg := InputEventMouseButton.new()
			weg.button_index = MOUSE_BUTTON_LEFT
			weg.position = Vector2(-5000, -5000)
			weg.global_position = weg.position
			var f := _finger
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

func _sichere() -> void:
	var f := FileAccess.open(DATEI, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"zucht": seiten.zucht.sichern(), "tagebuch": seiten.tagebuch.buch.speichern(), "harz": seiten.harzbuch.harz.speichern(), "grows": seiten.bericht.grows.speichern()}))

func _hole() -> void:
	if not FileAccess.file_exists(DATEI): return
	var d = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	if not d is Dictionary: return
	if d.get("zucht") is Array: seiten.zucht.holen(d.zucht)
	if d.get("tagebuch") is Array:
		seiten.tagebuch.buch.laden(d.tagebuch)
		seiten.tagebuch.liste()
	seiten.harzbuch.harz.laden(d.get("harz", []))
	seiten.harzbuch.liste()
	seiten.bericht.grows.laden(d.get("grows", []))
	seiten.bericht.uebersicht()
