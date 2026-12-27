class_name ProgBericht
extends ProgBlick
# Grow-Berichte: ein ausgedachter Grower, eine gerechnete Pflanze, Woche für Woche mit Bild.
# Dazu die Abfrage für echte Grows und der Vergleich von beidem mit den Studien.

signal geaendert
var grows := GrowGrows.new()
var buch: GrowTagebuch
var stufe := -1
var kammer := ProgKammer.new()
var bericht: GrowBericht
var _k: Container
var _wochen: Container
var _seite_links: Container      # Kopf und Aufbau, am PC auch die Ernte
var _laeuft := 0          # Nummer des laufenden Berichts, 0 = keiner
var _nr := 0
var _echt := {}
var _uhr: Label
var _malt := DisplayServer.get_name() != "headless"

# Aus 400 simulierten Berichten, siehe test/bericht_masse.gd. Zum Vergleich mit den Studien.
const PROBE := {"zahl": 400, "mitte": 41.0, "unten": 24.0, "oben": 75.0, "ernte": 91.0, "schnitt": 113.0, "tage": 94}

func baue() -> void:
	kammer.baue(230, 260)
	kammer.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(kammer)
	_k = seite()
	uebersicht()

func umbau() -> void: if _laeuft == 0 or (bericht and not bericht.ende.is_empty()): uebersicht()
func zurueck() -> bool:
	if _uebersicht: return false
	uebersicht()
	return true
var _uebersicht := true

func uebersicht() -> void:
	_laeuft = 0
	neu_von_oben(_k)
	_uebersicht = true
	_k.add_child(kopf("Grow-Berichte"))
	_k.add_child(text("Ein ausgedachter Grower baut an, das Programm rechnet jede Stunde mit. Jeder Bericht ist anders, mit echten Folgen für jeden Fehler. Alles ist simuliert, nichts davon ist von jemandem abgeschrieben.", LEISE))
	var k := kasten(_k, "Neuer Bericht")
	var h := stil.reihe(12)
	k.add_child(h)
	h.add_child(_portrait("ruhig", 132))
	var v := stil.stapel(6)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(stil.text(GrowFigur.NAME, GELB, ProgAussehen.KASTENTITEL))
	v.add_child(text("Führt Woche für Woche durch den Grow.", LEISE))
	k.add_child(text("Worum soll es gehen?"))
	auswahl(k, [["", "Zufall"]] + GrowBericht.THEMEN.keys().map(func(x): return [x, KURZ[x]]), _thema, func(x): _thema = x, 3)
	k.add_child(text("Wie viel Erfahrung hat der Grower? Gilt nur bei Zufall."))
	auswahl(k, [[-1, "Zufall"], [0, "Erster Grow"], [1, "Ein paar"], [3, "Alter Hase"]], stufe, func(x): stufe = x, 2)
	knopf(k, "Bericht schreiben", _neuer, "handeln")
	_vergleich()
	_echte()

func _portrait(miene: String, hoch: int) -> TextureRect:
	var t := TextureRect.new()
	t.texture = GrowFigur.bild(miene)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(hoch * 96.0 / 112.0, hoch)
	return t

# --- Ein Bericht ------------------------------------------------------------------------------
const KURZ := {"zuviel_wasser": "Zu nass", "durst": "Zu trocken", "zuviel_duenger": "Zu viel Dünger", "zuwenig_duenger": "Zu wenig Dünger", "hitze": "Hitze", "dunkel": "Zu wenig Licht", "feucht": "Schimmel", "ph": "Falscher pH",
	"spinnmilben": "Spinnmilben", "blattlaeuse": "Blattläuse", "thripse": "Thripse", "trauermuecken": "Trauermücken", "mehltau": "Mehltau", "lst": "LST", "scrog": "Scrog-Netz"}
var _thema := ""
var _dran := {}          # Thema -> wie viele davon schon dran waren
func _neuer() -> void:
	if _thema == "":
		starte(randi() % 9000 + 1000)
		return
	# Der Reihe nach durch die ausgesuchten Nummern, damit nicht zweimal dasselbe kommt.
	var l: Array = GrowBericht.THEMEN[_thema]
	var n: int = _dran.get(_thema, 0)
	_dran[_thema] = n + 1
	starte(l[n % l.size()], GrowBericht.thema(_thema, l[n % l.size()]), {}, _thema)

