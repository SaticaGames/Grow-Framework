class_name GrowUhrBild
extends Control

signal geaendert
var uhr: GrowSchaltuhr
var stunde: Callable
var _malt:= -1

static func neu(u: GrowSchaltuhr, jetzt: Callable, groesse:= 300.0) -> GrowUhrBild:
    var b:= GrowUhrBild.new()
    b.uhr = u
    b.stunde = jetzt
    b.custom_minimum_size = Vector2(groesse, groesse)
    b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    return b
func _process(_d: float) -> void : queue_redraw()
func _mitte() -> Vector2: return size / 2.0
func _r() -> float: return minf(size.x, size.y) / 2.0 - 4.0
static func _ri(h: float) -> Vector2: return Vector2(sin(h / 24.0 * TAU), - cos(h / 24.0 * TAU))


func stift_ort(i: int) -> Vector2: return _mitte() + _ri(i / 2.0 + 0.25) * _r() * 0.86

func _draw() -> void :
    if uhr == null: return
    var m:= _mitte()
    var r:= _r()
    draw_circle(m, r, Color("#d9d5ca"))
    draw_circle(m, r * 0.74, Color("#efece3"))
    var s:= GrowSchaltuhr.FELDER
    for i in s:
        var a:= i / 2.0
        var an:= uhr.stifte[i] == 1
        var q:= PackedVector2Array()
        var innen:= 0.76 if an else 0.8
        for k in 4: q.append(m + _ri(a + 0.04 + k * 0.14) * r * 0.97)
        for k in 4: q.append(m + _ri(a + 0.46 - k * 0.14) * r * innen)
        draw_colored_polygon(q, Color("#f0b020") if an else Color("#4a4c55"))
    for h in 24:
        draw_line(m + _ri(h) * r * 0.74, m + _ri(h) * r * (0.66 if h % 6 == 0 else 0.7), Color("#55524a"), 3.0 if h % 6 == 0 else 1.0)
        if h % 3 == 0:
            var t:= str(h)
            var f:= get_theme_default_font()
            var g:= int(r * 0.13)
            var b:= f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, g)
            draw_string(f, m + _ri(h) * r * 0.55 + Vector2( - b.x / 2.0, g * 0.35), t, HORIZONTAL_ALIGNMENT_LEFT, -1, g, Color("#2a2822"))
    if stunde.is_valid():
        var h: float = stunde.call()
        var an:= uhr.ist_an(h)
        draw_line(m, m + _ri(h) * r * 0.72, Color("#c8321e"), 4.0)
        draw_circle(m, r * 0.16, Color("#ffd24a") if an else Color("#3a3c46"))
        draw_arc(m, r * 0.16, 0, TAU, 32, Color("#55524a"), 2.0)

func _feld(p: Vector2) -> int:
    var d:= p - _mitte()
    if d.length() < _r() * 0.6 or d.length() > _r() * 1.08: return -1
    return posmod(int(floorf(fposmod(atan2(d.x, - d.y), TAU) / TAU * GrowSchaltuhr.FELDER)), GrowSchaltuhr.FELDER)

func _gui_input(e: InputEvent) -> void :
    if uhr == null: return
    if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
        if e.pressed:
            var f:= _feld(e.position)
            if f < 0: return
            _malt = 0 if uhr.stifte[f] else 1
            _stelle(f)
            accept_event()
        else: _malt = -1
    elif e is InputEventMouseMotion and _malt >= 0:
        var f:= _feld(e.position)
        if f >= 0 and uhr.stifte[f] != _malt: _stelle(f)
func _stelle(f: int) -> void :
    uhr.modus = GrowSchaltuhr.Modus.AUTO
    uhr.stift(f, _malt == 1)
    geaendert.emit()
