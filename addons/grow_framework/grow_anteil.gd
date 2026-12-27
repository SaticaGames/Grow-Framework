class_name GrowAnteil
extends Control

# Blatt oder Blüte? 100 Kästchen, jedes ist ein Prozent von allem, was über der Erde steht.
#
#	var a := GrowAnteil.new()
#	a.zeige(pflanze.massen())     # auch mit ernte.massen
#
# Farben und Schrift kommen aus GrowStil. Reihenfolge und Wörter stehen in TEILE.

const TEILE := [["reine_bluete", "Blüte", Color("e8b23c")], ["zuckerblatt", "Zuckerblatt", Color("b9c25a")], ["blatt", "Blatt", Color("4f9a4a")], ["stamm", "Stiel", Color("8a6a48")]]
const SPALTEN := 20
var werte := {}
var _schrift: Font

func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_hoehe)

func _hoehe() -> void: custom_minimum_size.y = _kasten() * 5.0 + 4.0 * float(GrowStil.an().groesse) * 1.45 + 14.0
func _kasten() -> float: return maxf(8.0, floorf(size.x / SPALTEN))

func zeige(m: Dictionary) -> void:
	werte = m
	_hoehe()
	queue_redraw()

# Aufteilung in ganze Prozent, zusammen genau 100.
static func prozent(m: Dictionary) -> Array:
	var oben: float = m.get("oben", 0.0)
	if oben <= 0.001: return [0, 0, 0, 0]
	var l := []
	var rest := []
	var s := 0
	for i in TEILE.size():
		var p: float = float(m.get(TEILE[i][0], 0.0)) / oben * 100.0
		l.append(int(p))
		rest.append([p - int(p), i])
		s += int(p)
	rest.sort_custom(func(a, b): return a[0] > b[0])
	for i in mini(100 - s, 4): l[rest[i][1]] += 1
	return l

func _draw() -> void:
	var st := GrowStil.an()
	var f: Font = st.textschrift if st.textschrift else ThemeDB.fallback_font
	var gr := st.groesse
	var k := _kasten()
	var pro := prozent(werte)
	var n := 0
	for i in TEILE.size():
		for q in int(pro[i]):
			draw_rect(Rect2((n / 5) * k, (n % 5) * k, k - 2.0, k - 2.0), TEILE[i][2])
			n += 1
	while n < 100:
		draw_rect(Rect2((n / 5) * k, (n % 5) * k, k - 2.0, k - 2.0), st.feld)
		n += 1
	var y := k * 5.0 + gr * 1.3
	for i in TEILE.size():
		draw_rect(Rect2(0, y - gr * 0.72, gr * 0.75, gr * 0.75), TEILE[i][2])
		draw_string(f, Vector2(gr * 1.15, y), TEILE[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, gr, st.hell)
		var g: float = werte.get(TEILE[i][0], 0.0)
		draw_string(f, Vector2(size.x * 0.45, y), "%s g" % GrowStil.komma(g, 1), HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.27, gr, st.hell)
		draw_string(f, Vector2(size.x * 0.72, y), "%d %%" % pro[i], HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.28, gr, TEILE[i][2])
		y += gr * 1.45

# Ein Satz dazu, für Menschen.
static func urteil(m: Dictionary, bluete: float) -> String:
	if bluete <= 0.0: return "Noch keine Blüte. Jetzt baut sie Blätter und Stiele, das ist richtig so."
	var h: float = float(m.get("ernteanteil", 0.0)) * 100.0
	if bluete < 0.85: return "Gerade sind %d %% Blüte. Bis zur Ernte wächst der Anteil weiter." % roundi(h)
	if h >= 55.0: return "%d %% Blüte. Gut: Gemessen wurden drinnen 56 bis 73 %%, je nach Licht." % roundi(h)
	return "%d %% Blüte, das ist wenig. Oft war es zu dunkel, oder sie ist lange gewachsen, bevor sie blühen durfte." % roundi(h)
