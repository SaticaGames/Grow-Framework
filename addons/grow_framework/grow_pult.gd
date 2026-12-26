class_name GrowPult
extends PanelContainer

# Das Bedienpult eines Raums.
#
# Oben stehen immer die vier Werte, auf die es ankommt, jeder mit seinem guten Bereich.
# Darunter sechs Reiter. Das Fenster ist immer gleich groß, lange Listen rollen.
# Aussehen kommt aus GrowStil.
#
#	var p := GrowPult.neu(raum)
#	p.plan = plan        # für Arbeit und Ernten
#	p.buch = buch
#	p.zeige("pflanzen")

signal geaendert(teil: String)
signal lupe_auf(p: GrowPflanze)
signal laden_auf(was: String)
signal brett_auf
signal zu

# Welches Gerät auf welchem Reiter sitzt. Die alten Namen gehen weiter.
const TEILE := {"uhr": "Zeitschaltuhr", "lampe": "Lampe", "abluft": "Abluft", "ventilator": "Ventilator", "entfeuchter": "Entfeuchter", "befeuchter": "Befeuchter",
	"wasser": "Wasser", "tuer": "Tür", "pflanzen": "Pflanzen", "gesundheit": "Gesundheit", "arbeit": "Arbeit"}
const REITER := {"pflanzen": "Pflanzen", "gesundheit": "Gesundheit", "licht": "Licht", "klima": "Klima", "wasser": "Wasser", "arbeit": "Arbeit"}
const WOHIN := {"uhr": "licht", "lampe": "licht", "abluft": "klima", "ventilator": "klima", "entfeuchter": "klima", "befeuchter": "klima", "tuer": "klima"}

var raum: GrowRaum
var plan: GrowPlan
var buch: GrowBuch
var fehlt: Callable
var gewaehlt := "pflanzen"
var schrift := 0
var stil: GrowStil

var _kopf: HBoxContainer
var _inhalt: VBoxContainer
var _rolle: ScrollContainer
var _hinweis: Label
var _werte := []
var _malen: Array[Control] = []
var _uhrtext: Label
var _seit := 0.0


static func neu(r: GrowRaum, fehlt_ := Callable(), gr := 0) -> GrowPult:
	var p := GrowPult.new()
	p.raum = r
	p.fehlt = fehlt_
	p.schrift = gr
	return p


func _ready() -> void:
	stil = GrowStil.an()
	add_theme_stylebox_override("panel", stil.fenster())
	custom_minimum_size = Vector2(1360, 850)
	var v := stil.stapel(14)
	add_child(v)
	_kopf = stil.reihe(4)
	v.add_child(_kopf)

	var vier := stil.reihe(10)
	v.add_child(vier)
	_wert(vier, "Wärme an den Spitzen", 16.0, 36.0, 1, "%s bis %s °C")
	_wert(vier, "Luftfeuchte", 25.0, 90.0, 0, "%s bis %s %%")
	_wert(vier, "Sog der Luft (VPD)", 0.2, 2.4, 2, "%s bis %s kPa")
	_wert(vier, "Licht an den Spitzen", 0.0, 1600.0, 0, "%s bis %s µmol")

	_inhalt = stil.stapel(10)
	_rolle = stil.rolle(_inhalt)
	v.add_child(_rolle)
	_hinweis = stil.text("", stil.hell, stil.groesse + 1, true)
	_hinweis.custom_minimum_size.y = 28
	v.add_child(_hinweis)
	zeige(gewaehlt)
	_frisch()


func sagt(t: String) -> void: if _hinweis: _hinweis.text = t


# --- Die vier Werte oben --------------------------------------------------------
func _lies(i: int) -> Array: # [jetzt, gut_von, gut_bis]
	match i:
		0: return [raum.kronen_temp()] + raum.gut_bereich(1)
		1: return [raum.feuchte] + raum.gut_bereich(2)
		2: return [raum.vpd()] + raum.vpd_soll()
		_:
			# Nachts zeigt es, was tagsüber ankommt: danach stellt man die Lampe ein.
			var gr := 0.0
			for p in raum.pflanzen(): if p.lebt(): gr = maxf(gr, p.wuchs)
			return [raum.ppfd_spitze()] + ([600.0, 1050.0] if raum.in_bluete() else ([100.0, 300.0] if gr < 0.12 else [300.0, 650.0]))

