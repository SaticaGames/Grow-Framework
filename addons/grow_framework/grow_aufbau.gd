class_name GrowAufbau
extends RefCounted

# Der Bau einer Pflanze: Triebe, Knoten, einzelne Blätter, einzelne Knospen.
#
# Hier wird nichts geschätzt. Jedes Blatt bekommt sein eigenes Licht (was oben
# steht, nimmt es dem unteren weg), rechnet damit seine eigene Fotosynthese und
# altert. Aus dem Zucker, der dabei übrig bleibt, baut die Pflanze Wurzeln,
# Stamm, Blätter und Knospen. Der Ertrag ist am Ende einfach die Summe der
# Knospen, keine Ertragsformel.
#
# Dadurch ergeben sich von selbst:
#  - Ertrag steigt weiter mit mehr Licht, obwohl das einzelne Blatt längst satt ist
#    (Rodriguez-Morrison u.a. 2021: Ertrag linear bis 1800 µmol, Blatt sättigt viel früher)
#  - untere Knospen bleiben klein und schwach, weil dort wenig Licht ankommt
#    (Danziger & Bernstein 2021)
#  - Entlauben, Toppen, Biegen und Netz wirken, weil sie Licht umverteilen
#  - Stickstoffmangel frisst sich von unten hoch, Eisenmangel sitzt oben
#  - Der Fade am Ende der Blüte, weil die Pflanze ihre alten Blätter leer räumt
#
# Alles liegt in flachen Arrays. Gerechnet wird das Wachstum einmal je Spielstunde,
# alles Langsame (Zeichen, Triebkraft, neue Seitentriebe, Laubfall) einmal am Tag.

const AMAX_NEU:= 27.5      # Fotosynthese eines frischen Blattes, µmol CO2/m²/s
const ALPHA:= 0.062        # mol CO2 je mol Licht, das auf das Blatt fällt
const RD:= 0.8             # Atmung im Dunkeln, µmol CO2/m²/s
const SCHLUCK:= 0.62       # wie stark das Laub Licht schluckt (Beer-Lambert)
const SLA:= 0.022          # m² Blatt je Gramm Trockenmasse
const G_JE_MOL:= 30.0      # Gramm Zucker je mol CO2
const BAU_WIRKUNG:= 0.70   # was beim Bauen vom Zucker als Gewebe übrig bleibt
# Geeicht am Lichtversuch von Rodriguez-Morrison u.a. 2021 (siehe test/jagd.gd), an sieben
# Stufen von 120 bis 1800 µmol. Eine freistehende Pflanze nutzt ihr Licht fast voll. Im dichten
# Bestand geht viel verloren: Blätter kleben übereinander, Licht trifft Stängel und Töpfe,
# und unten ist die Luft verbraucht. Wie viel, hängt am Licht: Ist es dunkel, ist kein Blatt
# satt und fast alles kommt an. Ab etwa 500 µmol sind die oberen Blätter satt und verschwenden.
# Die Form ist angepasst, nicht gemessen.
const EICHUNG_FREI:= 0.95
const DICHT_GRUND:= 0.207
const DICHT_DUNKEL:= 0.77
const DICHT_ABFALL:= 175.0   # µmol
const DICHT_HELL:= 0.075     # je 1000 µmol
# Wie viel in Holz und Laub geht und wie schnell altes Laub abgebaut wird, wenn sie blüht.
# Geeicht am Ernteanteil derselben Studie: 56 % Blüte bei 120 µmol, 73 % bei 1800 µmol.
const HOLZ:= 0.72
const STRECK_LAUB:= 0.27
const ALTERN:= 0.045
const RUECK:= 0.45          # so viel vom Blatt holt sie zurück, der Rest fällt als Laub ab
const KNOSPE_WIRKUNG:= 0.80 # Knospen kosten mehr: Harz und Öl sind teuer
const ERHALT_BLATT:= 0.009
const ERHALT_STAMM:= 0.006
const ERHALT_WURZEL:= 0.014
const ERHALT_KNOSPE:= 0.007
const KNOTEN_WAERME:= 42.0 # Grad-Tage über 6 Grad je neuem Knoten
const STOFFE:= ["n", "p", "k", "ca", "mg", "s", "fe"]
const BEWEGLICH:= [true, true, true, false, true, false, false]
const ZEICHEN:= ["", "n", "p", "k", "mg", "ca", "fe", "s", "hitze", "licht", "wind", "frass"]
const ZEICHEN_NR:= [1, 2, 3, 5, 4, 7, 6]   # Stoff -> Nummer in ZEICHEN

