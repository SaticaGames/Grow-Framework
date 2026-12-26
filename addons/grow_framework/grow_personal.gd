class_name GrowPerson
extends RefCounted

# Die Leute, die mit dir in der Halle arbeiten.
#
# Als Head Grower machst du nicht alles selbst. Du teilst ein. Und genau da liegt das Spiel:
# Wer schlampig ist, lässt die Zelttür offen, nimmt die dreckige Schere oder gießt zu viel.
# Das sieht man nicht sofort, sondern zwei Wochen später an der Pflanze.

enum Art {GELERNT, HILFSKRAFT, LEIHARBEITER, CHEF}

var name: = "Jemand"
var art: = Art.HILFSKRAFT
# Können: wie gut die Arbeit wird. Sorgfalt: wie oft etwas schiefgeht.
# Tempo: wie schnell. Laune: zieht alles nach oben oder unten.
var koennen: = 0.5
var sorgfalt: = 0.5
var tempo: = 1.0
var laune: = 0.7
var lohn: = 12.0 # je Stunde
# Was die Person überhaupt darf oder kann.
var kann: = ["giessen", "putzen", "scouten", "entlauben", "trimmen", "ernten", "raeumen", "leeren", "toppen", "raus", "tank", "dicht", "feuchte", "hitze"]
# Wie müde: steigt mit den Stunden, sinkt über Nacht.
var stunden_heute: = 0.0
var tage_dabei: = 0
# Was die Person in der Hand hat. Eine dreckige Schere ist der häufigste Weg fürs Viroid.
var werkzeug: GrowSeuche.Werkzeug = null
var _gelernt: = {}


static func neu(name_: String, art_: = Art.HILFSKRAFT) -> GrowPerson:
	var p: = GrowPerson.new()
	p.name = name_
	p.art = art_
	match art_:
		Art.GELERNT:
			p.koennen = randf_range(0.6, 0.85)
			p.sorgfalt = randf_range(0.6, 0.85)
			p.lohn = 16.0
			p.kann = ["giessen", "duengen", "putzen", "scouten", "entlauben", "trimmen", "ernten", "stecklinge", "netz", "testen", "nuetzlinge", "umtopfen", "raeumen", "leeren", "toppen", "behandeln", "raus", "tank", "tankwechsel", "dicht", "feuchte", "hitze"]
		Art.HILFSKRAFT:
			p.koennen = randf_range(0.35, 0.6)
			p.sorgfalt = randf_range(0.4, 0.75)
			p.lohn = 12.0
		Art.LEIHARBEITER:
			p.koennen = randf_range(0.15, 0.4)
			p.sorgfalt = randf_range(0.2, 0.5)
			p.lohn = 10.0
			p.kann = ["giessen", "putzen", "trimmen", "raeumen", "leeren", "tank", "dicht"]
		Art.CHEF:
			p.koennen = randf_range(0.85, 1.0)
			p.sorgfalt = randf_range(0.7, 0.95)
			p.lohn = 0.0
			p.kann = ["giessen", "duengen", "putzen", "scouten", "entlauben", "trimmen", "ernten", "stecklinge", "netz", "testen", "nuetzlinge", "umtopfen", "raeumen", "leeren", "toppen", "behandeln", "raus", "tank", "tankwechsel", "dicht", "feuchte", "hitze", "pressen"]
	p.tempo = randf_range(0.8, 1.2)
	return p


func wach() -> float: return clampf(1.0 - maxf(0.0, stunden_heute - 6.0) / 7.0, 0.35, 1.0)
func frisch() -> bool: return stunden_heute < 7.0

# Wie gut diese Person diese Arbeit heute macht, 0 bis 1.
func guete(aufgabe_art: String) -> float:
	var ue: float = _gelernt.get(aufgabe_art, 0.0)
	return clampf((koennen + ue) * wach() * lerpf(0.75, 1.1, laune), 0.05, 1.0)

# Wie wahrscheinlich ein Fehler ist.
func patzer(aufgabe_art: String) -> float:
	var schwer: float = {"testen": 0.4, "stecklinge": 1.3, "entlauben": 1.1, "netz": 0.9, "umtopfen": 1.0, "duengen": 1.2, "giessen": 0.8, "scouten": 0.6}.get(aufgabe_art, 0.7)
	return clampf((1.0 - sorgfalt) * schwer * (1.0 / maxf(wach(), 0.3)) * 0.42, 0.0, 0.9)

func feierabend() -> void:
	tage_dabei += 1
	stunden_heute = 0.0
	if werkzeug: werkzeug.altert(1.0)

# Man wird besser in dem, was man oft macht.
func uebt(aufgabe_art: String, minuten: float) -> void:
	_gelernt[aufgabe_art] = minf(0.3, float(_gelernt.get(aufgabe_art, 0.0)) + minuten / 4000.0)

func beschreibung() -> String:
	var a: String = ["gelernt", "Hilfskraft", "Leiharbeit", "Chef"][art]
	var k: String = "kann viel" if koennen > 0.7 else ("solide" if koennen > 0.45 else "lernt noch")
	var s: String = "sehr sorgfältig" if sorgfalt > 0.75 else ("ordentlich" if sorgfalt > 0.5 else "schlampig")
	return "%s, %s, %s, %s" % [a, k, s, ("gut drauf" if laune > 0.6 else "mies gelaunt")]

# Kurz genug für einen Spaltenkopf.
func kurz() -> String:
	var a: String = ["Gelernt", "Hilfskraft", "Leiharbeit", "Chef"][art]
	return a + ", " + ("sehr sorgfältig" if sorgfalt > 0.75 else ("ordentlich" if sorgfalt > 0.5 else "schlampig"))

func speichern() -> Dictionary:
	return {"name": name, "art": int(art), "koennen": koennen, "sorgfalt": sorgfalt, "tempo": tempo, "laune": laune, "lohn": lohn,
		"kann": kann.duplicate(), "stunden_heute": stunden_heute, "tage_dabei": tage_dabei, "gelernt": _gelernt.duplicate(),
		"werkzeug": werkzeug.speichern() if werkzeug else null}

static func aus(d: Dictionary) -> GrowPerson:
	var p: = GrowPerson.new()
	for f in ["name", "koennen", "sorgfalt", "tempo", "laune", "lohn", "stunden_heute", "tage_dabei"]: if d.has(f): p.set(f, d[f])
	p.art = int(d.get("art", 1)) as Art
	p.kann = Array(d.get("kann", p.kann))
	p._gelernt = d.get("gelernt", {}).duplicate()
	if d.get("werkzeug") is Dictionary:
		p.werkzeug = GrowSeuche.werkzeug()
		p.werkzeug.laden(d.werkzeug)
	return p
