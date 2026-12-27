class_name ProgPflanze
extends ProgBlick
# Die Pflanze: wachsen lassen, eingreifen, ansehen, was passiert.

const SORTEN := ["white_widow", "super_lemon_haze", "the_church", "great_white_shark", "super_bud", "spree_kush", "hinterhof_haze", "kesselkraut", "beldia"]
const REITER := [["zustand", "Zustand"], ["steuern", "Steuern"], ["anteil", "Blatt und Blüte"], ["duft", "Duft"], ["tiere", "Schädlinge"], ["verlauf", "Verlauf"]]
var sim: ProgSim = null
var kammer := ProgKammer.new()
var bild := TextureRect.new()
var tempo := 0.0             # Pflanzentage je Sekunde
var eigene := []             # Sorten aus der Zucht: [{"sorte", "genom", "saat"}]
var _jetzt := "zustand"
var _inhalt: Container
var _reiter_reihe: GridContainer
var _oben: Label
var _unten: Label
var _tempo_reihe: Control
var _reiter := {}
var _uhr := 0.0
var _teiler := BoxContainer.new()
var _anzeige := 0.0
var _malen := 0.0
var _probe := ""
var _meldung := ""
var _sorte := "white_widow"
var _substrat := "erde"
var _topf := 11.0

# Beim Wechsel des Aussehens zieht die Pflanze mit um: abgeben() auf der alten Seite, dann baut die neue sie ein.
static var _umzug := {}
func abgeben() -> void:
	for v in sim.ereignis.get_connections(): sim.ereignis.disconnect(v.callable)
	sim.get_parent().remove_child(sim)
	_umzug = {"sim": sim, "tempo": tempo, "sorte": _sorte, "substrat": _substrat, "topf": _topf, "jetzt": _jetzt, "gewarnt": _gewarnt, "probe": _probe}

func baue() -> void:
	var u := _umzug
	_umzug = {}
	sim = u.sim if u else ProgSim.new()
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
	_tempo_reihe = auswahl(links, [[0.0, "Pause"], [0.5, "Langsam"], [3.0, "Schnell"], [12.0, "Turbo"]], 0.0, func(x): tempo = x, 4)
	var r := reihen(rechts, 3)
	_reiter_reihe = r
	for x in REITER:
		var id: String = x[0]
		_reiter[id] = knopf(r, x[1], func(): zeige(id))
	_inhalt = seite(rechts, 2, 340)
	umbau()
	get_viewport().size_changed.connect(umbau, CONNECT_DEFERRED)
	sim.ereignis.connect(func(t, st): if st >= 2: _meldung = "Tag %d: %s" % [int(sim.tag), t])
	if not u:
		neue_pflanze("white_widow")
		return
	_sorte = u.sorte; _substrat = u.substrat; _topf = u.topf; _gewarnt = u.gewarnt; _probe = u.probe
	tempo = u.tempo
	for i in 4: _faerbe(_tempo_reihe.get_child(i), i == [0.0, 0.5, 3.0, 12.0].find(tempo))
	zeige(u.jetzt)

# Am PC füllt die Pflanze die linke Hälfte, die Reiter stehen in einer Reihe.
func umbau() -> void:
	_teiler.vertical = not breit
	_teiler.add_theme_constant_override("separation", ProgAussehen.LUFT * 2 if breit else ProgAussehen.LUFT)
	# So hoch wie das Fenster, damit die Tempo-Knöpfe darunter noch zu sehen sind.
	bild.custom_minimum_size.y = clampf(get_viewport_rect().size.y - 2 * ProgAussehen.RAND_PC - ProgAussehen.H_KNOPF[1] - 2 * ProgAussehen.LUFT, 360.0, 900.0) if breit else 330.0
	_reiter_reihe.columns = 6 if breit else 3

func auf() -> void: kammer.render_target_update_mode = SubViewport.UPDATE_ALWAYS
func zu() -> void: kammer.render_target_update_mode = SubViewport.UPDATE_DISABLED

func neue_pflanze(id: String, genom := {}, saat := 0) -> void:
	_sorte = id
	var s: GrowSorte
	if id.begins_with("eigen"): 
		var e: Dictionary = eigene[int(id.trim_prefix("eigen"))]
		s = e.sorte; genom = e.genom; saat = e.saat
	else: s = load("res://addons/grow_framework/sorten/%s.tres" % id)
	sim.starte(s, _substrat, _topf, saat, genom)
	_meldung = ""
	_probe = ""
	if tempo <= 0.0:
		tempo = 3.0
		for i in 4: _faerbe(_tempo_reihe.get_child(i), i == 2)
	zeige(_jetzt)

func p() -> GrowPflanze: return sim.pflanze if sim.pflanze and is_instance_valid(sim.pflanze) and sim.ernte == null else null

