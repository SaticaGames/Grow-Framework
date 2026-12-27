class_name FilmHasch
extends FilmBasis
# Vorlage "Wie Hasch entsteht": Blüte, Harzdrüse, Sieb, Presse, Platte.
# Erklärt das Prinzip. Bewusst ohne Siebgrößen, Temperaturen und Zeiten: Das ist Wissen
# über die Pflanze und keine Anleitung.

const HOCH := 1920.0
const QUELLE := "Punja u.a. 2023, Journal of Cannabis Research"
const HONIG := Color(0.80, 0.57, 0.22)
const MILCH := Color(0.74, 0.70, 0.57)
const BERNSTEIN := Color(0.68, 0.36, 0.11)
const BRAUN := Color(0.33, 0.205, 0.105)

@export var name_im_bild := "SATICA"
## 1.0 sind etwa 21 Sekunden. Größer heißt langsamer
@export_range(0.8, 2.0, 0.05) var dehnung := 1.0
@export_range(1, 4) var pixel := 2
@export var saat := 7
## Farbe der fertigen Platte außen
@export var platte_aussen := BRAUN
## Farbe innen, am Bruch
@export var platte_innen := Color(0.60, 0.40, 0.19)

var _vp := SubViewport.new()
var _kam := Camera3D.new()
var _mat: ShaderMaterial
var _sz := {}
var _rng := RandomNumberGenerator.new()
# Harzdrüsen auf dem Blatt
var _dr: Array[Dictionary] = []
var _dr_kopf: MultiMesh
var _kopf_stoff: StandardMaterial3D
var _huelle: StandardMaterial3D
var _held: Dictionary
var _held_kopf: Node3D
var _feld: Node3D
# Sieb
var _korn: Array[Dictionary] = []
var _korn_mm: MultiMesh
var _rest: Array[Dictionary] = []
var _sieb: Node3D
# Presse
var _pk: Array[Dictionary] = []
var _pk_mm: MultiMesh
var _stempel: Node3D
var _kuchen: MeshInstance3D
var _ende: Node3D
var _bud: Node3D

func _ready() -> void:
	_rng.seed = saat
	GrowZeit.laeuft = false
	T = {"haken": 0.0, "feld": 3.1, "held": 6.0, "loesen": 8.9, "sieb": 11.0, "presse": 14.9, "platte": 18.3}
	gesamt = 21.6
	for k in T: T[k] *= dehnung
	gesamt *= dehnung
	_fenster_auf()
	for n in ["bud", "feld", "sieb", "presse", "platte"]:
		var g := Node3D.new()
		_vp.add_child(g)
		_sz[n] = g
	_baue_bud(_sz.bud)
	_baue_feld(_sz.feld)
	_baue_sieb(_sz.sieb)
	_baue_presse(_sz.presse)
	_baue_ende(_sz.platte)
	_fenster_zu()
	_texte()
	_regie()

func _fenster_auf() -> void:
	_vp.size = Vector2i(int(B / pixel), int(HOCH / pixel))
	_vp.own_world_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	_licht()

func _fenster_zu() -> void:
	var tr := TextureRect.new()
	tr.texture = _vp.get_texture()
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.size = Vector2(B, HOCH)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://addons/grow_film/raster.gdshader")
	tr.material = _mat
	add_child(tr)
	_malschicht()

