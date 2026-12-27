class_name ProgFormel
extends Control
# Eine Reaktionsgleichung oder eine einzelne Summenformel, mit tiefgestellten Zahlen. Die Schrift
# kennt keine kleinen Ziffern, darum wird hier selbst gemalt und umgebrochen.

var _reaktion := {}
var _stoff := ""
var groesse := ProgAussehen.TEXT
var farbe := ProgAussehen.PAPIER
var _stuecke := []        # [[Text, tief 0/1/-1, Farbe], ...] je Block, Blöcke bleiben zusammen

static func gleichung(re: Dictionary, gr := ProgAussehen.TEXT) -> ProgFormel:
	var f := ProgFormel.new()
	f.groesse = gr
	f.setze(re)
	return f
static func formel(stoff: String, gr := ProgAussehen.TEXT, f_ := ProgAussehen.GELB) -> ProgFormel:
	var f := ProgFormel.new()
	f.groesse = gr
	f.farbe = f_
	f._stuecke = [f._block(stoff, f_)]
	f._mass()
	return f

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resized.connect(_mass)

func setze(re: Dictionary) -> void:
	_stuecke = []
	for seite in [re.l, re.r]:
		if seite == re.r: _stuecke.append([["->", 0, ProgAussehen.GELB]])
		for i in seite.size():
			var b := _block(seite[i][1], farbe)
			if seite[i][0] > 1: b.push_front([str(seite[i][0]) + " ", 0, ProgAussehen.GELB])
			if i > 0: b.push_front(["+ ", 0, ProgAussehen.LEISE])
			_stuecke.append(b)
	_mass()

func _block(stoff: String, f: Color) -> Array:
	var b := []
	var wort := ""
	for c in String(GrowChemie.STOFFE[stoff][1]):
		var z: bool = c >= "0" and c <= "9"
		if b.is_empty() or (b[-1][1] == 1) != z: b.append(["", 1 if z else 0, f])
		b[-1][0] += c
	var q: int = GrowChemie.STOFFE[stoff][2]
	if q != 0: b.append([("2" if absi(q) == 2 else "") + ("+" if q > 0 else "−"), -1, f])
	return b

func _schrift() -> Font: return GrowStil.an().textschrift if GrowStil.an().textschrift else ThemeDB.fallback_font
func _gr(tief: int) -> int: return groesse if tief == 0 else roundi(groesse * 0.68)
func _breit(b: Array) -> float:
	var x := 0.0
	for s in b: x += 34.0 if s[0] == "->" else _schrift().get_string_size(s[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _gr(s[1])).x + (1.0 if s[1] != 0 else 0.0)
	return x
func _mass() -> void:
	var x := 0.0
	var zeilen := 1
	for b in _stuecke:
		var w := _breit(b)
		if x > 0.0 and x + w > maxf(size.x, 60.0):
			x = 0.0
			zeilen += 1
		x += w + 9.0
	var h := zeilen * groesse * 1.35
	if absf(custom_minimum_size.y - h) > 0.5: custom_minimum_size.y = h
	queue_redraw()

func _draw() -> void:
	var x := 0.0
	var y := groesse * 1.0
	for b in _stuecke:
		var w := _breit(b)
		if x > 0.0 and x + w > maxf(size.x, 60.0):
			x = 0.0
			y += groesse * 1.35
		for s in b:
			if s[0] == "->":
				var m := roundf(y - groesse * 0.32)
				draw_rect(Rect2(x + 2, m, 24, 3), s[2])
				for k in 4: draw_rect(Rect2(x + 17 + k * 3, m - 9 + k * 3, 3, 21 - k * 6), s[2])
				x += 34.0
				continue
			var dy: float = groesse * (0.18 if s[1] == 1 else (-0.32 if s[1] == -1 else 0.0))
			draw_string(_schrift(), Vector2(x, y + dy), s[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _gr(s[1]), s[2])
			x += _schrift().get_string_size(s[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _gr(s[1])).x + (1.0 if s[1] != 0 else 0.0)
		x += 9.0