func _wert(ziel: Node, name_: String, lo: float, hi: float, stellen: int, gut: String) -> void:
	var i := _werte.size()
	var f := stil.flaeche(stil.tief, 16, 12)
	f.size_flags_horizontal = SIZE_EXPAND_FILL
	ziel.add_child(f)
	var v := stil.stapel(6)
	f.add_child(v)
	var o := stil.reihe(6)
	v.add_child(o)
	o.add_child(stil.text(name_, stil.hell))
	var schild := stil.schild(0, "Passt")
	o.add_child(schild)
	var m := stil.reihe(10)
	v.add_child(m)
	var zahl := stil.titel("", stil.hell, roundi(stil.groesse * 2.6))
	m.add_child(zahl)
	var trend := stil.text("", stil.hell, stil.groesse)
	trend.size_flags_vertical = SIZE_FILL
	trend.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	m.add_child(trend)
	var sk := stil.skala(lo, hi, _lies.bind(i))
	v.add_child(sk)
	_malen.append(sk)
	var unten := stil.text("", stil.hell, stil.groesse - 1)
	v.add_child(unten)
	_werte.append({"schild": schild, "zahl": zahl, "trend": trend, "unten": unten, "stellen": stellen, "gut": gut})

func _frisch() -> void:
	if not is_instance_valid(raum): return
	var blind := _grund("messgeraet") if fehlt.is_valid() else ""
	for i in _werte.size():
		var w: Dictionary = _werte[i]
		var a := _lies(i)
		var breit: float = maxf(a[2] - a[1], 0.01)
		var ab: float = (a[1] - a[0]) / breit if a[0] < a[1] else ((a[0] - a[2]) / breit if a[0] > a[2] else 0.0)
		# Knapp daneben kann warten, weit daneben nicht.
		var st := 0 if ab <= 0.0 else (1 if ab < 0.25 else (2 if ab < 0.7 else 3))
		w.zahl.text = "?" if blind != "" else GrowStil.komma(a[0], w.stellen)
		w.unten.text = blind if blind != "" else "Gut: " + w.gut % [GrowStil.komma(a[1], 2 if i == 2 else (1 if i == 0 else 0)), GrowStil.komma(a[2], 2 if i == 2 else (1 if i == 0 else 0))]
		w.trend.text = "" if blind != "" or i > 1 else ["fällt", "", "steigt"][raum.trend(i + 1) + 1]
		if i == 3 and not raum.licht_an(): w.trend.text = "Lampe ist aus"
		w.schild.visible = blind == ""
		w.schild.add_theme_stylebox_override("panel", stil.kasten(stil.stufen[st], 10, 3))
		var l: Label = w.schild.get_child(0)
		l.text = "Passt" if st == 0 else ("Zu niedrig" if a[0] < a[1] else "Zu hoch")
		l.add_theme_color_override("font_color", stil.stufen_schrift[st])


# --- Reiter ---------------------------------------------------------------------
func _grund(teil: String) -> String: return fehlt.call(teil) if fehlt.is_valid() else ("Keine Lampe eingebaut." if teil in ["lampe", "uhr"] and raum.lampe == null else "")

func zeige(teil: String) -> void:
	var vor := gewaehlt
	gewaehlt = WOHIN.get(teil, teil)
	if _inhalt == null: return
	for c in _kopf.get_children():
		_kopf.remove_child(c)
		c.queue_free()
	var n := stil.titel(raum.anzeige())
	n.size_flags_horizontal = SIZE_EXPAND_FILL
	_kopf.add_child(n)
	for t in REITER: _kopf.add_child(stil.knopf(REITER[t], func():
		sagt("")
		zeige(t), "hell" if t == gewaehlt else "still", 48))
	_kopf.add_child(stil.knopf("Schließen", func(): zu.emit(), "still", 48))
	var stand := _rolle.scroll_vertical if vor == gewaehlt else 0
	for c in _inhalt.get_children():
		_inhalt.remove_child(c)
		c.queue_free()
	_uhrtext = null
	while _malen.size() > _werte.size(): _malen.pop_back()
	match gewaehlt:
		"licht": _licht()
		"klima": _klima()
		"wasser": _wasser()
		"pflanzen": _pflanzen()
		"gesundheit": _gesundheit()
		"arbeit": _arbeit()
	_rolle.set_deferred("scroll_vertical", stand)

func _tat(teil: String, satz := "") -> void:
	geaendert.emit(teil)
	if satz != "": sagt(satz)
	if is_inside_tree():
		_frisch()
		zeige(gewaehlt)

