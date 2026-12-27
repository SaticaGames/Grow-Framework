class_name GrowSpur
extends RefCounted
# Die Aufzeichnung eines simulierten Grows: jeden Tag eine Zeile mit allem, was zählt, dazu was
# passiert ist. Daraus kommen die Diagramme, die Kennzahlen und der Vergleich zweier Grows.
#
# ProgSim schreibt mit, sobald sim.spur gesetzt ist. Mit sim.sichern liegt je Tag auch ein voller
# Schnappschuss dabei (fotos), damit man zurückspulen kann. Die Schnappschüsse bleiben im Speicher.

# Spalte: [Name, Einheit, Nachkommastellen]
const SPALTEN := {
	"hoehe": ["Höhe", "cm", 0], "bluete": ["Blüte", "g", 1], "blatt": ["Blatt", "g", 1], "stamm": ["Stiel", "g", 1], "wurzel": ["Wurzel", "g", 1],
	"laub": ["Blattfläche", "m²", 2], "thc": ["THC", "%", 1], "terpene": ["Terpene", "%", 2], "gesund": ["Gesundheit", "%", 0],
	"wasser": ["Wasser im Topf", "%", 0], "ph": ["pH im Topf", "", 1], "ec": ["Dünger im Topf", "EC", 1],
	"ppfd": ["Licht an der Spitze", "µmol", 0], "stunden": ["Licht an", "Stunden", 1], "dli": ["Licht am Tag", "mol je m²", 1],
	"temp": ["Temperatur", "Grad", 1], "feuchte": ["Luftfeuchte", "%", 0], "vpd": ["VPD", "kPa", 2],
	"liter": ["Wasser bisher", "Liter", 1], "plage": ["Schädlinge", "%", 0], "schimmel": ["Schimmel", "%", 0], "reife": ["Blüte fertig", "%", 0], "strom": ["Lampenstrom bisher", "kWh", 1]}
# Was der Grower einstellt oder beeinflusst. Nur das kommt als Grund für einen Unterschied in Frage.
const EINFLUSS := ["dli", "temp", "feuchte", "ec", "ph", "wasser"]
const WER := {"Licht": "zu wenig Licht", "Temperatur": "die Temperatur", "Wasser": "das Wasser im Topf", "Durst": "zu wenig Wasser", "Nässe": "zu viel Wasser", "Salz": "zu viel Salz im Topf", "Luft": "die Luft (VPD)", "Nahrung": "die Nahrung",
	"Wurzeln": "zu wenig Wurzeln", "Fäule": "faulende Wurzeln", "Ruhe": "die Erholung nach Schnitten", "Schädlinge": "Schädlinge", "Mehltau": "Mehltau"}
const HILFT := {"Wurzeln": "Topf groß genug wählen und nicht zu nass halten.", "Durst": "Früher gießen, bevor die Blätter hängen.", "Nässe": "Erst wieder gießen, wenn der Topf leicht ist.", "Salz": "Einmal mit viel klarem Wasser spülen, danach weniger düngen.",
	"Fäule": "Abtrocknen lassen. Der Topf braucht Löcher, und im Untersetzer darf kein Wasser stehen.", "Schädlinge": "Nützlinge aussetzen oder abspülen, und jede Woche Blätter umdrehen.", "Mehltau": "Luft trockener halten, Ventilator an, befallene Blätter weg."}
const JUNG := 30          # bis dahin sind kleine Wurzeln normal
const LED := 2.7              # µmol je Joule, gute LED
const AN_DER_PFLANZE := 0.85  # so viel davon kommt auf der Fläche an

