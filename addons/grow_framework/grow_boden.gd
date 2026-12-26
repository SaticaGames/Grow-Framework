class_name GrowBoden
extends Resource

# Der Wurzelraum, in echten Einheiten: Liter Wasser, Milligramm Nährstoff.
#
# Erde ist kein Schalter zwischen nass und trocken. Ein Topf hat eine
# Feldkapazität (so viel Wasser hält er gegen die Schwerkraft), einen
# Welkepunkt (ab da kommt die Wurzel nicht mehr ran) und Luftporen. Zwischen
# Gießen und Welken liegt der Dryback, und genau der entscheidet, ob die
# Wurzeln atmen oder ersticken.
#
# Living Soil hat dazu ein Bodenleben: ein großer Vorrat an organisch
# gebundenem Stickstoff, den Mikroben langsam freisetzen. Deshalb verzeiht er
# pH-Fehler, kann nicht überdüngt werden und wird mit jeder Ernte besser.
# Salzdünger dagegen füttert die Pflanze direkt und bringt das Leben um.

@export var liter:= 11.0
@export var art:= "erde"

# Anteile am Topfvolumen
var fk:= 0.45          # Feldkapazität
var welke:= 0.16       # permanenter Welkepunkt
var poren:= 0.72       # Gesamtporenraum
var wasser:= 0.0       # Liter im Topf

# Nährstoffe, pflanzenverfügbar, in Milligramm
var naehr:= {"n": 0.0, "p": 0.0, "k": 0.0, "ca": 0.0, "mg": 0.0, "s": 0.0, "fe": 0.0}
# Organisch gebunden: wird erst von Mikroben freigesetzt
var organik:= {"n": 0.0, "p": 0.0, "k": 0.0}
var leben:= 0.3        # Bodenleben 0..1
var ph:= 6.4
var cec:= 110.0        # Austauscher je Liter: wie stark der Boden pH und Salz abpuffert
var salz:= 0.0         # mg totes Salz, macht EC ohne zu nähren
var gemulcht:= false
var ernten:= 0         # wie oft schon geerntet: Living Soil reift
var _wurzeln:= 0.0     # g Wurzelmasse, für die Durchwurzelung

# Was in den gängigen Medien steckt.
const MEDIEN:= {
	"erde": {"fk": 0.45, "welke": 0.16, "poren": 0.72, "cec": 110.0, "ph": 6.4, "n": 170.0, "p": 70.0, "k": 180.0, "ca": 900.0, "mg": 180.0, "s": 60.0, "fe": 18.0, "org_n": 900.0, "leben": 0.35},
	"living_soil": {"fk": 0.48, "welke": 0.15, "poren": 0.75, "cec": 210.0, "ph": 6.6, "n": 90.0, "p": 90.0, "k": 220.0, "ca": 1800.0, "mg": 320.0, "s": 110.0, "fe": 40.0, "org_n": 4200.0, "leben": 0.8},
	"coco": {"fk": 0.38, "welke": 0.08, "poren": 0.85, "cec": 45.0, "ph": 5.9, "n": 0.0, "p": 0.0, "k": 60.0, "ca": 20.0, "mg": 10.0, "s": 0.0, "fe": 0.0, "org_n": 0.0, "leben": 0.05},
	"hydro": {"fk": 1.0, "welke": 0.0, "poren": 1.0, "cec": 0.0, "ph": 5.8, "n": 0.0, "p": 0.0, "k": 0.0, "ca": 0.0, "mg": 0.0, "s": 0.0, "fe": 0.0, "org_n": 0.0, "leben": 0.0}}

# Was eine Pflanze über einen ganzen Lauf etwa braucht, in mg je Gramm Gewebe.
const BEDARF:= {"n": 27.0, "p": 4.5, "k": 30.0, "ca": 16.0, "mg": 5.0, "s": 4.0, "fe": 0.25}

# Wie viele Pflanzentage an einem Spieltag vergehen. Der Topf selbst lebt in Spieltagen:
# einmal am Tag gießen bleibt einmal am Tag gießen. Damit die Rechnung trotzdem aufgeht,
# nimmt die Pflanze je Spieltag so viel, wie sie in echt an einem Tag nimmt, und der
# Vorrat der frischen Erde ist im selben Verhältnis kleiner.
var raffer:= 1.0
var grund:= {}      # was vom Anfangsvorrat noch da ist, zählt beim EC voll

