class_name GrowGenetik

# Echte Vererbung statt Mittelwert.
#
# Ein Genom besteht aus drei Teilen:
#   gross  Große Genorte, die man an- oder ausknipsen kann (Chemotyp, Autoflower, Mehltaufest ...)
#   qtl    Viele kleine Genorte je Merkmal. Darum streut eine F2 stärker als eine F1.
#   last   Rezessive Erblasten. Doppelt vorhanden kosten sie Kraft. Daher Inzuchtdepression.
#
# Quellen für den Aufbau stehen in PFLANZE.md. Die Zahlen sind Spielwerte, keine Zuchtberatung.

# --- Große Genorte -----------------------------------------------------------
# B: Chemotyp. T = THCA-Synthase, D = CBDA-Synthase, 0 = kaputte Synthase (CBG).
#    T und D sind kodominant: T/T = Typ I, T/D = Typ II, D/D = Typ III, 0/0 = Typ IV.
# A: Autoflower1. a ist rezessiv, nur a/a blüht nach Alter.
# M: PM1. R ist dominant und macht gegen Mehltau fest.
# F: Early1. Jedes frühe Allel zieht die Blütezeit etwas vor (additiv).
# P: Anthocyan. P ist dominant und färbt lila.
const T: = 0
const D: = 1
const NULL: = 2
const ORTE: = ["B", "A", "M", "F", "P"]
const ORT_B: = 0
const ORT_A: = 1
const ORT_M: = 2
const ORT_F: = 3
const ORT_P: = 4

# --- Kleine Genorte ----------------------------------------------------------
const MERKMALE: = ["ertrag", "harz", "geruch", "bluete_tage", "hoehe", "wuchs", "thc", "schimmelfest", "wurzel", "terpen"]
# Viele kleine Genorte je Merkmal. Mehr Orte heißt: Auslese wirkt langsamer und gleichmäßiger,
# so wie in echt. Mit nur wenigen Orten wäre nach zwei Generationen Schluss.
const QTL_JE: = 10
const LASTEN: = 10

const SPANNE: = {"ertrag": 0.42, "harz": 0.40, "geruch": 0.34, "bluete_tage": 0.16, "hoehe": 0.30, "wuchs": 0.22, "thc": 0.34, "schimmelfest": 0.34, "wurzel": 0.22, "terpen": 0.38}

# --- Stoffwechsel und Hormone ------------------------------------------------
# Was ein Korn von seinen Geschwistern unterscheidet, außer den Zuchtmerkmalen oben: wie viel es von
# einem Enzym oder Hormon hat. Je Stoff vier Genorte mit je zwei Allelen, vererbt wie alles andere.
# 1.0 ist der Durchschnitt der Sorte. Die Zahl sagt, wie stark Geschwister darum streuen.
# In welche Richtung ein Stoff wirkt, ist gut belegt. Wie stark er bei Cannabis streut, ist geschätzt.
const WERK: = {"rubisco": 0.06, "atmung": 0.07, "chlorophyll": 0.10, "auxin": 0.20, "cytokinin": 0.18, "gibberellin": 0.11, "lignin": 0.15, "anthocyan": 0.30, "winkel": 0.16, "blattbreite": 0.13, "dichte": 0.15}
const WERK_JE: = 4

static func _neues_werk(r: RandomNumberGenerator, streuung: float) -> PackedFloat32Array:
	var a: = PackedFloat32Array()
	for w in WERK:
		var s: float = float(WERK[w]) * 0.5 * clampf(0.75 + streuung * 4.0, 0.75, 1.5)
		var summe: = 0.0
		var ab: = a.size()
		for i in WERK_JE * 2:
			a.append(r.randfn(0.0, s))
			summe += a[-1]
		for i in WERK_JE * 2: a[ab + i] -= summe / float(WERK_JE * 2)
		# So weit sollen die Körner dieser Linie wirklich auseinanderliegen. Was streut, ist der
		# Unterschied zwischen den beiden Allelen am selben Ort.
		var weit: = 0.0
		for i in WERK_JE: weit += pow(a[ab + i * 2] - a[ab + i * 2 + 1], 2.0) * 0.5
		for i in WERK_JE * 2: a[ab + i] *= clampf(s * 2.0 / maxf(sqrt(weit), 0.0001), 0.3, 3.5)
	return a

