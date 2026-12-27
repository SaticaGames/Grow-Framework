class_name ProgChemie
extends ProgBlick
# Die Chemie der Pflanze im Zelt: jede Reaktion, jedes Molekül, jedes Atom. Gerechnet in GrowChemie.

var zelt: ProgSim
var _k: Container
var _stoff := "thca"
var _gruppe := "harz"
var _zeit := "heute"
var _element := "C"
var _mol: ProgMolekuel
var _mit_h := true
var _stand := ""
var _grad := 110.0
var _minuten := 40.0

const GRUPPEN := [["harz", "Harz"], ["duft", "Duft"], ["bau", "Pflanze"], ["luft", "Luft und Erde"]]
const MITGLIED := {"harz": ["olivetolsaeure", "gpp", "cbga", "thca", "cbda", "thc", "cbd", "cbn"], "duft": GrowChemie.DUFT,
	"bau": ["glucose", "chlorophyll_a", "coniferyl", "linolensaeure", "glutaminsaeure", "aepfelsaeure", "oxalsaeure"], "luft": ["co2", "o2", "h2o", "nitrat", "phosphat", "sulfat", "h2o2"]}
const KURZ := {"glucose": "Zucker", "olivetolsaeure": "Olivetolsäure", "gpp": "GPP", "coniferyl": "Holzstoff", "linolensaeure": "Fett", "glutaminsaeure": "Eiweiß-Baustein", "chlorophyll_a": "Blattgrün", "h2o2": "Peroxid", "caryophyllen": "Caryophyllen", "humulen": "Humulen", "bisabolol": "Bisabolol", "a_pinen": "Alpha-Pinen", "b_pinen": "Beta-Pinen"}
const ZU := {"olivetolsaeure": "Die eine Hälfte vom Harz. Sie hängt daran die zweite, GPP, und bekommt CBGA.", "gpp": "Die zweite Hälfte vom Harz und zugleich der Baustein für fast alle Duftstoffe.", "cbga": "Der Anfang von allem Harz. Daraus machen Enzyme THCA oder CBDA.",
	"thca": "So liegt THC in der lebenden Pflanze vor: mit einer Säuregruppe, die erst durch Wärme abfällt.", "cbda": "Dieselben 56 Atome wie THCA. Nur ein Ring ist offen geblieben.", "thc": "THCA ohne CO₂. In der frischen Pflanze gibt es davon fast nichts.", "cbd": "CBDA ohne CO₂. Dieselben Atome wie THC.", "cbn": "THC, dem vier Wasserstoffe fehlen. Entsteht, wenn Harz an Licht und Luft altert.",
	"glucose": "Der Zucker aus der Fotosynthese. Alles andere in der Pflanze wird daraus gebaut.", "chlorophyll_a": "137 Atome. In der Mitte sitzt ein Magnesium, gehalten von vier Stickstoffen.", "coniferyl": "Ein Baustein von Lignin. Viele davon vernetzt machen den Stängel hart.", "linolensaeure": "Das häufigste Fett im Blatt. Es bildet die Häute, in denen das Blattgrün sitzt.", "glutaminsaeure": "Einer von 20 Bausteinen für Eiweiß. Hier landet das Nitrat aus der Erde zuerst.",
	"aepfelsaeure": "Gibt ihre Säure an die Wurzel ab, damit Kalium herein darf.", "oxalsaeure": "Fängt überschüssiges Kalzium als Kristall ein.", "co2": "0,04 % der Luft. Jeder Kohlenstoff in der Pflanze kommt daher.", "o2": "Entsteht, wenn Licht Wasser spaltet.", "h2o": "Fast alles davon verdunstet. Nur ein kleiner Teil wird eingebaut.", "nitrat": "So nimmt sie Stickstoff meistens auf.", "phosphat": "So nimmt sie Phosphor auf.", "sulfat": "So nimmt sie Schwefel auf.", "h2o2": "Fällt bei der Harzbildung an und wird sofort zerlegt."}
