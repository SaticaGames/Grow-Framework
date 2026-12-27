class_name ProgPflanze
extends ProgBlick
# Das Zelt: eine oder mehrere Pflanzen wachsen lassen, eingreifen, ansehen, was passiert.

const SORTEN := ["white_widow", "super_lemon_haze", "the_church", "great_white_shark", "super_bud", "spree_kush", "hinterhof_haze", "kesselkraut", "beldia"]
const REITER := [["zustand", "Zustand"], ["steuern", "Steuern"], ["anteil", "Blatt und Blüte"], ["duft", "Duft, Erbgut"], ["tiere", "Schädlinge"], ["verlauf", "Verlauf"]]
var sim: ProgSim = null
var kammer := ProgKammer.new()
var bild := TextureRect.new()
const GAENGE := [[0.5, "Langsam"], [3.0, "Schnell"], [12.0, "Turbo"]]
signal lauf_fertig(spur: GrowSpur)       # ein Verlauf, der sonst weg wäre
signal auswerten
var tempo := 3.0             # Pflanzentage je Sekunde
var richtung := 0            # 1 läuft, 0 steht, -1 spult zurück
var _bis_reif := false       # läuft so schnell es geht bis zur Ernte
var _spul := 0.0             # Tag, an dem man beim Spulen gerade ist
var eigene := []             # Sorten aus der Zucht: [{"sorte", "genom", "saat"}]
var _jetzt := "zustand"
var _inhalt: Container
var _reiter_reihe: GridContainer
var _oben: Label
var _unten: Label
var _tempo_reihe: Control
var _leiste: HSlider         # Zeitleiste
var _zeit: Label
var _knoepfe := {}
var _neu_ab: Button
var _zieht := false
var _reiter := {}
var _uhr := 0.0
var _teiler := BoxContainer.new()
var _anzeige := 0.0
var _malen := 0.0
var _probe := ""
var _meldung := ""
var _nachricht := "-"
var _nachricht_bis := 0.0
var _sorte := "white_widow"
var _substrat := "erde"
var _topf := 11.0
var _zelt := {"art": "zelt", "b": 1.0, "t": 1.0, "h": 2.0}      # für den nächsten Anbau, in Metern
var _anzahl := 1
var _ansicht := "zelt"       # zelt, nah, oben
var _alle := true            # Handgriffe gelten für alle Pflanzen oder nur für die gewählte
var _dreh := 0.35            # wie das Zelt gerade gedreht ist
var _schwenk := 0.0
var _zieh := -1.0            # Zeit, seit jemand das Zelt mit dem Finger dreht
var _kammer_ist := ""
var _sicht := {}             # Knöpfe für die Ansicht
var _pfeile := []
var _form := "frei"          # wie die nächste Pflanze wächst: frei, lst, netz
var _netz_hoch := 25.0       # cm
var _masche := 8.0           # cm
var _nur_holz := false

# Beim Wechsel des Aussehens zieht die Pflanze mit um: abgeben() auf der alten Seite, dann baut die neue sie ein.
static var _umzug := {}
func abgeben() -> void:
	for v in sim.ereignis.get_connections(): sim.ereignis.disconnect(v.callable)
	sim.get_parent().remove_child(sim)
	_umzug = {"sim": sim, "tempo": tempo, "richtung": richtung, "sorte": _sorte, "substrat": _substrat, "topf": _topf, "zelt": _zelt, "zahl": _anzahl, "ansicht": _ansicht, "alle": _alle, "form": _form, "netz": [_netz_hoch, _masche], "jetzt": _jetzt, "gewarnt": _gewarnt, "probe": _probe}

func baue() -> void:
	var u := _umzug
	_umzug = {}
	sim = u.sim if u else ProgSim.new()
	sim.fest = true
	sim.sichern = true
	sim.rechne_chemie = true
	kammer.baue(270, 230)
	add_child(kammer)
	kammer.stelle_hinein(sim)
	GrowBild.ruhig = true
	GrowBild.fein = true
	bild.texture = kammer.get_texture()
	bild.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bild.custom_minimum_size.y = 330
	bild.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bild.clip_contents = true
	_teiler.vertical = true
	_teiler.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_teiler.add_theme_constant_override("separation", 12)
	add_child(_teiler)
	var links := stil.stapel(12)
	var rechts := stil.stapel(12)
	_teiler.add_child(links)
	_teiler.add_child(rechts)
	links.add_child(bild)
	# Hochkant steht das Bild oben, quer daneben.
	links.size_flags_stretch_ratio = 0.42
	rechts.size_flags_stretch_ratio = 0.58
	bild.resized.connect(func(): kammer.size = Vector2i(maxi(120, int(bild.size.x / 1.5)), maxi(120, int(bild.size.y / 1.5))))
	_oben = stil.text("", Color("fff6ea"), ProgAussehen.ERGEBNIS)
	_oben.position = Vector2(14, 8)
	_oben.add_theme_color_override("font_outline_color", Color("10131c"))
	_oben.add_theme_constant_override("outline_size", 10)
	_oben.autowrap_mode = TextServer.AUTOWRAP_OFF
	bild.add_child(_oben)
	_unten = stil.text("", Color("ffcf3f"), ProgAussehen.TEXT)
	_unten.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_unten.offset_left = 14; _unten.offset_right = -14; _unten.offset_top = -72; _unten.offset_bottom = -8
	_unten.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_unten.add_theme_color_override("font_outline_color", Color("10131c"))
	_unten.add_theme_constant_override("outline_size", 10)
	bild.add_child(_unten)
	_baue_sicht()
	_baue_zeit(links)
	var r := reihen(rechts, 3)
	_reiter_reihe = r
	for x in REITER:
		var id: String = x[0]
		_reiter[id] = knopf(r, x[1], func(): zeige(id))
	_inhalt = seite(rechts, 2, 340)
	umbau()
	get_viewport().size_changed.connect(umbau, CONNECT_DEFERRED)
	sim.ereignis.connect(func(t, st): if st >= 2:
		_meldung = "Tag %d: %s" % [int(sim.tag), t]
		_nachricht = _meldung
		_nachricht_bis = sim.tag + 6.0)
	if not u:
		neue_pflanze("white_widow")
		return
	_sorte = u.sorte; _substrat = u.substrat; _topf = u.topf; _zelt = u.zelt; _anzahl = u.zahl; _ansicht = u.ansicht; _alle = u.alle; _form = u.form; _netz_hoch = u.netz[0]; _masche = u.netz[1]; _gewarnt = u.gewarnt; _probe = u.probe
	tempo = u.tempo
	for i in GAENGE.size(): _faerbe(_tempo_reihe.get_child(i), GAENGE[i][0] == tempo)
	laufe(u.richtung)
	zeige(u.jetzt)

# Am PC füllt die Pflanze die linke Hälfte, die Reiter stehen in einer Reihe.
func umbau() -> void:
	_teiler.vertical = not breit
	_teiler.add_theme_constant_override("separation", ProgAussehen.LUFT * 2 if breit else ProgAussehen.LUFT)
	# So hoch wie das Fenster, damit die Tempo-Knöpfe darunter noch zu sehen sind.
	bild.custom_minimum_size.y = clampf(get_viewport_rect().size.y - 2 * ProgAussehen.RAND_PC - 3 * ProgAussehen.H_KNOPF[1] - 66 - 4 * ProgAussehen.LUFT, 330.0, 820.0) if breit else 400.0
	_reiter_reihe.columns = 6 if breit else 3

func auf() -> void: kammer.render_target_update_mode = SubViewport.UPDATE_ALWAYS
func zu() -> void: kammer.render_target_update_mode = SubViewport.UPDATE_DISABLED

