extends Node3D
# Fehlerjagd: jede Prüfung weist einen vermuteten Fehler nach oder schließt ihn aus.
var schlecht := 0
func pr(name: String, gut: bool, mehr := "") -> void:
	if not gut: schlecht += 1
	print("%s %s  %s" % ["OK    " if gut else "FEHLER", name, mehr])
func z() -> Node: return get_node("/root/GrowZeit")
func kammer(ziel := 800.0, stunden := 18.0) -> GrowRaum:
	var r := GrowRaum.new()
	r.groesse = Vector3(1.0, 2.2, 1.0)
	var l := GrowLampe.new()
	l.ppf = 400.0
	r.lampe = l; r.lampen_zahl = 4; r.lampen_abstand = 60.0; r.abluft = 3; r.ventilator = 1; r.entfeuchter = 1
	r.lichtstunden = stunden
	add_child(r)
	l.ppf *= ziel / r.ppfd(0, 0)
	l.watt = int(l.ppf / 2.6); l.waerme = l.watt / 55.0
	return r
# Klima festhalten: gemessen wird die Pflanze, nicht der Raum.
func klima(r: GrowRaum, t := 26.0, f := 58.0) -> void:
	r.temp = t - (r.kronen_temp() - r.temp); r.feuchte = f
func neu(r: GrowRaum, sub := "erde", topf := 11.0, saat := 77) -> GrowPflanze:
	var p := GrowPflanze.new()
	p.sorte = load("res://addons/grow_framework/sorten/white_widow.tres")
	p.realismus = GrowPflanze.Realismus.BOTANISCH
	p.topf_liter = topf; p.standflaeche = 0.25; p.sichtbar = false; p.feminisiert = true; p.saat = saat
	p.substrat = GrowSubstrat.nach(sub)
	r.add_child(p)
	return p
func lauf(p: GrowPflanze, tage: float, giess = null, t := 26.0, f := 58.0) -> void:
	var r := p.raum()
	for i in int(tage * 24):
		if r.wetter == null: klima(r, t, f)
		z().springe(60.0)
		if not p.lebt(): return
		if i % 6 == 0:
			if giess is Callable: giess.call(p)
			elif not p.substrat.tank and p.boden.feuchte() < 0.5: p.giesse(118.0 - p.wasser, 6.3, 1.8 if p.bluete > 0 else 1.4)
func _ready() -> void:
	GrowPflanze.zeitmassstab = 7.0
	GrowPflanze.bonus = {"schimmel": 0.0, "plage": 0.0}
	seed(5)
	flaechenlicht(); eichung(); sorten_im_bestand(); duenger(); naehr(); hydro(); schnitt(); maenner(); trocknen(); wetter(); speichern(); alte_griffe(); tempo_(); reife()
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
# Hershkowitz, Westmoreland, Bugbee 2025: EC 2 gegen 4 kein Unterschied, keine Schäden.
# Baas & Wijnen 2023 (dort zitiert): EC 1,8 gegen 3 gleich, EC 12 etwa ein Drittel.
func duenger() -> void:
	print("-- Dünger")
	var g := {}
	for e: float in [2.0, 4.0, 12.0]:
		seed(9)
		var r := kammer(900.0); r.tank = GrowTank.new(); r.tank.zulauf = true; r.tank.kuehlung = true
		var p := neu(r, "hydro")
		for tag in 80:
			if tag % 3 == 0: r.tank.leere(); r.tank.fuelle(40.0, 5.8, e if tag >= 22 else 1.8)
			if tag == 20: r.lichtstunden = 12.0
			lauf(p, 1.0, func(_q): pass)
		g[e] = p.ertrag()
		print("   Hydro EC %.0f: %.1f g, Brand %.2f, Saft %.2f, %s" % [e, g[e], p.brand, p.saft, p.probleme()])
		r.free()
	pr("Doppelter Dünger bringt nichts", absf(g[4.0] / g[2.0] - 1.0) < 0.06, "%.1f gegen %.1f g" % [g[2.0], g[4.0]])
	pr("EC 12 kostet etwa zwei Drittel", g[12.0] / g[2.0] > 0.2 and g[12.0] / g[2.0] < 0.5, "%.0f %%" % (g[12.0] / g[2.0] * 100.0))
	# Normal gedüngt in Erde darf kein Alarm kommen.
	seed(9)
	var r2 := kammer(); var p2 := neu(r2); lauf(p2, 24.0); r2.lichtstunden = 12.0; lauf(p2, 45.0)
	pr("Normal gedüngt: kein falscher Salzalarm", p2.probleme().filter(func(x): return x[0].begins_with("Salz")).is_empty(), str(p2.probleme()))
	r2.free()
