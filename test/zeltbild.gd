extends Node
# Bilder der Zelte: -- breite tiefe hoehe art zahl tag topf ansicht dreh form
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var k := ProgKammer.new()
	add_child(k)
	k.baue(int(a[9]) if a.size() > 9 else 360, int(a[10]) if a.size() > 10 else 420)
	RenderingServer.render_loop_enabled = false
	GrowBild.ruhig = true; GrowBild.fein = true
	var s := ProgSim.new()
	k.stelle_hinein(s)
	s.fest = true
	s.zelt = {"art": a[3], "b": float(a[0]), "t": float(a[1]), "h": float(a[2])}
	s.zahl = int(a[4])
	s.starte(load("res://addons/grow_framework/sorten/white_widow.tres"), "erde", float(a[6]), 4711)
	k.stelle_zelt(s.zelt, float(a[6]), s.plaetze.map(func(x): return x.ort))
	GrowBild.netz_malen = false
	if a.size() > 11 and a[11] == "netz":
		s.jede(func():
			s.pflanze.baue_auf() if s.pflanze.bau == null else null
			s.pflanze.spanne_netz(0.22, 0.08))
		k.zelt.netz(GrowZelt.topf_hoch(float(a[6])) + 0.22, 0.08)
	while s.tag < float(a[5]): s.stunde()
	if s.zahl > 4: s.jede(func(): s.pflanze.grob = true)
	for i in s.zahl: s.zeichne(false)
	k.zeige(a[7])
	k.licht(s.licht)
	k.zelt.leuchte(1.0)
	k.blick_zelt(s.lampe_hoch, deg_to_rad(float(a[8])))
	k.markiere(s.plaetze[0].ort, s.zahl > 1)
	RenderingServer.render_loop_enabled = true
	for i in 4: await RenderingServer.frame_post_draw
	var tri := RenderingServer.viewport_get_render_info(k.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
	var im := k.get_texture().get_image()
	im.resize(im.get_width() * 2, im.get_height() * 2, Image.INTERPOLATE_NEAREST)
	im.save_png("/tmp/m/z.png")
	print("Dreiecke %d, höchste %.2f, Lampe %.2f" % [tri, s.hoechste(), s.lampe_hoch])
	get_tree().quit()
