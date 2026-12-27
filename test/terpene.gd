extends Node3D
var schlecht := 0
func pr(name: String, gut: bool, mehr := "") -> void:
	if not gut: schlecht += 1
	print("%s %s  %s" % ["OK    " if gut else "FEHLER", name, mehr])
func _korr(a: Array, b: Array) -> float:
	var ma := GrowLabor.mittel(a); var mb := GrowLabor.mittel(b); var x := 0.0; var y := 0.0; var z := 0.0
	for i in a.size(): x += (a[i] - ma) * (b[i] - mb); y += pow(a[i] - ma, 2); z += pow(b[i] - mb, 2)
	return x / sqrt(y * z)
func _ready() -> void:
	seed(4)
	var g := {"summe": [], "gruppe": {}}
	for s in GrowTerpene.STOFFE: g[s] = []
	for i in 600:
		var ge := GrowGenetik.neu(i + 1, 0.06)
		var fr := GrowTerpene.an_der_pflanze(ge, GrowGenetik.wert(ge, "terpen"), 1.05, 900.0)
		var tr := GrowTerpene.danach(fr, 0.84)
		for s in tr: g[s].append(tr[s])
		g.summe.append(GrowTerpene.summe(tr))
		var ri := GrowTerpene.richtung(GrowTerpene.mischung(ge)); g.gruppe[ri] = int(g.gruppe.get(ri, 0)) + 1
	print("   600 Linien, getrocknet: im Schnitt %.1f mg/g" % GrowLabor.mittel(g.summe), "  Gruppen ", g.gruppe)
	for s in GrowTerpene.STOFFE: print("     %-14s %.2f mg/g" % [s, GrowLabor.mittel(g[s])])
	pr("Caryophyllen und Humulen hängen zusammen", _korr(g.caryophyllen, g.humulen) > 0.8, "%.2f, gemessen 0,88" % _korr(g.caryophyllen, g.humulen))
	pr("Die beiden Pinene hängen zusammen", _korr(g.a_pinen, g.b_pinen) > 0.6, "%.2f, gemessen 0,78" % _korr(g.a_pinen, g.b_pinen))
	pr("Gesamtmenge wie bei Handelsware (0,6 bis 3,3 %)", GrowLabor.mittel(g.summe) > 9.0 and GrowLabor.mittel(g.summe) < 22.0)
	# Trocknen: echte Ernte durch den Trockenraum
	var so: GrowSorte = load("res://addons/grow_framework/sorten/white_widow.tres")
	var gen := so.korn(5)
	GrowPflanze.zeitmassstab = 7.0
	for v in [["hängend 18 Grad, 55 %", 18.0, 55.0, false], ["warm 28 Grad, 40 %", 28.0, 40.0, false], ["gefriergetrocknet", 18.0, 55.0, true]]:
		var e := GrowErnte.new(); e.sorte = so; e.trockenmasse = 40.0; e.gramm = e.gewicht(); e.genom = gen; e.gefriertrocknung = v[3]
		e.terpene_frisch = GrowTerpene.an_der_pflanze(gen, 1.0, 1.0, 900.0)
		var t := 0
		while not e.ist_trocken() and t < 700: e.schritt(60.0, v[2], v[1]); t += 1
		var n := e.terpene(); var f := e.terpene_frisch
		var my: float = 1.0 - n.myrcen / f.myrcen; var al: float = 1.0 - GrowTerpene.summe(n) / GrowTerpene.summe(f); var ca: float = 1.0 - n.caryophyllen / f.caryophyllen
		print("   %-24s %.1f Tage: Myrcen -%d %%, Caryophyllen -%d %%, alles -%d %%   %s" % [v[0], t / 24.0, my * 100, ca * 100, al * 100, GrowTerpene.geruch(n)])
		if v[0].begins_with("häng"): pr("Trocknen kostet etwa die Hälfte Myrcen (gemessen 55 %)", my > 0.38 and my < 0.62); pr("und rund ein Drittel vom Ganzen (gemessen 31 %)", al > 0.2 and al < 0.42); pr("Caryophyllen bleibt", ca < 0.15)
	# Vererbung
	var a: GrowSorte = load("res://addons/grow_framework/sorten/super_lemon_haze.tres"); var b := so
	var m := GrowTerpene.mischung(a.erbgut()); var w := GrowTerpene.mischung(b.erbgut())
	var kind := 0.0
	for i in 200: kind += GrowTerpene.mischung(GrowGenetik.kreuze(a.erbgut(), b.erbgut(), i + 1)).terpinolen / 200.0
	pr("Kreuzung liegt zwischen den Eltern", kind > minf(m.terpinolen, w.terpinolen) and kind < maxf(m.terpinolen, w.terpinolen), "%.2f x %.2f -> %.2f" % [m.terpinolen, w.terpinolen, kind])
	var g1 := GrowGenetik.neu(7); var g2 := GrowGenetik.laden(JSON.parse_string(JSON.stringify(GrowGenetik.speichern(g1))))
	pr("Duft übersteht Speichern", absf(GrowTerpene.mischung(g1).limonen - GrowTerpene.mischung(g2).limonen) < 0.0001)
	var alt := g1.duplicate(true); alt.erase("duft")
	pr("Altes Erbgut ohne Duft bekommt immer denselben", GrowTerpene.mischung(alt) == GrowTerpene.mischung(alt.duplicate(true)))
	for x in DirAccess.get_files_at("res://addons/grow_framework/sorten"):
		if x.ends_with(".tres"):
			var q: GrowSorte = load("res://addons/grow_framework/sorten/" + x)
			var n2 := GrowTerpene.danach(GrowTerpene.an_der_pflanze(q.erbgut(), 1.0, 1.0, 900.0), 0.84)
			print("   %-18s %s" % [q.name, GrowTerpene.geruch(n2)])
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