func _reihe(l: Array, an: int, tu: Callable, ziel: Node, teil: String) -> void:
	var r := stil.reihe(4)
	ziel.add_child(r)
	for i in l.size():
		var b := stil.knopf(l[i], func():
			tu.call(i)
			_tat(teil), "gewaehlt" if i == an else "still", 48)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		r.add_child(b)

func _regler(name_: String, wert: String, tu: Callable, ziel: Node, teil: String) -> void:
	var r := stil.reihe(8)
	ziel.add_child(r)
	var l := stil.text(name_, stil.hell, 0, true)
	l.size_flags_vertical = SIZE_SHRINK_CENTER
	r.add_child(l)
	for d in [-1, 1]:
		var b := stil.knopf("−" if d < 0 else "+", func():
			tu.call(d)
			_tat(teil), "hell", 48)
		b.custom_minimum_size.x = 52
		r.add_child(b)
		if d < 0:
			var w := stil.titel(wert, stil.hell, roundi(stil.groesse * 1.9))
			w.custom_minimum_size.x = 130
			w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			r.add_child(w)

func _block(ziel: Node, titel := "", text := "") -> VBoxContainer:
	var f := stil.flaeche(stil.tief, 18, 14)
	f.size_flags_horizontal = SIZE_EXPAND_FILL
	ziel.add_child(f)
	var v := stil.stapel(10)
	f.add_child(v)
	if titel != "": v.add_child(stil.titel(titel, stil.hell, roundi(stil.groesse * 1.9)))
	if text != "": v.add_child(stil.text(text))
	return v

func _zwei(spalten := 2) -> GridContainer:
	var g := GridContainer.new()
	g.columns = spalten
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	_inhalt.add_child(g)
	return g


# --- Licht ----------------------------------------------------------------------
func _licht() -> void:
	var g := _zwei()
	var a := _block(g, "Lampe")
	if _grund("lampe") != "": a.add_child(stil.text(_grund("lampe")))
	else: _lampe(a)
	var b := _block(g, "Zeitschaltuhr")
	if _grund("uhr") != "": b.add_child(stil.text(_grund("uhr")))
	else: _uhr(b)

func _lampe(v: VBoxContainer) -> void:
	v.add_child(stil.text(raum.lampe.name + ("" if raum.lampen_zahl < 2 else ", %d Stück" % raum.lampen_zahl), stil.hell, 0, true))
	var k := Control.new()
	k.custom_minimum_size = Vector2(300, 190)
	k.size_flags_horizontal = SIZE_EXPAND_FILL
	k.draw.connect(_karte.bind(k))
	v.add_child(k)
	_regler("Abstand", "%d cm" % raum.lampen_abstand, func(d): raum.lampen_abstand = clampf(raum.lampen_abstand + d * 5, 15, 120), v, "lampe")
	if raum.lampe.dimmbar: _regler("Helligkeit", "%d %%" % roundi(raum.dimmer * 100), func(d): raum.dimmer += d * 0.1, v, "lampe")
	v.add_child(stil.text("Schnitt %d µmol/m²/s, Tagesmenge %d mol/m². Keimlinge brauchen 100 bis 300, Wachstum 300 bis 600, Blüte ab 600. Näher ist heller, aber auch wärmer." % [raum.ppfd_mittel(), raum.dli()], stil.hell, stil.groesse - 1))

static func _farbe(v: float) -> Color:
	var f := [[0.0, "#16224f"], [150.0, "#24479c"], [300.0, "#3f8f86"], [600.0, "#8fc97a"], [900.0, "#ffd23f"], [1100.0, "#f58a2c"], [1500.0, "#cf2e22"]]
	for i in f.size() - 1: if v <= f[i + 1][0]: return Color(f[i][1]).lerp(Color(f[i + 1][1]), (v - f[i][0]) / (f[i + 1][0] - f[i][0]))
	return Color(f[-1][1])

func _karte(k: Control) -> void:
	var sx := 9 if raum.groesse.x > raum.groesse.z * 1.2 else 7
	var c := Vector2(k.size.x / sx, k.size.y / 5)
	var f := stil.fettschrift if stil.fettschrift else get_theme_default_font()
	for i in sx: for j in 5:
		var v := raum.ppfd(((i + 0.5) / sx - 0.5) * raum.groesse.x, ((j + 0.5) / 5.0 - 0.5) * raum.groesse.z)
		k.draw_rect(Rect2((Vector2(i, j) * c).round(), (c - Vector2(3, 3)).round()), _farbe(v))
		var gr := int(minf(c.x * 0.4, stil.groesse - 2))
		var t := str(roundi(v / 5.0) * 5)
		k.draw_string(f, Vector2(i, j) * c + Vector2((c.x - 3 - f.get_string_size(t, 0, -1, gr).x) / 2, c.y / 2 + gr * 0.35), t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, stil.dunkel if _farbe(v).get_luminance() > 0.28 else Color.WHITE)