# Welche Reaktion einen Stoff macht. Sonst wird er aus Zucker gebaut.
const MACHT := {"thca": "thca", "cbda": "cbda", "thc": "decarb", "cbd": "decarb_cbd", "cbn": "cbn", "glucose": "foto", "o2": "foto", "co2": "atmung", "h2o": "atmung", "chlorophyll_a": "chlorophyll_a", "oxalsaeure": "oxalsaeure", "h2o2": "thca"}

func baue() -> void:
	add_child(kopf("Chemie"))
	_k = seite()
func umbau() -> void:
	_stand = ""
	if is_visible_in_tree(): auf()
func ch() -> GrowChemie: return zelt.chemie if zelt else null
func auf() -> void:
	var z := "%s %s %s" % [breit, zelt.tag if zelt else 0.0, ch().get_instance_id() if ch() else 0]
	if z == _stand: return
	_stand = z
	_zeige()

func _zeige() -> void:
	neu_von_oben(_k)
	if ch() and zelt.zahl > 1:
		var w := kasten(_k, "Welche Pflanze?")
		auswahl(w, range(zelt.zahl).map(func(i): return [i, str(i + 1)]), zelt.wahl, func(x):
			zelt.nimm(x)
			_stand = ""
			auf(), 4)
	var gen: Dictionary = {}
	if zelt: gen = zelt.ernte.genom if zelt.ernte else (zelt.pflanze.genom if is_instance_valid(zelt.pflanze) and zelt.pflanze else {})
	if not gen.is_empty(): ProgEigenart.baue(self, kasten(_k, "Was diese Pflanze anders macht"), gen, true)
	_molekuel(kasten(_k, "Ein Molekül ansehen"))
	if ch() == null or ch().gesamt.is_empty():
		kasten(_k, "In deiner Pflanze").add_child(text("Im Zelt wächst noch nichts. Starte dort eine Pflanze, dann steht hier jede Reaktion und jedes Atom.", LEISE))
	else:
		_reaktionen(kasten(_k, "Was in ihr geschieht"))
		_atome(kasten(_k, "Kein Atom geht verloren"))
		_gewicht(kasten(_k, "Woraus sie gemacht ist"))
	_hitze(kasten(_k, "Harz erhitzen: aus THCA wird THC"))
	_ehrlich(kasten(_k, "Wie genau ist das?"))

# --- Zahlen in Worten --------------------------------------------------------------------------------
const NAMEN := [[1e30, "Quintillionen"], [1e27, "Quadrilliarden"], [1e24, "Quadrillionen"], [1e21, "Trilliarden"], [1e18, "Trillionen"], [1e15, "Billiarden"], [1e12, "Billionen"], [1e9, "Milliarden"], [1e6, "Millionen"]]
static func wort(z: PackedInt64Array) -> String:
	var x := absf(float(z[0]) * 1e15 + float(z[1]))
	for n in NAMEN: if x >= n[0]: return "%s %s" % [GrowStil.komma(x / n[0], 1 if x / n[0] < 100.0 else 0), n[1]]
	return GrowStil.tausend(x)
static func menge(g: float) -> String:
	if g >= 100.0: return "%s g" % GrowStil.tausend(roundf(g))
	if g >= 0.1: return "%s g" % GrowStil.komma(g, 1 if g >= 10.0 else 2)
	if g >= 0.0001: return "%s mg" % GrowStil.komma(g * 1000.0, 1)
	return "unter 0,1 mg"

# --- Moleküle ----------------------------------------------------------------------------------------
func _molekuel(k: VBoxContainer) -> void:
	auswahl(k, GRUPPEN, _gruppe, func(x):
		_gruppe = x
		_stoff = MITGLIED[x][0] if x != "harz" else "thca"
		_zeige(), 2 if not breit else 4)
	_mol = ProgMolekuel.new()
	_mol.custom_minimum_size.y = 300
	_mol.mit_h = _mit_h
	k.add_child(_mol)
	_mol.zeige(_stoff)
	var platz := stil.stapel(8)
	auswahl(k, MITGLIED[_gruppe].map(func(x): return [x, KURZ.get(x, GrowChemie.name_von(x))]), _stoff, func(x):
		_stoff = x
		_mol.zeige(x)
		_steckbrief(platz), 3)
	k.add_child(platz)
	_steckbrief(platz)
	auswahl(k, [[true, "Alle Atome"], [false, "Ohne Wasserstoff"]], _mit_h, func(x):
		_mit_h = x
		_mol.mit_h = x
		_mol.queue_redraw(), 2)

