class_name GrowBericht
extends RefCounted
# Würfelt einen Grower und schreibt mit, was in seinem Zelt passiert. Aufbau wie ein
# Grow-Tagebuch: Woche für Woche Höhe, Licht, Klima, Wasser, dazu am Ende die Ernte.
# Die Pflanze ist gerechnet, nicht ausgedacht. Kein Text und kein Bild stammt von anderen.
#
# Aus Befragungen: wie viele Ernten jemand schon hatte. Geschätzt: Zeltgrößen, Lampen, Töpfe
# und wie oft welcher Fehler vorkommt. test/bericht.gd vergleicht das Ergebnis mit echten Zahlen.

const ZELTE := [[0.36, "60 x 60", 0.25], [0.64, "80 x 80", 0.27], [1.0, "100 x 100", 0.28], [1.44, "120 x 120", 0.20]]
const SORTEN := ["white_widow", "super_lemon_haze", "the_church", "great_white_shark", "super_bud", "spree_kush", "hinterhof_haze", "kesselkraut"]
# Wie oft ein Fehler im Vergleich zu den anderen vorkommt.
const GEWICHT := {"zuviel_wasser": 3.0, "durst": 1.6, "zuviel_duenger": 2.4, "zuwenig_duenger": 2.0, "hitze": 1.8, "dunkel": 1.6, "feucht": 2.0, "spinnmilben": 1.3, "blattlaeuse": 0.7, "thripse": 0.9, "trauermuecken": 1.5, "mehltau": 1.0}
# Wie viele Fehler im Schnitt, vom ersten Grow bis zum alten Hasen.
const FEHLERZAHL := [2.0, 1.5, 0.9, 0.5]

static func _wahl(r: RandomNumberGenerator, l: Array, g: Array):
	var x: float = r.randf() * g.reduce(func(a, b): return a + b, 0.0)
	for i in l.size():
		x -= g[i]
		if x <= 0.0: return l[i]
	return l[-1]

# wunsch überschreibt einzelne Angaben, zum Beispiel {"stufe": 0} für einen Anfänger.
static func wuerfle(saat: int, wunsch := {}) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = hash([saat, "bericht"])
	var stufe: int = wunsch.get("stufe", _wahl(r, [0, 1, 2, 3], GrowDaten.ERFAHRUNG))
	var k := clampf([0.2, 0.45, 0.72, 0.9][stufe] + r.randf_range(-0.12, 0.10), 0.05, 1.0)
	var zelt: Array = _wahl(r, ZELTE, ZELTE.map(func(z): return z[2]))
	var n: int = _wahl(r, [1, 2, 3], [0.2, 0.27, 0.53])
	var watt := int(snappedf(clampf(zelt[0] * r.randfn(225.0 + 35.0 * k, 60.0), 50.0, 480.0), 10.0))
	# Lampen für zu Hause: 1,9 bis 2,7 µmol je Joule, davon kommen gut drei Viertel an.
	var aus := r.randf_range(1.9, 2.5) + 0.2 * k
	var auto := r.randf() < 0.4
	var p := {"saat": saat, "stufe": stufe, "koennen": k, "zelt": zelt[1], "m2": zelt[0], "pflanzen": n, "watt": watt, "wo": "lampe",
		"ppfd": clampf(watt * aus * 0.76 / zelt[0], 120.0, 1150.0), "flaeche": zelt[0] / n, "auto": auto,
		"sorte_id": SORTEN[r.randi() % SORTEN.size()], "substrat": _wahl(r, ["erde", "coco", "hydro"], [0.82, 0.12, 0.06]),
		"topf": _wahl(r, [5.0, 7.0, 11.0, 15.0, 20.0], [0.12, 0.22, 0.42, 0.16, 0.08]), "veg_tage": roundi(clampf(r.randfn(31.0, 7.0), 18.0, 55.0)),
		"temp": clampf(r.randfn(25.0, 1.8), 20.0, 30.0), "feuchte_wuchs": clampf(r.randfn(59.0, 6.0), 40.0, 75.0), "feuchte_bluete": clampf(r.randfn(55.0 - 6.0 * k, 6.5), 38.0, 72.0),
		"ernte_bei": clampf(r.randfn(0.93 + 0.06 * k, 0.05), 0.78, 1.08), "geduld": 2.0 + (1.0 - k) * r.randf_range(2.0, 14.0), "binden_ab": r.randf_range(0.55, 0.85) if r.randf() < 0.35 + 0.6 * k else 9.0, "toppen": not auto and r.randf() < 0.25 + 0.5 * k}
	if p.substrat == "hydro": p.topf = 11.0
	# Fehler. Wer mehr Erfahrung hat, macht weniger und merkt sie früher.
	var fehler := []
	var zahl := 0
	var x := exp(-FEHLERZAHL[stufe])
	var q := r.randf()
	while q > x and zahl < 4:
		q *= r.randf()
		zahl += 1
	var offen := GEWICHT.duplicate()
	if p.substrat == "hydro": for id in ["zuviel_wasser", "durst", "trauermuecken"]: offen.erase(id)
	for i in zahl:
		var id: String = _wahl(r, offen.keys(), offen.values())
		offen.erase(id)
		var frueh: bool = id in ["zuwenig_duenger", "zuviel_wasser", "dunkel"]
		var von := roundi(r.randf_range(13.0, 34.0) if frueh else (r.randf_range(55.0, 78.0) if id == "feucht" else r.randf_range(18.0, 62.0)))
		var dauer := roundi(5.0 + (1.0 - k) * r.randf_range(4.0, 30.0))
		fehler.append({"id": id, "von": von, "bis": -1 if r.randf() < (1.0 - k) * 0.18 else von + dauer})
	p["fehler"] = fehler
	p.merge(wunsch, true)
	p["sorte"] = load("res://addons/grow_framework/sorten/%s.tres" % p.sorte_id)
	return p