# Ältere Genome kennen das noch nicht. Dann entsteht es aus dem vorhandenen Erbgut, immer gleich.
static func werk_allele(genom: Dictionary) -> PackedFloat32Array:
	if genom.has("werk") and genom.werk.size() == WERK.size() * WERK_JE * 2: return genom.werk
	var r: = _rng(hash([genom.get("qtl", PackedFloat32Array([1.0])), "werk"]))
	var a: = _neues_werk(r, 0.06)
	# Das hier ist ein einzelnes Korn, keine Linie: Es darf neben dem Durchschnitt liegen.
	var k: = 0
	for w in WERK:
		var ab: = r.randfn(0.0, float(WERK[w])) / float(WERK_JE * 2)
		for i in WERK_JE * 2:
			a[k] += ab
			k += 1
	return a

# Alle Werte einer Pflanze: {"auxin": 0.86, ...}
static func werk(genom: Dictionary) -> Dictionary:
	var a: = werk_allele(genom)
	var d: = {}
	var k: = 0
	for w in WERK:
		var s: = 0.0
		for i in WERK_JE * 2:
			s += a[k]
			k += 1
		d[w] = 1.0 + 0.75 * tanh(s / 0.75) if s > 0.0 else 1.0 + 0.55 * tanh(s / 0.55)
	return d


static func _rng(saat: int) -> RandomNumberGenerator:
	var r: = RandomNumberGenerator.new()
	r.seed = saat
	return r


# Ein neues Genom für eine Sorte. streuung = wie uneinheitlich die Linie ist (0 = stabil).
static func neu(saat: int, streuung: = 0.06, auto: = false, chemotyp: = "I", mehltaufest: = false, duft: = "") -> Dictionary:
	var r: = _rng(saat * 2654435761 + 12345)
	var gross: = PackedByteArray()
	gross.resize(ORTE.size() * 2)
	match chemotyp:
		"II":
			gross[0] = T
			gross[1] = D
		"III":
			gross[0] = D
			gross[1] = D
		"IV":
			gross[0] = NULL
			gross[1] = NULL
		_:
			gross[0] = T
			gross[1] = T
			# Eine THC-Sorte kann das CBD-Allel verdeckt tragen.
			if r.randf() < streuung * 2.0: gross[1] = D
	for i in 2: gross[ORT_A * 2 + i] = 1 if auto else (1 if r.randf() < streuung * 1.5 else 0)
	for i in 2: gross[ORT_M * 2 + i] = 1 if (mehltaufest and i == 0) else (1 if mehltaufest and r.randf() < 0.5 else 0)
	for i in 2: gross[ORT_F * 2 + i] = 1 if r.randf() < 0.5 else 0
	for i in 2: gross[ORT_P * 2 + i] = 1 if r.randf() < 0.18 else 0

	# Verdeckte Lasten. Eine alte Landrasse trägt mehr davon als eine durchgezüchtete Linie.
	var last: = PackedByteArray()
	last.resize(LASTEN * 2)
	var p: = clampf(0.1 + streuung * 1.6, 0.05, 0.45)
	for i in LASTEN * 2: last[i] = 1 if r.randf() < p else 0
	var g: = {"gross": gross, "qtl": PackedFloat32Array(), "last": last}
	var qtl: = PackedFloat32Array()
	qtl.resize(MERKMALE.size() * QTL_JE * 2)
	var k: = 0
	for m in MERKMALE:
		# Jedes Allel trägt einen kleinen Anteil. Die Summe ergibt den Merkmalswert.
		var s: float = SPANNE[m] / sqrt(float(QTL_JE * 2))
		var summe: = 0.0
		for i in QTL_JE * 2:
			qtl[k] = r.randfn(0.0, s)
			summe += qtl[k]
			k += 1
		# Was auf der Karte der Sorte steht, IST ihr Mittelwert. Das Erbgut verteilt nur,
		# wie die einzelnen Körner darum streuen. Sonst blüht eine 9-Wochen-Sorte 5 Wochen.
		# Auch was Frühreife und Lasten der Linie ausmachen, steckt schon in der Karte.
		var soll: = 0.0
		if m == "bluete_tage": soll = 0.055 * fruehreif(g)
		elif m in ["ertrag", "wuchs", "wurzel", "hoehe"]: soll = 1.0 / (1.0 - inzuchtlast(g) * (0.42 if m == "ertrag" else 0.3)) - 1.0
		for i in QTL_JE * 2: qtl[k - 1 - i] += (soll - summe) / float(QTL_JE * 2)
	g.qtl = qtl
	# Ganz am Schluss, damit alle anderen Werte einer Saat bleiben, wie sie waren.
	g["duft"] = GrowTerpene.neue_allele(r, duft, streuung)
	g["werk"] = _neues_werk(r, streuung)
	return g


