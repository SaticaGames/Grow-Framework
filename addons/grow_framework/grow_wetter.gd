class_name GrowWetter
extends Resource

# Draußen und im Gewächshaus. Hier gibt es keine Schaltuhr: die Tageslänge
# kommt aus Breitengrad und Datum, und sie entscheidet, wann die Pflanze
# blüht. Deshalb geht eine Photoperiodische draußen im August von selbst in
# die Blüte und ist im Oktober fertig, egal was man will.

@export var breite:= 52.4      # Breitengrad, Amsterdam gut 52, Rif in Marokko gut 35
@export var klima:= "nl"
@export var jahr_tag:= 100     # 1 bis 365
@export var gewaechshaus:= false
@export var folie:= 0.70       # was durch die Folie durchkommt
@export var verdunkelung:= false  # Light Depri: Plane drüber
@export var depri_stunden:= 12.0
@export var geheizt:= false
@export var lueftung:= 0.5     # 0 zu, 1 ganz offen

var lage:= "sonnig"            # sonnig, wolkig, regen, sturm
var wolken:= 0.15
var regen_mm:= 0.0             # heute gefallen
var wind:= 2.0                 # m/s
var temp:= 18.0
var feuchte:= 68.0
var _lage_uhr:= 0.0
var _rng:= RandomNumberGenerator.new()

# Monatsmittel: Höchst- und Tiefstwerte und wie oft es regnet.
const KLIMA:= {
	"nl": {"name": "Niederlande", "breite": 52.4,
		"hoch": [6, 7, 10, 14, 18, 21, 23, 23, 20, 15, 10, 7], "tief": [1, 1, 3, 5, 9, 12, 14, 14, 12, 8, 5, 2],
		"regen": [0.52, 0.45, 0.45, 0.35, 0.33, 0.36, 0.38, 0.40, 0.42, 0.48, 0.55, 0.55]},
	"de": {"name": "Deutschland", "breite": 52.5,
		"hoch": [4, 5, 10, 15, 20, 23, 25, 24, 20, 14, 8, 5], "tief": [-1, -1, 2, 5, 9, 12, 14, 14, 11, 7, 3, 0],
		"regen": [0.48, 0.42, 0.42, 0.36, 0.36, 0.40, 0.40, 0.38, 0.38, 0.42, 0.50, 0.52]},
	"es": {"name": "Südspanien", "breite": 36.7,
		"hoch": [17, 18, 21, 23, 26, 30, 33, 33, 30, 25, 20, 17], "tief": [8, 9, 11, 12, 15, 19, 21, 22, 19, 15, 12, 9],
		"regen": [0.30, 0.28, 0.24, 0.26, 0.14, 0.05, 0.01, 0.03, 0.10, 0.22, 0.30, 0.34]},
	"ma": {"name": "Rif, Marokko", "breite": 34.9,
		"hoch": [15, 16, 19, 21, 25, 30, 34, 34, 30, 25, 19, 16], "tief": [5, 6, 8, 9, 12, 16, 19, 20, 17, 13, 9, 6],
		"regen": [0.35, 0.33, 0.33, 0.30, 0.18, 0.05, 0.01, 0.02, 0.10, 0.24, 0.35, 0.38]}}

static func neu(ort:= "nl", tag:= 100) -> GrowWetter:
	var w:= GrowWetter.new()
	w.klima = ort
	w.breite = float(KLIMA.get(ort, KLIMA.nl).breite)
	w.jahr_tag = tag
	w._rng.randomize()
	w.temp = w.tag_hoch()
	return w

func monat() -> int: return clampi(int(float(jahr_tag) / 30.5), 0, 11)
func _k() -> Dictionary: return KLIMA.get(klima, KLIMA.nl)
# Zwischen den Monatsmitten wird übergeblendet, sonst springt das Wetter am Ersten.
func _monatswert(feld: String) -> float:
	var x:= fposmod(float(jahr_tag) / 30.42 - 0.5, 12.0)
	var i:= int(x)
	return lerpf(float(_k()[feld][i]), float(_k()[feld][(i + 1) % 12]), x - i)
# Kein Tag ist wie der andere: laune ist die Abweichung des Tages.
var laune:= 0.0
func tag_hoch() -> float: return _monatswert("hoch") + laune
func tag_tief() -> float: return _monatswert("tief") + laune * 0.7

# Sonnenabweichung und Tageslänge, astronomisch.
func deklination() -> float: return 0.4093 * sin(TAU / 365.0 * (float(jahr_tag) - 80.25))
func tageslaenge() -> float:
	var b:= deg_to_rad(breite)
	var d:= deklination()
	var c:= clampf( - tan(b) * tan(d), -1.0, 1.0)
	return 24.0 / PI * acos(c)
func sonnenaufgang() -> float: return 12.0 - tageslaenge() / 2.0
func sonnenuntergang() -> float: return 12.0 + tageslaenge() / 2.0

# Wie hoch die Sonne zu dieser Stunde steht, 0 bis 1.
func sonnenhoehe(stunde: float) -> float:
	var b:= deg_to_rad(breite)
	var d:= deklination()
	var h:= deg_to_rad((stunde - 12.0) * 15.0)
	return clampf(sin(b) * sin(d) + cos(b) * cos(d) * cos(h), 0.0, 1.0)