var name := ""
var sorte := ""
var aufbau := ""
var flaeche := 0.25
var zelt := {}                # {"art", "b", "t", "h"} in Metern, leer ohne Zelt
var zahl := 1                 # Pflanzen im Zelt. Alle Werte gelten für eine, bei mehreren im Durchschnitt.
var ph_gut := [5.8, 6.8]
var werte := {}               # Spalte -> PackedFloat32Array, ein Wert je Tag
var phasen := []              # [[Tag, "Wachstum"], ...]
var bremse := []              # je Tag, was am meisten gebremst hat
var tipps := {}               # Bremse -> was hilft
var ereignisse := []          # [[Tag, Art, Text], ...]   Art: hand, warnung, fehler, gut, neu
var ende := {}                # {"wie": "ernte" oder "tot", "tag", "gramm"}
var bericht := {}             # {"nummer", "stufe"}, wenn es ein Grow-Bericht von Balduin ist
var fotos := []
var heute := {}               # der Stand vor dem Zurückspulen

func _init() -> void: for s in SPALTEN: werte[s] = PackedFloat32Array()

func tage() -> int: return werte.hoehe.size()
func wert(spalte: String, t: int) -> float: return werte[spalte][clampi(t, 0, tage() - 1)] if tage() > 0 else 0.0
func letzter(spalte: String) -> float: return wert(spalte, tage() - 1)

func schreibe(z: Dictionary) -> void: for s in SPALTEN: werte[s].append(float(z.get(s, 0.0)))
func streiche_letzten() -> void:
	for s in SPALTEN: werte[s].resize(werte[s].size() - 1)
	bremse.pop_back()
func merke(t: float, art: String, text: String) -> void:
	# Dieselbe Warnung alle paar Stunden sagt nichts Neues.
	for i in range(ereignisse.size() - 1, maxi(-1, ereignisse.size() - 6), -1): if ereignisse[i][2] == text and t - float(ereignisse[i][0]) < 3.0: return
	ereignisse.append([snappedf(t, 0.01), art, text])

func phase_am(t: float) -> String:
	var p := ""
	for x in phasen: if float(x[0]) <= t: p = x[1]
	return p
func bluete_ab() -> int:
	for x in phasen: if x[1] in ["Vorblüte", "Blüte"]: return int(x[0])
	return -1

# Ein neuer Verlauf, der bis zum Tag t gleich ist. Diese Aufzeichnung bleibt, wie sie ist.
func bis(t: int) -> GrowSpur:
	var n := GrowSpur.new()
	for f in ["name", "sorte", "aufbau", "flaeche", "ph_gut", "zelt", "zahl"]: n.set(f, get(f))
	for s in SPALTEN: n.werte[s] = werte[s].slice(0, t + 1)
	n.phasen = phasen.filter(func(x): return float(x[0]) <= t)
	n.bremse = bremse.slice(0, t + 1)
	n.tipps = tipps.duplicate()
	n.ereignisse = ereignisse.filter(func(x): return float(x[0]) <= t)
	n.fotos = fotos.slice(0, t + 1)
	return n

# --- Auswerten ------------------------------------------------------------------------------
func punkte(spalte: String) -> PackedVector2Array:
	var l := PackedVector2Array()
	var w: PackedFloat32Array = werte[spalte]
	for i in w.size(): l.append(Vector2(i, w[i]))
	return l

func masse(t: int) -> float: return wert("bluete", t) + wert("blatt", t) + wert("stamm", t) + wert("wurzel", t)
# Zuwachs am Tag, über drei Tage geglättet: Einzelne Tage springen mit jedem Gießen.
func zuwachs() -> PackedVector2Array:
	var l := PackedVector2Array()
	# Der letzte Tag nach Ernte oder Tod ist nicht voll und würde die Kurve verbiegen.
	var n := tage() - (0 if ende.is_empty() else 1)
	for i in range(1, n):
		var a := maxi(0, i - 2)
		var b := mini(n - 1, i + 1)
		l.append(Vector2(i, maxf(0.0, (masse(b) - masse(a)) / maxf(1.0, b - a))))
	return l

func summe(spalte: String, bis_ := 99999) -> float:
	var s := 0.0
	for i in range(1, mini(tage(), bis_ + 1)): s += werte[spalte][i]      # Tag 0 hat noch kein Licht bekommen
	return s
