extends Node
# Malt die acht Bilder zum Auswählen der Zeltgröße nach addons/grow_programm/zelte/.
func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	GrowBild.ruhig = true; GrowBild.fein = true
	var zahl := [1, 1, 4, 4, 5, 8, 6, 12]
	for i in GrowZelt.GROESSEN.size():
		var g: Array = GrowZelt.GROESSEN[i]
		var k := ProgKammer.new()
		add_child(k)
		k.baue(74, 52)
		k.transparent_bg = true
		for x in k.get_children(): if x is WorldEnvironment: x.environment.background_mode = Environment.BG_CLEAR_COLOR
		var s := ProgSim.new()
		k.stelle_hinein(s)
		s.fest = true
		s.zelt = {"art": g[4], "b": g[1], "t": g[2], "h": g[3]}
		s.zahl = zahl[i]
		s.starte(load("res://addons/grow_framework/sorten/white_widow.tres"), "erde", 11.0, 4711 + i)
		k.stelle_zelt(s.zelt, 11.0, s.plaetze.map(func(x): return x.ort))
		while s.tag < 58.0: s.stunde()
		for n in s.zahl: s.zeichne(false)
		k.zeige("zelt")
		k.licht(900.0)
		k.zelt.leuchte(1.0)
		k.blick_zelt(s.lampe_hoch, 0.42)
		# Alle Zelte im selben Maßstab, damit man den Unterschied sieht. Die Räume sind zu groß dafür.
		var gross: float = 2.65 if g[4] == "zelt" else (3.1 if g[1] < 3.5 else 3.7)
		var weit := gross * 0.5 / tan(deg_to_rad(k.kamera.fov * 0.5))
		var mitte := Vector3(0, gross * 0.5 - 0.36, 0)
		k.kamera.position = mitte + Vector3(0, sin(0.24), cos(0.24)) * weit
		k.kamera.look_at(mitte)
		k.zelt.sieh_von(k.kamera.global_position)
		RenderingServer.render_loop_enabled = true
		for n in 4: await RenderingServer.frame_post_draw
		RenderingServer.render_loop_enabled = false
		var im := k.get_texture().get_image()
		im.resize(im.get_width() * 2, im.get_height() * 2, Image.INTERPOLATE_NEAREST)
		im.save_png("res://addons/grow_programm/zelte/%d.png" % i)
		k.free()
	RenderingServer.render_loop_enabled = true
	get_tree().quit()