# Zwei Studien, an denen nicht geeicht wurde. Ertragreiche Sorten nutzen den dichten Bestand
# zwei- bis dreimal besser als die der Eichstudie. plan: Licht und Tage im Wachstum,
# Tageslänge, Tage Blüte.
func sorten_im_bestand() -> void:
	print("-- Andere Sorten im Bestand")
	var ll := [600.0, 21.0, 16.0, 45.0]
	for v in [["Llewellyn 2022", 600.0, 2.05, ll, 0.105, 276.0], ["Llewellyn 2022", 800.0, 2.05, ll, 0.105, 372.0], ["Llewellyn 2022", 1000.0, 2.05, ll, 0.105, 447.0], ["Hershkowitz 2025", 923.0, 2.35, [425.0, 14.0, 18.0, 56.0], 0.05, 640.0]]:
		var g := 0.0
		for q in 4: g += versuch(v[1], q, v[2], v[3], v[4]).g_m2 / 4.0
		pr("%s bei %d µmol, bestand %.2f" % [v[0], v[1], v[2]], absf(g / v[5] - 1.0) < 0.12, "%.0f g/m², gemessen %.0f" % [g, v[5]])
func versuch(ppfd: float, s: int, best: float, plan: Array, flaeche: float) -> Dictionary:
	seed(9)
	var r := GrowRaum.new(); r.groesse = Vector3(1.0, 2.2, 1.0)
	var l := GrowLampe.new(); l.ppf = 400.0; l.waerme = 0.0
	r.lampe = l; r.lampen_zahl = 4; r.lampen_abstand = 60.0; r.abluft = 3; r.entfeuchter = 1
	r.tank = GrowTank.new(); r.tank.zulauf = true; r.tank.kuehlung = true
	r.lichtstunden = plan[2]
	add_child(r)
	var eins := l.ppf / r.ppfd(0, 0)
	var p := GrowPflanze.new()
	p.sorte = load('res://addons/grow_framework/sorten/white_widow.tres').duplicate(); p.sorte.bestand = best; p.realismus = 2; p.sichtbar = false; p.saat = 900 + s
	p.steckling = true; p.feminisiert = true; p.standflaeche = flaeche; p.substrat = GrowSubstrat.nach('hydro'); r.add_child(p)
	p.pheno['bluete_tage'] = plan[3] / 7.0 / p.sorte.bluete_tage
	z().minute = 480.0
	for i in int(14 + plan[1] + plan[3]) * 24:
		var tag := i / 24.0 - 14.0
		l.ppf = eins * (100.0 if tag < 0.0 else (plan[0] if tag < plan[1] else ppfd))
		if tag >= plan[1]: r.lichtstunden = 12.0
		r.temp = 26.0; r.feuchte = 80.0 if tag < 0.0 else 60.0
		if i % 72 == 0: r.tank.leere(); r.tank.fuelle(40.0, 5.8, 2.0)
		z().minute += 60.0
		r._schritt(60.0); p._schritt(60.0)
	var d := {'g_m2': p.ertrag() / flaeche, 'k': p.bau.knospen_masse() / flaeche, 'b': p.bau.m_blatt / flaeche, 's': p.bau.m_stamm / flaeche, 'w': p.bau.m_wurzel / flaeche, 'HI': p.bau.knospen_masse() / (p.bau.masse() - p.bau.m_wurzel), 'LAI': p.bau.lai()}
	r.free(); return d
