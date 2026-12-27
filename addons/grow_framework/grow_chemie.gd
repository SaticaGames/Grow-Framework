class_name GrowChemie
extends RefCounted

# Die Chemie der Pflanze, auf das Atom genau verbucht.
#
# Das Wachstumsmodell rechnet in Gramm und Mol. Hier wird daraus Chemie: Jeder Vorgang ist eine
# Reaktion mit Summenformeln, die auf beiden Seiten dieselben Atome und dieselbe Ladung hat.
# Gezählt wird in ganzen Molekülen, nicht in Kommazahlen. Darum geht am Ende kein einziges Atom
# verloren: Luft, Erde, Pflanze und abgefallenes Laub zusammen haben immer genauso viele wie
# am ersten Tag. differenz() prüft das.
#
# Was gemessen ist und was nicht:
#  - Atommassen (IUPAC), Avogadro-Zahl (seit 2019 exakt festgelegt), Summenformeln: gesichert.
#  - Wie viel wächst, atmet und verdunstet, kommt aus dem Wachstumsmodell.
#  - Wie oft RuBisCO danebengreift: Bernacchi u.a. 2001, Temperaturkurve aus Tabak.
#  - Woraus ein Gramm Blatt, Stängel oder Blüte besteht: Eiweiß folgt dem Stickstoff, den die
#    Pflanze aufgenommen hat. Harz folgt dem Modell. Holzstoff, Fett und die Verteilung der
#    Nährstoffe auf die Organe sind geschätzt (Größenordnung aus Futteranalysen von Hanf).
#  - Die Zahlen sehen genauer aus, als sie sind: Die Bilanz stimmt auf das Atom, die Menge selbst
#    ist nur so gut wie das Modell.

const AVOGADRO:= 6.02214076e23
# Gramm je Mol, IUPAC 2021 (gekürzte Werte)
const MASSE:= {"H": 1.008, "C": 12.011, "N": 14.007, "O": 15.999, "Mg": 24.305, "P": 30.974, "S": 32.06, "K": 39.098, "Ca": 40.078, "Fe": 55.845}
const ELEMENTE:= ["C", "H", "O", "N", "P", "K", "Ca", "Mg", "S", "Fe"]
const ELEMENT_NAME:= {"C": "Kohlenstoff", "H": "Wasserstoff", "O": "Sauerstoff", "N": "Stickstoff", "P": "Phosphor", "K": "Kalium", "Ca": "Kalzium", "Mg": "Magnesium", "S": "Schwefel", "Fe": "Eisen"}
const ORTE:= ["luft", "erde", "blatt", "stamm", "wurzel", "bluete", "speicher", "laub"]
const ORT_NAME:= {"luft": "Luft", "erde": "Erde und Gießwasser", "blatt": "Blätter", "stamm": "Stängel", "wurzel": "Wurzeln", "bluete": "Blüten", "speicher": "Zucker und Saft", "laub": "Abgefallenes Laub"}
const ORGANE:= ["blatt", "stamm", "wurzel", "bluete"]

# id: [Name, Formel, Ladung, Gruppe]
const STOFFE:= {
	"co2": ["Kohlendioxid", "CO2", 0, "gas"], "o2": ["Sauerstoff", "O2", 0, "gas"], "h2o": ["Wasser", "H2O", 0, "wasser"], "h2o2": ["Wasserstoffperoxid", "H2O2", 0, "zwischen"], "h": ["Säure (H⁺)", "H", 1, "ion"],
	"glucose": ["Traubenzucker", "C6H12O6", 0, "zucker"], "staerke": ["Stärke", "C6H10O5", 0, "zucker"], "zellulose": ["Zellulose", "C6H10O5", 0, "geruest"], "hemi": ["Hemizellulose", "C5H8O4", 0, "geruest"], "coniferyl": ["Holzstoff (Lignin)", "C10H12O3", 0, "geruest"],
	"eiweiss": ["Eiweiß, Mittelwert", "C100H158N26O31S", 0, "eiweiss"], "rna": ["Erbgut-Abschrift (RNA)", "C38H47N15O28P4", 0, "eiweiss"], "linolensaeure": ["Fett (Linolensäure)", "C18H30O2", 0, "fett"],
	"phaeophytin": ["Blattgrün ohne Magnesium", "C55H74N4O5", 0, "zwischen"], "chlorophyll_a": ["Blattgrün (Chlorophyll a)", "C55H72MgN4O5", 0, "gruen"],
	"nitrat": ["Nitrat", "NO3", -1, "ion"], "phosphat": ["Phosphat", "H2PO4", -1, "ion"], "sulfat": ["Sulfat", "SO4", -2, "ion"], "k": ["Kalium", "K", 1, "ion"], "ca": ["Kalzium", "Ca", 2, "ion"], "mg": ["Magnesium", "Mg", 2, "ion"], "fe": ["Eisen", "Fe", 2, "ion"],
	"hno3": ["Nitrat im Saft", "HNO3", 0, "salz"], "h3po4": ["Phosphat im Saft", "H3PO4", 0, "salz"], "h2so4": ["Sulfat im Saft", "H2SO4", 0, "salz"],
	"aepfelsaeure": ["Äpfelsäure", "C4H6O5", 0, "saeure"], "oxalsaeure": ["Oxalsäure", "C2H2O4", 0, "saeure"],
	"k_malat": ["Kalium mit Äpfelsäure", "C4H4O5K2", 0, "salz"], "ca_oxalat": ["Kalzium-Oxalat", "C2O4Ca", 0, "salz"], "mg_malat": ["Magnesium mit Äpfelsäure", "C4H4O5Mg", 0, "salz"], "fe_malat": ["Eisen mit Äpfelsäure", "C4H4O5Fe", 0, "salz"],
	"glutaminsaeure": ["Glutaminsäure, ein Eiweiß-Baustein", "C5H9NO4", 0, "eiweiss"],
	"olivetolsaeure": ["Olivetolsäure", "C12H16O4", 0, "zwischen"], "gpp": ["Geranyl-Pyrophosphat", "C10H20O7P2", 0, "zwischen"], "cbga": ["CBGA", "C22H32O4", 0, "harz"], "thca": ["THCA", "C22H30O4", 0, "harz"], "cbda": ["CBDA", "C22H30O4", 0, "harz"],
	"thc": ["THC", "C21H30O2", 0, "harz"], "cbd": ["CBD", "C21H30O2", 0, "harz"], "cbn": ["CBN", "C21H26O2", 0, "harz"],
	"myrcen": ["Myrcen", "C10H16", 0, "duft"], "limonen": ["Limonen", "C10H16", 0, "duft"], "a_pinen": ["Alpha-Pinen", "C10H16", 0, "duft"], "b_pinen": ["Beta-Pinen", "C10H16", 0, "duft"], "terpinolen": ["Terpinolen", "C10H16", 0, "duft"], "ocimen": ["Ocimen", "C10H16", 0, "duft"], "linalool": ["Linalool", "C10H18O", 0, "duft"],
	"caryophyllen": ["Beta-Caryophyllen", "C15H24", 0, "duft"], "humulen": ["Alpha-Humulen", "C15H24", 0, "duft"], "bisabolol": ["Alpha-Bisabolol", "C15H26O", 0, "duft"]}