func _uhr(v: VBoxContainer) -> void:
	var h := stil.reihe(18)
	v.add_child(h)
	var bild := GrowUhrBild.neu(raum.uhr, raum._stunde, 236)
	bild.size_flags_vertical = SIZE_SHRINK_BEGIN
	bild.geaendert.connect(func(): geaendert.emit("uhr"))
	h.add_child(bild)
	var s := stil.stapel(8)
	h.add_child(s)
	_uhrtext = stil.text("")
	s.add_child(_uhrtext)
	s.add_child(stil.text("Stifte anklicken oder drüberziehen. Gelb heißt Licht an.", stil.hell, stil.groesse - 1))
	var u := raum.uhr
	var fertig := [[18.0, "18/6"], [20.0, "20/4"], [12.0, "12/12"], [24.0, "24/0"]]
	var an := -1
	for i in fertig.size(): if is_equal_approx(u.stunden(), fertig[i][0]): an = i
	_reihe(fertig.map(func(p): return p[1]), an, func(i): u.stelle(maxf(u.beginn(), 0.0) if u.beginn() >= 0 else 6.0, fertig[i][0]), v, "uhr")
	_regler("Licht ab", GrowSchaltuhr.zeit(maxf(u.beginn(), 0.0)), func(d): u.dreh(d), v, "uhr")
	_regler("Dauer", GrowSchaltuhr._st(u.stunden()), func(d): u.stelle(maxf(u.beginn(), 0.0), clampf(u.stunden() + d * 0.5, 0.0, 24.0)), v, "uhr")
	_reihe(["Automatik", "Immer an", "Immer aus"], u.modus, func(i): u.modus = i, v, "uhr")


# --- Klima ----------------------------------------------------------------------
func _klima() -> void:
	var kurven := _zwei()
	for i in 2:
		var b := _block(kurven, "", ["Wärme, letzte sechs Stunden", "Luftfeuchte, letzte sechs Stunden"][i])
		var k := Control.new()
		k.custom_minimum_size = Vector2(300, 84)
		k.size_flags_horizontal = SIZE_EXPAND_FILL
		k.draw.connect(_kurve.bind(k, i + 1))
		b.add_child(k)
		_malen.append(k)
	var g := _zwei()
	for x in [["abluft", "Zieht warme, feuchte Luft durch den Kohlefilter. Kühlt, trocknet und hält den Geruch zurück."],
			["ventilator", "Bewegte Luft kühlt die Spitzen und hält Schimmel fern. Stufe 3 gibt Windbrand."],
			["entfeuchter", "Trocknet die Luft, heizt aber etwas. Wichtig bei dicken Blüten."],
			["befeuchter", "Gut für Stecklinge und trockene Winterluft. In der Blüte meistens aus."]]:
		var teil: String = x[0]
		var gr := _grund(teil)
		if teil == "befeuchter" and gr != "": continue
		var v := _block(g, TEILE[teil], x[1] if gr == "" else gr)
		if gr == "": _reihe(["Aus", "1", "2", "3"], int(raum.get(teil)), func(i): raum.set(teil, i), v, teil)
	var t := _block(_inhalt, "Tür", "Zu hält Licht und Geruch besser, staut aber Wärme und Feuchte. In der Blüte muss es nachts dunkel sein.")
	_reihe(["Offen", "Zu"], 1 if raum.zu else 0, func(i): raum.zu = i == 1, t, "tuer")
	_inhalt.add_child(stil.text("%s zieht gerade %s Watt." % ["Das Zelt" if raum.ist_zelt() else "Der Raum", GrowStil.tausend(raum.watt())]))

