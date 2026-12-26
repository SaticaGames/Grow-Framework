class_name GrowBrett
extends PanelContainer

# Das Steckbrett: eine Spalte je Person, eine Karte je Arbeit.
#
# Gleiche Arbeiten in einem Raum stecken als eine Karte zusammen ("Ernten, Tisch 1 bis 6").
# Karte anklicken und dann die Person, oder die Karte hinüberziehen. Links steht, was noch
# offen ist, rechts sieht man sofort, wer schon voll ist.
#
#	var b := GrowBrett.neu(plan)
#	b.mache_selbst.connect(func(aufgaben, minuten): ...)   # Zeit vergehen lassen, dann plan.selbst()
#	b.zu.connect(...)

signal zu
signal mache_selbst(aufgaben: Array, minuten: float)
signal geaendert

const TAG_LANG := 480.0

var plan: GrowPlan
var wahl: Dictionary = {}
var kopfzeile := ""
var _spalten: HBoxContainer
var _hinweis: Label
var _seit := 0.0


static func neu(p: GrowPlan, kopf := "") -> GrowBrett:
	var b := GrowBrett.new()
	b.plan = p
	b.kopfzeile = kopf
	return b


func _ready() -> void:
	var s := GrowStil.an()
	add_theme_stylebox_override("panel", s.fenster())
	custom_minimum_size = Vector2(1480, 840)
	var v := s.stapel(16)
	add_child(v)
	var k := s.reihe(20)
	v.add_child(k)
	k.add_child(s.titel("Wer macht was?"))
	var kt := s.text(kopfzeile if kopfzeile != "" else "Karte anklicken oder ziehen, dann die Person.")
	kt.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	kt.size_flags_vertical = SIZE_FILL
	k.add_child(kt)
	k.add_child(s.knopf("Rest verteilen", func():
		var n := plan.verteile_alles()
		wahl = {}
		zeichne()
		sagt("Alles, was heute noch geht, ist verteilt." if n > 0 else "Es ist niemand mehr frei, der das kann.")
		geaendert.emit(), "handeln", 48))
	k.add_child(s.knopf("Schließen", func(): zu.emit(), "still", 48))
	_spalten = s.reihe(10)
	_spalten.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(_spalten)
	_hinweis = s.text("", s.hell, s.groesse + 2, true)
	_hinweis.custom_minimum_size.y = 30
	v.add_child(_hinweis)
	zeichne()
	sagt(_morgens())


func sagt(t: String) -> void: _hinweis.text = t

func _morgens() -> String:
	for p in plan.leute:
		if p.werkzeug and not p.werkzeug.sauber(): return "Die Schere von %s ist verseucht. Erst in Chlor, dann an die Pflanzen." % p.name
	return plan.kopf_zahl() + "."


func zeichne() -> void:
	for c in _spalten.get_children():
		_spalten.remove_child(c)
		c.queue_free()
	var alle := plan.gruppen()
	_spalte(null, alle)
	_spalte(plan.ich, alle)
	for p in plan.leute: _spalte(p, alle)


func _kann(p, g: Dictionary) -> bool: return p == null or p == plan.ich or g.art in p.kann


func _spalte(p, alle: Array) -> void:
	var s := GrowStil.an()
	var meine := alle.filter(func(g): return g.wer == p)
	var min_ := 0.0
	for g in meine: min_ += g.minuten
	var darf: bool = not wahl.is_empty() and wahl.wer != p and _kann(p, wahl)
	var f := s.flaeche(s.tief, 8, 8)
	f.size_flags_horizontal = SIZE_EXPAND_FILL
	f.custom_minimum_size.x = 100
	_spalten.add_child(f)
	var v := s.stapel(10)
	f.add_child(v)

	var kopf := s.flaeche(s.gewaehlt if darf else (s.brett if p == null else s.feld), 12, 10)
	kopf.mouse_filter = MOUSE_FILTER_STOP
	kopf.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	kopf.custom_minimum_size.y = 128
	v.add_child(kopf)
	var kv := s.stapel(5)
	kv.mouse_filter = MOUSE_FILTER_IGNORE
	kopf.add_child(kv)
	var sf := s.dunkel if darf else s.hell
	kv.add_child(s.titel("Noch offen" if p == null else p.name, sf, roundi(s.groesse * 1.8)))
	var b := s.text("Was heute ansteht" if p == null else ("Machst keine Fehler" if p == plan.ich else p.kurz()), sf, s.groesse - 1)
	b.size_flags_vertical = SIZE_EXPAND_FILL
	kv.add_child(b)
	var stunden: float = min_ + (p.stunden_heute * 60.0 if p else 0.0)
	if p: kv.add_child(s.balken(stunden / TAG_LANG, s.stufen[2] if stunden > TAG_LANG else (s.karte if darf else s.gewaehlt), s.tief, 10))
	kv.add_child(s.text(GrowStil.dauer(stunden) if p == null else "%d:%02d von 8 Std." % [int(stunden) / 60, int(stunden) % 60], sf, s.groesse - 1, true))
	kopf.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _stecke(p))
	_nimmt_an(f, p)
	_nimmt_an(kopf, p)

	var liste := s.stapel(10)
	var rolle := s.rolle(liste)
	v.add_child(rolle)
	_nimmt_an(rolle, p)
	for g in meine: liste.add_child(_karte(g, p))
	if p == plan.ich and p != null and not meine.is_empty():
		v.add_child(s.knopf("Jetzt machen", func(): _los(meine, min_), "handeln", 48))