const DUFT:= ["myrcen", "limonen", "a_pinen", "b_pinen", "terpinolen", "ocimen", "linalool", "caryophyllen", "humulen", "bisabolol"]

# Feste Reaktionen: links, rechts als [Zahl, Stoff]. Was hier nicht steht, baut bilde() aus Zucker.
const REAKTION:= {
	"foto": {"name": "Fotosynthese", "l": [[6, "co2"], [6, "h2o"]], "r": [[1, "glucose"], [6, "o2"]], "satz": "Licht spaltet Wasser. Der Sauerstoff geht in die Luft, der Wasserstoff landet mit dem Kohlenstoff aus der Luft im Zucker."},
	"daneben": {"name": "RuBisCO greift daneben", "l": [[1, "glucose"], [6, "o2"]], "r": [[6, "co2"], [6, "h2o"]], "satz": "Das wichtigste Enzym verwechselt manchmal Sauerstoff mit CO₂. Das kostet schon gebundenen Zucker. Je wärmer, desto öfter."},
	"atmung": {"name": "Atmung", "l": [[1, "glucose"], [6, "o2"]], "r": [[6, "co2"], [6, "h2o"]], "satz": "Tag und Nacht verbrennt sie Zucker, um zu leben."},
	"aufbau": {"name": "Atmung für den Aufbau", "l": [[1, "glucose"], [6, "o2"]], "r": [[6, "co2"], [6, "h2o"]], "satz": "Bauen kostet Energie. Auch die kommt aus Zucker."},
	"verdunstung": {"name": "Verdunstung", "l": [[1, "h2o"]], "r": [[1, "h2o"]], "satz": "Flüssiges Wasser geht durch die Spaltöffnungen als Dampf in die Luft. Es ändert sich nur der Ort, kein Atom."},
	"staerke_auf": {"name": "Stärke anlegen", "l": [[1, "glucose"]], "r": [[1, "staerke"], [1, "h2o"]], "satz": "Zucker wird zu Ketten verknüpft und für die Nacht gespeichert."},
	"staerke_ab": {"name": "Stärke abbauen", "l": [[1, "staerke"], [1, "h2o"]], "r": [[1, "glucose"]], "satz": "Aus dem Vorrat wird wieder Zucker."},
	"oxalsaeure": {"name": "Oxalsäure", "l": [[2, "glucose"], [9, "o2"]], "r": [[6, "oxalsaeure"], [6, "h2o"]], "satz": "Bindet überschüssiges Kalzium."},
	"nitrat": {"name": "Nitrat aufnehmen", "l": [[1, "nitrat"], [1, "h"]], "r": [[1, "hno3"]], "satz": "Mit jedem Nitrat verschwindet eine Säure aus der Erde. Darum steigt dort der pH-Wert."},
	"phosphat": {"name": "Phosphat aufnehmen", "l": [[1, "phosphat"], [1, "h"]], "r": [[1, "h3po4"]], "satz": "Phosphor steckt im Erbgut und in den Energieträgern der Zelle."},
	"sulfat": {"name": "Sulfat aufnehmen", "l": [[1, "sulfat"], [2, "h"]], "r": [[1, "h2so4"]], "satz": "Schwefel braucht sie für Eiweiß."},
	"kalium": {"name": "Kalium aufnehmen", "l": [[2, "k"], [1, "aepfelsaeure"]], "r": [[1, "k_malat"], [2, "h"]], "satz": "Für jedes Kalium gibt die Wurzel eine Säure ab. Das senkt den pH-Wert der Erde."},
	"kalzium": {"name": "Kalzium aufnehmen", "l": [[1, "ca"], [1, "oxalsaeure"]], "r": [[1, "ca_oxalat"], [2, "h"]], "satz": "Kalzium verstärkt die Zellwände. Der Rest wird als Kristall abgelegt."},
	"magnesium": {"name": "Magnesium aufnehmen", "l": [[1, "mg"], [1, "aepfelsaeure"]], "r": [[1, "mg_malat"], [2, "h"]], "satz": "Magnesium sitzt später mitten im Blattgrün."},
	"eisen": {"name": "Eisen aufnehmen", "l": [[1, "fe"], [1, "aepfelsaeure"]], "r": [[1, "fe_malat"], [2, "h"]], "satz": "Ohne Eisen kann sie kein Blattgrün bauen."},
	"chlorophyll_a": {"name": "Magnesium ins Blattgrün setzen", "l": [[1, "phaeophytin"], [1, "mg_malat"]], "r": [[1, "chlorophyll_a"], [1, "aepfelsaeure"]], "satz": "Ein Magnesium in der Mitte, vier Stickstoffe darum herum. Fehlt eins von beiden, werden die Blätter gelb."},
	"chlorophyll_ab": {"name": "Blattgrün abbauen", "l": [[1, "chlorophyll_a"], [1, "aepfelsaeure"]], "r": [[1, "phaeophytin"], [1, "mg_malat"]], "satz": "Beim Altern gibt das Blatt sein Magnesium zurück."},
	"thca": {"name": "THCA bilden", "l": [[1, "cbga"], [1, "o2"]], "r": [[1, "thca"], [1, "h2o2"]], "satz": "Die THCA-Synthase schließt den Ring. Aus demselben CBGA würde die CBDA-Synthase CBDA machen."},
	"cbda": {"name": "CBDA bilden", "l": [[1, "cbga"], [1, "o2"]], "r": [[1, "cbda"], [1, "h2o2"]], "satz": "Gleicher Ausgangsstoff wie bei THCA, anderes Enzym. THCA und CBDA haben genau dieselben Atome, nur anders verbunden."},
	"peroxid": {"name": "Peroxid entschärfen", "l": [[2, "h2o2"]], "r": [[2, "h2o"], [1, "o2"]], "satz": "Bei der Harzbildung entsteht Wasserstoffperoxid. Es zerfällt zu Wasser und Sauerstoff."},
	"decarb": {"name": "Aus THCA wird THC", "l": [[1, "thca"]], "r": [[1, "thc"], [1, "co2"]], "satz": "Wärme spaltet ein CO₂ ab. Darum wird Harz beim Erhitzen leichter: Von 1 g THCA bleiben 0,877 g THC."},
	"decarb_cbd": {"name": "Aus CBDA wird CBD", "l": [[1, "cbda"]], "r": [[1, "cbd"], [1, "co2"]], "satz": "Dieselbe Abspaltung wie bei THCA."},
	"cbn": {"name": "Aus THC wird CBN", "l": [[1, "thc"], [1, "o2"]], "r": [[1, "cbn"], [2, "h2o"]], "satz": "Luft und Licht nehmen dem THC vier Wasserstoffe weg. So altert Harz."},
	"zellulose_ab": {"name": "Zellulose abbauen", "l": [[1, "zellulose"], [1, "h2o"]], "r": [[1, "glucose"]], "satz": "Aus alten Blättern holt sie Zucker zurück."},
	"hemi_ab": {"name": "Hemizellulose abbauen", "l": [[6, "hemi"], [6, "h2o"]], "r": [[5, "glucose"]], "satz": "Auch das Gerüst alter Blätter wird zum Teil wieder zu Zucker."}}