# --- Triebe ---
var t_knoten:= PackedInt32Array()       # an welchem Knoten er sitzt (-1 = Hauptstamm)
var t_leben:= PackedByteArray()         # 0 = abgeschnitten
var t_spitze:= PackedByteArray()        # 0 = getoppt
var t_winkel:= PackedFloat32Array()     # wohin er von sich aus wächst: 0 senkrecht, 1 flach
var t_fest:= PackedByteArray()          # 1 = angebunden oder im Netz
var t_kurs:= PackedFloat32Array()       # Himmelsrichtung, in die er sich neigt
var t_auf:= PackedFloat32Array()        # wie sehr die Spitze des Muttertriebs über ihm steht, 1 = ganz
var t_azimut:= PackedFloat32Array()
var t_waerme:= PackedFloat32Array()
var t_nr:= PackedInt32Array()
var t_kraft:= PackedFloat32Array()      # wie gut er versorgt wird
var t_eigen:= PackedFloat32Array()      # kein Trieb wächst genau wie der andere, um 1.0
# --- Knoten ---
var k_trieb:= PackedInt32Array()
var k_nr:= PackedInt32Array()
var k_vor:= PackedInt32Array()          # der Knoten darunter (-1 = Boden)
var k_intern:= PackedFloat32Array()     # Länge des Stücks unter dem Knoten, m
var k_isoll:= PackedFloat32Array()      # wie lang es noch wird
var k_alter:= PackedFloat32Array()      # Tage
var k_blatt:= PackedFloat32Array()      # Blattfläche am Knoten, m²
var k_soll:= PackedFloat32Array()
var k_n:= PackedFloat32Array()          # Stickstoff im Blatt, 1 = satt
var k_mangel:= PackedFloat32Array()     # wie stark das Mangelbild ist, 0..1
var k_licht:= PackedFloat32Array()      # Licht gerade jetzt
var k_lichtm:= PackedFloat32Array()     # Licht im Schnitt der letzten Tage, nur helle Stunden
var k_leben:= PackedByteArray()         # 0 = Blatt weg (der Knoten selbst bleibt)
var k_schaden:= PackedFloat32Array()    # Verbrennung, Wind, Fraß
var k_zeichen:= PackedInt32Array()
var k_knospe:= PackedFloat32Array()     # g Trockenmasse
var k_reife:= PackedFloat32Array()
var k_pollen:= PackedByteArray()
var k_ri:= PackedVector3Array()         # Richtung des Stücks unter dem Knoten
var k_eigen:= PackedVector2Array()      # so weit weicht das Stück von der geraden Linie ab
var k_halt:= PackedByteArray()          # was es hält: 0 nichts, 1 Schnur, 2 Netz, 3 geknickt
var k_decke:= PackedFloat32Array()      # höher lässt die Schnur oder das Netz es nicht
# --- Masse in Gramm Trockenmasse ---
var m_wurzel:= 0.02
var m_stamm:= 0.01
var m_blatt:= 0.02
var reserve:= 0.05
var vorrat:= {}             # mg je Nährstoff, die in der Pflanze stecken
var flaeche:= 0.12
var hoehe:= 0.02
var ausladung:= 0.0         # wie weit der äußerste Trieb vom Stamm weg ist, m
var rundum:= 1.0            # 1 = nach allen Seiten gleich, wenig = ein Trieb steht allein heraus
var gebogen:= false         # hat je jemand Hand angelegt? Sonst steht sie, wie sie will
var lst_dauer:= false       # alle paar Tage nachbinden
var netz_h:= -1.0           # Höhe des Netzes über der Erde, -1 = keins
var netz_masche:= 0.08
var netz_kante:= 0.5
var netz_guete:= 1.0        # 1 = sorgfältig geflochten
var netz_flechten:= true    # noch einflechten oder schon wachsen lassen
var wand:= Rect2()          # Platz zwischen den Wänden, vom Stamm aus gemessen (x und z). Leer = freie Bahn
var haltung_nr:= 0          # zählt hoch, wenn sie sichtbar anders steht
var saat_vorrat:= 0.055
# --- Merkposten ---
var tag_bilanz:= 0.0
var letzte_bilanz:= 0.0
var schritt_bilanz:= 0.0
var laub_hoch:= 0.0
var laub_abgefallen:= 0.0  # g, was in der Blüte schon als welkes Laub gefallen ist
var zuwachs:= 0.0           # was dieser Schritt wirklich an Gewebe gebaut hat, g
var bluete_an:= false
var stretch:= 0.0
var reife_uhr:= 0.0         # 0..1,6: läuft nach Tagen, nicht nach Futter
var saat:= 1
var wuchs_sorte:= 1.0
var hoehe_sorte:= 1.0
var ertrag_sorte:= 1.0
# Was dieses eine Korn anders macht, aus GrowGenetik.werk(). 1 = wie der Durchschnitt der Sorte.
var rubisco:= 1.0           # Fotosynthese je Blatt
var atmung:= 1.0            # Zucker, den sie nur zum Leben braucht
var chlorophyll:= 1.0       # wie dunkel das Grün ist und wie gut schwaches Licht genutzt wird
var auxin:= 1.0             # hält die Seitentriebe zurück
var cytokinin:= 1.0         # treibt Knospen aus
var gibberellin:= 1.0       # streckt die Stängel
var lignin:= 1.0            # wie früh ein Trieb verholzt
var anthocyan:= 1.0         # Rot und Lila in Stielen und Blüten
var winkel:= 1.0            # wie weit Seitentriebe abstehen
var blattbreite:= 1.0
var dichte:= 1.0            # wie gedrungen die Blüten sitzen
# Wie gut die Sorte im dichten Bestand ihr Licht nutzt. 1 = die Sorte der Eichstudie.
var bestand_sorte:= 1.0
var _rng:= RandomNumberGenerator.new()
var _sla:= SLA
var _tag_uhr:= 0.0
var _reihe:= PackedInt32Array()
var _orte:= PackedVector3Array()
var _alt:= true
var _lebend:= 1
var _sink:= PackedFloat32Array()
var _sink_summe:= 0.0
# Für die Chemie mitgeschrieben, in g Trockenmasse je Tag: Licht, Nacht, Erhalt, was RuBisCO
# verschwendet, Laub, das fällt, und was abgeschnitten wird. chem_wasser in Litern.
var chem_netto:= 0.0
var chem_nacht:= 0.0
var chem_erhalt:= 0.0
var chem_daneben:= 0.0
var chem_wasser:= 0.0
var chem_fall:= 0.0
var chem_schnitt:= {"blatt": 0.0, "stamm": 0.0, "bluete": 0.0}
var _unruhe:= false
var _haltung_uhr:= 0.0
var _gedreht:= 0.0
var _binde_uhr:= 0.0
var _frei_hoch:= PackedFloat32Array()   # wie hoch der Knoten in seinem Trieb läge, wäre nichts gebogen
var _gebunden_heute:= {}

# Fingerzahl je Knoten, gemessen an White Widow (Hesami u.a. 2023).
static func finger(nr: int) -> int:
	if nr <= 1: return 1
	if nr <= 5: return nr * 2 - 1
	if nr <= 13: return 9
	if nr <= 17: return 7
	if nr <= 20: return 5
	if nr <= 24: return 3
	return 1
# Seitentriebe fangen nicht wieder beim Keimling an: ihr erstes Blatt hat schon Finger.
func finger_an(i: int) -> int: return finger(k_nr[i] + (2 if t_knoten[k_trieb[i]] >= 0 else 0))
static func paarweise(nr: int) -> bool: return nr < 12

static func blatt_soll(nr: int, kraft: float) -> float:
	var f:= maxf(exp( - pow((float(nr) - 12.0) / 8.5, 2.0)), 0.10 if nr > 12 else 0.0)
	return 0.064 * f * clampf(float(nr) / 7.0, 0.085, 1.0) * clampf(kraft, 0.2, 1.6)

func _init(standflaeche:= 0.12, saat_:= 0) -> void:
	flaeche = maxf(standflaeche, 0.02)
	saat = saat_ if saat_ != 0 else randi() % 99999 + 1
	_rng.seed = saat
	_neuer_trieb(-1, _rng.randf() * TAU, 0.0)
	var i:= _neuer_knoten(0, 1.0, 0.8)
	k_blatt[i] = 0.0005
	k_soll[i] = 0.0016
	m_blatt = 0.0005 / SLA
	saettige()

# Alle Speicher voll: so kommt sie aus dem Korn oder von der Mutter.
func saettige() -> void:
	for e in STOFFE: vorrat[e] = float(GrowBoden.BEDARF[e]) * masse() * 1.05

func _neuer_trieb(an: int, az: float, w: float) -> int:
	t_knoten.append(an); t_leben.append(1); t_spitze.append(1); t_winkel.append(w); t_fest.append(0); t_auf.append(1.0); t_kurs.append(az)
	t_azimut.append(az); t_waerme.append(0.0); t_nr.append(0); t_kraft.append(1.0); t_eigen.append(1.0)
	var t:= t_leben.size() - 1
	if an >= 0:
		t_eigen[t] = 1.0 + 0.16 * zufall(t, 1)
		t_winkel[t] = clampf(w * winkel * (1.0 + 0.18 * zufall(t, 2)), 0.1, 1.0)
	return t

# Entwicklungsrauschen: Auch zwei Stecklinge derselben Mutter werden nicht gleich. -1 bis 1, für
# dieselbe Pflanze und dasselbe Stück immer dieselbe Zahl, in der Mitte häufiger als am Rand.
func zufall(nr: int, was: int) -> float:
	var h:= hash(Vector3i(saat, nr, was))
	return (float(h & 0xffff) + float((h >> 16) & 0xffff)) / 65535.0 - 1.0

func _oberster(trieb: int) -> int:
	for i in range(k_trieb.size() - 1, -1, -1): if k_trieb[i] == trieb: return i
	return -1

func _neuer_knoten(trieb: int, kraft: float, eng: float) -> int:
	var vor:= _oberster(trieb)
	if vor < 0: vor = t_knoten[trieb]
	t_nr[trieb] += 1
	var nr: int = t_nr[trieb]
	var seite: bool = t_knoten[trieb] >= 0
	k_trieb.append(trieb); k_nr.append(nr); k_vor.append(vor)
	var ich:= k_trieb.size()
	var l:= clampf(0.05 * eng * hoehe_sorte * gibberellin * (0.85 if seite else 1.0) * (1.0 + 0.22 * zufall(ich, 3)), 0.008, 0.2)
	# In der Blüte wird jedes neue Stück kürzer: Die Knoten rücken zusammen, und aus einzelnen
	# Blüten wird eine geschlossene Cola (Spitzer-Rimon u.a. 2019).
	if bluete_an: l = maxf(l * lerpf(1.0, 0.26 / dichte, smoothstep(0.60, 0.15, stretch)), 0.007)
	k_isoll.append(l); k_intern.append(l * 0.25)
	k_alter.append(0.0); k_blatt.append(0.00002)
	k_soll.append(blatt_soll(nr + (3 if seite else 0), kraft) * (0.7 if seite else 1.0) * (0.45 if bluete_an else 1.0) * (1.0 + 0.20 * zufall(ich, 4)))
	k_n.append(1.0); k_mangel.append(0.0); k_licht.append(0.0)
	k_lichtm.append(k_lichtm[vor] if vor >= 0 else 0.0)
	k_leben.append(1); k_schaden.append(0.0); k_zeichen.append(0)
	k_knospe.append(0.0); k_reife.append(0.0); k_pollen.append(0); _sink.append(0.0)
	k_ri.append(Vector3.UP); k_halt.append(0); k_decke.append(9.0)
	k_eigen.append(_schief(ich))
	k_ri[k_ri.size() - 1] = GrowHaltung.natuerlich(self, k_ri.size() - 1)
	_alt = true
	if gebogen: _unruhe = true
	return k_leben.size() - 1

