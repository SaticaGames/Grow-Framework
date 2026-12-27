class_name ProgAuswertung
extends ProgBlick
# Ein simulierter Grow in Diagrammen: was wann gewachsen ist, wie Licht, Luft und Topf waren und was
# gebremst hat. Dazu der Vergleich mit einem anderen Grow. Alles aus GrowSpur, feste Regeln, keine KI.

signal geaendert
signal ins_zelt(spur: GrowSpur, tag: float)
signal zum_zelt
signal reel(art: Dictionary)

const HOECHSTENS := 8            # so viele Grows werden behalten
var zelt: ProgSim                # die Pflanze im Zelt, setzt programm.gd
var liste := []                  # behaltene GrowSpur, neueste zuerst
var _a: GrowSpur
var _b: GrowSpur
var _k: Container
var _bilder := []                # [[ProgDiagramm, [[Label, Name, Spalte oder Punkte A, B, Einheit, Stellen], ...]], ...]
var _tag_kasten: VBoxContainer
var _fest := -1.0                # angetippter Tag
var _stand := ""

static var _umzug := []
func abgeben() -> void: _umzug = [liste, _a, _b]

func baue() -> void:
	add_child(kopf("Auswertung"))
	_k = seite()
	if not _umzug.is_empty():
		liste = _umzug[0]
		_a = _umzug[1]
		_b = _umzug[2]
		_umzug = []

func umbau() -> void:
	_stand = ""
	if is_visible_in_tree(): auf()
func auf() -> void:
	# Kennung statt ständig neu bauen: Nur wenn sich etwas getan hat.
	var z := str(alle().map(func(s): return [s.get_instance_id(), s.tage(), s.name, s.ende.size()]), breit)
	if z == _stand: return
	_stand = z
	_zeige()

func zurueck() -> bool:
	if _fest < 0.0: return false
	_fest = -1.0
	_stelle(-1.0)
	return true

func _im_zelt() -> GrowSpur: return zelt.spur if zelt and zelt.spur and zelt.spur.tage() > 1 else null
func alle() -> Array:
	var z := _im_zelt()
	return ([z] if z else []) + liste.filter(func(s): return s != z)

# Einen Grow behalten. Der älteste fällt heraus, wenn es zu viele werden.
func behalte(s: GrowSpur) -> void:
	if s == null or s in liste or s.tage() < 4: return
	var n := 2
	var name_ := s.name
	while liste.any(func(x): return x.name == s.name):
		s.name = "%s (%d)" % [name_, n]
		n += 1
	liste.push_front(s)
	while liste.size() > HOECHSTENS: liste.pop_back()
	geaendert.emit()

func oeffne(s: GrowSpur, gegen: GrowSpur = null) -> void:
	_a = s
	_b = gegen
	_fest = -1.0
	_stand = ""
	if is_visible_in_tree(): auf()

func speichern() -> Array: return liste.map(func(s): return s.speichern())
func laden(d) -> void:
	if not d is Array or not liste.is_empty(): return
	for x in d: if x is Dictionary: liste.append(GrowSpur.aus(x))
	_stand = ""

