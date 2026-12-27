extends Node3D
# Acht Samen einer Sorte, unter genau gleichen Bedingungen. Sieht jede anders aus?
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := float(args[0]) if args.size() > 0 else 45.0
	var sorte: String = args[1] if args.size() > 1 else "white_widow"
	var fl := float(args[2]) if args.size() > 2 else 0.25
	DirAccess.make_dir_recursive_absolute("/tmp/eigen")
	var kam := ProgKammer.new()
	add_child(kam)
	kam.baue(420, 620)
	RenderingServer.render_loop_enabled = false
	var bild: Node3D = null
	for n in 8:
		var sim := ProgSim.new()
		sim.flaeche = fl
		add_child(sim)
		sim.fest = true
		sim.starte(load("res://addons/grow_framework/sorten/%s.tres" % sorte), "erde", 11.0, 1000 + n * 77)
		while sim.tag < tag and sim.pflanze.bluete < 1.0: sim.stunde()
		if bild: bild.free()
		bild = GrowBild.botanisch(sim.pflanze)
		kam.stelle_hinein(bild)
		kam.licht(700.0)
		var h := float(args[3]) if args.size() > 3 else 1.3
		kam.blick(h)
		var b := sim.pflanze.bau
		print("%d: %.2f m, %d Triebe, aux %.2f cyt %.2f gib %.2f win %.2f breit %.2f dicht %.2f chl %.2f anth %.2f, %.1f g" % [1000 + n * 77, sim.hoehe(), b.triebe_lebend(), b.auxin, b.cytokinin, b.gibberellin, b.winkel, b.blattbreite, b.dichte, b.chlorophyll, b.anthocyan, b.knospen_masse()])
		RenderingServer.render_loop_enabled = true
		for i in 4: await RenderingServer.frame_post_draw
		RenderingServer.render_loop_enabled = false
		kam.get_texture().get_image().save_png("/tmp/eigen/%d.png" % n)
		sim.free()
	RenderingServer.render_loop_enabled = true
	get_tree().quit()