func neue_pflanze(id: String, genom := {}, saat := 0) -> void:
	if sim.spur and sim.spur.tage() > 14: lauf_fertig.emit(sim.spur)
	sim.spur = null
	randomize()
	_sorte = id
	var s: GrowSorte
	if id.begins_with("eigen"): 
		var e: Dictionary = eigene[int(id.trim_prefix("eigen"))]
		s = e.sorte; genom = e.genom; saat = e.saat
	else: s = load("res://addons/grow_framework/sorten/%s.tres" % id)
	sim.zelt = _zelt.duplicate()
	sim.zahl = mini(_anzahl, GrowZelt.hoechstens(_zelt.b, _zelt.t, _topf, ProgSim.HOECHSTENS))
	sim.starte(s, _substrat, _topf, saat, genom)
	if _form != "frei": sim.jede(func():
		if p().bau == null: p().baue_auf()
		_forme(_form))
	_meldung = ""
	_probe = ""
	_bis_reif = false
	laufe(1)
	zeige(_jetzt)

func p() -> GrowPflanze: return sim.pflanze if sim.pflanze and is_instance_valid(sim.pflanze) and sim.ernte == null else null

func _process(d: float) -> void:
	if not is_visible_in_tree(): return
	if richtung != 0 and not _zieht: _bewege(d)
	if richtung == 1 and not sim.im_rueckblick():
		# Fertig ist fertig: anhalten, damit niemand die Ernte verpasst.
		if p() and sim.reife() >= 1.03 and not _gewarnt:
			_gewarnt = true
			_bis_reif = false
			_halt("Reif. Jetzt ernten oder weiter zusehen, was passiert.")
		if p() and p().bluete < 0.5: _gewarnt = false
	_malen -= d
	if _malen <= 0.0 and (p() or sim.zahl > 1):
		var t1 := Time.get_ticks_msec()
		_richte_kammer()
		var nah := kammer.ansicht == "nah"
		# Von Weitem reicht bei vielen Pflanzen die einfache Zeichnung.
		sim.jede(func(): if p():
			p().nur_holz = _nur_holz
			p().grob = not nah and sim.zahl > 4)
		GrowBild.netz_malen = nah
		sim.zeichne(nah)
		# Beim Spulen öfter malen, aber nur so oft, wie das Gerät es schafft.
		var kostet := (Time.get_ticks_msec() - t1) * 0.003
		_malen = clampf(kostet, 0.07, 0.45) if sim.im_rueckblick() else clampf(kostet, 0.45, 2.0)
		if sim.zahl > 1 and not nah: _malen = minf(_malen, 0.25 if not sim.im_rueckblick() else 0.07)
		var an: bool = sim.raum.licht_an() or tempo > 1.0 or sim.im_rueckblick()
		kammer.licht(clampf(sim.licht, 60.0, 1500.0) if an else 60.0)
		if nah: kammer.blick(maxf(0.10, sim.hoehe()))
		else: kammer.zelt.leuchte(1.0 if an else 0.0)
	_drehe(d)
	_anzeige -= d
	if _anzeige <= 0.0:
		_anzeige = 0.15 if sim.im_rueckblick() else 0.4
		_kopfzeile()
		frische()

var _gewarnt := false
func _halt(t: String) -> void:
	laufe(0)
	_meldung = t

# --- Zeit: laufen, spulen, springen ------------------------------------------------------------
func _bild_knopf(ziel: Node, id: String, tu: Callable, hilfe: String) -> Button:
	var b := knopf(ziel, "", tu)
	b.icon = ProgAussehen.bild(id, ProgAussehen.schrift_art("still"))
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.tooltip_text = hilfe
	b.set_meta("bild", id)
	_knoepfe[id] = b
	return b

func _baue_zeit(ziel: Node) -> void:
	var v := stil.stapel(4)
	ziel.add_child(v)
	_zeit = stil.text("", PAPIER, ProgAussehen.TEXT)
	v.add_child(_zeit)
	_leiste = HSlider.new()
	_leiste.min_value = 0
	_leiste.max_value = 7
	_leiste.step = 1
	_hoehe(_leiste, ProgAussehen.H_REGLER)
	_leiste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_leiste.focus_mode = Control.FOCUS_NONE
	_leiste.scrollable = false
	_leiste.add_theme_stylebox_override("slider", ProgAussehen.spur(false))
	for z in ["grabber_area", "grabber_area_highlight"]: _leiste.add_theme_stylebox_override(z, ProgAussehen.spur(true))
	for z in ["grabber", "grabber_highlight"]: _leiste.add_theme_icon_override(z, ProgAussehen.griff())
	_leiste.draw.connect(_male_leiste)
	_leiste.drag_started.connect(func(): _zieht = true)
	_leiste.drag_ended.connect(func(_x):
		_zieht = false
		laufe(0)
		_angekommen())
	_leiste.value_changed.connect(func(x):
		_bis_reif = false
		_springe(x))
	v.add_child(_leiste)
	var g := reihen(ziel, 6)
	_bild_knopf(g, "tag_zurueck", func(): _schritt(-1), "Ein Tag zurück (Pfeil links)")
	_bild_knopf(g, "zurueck", func(): laufe(-1 if richtung != -1 else 0), "Zurückspulen")
	_bild_knopf(g, "halt", func(): laufe(0), "Anhalten (Leertaste)")
	_bild_knopf(g, "weiter", func(): laufe(1), "Weiter (Leertaste)")
	_bild_knopf(g, "vor", func(): _vorspulen(), "Zum neuesten Tag, von dort bis zur Ernte")
	_bild_knopf(g, "tag_vor", func(): _schritt(1), "Ein Tag vor (Pfeil rechts)")
	_tempo_reihe = auswahl(ziel, GAENGE, tempo, func(x): tempo = x, 3)
	_neu_ab = knopf(ziel, "Ab hier neu weiterwachsen", func(): _greife_ein(true), "handeln")
	_neu_ab.visible = false

func laufe(r: int) -> void:
	if r != 1: _bis_reif = false
	richtung = r
	_spul = sim.tag
	_uhr = 0.0
	for id in _knoepfe:
		var an: bool = (id == "halt" and r == 0) or (id == "weiter" and r == 1 and not _bis_reif) or (id == "zurueck" and r == -1) or (id == "vor" and _bis_reif)
		_faerbe(_knoepfe[id], an)
		_knoepfe[id].icon = ProgAussehen.bild(id, ProgAussehen.schrift_art("gewaehlt" if an else "still"))
	if r == 0: _angekommen()

# Beim Spulen durch Vergangenes zeigt das Zelt die gesicherten Tage. Am neuesten Tag wächst sie weiter.
func _bewege(d: float) -> void:
	if sim.im_rueckblick() or richtung < 0:
		_spul = clampf(_spul + minf(d, 0.4) * tempo * richtung, 0.0, sim.letzter_tag())
		if int(_spul) != int(sim.tag) or _spul >= sim.letzter_tag(): _springe(_spul)
		if richtung < 0 and _spul <= 0.0: laufe(0)
		elif richtung > 0 and not sim.im_rueckblick(): _angekommen()
		return
	if not sim.laeuft_noch(): return
	_uhr += 48.0 if _bis_reif else minf(d, 0.1) * tempo * 24.0
	var n := 0
	var t0 := Time.get_ticks_msec()
	while _uhr >= 1.0 and n < 96 and Time.get_ticks_msec() - t0 < (40 if _bis_reif else 24):
		sim.stunde()
		_uhr -= 1.0
		n += 1
		if _bis_reif and (not sim.lebt_eine() or sim.reife() >= 1.03): break
	_uhr = minf(_uhr, 48.0)
	# Im Zelt ist der Zufall je Stunde festgelegt. Alles andere im Programm soll wieder würfeln.
	if n > 0: randomize()