func starte(saat: int, plan := {}, echt := {}, thema := "") -> void:
	if plan.is_empty(): plan = GrowBericht.wuerfle(saat, {"stufe": stufe} if stufe >= 0 else {})
	_nr += 1
	var ich := _nr
	_laeuft = ich
	_echt = echt
	neu_von_oben(_k)
	_uebersicht = false
	knopf(_k, "Alle Berichte", uebersicht)
	var t := zwei(_k, 0.3, false, [1, 2])
	_seite_links = t[0]
	var h := stil.reihe(12)
	kasten(_seite_links).add_child(h)
	h.add_child(_portrait("redet", 150))
	var v := stil.stapel(4)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(stil.text(GrowFigur.NAME, GELB, ProgAussehen.KASTENTITEL))
	v.add_child(text("Bericht Nr. %d, simuliert" % saat, LEISE))
	v.add_child(text("%s, %s%s" % [plan.sorte.name, "Autoflower, " if plan.auto else "", GrowDaten.ERFAHRUNG_NAME[plan.stufe]]))
	var d := kasten(_seite_links, "Der Aufbau")
	for x in [["Fläche", String(plan.zelt) + ("" if String(plan.zelt).contains("m²") else " cm")], ["Lampe", "%d Watt, etwa %d µmol" % [plan.watt, roundi(plan.ppfd)]], ["Pflanzen", str(plan.pflanzen)], ["Topf", "%d Liter %s" % [roundi(plan.topf), {"erde": "Erde", "coco": "Kokos", "hydro": "Wassertank"}[plan.substrat]]]]:
		var w: String = x[1]
		zeile(d, x[0], func(): return w)
	_uhr = text("Die Pflanze wächst ...", GELB)
	_seite_links.add_child(_uhr)
	_wochen = t[1]
	bericht = GrowBericht.new()
	bericht.fange_an(plan)
	var ber := bericht
	var spur := GrowSpur.new()
	spur.name = "Balduin Nr. %d" % saat if thema == "" else "Balduin: %s (%d)" % [KURZ[thema], saat]
	if echt.is_empty(): spur.bericht = {"nummer": saat, "stufe": stufe, "thema": thema}
	var l: GrowLauf = await GrowLauf.laufe(self, kammer._teller, plan, func(x):
		if _laeuft != ich: x.fertig = true
		return ber.merke(x), spur)
	if l: l.queue_free()
	if _laeuft != ich or not is_instance_valid(_uhr): return
	if ber.ende.is_empty(): return
	if ber.ende.wie == "ernte" and int(plan.pflanzen) > 1:
		var je := [ber.ende.gramm]
		for q in ber.geschwister():
			_uhr.text = "Pflanze %d von %d ..." % [je.size() + 1, plan.pflanzen]
			var g: GrowLauf = await GrowLauf.laufe(self, self, q, func(x):
				if _laeuft != ich: x.fertig = true
				return false)
			if g == null: return
			je.append(g.gramm())
			g.queue_free()
			if _laeuft != ich or not is_instance_valid(_uhr): return
		ber.alle(je)
	_uhr.visible = false
	_spur = spur
	_schluss(ber)

# GrowLauf.laufe hält nach jeder Woche kurz an. Dann wird das Bild gemacht.
func _bei_halt(l: GrowLauf) -> void:
	if _laeuft != _nr or bericht == null or bericht.wochen.is_empty(): return
	var w: Dictionary = bericht.wochen[-1]
	if w.has("bild"): return
	w["bild"] = null
	if _malt:
		l.zeichne()
		kammer.licht(clampf(l.licht, 300.0, 800.0))
		kammer.drehe(0.4 + w.woche * 0.5)
		kammer.blick(maxf(l.hoehe(), 0.12))
		kammer.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		if not is_instance_valid(l): return
		var b := kammer.get_texture().get_image()
		if b: w["bild"] = ImageTexture.create_from_image(b)
	if is_instance_valid(_uhr): _uhr.text = "Woche %d ..." % w.woche
	if is_instance_valid(_wochen): _karte(w)

