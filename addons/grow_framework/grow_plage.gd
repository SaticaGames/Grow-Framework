class_name GrowPlage

# Schädlinge als Population statt als Balken.
# Sie vermehren sich je nach Temperatur, wandern auf Nachbarpflanzen und lassen sich
# mit Nützlingen bekämpfen. Zahlen in Anlehnung an die Recherche in PFLANZE.md.

const ARTEN: = {
	"spinnmilben": {
		"name": "Spinnmilben",
		"wo": "blatt",
		"opt": 29.0, # bei dieser Temperatur am schnellsten
		"min": 12.0,
		"max": 40.0,
		"trocken": true, # mag trockene Luft
		"tempo": 0.34, # Vermehrung pro Tag im Optimum
		"wandert": 0.1,
		"schaden": 0.9,
		"gegen": ["raubmilben", "spray", "neem", "kaliseife"],
		"sieht": "Feine helle Punkte, später Gespinst.",
		"grund": "Milben mögen es warm und trocken. Bei 30 Grad verdoppeln sie sich in gut zwei Tagen.",
		"tu": "Raubmilben ausbringen, Luft feuchter, einsprühen."},
	"thripse": {
		"name": "Thripse", "wo": "blatt", "opt": 27.0, "min": 10.0, "max": 36.0, "trocken": false, "tempo": 0.2, "wandert": 0.16, "schaden": 0.6,
		"gegen": ["raubmilben", "nematoden", "spray", "neem", "kaliseife"],
		"sieht": "Silbrige Kratzer mit schwarzen Punkten.", "grund": "Winzige Insekten raspeln die Blätter an. Ein Teil der Larven sitzt in der Erde.", "tu": "Blaue Tafeln, Raubmilben, zweimal im Abstand von Tagen einsprühen."},
	"blattlaeuse": {
		"name": "Hanfblattläuse", "wo": "blatt", "opt": 23.0, "min": 8.0, "max": 29.0, "trocken": false, "tempo": 0.3, "wandert": 0.14, "schaden": 0.5,
		"gegen": ["florfliegen", "marienkaefer", "spray", "neem", "kaliseife"],
		"sieht": "Klebrige Blätter, kleine Tiere unter den Blättern, später Rußtau.", "grund": "Die Hanfblattlaus. Über 28 Grad geht es ihr schlecht, bei 20 bis 25 Grad macht eine Laus über 100 Junge.", "tu": "Florfliegenlarven oder Marienkäfer, klebrige Blätter abwaschen."},
	"trauermuecken": {
		"name": "Trauermücken", "wo": "erde", "opt": 24.0, "min": 10.0, "max": 32.0, "trocken": false, "tempo": 0.26, "wandert": 0.2, "schaden": 0.35,
		"gegen": ["nematoden", "raubmilben", "trocken"],
		"sieht": "Kleine schwarze Mücken über der Erde.", "grund": "Die Larven fressen in nasser Erde an den Wurzeln und schleppen Pilze ein.", "tu": "Oben abtrocknen lassen, Gelbtafeln, Nematoden gießen."},
	"wurzellaeuse": {
		"name": "Wurzelläuse", "wo": "erde", "opt": 25.0, "min": 12.0, "max": 33.0, "trocken": false, "tempo": 0.17, "wandert": 0.06, "schaden": 0.75,
		"gegen": ["nematoden", "raubmilben"],
		"sieht": "Sie kümmert ohne Grund, am Topfrand sitzt weißer Flaum.", "grund": "Läuse an den Wurzeln. Man sieht sie erst, wenn man den Topf anhebt.", "tu": "Nematoden gießen, Topf tauschen, nicht umtopfen ohne Kontrolle."}}

# Nützlinge: wie schnell sie fressen und bei welcher Temperatur sie arbeiten.
const NUETZLINGE: = {
	"raubmilben": {"name": "Raubmilben", "frisst": ["spinnmilben", "thripse", "trauermuecken", "wurzellaeuse"], "tempo": 0.42, "min": 18.0, "max": 32.0, "haelt": 21.0},
	"florfliegen": {"name": "Florfliegenlarven", "frisst": ["blattlaeuse", "thripse"], "tempo": 0.55, "min": 14.0, "max": 32.0, "haelt": 12.0},
	"marienkaefer": {"name": "Marienkäfer", "frisst": ["blattlaeuse"], "tempo": 0.48, "min": 15.0, "max": 33.0, "haelt": 18.0},
	"nematoden": {"name": "Nematoden", "frisst": ["trauermuecken", "wurzellaeuse", "thripse"], "tempo": 0.35, "min": 12.0, "max": 30.0, "haelt": 14.0}}

# Mittel. wirkung = Anteil, der stirbt. eier = wirkt auch auf Eier.
const MITTEL: = {
	"spray": {"name": "Abspülen", "wirkung": 0.5, "eier": false, "nuetzlinge": 0.1, "rueckstand": 0.0},
	"neem": {"name": "Neemöl", "wirkung": 0.72, "eier": false, "nuetzlinge": 0.45, "rueckstand": 0.35},
	"kaliseife": {"name": "Kaliseife", "wirkung": 0.65, "eier": false, "nuetzlinge": 0.3, "rueckstand": 0.1},
	"bt": {"name": "Bacillus thuringiensis", "wirkung": 0.6, "eier": false, "nuetzlinge": 0.0, "rueckstand": 0.0},
	"trocken": {"name": "Austrocknen lassen", "wirkung": 0.4, "eier": true, "nuetzlinge": 0.0, "rueckstand": 0.0}}


static func info(id: String) -> Dictionary: return ARTEN.get(id, {})
static func liste() -> Array: return ARTEN.keys()