# Licht über der Pflanze in µmol/m²/s.
func ppfd(stunde: float) -> float:
	if verdunkelung and not _depri_offen(stunde): return 0.0
	var s:= sonnenhoehe(stunde)
	if s <= 0.0: return 0.0
	# Klarer Himmel gibt im Zenit um 2000 µmol. Wolken schlucken, aber nie alles.
	var klar:= 2050.0 * pow(s, 1.15)
	var durch:= 1.0 - wolken * 0.78
	if gewaechshaus: durch *= folie
	return klar * durch

# Unter der Plane ist nur die eingestellte Zeit hell.
func _depri_offen(stunde: float) -> bool:
	var auf:= 12.0 - depri_stunden / 2.0
	return stunde >= auf and stunde <= auf + depri_stunden

# Welche Tageslänge die Pflanze merkt.
func lichtstunden() -> float:
	if verdunkelung: return minf(depri_stunden, tageslaenge())
	return tageslaenge()

# Temperatur zu dieser Stunde: kälteste kurz vor Sonnenaufgang, wärmste am Nachmittag.
func temp_stunde(stunde: float) -> float:
	var auf:= sonnenaufgang()
	var hoch:= tag_hoch() - wolken * 3.0
	var tief:= tag_tief() + wolken * 1.5
	var t: float
	if stunde < auf: stunde += 24.0   # nach Mitternacht kühlt es weiter ab
	if stunde < 15.0: t = tief + (hoch - tief) * sin(PI * 0.5 * clampf((stunde - auf) / maxf(15.0 - auf, 1.0), 0.0, 1.0))
	else: t = hoch - (hoch - tief) * clampf((stunde - 15.0) / maxf(24.0 + auf - 15.0, 1.0), 0.0, 1.0) * 0.88
	if gewaechshaus:
		# Unter Folie staut sich die Wärme, Lüften und Regen nehmen sie raus.
		var stau:= clampf(sonnenhoehe(stunde), 0.0, 1.0) * 14.0 * (1.0 - clampf(lueftung, 0.0, 1.0) * 0.8)
		t += stau
		if geheizt: t = maxf(t, 14.0)
		t = maxf(t, tief + 2.0)
	return t

func frostgefahr() -> bool: return tag_tief() <= 1.0

# Ein Tag Wetter weiter. Einmal je Spieltag aufrufen.
func neuer_tag() -> void:
	jahr_tag = jahr_tag % 365 + 1
	laune = clampf(laune * 0.7 + _rng.randfn(0.0, 1.9), -7.0, 8.0)
	var p_regen: float = float(_k().regen[monat()])
	# Wetterlagen hängen aneinander: auf Regen folgt eher Regen.
	var bleibt:= 0.55
	if _rng.randf() > bleibt:
		var r:= _rng.randf()
		if r < p_regen * 0.75: lage = "regen"
		elif r < p_regen + 0.25: lage = "wolkig"
		else: lage = "sonnig"
		if _rng.randf() < 0.025: lage = "sturm"
	match lage:
		"sonnig":
			wolken = _rng.randf_range(0.0, 0.25)
			regen_mm = 0.0
			wind = _rng.randf_range(1.0, 3.5)
		"wolkig":
			wolken = _rng.randf_range(0.4, 0.8)
			regen_mm = 0.0 if _rng.randf() > 0.25 else _rng.randf_range(0.5, 3.0)
			wind = _rng.randf_range(2.0, 5.0)
		"regen":
			wolken = _rng.randf_range(0.75, 1.0)
			regen_mm = _rng.randf_range(1.0, 12.0)
			wind = _rng.randf_range(3.0, 7.0)
		"sturm":
			wolken = _rng.randf_range(0.7, 1.0)
			regen_mm = _rng.randf_range(8.0, 45.0)
			wind = _rng.randf_range(12.0, 24.0)
	feuchte = clampf(58.0 + wolken * 28.0 + regen_mm * 0.6, 35.0, 99.0)
	if gewaechshaus:
		regen_mm = 0.0
		wind *= 0.1
		feuchte = clampf(feuchte - lueftung * 10.0 + 8.0, 35.0, 99.0)

# Was im Topf oder Beet ankommt, in Litern je Pflanze.
func regen_liter(flaeche_m2: float) -> float: return regen_mm * flaeche_m2

# Wind reißt an den Pflanzen. Ab Sturm bricht etwas.
func sturmschaden() -> float:
	if wind < 11.0: return 0.0
	return clampf((wind - 11.0) / 16.0, 0.0, 1.0)

const FELDER:= ["breite", "klima", "jahr_tag", "gewaechshaus", "folie", "verdunkelung", "depri_stunden", "geheizt", "lueftung", "lage", "wolken", "regen_mm", "wind", "temp", "feuchte", "laune"]
func speichern() -> Dictionary:
	var d:= {}
	for f in FELDER: d[f] = get(f)
	return d
static func aus(d: Dictionary) -> GrowWetter:
	var w:= GrowWetter.neu(d.get("klima", "nl"), d.get("jahr_tag", 100))
	for f in FELDER: if d.has(f): w.set(f, d[f])
	return w
