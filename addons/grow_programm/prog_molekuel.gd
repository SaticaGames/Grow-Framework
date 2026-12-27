class_name ProgMolekuel
extends Control
# Ein Molekül, Atom für Atom, zum Drehen. Die Lage der Atome steht in GrowMolekuele.

const FARBE := {"H": Color("f2f0e6"), "C": Color("5d6270"), "O": Color("e5533d"), "N": Color("4f7dff"), "P": Color("f29a2e"), "S": Color("f2d43c"), "Mg": Color("5fd06a"), "K": Color("a86be0"), "Ca": Color("9ad14b"), "Fe": Color("c9743a")}
const GROSS := {"H": 0.32, "C": 0.52, "O": 0.50, "N": 0.51, "P": 0.62, "S": 0.62, "Mg": 0.72, "K": 0.8, "Ca": 0.75, "Fe": 0.7}
var stoff := ""
var mit_h := true
var dreht := true
var winkel := 0.4
var kippe := 0.35
var _a := []
var _o := PackedVector3Array()
var _b := []
var _weit := 1.0
var _zieht := false

func _init() -> void:
	custom_minimum_size.y = 300
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_PASS
	clip_contents = true

func zeige(id: String) -> void:
	stoff = id
	_a = []
	_o = PackedVector3Array()
	_b = GrowMolekuele.BAU[id].b
	var a: Array = GrowMolekuele.BAU[id].a
	for i in range(0, a.size(), 4):
		_a.append(a[i])
		_o.append(Vector3(a[i + 1], a[i + 2], a[i + 3]))
	# Die lange Achse waagerecht, damit das Bild gefüllt ist.
	_leg_quer()
	_weit = 0.8
	for p in _o: _weit = maxf(_weit, p.length() + 0.7)
	queue_redraw()

func _leg_quer() -> void:
	var lang := Vector3.RIGHT
	var weit := 0.0
	for p in _o: if p.length() > weit:
		weit = p.length()
		lang = p.normalized()
	if weit < 0.1 or absf(lang.x) > 0.999: return
	var q := Quaternion(lang, Vector3.RIGHT)
	for i in _o.size(): _o[i] = q * _o[i]

func _process(d: float) -> void:
	if not dreht or _zieht or not is_visible_in_tree(): return
	winkel += d * 0.5
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: _zieht = e.pressed
	elif e is InputEventMouseMotion and _zieht:
		winkel += e.relative.x * 0.012
		kippe = clampf(kippe + e.relative.y * 0.012, -1.5, 1.5)
		queue_redraw()
		accept_event()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), ProgAussehen.EINGABE)
	if _a.is_empty(): return
	# Gedreht wird um die lange Achse und ein wenig hin und her: So bleibt es groß im Bild.
	var dreh := Basis(Vector3.RIGHT, winkel) if _weit > 4.0 else Basis(Vector3.UP, winkel)
	dreh = Basis(Vector3.UP, sin(winkel * 0.35) * 0.45 if _weit > 4.0 else 0.0) * Basis(Vector3.RIGHT, kippe) * dreh
	var p := PackedVector3Array()
	var quer := 0.5
	var hoch := 0.5
	for v in _o:
		var q := dreh * v
		p.append(q)
	for v in _o:
		quer = maxf(quer, v.length())
		hoch = maxf(hoch, Vector2(v.y, v.z).length() if _weit > 4.0 else v.length())
	var gr := minf(size.x * 0.5 / (quer + 0.7), size.y * 0.5 / (hoch * 1.12 + 0.9))
	var m := size * 0.5
	var ding := []
	for i in _a.size(): if mit_h or _a[i] != "H" or _a.size() < 6: ding.append([p[i].z, 0, i])
	for i in range(0, _b.size(), 3):
		if not mit_h and _a.size() >= 6 and (_a[_b[i]] == "H" or _a[_b[i + 1]] == "H"): continue
		ding.append([(p[_b[i]].z + p[_b[i + 1]].z) * 0.5 - 0.2, 1, i])
	ding.sort_custom(func(x, y): return x[0] < y[0])
	for x in ding:
		var tief: float = clampf(remap(x[0], -_weit * 0.6, _weit * 0.6, 0.55, 1.0), 0.5, 1.0)
		if x[1] == 1:
			var a := m + Vector2(p[_b[x[2]]].x, -p[_b[x[2]]].y) * gr
			var b := m + Vector2(p[_b[x[2] + 1]].x, -p[_b[x[2] + 1]].y) * gr
			var n: int = _b[x[2] + 2]
			var s := (b - a).orthogonal().normalized() * maxf(gr * 0.11, 2.0)
			for k in n: draw_line(a + s * (k * 2 - n + 1), b + s * (k * 2 - n + 1), Color("aeb4c4").darkened(1.0 - tief), maxf(gr * 0.12, 2.0))
		else:
			var e: String = _a[x[2]]
			var o := m + Vector2(p[x[2]].x, -p[x[2]].y) * gr
			var r: float = GROSS[e] * gr * (0.92 + 0.08 * tief)
			var f: Color = FARBE[e].darkened(1.0 - tief)
			draw_circle(o, r + 1.5, Color(0, 0, 0, 0.55))
			draw_circle(o, r, f.darkened(0.25))
			draw_circle(o - Vector2(r, r) * 0.13, r * 0.8, f)
			draw_circle(o - Vector2(r, r) * 0.34, r * 0.24, f.lightened(0.55))
