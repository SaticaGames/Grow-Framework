class_name GrowGrows
extends RefCounted
# Echte Grows in Zahlen: deine eigenen, die von Freunden, oder was du irgendwo gelesen hast.
# Ohne Namen, ohne Ort, ohne Fotos. Nur Eckdaten.
#
# {"id", "quelle", "wo", "auto", "stufe", "pflanzen", "m2", "watt", "topf", "worin", "tage", "gramm" je Pflanze,
#  "probleme": [Kennungen aus GrowLauf.FEHLER], "lehre"}

const WO := {"lampe": "Drinnen mit Lampe", "fenster": "Drinnen ohne Lampe", "draussen": "Draußen"}
const QUELLE := {"eigen": "Mein Grow", "freund": "Von Freunden", "gelesen": "Selbst gelesen"}
# Der Text zum Verschicken. Kurze Fragen, damit auch jemand antwortet, der nie etwas aufschreibt.
const FRAGEN := """Kurze Umfrage zu deinem letzten Grow, dauert zwei Minuten. Schätzen reicht. Bitte keine Namen, Orte oder Fotos schicken.

1. Draußen, drinnen mit Lampe oder am Fenster?
2. Autoflower oder normale Sorte?
3. Wie viele Pflanzen?
4. Wie groß war das Zelt oder die Fläche?
5. Wie viel Watt hatte die Lampe?
6. Wie groß waren die Töpfe, und was war drin (Erde, Kokos, Wasser)?
7. Wie viele Wochen vom Samen bis zur Ernte?
8. Wie viel Gramm getrocknet kamen insgesamt raus?
9. Was ging schief? Zum Beispiel zu viel gegossen, gelbe Blätter, Tiere, Schimmel, zu heiß.
10. Dein wievielter Grow war das, und was machst du beim nächsten anders?"""

var liste := []

static func sauber(d: Dictionary) -> Dictionary:
	var pr := []
	if d.get("probleme") is Array: for x in d.probleme: if GrowLauf.FEHLER.has(x) and not x in pr: pr.append(x)
	return {"id": int(d.get("id", 0)), "quelle": d.quelle if QUELLE.has(d.get("quelle", "")) else "freund", "wo": d.wo if WO.has(d.get("wo", "")) else "lampe", "auto": bool(d.get("auto", false)), "stufe": clampi(int(d.get("stufe", 1)), 0, 3),
		"pflanzen": clampi(int(d.get("pflanzen", 1)), 1, 50), "m2": clampf(float(d.get("m2", 1.0)), 0.05, 50.0), "watt": clampf(float(d.get("watt", 0.0)), 0.0, 5000.0), "topf": clampf(float(d.get("topf", 11.0)), 0.5, 200.0),
		"worin": d.worin if d.get("worin", "") in ["Erde", "Kokos", "Wassertank"] else "Erde", "tage": clampi(int(d.get("tage", 100)), 20, 400), "gramm": clampf(float(d.get("gramm", 0.0)), 0.0, 3000.0), "probleme": pr, "lehre": str(d.get("lehre", "")).left(400)}

func dazu(d: Dictionary) -> Dictionary:
	var hoch := 0
	for g in liste: hoch = maxi(hoch, int(g.id))
	var g := sauber(d)
	g.id = hoch + 1
	liste.append(g)
	return g

# Fertige Pflanzen aus dem Tagebuch zählen mit, ohne dass man sie noch einmal eintippt.
static func aus_tagebuch(buch: GrowTagebuch) -> Array:
	var l := []
	for p in buch.fertige():
		var b := GrowTagebuch.bilanz(p)
		if p.wie == "ernte" and b.gramm > 0.0: l.append({"quelle": "eigen", "wo": "lampe", "auto": p.auto, "gramm": b.gramm, "tage": b.tage, "topf": p.topf, "worin": p.worin, "name": p.name})
	return l

# Mitte je Anbauort: {"lampe": [Anzahl, Median], ...}
static func mitten(l: Array) -> Dictionary:
	var d := {}
	for w in WO:
		var g := l.filter(func(x): return x.wo == w and x.gramm > 0.0).map(func(x): return x.gramm)
		if not g.is_empty(): d[w] = [g.size(), GrowDaten.mitte(g)]
	return d
static func haeufig(l: Array) -> Array:
	var d := {}
	for g in l: for p in g.get("probleme", []): d[p] = int(d.get(p, 0)) + 1
	var r := d.keys().map(func(k): return [k, d[k]])
	r.sort_custom(func(a, b): return a[1] > b[1])
	return r

# Denselben Grow im Modell nachbauen. Nur für drinnen mit Lampe, draußen kennt das Modell kein Wetter dafür.
static func plan(g: Dictionary, saat: int) -> Dictionary:
	if g.wo != "lampe": return {}
	var w := GrowBericht.wuerfle(saat, {"stufe": int(g.stufe)})
	var r := RandomNumberGenerator.new()
	r.seed = saat
	var k: float = w.koennen
	w.merge({"pflanzen": int(g.pflanzen), "m2": float(g.m2), "zelt": "%s m²" % GrowStil.komma(float(g.m2), 2), "flaeche": clampf(float(g.m2) / int(g.pflanzen), 0.04, 2.0), "auto": bool(g.auto), "topf": clampf(float(g.topf), 3.0, 60.0), "substrat": {"Kokos": "coco", "Wassertank": "hydro"}.get(g.worin, "erde")}, true)
	if float(g.watt) > 0.0:
		w["watt"] = int(g.watt)
		w["ppfd"] = clampf(float(g.watt) * 2.3 * 0.76 / float(g.m2), 100.0, 1300.0)
	if bool(g.auto): w["toppen"] = false
	# Die Blüte dauert je nach Sorte etwa neun Wochen, der Rest der Zeit war Wachstum.
	else: w["veg_tage"] = clampi(int(g.tage) - 63, 14, 70)
	w["fehler"] = []
	for id in g.probleme:
		var von := roundi(r.randf_range(55.0, 70.0) if id == "feucht" else r.randf_range(15.0, 45.0))
		w.fehler.append({"id": id, "von": von, "bis": von + roundi(6.0 + (1.0 - k) * r.randf_range(4.0, 20.0))})
	return w

func speichern() -> Array: return liste.duplicate(true)
func laden(l) -> void:
	liste = []
	if l is Array: for d in l: if d is Dictionary: dazu(d)
