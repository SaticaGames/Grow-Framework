extends Node3D
# Sieht sich an, wie eine runtergebundene Pflanze weiterwächst: Bilderreihe.
var kam: ProgKammer
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var was: String = args[0] if args.size() > 0 else "lst"
	DirAccess.make_dir_recursive_absolute("/tmp/lst")
	kam = ProgKammer.new()
	add_child(kam)
	kam.baue(520, 640)
	var sim := ProgSim.new()
	sim.flaeche = float(args[1]) if args.size() > 1 else 0.25
	add_child(sim)
	sim.fest = true
	sim.starte(load("res://addons/grow_framework/sorten/white_widow.tres"), "erde", 11.0, int(args[2]) if args.size() > 2 and args[2].is_valid_int() else 77)
	var tage := [18, 24, 25, 27, 32, 38, 46, 56, 64, 72, 90, 110]
	var teller: Node3D = null
	for t in tage:
		while sim.tag < t:
			sim.stunde()
			if sim._stunde == 24 * 24 + 1:
				if was == "lst": sim.pflanze.binde_runter()
				if was == "dauer": sim.pflanze.lst()
				if was == "topp": sim.pflanze.toppe()
			if was == "scrog" and sim._stunde == 20 * 24:
				sim.auto_klima = true
				sim.pflanze.spanne_netz(0.22, 0.08)
			if was == "scrog" and sim._stunde == 18 * 24: sim.pflanze.toppe()
			if was == "scrog" and sim._stunde % 24 == 0:
				sim.auto_klima = sim.pflanze.bluete > 0.0 or sim.pflanze.netz_voll() > 0.7 or sim.tag < 27.0
				if not sim.auto_klima: sim.licht = 500.0; sim.lichtstunden = 18.0; sim.ec = 1.5; sim.feuchte = 60.0
		GrowBild.nur_holz = args.has("holz")
		var bild := GrowBild.botanisch(sim.pflanze)
		if teller: teller.free()
		teller = bild
		kam.stelle_hinein(teller)
		await get_tree().process_frame
		kam.blick(sim.hoehe())
		if args.has("nah"):
			var h := 0.24 + sim.hoehe() * 0.5
			var w := maxf(maxf(sim.hoehe() * 1.2, sim.pflanze.bau.ausladung * 2.3), 0.35) * 2.1
			kam.kamera.position = Vector3(0.25 * w, h + 0.45 * w, 0.85 * w)
			kam.kamera.look_at(Vector3(0, h, 0))
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		kam.get_texture().get_image().save_png("/tmp/lst/%s_%03d.png" % [was, t])
		var bb := sim.pflanze.bau
		var m := Vector2.ZERO
		var fl := 0.0
		for i in bb.k_blatt.size():
			m += Vector2(bb._orte[i].x, bb._orte[i].z) * bb.k_blatt[i]
			fl += bb.k_blatt[i]
		var zellen := {}
		var kante := sqrt(bb.flaeche)
		var spi := GrowHaltung._spitzen(bb)
		for q in spi:
			var o: Vector3 = bb._orte[spi[q]]
			if o.y > bb.hoehe * 0.6: zellen[Vector2i(clampi(int((o.x / kante + 0.5) * 4.0), 0, 3), clampi(int((o.z / kante + 0.5) * 4.0), 0, 3))] = true
		var t0 := Time.get_ticks_msec()
		GrowBild.botanisch(sim.pflanze).free()
		print("Spitzen in %d von 16 Feldern, Zeichnen %d ms" % [zellen.size(), Time.get_ticks_msec() - t0])
		print("schief %.2f m bei %.2f m Ausladung" % [m.length() / maxf(fl, 0.0001), bb.ausladung])
		print("%s Tag %d Netz %.2f, Höhe %.2f, Triebe %d, Knoten %d, Laub %.3f, Knospen %.1f" % [was, t, sim.pflanze.netz_voll(), sim.hoehe(), sim.pflanze.bau.triebe_lebend(), sim.pflanze.bau.knoten_zahl(), sim.pflanze.bau.blattflaeche(), sim.pflanze.bau.knospen_masse()])
	get_tree().quit()
