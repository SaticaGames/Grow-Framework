class_name GrowTerpene

# Terpene: was die Pflanze duften lässt.
#
# Jede Pflanze hat eigene Terpensynthasen, je Genort zwei Allele. Alle bedienen sich am selben
# Vorrat: Wer viel Limonen macht, hat weniger für Myrcen übrig. Darum gibt es Duftrichtungen und
# nicht jede Mischung.
#
# Woran das geeicht ist:
#  - Rodriguez-Morrison u.a. 2021: Gehalt je Terpen im getrockneten Bestand, und wie er mit dem
#    Licht steigt (Myrcen stark, Limonen etwas, die anderen gar nicht).
#  - Smith u.a. 2022, Tausende Proben aus den USA: drei Duftgruppen, im Schnitt 2 % Terpene,
#    Caryophyllen und Humulen hängen zusammen (0,88), die beiden Pinene auch (0,78).
#  - Dampfdrücke bei 20 Grad aus Eyal u.a. 2023. Je höher, desto schneller ist es weg.
#  - Ross & ElSohly 1996: nach einer Woche Trocknen fehlen rund 31 % vom Ganzen und 55 % Myrcen.
# Angenommen sind: Verlauf über die Blüte, Aufteilung der Sorten, Verlust durch Wärme an der Pflanze.
#
# Was hier NICHT steht: Wirkungen. Dass einzelne Terpene in diesen Mengen beim Menschen die
# Wirkung von Cannabis steuern, ist nicht gut belegt.

# dampf in Torr bei 20 Grad. licht = [Grundwert, Zuwachs je µmol] in mg/g.
const STOFFE: = {
	"myrcen": {"name": "Myrcen", "art": "mono", "dampf": 1.69, "siede": 168, "farbe": "#7bb662", "duft": "erdig, Hopfen, reife Mango", "auch": "Hopfen, Lorbeer, Thymian, Mango", "licht": [2.34, 0.00142]},
	"limonen": {"name": "Limonen", "art": "mono", "dampf": 1.13, "siede": 176, "farbe": "#f2c230", "duft": "Zitrusschale", "auch": "Zitronen- und Orangenschale", "licht": [1.01, 0.000326]},
	"a_pinen": {"name": "Alpha-Pinen", "art": "mono", "dampf": 3.57, "siede": 155, "farbe": "#3f8f6b", "duft": "Kiefernnadeln, Harz", "auch": "Kiefer, Rosmarin", "licht": [1.0, 0.0]},
	"b_pinen": {"name": "Beta-Pinen", "art": "mono", "dampf": 2.18, "siede": 166, "farbe": "#69a98a", "duft": "Holz, grüne Nadeln", "auch": "Kiefer, Petersilie", "licht": [1.0, 0.0]},
	"terpinolen": {"name": "Terpinolen", "art": "mono", "dampf": 0.80, "siede": 185, "farbe": "#8fd0c8", "duft": "frisch, süßlich, Kiefer und Flieder", "auch": "Teebaum, Apfel, Muskat", "licht": [1.0, 0.0]},
	"ocimen": {"name": "Ocimen", "art": "mono", "dampf": 1.5, "siede": 177, "farbe": "#c5df6a", "duft": "süß, krautig", "auch": "Minze, Basilikum, Orchideen", "licht": [1.0, 0.0], "geschaetzt": true},
	"linalool": {"name": "Linalool", "art": "mono", "dampf": 0.115, "siede": 198, "farbe": "#a98bd0", "duft": "Lavendel, Blumen", "auch": "Lavendel, Koriander", "licht": [1.0, 0.0]},
	"caryophyllen": {"name": "Beta-Caryophyllen", "art": "sesqui", "dampf": 0.0212, "siede": 263, "farbe": "#c7743a", "duft": "Pfeffer, Nelke", "auch": "schwarzer Pfeffer, Nelken, Hopfen", "licht": [1.0, 0.0]},
	"humulen": {"name": "Alpha-Humulen", "art": "sesqui", "dampf": 0.01, "siede": 276, "farbe": "#9b6a3f", "duft": "Hopfen, Holz", "auch": "Hopfen, Salbei", "licht": [1.0, 0.0]},
	"bisabolol": {"name": "Alpha-Bisabolol", "art": "sesqui", "dampf": 0.0000224, "siede": 314, "farbe": "#e3a6b8", "duft": "Kamille, mild süß", "auch": "Kamille", "licht": [1.0, 0.0]}}