func _karte(w: Dictionary) -> void:
	var k := kasten(_wochen, "", FELD)
	var h := stil.reihe(12)
	k.add_child(h)
	if w.bild:
		var t := TextureRect.new()
		t.texture = w.bild
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.custom_minimum_size = Vector2(172, 194)
		t.clip_contents = true
		h.add_child(t)
	var v := stil.stapel(4)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(stil.text("Woche %d, %s" % [w.woche, w.phase], PAPIER, ProgAussehen.KASTENTITEL))
	v.add_child(text("%d cm hoch, %d Stunden Licht, %d Grad, %d %% Luftfeuchte" % [w.hoehe, w.stunden, w.temp, w.feuchte], LEISE))
	if w.male > 0: v.add_child(text("%d-mal gegossen, %s Liter" % [w.male, GrowStil.komma(w.liter)], LEISE))
	if w.bluete_g >= 1.0: v.add_child(text("%d g Blüte an der Pflanze" % roundi(w.bluete_g), LEISE))
	if w.satz != "": k.add_child(text(w.satz, GELB))
	for x in w.neu:
		var t2: PackedStringArray = x.split(":")
		if t2.size() == 2: k.add_child(text(("Fehler beginnt: %s" if t2[0] == "an" else "Gefunden und behoben: %s") % GrowLauf.FEHLER[t2[1]], ROT if t2[0] == "an" else GRUEN))
	if not w.probleme.is_empty(): k.add_child(text("Man sieht: %s" % ", ".join(w.probleme), ROT))

signal auswerten(spur: GrowSpur, gegen: GrowSpur)
signal reel(art: Dictionary)
var _titel := ""
var _oben_im_bild := "SATICA"
var _ruhig := true
var _spur: GrowSpur
func _schluss(b: GrowBericht) -> void:
	var sp := _spur
	var e := b.ende
	# Am PC steht die Ernte links neben den Wochen, am Handy darunter.
	var ziel: Container = _seite_links if breit else _wochen
	var k := kasten(ziel, "Eingegangen an Tag %d" % e.tage if e.wie == "tot" else "Ernte nach %d Tagen" % e.tage)
	var h := stil.reihe(12)
	k.add_child(h)
	h.add_child(_portrait(GrowFigur.miene(e.was), 130))
	var v := stil.stapel(4)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(text(e.satz, GELB))
	if e.wie != "tot":
		v.add_child(stil.text("%d g" % roundi(e.gesamt) if e.has("je") else "%d g je Pflanze" % roundi(e.gramm), PAPIER, ProgAussehen.TITEL))
		if e.has("je"): v.add_child(text("Jede ein eigenes Korn: %s. Die Bilder zeigen die erste." % b.einzeln(), LEISE))
		v.add_child(text("%s g je Watt" % GrowStil.komma(e.g_watt, 2), LEISE))
		if e.schimmel > 0.03: v.add_child(text("Ein Teil war verschimmelt und musste weg.", ROT))
		_balken(k, [["Dieser Grow, je Pflanze", e.get("mittel", e.gramm), GELB]] + ([["In echt", float(_echt.gramm), GRUEN]] if _echt.has("gramm") else []) + [["Üblich in Deutschland, drinnen mit Lampe", 35.0, BLAU]])
		k.add_child(text("Vergleich: %s, %s." % [GrowDaten.QUELLEN.geisenheim.name, GrowDaten.QUELLEN.geisenheim.wer], LEISE))
	if not _echt.is_empty(): k.add_child(text("Das Modell kennt nur die Eckdaten. Weicht es ab, lag es an etwas, das nicht in den Zahlen steht.", LEISE))
	_reel(ziel, b.plan, int(b.plan.saat))
	var hf := b.hauptfehler()
	if b.plan.get("form", "") != "": _technik(ziel, b, sp)
	elif not hf.is_empty():
		var x := kasten(ziel, "Was hat es gekostet?")
		x.add_child(text("Der größte Fehler: %s, ab Tag %d%s." % [GrowLauf.FEHLER[hf.id], hf.von, ", nie bemerkt" if int(hf.bis) < 0 else ", bemerkt an Tag %d" % int(hf.bis)]))
		var kn := knopf(x, "Denselben Grow ohne diesen Fehler rechnen", func(): pass, "handeln")
		kn.pressed.connect(func():
			if kn.disabled: return
			kn.disabled = true
			kn.text = "Rechnet ..."
			var q := GrowBericht.ohne(b.plan, hf.id)
			var s2 := GrowSpur.new()
			s2.name = sp.name + ", ohne Fehler"
			var l: GrowLauf = await GrowLauf.laufe(self, self, q, Callable(), s2)
			if l == null: return
			var g := l.gramm()
			l.queue_free()
			if not is_instance_valid(kn): return
			kn.visible = false
			_balken(x, [["Mit dem Fehler", e.gramm, ROT], ["Ohne ihn", g, GRUEN]])
			x.add_child(text("Der Fehler hat %d g je Pflanze gekostet." % roundi(g - e.gramm) if g - e.gramm >= 1.0 else "Er hat am Ende kaum etwas ausgemacht."))
			knopf(x, "Beide in Diagrammen vergleichen", func(): auswerten.emit(sp, s2), "handeln")
			)
	knopf(ziel, "Mit Diagrammen auswerten", func(): auswerten.emit(sp, null))
	knopf(ziel, "Noch ein Bericht", _neuer)