func _springe(t: float) -> void:
	sim.gehe_zu(t)
	_malen = 0.0
	_anzeige = 0.0

# Zeit steht: Regler und Listen zeigen jetzt die Werte von diesem Tag.
func _angekommen() -> void:
	_meldung = ""
	if _inhalt and _jetzt in ["steuern", "anteil", "tiere", "duft"]: zeige(_jetzt)

func _schritt(n: int) -> void:
	laufe(0)
	if n > 0 and not sim.im_rueckblick():
		if sim.laeuft_noch():
			for i in 24: sim.stunde()
			randomize()
			_malen = 0.0
			_anzeige = 0.0
	else: _springe(clampf(floorf(sim.tag + 0.001) + n if n > 0 or absf(sim.tag - roundf(sim.tag)) < 0.02 else floorf(sim.tag), 0.0, sim.letzter_tag()))
	_angekommen()

func _vorspulen() -> void:
	if sim.im_rueckblick():
		_springe(sim.letzter_tag())
		laufe(0)
		return
	if p() == null or sim.reife() >= 1.03: return
	_bis_reif = true
	laufe(1)
	_meldung = "Spult vor, bis sie reif ist." if sim.zahl == 1 else "Spult vor, bis sie reif sind."

func zeige_tag(s: GrowSpur, t: float) -> void:
	if s != sim.spur and sim.spur: lauf_fertig.emit(sim.spur)
	sim.oeffne(s, t)
	sim.auto_giessen = true
	laufe(0)
	_malen = 0.0
	zeige(_jetzt)
	_meldung = "Tag %d aus der Auswertung." % int(sim.tag)

# Wer in der Vergangenheit etwas ändert, fängt von dort neu an. Der alte Verlauf bleibt zum Vergleichen.
func _greife_ein(weiter := false) -> void:
	if not sim.im_rueckblick(): return
	var alt := sim.ab_hier_neu()
	sim.spur.name = "%s, neu ab Tag %d" % [alt.name.get_slice(", neu ab", 0), int(sim.tag)]
	lauf_fertig.emit(alt)
	_gewarnt = false
	_malen = 0.0
	if weiter: laufe(1)
	_meldung = "Ab Tag %d neu. Der alte Verlauf steht in der Auswertung." % int(sim.tag)

func _zeige_zeit() -> void:
	var l := sim.letzter_tag()
	# Wird die Leiste kürzer, meldet sie sonst einen neuen Wert und die Zeit springt.
	_leiste.set_block_signals(true)
	_leiste.max_value = maxf(7.0, floorf(l))
	_leiste.set_block_signals(false)
	if not _zieht: _leiste.set_value_no_signal(floorf(sim.tag + 0.001))
	var zurueck_ := sim.im_rueckblick()
	_zeit.text = "Tag %d von %d, Rückblick" % [int(sim.tag + 0.001), int(l)] if zurueck_ else "Tag %d, heute" % int(sim.tag + 0.001)
	_neu_ab.visible = zurueck_ and richtung == 0
	_leiste.queue_redraw()

# Über der Leiste: ab wann sie blüht und an welchen Tagen etwas war.
func _male_leiste() -> void:
	if sim.spur == null: return
	var g := ProgAussehen.griff().get_width() * 0.5
	var breite := _leiste.size.x - 2.0 * g
	var y := _leiste.size.y * 0.5 - 17.0
	var x := func(t: float) -> float: return g + breite * clampf(t / _leiste.max_value, 0.0, 1.0)
	var ab := sim.spur.bluete_ab()
	if ab >= 0: _leiste.draw_rect(Rect2(x.call(ab), y + 1.0, x.call(sim.letzter_tag()) - x.call(ab), 4), ProgAussehen.K_BLUETE)
	for e in sim.spur.ereignisse: if e[1] != "warnung": _leiste.draw_rect(Rect2(x.call(e[0]) - 2.5, y - 3.0, 5, 10), ProgDiagramm.farbe_von(e[1]))

func taste(k: Key) -> bool:
	match k:
		KEY_SPACE: laufe(0 if richtung != 0 else 1)
		KEY_LEFT: _schritt(-1)
		KEY_RIGHT: _schritt(1)
		_: return false
	return true

func _kopfzeile() -> void:
	if sim.ernte: _oben.text = "%s\nGeerntet, trocknet" % sim.sorte.name if not sim.ernte.ist_trocken() else "%s\nTrocken" % sim.sorte.name
	elif p(): _oben.text = "%s\nTag %d, %s" % [sim.sorte.name, int(sim.tag), p().phase()]
	if sim.zahl > 1: _oben.text += "\nPflanze %d von %d" % [sim.wahl + 1, sim.zahl]
	for x in _pfeile: x.visible = sim.zahl > 1
	# Was unterwegs geschah, ist nach ein paar Tagen vorbei.
	if _meldung == _nachricht and sim.tag > _nachricht_bis: _meldung = ""
	_unten.text = _meldung
	_zeige_zeit()

func zeige(id: String) -> void:
	_jetzt = id
	_frisch.clear()
	leer(_inhalt)
	for x in _reiter: _faerbe(_reiter[x], x == id)
	match id:
		"zustand": _zustand()
		"steuern": _steuern()
		"anteil": _anteil()
		"duft": _duft()
		"tiere": _tiere()
		"verlauf": _verlauf()
	_kopfzeile()

# --- Ansicht ---------------------------------------------------------------------------
# Drei kleine Knöpfe im Bild: das ganze Zelt, eine Pflanze von nahem, das Zelt von oben.
func _baue_sicht() -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	h.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	h.offset_right = -10; h.offset_top = 10
	bild.add_child(h)
	for x in [["zelt", "Zelt"], ["nah", "Nah"], ["oben", "Oben"]]:
		var id: String = x[0]
		var k := knopf(h, x[1], func(): _zeig_an(id))
		k.autowrap_mode = TextServer.AUTOWRAP_OFF
		k.remove_from_group("prog_hoehe")
		k.custom_minimum_size = Vector2(64, 44)
		_sicht[id] = k
	_pfeile = []
	for x in [[-1, "<", 10], [1, ">", -54]]:
		var w: int = x[0]
		var k := knopf(bild, x[1], func(): waehle(posmod(sim.wahl + w, maxi(sim.zahl, 1))))
		k.remove_from_group("prog_hoehe")
		k.custom_minimum_size = Vector2(44, 52)
		k.set_anchors_preset(Control.PRESET_CENTER_LEFT if w < 0 else Control.PRESET_CENTER_RIGHT)
		k.offset_left = x[2]; k.offset_right = x[2] + 44; k.offset_top = -26; k.offset_bottom = 26
		k.tooltip_text = "Andere Pflanze"
		_pfeile.append(k)
	bild.mouse_filter = Control.MOUSE_FILTER_PASS
	bild.gui_input.connect(_am_bild)

func _zeig_an(was: String) -> void:
	_ansicht = was
	_kammer_ist = ""
	_malen = 0.0
	# Das Netz und die Feinheit hängen an der Ansicht: alles neu zeichnen.
	sim.jede(func(): if p(): p()._schluessel = "")
	_richte_kammer()

func waehle(nr: int) -> void:
	if nr == sim.wahl: return
	sim.nimm(nr)
	_kammer_ist = ""
	_malen = 0.0
	_anzeige = 0.0
	zeige(_jetzt)

