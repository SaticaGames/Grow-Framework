class_name ProgRat
extends ProgBlick
# Soll ich ...? Frage antippen, ein paar Angaben, klare Antwort mit Grund.
var _k: VBoxContainer
const FARBE := {"ja": GRUEN, "warte": GELB, "nein": ROT, "egal": BLAU}

func baue() -> void:
	add_child(kopf("Soll ich ...?"))
	_k = stil.stapel(12)
	add_child(_k)
	_start()

func _start() -> void:
	neu_von_oben(_k)
	_k.add_child(text("Tipp auf deine Frage. Dann ein paar Angaben, und du bekommst eine Antwort mit Grund.", LEISE))
	var r := reihen(_k, 1)
	for f in GrowRat.FRAGEN:
		var id: String = f
		knopf(r, GrowRat.FRAGEN[id][0], func(): _frage(id))

func _frage(id: String) -> void:
	neu_von_oben(_k)
	knopf(_k, "Andere Frage", _start)
	var a := {}
	var erg := kasten(_k)
	var tu := func():
		leer(erg)
		var r := GrowRat.antworte(id, a)
		erg.add_child(text(GrowRat.FRAGEN[id][0], LEISE))
		erg.add_child(stil.text(r.satz, FARBE[r.ampel], 32))
		erg.add_child(text(r.grund))
	var k := kasten(_k, "Deine Pflanze")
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
