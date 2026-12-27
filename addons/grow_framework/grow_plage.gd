class_name GrowPlage

# Schädlinge als echte Bevölkerung mit Lebensstadien.
#
# Jede Art besteht aus Eiern, Jungtieren, manchmal Puppen, und ausgewachsenen Tieren. Gezählt
# werden Tiere je Pflanze. Wie schnell ein Stadium vorbei ist, wie viele Eier ein Tier legt und
# wie lange es lebt, hängt an der Temperatur. Wachstumsraten stehen nirgends im Code: Sie ergeben
# sich daraus (siehe tempo()), und test/plage.gd vergleicht sie mit gemessenen Raten.
#
# Woher die Zahlen kommen, steht bei jeder Art unter "beleg":
#   gemessen  Entwicklungszeiten aus einem Laborversuch, die Art steht dabei
#   lose      nur Spannen aus Beratungsblättern
#   geschaetzt eigene Annahme
# Frassplatz (platz) ist überall eine Annahme: Wie viele Tiere auf einem Quadratmeter Blatt
# (bei Erdtieren in einem Liter Topf) Platz haben, bevor nichts mehr wächst.
#
# Auf der Pflanze liegt je Art: {"zahl", "eier", "resistenz", "k"}
#   k     die Tiere selbst, nach Stadium und Alter sortiert
#   zahl  wie voll die Pflanze ist, 0 bis 1. Wurzel aus dem Anteil am Platz, denn ein Befall
#         fällt lange auf, bevor er seinen Platz ausgeschöpft hat.