# Dieselbe Pflanze, gleich viele Tage, nur ohne LST oder Netz.
func _technik(ziel: Node, b: GrowBericht, sp: GrowSpur) -> void:
	var name_: String = KURZ[b.plan.form]
	var x := kasten(ziel, "Was hat %s gebracht?" % ("das Netz" if b.plan.form == "scrog" else "LST"))
	x.add_child(text("Dieselbe Pflanze noch einmal, gleich viele Tage, aber frei gewachsen."))
	var kn := knopf(x, "Zum Vergleich rechnen", func(): pass, "handeln")
	kn.pressed.connect(func():
		if kn.disabled: return
		kn.disabled = true
		kn.text = "Rechnet ..."
		var s2 := GrowSpur.new()
		s2.name = sp.name + ", frei gewachsen"
		var l: GrowLauf = await GrowLauf.laufe(self, self, b.gegenprobe(), Callable(), s2)
		if l == null: return
		var g := l.gramm()
		var h := roundi(l.hoehe() * 100.0)
		l.queue_free()
		if not is_instance_valid(kn): return
		kn.visible = false
		_balken(x, [[name_, b.ende.gramm, GELB], ["Frei gewachsen", g, BLAU]])
		x.add_child(text("Sie ist %d cm hoch statt %d cm." % [b.ende.hoehe, h], GELB))
		x.add_child(text(GrowBericht.EHRLICH, LEISE))
		knopf(x, "Beide in Diagrammen vergleichen", func(): auswerten.emit(sp, s2), "handeln"))

# Aus dem Bericht wird direkt ein Reel. Die Vorlage ist dieselbe wie in filme/bericht.tscn.
func _reel(ziel: Node, plan: Dictionary, nummer: int) -> void:
	var k := kasten(ziel, "Reel daraus machen")
	if ProgReel.kann() < 0:
		k.add_child(text("Dieser Browser kann keine Videos rechnen. Chrome, Edge und Safari ab Version 16.4 können es.", LEISE))
		return
	k.add_child(text("Hochformat, 1080 x 1920, ohne Ton. Deine Stimme legst du danach darüber.", LEISE))
	eingabe(k, "Eigener Titel, leer heißt automatisch", _titel, func(t): _titel = t.strip_edges())
	eingabe(k, "Name oben im Bild", _oben_im_bild, func(t): _oben_im_bild = t.strip_edges())
	auswahl(k, [[true, "Zeit zum Reden"], [false, "Kurz und schnell"]], _ruhig, func(x): _ruhig = x, 2)
	knopf(k, "Reel machen", func(): reel.emit({"nummer": nummer, "plan": plan.duplicate(true), "titel": _titel, "name": _oben_im_bild, "ruhig": _ruhig}), "handeln")
	k.add_child(text("Im Bild steht immer, dass der Grow simuliert ist.", LEISE))

func _balken(ziel: Node, l: Array) -> void:
	var hoch := 1.0
	for x in l: hoch = maxf(hoch, float(x[1]))
	for x in l:
		var h := stil.reihe(8)
		ziel.add_child(h)
		h.add_child(text(x[0], LEISE))
		h.add_child(stil.text("%d g" % roundi(x[1]), PAPIER, 0, false, false))
		balken(ziel, float(x[1]) / hoch, x[2])