func _kurve(k: Control, spalte: int) -> void:
	k.draw_rect(Rect2(Vector2.ZERO, k.size), stil.brett)
	if fehlt.is_valid() and _grund("messgeraet") != "": return
	var lo := 16.0 if spalte == 1 else 30.0
	var hi := 38.0 if spalte == 1 else 90.0
	var y := func(v: float) -> float: return k.size.y * (1.0 - clampf((v - lo) / (hi - lo), 0, 1))
	var gut := raum.gut_bereich(spalte)
	k.draw_rect(Rect2(0, y.call(gut[1]), k.size.x, y.call(gut[0]) - y.call(gut[1])), Color(stil.gut, 0.3))
	var jetzt: float = raum._uhr().minute
	var vor := Vector2.INF
	for e in raum.verlauf + [[jetzt, raum.kronen_temp(), raum.feuchte]]:
		if e[0] < jetzt - 360.0 or e[0] > jetzt: continue
		var p := Vector2((k.size.x - 6.0) * (e[0] - jetzt + 360.0) / 360.0, y.call(e[spalte]))
		if vor != Vector2.INF: k.draw_line(vor, p, stil.hell if e[spalte] <= gut[1] and e[spalte] >= gut[0] else (stil.stufen[2] if e[spalte] <= gut[1] + (4.5 if spalte == 1 else 13.0) else stil.stufen[3]), 3.0)
		vor = p
	if vor != Vector2.INF: k.draw_rect(Rect2(vor - Vector2(4, 4), Vector2(9, 9)), stil.hell)


# --- Wasser ---------------------------------------------------------------------
func _wasser() -> void:
	var t := raum.tank
	if t == null:
		_block(_inhalt, "Kein Wassertank", "Hier wird von Hand gegossen. Mit einem Tank laufen Tropfer und Hydro von selbst.")
		return
	var schlecht: bool = t.voll() < 0.2 or t.kippt() or t.temp > 22.5
	var v := _block(_inhalt, "Tank: %d von %d Litern" % [t.liter, t.groesse])
	v.add_child(stil.balken(t.voll(), stil.stufen[2] if t.voll() < 0.2 else stil.wasser, stil.feld, 18))
	v.add_child(stil.text("pH %s, EC %s, %s °C, vor %d Tagen gewechselt." % [GrowStil.komma(t.ph), GrowStil.komma(t.ec), GrowStil.komma(t.temp, 0), t.seit_wechsel]))
	if schlecht: v.add_child(stil.text("Alle 7 bis 10 Tage wechseln. Über 22 Grad oder ohne Pumpe faulen Hydro-Wurzeln.", stil.stufen[2], 0, true))
	var r := stil.reihe()
	v.add_child(r)
	r.add_child(stil.knopf("Auffüllen", func():
		if geaendert.get_connections().is_empty(): t.fuelle(t.groesse - t.liter, 6.0, 1.4)
		_tat("tank_fuellen", "Der Tank ist an der Reihe."), "handeln"))
	r.add_child(stil.knopf("Altes Wasser ablassen", func():
		t.leere()
		_tat("wasser", "Der Tank ist leer. Jetzt frisch auffüllen.")))
	_reihe(["Pumpe aus", "Pumpe an"], 1 if t.pumpe else 0, func(i): t.pumpe = i == 1, v, "wasser")
	if raum.tropfer or t.dosierer:
		var d := _block(_inhalt, "Automatik")
		if raum.tropfer:
			_regler("Gießt unter", "%d %%" % t.grenze, func(x): t.grenze = clampf(t.grenze + x * 5, 20, 85), d, "wasser")
			_regler("Gießt bis", "%d %%" % t.ziel, func(x): t.ziel = clampf(t.ziel + x * 5, 40, 115), d, "wasser")
		if t.dosierer:
			_regler("EC-Soll", GrowStil.komma(t.ec_soll), func(x): t.ec_soll = clampf(t.ec_soll + x * 0.1, 0.2, 2.6), d, "wasser")
			_regler("pH-Soll", GrowStil.komma(t.ph_soll), func(x): t.ph_soll = clampf(t.ph_soll + x * 0.1, 5.0, 7.0), d, "wasser")


# --- Pflanzen -------------------------------------------------------------------
func _pflanzen() -> void:
	var g := _zwei(3)
	var n := 0
	for c in raum.get_children():
		if c is GrowTisch:
			_pflanzenkarte(g, c)
			n += 1
	for p in raum.pflanzen():
		if p.get_parent() is GrowTisch: continue
		_pflanzenkarte(g, p)
		n += 1
	if n == 0: _block(_inhalt, "Hier steht nichts", "Setz einen Samen oder hol Stecklinge.")
	# Bei ein oder zwei Karten bleibt die Breite trotzdem gleich.
	while n > 0 and n < 3:
		g.add_child(stil.platz())
		n += 1