const ARTEN: = {
	"spinnmilben": {
		"name": "Spinnmilben", "latein": "Tetranychus urticae", "wo": "blatt", "beleg": "gemessen", "trocken": true, "wandert": 0.1, "schaden": 0.9, "platz": 40000.0, "sitzt": "unten", "mm": 0.5,
		"ei": [[12, 25.0], [15, 14.3], [20, 6.7], [30, 2.8], [35, 2.4], [40, 9.0]],
		"jung": [[12, 38.0], [15, 22.0], [20, 9.9], [30, 4.5], [35, 4.2], [40, 14.0]],
		"lebt": [[15, 30.0], [20, 17.8], [25, 13.0], [30, 9.0], [35, 5.0], [40, 1.5]],
		"legt": [[12, 0.0], [15, 0.9], [20, 2.4], [25, 5.0], [30, 7.5], [35, 5.0], [40, 0.0]],
		"weiblich": 0.75, "kommt_durch": 0.82,
		"gegen": ["raubmilben", "persimilis", "spray", "neem", "kaliseife"],
		"sieht": "Feine helle Punkte auf den Blättern, später Gespinst.",
		"grund": "Milben mögen es warm und trocken. Vom Ei bis zum fertigen Tier braucht es bei 20 Grad 17 Tage, bei 30 Grad nur 7.",
		"tu": "Raubmilben ausbringen, Luft feuchter, Blattunterseiten einsprühen. Eier überleben, deshalb nach ein paar Tagen wiederholen."},
	"gallmilben": {
		"name": "Hanfgallmilben", "latein": "Aculops cannabicola", "wo": "blatt", "beleg": "lose", "trocken": true, "wandert": 0.07, "schaden": 0.95, "platz": 1500000.0, "sitzt": "überall", "mm": 0.2,
		"ei": [[12, 14.0], [20, 5.0], [27, 2.6], [32, 2.6], [38, 9.0]],
		"jung": [[12, 22.0], [20, 7.5], [27, 4.6], [32, 4.6], [38, 14.0]],
		"lebt": [[12, 30.0], [27, 21.0], [32, 14.0], [38, 3.0]],
		"legt": [[12, 0.1], [20, 0.9], [27, 1.6], [32, 1.4], [38, 0.0]],
		"weiblich": 0.75, "kommt_durch": 0.8,
		"gegen": ["raubmilben", "kaliseife", "neem"],
		"sieht": "Blattränder rollen sich nach oben, Triebe werden stumpf, matt und gelblich. Kein Gespinst.",
		"grund": "Die Hanfgallmilbe lebt nur auf Cannabis. Sie ist 0,2 Millimeter klein, ohne Lupe sieht man sie nicht, und sie kommt fast immer mit Stecklingen.",
		"tu": "Mit der Lupe an Trieben und Blattstielen suchen. Stark befallene Pflanzen raus, keine Stecklinge davon nehmen."},
	"thripse": {
		"name": "Thripse", "latein": "Frankliniella occidentalis", "wo": "blatt", "beleg": "lose", "trocken": false, "wandert": 0.16, "schaden": 0.6, "platz": 6000.0, "sitzt": "oben", "mm": 1.2,
		"ei": [[10, 30.0], [15, 11.0], [20, 5.7], [27, 3.1], [32, 3.0], [35, 6.0]],
		"jung": [[10, 45.0], [15, 15.0], [20, 8.0], [27, 4.2], [32, 4.0], [35, 8.0]],
		"puppe": [[10, 30.0], [15, 10.0], [20, 5.5], [27, 2.9], [32, 2.8], [35, 6.0]],
		"lebt": [[10, 45.0], [20, 38.0], [27, 28.0], [32, 14.0], [35, 5.0]],
		"legt": [[10, 0.1], [15, 1.0], [20, 2.6], [27, 5.0], [32, 3.0], [35, 0.2]],
		"weiblich": 0.6, "kommt_durch": 0.6,
		"gegen": ["raubmilben", "nematoden", "spray", "neem", "kaliseife"],
		"sieht": "Silbrige Kratzer mit schwarzen Punkten.",
		"grund": "Winzige Insekten raspeln die Blätter an. Die Eier stecken im Blatt, die Puppen liegen in der Erde. Spritzen trifft deshalb nie alle.",
		"tu": "Blaue Tafeln, Raubmilben, Nematoden gegen die Puppen in der Erde. Zweimal im Abstand von Tagen einsprühen."},
	"blattlaeuse": {
		"name": "Hanfblattläuse", "latein": "Phorodon cannabis", "wo": "blatt", "beleg": "gemessen", "trocken": false, "wandert": 0.14, "schaden": 0.5, "platz": 12000.0, "sitzt": "jung", "mm": 2.2, "lebendgebaerend": true,
		"jung": [[8, 32.0], [15, 16.0], [20, 10.0], [25, 8.0], [28, 10.0], [30, 14.0]],
		"lebt": [[8, 30.0], [20, 16.0], [25, 15.0], [28, 6.0], [30, 2.0]],
		"legt": [[8, 0.2], [15, 1.8], [20, 3.6], [25, 7.0], [28, 1.5], [30, 0.0]],
		"weiblich": 1.0, "kommt_durch": 0.75,
		"gegen": ["florfliegen", "marienkaefer", "schlupfwespen", "spray", "neem", "kaliseife"],
		"sieht": "Klebrige Blätter, kleine Tiere unter den Blättern, weiße Häute, später Rußtau.",
		"grund": "Die Hanfblattlaus braucht keine Männchen und legt drinnen keine Eier, sie bekommt lebende Junge. Am schnellsten geht das bei 20 bis 25 Grad, bei 28 Grad bricht sie ein.",
		"tu": "Florfliegenlarven, Schlupfwespen oder Marienkäfer, klebrige Blätter abwaschen."},
	"weisse_fliege": {
		"name": "Weiße Fliegen", "latein": "Trialeurodes vaporariorum", "wo": "blatt", "beleg": "lose", "trocken": false, "wandert": 0.15, "schaden": 0.45, "platz": 9000.0, "sitzt": "unten", "mm": 1.5,
		"ei": [[10, 24.0], [15, 14.0], [20, 9.0], [27, 5.0], [32, 6.0], [35, 14.0]],
		"jung": [[10, 40.0], [15, 19.0], [20, 11.0], [27, 7.0], [32, 9.0], [35, 20.0]],
		"puppe": [[10, 18.0], [15, 10.0], [20, 7.0], [27, 4.0], [32, 5.0], [35, 14.0]],
		"lebt": [[10, 40.0], [20, 35.0], [27, 28.0], [32, 10.0], [35, 4.0]],
		"legt": [[10, 0.2], [15, 2.5], [20, 6.0], [27, 7.5], [32, 2.0], [35, 0.0]],
		"weiblich": 0.5, "kommt_durch": 0.35,
		"gegen": ["schlupfwespen", "kaliseife", "neem", "spray"],
		"sieht": "Kleine weiße Falter fliegen auf, wenn man die Pflanze anstößt. Blätter kleben.",
		"grund": "Weiße Fliegen saugen an der Blattunterseite. Aus dem Ei wird in zwei bis vier Wochen ein fertiges Tier.",
		"tu": "Gelbtafeln zum Beobachten, Schlupfwespen, Blattunterseiten einsprühen."},
	"trauermuecken": {
		"name": "Trauermücken", "latein": "Bradysia", "wo": "erde", "beleg": "gemessen", "trocken": false, "wandert": 0.2, "schaden": 0.35, "platz": 60.0, "sitzt": "erde", "mm": 3.0, "nass": true,
		"ei": [[11, 13.0], [16, 7.0], [20, 5.0], [25, 3.6], [30, 3.6], [34, 9.0]],
		"jung": [[11, 65.0], [16, 28.0], [20, 17.0], [25, 14.0], [30, 15.5], [34, 40.0]],
		"puppe": [[11, 15.0], [16, 7.0], [20, 4.8], [25, 3.8], [30, 3.8], [34, 10.0]],
		"lebt": [[11, 9.0], [20, 5.0], [25, 4.0], [30, 2.5], [34, 1.0]],
		"legt": [[11, 2.0], [16, 8.0], [20, 14.0], [25, 24.0], [30, 14.0], [34, 0.0]],
		"weiblich": 0.5, "kommt_durch": 0.45,
		"gegen": ["nematoden", "raubmilben", "bti", "trocken"],
		"sieht": "Kleine schwarze Mücken über der Erde.",
		"grund": "Die Larven leben in nasser Erde, fressen Pilze und feine Wurzeln und schleppen Fäulnis ein.",
		"tu": "Oben abtrocknen lassen, Gelbtafeln, Nematoden gießen."},
	"wurzellaeuse": {
		"name": "Wurzelläuse", "latein": "Rhopalosiphum rufiabdominale", "wo": "erde", "beleg": "geschaetzt", "trocken": false, "wandert": 0.06, "schaden": 0.75, "platz": 500.0, "sitzt": "erde", "mm": 1.8, "lebendgebaerend": true,
		"jung": [[12, 25.0], [20, 11.0], [25, 8.5], [30, 9.5], [33, 20.0]],
		"lebt": [[12, 25.0], [25, 16.0], [30, 9.0], [33, 3.0]],
		"legt": [[12, 0.3], [20, 1.5], [25, 2.4], [30, 1.4], [33, 0.0]],
		"weiblich": 1.0, "kommt_durch": 0.75,
		"gegen": ["nematoden", "raubmilben"],
		"sieht": "Sie kümmert ohne Grund, am Topfrand sitzt weißer Flaum.",
		"grund": "Läuse an den Wurzeln. Man sieht sie erst, wenn man den Topf anhebt.",
		"tu": "Topf und Wurzelballen ansehen, neue Pflanzen getrennt halten, Nematoden gießen."}}