# Die Genorte. Zwei davon machen zwei Stoffe auf einmal, darum treten die immer zusammen auf.
const ORTE: = ["myrcen", "limonen", "pinen", "terpinolen", "ocimen", "linalool", "caryophyllen", "bisabolol"]
const MACHT: = {
	"myrcen": {"myrcen": 1.0}, "limonen": {"limonen": 0.94, "b_pinen": 0.06}, "pinen": {"a_pinen": 0.62, "b_pinen": 0.38},
	"terpinolen": {"terpinolen": 0.9, "a_pinen": 0.06, "limonen": 0.04}, "ocimen": {"ocimen": 1.0}, "linalool": {"linalool": 1.0},
	"caryophyllen": {"caryophyllen": 0.80, "humulen": 0.20}, "bisabolol": {"bisabolol": 1.0}}

# Die Duftrichtungen: wie stark jede Synthase im Schnitt ist. häufig = Anteil an den Linien.
# Die ersten drei sind die Gruppen aus Smith u.a. 2022.
const RICHTUNGEN: = {
	"karyo_limonen": {"name": "Pfeffer und Zitrus", "haeufig": 0.45, "orte": [1.1, 1.9, 0.25, 0.03, 0.12, 0.32, 2.0, 0.19]},
	"myrcen_pinen": {"name": "Erdig und Kiefer", "haeufig": 0.42, "orte": [3.1, 0.55, 1.0, 0.03, 0.25, 0.18, 0.95, 0.14]},
	"terpinolen": {"name": "Frisch und süß", "haeufig": 0.13, "orte": [1.0, 0.35, 0.35, 2.4, 0.6, 0.14, 0.75, 0.07]}}

const GRUND: = 22.0      # mg/g frisch an der Pflanze, bei 1000 µmol und einer mittleren Sorte


static func _haeufig(r: RandomNumberGenerator) -> String:
	var x: = r.randf()
	for id in RICHTUNGEN:
		x -= float(RICHTUNGEN[id].haeufig)
		if x < 0.0: return id
	return "myrcen_pinen"


# Allele für eine neue Linie: je Genort zwei Stärken.
static func neue_allele(r: RandomNumberGenerator, richtung: = "", streuung: = 0.06) -> PackedFloat32Array:
	var id: = richtung if RICHTUNGEN.has(richtung) else _haeufig(r)
	var a: = PackedFloat32Array()
	for i in ORTE.size():
		# Die Linie hat eine eigene Lage, die beiden Allele liegen darum herum.
		var mitte: float = float(RICHTUNGEN[id].orte[i]) * exp(r.randfn(0.0, 0.28))
		for k in 2: a.append(maxf(0.0, mitte * exp(r.randfn(0.0, 0.12 + streuung * 2.5))))
	return a

# Die Allele eines Genoms. Ältere Genome haben noch keine: Dann werden sie aus dem vorhandenen
# Erbgut berechnet, immer gleich, damit eine gespeicherte Pflanze ihren Duft behält.
static func allele(genom: Dictionary) -> PackedFloat32Array:
	if genom.has("duft") and genom.duft.size() == ORTE.size() * 2: return genom.duft
	var r: = RandomNumberGenerator.new()
	r.seed = hash(genom.get("qtl", PackedFloat32Array([1.0])))
	return neue_allele(r)


