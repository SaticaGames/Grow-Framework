class_name ProgDiagramm
extends Control
# Ein Liniendiagramm über die Tage. Alle Diagramme einer Seite teilen sich den Zeiger: Fährt man in
# einem über Tag 40, zeigen alle Tag 40.
#
# linien: [{"name", "farbe", "punkte" (PackedVector2Array), "zweit" (gestrichelt, der Vergleich)}]
# Eine Achse, eine Einheit. Zwei Größen mit verschiedenen Einheiten sind zwei Diagramme.

signal zeigt(tag: float)        # der Zeiger bewegt sich
signal gewaehlt(tag: float)     # angetippt

var linien := []
var einheit := ""
var stellen := 0
var von_null := true            # false: Die Achse beginnt nahe am kleinsten Wert, etwa bei Temperatur und pH
var gut := Callable()           # Tag -> [von, bis], der gute Bereich als Fläche
var bluete_ab := -1
var marken := []                # [[Tag, Art, Text], ...]
var ende := 10.0
var zeiger := -1.0
var schrift: Font
const LINKS := 58.0
const UNTEN := 30.0
const OBEN := 14.0
const RECHTS := 10.0

func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_PASS
	mouse_exited.connect(func(): zeigt.emit(-1.0))

func flaeche() -> Rect2: return Rect2(LINKS, OBEN, maxf(10.0, size.x - LINKS - RECHTS), maxf(10.0, size.y - OBEN - UNTEN))
func _x(t: float, r: Rect2) -> float: return r.position.x + r.size.x * clampf(t / ende, 0.0, 1.0)

func _gui_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouse) or not Rect2(Vector2.ZERO, size).has_point(ev.position): return
	var r := flaeche()
	var t := clampf(roundf((ev.position.x - r.position.x) / r.size.x * ende), 0.0, ende)
	if ev is InputEventMouseMotion: zeigt.emit(t)
	# Beim Wischen lässt programm.gd den Finger weit draußen los. Das ist kein Tippen.
	elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
		zeigt.emit(t)
		gewaehlt.emit(t)

func stelle_zeiger(t: float) -> void:
	if zeiger == t: return
	zeiger = t
	queue_redraw()

static func wert_am(p: PackedVector2Array, t: float) -> float:
	if p.is_empty() or t < p[0].x - 0.5 or t > p[-1].x + 1.5: return NAN
	return p[clampi(roundi(t - p[0].x), 0, p.size() - 1)].y

# Runde Schritte: 1, 2, 2,5 oder 5 mal eine Zehnerpotenz.
static func schritt(spanne: float, teile: int) -> float:
	var roh := maxf(spanne, 0.000001) / teile
	var z := pow(10.0, floorf(log(roh) / log(10.0)))
	for m in [1.0, 2.0, 2.5, 5.0, 10.0]: if z * m >= roh * 0.999: return z * m
	return z * 10.0

func _grenzen() -> Array:
	var a := INF
	var b := -INF
	for l in linien: for p in l.punkte:
		a = minf(a, p.y)
		b = maxf(b, p.y)
	if a == INF: return [0.0, 1.0, 1.0]
	if gut.is_valid():
		for t in [0.0, ende]:
			var g: Array = gut.call(t)
			if not von_null: a = minf(a, g[0])
			b = maxf(b, minf(g[1], b * 1.5 + 0.1) if von_null else g[1])
	if von_null: a = minf(0.0, a)
	if b - a < 0.0001: b = a + 1.0
	var s := schritt(b - a, 4)
	return [floorf(a / s + 0.001) * s, ceilf(b / s - 0.001) * s, s]

