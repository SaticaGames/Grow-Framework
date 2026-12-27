class_name ProgRat
extends ProgBlick
# Soll ich ...? Frage antippen, ein paar Angaben, klare Antwort mit Grund.
var _k: Container
var _id := ""
const FARBE := {"ja": GRUEN, "warte": GELB, "nein": ROT, "egal": BLAU}

func baue() -> void:
	add_child(kopf("Soll ich ...?"))
	_k = seite()
	_start()

func umbau() -> void: _start()
func zurueck() -> bool:
	if breit or _id == "": return false
	_start()
	return true

func _start() -> void:
	# Am PC stehen alle Fragen links und die Antwort daneben. Dann ist immer eine offen.
	if breit:
		_frage(_id if _id != "" else GrowRat.FRAGEN.keys()[0])
		return
	_id = ""
	neu_von_oben(_k)
	_k.add_child(text("Tipp auf deine Frage. Dann ein paar Angaben, und du bekommst eine Antwort mit Grund.", LEISE))
	var r := reihen(_k, 1)
	for f in GrowRat.FRAGEN:
		var id: String = f
		knopf(r, GrowRat.FRAGEN[id][0], func(): _frage(id))

func _frage(id: String) -> void:
	_id = id
	neu_von_oben(_k)
	var ziel: Container = _k
	if breit:
		var t := zwei(_k, 0.24, false, [1, 2])
		var liste := kasten(t[0])
		for f in GrowRat.FRAGEN:
			var n: String = f
			var b := knopf(liste, GrowRat.FRAGEN[n][0], func(): _frage(n), "gewaehlt" if n == id else "still")
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		ziel = t[1]
	else: knopf(_k, "Andere Frage", _start)
	var a := {}
	var erg := kasten(ziel)
	var tu := func():
		leer(erg)
		var r := GrowRat.antworte(id, a)
		erg.add_child(text(GrowRat.FRAGEN[id][0], LEISE))
		erg.add_child(stil.text(r.satz, FARBE[r.ampel], ProgAussehen.ERGEBNIS))
		erg.add_child(text(r.grund))
	var k := kasten(ziel, "Deine Pflanze")
	for x in GrowRat.FRAGEN[id][1]:
		var n: String = x
		var g: Array = GrowRat.ANGABEN[n]
		if g[1] == "ja":
			a[n] = false
			k.add_child(text(g[0]))
			auswahl(k, [[true, "Ja"], [false, "Nein"]], false, func(v): a[n] = v; tu.call(), 2)
		else:
			var z: Array = g[2]
			a[n] = float(z[3])
			regler(k, g[0], z[0], z[1], z[2], z[3], func(v): return "%d%s" % [v, z[4]], func(v): a[n] = v; tu.call())
	tu.call()
