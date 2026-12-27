extends Node
# Zelte und Räume mit mehreren Pflanzen: Rechnet jede für sich, stimmen Licht, Höhe, Strom und Ernte?
var schlecht := 0
func pr(n: String, gut: bool, mehr := "") -> void:
	if not gut: schlecht += 1
	print("%s %s  %s" % ["OK    " if gut else "FEHLER", n, mehr])
func stand(s: ProgSim) -> String:
	var l := []
	s.jede(func(): l.append("%.4f %.4f %.4f %.3f" % [s.pflanze.bau.masse(), s.pflanze.bau.hoehe, s.pflanze.wasser, s.liter_ges] if s.pflanze else "-"))
	return "|".join(l)
func neu(z: Dictionary, n: int, topf := 11.0, saat := 4711, substrat := "erde") -> ProgSim:
	var s := ProgSim.new()
	add_child(s)
	s.fest = true; s.sichern = true; s.rechne_chemie = true
	s.zelt = z; s.zahl = n
	s.starte(load("res://addons/grow_framework/sorten/white_widow.tres"), substrat, topf, saat)
	return s
func _ready() -> void:
	for g in GrowZelt.GROESSEN:
		var t := []
		for l in [5.0, 11.0, 25.0]: t.append("%d l: %d" % [l, GrowZelt.hoechstens(g[1], g[2], l, 16)])
		print("   %s: %s" % [g[0], ", ".join(t)])
	for n in range(1, 17):
		var orte := GrowZelt.plaetze(n, 1.2, 1.2)
		var drin := orte.all(func(o): return absf(o.x) < 0.6 and absf(o.y) < 0.6)
		if orte.size() != n or not drin: pr("Plätze für %d" % n, false)
	pr("4 in 1,2 x 1,2 stehen im Quadrat", GrowZelt.plaetze(4, 1.2, 1.2) == [Vector2(-0.3, -0.3), Vector2(0.3, -0.3), Vector2(-0.3, 0.3), Vector2(0.3, 0.3)])
	# Licht
	for g in GrowZelt.GROESSEN:
		var s := neu({"art": g[4], "b": g[1], "t": g[2], "h": g[3]}, mini(9, GrowZelt.hoechstens(g[1], g[2], 11.0)))
		s.stunde()
		var h := s.plaetze.map(func(x): return x.hell)
		var auf: float = s.licht * g[1] * g[2] / (s.watt() * GrowSpur.LED)
		pr("Licht %s" % g[0], auf > 0.45 and auf < 1.05 and h.min() > 0.4, "%d Pflanzen, hell %.2f bis %.2f, %d Watt bei %d µmol, %.0f %% kommen an" % [s.zahl, h.min(), h.max(), s.watt(), s.licht, auf * 100.0])
		s.free()
	# Vier Pflanzen
	var s := neu({"art": "zelt", "b": 1.0, "t": 1.0, "h": 2.0}, 4)
	pr("Vier Pflanzen, vier Samen", s.stellen.size() == 4 and s.raum.pflanzen().size() == 4)
	var bei := {}
	for t in [20, 40]:
		while s.tag < t - 0.001: s.stunde()
		bei[t] = stand(s)
	var h := []
	var w := []
	s.jede(func():
		h.append(roundi(s.hoehe() * 100.0))
		w.append(GrowGenetik.werk(s.pflanze.genom).auxin))
	pr("Jede wächst anders", h[0] != h[1] and h[1] != h[2] and h[2] != h[3] and absf(w[0] - w[1]) > 0.001, "Höhen %s cm, Auxin %s" % [h, w.map(func(x): return snappedf(x, 0.01))])
	pr("Jede hat ihre eigene Chemie", s.stellen.all(func(x): return x.chemie != null) and s.stellen[0].chemie != s.stellen[1].chemie)
	s.jede(func(): if not s.chemie.stimmt(): pr("Atome stimmen nicht", false, "Pflanze %d" % s.wahl))
	s.nimm(2)
	var jetzt := stand(s)
	s.gehe_zu(20.0)
	pr("Zurückspulen gilt für alle", stand(s) == bei[20] and s.wahl == 2)
	s.gehe_zu(99.0)
	pr("Und wieder nach heute", stand(s) == jetzt)
	s.gehe_zu(20.0); s.ab_hier_neu()
	while s.tag < 40 - 0.001: s.stunde()
	pr("Von Tag 20 noch einmal: gleicher Weg", stand(s) == bei[40], "" if stand(s) == bei[40] else "\n%s\n%s" % [stand(s), bei[40]])
	# Eine einzelne bekommt etwas anderes
	s.nimm(1); s.pflanze.toppe(); s.nimm(0)
	while s.lebt_eine() and s.reife() < 1.0: s.stunde()
	var kwh := s.strom_ges
	s.schneide()
	var e := s.spur.ende
	pr("Ernte zusammen", absf(e.gesamt - s.trocken_gesamt()) < 0.01 and e.je.size() == 4 and absf(e.gesamt / 4.0 - e.gramm) < 0.01, "%.0f g zusammen, je %s, Tag %d, %.0f kWh, %.2f g je kWh" % [e.gesamt, e.je.map(func(x): return roundi(x)), e.tag, kwh, e.gesamt / kwh])
	pr("Strom in der Auswertung", absf(s.spur.strom() * 4.0 - kwh) < kwh * 0.03, "%.1f kWh je Pflanze" % s.spur.strom())
	s.stunde()
	s.gehe_zu(30.0)
	pr("Nach der Ernte zurück", s.stellen.size() == 4 and s.stellen.all(func(x): return is_instance_valid(x.pflanze)), "Tag %.0f" % s.tag)
	var sp := GrowSpur.aus(JSON.parse_string(JSON.stringify(s.spur.speichern())))
	pr("Speichern behält Zelt und Zahl", sp.zahl == 4 and is_equal_approx(sp.zelt.b, 1.0) and absf(sp.gesamt() - e.gesamt) < 0.1)
	# Anderer Grow mit anderer Zahl
	var eins := neu({"art": "zelt", "b": 0.6, "t": 0.6, "h": 1.6}, 1)
	while eins.tag < 30: eins.stunde()
	s.oeffne(eins.spur, 25.0)
	pr("Grow mit einer Pflanze öffnen", s.stellen.size() == 1 and s.zahl == 1 and is_equal_approx(s.zelt.b, 0.6) and s.raum.pflanzen().filter(func(x): return not x.is_queued_for_deletion()).size() == 1)
	eins.free(); s.free()
	# Niedriges Zelt
	for z in [[0.6, 1.6], [0.8, 1.8], [1.2, 2.0], [1.0, 1.2]]:
		var q := neu({"art": "zelt", "b": z[0], "t": z[0], "h": z[1]}, 1, 11.0, 303)
		var um := -1.0
		var nah := 99.0
		while q.lebt_eine() and q.reife() < 1.0:
			q.stunde()
			if um < 0.0 and q.lichtstunden <= 12.0: um = q.tag
			nah = minf(nah, q.abstand())
		pr("Zelt %.0f cm hoch" % (z[1] * 100.0), q.lebt_eine() and nah > 0.0, "Blüte ab Tag %.0f, %.0f cm hoch, Lampe mindestens %.0f cm weg, %.0f g, %s" % [um, q.hoehe() * 100.0, nah, q.pflanze.ertrag(), q.spur.ereignisse.filter(func(x): return x[1] == "hand").map(func(x): return x[2])])
		q.free()
	# Neun mit Netz, Wassertank
	var t0 := Time.get_ticks_msec()
	var neun := neu({"art": "zelt", "b": 1.5, "t": 1.5, "h": 2.0}, 9, 11.0, 7, "hydro")
	while neun.tag < 60: neun.stunde()
	pr("Neun im Wassertank", neun.lebt_eine() and neun.stellen.size() == 9, "%.1f s für 60 Tage, höchste %.0f cm" % [(Time.get_ticks_msec() - t0) / 1000.0, neun.hoechste() * 100.0])
	pr("Fotos sparen Speicher", neun.spur.fotos.size() == neun.spur.tage() and neun.spur.fotos[21] == neun.spur.fotos[20])
	neun.free()
	# Einzigartig: Stoffwechsel wird vererbt, streut um den Durchschnitt der Sorte, bleibt beim Speichern gleich.
	var ww: GrowSorte = load("res://addons/grow_framework/sorten/white_widow.tres")
	for id in GrowGenetik.WERK:
		var l := []
		for i in 160: l.append(GrowGenetik.werk(ww.korn(i + 1))[id])
		var m: float = l.reduce(func(x, y): return x + y, 0.0) / l.size()
		var v := 0.0
		for x in l: v += (x - m) * (x - m)
		v = sqrt(v / l.size())
		pr("Streut: %s" % id, absf(m - 1.0) < 0.05 and v > GrowGenetik.WERK[id] * 0.6 and v < GrowGenetik.WERK[id] * 1.6, "Mittel %.2f, Streuung %.0f %%" % [m, v * 100.0])
	var k1 := ww.korn(11)
	pr("Speichern behält die Hormone", GrowGenetik.werk(GrowGenetik.laden(JSON.parse_string(JSON.stringify(GrowGenetik.speichern(k1))))).auxin == GrowGenetik.werk(k1).auxin or absf(GrowGenetik.werk(GrowGenetik.laden(JSON.parse_string(JSON.stringify(GrowGenetik.speichern(k1))))).auxin - GrowGenetik.werk(k1).auxin) < 0.0001)
	var alt := {"gross": k1.gross, "qtl": k1.qtl, "last": k1.last}
	pr("Altes Genom ohne Hormone: immer dieselben", GrowGenetik.werk(alt) == GrowGenetik.werk(alt) and GrowGenetik.werk(alt).auxin != 1.0)
	var hoch := {}
	for x in [["auxin", 0.6], ["auxin", 1.5], ["gibberellin", 0.75], ["gibberellin", 1.3]]:
		var summe := 0.0
		for saat in [5, 6, 7]:
			var a := GrowPflanze.new()
			a.sorte = ww; a.realismus = GrowPflanze.Realismus.BOTANISCH; a.saat = saat; a.standflaeche = 0.36; a.feminisiert = true
			var raum := GrowRaum.new(); add_child(raum); raum.lampe = GrowLampe.new(); raum.lampe.ppf = 900.0; raum.add_child(a)
			a.baue_auf(); a.bau.set(x[0], x[1])
			GrowZeit.minute = 480.0
			for st in 24 * 40:
				GrowZeit.minute += 60.0
				a._schritt(60.0)
				if a.boden.feuchte() < 0.5: a.giesse(60.0, 6.3, 1.4)
			var spitz := GrowHaltung._spitzen(a.bau)
			summe += (spitz.keys().filter(func(t): return t > 0).map(func(t): return a.bau.t_nr[t]).reduce(func(p, q): return p + q, 0.0) if x[0] == "auxin" else a.bau.hoehe)
			raum.free()
		hoch["%s %.2f" % x] = summe / 3.0
	pr("Viel Auxin: weniger an den Seitentrieben", hoch["auxin 1.50"] < hoch["auxin 0.60"] * 0.92, "%.0f gegen %.0f Knoten" % [hoch["auxin 1.50"], hoch["auxin 0.60"]])
	pr("Viel Gibberellin: höher", hoch["gibberellin 1.30"] > hoch["gibberellin 0.75"] * 1.25, "%.2f gegen %.2f m" % [hoch["gibberellin 1.30"], hoch["gibberellin 0.75"]])
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