# Ein anderer Grow kann ein anderes Zelt haben. Dann wird es neu aufgebaut.
var _zelt_ist := ""
func _richte_kammer() -> void:
	if sim.raum == null: return
	var liter: float = sim.pflanze.topf_liter if is_instance_valid(sim.pflanze) else _topf
	var z := str(sim.zelt, sim.zahl, liter)
	if z != _zelt_ist:
		_zelt_ist = z
		_kammer_ist = ""
		kammer.stelle_zelt(sim.zelt, liter, sim.plaetze.map(func(x): return x.ort))
	var k := "%s %d %s" % [_ansicht, sim.wahl, z]
	if k != _kammer_ist:
		_kammer_ist = k
		kammer.zeige(_ansicht)
		var nah := kammer.ansicht == "nah"
		sim.zeige_nur(sim.wahl if nah else -1)
		var o: Vector2 = sim.plaetze[sim.wahl].ort if nah and sim.wahl < sim.plaetze.size() else Vector2.ZERO
		sim.position = Vector3(-o.x, 0, -o.y)
		if not nah: kammer.markiere(sim.plaetze[sim.wahl].ort, sim.zahl > 1)
		for x in _sicht:
			_faerbe(_sicht[x], x == kammer.ansicht)
			_sicht[x].visible = kammer.zelt != null
	if kammer.zelt:
		var netz := -1.0
		var masche := 0.08
		if p() and p().bau and p().bau.netz_h > 0.0:
			netz = p().bau.netz_h + GrowZelt.topf_hoch(liter)
			masche = p().bau.netz_masche
		kammer.zelt.netz(netz, masche)

func _drehe(d: float) -> void:
	_schwenk += d
	if kammer.ansicht == "nah":
		kammer.drehe(kammer._teller.rotation.y + d * 0.25)
		return
	if kammer.zelt == null: return
	kammer.zelt.dreh_ventilator(d)
	if _zieh >= 0.0: _zieh += d
	# Es schwenkt langsam hin und her, damit man in alle Ecken sieht. Wer selbst dreht, hat Vorrang.
	if _zieh < 0.0 or _zieh > 12.0:
		_zieh = -1.0
		_dreh = lerp_angle(_dreh, sin(_schwenk * 0.22) * 0.62, 1.0 - exp(-d * 1.2))
	kammer.blick_zelt(sim.lampe_hoch, 0.0 if kammer.ansicht == "oben" else _dreh)

# Seitlich ziehen dreht das Zelt, antippen wählt eine Pflanze.
var _druck := Vector2.INF
func _am_bild(e: InputEvent) -> void:
	if kammer.ansicht == "nah": return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _druck = e.position
		elif _druck != Vector2.INF:
			if _druck.distance_to(e.position) < 12.0 and sim.zahl > 1:
				var wer := kammer.triff(e.position / bild.size, sim.plaetze.map(func(x): return x.ort), sim.hoechste())
				if wer >= 0: waehle(wer)
			_druck = Vector2.INF
	elif e is InputEventMouseMotion and _druck != Vector2.INF and kammer.ansicht == "zelt":
		if absf(e.relative.x) > absf(e.relative.y) or _zieh >= 0.0:
			_zieh = 0.0
			_dreh += e.relative.x * 0.008

# Ein Kasten, dessen Inhalt neu gebaut wird, sobald sich der Schlüssel ändert.
func _lebend(ziel: VBoxContainer, schluessel: Callable, fuelle: Callable) -> void:
	var alt := [null]
	var tu := func():
		if not is_instance_valid(ziel): return
		var k = schluessel.call()
		if k == alt[0]: return
		alt[0] = k
		leer(ziel)
		fuelle.call(ziel)
	tu.call()
	_frisch.append(tu)

# --- Zustand ---------------------------------------------------------------------------
func _zustand() -> void:
	if sim.zahl > 1: _alle_pflanzen(kasten(_inhalt, "%d Pflanzen" % sim.zahl))
	var a := kasten(_inhalt, "Was fällt auf?" if sim.zahl == 1 else "Was fällt auf an Pflanze %d?" % (sim.wahl + 1))
	var l := stil.stapel(10)
	a.add_child(l)
	_lebend(l, func(): return str(p().zeichen()) if p() else "ernte", func(z):
		if p() == null:
			z.add_child(text("Sie ist geerntet." if sim.ernte else "Sie ist eingegangen.", LEISE))
			return
		if not p().lebt():
			z.add_child(text("Sie ist eingegangen. Starte unter Steuern eine neue.", ROT))
			return
		var m := p().zeichen()
		if m.is_empty(): z.add_child(text("Nichts. Sie sieht gesund aus.", GRUEN))
		for x in m.slice(0, 4):
			z.add_child(text(x.sieht, STUFE[clampi(x.stufe, 0, 3)]))
			if x.grund != "": z.add_child(text(x.grund, LEISE))
			if x.tu != "": z.add_child(text("Tun: " + x.tu, PAPIER)))
	var b := kasten(_inhalt, "Woran es gerade liegt")
	zeile(b, "Am meisten bremst", func(): return String(p().bremse().get("name", "Nichts")) if p() else "")
	var tipp := text("", LEISE)
	b.add_child(tipp)
	_frisch.append(func(): if is_instance_valid(tipp): tipp.text = String(p().bremse().get("tu", "")) if p() else "")
	var w := kasten(_inhalt, "Messwerte")
	zeile(w, "Höhe", func(): return "%d cm" % roundi(sim.hoehe() * 100.0))
	if not sim.zelt.is_empty():
		zeile(w, "Bis zur Lampe", func(): return ["%d cm" % maxi(0, roundi(sim.abstand())), PAPIER if sim.abstand() > 18.0 else ROT] if p() else "")
		zeile(w, "Licht an der Spitze", func(): return "%d µmol" % roundi(sim.licht_an_der_spitze()) if p() else "")
	zeile(w, "Blattfläche", func(): return "%s m²" % GrowStil.komma(p().laubflaeche(), 2) if p() else "")
	zeile(w, "Triebe", func(): return str(p().triebe) if p() else "")
	if p() and p().form() == "netz": zeile(w, "Netz", func(): return "%d %% voll" % roundi(p().netz_voll() * 100.0) if p() else "")
	zeile(w, "Wasser im Topf", func(): return "%d %%" % roundi(p().wasser) if p() else "")
	zeile(w, "pH und EC im Topf", func(): return "%s und %s" % [GrowStil.komma(p().ph), GrowStil.komma(p().ec_wirkt())] if p() else "")
	zeile(w, "VPD", func(): return "%s kPa" % GrowStil.komma(sim.raum.vpd(), 2) if p() else "")
	zeile(w, "Lampenstrom bisher", func(): return "%s kWh" % GrowStil.komma(sim.spur.strom(int(sim.tag)) * sim.zahl, 0 if sim.tag > 40.0 else 1) if sim.spur else "")
	if not sim.zelt.is_empty():
		zeile(w, "Lampe", func(): return "%d Watt" % roundi(sim.watt()))
		w.add_child(text("%s, %s m² je Pflanze." % [ProgSim.zelt_name(sim.zelt), GrowStil.komma(sim.flaeche, 2)], LEISE))

