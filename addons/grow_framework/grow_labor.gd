class_name GrowLabor
extends Node

# Das Versuchslabor. Hier laufen Versuche, die in echt niemand machen kann:
# hundert gleiche Pflanzen nebeneinander, zwanzig Jahre Reifung, zwölf Generationen Zucht.
#
# EHRLICH BLEIBEN: Alles hier rechnet mit dem Modell dieses Frameworks, nicht mit der
# Wirklichkeit. Ein Ergebnis sagt, was das Modell tut. Ob das Modell recht hat, sagt es nicht.
# Jeder Bericht trägt diesen Hinweis mit.

const HINWEIS: = "Ergebnis aus dem Modell des Grow Frameworks, nicht aus einem echten Versuch."

var _buehne: Node3D


func _ready() -> void:
	_buehne = Node3D.new()
	_buehne.visible = false
	add_child(_buehne)


# --- Ein Versuch ---------------------------------------------------------------
# aufbau = {
#   "sorte": GrowSorte oder Pfad,
#   "tage": 95,
#   "wiederholungen": 24,
#   "gruppen": {"Kontrolle": {}, "Mehr Licht": {"raum": {"dimmer": 1.0}}},
#   "basis": {"raum": {...}, "pflanze": {...}},   gilt für alle Gruppen
#   "pflege": "auto"  oder eine Callable(pflanze, tag)
# }
# Jede Wiederholung bekommt eine eigene Saat, aber dieselbe Saat in allen Gruppen.
# Damit vergleicht man dieselbe Genetik unter verschiedenen Bedingungen (gepaarter Versuch).
func versuch(aufbau: Dictionary) -> Dictionary:
	var tage: float = aufbau.get("tage", 95.0)
	var n: int = aufbau.get("wiederholungen", 20)
	var gruppen: Dictionary = aufbau.get("gruppen", {"Kontrolle": {}})
	var basis: Dictionary = aufbau.get("basis", {})
	var sorte = aufbau.get("sorte", null)
	if sorte is String: sorte = load(sorte)
	if sorte == null: sorte = GrowSorte.new()
	var roh: = {}
	for g in gruppen: roh[g] = []
	# Die Uhr gehört dem Spiel. Das Labor stellt sie vor und hinterher genau zurück.
	var uhr: Node = get_node_or_null("/root/GrowZeit")
	var war: float = uhr.minute if uhr else 0.0
	var lief: bool = uhr.laeuft if uhr else false
	if uhr: uhr.laeuft = false
	for i in n:
		var saat: = 1000 + i * 7919
		for g in gruppen:
			var ein: Dictionary = gruppen[g]
			roh[g].append(_lauf(sorte, saat, tage, _misch(basis, ein), aufbau.get("pflege", "auto")))
	if uhr:
		uhr.minute = war
		uhr.laeuft = lief
	var aus: = {"hinweis": HINWEIS, "tage": tage, "wiederholungen": n, "gruppen": {}, "roh": roh}
	for g in gruppen: aus.gruppen[g] = _zusammen(roh[g])
	var namen: = gruppen.keys()
	if namen.size() == 2:
		aus["vergleich"] = {}
		for feld in ["ertrag", "guete", "thc", "aroma", "tage_bis_ernte"]:
			aus.vergleich[feld] = vergleich(_spalte(roh[namen[0]], feld), _spalte(roh[namen[1]], feld), true)
		aus.vergleich["erklaerung"] = "%s gegen %s, gepaart (dieselbe Genetik in beiden Gruppen)." % [namen[0], namen[1]]
	return aus


func _misch(a: Dictionary, b: Dictionary) -> Dictionary:
	var d: = {"raum": {}, "pflanze": {}}
	for q in [a, b]:
		for teil in ["raum", "pflanze"]:
			for k in q.get(teil, {}): d[teil][k] = q[teil][k]
		if q.get("start") is Callable: d["start"] = q.start
	return d


