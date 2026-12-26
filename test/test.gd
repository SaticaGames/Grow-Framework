extends Node
const S := "res://addons/grow_framework/sorten/"
var fehler := 0
func pruef(name: String, ok: bool, zusatz := "") -> void:
	if not ok: fehler += 1
	print(("  OK   " if ok else "  FEHL ") + name + ("  " + zusatz if zusatz != "" else ""))

func raum(h := 18.0, gr := Vector3(1.2, 2.0, 1.2), lampe := "led_480") -> GrowRaum:
	var r := GrowRaum.new(); r.lampe = load("res://addons/grow_framework/lampen/%s.tres" % lampe)
	r.groesse = gr; r.lichtstunden = h; r.abluft = 2; r.ventilator = 1; add_child(r); return r
func pflanze(r, sorte, saat := 7, alter := 6.0) -> GrowPflanze:
	var p := GrowPflanze.new(); p.sorte = sorte; p.realismus = GrowPflanze.Realismus.ECHT
	p.sichtbar = false; p.feminisiert = true; p.saat = saat; r.add_child(p)
	p.alter = alter; p.wuchs = 0.4; return p

func _ready() -> void:
	seed(20261223)
	var Z = get_node("/root/GrowZeit"); Z.laeuft = false
	var m: GrowSorte = load(S + "white_widow.tres")
	var v: GrowSorte = load(S + "super_bud.tres")
	var bel: GrowSorte = load(S + "beldia.tres")
	print("\n=== 1 Die zehn alten Fehler ===")

	# 1 Stromausfall
	var r = raum(18.0); var p = pflanze(r, m); r.strom = false
	for i in 6 * 48:
		if i % 12 == 0: p.wasser = 70.0
		r._schritt(30); p._schritt(30); Z.minute += 30
	pruef("1 Stromausfall lässt blühen", p.bluete > 0.0, "Tageslänge %.0f h, Blüte %.3f" % [r.tageslaenge(), p.bluete])

	# 3 Phänotyp vererbt sich
	var harzlinie := GrowGenetik.neu(11, 0.14)
	# Seit 3.1 ist eine Linie im Schnitt genau 1,0. Ausgelesen wird unter ihren Körnern.
	var g_stark := GrowGenetik.kreuze(harzlinie, harzlinie, 901); var g_schwach := GrowGenetik.kreuze(harzlinie, harzlinie, 902)
	for i in 40:
		var a := GrowGenetik.kreuze(harzlinie, harzlinie, 100 + i)
		if GrowGenetik.wert(a, "harz") > GrowGenetik.wert(g_stark, "harz"): g_stark = a
		if GrowGenetik.wert(a, "harz") < GrowGenetik.wert(g_schwach, "harz"): g_schwach = a
	var k_stark := 0.0; var k_schwach := 0.0
	for i in 30:
		k_stark += GrowGenetik.wert(GrowGenetik.kreuze(g_stark, g_stark, i + 1), "harz")
		k_schwach += GrowGenetik.wert(GrowGenetik.kreuze(g_schwach, g_schwach, i + 1), "harz")
	pruef("3 Harzige Mutter gibt harzige Kinder", k_stark / 30.0 > k_schwach / 30.0 + 0.15,
		"stark %.2f -> %.2f, schwach %.2f -> %.2f" % [GrowGenetik.wert(g_stark,"harz"), k_stark/30.0, GrowGenetik.wert(g_schwach,"harz"), k_schwach/30.0])

	# 4 Autoflower rezessiv, 25 % in F2
	var auto_g := GrowGenetik.neu(5, 0.02, true); var photo_g := GrowGenetik.neu(6, 0.02, false)
	var f1 := GrowGenetik.kreuze(auto_g, photo_g, 1)
	var autos := 0
	for i in 400: if GrowGenetik.auto(GrowGenetik.kreuze(f1, f1, i + 1)): autos += 1
	pruef("4 F1 nicht auto, F2 etwa 25 %", not GrowGenetik.auto(f1) and absf(autos / 400.0 - 0.25) < 0.06, "F2 auto: %.1f %%" % (autos / 4.0))

	# 5 Raum speichern
	var s2 = raum(); s2.lichtleck = 0.7; s2.aussen_temp = 31.0; s2.bewoelkt = 0.8; s2.licht = GrowRaum.Licht.SONNE; s2.groesse = Vector3(9, 3, 7)
	var t2 = raum(); t2.laden(JSON.parse_string(JSON.stringify(s2.speichern())))
	pruef("5 Raum speichert alles", is_equal_approx(t2.lichtleck, 0.7) and is_equal_approx(t2.aussen_temp, 31.0) and t2.licht == GrowRaum.Licht.SONNE and is_equal_approx(t2.groesse.x, 9.0))

	# 6 Keine doppelten Meldungen nach dem Laden
	var q = pflanze(s2, m); q.wasser = 5.0; q._melde()
	var n := [0]; var w := GrowPflanze.new(); w.sichtbar = false; s2.add_child(w)
	w.problem.connect(func(_a, _b): n[0] += 1); w.laden(q.speichern()); w._melde()
	pruef("6 Keine Altmeldungen nach dem Laden", n[0] == 0, "gemeldet: %d" % n[0])

	# 7 Hasch trägt THC und Aroma
	var e := GrowErnte.new(); e.sorte = m; e.gramm = 100.0; e.verschnitt = 50.0; e.thc = 21.0; e.aroma = 0.95; e.reife = 1.0; e.trocknung = e.trockenzeit
	var h: Dictionary = e.siebe()
	pruef("7 Hasch trägt THC und Aroma", float(h.thca) > 15.0 and float(h.aroma) > 0.8, "%.1f g, THCA %.1f, Aroma %.2f" % [h.gramm, h.thca, h.aroma])

	# 8 Schädlinge springen über
	var r8 = raum(18.0, Vector3(3, 2.5, 3)); r8.aussen_feuchte = 40.0; r8.aussen_temp = 27.0
	var k1 = pflanze(r8, m, 1); k1.bekomme_plage("spinnmilben", 0.6)
	var k2 = pflanze(r8, m, 2); GrowPflanze.bonus["plage"] = 0.0
	for i in 10 * 48:
		k1.wasser = 70.0; k2.wasser = 70.0
		r8._schritt(30); k1._schritt(30); k2._schritt(30); Z.minute += 30
	GrowPflanze.bonus.erase("plage")
	pruef("8 Milben wandern zur Nachbarin", k2.befall.has("spinnmilben"), "Nachbarin: %.2f" % float(k2.befall.get("spinnmilben", {}).get("zahl", 0.0)))

	# 10 Getrimmt nie mehr als da ist
	var e10 := GrowErnte.new(); e10.sorte = m; e10.gramm = 100.0; e10.getrimmt = 95.0
	seed(7); for i in 3000: if not e10.ist_trocken(): e10.schritt(5.0, 90.0)
	pruef("10 Getrimmt bleibt <= Gramm", e10.getrimmt <= e10.gramm + 0.001, "%.1f von %.1f g" % [e10.getrimmt, e10.gramm])

	print("\n=== 2 Halle ===")
	# 2a Licht im Raster
	var h1 = raum(12.0, Vector3(12, 3.5, 12), "led_720"); h1.lampen_zahl = 64; h1.lampen_abstand = 70.0
	var mitte := h1.ppfd(0, 0); var rand := h1.ppfd(5.5, 5.5); var mittel := h1.ppfd_mittel()
	pruef("2a Halle gleichmäßig beleuchtet", mitte < 1600.0 and rand > mitte * 0.45, "Mitte %.0f, Ecke %.0f, Mittel %.0f µmol" % [mitte, rand, mittel])
	var zelt = raum(18.0, Vector3(1.2, 2.0, 1.2), "led_480"); zelt.lampen_abstand = 45.0
	pruef("2b Zelt 120x120 mit 480 W LED", zelt.ppfd_mittel() > 500.0 and zelt.ppfd_mittel() < 1100.0, "%.0f µmol im Mittel, %.1f mol DLI" % [zelt.ppfd_mittel(), zelt.dli()])

	# 2c Tempo
	for anz in [300, 1200]:
		var hh = raum(18.0, Vector3(30, 4, 30), "led_720"); hh.lampen_zahl = 120
		var l := []
		for i in anz:
			var pp = pflanze(hh, m, i + 1, 20.0); pp.bluete = 0.5; l.append(pp)
		var t0 := Time.get_ticks_usec()
		for i in 10:
			hh._schritt(30)
			for pp in l: pp._schritt(30)
		var ms := (Time.get_ticks_usec() - t0) / 10000.0
		pruef("2c %d Pflanzen einzeln" % anz, ms < (60.0 if anz <= 300 else 260.0), "%.1f ms je halbe Stunde" % ms)
		hh.free()
	# 2d Tische
	var hal = raum(12.0, Vector3(30, 4, 30), "led_720"); hal.lampen_zahl = 120
	var tische := []
	for i in 20:
		var ti := GrowTisch.new(); ti.sorte = m; ti.zahl = 150; ti.muster_zahl = 4
		ti.position = Vector3((i % 5) * 5.0 - 10.0, 0, (i / 5) * 5.0 - 7.5)
		hal.add_child(ti); tische.append(ti)
	var t1 := Time.get_ticks_usec()
	for i in 10:
		hal._schritt(30)
		for ti in tische:
			for pp in ti.muster: pp._schritt(30)
			ti._schritt(30)
	var ms2 := (Time.get_ticks_usec() - t1) / 10000.0
	pruef("2d 20 Tische = 3000 Pflanzen", ms2 < 60.0, "%.1f ms je halbe Stunde" % ms2)

	print("\n=== 3 Neue Teile ===")
	# Chemotyp
	var t1g := GrowGenetik.neu(1, 0.0, false, "I"); var t3g := GrowGenetik.neu(2, 0.0, false, "III")
	var f1c := GrowGenetik.kreuze(t1g, t3g, 9)
	pruef("Chemotyp I x III gibt II", GrowGenetik.chemotyp(f1c) == "II", GrowGenetik.chemotyp(f1c))
	var zahl := {"I": 0, "II": 0, "III": 0, "IV": 0}
	for i in 400: zahl[GrowGenetik.chemotyp(GrowGenetik.kreuze(f1c, f1c, i + 1))] += 1
	pruef("F2 spaltet 1:2:1", absf(zahl.II / 400.0 - 0.5) < 0.07 and absf(zahl.I / 400.0 - 0.25) < 0.07, "I %d, II %d, III %d" % [zahl.I, zahl.II, zahl.III])

	# Inzucht
	var linie := GrowGenetik.neu(33, 0.2)
	var last0 := GrowGenetik.inzuchtlast(linie); var hom0 := GrowGenetik.homozygot(linie)
	var cur := linie
	for g in 6: cur = GrowGenetik.kreuze(cur, cur, g + 1)
	pruef("Selbsten macht homozygot", GrowGenetik.homozygot(cur) > hom0, "%.0f %% -> %.0f %%" % [hom0 * 100.0, GrowGenetik.homozygot(cur) * 100.0])

	# Hasch: Decarb gegen Literatur
	var d80 := GrowHasch.decarb(80.0, 60.0); var d110 := GrowHasch.decarb(110.0, 60.0)
	pruef("Decarb 80 °C/1 h etwa 48 %", absf(d80 - 0.48) < 0.06, "%.0f %%" % (d80 * 100.0))
	pruef("Decarb 110 °C/1 h fast ganz", d110 > 0.99, "%.1f %%" % (d110 * 100.0))
	var hp := GrowHasch.stueck(10.0, 0.9, 90.0, 1.0, 20.0, 1.0)
	var ber: Dictionary = GrowHasch.presse(hp, 85.0, 6.0, 4)
	pruef("Flasche 85 °C, 6 min decarbt wenig", float(ber.decarb) > 0.03 and float(ber.decarb) < 0.25, "%.0f %%" % (float(ber.decarb) * 100.0))
	# Vier Jahre Lagerung im Hellen
	var hell := GrowHasch.stueck(10.0, 0.9, 90.0, 1.0, 20.0, 1.0); GrowHasch.presse(hell, 85.0, 20.0, 5)
	var dunkel := hell.duplicate(true)
	for i in 48:
		GrowHasch.reife(hell, 30.0, 22.0, 1.0, 0.6)
		GrowHasch.reife(dunkel, 30.0, 22.0, 0.0, 0.1)
	pruef("4 Jahre im Hellen: THC fast weg", GrowHasch.zustand(hell).cbn_anteil > 0.8, "CBN-Anteil %.0f %%" % (GrowHasch.zustand(hell).cbn_anteil * 100.0))
	pruef("4 Jahre dunkel und dicht: hält besser", GrowHasch.zustand(dunkel).cbn_anteil < GrowHasch.zustand(hell).cbn_anteil - 0.2, "CBN-Anteil %.0f %%" % (GrowHasch.zustand(dunkel).cbn_anteil * 100.0))
	# Siebbeutel
	var beutel: Dictionary = GrowHasch.wasche(1000.0, 1.3, 1.0, true, 1.0, 3, 1.0, 20.0, 0.95)
	var summe := 0.0; var best := 0; var best_g := 0
	for b in beutel:
		summe += float(beutel[b].gramm)
		if GrowHasch.sterne(beutel[b]) > best: best = GrowHasch.sterne(beutel[b]); best_g = b
	pruef("Eiswasser: 1 kg gibt brauchbare Ausbeute", summe > 50.0 and summe < 200.0, "%.0f g gesamt, bester Beutel %d µm mit %d Sternen" % [summe, best_g, best])

	# Viroid über die Schere
	var w8 = GrowSeuche.werkzeug("Schere")
	var krank = pflanze(raum(), m, 3); krank.bekomme_seuche("hlvd", 0.5)
	var treffer := 0
	for i in 60:
		w8.dreck.clear(); w8.benutze_an(krank.infekt)
		if not w8.steckt_an().is_empty(): treffer += 1
	pruef("Schere überträgt das Viroid", treffer > 10 and treffer < 55, "%d von 60 Schnitten" % treffer)
	w8.dreck.clear(); w8.benutze_an(krank.infekt); w8.reinige("chlor10", 2.0)
	pruef("Chlorbleiche 10 % macht sauber", w8.sauber())
	w8.benutze_an(krank.infekt); w8.reinige("virkon2", 2.0)
	pruef("Virkon reicht im Saft nicht", not w8.sauber())
	# Steckling von kranker Mutter
	var mit := 0
	for i in 40:
		var st = krank.schneide_steckling()
		if st and st.infekt.has("hlvd"): mit += 1
		if st: st.free()
	pruef("Stecklinge nehmen es fast immer mit", mit > 32, "%d von 40" % mit)
	pruef("Man sieht es meist nicht", not GrowSeuche.sieht_man("hlvd", krank.infekt.hlvd, false))

	print("\n=== 4 Abgleich mit der Literatur ===")
	print("  Ertrag bei 600 µmol: Faktor %.2f, bei 1200: %.2f (Studien: etwa linear bis 1800)" % [GrowBiologie.ertrag_licht(600.0), GrowBiologie.ertrag_licht(1200.0)])
	print("  Temperaturkurve: 24 °C %.2f, 30 °C %.2f, 34 °C %.2f" % [GrowBiologie.temperatur(24.0), GrowBiologie.temperatur(30.0), GrowBiologie.temperatur(34.0)])
	print("  Milbentempo: 20 °C %.2f, 29 °C %.2f, 35 °C %.2f je Tag" % [GrowPlage.tempo("spinnmilben", 20.0, 40.0), GrowPlage.tempo("spinnmilben", 29.0, 40.0), GrowPlage.tempo("spinnmilben", 35.0, 40.0)])
	print("  Blattlaustempo: 23 °C %.2f, 28 °C %.2f (Studie: über 28 °C bricht sie ein)" % [GrowPlage.tempo("blattlaeuse", 23.0, 60.0), GrowPlage.tempo("blattlaeuse", 28.5, 60.0)])

	teil5()
	print("\n%s" % ("Alle Tests bestanden." if fehler == 0 else "%d Test(s) gefallen." % fehler))
	get_tree().quit(1 if fehler > 0 else 0)