static func neu(medium: String, topf_liter: float, raffer_:= 1.0) -> GrowBoden:
	var b:= GrowBoden.new()
	b.art = medium
	b.liter = maxf(topf_liter, 0.1)
	var m: Dictionary = MEDIEN.get(medium, MEDIEN.erde)
	b.fk = m.fk
	b.welke = m.welke
	b.poren = m.poren
	b.cec = m.cec
	b.ph = m.ph
	b.leben = m.leben
	b.raffer = maxf(raffer_, 1.0)
	for e in b.naehr:
		b.naehr[e] = float(m.get(e, 0.0)) * b.liter / b.raffer
		b.grund[e] = b.naehr[e]
	b.organik.n = float(m.get("org_n", 0.0)) * b.liter / b.raffer
	b.organik.p = b.organik.n * 0.12
	b.organik.k = b.organik.n * 0.2
	b.wasser = b.liter * b.fk * 0.8
	return b

func fk_liter() -> float: return liter * fk
func welke_liter() -> float: return liter * welke
func nutzbar() -> float: return maxf(fk_liter() - welke_liter(), 0.01)

# Wie viel vom nutzbaren Wasser noch da ist: 1 = frisch gegossen, 0 = Welkepunkt.
func feuchte() -> float: return clampf((wasser - welke_liter()) / nutzbar(), 0.0, 1.6)

# Luft im Topf. Einmal nass ist harmlos. Bleibt er tagelang nass, ist der Sauerstoff
# verbraucht und die Wurzeln ersticken: das ist Überwässern, nicht die eine große Kanne.
func luft() -> float: return clampf(1.0 - maxf(0.0, nass_tage - 1.5) * 0.22, 0.23, 1.0)

# Wie stark die Pflanze noch saugen kann. Nahe am Welkepunkt wird es zäh.
func zugkraft() -> float:
	var f:= feuchte()
	if f >= 0.45: return 1.0
	return clampf(f / 0.45, 0.0, 1.0)

# Wie viel von einem Nährstoff frei im Bodenwasser schwimmt. Der Rest hängt am
# Austauscher: Kalzium und Eisen fast vollständig, Nitrat so gut wie gar nicht.
# Deshalb hat eine vorgedüngte Erde EC 1,3 und nicht EC 7.
const LOESLICH:= {"n": 0.90, "p": 0.05, "k": 0.25, "ca": 0.05, "mg": 0.10, "s": 0.60, "fe": 0.02}

# Salzgehalt im Bodenwasser als EC, etwa mS/cm.
func ec() -> float:
	var geloest:= salz
	var haftung:= 1.0 / (1.0 + cec / 120.0)
	for e in naehr: geloest += (float(naehr[e]) + float(grund.get(e, 0.0)) * (raffer - 1.0)) * float(LOESLICH.get(e, 0.3)) * haftung
	var l:= maxf(wasser, liter * 0.08)
	return clampf(geloest / l / 640.0, 0.0, 12.0)
# Der Teil davon, der nur Salz ist und niemanden ernährt.
func ec_salz() -> float: return clampf(salz / maxf(wasser, liter * 0.08) / 640.0, 0.0, 12.0)

# Wie gut ein Nährstoff beim gegebenen pH überhaupt aufgenommen werden kann.
# Living Soil puffert das weitgehend weg, weil die Mikroben vermitteln.
func sperre(e: String) -> float:
	if e == "s": return 1.0
	var f:= GrowBiologie.ph_kommt_an(e, ph, art != "coco")
	return lerpf(f, 1.0, clampf(leben, 0.0, 0.7)) if art == "living_soil" else f

# Wie gut die Wurzeln gerade arbeiten: Luft, Wärme und Fäule. Setzt die Pflanze.
var wurzelkraft:= 1.0
# Ab welcher Menge (mg je Liter) die Aufnahme halb so schnell läuft wie möglich.
const HALB:= {"n": 8.0, "p": 3.0, "k": 8.0, "ca": 20.0, "mg": 6.0, "s": 3.0, "fe": 0.4}