func _pflanzenkarte(ziel: Node, z) -> void:
	var tisch: bool = z is GrowTisch
	var f := PanelContainer.new()
	f.add_theme_stylebox_override("panel", stil.flaeche(stil.karte, 0, 0).get_theme_stylebox("panel"))
	f.size_flags_horizontal = SIZE_EXPAND_FILL
	ziel.add_child(f)
	var v := stil.stapel(0)
	f.add_child(v)
	var leer: bool = tisch and z.muster.is_empty()
	var pr: Array = []
	if tisch: for x in z.probleme(): pr.append(["%s auf etwa %d" % [x.was, x.pflanzen] if x.anteil < 0.99 else x.was, x.stufe])
	else: pr = z.probleme()
	var st := 0
	for x in pr: st = maxi(st, int(x[1]))
	var tot: bool = not leer and (z.lebende() == 0 if tisch else not z.lebt())
	if tot: st = 3
	var o := PanelContainer.new()
	o.add_theme_stylebox_override("panel", stil.kasten(stil.karte_feld if leer else stil.stufen[st], 14, 5))
	v.add_child(o)
	var or_ := stil.reihe()
	o.add_child(or_)
	var os_ := stil.dunkel if leer else stil.stufen_schrift[st]
	or_.add_child(stil.text("Tisch %d" % z.nummer() if tisch else "Einzelne Pflanze", os_, 0, true))
	or_.add_child(stil.text("Leer" if leer else ("Eingegangen" if tot else stil.stufen_wort[st]), os_, 0, true, false))
	var i := MarginContainer.new()
	for s in ["left", "right"]: i.add_theme_constant_override("margin_" + s, 14)
	for s in ["top", "bottom"]: i.add_theme_constant_override("margin_" + s, 11)
	i.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(i)
	var w := stil.stapel(8)
	i.add_child(w)
	if leer:
		w.add_child(stil.text("Wartet auf neue Pflanzen.", stil.dunkel))
		return
	var p: GrowPflanze = z.schlimmste() if tisch else z
	var k := stil.reihe()
	w.add_child(k)
	var name_ := stil.titel(p.sorte.name, stil.dunkel, roundi(stil.groesse * 1.75))
	name_.size_flags_horizontal = SIZE_EXPAND_FILL
	name_.clip_text = true
	k.add_child(name_)
	k.add_child(stil.text("%d Pflanzen" % z.lebende() if tisch else p.phase(), stil.dunkel, stil.groesse - 1, false, false))
	var b := stil.reihe(8)
	w.add_child(b)
	b.add_child(stil.text("Wasser", stil.dunkel, stil.groesse - 1, false, false))
	b.add_child(stil.balken((z.mittel("wasser") if tisch else p.wasser) / 100.0, stil.wasser))
	b.add_child(stil.text("Reife", stil.dunkel, stil.groesse - 1, false, false))
	b.add_child(stil.balken(z.bluete() if tisch else p.bluete, stil.reife))
	var worte := []
	for x in pr.slice(0, 2): worte.append(String(x[0]))
	var br := p.bremse()
	var satz := ", ".join(worte) if not worte.is_empty() else ("Bremst gerade: %s" % br.name if not br.is_empty() and br.has("name") else "Nichts Auffälliges.")
	var tx := stil.text(satz, stil.dunkel, stil.groesse - 1)
	tx.size_flags_vertical = SIZE_EXPAND_FILL
	tx.custom_minimum_size.y = (stil.groesse - 1) * 1.5
	w.add_child(tx)
	var kn := stil.reihe(6)
	w.add_child(kn)
	var reif: bool = z.bluete() >= 1.0 if tisch else p.reif() and p.bluete >= 1.0
	var ort: String = ("Tisch %d" % z.nummer()) if tisch else p.sorte.name
	if reif: _kn(kn, "Ernten", func(): _ernten(z, ort), "handeln")
	_kn(kn, "Gießen", func():
		if tisch: z.giesse_voll()
		else: p.giesse(100.0 - p.wasser, p.substrat.ph_ideal, p.ec_soll() if p.echt() else 0.0)
		_tat("giessen", "%s ist gegossen%s." % [ort, ", alle %d Pflanzen" % z.lebende() if tisch else ""]), "karte" if reif else "handeln")
	_kn(kn, "Nachsehen", func():
		var neu_ := {}
		for q in (z.muster if tisch else [p]): for id in q.scoute(0.9): neu_[id] = true
		var gefunden := []
		for id in neu_: gefunden.append(String(GrowPlage.ARTEN[id].name if GrowPlage.ARTEN.has(id) else GrowSeuche.ARTEN[id].name))
		_tat("scouten", "%s: %s" % [ort, "Nichts Neues gefunden." if gefunden.is_empty() else "Gefunden: %s." % ", ".join(gefunden)]), "karte")
	_kn(kn, "Lupe", func(): lupe_auf.emit(p), "karte")