# Eine einzelne Pflanze von der Saat bis zur Ernte.
func _lauf(sorte: GrowSorte, saat: int, tage: float, ein: Dictionary, pflege) -> Dictionary:
	var uhr: Node = get_node_or_null("/root/GrowZeit")
	var r: = GrowRaum.new()
	r.lampe = load("res://addons/grow_framework/lampen/led_480.tres")
	r.groesse = Vector3(1.2, 2.0, 1.2)
	r.lichtstunden = 18.0
	r.abluft = 2
	r.ventilator = 1
	r.aussen_temp = 21.0
	r.aussen_feuchte = 52.0
	for k in ein.get("raum", {}): r.set(k, ein.raum[k])
	_buehne.add_child(r)
	var p: = GrowPflanze.new()
	p.sorte = sorte
	p.realismus = GrowPflanze.Realismus.ECHT
	p.sichtbar = false
	p.feminisiert = true
	p.saat = saat
	p.topf_liter = 11.0
	for k in ein.get("pflanze", {}): p.set(k, ein.pflanze[k])
	r.add_child(p)
	# Mit "start" lässt sich am Anfang etwas an der Pflanze machen, etwa sie anstecken.
	if ein.get("start") is Callable: ein.start.call(p)

	var bluete_gesetzt: = false
	var tag: = 0.0
	var geerntet: GrowErnte = null
	var schritt: = 60.0
	while tag < tage:
		if not bluete_gesetzt and p.wuchs > 0.42 and not p.auto():
			r.lichtstunden = 12.0
			bluete_gesetzt = true
		for i in 24:
			# Nach Durst gießen, nicht nach Kalender: Coco und Hydro brauchen mehrmals am Tag.
			if i % 6 == 0:
				if pflege is Callable: pflege.call(p, tag)
				else: _pflege(p, r, tag)
			# Die Uhr muss mitlaufen, sonst schaltet die Zeitschaltuhr nie um.
			if uhr: uhr.minute += schritt
			r._schritt(schritt)
			p._schritt(schritt)
		tag += 1.0
		if p.reif() and p.bluete >= 1.0:
			geerntet = p.ernte()
			break
		if not p.lebt(): break
	var d: = {"saat": saat, "tage_bis_ernte": tag, "lebt": p.lebt() if is_instance_valid(p) else true}
	if geerntet:
		d["ertrag"] = geerntet.trocken_gramm()
		d["guete"] = geerntet.qualitaet
		d["thc"] = geerntet.thc
		d["aroma"] = geerntet.aroma
		d["harz"] = geerntet.harz()
		d["kwh"] = r.kwh
	else:
		d["ertrag"] = 0.0
		d["guete"] = 0.0
		d["thc"] = 0.0
		d["aroma"] = 0.0
		d["harz"] = 0.0
		d["kwh"] = r.kwh
		if is_instance_valid(p): p.queue_free()
	r.queue_free()
	return d


# Eine Pflege, die eine Pflanze zuverlässig durchbringt: gießen nach Durst, düngen nach Bedarf.
func _pflege(p: GrowPflanze, _r: GrowRaum, tag: float) -> void:
	if not p.lebt(): return
	if p.substrat.tank: return
	if p.wasser < 45.0:
		var soll: = p.ec_soll()
		p.giesse(100.0 - p.wasser, p.substrat.ph_ideal, soll if p.echt() else 0.0)
	if not p.echt() and p.naehrstoffe < 40.0: p.duenge(40.0)
	if tag > 18.0 and tag < 22.0 and p.triebe < 4: p.toppe()
	if p.substrat.id == "coco" and p.wasser < 70.0: p.giesse(100.0 - p.wasser, p.substrat.ph_ideal, p.ec_soll())


func _spalte(l: Array, feld: String) -> Array:
	var a: = []
	for x in l: a.append(float(x.get(feld, 0.0)))
	return a


func _zusammen(l: Array) -> Dictionary:
	var d: = {}
	for feld in ["ertrag", "guete", "thc", "aroma", "harz", "tage_bis_ernte", "kwh"]:
		var w: = _spalte(l, feld)
		d[feld] = {"mittel": mittel(w), "streuung": streuung(w), "min": w.min() if w.size() > 0 else 0.0, "max": w.max() if w.size() > 0 else 0.0}
	var tot: = 0
	for x in l: if not x.get("lebt", true): tot += 1
	d["eingegangen"] = tot
	return d