# Die Pflanze nimmt auf. offen = was ihr fehlt, normal = was ein guter Tag kostet (mg).
# Bei passendem pH schafft die Wurzel gut das Doppelte des Bedarfs, also merkt man nichts.
# Erst wenn der pH den Stoff festlegt oder nichts mehr da ist, reicht es nicht.
# tage sind Pflanzentage. Zurück kommt, was in der Pflanze landet.
func aufnahme(e: String, offen: float, normal: float, tage: float) -> float:
	var da: float = float(naehr.get(e, 0.0))
	if offen <= 0.0 or da <= 0.0: return 0.0
	var dichte:= da * raffer / maxf(liter, 0.1)
	var kann: float = normal * 2.2 * tage * sperre(e) * wurzelkraft * dichte / (dichte + float(HALB[e])) * clampf(feuchte() * 3.0, 0.05, 1.0)
	var raus:= minf(minf(offen, kann) / raffer, da * clampf(_durchwurzelt() + 0.1, 0.1, 1.0))
	naehr[e] = da - raus
	grund[e] = maxf(0.0, float(grund.get(e, 0.0)) - raus)
	return raus * raffer

func _durchwurzelt() -> float: return clampf(_wurzeln / maxf(liter * 0.5, 0.3), 0.05, 1.0)
func wurzeln_melden(g: float) -> void: _wurzeln = g

func nimm_wasser(l: float) -> float:
	var frei:= maxf(wasser - welke_liter() * 0.55, 0.0)
	var raus:= minf(l, frei)
	wasser -= raus
	return raus

# Gießen. Was über die Feldkapazität geht, läuft unten raus und nimmt Salz mit.
# Genau das ist das Spülen: zu wenig Ablauf und das Salz bleibt im Topf.
# duenger: Milligramm je Element, die im Gießwasser sind.
func giesse(l: float, wasser_ph:= 6.5, wasser_ec:= 0.3, duenger:= {}) -> Dictionary:
	if l <= 0.0: return {"ablauf": 0.0}
	for e in duenger: if naehr.has(e): naehr[e] = float(naehr[e]) + float(duenger[e])
	# Was an EC über die Nährstoffe hinausgeht, ist totes Salz.
	var dmg:= 0.0
	for e in duenger: dmg += float(duenger[e])
	salz += maxf(0.0, wasser_ec * l * 640.0 - dmg) * 0.5
	wasser += l
	var ablauf:= maxf(0.0, wasser - fk_liter())
	wasser -= ablauf
	if ablauf > 0.0:
		# Mit dem Ablauf geht ein Teil des Gelösten mit.
		var anteil:= clampf(ablauf / maxf(wasser + ablauf, 0.01) * 0.85, 0.0, 0.9)
		for e in naehr:
			naehr[e] = float(naehr[e]) * (1.0 - anteil)
			grund[e] = float(grund.get(e, 0.0)) * (1.0 - anteil)
		salz *= 1.0 - anteil
	# pH gleicht sich an, gepuffert vom Austauscher.
	var macht:= clampf(l / maxf(liter, 0.1) / (1.0 + cec / 60.0), 0.0, 1.0)
	ph = lerpf(ph, wasser_ph, macht)
	return {"ablauf": ablauf, "anteil": ablauf / maxf(l, 0.01)}

# Komposttee oder Mulch nachlegen: füttert das Bodenleben, nicht die Pflanze.
func fuettere_leben(kompost_liter:= 1.0) -> void:
	organik.n = float(organik.n) + kompost_liter * 1800.0
	organik.p = float(organik.p) + kompost_liter * 220.0
	organik.k = float(organik.k) + kompost_liter * 400.0
	leben = clampf(leben + kompost_liter * 0.12, 0.0, 1.0)
	naehr.ca = float(naehr.ca) + kompost_liter * 300.0

func mulchen() -> void: gemulcht = true

# In einen größeren Topf: rundherum kommt frische Erde dazu.
func umtopfen(neue_liter: float) -> void:
	if neue_liter > liter:
		var frisch:= GrowBoden.neu(art, neue_liter - liter, raffer)
		for e in naehr:
			naehr[e] = float(naehr[e]) + float(frisch.naehr[e])
			grund[e] = float(grund.get(e, 0.0)) + float(frisch.grund[e])
		for e in organik: organik[e] = float(organik[e]) + float(frisch.organik[e])
		wasser += frisch.wasser
		ph = (ph * liter + frisch.ph * frisch.liter) / neue_liter
		nass_tage = 0.0
	liter = neue_liter