# --- Wie echt ist das? ---------------------------------------------------------------------------
func _vergleich() -> void:
	var k := kasten(_k, "Wie nah ist das an der Wirklichkeit?")
	_balken(k, [["%d simulierte Grows, drinnen mit Lampe" % PROBE.zahl, PROBE.mitte, GELB], ["Deutschland, drinnen mit Lampe", 35.0, BLAU], ["18 Länder, nur drinnen", 54.0, BLAU]])
	k.add_child(text("Gramm je Pflanze, jeweils die Mitte (Median). Deutschland: %s, %s. 18 Länder: %s, %s." % [GrowDaten.QUELLEN.geisenheim.name, GrowDaten.QUELLEN.geisenheim.wer, GrowDaten.QUELLEN.icq.name, GrowDaten.QUELLEN.icq.wer], LEISE))
	k.add_child(text("Ganze Ernten fallen im Modell größer aus: %d g statt 50 g in der Befragung %s. Dort ist nicht bekannt, wie viele Pflanzen es waren." % [PROBE.ernte, GrowDaten.QUELLEN.ekocan.name], LEISE))
	k.add_child(text("Zeltgrößen, Lampen und wie oft welcher Fehler vorkommt, sind geschätzt. Befragt wurden nur Leute, die freiwillig mitgemacht haben.", LEISE))

# --- Echte Grows ------------------------------------------------------------------------------------
func _alle() -> Array: return grows.liste + (GrowGrows.aus_tagebuch(buch) if buch else [])

func _echte() -> void:
	var k := kasten(_k, "Echte Grows")
	var l := _alle()
	if l.is_empty(): k.add_child(text("Frag Freunde nach ihrem letzten Grow und trag die Eckdaten ein. Das Programm vergleicht sie mit den Studien und kann jeden Grow nachbauen.", LEISE))
	else:
		k.add_child(text("%d eingetragen. Fertige Pflanzen aus deinem Tagebuch zählen mit." % l.size(), LEISE))
		var m := GrowGrows.mitten(l)
		for w in m:
			var s := GrowDaten.passt(w)
			k.add_child(text(GrowGrows.WO[w]))
			_balken(k, [["Eure %d" % m[w][0], m[w][1], GRUEN], ["Studie", s.mitte, BLAU]])
		if l.size() < 10: k.add_child(text("Bei so wenigen Grows ist das nur ein Eindruck, keine Statistik.", LEISE))
		var h := GrowGrows.haeufig(l)
		if not h.is_empty(): k.add_child(text("Am häufigsten ging schief: %s." % ", ".join(h.slice(0, 3).map(func(x): return "%s (%d-mal)" % [GrowLauf.FEHLER[x[0]], x[1]]))))
	knopf(k, "Grow eintragen", func(): formular({}), "handeln")
	var me := text("", GRUEN)
	knopf(k, "Fragen zum Verschicken", func():
		if ProgBlick.zeige_text(GrowGrows.FRAGEN, "Kopier die Fragen und schick sie deinen Freunden."): return
		DisplayServer.clipboard_set(GrowGrows.FRAGEN)
		me.text = "Kopiert. Füg es in WhatsApp oder Signal ein.")
	k.add_child(me)
	for g in grows.liste:
		var id := int(g.id)
		knopf(k, "%s, %d g je Pflanze" % [GrowGrows.WO[g.wo], roundi(g.gramm)], func(): _einer(id))

func _einer(id: int) -> void:
	_uebersicht = false
	var g := {}
	for x in grows.liste: if int(x.id) == id: g = x
	if g.is_empty(): return
	neu_von_oben(_k)
	knopf(_k, "Zurück", uebersicht)
	var k := kasten(_k, "%s: %s" % [GrowGrows.QUELLE[g.quelle], GrowGrows.WO[g.wo]])
	for x in [["Ertrag", "%d g je Pflanze" % roundi(g.gramm)], ["Pflanzen", str(g.pflanzen)], ["Sorte", "Autoflower" if g.auto else "normale Sorte"], ["Fläche", GrowStil.komma(g.m2, 2) + " m²"], ["Lampe", "%d Watt" % g.watt if g.watt > 0 else "keine Angabe"], ["Topf", "%d Liter %s" % [roundi(g.topf), g.worin]], ["Dauer", "%d Wochen" % roundi(g.tage / 7.0)], ["Erfahrung", GrowDaten.ERFAHRUNG_NAME[g.stufe]]]:
		var w: String = x[1]
		zeile(k, x[0], func(): return w)
	if not g.probleme.is_empty(): k.add_child(text("Ging schief: %s" % ", ".join(g.probleme.map(func(p): return GrowLauf.FEHLER[p])), ROT))
	if g.lehre != "": k.add_child(text("„%s“" % g.lehre, GELB))
	var p := GrowGrows.plan(g, 5000 + id * 17)
	if p.is_empty(): _k.add_child(text("Nachbauen geht nur für drinnen mit Lampe.", LEISE))
	else: knopf(_k, "Im Modell nachbauen", func(): starte(5000 + id * 17, GrowGrows.plan(g, 5000 + id * 17), g), "handeln")
	var r := reihen(_k, 2)
	knopf(r, "Ändern", func(): formular(g))
	knopf(r, "Löschen", func():
		grows.liste.erase(g)
		geaendert.emit()
		uebersicht())

