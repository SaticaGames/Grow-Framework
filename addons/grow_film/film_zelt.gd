class_name FilmZelt
extends FilmBasis
# Vorlage "Licht im Zelt": Wo kommt das Licht an? Jede Säule ist ein Messpunkt auf Höhe der
# Pflanzen, gerechnet mit GrowRaum.ppfd(). Erst eine kleine Lampe tief, dann höher, dann
# dieselbe Lichtmenge auf Leisten verteilt.

const HOCH := 1920.0
const N := 13
@export var name_im_bild := "SATICA"
@export var zelt_breite := 1.2
## Lichtmenge beider Lampen, µmol/s
@export var ppf := 1000.0
@export var tief_cm := 30.0
@export var hoch_cm := 60.0
## Abstand der Leistenlampe
@export var leisten_cm := 30.0
@export_range(1, 4) var pixel := 2

var _vp := SubViewport.new()
var _kam := Camera3D.new()
var _mat: ShaderMaterial
var _raum := GrowRaum.new()
var _punkt := GrowLampe.new()
var _leiste := GrowLampe.new()
var _saeulen: MultiMesh
var _panel: Node3D
var _balken: Node3D
var _buehne := Node3D.new()
var _wert := {}
var _feld := PackedFloat32Array()

func _ready() -> void:
	GrowZeit.laeuft = false
	T = {"haken": 0.0, "tief": 3.2, "hoch": 7.4, "leiste": 11.6, "fazit": 16.6}
	gesamt = 21.0
	_punkt.ppf = ppf; _punkt.masse = Vector2(0.24, 0.24)
	_leiste.ppf = ppf; _leiste.masse = Vector2(1.0, 1.0)
	_raum.groesse = Vector3(zelt_breite, 2.0, zelt_breite)
	_raum.visible = false
	add_child(_raum)
	_vp.size = Vector2i(int(B / pixel), int(HOCH / pixel))
	_vp.own_world_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	_baue()
	for k in [["tief", _punkt, tief_cm], ["hoch", _punkt, hoch_cm], ["leiste", _leiste, leisten_cm]]: _wert[k[0]] = _messe(k[1], k[2])
	print("Zelt: ", _wert)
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
	_texte()
	_regie()

func _x(i: int) -> float: return (float(i) / (N - 1) - 0.5) * (zelt_breite - 0.16)

func _messe(l: GrowLampe, cm: float) -> Dictionary:
	_raum.lampe = l
	_raum.lampen_abstand = cm
	_feld.resize(N * N)
	var s := 0.0
	for i in N: for j in N:
		var p := _raum.ppfd(_x(i), _x(j))
		_feld[i * N + j] = p
		s += p
	return {"mitte": _feld[N * N / 2], "ecke": _feld[0], "mittel": s / (N * N), "gleich": _feld[0] / _feld[N * N / 2]}