func naehr() -> void:
	var laub := {}
	var hoch := 0.0
	for w in ["duenger", "wasser", "k0", "p0", "fe0", "ph8"]:
		seed(9)
		var r := kammer(); var p := neu(r, "erde", 3.0)
		lauf(p, 20.0)
		var erst := [-1, 0, 0]
		lauf(p, 32.0, func(q):
			if q.boden.feuchte() < 0.5: q.giesse(118.0 - q.wasser, 8.6 if w == "ph8" else 6.3, 0.1 if w == "wasser" else 1.5)
			if w.length() < 4 and w != "ph8": q.boden.naehr[w.trim_suffix("0")] = 0.0
			if erst[0] < 0:
				var bl: Array = q.blatt_bericht(); var a := 0; var c := 0
				for n in bl.size():
					if bl[n].zeichen != "":
						if n < bl.size() / 2: a += 1
						else: c += 1
				if a + c >= 5: erst[0] = int(q.alter); erst[1] = a; erst[2] = c)
		var m: float = p.bau.m_blatt + p.bau.m_stamm + p.bau.m_wurzel
		laub[w] = m
		if w == "ph8": hoch = p.mangel
		var o: int = erst[1]; var u: int = erst[2]; var l := p.blatt_bericht()
		print("   erste Zeichen Tag %d" % erst[0])
		print("   %-8s Masse %.1f g  Mangel %.2f  fehlt %s  Zeichen oben %d unten %d von %d  pH %.1f EC %.2f" % [w, m, p.mangel, p.fehlt(), o, u, l.size(), p.boden.ph, p.boden.ec()])
		if w == "wasser": pr("N-Mangel sitzt unten", u > o * 1.5, "%d oben, %d unten" % [o, u])
		if w == "fe0": pr("Eisenmangel sitzt oben", o > u * 1.5, "%d oben, %d unten" % [o, u])
		r.free()
	pr("Hunger bremst den Wuchs", laub.wasser < laub.duenger * 0.9, "%.0f gegen %.0f g" % [laub.wasser, laub.duenger])
	pr("Kaliummangel bremst", laub.k0 < laub.duenger * 0.9)
	pr("Phosphormangel bremst", laub.p0 < laub.duenger * 0.9)
	pr("pH über 8 zeigt Mangel", hoch > 0.15 or laub.ph8 < laub.duenger * 0.95, "%.0f g" % laub.ph8)
func hydro() -> void:
	seed(9)
	var r := kammer(); r.tank = GrowTank.new(); r.tank.fuelle(40.0, 5.8, 1.4); r.tank.zulauf = true; r.tank.dosierer = true; r.tank.kuehlung = true
	var p := neu(r, "hydro")
	for woche in 5:
		lauf(p, 7.0, func(_q): pass)
		r.tank.leere(); r.tank.fuelle(40.0, 5.8, 1.4)
	pr("Hydro ernährt die Pflanze", p.mangel < 0.3 and p.lebt() and p.ec > 0.5, "Mangel %.2f EC %.2f Masse %.1f lebt %s" % [p.mangel, p.ec, p.bau.m_blatt + p.bau.m_stamm, p.lebt()])
	r.free()
	seed(9)
	r = kammer(); r.tank = GrowTank.new(); r.tank.fuelle(40.0, 5.8, 1.4); r.tank.zulauf = true; r.tank.dosierer = true; r.tropfer = true
	p = neu(r, "coco")
	lauf(p, 35.0, func(_q): pass)
	pr("Coco am Tropfer", p.lebt() and p.mangel < 0.3 and p.bau.m_blatt > 1.5, "Mangel %.2f Wasser %.0f Masse %.1f" % [p.mangel, p.wasser, p.bau.m_blatt + p.bau.m_stamm])
	r.free()