func _kn(r: Node, t: String, tu: Callable, art: String) -> void:
	var b := stil.knopf(t, tu, art, 40)
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	for z in ["normal", "hover", "pressed"]:
		var s: StyleBoxFlat = b.get_theme_stylebox(z)
		s.content_margin_left = 6
		s.content_margin_right = 6
	r.add_child(b)

func _ernten(z, ort: String) -> void:
	if plan == null:
		_tat("ernten")
		return
	var tisch: bool = z is GrowTisch
	var a = plan.neu("ernten", "Ernten", z, z.zahl * 1.2 if tisch else 25.0, 3, 2.0)
	_tat("ernten", ("%s steckt jetzt am Brett. Teil jemanden ein." if a else "%s steckt schon am Brett.") % ort)


# --- Gesundheit -----------------------------------------------------------------
func _gesundheit() -> void:
	var alle := raum.pflanzen()
	if alle.is_empty():
		_block(_inhalt, "Hier steht nichts")
		return
	var plagen := {}
	var seuchen := {}
	var helfer := {}
	for p in alle:
		for id in p.befall:
			var za := float(p.befall[id].get("zahl", 0.0))
			if za > 0.004 and (p.entdeckt.has(id) or za > 0.12): plagen[id] = maxf(float(plagen.get(id, 0.0)), za)
		for id in p.infekt: if p.infekt[id].get("bekannt", false): seuchen[id] = maxf(float(seuchen.get(id, 0.0)), float(p.infekt[id].get("staerke", 0.0)))
		for a in p.helfer: helfer[a] = maxf(float(helfer.get(a, 0.0)), float(p.helfer[a].get("zahl", 0.0)))
	var g := _zwei()

	var s := _block(g, "Schädlinge")
	if plagen.is_empty(): s.add_child(stil.text("Nichts gefunden. Kleine Mengen sieht man erst, wenn man die Blätter umdreht."))
	for id in plagen:
		var w: float = plagen[id]
		var r := stil.reihe()
		s.add_child(r)
		r.add_child(stil.schild(3 if w > 0.5 else (2 if w > 0.15 else 1), ["", "Wenige", "Viele", "Überall"][3 if w > 0.5 else (2 if w > 0.15 else 1)]))
		r.add_child(stil.text(String(GrowPlage.ARTEN[id].name), stil.hell, 0, true))
		for m in ["kaliseife", "neem", "spray"]:
			if m in GrowPlage.ARTEN[id].gegen:
				r.add_child(stil.knopf(String(GrowPlage.MITTEL[m].name), func():
					for p in alle: p.behandle(m)
					_tat("behandeln", "Gespritzt mit %s." % GrowPlage.MITTEL[m].name), "handeln"))
	var sk := stil.reihe()
	s.add_child(sk)
	sk.add_child(stil.knopf("Blätter umdrehen", func():
		for p in alle: p.scoute(0.85)
		_tat("scouten", "Alles durchgesehen."), "handeln" if plagen.is_empty() else "still"))
	sk.add_child(stil.knopf("Gelbtafeln abnehmen" if raum.leimtafeln else "Gelbtafeln aufhängen", func():
		raum.leimtafeln = not raum.leimtafeln
		_tat("leimtafeln", "Die Tafeln fangen, was fliegt. So sieht man es früher." if raum.leimtafeln else "Die Tafeln sind ab.")))

	var k := _block(g, "Krankheiten")
	if seuchen.is_empty(): k.add_child(stil.text("Nichts bekannt. Das Viroid sieht man meistens nicht, da hilft nur ein Test."))
	for id in seuchen:
		var r := stil.reihe()
		k.add_child(r)
		r.add_child(stil.schild(3, "%d %%" % roundi(float(seuchen[id]) * 100.0)))
		r.add_child(stil.text("%s. %s" % [GrowSeuche.ARTEN[id].name, GrowSeuche.ARTEN[id].tu]))
	var kr := stil.reihe()
	k.add_child(kr)
	kr.add_child(stil.knopf("Auf Viroid testen", func():
		var probe := []
		for i in mini(6, alle.size()): probe.append(alle[i * alle.size() / mini(6, alle.size())])
		var treffer := 0
		for p in probe: if p.teste_auf("hlvd"): treffer += 1
		_tat("testen", "%d Proben, %s." % [probe.size(), "keine auffällig. Ganz sicher ist das nicht" if treffer == 0 else "%d davon positiv" % treffer]), "handeln"))

	var n := _block(g, "Nützlinge", "Lebende Helfer gegen Schädlinge. Spritzen schadet ihnen auch.")
	var nr := HFlowContainer.new()
	nr.add_theme_constant_override("h_separation", 6)
	nr.add_theme_constant_override("v_separation", 6)
	n.add_child(nr)
	for a in GrowPlage.NUETZLINGE:
		var da: float = helfer.get(a, 0.0)
		nr.add_child(stil.knopf("%s%s" % [GrowPlage.NUETZLINGE[a].name, (" %d %%" % roundi(da * 100.0)) if da > 0.0 else ""], func():
			for p in alle: p.setze_nuetzlinge(a, 1.0)
			_tat("nuetzlinge", "%s ausgesetzt." % GrowPlage.NUETZLINGE[a].name), "gewaehlt" if da > 0.0 else "still"))

	if plan:
		var w := _block(g, "Scheren", "Eine verseuchte Schere trägt das Viroid von Pflanze zu Pflanze.")
		var fl := HFlowContainer.new()
		fl.add_theme_constant_override("h_separation", 6)
		fl.add_theme_constant_override("v_separation", 6)
		w.add_child(fl)
		for pe in plan.leute:
			if pe.werkzeug: fl.add_child(stil.schild(0 if pe.werkzeug.sauber() else 3, pe.name + (": sauber" if pe.werkzeug.sauber() else ": verseucht")))
		w.add_child(stil.knopf("Alle in Chlor legen", func():
			for pe in plan.leute: if pe.werkzeug: pe.werkzeug.reinige("chlor10", 2.0)
			_tat("putzen", "Alle Scheren lagen zwei Minuten in Chlor."), "handeln"))