# Ausgesuchte Nummern, bei denen man den Fehler sieht und er etwas kostet (test/bericht_themen.gd).
# Falscher pH und Trauermücken fehlen: Im Modell kosten sie so wenig, dass es nichts zu zeigen gibt.
const THEMEN := {"zuviel_wasser": [8, 23, 22, 5], "durst": [2, 9, 17, 23, 15], "zuviel_duenger": [1, 9, 2, 4, 23], "zuwenig_duenger": [22, 21, 2], "hitze": [15, 22, 17, 3, 9],
	"dunkel": [23, 16, 15, 9, 22], "feucht": [1, 16, 17, 22, 23], "spinnmilben": [19, 12, 9], "blattlaeuse": [1, 20, 16, 3, 22], "thripse": [4, 9, 17, 3, 15], "mehltau": [5, 16, 1, 13], "lst": [6, 4, 2, 7, 1], "scrog": [6, 7, 2, 4, 1]}
# Themen, bei denen nichts schiefgeht: Hier geht es um die Technik.
const TECHNIK := ["lst", "scrog"]
const EHRLICH := "Einen sauberen Versuch, ob LST oder ein Netz mehr Ertrag bringt, haben wir nicht gefunden. Das Modell rechnet nur, was Licht, Blätter und Platz hergeben."
# Ein Bericht zu einem bestimmten Fehler, für Reels. Genau ein Fehler, spät genug bemerkt, dass man ihn sieht.
static func thema(id: String, nr: int) -> Dictionary:
	if id in TECHNIK:
		var q := RandomNumberGenerator.new()
		q.seed = hash([nr, id, "technik"])
		var netz := id == "scrog"
		return wuerfle(nr, {"stufe": 3, "form": id, "fehler": [], "auto": false, "toppen": netz, "kein_mehltau": true, "pflanzen": 1, "zelt": "80 x 80" if netz else "60 x 60", "m2": 0.64 if netz else 0.36,
			"flaeche": 0.64 if netz else 0.36, "substrat": "erde", "topf": 20.0 if netz else 11.0, "veg_tage": 34, "watt": 200 if netz else 120, "ppfd": 640.0, "feuchte_bluete": 46.0, "temp": 25.0, "ernte_bei": q.randf_range(0.98, 1.03), "binden_ab": 9.0})
	var r := RandomNumberGenerator.new()
	r.seed = hash([nr, id, "thema"])
	var frueh: bool = id in ["zuwenig_duenger", "zuviel_wasser", "dunkel"]
	var von := roundi(r.randf_range(16.0, 28.0) if frueh else (r.randf_range(52.0, 64.0) if id == "feucht" else r.randf_range(24.0, 44.0)))
	var w := {"stufe": r.randi_range(0, 1), "fehler": [{"id": id, "von": von, "bis": von + r.randi_range(14, 30)}], "geduld": 30.0}
	if id in ["zuviel_wasser", "durst", "trauermuecken"]: w["substrat"] = "erde"
	if id != "mehltau": w["kein_mehltau"] = true
	return wuerfle(nr, w)