func schnitt() -> void:
	seed(9)
	var r := kammer(); var p := neu(r); lauf(p, 38.0)
	var a := p.bau
	var mit := -1
	for t in a.t_knoten.size():
		if a.t_knoten[t] >= 0 and a.k_trieb[a.t_knoten[t]] > 0: mit = a.k_trieb[a.t_knoten[t]]
	if mit > 0:
		a.schneide_trieb(mit)
		var haengt := 0
		for t in a.t_knoten.size(): if a.t_leben[t] == 1 and a.t_knoten[t] >= 0 and a.t_leben[a.k_trieb[a.t_knoten[t]]] == 0: haengt += 1
		pr("Abgeschnittener Trieb nimmt Seitentriebe mit", haengt == 0, "%d schweben" % haengt)
	else: print("   kein Trieb mit Seitentrieb")
	a.schaden("hitze", 0.8, true)
	lauf(p, 25.0)
	var h := 0
	for i in a.k_zeichen.size(): if a.k_zeichen[i] == 8 and a.k_schaden[i] < 0.02: h += 1
	pr("Hitzezeichen geht mit dem Schaden weg", h == 0, "%d Blätter falsch markiert" % h)
	var vorher := p.wasser
	r.free()
func maenner() -> void:
	var m := 0
	var r := kammer()
	for i in 40:
		var p := neu(r, "erde", 11.0, 100 + i)
		p.free()
		p = GrowPflanze.new(); p.sorte = load("res://addons/grow_framework/sorten/white_widow.tres"); p.realismus = 2; p.sichtbar = false
		r.add_child(p)
		if not p.weiblich: m += 1
		p.free()
	pr("Reguläre Samen: Hälfte Männer", m > 8 and m < 32, "%d von 40" % m)
	var q := neu(r); q.weiblich = false
	lauf(q, 25.0); r.lichtstunden = 12.0; lauf(q, 25.0)
	var pollen := 0
	for i in q.bau.k_pollen: pollen += i
	pr("Männer tragen Pollensäcke statt Knospen", pollen > 0 and q.bau.knospen_masse() < 1.0, "Pollen %d, Knospen %.1f g" % [pollen, q.bau.knospen_masse()])
	r.free()
func trocknen() -> void:
	for f in [[18.0, 55.0, "18 Grad 55 %"], [15.0, 60.0, "15 Grad 60 %"], [25.0, 45.0, "25 Grad 45 %"]]:
		var kaputt := 0; var tage := 0.0; var fertig := 0; var terp := 0.0
		for k in 30:
			var e := GrowErnte.new(); e.sorte = load("res://addons/grow_framework/sorten/white_widow.tres"); e.trockenmasse = 50.0; e.thc = 18.0
			for h in 24 * 25:
				e.schritt(60.0, f[1], f[0], 0.4)
				if e.ist_trocken(): fertig += 1; tage += h / 24.0; terp += e.monoterpene; break
			if e.trockenmasse < 49.0: kaputt += 1
		pr("Trocknen " + f[2], fertig == 30 and kaputt < 5 and tage / maxf(fertig, 1) > 3.0 and tage / maxf(fertig, 1) < 14.0, "%d/30 trocken, %.1f Tage, %d verschimmelt, Terpene %.2f" % [fertig, tage / maxf(fertig, 1), kaputt, terp / maxf(fertig, 1)])
	var e2 := GrowErnte.new(); e2.sorte = load("res://addons/grow_framework/sorten/white_widow.tres"); e2.trockenmasse = 50.0; e2.wasser_anteil = 0.12; e2.thc = 18.0; e2.am_zweig = false
	e2.schritt(60.0, 58.0, 18.0)
	var vor := e2.gewicht(); e2.wasche(20.0); e2.schritt(60.0, 58.0, 18.0)
	pr("Gewaschenes ist weg", e2.gewicht() < vor - 15.0, "%.1f vorher, %.1f nachher" % [vor, e2.gewicht()])