# Der Stängel knickt an jedem Knoten ein wenig hin und her. Mit viel Lignin steht er gerader.
func _schief(i: int) -> Vector2: return Vector2(zufall(i, 5), zufall(i, 6)) * 0.13 / lignin

func knoten_zahl() -> int: return k_leben.size()
func triebe_lebend() -> int:
	var n:= 0
	for l in t_leben: n += l
	return n
func masse() -> float: return m_blatt + m_stamm + m_wurzel + knospen_masse()
func knospen_masse() -> float:
	var s:= 0.0
	for g in k_knospe: s += g
	return s
func blattflaeche() -> float:
	var s:= 0.0
	for b in k_blatt: s += b
	return s
# Die Fläche, die sie wirklich überdeckt. Eine kleine Pflanze im großen Beet beschattet
# sich trotzdem selbst, sie ist ja nicht dünn über den Quadratmeter verteilt.
# Steht sie frei, trifft Licht auch die Seiten: das zählt wie zusätzliche Fläche.
func krone() -> float:
	var r:= maxf(0.32 * hoehe, 0.9 * ausladung) + 0.09
	return clampf((PI * r * r + 1.2 * r * hoehe) * rundum, 0.01, flaeche)
func lai() -> float: return blattflaeche() / flaeche
func sla_ist() -> float:
	var f:= blattflaeche()
	return f / m_blatt if m_blatt > 0.0005 and f > 0.0 else _sla

# --- Gestalt ------------------------------------------------------------------
# Jeder Knoten sitzt auf dem darunter, deshalb reicht ein Durchgang. Wohin ein Stück zeigt,
# steht in k_ri. Wie es dahin kommt, rechnet GrowHaltung.
func _gestalt() -> void:
	var n:= k_leben.size()
	_orte.resize(n)
	_frei_hoch.resize(n)
	hoehe = 0.0
	ausladung = 0.0
	var weit:= PackedFloat32Array()
	weit.resize(12)
	for i in n:
		var t: int = k_trieb[i]
		var v: int = k_vor[i]
		var o: Vector3 = k_ri[i] * k_intern[i]
		if v >= 0: o += _orte[v]
		if gebogen:
			if k_halt[i] != 0: o.y = minf(o.y, k_decke[i])
			o.y = maxf(o.y, 0.012)
			_frei_hoch[i] = (_frei_hoch[v] if v >= 0 and k_trieb[v] == t else 0.0) + k_intern[i] * GrowHaltung.soll(self, i, true).y
		# An der Zeltwand geht es nicht weiter, der Trieb wächst an ihr entlang.
		if wand.size.x > 0.0:
			o.x = clampf(o.x, wand.position.x, wand.end.x)
			o.z = clampf(o.z, wand.position.y, wand.end.y)
		_orte[i] = o
		if t_leben[t] == 1:
			if o.y > hoehe: hoehe = o.y
			var a:= Vector2(o.x, o.z).length()
			ausladung = maxf(ausladung, a)
			if gebogen and a > 0.01:
				var s:= int((atan2(o.z, o.x) + PI) / TAU * 12.0) % 12
				for k in [-1, 0, 1]: weit[(s + k + 12) % 12] = maxf(weit[(s + k + 12) % 12], a)
	rundum = 1.0
	if gebogen:
		# Ein einzelner Trieb, der zur Seite ragt, macht noch keine breite Pflanze.
		var r0:= maxf(0.32 * hoehe, 0.9 * ausladung) + 0.09
		var q:= 0.0
		for w in weit: q += pow(maxf(0.32 * hoehe, 0.9 * w) + 0.09, 2.0) / 12.0
		rundum = clampf(q / (r0 * r0) * 1.1, 0.2, 1.0)
	var schluessel:= []
	schluessel.resize(n)
	for i in n: schluessel[i] = Vector2( - _orte[i].y, i)
	schluessel.sort()
	_reihe.resize(n)
	for i in n: _reihe[i] = int(schluessel[i].y)
	_alt = false
func _sortiere() -> void: if _alt or _reihe.size() != k_leben.size(): _gestalt()
func knoten_ort(i: int) -> Vector3:
	_sortiere()
	return _orte[i]
func knoten_hoehe(i: int) -> float: return knoten_ort(i).y

func gleichmass() -> float:
	var l:= []
	var m:= 0.0
	for g in k_knospe: if g > 0.01:
		l.append(g)
		m += g
	if l.size() < 3: return 1.0
	m /= l.size()
	var v:= 0.0
	for x in l: v += (x - m) * (x - m)
	return clampf(1.0 - sqrt(v / l.size()) / m, 0.0, 1.0)

# Knospen im Schatten haben weniger Wirkstoff. Gewichtet nach Masse, 0,75 bis 1.
func wirkstoff() -> float:
	var hell:= 1.0
	for l in k_lichtm: hell = maxf(hell, l)
	var s:= 0.0
	var m:= 0.0
	for i in k_knospe.size():
		s += k_knospe[i] * (0.72 + 0.28 * sqrt(clampf(k_lichtm[i] / hell, 0.0, 1.0)))
		m += k_knospe[i]
	return s / m if m > 0.0 else 1.0

# --- Nährstoffe in der Pflanze --------------------------------------------------
# stand: 1 = satt. Neues Gewebe verdünnt, was drin ist. Erst wenn nichts nachkommt,
# sinkt der Stand, und dann dauert es Tage bis man etwas sieht. So wie in echt.
# g: die Masse, wenn man sie gerade schon kennt. Sie zu wiegen heißt, jede Knospe zusammenzuzählen.
func stand(e: String, g:= -1.0) -> float: return clampf(float(vorrat.get(e, 0.0)) / maxf(float(GrowBoden.BEDARF[e]) * (masse() if g < 0.0 else g), 0.0001), 0.0, 1.3)
func bedarf(e: String, g:= -1.0) -> float: return maxf(0.0, float(GrowBoden.BEDARF[e]) * (masse() if g < 0.0 else g) * 1.08 - float(vorrat.get(e, 0.0)))
func nahrung() -> float:
	var f:= 1.0
	var g:= masse()
	for e in STOFFE: f = minf(f, clampf((stand(e, g) - 0.25) / (0.5 if e in ["n", "p", "k"] else 0.4), 0.0, 1.0))
	return f