# Nützlinge. dosis 1 heißt: 20 Tiere je Pflanze ausgesetzt (bei Nematoden eine Gießkanne voll).
#   frisst_tag  so viele Tiere schafft einer am Tag, wenn genug da sind
#   such        Beute je m², bei der er halb so viel schafft: je kleiner, desto besser sucht er
#   nachwuchs   neue Nützlinge je gefressenem Tier. 0 heißt: sie vermehren sich nicht im Zelt.
#   feucht      unter dieser Luftfeuchte vertrocknen die Eier
const NUETZLINGE: = {
	"raubmilben": {"name": "Raubmilben", "frisst": ["spinnmilben", "gallmilben", "thripse", "trauermuecken", "wurzellaeuse"], "min": 15.0, "opt": 26.0, "max": 34.0, "haelt": 21.0, "frisst_tag": 6.0, "such": 2500.0, "nachwuchs": 0.10, "feucht": 45.0,
		"kann": "Fressen fast alles Kleine und halten lange durch, auch wenn wenig da ist. Gut zur Vorbeugung."},
	"persimilis": {"name": "Raubmilben (Phytoseiulus)", "frisst": ["spinnmilben"], "min": 14.0, "opt": 25.0, "max": 32.0, "haelt": 16.0, "frisst_tag": 14.0, "such": 1200.0, "nachwuchs": 0.16, "feucht": 60.0,
		"kann": "Der Spezialist gegen Spinnmilben: 5 bis 20 Tiere am Tag. Braucht feuchte Luft und verhungert, wenn die Milben weg sind."},
	"florfliegen": {"name": "Florfliegenlarven", "frisst": ["blattlaeuse", "thripse", "weisse_fliege"], "min": 14.0, "opt": 25.0, "max": 32.0, "haelt": 14.0, "frisst_tag": 18.0, "such": 2500.0, "nachwuchs": 0.0, "feucht": 0.0,
		"kann": "Räumen Blattläuse schnell auf. Die fertigen Tiere fliegen weg, deshalb nachlegen."},
	"marienkaefer": {"name": "Marienkäfer", "frisst": ["blattlaeuse"], "min": 15.0, "opt": 26.0, "max": 33.0, "haelt": 8.0, "frisst_tag": 35.0, "such": 5000.0, "nachwuchs": 0.0, "feucht": 0.0,
		"kann": "Fressen viel, fliegen aber bald davon."},
	"schlupfwespen": {"name": "Schlupfwespen", "frisst": ["blattlaeuse", "weisse_fliege"], "min": 15.0, "opt": 24.0, "max": 31.0, "haelt": 12.0, "frisst_tag": 8.0, "such": 500.0, "nachwuchs": 0.25, "feucht": 0.0,
		"kann": "Finden auch einzelne Läuse und legen ihr Ei hinein. Gut ganz am Anfang."},
	"nematoden": {"name": "Nematoden", "frisst": ["trauermuecken", "wurzellaeuse", "thripse"], "min": 12.0, "opt": 22.0, "max": 30.0, "haelt": 14.0, "frisst_tag": 25.0, "such": 1500.0, "nachwuchs": 0.0, "feucht": 0.0,
		"kann": "Fadenwürmer zum Angießen. Wirken nur in feuchter Erde."}}