func _stoff(c: Color, hell := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if hell: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func _kiste(n: Node3D, g: Vector3, o: Vector3, m: Material) -> void:
	var b := BoxMesh.new()
	b.size = g
	var mi := MeshInstance3D.new()
	mi.mesh = b
	mi.material_override = m
	mi.position = o
	n.add_child(mi)

func _baue() -> void:
	var um := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.045, 0.065, 0.062)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.75, 0.82, 0.86)
	e.ambient_light_energy = 0.55
	um.environment = e
	_vp.add_child(um)
	var s := DirectionalLight3D.new()
	s.rotation_degrees = Vector3(-52, 28, 0)
	s.light_energy = 0.9
	_vp.add_child(s)
	_kam.fov = 30.0
	_vp.add_child(_kam)
	_kam.current = true
	_vp.add_child(_buehne)
	var h := zelt_breite * 0.5
	var stange := _stoff(Color(0.42, 0.47, 0.48))
	_kiste(_buehne, Vector3(zelt_breite + 0.06, 0.03, zelt_breite + 0.06), Vector3(0, -0.02, 0), _stoff(Color(0.13, 0.17, 0.17)))
	for x in [-1.0, 1.0]:
		# Die Stange vorn bleibt weg, sie stünde im Bild.
		for z in [-1.0, 1.0]: if not (x < 0.0 and z > 0.0): _kiste(_buehne, Vector3(0.022, 1.7, 0.022), Vector3(x * h, 0.85, z * h), stange)
		_kiste(_buehne, Vector3(0.022, 0.022, zelt_breite), Vector3(x * h, 1.7, 0), stange)
		_kiste(_buehne, Vector3(zelt_breite, 0.022, 0.022), Vector3(0, 1.7, x * h), stange)
	var b := BoxMesh.new()
	b.size = Vector3.ONE
	_saeulen = MultiMesh.new()
	_saeulen.transform_format = MultiMesh.TRANSFORM_3D
	_saeulen.use_colors = true
	_saeulen.mesh = b
	_saeulen.instance_count = N * N
	var mm := MultiMeshInstance3D.new()
	mm.multimesh = _saeulen
	var sm := _stoff(Color.WHITE)
	sm.vertex_color_use_as_albedo = true
	sm.vertex_color_is_srgb = true
	mm.material_override = sm
	mm.custom_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 4, 2))
	_buehne.add_child(mm)
	var dunkel := _stoff(Color(0.24, 0.27, 0.28))
	var leucht := _stoff(Color(1.0, 0.96, 0.84), true)
	_panel = Node3D.new()
	_buehne.add_child(_panel)
	_kiste(_panel, Vector3(0.26, 0.05, 0.26), Vector3(0, 0.03, 0), dunkel)
	_kiste(_panel, Vector3(0.22, 0.012, 0.22), Vector3.ZERO, leucht)
	_balken = Node3D.new()
	_buehne.add_child(_balken)
	for i in 6:
		var x := (i - 2.5) * 0.175
		_kiste(_balken, Vector3(0.05, 0.035, 0.98), Vector3(x, 0.024, 0), dunkel)
		_kiste(_balken, Vector3(0.034, 0.012, 0.96), Vector3(x, 0, 0), leucht)
	for z in [-0.3, 0.3]: _kiste(_balken, Vector3(0.98, 0.03, 0.04), Vector3(0, 0.055, z), dunkel)
	for n in [_panel, _balken]: for x in [-0.09, 0.09]: _kiste(n, Vector3(0.006, 1.4, 0.006), Vector3(x, 0.74, 0), stange)

static func farbe(p: float) -> Color:
	var st := [[0.0, Color("16323d")], [300.0, Color("2f7f96")], [600.0, Color("63b38a")], [900.0, Color("f0c04a")], [1300.0, Color("f58a3c")], [2000.0, Color("fff0d8")]]
	for i in st.size() - 1:
		if p <= st[i + 1][0]: return (st[i][1] as Color).lerp(st[i + 1][1], (p - st[i][0]) / (st[i + 1][0] - st[i][0]))
	return st[-1][1]

const EBENE := 0.0
func _regie() -> void:
	var t := zeit()
	var cm := tief_cm
	var l := _punkt
	var mix := 0.0
	if t >= T.hoch: cm = lerpf(tief_cm, hoch_cm, _sanft(T.hoch, T.hoch + 1.8, t))
	if t >= T.leiste - 0.3:
		mix = _sanft(T.leiste, T.leiste + 1.0, t)
	_messe(l, cm)
	var a := _feld.duplicate()
	if mix > 0.0:
		_messe(_leiste, leisten_cm)
		for i in a.size(): a[i] = lerpf(a[i], _feld[i], mix)
	_feld = a
	var auf := _sanft(0.0, 1.0, t)
	var br := (zelt_breite - 0.16) / (N - 1)
	for i in N: for j in N:
		var p := _feld[i * N + j]
		var h := maxf(p / 2000.0 * 0.62 * auf, 0.004)
		_saeulen.set_instance_transform(i * N + j, Transform3D(Basis.from_scale(Vector3(br * 0.88, h, br * 0.88)), Vector3(_x(i), h * 0.5, _x(j))))
		_saeulen.set_instance_color(i * N + j, farbe(p * auf))
	# Die Lampe hängt im echten Abstand über der Messebene, etwas gestaucht gezeichnet.
	_panel.visible = mix < 0.5
	_balken.visible = mix >= 0.5
	_panel.position.y = 0.66 + cm / 100.0 * 0.8 + mix * 1.2
	_balken.position.y = 0.66 + leisten_cm / 100.0 * 0.8 + (1.0 - mix) * 1.2
	_buehne.rotation.y = 0.62 + sin(t * 0.22) * 0.22
	_kam.position = Vector3(0, 2.45, 5.15)
	_kam.look_at(Vector3(0, 0.50, 0))
	_mat.set_shader_parameter("dunkel", _sanft(T.fazit, T.fazit + 0.4, t) * 0.86)
	_oben.queue_redraw()