# Der Grundriss mit allen Pflanzen. Antippen holt eine nach vorn.
func _alle_pflanzen(k: VBoxContainer) -> void:
	k.add_child(text("Jede ist ein eigenes Korn und wird für sich gerechnet. Tipp eine an.", LEISE))
	var g := ProgGrundriss.new()
	g.schrift = stil.textschrift
	k.add_child(g)
	g.gewaehlt.connect(waehle)
	var l := stil.stapel(4)
	k.add_child(l)
	var zeilen := []
	for i in sim.zahl:
		var nr := i
		var h := stil.reihe(8)
		l.add_child(h)
		var f := ColorRect.new()
		f.custom_minimum_size = Vector2(16, 16)
		f.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(f)
		var t := stil.text("", PAPIER, 0, false, false)
		h.add_child(t)
		var w := stil.text("", LEISE, 0, false, false)
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		w.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h.add_child(w)
		h.mouse_filter = Control.MOUSE_FILTER_PASS
		h.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: waehle(nr))
		zeilen.append([f, t, w])
	var tu := func():
		if not is_instance_valid(g) or sim.stellen.size() != zeilen.size(): return
		var werte := []
		sim.jede(func():
			var z: Array = zeilen[sim.wahl]
			z[1].text = "Pflanze %d" % (sim.wahl + 1)
			if p() == null or not p().lebt():
				z[0].color = ROT if sim.ernte == null else LEISE
				z[2].text = "%s g" % GrowStil.komma(sim.ernte.trocken_gramm(), 0) if sim.ernte else "eingegangen"
				werte.append({"farbe": ROT if sim.ernte == null else LEISE, "breit": 0.05})
				return
			var f := GRUEN if p().gesund > 0.75 and p().mangel < 0.3 else (GELB if p().gesund > 0.45 else ROT)
			z[0].color = f
			z[2].text = "%d cm" % roundi(sim.hoehe() * 100.0)
			if p().bluete > 0.15: z[2].text += ", %s g Blüte" % GrowStil.komma(p().ertrag(), 0)
			werte.append({"farbe": f, "breit": p().bau.ausladung * 2.0 + 0.1 if p().bau else 0.05}))
		for i in zeilen.size(): zeilen[i][1].add_theme_color_override("font_color", GELB if i == sim.wahl else PAPIER)
		g.zeige(sim.zelt.b, sim.zelt.t, sim.pflanze.topf_liter if sim.pflanze else _topf, sim.plaetze.map(func(x): return x.ort), werte, sim.wahl)
	tu.call()
	_frisch.append(tu)

# --- Steuern ----------------------------------------------------------------------------
func _steuern() -> void:
	if sim.ernte == null:
		var h := kasten(_inhalt, "Handgriffe")
		if sim.zahl > 1: auswahl(h, [[true, "Alle %d" % sim.zahl], [false, "Nur Pflanze %d" % (sim.wahl + 1)]], _alle, func(x): _alle = x, 2)
		var g := reihen(h, 2 if breit else 3)
		knopf(g, "Gießen", func(): _tu(func(): sim.giesse(), "Gegossen."))
		knopf(g, "Toppen", func(): _tu(func(): return p().toppe(), "Spitze abgeschnitten.", "Dafür ist sie zu klein oder schon in der Blüte."))
		knopf(g, "Entlauben", func(): _tu(func(): p().entlaube(0.2), "Schattenblätter abgenommen."))
		knopf(g, "Unten putzen", func(): _tu(func(): return p().putze_unten(), "Schwache Triebe unten weg.", "Geht nur einmal und nicht bei kleinen Pflanzen."))
		knopf(g, "In die Blüte", func():
			_greife_ein()
			_hand("In die Blüte geschickt")
			sim.auto_klima = false
			sim.in_bluete_schicken()
			_meldung = "Licht auf 12 Stunden gestellt."
			zeige("steuern"))
		knopf(h, "Ernten", func():
			if sim.ernte == null and sim.reife() >= 0.5:
				_greife_ein()
				sim.schneide()
				if sim.spur: lauf_fertig.emit(sim.spur)
				kammer.licht(200.0)
				zeige("anteil")
			else: _meldung = "Es gibt noch nichts zu ernten.", "handeln")
		_formen(kasten(_inhalt, "Formen: LST und Scrog"))
		var a := kasten(_inhalt, "Umgebung")
		auswahl(a, [[true, "Von selbst"], [false, "Ich stelle ein"]], sim.auto_klima, func(x):
			_greife_ein()
			sim.auto_klima = x
			zeige("steuern"), 2)
		if sim.auto_klima: a.add_child(text("Licht, Luft und Dünger passen sich der Phase an.", LEISE))
		else:
			regler(a, "Licht an der Spitze", 50, 1800, 10, sim.licht, func(x): return "%d µmol" % x, func(x): _stelle_ein("licht", x))
			regler(a, "Licht am Tag", 8, 24, 0.5, sim.lichtstunden, func(x): return "%s Stunden" % GrowStil.komma(x, 1), func(x): _stelle_ein("lichtstunden", x))
			regler(a, "Temperatur", 12, 38, 0.5, sim.temp, func(x): return "%s Grad" % GrowStil.komma(x, 1), func(x): _stelle_ein("temp", x))
			regler(a, "Luftfeuchte", 25, 90, 1, sim.feuchte, func(x): return "%d %%" % x, func(x): _stelle_ein("feuchte", x))
			regler(a, "Dünger im Wasser", 0, 8, 0.1, sim.ec, func(x): return "EC %s" % GrowStil.komma(x), func(x): _stelle_ein("ec", x))
			regler(a, "pH im Wasser", 4.5, 8.5, 0.1, sim.ph, func(x): return GrowStil.komma(x), func(x): _stelle_ein("ph", x))
		var b := kasten(_inhalt, "Gießen und Plagen")
		auswahl(b, [[true, "Gießt von selbst"], [false, "Ich gieße"]], sim.auto_giessen, func(x): _stelle_ein("auto_giessen", x), 2)
		auswahl(b, [[false, "Keine Plagen"], [true, "Plagen kommen"]], sim.plagen_kommen, func(x): _stelle_ein("plagen_kommen", x), 2)
	else: _trocknen(kasten(_inhalt, "Trocknen"))
	_neuer_anbau()

