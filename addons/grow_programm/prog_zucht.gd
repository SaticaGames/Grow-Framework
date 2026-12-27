class_name ProgZucht
extends ProgBlick
# Zwei Eltern kreuzen, viele Samen auf einmal ansehen, die beste behalten, weiterzüchten.

signal behalten(eintrag: Dictionary)
const MERK := [["ertrag", "Ertrag"], ["harz", "Harz"], ["thc", "THC"], ["schimmelfest", "Robust"], ["terpen", "Duftmenge"], ["bluete_tage", "Schnelle Blüte"]]
var eltern := []          # [{"sorte", "genom"}]
var mutter := 0
var vater := 1
var zahl := 60
var merk := "harz"
var _wahl: Container
var _erg: Container
var _nummer := 1

func baue() -> void:
	for id in ProgPflanze.SORTEN:
		var s: GrowSorte = load("res://addons/grow_framework/sorten/%s.tres" % id)
		eltern.append({"sorte": s, "genom": s.erbgut()})
	add_child(kopf("Zucht"))
	add_child(text("Kreuze zwei Linien und sieh dir an, wie verschieden die Samen werden. Hier darfst du hunderte Pflanzen ziehen, zu Hause nur drei.", LEISE))
	var t := zwei(self, 0.46)
	_wahl = t[0]
	_erg = t[1]
	if breit: kasten(_erg, "Ergebnis").add_child(text("Hier stehen nach dem Kreuzen die Verteilung, der Duft und die drei besten Samen.", LEISE))
	_eltern()

func _eltern() -> void:
	leer(_wahl)
	var w := []
	for i in eltern.size(): w.append([i, eltern[i].sorte.name])
	var a := kasten(_wahl, "Mutter")
	auswahl(a, w, mutter, func(x): mutter = x, 3)
	var b := kasten(_wahl, "Vater")
	auswahl(b, w, vater, func(x): vater = x, 3)
	var c := kasten(_wahl, "Was ist dir wichtig?")
	auswahl(c, MERK, merk, func(x): merk = x, 3)
	auswahl(c, [[20, "20 Samen"], [60, "60 Samen"], [200, "200 Samen"]], zahl, func(x): zahl = x, 3)
	knopf(c, "Kreuzen und auslesen", _kreuze, "handeln")

func _wert(p: Dictionary, s: GrowSorte) -> float:
	var x: float = p.get(merk, 1.0)
	if merk == "bluete_tage": return -float(s.bluete_tage) * x
	return x if merk == "terpen" else float(s.get(merk)) * x