func formular(alt: Dictionary) -> void:
	_uebersicht = false
	neu_von_oben(_k)
	var g: Dictionary = alt.duplicate(true) if not alt.is_empty() else GrowGrows.sauber({"gramm": 30.0, "m2": 1.0, "watt": 200.0, "pflanzen": 2, "tage": 98})
	var gesamt := [g.gramm * g.pflanzen]
	_k.add_child(kopf("Ein echter Grow"))
	_k.add_child(text("Schätzen reicht. Keine Namen, keine Orte.", LEISE))
	var a := kasten(_k, "Woher und wo?")
	auswahl(a, GrowGrows.QUELLE.keys().map(func(x): return [x, GrowGrows.QUELLE[x]]), g.quelle, func(x): g.quelle = x, 3)
	auswahl(a, GrowGrows.WO.keys().map(func(x): return [x, GrowGrows.WO[x]]), g.wo, func(x): g.wo = x, 3)
	auswahl(a, [[false, "Normale Sorte"], [true, "Autoflower"]], g.auto, func(x): g.auto = x, 2)
	auswahl(a, [[0, "Erster Grow"], [1, "2 bis 5"], [2, "6 bis 20"], [3, "Mehr"]], g.stufe, func(x): g.stufe = x, 2)
	var b := kasten(_k, "Aufbau")
	regler(b, "Pflanzen", 1, 12, 1, g.pflanzen, func(x): return str(int(x)), func(x): g.pflanzen = int(x))
	regler(b, "Fläche", 0.1, 4, 0.05, g.m2, func(x): return "%s m²" % GrowStil.komma(x, 2), func(x): g.m2 = x)
	regler(b, "Lampe", 0, 1000, 10, g.watt, func(x): return "%d Watt" % x if x > 0 else "keine", func(x): g.watt = x)
	regler(b, "Topf", 1, 60, 1, g.topf, func(x): return "%d Liter" % x, func(x): g.topf = x)
	auswahl(b, [["Erde", "Erde"], ["Kokos", "Kokos"], ["Wassertank", "Wassertank"]], g.worin, func(x): g.worin = x, 3)
	var c := kasten(_k, "Ergebnis")
	regler(c, "Vom Samen bis zur Ernte", 7, 35, 1, roundi(g.tage / 7.0), func(x): return "%d Wochen" % x, func(x): g.tage = int(x) * 7)
	regler(c, "Getrocknet insgesamt", 0, 600, 1, gesamt[0], func(x): return "%d g" % x, func(x): gesamt[0] = x)
	var d := kasten(_k, "Was ging schief?")
	var r := reihen(d, 2)
	for id in GrowLauf.FEHLER:
		var f: String = id
		var kn := knopf(r, GrowLauf.FEHLER[f], func(): pass, "gewaehlt" if f in g.probleme else "still")
		kn.pressed.connect(func():
			if f in g.probleme: g.probleme.erase(f)
			else: g.probleme.append(f)
			_faerbe(kn, f in g.probleme))
	var e := kasten(_k, "Was macht er beim nächsten Mal anders?")
	eingabe(e, "Ein Satz, kann leer bleiben", g.lehre, func(t): g.lehre = t)
	var z := reihen(_k, 2)
	knopf(z, "Abbrechen", uebersicht)
	knopf(z, "Speichern", func():
		g.gramm = float(gesamt[0]) / int(g.pflanzen)
		if alt.is_empty(): grows.dazu(g)
		else: for i in grows.liste.size(): if int(grows.liste[i].id) == int(alt.id): grows.liste[i] = GrowGrows.sauber(g)
		geaendert.emit()
		uebersicht(), "handeln")
