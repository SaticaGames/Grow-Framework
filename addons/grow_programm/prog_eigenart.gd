class_name ProgEigenart
# Was diese eine Pflanze von ihren Geschwistern unterscheidet: ihre Enzyme und Hormone.
# Die Werte kommen aus GrowGenetik.werk(), die Pflanze wächst wirklich danach (GrowAufbau).

# Stoff -> [Name, was viel davon macht, was wenig davon macht]
const INFO := {
	"auxin": ["Auxin", "die Spitze hält die Seitentriebe klein", "sie verzweigt sich früh"],
	"cytokinin": ["Cytokinin", "sie treibt viele Seitentriebe", "sie treibt wenige Seitentriebe"],
	"gibberellin": ["Gibberellin", "sie streckt sich stark", "sie bleibt gedrungen"],
	"rubisco": ["RuBisCO", "jedes Blatt macht mehr Zucker", "jedes Blatt macht weniger Zucker"],
	"atmung": ["Atmung", "sie verbraucht mehr Zucker für sich selbst", "sie kommt mit wenig Zucker aus"],
	"chlorophyll": ["Chlorophyll", "dunkle Blätter, nutzt schwaches Licht besser", "hellgrüne Blätter"],
	"lignin": ["Lignin", "sie verholzt früh und lässt sich nur kurz biegen", "sie bleibt lange biegsam"],
	"anthocyan": ["Anthocyan", "rötliche Stiele", "grüne Stiele"],
	"winkel": ["Winkel der Zweige", "die Zweige stehen weit ab", "die Zweige stehen steil"],
	"blattbreite": ["Breite der Blattfinger", "breite Finger", "schmale Finger"],
	"dichte": ["Dichte der Blüten", "feste, enge Blüten", "lockere Blüten"]}

# Die auffälligsten zuerst: gemessen daran, wie weit Geschwister sonst auseinanderliegen.
static func rangfolge(w: Dictionary) -> Array:
	var l := INFO.keys()
	l.sort_custom(func(a, b): return _weit(a, w) > _weit(b, w))
	return l
static func _weit(s: String, w: Dictionary) -> float: return absf(float(w[s]) - 1.0) / float(GrowGenetik.WERK[s])

static func satz(w: Dictionary) -> String:
	var l := []
	for s in rangfolge(w).slice(0, 3): if _weit(s, w) > 0.45: l.append(INFO[s][1 if w[s] > 1.0 else 2])
	if l.is_empty(): return "Ganz nah am Durchschnitt ihrer Sorte."
	var t: String = ", ".join(l)
	return t[0].to_upper() + t.substr(1) + "."

static func baue(seite: ProgBlick, k: VBoxContainer, genom: Dictionary, kurz := false) -> void:
	if genom.is_empty(): return
	var w := GrowGenetik.werk(genom)
	k.add_child(seite.text(satz(w), ProgBlick.GELB))
	for s in (rangfolge(w).slice(0, 5) if kurz else INFO.keys()):
		var v := seite.stil.stapel(2)
		k.add_child(v)
		var h := seite.stil.reihe(8)
		v.add_child(h)
		h.add_child(seite.text(INFO[s][0]))
		h.add_child(seite.stil.text("%d %%" % roundi(w[s] * 100.0), ProgBlick.PAPIER, 0, false, false))
		var b := Control.new()
		b.custom_minimum_size.y = 14
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(b)
		var wert: float = clampf((w[s] - 1.0) / 0.5, -1.0, 1.0)
		b.draw.connect(func():
			var m := roundf(b.size.x * 0.5)
			b.draw_rect(Rect2(0, 4, b.size.x, 6), ProgAussehen.SPUR)
			b.draw_rect(Rect2(minf(m, m + wert * m), 2, maxf(absf(wert) * m, 3.0), 10), ProgAussehen.WICHTIG)
			b.draw_rect(Rect2(m - 1, 0, 3, 14), ProgAussehen.PAPIER))
		if absf(wert) > 0.12: v.add_child(seite.text(INFO[s][1 if wert > 0.0 else 2], ProgBlick.LEISE))
	k.add_child(seite.text("100 % ist der Durchschnitt der Sorte, der Balken zeigt die Abweichung. Danach wächst sie im Modell wirklich. In welche Richtung diese Stoffe wirken, ist belegt. Wie stark sie bei Cannabis streuen, ist geschätzt.", ProgBlick.LEISE))