# --- Teil 5: Arbeit, Leute, Logbuch, Laden (ab Version 2.1) -------------------
func teil5() -> void:
	print("\n=== 5 Arbeit, Leute, Laden ===")
	var m: GrowSorte = load(S + "white_widow.tres")
	var r = raum(12.0, Vector3(6, 3, 4), "led_720"); r.name = "Raum1"; r.lampen_zahl = 6
	var ti := GrowTisch.new(); ti.sorte = m; ti.zahl = 100; ti.muster_zahl = 4; r.add_child(ti)
	for p in ti.muster:
		p.alter = 30.0; p.wuchs = 0.7; p.bluete = 0.4; p.wasser = 20.0
	var plan := GrowPlan.new(); add_child(plan); plan.raeume = [r]; plan.buch = GrowBuch.new()
	var schlampig := GrowPerson.neu("Kevin", GrowPerson.Art.LEIHARBEITER)
	schlampig.sorgfalt = 0.0; schlampig.koennen = 0.3; schlampig.werkzeug = GrowSeuche.werkzeug()
	var gut := GrowPerson.neu("Joost", GrowPerson.Art.GELERNT)
	gut.sorgfalt = 1.0; gut.koennen = 0.9
	plan.leute = [schlampig, gut]
	plan.pruefe()
	pruef("5a Aufgaben entstehen von selbst", plan.offene().size() >= 1, plan.kopf_zahl())
	var giessen = null
	for a in plan.offene(): if a.art == "giessen": giessen = a
	pruef("5b Durst erzeugt eine Gießaufgabe", giessen != null)
	# Der Schlampige gießt: bei 100 Versuchen muss es ungefähr so oft schiefgehen, wie patzer() sagt
	var patzer := 0
	for i in 100:
		for p in ti.muster: p.wasser = 20.0
		plan.aufgaben.clear(); plan.pruefe()
		var g = null
		for a in plan.offene(): if a.art == "giessen": g = a
		if g == null: continue
		plan.verteile(g, schlampig)
		plan.arbeite(400.0)
		if g.ergebnis.get("patzer", false): patzer += 1
	pruef("5c Schlampige Arbeit geht schief", patzer > 20, "%d von 100 Mal" % patzer)
	pruef("5d Patzer stehen im Logbuch", plan.buch.patzer().size() > 0, "%d Einträge" % plan.buch.patzer().size())
	# Scouting: ein kleiner Befall bleibt unentdeckt, bis jemand nachsieht
	var p0: GrowPflanze = ti.muster[0]
	p0.befall.clear(); p0.entdeckt.clear()
	p0.bekomme_plage("spinnmilben", 0.03)
	p0.entdeckt.clear()
	var sichtbar := false
	for x in p0.probleme(): if String(x[0]) == "Spinnmilben": sichtbar = true
	pruef("5e Kleiner Befall bleibt erst unsichtbar", not sichtbar)
	var gefunden := 0
	for i in 30:
		var q := GrowPflanze.new(); q.sichtbar = false; r.add_child(q)
		q.bekomme_plage("spinnmilben", 0.03)
		if not q.scoute(0.9).is_empty(): gefunden += 1
		q.free()
	pruef("5f Nachsehen findet ihn oft, aber nicht sicher", gefunden >= 5 and gefunden <= 28, "%d von 30" % gefunden)
	# Charge und Vergleich
	var b: GrowBuch = plan.buch
	var c = b.charge_neu("WW-1", m, "Raum1", 100, 1)
	var e := GrowErnte.new(); e.sorte = m; e.gramm = 4200.0; e.qualitaet = 0.8; e.thc = 19.0
	b.charge_zu(c, 60, e, 820.0)
	var c2 = b.charge_neu("WW-2", m, "Raum1", 100, 61)
	var e2 := GrowErnte.new(); e2.sorte = m; e2.gramm = 2900.0; e2.qualitaet = 0.6; e2.thc = 17.0
	b.charge_zu(c2, 120, e2, 830.0)
	pruef("5g Charge rechnet Gramm je kWh", absf(c.gramm_je_watt() - 5.12) < 0.1, "%.2f g/kWh" % c.gramm_je_watt())
	pruef("5h Schwache Charge fällt auf", "%" in b.vergleich(c2), b.vergleich(c2).split("\n")[0])
	# Katalog
	var lampe := GrowKatalog.lampe("bar720")
	pruef("5i Katalog baut eine echte Lampe", lampe != null and is_equal_approx(lampe.ppf, 2160.0), "%s, %d µmol/s" % [lampe.name, lampe.ppf])
	var eff := {}
	for id in ["hps600", "qb240", "bar480", "bar720", "bar1000"]:
		var w = GrowKatalog.WARE[id].werte
		eff[id] = absf(float(w.ppf) / float(w.watt) - float(w.effizienz)) < 0.02
	pruef("5j Lampendaten stimmen in sich", not false in eff.values(), "PPF = Watt mal µmol/J bei allen fünf")
	pruef("5k HPS ist im Betrieb teurer als LED", GrowKatalog.mol_je_euro("bar1000") > GrowKatalog.mol_je_euro("hps600") * 2.0,
		"%.0f gegen %.0f mol je Euro" % [GrowKatalog.mol_je_euro("bar1000"), GrowKatalog.mol_je_euro("hps600")])
	var gross := GrowKatalog.preis("bar480", "grosshandel")
	var shop := GrowKatalog.preis("bar480", "growshop")
	pruef("5l Großhandel ist billiger als der Laden", gross < shop, "%.2f gegen %.2f €" % [gross, shop])
	# Laden: Mindestbestellwert und Lieferzeit
	var laden := GrowLaden.neu("grosshandel", 5000.0, 10)
	laden.korb = {"topf11": 10}
	pruef("5m Mindestbestellwert greift", not laden.bestellbar(), "%.2f € im Korb, nötig sind %d €" % [laden.summe(), int(GrowKatalog.HAENDLER.grosshandel.mindest)])
	laden.korb = {"bar720": 1}
	pruef("5n Genug Ware, Bestellung geht", laden.bestellbar() and laden.lieferung_am() == 14, "Lieferung am Tag %d" % laden.lieferung_am())
	var b2 := {"haendler": "nuetzlinge", "ware": {"florfliegen": 2}, "bestellt_am": 1}
	pruef("5o Lebende Tiere verderben unterwegs", not GrowLaden.liefere(b2, 5).kaputt.is_empty(), "nach 4 Tagen hin")
	pruef("5p Pünktlich geliefert sind sie heil", GrowLaden.liefere(b2, 2).kaputt.is_empty())