# --- Der Rechenschritt ------------------------------------------------------------
# u: hell, licht_oben, temp, vpd, co2, wasser 0..1, stress 0..1, kraft 0..1 (Krankheit,
#    Schädlinge), wurzelraum 0..1, bluete_tage, reifetempo, weiblich, max_triebe, max_knoten
func rechne(tage: float, u: Dictionary) -> void:
	if tage <= 0.0: return
	var hell: bool = u.get("hell", true)
	var oben: float = u.get("licht_oben", 0.0) if hell else 0.0
	var temp: float = u.get("temp", 24.0)
	var vpd: float = u.get("vpd", 1.0)
	_sortiere()
	if hell: _sla = lerpf(_sla, SLA * clampf(1.45 - 0.5 * clampf(oben / 800.0, 0.0, 1.4), 0.75, 1.45), clampf(tage / 4.0, 0.0, 1.0))
	var gesamt:= masse()
	var kn:= gesamt - m_blatt - m_stamm - m_wurzel
	var satt:= nahrung()
	# 1. Zucker aus jedem Blatt.
	var fk: float = _f_temp(temp) * clampf(1.0 + 0.49 * log(maxf(float(u.get("co2", 420.0)), 150.0) / 420.0), 0.5, 1.45)
	fk *= clampf(1.0 - maxf(0.0, vpd - 1.6) * 0.35 - maxf(0.0, 0.5 - vpd) * 0.25, 0.25, 1.0)
	fk *= clampf(float(u.get("wasser", 1.0)) * 1.6, 0.0, 1.0) * (1.0 - clampf(float(u.get("stress", 0.0)), 0.0, 1.0) * 0.45)
	fk *= clampf(float(u.get("kraft", 1.0)), 0.0, 1.0) * wuchs_sorte
	# Zu kleiner Topf: Auf wenig Wurzel lässt sich nicht beliebig viel Pflanze stellen.
	fk *= clampf(1.6 - (m_blatt + m_stamm + kn * 0.5) / maxf(m_wurzel, 0.02) / 16.0, 0.25, 1.0)
	# Kann sie den Zucker nicht verbauen, macht sie die Fotosynthese langsamer.
	fk *= clampf(1.6 - reserve / maxf(gesamt * 0.22, 0.1), 0.25, 1.0)
	var zucker:= _blaetter(tage, hell, oben, fk, _f_temp(temp)) * 86400.0 * 1e-6 * G_JE_MOL * BAU_WIRKUNG * lerpf(EICHUNG_FREI, minf(dicht(k_lichtm[_reihe[0]] if _reihe.size() > 0 else 0.0) * bestand_sorte, EICHUNG_FREI), clampf(m_blatt * _sla / flaeche / 2.6, 0.0, 1.0)) * tage
	# 2. Atmung, Tag und Nacht.
	var kosten:= tage * atmung * pow(2.0, (temp - 25.0) / 10.0) * (m_blatt * ERHALT_BLATT + _lebendig(m_stamm) * ERHALT_STAMM + _lebendig(m_wurzel) * ERHALT_WURZEL + kn * ERHALT_KNOSPE)
	schritt_bilanz = zucker - kosten
	if zucker > 0.0:
		chem_netto += zucker
		# Farquhar-Modell: Beim Punkt Gamma* gibt RuBisCO so viel CO2 ab, wie es bindet. Im Blatt
		# sind etwa 70 % vom CO2 der Luft (Bernacchi u.a. 2001).
		var x:= 42.75 * exp(37830.0 * (temp - 25.0) / (298.15 * 8.314 * (temp + 273.15))) / (0.7 * maxf(float(u.get("co2", 420.0)), 150.0))
		chem_daneben += zucker * x / maxf(1.0 - x, 0.2)
	else: chem_nacht -= zucker
	chem_erhalt += kosten
	reserve += schritt_bilanz
	tag_bilanz += schritt_bilanz
	if saat_vorrat > 0.0:
		var aus_korn:= minf(saat_vorrat, tage * 0.016)
		saat_vorrat -= aus_korn
		reserve += aus_korn
	zuwachs = 0.0
	if reserve < 0.0: _hunger()
	# 3. Bauen. Ein Teil bleibt als Stärke für die Nacht liegen.
	var frei:= maxf(reserve - maxf(0.012, gesamt * 0.05), 0.0)
	var bau:= minf(frei, maxf(gesamt * 0.26, 0.02) * tage * satt * clampf((temp - 5.0) / 15.0, 0.0, 1.0))
	if bau > 0.0:
		reserve -= bau
		_verbauen(bau, tage, clampf(float(u.get("wurzelraum", 1.0)), 0.06, 1.0), float(u.get("weiblich", 1.0)) > 0.5)
	# 4. Knoten und Streckung.
	if bluete_an:
		stretch = maxf(0.0, stretch - tage / 21.0)
		reife_uhr = minf(1.6, reife_uhr + tage * float(u.get("reifetempo", 1.0)) / maxf(float(u.get("bluete_tage", 63.0)), 20.0))
	_knoten_bilden(tage, temp, oben, satt, u)
	if gebogen and _unruhe:
		_haltung_uhr += tage
		if _haltung_uhr >= 0.12: _halte(_haltung_uhr)
	_tag_uhr += tage
	if _tag_uhr >= 0.999:
		letzte_bilanz = tag_bilanz / _tag_uhr
		_taeglich(_tag_uhr, u)
		_tag_uhr = 0.0
		tag_bilanz = 0.0

# Aufrichten, bis Ruhe ist. Danach reicht einmal am Tag.
func _halte(tage: float) -> void:
	var grad:= GrowHaltung.bewege(self, tage)
	_haltung_uhr = 0.0
	_unruhe = grad > 0.25
	_gedreht += grad
	if _gedreht > 5.0:
		_gedreht = 0.0
		haltung_nr += 1

# Wie viel vom Licht ein dichter Bestand verwertet, je nach Licht an der Krone.
static func dicht(l: float) -> float: return minf(DICHT_GRUND + DICHT_DUNKEL * exp( - l / DICHT_ABFALL) + DICHT_HELL * l / 1000.0, EICHUNG_FREI)

# Altes Holz lebt kaum noch und kostet fast nichts mehr.
static func _lebendig(g: float) -> float: return g if g < 25.0 else 25.0 * pow(g / 25.0, 0.55)

static func _f_temp(t: float) -> float:
	return GrowBiologie._kurve(t, [[2.0, 0.0], [10.0, 0.35], [15.0, 0.62], [20.0, 0.86], [25.0, 1.0], [30.0, 1.0], [35.0, 0.72], [42.0, 0.0]])

# Licht verteilen, altern und Fotosynthese in einem Durchgang von oben nach unten.
func _blaetter(tage: float, hell: bool, oben: float, fk: float, ft: float) -> float:
	var ueber:= 0.0
	var kr:= krone()
	var summe:= 0.0
	var mit:= clampf(tage / 3.0, 0.0, 1.0)
	var rd0:= RD * atmung * clampf(ft + 0.2, 0.2, 1.0)
	var al:= ALPHA * lerpf(1.0, chlorophyll, 0.35)
	fk *= rubisco
	for i in _reihe:
		var alter: float = k_alter[i] + tage
		k_alter[i] = alter
		if k_intern[i] < k_isoll[i]: k_intern[i] += (k_isoll[i] - k_intern[i]) * minf(1.0, tage * 0.28)
		var l:= oben * exp( - SCHLUCK * ueber / kr) if hell else 0.0
		k_licht[i] = l
		if hell: k_lichtm[i] += (l - k_lichtm[i]) * mit
		if k_schaden[i] > 0.0: k_schaden[i] = maxf(0.0, k_schaden[i] - tage * 0.06)
		var b: float = k_blatt[i]
		if k_leben[i] == 0 or b <= 0.0: continue
		ueber += b
		# Schattenblätter atmen viel weniger, sonst könnten sie dort gar nicht leben.
		var rd:= rd0 * (0.10 + 0.90 * minf(k_lichtm[i] / 350.0, 1.0))
		if not hell:
			summe -= rd * 0.55 * b
			continue
		var am:= AMAX_NEU * fk * (1.0 - 0.8 * k_mangel[i]) * (1.0 - k_schaden[i])
		# Sonnenblätter rüsten auf: wer viel Licht bekommt, kann auch mehr damit anfangen.
		am *= 0.78 + 0.5 * minf(k_lichtm[i] / 1100.0, 1.2)
		# Ein ausgewachsenes Blatt lässt nach. Der gemessene Abfall (Bauerle u.a. 2020)
		# beginnt hier erst nach 14 Tagen Wachstum und hört bei 40 % auf.
		if alter > 15.0: am *= maxf(1.0 - 0.2337 * log(alter - 14.0), 0.40)
		if am > 0.02: summe += (am * (1.0 - exp( - al * l / am)) - rd) * b
		else: summe -= rd * b
	return summe