func _process(d: float) -> void:
	if not is_visible_in_tree(): return
	if tempo > 0.0 and sim.laeuft_noch():
		_uhr += minf(d, 0.1) * tempo * 24.0
		var n := 0
		var t0 := Time.get_ticks_msec()
		while _uhr >= 1.0 and n < 48 and Time.get_ticks_msec() - t0 < 24:
			sim.stunde()
			_uhr -= 1.0
			n += 1
		_uhr = minf(_uhr, 48.0)
		# Fertig ist fertig: anhalten, damit niemand die Ernte verpasst.
		if p() and p().bluete >= 1.03 and not _gewarnt:
			_gewarnt = true
			_halt("Reif. Jetzt ernten oder weiter zusehen, was passiert.")
		if p() and p().bluete < 0.5: _gewarnt = false
	_malen -= d
	if _malen <= 0.0 and p():
		_malen = 0.45
		sim.zeichne()
		kammer.licht(clampf(sim.licht, 60.0, 1500.0) if sim.raum.licht_an() or tempo > 1.0 else 60.0)
		kammer.blick(maxf(0.10, sim.hoehe()))
	kammer.drehe(kammer._teller.rotation.y + d * 0.25)
	_anzeige -= d
	if _anzeige <= 0.0:
		_anzeige = 0.4
		_kopfzeile()
		frische()

var _gewarnt := false
func _halt(t: String) -> void:
	tempo = 0.0
	for i in 4: _faerbe(_tempo_reihe.get_child(i), i == 0)
	_meldung = t

func _kopfzeile() -> void:
	if sim.ernte: _oben.text = "%s\nGeerntet, trocknet" % sim.sorte.name if not sim.ernte.ist_trocken() else "%s\nTrocken" % sim.sorte.name
	elif p(): _oben.text = "%s\nTag %d, %s" % [sim.sorte.name, int(sim.tag), p().phase()]
	_unten.text = _meldung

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
	var a := kasten(_inhalt, "Was fällt auf?")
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
	zeile(w, "Blattfläche", func(): return "%s m²" % GrowStil.komma(p().laubflaeche(), 2) if p() else "")
	zeile(w, "Triebe", func(): return str(p().triebe) if p() else "")
	zeile(w, "Wasser im Topf", func(): return "%d %%" % roundi(p().wasser) if p() else "")
	zeile(w, "pH und EC im Topf", func(): return "%s und %s" % [GrowStil.komma(p().ph), GrowStil.komma(p().ec_wirkt())] if p() else "")
	zeile(w, "VPD", func(): return "%s kPa" % GrowStil.komma(sim.raum.vpd(), 2) if p() else "")
	zeile(w, "Strom bisher", func(): return "%d kWh" % roundi(sim.raum.kwh))

# --- Steuern ----------------------------------------------------------------------------
func _steuern() -> void:
	if sim.ernte == null:
		var h := kasten(_inhalt, "Handgriffe")
		var g := reihen(h, 2 if breit else 3)
		knopf(g, "Gießen", func(): _tu(func(): sim.giesse(), "Gegossen."))
		knopf(g, "Toppen", func(): _tu(func(): return p().toppe(), "Spitze abgeschnitten.", "Dafür ist sie zu klein oder schon in der Blüte."))
		knopf(g, "Entlauben", func(): _tu(func(): p().entlaube(0.2), "Schattenblätter abgenommen."))
		knopf(g, "Runterbinden", func(): _tu(func(): return p().binde_runter(), "Alle Triebe flach gelegt."))
		knopf(g, "Unten putzen", func(): _tu(func(): return p().putze_unten(), "Schwache Triebe unten weg.", "Geht nur einmal und nicht bei kleinen Pflanzen."))
		knopf(g, "In die Blüte", func():
			sim.auto_klima = false
			sim.in_bluete_schicken()
			_meldung = "Licht auf 12 Stunden gestellt."
			zeige("steuern"))
		knopf(h, "Ernten", func():
			if p() and p().bluete >= 0.5:
				sim.schneide()
				kammer.licht(200.0)
				zeige("anteil")
			else: _meldung = "Es gibt noch nichts zu ernten.", "handeln")
		var a := kasten(_inhalt, "Umgebung")
		auswahl(a, [[true, "Von selbst"], [false, "Ich stelle ein"]], sim.auto_klima, func(x):
			sim.auto_klima = x
			zeige("steuern"), 2)
		if sim.auto_klima: a.add_child(text("Licht, Luft und Dünger passen sich der Phase an.", LEISE))
		else:
			regler(a, "Licht an der Spitze", 50, 1800, 10, sim.licht, func(x): return "%d µmol" % x, func(x): sim.licht = x)
			regler(a, "Licht am Tag", 8, 24, 0.5, sim.lichtstunden, func(x): return "%s Stunden" % GrowStil.komma(x, 1), func(x): sim.lichtstunden = x)
			regler(a, "Temperatur", 12, 38, 0.5, sim.temp, func(x): return "%s Grad" % GrowStil.komma(x, 1), func(x): sim.temp = x)
			regler(a, "Luftfeuchte", 25, 90, 1, sim.feuchte, func(x): return "%d %%" % x, func(x): sim.feuchte = x)
			regler(a, "Dünger im Wasser", 0, 8, 0.1, sim.ec, func(x): return "EC %s" % GrowStil.komma(x), func(x): sim.ec = x)
			regler(a, "pH im Wasser", 4.5, 8.5, 0.1, sim.ph, func(x): return GrowStil.komma(x), func(x): sim.ph = x)
		var b := kasten(_inhalt, "Gießen und Plagen")
		auswahl(b, [[true, "Gießt von selbst"], [false, "Ich gieße"]], sim.auto_giessen, func(x): sim.auto_giessen = x, 2)
		auswahl(b, [[false, "Keine Plagen"], [true, "Plagen kommen"]], sim.plagen_kommen, func(x): sim.plagen_kommen = x, 2)
	else: _trocknen(kasten(_inhalt, "Trocknen"))
	var n := kasten(_inhalt, "Neue Pflanze")
	var w := []
	for id in SORTEN: w.append([id, load("res://addons/grow_framework/sorten/%s.tres" % id).name])
	for i in eigene.size(): w.append(["eigen%d" % i, eigene[i].sorte.name])
	n.add_child(text("Sorte", LEISE))
	auswahl(n, w, _sorte, func(x): _sorte = x, 2)
	n.add_child(text("Worin", LEISE))
	auswahl(n, [["erde", "Erde"], ["living_soil", "Lebende Erde"], ["coco", "Kokos"], ["hydro", "Wassertank"]], _substrat, func(x): _substrat = x, 2)
	regler(n, "Topf", 3, 50, 1, _topf, func(x): return "%d Liter" % x, func(x): _topf = x)
	knopf(n, "Einpflanzen", func(): neue_pflanze(_sorte), "handeln")