# --- Neuer Anbau -----------------------------------------------------------------------------
const ZELTBILD := "res://addons/grow_programm/zelte/%d.png"
func _neuer_anbau() -> void:
	var n := kasten(_inhalt, "Neuer Anbau: Pflanze")
	var w := []
	for id in SORTEN: w.append([id, load("res://addons/grow_framework/sorten/%s.tres" % id).name])
	for i in eigene.size(): w.append(["eigen%d" % i, eigene[i].sorte.name])
	n.add_child(text("Sorte", LEISE))
	auswahl(n, w, _sorte, func(x): _sorte = x, 2)
	n.add_child(text("Worin", LEISE))
	auswahl(n, [["erde", "Erde"], ["living_soil", "Lebende Erde"], ["coco", "Kokos"], ["hydro", "Wassertank"]], _substrat, func(x): _substrat = x, 2)
	n.add_child(text("Wie sie wachsen soll", LEISE))
	auswahl(n, FORMEN, _form, func(x): _form = x, 3)

	var k := kasten(_inhalt, "Neuer Anbau: Zelt oder Raum")
	var g := reihen(k, 2)
	var kacheln := []
	var schieber := []
	var neu := [Callable()]
	for i in GrowZelt.GROESSEN.size():
		var x: Array = GrowZelt.GROESSEN[i]
		var b := knopf(g, x[0], func():
			_zelt = {"art": x[4], "b": x[1], "t": x[2], "h": x[3]}
			for y in schieber: y[0].set_value_no_signal(_zelt[y[1]] * 100.0)
			for y in schieber: y[0].value_changed.emit(_zelt[y[1]] * 100.0))
		b.icon = load(ZELTBILD % i)
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.remove_from_group("prog_hoehe")
		b.custom_minimum_size.y = 146
		kacheln.append(b)
	k.add_child(text("Oder dein eigenes Maß", LEISE))
	var cm := func(x): return "%d cm" % x if x < 250 else "%s m" % GrowStil.komma(x / 100.0)
	for x in [["Breite", "b", 40, 500], ["Tiefe", "t", 40, 400], ["Höhe", "h", 100, 300]]:
		var was: String = x[1]
		schieber.append([regler(k, x[0], x[2], x[3], 5, roundf(_zelt[was] * 100.0), cm, func(v):
			_zelt[was] = v / 100.0
			_zelt.art = "raum" if _zelt.b * _zelt.t > 4.6 else "zelt"
			for y in GrowZelt.GROESSEN: if is_equal_approx(y[1], _zelt.b) and is_equal_approx(y[2], _zelt.t): _zelt.art = y[4]
			neu[0].call()), was])
	var bild3 := ProgVorschau.new()
	k.add_child(bild3)
	k.add_child(text("Die Figur ist 1,75 m groß.", LEISE))

	var q := kasten(_inhalt, "Neuer Anbau: Wie viele Pflanzen?")
	var rz := regler(q, "Pflanzen", 1, ProgSim.HOECHSTENS, 1, _anzahl, func(x): return str(int(x)), func(x):
		_anzahl = int(x)
		neu[0].call())
	regler(q, "Topf", 3, 50, 1, _topf, func(x): return "%d Liter" % x, func(x):
		_topf = x
		neu[0].call())
	var plan := ProgGrundriss.new()
	plan.schrift = stil.textschrift
	q.add_child(plan)
	var satz := text("")
	q.add_child(satz)
	knopf(q, "Einpflanzen", func():
		_jetzt = "zustand"
		neue_pflanze(_sorte)
		var o := get_parent()
		while o and not o is ScrollContainer: o = o.get_parent()
		if o: o.scroll_vertical = 0
		_zeig_an(_ansicht if _ansicht != "nah" or _anzahl == 1 else "zelt"), "handeln")
	var klein := text("", LEISE)
	q.add_child(klein)
	neu[0] = func():
		for i in kacheln.size():
			var x: Array = GrowZelt.GROESSEN[i]
			_faerbe(kacheln[i], is_equal_approx(x[1], _zelt.b) and is_equal_approx(x[2], _zelt.t) and is_equal_approx(x[3], _zelt.h))
		var mehr := GrowZelt.hoechstens(_zelt.b, _zelt.t, _topf, ProgSim.HOECHSTENS)
		rz.max_value = maxi(mehr, 2)
		rz.editable = mehr > 1
		if _anzahl > mehr:
			_anzahl = mehr
			rz.set_value_no_signal(mehr)
			rz.value_changed.emit(mehr)
			return
		var m2: float = _zelt.b * _zelt.t
		satz.text = "Eine Pflanze mit %s m² Platz." % GrowStil.komma(m2, 2) if _anzahl == 1 else "%d Pflanzen, jede mit %s m² Platz." % [_anzahl, GrowStil.komma(m2 / _anzahl, 2)]
		klein.text = "Mehr als %d Töpfe mit %d Litern passen nicht hinein." % [mehr, _topf] if mehr < ProgSim.HOECHSTENS else "Mehr als %d rechnet das Programm nicht: Jede Pflanze wird einzeln gerechnet." % ProgSim.HOECHSTENS
		if _anzahl > 6: klein.text += " Mit vielen Pflanzen läuft die Zeit langsamer."
		if _anzahl > 3: klein.text += " In Deutschland sind je Erwachsenem höchstens drei Pflanzen erlaubt (KCanG)."
		plan.zeige(_zelt.b, _zelt.t, _topf, GrowZelt.plaetze(_anzahl, _zelt.b, _zelt.t))
		bild3.zeige(_zelt.duplicate(), _anzahl, _topf)
	neu[0].call()

# --- Formen ----------------------------------------------------------------------------------
const FORMEN := [["frei", "Frei"], ["lst", "LST"], ["netz", "Scrog-Netz"]]
# Stellt um, wie sie ab jetzt wächst. Gibt zurück, ob es noch geht.
func _forme(f: String) -> bool:
	if p() == null or p().bau == null: return false
	if f != "frei" and not p().bau.formbar(): return false
	if f == "netz":
		p().bau.lst_dauer = false
		return p().spanne_netz(_netz_hoch / 100.0, _masche / 100.0)
	if p().form() == "netz": p().nimm_netz_ab()
	if f == "lst": p().lst()
	else: p().lass_frei()
	return true

func _formen(k: VBoxContainer) -> void:
	if p() == null or p().bau == null: return
	var jetzt := p().form()
	auswahl(k, FORMEN, jetzt, func(x):
		if x == p().form(): return
		_tu(func(): return _forme(x), {"frei": "Alles gelöst: Was verholzt ist, bleibt krumm.", "lst": "LST: Alle drei Tage wird nachgebunden.", "netz": "Netz gespannt: Jeden Tag wird eingeflochten."}[x], "Dafür ist sie zu weit in der Blüte. Das Holz ist fest.")
		zeige("steuern"), 3)
	match jetzt:
		"frei": k.add_child(text("Sie wächst, wie sie will. LST bindet die Triebe flach an, ein Scrog-Netz führt sie waagerecht unter einem Gitter entlang.", LEISE))
		"lst": k.add_child(text("Wer über die anderen hinausragt, wird flach angebunden. Die Spitze steht nach ein bis zwei Tagen wieder auf, unterwegs treiben neue Triebe aus.", LEISE))
		"netz":
			zeile(k, "Netz", func(): return ["%d %% voll" % roundi(p().netz_voll() * 100.0), GRUEN if p().netz_voll() >= ProgSim.NETZ_VOLL else PAPIER] if p() else "")
			k.add_child(text("Ab etwa 70 % stellen die meisten auf Blüte um. Das ist eine Faustregel. Danach streckt sie sich und füllt den Rest.", LEISE))
			regler(k, "Höhe über der Erde", 10, 60, 1, roundf(p().bau.netz_h * 100.0), func(x): return "%d cm" % x, func(x): _netz_neu(x, _masche))
			regler(k, "Maschenweite", 5, 15, 1, roundf(p().bau.netz_masche * 100.0), func(x): return "%d cm" % x, func(x): _netz_neu(_netz_hoch, x))
			auswahl(k, [[true, "Flicht von selbst"], [false, "Ich flechte"]], p().bau.netz_flechten, func(x):
				_greife_ein()
				sim.jede(func(): if p() and p().bau: p().bau.netz_flechten = x)
				zeige("steuern"), 2)
			if not p().bau.netz_flechten: knopf(k, "Jetzt einflechten", func(): _tu(func(): return p().bau.formbar() and p().bau.flechte() > 0, "Eingeflochten.", "Gerade schaut kein Trieb weit genug heraus."))
	var g := reihen(k, 2)
	if jetzt != "netz": knopf(g, "Einmal runterbinden", func(): _tu(func(): return p().bau.formbar() and p().binde_runter(), "Runtergebunden.", "Da ist gerade nichts zu biegen. Sie braucht mindestens fünf Knoten und darf nicht zu weit in der Blüte sein."))
	knopf(g, "Höchsten Trieb knicken", func(): _tu(func(): return p().knicke(), "Geknickt.", "Dafür ist sie zu klein oder schon zu weit in der Blüte."))
	auswahl(k, [[false, "Ganze Pflanze"], [true, "Nur die Triebe"]], _nur_holz, func(x):
		_nur_holz = x
		_malen = 0.0, 2)
	k.add_child(text("Modell nach Bastien 2013. Wie schnell sich ein Cannabistrieb aufrichtet, ist geschätzt. Einen sauberen Versuch zum Ertrag haben wir nicht gefunden.", LEISE))

func _netz_neu(hoch: float, masche: float) -> void:
	_netz_hoch = hoch
	_masche = masche
	if p() == null: return
	_greife_ein()
	sim.jede(func(): if p() and p().bau and p().form() == "netz": p().bau.stelle_netz(hoch / 100.0, masche / 100.0))
	_malen = 0.0

func _hand(t: String) -> void: if sim.spur and t != "Gegossen": sim.spur.merke(sim.tag, "hand", t)