const DOSIS: = 20.0

# Mittel. wirkung = Anteil der Tiere, der stirbt. eier = Anteil der Eier. puppen = Anteil der Puppen.
# resistent = wie schnell sich die Tiere daran gewöhnen. Abspülen kann niemand aussitzen.
const MITTEL: = {
	"spray": {"name": "Abspülen", "wirkung": 0.5, "eier": 0.15, "puppen": 0.0, "nuetzlinge": 0.1, "rueckstand": 0.0, "resistent": 0.0},
	"neem": {"name": "Neemöl", "wirkung": 0.72, "eier": 0.25, "puppen": 0.0, "nuetzlinge": 0.45, "rueckstand": 0.35, "resistent": 0.12},
	"kaliseife": {"name": "Kaliseife", "wirkung": 0.65, "eier": 0.1, "puppen": 0.0, "nuetzlinge": 0.3, "rueckstand": 0.1, "resistent": 0.03},
	"bt": {"name": "Bacillus thuringiensis", "wirkung": 0.6, "eier": 0.0, "puppen": 0.0, "nuetzlinge": 0.0, "rueckstand": 0.0, "resistent": 0.06},
	"bti": {"name": "Bti gegen Mückenlarven", "wirkung": 0.7, "eier": 0.0, "puppen": 0.0, "nuetzlinge": 0.0, "rueckstand": 0.0, "resistent": 0.03},
	"trocken": {"name": "Austrocknen lassen", "wirkung": 0.4, "eier": 0.4, "puppen": 0.1, "nuetzlinge": 0.0, "rueckstand": 0.0, "resistent": 0.0}}

