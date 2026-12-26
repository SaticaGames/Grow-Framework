class_name GrowSeuche

# Krankheiten, die man nicht wegspritzen kann, allen voran das Hop Latent Viroid.
# Zahlen und Wege nach der Recherche in PFLANZE.md. Spielwerte, keine Anbauberatung.
#
# Wichtig am Viroid: Man sieht es meist nicht. Nur ein Test zeigt es.
# Es geht über Schere, Stecklinge, Wurzelkontakt, Flutbewässerung, Samen und Pollen.

const ARTEN: = {
	"hlvd": {
		"name": "Hop Latent Viroid",
		"kurz": "HLVd",
		"art": "viroid",
		"sichtbar": false, # nur ein Teil der Pflanzen zeigt überhaupt etwas
		"test": true,
		"latenz": 18.0, # Tage, bis es messbar in den Blättern ankommt
		"heilbar": false,
		"sieht": "Kurze Internodien, brüchige Zweige, kleine lockere Blüten, wenig Harz.",
		"grund": "Ein Viroid. Es kam mit einem Steckling, einer Schere oder über die Wurzeln ins Haus.",
		"tu": "Testen, befallene Pflanzen raus, Werkzeug mit 10 % Chlorbleiche. Nur Meristemkultur rettet eine Linie."},
	"mehltau": {
		"name": "Echter Mehltau", "kurz": "Mehltau", "art": "pilz", "sichtbar": true, "test": false, "latenz": 3.0, "heilbar": true,
		"sieht": "Weißer Staub auf den Blättern.", "grund": "Ein Pilz. Er mag stehende Luft und warme Tage mit feuchten Nächten.", "tu": "Einsprühen, Luft bewegen, befallene Blätter raus."},
	"botrytis": {
		"name": "Knospenfäule", "kurz": "Schimmel", "art": "pilz", "sichtbar": true, "test": false, "latenz": 2.0, "heilbar": false,
		"sieht": "Graues Polster in der Knospe, einzelne Blätter lassen sich herausziehen.", "grund": "Botrytis. Sie liebt feuchte Luft und dicke Knospen.", "tu": "Befallenes großzügig wegschneiden, Luft unter 50 %."},
	"fusarium": {
		"name": "Fusarium-Welke", "kurz": "Fusarium", "art": "pilz", "sichtbar": true, "test": false, "latenz": 6.0, "heilbar": false,
		"sieht": "Eine Seite welkt, der Stängel ist innen braun.", "grund": "Ein Bodenpilz. Er kommt über verletzte Wurzeln und bleibt im Substrat.", "tu": "Pflanze und Substrat raus, Topf nicht wiederverwenden."},
	"pythium": {
		"name": "Wurzelfäule", "kurz": "Pythium", "art": "pilz", "sichtbar": true, "test": false, "latenz": 3.0, "heilbar": true,
		"sieht": "Sie hängt trotz Wasser, die Wurzeln sind braun und riechen.", "grund": "Warmes Wasser ohne Luft.", "tu": "Pumpe an, Wasser unter 22 Grad, Wurzelbakterien geben."}}

# Was eine ausgewachsene Infektion anrichtet, bezogen auf 100 % Befallsstärke.
const SCHADEN: = {
	"hlvd": {"ertrag": 0.42, "harz": 0.45, "thc": 0.35, "wuchs": 0.3, "guete": 0.2},
	"mehltau": {"ertrag": 0.18, "guete": 0.4, "wuchs": 0.2},
	"botrytis": {"ertrag": 0.9, "guete": 0.6},
	"fusarium": {"ertrag": 0.7, "wuchs": 0.8},
	"pythium": {"ertrag": 0.45, "wuchs": 0.7}}

