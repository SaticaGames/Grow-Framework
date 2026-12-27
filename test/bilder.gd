extends Node
# Macht Bilder von jeder Seite des Programms, zum Ansehen.
func _ready() -> void:
	var g: GrowProgramm = load("res://programm.tscn").instantiate()
	add_child(g)
	await _warte(4)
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
	g.zeige("pflanze")
	var p: ProgPflanze = g.seiten.pflanze
	seed(3)
	p.tempo = 0.0
	p.neue_pflanze("white_widow"); p.tempo = 0.0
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
	g.zeige("wissen"); await _bild("wissen")
	g.seiten.wissen._suche("spinmilben"); await _bild("wissen2")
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
