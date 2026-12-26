class_name GrowTisch
extends Node3D

# Ein Tisch voller Pflanzen. Damit wird aus einem Zelt eine Halle.
#
# Der Trick: Es werden nicht alle 200 Pflanzen eines Tisches einzeln gerechnet, sondern
# ein paar Musterpflanzen. Die stehen stellvertretend für den Rest. Beim Durchgehen sieht
# man die Muster als echte Pflanzen, Ertrag und Probleme gelten für den ganzen Tisch.
# So laufen auch mehrere tausend Pflanzen flüssig.

signal problem(text: String, stufe: int)
signal erntereif

@export var zahl: = 100
@export var muster_zahl: = 4
@export var sorte: GrowSorte
@export var substrat: GrowSubstrat
@export var topf_liter: = 11.0
@export var realismus: = GrowPflanze.Realismus.ECHT
@export var abstand: = 0.35 # Meter zwischen den Pflanzen, für Ansteckung und Licht

var muster: Array[GrowPflanze] = []
var ausfall: = 0 # wie viele eingegangen sind
var _gemeldet: = {}


func _init() -> void: add_to_group("grow_tische")

func _ready() -> void:
	if sorte == null: sorte = GrowSorte.new()
	if muster.is_empty(): saee()


# Den Tisch bestellen. Mit erbgut wird von einer Mutterpflanze gesteckt (alle gleich),
# ohne wird aus Samen gezogen (jede etwas anders).
func saee(erbgut: = {}, als_steckling: = false) -> void:
	for p in muster: p.queue_free()
	muster.clear()
	ausfall = 0
	for i in maxi(1, muster_zahl):
		var p: = GrowPflanze.new()
		p.sorte = sorte
		p.realismus = realismus
		p.sichtbar = false
		p.feminisiert = true
		p.topf_liter = topf_liter
		p.standflaeche = abstand * abstand
		p.saat = randi() % 99999 + 1
		if substrat: p.substrat = substrat
		if not erbgut.is_empty():
			p.genom = erbgut.duplicate(true) if als_steckling else GrowGenetik.kreuze(erbgut, erbgut, p.saat)
			p.pheno = GrowGenetik.pheno(p.genom)
		p.steckling = als_steckling
		# Die Muster stehen verteilt über den Tisch, damit sie unterschiedlich viel Licht bekommen.
		p.position = Vector3((float(i) / maxf(muster_zahl - 1.0, 1.0) - 0.5) * breite(), 0, 0)
		add_child(p)
		muster.append(p)


func breite() -> float: return sqrt(float(zahl)) * abstand
func flaeche() -> float: return float(zahl) * abstand * abstand
func lebende() -> int: return int(round(float(zahl) * anteil_lebt()))

func anteil_lebt() -> float:
	if muster.is_empty(): return 0.0
	var c: = 0
	for p in muster: if p.lebt(): c += 1
	return float(c) / float(muster.size())


# Mittelwert eines Feldes über die Muster.
func mittel(feld: String) -> float:
	if muster.is_empty(): return 0.0
	var s: = 0.0
	for p in muster: s += float(p.get(feld))
	return s / muster.size()


# Die wievielte im Raum, ab 1 gezählt.
func nummer() -> int:
	var n: = 0
	for c in get_parent().get_children() if get_parent() else []:
		if c is GrowTisch: n += 1
		if c == self: return n
	return 1

func anzeige() -> String:
	var r: = get_parent() as GrowRaum
	return ("%s, " % r.anzeige() if r else "") + "Tisch %d" % nummer()

# Die Musterpflanze, der es am schlechtesten geht. Die gehört unter die Lupe.
func schlimmste() -> GrowPflanze:
	var best: GrowPflanze = null
	var hoch: = -1.0
	for p in muster:
		var w: = 0.0 if p.lebt() else 10.0
		for x in p.probleme(): w += float(x[1])
		if w > hoch:
			hoch = w
			best = p
	return best

func phase() -> String: return muster[0].phase() if not muster.is_empty() else "Leer"
func bluete() -> float: return mittel("bluete")


# Was der ganze Tisch bringt, hochgerechnet aus den Mustern.
func ertrag() -> float:
	if muster.is_empty(): return 0.0
	var s: = 0.0
	for p in muster: s += p.ertrag() if p.lebt() and p.weiblich else 0.0
	return s / muster.size() * float(zahl)


func guete() -> float:
	if muster.is_empty(): return 0.0
	var s: = 0.0
	var n: = 0
	for p in muster:
		if p.lebt():
			s += p.guete()
			n += 1
	return s / maxf(n, 1)