# --- Bauteile -------------------------------------------------------------------
func _licht() -> void:
	var um := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.05, 0.075, 0.075)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.60, 0.72, 0.78)
	e.ambient_light_energy = 0.5
	um.environment = e
	_vp.add_child(um)
	var s := DirectionalLight3D.new()
	s.rotation_degrees = Vector3(-48, 32, 0)
	s.light_color = Color(1.0, 0.95, 0.84)
	s.light_energy = 1.05
	s.shadow_enabled = true
	s.directional_shadow_max_distance = 14.0
	_vp.add_child(s)
	var g := DirectionalLight3D.new()
	g.rotation_degrees = Vector3(-12, -145, 0)
	g.light_color = Color(0.55, 0.85, 0.95)
	g.light_energy = 0.55
	_vp.add_child(g)
	_kam.fov = 32.0
	_kam.far = 60.0
	_vp.add_child(_kam)
	_kam.current = true
	# Hintergrund mit weichem Schein, hängt an der Kamera.
	var gr := Gradient.new()
	gr.set_color(0, Color(0.20, 0.31, 0.31))
	gr.set_color(1, Color(0.045, 0.065, 0.062))
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.52)
	gt.fill_to = Vector2(0.5, 1.0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = gt
	var q := QuadMesh.new()
	q.size = Vector2(24, 30)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = m
	mi.position = Vector3(0, 0, -40)
	_kam.add_child(mi)

func _stoff(c: Color, glanz := 0.0, vertexfarbe := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0 - glanz * 0.75
	m.metallic_specular = 0.5 * glanz
	if glanz <= 0.0: m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.vertex_color_use_as_albedo = vertexfarbe
	m.vertex_color_is_srgb = vertexfarbe
	return m

func _netz(g: Node3D, mesh: Mesh, m: Material, o := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = o
	g.add_child(mi)
	return mi

func _kugel(r: float, seg := 12) -> SphereMesh:
	var k := SphereMesh.new()
	k.radius = r; k.height = r * 2.0
	k.radial_segments = seg; k.rings = seg / 2
	return k

func _rolle(oben: float, unten: float, h: float, seg := 8) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = oben; c.bottom_radius = unten; c.height = h
	c.radial_segments = seg; c.rings = 1
	return c

func _kasten(v: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = v
	return b

func _viele(g: Node3D, mesh: Mesh, m: Material, n: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = n
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-6, -6, -6), Vector3(12, 12, 12))
	g.add_child(mi)
	return mm

func _reife_farbe() -> Color:
	# Ein paar klar, die meisten milchig, einige bernstein.
	var x := _rng.randf()
	var c := MILCH if x < 0.62 else (HONIG if x < 0.86 else BERNSTEIN)
	return c.lerp(Color(0.85, 0.83, 0.75), _rng.randf() * 0.15)

static func _aufrecht(n: Vector3) -> Basis:
	var y := n.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))

func _baue_bud(g: Node3D) -> void:
	# Eine Blüte aus Kelchen, die in Knubbeln um den Stiel sitzen, mit Fäden und Harz.
	_bud = Node3D.new()
	g.add_child(_bud)
	var knubbel: Array[Array] = []
	for i in 19:
		var t := float(i) / 18.0
		var w := i * 2.399
		var dick := 0.62 * pow(1.0 - t, 0.55) + 0.05
		knubbel.append([Vector3(sin(w) * dick * 0.52, 0.12 + t * 2.0, cos(w) * dick * 0.52), 0.20 + dick * 0.33])
	var kelche: Array[Transform3D] = []
	var faeden: Array[Transform3D] = []
	var harz: Array[Vector3] = []
	for kb in knubbel:
		var o: Vector3 = kb[0]
		var r: float = kb[1]
		for i in 44:
			var y := 1.0 - 2.0 * (i + 0.5) / 44.0
			if y < -0.75: continue
			var q := sqrt(1.0 - y * y)
			var d := Vector3(cos(i * 2.4) * q, y, sin(i * 2.4) * q)
			var ri := (d + Vector3(0, 0.75, 0)).normalized()
			var ort := o + d * r * Vector3(1, 1.15, 1)
			var gr := _rng.randf_range(0.85, 1.2)
			kelche.append(Transform3D(_aufrecht(ri) * Basis.from_scale(Vector3(0.080, 0.135, 0.080) * gr), ort))
			if _rng.randf() < 0.42:
				var fr := (ri + Vector3(_rng.randf_range(-0.7, 0.7), _rng.randf_range(-0.2, 0.5), _rng.randf_range(-0.7, 0.7))).normalized()
				faeden.append(Transform3D(_aufrecht(fr) * Basis.from_scale(Vector3(1, _rng.randf_range(0.7, 1.3), 1)), ort + ri * 0.10 + fr * 0.09))
			for k in 13:
				var e := (ri * 0.5 + Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1))).normalized()
				harz.append(ort + _aufrecht(ri) * (e * Vector3(0.084, 0.139, 0.084) * gr * 1.06))
	var mk := _viele(_bud, _kugel(1.0, 9), _stoff(Color.WHITE, 0.0, true), kelche.size())
	for i in kelche.size():
		mk.set_instance_transform(i, kelche[i])
		mk.set_instance_color(i, Color(0.20, 0.33, 0.14).lerp(Color(0.41, 0.52, 0.27), _rng.randf()))
	var mf := _viele(_bud, _rolle(0.004, 0.009, 0.20, 5), _stoff(Color.WHITE, 0.0, true), faeden.size())
	for i in faeden.size():
		mf.set_instance_transform(i, faeden[i])
		mf.set_instance_color(i, Color(0.80, 0.42, 0.14).lerp(Color(0.92, 0.62, 0.26), _rng.randf()))
	var mh := _viele(_bud, _kugel(0.0125, 5), _stoff(Color.WHITE, 0.6, true), harz.size())
	for i in harz.size():
		mh.set_instance_transform(i, Transform3D(Basis(), harz[i]))
		mh.set_instance_color(i, _reife_farbe())
	_netz(_bud, _rolle(0.055, 0.075, 2.4, 8), _stoff(Color(0.36, 0.47, 0.22)), Vector3(0, -1.0, 0))
	# Zuckerblätter aus dem Framework.
	GrowBild._st = {}
	var bl := GrowBild._m("fieder")
	for i in 12:
		var w := i * 2.399 + 0.6
		var h := 0.10 + i * 0.135
		var weg := 0.42 * pow(1.0 - i / 14.0, 0.5)
		GrowBild._hand(bl, Vector3(sin(w) * weg, h, cos(w) * weg), Vector3(sin(w), 0, cos(w)), 0.35, 0.78 - i * 0.045, 5 if i < 5 else 3, Color.WHITE)
	GrowBild._fertig(_bud)