# --- Aufbau ----------------------------------------------------------------------------------
func _zeige() -> void:
	neu_von_oben(_k)
	_bilder = []
	_tag_kasten = null
	var l := alle()
	if not _a in l: _a = l[0] if not l.is_empty() else null
	if not _b in l or _b == _a: _b = null
	if _a == null:
		var v := kasten(_k, "Noch nichts aufgezeichnet")
		v.add_child(text("Lass im Zelt eine Pflanze wachsen. Hier stehen dann Gewicht, Licht, Luft, Wasser und alles, was sie gebremst hat, Tag für Tag."))
		knopf(v, "Zum Zelt", func(): zum_zelt.emit(), "handeln")
		return
	var t := zwei(_k, 0.24, false, [1, 2])
	var links: Container = t[0]
	var rechts: Container = t[1]
	var w := kasten(links, "Welcher Grow?")
	_waehle(w, l, _a, func(s): oeffne(s, _b if _b != s else null))
	if l.size() > 1:
		var v := kasten(links, "Vergleichen mit")
		_waehle(v, [null] + l.filter(func(s): return s != _a), _b, func(s): oeffne(_a, s))
		if _b: v.add_child(text("Durchgezogen: „%s“. Gestrichelt: „%s“." % [_a.name, _b.name], LEISE))
	if breit: _tag_kasten = kasten(links)
	_ergebnis(rechts)
	_worte(rechts)
	var ende := float(maxi(_a.tage(), _b.tage() if _b else 0) - 1)
	_abschnitt(rechts, "Wachstum")
	_diagramm(rechts, "Gewicht ohne Wasser", "g", [["Blüte", ProgAussehen.K_BLUETE, "bluete"], ["Blatt", ProgAussehen.K_BLATT, "blatt"]] + ([] if _b else [["Stiel", ProgAussehen.K_STIEL, "stamm"], ["Wurzel", ProgAussehen.K_WURZEL, "wurzel"]]), ende, 1, true, Callable(), true)
	if not breit: _tag_kasten = kasten(rechts)      # am Handy direkt unter dem ersten Diagramm
	_diagramm(rechts, "Zuwachs am Tag", "g", [["Ganze Pflanze", ProgAussehen.K_BLATT, ""]], ende, 1)
	_diagramm(rechts, "Höhe", "cm", [["Höhe", ProgAussehen.K_BLATT, "hoehe"]], ende, 0)
	_bremsen(rechts, ende)
	_abschnitt(rechts, "Licht und Luft")
	_diagramm(rechts, "Licht am Tag (DLI)", "mol je m²", [["Licht", ProgAussehen.K_BLUETE, "dli"]], ende, 1)
	_diagramm(rechts, "Temperatur", "Grad", [["Temperatur", ProgAussehen.K_STIEL, "temp"]], ende, 1, false, _a.gut_temp)
	_diagramm(rechts, "Luftfeuchte", "%", [["Luftfeuchte", ProgAussehen.K_WURZEL, "feuchte"]], ende, 0, false, _a.gut_feuchte)
	_diagramm(rechts, "Durst der Luft (VPD)", "kPa", [["VPD", ProgAussehen.K_WURZEL, "vpd"]], ende, 2)
	_abschnitt(rechts, "Topf")
	_diagramm(rechts, "Wasser im Topf", "%", [["Wasser", ProgAussehen.K_WURZEL, "wasser"]], ende, 0, true, _a.gut_wasser)
	_diagramm(rechts, "Dünger im Topf (EC)", "", [["EC", ProgAussehen.K_BLUETE, "ec"]], ende, 1)
	_diagramm(rechts, "pH im Topf", "", [["pH", ProgAussehen.K_STIEL, "ph"]], ende, 1, false, _a.gut_ph)
	_abschnitt(rechts, "Blüte und Gesundheit")
	_diagramm(rechts, "THC", "%", [["THC", ProgAussehen.K_BLUETE, "thc"]], ende, 1)
	_diagramm(rechts, "Terpene", "%", [["Terpene", ProgAussehen.K_BLATT, "terpene"]], ende, 2)
	_diagramm(rechts, "Gesundheit und Befall", "%", [["Gesundheit", ProgAussehen.K_BLATT, "gesund"], ["Schädlinge", ProgAussehen.K_STIEL, "plage"], ["Schimmel", ProgAussehen.K_WURZEL, "schimmel"]], ende, 0)
	_mehr(links if breit else rechts)
	rechts.add_child(text("Alles aus dem Rechenmodell, kein echter Grow. Grüne Flächen zeigen den guten Bereich. %s" % ("Angegeben ist immer eine Pflanze." if _a.zahl == 1 else "Die Kurven zeigen den Durchschnitt von %d Pflanzen." % _a.zahl), LEISE))
	_stelle(-1.0)