# In der Blüte räumt sie altes, beschattetes Laub leer und steckt es in die Blüten.
# Die ganz hellen Blätter oben behält sie bis zum Schluss.
func _laub_abbauen(tage: float, hell: float) -> void:
	var sl:= sla_ist()
	var eile:= ALTERN * tage * clampf((reife_uhr - 0.25) / 0.35, 0.0, 1.0)
	var g:= 0.0
	for i in k_blatt.size():
		if k_blatt[i] <= 0.0 or k_alter[i] < 24.0: continue
		var weg: float = k_blatt[i] * clampf(eile * (1.15 - clampf(k_lichtm[i] / hell, 0.0, 1.0)), 0.0, 0.5)
		k_blatt[i] -= weg
		g += weg / sl
		if k_blatt[i] < 0.0004:
			g += k_blatt[i] / sl
			k_blatt[i] = 0.0
			k_leben[i] = 0
			k_zeichen[i] = 0
	m_blatt = maxf(0.0, m_blatt - g)
	reserve += g * RUECK
	laub_abgefallen += g * (1.0 - RUECK)
	chem_fall += g * (1.0 - RUECK)

# Reicht der Zucker nicht, fallen die dunkelsten Blätter. Nie das ganze Laub.
func _hunger() -> void:
	var sl:= sla_ist()
	var rest:= blattflaeche()
	laub_hoch = maxf(laub_hoch, rest)
	var halten:= laub_hoch * 0.22
	for n in range(_reihe.size() - 1, -1, -1):
		if reserve >= 0.0 or rest <= halten: break
		var i: int = _reihe[n]
		if k_blatt[i] <= 0.0: continue
		var weg:= minf(minf(k_blatt[i], rest - halten) / sl, - reserve / 0.6)
		k_blatt[i] -= weg * sl
		rest -= weg * sl
		m_blatt = maxf(0.0, m_blatt - weg)
		reserve += weg * 0.6
		if k_blatt[i] < 0.0003: _blatt_weg(i)
	if reserve < 0.0:
		var da:= m_stamm + m_wurzel
		var weg2:= minf(da * 0.5, - reserve / 0.6)
		m_stamm -= m_stamm * weg2 / da
		m_wurzel -= m_wurzel * weg2 / da
		reserve = 0.0

func _blatt_weg(i: int) -> void:
	if k_blatt[i] > 0.0:
		chem_fall += minf(m_blatt, k_blatt[i] / sla_ist())
		m_blatt = maxf(0.0, m_blatt - k_blatt[i] / sla_ist())
	k_blatt[i] = 0.0
	k_leben[i] = 0
	k_zeichen[i] = 0

func _verbauen(g: float, tage: float, raum: float, weiblich: bool) -> void:
	var a_b:= 0.44
	var a_w:= 0.28
	var a_k:= 0.0
	if bluete_an:
		if stretch > 0.25:
			# Liegende Triebe schicken jetzt lauter neue Spitzen nach oben. Die brauchen erst einmal
			# eigene Blätter: Der Teppich darunter steht bald im Schatten.
			var l:= liegend()
			a_b = lerpf(STRECK_LAUB, 0.46, l); a_w = 0.10; a_k = lerpf(0.30, 0.14, l)
		elif reife_uhr < 0.55:
			a_b = 0.09; a_w = 0.06; a_k = 0.76
		else:
			a_b = 0.02; a_w = 0.04; a_k = 0.89
	# Wurzel und Spross halten sich die Waage. Im vollen Topf ist kein Platz mehr.
	a_w *= clampf(0.2 * (m_blatt + m_stamm) / maxf(m_wurzel, 0.0005), 0.35, 2.4) * raum
	var a_s:= HOLZ * (0.28 if not bluete_an else (0.24 if stretch > 0.25 else (0.09 if reife_uhr < 0.55 else 0.05)))
	var teil:= g / (a_b + a_w + a_k + a_s)
	m_wurzel += teil * a_w
	m_stamm += teil * a_s
	zuwachs = teil * (a_w + a_s + a_b)
	_blatt_fuettern(teil * a_b)
	if a_k > 0.0:
		var kg:= teil * a_k * KNOSPE_WIRKUNG * clampf(pow(ertrag_sorte, 0.6), 0.6, 1.25)
		zuwachs += kg
		if not weiblich: m_stamm += kg * 0.3
		elif _sink_summe > 0.0:
			for i in _sink.size(): if _sink[i] > 0.0: k_knospe[i] += kg * _sink[i] / _sink_summe
		else: reserve += kg

# Neue Masse geht an junge Blätter. Nach 17 Tagen ist ein Blatt ausgewachsen.
func _blatt_fuettern(g: float) -> void:
	var summe:= 0.0
	var n:= k_leben.size()
	var w:= PackedFloat32Array()
	w.resize(n)
	var top:= maxf(k_lichtm[_reihe[0]] if _reihe.size() > 0 else 1.0, 1.0)
	for i in n:
		if k_leben[i] == 0 or k_alter[i] > 17.0: continue
		var platz: float = k_soll[i] - k_blatt[i]
		if platz <= 0.0: continue
		# Was oben im Licht steht, zieht mehr Zucker als ein junges Blatt im Schatten. Ein kleines Blatt
		# ist schneller satt: Sonst bekämen die großen am Haupttrieb alles, und die Zweige blieben kahl.
		w[i] = platz / k_soll[i] * pow(k_soll[i], 0.55) * (1.0 - k_alter[i] / 17.5) * t_kraft[k_trieb[i]] * (0.12 + pow(clampf(k_lichtm[i] / top, 0.0, 1.0), 2.0))
		summe += w[i]
	var platz_g:= summe / _sla
	var zu:= minf(g, platz_g)
	if zu > 0.0:
		for i in n: if w[i] > 0.0: k_blatt[i] = minf(k_soll[i], k_blatt[i] + zu * _sla * w[i] / summe)
	m_blatt += zu
	reserve += g - zu
	zuwachs -= g - zu

func _knoten_bilden(tage: float, temp: float, oben: float, satt: float, u: Dictionary) -> void:
	if bluete_an and reife_uhr > 0.42: return
	var rel:= maxf(letzte_bilanz, tag_bilanz / maxf(_tag_uhr + tage, 0.2)) / maxf(masse(), 0.05)
	# Im Stretch kommen die Knoten auch bei großen Pflanzen im Zweitagestakt: Strecken kostet wenig Zucker.
	var ok:= clampf(rel / (0.05 if not bluete_an else 0.022), 0.0, 1.0) * clampf(satt * 1.4, 0.0, 1.0)
	# Gezählt werden Knoten mit Blatt: Fallen unten welche ab, darf oben Neues kommen.
	# Sonst bliebe eine alte Mutterpflanze irgendwann einfach stehen.
	# Liegende Triebe haben viel mehr Spitzen. Die strecken sich in der Blüte alle noch einmal.
	var liegt:= liegend()
	if ok <= 0.01 or _lebend >= int(float(u.get("max_knoten", 120)) * lerpf(1.35 if bluete_an else 1.0, 3.4 if bluete_an else (2.2 if netz_h > 0.0 else 1.5), liegt)) or k_leben.size() > 1100: return
	var licht:= oben if oben > 0.0 else (k_lichtm[_reihe[0]] if _reihe.size() > 0 else 0.0)
	var eng:= clampf(1.55 - clampf(licht / 700.0, 0.0, 1.0) * 0.75, 0.55, 1.9) * (1.0 + stretch * 0.55 * gibberellin)
	for t in t_leben.size():
		if t_leben[t] == 0 or t_spitze[t] == 0 or t_nr[t] >= int((28.0 if t_knoten[t] < 0 else lerpf(28.0, 16.0, t_auf[t])) * (1.0 + minf(flaeche, 2.0) * 0.45) + (0.0 if bluete_an else maxf(0.0, k_alter[0] - 60.0) * 0.12)): continue
		t_waerme[t] += maxf(temp - 6.0, 0.0) * tage * ok * clampf(t_kraft[t], 0.15, 1.2) * t_eigen[t]
		if t_waerme[t] >= KNOTEN_WAERME:
			t_waerme[t] -= KNOTEN_WAERME
			_neuer_knoten(t, t_kraft[t], eng)

