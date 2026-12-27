extends Node
# Echter Bildschirm: Knopf drücken, Stil wechselt, bleibt nach Neustart. Bilder nach /tmp/s.
func _w(n := 6) -> void: for i in n: await get_tree().process_frame
func _bild(n: String) -> void:
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/s/%s.png" % n)
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/s")
	var g: GrowProgramm = load("res://programm.tscn").instantiate()
	add_child(g)
	await _w()
	print("Start: ", ProgAussehen.jetzt, " Pflanzen: ", g.seiten.tagebuch.buch.pflanzen.size())
	if OS.get_cmdline_user_args().has("zwei"): await _bild("neustart"); get_tree().quit(); return
	g.seiten.tagebuch.buch.neue("Links", "Testsorte", false, 11.0, "Erde", 9.0, 40)
	g.seiten.tagebuch.geaendert.emit()
	g.seiten.tagebuch.liste(); await _w()
	for h in 24 * 60: g.seiten.pflanze.sim.stunde()
	await _bild("nacht")
	for wort in ["Klimagerät", "Tag"]:
		for b in g.seiten.tagebuch.find_children("*", "Button", true, false):
			if b.text != wort: continue
			g.rollen.tagebuch.ensure_control_visible(b); await _w()
			for druck in [true, false]:
				var e := InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_LEFT; e.pressed = druck
				e.position = b.get_global_rect().get_center(); e.global_position = e.position
				get_viewport().push_input(e, true); await _w(2)
			break
		await _w(10)
		print(wort, " -> ", ProgAussehen.jetzt, " Rolle ", g.rollen.tagebuch.scroll_vertical)
		await _bild("t_" + ProgAussehen.jetzt)
		g.zeige("pflanze"); await _w(40); await _bild("z_" + ProgAussehen.jetzt); g.zeige("tagebuch"); await _w()
		print("Zelt Tag ", g.seiten.pflanze.sim.tag, " Knoten ", get_tree().get_node_count())
	get_tree().quit()