# Geschätzter Anteil an der Trockenmasse. Eiweiß, Harz, Blattgrün und Salze kommen dazu, der Rest
# ist Zellulose und Hemizellulose.
const FEST:= {"blatt": {"coniferyl": 0.05, "linolensaeure": 0.04}, "stamm": {"coniferyl": 0.12, "linolensaeure": 0.01}, "wurzel": {"coniferyl": 0.14, "linolensaeure": 0.015}, "bluete": {"coniferyl": 0.04, "linolensaeure": 0.04}}
const ZELLULOSE:= {"blatt": 0.55, "stamm": 0.66, "wurzel": 0.60, "bluete": 0.55}
# Harz im Laub: gemessen 1,1 bis 2,1 % Cannabinoide und 0,13 bis 0,28 % Terpene (Jin u.a. 2020).
const LAUB_HARZ:= 0.08        # Laub hat gut ein Zwölftel vom Gehalt der Blüte
# Wer wie viel abbekommt, im Verhältnis zum Blatt. Die Reihenfolge der Organe für N, Ca und Mg ist
# gemessen (Saloner & Bernstein 2020: Blatt, Wurzel, Stängel), die Zahlen sind geschätzt.
const VERTEILT:= {"n": [1.0, 0.35, 0.55, 0.95], "p": [1.0, 0.6, 1.2, 1.1], "k": [1.0, 1.2, 0.8, 0.8], "ca": [1.0, 0.4, 0.6, 0.45], "mg": [1.0, 0.45, 0.65, 0.6], "s": [1.0, 0.5, 0.8, 1.0], "fe": [1.0, 0.4, 2.5, 0.6]}
const BLATTGRUEN:= 0.45       # g je m² Blatt, geschätzt aus üblichen Werten für Kräuter
const SAFT:= {"blatt": 4.0, "stamm": 3.0, "wurzel": 9.0, "bluete": 3.3}      # g Wasser je g Trockenmasse, geschätzt
const RNA_P:= 0.4             # Anteil vom Phosphor, der im Erbgut und seinen Abschriften steckt, geschätzt

# --- Formeln ---------------------------------------------------------------------------------
static var _atome:= {}
static func atome(stoff: String) -> Dictionary:
	if not _atome.has(stoff): _atome[stoff] = lies(STOFFE[stoff][1])
	return _atome[stoff]
static func lies(formel: String) -> Dictionary:
	var d:= {}
	var i:= 0
	while i < formel.length():
		var e:= formel[i]
		i += 1
		if i < formel.length() and formel[i] >= "a" and formel[i] <= "z":
			e += formel[i]
			i += 1
		var z:= ""
		while i < formel.length() and formel[i] >= "0" and formel[i] <= "9":
			z += formel[i]
			i += 1
		d[e] = int(d.get(e, 0)) + (int(z) if z != "" else 1)
	return d
static var _mol:= {}
# Gramm je Mol, aus den Atommassen zusammengezählt.
static func molmasse(stoff: String) -> float:
	if not _mol.has(stoff):
		var m:= 0.0
		var a:= atome(stoff)
		for e in a: m += MASSE[e] * a[e]
		_mol[stoff] = m
	return _mol[stoff]
static func name_von(stoff: String) -> String: return STOFFE[stoff][0]
const TIEF:= "₀₁₂₃₄₅₆₇₈₉"
static func schreibe(stoff: String) -> String:
	var t:= ""
	for c in String(STOFFE[stoff][1]): t += TIEF[int(c)] if c >= "0" and c <= "9" else c
	var q: int = STOFFE[stoff][2]
	if q != 0: t += ("²" if absi(q) == 2 else "") + ("⁺" if q > 0 else "⁻")
	return t

