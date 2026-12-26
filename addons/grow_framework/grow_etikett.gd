class_name GrowEtikett
extends VBoxContainer

# Das Topfschild. Schaut man eine Pflanze oder einen Tisch an, steht hier das Wichtigste:
# Sorte, Wasser, Reife und das auffälligste Zeichen. Mehr nicht. Für den Rest gibt es die Lupe.
#
#	var e := GrowEtikett.new()
#	hud.add_child(e)
#	e.zeige(tisch)        # oder eine GrowPflanze, oder null zum Verstecken

var ziel = null
var _kopf: Label
var _tag: Label
var _name: Label
var _werte := [0.0, 0.0]
var _balken: Array[Control] = []
var _zeichen: Label
var _zeichenfeld: PanelContainer
var _tasten: HBoxContainer
var _seit := 1.0
var _bild: Control


func _ready() -> void:
	var s := GrowStil.an()
	add_theme_constant_override("separation", 0)
	custom_minimum_size.x = 340
	mouse_filter = MOUSE_FILTER_IGNORE
	var k := PanelContainer.new()
	k.add_theme_stylebox_override("panel", s.kasten(s.handeln, 14, 5))
	add_child(k)
	var kr := s.reihe()
	k.add_child(kr)
	_kopf = s.text("", s.handeln_schrift, 0, true)
	_tag = s.text("", s.handeln_schrift, 0, true, false)
	kr.add_child(_kopf)
	kr.add_child(_tag)
	if s.kachel.is_valid():
		var bild: = Control.new()
		bild.custom_minimum_size.y = 190
		bild.draw.connect( func():
			bild.draw_rect(Rect2(Vector2.ZERO, bild.size), s.karte)
			if is_instance_valid(ziel): s.kachel.call(bild, ziel.sorte))
		add_child(bild)
		_bild = bild
	var f := s.flaeche(s.karte, 14, 12)
	add_child(f)
	var v := s.stapel(9)
	f.add_child(v)
	_name = s.titel("", s.dunkel, roundi(s.groesse * 2.3))
	v.add_child(_name)
	for i in 2:
		var r := s.reihe()
		v.add_child(r)
		var l := s.text(["Wasser", "Blüte"][i], s.dunkel, 0, false, false)
		l.custom_minimum_size.x = s.groesse * 4.0
		r.add_child(l)
		var b := Control.new()
		b.custom_minimum_size = Vector2(80, 14)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.size_flags_vertical = SIZE_SHRINK_CENTER
		var farbe := [s.wasser, s.reife][i] as Color
		b.draw.connect(func():
			var breit := (b.size.x - 16.0) / 5.0
			var voll := ceili(clampf(_werte[i], 0.0, 1.0) * 5.0 - 0.05)
			for n in 5: b.draw_rect(Rect2(roundf(n * (breit + 4.0)), 0, roundf(breit), 14), farbe if n < voll else s.karte_feld))
		r.add_child(b)
		_balken.append(b)
	_zeichenfeld = PanelContainer.new()
	v.add_child(_zeichenfeld)
	_zeichen = s.text("", s.dunkel, 0, true)
	_zeichenfeld.add_child(_zeichen)
	_tasten = s.reihe(18)
	_tasten.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(_tasten)
	# Die Spitze, mit der das Schild im Topf steckt.
	var sp := Control.new()
	sp.custom_minimum_size.y = 27
	sp.draw.connect(func():
		for i in 3: sp.draw_rect(Rect2((i + 1) * 18.0, i * 9.0, sp.size.x - (i + 1) * 36.0, 9.0), s.karte))
	add_child(sp)
	visible = ziel != null


# Was man hier tun kann: [["E", "Lupe"], ["F", "Gießen"]]
func tasten(l: Array) -> void:
	var s := GrowStil.an()
	for c in _tasten.get_children(): c.queue_free()
	for x in l:
		var r := s.reihe(8)
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", s.kasten(s.dunkel, 9, 3))
		p.add_child(s.text(x[0], s.karte, 0, true, false))
		r.add_child(p)
		var t := s.text(x[1], s.dunkel, 0, false, false)
		t.size_flags_vertical = SIZE_SHRINK_CENTER
		r.add_child(t)
		_tasten.add_child(r)


func zeige(z) -> void:
	if z == ziel and visible == (z != null): return
	ziel = z
	_seit = 1.0
	visible = z != null
	if visible: _frisch()


func _process(d: float) -> void:
	_seit += d
	if visible and _seit > 0.4: _frisch()


func _frisch() -> void:
	_seit = 0.0
	if not is_instance_valid(ziel) or _name == null: return
	var s := GrowStil.an()
	var p: GrowPflanze = null
	var probleme: Array = []
	var ort := ""
	if ziel is GrowTisch:
		if ziel.muster.is_empty():
			visible = false
			return
		p = ziel.schlimmste()
		ort = ziel.anzeige()
		for x in ziel.probleme(): probleme.append([x.was, x.stufe])
		_werte = [ziel.mittel("wasser") / 100.0, ziel.bluete()]
	else:
		p = ziel
		ort = p.raum().anzeige() if p.raum() else "Deine Pflanze"
		probleme = p.probleme()
		_werte = [p.wasser / 100.0, p.bluete]
	_kopf.text = ort
	_tag.text = "Tag %d" % maxi(1, int(p.alter))
	if _bild and _name.text != p.sorte.name: _bild.queue_redraw()
	_name.text = p.sorte.name
	for b in _balken: b.queue_redraw()
	var schlimm := ["", 0]
	for x in probleme: if int(x[1]) > int(schlimm[1]): schlimm = x
	var st := int(schlimm[1])
	_zeichenfeld.add_theme_stylebox_override("panel", s.kasten(s.stufen[st], 12, 4))
	_zeichen.add_theme_color_override("font_color", s.stufen_schrift[st])
	_zeichen.text = String(schlimm[0]) if st > 0 else (p.trichome() if p.bluete >= 0.85 else "Nichts Auffälliges")
