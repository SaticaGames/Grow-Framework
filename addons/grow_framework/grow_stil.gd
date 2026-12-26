class_name GrowStil
extends RefCounted

# Das Aussehen aller Fenster im Framework, an einer Stelle.
#
# Pult, Steckbrett, Topfschild und Lupe holen Farben und Schriften nur von hier. Ein Spiel
# baut sich einen eigenen Stil und setzt ihn einmal beim Start:
#
#	var s := GrowStil.new()
#	s.brett = Color("#143a30")
#	s.titelschrift = load("res://assets/schrift/jersey.woff2")
#	GrowStil.setze(s)
#
# Ohne eigenen Stil sieht alles aus wie bisher: dunkles Aubergine mit Gelb.

var brett := Color("#1d1b24")         # Hintergrund der Fenster
var tief := Color("#131118")          # vertiefte Felder auf dem Brett
var feld := Color("#34303e")          # Köpfe und stille Knöpfe auf dem Brett
var karte := Color("#f1e8d2")         # helle Karten
var karte_feld := Color("#d8ccb0")    # leise Flächen auf hellen Karten
var hell := Color("#f1e8d2")          # Schrift auf dunkel
var dunkel := Color("#1d1b24")        # Schrift auf hell
var handeln := Color("#3a5a9a")       # der wichtigste Knopf
var handeln_schrift := Color("#ffffff")
var gewaehlt := Color("#f0c020")      # gewählt, und Licht
var gut := Color("#8fd07a")
# Weiß ist leicht, Orange mittel, Rot stark. Dazu steht immer ein Wort.
var stufen: Array[Color] = [Color("#8fd07a"), Color("#ffffff"), Color("#ff9a2e"), Color("#d8321f")]
var stufen_schrift: Array[Color] = [Color("#1d1b24"), Color("#1d1b24"), Color("#1d1b24"), Color("#ffffff")]
var stufen_wort: Array[String] = ["Gesund", "Hat Zeit", "Heute", "Sofort"]
var wasser := Color("#3f74c8")
var reife := Color("#2d7a3a")
# Eigenes Bild auf dem Topfschild, z.B. eine Samentüte: func(feld: Control, sorte: GrowSorte)
var kachel := Callable()

var textschrift: Font = null          # leer: die Schrift des Projekts
var fettschrift: Font = null
var titelschrift: Font = null
var groesse := 18                     # Grundgröße, alles andere hängt daran
var titel_mass := 1.0                 # breite Titelschriften brauchen weniger, z. B. 0.7
var kontur := 0                       # Tuschelinie um Karten und Knöpfe, 0 für keine
var kontur_farbe := Color("#17120f")
var rahmen: StyleBox = null           # eigener Fensterrahmen, leer: einfache Fläche
var luft_oben := 0                    # manche Schriften sitzen zu hoch, das gleicht es aus

static var _jetzt: GrowStil = null

static func an() -> GrowStil:
	if _jetzt == null: _jetzt = GrowStil.new()
	return _jetzt

static func setze(s: GrowStil) -> void: _jetzt = s


