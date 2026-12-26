class_name FilmKammer
extends SubViewport
# Eine Seite des Bildes: Zelt, Lampe, Kamera und die Pflanze darin.

const LAMPE_H := 1.42
var versuch: FilmPflanze
var kamera := Camera3D.new()
var _teller := Node3D.new()
var _strahler := SpotLight3D.new()
var _dioden: StandardMaterial3D
var _kegel: ShaderMaterial
var _rueck: OmniLight3D

func baue(breite: int, hoehe: int) -> void:
	size = Vector2i(breite, hoehe)
	own_world_3d = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	positional_shadow_atlas_size = 2048
	var um := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.03, 0.035, 0.03)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.62, 0.68, 0.74)
	e.ambient_light_energy = 0.62
	um.environment = e
	add_child(um)
	add_child(kamera)
	kamera.fov = 26.0
	kamera.current = true
	# Zelt: Rückwand, Seiten, Boden. Die Folie hat Falten, damit das Licht etwas zu tun hat.
	var folie := _stoff(Color(0.235, 0.27, 0.275))
	var dunkel := _stoff(Color(0.10, 0.11, 0.11))
	for i in 9:
		var x := (i - 4) * 0.125
		_kiste(Vector3(0.121, 2.6, 0.02), Vector3(x, 1.3, -0.5 - 0.012 * (i % 2)), folie)
	for s in [-1.0, 1.0]:
		for i in 6: _kiste(Vector3(0.02, 2.6, 0.17), Vector3(s * (0.57 + 0.01 * (i % 2)), 1.3, -0.42 + i * 0.175), folie)
		_kiste(Vector3(0.026, 2.6, 0.026), Vector3(s * 0.54, 1.3, -0.46), dunkel)
	_kiste(Vector3(1.2, 0.03, 1.3), Vector3(0, -0.015, 0.05), _stoff(Color(0.20, 0.21, 0.21)))
	_kiste(Vector3(0.46, 0.025, 0.46), Vector3(0, 0.012, 0), dunkel)
	_kiste(Vector3(1.1, 0.026, 0.026), Vector3(0, 1.95, -0.05), dunkel)
	# Lampe: ein Rahmen mit vier Leisten.
	_dioden = StandardMaterial3D.new()
	_dioden.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in 4:
		var x := (i - 1.5) * 0.19
		_kiste(Vector3(0.055, 0.03, 0.62), Vector3(x, LAMPE_H + 0.03, 0), _stoff(Color(0.22, 0.23, 0.24)))
		_kiste(Vector3(0.036, 0.014, 0.6), Vector3(x, LAMPE_H + 0.008, 0), _dioden)
	for z in [-0.2, 0.2]: _kiste(Vector3(0.68, 0.03, 0.04), Vector3(0, LAMPE_H + 0.06, z), _stoff(Color(0.16, 0.17, 0.18)))
	for s in [-1.0, 1.0]: _kiste(Vector3(0.006, 0.5, 0.006), Vector3(s * 0.26, LAMPE_H + 0.3, 0), dunkel)
	_strahler.position = Vector3(0, LAMPE_H + 0.02, 0.10)
	_strahler.rotation_degrees.x = -90
	_strahler.spot_range = 3.2
	_strahler.spot_angle = 74
	_strahler.spot_attenuation = 0.6
	_strahler.spot_angle_attenuation = 0.5
	_strahler.light_color = Color(1.0, 0.96, 0.88)
	_strahler.shadow_enabled = true
	_strahler.shadow_bias = 0.02
	add_child(_strahler)
	_rueck = OmniLight3D.new()
	_rueck.position = Vector3(0.35, 1.0, 1.5)
	_rueck.omni_range = 3.4
	_rueck.light_color = Color(0.93, 0.97, 1.0)
	add_child(_rueck)
	_kegel = ShaderMaterial.new()
	_kegel.shader = load("res://addons/grow_film/kegel.gdshader")
	for i in 3:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var z := -0.25 + i * 0.22
		var p := [Vector3(-0.36, LAMPE_H, z), Vector3(0.36, LAMPE_H, z), Vector3(0.56, 0.02, z), Vector3(-0.56, 0.02, z)]
		var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_uv(uv[k]); st.add_vertex(p[k])
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = _kegel
		add_child(mi)
	add_child(_teller)

func _stoff(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return m

func _kiste(g: Vector3, o: Vector3, m: Material) -> void:
	var b := BoxMesh.new()
	b.size = g
	var mi := MeshInstance3D.new()
	mi.mesh = b
	mi.material_override = m
	mi.position = o
	add_child(mi)

func setze(f: FilmPflanze) -> void:
	if versuch: versuch.free()
	versuch = f
	_teller.add_child(f)

func licht(ppfd: float) -> void:
	# Fürs Auge gestaucht, sonst wäre die helle Seite nur noch weiß.
	var k := pow(ppfd / 900.0, 0.75)
	_strahler.light_energy = 3.1 * k
	_rueck.light_energy = 1.25 * k
	_kegel.set_shader_parameter("kraft", 0.075 * k)
	var h := clampf(0.62 + 0.38 * k, 0.0, 1.0)
	_dioden.albedo_color = Color(h, h * 0.97, h * 0.9)

func drehe(w: float) -> void: _teller.rotation.y = w

# gross: Höhe der größeren Pflanze, danach richtet sich der Abstand.
# nah 1: Nahaufnahme der obersten Blüte. Dann zählt die eigene Höhe.
func blick(gross: float, nah := 0.0, eigene := 0.0) -> void:
	var topf := 0.24
	var spitze := topf + gross
	# Bild von knapp unter dem Boden bis über die Spitze, oben bleibt Platz für die Schrift.
	var unten := lerpf(0.02, -0.10, clampf(gross / 0.6, 0.0, 1.0))
	var hoch := maxf((spitze - unten) / 0.60, 0.92)
	var weit := hoch * 0.5 / tan(deg_to_rad(kamera.fov * 0.5))
	var mitte := unten + hoch * 0.5
	var ort := Vector3(0, mitte + 0.14, weit)
	var ziel := Vector3(0, mitte, 0)
	if nah > 0.0:
		var k := topf + eigene - 0.05
		ort = ort.lerp(Vector3(0, k + 0.03, 1.3), nah)
		ziel = ziel.lerp(Vector3(0, k, 0), nah)
	kamera.position = ort
	kamera.look_at(ziel)
