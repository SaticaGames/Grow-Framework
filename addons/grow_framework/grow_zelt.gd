class_name GrowZelt
extends Node3D
# Ein Growzelt oder ein Raum in echter Größe: Stangen, Folie mit Falten, aufgerollte Tür, Lampen an
# Seilen, Aktivkohlefilter, Lüfter, Schlauch und ein Ventilator, der sich dreht. Alles aus einfachen
# Formen, ohne Bilder und ohne fremde Modelle. Maße in Metern, der Ursprung liegt in der Mitte am Boden.
#
#   var z := GrowZelt.new()
#   add_child(z)
#   z.baue(Vector3(1.2, 2.0, 1.2))               # Breite, Höhe, Tiefe
#   z.lampe_auf(1.4)                             # Lampe auf 1,40 m hängen
#   z.sieh_von(kamera.global_position)           # Wände wegnehmen, die im Weg stehen

const STANGE := Color(0.40, 0.42, 0.44)
const SCHWARZ := Color(0.085, 0.09, 0.105)
const GUMMI := Color(0.14, 0.145, 0.16)
const FOLIE := Color(0.30, 0.345, 0.35)
const FOLIE2 := Color(0.255, 0.295, 0.30)
const SILBER := Color(0.58, 0.60, 0.62)
const PUTZ := Color(0.50, 0.53, 0.52)
const PUTZ2 := Color(0.45, 0.48, 0.475)

var masse := Vector3(1, 2, 1)
var art := "zelt"
var orte := []                 # wo die Lampen hängen
var lampe_masse := Vector2(0.7, 0.7)
var lampe_y := 1.4
var licht := Color(1.0, 0.97, 0.90)
var _vorn := []                # alles, was vorn vor den Pflanzen steht: Pfosten, Reißverschluss, Schwelle
var offen := false             # für Nahaufnahmen: vorn und an weggenommenen Wänden bleibt nichts stehen
var _waende := {}              # Name -> [Wand, Saum, nach außen, Abstand zur Mitte]
var _dach := []                # Stangen oben, Technik, aufgerollte Tür: stört nur im Blick von oben
var _lampe := Node3D.new()
var _seile := Node3D.new()
var _fluegel: Node3D
var _netz: MeshInstance3D
var _dioden: StandardMaterial3D
var _st: SurfaceTool
static var _stoff: StandardMaterial3D

# --- Maße ---------------------------------------------------------------------------------------
# Übliche Größen im Handel, dazu zwei Räume: [Name, Breite, Tiefe, Höhe, Art]
const GROESSEN := [["60 x 60", 0.6, 0.6, 1.6, "zelt"], ["80 x 80", 0.8, 0.8, 1.8, "zelt"], ["100 x 100", 1.0, 1.0, 2.0, "zelt"], ["120 x 120", 1.2, 1.2, 2.0, "zelt"],
	["150 x 150", 1.5, 1.5, 2.0, "zelt"], ["240 x 120", 2.4, 1.2, 2.0, "zelt"], ["Raum 3 x 2 m", 3.0, 2.0, 2.4, "raum"], ["Raum 4 x 3 m", 4.0, 3.0, 2.5, "raum"]]

# Pflanzen gleichmäßig verteilen: das Raster, dessen Felder am ehesten quadratisch sind.
# Die Liste läuft von hinten links nach vorn rechts.
static func plaetze(n: int, b: float, t: float) -> Array:
	n = maxi(1, n)
	if n == 5 and maxf(b, t) / minf(b, t) < 1.25: return [Vector2(-0.29 * b, -0.29 * t), Vector2(0.29 * b, -0.29 * t), Vector2.ZERO, Vector2(-0.29 * b, 0.29 * t), Vector2(0.29 * b, 0.29 * t)]
	var gut := 99.0
	var spalten := 1
	for c in range(n, 0, -1):
		var r := ceili(float(n) / c)
		var x := absf(log((b / c) / (t / r))) + 0.35 * float(c * r - n) / n
		if x < gut - 0.001:
			gut = x
			spalten = c
	var zeilen := ceili(float(n) / spalten)
	var l := []
	for i in n:
		var z := i / spalten
		var in_zeile := spalten if z < zeilen - 1 or n % spalten == 0 else n % spalten
		l.append(Vector2((i % spalten + 0.5 - in_zeile * 0.5) * b / spalten, ((z + 0.5) / zeilen - 0.5) * t))
	return l

# Eine Lampe je angefangene 1,25 m, jede leuchtet auf gut die Hälfte ihrer Fläche.
static func lampen(b: float, t: float) -> Dictionary:
	var nx := maxi(1, roundi(b / 1.25))
	var nz := maxi(1, roundi(t / 1.25))
	var l := []
	for z in nz: for x in nx: l.append(Vector2(((x + 0.5) / nx - 0.5) * b, ((z + 0.5) / nz - 0.5) * t))
	return {"orte": l, "masse": Vector2(b / nx, t / nz) * 0.74}

