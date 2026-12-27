extends Node
# Zelt und Auswertung in allen drei Stilen, Bilder nach /tmp/s.
func _w(n := 6) -> void: for i in n: await get_tree().process_frame
func _bild(n: String) -> void:
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/s/%s.png" % n)
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/s")
	var g: GrowProgramm = load("res://programm.tscn").instantiate()
	add_child(g)
	g._bereit = false
	await _w()
	var z: ProgPflanze = g.seiten.pflanze
	z.neue_pflanze("white_widow", {}, 4711); z.laufe(0)
	while z.p().bluete < 1.0: z.sim.stunde()
	z.sim.schneide(); z.lauf_fertig.emit(z.sim.spur)
	z._springe(40.0); z._stelle_ein("auto_klima", false); z._stelle_ein("temp", 34.0)
	while z.p().lebt() and z.p().bluete < 1.0: z.sim.stunde()
	z.sim.schneide(); z.lauf_fertig.emit(z.sim.spur)
	for id in ["tag", "geraet", "nacht"]:
		g.zeige("tagebuch")
		await g.wechsle_stil(id)
		g._bereit = false
		var aw: ProgAuswertung = g.seiten.auswertung
		g.zeige("auswertung"); aw.oeffne(aw.liste[0], null); await _w(); g.rollen.zelt.scroll_vertical = 590; aw._bilder[0][0].gewaehlt.emit(55.0); await _bild("w_%s_1" % id)
		aw.oeffne(aw.liste[0], aw.liste[1]); await _w(); g.rollen.zelt.scroll_vertical = 640; await _bild("w_%s_2" % id)
		g.zeige("pflanze"); z = g.seiten.pflanze; z._springe(52.0); z.zeige("verlauf"); await _w(20); await _bild("w_%s_z" % id)
	get_tree().quit()