# Wie lange er schon ohne Pause klatschnass steht, in Tagen.
var nass_tage:= 0.0
# Draußen: Regenwasser bringt Sauerstoff mit, Wind und Sonne trocknen nach.
var draussen:= false

func schritt(tage: float, temp: float) -> void:
	if art == "hydro": return
	var f:= feuchte()
	nass_tage = clampf(nass_tage + (tage * GrowSubstrat.nach(art).naesse * (0.2 if draussen else 1.0) if f > 0.93 else - tage * 2.0), 0.0, 5.0)
	# Mikroben wollen es warm, feucht aber luftig und mögen kein Salz.
	var f_temp:= clampf((temp - 5.0) / 22.0, 0.0, 1.0) * clampf(1.0 - maxf(0.0, temp - 32.0) * 0.08, 0.0, 1.0)
	var f_nass:= clampf(1.0 - absf(f - 0.65) * 1.6, 0.05, 1.0)
	var f_salz:= clampf(1.0 - maxf(0.0, ec() - 1.6) * 0.45, 0.05, 1.0)
	var wohl:= f_temp * f_nass * f_salz
	var ziel: float = clampf(0.25 + float(organik.n) / maxf(liter * 2600.0, 1.0) * 0.6 + (0.2 if gemulcht else 0.0), 0.02, 1.0) * wohl
	leben = lerpf(leben, ziel, clampf(tage * raffer / 9.0, 0.0, 1.0))
	# Mineralisierung: etwa 1,5 % des Vorrats im Monat, wenn es dem Leben gut geht.
	var rate:= tage * raffer / 30.0 * 0.015 * leben * 2.2
	for e in organik:
		var frei: float = float(organik[e]) * clampf(rate, 0.0, 0.25)
		organik[e] = float(organik[e]) - frei
		naehr[e] = float(naehr[e]) + frei
	# Kalk und Humus ziehen den pH langsam dahin zurück, wo die Erde von sich aus liegt.
	ph = lerpf(ph, float(MEDIEN.get(art, MEDIEN.erde).ph), clampf(tage * (0.04 if art == "living_soil" else 0.012), 0.0, 1.0))
	# Verdunstung von der Oberfläche. Mulch hält das Wasser.
	var verdunst:= tage * liter * (0.030 if draussen else 0.012) * (0.35 if gemulcht else 1.0) * clampf(temp / 24.0, 0.3, 1.6)
	wasser = maxf(welke_liter() * 0.4, wasser - verdunst)

# Nach der Ernte: Wurzeln bleiben drin und werden zu Humus.
func nach_ernte(wurzelmasse:= 20.0) -> void:
	ernten += 1
	_wurzeln = 0.0
	if art == "living_soil":
		organik.n = float(organik.n) + wurzelmasse * 25.0
		cec = minf(cec + 9.0, 280.0)
		leben = clampf(leben + 0.05, 0.0, 1.0)

# Was in der Ausgabe stehen soll.
func bericht() -> Dictionary:
	return {"feuchte": feuchte(), "liter": wasser, "luft": luft(), "ec": ec(), "ph": ph, "leben": leben,
		"n": float(naehr.n) / maxf(liter, 0.1), "ernten": ernten}

const FELDER:= ["liter", "art", "fk", "welke", "poren", "wasser", "leben", "ph", "cec", "salz", "gemulcht", "ernten", "_wurzeln", "nass_tage", "raffer"]
func speichern() -> Dictionary:
	var d:= {}
	for f in FELDER: d[f] = get(f)
	d["naehr"] = naehr.duplicate()
	d["organik"] = organik.duplicate()
	d["grund"] = grund.duplicate()
	return d
static func aus(d: Dictionary) -> GrowBoden:
	var b:= GrowBoden.neu(d.get("art", "erde"), d.get("liter", 11.0))
	for f in FELDER: if d.has(f): b.set(f, d[f])
	if d.get("naehr") is Dictionary: b.naehr = d.naehr.duplicate()
	if d.get("organik") is Dictionary: b.organik = d.organik.duplicate()
	b.grund = d.grund.duplicate() if d.get("grund") is Dictionary else {}
	return b