func _kreuze() -> void:
	leer(_erg)
	var m: Dictionary = eltern[mutter]
	var v: Dictionary = eltern[vater]
	var linie := GrowSorte.kreuze_erbgut(m.sorte, v.sorte, m.genom, v.genom, "Zucht %d" % _nummer)
	var l := []
	for i in zahl:
		var g := GrowGenetik.kreuze(m.genom, v.genom, randi())
		var p := GrowGenetik.pheno(g)
		l.append({"genom": g, "pheno": p, "wert": _wert(p, linie), "duft": GrowTerpene.mischung(g)})
	l.sort_custom(func(x, y): return x.wert > y.wert)
	var k := kasten(_erg, "%s x %s" % [m.sorte.name, v.sorte.name])
	var werte: Array = l.map(func(x): return absf(x.wert))
	k.add_child(text("%s von %d Samen, jeder Balken eine Gruppe" % [_name(merk), zahl], LEISE))
	_verteilung(k, werte)
	var duft := {}
	for x in l:
		var r := GrowTerpene.richtung(x.duft)
		duft[r] = int(duft.get(r, 0)) + 1
	k.add_child(text("Duft: " + ", ".join(duft.keys().map(func(r): return "%d × %s" % [duft[r], GrowTerpene.RICHTUNGEN[r].name]))))
	var typen := {}
	var auto := 0
	for x in l:
		var t := GrowGenetik.chemotyp(x.genom)
		typen[t] = int(typen.get(t, 0)) + 1
		if GrowGenetik.auto(x.genom): auto += 1
	k.add_child(text("THC-Typ %d, gemischt %d, CBD-Typ %d. Autoflower: %d." % [typen.get("I", 0), typen.get("II", 0), typen.get("III", 0), auto]))
	k.add_child(text("Verwandtschaft der Eltern: %d %%. Je näher verwandt, desto einheitlicher, aber auch schwächer." % roundi(GrowGenetik.verwandt(m.genom, v.genom) * 100.0), LEISE))
	var b := kasten(_erg, "Die drei besten")
	for i in 3:
		var x: Dictionary = l[i]
		var h := kasten(b, "Samen %d" % (i + 1), FELD2)
		h.add_child(text("Ertrag %d %%, Harz %d %%, THC %s %%, Blüte %d Tage" % [roundi(x.pheno.ertrag * 100.0), roundi(x.pheno.harz * 100.0), GrowStil.komma(linie.thc * x.pheno.thc * float(GrowGenetik.cannabinoide(x.genom).thc)), roundi(linie.bluete_tage * x.pheno.bluete_tage * 7.0)]))
		h.add_child(text(GrowTerpene.geruch(GrowTerpene.danach(GrowTerpene.an_der_pflanze(x.genom, x.pheno.terpen, 1.0, 900.0), 0.84)), GELB))
		h.add_child(text(GrowGenetik.bericht(x.genom), LEISE))
		knopf(h, "Behalten", func(): _behalte(linie, x), "handeln")
	b.add_child(text("Ertrag und Harz im Vergleich zum Schnitt der Eltern.", LEISE))

func _name(id: String) -> String:
	for x in MERK: if x[0] == id: return x[1]
	return id

func _verteilung(ziel: Node, w: Array) -> void:
	var lo: float = w.min()
	var hi: float = w.max()
	var fach := PackedInt32Array()
	fach.resize(16)
	for x in w: fach[clampi(int((x - lo) / maxf(hi - lo, 0.0001) * 16.0), 0, 15)] += 1
	var hoch := 1
	for n in fach: hoch = maxi(hoch, n)
	var c := Control.new()
	c.custom_minimum_size.y = 130
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ziel.add_child(c)
	c.draw.connect(func():
		var br := c.size.x / 16.0
		for i in 16:
			var y := 120.0 * fach[i] / hoch
			c.draw_rect(Rect2(i * br, 122.0 - y, br - 4.0, maxf(y, 2.0)), BLAU))

func _behalte(linie: GrowSorte, x: Dictionary) -> void:
	var s: GrowSorte = linie.duplicate()
	s.name = "Zucht %d" % _nummer
	s.genom = x.genom
	_nummer += 1
	var e := {"sorte": s, "genom": x.genom, "saat": randi() % 99999 + 1}
	eltern.append(e)
	mutter = eltern.size() - 1
	behalten.emit(e)
	leer(_erg)
	_erg.add_child(text("%s ist gemerkt. Du kannst damit weiterkreuzen oder sie auf der Seite Pflanze wachsen lassen." % s.name, GRUEN))
	_eltern()

# --- Speichern ---------------------------------------------------------------------------
func sichern() -> Array:
	return eltern.slice(ProgPflanze.SORTEN.size()).map(func(e): return {"sorte": e.sorte.speichern(), "genom": GrowGenetik.speichern(e.genom), "saat": e.saat})
func holen(l: Array) -> void:
	for d in l:
		var g := GrowGenetik.laden(d.get("genom"))
		if g.is_empty(): continue
		var e := {"sorte": GrowSorte.aus(d.sorte), "genom": g, "saat": int(d.get("saat", 1))}
		eltern.append(e)
		_nummer += 1
		behalten.emit(e)
	_eltern()