# Wie fein die Stadien unterteilt sind. Nur ein Topf je Stadium hieße, dass ein frisch gelegtes
# Ei schon morgen schlüpfen kann.
const EI: = 3
const JUNG: = 4
const PUPPE: = 2
const FACH: = EI + JUNG + PUPPE + 1      # das letzte sind die Erwachsenen


static func info(id: String) -> Dictionary: return ARTEN.get(id, {})
static func liste() -> Array: return ARTEN.keys()
static func _k(p: Array, t: float) -> float: return GrowBiologie._kurve(t, p)

# Vom Ei (oder der Geburt) bis zum fertigen Tier, in Tagen.
static func entwicklung(id: String, temp: float) -> float:
	var a: Dictionary = ARTEN[id]
	var d: = 0.0
	for s in ["ei", "jung", "puppe"]: if a.has(s): d += _k(a[s], temp)
	return d

static func platz(id: String, laub: float, liter: float) -> float:
	var a: Dictionary = ARTEN[id]
	return float(a.platz) * (maxf(laub, 0.02) if a.wo == "blatt" else maxf(liter, 0.5))


# Ein Tag (oder ein Stück davon) im Leben einer Bevölkerung. k wird verändert.
static func _leben(a: Dictionary, k: PackedFloat32Array, d: float, temp: float, feuchte: float, voll: float, luft: float, nass: float) -> void:
	# Mutterlinie: Männchen fressen auch, zählen aber für den Nachwuchs nicht.
	var gut: = 1.0
	if a.trocken: gut = clampf(remap(feuchte, 40.0, 80.0, 1.08, 0.62), 0.55, 1.1)
	if a.get("nass", false): gut *= clampf(0.25 + nass, 0.15, 1.0)
	var brut: float = k[FACH - 1] * float(a.weiblich) * _k(a.legt, temp) * d * luft * maxf(0.0, 1.0 - voll)
	# Wer auf dem Weg stirbt, stirbt gleichmäßig über die Jugend verteilt.
	var weg: = pow(clampf(float(a.kommt_durch) * gut, 0.02, 1.0) * maxf(0.05, 1.0 - 0.6 * voll), 1.0 / (FACH - 1))
	var kommt: = brut
	var n: = 0
	for s in [["ei", EI], ["jung", JUNG], ["puppe", PUPPE]]:
		var fach: int = s[1]
		if not a.has(s[0]):
			n += fach
			continue
		var raus: = 1.0 - exp(-d * fach / maxf(_k(a[s[0]], temp), 0.1))
		for i in fach:
			var geht: float = k[n] * raus
			k[n] += kommt - geht
			kommt = geht * weg
			n += 1
	k[FACH - 1] = maxf(0.0, k[FACH - 1] * exp(-d / maxf(_k(a.lebt, temp), 0.2)) + kommt)


