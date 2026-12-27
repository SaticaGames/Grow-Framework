class_name ProgReife
extends ProgBlick
# Wie lange noch? Kalender, Fäden, Harzköpfe.
var w := {"auto": false, "bluetetag": 49, "wochen": 9.0, "faeden": -1.0, "koepfe": ""}
var _k: Container
var _erg: VBoxContainer

func baue() -> void:
	add_child(kopf("Wie lange noch?"))
	var t := zwei(self, 0.4, true, [1, 2])
	_erg = kasten(t[0])
	_k = t[1]
	_felder()

# Aus dem Tagebuch heraus mit den Werten der Pflanze öffnen.
func fuer(p: Dictionary) -> void:
	w = {"auto": p.auto, "bluetetag": maxi(0, GrowTagebuch.bluetetag(p)), "wochen": float(p.wochen), "faeden": -1.0, "koepfe": ""}
	_felder()

func _felder() -> void:
	leer(_k)
	var a := kasten(_k, "Deine Pflanze")
	auswahl(a, [[false, "Normale Sorte"], [true, "Autoflower"]], w.auto, func(x): w.auto = x; _rechne(), 2)
	regler(a, "Seit den ersten weißen Fäden", 0, 130, 1, w.bluetetag, func(x): return "%d Tage" % x, func(x): w.bluetetag = int(x); _rechne())
	regler(a, "Blütezeit laut Packung", 6, 16, 0.5, w.wochen, func(x): return "%s Wochen" % GrowStil.komma(x), func(x): w.wochen = x; _rechne())
	var b := kasten(_k, "Harzköpfe unter der Lupe")
	auswahl(b, [["", "Nicht geschaut"], ["klar", "Fast alle klar"], ["gemischt", "Klar und milchig"], ["milchig", "Fast alle milchig"], ["bernstein", "Milchig, etwas Bernstein"], ["viel", "Viel Bernstein"]], w.koepfe, func(x): w.koepfe = x; _rechne(), 2)
	b.add_child(text("Auf den Blüten schauen, nicht auf den kleinen Blättern.", LEISE))
	var c := kasten(_k, "Braune, eingerollte Fäden")
	auswahl(c, [[-1.0, "Weiß nicht"], [10.0, "Kaum"], [35.0, "Ein Drittel"], [60.0, "Gut die Hälfte"], [80.0, "Die meisten"], [95.0, "Fast alle"]], w.faeden, func(x): w.faeden = x; _rechne(), 3)
	_rechne()

func _rechne() -> void:
	leer(_erg)
	var r := GrowReife.schaetze(w)
	_erg.add_child(stil.text(r.satz, [BLAU, GELB, GRUEN, ROT][r.stufe], ProgAussehen.ERGEBNIS))
	for x in r.warum: _erg.add_child(text(x, LEISE))
