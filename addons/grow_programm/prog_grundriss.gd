class_name ProgGrundriss
extends Control
# Das Zelt von oben, maßstabsgerecht: Töpfe, Lampen und die Tür unten. Mit Pflanzen lässt sich eine antippen.

signal gewaehlt(nr: int)
var b := 1.0
var t := 1.0
var topf := 11.0
var orte := []
var werte := []          # je Pflanze {"text", "farbe", "breit"}: was darunter steht, Farbe und Breite der Krone in m
var wahl := -1
var schrift: Font

func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size.y = 220
	resized.connect(_passe_an)

func zeige(b_: float, t_: float, topf_: float, orte_: Array, werte_ := [], wahl_ := -1) -> void:
	b = b_; t = t_; topf = topf_; orte = orte_; werte = werte_; wahl = wahl_
	mouse_filter = Control.MOUSE_FILTER_PASS if not werte.is_empty() else Control.MOUSE_FILTER_IGNORE
	_passe_an()
	queue_redraw()
func _passe_an() -> void: custom_minimum_size.y = clampf(size.x * t / maxf(b, 0.1), 130.0, 300.0) + 30.0
func _mass() -> float: return minf((size.x - 16.0) / b, (size.y - 46.0) / t)
func _ort(o: Vector2) -> Vector2: return Vector2(size.x * 0.5, 8.0 + t * _mass() * 0.5) + o * _mass()

func _rund(m: Vector2, r: float, f: Color, nur := Rect2(-9999, -9999, 99999, 99999)) -> void:
	# In Stufen statt glatt, damit es zu den anderen Pixeln passt.
	var s := 4.0
	var y := -r
	while y < r:
		var x := floorf(sqrt(maxf(r * r - (y + s * 0.5) * (y + s * 0.5), 0.0)) / s) * s
		if x > 0.0: draw_rect(Rect2(m.x - x, m.y + y, x * 2.0, s).intersection(nur), f)
		y += s

func _draw() -> void:
	var m := _mass()
	var r := Rect2(_ort(Vector2(-b, -t) * 0.5), Vector2(b, t) * m)
	draw_rect(r.grow(4.0), ProgAussehen.RAND)
	draw_rect(r, ProgAussehen.EINGABE)
	# Raster von 20 cm, damit man Abstände schätzen kann.
	var schritt := 0.2 if b * t < 5.0 else 0.5
	var x := schritt
	while x < b - 0.01:
		draw_rect(Rect2(r.position.x + x * m - 1.0, r.position.y, 2.0, r.size.y), Color(ProgAussehen.FELD, 0.8))
		x += schritt
	x = schritt
	while x < t - 0.01:
		draw_rect(Rect2(r.position.x, r.position.y + x * m - 1.0, r.size.x, 2.0), Color(ProgAussehen.FELD, 0.8))
		x += schritt
	var la := GrowZelt.lampen(b, t)
	for o in la.orte:
		var q := Rect2(_ort(o) - la.masse * m * 0.5, la.masse * m)
		draw_rect(q, Color(ProgAussehen.WICHTIG, 0.16))
		draw_rect(q, Color(ProgAussehen.WICHTIG, 0.7), false, 2.0)
	# Die Tür: unten offen.
	draw_rect(Rect2(r.position.x + r.size.x * 0.2, r.end.y - 1.0, r.size.x * 0.6, 6.0), ProgAussehen.LEISE)
	var rad := GrowZelt.topf_breit(topf) * 0.5 * m
	for i in orte.size():
		var o := _ort(orte[i])
		if i < werte.size(): _rund(o, clampf(float(werte[i].breit) * 0.5 * m, 6.0, r.size.x * 0.5), Color(werte[i].farbe, 0.45), r)
		if i == wahl: _rund(o, rad + 8.0, ProgAussehen.WICHTIG)
		_rund(o, rad, ProgAussehen.SOCKEL)
		_rund(o, rad * 0.78, Color(0.36, 0.25, 0.16))
		if schrift == null or orte.size() < 2 and werte.is_empty(): continue
		var g := ProgAussehen.KLEIN
		var n := str(i + 1)
		var w := schrift.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x
		draw_string(schrift, o + Vector2(-w * 0.5, g * 0.32), n, HORIZONTAL_ALIGNMENT_LEFT, -1, g, Color("fff6ea"))
	if schrift: draw_string(schrift, Vector2(0, size.y - 6.0), ("%d cm breit, %d cm tief" % [roundi(b * 100.0), roundi(t * 100.0)] if maxf(b, t) < 2.5 else "%s m breit, %s m tief" % [GrowStil.komma(b), GrowStil.komma(t)]), HORIZONTAL_ALIGNMENT_CENTER, size.x, ProgAussehen.KLEIN, ProgAussehen.LEISE)

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	var wer := -1
	var gut := 60.0
	for i in orte.size():
		var d: float = _ort(orte[i]).distance_to(e.position)
		if d < gut:
			gut = d
			wer = i
	if wer >= 0: gewaehlt.emit(wer)