# --- Reaktionen ------------------------------------------------------------------------------
static var _gebaut:= {}
static func _ggt(a: int, b: int) -> int: return absi(a) if b == 0 else _ggt(b, a % b)
# Baut die Gleichung für einen Stoff aus Zucker, Nitrat, Phosphat und Sulfat. Wie viel Zucker es
# braucht, folgt daraus, wie viele Elektronen im Stoff stecken. So geht sie genau auf.
static func bilde(stoff: String) -> Dictionary:
	if _gebaut.has(stoff): return _gebaut[stoff]
	var a:= atome(stoff)
	var c: int = a.get("C", 0); var h: int = a.get("H", 0); var o: int = a.get("O", 0)
	var n: int = a.get("N", 0); var s: int = a.get("S", 0); var p: int = a.get("P", 0)
	var g:= 4 * c + h - 2 * o + 5 * n + 6 * s + 5 * p        # 24 davon liefert ein Zucker
	var k:= 24 / _ggt(24, g)
	var z:= g * k / 24
	var co2:= 6 * z - k * c
	var w:= (12 * z + k * (n + 2 * s + 3 * p - h)) / 2
	var l:= [[z, "glucose"]]
	var r:= [[k, stoff]]
	if n > 0: l.append([n * k, "hno3"])
	if s > 0: l.append([s * k, "h2so4"])
	if p > 0: l.append([p * k, "h3po4"])
	if co2 != 0: (r if co2 > 0 else l).append([absi(co2), "co2"])
	if w != 0: (r if w > 0 else l).append([absi(w), "h2o"])
	_gebaut[stoff] = _kuerze({"name": name_von(stoff) + " bilden", "l": l, "r": r, "satz": ""})
	return _gebaut[stoff]
# Umgekehrt: mit Sauerstoff zu CO2, Wasser und den Salzen.
static func verbrenne(stoff: String) -> Dictionary:
	var id:= "-" + stoff
	if _gebaut.has(id): return _gebaut[id]
	var a:= atome(stoff)
	var c: int = a.get("C", 0); var h: int = a.get("H", 0); var o: int = a.get("O", 0)
	var n: int = a.get("N", 0); var s: int = a.get("S", 0); var p: int = a.get("P", 0)
	var k:= 4
	var w:= k * (h - n - 2 * s - 3 * p) / 2
	var o2:= (2 * k * c + w + k * (3 * n + 4 * s + 4 * p) - k * o) / 2
	var l:= [[k, stoff], [o2, "o2"]]
	var r:= []
	if c > 0: r.append([k * c, "co2"])
	if w != 0: (r if w > 0 else l).append([absi(w), "h2o"])
	if n > 0: r.append([k * n, "hno3"])
	if s > 0: r.append([k * s, "h2so4"])
	if p > 0: r.append([k * p, "h3po4"])
	_gebaut[id] = _kuerze({"name": name_von(stoff) + " veratmen", "l": l, "r": r, "satz": ""})
	return _gebaut[id]
static func _kuerze(re: Dictionary) -> Dictionary:
	var t:= 0
	for x in re.l + re.r: t = _ggt(x[0], t)
	if t > 1: for x in re.l + re.r: x[0] /= t
	return re
static func reaktion(id: String) -> Dictionary:
	if REAKTION.has(id): return REAKTION[id]
	return verbrenne(id.substr(1)) if id.begins_with("-") else bilde(id)

# Atome und Ladung links minus rechts. Leer = sie geht auf.
static func pruefe(re: Dictionary) -> Dictionary:
	var d:= {}
	for seite in [[re.l, 1], [re.r, -1]]:
		for x in seite[0]:
			var a:= atome(x[1])
			for e in a: d[e] = int(d.get(e, 0)) + a[e] * x[0] * seite[1]
			d["Ladung"] = int(d.get("Ladung", 0)) + int(STOFFE[x[1]][2]) * x[0] * seite[1]
	for e in d.keys(): if d[e] == 0: d.erase(e)
	return d
static func gleichung(re: Dictionary) -> String:
	var f:= func(l): return " + ".join(l.map(func(x): return ("%d " % x[0] if x[0] > 1 else "") + schreibe(x[1])))
	return "%s → %s" % [f.call(re.l), f.call(re.r)]

# --- Ganze Zahlen mit bis zu 33 Stellen -----------------------------------------------------------
# Ein Zucker-Mol sind 602 Trilliarden Moleküle, das passt in keine normale Zahl. Darum zwei: die
# hohen Stellen und die letzten 15. Ein Mol sind genau 602214076 mal 10^15 Teilchen.
const STELLEN:= 1000000000000000
static func zahl(h:= 0, t:= 0) -> PackedInt64Array: return PackedInt64Array([h, t])
static func aus_mol(m: float) -> PackedInt64Array:
	if m <= 0.0: return zahl()
	var q:= m * 602214076.0
	var h:= int(floorf(q))
	return zahl(h, clampi(int((q - float(h)) * 1e15), 0, STELLEN - 1))
static func mol(z: PackedInt64Array) -> float: return (float(z[0]) + float(z[1]) * 1e-15) / 602214076.0
static func plus(a: PackedInt64Array, b: PackedInt64Array, mal:= 1) -> PackedInt64Array:
	var t:= a[1] + b[1] * mal
	var u:= t / STELLEN
	t -= u * STELLEN
	if t < 0:
		t += STELLEN
		u -= 1
	return zahl(a[0] + b[0] * mal + u, t)
static func kleiner(a: PackedInt64Array, b: PackedInt64Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1])
static func teile(a: PackedInt64Array, n: int) -> PackedInt64Array:
	var h:= a[0] / n
	return zahl(h, ((a[0] - h * n) * STELLEN + a[1]) / n) if n < 9000 else zahl()