# --- Mitschreiben --------------------------------------------------------------------------
var plan := {}
var wochen := []          # [{"woche", "phase", "hoehe", "licht", ..., "satz", "was"}]
var ende := {}
var _alt := {"n": 0, "l": 0.0}
var _war_bluete := false
var _gesagt := {}

func fange_an(p: Dictionary) -> void:
	plan = p
	wochen = []
	ende = {}
	_alt = {"n": 0, "l": 0.0}
	_war_bluete = false
	_gesagt = {}

# Nach jeder Stunde aufrufen. Schreibt am Ende jeder Woche einen Eintrag und am Schluss die Ernte.
# Gibt true zurück, wenn gerade etwas dazukam.
func merke(l: GrowLauf) -> bool:
	if ende.size() > 0: return false
	if l.fertig:
		_woche(l)
		_schluss(l)
		return true
	if l.stunden > 0 and l.stunden % 168 == 0:
		_woche(l)
		return true
	return false

func _woche(l: GrowLauf) -> void:
	var p := l.pflanze
	var w := maxi(1, ceili(l.stunden / 168.0))
	if not wochen.is_empty() and wochen[-1].woche == w: return
	var b := p.bluete
	var tage := mini(7, maxi(1, l.stunden / 24 - (w - 1) * 7))
	var was := ""
	# Das Wichtigste zuerst: ein gefundener Fehler, dann ein neuer, dann Blüte und Alltag.
	var neu := l.getan.filter(func(x): return x[0] >= (w - 1) * 7 and x[0] < w * 7).map(func(x): return x[1])
	for x in neu: if x.begins_with("aus:"): was = x
	if was == "": for x in neu: if x.begins_with("an:"): was = x
	if was == "" and "toppen" in neu: was = "toppen"
	if was == "" and "binden" in neu: was = "binden"
	if was in ["", "toppen"]: for x in neu: if x in ["lst", "lst2", "netz", "netz2", "netz_voll"]: was = x
	if was == "":
		if w == 1: was = "start"
		elif w == 2: was = "keim"
		elif b > 0.0 and not _war_bluete: was = "bluete_start" if not bool(plan.auto) else "bluete"
		elif b >= 0.86: was = "reif"
		elif b > 0.0: was = "bluete"
		else: was = "wuchs"
	if b > 0.0: _war_bluete = true
	_gesagt[was] = int(_gesagt.get(was, 0)) + 1
	wochen.append({"woche": w, "tag": int(l.tag), "phase": "Blüte" if b > 0.0 else ("Keimling" if w <= 2 else "Wachstum"), "hoehe": roundi(l.hoehe() * 100.0), "stunden": roundi(l.lichtstunden), "ppfd": roundi(l.licht),
		"temp": roundi(l.temp), "feuchte": roundi(l.feuchte), "liter": snappedf((l.liter - float(_alt.l)) / tage * 7.0, 0.1), "male": l.gegossen - int(_alt.n), "ec": snappedf(l.ec, 0.1),
		"laub": snappedf(p.laubflaeche(), 0.01), "bluete_g": snappedf(p.massen().bluete, 0.1), "gesund": p.gesund, "probleme": p.probleme().filter(func(x): return x[1] >= 2).map(func(x): return x[0]),
		"was": was, "neu": neu, "laeuft": GrowLauf.FEHLER.keys().filter(func(x): return l.hat(x) or ("an:" + x) in neu), "satz": GrowFigur.satz(was, int(plan.saat), int(_gesagt[was]))})
	_alt = {"n": l.gegossen, "l": l.liter}

func _schluss(l: GrowLauf) -> void:
	var g := l.gramm()
	var ref := float(GrowDaten.ertrag("de_lampe").mitte)
	ende = {"wie": l.wie, "tage": int(l.tag), "bluete": l.bluetetag(), "gramm": g, "frisch": l.gramm_frisch(), "gesamt": g * int(plan.pflanzen), "g_watt": g * int(plan.pflanzen) / maxf(1.0, plan.watt), "g_m2": g / maxf(0.01, plan.flaeche),
		"hoehe": roundi(l.hoehe() * 100.0), "schimmel": l.pflanze.schimmel, "thc": l.pflanze.thc_jetzt(), "liter": l.liter, "fehler": l.plan.fehler, "umgestellt": l.umgestellt,
		"was": "tot" if l.wie == "tot" else ("ernte_viel" if g > ref * 1.6 else ("ernte_mittel" if g > ref * 0.65 else "ernte_wenig"))}
	ende["satz"] = GrowFigur.TOT.get(hauptfehler().get("id", ""), "Der Schaden war zu groß, sie konnte sich nicht mehr erholen.") if l.wie == "tot" else "Frisch gewogen %d g. Beim Trocknen gehen gut drei Viertel als Wasser weg." % roundi(ende.frisch)