# Zwei Genome kreuzen. Jeder Elternteil gibt je Genort zufällig eines seiner beiden Allele weiter.
static func kreuze(mutter: Dictionary, vater: Dictionary, saat: = 0) -> Dictionary:
	var a: = pruefe(mutter)
	var b: = pruefe(vater)
	var r: = _rng(saat if saat != 0 else randi())
	var gross: = PackedByteArray()
	gross.resize(ORTE.size() * 2)
	for o in ORTE.size():
		gross[o * 2] = a.gross[o * 2 + r.randi() % 2]
		gross[o * 2 + 1] = b.gross[o * 2 + r.randi() % 2]
	var n: = MERKMALE.size() * QTL_JE
	var qtl: = PackedFloat32Array()
	qtl.resize(n * 2)
	for i in n:
		qtl[i * 2] = a.qtl[i * 2 + r.randi() % 2]
		qtl[i * 2 + 1] = b.qtl[i * 2 + r.randi() % 2]
	var last: = PackedByteArray()
	last.resize(LASTEN * 2)
	for i in LASTEN:
		last[i * 2] = a.last[i * 2 + r.randi() % 2]
		last[i * 2 + 1] = b.last[i * 2 + r.randi() % 2]
	# Die Terpensynthasen, je Genort ein Allel von jedem Elternteil.
	var da: = GrowTerpene.allele(a)
	var db: = GrowTerpene.allele(b)
	var duft: = PackedFloat32Array()
	for i in GrowTerpene.ORTE.size():
		duft.append(da[i * 2 + r.randi() % 2])
		duft.append(db[i * 2 + r.randi() % 2])
	var wa: = werk_allele(a)
	var wb: = werk_allele(b)
	var we: = PackedFloat32Array()
	for i in WERK.size() * WERK_JE:
		we.append(wa[i * 2 + r.randi() % 2])
		we.append(wb[i * 2 + r.randi() % 2])
	return {"gross": gross, "qtl": qtl, "last": last, "duft": duft, "werk": we}


static func pruefe(g) -> Dictionary:
	if g is Dictionary and g.has("qtl") and g.has("gross") and g.has("last"): return g
	return neu(randi())


# Merkmalswert als Faktor um 1.0 herum. Das ist der Platz des alten pheno-Werts.
static func wert(genom: Dictionary, merkmal: String) -> float:
	var i: = MERKMALE.find(merkmal)
	if i < 0: return 1.0
	var g: = pruefe(genom)
	var s: = 0.0
	for k in QTL_JE * 2: s += g.qtl[i * QTL_JE * 2 + k]
	# Keine harte Grenze, sondern eine, die sich langsam nähert: Die ersten Generationen
	# bringen viel, danach immer weniger. Genau so sieht Auslese in echt aus.
	var f: = 1.0 + (1.2 * tanh(s / 1.2) if s > 0.0 else 0.7 * tanh(s / 0.7))
	if merkmal == "bluete_tage" and fruehreif(g) > 0: f -= 0.055 * fruehreif(g)
	# Erblasten kosten Ertrag, Wuchs und Wurzelkraft. Harz und Aroma lassen sie in Ruhe.
	if merkmal in ["ertrag", "wuchs", "wurzel", "hoehe"]: f *= 1.0 - inzuchtlast(g) * (0.42 if merkmal == "ertrag" else 0.3)
	return clampf(f, 0.25, 2.3)


static func pheno(genom: Dictionary) -> Dictionary:
	var d: = {}
	for m in MERKMALE: d[m] = wert(genom, m)
	return d


# --- Große Genorte ablesen ---------------------------------------------------
static func chemotyp(genom: Dictionary) -> String:
	var g: = pruefe(genom)
	var a: int = g.gross[0]
	var b: int = g.gross[1]
	if a == NULL and b == NULL: return "IV"
	if a == NULL or b == NULL: return "I" if T in [a, b] else "III"
	if a == T and b == T: return "I"
	if a == D and b == D: return "III"
	return "II"

# Anteil THC am Gesamtcannabinoid und Anteil CBD, je nach Chemotyp.
static func cannabinoide(genom: Dictionary) -> Dictionary:
	match chemotyp(genom):
		"I": return {"thc": 1.0, "cbd": 0.03, "cbg": 0.04}
		"II": return {"thc": 0.5, "cbd": 0.55, "cbg": 0.05}
		"III": return {"thc": 0.04, "cbd": 1.0, "cbg": 0.05}
		_: return {"thc": 0.03, "cbd": 0.03, "cbg": 1.0}