func wetter() -> void:
	for fall in [["nl", 135, false, false], ["de", 135, false, false], ["es", 135, false, false], ["ma", 135, false, false], ["nl", 100, true, false], ["nl", 100, true, true]]:
		var g := 0.0; var ab := 0.0; var bis := 0.0; var hoch := 0.0; var weg := 0; var fertig := 0; var warum := ""
		for s in 4:
			seed(40 + s)
			var r := GrowRaum.new(); r.groesse = Vector3(2, 3, 2); r.wetter = GrowWetter.neu(fall[0], fall[1]); r.licht = GrowRaum.Licht.SONNE
			r.wetter._rng.seed = s + 1; r.wetter.gewaechshaus = fall[2]
			add_child(r)
			var p := neu(r, "erde", 80.0, 60 + s); p.standflaeche = 1.5; p.baue_auf()
			var start := -1; var tage := 0
			for i in 220 * 24:
				z().springe(60.0)
				if i == 60 * 24 and fall[3]: r.wetter.verdunkelung = true
				if i % 6 == 0 and p.boden.feuchte() < 0.5: p.giesse(110.0 - p.wasser, 6.3, 1.5)
				if not fall[2] and i % 168 == 0 and i > 400: p.duenge(12.0)   # Regen wäscht aus, also wöchentlich Dünger streuen
				if start < 0 and p.bluete > 0: start = r.wetter.jahr_tag
				tage = i / 24
				if not p.lebt() or p.bluete >= 1.0: break
			if p.bluete >= 1.0:
				fertig += 1; g += p.ertrag(); ab += start; bis += r.wetter.jahr_tag; hoch += p.bau.hoehe
			else: warum = str(p.infekt.keys()) + " nass %.1f f %.2f fr %.2f " % [p.boden.nass_tage, p.boden.feuchte(), p.bau.m_wurzel] + "Saft %.2f Fäule %.2f T %.1f Mangel %.2f Tag %d" % [p.saft, p.faeule, r.temp, p.mangel, tage]
			r.free()
		var n := maxf(fertig, 1)
		pr("Draußen %s%s%s" % [fall[0], " Gewächshaus" if fall[2] else "", " verdunkelt" if fall[3] else ""], fertig >= 3 and g / n > (150.0 if fall[0] in ["es", "ma"] or fall[3] else 100.0), "%d von 4 reif, %.0f g, Blüte ab Tag %.0f, reif Tag %.0f, %.1f m  %s" % [fertig, g / n, ab / n, bis / n, hoch / n, warum])
	var r: GrowRaum
	# Zwei Plätze im selben Raum, einer unter der Lampe
	r = kammer(1700.0); r.lampen_zahl = 1; r.lampen_abstand = 25.0
	var a := neu(r); a.position.x = 0.45
	print("   PPFD Mitte %.0f Rand %.0f" % [r.ppfd(0, 0), r.ppfd(0.45, 0)])
	GrowPflanze.modus = 1; GrowPflanze.geraete.lichtmesser = true
	pr("Lichtmesser misst am Platz der Pflanze", absf(a.messwerte()["µmol am Blatt"] - r.ppfd(0.45, 0)) < 5.0, str(a.messwerte()["µmol am Blatt"]))
	GrowPflanze.modus = 0
	r.free()
func speichern() -> void:
	seed(9)
	var r := kammer(); var p := neu(r); lauf(p, 30.0)
	var d: Dictionary = JSON.parse_string(JSON.stringify(p.speichern()))
	var q := GrowPflanze.new(); q.sichtbar = false; r.add_child(q); q.laden(d)
	pr("Speichern und Laden über JSON", q.bau != null and q.bau.knoten_zahl() == p.bau.knoten_zahl() and absf(q.bau.m_blatt - p.bau.m_blatt) < 0.01 and absf(q.boden.wasser - p.boden.wasser) < 0.01)
	r.free()