# Dieselben Maße wie der Topf in GrowBild.
static func _topf(liter: float) -> float: return clampf(pow(liter / 11.0, 0.333), 0.42, 2.2) * 0.8
static func topf_hoch(liter: float) -> float: return 0.3 * _topf(liter)
static func topf_breit(liter: float) -> float: return 0.37 * _topf(liter)

# Wie viele Töpfe nebeneinander hineinpassen.
static func passen(b: float, t: float, liter: float) -> int:
	var d := topf_breit(liter)
	return maxi(1, int((b + 0.02) / d) * int((t + 0.02) / d))
# Ob sie im Raster von plaetze() stehen können, ohne sich zu berühren.
static func passt(n: int, b: float, t: float, liter: float) -> bool:
	var d := topf_breit(liter)
	var l := plaetze(n, b, t)
	for i in l.size():
		if absf(l[i].x) + d * 0.5 > b * 0.5 + 0.02 or absf(l[i].y) + d * 0.5 > t * 0.5 + 0.02: return false
		for k in i: if l[i].distance_to(l[k]) < d - 0.01: return false
	return true
static func hoechstens(b: float, t: float, liter: float, grenze := 40) -> int:
	var n := 1
	for k in range(2, grenze + 1): if passt(k, b, t, liter): n = k
	return n

# --- Bauen ----------------------------------------------------------------------------------------
func baue(gross: Vector3, wie := "zelt", topf := 0.0, wo := []) -> void:
	for k in get_children(): k.free()
	masse = gross
	art = wie
	_waende = {}
	_dach = []
	_vorn = []
	_netz = null
	_netz_ist = Vector2(-1, 0)
	_fluegel = null
	var la := lampen(masse.x, masse.z)
	orte = la.orte
	lampe_masse = la.masse
	if _stoff == null:
		_stoff = StandardMaterial3D.new()
		_stoff.vertex_color_use_as_albedo = true
		_stoff.roughness = 1.0
		_stoff.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_dioden = StandardMaterial3D.new()
	_dioden.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_boden(topf, wo)
	if art == "raum": _raum()
	else: _zelt()
	_haenge_lampen()
	lampe_auf(minf(lampe_y, masse.y - 0.25))