# --- Arbeit ---------------------------------------------------------------------
func _arbeit() -> void:
	if plan == null:
		_block(_inhalt, "Kein Arbeitsplan", "Hier machst du alles selbst.")
		return
	var gr := plan.gruppen(raum)
	if gr.is_empty(): _block(_inhalt, "Nichts zu tun", "Für diesen Raum steht gerade nichts an.")
	for g in gr:
		var f := stil.flaeche(stil.tief, 14, 10)
		_inhalt.add_child(f)
		var r := stil.reihe(14)
		f.add_child(r)
		r.add_child(stil.schild(g.dringend))
		var n := stil.titel(g.titel, stil.hell, roundi(stil.groesse * 1.6))
		n.custom_minimum_size.x = 280
		r.add_child(n)
		var wo := stil.text("%s, %s" % [g.wo, GrowStil.dauer(g.minuten)])
		wo.size_flags_vertical = SIZE_SHRINK_CENTER
		r.add_child(wo)
		var wer := stil.text(g.wer.name if g.wer else "Noch niemand", stil.hell if g.wer else stil.stufen[2], 0, true, false)
		wer.size_flags_vertical = SIZE_SHRINK_CENTER
		r.add_child(wer)
	if not brett_auf.get_connections().is_empty(): _inhalt.add_child(stil.knopf("Zum Steckbrett", func(): brett_auf.emit(), "handeln", 48))
	else: _inhalt.add_child(stil.knopf("Rest verteilen", func():
		plan.verteile_alles()
		_tat("arbeit"), "handeln", 48))
	if buch: _block(_inhalt, "Gestern", buch.tagesbericht(plan.tag() - 1).strip_edges())


func _process(d: float) -> void:
	if not is_instance_valid(raum): return
	_seit += d
	if _seit < 0.15: return
	_seit = 0.0
	_frisch()
	for k in _malen: if is_instance_valid(k): k.queue_redraw()
	if _uhrtext and is_instance_valid(_uhrtext):
		var n := raum.uhr.nacht()
		_uhrtext.text = raum.uhr.text(raum._stunde()) + ". " + ("In der langen Nacht blühen die Pflanzen." if n > 10.0 else ("Die Nacht ist zu kurz zum Blühen, sie wachsen." if n > 0 else "Keine Nacht, sie wachsen.")) + ("" if raum.strom else " Der Strom ist weg!")