func alte_griffe() -> void:
	seed(9)
	var r := kammer(); var p := neu(r, "living_soil"); lauf(p, 25.0)
	var n: float = p.boden.organik.n; p.komposttee(); pr("Komposttee kommt im Boden an", p.boden.organik.n > n or p.boden.leben > 0.99)
	n = p.boden.naehr.n; p.duenge(30.0); pr("Düngen kommt im Boden an", p.boden.naehr.n > n)
	p.topfe_um(25.0); pr("Umtopfen gibt mehr Erde", p.boden.liter == 25.0, "%.0f L" % p.boden.liter)
	p.gemulcht = true; lauf(p, 0.5); pr("Mulch bleibt liegen", p.gemulcht)
	var h := p.bau.hoehe; var k := p.knicke(); lauf(p, 1.0); pr("Knicken (Supercropping) senkt die Pflanze", k and p.bau.hoehe < h, "%.2f -> %.2f" % [h, p.bau.hoehe])
	var s := p.schneide_steckling()
	pr("Steckling geht", s != null)
	if s: r.add_child(s); lauf(p, 12.0, func(q): q.giesse(110.0 - q.wasser, 6.3, 1.2); s.giesse(100.0 - s.wasser if s.wasser < 60.0 else 0.0, 6.3, 0.8), 24.0, 85.0); pr("Steckling wächst botanisch an", s.lebt() and s.bau.knoten_zahl() > 4, "%d Knoten Wurzel %.3f gesund %.2f faeule %.2f %s" % [s.bau.knoten_zahl(), s.bau.m_wurzel, s.gesund, s.faeule, _m(s)])
	r.free()
	r = kammer(); p = neu(r); lauf(p, 30.0); r.lichtstunden = 12.0; lauf(p, 3.0)
	var l := p.bau.blattflaeche(); var w := p.schwazze(); pr("Schwazzing nimmt Laub", w and p.bau.blattflaeche() < l * 0.6, "%.2f -> %.2f" % [l, p.bau.blattflaeche()])
	r.free()
func tempo_() -> void:
	seed(9)
	var r := kammer(); var p := neu(r); lauf(p, 45.0)
	var t := Time.get_ticks_usec()
	for i in 240: p._schritt_botanisch(60.0)
	var ms := (Time.get_ticks_usec() - t) / 240000.0
	pr("Rechenzeit", ms < 0.5, "%.2f ms je Pflanze und Spielstunde bei %d Knoten" % [ms, p.bau.knoten_zahl()])
	r.free()
func reife() -> void:
	for s in [1, 2, 3]:
		seed(s)
		var r := kammer(); var p := neu(r, "erde", 11.0, s * 31); lauf(p, 28.0); r.lichtstunden = 12.0
		var an := -1.0; var soll := p.gen("bluete_tage") * 7.0; var ende := -1.0
		for i in 100:
			lauf(p, 1.0)
			if an < 0 and p.bluete > 0: an = i
			if p.bluete >= 1.0: ende = i; break
		pr("Blütedauer stimmt mit der Sorte", absf(ende - soll) < 12.0, "soll %.0f Tage, ist %.0f, Beginn nach %.0f" % [soll, ende, an])
		r.free()

# Nachbau des Versuchs von Rodriguez-Morrison u.a. 2021: Stecklinge, 0,09 m² je Pflanze,
# 14 Tage bei 425 µmol, dann 81 Tage bei 12 Stunden. Gemessen: 116 g/m² bei 120 µmol,
# 519 g/m² bei 1800, dazwischen eine Gerade. Ernteanteil 0,56 bis 0,73.
# Kein Licht darf aus dem Nichts kommen: Was auf dem Boden ankommt, ist höchstens das, was
# die Lampe abgibt.
func flaechenlicht() -> void:
	print("-- Flächenlicht")
	var r := kammer()
	r.groesse = Vector3(1.2, 2.0, 1.2)
	r.lampen_zahl = 1
	var gleich := {}
	for f in [["Panel 30", Vector2(0.24, 0.24), 30.0], ["Panel 60", Vector2(0.24, 0.24), 60.0], ["Leisten 30", Vector2(1.0, 1.0), 30.0]]:
		var l := GrowLampe.new(); l.ppf = 1000.0; l.masse = f[1]
		r.lampe = l; r.lampen_abstand = f[2]
		var s := 0.0
		for i in 24: for j in 24: s += r._flaechen_ppfd(((i + 0.5) / 24.0 - 0.5) * 1.2, ((j + 0.5) / 24.0 - 0.5) * 1.2) * 0.05 * 0.05
		gleich[f[0]] = r.ppfd(0.52, 0.52) / r.ppfd(0, 0)
		pr("Lichtmenge stimmt, " + f[0], s < 1000.0 and s > 600.0, "%.0f von 1000 µmol/s, Ecke %.0f %% der Mitte" % [s, gleich[f[0]] * 100.0])
	pr("Leisten leuchten gleichmäßiger als ein Panel", gleich["Leisten 30"] > gleich["Panel 60"] and gleich["Panel 60"] > gleich["Panel 30"])
	r.free()
