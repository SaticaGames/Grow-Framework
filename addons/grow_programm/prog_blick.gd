class_name ProgBlick
extends VBoxContainer
# Grundlage für jede Seite im Programm: Farben, Knöpfe, Regler, Kästen, Kurven.

# Farben und Maße stehen in ProgAussehen, hier nur kurze Namen dafür.
static var GRUND := ProgAussehen.GRUND
static var FELD := ProgAussehen.FELD
static var FELD2 := ProgAussehen.FELD2
static var PAPIER := ProgAussehen.PAPIER
static var LEISE := ProgAussehen.LEISE
static var GELB := ProgAussehen.GELB
static var BLAU := ProgAussehen.BLAU
static var ROT := ProgAussehen.ROT
static var GRUEN := ProgAussehen.GRUEN
static var STUFE := [GRUEN, PAPIER, GELB, ROT]
static func hole_farben() -> void:
	GRUND = ProgAussehen.GRUND
	FELD = ProgAussehen.FELD
	FELD2 = ProgAussehen.FELD2
	PAPIER = ProgAussehen.PAPIER
	LEISE = ProgAussehen.LEISE
	GELB = ProgAussehen.GELB
	BLAU = ProgAussehen.BLAU
	ROT = ProgAussehen.ROT
	GRUEN = ProgAussehen.GRUEN
	STUFE = [GRUEN, PAPIER, GELB, ROT]

# Querformat, also PC oder Tablet. Setzt programm.gd.
static var breit := false

var stil: GrowStil
# Was regelmäßig neu gefüllt wird: Callables ohne Parameter.
var _frisch: Array[Callable] = []

static func mache_stil() -> GrowStil: return ProgAussehen.stil()

func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", ProgAussehen.LUFT)
	stil = GrowStil.an()

func baue() -> void: pass
func auf() -> void: pass        # wird gezeigt
func zu() -> void: pass         # wird verlassen
func umbau() -> void: pass      # Wechsel zwischen Hochformat und Querformat
func zurueck() -> bool: return false      # Esc am PC. true, wenn es etwas zu schließen gab
func frische() -> void: for c in _frisch: if c.is_valid(): c.call()

# --- Bausteine ---------------------------------------------------------------------
func text(t: String, f := PAPIER, gr := 0) -> Label: return stil.text(t, f, gr)
func kopf(t: String, f := PAPIER) -> Label: return stil.text(t, f, ProgAussehen.TITEL)

func leer(n: Node) -> void:
	for k in n.get_children():
		# Nur verstecken und am Ende des Bildes löschen: Der gedrückte Knopf ist oft selbst dabei.
		if k is CanvasItem: k.visible = false
		k.queue_free()

# Neue Ansicht: leeren und wieder oben anfangen.
func neu_von_oben(n: Node) -> void:
	leer(n)
	var r := get_parent()
	while r and not r is ScrollContainer: r = r.get_parent()
	if r: r.scroll_vertical = 0

# Maße, die am PC kleiner sind als am Handy. Beim Wechsel stellt sie programm.gd um.
static func _hoehe(c: Control, h: Array) -> void:
	c.set_meta("hoehen", h)
	c.add_to_group("prog_hoehe")
	c.custom_minimum_size.y = h[1 if breit else 0]

# Der Platz für den Inhalt einer Seite. Kästen darin verteilen sich von selbst auf Spalten.
func seite(ziel: Node = null, hoechstens := 3, mindest := ProgAussehen.SPALTE_MIN) -> ProgSpalten:
	var s := ProgSpalten.new()
	s.hoechstens = hoechstens
	s.mindest = mindest
	(ziel if ziel else self).add_child(s)
	return s

# Zwei Bereiche: am PC nebeneinander, am Handy untereinander. Gibt beide zurück.
# rechts = true: Der erste steht am Handy oben, am PC aber rechts (für Ergebnisse).
func zwei(ziel: Node, anteil := 0.5, rechts := false, spalten := [1, 1]) -> Array:
	var t := BoxContainer.new()
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_constant_override("separation", ProgAussehen.LUFT * 2 if breit else ProgAussehen.LUFT)
	t.set_meta("rechts", rechts)
	ziel.add_child(t)
	var l := []
	for i in 2:
		var s := seite(t, spalten[i], 320 if spalten[i] > 1 else ProgAussehen.SPALTE_MIN)
		s.breite_max = 900.0
		s.size_flags_stretch_ratio = anteil if i == 0 else 1.0 - anteil
		s.set_meta("erster", i == 0)
		l.append(s)
	t.add_to_group("prog_teiler")
	stelle_teiler(t)
	return l