# Mittel gegen Viroid-Reste auf Werkzeug und Händen.
# Zeit in Minuten, Wirkung 0 bis 1, nach den Versuchen im Pflanzensaft.
const MITTEL: = {
	"chlor20": {"name": "Chlorbleiche 20 %", "zeit": 1.0, "wirkung": 1.0},
	"chlor10": {"name": "Chlorbleiche 10 %", "zeit": 2.0, "wirkung": 1.0},
	"hocl1000": {"name": "Hypochlorige Säure 1000 ppm", "zeit": 1.0, "wirkung": 1.0},
	"milch20": {"name": "Magermilchpulver 20 %", "zeit": 20.0, "wirkung": 1.0},
	"virkon2": {"name": "Virkon 2 %", "zeit": 2.0, "wirkung": 0.15},
	"alkohol": {"name": "Alkohol 70 %", "zeit": 1.0, "wirkung": 0.25},
	"flamme": {"name": "Abflammen", "zeit": 0.2, "wirkung": 0.6}}


static func info(id: String) -> Dictionary: return ARTEN.get(id, {})


# --- Eine Infektion --------------------------------------------------------
# Rückgabe ist ein Eintrag für pflanze.infekt[id].
static func neu(_id: String, staerke: = 0.02) -> Dictionary:
	return {"staerke": staerke, "tage": 0.0, "bekannt": false, "getestet": false}


# Ein Tag Krankheitsverlauf. Gibt die neue Stärke zurück.
static func waechst(id: String, e: Dictionary, d: float, umwelt: Dictionary) -> void:
	e.tage = float(e.tage) + d
	var s: float = e.staerke
	var tempo: = 0.0
	match id:
		"hlvd":
			# Wächst in der Pflanze, bis sie voll ist. Umwelt ändert daran wenig.
			tempo = 0.075
		"mehltau":
			var t: float = umwelt.get("temp", 22.0)
			var rf: float = umwelt.get("feuchte", 55.0)
			tempo = (0.22 if rf > 48.0 and t < 30.0 else 0.05) * (0.25 if umwelt.get("fest", false) else 1.0)
		"botrytis":
			var rf2: float = umwelt.get("feuchte", 55.0)
			tempo = 0.3 * clampf((rf2 - 48.0) / 15.0, 0.0, 1.5)
		"fusarium":
			tempo = 0.12 * (1.4 if umwelt.get("nass", 0.0) > 0.8 else 1.0)
		"pythium":
			var wt: float = umwelt.get("wassertemp", 19.0)
			tempo = (0.0 if umwelt.get("luft", true) else 0.9) + maxf(0.0, wt - 22.0) * 0.12
			if tempo <= 0.0: tempo = -0.22
	e.staerke = clampf(s + d * tempo, 0.0, 1.0)
	if id == "hlvd" and float(e.tage) < float(ARTEN.hlvd.latenz): e.staerke = minf(float(e.staerke), 0.25)


# Zeigt die Pflanze etwas? Beim Viroid hängt das an der Sorte.
static func sieht_man(id: String, e: Dictionary, zeigt: = true) -> bool:
	if id == "hlvd": return zeigt and float(e.staerke) > 0.45
	return float(e.staerke) > 0.05


# Ein Schnelltest. Trifft ab einer gewissen Menge zuverlässig, vorher nicht immer.
static func teste(e: Dictionary) -> bool:
	var s: float = e.get("staerke", 0.0)
	return randf() < clampf(s / 0.12, 0.0, 1.0)


# Wie stark ein Merkmal durch alle Infektionen gedrückt wird. 1.0 = kein Schaden.
static func faktor(infekt: Dictionary, merkmal: String) -> float:
	var f: = 1.0
	for id in infekt:
		var s: float = infekt[id].get("staerke", 0.0)
		f *= 1.0 - s * float(SCHADEN.get(id, {}).get(merkmal, 0.0))
	return clampf(f, 0.0, 1.0)


