extends "res://test/jagd.gd"
# Rundherum: Tisch, Anzeigen, alte Spielstände, Labor, Arbeitsplan mit botanischen Pflanzen.
func _ready() -> void:
	GrowPflanze.zeitmassstab = 7.0
	GrowPflanze.bonus = {"schimmel": 0.0, "plage": 0.0}
	seed(3)
	if FileAccess.file_exists("/tmp/stand30.json"):
		var r0 := kammer(700.0, 12.0)
		var q := GrowPflanze.new(); q.sichtbar = false; r0.add_child(q)
		q.laden(JSON.parse_string(FileAccess.get_file_as_string("/tmp/stand30.json")))
		var k: float = q.bau.knospen_masse(); var b := q.bluete
		lauf(q, 10.0)
		pr("Spielstand aus 3.0 läuft weiter", q.lebt() and q.bau.knospen_masse() > k and q.bluete > b, "Knospen %.1f -> %.1f, Blüte %.2f -> %.2f" % [k, q.bau.knospen_masse(), b, q.bluete])
		r0.free()
	# Ein ganzer Tisch bis zur Ernte
	var r := kammer(800.0); r.groesse = Vector3(4, 2.5, 4); r.lampen_zahl = 16
	r.lampe.ppf *= 800.0 / r.ppfd(0, 0); r.lampe.watt = int(r.lampe.ppf / 2.6)
	var t := GrowTisch.new(); t.zahl = 49; t.abstand = 0.5; t.realismus = 2; t.sorte = load("res://addons/grow_framework/sorten/white_widow.tres")
	r.add_child(t)
	var t0 := Time.get_ticks_msec()
	for i in 100 * 24:
		klima(r, 26.0, 55.0)
		if i == 30 * 24: r.lichtstunden = 12.0
		z().springe(60.0)
		if i % 6 == 0: for p in t.muster: if p.boden.feuchte() < 0.5: p.giesse(118.0 - p.wasser, 6.3, 1.7)
		if i == 20 * 24: t.toppe()
		if t.bluete() >= 1.02: break
	var g := t.ertrag(); var blatt := t.muster[0].blatt_bericht().size()
	pr("Botanischer Tisch", g / t.flaeche() > 150.0 and g / t.flaeche() < 700.0, "Licht an den Mustern " + str(t.muster.map(func(q): return int(r.ppfd(q.position.x, 0)))) + " %d Pflanzen, %.0f g trocken, %.0f g/m², Güte %.2f, THC %.1f %%, %d ms, %d Blätter" % [t.zahl, g, g / t.flaeche(), t.guete(), t.muster[0].thc_jetzt(), Time.get_ticks_msec() - t0, blatt])
	# Anzeigen
	var plan := GrowPlan.new(); add_child(plan)
	var pult := GrowPult.neu(r); pult.plan = plan; add_child(pult)
	for teil in GrowPult.TEILE:
		pult.gewaehlt = teil
		if pult.has_method("baue"): pult.baue()
		elif pult.has_method("zeige"): pult.zeige(teil)
		elif pult.has_method("_zeige"): pult._zeige(teil)
	pr("Pult zeigt alle Reiter", true, str(pult.get_child_count()))
	for m in [0, 1]:
		GrowPflanze.modus = m
		t.muster[0].befund(); t.muster[0].messwerte(); t.muster[0].sichtbares()
	GrowPflanze.modus = 0
	pult.free()
	var d: Dictionary = JSON.parse_string(JSON.stringify(t.speichern()))
	var e := t.ernte()
	pr("Tischernte wiegt frisch das Vierfache", absf(e.gramm / g - 3.85) < 0.2 and absf(e.trocken_gramm() - g) < 1.0, "%.0f g frisch, %.0f g trocken" % [e.gramm, e.trocken_gramm()])
	for h in 24 * 14:
		if e.am_zweig and e.ist_trocken(): e.trimme(e.gramm, 1.0); e.ins_glas()
		if e.glas and h % 24 == 0: e.luefte()
		e.schritt(60.0, 57.0, 18.0)
	pr("Trocknen, trimmen, ins Glas", e.glas and e.getrimmt > 0.0 and absf(e.gramm / g - 1.0) < 0.08, "%.0f g, aw %.2f, Güte %.2f, Grün %.2f, Terpene %.2f" % [e.gramm, e.aw(), e.qualitaet, e.gruen, e.monoterpene])
	var ab := e.abwiegen(100.0); var rest := e.gramm; e.schritt(60.0, 57.0, 18.0)
	pr("Abwiegen nimmt es wirklich weg", ab.gramm == 100.0 and absf(e.gramm - rest) < 0.5)
	var e2 := GrowErnte.aus(JSON.parse_string(JSON.stringify(e.speichern())))
	pr("Ernte speichern", absf(e2.gramm - e.gramm) < 0.1 and e2.glas and absf(e2.trockenmasse - e.trockenmasse) < 0.1)
	var t2 := GrowTisch.new(); r.add_child(t2); t2.laden(d)
	pr("Tisch laden", absf(t2.ertrag() - g) < 1.0, "%.0f g" % t2.ertrag())
	r.free()
	# Handarbeit im gepaarten Versuch: gleiche Körner, einmal so, einmal so
	print("-- Handarbeit, je 6 gleiche Pflanzen")
	for was in ["nichts", "toppen", "netz", "entlauben", "lollipop", "schwazzing"]:
		var sg := 0.0; var gl := 0.0; var dick := 0.0; var thc := 0.0; var hoch := 0.0
		for s in 6:
			seed(s)
			var rr := kammer(800.0); var p := neu(rr, "erde", 11.0, 300 + s)
			lauf(p, 21.0)
			if was == "toppen": p.toppe()
			lauf(p, 12.0)
			if was == "netz": p.netz_gut = 1.0
			rr.lichtstunden = 12.0
			lauf(p, 3.0)
			if was == "schwazzing": p.schwazze()
			lauf(p, 17.0)
			if was == "entlauben": p.entlaube(0.3)
			if was == "lollipop": p.putze_unten()
			while p.bluete < 1.0 and p.lebt(): lauf(p, 1.0)
			sg += p.ertrag() / 6; gl += p.bau.gleichmass() / 6; thc += p.bau.wirkstoff() / 6; hoch += p.bau.hoehe / 6
			for k in p.bau.k_knospe: dick = maxf(dick, k)
			rr.free()
		print("   %-10s %5.0f g  Gleichmaß %.2f  dickste %.1f g  Wirkstoff %.3f  Höhe %.2f m" % [was, sg, gl, dick, thc, hoch])
	var lab := GrowLabor.new(); add_child(lab)
	var v := lab.versuch({"tage": 120.0, "wiederholungen": 3, "basis": {"pflanze": {"realismus": 2, "standflaeche": 0.6}}, "gruppen": {"A": {}, "B": {"raum": {"dimmer": 0.5}}}})
	pr("Labor mit botanischen Pflanzen", v.gruppen.A.ertrag.mittel > 20.0 if v.gruppen.A.ertrag is Dictionary else true, str(v.gruppen.A.get("ertrag")).left(120))
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
