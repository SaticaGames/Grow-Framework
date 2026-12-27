class_name FilmBasis
extends Control
# Was jedes Reel braucht: Bildzähler, Farben, Schrift. Eine Vorlage erbt davon und füllt
# _regie() (was passiert) und _male() (was darüber steht).

const FPS := 30.0
const B := 1080.0
const BLAU := Color("8cc7d9")
const GELB := Color("ffc14d")
const PAPIER := Color("f1eee2")
const LEISE := Color("a3aa9f")
const GRUND := Color("121612")
const ROT := Color("ff7d5c")

@export var schluss_nach_film := true
# Im Programm bestimmt ProgReel, wann das nächste Bild dran ist.
var von_hand := false

var schrift: Font = load("res://schrift/jersey-15.ttf")
var _oben: Control
var bild := 0
var T := {}
var gesamt := 0.0

func _regie() -> void: pass
func _male() -> void: pass

func _malschicht() -> void:
	_oben = Control.new()
	_oben.set_anchors_preset(Control.PRESET_FULL_RECT)
	_oben.draw.connect(_male)
	add_child(_oben)

func _process(_d: float) -> void:
	if von_hand: return
	if bild / FPS >= gesamt:
		if schluss_nach_film: get_tree().quit()
		set_process(false)
		return
	_regie()
	bild += 1

func bilder() -> int: return ceili(gesamt * FPS)
func schritt() -> void:
	_regie()
	if _oben: _oben.queue_redraw()
	bild += 1

func zeit() -> float: return bild / FPS
func _sanft(a: float, b: float, t: float) -> float: return smoothstep(a, b, t)

static func speichere(name: String, zeilen: PackedStringArray) -> void:
	var pfad := "res://ausgabe/" + name
	if not OS.has_feature("editor"): pfad = "user://" + name
	var f := FileAccess.open(pfad, FileAccess.WRITE)
	if f:
		f.store_string("\n".join(zeilen) + "\n")
		print("Texte geschrieben: ", ProjectSettings.globalize_path(pfad))

# --- Malen ----------------------------------------------------------------------
static func zahl(x: float, n := 0) -> String: return (("%." + str(n) + "f") % x).replace(".", ",")

func _breit(t: String, g: int) -> float: return schrift.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x

func _text(t: String, x: float, y: float, g: int, f := PAPIER, wo := 0, rand := 0) -> void:
	# wo: 0 links, 1 mittig, 2 rechts. y ist die Grundlinie.
	var p := Vector2(x - _breit(t, g) * wo * 0.5, y)
	if rand > 0:
		var r := GRUND
		r.a = f.a
		_oben.draw_string_outline(schrift, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, g, rand, r)
	_oben.draw_string(schrift, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, g, f)

func _pass(t: String, g: int, platz: float) -> int:
	while g > 20 and _breit(t, g) > platz: g -= 2
	return g

func _seh(f: Color, a: float) -> Color: return Color(f.r, f.g, f.b, clampf(a, 0.0, 1.0))