func _steckbrief(v: VBoxContainer) -> void:
	leer(v)
	v.add_child(ProgFormel.formel(_stoff, ProgAussehen.ERGEBNIS))
	v.add_child(stil.text(GrowChemie.name_von(_stoff), PAPIER, ProgAussehen.KASTENTITEL))
	if ZU.has(_stoff): v.add_child(text(ZU[_stoff].replace("CO₂", "CO2"), LEISE))
	elif _stoff in GrowChemie.DUFT:
		var d: Dictionary = GrowTerpene.STOFFE[_stoff]
		v.add_child(text("Riecht nach %s. Auch in: %s." % [d.duft, d.auch], LEISE))
	var a := GrowChemie.atome(_stoff)
	var n := 0
	for e in a: n += a[e]
	var h := HFlowContainer.new()
	h.add_theme_constant_override("h_separation", 14)
	v.add_child(h)
	for e in GrowChemie.ELEMENTE: if a.has(e): h.add_child(_punkt(e, "%d %s" % [a[e], GrowChemie.ELEMENT_NAME[e]]))
	v.add_child(text("%d Atome, %s g je Mol" % [n, GrowStil.komma(GrowChemie.molmasse(_stoff), 3)]))
	var ist_ion: bool = GrowChemie.STOFFE[_stoff][2] != 0
	if not ist_ion:
		v.add_child(text("So entsteht es:", LEISE))
		v.add_child(ProgFormel.gleichung(GrowChemie.reaktion(MACHT.get(_stoff, _stoff))))
	if ch() and not ch().gesamt.is_empty():
		var z := GrowChemie.zahl()
		for o in GrowChemie.ORTE: if o not in ["luft", "erde", "laub"]: z = GrowChemie.plus(z, ch().konto[o].get(_stoff, GrowChemie.zahl()))
		if z != GrowChemie.zahl(): v.add_child(text("In deiner Pflanze: %s, das sind %s Moleküle." % [menge(GrowChemie.mol(z) * GrowChemie.molmasse(_stoff)), wort(z)], GELB))

func _punkt(e: String, t: String) -> HBoxContainer:
	var h := stil.reihe(6)
	var k := Control.new()
	k.custom_minimum_size = Vector2(18, 24)
	k.draw.connect(func():
		k.draw_circle(Vector2(9, 13), 9, Color(0, 0, 0, 0.6))
		k.draw_circle(Vector2(9, 13), 7.5, ProgMolekuel.FARBE[e]))
	h.add_child(k)
	h.add_child(stil.text(t, PAPIER, 0, false, false))
	return h

# --- Reaktionen ---------------------------------------------------------------------------------------
func _reaktionen(k: VBoxContainer) -> void:
	auswahl(k, [["heute", "Tag %d" % ch().tag if zelt.ernte == null else "Heute"], ["gesamt", "Seit dem Samen"]], _zeit, func(x):
		_zeit = x
		_zeige(), 2)
	var l := ch().liste(ch().heute if _zeit == "heute" else ch().gesamt)
	if l.is_empty():
		k.add_child(text("Heute ist noch nichts verbucht. Lass sie einen Tag wachsen.", LEISE))
		return
	for x in l.slice(0, 12):
		var re := GrowChemie.reaktion(x[0])
		var h := stil.reihe(8)
		k.add_child(h)
		h.add_child(text(String(re.name).replace(", Mittelwert", ""), PAPIER))
		h.add_child(stil.text(menge(x[2]), GELB, 0, false, false))
		if x[0] != "verdunstung": k.add_child(ProgFormel.gleichung(re, ProgAussehen.KLEIN + 2))
		k.add_child(text("%s-mal. %s" % [wort(x[1]), String(re.satz).replace("CO₂", "CO2")], LEISE))
	if l.size() > 12: k.add_child(text("Dazu %d weitere mit kleineren Mengen." % (l.size() - 12), LEISE))

