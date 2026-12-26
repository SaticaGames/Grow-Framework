extends Node3D
# Zeichnet die Pflanze in jedem Lebensabschnitt und mit jedem Mangelbild,
# damit man sich ansehen kann, ob sie botanisch stimmt.

var bilder: Array = []

func _ready() -> void:
	GrowPflanze.zeitmassstab = 7.0
	GrowPflanze.bonus = {"schimmel": 0.0, "plage": 0.0}
	DirAccess.make_dir_recursive_absolute("/tmp/s")
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	var licht := DirectionalLight3D.new()
	licht.rotation_degrees = Vector3(-42, 35, 0)
	licht.light_energy = 1.25
	add_child(licht)
	var umgebung := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.62, 0.68, 0.74)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.5, 0.55, 0.62)
	e.ambient_light_energy = 0.55
	umgebung.environment = e
	add_child(umgebung)
	await get_tree().process_frame
	await _reihe(cam)
	get_tree().quit()

func _raum() -> GrowRaum:
	var r := GrowRaum.new()
	r.groesse = Vector3(1.0, 2.2, 1.0)
	var l := GrowLampe.new()
	l.ppf = 400.0; l.watt = 400; l.waerme = 7.0
	r.lampe = l; r.lampen_zahl = 4; r.lampen_abstand = 70.0
	r.abluft = 3; r.entfeuchter = 1; r.lichtstunden = 18.0
	r.aussen_temp = 20.0; r.aussen_feuchte = 48.0
	add_child(r)
	# Lampe auf 800 µmol am Pflanzplatz einstellen, sonst verbrennt sie.
	for i in 40:
		var ist: float = r.ppfd(0.0, 0.0)
		if absf(ist - 800.0) < 10.0: break
		l.ppf *= clampf(800.0 / maxf(ist, 1.0), 0.3, 3.0)
	l.watt = int(l.ppf / 2.6)
	l.waerme = l.watt / 55.0
	for i in 20:
		for h in 24: r._schritt(60.0)
		if absf(r.kronen_temp() - 26.0) < 0.5 and absf(r.feuchte - 50.0) < 3.0: break
		r.aussen_temp += (26.0 - r.kronen_temp()) * 0.9
		r.aussen_feuchte = clampf(r.aussen_feuchte + (50.0 - r.feuchte) * 0.9, 20.0, 95.0)
	return r

func _pflanze(r: GrowRaum) -> GrowPflanze:
	var p := GrowPflanze.new()
	p.sorte = load("res://addons/grow_framework/sorten/white_widow.tres")
	p.realismus = GrowPflanze.Realismus.BOTANISCH
	p.topf_liter = 11.0
	p.standflaeche = 0.25; p.feminisiert = true; p.saat = 77
	r.add_child(p)
	return p

func _wachse(p: GrowPflanze, tage: float, bluehen := false) -> void:
	var r := p.raum()
	if bluehen: r.lichtstunden = 12.0
	var z := get_node("/root/GrowZeit")
	for i in int(tage * 24.0):
		r.temp = 24.0; r.feuchte = 55.0
		z.springe(60.0)
		if i % 6 == 0 and p.boden.feuchte() < 0.45: p.giesse(118.0 - p.wasser, 6.3, 1.6 if p.bluete > 0.0 else 1.2)

func _knipse(cam: Camera3D, p: GrowPflanze, name: String, nah := false) -> void:
	p.zeichne()
	var h: float = p.bau.hoehe
	var mitte := 0.24 + h * 0.5
	var weit: float = maxf(h * 0.75, 0.10) + 0.02
	if nah: mitte = 0.24 + h * 0.86; weit = 0.16
	cam.position = Vector3(weit * 1.1, mitte + weit * 0.75, weit * 2.0)
	cam.look_at(Vector3(0, mitte, 0))
	cam.fov = 48
	await RenderingServer.frame_post_draw
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var bild := get_viewport().get_texture().get_image()
	bild.save_png("/tmp/s/%s.png" % name)
	var dreiecke := 0
	for kind in p.get_children():
		for mi in kind.get_children():
			if mi is MeshInstance3D and mi.mesh: 
				for su in mi.mesh.get_surface_count(): dreiecke += mi.mesh.surface_get_array_len(su) / 3
	print("%-18s Höhe %.2f m, Knoten %d, Laub %.3f m², Knospen %.1f g, Dreiecke %d" % [name, p.bau.hoehe, p.bau.knoten_zahl(), p.bau.blattflaeche(), p.bau.knospen_masse(), dreiecke])

func _reihe(cam: Camera3D) -> void:
	# 1. Lebensabschnitte
	var r := _raum()
	var p := _pflanze(r)
	for schritt in [[3.0, "1_keimling"], [11.0, "2_jung"], [14.0, "3_wachstum"]]:
		_wachse(p, float(schritt[0]))
		await _knipse(cam, p, String(schritt[1]))
	p.toppe(0)
	_wachse(p, 10.0)
	await _knipse(cam, p, "4_getoppt")
	_wachse(p, 12.0, true)
	await _knipse(cam, p, "5_vorbluete")
	_wachse(p, 21.0)
	await _knipse(cam, p, "6_bluete")
	await _knipse(cam, p, "6_nah", true)
	_wachse(p, 24.0)
	await _knipse(cam, p, "7_erntereif")
	await _knipse(cam, p, "7_nah", true)
	r.free()
	# 2. Mangelbilder: jedes einzeln erzwungen
	for fall in [["n", "8_stickstoff"], ["fe", "9_eisen"], ["mg", "10_magnesium"], ["k", "11_kalium"]]:
		var r2 := _raum()
		var p2 := _pflanze(r2)
		_wachse(p2, 26.0)
		# Den Boden gezielt leer räumen, damit genau dieser Mangel auftritt.
		for i in int(16.0 * 24.0):
			get_node("/root/GrowZeit").springe(60.0)
			if i % 6 == 0 and p2.boden.feuchte() < 0.45: p2.giesse(118.0 - p2.wasser, 6.3, 1.2)
			p2.boden.naehr[fall[0]] = 0.0
		await _knipse(cam, p2, String(fall[1]))
		var zahl := {}
		for b in p2.blatt_bericht(): zahl[b.zeichen] = int(zahl.get(b.zeichen, 0)) + 1
		print("     Blattzeichen: ", zahl)
		r2.free()