func schnitt(spalte: String, von := 0) -> float:
	var s := 0.0
	var n := 0
	for i in range(clampi(von, 0, tage()), tage()):
		s += werte[spalte][i]
		n += 1
	return s / n if n > 0 else 0.0

func gramm() -> float: return float(ende.gramm) if ende.has("gramm") else letzter("bluete") / 0.885
# Strom für die Lampe über dieser einen Pflanze, wenn eine gute LED das Licht macht.
func gesamt() -> float: return float(ende.get("gesamt", gramm() * zahl))
# Mit Zelt hat die Lampe mitgezählt. Ohne wird aus dem Licht auf der Fläche zurückgerechnet.
func strom(bis_ := 99999) -> float: return wert("strom", bis_) if not zelt.is_empty() else strom_gerechnet(bis_)
func strom_gerechnet(bis_ := 99999) -> float: return summe("dli", bis_) * flaeche * 1000000.0 / (LED * AN_DER_PFLANZE) / 3600000.0

# Bremsen nach Tagen sortiert: [["Licht", 38], ...]
func bremsen(ab := {}) -> Array:
	var n := {}
	for i in bremse.size():
		var x: String = bremse[i]
		if x != "" and i >= int(ab.get(x, 0)): n[x] = int(n.get(x, 0)) + 1
	var l := n.keys().map(func(k): return [k, n[k]])
	l.sort_custom(func(a, b): return a[1] > b[1])
	return l

# Tage außerhalb des guten Bereichs. bereich bekommt den Tag und gibt [von, bis].
func daneben(spalte: String, bereich: Callable) -> Array:
	var drunter := 0
	var drueber := 0
	for i in range(1, tage()):
		var g: Array = bereich.call(i)
		var w: float = werte[spalte][i]
		# Beim Gießen geht es jeden Tag auf und ab. Da zählt das Mittel aus vier Tagen.
		if spalte == "wasser" and i >= 4: w = (w + werte[spalte][i - 1] + werte[spalte][i - 2] + werte[spalte][i - 3]) / 4.0
		if w < g[0]: drunter += 1
		elif w > g[1]: drueber += 1
	return [drunter, drueber]

func gut_temp(_t: float) -> Array: return [20.0, 28.0]
func gut_feuchte(t: float) -> Array: return [40.0, 58.0] if bluete_ab() >= 0 and t >= bluete_ab() else [50.0, 72.0]
func gut_wasser(_t: float) -> Array: return [35.0, 90.0]
func gut_ph(_t: float) -> Array: return ph_gut

static func _tage(n: int) -> String: return "1 Tag" if n == 1 else "%d Tagen" % n
static func _k(x: float, n := 1) -> String: return GrowStil.komma(x, n)