# Regler gelten sofort. In die Auswertung kommt nur, wo sie am Ende stehen, nicht jeder Zwischenschritt.
func _stelle_ein(was: String, x) -> void:
	_greife_ein()
	sim.set(was, x)
	if sim.spur == null: return
	var wort: String = {"licht": "Licht auf %d µmol", "lichtstunden": "Licht auf %s Stunden", "temp": "Temperatur auf %s Grad", "feuchte": "Luftfeuchte auf %d %%", "ec": "Dünger auf EC %s", "ph": "Gießwasser auf pH %s"}.get(was, "")
	if wort == "": return
	var kurz := wort.get_slice(" auf", 0)
	var e: Array = sim.spur.ereignisse
	if not e.is_empty() and String(e[-1][2]).begins_with(kurz) and sim.tag - float(e[-1][0]) < 0.5: e.pop_back()
	sim.spur.merke(sim.tag, "hand", wort % (roundi(x) if "%d" in wort else GrowStil.komma(x)))

# nur: gilt immer nur für die gewählte Pflanze.
func _tu(was: Callable, gut: String, schlecht := "", nur := false) -> void:
	if p() == null: return
	_greife_ein()
	var ging := false
	var w := sim.wahl
	for i in (range(sim.stellen.size()) if _alle and not nur else [w]):
		sim.nimm(i)
		if p() == null or not p().lebt(): continue
		var r = was.call()
		if not (r is bool and not r and schlecht != ""): ging = true
	sim.nimm(w)
	_meldung = gut if ging else schlecht
	if ging: _hand(("" if (_alle and not nur) or sim.zahl == 1 else "Pflanze %d: " % (w + 1)) + gut.get_slice(":", 0).trim_suffix("."))
	_malen = 0.0
	_anzeige = 0.0

func _trocknen(k: VBoxContainer) -> void:
	regler(k, "Temperatur", 8, 40, 1, sim.trocken_temp, func(x): return "%d Grad" % x, func(x): sim.trocken_temp = x)
	regler(k, "Luftfeuchte", 25, 85, 1, sim.trocken_feuchte, func(x): return "%d %%" % x, func(x): sim.trocken_feuchte = x)
	zeile(k, "Wiegt jetzt", func(): return "%s g" % GrowStil.komma(sim.ernte.gewicht()) if sim.ernte else "")
	zeile(k, "Trocken werden es", func(): return "%s g" % GrowStil.komma(sim.ernte.trocken_gramm()) if sim.ernte else "")
	zeile(k, "Wasseraktivität", func(): return [GrowStil.komma(sim.ernte.aw(), 2), GRUEN if sim.ernte.aw() < 0.65 and sim.ernte.aw() > 0.54 else GELB] if sim.ernte else "")
	zeile(k, "Terpene noch da", func(): return "%d %%" % roundi(GrowTerpene.summe(sim.ernte.terpene()) / maxf(GrowTerpene.summe(sim.ernte.terpene_frisch), 0.01) * 100.0) if sim.ernte else "")
	knopf(k, "Ins Glas", func():
		if sim.ernte and sim.ernte.ins_glas(): _meldung = "Im Glas. Es wird jeden Tag gelüftet."
		else: _meldung = "Noch viel zu feucht fürs Glas.")

# --- Blatt und Blüte ----------------------------------------------------------------------
func _massen() -> Dictionary: return sim.ernte.massen if sim.ernte else (p().massen() if p() else {})

func _anteil() -> void:
	if sim.ernte: _trocknen(kasten(_inhalt, "Trocknen"))
	var k := kasten(_inhalt, "Woraus sie besteht")
	k.add_child(text("Jedes Kästchen ist ein Prozent von dem, was über der Erde steht. Gewogen ohne Wasser.", LEISE))
	var a := GrowAnteil.new()
	k.add_child(a)
	var u := text("")
	k.add_child(u)
	var tu := func():
		if not is_instance_valid(a): return
		var m := _massen()
		if m.is_empty(): return
		a.zeige(m)
		u.text = GrowAnteil.urteil(m, p().bluete if p() else 1.0)
	tu.call()
	_frisch.append(tu)
	var w := kasten(_inhalt, "Genauer")
	zeile(w, "Blätter je g Blüte", func(): return "%s g" % GrowStil.komma(_massen().get("blatt_je_bluete", 0.0), 2))
	zeile(w, "Blattfläche", func(): return "%s m²" % GrowStil.komma(_massen().get("laub_m2", 0.0), 2))
	zeile(w, "Blattschichten übereinander", func(): return GrowStil.komma(_massen().get("lai", 0.0)))
	zeile(w, "Wurzeln", func(): return "%s g" % GrowStil.komma(_massen().get("wurzel", 0.0)))
	zeile(w, "Welk abgefallen", func(): return "%s g" % GrowStil.komma(_massen().get("welk", 0.0)))
	zeile(w, "Getrocknete Blüten", func(): return "%s g" % GrowStil.komma(sim.ernte.trocken_gramm() if sim.ernte else (p().ertrag() if p() and p().bluete > 0.0 else 0.0)))
	w.add_child(text("Zuckerblatt sind die kleinen Blätter in der Blüte. Ihr Anteil ist geschätzt, dazu gibt es kaum Messungen.", LEISE))

# --- Duft --------------------------------------------------------------------------------------
func _duft() -> void:
	var k := kasten(_inhalt, "Terpene")
	var satz := text("", GELB, 28)
	k.add_child(satz)
	var d := GrowDuft.new()
	k.add_child(d)
	var fuss := text("", LEISE)
	k.add_child(fuss)
	var tu := func():
		if not is_instance_valid(d): return
		var t: Dictionary = sim.ernte.terpene() if sim.ernte else (p().terpene() if p() else {})
		if t.is_empty():
			satz.text = "Noch kein Harz, noch kein Duft."
			fuss.text = "In der Blüte füllt sich hier das Profil."
			return
		d.zeige(t, sim.ernte.terpene_frisch if sim.ernte else {})
		satz.text = GrowTerpene.geruch(t)
		fuss.text = "Milligramm je Gramm trockener Blüte, zusammen %s %%." % GrowStil.komma(GrowTerpene.summe(t) / 10.0)
		if sim.ernte: fuss.text += " Blass ist, was beim Trocknen verflogen ist."
	tu.call()
	_frisch.append(tu)
	var c := kasten(_inhalt, "Cannabinoide und Reife")
	zeile(c, "THC", func(): return "%s %%" % GrowStil.komma(sim.ernte.thc_jetzt() if sim.ernte else (p().thc_jetzt() if p() else 0.0)))
	zeile(c, "CBD", func(): return "%s %%" % GrowStil.komma(sim.ernte.cbd if sim.ernte else (p().cbd_jetzt() if p() else 0.0)))
	zeile(c, "Harzköpfe", func():
		if p() == null or p().bluete < 0.3: return "noch kaum welche" if p() else ""
		var t := p().trichom_anteile()
		return "%d %% klar\n%d %% milchig\n%d %% Bernstein" % [roundi(t.klar * 100), roundi(t.milchig * 100), roundi(t.bernstein * 100)])
	var g: Dictionary = p().genom if p() else (sim.ernte.genom if sim.ernte else {})
	if not g.is_empty(): ProgEigenart.baue(self, kasten(_inhalt, "Was diese Pflanze anders macht" if sim.zahl == 1 else "Was Pflanze %d anders macht" % (sim.wahl + 1)), g)
	if not g.is_empty():
		var e := kasten(_inhalt, "Was im Erbgut steckt")
		var m := GrowTerpene.mischung(g)
		e.add_child(text("Duftrichtung: %s" % GrowTerpene.RICHTUNGEN[GrowTerpene.richtung(m)].name))
		e.add_child(text("Jeder Samen derselben Sorte fällt etwas anders aus. Zu Wirkungen sagt das Programm nichts, weil das nicht gut belegt ist.", LEISE))