func _ort(p: Vector3) -> Vector2: return _kam.unproject_position(_buehne.to_global(p)) * pixel
func ganz(x: float) -> String: return zahl(roundf(x / 10.0) * 10.0)
func proz(x: float) -> String: return "%d %%" % int(roundf(x * 100.0))

func _male() -> void:
	var t := zeit()
	var o := _seh(GRUND, 0.88)
	var m := _seh(GRUND, 0.55)
	var u := _seh(GRUND, 0.0)
	_oben.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(B, 0), Vector2(B, 400), Vector2(0, 400)]), PackedColorArray([o, o, m, m]))
	_oben.draw_polygon(PackedVector2Array([Vector2(0, 400), Vector2(B, 400), Vector2(B, 620), Vector2(0, 620)]), PackedColorArray([m, m, u, u]))
	if name_im_bild != "": _text(name_im_bild, B / 2, 160, 44, LEISE, 1, 6)
	if t < T.tief:
		_text("LICHT IM GROWZELT", B / 2, 246, 46, GELB, 1, 8)
		_text("In der Ecke kommen", B / 2, 345, 100, PAPIER, 1, 14)
		var a := "nur %s Licht an." % proz(_wert.tief.gleich)
		_text(a, B / 2, 450, _pass(a, 116, 960), GELB, 1, 14)
		_text("verglichen mit der Mitte", B / 2, 515, 48, LEISE, 1, 10)
	elif t < T.hoch:
		_text("Kleine Lampe, %s cm hoch" % zahl(tief_cm), B / 2, 300, 88, PAPIER, 1, 14)
		_text("Jede Säule ist ein Messpunkt.", B / 2, 385, 60, LEISE, 1, 10)
	elif t < T.leiste:
		_text("Höher hängen: %s cm" % zahl(hoch_cm), B / 2, 300, 100, PAPIER, 1, 14)
		if t > T.hoch + 1.6: _text("Gleichmäßiger, aber schwächer.", B / 2, 390, 72, GELB, 1, 12)
	elif t < T.fazit:
		_text("Gleich viel Licht, auf Leisten", B / 2, 300, 80, PAPIER, 1, 14)
		if t > T.leiste + 1.6: _text("Die Ecke bekommt %s." % proz(_wert.leiste.gleich), B / 2, 395, 84, GELB, 1, 12)
	else:
		_fazit(t - T.fazit)
		return
	var h := (zelt_breite - 0.16) * 0.5
	if t > 0.9:
		_marke("Mitte", _feld[N * N / 2], Vector3(0, _feld[N * N / 2] / 2000.0 * 0.62, 0), Vector2(830, 760))
		_marke("Ecke", _feld[N - 1], Vector3(-h, _feld[N - 1] / 2000.0 * 0.62, h), Vector2(240, 1420))
	_text("PPFD: Licht, das an der Pflanze ankommt", B / 2, 1560, 44, LEISE, 1, 8)

func _marke(t: String, p: float, ort: Vector3, nach: Vector2) -> void:
	var von := _ort(ort)
	var f := farbe(maxf(p, 420.0))
	_oben.draw_line(von, nach, GRUND, 14.0)
	_oben.draw_line(von, nach, f, 6.0)
	_oben.draw_rect(Rect2(von - Vector2(10, 10), Vector2(20, 20)), f)
	var a := "%s: %s" % [t, ganz(p)]
	var b := _breit(a, 74)
	_oben.draw_rect(Rect2(nach.x - b / 2 - 18, nach.y - 62, b + 36, 84), _seh(GRUND, 0.9))
	_text(a, nach.x, nach.y, 74, f, 1)