# --- Einmal am Tag -------------------------------------------------------------------
func _taeglich(tage: float, u: Dictionary) -> void:
	laub_hoch = maxf(laub_hoch, blattflaeche())
	if gebogen and not _unruhe: _halte(tage)
	_gestalt()
	if gebogen or netz_h > 0.0 or lst_dauer: _pflege_form(tage)
	var hell:= 1.0
	for l in k_lichtm: hell = maxf(hell, l)
	# Triebkraft: Licht an der Spitze, und die Hauptspitze hält die anderen klein.
	for t in t_leben.size():
		if t_leben[t] == 0: continue
		var ob:= _oberster(t)
		var l: float = clampf(k_lichtm[ob] / hell, 0.0, 1.0) if ob >= 0 else 0.5
		var herr:= 1.0
		if t_knoten[t] >= 0 and t_spitze[0] == 1: herr = 1.0 - clampf(0.28 * auxin, 0.0, 0.6) * _unter_haupt(t)
		# Solange die Spitze liegt oder hängt, streckt sie sich weniger (Wareing & Nasr 1961).
		if gebogen and ob >= 0: herr *= 1.0 - 0.35 * clampf((0.35 - k_ri[ob].y) / 0.35, 0.0, 1.0)
		t_kraft[t] = lerpf(t_kraft[t], (0.25 + 0.8 * sqrt(l)) * herr, clampf(tage * 0.4, 0.0, 1.0))
	_zeichen_setzen(tage)
	if bluete_an and reife_uhr > 0.25: _laub_abbauen(tage, hell)
	_knospen_ordnen(hell, float(u.get("weiblich", 1.0)) > 0.5)
	_seitentriebe(tage, u)

# Wie sehr der Haupttrieb über diesem hier steht. Bei Zweigen zweiter Ordnung zählt ihr Ast.
func _unter_haupt(t: int) -> float:
	if not gebogen: return 1.0
	while t_knoten[t] >= 0 and k_trieb[t_knoten[t]] != 0: t = k_trieb[t_knoten[t]]
	return t_auf[t]

func _pflege_form(tage: float) -> void:
	# Führung: Wer steht noch über wem?
	var spitzen:= PackedInt32Array()
	spitzen.resize(t_leben.size())
	spitzen.fill(-1)
	for i in k_trieb.size(): spitzen[k_trieb[i]] = i
	for t in range(1, t_leben.size()):
		var an: int = t_knoten[t]
		var m: int = k_trieb[an]
		var soll:= GrowHaltung.ueberragt(self, an, spitzen[m], _frei_hoch[spitzen[m]] - _frei_hoch[an] if gebogen else 0.0)
		t_auf[t] = lerpf(t_auf[t], soll, clampf(tage * 0.5, 0.0, 1.0))
	if gebogen:
		_unruhe = true
		GrowHaltung.weiche_aus(self, spitzen, tage)
	# Handarbeit, solange sie noch in die Höhe geht.
	if bluete_an and stretch < 0.3: return
	if netz_h > 0.0:
		# Etwa eine Woche nach dem Umstellen lässt man sie durch das Netz nach oben wachsen.
		# Hat das Netz dann noch Löcher, wird eine Woche länger geflochten.
		if netz_flechten and (not bluete_an or stretch > 0.65 or netz_voll() < 0.6): GrowHaltung.flechte(self)
	elif lst_dauer:
		_binde_uhr += tage
		if _binde_uhr >= 2.9 and t_nr[0] >= 7:
			_binde_uhr = 0.0
			GrowHaltung.binde(self, 0.8)

func _knospen_ordnen(hell: float, weiblich: bool) -> void:
	_sink_summe = 0.0
	if not bluete_an: return
	for i in k_leben.size():
		_sink[i] = 0.0
		var t: int = k_trieb[i]
		if t_leben[t] == 0 or (k_nr[i] < 3 and t_knoten[t] < 0): continue
		var l:= clampf(k_lichtm[i] / hell, 0.0, 1.0)
		if k_knospe[i] <= 0.0 and l < 0.03: continue
		k_reife[i] = clampf(reife_uhr - 0.07 * (1.0 - l), 0.0, 1.6)
		if not weiblich:
			if reife_uhr > 0.08: k_pollen[i] = 1
			continue
		# Die Spitze eines Triebes wird zur dicken Blüte.
		var spitze: int = t_nr[t] - k_nr[i]
		_sink[i] = pow(maxf(l, 0.02), 0.9) * (4.5 if spitze <= 1 else (2.6 if spitze <= 3 else 1.0)) * t_kraft[t]
		_sink_summe += _sink[i]
		if k_knospe[i] <= 0.0: k_knospe[i] = 0.0002

func _seitentriebe(tage: float, u: Dictionary) -> void:
	var platz: int = int(float(u.get("max_triebe", 14)) * clampf(sqrt(cytokinin / auxin), 0.7, 1.4) * lerpf(1.0, 3.0 if netz_h > 0.0 else 2.0, liegend())) - triebe_lebend()
	if k_leben.size() < 4 or platz <= 0 or reserve <= 0.0 or (bluete_an and stretch < 0.5): return
	var belegt:= {}
	for k in t_knoten: belegt[k] = true
	for n in _reihe:
		if belegt.has(n) or k_alter[n] < 6.0 or (k_nr[n] < 2 and t_knoten[k_trieb[n]] < 0): continue
		var t: int = k_trieb[n]
		if t_leben[t] == 0: continue
		# Auxin aus der Spitze hält die Knospen darunter zurück. Ist sie weg, gehen sie los.
		var steht:= 1.0
		if gebogen:
			var sp:= _oberster(t)
			steht = GrowHaltung.ueberragt(self, n, sp, _frei_hoch[sp] - _frei_hoch[n])
		var druck:= exp( - float(t_nr[t] - k_nr[n]) * 0.28 / auxin) * (1.0 - 0.65 * t_winkel[t]) * steht if t_spitze[t] == 1 else 0.0
		var licht:= clampf(k_lichtm[n] / 160.0, 0.0, 1.0)
		if _rng.randf() > tage * 0.6 * cytokinin * licht * (1.0 - druck) * (1.0 if t_knoten[t] < 0 else lerpf(1.0, 0.25, steht)): continue
		# Seitentriebe stehen in der Achsel des Blattes, also in dessen Richtung.
		var az:= t_azimut[t] + float(k_nr[n]) * (PI * 0.5 if paarweise(k_nr[n]) else 2.399) + (PI if _rng.randf() < 0.5 else 0.0)
		var neu:= _neuer_trieb(n, az, 0.6 + 0.2 * minf(flaeche, 1.0))
		t_kraft[neu] = clampf(t_kraft[t] * (0.55 + 0.45 * licht), 0.2, 1.2)
		if gebogen:
			t_auf[neu] = steht
			GrowHaltung._neue_seite(self, neu, Vector3.ZERO)
		_neuer_knoten(neu, t_kraft[neu], 0.9)
		platz -= 1
		if platz <= 0: return