# Die anderen Pflanzen im selben Zelt: gleiche Pflege, gleiche Fehler, aber jede aus ihrem eigenen Korn.
func geschwister() -> Array:
	var l := []
	for i in range(1, int(plan.pflanzen)):
		var q: Dictionary = plan.duplicate()
		q["saat"] = absi(hash([int(plan.saat), i, "geschwister"])) % 99999 + 1
		l.append(q)
	return l
# je: Gramm von jeder Pflanze, die erste ist die aus dem Bericht.
func alle(je: Array) -> void:
	ende["je"] = je
	ende.gesamt = je.reduce(func(a, x): return a + x, 0.0)
	ende["mittel"] = ende.gesamt / je.size()
	ende.g_watt = ende.gesamt / maxf(1.0, plan.watt)
	if ende.wie != "tot" and je.size() > 1: ende.satz = "Alle zusammen frisch gewogen %d g. Beim Trocknen gehen gut drei Viertel als Wasser weg." % roundi(ende.gesamt * float(ende.frisch) / maxf(ende.gramm, 0.01))
func einzeln() -> String:
	var l: Array = ende.get("je", []).filter(func(x): return x > 0.5).map(func(x): return str(roundi(x)))
	var tot: int = ende.get("je", []).size() - l.size()
	var t: String = "" if l.is_empty() else (l[0] + " g" if l.size() == 1 else ", ".join(l.slice(0, -1)) + " und %s g" % l[-1])
	return t if tot == 0 else "%s, %s" % [t, "eine ging ein" if tot == 1 else "%d gingen ein" % tot]

# Der teuerste Fehler, gemessen daran, wie lange er lief. Leer, wenn alles glatt lief.
func hauptfehler() -> Dictionary:
	var best := {}
	var hoch := 0.0
	const TEUER := {"spinnmilben": 3.0, "feucht": 3.0, "mehltau": 2.0, "blattlaeuse": 2.0, "hitze": 2.0, "zuviel_wasser": 1.6, "zuviel_duenger": 1.2, "zuwenig_duenger": 1.2, "dunkel": 1.0, "durst": 1.0, "thripse": 0.8, "trauermuecken": 0.4}
	for f in ende.get("fehler", plan.fehler):
		var bis: float = float(ende.get("tage", 100)) if int(f.bis) < 0 else minf(float(f.bis), ende.get("tage", 100))
		var x := (bis - float(f.von)) * float(TEUER.get(f.id, 1.0))
		if x > hoch:
			hoch = x
			best = f
	return best

# Derselbe Grow ohne diesen Fehler.
static func ohne(p: Dictionary, id: String) -> Dictionary:
	var q := p.duplicate()
	q["fehler"] = p.fehler.filter(func(f): return f.id != id)
	if id == "mehltau": q["kein_mehltau"] = true
	if id == "feucht": q["feuchte_bluete"] = minf(float(p.get("feuchte_bluete", 50.0)), 46.0)
	return q

# Womit man diesen Grow vergleicht: ohne den größten Fehler, oder ohne die Technik, um die es geht.
# Leer, wenn es nichts zu vergleichen gibt.
func gegenprobe() -> Dictionary:
	if plan.get("form", "") != "":
		var q := plan.duplicate(true)
		q.erase("form")
		q["toppen"] = false
		q["veg_tage"] = maxi(int(ende.get("umgestellt", plan.veg_tage)), 1)      # gleich viele Tage, damit es gerecht ist
		return q
	var hf := hauptfehler()
	return {} if hf.is_empty() else ohne(plan, hf.id)

# In einem Rutsch, ohne Bilder. Für Tests und den Vergleich mit den Studien.
static func rechne(wo: Node, p: Dictionary) -> GrowBericht:
	var war: float = GrowZeit.minute
	var l := GrowLauf.new()
	wo.add_child(l)
	var b := GrowBericht.new()
	b.fange_an(p)
	l.beginne(p)
	while not l.fertig:
		l.stunde_weiter()
		b.merke(l)
	l.free()
	GrowZeit.minute = war
	return b