func _fazit(t: float) -> void:
	_text("Nicht nur die Watt zählen.", B / 2, 330, _pass("Nicht nur die Watt zählen.", 100, 960), PAPIER, 1, 14)
	_text("Auch die Verteilung.", B / 2, 435, 100, GELB, 1, 14)
	var i := 0
	for k in [["tief", "Kleine Lampe, %s cm" % zahl(tief_cm)], ["hoch", "Kleine Lampe, %s cm" % zahl(hoch_cm)], ["leiste", "Leisten, %s cm" % zahl(leisten_cm)]]:
		var a := clampf((t - 0.3 - i * 0.5) / 0.5, 0.0, 1.0)
		var y := 660.0 + i * 235.0
		var g := 1.0 - pow(1.0 - a, 3.0)
		_text(k[1], 80, y, 58, _seh(PAPIER, a * 2.0))
		_text(proz(_wert[k[0]].gleich), 1000, y, 96, _seh(GELB if i == 2 else BLAU, a * 2.0), 2)
		_oben.draw_rect(Rect2(80, y + 24, 920, 32), _seh(Color("2b342e"), a * 2.0))
		_oben.draw_rect(Rect2(80, y + 24, 920.0 * _wert[k[0]].gleich * g, 32), _seh(GELB if i == 2 else BLAU, a * 2.0))
		_text("Mitte %s, Ecke %s PPFD" % [ganz(_wert[k[0]].mitte), ganz(_wert[k[0]].ecke)], 80, y + 102, 44, _seh(LEISE, a * 2.0))
		i += 1
	_text("Licht in der Ecke, verglichen mit der Mitte", B / 2, 1430, 46, PAPIER, 1, 8)
	_text("Berechnet für ein Zelt mit %s × %s m, beide Lampen %s µmol/s" .replace("µmol/s", "PPF") % [zahl(zelt_breite, 1), zahl(zelt_breite, 1), zahl(ppf)], B / 2, 1500, 38, LEISE, 1, 6)
	_text("Echte Lampen und Zelte weichen ab.", B / 2, 1550, 38, LEISE, 1, 6)

func _texte() -> void:
	var w := _wert
	var pz := func(x: float) -> String: return "%d Prozent" % int(roundf(x * 100.0))
	var z := PackedStringArray(["SPRECHTEXT (Gesamtlänge %s Sekunden)" % zahl(gesamt), "Fang bei jeder Zeile zur angegebenen Zeit an.", ""])
	for s in [
		[T.haken, "In der Ecke vom Growzelt kommen hier nur %s von dem Licht in der Mitte an." % pz.call(w.tief.gleich)],
		[T.tief, "Jede Säule ist ein Messpunkt. In der Mitte viel, außen wenig."],
		[T.hoch, "Hängst du die Lampe höher, wird es gleichmäßiger. Aber auch schwächer."],
		[T.leiste, "Jetzt gleich viel Licht, nur auf Leisten verteilt. Die Ecke bekommt %s." % pz.call(w.leiste.gleich)],
		[T.fazit, "Also: Nicht nur die Watt zählen, auch die Verteilung."]]: z.append("%s s   %s" % [zahl(s[0], 1).lpad(5), s[1]])
	z.append_array(["", "", "BESCHREIBUNG (zum Kopieren)", "", "Growlampe richtig aufhängen: Wo kommt das Licht im Growzelt wirklich an?", "",
		"Berechnet für ein Zelt mit %s × %s Metern. Kleine Lampe in %s cm Höhe: Die Ecke bekommt %s von dem, was in der Mitte ankommt. In %s cm Höhe sind es %s. Mit LED-Leisten und gleicher Lichtmenge %s." % [zahl(zelt_breite, 1), zahl(zelt_breite, 1), zahl(tief_cm), proz(w.tief.gleich), zahl(hoch_cm), proz(w.hoch.gleich), proz(w.leiste.gleich)], "",
		"PPFD sagt, wie viel nutzbares Licht an der Pflanze ankommt. Watt sagen nur, was die Lampe verbraucht.", "", "Computersimulation. Echte Lampen und Zelte weichen ab.", "", "Wie hoch hängt deine Lampe?", "",
		"#growlampe #growzelt #ppfd #led #homegrow", "", "", "TEXT FÜR DAS TITELBILD", "Wo kommt dein Licht an?", "", "", "ALT-TEXT", "Animation: Säulen zeigen, wie viel Licht an verschiedenen Stellen im Growzelt ankommt. In der Mitte hoch, in den Ecken niedrig."])
	speichere("zelt_text.txt", z)