# Welches Blatt welches Mangelbild zeigt.
# Beweglich im Saft (N, P, K, Mg): die alten Blätter unten geben ab.
# Unbeweglich (Ca, Fe, S): die jungen oben leiden zuerst.
func _zeichen_setzen(tage: float) -> void:
	var lebend:= PackedInt32Array()
	for i in _reihe: if k_leben[i] == 1: lebend.append(i)
	var n:= lebend.size()
	_lebend = n
	var fehlt:= []
	var g:= masse()
	for e in STOFFE: fehlt.append(1.0 - clampf(stand(e, g), 0.0, 1.0))
	# Zum Schluss der Blüte räumt sie die alten Blätter von selbst leer.
	fehlt[0] = clampf(fehlt[0] + maxf(0.0, reife_uhr - 0.72) * 0.9, 0.0, 1.0)
	for p in n:
		var i: int = lebend[p]
		var tief:= float(p) / maxf(n - 1, 1)
		var arg:= 0.0
		var id:= 0
		for s in 7:
			var m: float = fehlt[s] * 1.7 - (1.0 - tief if BEWEGLICH[s] else tief) - 0.08
			if s == 0: k_n[i] = clampf(1.0 - maxf(m, 0.0), 0.05, 1.0)
			if m > arg:
				arg = m
				id = ZEICHEN_NR[s]
		k_mangel[i] = lerpf(k_mangel[i], clampf(arg, 0.0, 1.0), clampf(tage * 0.35, 0.0, 1.0))
		if k_mangel[i] > 0.1 and id > 0: k_zeichen[i] = id
		elif k_schaden[i] < 0.08 or k_zeichen[i] < 8: k_zeichen[i] = 0
		# Was leer oder dauernd dunkel ist, fällt.
		if (id == 1 and k_mangel[i] > 0.8) or (k_alter[i] > 24.0 and k_lichtm[i] < 14.0) or (k_alter[i] > 80.0 and not bluete_an):
			var weg: float = k_blatt[i] * minf(1.0, tage * 0.2)
			chem_fall += minf(m_blatt, weg / sla_ist())
			m_blatt = maxf(0.0, m_blatt - weg / sla_ist())
			k_blatt[i] -= weg
			if k_blatt[i] < 0.0004: _blatt_weg(i)

# --- Blüte ---------------------------------------------------------------------------
func bluete_beginnen() -> void:
	if bluete_an: return
	bluete_an = true
	stretch = 1.0
	reife_uhr = 0.0
	# Der Stretch: junge Stücke werden noch einmal deutlich länger.
	for i in k_isoll.size(): if k_alter[i] < 16.0: k_isoll[i] = minf(k_isoll[i] * 1.3, 0.2)

# Zu lange wieder hell: sie geht zurück ins Wachstum.
func bluete_beenden() -> void:
	bluete_an = false
	stretch = 0.0
	reife_uhr = 0.0
	_sink_summe = 0.0

# --- Handarbeit ------------------------------------------------------------------------
func toppe(trieb:= 0) -> bool:
	if trieb < 0 or trieb >= t_leben.size() or t_leben[trieb] == 0 or t_spitze[trieb] == 0 or t_nr[trieb] < 4: return false
	t_spitze[trieb] = 0
	var ob:= _oberster(trieb)
	_blatt_weg(ob)
	k_knospe[ob] = 0.0
	k_intern[ob] = 0.002
	k_isoll[ob] = 0.002
	_alt = true
	return true

# Einen Trieb wegnehmen, mit allem, was daran hängt.
func schneide_trieb(trieb: int) -> float:
	if trieb <= 0 or trieb >= t_leben.size() or t_leben[trieb] == 0: return 0.0
	var vorher:= m_blatt + knospen_masse()
	var lose:= [chem_fall, m_blatt, knospen_masse()]
	var ab:= {trieb: true}
	for t in range(trieb + 1, t_leben.size()): if ab.has(k_trieb[t_knoten[t]]): ab[t] = true
	var holz:= 0
	for i in k_leben.size():
		if not ab.has(k_trieb[i]): continue
		_blatt_weg(i)
		k_knospe[i] = 0.0
		k_pollen[i] = 0
		_sink[i] = 0.0
		holz += 1
	for t in ab: t_leben[t] = 0
	_sink_summe = 0.0
	for x in _sink: _sink_summe += x
	var sw:= m_stamm * 0.6 * holz / maxf(k_leben.size(), 1)
	m_stamm -= sw
	chem_fall = lose[0]
	chem_schnitt.blatt += lose[1] - m_blatt
	chem_schnitt.bluete += lose[2] - knospen_masse()
	chem_schnitt.stamm += sw
	_alt = true
	_nimm_vorrat(vorher + sw - m_blatt - knospen_masse())
	return vorher + sw - m_blatt - knospen_masse()

# Was abgeschnitten wird, nimmt seine Nährstoffe mit.
func _nimm_vorrat(g: float) -> void:
	var f:= clampf(1.0 - g / maxf(masse() + g, 0.001), 0.0, 1.0)
	for e in vorrat: vorrat[e] = float(vorrat[e]) * f

func entlaube_knoten(i: int) -> bool:
	if i < 0 or i >= k_leben.size() or k_leben[i] == 0 or k_blatt[i] <= 0.0: return false
	var g: float = k_blatt[i] / sla_ist()
	var fall:= chem_fall
	_blatt_weg(i)
	chem_fall = fall
	chem_schnitt.blatt += g
	_nimm_vorrat(g)
	return true

# Große Blätter abnehmen, die im Schatten hängen und anderen Licht wegnehmen.
func entlaube(anteil: float) -> int:
	var l:= []
	for i in k_leben.size(): if k_leben[i] == 1 and k_blatt[i] > 0.001: l.append(Vector2( - k_blatt[i] / maxf(k_lichtm[i], 20.0), i))
	l.sort()
	var zahl:= int(round(l.size() * clampf(anteil, 0.0, 1.0)))
	for n in zahl: entlaube_knoten(int(l[n].y))
	return zahl

# Einen Trieb herunterbinden. winkel: 0 = wieder frei lassen, 1 = ganz flach.
func biege(trieb: int, winkel: float) -> bool:
	if trieb < 0 or trieb >= t_leben.size() or t_leben[trieb] == 0: return false
	_sortiere()
	if winkel <= 0.0:
		GrowHaltung.loese(self, trieb)
		return true
	var az: float = t_azimut[trieb]
	return GrowHaltung.lege(self, trieb, Vector3(cos(az), 0, sin(az)), (1.0 - clampf(winkel, 0.0, 1.0)) * PI * 0.5, GrowHaltung.SCHNUR, 0.0)
# Alle herunterbinden, bis sie auf einer Höhe enden (LST). Gibt die Zahl der Schnüre zurück.
func binde(flach:= 0.8) -> int: return GrowHaltung.binde(self, flach)
# Scrog: waagerechtes Netz in dieser Höhe über der Erde. Geflochten wird von da an täglich.
func spanne_netz(hoch:= 0.25, masche:= 0.08, kante:= 0.0) -> void: GrowHaltung.spanne(self, hoch, masche, kante)
# Höhe oder Weite ändern, während schon Triebe darin hängen.
func stelle_netz(hoch: float, masche: float) -> void:
	netz_h = maxf(hoch, 0.08)
	netz_masche = clampf(masche, 0.03, 0.25)
	for i in k_halt.size(): if k_halt[i] == GrowHaltung.NETZ: k_decke[i] = netz_h
	haltung_nr += 1
	_alt = true