# --- Atome -----------------------------------------------------------------------------------------------
const PFLANZE := ["blatt", "stamm", "wurzel", "bluete", "speicher"]
func _atome(k: VBoxContainer) -> void:
	k.add_child(text("Gezählt wird in ganzen Molekülen. Luft, Erde, Pflanze und abgefallenes Laub müssen zusammen immer gleich viele Atome haben wie am ersten Tag."))
	auswahl(k, GrowChemie.ELEMENTE.map(func(e): return [e, GrowChemie.ELEMENT_NAME[e]]), _element, func(x):
		_element = x
		_zeige(), 3)
	var c := ch()
	var drin := GrowChemie.zahl()
	for o in PFLANZE: drin = GrowChemie.plus(drin, c.zaehle(_element, o))
	k.add_child(text("%s in der Pflanze:" % GrowChemie.ELEMENT_NAME[_element], LEISE))
	var z := text(GrowChemie.text(drin), GELB, ProgAussehen.KASTENTITEL)
	z.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	k.add_child(z)
	k.add_child(text("Atome, also %s oder %s." % [wort(drin), menge(GrowChemie.mol(drin) * GrowChemie.MASSE[_element])]))
	var hoch := 1e-30
	for o in PFLANZE: hoch = maxf(hoch, GrowChemie.mol(c.zaehle(_element, o)))
	for o in PFLANZE:
		var m := GrowChemie.mol(c.zaehle(_element, o))
		if m <= 0.0: continue
		var h := stil.reihe(8)
		k.add_child(h)
		h.add_child(text(GrowChemie.ORT_NAME[o], LEISE))
		h.add_child(stil.text(menge(m * GrowChemie.MASSE[_element]), PAPIER, 0, false, false))
		balken(k, m / hoch, ProgMolekuel.FARBE[_element] if _element != "C" else BLAU)
	k.add_child(text("Woher sie kamen", LEISE))
	for o in ["luft", "erde"]:
		var m: float = -GrowChemie.mol(c.zaehle(_element, o)) * float(GrowChemie.MASSE[_element])
		if absf(m) < 1e-7: continue
		var t := [GrowChemie.ORT_NAME[o], ("%s geholt" if m > 0.0 else "%s abgegeben") % menge(absf(m))]
		zeile(k, t[0], func(): return t[1])
	var fehlt := c.differenz(_element)
	k.add_child(text("Fehlende Atome: %s" % GrowChemie.text(fehlt), GRUEN if fehlt == GrowChemie.zahl() else ROT, ProgAussehen.KASTENTITEL))
	k.add_child(text("Alle zehn Elemente und die elektrische Ladung gehen auf." if c.stimmt() else "Hier stimmt etwas nicht. Sag Bescheid, das ist ein Fehler im Programm.", GRUEN if c.stimmt() else ROT))