func _baue_feld(g: Node3D) -> void:
	_feld = Node3D.new()
	g.add_child(_feld)
	# Die Blatthaut: eine gewölbte Fläche aus Zellen.
	const R := 2.2
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var laut := FastNoiseLite.new()
	laut.frequency = 1.6
	var ringe := 46
	var teile := 92
	for i in ringe:
		for j in teile:
			var p := []
			for q in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]:
				var th: float = float(q[0]) / ringe * PI * 0.62
				var ph: float = float(q[1] % teile) / teile * TAU
				var d := Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph))
				p.append(d * (R + 0.05 * laut.get_noise_3dv(d * 3.0)))
			var f := Color(0.17, 0.32, 0.13).lerp(Color(0.26, 0.43, 0.18), _rng.randf())
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_color(f)
				st.add_vertex(p[k] + Vector3(0, -R, 0))
	st.generate_normals()
	var hm := _stoff(Color.WHITE, 0.0, true)
	hm.cull_mode = BaseMaterial3D.CULL_DISABLED
	_netz(_feld, st.commit(), hm)
	# Drüsen gleichmäßig verteilt. 1 Einheit sind hier 500 Mikrometer.
	var alle: Array[Vector3] = []
	var n := 620
	for i in n:
		var y := 1.0 - 2.0 * (i + 0.5) / n
		if y < 0.05: continue
		var r := sqrt(1.0 - y * y)
		var d := Vector3(cos(i * 2.39996) * r, y, sin(i * 2.39996) * r)
		d = (d + Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1)) * 0.028).normalized()
		if d.z < -0.45 or d.angle_to(Vector3(0, 1, 0.16)) < 0.13: continue
		alle.append(d)
	var stiele := _viele(_feld, _rolle(0.026, 0.05, 1.0, 7), _stoff(Color.WHITE, 0.0, true), alle.size())
	_kopf_stoff = _stoff(Color.WHITE, 0.9, true)
	_dr_kopf = _viele(_feld, _kugel(1.0, 12), _kopf_stoff, alle.size())
	for i in alle.size():
		var d := alle[i]
		var fuss := d * R + Vector3(0, -R, 0)
		var l := _rng.randf_range(0.20, 0.40)
		var ri := (d + Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1)) * 0.10).normalized()
		stiele.set_instance_transform(i, Transform3D(_aufrecht(ri) * Basis.from_scale(Vector3(1, l + 0.03, 1)), fuss + ri * l * 0.5))
		stiele.set_instance_color(i, Color(0.47, 0.57, 0.30))
		var kopf := {"o": fuss + ri * (l + 0.055), "ri": ri, "r": _rng.randf_range(0.052, 0.095), "ab": _rng.randf(), "v": ri * _rng.randf_range(0.35, 0.9) + Vector3(_rng.randf_range(-0.3, 0.3), 0.25, _rng.randf_range(0.0, 0.5))}
		_dr.append(kopf)
		_dr_kopf.set_instance_color(i, _reife_farbe())
	# Die eine in der Mitte, in die man hineinsieht.
	var hd := Vector3(0, 1, 0.16).normalized()
	var hf := hd * R + Vector3(0, -R, 0)
	_netz(_feld, _rolle(0.040, 0.075, 0.50, 12), _stoff(Color(0.47, 0.57, 0.30)), hf + Vector3(0, 0.22, 0))
	_held = {"o": hf + Vector3(0, 0.60, 0)}
	_held_kopf = Node3D.new()
	_held_kopf.position = _held.o
	_feld.add_child(_held_kopf)
	var huelle := _stoff(Color(1.0, 0.90, 0.66, 0.30), 1.0)
	huelle.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	huelle.rim_enabled = true
	_huelle = huelle
	huelle.rim = 0.9
	_netz(_held_kopf, _kugel(0.165, 22), huelle)
	# Unten die Scheibe aus Drüsenzellen, darüber das Harz.
	for i in 13:
		var a := TAU * i / 12.0
		var q := Vector3.ZERO if i == 12 else Vector3(cos(a), 0, sin(a)) * 0.082
		var z := _netz(_held_kopf, _kugel(0.027, 8), _stoff(Color(0.42, 0.62, 0.26)), q + Vector3(0, -0.088, 0))
		z.scale.y = 1.35
	for i in 70:
		var q := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1)).normalized() * 0.118 * pow(_rng.randf(), 0.45) + Vector3(0, 0.012, 0)
		q.y = maxf(q.y, -0.045)
		var m := _stoff(HONIG.lerp(BERNSTEIN, _rng.randf() * 0.6), 0.9)
		m.emission_enabled = true
		m.emission = Color(0.75, 0.42, 0.10)
		m.emission_energy_multiplier = 0.35
		_netz(_held_kopf, _kugel(_rng.randf_range(0.018, 0.036), 8), m, q)