# Die Auswertung in Worten. Feste Regeln, keine KI. Zeilen: [Text, Art]
func urteil() -> Array:
	var l := []
	var n := tage() - 1
	if n < 3: return [["Noch zu kurz für eine Auswertung. Lass sie ein paar Tage wachsen.", "leise"]]
	if ende.get("wie", "") == "tot":
		l.append(["An Tag %d eingegangen." % ende.tag, "fehler"])
		var davor := []
		for x in ereignisse: if x[1] in ["fehler", "warnung"] and x[2] != "Eingegangen" and float(x[0]) > float(ende.tag) - 21.0 and not davor.any(func(y): return y.begins_with(x[2])): davor.append("%s (Tag %d)" % [x[2], int(x[0])])
		if not davor.is_empty(): l.append(["Davor: %s." % ", ".join(davor.slice(-4)), "warnung"])
	elif ende.get("wie", "") == "ernte" and zahl > 1:
		l.append(["An Tag %d geerntet, zusammen %d g getrocknete Blüten von %d Pflanzen." % [ende.tag, roundi(gesamt()), zahl], "gut"])
		var je: Array = ende.get("je", [])
		if je.size() == zahl:
			var gut := je.find(je.max())
			var klein := je.find(je.min())
			l.append(["Pflanze %d brachte am meisten: %d g. Pflanze %d am wenigsten: %d g." % [gut + 1, roundi(je[gut]), klein + 1, roundi(je[klein])], ""])
			if je[gut] > je[klein] * 1.25: l.append(["Gleiches Zelt, gleiche Pflege: Der Rest ist Erbgut und Platz unter der Lampe.", "leise"])
	elif ende.get("wie", "") == "ernte": l.append(["An Tag %d geerntet, %d g getrocknete Blüten." % [ende.tag, roundi(gramm())], "gut"])
	elif zahl > 1: l.append(["Sie wachsen noch: Tag %d, %s." % [n, phase_am(n)], ""])
	else: l.append(["Sie wächst noch: Tag %d, %s." % [n, phase_am(n)], ""])
	var z := zuwachs()
	var best := Vector2.ZERO
	for p in z: if p.y > best.y: best = p
	if best.y > 0.05: l.append([("Am schnellsten wuchs sie um Tag %d mit %s g am Tag." if zahl == 1 else "Am schnellsten wuchsen sie um Tag %d, jede mit %s g am Tag.") % [int(best.x), _k(best.y)], ""])
	var br := bremsen({"Wurzeln": JUNG}).filter(func(x): return not x[0] in ["CO2", "Nichts"] and x[1] >= 2)
	if br.is_empty(): l.append(["Gebremst hat nichts Besonderes. Mehr ginge nur mit mehr CO2.", "gut"])
	for x in br.slice(0, 2 if br.size() > 1 and br[1][1] * 3 >= br[0][1] else 1):
		l.append(["%s: %s, an %s." % ["Größte Bremse" if x == br[0] else "Dazu", WER.get(x[0], x[0]), _tage(x[1])], "warnung"])
		var tipp: String = HILFT.get(x[0], tipps.get(x[0], ""))
		if tipp != "": l.append(["Was hilft: %s" % tipp, "leise"])
	for x in [["temp", gut_temp, "zu kalt", "zu heiß"], ["feuchte", gut_feuchte, "die Luft zu trocken", "die Luft zu feucht"], ["wasser", gut_wasser, "der Topf zu trocken", "der Topf zu nass"], ["ph", gut_ph, "der pH im Topf zu niedrig", "der pH im Topf zu hoch"]]:
		var d := daneben(x[0], x[1])
		for i in 2: if d[i] >= maxi(3, n / 12): l.append(["An %s war es %s." % [_tage(d[i]), x[2 + i]] if x[0] == "temp" else "An %s war %s." % [_tage(d[i]), x[2 + i]], "warnung"])
	return l

# Was macht den Unterschied zu einem anderen Grow? Das größte Auseinanderliegen bei dem, was der Grower steuert.
func gegen(b: GrowSpur) -> Array:
	var l := []
	var ga := gramm()
	var gb := b.gramm()
	var fertig := not ende.is_empty() and not b.ende.is_empty()
	if fertig and zahl != b.zahl: l.append(["Zusammen %d g von %s gegen %d g von %s." % [roundi(gesamt()), _pfl(zahl), roundi(b.gesamt()), _pfl(b.zahl)], ""])
	if fertig and zahl != b.zahl: l.append(["Auf die Fläche gerechnet: %d g je m² gegen %d g je m²." % [roundi(ga / maxf(flaeche, 0.01)), roundi(gb / maxf(b.flaeche, 0.01))], "gut" if ga / flaeche >= gb / b.flaeche else "fehler"])
	elif fertig and maxf(ga, gb) > 0.5:
		var d := ga - gb
		if gb < 0.5: l.append(["%d g statt gar nichts bei „%s“." % [roundi(ga), b.name], "gut"])
		else: l.append(["%s%d g gegen „%s“, das sind %s%d %%." % ["+" if d >= 0.0 else "−", absi(roundi(d)), b.name, "+" if d >= 0.0 else "−", absi(roundi(d / gb * 100.0))], "gut" if d >= 0.5 else ("fehler" if d <= -0.5 else "")])
	elif not fertig: l.append(["Noch nicht beide fertig. Der Ertrag lässt sich erst nach der Ernte vergleichen.", "leise"])
	var gleich := gleich_bis(b)
	if gleich > 0: l.append(["Bis Tag %d waren beide gleich." % gleich, "leise"])
	var von := maxi(gleich, 0)
	var spanne := {"dli": 12.0, "temp": 4.0, "feuchte": 12.0, "ec": 1.2, "ph": 0.7, "wasser": 25.0}
	var u := EINFLUSS.map(func(s): return [s, schnitt(s, von), b.schnitt(s, von)])
	u.sort_custom(func(x, y): return absf(x[1] - x[2]) / spanne[x[0]] > absf(y[1] - y[2]) / spanne[y[0]])
	var x: Array = u[0]
	if absf(x[1] - x[2]) / spanne[x[0]] > 0.15:
		var s: Array = SPALTEN[x[0]]
		l.append(["Der größte Unterschied: %s, im Schnitt %s statt %s%s." % [s[0], _k(x[1], s[2]), _k(x[2], s[2]), (" " + s[1]) if s[1] != "" else ""], ""])
	return l