static func auto(genom: Dictionary) -> bool:
	var g: = pruefe(genom)
	return g.gross[ORT_A * 2] == 1 and g.gross[ORT_A * 2 + 1] == 1

static func traegt_auto(genom: Dictionary) -> bool:
	var g: = pruefe(genom)
	return g.gross[ORT_A * 2] == 1 or g.gross[ORT_A * 2 + 1] == 1

static func mehltaufest(genom: Dictionary) -> bool:
	var g: = pruefe(genom)
	return g.gross[ORT_M * 2] == 1 or g.gross[ORT_M * 2 + 1] == 1

static func lila(genom: Dictionary) -> bool:
	var g: = pruefe(genom)
	return g.gross[ORT_P * 2] == 1 or g.gross[ORT_P * 2 + 1] == 1

static func fruehreif(genom: Dictionary) -> int:
	var g: = pruefe(genom)
	return int(g.gross[ORT_F * 2]) + int(g.gross[ORT_F * 2 + 1])


# --- Inzucht und Heterosis ---------------------------------------------------
# Anteil gleicher Allele über alle kleinen Genorte. Steigt beim Selbsten.
static func homozygot(genom: Dictionary) -> float:
	var g: = pruefe(genom)
	var n: = MERKMALE.size() * QTL_JE
	var c: = 0
	for i in n: if is_equal_approx(g.qtl[i * 2], g.qtl[i * 2 + 1]): c += 1
	return float(c) / float(n)

# Wie viele Erblasten doppelt vorliegen. 0 = keine, 1 = alle.
static func inzuchtlast(genom: Dictionary) -> float:
	var g: = pruefe(genom)
	var c: = 0
	for i in LASTEN: if g.last[i * 2] == 1 and g.last[i * 2 + 1] == 1: c += 1
	return float(c) / float(LASTEN)

# Wie gut zwei Eltern zusammenpassen: viele verschiedene Allele heißt kräftige F1.
static func verwandt(a: Dictionary, b: Dictionary) -> float:
	var x: = pruefe(a)
	var y: = pruefe(b)
	var n: = MERKMALE.size() * QTL_JE
	var gleich: = 0
	for i in n:
		for k in 2: if is_equal_approx(x.qtl[i * 2 + k], y.qtl[i * 2 + k]): gleich += 1
	return float(gleich) / float(n * 2)


static func bericht(genom: Dictionary) -> String:
	var g: = pruefe(genom)
	var l: = ["Chemotyp %s" % chemotyp(g)]
	l.append("Autoflower" if auto(g) else ("trägt Autoflower verdeckt" if traegt_auto(g) else "photoperiodisch"))
	if mehltaufest(g): l.append("mehltaufest (PM1)")
	if lila(g): l.append("wird lila")
	if fruehreif(g) > 0: l.append("%s früh" % ["", "etwas", "deutlich"][fruehreif(g)])
	l.append("Erblast %d%%" % roundi(inzuchtlast(g) * 100.0))
	return ", ".join(l)


# --- Speichern ---------------------------------------------------------------
static func speichern(genom: Dictionary) -> Dictionary:
	var g: = pruefe(genom)
	return {"gross": Array(g.gross), "qtl": Array(g.qtl), "last": Array(g.last), "duft": Array(GrowTerpene.allele(g)), "werk": Array(werk_allele(g))}

static func laden(d) -> Dictionary:
	if not d is Dictionary or not d.has("qtl"): return {}
	var g: = PackedByteArray()
	for x in d.get("gross", []): g.append(int(x))
	var q: = PackedFloat32Array()
	for x in d.get("qtl", []): q.append(float(x))
	var l: = PackedByteArray()
	for x in d.get("last", []): l.append(int(x))
	if g.size() != ORTE.size() * 2 or q.size() != MERKMALE.size() * QTL_JE * 2 or l.size() != LASTEN * 2: return {}
	var aus: = {"gross": g, "qtl": q, "last": l}
	var du: = PackedFloat32Array()
	for x in d.get("duft", []): du.append(float(x))
	if du.size() == GrowTerpene.ORTE.size() * 2: aus["duft"] = du
	var we: = PackedFloat32Array()
	for x in d.get("werk", []): we.append(float(x))
	if we.size() == WERK.size() * WERK_JE * 2: aus["werk"] = we
	return aus