func _waehle(ziel: Node, l: Array, jetzt, tu: Callable) -> void:
	var g := reihen(ziel, 1 if breit else 2)
	for s in l:
		var x: GrowSpur = s
		var n := "Nichts" if x == null else (x.name + ("  ·  im Zelt" if x == _im_zelt() else ""))
		var b := knopf(g, n, func(): tu.call(x), "gewaehlt" if x == jetzt else "still")
		if breit: b.alignment = HORIZONTAL_ALIGNMENT_LEFT

func _abschnitt(ziel: Node, t: String) -> void: ziel.add_child(stil.text(t, GELB, ProgAussehen.ERGEBNIS))

# Kennzahlen als Kacheln. Beim Vergleich steht der andere Wert darunter.
func _ergebnis(ziel: Node) -> void:
	var k := kasten(ziel, _a.name)
	k.get_parent().set_meta("breit", true)
	k.add_child(text("%s, %s" % [_a.sorte, _a.aufbau] if _a.sorte != _a.name else _a.aufbau, LEISE))
	var g := reihen(k, 4 if breit else 2)
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 14)
	var fertig := not _a.ende.is_empty()
	var hole := func(s: GrowSpur) -> Array:
		var gr := s.gramm()
		var kwh := s.strom()
		var n: int = s.zahl
		var alle := s.gesamt() if not s.ende.is_empty() else gr * n
		# Bei mehreren Pflanzen gilt alles fürs ganze Zelt, dazu der Ertrag je Pflanze.
		var viele: bool = _a.zahl > 1 or (_b != null and _b.zahl > 1)
		return [[("Ertrag zusammen" if viele else "Ertrag, trocken") if fertig else "Blüte bisher", "%s g" % GrowStil.komma(alle, 0 if alle >= 10.0 else 1)], ["Je Pflanze", "%s g" % GrowStil.komma(gr, 0 if gr >= 10.0 else 1)] if viele else ["Tage", str(int(s.ende.get("tag", s.tage() - 1)))],
			["Ertrag je m²", "%d g" % roundi(gr / maxf(s.flaeche, 0.01))], ["THC", "%s %%" % GrowStil.komma(s.letzter("thc"))],
			["Licht insgesamt", "%s mol" % GrowStil.tausend(s.summe("dli") * s.flaeche * n)], ["Lampenstrom", "%d kWh" % roundi(kwh * n)],
			["Ertrag je kWh", "%s g" % GrowStil.komma(gr / maxf(kwh, 0.01), 2)], ["Gießwasser", "%d Liter" % roundi(s.letzter("liter") * n) if s.letzter("liter") > 0.0 else "aus dem Tank"]]
	var a: Array = hole.call(_a)
	var b: Array = hole.call(_b) if _b else []
	for i in a.size():
		var v := stil.stapel(0)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(v)
		v.add_child(stil.text(a[i][0], LEISE, ProgAussehen.KLEIN))
		v.add_child(stil.text(a[i][1], PAPIER, ProgAussehen.ERGEBNIS))
		if _b: v.add_child(stil.text("Vergleich: %s" % b[i][1], LEISE, ProgAussehen.KLEIN))
	k.add_child(text("Strom gerechnet mit einer guten LED (%s µmol je Joule) %s." % [GrowStil.komma(GrowSpur.LED), "für die Lampe über dem ganzen Zelt" if not _a.zelt.is_empty() else "nur für den Platz dieser Pflanze"], LEISE))

func _worte(ziel: Node) -> void:
	var farbe := {"leise": LEISE, "gut": GRUEN, "warnung": GELB, "fehler": ROT, "": PAPIER}
	var k := kasten(ziel, "Was sagt uns das?")
	for x in _a.urteil(): k.add_child(text(x[0], farbe[x[1]]))
	if _b:
		var v := kasten(ziel, "Im Vergleich")
		for x in _a.gegen(_b): v.add_child(text(x[0], farbe[x[1]]))
	var e := _a.ereignisse.filter(func(x): return x[1] != "warnung")
	if e.is_empty() and _b: return
	var p := kasten(ziel, "Was ist passiert?")
	if e.is_empty(): p.add_child(text("Keine Eingriffe. Sie ist von selbst gewachsen.", LEISE))
	for x in e.slice(maxi(0, e.size() - 9)): p.add_child(text("Tag %d: %s" % [int(x[0]), x[2]], {"fehler": ROT, "gut": GRUEN}.get(x[1], PAPIER)))