# --- Schädlinge ------------------------------------------------------------------------------------
func _tiere() -> void:
	if p() == null:
		_inhalt.add_child(text("Dafür braucht es eine lebende Pflanze.", LEISE))
		return
	var a := kasten(_inhalt, "Auf der Pflanze")
	var l := stil.stapel(8)
	a.add_child(l)
	_lebend(l, func(): return str(p().tiere().keys(), p().helfer.keys()) if p() else "", func(z):
		if p() == null: return
		if p().befall.is_empty(): z.add_child(text("Keine Schädlinge.", GRUEN))
		for id in p().tiere():
			var i: String = id
			var ar: Dictionary = GrowPlage.ARTEN[i]
			z.add_child(text(ar.name, GELB, 28))
			zeile(z, "Tiere", func(): return _zahl(p().tiere().get(i, {}).get("alle", 0.0)) if p() else "")
			if not ar.get("lebendgebaerend", false): zeile(z, "Eier", func(): return _zahl(p().tiere().get(i, {}).get("eier", 0.0)) if p() else "")
			zeile(z, "davon ausgewachsen", func(): return _zahl(p().tiere().get(i, {}).get("erwachsene", 0.0)) if p() else "")
			zeile(z, "Verdoppeln sich in", func():
				var r := GrowPlage.tempo(i, sim.temp, sim.feuchte)
				return "%s Tagen" % GrowStil.komma(log(2.0) / r) if r > 0.005 else "gar nicht bei %d Grad" % sim.temp)
			zeile(z, "Schaden", func(): return "%d %%" % roundi(float(p().befall.get(i, {}).get("zahl", 0.0)) * float(ar.schaden) * 100.0) if p() else "")
			z.add_child(text(ar.sieht, LEISE))
		for n in p().helfer:
			var h: String = n
			zeile(z, GrowPlage.NUETZLINGE[h].name, func(): return [_zahl(float(p().helfer.get(h, {}).get("zahl", 0.0)) * GrowPlage.DOSIS), GRUEN] if p() else ""))
	var c := kasten(_inhalt, "Blätter kontrollieren")
	c.add_child(text("Dreh zehn Blätter um und zähl. So findest du einen kleinen Befall.", LEISE))
	var erg := text(_probe)
	c.add_child(erg)
	knopf(c, "10 Blätter ansehen", func():
		if p() == null: return
		var r := p().blattprobe(10)
		if r.arten.is_empty(): _probe = "Auf %d Blättern nichts gefunden. Das heißt nicht, dass nichts da ist." % r.blaetter
		else:
			var t := []
			for id in r.arten: t.append("%s: %d Tiere auf %d von %d Blättern" % [GrowPlage.ARTEN[id].name, r.arten[id].tiere, r.arten[id].befallene_blaetter, r.blaetter])
			_probe = "\n".join(t)
		erg.text = _probe)
	var n2 := kasten(_inhalt, "Nützlinge aussetzen")
	var g := reihen(n2, 2)
	for id in GrowPlage.NUETZLINGE:
		var i: String = id
		knopf(g, GrowPlage.NUETZLINGE[i].name, func(): _tu(func(): p().setze_nuetzlinge(i, 1.0), "20 Tiere ausgesetzt: %s" % GrowPlage.NUETZLINGE[i].kann))
	var m := kasten(_inhalt, "Behandeln")
	var g2 := reihen(m, 2)
	for id in GrowPlage.MITTEL:
		var i: String = id
		knopf(g2, GrowPlage.MITTEL[i].name, func():
			if p() == null: return
			_greife_ein()
			_hand(GrowPlage.MITTEL[i].name)
			var w := 0.0
			var war := sim.wahl
			for nr in (range(sim.stellen.size()) if _alle else [war]):
				sim.nimm(nr)
				if p(): w = maxf(w, p().behandle(i))
			sim.nimm(war)
			_meldung = "%s: %s" % [GrowPlage.MITTEL[i].name, "trifft %d %% der Tiere, die meisten Eier überleben." % roundi(w * 100.0) if w > 0.0 else "wirkt gegen nichts, was gerade da ist."]
			_anzeige = 0.0)
	m.add_child(text("Auf Blüten nichts sprühen: Es bleibt im Harz.", LEISE))
	var s := kasten(_inhalt, "Schädlinge zum Ausprobieren")
	var g3 := reihen(s, 2)
	for id in GrowPlage.ARTEN:
		var i: String = id
		knopf(g3, GrowPlage.ARTEN[i].name, func(): _tu(func(): p().bekomme_plage(i, 0.03), "%s eingeschleppt." % GrowPlage.ARTEN[i].name, "", true))

static func _zahl(x: float) -> String: return GrowStil.tausend(x) if x >= 1.0 or x <= 0.0 else "1"

# --- Verlauf ---------------------------------------------------------------------------------------
# Die zwei wichtigsten Kurven. Antippen springt zu dem Tag. Alles andere steht in der Auswertung.
func _verlauf() -> void:
	var a := kasten(_inhalt, "Gewicht ohne Wasser")
	_kurve(a, "g", [["Blüte", ProgAussehen.K_BLUETE, "bluete"], ["Blatt", ProgAussehen.K_BLATT, "blatt"], ["Stiel", ProgAussehen.K_STIEL, "stamm"], ["Wurzel", ProgAussehen.K_WURZEL, "wurzel"]])
	a.add_child(text("Tipp in die Kurve, um zu diesem Tag zu springen.", LEISE))
	var b := kasten(_inhalt, "THC")
	_kurve(b, "%", [["THC", ProgAussehen.K_BLUETE, "thc"]])
	var c := kasten(_inhalt, "Mehr Diagramme")
	c.add_child(text("Licht, Luft, Wasser, Dünger, was gebremst hat und der Vergleich mit anderen Grows.", LEISE))
	knopf(c, "Zur Auswertung", func(): auswerten.emit(), "handeln")

func _kurve(ziel: Node, einheit: String, l: Array) -> void:
	var h := HFlowContainer.new()
	h.add_theme_constant_override("h_separation", 20)
	ziel.add_child(h)
	var schilder := []
	for q in l:
		var z := stil.reihe(8)
		z.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		h.add_child(z)
		var f := ColorRect.new()
		f.color = q[1]
		f.custom_minimum_size = Vector2(16, 16)
		f.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		z.add_child(f)
		var s := stil.text("", PAPIER, ProgAussehen.KLEIN, false, false)
		z.add_child(s)
		schilder.append(s)
	var d := ProgDiagramm.new()
	d.schrift = stil.textschrift
	d.einheit = einheit
	d.custom_minimum_size.y = 230
	ziel.add_child(d)
	var maus := [-1.0]
	var tu := func():
		if not is_instance_valid(d) or sim.spur == null: return
		d.linien = l.map(func(q): return {"name": q[0], "farbe": q[1], "punkte": sim.spur.punkte(q[2])})
		d.ende = maxf(7.0, sim.spur.tage() - 1)
		d.bluete_ab = sim.spur.bluete_ab()
		d.marken = sim.spur.ereignisse.filter(func(x): return x[1] != "warnung")
		d.zeiger = maus[0] if maus[0] >= 0.0 else (sim.tag if sim.im_rueckblick() else -1.0)
		d.queue_redraw()
		for i in l.size(): schilder[i].text = "%s %s %s" % [l[i][0], GrowStil.komma(sim.spur.wert(l[i][2], int(d.zeiger) if d.zeiger >= 0.0 else sim.spur.tage() - 1)), einheit]
	d.zeigt.connect(func(t):
		maus[0] = t
		tu.call())
	d.gewaehlt.connect(func(t):
		laufe(0)
		_springe(t))
	tu.call()
	_frisch.append(tu)