# --- Statistik ------------------------------------------------------------------
static func mittel(w: Array) -> float:
	if w.is_empty(): return 0.0
	var s: = 0.0
	for x in w: s += float(x)
	return s / w.size()

static func streuung(w: Array) -> float:
	if w.size() < 2: return 0.0
	var m: = mittel(w)
	var s: = 0.0
	for x in w: s += pow(float(x) - m, 2.0)
	return sqrt(s / (w.size() - 1))


# Vergleicht zwei Gruppen. gepaart = dieselben Saaten in beiden Gruppen.
# Gibt Unterschied, Vertrauensbereich, p-Wert und eine Einschätzung in Worten.
static func vergleich(a: Array, b: Array, gepaart: = false) -> Dictionary:
	if a.size() < 2 or b.size() < 2: return {"text": "Zu wenige Wiederholungen."}
	var ma: = mittel(a)
	var mb: = mittel(b)
	var unterschied: = mb - ma
	var t: = 0.0
	var fg: = 0.0
	var se: = 0.0
	if gepaart and a.size() == b.size():
		var d: = []
		for i in a.size(): d.append(float(b[i]) - float(a[i]))
		var sd: = streuung(d)
		se = sd / sqrt(float(d.size()))
		unterschied = mittel(d)
		fg = d.size() - 1
	else:
		var va: = pow(streuung(a), 2.0) / a.size()
		var vb: = pow(streuung(b), 2.0) / b.size()
		se = sqrt(va + vb)
		fg = pow(va + vb, 2.0) / maxf(pow(va, 2.0) / (a.size() - 1) + pow(vb, 2.0) / (b.size() - 1), 1e-12)
	if se <= 1e-12:
		t = 0.0 if absf(unterschied) < 1e-9 else 999.0
	else: t = unterschied / se
	var p: = p_wert(t, fg)
	var rel: = unterschied / maxf(absf(ma), 1e-6) * 100.0
	var text: = ""
	if p < 0.01: text = "Deutlicher Unterschied"
	elif p < 0.05: text = "Unterschied, aber knapp"
	elif p < 0.2: text = "Ein Hauch, mehr nicht"
	else: text = "Kein Unterschied zu erkennen"
	return {"mittel_a": ma, "mittel_b": mb, "unterschied": unterschied, "prozent": rel,
		"bereich": [unterschied - 1.96 * se, unterschied + 1.96 * se], "t": t, "fg": fg, "p": p,
		"n": a.size(), "text": "%s: %+.1f %% (p = %s)" % [text, rel, ("< 0,001" if p < 0.001 else "%.3f" % p)]}


# p-Wert der t-Verteilung, zweiseitig, über die unvollständige Betafunktion.
static func p_wert(t: float, fg: float) -> float:
	if fg <= 0.0: return 1.0
	var x: = fg / (fg + t * t)
	return clampf(_ibeta(fg / 2.0, 0.5, x), 0.0, 1.0)

static func _ibeta(a: float, b: float, x: float) -> float:
	if x <= 0.0: return 0.0
	if x >= 1.0: return 1.0
	var lbeta: = _lgamma(a + b) - _lgamma(a) - _lgamma(b) + a * log(x) + b * log(1.0 - x)
	if x < (a + 1.0) / (a + b + 2.0): return exp(lbeta) * _cf(a, b, x) / a
	return 1.0 - exp(lbeta) * _cf(b, a, 1.0 - x) / b

static func _cf(a: float, b: float, x: float) -> float:
	var klein: = 1e-30
	var c: = 1.0
	var d: = 1.0 - (a + b) * x / (a + 1.0)
	if absf(d) < klein: d = klein
	d = 1.0 / d
	var h: = d
	for m in range(1, 200):
		var mm: = float(m)
		var num: = mm * (b - mm) * x / ((a + 2.0 * mm - 1.0) * (a + 2.0 * mm))
		d = 1.0 + num * d
		if absf(d) < klein: d = klein
		c = 1.0 + num / c
		if absf(c) < klein: c = klein
		d = 1.0 / d
		h *= d * c
		num = - (a + mm) * (a + b + mm) * x / ((a + 2.0 * mm) * (a + 2.0 * mm + 1.0))
		d = 1.0 + num * d
		if absf(d) < klein: d = klein
		c = 1.0 + num / c
		if absf(c) < klein: c = klein
		d = 1.0 / d
		var del: = d * c
		h *= del
		if absf(del - 1.0) < 1e-10: break
	return h

