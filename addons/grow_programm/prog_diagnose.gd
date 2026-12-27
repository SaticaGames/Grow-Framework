class_name ProgDiagnose
extends ProgBlick
# Was hat meine Pflanze? Erst antippen, was man sieht, dann fragt das Programm gezielt nach.

var d := GrowDiagnose.new()
var _k: VBoxContainer
const ERST := {"Blätter": ["gelb_unten", "gelb_oben", "adern_gruen", "rand_braun", "rostpunkte", "dunkelgruen", "kralle", "rand_hoch", "spitze_bleich"],
	"Sie hängt oder wächst nicht": ["haengt_leicht", "haengt_schwer", "eine_seite", "kuemmert", "lang_duenn"],
	"Tiere, Beläge, Blüte": ["punkte_hell", "gespinst", "silbrig", "klebrig", "tiere_blatt", "fliegen_schwarz", "fliegen_weiss", "staub_weiss", "polster_grau", "bananen"]}
const KURZ := {"gelb_unten": "Unten gelb", "gelb_oben": "Oben hellgelb", "adern_gruen": "Gelb, Adern grün", "rand_braun": "Ränder braun", "rostpunkte": "Rostpunkte", "dunkelgruen": "Sehr dunkelgrün", "kralle": "Spitzen nach unten", "rand_hoch": "Ränder nach oben", "spitze_bleich": "Bleich unter der Lampe",
	"haengt_leicht": "Hängt, Topf leicht", "haengt_schwer": "Hängt, Topf schwer", "eine_seite": "Eine Seite welkt", "kuemmert": "Wächst kaum", "lang_duenn": "Lang und dünn",
	"punkte_hell": "Helle Pünktchen", "gespinst": "Gespinst", "silbrig": "Silbrige Kratzer", "klebrig": "Klebrig", "tiere_blatt": "Kleine Tiere", "fliegen_schwarz": "Schwarze Mücken", "fliegen_weiss": "Weiße Falter", "staub_weiss": "Weißer Staub", "polster_grau": "Graues in der Blüte", "bananen": "Gelbe Bananen"}

func baue() -> void:
	add_child(kopf("Was hat meine Pflanze?"))
	_k = stil.stapel(12)
	add_child(_k)
	_start()

func _start() -> void:
	d = GrowDiagnose.new()
	neu_von_oben(_k)
	_k.add_child(text("Tipp an, was dir zuerst aufgefallen ist. Danach fragt das Programm gezielt nach.", LEISE))
	for g in ERST:
		var b := kasten(_k, g)
		var r := reihen(b, 2)
		for z in ERST[g]:
			var id: String = z
			knopf(r, KURZ[id], func():
				d.antworte(id, true)
				_weiter())

func _weiter() -> void:
	neu_von_oben(_k)
	var f := "" if d.sicher() or d.gefragt() >= 14 else d.naechste_frage()
	if f != "":
		var b := kasten(_k, "", FELD)
		b.add_child(stil.text(GrowDiagnose.ZEICHEN[f], GELB, 32))
		var r := reihen(b, 3)
		knopf(r, "Ja", func(): _antwort(f, true), "handeln")
		knopf(r, "Nein", func(): _antwort(f, false), "handeln")
		knopf(r, "Weiß nicht", func(): _antwort(f, null))
	else:
		var u: String = d.ergebnis()[0][0]
		var b := kasten(_k, "Wahrscheinlich: %s" % GrowDiagnose.URSACHEN[u].name)
		b.add_child(text(GrowDiagnose.URSACHEN[u].tu))
		var w := d.warum(u)
		if not w.dafuer.is_empty(): b.add_child(text("Dafür spricht: %s." % ", ".join(w.dafuer.map(_wort)), LEISE))
		if not w.dagegen.is_empty(): b.add_child(text("Passt nicht dazu: %s." % ", ".join(w.dagegen.map(_wort)), LEISE))
		if d.ergebnis()[0][1] < 0.6: b.add_child(text("Das ist nicht eindeutig. Schau dir auch die anderen Möglichkeiten an.", GELB))
	var e := kasten(_k, "So sieht es gerade aus")
	for x in d.ergebnis().slice(0, 4):
		var h := stil.reihe(8)
		e.add_child(h)
		h.add_child(text(GrowDiagnose.URSACHEN[x[0]].name))
		h.add_child(stil.text("%d %%" % roundi(x[1] * 100.0), PAPIER, 0, false, false))
		balken(e, x[1], GELB if x == d.ergebnis()[0] else BLAU)
	var r2 := reihen(_k, 2)
	knopf(r2, "Zurück", func():
		d.zurueck()
		if d.gefragt() == 0: _start()
		else: _weiter())
	knopf(r2, "Von vorn", _start)
	_k.add_child(text("Gerechnet wird mit festen, geschätzten Häufigkeiten, nicht mit KI. Bei Verdacht auf Schimmel nichts davon verwenden.", LEISE))

func _antwort(z: String, a) -> void:
	d.antworte(z, a)
	_weiter()

func _wort(z: String) -> String: return KURZ[z] if KURZ.has(z) else String({"wurzel_braun": "Wurzeln braun", "stiel_lila": "Stiele lila", "brueche": "Zweige brüchig", "triebe_matt": "Triebspitzen matt", "schnell": "kam plötzlich", "warm_trocken": "warm oder trocken", "feucht": "feuchte Luft", "viel_duenger": "viel gedüngt", "kein_duenger": "lange nicht gedüngt", "spaete_bluete": "späte Blüte", "blatt_loes": "Blätter lösen sich"}.get(z, z))
