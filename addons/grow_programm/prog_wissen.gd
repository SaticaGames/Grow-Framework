class_name ProgWissen
extends ProgBlick
# Nachschlagen: suchen oder nach Gebiet blättern.

var _feld: LineEdit
var _liste: Container
var _links: Container      # am PC: Suche und Gebiete
var _gebiet_jetzt := ""
var _gebiet_knoepfe := {}
const FARBE := {"gemessen": GRUEN, "fachwissen": BLAU, "praxis": GELB, "offen": ROT}

func baue() -> void:
	add_child(kopf("Wissen"))
	var t := zwei(self, 0.24, false, [1, 2])
	_links = t[0]
	_liste = t[1]
	var k := stil.stapel(8)
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_links.add_child(k)
	_feld = eingabe(k, "Suchen: Milben, gelbe Blätter ...", "", func(t2): _suche(t2))
	_gebietsliste = stil.stapel(6)
	k.add_child(_gebietsliste)
	umbau()

var _gebietsliste: VBoxContainer
func umbau() -> void:
	leer(_gebietsliste)
	_gebiet_knoepfe = {}
	_gebietsliste.visible = breit
	if breit:
		for g in GrowWissen.GRUPPEN:
			var n: String = g
			var b := knopf(_gebietsliste, "%s (%d)" % [n, GrowWissen.gruppe(n).size()], func(): _gebiet(n))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			_gebiet_knoepfe[n] = b
	_gebiete()

func suche_an() -> void:
	_feld.grab_focus()
	_feld.select_all()

func zurueck() -> bool:
	if _feld.text == "" and (breit or _gebiet_jetzt == ""): return false
	_feld.text = ""
	_gebiete()
	return true

func _markiere() -> void: for n in _gebiet_knoepfe: _faerbe(_gebiet_knoepfe[n], n == _gebiet_jetzt)

func _suche(t: String) -> void:
	if t.strip_edges().length() < 2:
		_gebiete()
		return
	leer(_liste)
	_gebiet_jetzt = ""
	_markiere()
	var l := GrowWissen.suche(t)
	if l.is_empty(): _liste.add_child(text("Dazu steht nichts drin. Versuch ein anderes Wort.", LEISE))
	for i in l.size(): _eintrag(l[i], i == 0)

func _gebiete() -> void:
	if breit:
		_gebiet(GrowWissen.GRUPPEN[0])
		return
	_gebiet_jetzt = ""
	leer(_liste)
	_liste.add_child(text("%d Einträge. Bei jedem steht, wie sicher er ist." % GrowWissen.alle().size(), LEISE))
	var r := reihen(_liste, 2)
	for g in GrowWissen.GRUPPEN:
		var n: String = g
		knopf(r, "%s (%d)" % [n, GrowWissen.gruppe(n).size()], func(): _gebiet(n))

func _gebiet(g: String) -> void:
	neu_von_oben(_liste)
	_gebiet_jetzt = g
	_markiere()
	if not breit: knopf(_liste, "Alle Gebiete", _gebiete)
	_liste.add_child(kopf(g, GELB))
	for e in GrowWissen.gruppe(g): _eintrag(e, false)

func _eintrag(e: Dictionary, offen: bool) -> void:
	if breit:
		# Am PC ist Platz, da steht alles gleich offen da.
		_text(kasten(_liste, e.titel), e)
		return
	var v := kasten(_liste)
	var innen := stil.stapel(8)
	var b := stil.knopf(e.titel, func(): innen.visible = not innen.visible, "karte", 44)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for z in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(z, ProgAussehen.flaeche(FELD, 0, 4))
	for z in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(z, PAPIER)
	b.add_theme_font_size_override("font_size", ProgAussehen.KASTENTITEL)
	v.add_child(b)
	v.add_child(innen)
	innen.visible = offen
	_text(innen, e)

func _text(innen: Node, e: Dictionary) -> void:
	innen.add_child(text(e.text))
	innen.add_child(text(GrowWissen.SICHER[e.sicher] + (". " + e.quelle if e.quelle != "" else ""), FARBE[e.sicher]))
