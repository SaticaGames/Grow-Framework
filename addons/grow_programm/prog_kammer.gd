class_name ProgKammer
extends FilmKammer
# Das Zelt im Programm: breiter als im Film, und die Lampe wandert mit der Pflanze nach oben.

var _lampe := Node3D.new()
var _hoch := 0.6

func baue(breite: int, hoehe: int) -> void:
	size = Vector2i(breite, hoehe)
	own_world_3d = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	positional_shadow_atlas_size = 1024
	msaa_3d = Viewport.MSAA_4X
	var um := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.13, 0.15, 0.15)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.70, 0.76, 0.78)
	e.ambient_light_energy = 0.75
	um.environment = e
	add_child(um)
	add_child(kamera)
	kamera.fov = 26.0
	kamera.current = true
	var folie := _stoff(Color(0.25, 0.29, 0.29))
	for i in 41: _kiste(Vector3(0.121, 5.0, 0.02), Vector3((i - 20) * 0.125, 2.4, -0.75 - 0.014 * (i % 2)), folie)
	_kiste(Vector3(5.0, 0.03, 2.6), Vector3(0, -0.015, 0.3), _stoff(Color(0.17, 0.19, 0.18)))
	_kiste(Vector3(0.50, 0.025, 0.50), Vector3(0, 0.012, 0), _stoff(Color(0.09, 0.10, 0.10)))
	_dioden = StandardMaterial3D.new()
	_dioden.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	add_child(_lampe)
	for i in 5:
		var x := (i - 2) * 0.22
		_an_lampe(Vector3(0.055, 0.03, 0.8), Vector3(x, 0.03, 0), _stoff(Color(0.30, 0.32, 0.33)))
		_an_lampe(Vector3(0.036, 0.014, 0.78), Vector3(x, 0.008, 0), _dioden)
	for z in [-0.28, 0.28]: _an_lampe(Vector3(1.0, 0.03, 0.04), Vector3(0, 0.06, z), _stoff(Color(0.2, 0.21, 0.22)))
	for s in [-1.0, 1.0]: _an_lampe(Vector3(0.006, 3.0, 0.006), Vector3(s * 0.4, 1.55, -0.25), _stoff(Color(0.12, 0.12, 0.12)))
	_strahler.rotation_degrees.x = -90
	_strahler.position = Vector3(0, 0.3, 0.12)
	_strahler.spot_range = 4.5
	_strahler.spot_angle = 62
	_strahler.spot_attenuation = 0.5
	_strahler.spot_angle_attenuation = 0.5
	_strahler.light_color = Color(1.0, 0.97, 0.90)
	_strahler.shadow_enabled = true
	_strahler.shadow_bias = 0.02
	_lampe.add_child(_strahler)
	_rueck = OmniLight3D.new()
	_rueck.omni_range = 5.0
	_rueck.light_color = Color(0.95, 0.98, 1.0)
	add_child(_rueck)
	_kegel = ShaderMaterial.new()
	_kegel.shader = load("res://addons/grow_film/kegel.gdshader")
	add_child(_teller)

func _an_lampe(g: Vector3, o: Vector3, m: Material) -> void:
	var b := BoxMesh.new()
	b.size = g
	var mi := MeshInstance3D.new()
	mi.mesh = b
	mi.material_override = m
	mi.position = o
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lampe.add_child(mi)

func stelle_hinein(n: Node3D) -> void: _teller.add_child(n)

# Wie weit die Pflanze zur Seite reicht, vom Topf aus. Runtergebundene Triebe ragen weit hinaus.
func reicht() -> float:
	var r := 0.0
	for n in _teller.find_children("*", "GeometryInstance3D", true, false):
		if not n.is_visible_in_tree(): continue
		var b: AABB = _teller.global_transform.affine_inverse() * n.global_transform * n.get_aabb()
		r = maxf(r, maxf(maxf(absf(b.position.x), absf(b.end.x)), maxf(absf(b.position.z), absf(b.end.z))))
	return r

# Die Pflanze füllt das Bild, die Lampe hängt gerade noch oben im Rand.
func blick(gross: float, _nah := 0.0, _eigene := 0.0) -> void:
	var spitze := 0.26 + gross
	_hoch = spitze + 0.22
	_lampe.position.y = _hoch
	var unten := -0.06
	var hoch := maxf((_hoch - 0.12 - unten), 0.75)
	var breit := maxf(0.55 + gross * 0.75, reicht() * 2.1)
	var tan_v := tan(deg_to_rad(kamera.fov * 0.5))
	var seite := float(size.x) / maxf(size.y, 1.0)
	var weit := maxf(hoch * 0.5 / tan_v, breit * 0.5 / (tan_v * seite))
	var mitte := unten + hoch * 0.5
	# Etwas von oben: Blätter liegen fast waagerecht, von der Seite sähe man nur ihre Kante.
	var w := deg_to_rad(24.0)
	kamera.position = Vector3(0, mitte + sin(w) * weit, cos(w) * weit)
	kamera.look_at(Vector3(0, mitte, 0))
	_rueck.position = Vector3(0.5, mitte + 0.3, 1.6)
