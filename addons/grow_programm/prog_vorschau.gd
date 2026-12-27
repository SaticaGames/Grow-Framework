class_name ProgVorschau
extends TextureRect
# Ein Bild vom leeren Zelt in echter Größe, mit Töpfen und einer Figur zum Vergleich.
# Gemalt wird nur, wenn sich etwas ändert.

var _kammer := ProgKammer.new()
var _alt := ""

func _init() -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size.y = 260
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	_kammer.baue(240, 130)
	add_child(_kammer)
	_kammer.render_target_update_mode = SubViewport.UPDATE_ONCE
	texture = _kammer.get_texture()
	resized.connect(func():
		_kammer.size = Vector2i(maxi(80, int(size.x / 2.0)), maxi(80, int(size.y / 2.0)))
		_alt = "")

var _z := {}
var _n := 1
var _topf := 11.0
func zeige(z: Dictionary, n: int, topf: float) -> void:
	_z = z; _n = n; _topf = topf

func _process(_d: float) -> void:
	if not is_visible_in_tree() or _z.is_empty(): return
	var k := str(_z, _n, _topf, _kammer.size)
	if k == _alt: return
	_alt = k
	var orte := GrowZelt.plaetze(_n, _z.b, _z.t)
	_kammer.stelle_zelt(_z, _topf, orte)
	for o in orte: _kammer.zelt.stelle_topf(o, _topf)
	var weg: float = _z.b * 0.5 + 0.42
	_kammer.zelt.stelle_person(Vector3(weg, 0, _z.t * 0.5 - 0.1))
	_kammer.zelt.leuchte(1.0)
	_kammer.licht(700.0)
	_kammer.zeige("zelt")
	_kammer.blick_zelt(float(_z.h) - ProgSim.OBEN_WEG, deg_to_rad(16.0))
	# Platz für die Figur rechts.
	var m := _kammer.zelt.masse
	var seite := float(_kammer.size.x) / _kammer.size.y
	var th := tan(deg_to_rad(_kammer.kamera.fov * 0.5))
	var breit: float = m.x + 0.95 + m.z * 0.3
	var weit := maxf(maxf(m.y, 1.85) * 0.58 / th, breit * 0.56 / (th * seite)) + m.z * 0.5
	var ziel := Vector3(0.30, maxf(m.y, 1.8) * 0.5 - 0.02, 0)
	_kammer.kamera.position = ziel + Vector3(0, sin(0.2), cos(0.2)) * weit
	_kammer.kamera.look_at(ziel)
	_kammer.zelt.sieh_von(_kammer.kamera.global_position)
	_kammer.render_target_update_mode = SubViewport.UPDATE_ONCE
