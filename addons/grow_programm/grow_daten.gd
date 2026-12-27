class_name GrowDaten
# Zahlen aus echten Befragungen und Versuchen mit Leuten, die zu Hause anbauen.
# Stand Dezember 2026. Alle Befragungen sind freiwillig und online, also nicht für alle Grower typisch.
#
# mitte ist der Median, unten und oben sind das untere und obere Viertel, wenn die Quelle sie nennt.

const QUELLEN := {
	"geisenheim": {"name": "Hochschule Geisenheim 2025", "wer": "159 Hobbygrower in Deutschland", "titel": "Lehberger & Sparke: Die eigene Ernte, privater Anbau von Cannabis"},
	"ekocan": {"name": "EKOCAN 2025", "wer": "5.664 Selbstanbauer in Deutschland", "titel": "Evaluation des Konsumcannabisgesetzes, 1. Zwischenbericht (CC BY 4.0)"},
	"icq": {"name": "Potter u.a. 2026", "wer": "11.479 Grower in 18 Ländern", "titel": "Small-Scale Cannabis Cultivation, Use, and Supply in Eighteen Countries"},
	"act": {"name": "CAN-ACT 2025", "wer": "253 Grower in Canberra, meist im Garten", "titel": "Home-grown cannabis in the Australian Capital Territory, Scientific Reports"},
	"hohenheim": {"name": "Universität Hohenheim 2026", "wer": "23 Leute, 52 Pflanzen, draußen", "titel": "Mason u.a.: Variability of yield and potency in homegrown Cannabis, Scientific Reports"}}

# Gramm getrocknet je Pflanze
const ERTRAG := [
	{"id": "de_lampe", "was": "Deutschland, drinnen mit Lampe", "mitte": 35.0, "quelle": "geisenheim"},
	{"id": "de_draussen", "was": "Deutschland, draußen", "mitte": 20.0, "quelle": "geisenheim"},
	{"id": "de_ohne", "was": "Deutschland, drinnen ohne Lampe", "mitte": 10.0, "quelle": "geisenheim"},
	{"id": "de_alle", "was": "Deutschland, alle zusammen", "mitte": 25.0, "quelle": "geisenheim"},
	{"id": "welt", "was": "18 Länder, alle zusammen", "mitte": 57.0, "unten": 28.0, "oben": 113.0, "quelle": "icq"},
	{"id": "welt_drinnen", "was": "18 Länder, nur drinnen", "mitte": 54.0, "quelle": "icq"}]
# Ganze letzte Ernte, nicht je Pflanze
const ERNTE := {"mitte": 50.0, "unten": 32.0, "oben": 100.0, "schnitt": 91.8, "quelle": "ekocan"}
# Wie viele Grower das Problem schon hatten, in Prozent
const PROBLEME := [
	["Schimmel", 51.0, "act"], ["Nährstoffmangel", 32.0, "act"], ["Spinnmilben", 31.0, "act"], ["Fäule", 29.0, "act"], ["Blattläuse und andere weiche Tiere", 29.0, "act"], ["Wächst drinnen nicht richtig", 14.0, "act"], ["Wurzelprobleme", 13.0, "act"]]
const FAEULE_DRAUSSEN := 65.0          # Prozent der Pflanzen, Hohenheim, Sommer 2025
# Wie viele Ernten die Leute schon hatten: eine, 2 bis 5, 6 bis 20, mehr. Der dritte Wert ist der Rest zu 100.
const ERFAHRUNG := [0.16, 0.36, 0.31, 0.17]
const ERFAHRUNG_NAME := ["erster Grow", "ein paar Ernten", "erfahren", "alter Hase"]

static func quelle(id: String) -> Dictionary: return QUELLEN[id]
static func ertrag(id: String) -> Dictionary:
	for e in ERTRAG: if e.id == id: return e
	return {}

static func mitte(l: Array) -> float: return anteil(l, 0.5)
# Der Wert, unter dem dieser Anteil der Liste liegt.
static func anteil(l: Array, q: float) -> float:
	if l.is_empty(): return 0.0
	var s := l.duplicate()
	s.sort()
	var x := q * (s.size() - 1)
	var i := int(x)
	return lerpf(float(s[i]), float(s[mini(i + 1, s.size() - 1)]), x - i)

# Welche Vergleichszahl zu diesem Grow passt.
static func passt(wo: String) -> Dictionary: return ertrag({"lampe": "de_lampe", "fenster": "de_ohne", "draussen": "de_draussen"}.get(wo, "de_alle"))