func _baue_sieb(g: Node3D) -> void:
	_sieb = Node3D.new()
	g.add_child(_sieb)
	var draht := _stoff(Color(0.70, 0.75, 0.76), 0.8)
	var rahmen := _stoff(Color(0.42, 0.29, 0.17))
	var weite := 0.142
	for i in 11: _netz(_sieb, _kasten(Vector3(0.016, 0.016, 1.42)), draht, Vector3((i - 5) * weite, 0.012, 0))
	for i in 11: _netz(_sieb, _kasten(Vector3(1.42, 0.016, 0.016)), draht, Vector3(0, 0.0, (i - 5) * weite))
	for s in [-1.0, 1.0]:
		_netz(_sieb, _kasten(Vector3(0.07, 0.20, 1.60)), rahmen, Vector3(s * 0.765, 0.05, 0))
		_netz(_sieb, _kasten(Vector3(1.46, 0.20, 0.07)), rahmen, Vector3(0, 0.05 if s < 0 else -0.02, s * 0.765))
	_netz(g, _rolle(0.80, 0.74, 0.06, 28), _stoff(Color(0.22, 0.27, 0.28), 0.4), Vector3(0, -1.28, 0))
	var n := 760
	_korn_mm = _viele(g, _kugel(0.044, 8), _stoff(Color.WHITE, 0.8, true), n)
	for i in n:
		var r := 0.60 * sqrt(_rng.randf())
		var a := _rng.randf() * TAU
		var voll := float(i) / n
		_korn.append({"t": voll * 2.75 + _rng.randf() * 0.15 - 0.9, "loch": Vector2((_rng.randi_range(-5, 4) + 0.5) * weite, (_rng.randi_range(-5, 4) + 0.5) * weite), "warte": _rng.randf_range(0.05, 0.4), "ziel": Vector3(cos(a) * r, -1.21 + 0.46 * voll * pow(maxf(1.0 - r / 0.64, 0.0), 0.9), sin(a) * r), "ph": _rng.randf() * TAU, "g": _rng.randf_range(0.8, 1.2)})
		_korn_mm.set_instance_color(i, _reife_farbe())
	# Pflanzenreste: zu groß fürs Sieb.
	for i in 70:
		GrowBild._st = {}
		var bl := GrowBild._m("fieder" if i % 5 > 0 else "fieder_welk")
		var gl := _rng.randf_range(0.24, 0.42)
		GrowBild._hand(bl, Vector3(-gl * 0.4, 0, 0), Vector3(1, 0, 0), _rng.randf_range(-0.1, 0.35), gl, [1, 3, 3, 5][i % 4], Color.WHITE)
		var mi := Node3D.new()
		g.add_child(mi)
		GrowBild._fertig(mi)
		_rest.append({"n": mi, "o": Vector3(_rng.randf_range(-0.56, 0.56), 0.06 + _rng.randf() * 0.12, _rng.randf_range(-0.56, 0.56)), "w": Vector3(_rng.randf_range(-0.4, 0.4), _rng.randf() * TAU, _rng.randf_range(-0.4, 0.4)), "ph": _rng.randf() * TAU, "t": _rng.randf_range(-0.7, 0.7)})

func _baue_presse(g: Node3D) -> void:
	var stahl := _stoff(Color(0.40, 0.45, 0.47), 0.7)
	var dunkel := _stoff(Color(0.17, 0.20, 0.21), 0.4)
	_netz(g, _kasten(Vector3(1.52, 0.20, 1.10)), stahl, Vector3(0, -0.10, 0))
	_netz(g, _kasten(Vector3(1.64, 0.16, 1.22)), dunkel, Vector3(0, -0.28, 0))
	_stempel = Node3D.new()
	g.add_child(_stempel)
	_netz(_stempel, _kasten(Vector3(1.40, 0.20, 0.98)), stahl, Vector3(0, 0.10, 0))
	_netz(_stempel, _kasten(Vector3(0.62, 0.14, 0.62)), dunkel, Vector3(0, 0.27, 0))
	_netz(_stempel, _rolle(0.15, 0.15, 3.0, 14), stahl, Vector3(0, 1.8, 0))
	for x in 14: for y in 7: for z in 9:
		_pk.append({"o": Vector3((x - 6.5) * 0.083, 0.045 + y * 0.075, (z - 4) * 0.083) + Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.3, 0.3), _rng.randf_range(-1, 1)) * 0.024, "c": _reife_farbe(), "g": _rng.randf_range(0.85, 1.15)})
	_pk_mm = _viele(g, _kugel(0.048, 9), _stoff(Color.WHITE, 0.85, true), _pk.size())
	_kuchen = _netz(g, _platte(Vector3(1.22, 1.0, 0.80), 0.010, false), _stoff(Color.WHITE, 0.35, true))