# Wie schnell die Bevölkerung wächst, je Tag. 0,3 heißt: alle 2,3 Tage doppelt so viele.
# Wird ausgerechnet, nicht nachgeschlagen: Man lässt sie ohne Grenzen leben und schaut zu.
static func tempo(id: String, temp: float, feuchte: float) -> float:
	var a: Dictionary = ARTEN.get(id, {})
	if a.is_empty(): return 0.0
	var k: = PackedFloat32Array()
	k.resize(FACH)
	k[FACH - 1] = 1.0
	var vorher: = 1.0
	var r: = 0.0
	for tag in 160:
		for i in 6: _leben(a, k, 1.0 / 6.0, temp, feuchte, 0.0, 1.0, 1.0)
		var s: = _summe(k, 0, FACH)
		if s < 1e-20: return -1.0
		if tag >= 120: r += log(s / vorher) / 40.0
		for i in FACH: k[i] /= s
		vorher = 1.0
	return r

static func _summe(k: PackedFloat32Array, von: int, bis: int) -> float:
	var s: = 0.0
	for i in range(von, bis): s += k[i]
	return s


# Die Tiere einer Art holen. Alte Spielstände und Spielcode kennen nur "zahl": Dann werden
# daraus passend viele Tiere.
static func _tiere(id: String, b: Dictionary, pl: float) -> PackedFloat32Array:
	var k: PackedFloat32Array = PackedFloat32Array(b.get("k", []))
	var z: float = b.get("zahl", 0.0)
	var a: Dictionary = ARTEN[id]
	if k.size() != FACH:
		k = PackedFloat32Array()
		k.resize(FACH)
		var n: = z * z * pl
		for i in JUNG: k[EI + i] = n * 0.62 / JUNG
		k[FACH - 1] = n * 0.38
		if a.has("ei"): for i in EI: k[i] = maxf(float(b.get("eier", 0.0)) * float(b.get("eier", 0.0)) * pl, n * 0.5) / EI
	elif absf(z - float(b.get("_z", z))) > 0.0001:
		# Jemand hat die Zahl von außen geändert, etwa ein Spiel oder ein Test.
		var alt: = maxf(float(b._z), 0.002)
		var f: = (z * z) / (alt * alt)
		for i in FACH: k[i] *= f
	return k

static func _merke(id: String, b: Dictionary, k: PackedFloat32Array, pl: float) -> void:
	b["k"] = k
	b["zahl"] = clampf(sqrt(_summe(k, EI, FACH) / pl), 0.0, 1.0)
	b["eier"] = clampf(sqrt(_summe(k, 0, EI) / pl), 0.0, 1.0)
	b["_z"] = b.zahl


# Tiere zählen: {"eier", "junge", "puppen", "erwachsene", "alle"}. So steht es im Bericht.
static func zaehle(id: String, b: Dictionary, laub: = 0.5, liter: = 11.0) -> Dictionary:
	var k: = _tiere(id, b, platz(id, laub, liter))
	return {"eier": _summe(k, 0, EI), "junge": _summe(k, EI, EI + JUNG), "puppen": _summe(k, EI + JUNG, FACH - 1), "erwachsene": k[FACH - 1], "alle": _summe(k, EI, FACH)}


# Ein Schritt für alles, was auf einer Pflanze lebt. laub in m² Blatt, liter der Topf,
# nass 0 trocken bis 1 dauernass.
static func schritt(befall: Dictionary, helfer: Dictionary, d: float, temp: float, feuchte: float, luftbewegung: = 1.0, laub: = 0.5, liter: = 11.0, nass: = 0.5) -> void:
	var teile: = maxi(1, ceili(d / 0.12))
	for t in teile: _teil(befall, helfer, d / teile, temp, feuchte, luftbewegung, laub, liter, nass)