# Mit Punkten: 1.204.587.230. Alle Stellen, auch die, die das Modell gar nicht so genau weiß.
static func text(z: PackedInt64Array) -> String:
	var minus:= z[0] < 0
	var a:= z if not minus else plus(zahl(), z, -1)
	var s:= str(a[0]) + "%015d" % a[1] if a[0] > 0 else str(a[1])
	var t:= ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0: t += "."
		t += s[i]
	return ("-" if minus else "") + t

# --- Das Buch: was wo liegt ------------------------------------------------------------------------
var konto:= {}            # Ort -> Stoff -> Zahl der Moleküle. Luft und Erde dürfen ins Minus: so viel hat sie sich geholt.
var anfang:= {}           # Element -> Atome am ersten Tag
var heute:= {}            # Reaktion -> wie oft sie an diesem Tag ablief
var gesamt:= {}
var tag:= 0
var duft_frisch:= {}      # Terpene in Mol am Tag der Ernte
var luecke:= 0.0          # mol Zucker, die das Modell mehr verbaut hat, als die Chemie hergibt. Sollte 0 sein.

func _init() -> void:
	for o in ORTE: konto[o] = {}
func hat(ort: String, stoff: String) -> float: return mol(konto[ort].get(stoff, zahl()))
func _buche(ort: String, stoff: String, z: PackedInt64Array, mal: int) -> void: konto[ort][stoff] = plus(konto[ort].get(stoff, zahl()), z, mal)

# Lässt eine Reaktion so oft ablaufen. wo: Stoff -> Ort, sonst gilt "speicher".
# Reicht ein Ausgangsstoff in der Pflanze nicht, läuft sie nur so oft, wie es geht.
func laufe(id: String, menge: float, wo:= {}, wohin:= {}) -> float:
	if menge <= 0.0: return 0.0
	var re:= reaktion(id)
	var z:= aus_mol(menge)
	for x in re.l:
		var o: String = wo.get(x[1], "speicher")
		if o == "luft" or o == "erde": continue
		var da: PackedInt64Array = konto[o].get(x[1], zahl())
		if kleiner(da, plus(zahl(), z, x[0])): z = teile(da, x[0])
	for x in re.l: _buche(wo.get(x[1], "speicher"), x[1], z, -x[0])
	for x in re.r: _buche(wohin.get(x[1], wo.get(x[1], "speicher")), x[1], z, x[0])
	heute[id] = plus(heute.get(id, zahl()), z)
	gesamt[id] = plus(gesamt.get(id, zahl()), z)
	return mol(z)
func bringe(stoff: String, von: String, nach: String, menge: float) -> void:
	if menge <= 0.0: return
	var z:= aus_mol(menge)
	var da: PackedInt64Array = konto[von].get(stoff, zahl())
	if von != "luft" and von != "erde" and kleiner(da, z): z = da
	_buche(von, stoff, z, -1)
	_buche(nach, stoff, z, 1)

# Atome eines Elements, an einem Ort oder überall.
func zaehle(e: String, ort:= "") -> PackedInt64Array:
	var s:= zahl()
	for o in ([ort] if ort != "" else ORTE):
		for st in konto[o]:
			var n: int = atome(st).get(e, 0)
			if n > 0: s = plus(s, konto[o][st], n)
	return s
func ladung() -> PackedInt64Array:
	var s:= zahl()
	for o in ORTE: for st in konto[o]: if STOFFE[st][2] != 0: s = plus(s, konto[o][st], STOFFE[st][2])
	return s
# Wie viele Atome seit dem ersten Tag fehlen oder zu viel sind. Muss 0 sein, für jedes Element.
func differenz(e: String) -> PackedInt64Array: return plus(zaehle(e), anfang.get(e, zahl()), -1)
func stimmt() -> bool:
	for e in ELEMENTE: if differenz(e) != zahl(): return false
	return ladung() == zahl()
# Gramm an einem Ort, ohne oder mit Wasser.
func gramm(ort: String, mit_wasser:= false) -> float:
	var g:= 0.0
	for st in konto[ort]: if mit_wasser or st != "h2o": g += mol(konto[ort][st]) * molmasse(st)
	return g

# --- Der erste Tag -----------------------------------------------------------------------------
func beginne(p: GrowPflanze) -> void:
	var a:= p.bau
	for o in ORTE: konto[o] = {}
	heute = {}
	gesamt = {}
	# Aus dem Korn: Was die Pflanze am Anfang ist und hat, wird aus einem Vorrat gebaut, der
	# danach wieder leer ist. So stimmt die Bilanz vom ersten Atom an.
	konto.speicher["glucose"] = aus_mol(1.0)
	for x in [["hno3", 1.0], ["h2so4", 0.1], ["h3po4", 0.1], ["k_malat", 0.0]]: konto.speicher[x[0]] = aus_mol(x[1])
	konto.speicher["o2"] = aus_mol(5.0)
	_stoffe(p, true)
	for st in ["glucose", "hno3", "h2so4", "h3po4", "o2", "co2", "h2o2"]: konto.speicher.erase(st)
	konto.luft = {}
	konto.erde = {}
	konto.speicher["glucose"] = aus_mol((a.reserve + a.saat_vorrat) / GrowAufbau.BAU_WIRKUNG / molmasse("glucose"))
	a.chem_netto = 0.0; a.chem_nacht = 0.0; a.chem_erhalt = 0.0; a.chem_daneben = 0.0; a.chem_wasser = 0.0
	a.chem_fall = 0.0; a.chem_schnitt = {"blatt": 0.0, "stamm": 0.0, "bluete": 0.0}
	# Alles in der Pflanze ist als neutrales Salz verbucht, darum ist die Ladung am Anfang null.
	anfang = {}
	for e in ELEMENTE: anfang[e] = zaehle(e)
	heute = {}
	gesamt = {}