# reihen: [[Name, Farbe, Spalte], ...]. Spalte "" ist der Zuwachs.
func _diagramm(ziel: Node, titel: String, einheit: String, linien: Array, ende: float, stellen: int, von_null := true, gut := Callable(), gross := false) -> void:
	var k := kasten(ziel, titel)
	var h := HFlowContainer.new()
	h.add_theme_constant_override("h_separation", 20)
	h.add_theme_constant_override("v_separation", 2)
	k.add_child(h)
	var d := ProgDiagramm.new()
	d.schrift = stil.textschrift
	d.einheit = einheit
	d.stellen = stellen
	d.von_null = von_null
	d.gut = gut
	d.ende = maxf(ende, 7.0)
	d.bluete_ab = _a.bluete_ab()
	d.marken = _a.ereignisse.filter(func(x): return x[1] in ["fehler", "hand", "neu"]) if gross else []
	d.custom_minimum_size.y = 260 if gross else 200
	var schilder := []
	for q in linien:
		var pa: PackedVector2Array = _a.zuwachs() if q[2] == "" else _a.punkte(q[2])
		var pb := PackedVector2Array()
		if _b:
			pb = _b.zuwachs() if q[2] == "" else _b.punkte(q[2])
			d.linien.append({"name": q[0], "farbe": q[1], "punkte": pb, "zweit": true})
		d.linien.append({"name": q[0], "farbe": q[1], "punkte": pa})
		# Die Farbe steht im Kästchen, der Text bleibt in Schriftfarbe: So ist er in jedem Stil lesbar.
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
		schilder.append([s, q[0] if linien.size() > 1 else "", pa, pb, einheit, stellen])
	k.add_child(d)
	if gross: k.add_child(text("Fertig getrocknete Blüten wiegen rund 13 % mehr, weil etwas Wasser drin bleibt.", LEISE))
	d.zeigt.connect(_stelle)
	d.gewaehlt.connect(func(t):
		_fest = t
		_stelle(t))
	_bilder.append([d, schilder])

# Was an jedem Tag am meisten gebremst hat: eine Zeile je Grund.
func _bremsen(ziel: Node, ende: float) -> void:
	var k := kasten(ziel, "Was hat gebremst?")
	var l := _a.bremsen().filter(func(x): return x[0] != "Nichts").slice(0, 6)
	if l.is_empty():
		k.add_child(text("Noch nichts gemessen.", LEISE))
		return
	k.add_child(text("Jeder Tag zählt für den Grund, der am stärksten war.", LEISE))
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size.y = 32 * l.size() + 4
	k.add_child(c)
	var a := _a
	c.draw.connect(func():
		var f: Font = stil.textschrift
		var von := 122.0
		var breite := c.size.x - von - 78.0
		for i in l.size():
			var y := 32.0 * i + 4.0
			c.draw_string(f, Vector2(0, y + 19), WORT.get(l[i][0], l[i][0]), HORIZONTAL_ALIGNMENT_LEFT, von - 6.0, ProgAussehen.KLEIN, PAPIER)
			c.draw_rect(Rect2(von, y, breite, 24), ProgAussehen.EINGABE)
			var j := 0
			while j < a.bremse.size():
				if a.bremse[j] != l[i][0]:
					j += 1
					continue
				var b := j
				while b < a.bremse.size() and a.bremse[b] == l[i][0]: b += 1
				c.draw_rect(Rect2(von + breite * j / (ende + 1.0), y + 3, maxf(3.0, breite * (b - j) / (ende + 1.0)), 18), ProgAussehen.REGLER)
				j = b
			c.draw_string(f, Vector2(c.size.x - 72.0, y + 19), "1 Tag" if l[i][1] == 1 else "%d Tage" % l[i][1], HORIZONTAL_ALIGNMENT_RIGHT, 72, ProgAussehen.KLEIN, LEISE))