func _draw() -> void:
	var r := flaeche()
	var klein := ProgAussehen.KLEIN
	var gitter := ProgAussehen.EINGABE.lerp(ProgAussehen.LEISE, 0.28)
	draw_rect(r, ProgAussehen.EINGABE)
	var g := _grenzen()
	var y := func(w: float) -> float: return r.end.y - r.size.y * clampf((w - g[0]) / (g[1] - g[0]), 0.0, 1.0)
	# Guter Bereich, er kann mit der Blüte springen
	if gut.is_valid():
		var f := Color(ProgAussehen.GRUEN, 0.16)
		var grenzen := [0.0, float(bluete_ab), ende] if bluete_ab > 0 and bluete_ab < ende else [0.0, ende]
		for i in grenzen.size() - 1:
			var b: Array = gut.call((grenzen[i] + grenzen[i + 1]) * 0.5)
			var o: float = y.call(b[1])
			var u: float = y.call(b[0])
			draw_rect(Rect2(_x(grenzen[i], r), o, _x(grenzen[i + 1], r) - _x(grenzen[i], r), u - o), f)
	var w: float = g[0]
	var n := 0 if g[2] >= 0.999 and is_equal_approx(fmod(g[2], 1.0), 0.0) else (1 if g[2] >= 0.0999 and is_equal_approx(roundf(g[2] * 10.0), g[2] * 10.0) else 2)
	while w <= g[1] + g[2] * 0.01:
		var h: float = y.call(w)
		draw_rect(Rect2(r.position.x, h - 1.0, r.size.x, 1.5), gitter)
		draw_string(schrift, Vector2(0, h + 7), GrowStil.komma(w, n), HORIZONTAL_ALIGNMENT_RIGHT, LINKS - 8.0, klein, ProgAussehen.LEISE)
		w += g[2]
	# Wochen unten. So viele, wie nebeneinander Platz haben.
	var weite := 7.0
	while weite * r.size.x / ende < 62.0: weite *= 2.0
	var t := 0.0
	while t <= ende:
		draw_rect(Rect2(_x(t, r) - 0.75, r.end.y, 1.5, 6), gitter)
		if _x(t, r) < r.end.x - 22.0: draw_string(schrift, Vector2(_x(t, r) - 40.0, r.end.y + 24), "Tag 0" if t == 0.0 else str(int(t)), HORIZONTAL_ALIGNMENT_CENTER, 80, klein, ProgAussehen.LEISE)
		t += weite
	if bluete_ab > 0 and bluete_ab < ende:
		var x := _x(bluete_ab, r)
		var h := r.position.y
		while h < r.end.y:
			draw_rect(Rect2(x - 1.0, h, 2.0, minf(6.0, r.end.y - h)), ProgAussehen.LEISE)
			h += 10.0
		draw_string(schrift, Vector2(x + 7, r.position.y + 18), "Blüte", HORIZONTAL_ALIGNMENT_LEFT, -1, klein, ProgAussehen.LEISE)
	for l in linien:
		var pk := PackedVector2Array()
		for p in l.punkte: pk.append(Vector2(_x(p.x, r), y.call(p.y)))
		if pk.size() < 2: continue
		if l.get("zweit", false): _gestrichelt(pk, l.farbe)
		else: draw_polyline(pk, l.farbe, ProgAussehen.LINIE)
	_marken(r)
	if zeiger >= 0.0 and zeiger <= ende:
		var x := _x(zeiger, r)
		draw_rect(Rect2(x - 1.0, r.position.y, 2.0, r.size.y), ProgAussehen.PAPIER)
		for l in linien:
			var v := wert_am(l.punkte, zeiger)
			if is_nan(v): continue
			var m := Vector2(x, y.call(v))
			draw_rect(Rect2(m - Vector2(7, 7), Vector2(14, 14)), ProgAussehen.EINGABE)
			draw_rect(Rect2(m - Vector2(5, 5), Vector2(10, 10)), l.farbe)

func _gestrichelt(p: PackedVector2Array, f: Color) -> void:
	var rest := 0.0
	var an := true
	for i in p.size() - 1:
		var a := p[i]
		var lang := a.distance_to(p[i + 1])
		var ri := (p[i + 1] - a) / maxf(lang, 0.0001)
		var s := 0.0
		while s < lang:
			var e := minf(lang - s, (10.0 if an else 7.0) - rest)
			if an: draw_line(a + ri * s, a + ri * (s + e), f, 3.0)
			s += e
			rest += e
			if rest >= (10.0 if an else 7.0) - 0.001:
				rest = 0.0
				an = not an

# Kleine Zeichen am oberen Rand: Hier ist etwas passiert.
static func farbe_von(art: String) -> Color: return {"fehler": ProgAussehen.ROT, "warnung": ProgAussehen.GELB, "gut": ProgAussehen.GRUEN}.get(art, ProgAussehen.PAPIER)
func _marken(r: Rect2) -> void:
	for m in marken:
		if float(m[0]) > ende: continue
		draw_rect(Rect2(_x(m[0], r) - 3.0, r.position.y - 11.0, 6, 9), farbe_von(m[1]))
