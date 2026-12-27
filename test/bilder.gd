extends Node
# Macht Bilder von jeder Seite des Programms, zum Ansehen.
func _ready() -> void:
	var g: GrowProgramm = load("res://programm.tscn").instantiate()
	add_child(g)
	await _warte(4)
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
	g.zeige("zucht"); g.seiten.zucht._kreuze(); g.rollen.zucht.scroll_vertical = 700; await _bild("zucht")
	g.zeige("versuch"); g.seiten.versuch.zahl = 4
	var t := Time.get_ticks_msec()
	print("Höhe ", p.sim.sorte.name); await g.seiten.versuch._los(); print("Versuch: %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
	await _warte(3); g.rollen.versuch.scroll_vertical = 700; await _bild("versuch")
	get_tree().quit()
func _warte(n: int) -> void: for i in n: await get_tree().process_frame
func _bild(n: String) -> void:
	await get_tree().create_timer(0.7).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/b/%s.png" % n)