# --- Ein Tag --------------------------------------------------------------------------------------
# Holt sich vom Modell, was geschehen ist, und verbucht es als Reaktionen.
func rechne_tag(p: GrowPflanze) -> void:
	var a:= p.bau
	if a == null: return
	if anfang.is_empty(): beginne(p)
	heute = {}
	tag = int(p.alter)
	var z:= 1.0 / GrowAufbau.BAU_WIRKUNG / molmasse("glucose")
	var luft:= {"co2": "luft", "o2": "luft", "h2o": "erde"}
	# 1. Zucker aus Licht. Was RuBisCO dabei verschwendet, kommt oben drauf und gleich wieder weg.
	laufe("foto", (a.chem_netto + a.chem_daneben) * z, luft, {"o2": "luft"})
	laufe("daneben", a.chem_daneben * z, luft, {"co2": "luft", "h2o": "speicher"})
	laufe("verdunstung", a.chem_wasser * 1000.0 / molmasse("h2o"), {"h2o": "erde"}, {"h2o": "luft"})
	var leben: float = (a.chem_nacht + a.chem_erhalt) * z
	a.chem_netto = 0.0; a.chem_nacht = 0.0; a.chem_erhalt = 0.0; a.chem_daneben = 0.0; a.chem_wasser = 0.0
	_schnitt(p)
	_naehrstoffe(p)
	_stoffe(p, false)
	# Was jetzt an Zucker mehr da ist als im Vorrat des Modells, hat sie verbrannt: zuerst, um zu
	# leben, der Rest war die Energie für den Aufbau.
	var soll:= maxf(a.reserve + a.saat_vorrat, 0.0) * z
	var da:= hat("speicher", "glucose") + hat("speicher", "staerke")
	if da > soll:
		var weg:= da - soll
		if hat("speicher", "glucose") < weg: laufe("staerke_ab", weg - hat("speicher", "glucose"))
		laufe("atmung", minf(weg, leben), luft, {"co2": "luft", "h2o": "speicher"})
		laufe("aufbau", weg - leben, luft, {"co2": "luft", "h2o": "speicher"})
		luecke = 0.0
	else: luecke = soll - da
	# Etwa zwei Drittel vom Vorrat liegen als Stärke, geschätzt.
	var st:= (hat("speicher", "glucose") + hat("speicher", "staerke")) * 0.66
	if hat("speicher", "staerke") < st: laufe("staerke_auf", st - hat("speicher", "staerke"))
	else: laufe("staerke_ab", hat("speicher", "staerke") - st)
	laufe("peroxid", hat("speicher", "h2o2") * 0.5, {}, {"o2": "luft"})
	_wasser(p)

# Was heute abgeschnitten wurde.
func _schnitt(p: GrowPflanze) -> void:
	var a:= p.bau
	# Abgeschnittenes nimmt von allem etwas mit, auch vom Saft.
	var alle: float = maxf(gramm("blatt") + gramm("stamm") + gramm("wurzel") + gramm("bluete") + gramm("speicher") - hat("speicher", "glucose") * molmasse("glucose") - hat("speicher", "staerke") * molmasse("staerke"), 1e-6)
	for o in a.chem_schnitt:
		var g: float = a.chem_schnitt[o]
		if g <= 0.0: continue
		# Das Modell nimmt der Pflanze beim Schneiden Nährstoffe nach Gewicht weg. Das Buch macht
		# es genauso, sonst müsste sie am nächsten Tag Eiweiß nachbauen, das ihr nicht fehlt.
		var f:= clampf(g / alle, 0.0, 1.0)
		var fort:= 0.0
		for st in konto.speicher.keys():
			if st in ["glucose", "staerke"]: continue
			var n: float = hat("speicher", st) * f
			if st != "h2o": fort += n * molmasse(st)
			bringe(st, "speicher", "laub", n)
		for st in ["eiweiss", "rna"]:
			var n: float = 0.0
			for q in ORGANE: n += hat(q, st) * f
			n = minf(n, hat(o, st))
			fort += n * molmasse(st)
			bringe(st, o, "laub", n)
		var rest: float = 0.0
		for st in konto[o]: if st not in ["eiweiss", "rna"]: rest += hat(o, st) * molmasse(st)
		for st in konto[o].keys(): if st not in ["eiweiss", "rna"]: bringe(st, o, "laub", hat(o, st) * clampf((g - fort) / maxf(rest, 1e-6), 0.0, 1.0))
		a.chem_schnitt[o] = 0.0

const TEIL:= {"n": ["nitrat", 14.007, 1], "p": ["phosphat", 30.974, 1], "s": ["sulfat", 32.06, 1], "k": ["kalium", 39.098, 2], "ca": ["kalzium", 40.078, 1], "mg": ["magnesium", 24.305, 1], "fe": ["eisen", 55.845, 1]}
const ELEMENT_VON:= {"n": "N", "p": "P", "s": "S", "k": "K", "ca": "Ca", "mg": "Mg", "fe": "Fe"}
func _in_pflanze(e: String) -> float:
	var s:= 0.0
	for o in ["blatt", "stamm", "wurzel", "bluete", "speicher"]: s += mol(zaehle(e, o))
	return s
# Was laut Modell an Nährstoffen in der Pflanze ist und noch nicht verbucht, kommt aus der Erde.
func _naehrstoffe(p: GrowPflanze) -> void:
	var wo:= {"nitrat": "erde", "phosphat": "erde", "sulfat": "erde", "k": "erde", "ca": "erde", "mg": "erde", "fe": "erde", "h": "erde"}
	var brauch:= {}
	for e in TEIL: brauch[e] = maxf(0.0, float(p.bau.vorrat.get(e, 0.0)) / 1000.0 / TEIL[e][1] - _in_pflanze(ELEMENT_VON[e]))
	# Für die Metalle braucht sie Säuren zum Tausch.
	var malat: float = brauch.k * 0.5 + brauch.mg + brauch.fe
	_baue("aepfelsaeure", malat - hat("speicher", "aepfelsaeure"))
	laufe("oxalsaeure", (brauch.ca - hat("speicher", "oxalsaeure")) / 6.0, {"o2": "luft"})
	for e in TEIL: laufe(TEIL[e][0], brauch[e] / TEIL[e][2], wo)