# Vermehrungstempo pro Tag bei dieser Temperatur und Luftfeuchte.
static func tempo(id: String, temp: float, feuchte: float) -> float:
	var a: Dictionary = ARTEN.get(id, {})
	if a.is_empty(): return 0.0
	var lo: float = a.min
	var hi: float = a.max
	if temp <= lo or temp >= hi: return - 0.12
	# Glockenkurve mit steilem Abfall über dem Optimum, wie bei echten Milben und Läusen.
	var o: float = a.opt
	var x: = (temp - o) / ((hi - o) if temp > o else (o - lo))
	var f: = clampf(1.0 - x * x, 0.0, 1.0)
	var luft: = 1.0
	if a.trocken: luft = clampf(remap(feuchte, 35.0, 70.0, 1.25, 0.55), 0.5, 1.3)
	else: luft = clampf(remap(feuchte, 35.0, 75.0, 0.8, 1.15), 0.75, 1.2)
	return float(a.tempo) * f * luft


# Ein Schritt für eine Population. befall ist ein Dictionary auf der Pflanze:
#   {"spinnmilben": {"zahl": 0.06, "eier": 0.02, "resistenz": 0.0}}
# zahl ist 0 bis 1 und meint, wie voll die Pflanze ist.
static func schritt(befall: Dictionary, helfer: Dictionary, d: float, temp: float, feuchte: float, luftbewegung: = 1.0) -> void:
	for id in befall.keys():
		var b: Dictionary = befall[id]
		var z: float = b.get("zahl", 0.0)
		var e: float = b.get("eier", 0.0)
		if z <= 0.0 and e <= 0.0:
			befall.erase(id)
			continue
		var t: = tempo(id, temp, feuchte) * clampf(luftbewegung, 0.6, 1.0)
		# Aus Eiern werden Tiere.
		var schlupf: = minf(e, d * 0.45 * maxf(t, 0.0) * 3.0)
		e -= schlupf
		z += schlupf
		# Vermehrung, gebremst durch die endliche Pflanze.
		if t > 0.0:
			var neu_eier: = z * t * d * (1.0 - clampf(z, 0.0, 1.0))
			e += neu_eier
		else: z = maxf(0.0, z + z * t * d)
		# Nützlinge fressen.
		for n in helfer.keys():
			var nd: Dictionary = NUETZLINGE.get(n, {})
			if nd.is_empty() or not id in nd.frisst: continue
			var menge: float = helfer[n].get("zahl", 0.0)
			if menge <= 0.0 or temp < float(nd.min) or temp > float(nd.max): continue
			z = maxf(0.0, z - d * float(nd.tempo) * menge * clampf(z * 4.0, 0.0, 1.0))
		b.zahl = clampf(z, 0.0, 1.0)
		b.eier = clampf(e, 0.0, 1.0)
	# Nützlinge halten nicht ewig und verhungern ohne Beute.
	for n in helfer.keys():
		var nd2: Dictionary = NUETZLINGE.get(n, {})
		if nd2.is_empty(): continue
		var da: = 0.0
		for id in befall: if id in nd2.frisst: da = maxf(da, float(befall[id].get("zahl", 0.0)))
		var h: Dictionary = helfer[n]
		h.zahl = maxf(0.0, float(h.get("zahl", 0.0)) - d / float(nd2.haelt) * (1.0 if da > 0.02 else 2.2))
		if float(h.zahl) <= 0.001: helfer.erase(n)


# Wie stark die Pflanze insgesamt leidet. 0 = nichts.
static func druck(befall: Dictionary) -> float:
	var s: = 0.0
	for id in befall: s += float(befall[id].get("zahl", 0.0)) * float(ARTEN.get(id, {}).get("schaden", 0.5))
	return clampf(s, 0.0, 1.0)


# Behandeln. Gibt zurück, wie viel gewirkt hat. Mehrfach dasselbe Mittel macht resistent.
static func behandle(befall: Dictionary, helfer: Dictionary, mittel: String, _ziel: = "") -> float:
	var m: Dictionary = MITTEL.get(mittel, {})
	if m.is_empty(): return 0.0
	var wirkte: = 0.0
	for id in befall.keys():
		if not mittel in ARTEN.get(id, {}).get("gegen", []): continue
		var b: Dictionary = befall[id]
		var r: float = b.get("resistenz", 0.0)
		var w: float = float(m.wirkung) * (1.0 - r)
		b.zahl = maxf(0.0, float(b.get("zahl", 0.0)) * (1.0 - w))
		if m.eier: b.eier = maxf(0.0, float(b.get("eier", 0.0)) * (1.0 - w))
		# Wer oft dasselbe spritzt, züchtet sich seine eigene Plage.
		if float(m.wirkung) > 0.55: b.resistenz = clampf(r + 0.12, 0.0, 0.8)
		wirkte = maxf(wirkte, w)
	if float(m.nuetzlinge) > 0.0:
		for n in helfer.keys(): helfer[n].zahl = maxf(0.0, float(helfer[n].get("zahl", 0.0)) * (1.0 - float(m.nuetzlinge)))
	return wirkte


static func setze_nuetzling(helfer: Dictionary, id: String, menge: = 1.0) -> void:
	if not NUETZLINGE.has(id): return
	helfer[id] = {"zahl": clampf(float(helfer.get(id, {}).get("zahl", 0.0)) + menge, 0.0, 3.0)}


# Rückstand auf der Ernte: Was gespritzt wurde, bleibt eine Weile im Harz.
static func rueckstand(mittel: String) -> float: return float(MITTEL.get(mittel, {}).get("rueckstand", 0.0))
