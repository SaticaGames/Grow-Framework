class_name ProgBlick
extends VBoxContainer
# Grundlage für jede Seite im Programm: Farben, Knöpfe, Regler, Kästen, Kurven.

const GRUND := Color("121612")
const FELD := Color("1f2820")
const FELD2 := Color("334034")
const PAPIER := Color("f1eee2")
const LEISE := Color("a3aa9f")
const GELB := Color("ffc14d")
const BLAU := Color("8cc7d9")
const ROT := Color("ff7d5c")
const GRUEN := Color("8fcf6d")
const STUFE := [Color("8fcf6d"), Color("f1eee2"), Color("ffc14d"), Color("ff7d5c")]

var stil: GrowStil
# Was regelmäßig neu gefüllt wird: Callables ohne Parameter.
var _frisch: Array[Callable] = []

static func mache_stil() -> GrowStil:
	var s := GrowStil.new()
	s.brett = GRUND
	s.tief = Color("0b0e0b")
	s.feld = FELD2
	s.karte = FELD
	s.karte_feld = FELD2
	s.hell = PAPIER
	s.dunkel = GRUND
	s.handeln = GELB
	s.handeln_schrift = GRUND
	s.gewaehlt = GELB
	s.gut = GRUEN
	s.groesse = 24
	var f: FontFile = load("res://schrift/jersey-15.ttf")
	# Der Pixelschrift fehlen µ und ², die kommen aus der eingebauten Schrift.
	if f.fallbacks.is_empty(): f.fallbacks = [ThemeDB.fallback_font]
	s.textschrift = f
	return s

func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 12)
	stil = GrowStil.an()

func baue() -> void: pass
func auf() -> void: pass        # wird gezeigt
func zu() -> void: pass         # wird verlassen
func frische() -> void: for c in _frisch: if c.is_valid(): c.call()

# --- Bausteine ---------------------------------------------------------------------
func text(t: String, f := PAPIER, gr := 0) -> Label: return stil.text(t, f, gr)
func kopf(t: String, f := PAPIER) -> Label: return stil.text(t, f, 34)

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

func kasten(ziel: Node, titel := "", f := FELD) -> VBoxContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", stil.kasten(f, 16, 14))
	ziel.add_child(p)
	var v := stil.stapel(10)
	p.add_child(v)
	if titel != "": v.add_child(stil.text(titel, PAPIER, 28))
	return v

func knopf(ziel: Node, t: String, tu: Callable, art := "still") -> Button:
	var b := stil.knopf(t, tu, art, 58)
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
	var f := GELB if an else FELD2
	for z in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(z, stil.kasten(f if z == "normal" else f.lightened(0.08), quer, 6))
	for z in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(z, GRUND if an else PAPIER)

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
	s.custom_minimum_size.y = 46
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.focus_mode = Control.FOCUS_NONE
	var spur := StyleBoxFlat.new()
	spur.bg_color = FELD2
	spur.content_margin_top = 6
	spur.content_margin_bottom = 6
	var voll := spur.duplicate()
	voll.bg_color = GELB
	s.add_theme_stylebox_override("slider", spur)
	s.add_theme_stylebox_override("grabber_area", voll)
	s.add_theme_stylebox_override("grabber_area_highlight", voll)
	s.add_theme_icon_override("grabber", _griff())
	s.add_theme_icon_override("grabber_highlight", _griff())
	v.add_child(s)
	s.value_changed.connect(func(x):
		w.text = zeig.call(x)
		tu.call(x))
	return s

static var _griffbild: ImageTexture
static func _griff() -> ImageTexture:
	if _griffbild == null:
		var i := Image.create(26, 38, false, Image.FORMAT_RGBA8)
		i.fill(PAPIER)
		_griffbild = ImageTexture.create_from_image(i)
	return _griffbild

# Name links, Wert rechts. hole gibt den Text oder [Text, Farbe].
func zeile(ziel: Node, name_: String, hole: Callable) -> void:
	var h := stil.reihe(8)
	ziel.add_child(h)
	h.add_child(text(name_, LEISE))
	var w := stil.text("", PAPIER, 0, false, false)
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
	f.custom_minimum_size.y = 62
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_theme_font_override("font", stil.textschrift)
	f.add_theme_font_size_override("font_size", 26)
	f.add_theme_color_override("font_color", PAPIER)
	f.add_theme_color_override("font_placeholder_color", LEISE)
	for z in ["normal", "focus"]: f.add_theme_stylebox_override(z, stil.kasten(FELD2, 16, 8))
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
			k.draw_string(f, Vector2(0, y + 8), GrowStil.komma(y1 * i / 2.0, 0 if y1 >= 10.0 else 1), HORIZONTAL_ALIGNMENT_RIGHT, 54, 20, LEISE)
		k.draw_string(f, Vector2(r.position.x, r.position.y + 20), " " + einheit, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, LEISE)
		k.draw_string(f, Vector2(r.position.x, k.size.y - 8), "Tag 0", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, LEISE)
		k.draw_string(f, Vector2(r.position.x, k.size.y - 8), "Tag %d" % roundi(x1), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x, 20, LEISE)
		for q in l:
			var pk := PackedVector2Array()
			for p in q[2]: pk.append(Vector2(r.position.x + r.size.x * p.x / x1, r.end.y - r.size.y * p.y / y1))
			if pk.size() > 1: k.draw_polyline(pk, q[1], 4.0)
			elif pk.size() == 1: k.draw_rect(Rect2(pk[0] - Vector2(3, 3), Vector2(6, 6)), q[1]))
	_frisch.append(func(): if is_instance_valid(k): k.queue_redraw())
	return k

# Farbige Namen unter einer Kurve.
func namen(ziel: Node, l: Array) -> void:
	var h := HFlowContainer.new()
	h.add_theme_constant_override("h_separation", 18)
	ziel.add_child(h)
	for x in l: h.add_child(stil.text(x[0], x[1], 0, false, false))

# Text zum Kopieren zeigen. Im Browser macht das die Seite, dort geht Kopieren wie gewohnt.
static func zeige_text(t: String, satz: String) -> bool:
	if not OS.has_feature("web") or JavaScriptBridge.get_interface("window").growText == null: return false
	var s := JavaScriptBridge.get_interface("window")
	s.growTextDaten = ""
	s.growText(t, satz)
	return true