# Baut n Mol eines Stoffs aus Zucker, im angegebenen Organ.
func _baue(stoff: String, n: float, wohin:= "speicher") -> void:
	if n <= 0.0: return
	var re:= bilde(stoff)
	laufe(stoff, n / re.r[0][0], {"co2": "luft"}, {stoff: wohin, "co2": "luft"})

# Woraus jedes Organ bestehen soll, in Mol. Danach wird umgelagert, gebaut und abgebaut.
func _stoffe(p: GrowPflanze, erster: bool) -> void:
	var a:= p.bau
	var masse:= {"blatt": a.m_blatt, "stamm": a.m_stamm, "wurzel": a.m_wurzel, "bluete": a.knospen_masse()}
	var ziel:= {}
	for o in ORGANE: ziel[o] = {}
	# Nährstoffe auf die Organe verteilen, in Mol.
	var teil:= {}
	for e in VERTEILT:
		var s:= 0.0
		for i in 4: s += VERTEILT[e][i] * masse[ORGANE[i]]
		var da: float = float(a.vorrat.get(e, 0.0)) / 1000.0 / TEIL[e][1] if erster else _in_pflanze(ELEMENT_VON[e])
		teil[e] = []
		for i in 4: teil[e].append(da * VERTEILT[e][i] * masse[ORGANE[i]] / maxf(s, 1e-9))
	var duft:= p.terpene()
	var m_thca:= p.thc_jetzt() / 100.0 / molmasse("thc")            # Mol je Gramm: Das Labor nennt THC, in der Pflanze ist es THCA
	var m_cbda:= p.cbd_jetzt() / 100.0 / molmasse("cbd")
	var gruen:= minf(a.blattflaeche() * BLATTGRUEN / molmasse("chlorophyll_a") * clampf(a.stand("n") * 1.2, 0.1, 1.0), minf(teil.n[0] * 0.05, teil.mg[0] * 0.4))
	for i in 4:
		var o: String = ORGANE[i]
		var m: float = masse[o]
		var z: Dictionary = ziel[o]
		if m <= 0.0: continue
		if o == "blatt": z["chlorophyll_a"] = gruen
		if o in ["blatt", "bluete"] and p.bluete > 0.05:
			var f:= 1.0 if o == "bluete" else LAUB_HARZ
			z["thca"] = m_thca * m * f
			z["cbda"] = m_cbda * m * f
			z["cbga"] = (m_thca + m_cbda) * m * f * 0.04
			for d in duft: z[d] = duft[d] / 1000.0 * m * f / molmasse(d)
		var rna: float = teil.p[i] * RNA_P / 4.0
		var rest_n: float = teil.n[i] * 0.95 - rna * 15.0 - (gruen * 4.0 if o == "blatt" else 0.0)
		rna = minf(rna, maxf(teil.n[i] * 0.2, 0.0) / 15.0)
		z["rna"] = rna
		z["eiweiss"] = minf(maxf(rest_n, 0.0) / 26.0, teil.s[i] * 0.95)
		# Die Salze gehören zum Organ, liegen im Buch aber im Saft. Ihre Masse zählt hier mit.
		for st in FEST[o]: z[st] = FEST[o][st] * m / molmasse(st)
		var salz: float = teil.k[i] * 0.5 * molmasse("k_malat") + teil.ca[i] * molmasse("ca_oxalat") + maxf(teil.mg[i] - (gruen if o == "blatt" else 0.0), 0.0) * molmasse("mg_malat") + teil.fe[i] * molmasse("fe_malat")
		salz += maxf(teil.n[i] - rna * 15.0 - z.eiweiss * 26.0 - (gruen * 4.0 if o == "blatt" else 0.0), 0.0) * molmasse("hno3") + maxf(teil.p[i] - rna * 4.0, 0.0) * molmasse("h3po4") + maxf(teil.s[i] - z.eiweiss, 0.0) * molmasse("h2so4")
		var schon:= salz
		for st in z: schon += z[st] * molmasse(st)
		var rest:= maxf(m - schon, 0.0)
		z["zellulose"] = rest * ZELLULOSE[o] / molmasse("zellulose")
		z["hemi"] = rest * (1.0 - ZELLULOSE[o]) / molmasse("hemi")
	if not erster:
		# Welkes Laub nimmt fast nur Gerüststoffe mit, den Rest holt sie vorher heraus.
		var faellt: float = a.chem_fall
		a.chem_fall = 0.0
		for x in [["zellulose", 0.5], ["hemi", 0.3], ["coniferyl", 0.2]]:
			var n: float = faellt * x[1] / molmasse(x[0])
			if hat("blatt", x[0]) < n: _baue(x[0], n - hat("blatt", x[0]), "blatt")
			bringe(x[0], "blatt", "laub", n)
	# Erst umlagern: Was ein Organ zu viel hat, geht dahin, wo es fehlt.
	for st in ["eiweiss", "rna", "zellulose", "hemi", "coniferyl", "linolensaeure", "thca", "cbda", "cbga", "chlorophyll_a"] + DUFT:
		var fehlt:= {}
		for o in ORGANE: fehlt[o] = float(ziel[o].get(st, 0.0)) - hat(o, st)
		if st in ["eiweiss", "rna"]:
			for von in ORGANE: for nach in ORGANE:
				if fehlt[von] < 0.0 and fehlt[nach] > 0.0:
					var n: float = minf(-fehlt[von], fehlt[nach])
					bringe(st, von, nach, n)
					fehlt[von] += n
					fehlt[nach] -= n
		for o in ORGANE:
			if absf(fehlt[o]) * molmasse(st) < 1e-9: continue
			if fehlt[o] < 0.0: _baue_ab(st, o, -fehlt[o])
			else: _baue_auf(st, o, fehlt[o])

func _baue_auf(st: String, o: String, n: float) -> void:
	match st:
		"chlorophyll_a":
			_baue("phaeophytin", n - hat("speicher", "phaeophytin"))
			laufe("chlorophyll_a", n, {}, {"chlorophyll_a": o})
		"thca", "cbda":
			# Alles Harz fängt mit CBGA an.
			_baue("cbga", n)
			laufe(st, n, {"o2": "luft"}, {st: o})
		_: _baue(st, n, o)