static func _pfl(n: int) -> String: return "1 Pflanze" if n == 1 else "%d Pflanzen" % n

func gleich_bis(b: GrowSpur) -> int:
	var n := mini(tage(), b.tage())
	for i in n:
		for s in ["hoehe", "blatt", "bluete", "dli", "temp"]:
			if absf(werte[s][i] - b.werte[s][i]) > 0.011 * maxf(1.0, absf(werte[s][i])): return i - 1
	return n - 1

# --- Tabelle, Speichern ---------------------------------------------------------------------
# Für Excel und Co: Semikolon, Komma in den Zahlen.
func tabelle() -> String:
	var kopf := ["Tag", "Phase"]
	for s in SPALTEN: kopf.append(SPALTEN[s][0] + (" (%s)" % SPALTEN[s][1] if SPALTEN[s][1] != "" else ""))
	kopf.append_array(["Bremst am meisten", "Was war"])
	var l := [";".join(kopf)]
	for i in tage():
		var z := [str(i), phase_am(i)]
		for s in SPALTEN: z.append(_k(werte[s][i], SPALTEN[s][2]).replace(".", ","))
		z.append(bremse[i] if i < bremse.size() else "")
		z.append(", ".join(ereignisse.filter(func(x): return int(x[0]) == i).map(func(x): return String(x[2]).replace(";", ","))))
		l.append(";".join(z))
	return "\n".join(l)

func speichern() -> Dictionary:
	var w := {}
	for s in SPALTEN: w[s] = Array(werte[s]).map(func(x): return snappedf(x, 0.001 if SPALTEN[s][2] >= 2 else 0.01))
	return {"name": name, "sorte": sorte, "aufbau": aufbau, "flaeche": flaeche, "zelt": zelt, "zahl": zahl, "ph_gut": ph_gut, "werte": w, "phasen": phasen, "bremse": bremse, "tipps": tipps, "ereignisse": ereignisse, "ende": ende, "bericht": bericht}

static func aus(d: Dictionary) -> GrowSpur:
	var n := GrowSpur.new()
	for f in ["name", "sorte", "aufbau"]: n.set(f, str(d.get(f, "")))
	n.flaeche = float(d.get("flaeche", 0.25))
	n.zahl = maxi(1, int(d.get("zahl", 1)))
	for f in ["ph_gut", "phasen", "bremse", "ereignisse"]: if d.get(f) is Array: n.set(f, d[f])
	for f in ["tipps", "ende", "bericht", "zelt"]: if d.get(f) is Dictionary: n.set(f, d[f])
	var w: Dictionary = d.get("werte", {})
	var lang: int = w.get("hoehe", []).size()
	for s in SPALTEN:
		var p := PackedFloat32Array(w.get(s, []))
		p.resize(lang)
		n.werte[s] = p
	if n.ende.has("tag"): n.ende.tag = int(n.ende.tag)
	return n