static func _teil(befall: Dictionary, helfer: Dictionary, d: float, temp: float, feuchte: float, luftbewegung: float, laub: float, liter: float, nass: float) -> void:
	var flaeche: = maxf(laub, 0.02)
	var satt: = {}
	for id in befall.keys():
		if not ARTEN.has(id):
			befall.erase(id)
			continue
		var a: Dictionary = ARTEN[id]
		var b: Dictionary = befall[id]
		var pl: = platz(id, laub, liter)
		var k: = _tiere(id, b, pl)
		_leben(a, k, d, temp, feuchte, clampf(_summe(k, EI, FACH) / pl, 0.0, 1.0), clampf(luftbewegung, 0.6, 1.0), nass)
		# Nützlinge fressen. Bei wenig Beute suchen sie lange, bei viel sind sie irgendwann satt.
		for n in helfer:
			var nd: Dictionary = NUETZLINGE.get(n, {})
			if nd.is_empty() or not id in nd.frisst: continue
			var warm: = _arbeitet(nd, temp)
			var da: = _summe(k, 0, FACH)
			if warm <= 0.0 or da <= 0.0: continue
			var je_m: = da / (flaeche if a.wo == "blatt" else maxf(liter, 0.5) * 0.02)
			var will: float = float(helfer[n].get("zahl", 0.0)) * DOSIS * float(nd.frisst_tag) * warm * je_m / (je_m + float(nd.such)) * d
			var isst: = da * (1.0 - exp(-will / da))
			for i in FACH: k[i] *= 1.0 - isst / da
			satt[n] = float(satt.get(n, 0.0)) + isst
		# Weniger als ein halbes Tier gibt es nicht.
		if _summe(k, 0, FACH) < 0.5:
			befall.erase(id)
			continue
		_merke(id, b, k, pl)
	for n in helfer.keys():
		var nd2: Dictionary = NUETZLINGE.get(n, {})
		if nd2.is_empty(): continue
		var h: Dictionary = helfer[n]
		var z: float = h.get("zahl", 0.0)
		var gegessen: float = satt.get(n, 0.0)
		# Satt ist, wer wenigstens ein Zehntel von dem bekommt, was er schafft.
		var genug: = clampf(gegessen / maxf(z * DOSIS * float(nd2.frisst_tag) * 0.10 * d, 0.0001), 0.0, 1.0)
		var trocken: = 1.0 if feuchte >= float(nd2.feucht) else clampf(1.0 - (float(nd2.feucht) - feuchte) / 25.0, 0.0, 1.0)
		z += gegessen * float(nd2.nachwuchs) * trocken / DOSIS
		z -= z * d / float(nd2.haelt) * lerpf(3.0, 1.0, genug)
		h.zahl = clampf(z, 0.0, 30.0)
		if z < 0.02: helfer.erase(n)

static func _arbeitet(nd: Dictionary, temp: float) -> float:
	if temp <= float(nd.min) or temp >= float(nd.max): return 0.0
	var o: float = nd.opt
	var x: = (temp - o) / ((float(nd.max) - o) if temp > o else (o - float(nd.min)))
	return clampf(1.0 - x * x, 0.0, 1.0)


# Wie stark die Pflanze insgesamt leidet. 0 = nichts.
static func druck(befall: Dictionary) -> float:
	var s: = 0.0
	for id in befall: s += float(befall[id].get("zahl", 0.0)) * float(ARTEN.get(id, {}).get("schaden", 0.5))
	return clampf(s, 0.0, 1.0)