# Alle Probleme des Tisches, mit Angabe, auf wie vielen Pflanzen sie stehen.
func probleme() -> Array:
	var zaehl: = {}
	for p in muster:
		for x in p.probleme():
			var k: String = x[0]
			var e: Dictionary = zaehl.get(k, {"stufe": 0, "wie_viele": 0})
			e.stufe = maxi(int(e.stufe), int(x[1]))
			e.wie_viele = int(e.wie_viele) + 1
			zaehl[k] = e
	var l: = []
	for k in zaehl:
		var anteil: float = float(zaehl[k].wie_viele) / maxf(muster.size(), 1)
		l.append({"was": k, "stufe": int(zaehl[k].stufe), "anteil": anteil, "pflanzen": int(round(anteil * zahl))})
	l.sort_custom(func(a, b): return a.stufe > b.stufe or (a.stufe == b.stufe and a.anteil > b.anteil))
	return l


# Gießen, düngen, behandeln gilt für den ganzen Tisch.
# Jeden Topf so weit auffüllen, wie er es braucht, mit passendem pH und Dünger.
func giesse_voll() -> void:
	for p in muster:
		if p.lebt(): p.giesse(100.0 - p.wasser, p.substrat.ph_ideal, p.ec_soll() if p.echt() else 0.0)

func giesse(menge: = 40.0, wasser_ph: = 6.5, wasser_ec: = 0.0) -> void:
	for p in muster: p.giesse(menge, wasser_ph, wasser_ec)

func duenge(menge: = 30.0) -> void:
	for p in muster: p.duenge(menge)

func behandle(mittel: = "spray") -> void:
	for p in muster: p.behandle(mittel)

func setze_nuetzlinge(art: String, menge: = 1.0) -> void:
	for p in muster: p.setze_nuetzlinge(art, menge)

func toppe() -> void:
	for p in muster: p.toppe()

func teste_auf(id: = "hlvd") -> Dictionary:
	# Ein Test an einer Stichprobe, so wie im echten Betrieb: eine Probe aus mehreren Blättern.
	var treffer: = 0
	for p in muster: if p.teste_auf(id): treffer += 1
	return {"geprueft": muster.size(), "treffer": treffer, "anteil": float(treffer) / maxf(muster.size(), 1)}


# Abernten. Gibt eine Ernte für den ganzen Tisch zurück.
func ernte() -> GrowErnte:
	if muster.is_empty(): return null
	var gesamt: = ertrag()
	var e: GrowErnte = null
	for p in muster:
		var x: = p.ernte()
		if x != null and e == null: e = x
	muster.clear()
	if e == null: return null
	if e.trockenmasse > 0.0:
		# ertrag() ist trocken gerechnet, frisch geschnitten wiegt der Tisch das Vierfache.
		e.trockenmasse = gesamt * (1.0 - GrowErnte.LAGER)
		e.gramm = e.gewicht()
	else:
		e.gramm = gesamt
		e.verschnitt = gesamt * 0.12
	return e


func _schritt(m: float) -> void:
	var tot: = 0
	for p in muster: if not p.lebt(): tot += 1
	ausfall = int(round(float(tot) / maxf(muster.size(), 1) * zahl))
	var da: = {}
	for x in probleme():
		da[x.was] = x.stufe
		if int(x.stufe) > int(_gemeldet.get(x.was, 0)): problem.emit("%s (%d Pflanzen)" % [x.was, x.pflanzen], int(x.stufe))
	_gemeldet = da
	if bluete() >= 1.0 and bluete() < 1.05: erntereif.emit()


func speichern() -> Dictionary:
	var l: = []
	for p in muster: l.append(p.speichern())
	return {"zahl": zahl, "muster_zahl": muster_zahl, "abstand": abstand, "topf_liter": topf_liter, "ausfall": ausfall,
		"sorte": sorte.speichern() if sorte else null, "substrat": substrat.id if substrat else "erde", "muster": l}


func laden(d: Dictionary) -> void:
	zahl = int(d.get("zahl", zahl))
	muster_zahl = int(d.get("muster_zahl", muster_zahl))
	abstand = d.get("abstand", abstand)
	topf_liter = d.get("topf_liter", topf_liter)
	ausfall = int(d.get("ausfall", 0))
	if d.get("sorte") is Dictionary: sorte = GrowSorte.aus(d.sorte)
	substrat = GrowSubstrat.nach(d.get("substrat", "erde"))
	for p in muster: p.queue_free()
	muster.clear()
	for x in d.get("muster", []):
		var p: = GrowPflanze.new()
		p.sichtbar = false
		add_child(p)
		p.laden(x)
		muster.append(p)