# --- Bausteine -----------------------------------------------------------------
func kasten(f: Color, quer := 12, hoch := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = f
	if kontur > 0 and f != brett and f != tief:
		s.set_border_width_all(kontur)
		s.border_color = kontur_farbe
		quer = maxi(quer, kontur)
		hoch = maxi(hoch, kontur)
	s.content_margin_left = quer
	s.content_margin_right = quer
	s.content_margin_top = hoch + luft_oben
	s.content_margin_bottom = hoch - mini(luft_oben, hoch)
	return s

func flaeche(f: Color, quer := 12, hoch := 8) -> PanelContainer:
	var p := PanelContainer.new()
	var s := kasten(f, quer, hoch)
	s.content_margin_top = maxi(hoch, s.border_width_top)
	s.content_margin_bottom = maxi(hoch, s.border_width_top)
	p.add_theme_stylebox_override("panel", s)
	return p

# Der Rahmen um ein ganzes Fenster.
func fenster(quer := 26, hoch := 22) -> StyleBox:
	var s: StyleBox = rahmen.duplicate() if rahmen else kasten(brett, quer, hoch)
	s.content_margin_left = quer
	s.content_margin_right = quer
	s.content_margin_top = hoch
	s.content_margin_bottom = hoch
	return s

func text(t: String, f := hell, gr := 0, fett := false, umbruch := true) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", gr if gr > 0 else groesse)
	l.add_theme_color_override("font_color", f)
	var sch: Font = fettschrift if fett and fettschrift else textschrift
	if sch: l.add_theme_font_override("font", sch)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if umbruch:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

# Namen und Zahlen in der Titelschrift.
func titel(t: String, f := hell, gr := 0, umbruch := false) -> Label:
	var l := text(t, f, roundi((gr if gr > 0 else groesse * 2.8) * titel_mass), true, umbruch)
	if titelschrift: l.add_theme_font_override("font", titelschrift)
	l.add_theme_constant_override("line_spacing", -4)
	return l

# art: "handeln", "still" (auf dem Brett), "karte" (auf hellen Karten), "gewaehlt", "hell"
func knopf(t: String, tu: Callable, art := "still", hoehe := 44) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = hoehe
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", groesse)
	var sch: Font = fettschrift if fettschrift else textschrift
	if sch: b.add_theme_font_override("font", sch)
	var f: Color = {"handeln": handeln, "karte": karte_feld, "gewaehlt": gewaehlt, "hell": karte}.get(art, feld)
	var s: Color = {"handeln": handeln_schrift, "karte": dunkel, "gewaehlt": dunkel, "hell": dunkel}.get(art, hell)
	for z in ["normal", "hover", "pressed"]:
		var g := f
		if z == "hover": g = f.lightened(0.14) if f.get_luminance() < 0.6 else f.darkened(0.08)
		if z == "pressed": g = f.darkened(0.15)
		b.add_theme_stylebox_override(z, kasten(g, 16, 6))
	b.add_theme_stylebox_override("disabled", kasten(Color(f, 0.35), 16, 6))
	for z in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(z, s)
	b.add_theme_color_override("font_disabled_color", Color(s, 0.6))
	b.pressed.connect(tu)
	return b

# Das farbige Schild mit Wort: Gesund, Hat Zeit, Heute, Sofort.
func schild(stufe: int, wort := "") -> PanelContainer:
	var i := clampi(stufe, 0, 3)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", kasten(stufen[i], 10, 3))
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.add_child(text(wort if wort != "" else stufen_wort[i], stufen_schrift[i], groesse - 1, true, false))
	return p

func balken(wert: float, f: Color, grund := karte_feld, hoehe := 14) -> Control:
	var k := Control.new()
	k.custom_minimum_size = Vector2(40, hoehe)
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.draw.connect(func():
		k.draw_rect(Rect2(Vector2.ZERO, k.size), grund)
		k.draw_rect(Rect2(0, 0, roundf(k.size.x * clampf(wert, 0.0, 1.0)), k.size.y), f))
	return k

# In fünf Kästchen, wie auf dem Topfschild. Auf einen Blick zählbar.
func kaestchen(wert: float, f: Color, grund := karte_feld, zahl := 5) -> Control:
	var k := Control.new()
	k.custom_minimum_size = Vector2(zahl * 18, 14)
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.draw.connect(func():
		var b := (k.size.x - (zahl - 1) * 4.0) / zahl
		var voll := ceili(clampf(wert, 0.0, 1.0) * zahl - 0.05)
		for i in zahl: k.draw_rect(Rect2(roundf(i * (b + 4.0)), 0, roundf(b), k.size.y), f if i < voll else grund))
	return k

# Skala mit gutem Bereich und einem Strich für jetzt. hole gibt [jetzt, gut_von, gut_bis].
func skala(lo: float, hi: float, hole: Callable) -> Control:
	var k := Control.new()
	k.custom_minimum_size = Vector2(80, 26)
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.draw.connect(func():
		var w: Array = hole.call()
		var x := func(v: float) -> float: return roundf(clampf((v - lo) / (hi - lo), 0.0, 1.0) * k.size.x)
		k.draw_rect(Rect2(0, 5, k.size.x, 16), feld)
		k.draw_rect(Rect2(x.call(w[1]), 5, x.call(w[2]) - x.call(w[1]), 16), gut)
		var j: float = clampf(x.call(w[0]) - 4.0, 0.0, k.size.x - 8.0)
		k.draw_rect(Rect2(j - 2, 0, 12, 26), brett)
		k.draw_rect(Rect2(j, 1, 8, 24), hell))
	return k

func reihe(abstand := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", abstand)
	return h

func stapel(abstand := 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", abstand)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return v

# Rollbarer Bereich, damit kein Fenster mehr aus dem Bildschirm läuft.
func rolle(inhalt: Control) -> ScrollContainer:
	var r := ScrollContainer.new()
	r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inhalt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(inhalt)
	return r

func platz() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func komma(x: float, stellen := 1) -> String: return ("%.*f" % [stellen, x]).replace(".", ",")
static func tausend(x: float) -> String:
	var s := str(roundi(absf(x)))
	var t := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0: t += "."
		t += s[i]
	return ("−" if x < -0.5 else "") + t
static func dauer(minuten: float) -> String:
	var m := roundi(minuten)
	if m < 60: return "%d Min." % m
	return "%d Std." % (m / 60) if m % 60 == 0 else "%d Std. %d Min." % [m / 60, m % 60]
