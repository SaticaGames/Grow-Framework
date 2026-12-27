class_name ProgWissen
extends ProgBlick
# Nachschlagen: suchen oder nach Gebiet blättern.

var _feld: LineEdit
var _liste: VBoxContainer
const FARBE := {"gemessen": GRUEN, "fachwissen": BLAU, "praxis": GELB, "offen": ROT}

func baue() -> void:
	add_child(kopf("Wissen"))
	_feld = LineEdit.new()
	_feld.placeholder_text = "Suchen, zum Beispiel: Milben, gelbe Blätter, VPD"
	_feld.custom_minimum_size.y = 62
	_feld.add_theme_font_override("font", stil.textschrift)
	_feld.add_theme_font_size_override("font_size", 26)
	_feld.add_theme_color_override("font_color", PAPIER)
	_feld.add_theme_color_override("font_placeholder_color", LEISE)
	for z in ["normal", "focus"]: _feld.add_theme_stylebox_override(z, stil.kasten(FELD, 16, 8))
	_feld.text_changed.connect(func(t): _suche(t))
	add_child(_feld)
	_liste = stil.stapel(12)
	add_child(_liste)
	_gebiete()

func _suche(t: String) -> void:
	if t.strip_edges().length() < 2:
		_gebiete()
		return
	leer(_liste)
	var l := GrowWissen.suche(t)
	if l.is_empty(): _liste.add_child(text("Dazu steht nichts drin. Versuch ein anderes Wort.", LEISE))
	for i in l.size(): _eintrag(l[i], i == 0)

func _gebiete() -> void:
	leer(_liste)
	_liste.add_child(text("%d Einträge. Bei jedem steht, wie sicher er ist." % GrowWissen.alle().size(), LEISE))
	var r := reihen(_liste, 2)
	for g in GrowWissen.GRUPPEN:
		var n: String = g
		knopf(r, "%s (%d)" % [n, GrowWissen.gruppe(n).size()], func(): _gebiet(n))

func _gebiet(g: String) -> void:
	leer(_liste)
	knopf(_liste, "Alle Gebiete", _gebiete)
	_liste.add_child(kopf(g, GELB))
	for e in GrowWissen.gruppe(g): _eintrag(e, false)

func _eintrag(e: Dictionary, offen: bool) -> void:
	var v := kasten(_liste)
	var innen := stil.stapel(8)
	var b := stil.knopf(e.titel, func(): innen.visible = not innen.visible, "karte", 44)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for z in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(z, stil.kasten(FELD, 0, 4))
	for z in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(z, PAPIER)
	b.add_theme_font_size_override("font_size", 28)
	v.add_child(b)
	v.add_child(innen)
	innen.visible = offen
	innen.add_child(text(e.text))
	innen.add_child(text(GrowWissen.SICHER[e.sicher] + (". " + e.quelle if e.quelle != "" else ""), FARBE[e.sicher]))