static func stelle_teiler(t: BoxContainer) -> void:
	t.vertical = not breit
	if not t.get_meta("rechts", false): return
	for k in t.get_children(): if k.get_meta("erster", false): t.move_child(k, 1 if breit else 0)

func kasten(ziel: Node, titel := "", f := FELD) -> VBoxContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", ProgAussehen.kasten(f))
	ziel.add_child(p)
	var v := stil.stapel(10)
	p.add_child(v)
	if titel != "":
		var band := PanelContainer.new()
		band.add_theme_stylebox_override("panel", ProgAussehen.kopfband())
		band.add_child(stil.text(titel, ProgAussehen.KOPF_SCHRIFT, ProgAussehen.KASTENTITEL))
		v.add_child(band)
	return v

func knopf(ziel: Node, t: String, tu: Callable, art := "still") -> Button:
	var b := stil.knopf(t, tu, art, 0)
	_hoehe(b, ProgAussehen.H_KNOPF)
	for z in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(z, ProgAussehen.knopf_art(art, z))
	for z in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(z, ProgAussehen.schrift_art(art))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD
	# Beim Bauen im Verborgenen ist er noch schmal und merkt sich eine viel zu große Höhe.
	b.resized.connect(func(): b.update_minimum_size.call_deferred())
	ziel.add_child(b)
	return b

func reihen(ziel: Node, spalten := 2) -> GridContainer:
	var g := GridContainer.new()
	g.columns = spalten
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	ziel.add_child(g)
	return g

# Auswahl als Knöpfe nebeneinander. wahl: [[id, Wort], ...]
func auswahl(ziel: Node, wahl: Array, jetzt, tu: Callable, spalten := 3) -> GridContainer:
	var g := reihen(ziel, spalten)
	var kn := []
	for w in wahl:
		var id = w[0]
		var b := knopf(g, w[1], func(): pass, "gewaehlt" if id == jetzt else "still")
		kn.append([b, id])
	for x in kn:
		var id = x[1]
		x[0].pressed.connect(func():
			for y in kn: _faerbe(y[0], y[1] == id)
			tu.call(id))
	return g

func _faerbe(b: Button, an: bool, quer := 8) -> void:
	for z in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(z, ProgAussehen.knopf(an, z, quer))
	for z in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(z, ProgAussehen.knopf_schrift(an))

# Regler mit Namen links und Wert rechts. zeig macht aus der Zahl einen Text.
func regler(ziel: Node, name_: String, von: float, bis: float, schritt: float, wert: float, zeig: Callable, tu: Callable) -> HSlider:
	var v := stil.stapel(2)
	ziel.add_child(v)
	var h := stil.reihe(8)
	v.add_child(h)
	h.add_child(text(name_, LEISE))
	var w := stil.text(zeig.call(wert), PAPIER, 0, false, false)
	h.add_child(w)
	var s := HSlider.new()
	s.min_value = von
	s.max_value = bis
	s.step = schritt
	s.value = wert
	_hoehe(s, ProgAussehen.H_REGLER)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.focus_mode = Control.FOCUS_NONE
	s.add_theme_stylebox_override("slider", ProgAussehen.spur(false))
	for z in ["grabber_area", "grabber_area_highlight"]: s.add_theme_stylebox_override(z, ProgAussehen.spur(true))
	for z in ["grabber", "grabber_highlight"]: s.add_theme_icon_override(z, ProgAussehen.griff())
	v.add_child(s)
	s.value_changed.connect(func(x):
		w.text = zeig.call(x)
		tu.call(x))
	return s

# Name links, Wert rechts. hole gibt den Text oder [Text, Farbe].
func zeile(ziel: Node, name_: String, hole: Callable) -> void:
	var h := stil.reihe(8)
	ziel.add_child(h)
	var links := text(name_, LEISE)
	links.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(links)
	var w := stil.text("", PAPIER, 0, false, false)
	w.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	w.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(w)
	var tu := func():
		if not is_instance_valid(w): return
		var x = hole.call()
		w.text = String(x[0] if x is Array else x)
		w.add_theme_color_override("font_color", x[1] if x is Array else PAPIER)
	tu.call()
	_frisch.append(tu)