# --- Woraus ---------------------------------------------------------------------------------------------------
func _gewicht(k: VBoxContainer) -> void:
	var c := ch()
	# Wasser im Saft zählt nicht mit, nur die Trockenmasse.
	var g := {}
	var alles := 0.0
	for e in GrowChemie.ELEMENTE:
		var m := 0.0
		for o in PFLANZE:
			for st in c.konto[o]: if st != "h2o": m += c.hat(o, st) * float(GrowChemie.atome(st).get(e, 0)) * GrowChemie.MASSE[e]
		g[e] = m
		alles += m
	if alles <= 0.0: return
	k.add_child(text("Getrocknet wiegt die ganze Pflanze %s, mit Wurzeln. Davon sind:" % menge(alles)))
	for e in GrowChemie.ELEMENTE:
		if g[e] / alles < 0.0005: continue
		var h := stil.reihe(8)
		k.add_child(h)
		h.add_child(_punkt(e, GrowChemie.ELEMENT_NAME[e]))
		var w := stil.text("%s %%" % GrowStil.komma(g[e] / alles * 100.0, 1), PAPIER, 0, false, true)
		w.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h.add_child(w)
	var erde := 0.0
	for e in ["N", "P", "K", "Ca", "Mg", "S", "Fe"]: erde += g[e]
	k.add_child(text("Nur %s %% kommen als Nährstoff aus der Erde. Der Rest ist Luft und Wasser." % GrowStil.komma(erde / alles * 100.0, 1), GELB))
	k.add_child(text("Für ihren Kohlenstoff hat sie das CO2 aus rund %s Kubikmetern Luft gebraucht und dabei %s Sauerstoff abgegeben." % [GrowStil.tausend(roundf(c.luft_liter() / 1000.0)), menge(maxf(c.hat("luft", "o2"), 0.0) * GrowChemie.molmasse("o2"))]))

# --- Hitze ------------------------------------------------------------------------------------------------------
func _hitze(k: VBoxContainer) -> void:
	k.add_child(ProgFormel.gleichung(GrowChemie.REAKTION.decarb))
	var v := stil.stapel(6)
	var tu := func():
		leer(v)
		var x := GrowHasch.decarb(_grad, _minuten)
		var halb := log(2.0) / GrowHasch.decarb_rate(_grad) / 60.0
		v.add_child(text("%s %% umgewandelt" % GrowStil.komma(x * 100.0, 0 if x < 0.995 else 1), GELB, ProgAussehen.KASTENTITEL))
		balken(v, x, GELB)
		v.add_child(text("Die Hälfte ist nach %s umgewandelt." % ("%d Minuten" % roundi(halb) if halb >= 1.5 and halb < 180.0 else ("%s Stunden" % GrowStil.komma(halb / 60.0, 0) if halb >= 180.0 else "etwa einer Minute"))))
		var weg := x * GrowChemie.molmasse("co2") / GrowChemie.molmasse("thca")
		v.add_child(text("Von 1 g THCA sind dann %s mg CO2 in der Luft. Aus dem Rest werden %s mg THC." % [GrowStil.komma(weg * 1000.0, 0), GrowStil.komma(x * GrowChemie.molmasse("thc") / GrowChemie.molmasse("thca") * 1000.0, 0)], LEISE))
	regler(k, "Temperatur", 60, 130, 1, _grad, func(x): return "%d Grad" % x, func(x):
		_grad = x
		tu.call())
	regler(k, "Dauer", 5, 180, 5, _minuten, func(x): return "%d Minuten" % x, func(x):
		_minuten = x
		tu.call())
	k.add_child(v)
	tu.call()
	k.add_child(text("Die Geschwindigkeit ist bei 80, 95 und 110 Grad gemessen, dazwischen und daneben gerechnet. Dass THC dabei zum Teil weiter zerfällt, ist hier nicht mitgezählt.", LEISE))

func _ehrlich(k: VBoxContainer) -> void:
	for t in ["Die Bilanz stimmt auf das Atom: Jede Gleichung ist geprüft, und über den ganzen Grow fehlt keins.",
		"Die Mengen selbst sind nur so genau wie das Wachstumsmodell. Die letzten Stellen der langen Zahlen haben keine Bedeutung.",
		"Gemessen: Atommassen, Formeln, die Fehlgriffe von RuBisCO (Bernacchi 2001) und die Reihenfolge, in der Stickstoff, Kalzium und Magnesium auf Blatt, Wurzel und Stängel verteilt sind (Saloner und Bernstein 2020).",
		"Geschätzt: wie viel Holzstoff und Fett in jedem Teil steckt und wie viel Saft. Eiweiß ist als Mittelwert gerechnet, denn die Pflanze baut Tausende verschiedene.",
		"Einzelne Atome durch die Pflanze zu verfolgen, geht nicht. Es sind mehr als 10 hoch 24."]: k.add_child(text(t, LEISE))