# Ein Block mit unruhiger Oberfläche. bruch: die rechte Seite ist abgebrochen und zeigt das Innere.
func _platte(g: Vector3, rau: float, bruch: bool) -> ArrayMesh:
	var laut := FastNoiseLite.new()
	laut.seed = saat + (3 if bruch else 0)
	laut.frequency = 3.2
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for achse in 3:
		for s in [-1.0, 1.0]:
			var u := (achse + 1) % 3
			var v := (achse + 2) % 3
			var nu := maxi(3, int(g[u] / 0.035))
			var nv := maxi(3, int(g[v] / 0.035))
			for i in nu: for j in nv:
				var p := []
				var mitte := Vector3.ZERO
				for q in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
					var e := Vector3.ZERO
					e[achse] = s
					e[u] = float(q[0]) / nu * 2.0 - 1.0
					e[v] = float(q[1]) / nv * 2.0 - 1.0
					# Kanten leicht rund, dann unruhig.
					var rund := 1.0 - 0.055 * pow(absf(e.x * e.y), 6.0) - 0.055 * pow(absf(e.z * e.y), 6.0) - 0.05 * pow(absf(e.x * e.z), 6.0)
					var x := e * rund * g * 0.5
					x += e.normalized() * laut.get_noise_3dv(x * 2.4) * rau * 2.0
					if bruch and e.x > 0.0: x.x += pow(e.x, 5.0) * (laut.get_noise_2d(x.y * 9.0, x.z * 5.0) * 0.07 + laut.get_noise_2d(x.y * 14.0 + 40.0, x.z * 9.0) * 0.035)
					p.append(x)
					mitte += x * 0.25
				var innen: bool = bruch and achse == 0 and s > 0.0
				var f := (platte_innen if innen else platte_aussen) * (0.90 + 0.22 * laut.get_noise_3dv(mitte * 7.0) + _rng.randf_range(-0.07, 0.07) * (2.0 if innen else 1.0))
				f.a = 1.0
				for k in ([0, 2, 1, 0, 3, 2] if s > 0.0 else [0, 1, 2, 0, 2, 3]):
					st.set_color(f)
					st.add_vertex(p[k])
	st.generate_normals()
	return st.commit()

func _baue_ende(g: Node3D) -> void:
	_ende = Node3D.new()
	g.add_child(_ende)
	var m := _stoff(Color.WHITE, 0.45, true)
	var a := _netz(_ende, _platte(Vector3(0.86, 0.22, 0.86), 0.012, true), m, Vector3(-0.32, 0.12, 0))
	a.rotation.y = 0.10
	var b := _netz(_ende, _platte(Vector3(0.50, 0.22, 0.84), 0.012, true), m, Vector3(0.56, 0.17, 0.10))
	b.rotation = Vector3(0.0, PI - 0.30, -0.16)
	for i in 26:
		var k := _netz(_ende, _kasten(Vector3.ONE * _rng.randf_range(0.015, 0.05)), _stoff(platte_innen.darkened(_rng.randf() * 0.35)), Vector3(0.20 + _rng.randf_range(-0.12, 0.12), 0.02, _rng.randf_range(-0.55, 0.65)))
		k.rotation = Vector3(_rng.randf(), _rng.randf(), _rng.randf()) * TAU
	_netz(_ende, _rolle(1.12, 1.06, 0.07, 36), _stoff(Color(0.24, 0.30, 0.31), 0.3), Vector3(0, -0.035, 0))

# --- Ablauf ----------------------------------------------------------------------
func _seh_auf(o: Vector3, ziel: Vector3) -> void:
	_kam.position = o
	_kam.look_at(ziel)