# Ein Textfeld. tu bekommt bei jeder Änderung den Text.
func eingabe(ziel: Node, hinweis: String, wert := "", tu := Callable()) -> LineEdit:
	var f := LineEdit.new()
	f.placeholder_text = hinweis
	f.text = wert
	f.max_length = 400
	_hoehe(f, ProgAussehen.H_FELD)
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_theme_font_override("font", stil.textschrift)
	f.add_theme_font_size_override("font_size", ProgAussehen.TEXT)
	f.add_theme_color_override("font_color", PAPIER)
	f.add_theme_color_override("font_placeholder_color", LEISE)
	for z in ["normal", "focus"]: f.add_theme_stylebox_override(z, ProgAussehen.eingabe())
	if tu.is_valid():
		# Die Tastatur auf dem Handy im Browser löst text_changed nicht aus. Deshalb selbst nachsehen.
		var alt := [f.text]
		var u := Timer.new()
		u.wait_time = 0.2
		u.autostart = true
		f.add_child(u)
		u.timeout.connect(func():
			if f.text != alt[0]:
				alt[0] = f.text
				tu.call(f.text))
	ziel.add_child(f)
	return f

func balken(ziel: Node, wert: float, f: Color, hoch := 18) -> void: ziel.add_child(stil.balken(wert, f, FELD2, hoch))

# Kurven über die Zeit. linien: [[Name, Farbe, [Vector2, ...]], ...]
func kurve(ziel: Node, hole: Callable, einheit: String, hoch := 220) -> Control:
	var k := Control.new()
	k.custom_minimum_size.y = hoch
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ziel.add_child(k)
	k.draw.connect(func():
		var f: Font = stil.textschrift
		var l: Array = hole.call()
		var x1 := 1.0
		var y1 := 0.001
		for q in l: for p in q[2]:
			x1 = maxf(x1, p.x)
			y1 = maxf(y1, p.y)
		var rund := pow(10.0, floorf(log(y1) / log(10.0)))
		for m in [1.0, 2.0, 2.5, 5.0, 10.0]:
			if rund * m >= y1:
				y1 = rund * m
				break
		var r := Rect2(62, 12, k.size.x - 66, k.size.y - 46)
		for i in 3:
			var y := r.end.y - r.size.y * i / 2.0
			k.draw_rect(Rect2(r.position.x, y, r.size.x, 2), FELD2)
			k.draw_string(f, Vector2(0, y + 8), GrowStil.komma(y1 * i / 2.0, 0 if y1 >= 10.0 else 1), HORIZONTAL_ALIGNMENT_RIGHT, 54, ProgAussehen.KLEIN, LEISE)
		k.draw_string(f, Vector2(r.position.x, r.position.y + 20), " " + einheit, HORIZONTAL_ALIGNMENT_LEFT, -1, ProgAussehen.KLEIN, LEISE)
		k.draw_string(f, Vector2(r.position.x, k.size.y - 8), "Tag 0", HORIZONTAL_ALIGNMENT_LEFT, -1, ProgAussehen.KLEIN, LEISE)
		k.draw_string(f, Vector2(r.position.x, k.size.y - 8), "Tag %d" % roundi(x1), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x, ProgAussehen.KLEIN, LEISE)
		for q in l:
			var pk := PackedVector2Array()
			for p in q[2]: pk.append(Vector2(r.position.x + r.size.x * p.x / x1, r.end.y - r.size.y * p.y / y1))
			if pk.size() > 1: k.draw_polyline(pk, q[1], ProgAussehen.LINIE)
			elif pk.size() == 1: k.draw_rect(Rect2(pk[0] - Vector2(3, 3), Vector2(6, 6)), q[1]))
	_frisch.append(func(): if is_instance_valid(k): k.queue_redraw())
	return k

# Farbige Namen unter einer Kurve.
func namen(ziel: Node, l: Array) -> void:
	var h := HFlowContainer.new()
	h.add_theme_constant_override("h_separation", 18)
	ziel.add_child(h)
	for x in l: h.add_child(stil.text(x[0], x[1], 0, false, false))

# Eine Datei zum Sichern anbieten. Geht nur, wenn die Seite das darf, sonst false.
static func sichere_datei(name_: String, inhalt: String) -> bool:
	if not OS.has_feature("web"): return false
	var s := JavaScriptBridge.get_interface("window")
	return s.growSichere != null and bool(s.growSichere(name_, inhalt))

# Text zum Kopieren zeigen. Im Browser macht das die Seite, dort geht Kopieren wie gewohnt.
static func zeige_text(t: String, satz: String) -> bool:
	if not OS.has_feature("web") or JavaScriptBridge.get_interface("window").growText == null: return false
	var s := JavaScriptBridge.get_interface("window")
	s.growTextDaten = ""
	s.growText(t, satz)
	return true