static func _lgamma(x: float) -> float:
	# Lanczos
	const G: = [676.5203681218851, -1259.1392167224028, 771.32342877765313, -176.61502916214059, 12.507343278686905, -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7]
	if x < 0.5: return log(PI / absf(sin(PI * x))) - _lgamma(1.0 - x)
	var z: = x - 1.0
	var a: = 0.99999999999980993
	for i in G.size(): a += G[i] / (z + i + 1.0)
	var t: = z + G.size() - 0.5
	return 0.5 * log(TAU) + (z + 0.5) * log(t) - t + log(a)


# --- Zuchtversuch -----------------------------------------------------------------
# Was in echt zehn Jahre dauert: Generation für Generation auf ein Merkmal auslesen.
# art: "selbst" = immer die beste mit sich selbst, "kreuz" = beste mit zweitbester,
#      "linie" = zwei getrennte Linien, am Ende eine F1 daraus.
func zucht(start: GrowSorte, merkmal: = "harz", generationen: = 8, pflanzen_je: = 40, art: = "kreuz") -> Dictionary:
	var rng: = RandomNumberGenerator.new()
	rng.seed = 4242
	_rausch.seed = 777
	var eltern: Array = []
	for i in pflanzen_je: eltern.append(GrowGenetik.neu(rng.randi(), maxf(start.streuung, 0.1), start.auto_bluete, "I", false))
	var verlauf: = []
	var linie_b: Array = []
	if art == "linie":
		for i in pflanzen_je: linie_b.append(GrowGenetik.neu(rng.randi(), maxf(start.streuung, 0.1), start.auto_bluete, "I", false))
	for g in generationen:
		var bewertet: = _sortiere(eltern, merkmal)
		var werte: = []
		for x in eltern: werte.append(GrowGenetik.wert(x, merkmal))
		var ki: = []
		for x in eltern: ki.append(GrowGenetik.inzuchtlast(x))
		verlauf.append({"generation": g, "merkmal": mittel(werte), "bester": werte.max(), "streuung": streuung(werte), "erblast": mittel(ki), "homozygot": mittel(eltern.map(func(q): return GrowGenetik.homozygot(q)))})
		var kinder: = []
		if art == "linie":
			var b2: = _sortiere(linie_b, merkmal)
			var kb: = []
			for i in pflanzen_je:
				kinder.append(GrowGenetik.kreuze(bewertet[i % 3], bewertet[(i + 1) % 3], rng.randi()))
				kb.append(GrowGenetik.kreuze(b2[i % 3], b2[(i + 1) % 3], rng.randi()))
			linie_b = kb
		else:
			for i in pflanzen_je:
				var m: Dictionary = bewertet[0]
				var v: Dictionary = bewertet[0] if art == "selbst" else bewertet[1 + i % 2]
				kinder.append(GrowGenetik.kreuze(m, v, rng.randi()))
		eltern = kinder
	var aus: = {"hinweis": HINWEIS, "merkmal": merkmal, "art": art, "verlauf": verlauf}
	if art == "linie":
		var f1: = []
		for i in pflanzen_je: f1.append(GrowGenetik.kreuze(_sortiere(eltern, merkmal)[i % 3], _sortiere(linie_b, merkmal)[i % 3], rng.randi()))
		var w1: = []
		var we: = []
		for x in f1: w1.append(GrowGenetik.wert(x, "ertrag"))
		for x in eltern: we.append(GrowGenetik.wert(x, "ertrag"))
		aus["f1_ertrag"] = mittel(w1)
		aus["linie_ertrag"] = mittel(we)
		aus["heterosis_prozent"] = (mittel(w1) / maxf(mittel(we), 0.01) - 1.0) * 100.0
	return aus