# Aufteilung auf die Stoffe, zusammen 1. Nur Erbgut, ohne Licht und Reife.
static func mischung(genom: Dictionary) -> Dictionary:
	var a: = allele(genom)
	var d: = {}
	for s in STOFFE: d[s] = 0.0
	var summe: = 0.0
	for i in ORTE.size():
		var kraft: float = (a[i * 2] + a[i * 2 + 1]) * 0.5
		for s in MACHT[ORTE[i]]:
			d[s] += kraft * float(MACHT[ORTE[i]][s])
			summe += kraft * float(MACHT[ORTE[i]][s])
	if summe > 0.0: for s in d: d[s] /= summe
	return d

# Zu welcher der drei Duftgruppen das gehört.
static func richtung(mix: Dictionary) -> String:
	if float(mix.get("terpinolen", 0.0)) > 0.18: return "terpinolen"
	return "myrcen_pinen" if float(mix.myrcen) + float(mix.a_pinen) > float(mix.limonen) + float(mix.caryophyllen) else "karyo_limonen"


# Wie viel davon in der Blüte schon da ist. Die leichten kommen früher, die schweren später.
static func reife(stoff: String, bluete: float) -> float:
	if STOFFE[stoff].art == "mono": return GrowBiologie._kurve(bluete, [[0.2, 0.03], [0.45, 0.4], [0.7, 0.8], [0.88, 1.0], [1.05, 1.0], [1.3, 0.82], [1.6, 0.62]])
	return GrowBiologie._kurve(bluete, [[0.2, 0.04], [0.45, 0.32], [0.7, 0.7], [0.95, 0.96], [1.15, 1.0], [1.35, 0.96], [1.6, 0.86]])

static func licht(stoff: String, ppfd: float) -> float:
	var l: Array = STOFFE[stoff].licht
	return (float(l[0]) + float(l[1]) * clampf(ppfd, 0.0, 1800.0)) / (float(l[0]) + float(l[1]) * 1000.0)


# Gehalt an der lebenden Pflanze in mg je g trockener Blüte.
# menge = Terpenkraft der Pflanze um 1, waerme = 1 kühl bis 0,5 zu heiß.
static func an_der_pflanze(genom: Dictionary, menge: float, bluete: float, ppfd: float, waerme: = 1.0) -> Dictionary:
	var m: = mischung(genom)
	var d: = {}
	for s in m:
		var w: = pow(clampf(waerme, 0.05, 1.0), fluechtig(s) * 1.4)
		d[s] = GRUND * menge * float(m[s]) * reife(s, bluete) * licht(s, ppfd) * w
	return d

# Wie leicht ein Stoff verfliegt. Myrcen ist 1.
static func fluechtig(stoff: String) -> float: return sqrt(float(STOFFE[stoff].dampf) / 1.69)

# Was nach Trocknen und Lagern übrig ist. mono = der Wert aus GrowErnte (1 frisch, sinkt).
# Der Faktor 3,2 liegt zwischen den beiden Messwerten: 41 % Myrcen und 38 % vom Ganzen statt 55 und 31 %.
static func danach(frisch: Dictionary, mono: float) -> Dictionary:
	var e: = -log(clampf(mono, 0.02, 1.0)) * 3.2
	var d: = {}
	for s in frisch: d[s] = float(frisch[s]) * exp(-e * fluechtig(s)) if STOFFE.has(s) else float(frisch[s])
	return d


static func summe(d: Dictionary) -> float:
	var x: = 0.0
	for s in d: x += float(d[s])
	return x

# Von viel nach wenig: [[id, mg/g], ...]
static func rangliste(d: Dictionary) -> Array:
	var l: = []
	for s in d: l.append([s, float(d[s])])
	l.sort_custom(func(a, b): return a[1] > b[1])
	return l

# In Worten, wie es riecht: die drei stärksten, die wirklich etwas ausmachen.
static func geruch(d: Dictionary) -> String:
	var alle: = summe(d)
	if alle < 0.5: return "Kaum Geruch."
	var l: = []
	for x in rangliste(d):
		if l.size() >= 3 or x[1] < alle * 0.09: break
		l.append(String(STOFFE[x[0]].duft).split(",")[0])
	var t: String = l[0]
	if l.size() > 1: t += ", dazu " + " und ".join(l.slice(1))
	return t.left(1).to_upper() + t.substr(1) + "."