func _regie() -> void:
	var t := zeit()
	var jetzt := "bud"
	if t >= T.platte: jetzt = "platte"
	elif t >= T.presse: jetzt = "presse"
	elif t >= T.sieb: jetzt = "sieb"
	elif t >= T.feld: jetzt = "feld"
	for n in _sz: _sz[n].visible = n == jetzt
	match jetzt:
		"bud":
			var k: float = t / T.feld
			_bud.rotation.y = 0.3 + t * 0.30
			var weit := lerpf(7.7, 7.1, k)
			# Kurz vor dem Schnitt schießt die Kamera hinein.
			weit = lerpf(weit, 1.25, pow(_sanft(0.80, 1.0, k), 2.0))
			_seh_auf(Vector3(0, 1.45, weit), Vector3(0, lerpf(1.72, 1.05, _sanft(0.8, 1.0, k)), 0))
		"feld": _spiele_feld(t)
		"sieb": _spiele_sieb((t - T.sieb) / dehnung)
		"presse": _spiele_presse((t - T.presse) / (T.platte - T.presse))
		"platte":
			var k: float = (t - T.platte) / (gesamt - T.platte)
			_ende.rotation.y = lerpf(-0.45, 0.25, k)
			_seh_auf(Vector3(0, 2.05, lerpf(5.9, 5.4, k)), Vector3(0.06, 0.12, 0))
	# Weicher Schnitt statt Blitz.
	var d := 0.0
	for n in ["feld", "sieb", "presse", "platte"]: d = maxf(d, 1.0 - absf(t - T[n]) / 0.16)
	_mat.set_shader_parameter("dunkel", clampf(d, 0.0, 1.0) * 0.9)
	_oben.queue_redraw()

func _spiele_feld(t: float) -> void:
	var rein := _sanft(T.held - 0.5, T.held + 0.7, t)
	var raus := _sanft(T.loesen + 0.1, T.loesen + 1.2, t)
	var ho: Vector3 = _held.o
	var o := Vector3(lerpf(-0.5, 0.0, _sanft(T.feld, T.held, t)), 0.95, lerpf(4.3, 3.7, (t - T.feld) / (T.held - T.feld)))
	var z := Vector3(0, 0.40, 0.6)
	o = o.lerp(ho + Vector3(0.0, 0.10, 1.62), rein)
	z = z.lerp(ho + Vector3(0, -0.10, 0), rein)
	o = o.lerp(Vector3(0, 0.7, 4.0), raus)
	z = z.lerp(Vector3(0, 0.33, 0.5), raus)
	_seh_auf(o, z)
	var los: float = (t - T.loesen) / dehnung
	var ruck := _sanft(0.0, 0.3, los)
	_feld.position = Vector3(sin(los * 26.0) * 0.016, cos(los * 21.0) * 0.010, 0) * ruck
	for i in _dr.size():
		var k: Dictionary = _dr[i]
		var q: Vector3 = k.o
		var s: float = los - 0.15 - float(k.ab) * 1.35
		if s > 0.0: q += k.v * s + Vector3(0, -1.9 * s * s, 0)
		_dr_kopf.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * k.r), q))
	var hs := los - 0.45
	_held_kopf.position = ho + (Vector3(0.22, 0.75, 0.55) * hs + Vector3(0, -1.9 * hs * hs, 0) if hs > 0.0 else Vector3.ZERO)
	_held_kopf.rotation = Vector3(maxf(hs, 0.0) * 1.5, 0, -maxf(hs, 0.0) * 2.0)

func _spiele_sieb(t: float) -> void:
	_seh_auf(Vector3(0, 1.30, 5.6), Vector3(0, -0.30, 0))
	var wack := Vector3(sin(t * 15.0) * 0.035, 0, 0)
	_sieb.position = wack
	for i in _korn.size():
		var k: Dictionary = _korn[i]
		var s: float = t - k.t
		var q := Vector3(k.loch.x, 2.6, k.loch.y)
		const FALL := 0.46
		if s < 0.0: q.y = 9.0
		elif s < FALL: q.y = lerpf(2.6, 0.07, pow(s / FALL, 1.8))
		elif s < FALL + k.warte:
			q = Vector3(k.loch.x, 0.07 + 0.03 * absf(sin(s * 24.0 + k.ph)), k.loch.y) + wack
		else:
			var f := clampf((s - FALL - k.warte) / 0.42, 0.0, 1.0)
			var z: Vector3 = k.ziel
			q = Vector3(lerpf(k.loch.x, z.x, f), lerpf(0.05, z.y, f * f), lerpf(k.loch.y, z.z, f))
		_korn_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * float(k.g)), q))
	for r in _rest:
		var s: float = clampf((t - r.t) / 0.5, 0.0, 1.0)
		var huepf := absf(sin(t * 15.0 + r.ph)) * 0.035 * s
		r.n.position = r.o + Vector3(0, lerpf(2.6, 0.0, s * s) + huepf, 0) + wack * 1.4
		r.n.rotation = r.w + Vector3(sin(t * 9.0 + r.ph) * 0.12, 0, cos(t * 8.0 + r.ph) * 0.12)
		r.n.visible = t > r.t