func _tu(was: Callable, gut: String, schlecht := "") -> void:
	if p() == null: return
	var r = was.call()
	_meldung = schlecht if r is bool and not r and schlecht != "" else gut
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
			var w := p().behandle(i)
			_meldung = "%s: %s" % [GrowPlage.MITTEL[i].name, "trifft %d %% der Tiere, die meisten Eier überleben." % roundi(w * 100.0) if w > 0.0 else "wirkt gegen nichts, was gerade da ist."]
			_anzeige = 0.0)
	m.add_child(text("Auf Blüten nichts sprühen: Es bleibt im Harz.", LEISE))
	var s := kasten(_inhalt, "Schädlinge zum Ausprobieren")
	var g3 := reihen(s, 2)
	for id in GrowPlage.ARTEN:
		var i: String = id
		knopf(g3, GrowPlage.ARTEN[i].name, func(): _tu(func(): p().bekomme_plage(i, 0.03), "%s eingeschleppt." % GrowPlage.ARTEN[i].name))

static func _zahl(x: float) -> String: return GrowStil.tausend(x) if x >= 1.0 or x <= 0.0 else "1"

# --- Verlauf ---------------------------------------------------------------------------------------
var _alter_verlauf := []
func _reihe(spalte: int) -> Array:
	if p(): _alter_verlauf = p().verlauf
	return _alter_verlauf.map(func(x): return Vector2(x[0], x[spalte]))

func _verlauf() -> void:
	var a := kasten(_inhalt, "Gewicht ohne Wasser")
	kurve(a, func(): return [["Blatt", ProgAussehen.K_BLATT, _reihe(1)], ["Stiel", ProgAussehen.K_STIEL, _reihe(2)], ["Wurzel", LEISE, _reihe(3)], ["Blüte", ProgAussehen.K_BLUETE, _reihe(4)]], "g")
	namen(a, [["Blüte", ProgAussehen.K_BLUETE], ["Blatt", ProgAussehen.K_BLATT], ["Stiel", ProgAussehen.K_STIEL], ["Wurzel", LEISE]])
	a.add_child(text("In der Blüte wird das Laub weniger. Die Pflanze räumt alte Blätter leer und steckt alles in die Blüten.", LEISE))
	var b := kasten(_inhalt, "THC und Terpene")
	kurve(b, func(): return [["THC", ROT, _reihe(5)], ["Terpene", BLAU, _reihe(6).map(func(v): return Vector2(v.x, v.y / 10.0))]], "%")
	namen(b, [["THC", ROT], ["Terpene", BLAU]])
	var c := kasten(_inhalt, "Schädlingsdruck")
	kurve(c, func(): return [["Schädlinge", GELB, _reihe(7).map(func(v): return Vector2(v.x, v.y * 100.0))]], "%", 160)