func eichung() -> void:
	print("-- Eichung")
	for ziel: float in [120.0, 300.0, 600.0, 900.0, 1200.0, 1500.0, 1800.0]:
		var g := 0.0; var hi := 0.0; var lai := 0.0; var h := 0.0; var h0 := 0.0; var wl := 0.0
		for s in 3:
			var r := kammer(425.0); var p := GrowPflanze.new()
			p.sorte = load("res://addons/grow_framework/sorten/white_widow.tres"); p.realismus = 2; p.sichtbar = false; p.saat = 900 + s   # andere Pflanzen als beim Eichen
			p.steckling = true; p.topf_liter = 6.0; p.standflaeche = 0.09; r.add_child(p)
			var g_ := func(q): if q.boden.feuchte() < 0.6: q.giesse(125.0 - q.wasser, 6.0, 1.9)
			# Die Sorte im Versuch stand 81 Tage in der Blüte.
			p.pheno["bluete_tage"] = 81.0 / 7.0 / p.sorte.bluete_tage
			r.lampe.ppf *= 100.0 / 425.0
			lauf(p, 14.0, g_, 25.0, 80.0); r.lampe.ppf *= 4.25; lauf(p, 14.0, g_)
			if s == 0: print("   Pheno Ertrag %.2f Wuchs %.2f | Umstellung: %s" % [p.gen("ertrag") / 80.0, p.gen("wuchs"), _m(p)])
			h0 += p.bau.hoehe / 3.0
			r.lampe.ppf *= ziel / 425.0; r.lichtstunden = 12.0
			for t in 81:
				lauf(p, 1.0, g_)
				lai = maxf(lai, p.bau.lai())
				if s == 0 and t in [20, 45, 80]: print("     Tag %d: %s" % [t, _m(p)])
			g += p.ertrag() / 0.09 / 3.0; h += p.bau.hoehe / 3.0
			hi += p.bau.knospen_masse() / (p.bau.masse() - p.bau.m_wurzel) / 3.0
			r.free()
		var soll: float = 116.0 + (ziel - 120.0) * 403.0 / 1680.0
		pr("Ertrag bei %d µmol" % ziel, absf(g / soll - 1.0) < 0.2, "%.0f g/m², gemessen %.0f. Ernteanteil %.2f, LAI %.1f, Höhe %.2f -> %.2f m" % [g, soll, hi, lai, h0, h])
		pr("Blütenanteil bei %d µmol" % ziel, absf(hi - remap(ziel, 120.0, 1800.0, 0.560, 0.733)) < 0.07, "%.2f, gemessen %.2f" % [hi, remap(ziel, 120.0, 1800.0, 0.560, 0.733)])

func _m(p: GrowPflanze) -> String: return "Blatt %.1f Stamm %.1f Wurzel %.1f Knospen %.1f Reserve %.1f LAI %.1f Bilanz %.2f Mangel %.2f Saft %.2f Knoten %d" % [p.bau.m_blatt, p.bau.m_stamm, p.bau.m_wurzel, p.bau.knospen_masse(), p.bau.reserve, p.bau.lai(), p.bau.letzte_bilanz, p.mangel, p.saft, p.bau.knoten_zahl()]
