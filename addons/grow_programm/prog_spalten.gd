class_name ProgSpalten
extends Container
# Legt Kästen in so viele Spalten, wie nebeneinander passen. Auf dem Handy ist das eine, dann
# sieht es aus wie ein einfacher Stapel.
#
# Kästen (PanelContainer) kommen in die gerade kürzeste Spalte. Alles andere, also Überschriften,
# Texte und Reihen, geht über die volle Breite und beginnt einen neuen Abschnitt. Knöpfe, die
# direkt hintereinander kommen, stehen nebeneinander. Mit set_meta("breit", true) geht auch ein
# Kasten über die volle Breite.

var mindest := float(ProgAussehen.SPALTE_MIN)
var hoechstens := 3
var breite_max := 640.0          # ein einzelner Kasten wird nicht breiter
const KNOPF := 300.0
var _hoch := 0.0

func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _notification(was: int) -> void: if was == NOTIFICATION_SORT_CHILDREN: _ordne()
func _get_minimum_size() -> Vector2: return Vector2(0, _hoch)
func _sichtbar() -> Array: return get_children().filter(func(k): return k is Control and k.visible and not k.is_queued_for_deletion() and not k.top_level)
static func _ist_kasten(k: Control) -> bool: return k is PanelContainer and not k.has_meta("breit")

func spalten() -> int: return clampi(int((size.x + ProgAussehen.LUFT) / (mindest + ProgAussehen.LUFT)), 1, hoechstens)

func _ordne() -> void:
	var l := _sichtbar()
	var luft := float(ProgAussehen.LUFT)
	var n := spalten()
	var y := 0.0
	var i := 0
	while i < l.size():
		var k: Control = l[i]
		if n > 1 and _ist_kasten(k):
			# Ein Abschnitt aus Kästen
			var bis := i
			while bis < l.size() and _ist_kasten(l[bis]): bis += 1
			var m := mini(n, bis - i)
			var b := minf((size.x - luft * (m - 1)) / m, breite_max)
			var h := []
			h.resize(m)
			h.fill(y)
			for j in range(i, bis):
				var s := 0
				for q in m: if h[q] < h[s] - 1.0: s = q
				var hoch: float = l[j].get_combined_minimum_size().y
				fit_child_in_rect(l[j], Rect2(s * (b + luft), h[s], b, hoch))
				h[s] += hoch + luft
			y = h.max()
			i = bis
		elif n > 1 and k is Button:
			var x := 0.0
			var hoch := 0.0
			while i < l.size() and l[i] is Button:
				var kn: Control = l[i]
				if x > 0.0 and x + KNOPF > size.x:
					x = 0.0
					y += hoch + luft
				hoch = maxf(hoch, kn.get_combined_minimum_size().y)
				fit_child_in_rect(kn, Rect2(x, y, KNOPF, kn.get_combined_minimum_size().y))
				x += KNOPF + luft
				i += 1
			y += hoch + luft
		else:
			var hoch := k.get_combined_minimum_size().y
			# Fließtext über die ganze Breite liest niemand gern.
			var b := minf(size.x, 900.0) if n > 1 and k is Label else size.x
			fit_child_in_rect(k, Rect2(0, y, b, hoch))
			y += hoch + luft
			i += 1
	y = maxf(0.0, y - luft)
	if absf(y - _hoch) > 0.5:
		_hoch = y
		update_minimum_size()