func _an() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
func _fertig(ziel: Node3D, mat: Material = null, schatten := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _st.commit()
	mi.material_override = mat if mat else _stoff
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if schatten else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ziel.add_child(mi)
	return mi

func _flaeche(a: Vector3, b: Vector3, c: Vector3, d: Vector3, f: Color) -> void:
	var n := (c - a).cross(b - a).normalized()
	for p in [a, b, c, a, c, d]:
		_st.set_normal(n)
		_st.set_color(f)
		_st.add_vertex(p)

func _quader(g: Vector3, o: Vector3, f: Color) -> void:
	var h := g * 0.5
	var e := func(x, y, z) -> Vector3: return o + Vector3(h.x * x, h.y * y, h.z * z)
	_flaeche(e.call(-1, -1, 1), e.call(-1, 1, 1), e.call(1, 1, 1), e.call(1, -1, 1), f)
	_flaeche(e.call(1, -1, -1), e.call(1, 1, -1), e.call(-1, 1, -1), e.call(-1, -1, -1), f)
	_flaeche(e.call(1, -1, 1), e.call(1, 1, 1), e.call(1, 1, -1), e.call(1, -1, -1), f)
	_flaeche(e.call(-1, -1, -1), e.call(-1, 1, -1), e.call(-1, 1, 1), e.call(-1, -1, 1), f)
	_flaeche(e.call(-1, 1, 1), e.call(-1, 1, -1), e.call(1, 1, -1), e.call(1, 1, 1), f)
	_flaeche(e.call(-1, -1, -1), e.call(-1, -1, 1), e.call(1, -1, 1), e.call(1, -1, -1), f)

# Ein Rohr von a nach b. Mit deckel sind die Enden zu.
func _rohr(a: Vector3, b: Vector3, r: float, f: Color, ecken := 8, r2 := -1.0, deckel := true, deckelfarbe := Color(0, 0, 0, 0)) -> void:
	if r2 < 0.0: r2 = r
	var y := (b - a).normalized()
	var x := y.cross(Vector3.UP if absf(y.y) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	var df := f if deckelfarbe.a == 0.0 else deckelfarbe
	for i in ecken:
		var u := x * cos(TAU * i / ecken) + z * sin(TAU * i / ecken)
		var v := x * cos(TAU * (i + 1) / ecken) + z * sin(TAU * (i + 1) / ecken)
		for q in [[a + u * r, u], [a + v * r, v], [b + v * r2, v], [a + u * r, u], [b + v * r2, v], [b + u * r2, u]]:
			_st.set_normal(q[1])
			_st.set_color(f)
			_st.add_vertex(q[0])
		if not deckel: continue
		for q in [[a, -y], [a + v * r, -y], [a + u * r, -y], [b, y], [b + u * r2, y], [b + v * r2, y]]:
			_st.set_normal(q[1])
			_st.set_color(df)
			_st.add_vertex(q[0])

# Boden drinnen und davor, dazu Untersetzer unter jedem Topf.
func _boden(topf: float, wo: Array) -> void:
	var b := masse.x
	var t := masse.z
	_an()
	if art == "raum":
		# Estrich in Platten, mit Fugen.
		_quader(Vector3(b + 0.24, 0.05, t + 0.24), Vector3(0, -0.032, 0), Color(0.15, 0.16, 0.16))
		var nx := maxi(2, roundi(b / 0.5))
		var nz := maxi(2, roundi(t / 0.5))
		for i in nx: for k in nz:
			var hell := 0.265 + 0.02 * float((i * 7 + k * 3) % 3)
			_quader(Vector3(b / nx - 0.012, 0.01, t / nz - 0.012), Vector3((i + 0.5) / nx * b - b * 0.5, -0.005, (k + 0.5) / nz * t - t * 0.5), Color(hell, hell * 1.03, hell * 1.02))
	else:
		# Die Wanne: schwarzer Rand, silberner Boden.
		_quader(Vector3(b + 0.05, 0.02, t + 0.05), Vector3(0, -0.011, 0), SCHWARZ)
		_quader(Vector3(b - 0.01, 0.006, t - 0.01), Vector3(0, 0.0, 0), Color(0.215, 0.245, 0.25))
		for s in [-1.0, 1.0]:
			_quader(Vector3(0.012, 0.09, t), Vector3(s * (b * 0.5 - 0.004), 0.045, 0), Color(0.20, 0.23, 0.235))
			_quader(Vector3(b, 0.09, 0.012), Vector3(0, 0.045, s * (t * 0.5 - 0.004)), Color(0.20, 0.23, 0.235))
	if topf > 0.0:
		var r := topf_breit(topf) * 0.5
		for o in wo: _rohr(Vector3(o.x, 0.002, o.y), Vector3(o.x, 0.022, o.y), r * 0.98, Color(0.105, 0.11, 0.12), 14, r * 1.14)
	_fertig(self)

# Eine Wand aus stehenden Folienbahnen. Die Falten geben dem Licht etwas zu tun.
func _wand(name_: String, mitte: Vector3, aussen: Vector3, lang: float) -> Array:
	var n := Node3D.new()
	add_child(n)
	var saum := Node3D.new()
	add_child(saum)
	_waende[name_] = [n, saum, aussen, absf(mitte.dot(aussen))]
	_an()
	var quer := Vector3.UP.cross(aussen)
	var bahnen := maxi(4, roundi(lang / 0.11))
	var h := masse.y
	for i in bahnen:
		var a := -lang * 0.5 + lang * i / bahnen
		var e := a + lang / bahnen
		var tief := aussen * (0.0 if i % 2 == 0 else 0.013)
		var f := (FOLIE if i % 2 == 0 else FOLIE2) if art == "zelt" else (PUTZ if i % 2 == 0 else PUTZ2)
		var p := func(x: float, y: float) -> Vector3: return mitte + quer * x + Vector3(0, y, 0) + tief
		_flaeche(p.call(a, 0.0), p.call(a, h), p.call(e, h), p.call(e, 0.0), f)
		_flaeche(p.call(e, 0.0), p.call(e, h), p.call(a, h), p.call(a, 0.0), f)
	return [n, saum, quer]

func _zelt() -> void:
	var b := masse.x * 0.5
	var h := masse.y
	var t := masse.z * 0.5
	# Wände mit Saum. Wird eine Wand weggenommen, bleibt der Saum als Rahmen stehen.
	for w in [["hinten", Vector3(0, 0, -t), Vector3(0, 0, -1), b * 2.0], ["links", Vector3(-b, 0, 0), Vector3(-1, 0, 0), t * 2.0], ["rechts", Vector3(b, 0, 0), Vector3(1, 0, 0), t * 2.0]]:
		var x := _wand(w[0], w[1], w[2], w[3])
		var quer: Vector3 = x[2]
		if w[0] == "hinten":
			# Klettfenster für frische Luft, unten.
			var g := Vector3(minf(0.34, b * 1.1), 0.16, 0.008)
			_quader(g + Vector3(0.03, 0.03, 0), Vector3(-b * 0.35, 0.22, -t + 0.004), GUMMI)
			_quader(g, Vector3(-b * 0.35, 0.22, -t + 0.009), Color(0.045, 0.05, 0.055))
			for i in 5: _quader(Vector3(0.004, g.y, 0.004), Vector3(-b * 0.35 + (i - 2) * g.x * 0.2, 0.22, -t + 0.014), Color(0.13, 0.14, 0.15))
			# Thermometer: Anzeige grün, damit man es findet.
			_quader(Vector3(0.10, 0.075, 0.02), Vector3(b * 0.55, h * 0.56, -t + 0.02), Color(0.78, 0.79, 0.77))
			_quader(Vector3(0.076, 0.04, 0.006), Vector3(b * 0.55, h * 0.56 + 0.009, -t + 0.033), Color(0.35, 0.55, 0.30))
			_quader(Vector3(0.05, 0.007, 0.004), Vector3(b * 0.55 - 0.006, h * 0.56 + 0.016, -t + 0.037), Color(0.08, 0.14, 0.07))
			_quader(Vector3(0.03, 0.007, 0.004), Vector3(b * 0.55 - 0.016, h * 0.56 + 0.001, -t + 0.037), Color(0.08, 0.14, 0.07))
		else:
			# Runde Öffnungen für Schläuche, mit Kordel zugezogen.
			for q in [[-t * 0.45, h * 0.86], [t * 0.35, 0.30]]:
				var o: Vector3 = w[1] + quer * q[0] + Vector3(0, q[1], 0)
				_rohr(o + w[2] * 0.01, o - w[2] * 0.035, 0.075, GUMMI, 12, 0.062)
				_rohr(o - w[2] * 0.035, o - w[2] * 0.05, 0.03, Color(0.05, 0.05, 0.06), 8, 0.018)
		_fertig(x[0])
		# Saum: schwarzer Stoff an den Kanten.
		_an()
		var l: float = w[3]
		for s in [-1.0, 1.0]: _quader(quer.abs() * 0.035 + Vector3(0, h, 0) + w[2].abs() * 0.012, w[1] + quer * s * (l * 0.5 - 0.005) + Vector3(0, h * 0.5, 0) + w[2] * 0.022, SCHWARZ)
		_quader(quer.abs() * l + Vector3(0, 0.10, 0) + w[2].abs() * 0.012, w[1] + Vector3(0, 0.05, 0) + w[2] * 0.022, SCHWARZ)
		_quader(quer.abs() * l + Vector3(0, 0.05, 0) + w[2].abs() * 0.012, w[1] + Vector3(0, h - 0.02, 0) + w[2] * 0.022, SCHWARZ)
		_fertig(x[1])
	# Vorn ist offen: Schwelle, Reißverschluss an beiden Seiten, die Tür oben aufgerollt.
	var vorn := Node3D.new()
	add_child(vorn)
	_an()
	_quader(Vector3(b * 2.0 + 0.02, 0.10, 0.014), Vector3(0, 0.05, t + 0.018), SCHWARZ)
	_quader(Vector3(b * 2.0 + 0.02, 0.012, 0.018), Vector3(0, 0.104, t + 0.018), Color(0.40, 0.42, 0.44))
	for s in [-1.0, 1.0]:
		_quader(Vector3(0.055, h, 0.014), Vector3(s * (b - 0.012), h * 0.5, t + 0.018), SCHWARZ)
		# Zähne vom Reißverschluss, jeder dritte Zentimeter.
		var y := 0.12
		while y < h - 0.24:
			_quader(Vector3(0.009, 0.014, 0.008), Vector3(s * (b - 0.036), y, t + 0.026), Color(0.46, 0.48, 0.50))
			y += 0.032
		_quader(Vector3(0.02, 0.035, 0.016), Vector3(s * (b - 0.036), h - 0.22, t + 0.03), Color(0.75, 0.62, 0.25))
	var rolle := minf(0.045 + h * 0.012, 0.075)
	var ry := h - rolle - 0.035
	_rohr(Vector3(-b + 0.03, ry, t + 0.03 + rolle), Vector3(b - 0.03, ry, t + 0.03 + rolle), rolle, SCHWARZ, 10, -1.0, true, FOLIE)
	for s in [-1.0, 1.0]:
		_rohr(Vector3(s * (b - 0.028), ry, t + 0.03 + rolle), Vector3(s * (b - 0.022), ry, t + 0.03 + rolle), rolle * 0.55, SCHWARZ, 8)
		_rohr(Vector3(s * b * 0.55 - 0.015, ry, t + 0.03 + rolle), Vector3(s * b * 0.55 + 0.015, ry, t + 0.03 + rolle), rolle + 0.006, Color(0.36, 0.38, 0.40), 10)
	_quader(Vector3(b * 2.0 + 0.02, 0.05, 0.02), Vector3(0, h - 0.02, t + 0.016), SCHWARZ)
	_dach.append(_fertig(vorn, null, false))
	_vorn.append(vorn)
	_gestell(0.011, b, h, t, 0.02)
	_technik(b, h, t)

# Stangen in den Ecken, oben ein Rahmen, dazu zwei Querstangen für Lampe und Filter.
func _gestell(r: float, b: float, h: float, t: float, rein: float) -> void:
	var x := b - rein
	var z := t - rein
	# Die vorderen Pfosten sind ein eigenes Stück, damit man sie für Nahaufnahmen weglassen kann.
	for sz in [1.0, -1.0]:
		_an()
		for sx in [-1.0, 1.0]:
			_rohr(Vector3(sx * x, 0.0, sz * z), Vector3(sx * x, h - 0.02, sz * z), r, STANGE, 6)
			for y in [0.02, h - 0.03]:
				# Eckstücke aus Kunststoff.
				_quader(Vector3(0.05, 0.05, 0.05), Vector3(sx * x, y, sz * z), GUMMI)
				_rohr(Vector3(sx * x, y, sz * z), Vector3(sx * (x - 0.09), y, sz * z), r * 1.5, GUMMI, 6)
				_rohr(Vector3(sx * x, y, sz * z), Vector3(sx * x, y, sz * (z - 0.09)), r * 1.5, GUMMI, 6)
		# Lange Zelte haben in der Mitte noch ein Paar Stangen.
		if b * 2.0 > 1.9: _rohr(Vector3(0, 0, sz * z), Vector3(0, h - 0.02, sz * z), r, STANGE, 6)
		_rohr(Vector3(-x, h - 0.03, sz * z), Vector3(x, h - 0.03, sz * z), r, STANGE, 6)
		var mi := _fertig(self, null, false)
		if sz > 0.0: _vorn.append(mi)
	_an()
	for sx in [-1.0, 1.0]: for y in [0.02, h - 0.03]: _rohr(Vector3(sx * x, y, -z), Vector3(sx * x, y, z), r, STANGE, 6)
	_rohr(Vector3(-x, 0.02, -z), Vector3(x, 0.02, -z), r, STANGE, 6)
	for q in _balken(): _rohr(Vector3(-x, h - 0.03, q), Vector3(x, h - 0.03, q), r, STANGE, 6)
	_dach.append(_fertig(self, null, false))

func _balken() -> Array:
	var l := {}
	for o in orte:
		l[snappedf(o.y - lampe_masse.y * 0.3, 0.001)] = 1
		l[snappedf(o.y + lampe_masse.y * 0.3, 0.001)] = 1
	return l.keys()

# Aktivkohlefilter, Rohrlüfter und Schlauch unter dem Dach, hinten. Dazu ein Ventilator an der Stange.
func _technik(b: float, h: float, t: float) -> void:
	_an()
	var gross := clampf(sqrt(b * t) * 1.15, 0.62, 1.35)
	var r := 0.085 * gross
	var y := h - 0.055 - r
	var z := -t + 0.06 + r
	var x0 := -b + 0.07
	var lang := minf(0.36 * gross, b * 0.95)
	_rohr(Vector3(x0, y, z), Vector3(x0 + lang, y, z), r, Color(0.70, 0.72, 0.72), 14)
	for i in 6: _rohr(Vector3(x0 + 0.03 + i * (lang - 0.06) / 5.0, y, z), Vector3(x0 + 0.036 + i * (lang - 0.06) / 5.0, y, z), r + 0.003, Color(0.56, 0.58, 0.59), 14)
	for e in [x0, x0 + lang]: _rohr(Vector3(e - 0.012, y, z), Vector3(e + 0.012, y, z), r + 0.007, Color(0.42, 0.44, 0.46), 14)
	var x1 := x0 + lang + 0.012
	var lf := 0.17 * gross
	_rohr(Vector3(x1, y, z), Vector3(x1 + lf * 0.25, y, z), r * 0.62, GUMMI, 12)
	_rohr(Vector3(x1 + lf * 0.25, y, z), Vector3(x1 + lf * 0.75, y, z), r * 0.86, Color(0.19, 0.20, 0.23), 12)
	_rohr(Vector3(x1 + lf * 0.75, y, z), Vector3(x1 + lf, y, z), r * 0.62, GUMMI, 12)
	_quader(Vector3(lf * 0.3, 0.03, 0.05), Vector3(x1 + lf * 0.5, y + r * 0.86, z), Color(0.12, 0.13, 0.15))
	_quader(Vector3(0.012, 0.012, 0.006), Vector3(x1 + lf * 0.42, y - r * 0.4, z + r * 0.80), Color(0.35, 0.95, 0.45))
	# Der Schlauch: lauter Ringe, in einem Bogen zur Öffnung rechts oben.
	var a := Vector3(x1 + lf, y, z)
	var e2 := Vector3(b - 0.02, minf(y, h * 0.86), -t * 0.45)
	var m := Vector3(lerpf(a.x, e2.x, 0.65), y, z)
	var alt := a
	var ringe := maxi(6, roundi(a.distance_to(e2) / 0.022))
	for i in range(1, ringe + 1):
		var k := float(i) / ringe
		var p := a.lerp(m, k).lerp(m.lerp(e2, k), k)
		_rohr(alt, p, r * (0.60 if i % 2 == 0 else 0.68), SILBER if i % 2 == 0 else Color(0.47, 0.49, 0.51), 10, -1.0, false)
		alt = p
	# Gurte.
	for q in [x0 + lang * 0.2, x0 + lang * 0.8]: _quader(Vector3(0.018, 0.05 + r, 0.004), Vector3(q, h - 0.03 - (0.05 + r) * 0.5, z + r * 0.9), Color(0.16, 0.17, 0.19))
	_dach.append(_fertig(self, null, false))
	# Ventilator an der rechten hinteren Stange, schaut zur Mitte.
	var v := Node3D.new()
	add_child(v)
	v.position = Vector3(b - 0.09, h * 0.60, -t + 0.10)
	v.rotation.y = -PI * 0.25
	_ventilator(v, clampf(0.075 * gross, 0.06, 0.11))

func _ventilator(v: Node3D, r: float) -> void:
	_an()
	_quader(Vector3(0.03, 0.05, 0.06), Vector3(0, -r * 0.2, -0.055), GUMMI)
	_rohr(Vector3(0, 0, -0.05), Vector3(0, 0, -0.005), r * 0.34, GUMMI, 10)
	# Korb: zwei Ringe und Speichen.
	for q in 16:
		var w0 := TAU * q / 16.0
		var w1 := TAU * (q + 1) / 16.0
		for z in [-0.012, 0.034]: _rohr(Vector3(cos(w0) * r, sin(w0) * r, z), Vector3(cos(w1) * r, sin(w1) * r, z), 0.004, Color(0.24, 0.25, 0.27), 4, -1.0, false)
		if q % 2 == 0: _rohr(Vector3(cos(w0) * r * 0.2, sin(w0) * r * 0.2, 0.042), Vector3(cos(w0) * r, sin(w0) * r, 0.034), 0.0018, Color(0.30, 0.31, 0.33), 3, -1.0, false)
	_fertig(v)
	_fluegel = Node3D.new()
	v.add_child(_fluegel)
	_an()
	for i in 3:
		var w := TAU * i / 3.0
		var u := Vector3(cos(w), sin(w), 0)
		var q := Vector3(-sin(w), cos(w), 0)
		_flaeche(u * r * 0.15 - q * r * 0.12, u * r * 0.88 - q * r * 0.34, u * r * 0.92 + q * r * 0.24 + Vector3(0, 0, 0.018), u * r * 0.15 + q * r * 0.14 + Vector3(0, 0, 0.012), Color(0.60, 0.72, 0.76))
		_flaeche(u * r * 0.15 + q * r * 0.14 + Vector3(0, 0, 0.012), u * r * 0.92 + q * r * 0.24 + Vector3(0, 0, 0.018), u * r * 0.88 - q * r * 0.34, u * r * 0.15 - q * r * 0.12, Color(0.60, 0.72, 0.76))
	_rohr(Vector3(0, 0, -0.004), Vector3(0, 0, 0.026), r * 0.18, Color(0.85, 0.86, 0.84), 8)
	_fertig(_fluegel)

func _raum() -> void:
	var b := masse.x * 0.5
	var h := masse.y
	var t := masse.z * 0.5
	for w in [["hinten", Vector3(0, 0, -t), Vector3(0, 0, -1), b * 2.0], ["links", Vector3(-b, 0, 0), Vector3(-1, 0, 0), t * 2.0], ["rechts", Vector3(b, 0, 0), Vector3(1, 0, 0), t * 2.0]]:
		var x := _wand(w[0], w[1], w[2], w[3])
		var quer: Vector3 = x[2]
		# Sockelleiste.
		_quader(quer.abs() * w[3] + Vector3(0, 0.08, 0) + w[2].abs() * 0.02, w[1] + Vector3(0, 0.04, 0) - w[2] * 0.012, Color(0.24, 0.26, 0.26))
		if w[0] == "links":
			# Die Tür, 80 x 200, mit Rahmen und Klinke.
			var o := Vector3(-b + 0.012, 1.0, t * 0.35)
			_quader(Vector3(0.03, 2.06, 0.92), o + Vector3(0, 0.02, 0), Color(0.34, 0.36, 0.36))
			_quader(Vector3(0.04, 1.98, 0.80), o, Color(0.55, 0.47, 0.36))
			for q in [0.52, -0.42]: _quader(Vector3(0.046, 0.62, 0.52), o + Vector3(0, q, 0), Color(0.48, 0.405, 0.31))
			_quader(Vector3(0.05, 0.10, 0.03), o + Vector3(0.01, 0.02, 0.33), Color(0.75, 0.76, 0.74))
			_quader(Vector3(0.03, 0.02, 0.11), o + Vector3(0.05, 0.04, 0.29), Color(0.75, 0.76, 0.74))
		elif w[0] == "hinten":
			# Klimagerät, Thermometer und Schaltkasten.
			_quader(Vector3(0.80, 0.27, 0.19), Vector3(b * 0.45, h - 0.32, -t + 0.10), Color(0.80, 0.82, 0.81))
			_quader(Vector3(0.74, 0.05, 0.02), Vector3(b * 0.45, h - 0.425, -t + 0.195), Color(0.22, 0.24, 0.25))
			_quader(Vector3(0.05, 0.016, 0.01), Vector3(b * 0.45 + 0.30, h - 0.27, -t + 0.198), Color(0.35, 0.95, 0.45))
			_quader(Vector3(0.24, 0.32, 0.08), Vector3(-b * 0.72, 1.45, -t + 0.045), Color(0.38, 0.41, 0.43))
			_quader(Vector3(0.18, 0.10, 0.01), Vector3(-b * 0.72, 1.52, -t + 0.088), Color(0.12, 0.13, 0.15))
			for i in 4: _quader(Vector3(0.018, 0.018, 0.008), Vector3(-b * 0.72 - 0.06 + i * 0.04, 1.38, -t + 0.09), [Color(0.35, 0.95, 0.45), Color(0.35, 0.95, 0.45), Color(1.0, 0.75, 0.2), Color(0.45, 0.46, 0.48)][i])
		_fertig(x[0])
		_an()
		_quader(quer.abs() * (w[3] + 0.16) + Vector3(0, 0.10, 0) + w[2].abs() * 0.08, w[1] + Vector3(0, 0.0, 0) + w[2] * 0.045, Color(0.20, 0.215, 0.22))
		_fertig(x[1])
	_an()
	# Mauerkrone: der Schnitt durch die Wand, damit man sieht, dass der Raum weitergeht.
	for w in [[Vector3(b * 2.0 + 0.16, 0.05, 0.08), Vector3(0, h, -t - 0.04)], [Vector3(0.08, 0.05, t * 2.0), Vector3(-b - 0.04, h, 0)], [Vector3(0.08, 0.05, t * 2.0), Vector3(b + 0.04, h, 0)]]: _quader(w[0], w[1], Color(0.24, 0.26, 0.265))
	# Schienen unter der Decke, daran hängen die Lampen.
	for q in _balken(): _quader(Vector3(b * 2.0, 0.035, 0.035), Vector3(0, h - 0.03, q), STANGE)
	_dach.append(_fertig(self))
	_technik(b, h, t)

func _haenge_lampen() -> void:
	_lampe = Node3D.new()
	_seile = Node3D.new()
	add_child(_lampe)
	add_child(_seile)
	_an()
	var m := lampe_masse
	var leisten := maxi(3, roundi(m.x / 0.135))
	for o in orte:
		for i in leisten:
			var x: float = o.x + ((i + 0.5) / leisten - 0.5) * m.x
			_quader(Vector3(0.042, 0.022, m.y), Vector3(x, 0.016, o.y), Color(0.33, 0.35, 0.37))
		for s in [-1.0, 1.0]: _quader(Vector3(m.x, 0.022, 0.035), Vector3(o.x, 0.036, o.y + s * m.y * 0.30), Color(0.24, 0.25, 0.27))
		# Netzteil mit grüner Lampe.
		_quader(Vector3(minf(0.24, m.x * 0.5), 0.05, 0.085), Vector3(o.x, 0.06, o.y), Color(0.15, 0.16, 0.18))
		_quader(Vector3(0.012, 0.012, 0.008), Vector3(o.x + minf(0.24, m.x * 0.5) * 0.35, 0.065, o.y + 0.046), Color(0.35, 0.95, 0.45))
	_fertig(_lampe)
	_an()
	for o in orte: for i in leisten: _quader(Vector3(0.030, 0.008, m.y - 0.02), Vector3(o.x + ((i + 0.5) / leisten - 0.5) * m.x, 0.002, o.y), Color.WHITE)
	_fertig(_lampe, _dioden)
	# Seile, einen Meter lang gezeichnet und dann gestreckt.
	_an()
	for o in orte: for sx in [-1.0, 1.0]: for s in [-1.0, 1.0]: _rohr(Vector3(o.x + sx * m.x * 0.36, 0, o.y + s * m.y * 0.30), Vector3(o.x + sx * m.x * 0.36, 1, o.y + s * m.y * 0.30), 0.0028, Color(0.75, 0.76, 0.72), 4, -1.0, false)
	_fertig(_seile)

# --- Benutzen ---------------------------------------------------------------------------------------
func lampe_auf(y: float) -> void:
	lampe_y = clampf(y, 0.2, masse.y - 0.12)
	_lampe.position.y = lampe_y
	_seile.position.y = lampe_y + 0.03
	_seile.scale.y = maxf(0.01, masse.y - 0.03 - lampe_y - 0.03)

# Dach und Lampe weg, damit man von oben auf die Pflanzen schauen kann.
func ohne_dach(weg: bool) -> void:
	for d in _dach: d.visible = not weg
	_lampe.visible = not weg
	_seile.visible = not weg

# Eine Figur zum Vergleich, 1,75 m groß. Steht neben dem Zelt und wirft keinen Schatten.
func stelle_person(o: Vector3, f := Color(0.40, 0.45, 0.58)) -> void:
	_an()
	for s in [-1.0, 1.0]:
		_quader(Vector3(0.13, 0.82, 0.16), o + Vector3(s * 0.085, 0.42, 0), f.darkened(0.25))
		_quader(Vector3(0.13, 0.06, 0.26), o + Vector3(s * 0.085, 0.03, 0.05), f.darkened(0.5))
		_rohr(o + Vector3(s * 0.23, 1.40, 0), o + Vector3(s * 0.28, 0.82, 0.03), 0.045, f, 6)
	_quader(Vector3(0.38, 0.60, 0.20), o + Vector3(0, 1.13, 0), f)
	_rohr(o + Vector3(0, 1.42, 0), o + Vector3(0, 1.50, 0), 0.05, f.lightened(0.25), 6)
	_quader(Vector3(0.17, 0.24, 0.19), o + Vector3(0, 1.62, 0), f.lightened(0.25))
	_quader(Vector3(0.19, 0.08, 0.21), o + Vector3(0, 1.72, -0.005), f.darkened(0.45))
	_fertig(self)

# Ein leerer Topf mit Erde, für Vorschauen.
func stelle_topf(o: Vector2, liter: float) -> void:
	var k := _topf(liter)
	_an()
	_rohr(Vector3(o.x, 0.02, o.y), Vector3(o.x, 0.3 * k, o.y), 0.12 * k, Color(0.17, 0.18, 0.2), 12, 0.17 * k, false)
	_rohr(Vector3(o.x, 0.3 * k, o.y), Vector3(o.x, 0.34 * k, o.y), 0.185 * k, Color(0.21, 0.22, 0.245), 12, 0.185 * k, true, Color(0.24, 0.16, 0.10))
	_fertig(self, null, true)

# hell: 0 aus, 1 volle Kraft.
func leuchte(hell: float) -> void: if _dioden: _dioden.albedo_color = Color(0.16, 0.17, 0.18).lerp(licht, clampf(hell, 0.0, 1.0))
func dreh_ventilator(sekunden: float) -> void: if _fluegel: _fluegel.rotation.z -= sekunden * 17.0

# Ein Netz über das ganze Zelt, hoch in Metern über dem Boden. hoch <= 0 nimmt es ab.
var _netz_ist := Vector2(-1, 0)
func netz(hoch: float, masche := 0.08) -> void:
	var soll := Vector2(hoch, masche)
	if soll.is_equal_approx(_netz_ist) and (hoch <= 0.0 or _netz != null): return
	_netz_ist = soll
	if _netz: _netz.free()
	_netz = null
	if hoch <= 0.0: return
	var b := masse.x * 0.5 - 0.03
	var t := masse.z * 0.5 - 0.03
	_an()
	var nx := maxi(2, roundi(b * 2.0 / masche))
	var nz := maxi(2, roundi(t * 2.0 / masche))
	for i in nx + 1: _rohr(Vector3(-b + 2.0 * b * i / nx, hoch, -t), Vector3(-b + 2.0 * b * i / nx, hoch, t), 0.0013, Color(0.88, 0.88, 0.84), 3, -1.0, false)
	for i in nz + 1: _rohr(Vector3(-b, hoch, -t + 2.0 * t * i / nz), Vector3(b, hoch, -t + 2.0 * t * i / nz), 0.0013, Color(0.88, 0.88, 0.84), 3, -1.0, false)
	for s in [-1.0, 1.0]:
		_rohr(Vector3(-b, hoch, s * t), Vector3(b, hoch, s * t), 0.006, Color(0.72, 0.60, 0.38), 6)
		_rohr(Vector3(s * b, hoch, -t), Vector3(s * b, hoch, t), 0.006, Color(0.72, 0.60, 0.38), 6)
	_netz = _fertig(self)

# Wände, die zwischen Kamera und Pflanzen stehen, verschwinden bis auf ihren Saum.
func sieh_von(kamera: Vector3) -> void:
	var k := global_transform.affine_inverse() * kamera
	for n in _waende:
		var w: Array = _waende[n]
		var an: bool = k.dot(w[2]) < float(w[3]) + 0.02
		if w[0].visible != an: w[0].visible = an
		w[1].visible = not offen
	for v in _vorn: v.visible = not offen

# Wie weit die Kamera weg muss, damit alles ins Bild passt, egal wie das Zelt gerade gedreht ist.
# seite: Breite durch Höhe vom Bild. rand: so viel bleibt ringsum frei.
func abstand(fov: float, seite: float, neigung: float, mitte: Vector3, rand := 0.06, alle := true) -> float:
	var th := tan(deg_to_rad(fov * 0.5)) * (1.0 - rand)
	var tw := th * seite
	var weit := 0.0
	var ex := 0.03 if art == "zelt" else 0.09
	for w in (12 if alle else 1):
		var d := TAU * w / 12.0
		for sx in [-1.0, 1.0]: for sz in [-1.0, 1.0]: for y in [0.0, masse.y]:
			var p := Vector3(sx * (masse.x * 0.5 + ex), y, sz * (masse.z * 0.5 + ex)).rotated(Vector3.UP, d) - mitte
			var vor := p.y * sin(neigung) + p.z * cos(neigung)
			var hoch := p.y * cos(neigung) - p.z * sin(neigung)
			weit = maxf(weit, maxf(absf(p.x) / tw, absf(hoch) / th) + vor)
	return weit