func _spiele_presse(k: float) -> void:
	const H0 := 0.56
	const H1 := 0.20
	var zu := _sanft(0.12, 0.70, k)
	var auf := _sanft(0.80, 1.0, k)
	var h := lerpf(H0, H1, zu)
	var c := _sanft(0.25, 0.95, zu)
	_stempel.position.y = lerpf(1.05, H0, _sanft(0.0, 0.12, k)) if k < 0.12 else h + 0.01 + auf * 0.85
	for i in _pk.size():
		var p: Dictionary = _pk[i]
		var o: Vector3 = p.o
		var breit := lerpf(1.0, 1.07, zu)
		var q := Vector3(o.x * breit, o.y / H0 * h, o.z * breit)
		var g: float = p.g * (1.0 - _sanft(0.80, 1.0, zu) * 0.35)
		_pk_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(g * lerpf(1.0, 1.45, zu), g * lerpf(1.0, 0.48, zu), g * lerpf(1.0, 1.45, zu))), q))
		_pk_mm.set_instance_color(i, (p.c as Color).lerp(platte_aussen * 1.15, c))
	var w := _sanft(0.35, 0.95, zu)
	_kuchen.visible = w > 0.0
	_kuchen.scale = Vector3(lerpf(0.55, 1.0, w), h * lerpf(0.6, 1.02, w), lerpf(0.55, 1.0, w))
	_kuchen.position.y = h * 0.5
	_seh_auf(Vector3(lerpf(-0.9, 0.5, k), 1.6, 5.4), Vector3(0, 0.12, 0))

# --- Schrift ---------------------------------------------------------------------
func _ort(p: Vector3) -> Vector2: return _kam.unproject_position(p) * pixel

func _male() -> void:
	var t := zeit()
	var o := _seh(GRUND, 0.88)
	var m := _seh(GRUND, 0.60)
	var u := _seh(GRUND, 0.0)
	_oben.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(B, 0), Vector2(B, 400), Vector2(0, 400)]), PackedColorArray([o, o, m, m]))
	_oben.draw_polygon(PackedVector2Array([Vector2(0, 400), Vector2(B, 400), Vector2(B, 640), Vector2(0, 640)]), PackedColorArray([m, m, u, u]))
	if name_im_bild != "": _text(name_im_bild, B / 2, 160, 44, LEISE, 1, 6)
	if t < T.feld:
		_text("WIE HASCH ENTSTEHT", B / 2, 246, 46, GELB, 1, 8)
		_text("Hasch ist kein", B / 2, 350, 124, PAPIER, 1, 16)
		_text("gepresstes Gras.", B / 2, 462, 124, PAPIER, 1, 16)
	elif t < T.held - 0.2 * dehnung: _schild_feld(t - T.feld)
	elif t < T.loesen: _schild_held(t - T.held)
	elif t < T.sieb:
		_text("Reif und trocken", B / 2, 300, 104, PAPIER, 1, 14)
		_text("brechen die Köpfe leicht ab.", B / 2, 390, 78, GELB, 1, 12)
	elif t < T.presse:
		_text("Das Sieb trennt.", B / 2, 300, 116, PAPIER, 1, 14)
		var s: float = (t - T.sieb) / dehnung
		if s > 0.8: _marke("Pflanzenreste bleiben oben", 520, Color(0.62, 0.82, 0.42), s - 0.8)
		if s > 1.8: _marke("Harzköpfe fallen durch", 1095, GELB, s - 1.8)
	elif t < T.platte:
		var s: float = (t - T.presse) / dehnung
		_text("Wärme und Druck:", B / 2, 300, 108, PAPIER, 1, 14)
		if s > 0.9: _text("Die Köpfe platzen", B / 2, 395, 84, GELB, 1, 12)
		if s > 1.4: _text("und verschmelzen.", B / 2, 480, 84, GELB, 1, 12)
	else:
		var s: float = (t - T.platte) / dehnung
		_text("Hasch = Harz.", B / 2, 320, 140, GELB, 1, 16)
		if s > 0.7: _text("Fast ohne Pflanze.", B / 2, 420, 88, PAPIER, 1, 12)
		_text("Drüsengröße: " + QUELLE, B / 2, 1470, 38, LEISE, 1, 6)
		_text("Animation, vereinfacht dargestellt", B / 2, 1516, 38, LEISE, 1, 6)

func _marke(t: String, y: float, f: Color, a: float) -> void:
	_schild(t, y, 72, _seh(f, a * 5.0))

func _schild(t: String, y: float, g: int, f: Color) -> void:
	var b := _breit(t, g) + 44
	_oben.draw_rect(Rect2(B / 2 - b / 2, y - g * 0.86, b, g * 1.16), _seh(GRUND, f.a * 0.86))
	_text(t, B / 2, y, g, f, 1)

func _schild_feld(s: float) -> void:
	_text("Sondern gepresstes Harz.", B / 2, 300, _pass("Sondern gepresstes Harz.", 112, 960), GELB, 1, 14)
	if s / dehnung > 0.7: _text("Es steckt in Harzdrüsen (Trichomen).", B / 2, 385, 60, PAPIER, 1, 12)