func _baue_ab(st: String, o: String, n: float) -> void:
	match st:
		"zellulose": laufe("zellulose_ab", n, {"zellulose": o})
		"hemi": laufe("hemi_ab", n / 6.0, {"hemi": o})
		"chlorophyll_a":
			_baue("aepfelsaeure", n - hat("speicher", "aepfelsaeure"))
			laufe("chlorophyll_ab", n, {"chlorophyll_a": o})
			laufe("-phaeophytin", hat("speicher", "phaeophytin") / verbrenne("phaeophytin").l[0][0], {"o2": "luft"}, {"co2": "luft"})
		_:
			if st in DUFT: bringe(st, o, "luft", n)            # verdunstet, das ist der Duft
			else: laufe("-" + st, n / verbrenne(st).l[0][0], {st: o, "o2": "luft"}, {"co2": "luft"})

# Zellsaft: So viel Wasser steckt in den Organen. Was fehlt, kommt aus der Erde, was übrig ist, verdunstet.
func _wasser(p: GrowPflanze) -> void:
	var a:= p.bau
	var g: float = a.m_blatt * SAFT.blatt + a.m_stamm * SAFT.stamm + a.m_wurzel * SAFT.wurzel + a.knospen_masse() * SAFT.bluete
	var fehlt:= g / molmasse("h2o") - hat("speicher", "h2o")
	if fehlt > 0.0: bringe("h2o", "erde", "speicher", fehlt)
	else: bringe("h2o", "speicher", "luft", -fehlt)

# --- Nach der Ernte -----------------------------------------------------------------------------------
# Die Blüten liegen zum Trocknen. Der Rest der Pflanze bleibt, wie er war.
func trockne(e: GrowErnte, tage: float, grad: float) -> void:
	heute = {}
	if not konto.bluete.has("h2o"):
		# Beim Schneiden: Der Saft der Blüten geht mit ihnen.
		bringe("h2o", "speicher", "bluete", minf(gramm("bluete") * SAFT.bluete / molmasse("h2o"), hat("speicher", "h2o")))
	var m:= gramm("bluete")
	var wasser:= m * e.wasser_anteil / maxf(1.0 - e.wasser_anteil, 0.01) / molmasse("h2o")
	var weg:= hat("bluete", "h2o") - wasser
	if weg > 0.0: laufe("verdunstung", weg, {"h2o": "bluete"}, {"h2o": "luft"})
	var duft:= e.terpene()
	var frisch: Dictionary = e.terpene_frisch
	for d in DUFT:
		if float(frisch.get(d, 0.0)) <= 0.0: continue
		if not duft_frisch.has(d): duft_frisch[d] = hat("bluete", d)
		bringe(d, "bluete", "luft", hat("bluete", d) - duft_frisch[d] * float(duft.get(d, 0.0)) / float(frisch[d]))
	# Bei Zimmertemperatur spaltet sich nur langsam CO2 ab, und THC wird mit der Luft zu CBN.
	# Die Raten sind bei 80 bis 110 Grad gemessen. Für Zimmertemperatur darf man sie nicht einfach
	# verlängern: Getrocknete Blüten haben nach Wochen erst wenige Prozent THC. Faktor geschätzt.
	var k:= GrowHasch.decarb(grad, tage * 1440.0) * 0.08
	laufe("decarb", hat("bluete", "thca") * k, {"thca": "bluete"}, {"thc": "bluete", "co2": "luft"})
	laufe("decarb_cbd", hat("bluete", "cbda") * k, {"cbda": "bluete"}, {"cbd": "bluete", "co2": "luft"})
	laufe("cbn", hat("bluete", "thc") * clampf(GrowHasch.CBN_TAG * pow(2.0, (grad - 22.0) / 10.0) * tage, 0.0, 1.0), {"thc": "bluete", "o2": "luft"}, {"cbn": "bluete", "h2o": "luft"})

# --- Für die Anzeige ------------------------------------------------------------------------------------
# Die Reaktionen dieses Tages, die größte zuerst: [id, wie oft (Zahl), Gramm links]
func liste(von:= {}) -> Array:
	var l:= []
	var q: Dictionary = von if not von.is_empty() else heute
	for id in q:
		if q[id] == zahl(): continue
		var g:= 0.0
		for x in reaktion(id).l: g += x[0] * molmasse(x[1])
		l.append([id, q[id], g * mol(q[id])])
	l.sort_custom(func(a, b): return a[2] > b[2])
	return l
# Liter Luft, aus denen dieser Kohlenstoff kommt (420 ppm CO2, 24,5 Liter je Mol bei 25 Grad).
func luft_liter() -> float: return maxf(0.0, -hat("luft", "co2")) / 420e-6 * 24.47

# Für die Zeitleiste im Programm: alles, was sich ändert. Zahlen werden nie an Ort und Stelle
# geändert, darum reicht es, die Tabellen zu kopieren.
func foto() -> Dictionary:
	var k:= {}
	for o in konto: k[o] = konto[o].duplicate()
	return {"konto": k, "anfang": anfang, "heute": heute.duplicate(), "gesamt": gesamt.duplicate(), "tag": tag, "duft": duft_frisch.duplicate()}
static func aus_foto(d: Dictionary) -> GrowChemie:
	var c:= GrowChemie.new()
	for o in d.konto: c.konto[o] = d.konto[o].duplicate()
	c.anfang = d.anfang
	c.heute = d.heute.duplicate()
	c.gesamt = d.gesamt.duplicate()
	c.tag = d.tag
	c.duft_frisch = d.duft.duplicate()
	return c

func speichern() -> Dictionary:
	var k:= {}
	for o in konto:
		k[o] = {}
		for s in konto[o]: k[o][s] = [str(konto[o][s][0]), str(konto[o][s][1])]
	return {"konto": k, "tag": tag}