# Wo die Tiere sitzen: Anteil je Knoten, zusammen 1. Spinnmilben fangen unten an und ziehen
# nach oben, wenn es eng wird. Läuse sitzen an jungen Trieben, Thripse oben.
static func auf_blaettern(bau: GrowAufbau, id: String, b: Dictionary) -> PackedFloat32Array:
	var w: = PackedFloat32Array()
	var n: = bau.k_blatt.size()
	w.resize(n)
	var a: Dictionary = ARTEN.get(id, {})
	if a.is_empty() or a.wo != "blatt" or bau.hoehe <= 0.0: return w
	var z: float = b.get("zahl", 0.0)
	var summe: = 0.0
	for i in n:
		if bau.k_leben[i] == 0 or bau.k_blatt[i] <= 0.0: continue
		var h: = clampf(bau.knoten_hoehe(i) / bau.hoehe, 0.0, 1.0)
		var g: = 1.0
		match a.sitzt:
			"unten": g = exp(-h * lerpf(5.0, 0.3, clampf(z * 1.6, 0.0, 1.0)))
			"oben": g = 0.25 + h
			"jung": g = exp(-bau.k_alter[i] / 12.0) + 0.12
		# Nicht jedes Blatt bekommt gleich viele: Befall sitzt in Nestern.
		g *= bau.k_blatt[i] * (0.35 + 1.3 * absf(sin(float(i) * 12.9898 + float(bau.saat))))
		w[i] = g
		summe += g
	if summe > 0.0: for i in n: w[i] /= summe
	return w


# Blätter kontrollieren, wie es Profis machen: n Blätter abzählen und hochrechnen.
# Gibt je Art zurück, was man auf den Blättern wirklich findet.
static func blattprobe(bau: GrowAufbau, befall: Dictionary, blaetter: = 10, laub: = 0.5, liter: = 11.0) -> Dictionary:
	var aus: = {"blaetter": 0, "arten": {}}
	var l: = []
	for i in bau.k_blatt.size(): if bau.k_leben[i] == 1 and bau.k_blatt[i] > 0.0005: l.append(i)
	l.shuffle()
	l.resize(mini(blaetter, l.size()))
	aus.blaetter = l.size()
	for id in befall:
		if not ARTEN.has(id) or ARTEN[id].wo != "blatt": continue
		var w: = auf_blaettern(bau, id, befall[id])
		var alle: float = zaehle(id, befall[id], laub, liter).alle
		var belegt: = 0
		var summe: = 0
		for i in l:
			var m: float = alle * w[i]
			var da: = int(m) + (1 if randf() < m - int(m) else 0)
			if da > 0: belegt += 1
			summe += da
		if summe > 0: aus.arten[id] = {"tiere": summe, "befallene_blaetter": belegt, "je_blatt": float(summe) / l.size()}
	return aus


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
		# Der Platz ist hier egal, es zählt nur der Anteil.
		var k: = _tiere(id, b, 1000.0)
		# Thripse legen ihre Eier ins Blatt, da kommt nichts hin.
		var ei: float = 0.0 if id == "thripse" else float(m.eier) * (1.0 - r)
		for i in FACH: k[i] *= 1.0 - (ei if i < EI else (float(m.puppen) if i >= EI + JUNG and i < FACH - 1 else w))
		var neu: = float(b.get("zahl", 0.0)) * sqrt(1.0 - w)
		b["k"] = k
		b["zahl"] = neu
		b["_z"] = neu
		b["eier"] = float(b.get("eier", 0.0)) * sqrt(1.0 - ei)
		# Wer oft dasselbe spritzt, züchtet sich seine eigene Plage.
		b["resistenz"] = clampf(r + float(m.resistent), 0.0, 0.8)
		wirkte = maxf(wirkte, w)
	if float(m.nuetzlinge) > 0.0:
		for n in helfer.keys(): helfer[n].zahl = maxf(0.0, float(helfer[n].get("zahl", 0.0)) * (1.0 - float(m.nuetzlinge)))
	return wirkte


static func setze_nuetzling(helfer: Dictionary, id: String, menge: = 1.0) -> void:
	if not NUETZLINGE.has(id): return
	helfer[id] = {"zahl": clampf(float(helfer.get(id, {}).get("zahl", 0.0)) + menge, 0.0, 3.0)}


# Rückstand auf der Ernte: Was gespritzt wurde, bleibt eine Weile im Harz.
static func rueckstand(mittel: String) -> float: return float(MITTEL.get(mittel, {}).get("rueckstand", 0.0))