# --- Übertragung -----------------------------------------------------------
# Wahrscheinlichkeit, dass ein Weg die Krankheit weitergibt, pro Vorgang bzw. pro Tag.
# Die Werte für HLVd stammen aus den Versuchen: Stecklinge fast immer, Wurzelkontakt
# in zwei Wochen, Samen oft, Flutbewässerung sicher.
const WEGE: = {
	"hlvd": {"steckling": 0.95, "schere": 0.55, "wurzel": 0.07, "flut": 0.12, "samen": 0.8, "pollen": 0.5, "luft": 0.0, "kontakt": 0.0},
	"mehltau": {"steckling": 0.6, "schere": 0.1, "wurzel": 0.0, "flut": 0.0, "samen": 0.0, "pollen": 0.0, "luft": 0.09, "kontakt": 0.04},
	"botrytis": {"steckling": 0.1, "schere": 0.05, "wurzel": 0.0, "flut": 0.0, "samen": 0.0, "pollen": 0.0, "luft": 0.05, "kontakt": 0.03},
	"fusarium": {"steckling": 0.4, "schere": 0.15, "wurzel": 0.05, "flut": 0.2, "samen": 0.1, "pollen": 0.0, "luft": 0.0, "kontakt": 0.0},
	"pythium": {"steckling": 0.2, "schere": 0.0, "wurzel": 0.08, "flut": 0.35, "samen": 0.0, "pollen": 0.0, "luft": 0.0, "kontakt": 0.0}}

static func weg(id: String, art: String) -> float: return float(WEGE.get(id, {}).get(art, 0.0))


# --- Werkzeug --------------------------------------------------------------
# Eine Schere merkt sich, woran sie zuletzt war. Das ist der häufigste Weg im echten Betrieb.
class Werkzeug:
	extends RefCounted
	var name: = "Schere"
	var dreck: = {} # id -> wie frisch der Saft ist, 0 bis 1

	func benutze_an(infekt: Dictionary) -> void:
		for id in infekt:
			if float(infekt[id].get("staerke", 0.0)) > 0.05 and GrowSeuche.weg(id, "schere") > 0.0:
				dreck[id] = maxf(float(dreck.get(id, 0.0)), clampf(float(infekt[id].staerke) * 1.6, 0.0, 1.0))

	# Gibt zurück, welche Krankheiten übergesprungen sind.
	func steckt_an() -> Array:
		var l: = []
		for id in dreck.keys():
			if randf() < float(dreck[id]) * GrowSeuche.weg(id, "schere"): l.append(id)
		return l

	# Saft trocknet ein. Nach etwa fünf Tagen ist nichts Ansteckendes mehr dran.
	func altert(tage: float) -> void:
		for id in dreck.keys():
			dreck[id] = float(dreck[id]) - tage / 5.0
			if float(dreck[id]) <= 0.0: dreck.erase(id)

	func reinige(mittel: String, minuten: = 2.0) -> float:
		var m: Dictionary = GrowSeuche.MITTEL.get(mittel, {})
		if m.is_empty(): return 0.0
		var voll: float = float(m.wirkung) * clampf(minuten / float(m.zeit), 0.0, 1.0)
		for id in dreck.keys():
			dreck[id] = float(dreck[id]) * (1.0 - voll)
			if float(dreck[id]) <= 0.01: dreck.erase(id)
		return voll

	func sauber() -> bool: return dreck.is_empty()
	func speichern() -> Dictionary: return {"name": name, "dreck": dreck.duplicate()}
	func laden(d: Dictionary) -> void:
		name = d.get("name", "Schere")
		dreck = d.get("dreck", {}).duplicate()

static func werkzeug(name: = "Schere") -> Werkzeug:
	var w: = Werkzeug.new()
	w.name = name
	return w


# --- Meristemkultur ---------------------------------------------------------
# Der einzige Weg, eine infizierte Linie zu retten. Dauert ein halbes Jahr
# und klappt längst nicht immer.
static func meristem(_id: = "hlvd") -> Dictionary:
	return {"tage": 180.0, "chance": 0.41}