func netz_ab() -> void: GrowHaltung.nimm_ab(self)
func netz_voll() -> float: return GrowHaltung.voll(self)
# Einmal von Hand einflechten. Gibt zurück, wie viele Triebe es waren.
func flechte() -> int: return GrowHaltung.flechte(self)
# Ob sich noch etwas formen lässt. Nach dem Stretch ist das Holz fest und alles sitzt voller Blüten.
func formbar() -> bool: return not bluete_an or stretch > 0.3
# Wie viel vom Holz liegt, statt zu stehen. Liegende Triebe treiben an jedem Knoten aus.
func liegend() -> float:
	if not gebogen: return 0.0
	var n:= 0
	var alle:= 0
	for i in k_halt.size():
		if t_leben[k_trieb[i]] == 0: continue
		alle += 1
		if k_halt[i] == 1 or k_halt[i] == 2: n += 1
	return clampf(float(n) / maxf(alle * 0.3, 1.0), 0.0, 1.0)

# Knospen ernten, je Trieb: Trockenmasse, Reife, Licht.
func ernte(nur_trieb:= -1) -> Array:
	var aus_:= []
	for t in t_leben.size():
		if t_leben[t] == 0 or (nur_trieb >= 0 and t != nur_trieb): continue
		var g:= 0.0
		var r:= 0.0
		var l:= 0.0
		for i in k_knospe.size():
			if k_trieb[i] != t: continue
			g += k_knospe[i]
			r += k_reife[i] * k_knospe[i]
			l += k_lichtm[i] * k_knospe[i]
			k_knospe[i] = 0.0
		if g > 0.001: aus_.append({"trocken": g, "reife": r / g, "licht": l / g, "trieb": t})
	return aus_

func schaden(art: String, staerke: float, oben:= true) -> void:
	_sortiere()
	var z:= ZEICHEN.find(art)
	var offen:= maxi(1, int(round(k_leben.size() * 0.35)))
	for p in _reihe.size():
		var i: int = _reihe[p if oben else _reihe.size() - 1 - p]
		if k_leben[i] == 0: continue
		k_schaden[i] = clampf(k_schaden[i] + staerke, 0.0, 1.0)
		if k_schaden[i] > 0.08 and k_mangel[i] < 0.1 and z > 0: k_zeichen[i] = z
		offen -= 1
		if offen <= 0: return

# --- Speichern ----------------------------------------------------------------------------
const GANZ:= ["t_knoten", "t_nr", "k_trieb", "k_nr", "k_vor", "k_zeichen"]
const BYTE:= ["t_leben", "t_spitze", "t_fest", "k_leben", "k_pollen", "k_halt"]
const KOMMA:= ["t_auf", "t_kurs", "k_decke", "t_winkel", "t_azimut", "t_waerme", "t_kraft", "k_intern", "k_isoll", "k_alter", "k_blatt", "k_soll", "k_n", "k_mangel", "k_licht", "k_lichtm", "k_schaden", "k_knospe", "k_reife", "_sink", "t_eigen"]
const ZAHLEN:= ["laub_abgefallen", "_sla", "_tag_uhr", "_sink_summe", "m_wurzel", "m_stamm", "m_blatt", "reserve", "flaeche", "hoehe", "ausladung", "saat_vorrat", "bluete_an", "stretch", "reife_uhr", "laub_hoch", "letzte_bilanz", "tag_bilanz", "saat", "wuchs_sorte", "hoehe_sorte", "ertrag_sorte", "bestand_sorte", "rundum", "gebogen", "lst_dauer", "netz_h", "netz_masche", "netz_kante", "netz_guete", "netz_flechten", "_binde_uhr", "haltung_nr", "rubisco", "atmung", "chlorophyll", "auxin", "cytokinin", "gibberellin", "lignin", "anthocyan", "winkel", "blattbreite", "dichte"]

func speichern() -> Dictionary:
	var d:= {"vorrat": vorrat.duplicate(), "rng": str(_rng.state)}
	for f in GANZ + BYTE + KOMMA: d[f] = Array(get(f))
	for f in ZAHLEN: d[f] = get(f)
	var ri:= []
	for v in k_ri: ri.append_array([snappedf(v.x, 0.0001), snappedf(v.y, 0.0001), snappedf(v.z, 0.0001)])
	d["k_ri"] = ri
	return d

static func aus(d: Dictionary) -> GrowAufbau:
	var a:= GrowAufbau.new(float(d.get("flaeche", 0.12)), int(d.get("saat", 1)))
	var nt: int = d.get("t_knoten", []).size()
	var nk: int = d.get("k_trieb", []).size()
	for f in GANZ: a.set(f, PackedInt32Array(d.get(f, [])))
	for f in BYTE: a.set(f, PackedByteArray(d.get(f, [])))
	for f in KOMMA: a.set(f, PackedFloat32Array(d.get(f, [])))
	for f in ZAHLEN: if d.has(f): a.set(f, d[f])
	# Stände aus 3.0 kennen manche Felder noch nicht.
	a.t_fest.resize(nt)
	a.k_mangel.resize(nk)
	a._sink.resize(nk)
	a.k_eigen = PackedVector2Array()
	for i in nk: a.k_eigen.append(a._schief(i))
	if a.t_eigen.size() != nt:
		a.t_eigen.resize(nt)
		a.t_eigen.fill(1.0)
	if not d.has("k_lichtm"): a.k_lichtm = a.k_licht.duplicate()
	if not d.has("k_isoll"): a.k_isoll = a.k_intern.duplicate()
	if not d.has("k_vor"):
		var letzter:= {}
		for i in nk:
			var t: int = a.k_trieb[i]
			a.k_vor.append(letzter.get(t, a.t_knoten[t]))
			letzter[t] = i
	if not d.has("reife_uhr") and a.bluete_an: for r in a.k_reife: a.reife_uhr = maxf(a.reife_uhr, r)
	a.vorrat = d.vorrat.duplicate() if d.get("vorrat") is Dictionary else {}
	if a.vorrat.is_empty(): a.saettige()
	if d.has("rng"): a._rng.state = int(d.rng)
	a._richtungen(d.get("k_ri", []))
	a._alt = true
	return a

# Stände vor 4.6 kennen nur einen Winkel je Trieb. Daraus werden die Richtungen gebaut.
func _richtungen(l: Array) -> void:
	var nk:= k_trieb.size()
	k_halt.resize(nk)
	if k_decke.size() != nk:
		k_decke.resize(nk)
		k_decke.fill(9.0)
	if t_auf.size() != t_leben.size():
		t_auf.resize(t_leben.size())
		t_auf.fill(1.0)
	if t_kurs.size() != t_leben.size(): t_kurs = t_azimut.duplicate()
	k_ri.resize(nk)
	if l.size() == nk * 3:
		for i in nk: k_ri[i] = Vector3(l[i * 3], l[i * 3 + 1], l[i * 3 + 2]).normalized()
		_unruhe = gebogen
		return
	for i in nk:
		var t: int = k_trieb[i]
		k_ri[i] = GrowHaltung.soll(self, i)
		if t_fest[t] == 0: continue
		var w: float = t_winkel[t] * PI * 0.45 * (0.55 if k_nr[i] >= t_nr[t] - 1 else 1.0)
		k_ri[i] = Vector3(cos(t_azimut[t]) * sin(w), cos(w), sin(t_azimut[t]) * sin(w))
		if k_nr[i] < t_nr[t] - 1: k_halt[i] = 1
		gebogen = true
	if gebogen:
		t_winkel[0] = 0.0
		for t in range(1, t_winkel.size()): if t_fest[t] == 1: t_winkel[t] = 0.7
		_unruhe = true