func _schild_held(s: float) -> void:
	_text("Im Kopf sitzt das Harz", B / 2, 300, 100, PAPIER, 1, 14)
	_text("mit THC und Terpenen.", B / 2, 390, 84, GELB, 1, 12)
	if s < 0.75 * dehnung: return
	var a := clampf((s - 0.75 * dehnung) * 4.0, 0.0, 1.0)
	var ho: Vector3 = _held.o
	_zeiger("Harz", _ort(ho + Vector3(0.05, 0.07, 0.1)), Vector2(850, 700), GELB, a)
	_zeiger("Drüsenzellen", _ort(ho + Vector3(-0.075, -0.088, 0.08)), Vector2(215, 1130), Color(0.62, 0.82, 0.42), a)
	# Maßstab: 1 Einheit sind 500 Mikrometer, der gezeigte Kopf hat rund 0,1 mm im Spielraum der Studie.
	_schild("Ein Kopf: 0,04 bis 0,11 mm", 1440, 72, _seh(PAPIER, a))
	_schild("etwa so dick wie ein Haar", 1524, 54, _seh(LEISE, a))

func _zeiger(t: String, von: Vector2, nach: Vector2, f: Color, a: float) -> void:
	var b := _breit(t, 66)
	var kante := nach + Vector2(0, 14)
	_oben.draw_line(von, kante, _seh(GRUND, a), 14.0)
	_oben.draw_line(von, kante, _seh(f, a), 6.0)
	_oben.draw_rect(Rect2(von - Vector2(11, 11), Vector2(22, 22)), _seh(f, a))
	_oben.draw_rect(Rect2(nach.x - b / 2 - 16, nach.y - 56, b + 32, 74), _seh(GRUND, a * 0.85))
	_text(t, nach.x, nach.y, 66, _seh(f, a), 1)

# --- Texte zum Posten --------------------------------------------------------------
func _texte() -> void:
	var z := PackedStringArray(["SPRECHTEXT (Gesamtlänge %s Sekunden)" % zahl(gesamt), "Fang bei jeder Zeile zur angegebenen Zeit an.", ""])
	for s in [
		[T.haken, "Hasch ist kein gepresstes Gras."],
		[T.feld, "Haschisch ist gepresstes Harz. Und das sitzt in winzigen Harzdrüsen."],
		[T.held, "Im Kopf jeder Drüse stecken THC und Terpene."],
		[T.loesen, "Ist sie reif, bricht der Kopf leicht ab."],
		[T.sieb, "Ein Sieb trennt: Die Köpfe fallen durch, die Pflanze bleibt oben."],
		[T.presse, "Wärme und Druck lassen die Köpfe platzen und verschmelzen."],
		[T.platte, "Das ist Hasch: Harz, fast ohne Pflanze."]]: z.append("%s s   %s" % [zahl(s[0], 1).lpad(5), s[1]])
	z.append_array(["", "", "BESCHREIBUNG (zum Kopieren)", "",
		"Wie entsteht Haschisch? Hasch ist kein gepresstes Gras, sondern gepresstes Harz.", "",
		"Das Harz sitzt in den Trichomen, den Harzdrüsen der weiblichen Cannabisblüte. In ihren Köpfen bildet die Pflanze Cannabinoide wie THC und Terpene, die Duftstoffe. Ein Kopf ist nur 0,04 bis 0,11 Millimeter groß.", "",
		"Beim Sieben trennen sich die Harzköpfe von den Pflanzenresten. Wärme und Druck machen daraus eine feste Masse. Je weniger Pflanze dabei ist, desto reiner ist das Haschisch.", "",
		"Drüsengröße: Punja u.a. 2023, Journal of Cannabis Research. Animation, vereinfacht dargestellt.", "",
		"Wusstest du, dass Hasch und Gras aus derselben Blüte kommen?", "",
		"#haschisch #trichome #cannabis #harzdrüsen #pflanzenwissenschaft", "", "",
		"TEXT FÜR DAS TITELBILD", "Hasch ist kein gepresstes Gras", "", "",
		"ALT-TEXT", "Animation: Harzdrüsen einer Cannabisblüte lösen sich, fallen durch ein Sieb und werden zu einer braunen Haschischplatte gepresst.", "", "",
		"VOR DEM POSTEN",
		"- Untertitel einschalten, die liest die Suche mit.",
		"- Suchwörter wirklich aussprechen: Hasch, Haschisch, Harzdrüsen, THC, Terpene.",
		"- Nichts verkaufen und keine Shops oder Produkte verlinken, vor allem keine Presse.",
		"- Das erklärt das Prinzip. Siebgrößen, Temperaturen und Zeiten bewusst weglassen."])
	speichere("hasch_text.txt", z)
