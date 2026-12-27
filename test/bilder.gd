extends Node
# Macht Bilder von jeder Seite des Programms, zum Ansehen.
func _ready() -> void:
	var g: GrowProgramm = load("res://programm.tscn").instantiate()
	add_child(g)
	await _warte(4)
	if OS.get_cmdline_user_args().has("bericht"):
		await _berichte(g)
		get_tree().quit()
		return
	# Tagebuch mit Beispielpflanzen
	var tb: ProgTagebuch = g.seiten.tagebuch
	g._bereit = false
	tb.liste(); await _bild("t_leer")
	var b := tb.buch
	b.pflanzen.clear()
	var hh := GrowTagebuch.heute()
	var p1 := b.neue("Links hinten", "Testsorte", false, 11.0, "Erde", 9.0, 75)
	for i in [70, 63, 56, 49, 42]: GrowTagebuch.fest = hh - i; b.trage_ein(p1, "hoehe", 90.0 - i)
	GrowTagebuch.fest = hh - 30; b.trage_ein(p1, "bluete")
	for i in [9, 6, 3]: GrowTagebuch.fest = hh - i; b.trage_ein(p1, "giessen", 1.5)
	GrowTagebuch.fest = hh - 1; b.trage_ein(p1, "notiz", 0.0, "Untere Blätter werden etwas heller.")
	var im := Image.create(600, 800, false, Image.FORMAT_RGB8)
	im.fill(Color("3d6b3a"))
	b.trage_ein(p1, "foto", 0.0, "", ProgFoto.lege_ab(im))
	GrowTagebuch.fest = -1
	b.neue("Rechts", "", true, 7.0, "Kokos", 10.0, 9)
	for q in [["Erste", 41.0, 110], ["Zweite", 28.0, 95]]:
		var f := b.neue(q[0], "", false, 11.0, "Erde", 9.0, q[2] + 20)
		f.ende = hh - 20; f.wie = "ernte"; f.bluete = hh - 85
		b.trage_ein(f, "trocken", q[1])
	tb.liste(); await _bild("t_liste")
	tb.zeige(1); await _bild("t_pflanze")
	g.rollen.tagebuch.scroll_vertical = 900; await _bild("t_pflanze2")
	tb._form(p1, "giessen", "Wie viel Wasser?", 0.0, 5.5, 0.1, 1.5, func(x): return "%s Liter" % GrowStil.komma(x), "Üblich sind bei deinem Topf jetzt 1,1 bis 2,2 Liter.")
	g.rollen.tagebuch.scroll_vertical = 0; await _bild("t_form")
	g.zeige("reife"); g.seiten.reife.fuer(p1); await _bild("reife")
	g.zeige("rat"); await _bild("rat")
	g.seiten.rat._frage("umstellen"); await _bild("rat2")
	if OS.get_cmdline_user_args().has("neu"):
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("auswertung"):
		var z: ProgPflanze = g.seiten.pflanze
		g.zeige("pflanze")
		z.neue_pflanze("white_widow", {}, 4711); z.laufe(0)
		while z.p().bluete < 1.0: z.sim.stunde()
		z.sim.schneide(); z.lauf_fertig.emit(z.sim.spur)
		z._springe(48.0); z.zeige("verlauf"); await _bild("a_zelt")
		z.sim.auto_klima = false; z._stelle_ein("licht", 350.0)
		while z.p().bluete < 1.0: z.sim.stunde()
		z.sim.schneide(); z.lauf_fertig.emit(z.sim.spur)
		g.zeige("auswertung"); g.seiten.auswertung.oeffne(z.sim.spur, g.seiten.auswertung.liste[1]); await _bild("a_1")
		for i in 6:
			g.rollen.zelt.scroll_vertical = 840 * (i + 1); await _bild("a_%d" % (i + 2))
		get_tree().quit()
		return
	g.zeige("pflanze")
	var p: ProgPflanze = g.seiten.pflanze
	seed(3)
	p.laufe(0)
	p.neue_pflanze("white_widow"); p.laufe(0)
	for h in 24 * 78: p.sim.stunde()
	p.p().bekomme_plage("spinnmilben", 0.12)
	for h in 24 * 4: p.sim.stunde()
	for r in ProgPflanze.REITER:
		print(r[0], " Höhe ", p.sim.hoehe(), " ", p.p().massen()) if r[0] == "zustand" else null; p.zeige(r[0]); await _bild("p_" + r[0])
	for h in 24 * 10: p.sim.stunde()
	p.sim.schneide()
	for h in 24 * 9: p.sim.stunde()
	p.zeige("anteil"); await _bild("p_ernte")
	p.zeige("duft"); await _bild("p_ernte_duft")
	g.zeige("diagnose"); await _bild("diagnose")
	g.seiten.diagnose.d.antworte("punkte_hell", true); g.seiten.diagnose._weiter(); await _bild("diagnose2")
	g.seiten.diagnose.d.antworte("gespinst", true); g.seiten.diagnose.d.antworte("warm_trocken", true); g.seiten.diagnose._weiter(); await _bild("diagnose3")
	g.zeige("nachschlag"); await _bild("wissen")
	g.seiten.nachschlag._suche("spinmilben"); await _bild("wissen2")
	g.zeige("rechner"); await _bild("rechner")
	g.zeige("zucht"); g.seiten.zucht._kreuze(); g.rollen.labor.scroll_vertical = 700; await _bild("zucht")
	g.zeige("versuch"); g.seiten.versuch.zahl = 4
	var t := Time.get_ticks_msec()
	print("Höhe ", p.sim.sorte.name); await g.seiten.versuch._los(); print("Versuch: %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
	await _warte(3); g.rollen.labor.scroll_vertical = 700; await _bild("versuch")
	get_tree().quit()
func _warte(n: int) -> void: for i in n: await get_tree().process_frame
func _bild(n: String) -> void:
	await get_tree().create_timer(0.7).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/b/%s.png" % n)

func _berichte(g: GrowProgramm) -> void:
	g._bereit = false
	var hh := GrowTagebuch.heute()
	var tb: ProgTagebuch = g.seiten.tagebuch
	tb.buch.pflanzen.clear()
	var p := tb.buch.neue("Links hinten", "Testsorte", false, 11.0, "Erde", 9.0, 62)
	for i in [8, 6, 5, 4, 3, 2, 1]: GrowTagebuch.fest = hh - i; tb.buch.trage_ein(p, "giessen", 1.5)
	GrowTagebuch.fest = hh - 20; tb.buch.trage_ein(p, "bluete")
	GrowTagebuch.fest = -1
	g.zeige("diagnose"); g.seiten.diagnose.fuer(p); await _bild("d1")
	g.seiten.diagnose.d.antworte("haengt_schwer", true); g.seiten.diagnose._weiter()
	for i in 14:
		var q: GrowDiagnose = g.seiten.diagnose.d
		if q.sicher() or q.naechste_frage() == "": break
		q.antworte(q.naechste_frage(), false)
	g.seiten.diagnose._weiter(); await _bild("d2")
	g.seiten.diagnose.plan("staunaesse"); await _bild("d3")
	var kn: Button
	for b in g.seiten.diagnose.find_children("*", "Button", true, false): if b.is_visible_in_tree() and b.text == "Im Modell durchrechnen": kn = b
	kn.pressed.emit()
	while kn.disabled: await get_tree().process_frame
	g.rollen.hilfe.scroll_vertical = 900; await _bild("d4")
	GrowFall.eroeffne(p, "staunaesse", ["staunaesse", "wurzelfaeule"], hh - 6)
	p.faelle[0].schritte[0].fertig = true
	g.zeige("tagebuch"); tb.liste(); await _bild("t1")
	tb.zeige(1); await _bild("t2")
	g.zeige("harzbuch"); g.seiten.harzbuch._seite = "arten"; g.seiten.harzbuch.liste(); await _bild("h1")
	g.seiten.harzbuch.art("beldia"); await _bild("h2")
	for x in [["Beldia vom Markt", "Marokko", "Platte", "Hellblond", 5], ["Khardala", "Marokko", "Platte", "Goldbraun", 4], ["Mein erstes Ei", "Eigener Anbau", "Ei", "Dunkelbraun", 6], ["Static", "USA", "Loses Sift", "Hellblond", 5]]: g.seiten.harzbuch.harz.neues({"name": x[0], "land": x[1], "form": x[2], "farbe": x[3], "sterne": x[4], "erhalten": hh - 40, "her": {"sorte": "Testsorte", "pflanze": "Links hinten", "methode": "Trockensieb", "ein": 30.0, "raus": 3.6} if x[1] == "Eigener Anbau" else {}})
	g.seiten.harzbuch._seite = "sammlung"; g.seiten.harzbuch.liste(); await _bild("h3")
	g.seiten.harzbuch.zeige(3); await _bild("h4")
	g.seiten.harzbuch.formular({}); await _bild("h5")
	g.zeige("bericht"); await _bild("b1")
	var be: ProgBericht = g.seiten.bericht
	for x in [[30.0, "lampe"], [42.0, "lampe"], [12.0, "draussen"]]: be.grows.dazu({"gramm": x[0], "wo": x[1], "pflanzen": 3, "m2": 1.0, "watt": 200, "tage": 100, "probleme": ["zuviel_wasser"], "stufe": 0, "lehre": "Weniger gießen."})
	be.uebersicht(); g.rollen.labor.scroll_vertical = 700; await _bild("b2")
	be.formular({}); await _bild("b3")
	be._einer(1); await _bild("b4")
	be.starte(1052)
	while be.bericht == null or be.bericht.ende.is_empty(): await get_tree().process_frame
	await _warte(6)
	g.rollen.labor.scroll_vertical = 0; await _bild("b5")
	g.rollen.labor.scroll_vertical = 1500; await _bild("b6")
	g.rollen.labor.scroll_vertical = 99999; await _bild("b7")