func _karte(g: Dictionary, p) -> Control:
	var s := GrowStil.an()
	var st := clampi(g.dringend, 1, 3)
	var an: bool = not wahl.is_empty() and wahl.schluessel == g.schluessel
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = MOUSE_FILTER_STOP
	v.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	# Der breite Kopf hängt im Brett, wie bei einer echten Steckkarte.
	var o := PanelContainer.new()
	o.add_theme_stylebox_override("panel", s.kasten(s.stufen[st], 10, 3))
	o.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(o)
	var r := s.reihe(4)
	r.mouse_filter = MOUSE_FILTER_IGNORE
	o.add_child(r)
	r.add_child(s.text(s.stufen_wort[st], s.stufen_schrift[st], s.groesse - 1, true))
	r.add_child(s.text("%d min" % roundi(g.minuten), s.stufen_schrift[st], s.groesse - 1, true, false))
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 7)
	m.add_theme_constant_override("margin_right", 7)
	m.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(m)
	var u := s.flaeche(s.gewaehlt if an else s.karte, 10, 8)
	u.mouse_filter = MOUSE_FILTER_IGNORE
	m.add_child(u)
	var uv := s.stapel(2)
	uv.mouse_filter = MOUSE_FILTER_IGNORE
	u.add_child(uv)
	uv.add_child(s.titel(g.titel, s.dunkel, roundi(s.groesse * 1.45), true))
	uv.add_child(s.text(g.wo, s.dunkel, s.groesse - 1))
	v.gui_input.connect(func(e):
		if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not get_viewport().gui_is_dragging():
			if an:
				wahl = {}
				sagt("Karte zurückgesteckt.")
			elif not wahl.is_empty() and wahl.wer != p:
				_stecke(p)
				return
			else:
				wahl = g
				sagt("%s: %s. Wer übernimmt das?" % [g.titel, g.wo])
			zeichne.call_deferred())
	v.set_drag_forwarding(func(_o):
		var bild := s.schild(st, g.titel)
		v.set_drag_preview(bild)
		return {"grow_karte": g},
		func(_o, d): return d is Dictionary and d.has("grow_karte") and _kann(p, d.grow_karte),
		func(_o, d):
			wahl = d.grow_karte
			_stecke.call_deferred(p))
	return v


func _nimmt_an(c: Control, p) -> void:
	c.set_drag_forwarding(Callable(),
		func(_o, d): return d is Dictionary and d.has("grow_karte") and _kann(p, d.grow_karte),
		func(_o, d):
			wahl = d.grow_karte
			_stecke.call_deferred(p))


func _stecke(p) -> void:
	if wahl.is_empty():
		sagt("Nimm zuerst eine Karte.")
		return
	if not _kann(p, wahl):
		sagt("%s kann das nicht: %s." % [p.name, wahl.titel])
		return
	for a in wahl.aufgaben: plan.verteile(a, p)
	if p == null: sagt("%s ist wieder offen." % wahl.titel)
	elif p == plan.ich: sagt("Du machst %s. Drück „Jetzt machen“, wenn du loslegst." % wahl.titel)
	elif p.patzer(wahl.art) > 0.25: sagt("%s macht %s. Schau danach nach, ob es gut wurde." % [p.name, wahl.titel])
	else: sagt("%s macht %s." % [p.name, wahl.titel])
	wahl = {}
	zeichne()
	geaendert.emit()


func _los(meine: Array, minuten: float) -> void:
	var l := []
	for g in meine: l.append_array(g.aufgaben)
	if mache_selbst.get_connections().is_empty(): for a in l: plan.selbst(a, a.rest())
	else: mache_selbst.emit(l, minuten)
	if is_inside_tree():
		zeichne()
		sagt("Erledigt, das waren %s." % GrowStil.dauer(minuten))


# Die Leute arbeiten weiter, während man davorsteht. Also ab und zu nachziehen.
func _process(d: float) -> void:
	_seit += d
	if _seit < 2.0 or not wahl.is_empty() or get_viewport().gui_is_dragging(): return
	_seit = 0.0
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): return
	zeichne()