# Ausgelesen wird nach dem, was man an der Pflanze sieht, nicht nach ihrem Erbgut.
# Umwelt und Messfehler sind der Grund, warum Zucht in echt so lange dauert.
var _rausch: = RandomNumberGenerator.new()
func _sortiere(l: Array, merkmal: String, rauschen: = 0.14) -> Array:
	var gesehen: = {}
	for i in l.size(): gesehen[i] = GrowGenetik.wert(l[i], merkmal) + _rausch.randfn(0.0, rauschen)
	var k: = range(l.size())
	k.sort_custom(func(a, b): return float(gesehen[a]) > float(gesehen[b]))
	var aus: = []
	for i in k: aus.append(l[i])
	return aus


# --- Was bremst am meisten ----------------------------------------------------------
# Jeder Faktor wird einzeln verbessert, und es wird gemessen, was das bringt.
# So sieht man, woran es wirklich liegt, statt zu raten.
func grenzen(sorte, tage: = 95.0, wiederholungen: = 8) -> Dictionary:
	var proben: = {
		"Kontrolle": {},
		"Mehr Licht": {"raum": {"lampe": load("res://addons/grow_framework/lampen/led_720.tres")}},
		"Kühler": {"raum": {"aussen_temp": 18.0, "abluft": 3}},
		"CO2": {"raum": {"co2": true, "abluft": 1}},
		"Größerer Topf": {"pflanze": {"topf_liter": 25.0}},
		"Coco statt Erde": {"pflanze": {"substrat": GrowSubstrat.nach("coco")}},
		"Netz (ScrOG)": {"raum": {"netz": true}}}
	var d: = versuch({"sorte": sorte, "tage": tage, "wiederholungen": wiederholungen, "gruppen": proben})
	var k: float = d.gruppen["Kontrolle"].ertrag.mittel
	var rang: = []
	for g in d.gruppen:
		if g == "Kontrolle": continue
		var v: = vergleich(_spalte(d.roh["Kontrolle"], "ertrag"), _spalte(d.roh[g], "ertrag"), true)
		rang.append({"was": g, "ertrag": d.gruppen[g].ertrag.mittel, "plus_prozent": (float(d.gruppen[g].ertrag.mittel) / maxf(k, 0.01) - 1.0) * 100.0, "p": v.get("p", 1.0)})
	rang.sort_custom(func(a, b): return float(a.plus_prozent) > float(b.plus_prozent))
	return {"hinweis": HINWEIS, "kontrolle": k, "rangliste": rang}


# --- Bericht in Worten ----------------------------------------------------------
static func bericht(d: Dictionary) -> String:
	var l: = []
	if d.has("gruppen"):
		l.append("Versuch über %d Tage, %d Wiederholungen je Gruppe." % [int(d.get("tage", 0)), int(d.get("wiederholungen", 0))])
		for g in d.gruppen:
			var x: Dictionary = d.gruppen[g]
			l.append("%s: %.1f g (±%.1f), Güte %.2f, THC %.1f %%, %d Tage%s" % [g, x.ertrag.mittel, x.ertrag.streuung, x.guete.mittel, x.thc.mittel, int(x.tage_bis_ernte.mittel), (", %d eingegangen" % int(x.eingegangen)) if int(x.eingegangen) > 0 else ""])
		if d.has("vergleich"):
			l.append("")
			for f in d.vergleich:
				if f == "erklaerung": continue
				l.append("%s: %s" % [f, d.vergleich[f].get("text", "")])
	if d.has("rangliste"):
		l.append("Was bringt am meisten? Kontrolle: %.1f g" % d.kontrolle)
		for r in d.rangliste: l.append("  %-18s %+6.1f %%   (p = %.3f)" % [r.was, r.plus_prozent, r.p])
	if d.has("verlauf"):
		l.append("Zuchtversuch auf %s, Art: %s" % [d.merkmal, d.art])
		for v in d.verlauf: l.append("  G%-2d  %s %.3f   Streuung %.3f   Erblast %.0f %%   homozygot %.0f %%" % [v.generation, d.merkmal, v.merkmal, v.streuung, v.erblast * 100.0, v.homozygot * 100.0])
		if d.has("heterosis_prozent"): l.append("  F1 aus beiden Linien: %+.1f %% Ertrag gegenüber den Linien selbst" % d.heterosis_prozent)
	l.append("")
	l.append(HINWEIS)
	return "\n".join(l)