const WORT := {"CO2": "Nur CO2", "Ruhe": "Erholung", "Fäule": "Wurzelfäule", "Nässe": "Zu nass", "Durst": "Zu trocken"}

func _mehr(ziel: Node) -> void:
	var k := kasten(ziel, "Dieser Grow")
	var im_zelt := _a == _im_zelt()
	eingabe(k, "Name", _a.name, func(t):
		if t.strip_edges() == "": return
		_a.name = t.strip_edges().substr(0, 40)
		geaendert.emit())
	if not _a in liste: knopf(k, "Behalten", func():
		behalte(_a)
		_stand = ""
		auf(), "handeln")
	if _a.bericht.has("nummer") and ProgReel.kann() >= 0: knopf(k, "Reel machen", func():
		var nr := int(_a.bericht.nummer)
		var st := int(_a.bericht.get("stufe", -1))
		var th := str(_a.bericht.get("thema", ""))
		reel.emit({"nummer": nr, "plan": GrowBericht.thema(th, nr) if th != "" else GrowBericht.wuerfle(nr, {"stufe": st} if st >= 0 else {}), "ruhig": true}), "handeln")
	var kn := knopf(k, "Tabelle für Excel", func(): pass)
	kn.pressed.connect(func():
		if sichere_datei(_a.name.validate_filename() + ".csv", _a.tabelle()): return
		if not zeige_text(_a.tabelle(), "Kopier den Text und füg ihn in Excel oder Google Tabellen ein."):
			DisplayServer.clipboard_set(_a.tabelle())
			kn.text = "Kopiert")
	if _a in liste: knopf(k, "Nicht mehr behalten" if im_zelt else "Löschen", func():
		liste.erase(_a)
		geaendert.emit()
		_stand = ""
		auf())

# --- Zeiger ------------------------------------------------------------------------------------
# Alle Diagramme und Zahlen auf einen Tag stellen. -1: der angetippte Tag oder der letzte.
func _stelle(t: float) -> void:
	if t < 0.0: t = _fest
	var tag := t if t >= 0.0 else float(_a.tage() - 1)
	for b in _bilder:
		b[0].stelle_zeiger(t)
		for s in b[1]:
			var va := ProgDiagramm.wert_am(s[2], tag)
			var w := "–" if is_nan(va) else GrowStil.komma(va, s[5])
			if _b:
				var vb := ProgDiagramm.wert_am(s[3], tag)
				w += " / %s" % ("–" if is_nan(vb) else GrowStil.komma(vb, s[5]))
			s[0].text = ("%s %s %s" % [s[1], w, s[4]]).strip_edges()
	_schreibe_tag(tag)

var _tag_alt := ""
func _schreibe_tag(t: float) -> void:
	if _tag_kasten == null: return
	var e := _a.ereignisse.filter(func(x): return int(x[0]) == int(t))
	var schl := str([t, _a.get_instance_id(), _tag_kasten.get_instance_id()])
	if schl == _tag_alt: return
	_tag_alt = schl
	leer(_tag_kasten)
	_tag_kasten.add_child(stil.text("Tag %d" % int(t), GELB, ProgAussehen.ERGEBNIS))
	var ab := _a.bluete_ab()
	_tag_kasten.add_child(text(_a.phase_am(t) + (", Blütetag %d" % (int(t) - ab + 1) if ab >= 0 and t >= ab else "")))
	var br: String = _a.bremse[int(t)] if int(t) < _a.bremse.size() else ""
	if br != "" and br != "Nichts": _tag_kasten.add_child(text("Bremst: %s" % WORT.get(br, br), LEISE))
	for x in e.slice(0, 4): _tag_kasten.add_child(text(x[2], ProgDiagramm.farbe_von(x[1]) if x[1] != "hand" else PAPIER))
	if _fest < 0.0: _tag_kasten.add_child(text("Tipp in ein Diagramm, um einen Tag festzuhalten.", LEISE))
	if not _a.fotos.is_empty():
		var s := _a
		knopf(_tag_kasten, "Diesen Tag im Zelt ansehen", func(): ins_zelt.emit(s, t), "handeln" if _fest >= 0.0 else "still")
