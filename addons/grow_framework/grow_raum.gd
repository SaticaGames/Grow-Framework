class_name GrowRaum
extends Node3D

enum Licht{LAMPE, SONNE}
signal hitze(grad: float, stufe: int)
signal feucht(prozent: float, stufe: int)
signal licht_geschaltet(an: bool)
# Der Name, den der Spieler liest. Leer: der Name des Knotens.
@export var titel:= ""
@export var groesse:= Vector3(1.2, 2.0, 1.2)
@export var licht:= Licht.LAMPE
@export_group("Lampe")
@export var lampe: GrowLampe
@export var lampen_zahl:= 1
@export var lampen_abstand:= 45.0:
    set(v): lampen_abstand = clampf(v, 5.0, 200.0)
@export_range(0.1, 1.0) var dimmer:= 1.0:
    set(v): dimmer = clampf(v, 0.1, 1.0)
@export var uhr: GrowSchaltuhr
@export_range(0, 24, 0.5) var lichtstunden:= 18.0:
    set(v):
        var n:= clampf(v, 0.0, 24.0)
        lichtstunden = n
        if uhr: uhr.stelle(licht_ab, n)
    get: return uhr.stunden() if uhr else lichtstunden
@export_range(0, 23.5, 0.5) var licht_ab:= 6.0:
    set(v):
        var h:= lichtstunden
        var a:= fposmod(v, 24.0)
        licht_ab = a
        if uhr: uhr.stelle(a, h)
    get: return maxf(uhr.beginn(), 0.0) if uhr and uhr.beginn() >= 0 else licht_ab
@export_group("Sonne")
@export var sonnenstunden:= 15.0
@export var sonne_max:= 1300.0
@export var bewoelkt:= 0.0
@export_group("Technik")
@export_range(0, 3) var abluft:= 2
@export_range(0, 3) var ventilator:= 1
@export_range(0, 3) var entfeuchter:= 0
@export var zu:= true
@export var strom:= true
@export_range(0, 3) var befeuchter:= 0
@export var co2:= false
@export var netz:= false
@export var tank: GrowTank
# Draußen oder im Gewächshaus: Dann kommen Licht, Wärme, Regen und Wind aus dem Wetter
# und nicht aus der Lampe. Tageslänge macht dann der Kalender.
@export var wetter: GrowWetter
@export var tropfer:= false
@export var lichtleck:= 0.0
# Gelbtafeln hängen im Raum und fangen fliegende Schädlinge. Sie bekämpfen nichts,
# aber man sieht Trauermücken und Thripse damit, bevor es zu spät ist.
@export var leimtafeln: = false
@export var raumlicht:= 0.0
@export_group("Umgebung")
@export var aussen_temp:= 20.0
@export var aussen_feuchte:= 53.0
var temp:= 21.0
var feuchte:= 55.0
var kwh:= 0.0
var verlauf: Array = []
var _h:= 0
var _f:= 0
var _an:= false

func _init() -> void : add_to_group("grow_raeume")
func _enter_tree() -> void :
    if uhr == null: uhr = GrowSchaltuhr.neu(licht_ab, lichtstunden)
    if not has_node("/root/GrowZeit"): push_error("Grow Framework: Plugin nicht eingeschaltet. Projekteinstellungen, Plugins, Grow Framework anhaken.")
    _an = licht_an()
var _zeit: Node
func _uhr() -> Node:
    if _zeit == null or not is_instance_valid(_zeit): _zeit = get_node_or_null("/root/GrowZeit")
    return _zeit
func _stunde() -> float:
    var u: = _uhr()
    return u.stunde() if u != null else 12.0

func anzeige() -> String: return titel if titel != "" else (String(name) if name != "" else "Raum")
# Zelt oder Halle: Danach richten sich die Texte im Pult.
func ist_zelt() -> bool: return groesse.x * groesse.z < 6.0
# Was gerade für Wärme (Spalte 1) und Feuchte (Spalte 2) gut ist.
func gut_bereich(spalte: int) -> Array: return [20.0, 27.5] if spalte == 1 else ([40.0, 58.0] if in_bluete() else [50.0, 72.0])

func pflanzen() -> Array: return find_children("*", "GrowPflanze", true, false)

# Wie lange es schon ununterbrochen dunkel ist, in Stunden. Daran merkt die Pflanze,
# dass der Strom weg ist.
var dunkel_seit: = 0.0

func tageslaenge() -> float:
    if wetter: return wetter.lichtstunden()
    if licht != Licht.LAMPE: return sonnenstunden
    # Ohne Strom oder ohne Lampe ist es dunkel, egal was die Schaltuhr sagt.
    if lampe == null or not strom: return 0.0
    return 24.0 - uhr.nacht()

func leck() -> float: return clampf(lichtleck + (0.0 if zu else raumlicht), 0.0, 1.5)

func co2_ppm() -> float:
    if wetter or licht == Licht.SONNE: return 420.0
    if co2 and strom and licht_an() and zu: return lerpf(1200.0, 550.0, _luft())
    return 420.0 if _luft() > 0.0 or not zu else 360.0

func vpd() -> float:
    var t:= kronen_temp()
    var blatt:= t - (1.6 if licht_an() else 0.4)
    return maxf(0.0, _svp(blatt) - _svp(t) * clampf(feuchte + (kronen_temp() - temp) * -2.0, 5.0, 100.0) / 100.0)
static func _svp(t: float) -> float: return 0.6108 * exp(17.27 * t / (t + 237.3))

# Welcher VPD gerade passt. Gilt für den ganzen Raum und wird einmal je Rechenschritt
# gemerkt, sonst sucht jede Pflanze alle anderen ab (in einer Halle unbezahlbar).
var _soll: Array = [0.7, 1.25]
var _soll_alt: = -1.0
func vpd_soll() -> Array:
    var jetzt: float = _uhr().minute if is_inside_tree() and _uhr() != null else 0.0
    if is_equal_approx(_soll_alt, jetzt): return _soll
    _soll_alt = jetzt
    var bl:= 0.0
    var gr:= 0.0
    for p in pflanzen(): if p.lebt():
        bl = maxf(bl, p.bluete)
        gr = maxf(gr, p.wuchs)
    _soll = [0.4, 0.9] if gr < 0.12 and bl <= 0.0 else ([0.7, 1.25] if bl < 0.05 else [0.95, 1.55])
    return _soll
func dimm() -> float: return dimmer if lampe and lampe.dimmbar else 1.0
# Lampen hängen in einem Raster über dem Raum, nicht alle in einer Reihe nebeneinander.
# In einem Zelt ist das eine Lampe, in einer Halle sind es viele Reihen.
# Eigene Plätze statt Raster: eine Liste von Vector2, etwa wenn Lampen genau über Tischen hängen.
var lampen_plaetze: Array = []:
    set(v):
        lampen_plaetze = v
        if not v.is_empty(): lampen_zahl = v.size()

func lampen_orte() -> Array:
    if not lampen_plaetze.is_empty() and lampen_plaetze.size() == lampen_zahl: return lampen_plaetze
    var n: = maxi(1, lampen_zahl)
    var sx: = maxf(groesse.x, 0.3)
    var sz: = maxf(groesse.z, 0.3)
    var spalten: = mini(maxi(1, int(round(sqrt(float(n) * sx / sz)))), n)
    var reihen: = int(ceil(float(n) / float(spalten)))
    var l: = []
    for i in n:
        var r: = i / spalten
        var c: = i % spalten
        var breit: = spalten if (r < reihen - 1 or n % spalten == 0) else n % spalten
        l.append(Vector2(((c + 0.5) / breit - 0.5) * sx, ((r + 0.5) / reihen - 0.5) * sz))
    return l

func lampen_x() -> Array:
    var l: = []
    for v in lampen_orte(): l.append(v.x)
    return l

func licht_an() -> bool:
    var h:= _stunde()
    if wetter: return wetter.ppfd(h) > 1.0 or (lampe != null and strom and uhr != null and uhr.ist_an(h))
    if licht == Licht.SONNE: return sonnenstunden > 0.0 and absf(h - 13.0) < sonnenstunden / 2.0
    return lampe != null and strom and uhr != null and uhr.ist_an(h)


# Das Lichtfeld wird einmal als Raster gerechnet und dann nur noch abgelesen.
# In einer Halle mit 120 Lampen spart das je Pflanze und Schritt 120 Rechnungen.
const FELD: = 17
var _feld: PackedFloat32Array = PackedFloat32Array()
var _feld_k: = ""

func _feld_schluessel() -> String:
    return str(lampen_plaetze.hash()) + str(lampe.masse if lampe else 0) + "|%d|%.1f|%.2f|%s|%.2f|%.2f|%d|%.0f|%.2f" % [lampen_zahl, lampen_abstand, dimm(), "%s/%.1f/%.2f" % [lampe.get_instance_id(), lampe.ppf, lampe.breite] if lampe else "-", groesse.x, groesse.z, 1 if zu else 0, sonne_max, bewoelkt]

func _baue_feld() -> void:
    var k: = _feld_schluessel()
    if k == _feld_k and _feld.size() == FELD * FELD: return
    _feld_k = k
    _feld.resize(FELD * FELD)
    for i in FELD:
        for j in FELD:
            _feld[i * FELD + j] = _ppfd_genau((float(i) / (FELD - 1) - 0.5) * groesse.x, (float(j) / (FELD - 1) - 0.5) * groesse.z)

# Abgelesen aus dem Raster, mit linearer Zwischenrechnung.
func ppfd(x:= 0.0, z:= 0.0) -> float:
    if wetter or licht != Licht.LAMPE: return _ppfd_genau(x, z)
    if lampe == null: return 0.0
    if lampen_zahl <= 4 and lampe.masse == Vector2.ZERO: return _ppfd_genau(x, z)
    _baue_feld()
    var fx: = clampf((x / maxf(groesse.x, 0.01) + 0.5) * (FELD - 1), 0.0, FELD - 1.001)
    var fz: = clampf((z / maxf(groesse.z, 0.01) + 0.5) * (FELD - 1), 0.0, FELD - 1.001)
    var i: = int(fx)
    var j: = int(fz)
    var ax: = fx - i
    var az: = fz - j
    var a: float = _feld[i * FELD + j]
    var b: float = _feld[(i + 1) * FELD + j]
    var c: float = _feld[i * FELD + j + 1]
    var e: float = _feld[(i + 1) * FELD + j + 1]
    return lerpf(lerpf(a, b, ax), lerpf(c, e, ax), az)

func _ppfd_genau(x:= 0.0, z:= 0.0) -> float:
    if wetter:
        var s: float = wetter.ppfd(_stunde())
        # Im Gewächshaus kann zusätzlich eine Lampe hängen.
        if lampe and strom and uhr and uhr.ist_an(_stunde()): s += _lampen_ppfd(x, z)
        return s
    if licht == Licht.SONNE:
        if not licht_an(): return 0.0
        return sonne_max * cos((_stunde() - 13.0) / sonnenstunden * PI) * (1.0 - bewoelkt * 0.75)
    if lampe == null: return 0.0
    return _lampen_ppfd(x, z)

# Wie viel Licht die Zeltwand zurückwirft. Weiße Folie und Mylar liegen neu bei 80 bis 90 %.
@export_range(0.0, 0.95) var wand_wirft:= 0.8

# Flächenlicht: Die Lampe wird in Felder zerlegt, jedes strahlt nach Lambert. Wände im Zelt
# sind Spiegelbilder der Lampe, erst einmal, in den Ecken zweimal gespiegelt.
func _flaechen_ppfd(x: float, z: float) -> float:
    var h:= maxf(lampen_abstand / 100.0, 0.05)
    var nx:= clampi(ceili(lampe.masse.x / 0.18), 1, 7)
    var nz:= clampi(ceili(lampe.masse.y / 0.18), 1, 7)
    var je: float = lampe.ppf * dimm() / float(nx * nz) / PI * h * h
    var spiegel:= groesse.x * groesse.z < 9.0
    var w:= wand_wirft if zu else wand_wirft * 0.6
    var s:= 0.0
    for k in lampen_orte():
        for i in nx:
            var lx: float = k.x + ((i + 0.5) / nx - 0.5) * lampe.masse.x
            for j in nz:
                var lz: float = k.y + ((j + 0.5) / nz - 0.5) * lampe.masse.y
                if not spiegel:
                    var r2: float = (x - lx) * (x - lx) + (z - lz) * (z - lz) + h * h
                    s += je / (r2 * r2)
                    continue
                for a in 3:
                    var ax: float = [lx, groesse.x - lx, - groesse.x - lx][a]
                    for b in 3:
                        var bz: float = [lz, groesse.z - lz, - groesse.z - lz][b]
                        var q2: float = (x - ax) * (x - ax) + (z - bz) * (z - bz) + h * h
                        s += je / (q2 * q2) * (w if a > 0 else 1.0) * (w if b > 0 else 1.0)
    return s

func _lampen_ppfd(x: float, z: float) -> float:
    if lampe.masse != Vector2.ZERO: return _flaechen_ppfd(x, z)
    var h:= lampen_abstand / 100.0
    var m:= 1.2 if lampe.breite == 0.0 else 0.8
    var ppf:= lampe.ppf * dimm()
    # Was von Wänden und Boden zurückkommt: im Zelt viel, in einer großen Halle fast nichts.
    var flaeche: = maxf(0.6, groesse.x * groesse.z)
    var wand: = clampf(2.4 / maxf(groesse.x + groesse.z, 0.6), 0.07, 1.0) * (1.0 if zu else 0.55)
    var s:= 0.3 * ppf * maxi(1, lampen_zahl) / flaeche * wand
    for k in lampen_orte():
        var r2: float = (x - k.x) * (x - k.x) + (z - k.y) * (z - k.y) + h * h + lampe.breite
        var c:= sqrt((h * h + lampe.breite) / r2)
        s += ppf * (m + 1.0) / TAU * pow(c, m) * c / r2
    return s

func ppfd_mittel() -> float:
    var s:= 0.0
    for i in 5: for j in 5: s += ppfd((i / 4.0 - 0.5) * maxf(groesse.x - 0.24, 0.1), (j / 4.0 - 0.5) * maxf(groesse.z - 0.24, 0.1))
    return s / 25.0
func ppfd_spitze() -> float:
    if licht != Licht.LAMPE: return ppfd()
    var o: Vector2 = lampen_orte()[0]
    return ppfd(o.x, o.y)

func dli() -> float: return ppfd_mittel() * (uhr.stunden() if licht == Licht.LAMPE else sonnenstunden * 0.64) * 3600.0 / 1000000.0


func lichtstaerke(x:= 0.0, z:= 0.0) -> float: return clampf(pow(ppfd(x, z) / 316.0, 0.6), 0.0, 1.4)
# Lichtbrand. In Versuchen hat Cannabis bis 1800 µmol keinen Schaden genommen,
# solange Wasser und Wärme stimmten. Erst darüber bleicht es aus.
func verbrennung(x:= 0.0, z:= 0.0) -> float:
    # Sonnenlicht bringt die Pflanze nicht um, sie ist daran gewöhnt.
    if wetter or licht != Licht.LAMPE: return 0.0
    var grenze:= 2200.0 if co2_ppm() > 800.0 else 1850.0
    return clampf((ppfd(x, z) - grenze) / 600.0, 0.0, 1.0)
func luftbewegung() -> float:
    if wetter: return clampf(1.05 - wetter.wind / 11.0, 0.22, 1.0)
    return [1.0, 0.65, 0.5, 0.4][ventilator if strom else 0] if licht == Licht.LAMPE else 0.45
func windbrand() -> bool: return wetter == null and licht == Licht.LAMPE and strom and ventilator == 3
func watt() -> float:
    if not strom: return 0.0
    return (lampe.watt * dimm() * maxi(1, lampen_zahl) if lampe and licht_an() else 0.0) + [0, 30, 45, 60][abluft] + [0, 10, 15, 20][ventilator] + entfeuchter * 80.0 + befeuchter * 12.0 + ((8.0 if tank.pumpe else 0.0) + (60.0 if tank.kuehlung else 0.0) if tank else 0.0)


func kronen_temp() -> float:
    if wetter or licht == Licht.SONNE or lampe == null or not licht_an(): return temp
    return temp + lampe.waerme * dimm() * 0.18 * pow(45.0 / maxf(lampen_abstand, 10.0), 1.4) * [1.0, 0.6, 0.4, 0.3][ventilator]


func geruch() -> float:
    var s:= 0.0
    for p in pflanzen(): s += p.geruch()
    return s * lerpf(0.65 if zu else 1.0, 0.05, clampf(_luft() * 1.4, 0, 1))

func _luft() -> float: return [0.0, 0.35, 0.65, 1.0][abluft] if strom else 0.0

# Einmal je Spieltag: neues Wetter.
func _tag_weiter() -> void :
    if wetter: wetter.neuer_tag()

func _schritt(m: float) -> void :
    if wetter:
        var h: float = _stunde()
        temp = lerpf(temp, wetter.temp_stunde(h), 1.0 - exp( - m / 45.0))
        # Warme Luft am Mittag ist trockener als die gleiche Luft in der kühlen Nacht.
        var rf: float = wetter.feuchte - (temp - (wetter.tag_hoch() + wetter.tag_tief()) * 0.5) * 2.6
        feuchte = lerpf(feuchte, clampf(rf, 25.0, 98.0), 1.0 - exp( - m / 60.0))
        aussen_temp = wetter.temp_stunde(h)
        aussen_feuchte = wetter.feuchte
        kwh += watt() * m / 60000.0
        if licht_an() != _an:
            _an = licht_an()
            licht_geschaltet.emit(_an)
        _nachher(m)
        return
    if licht == Licht.SONNE:
        temp = lerpf(temp, aussen_temp + (5.0 if licht_an() else -4.0), 1.0 - exp( - m / 60.0))
        feuchte = lerpf(feuchte, aussen_feuchte, 1.0 - exp( - m / 60.0))
        return
    kwh += watt() * m / 60000.0
    dunkel_seit = 0.0 if licht_an() else dunkel_seit + m / 60.0
    if licht_an() != _an:
        _an = licht_an()
        licht_geschaltet.emit(_an)
    var l:= _luft()
    var trocknet:= entfeuchter if strom else 0
    var soll:= aussen_temp + 0.9 * trocknet
    if licht_an(): soll += lampe.waerme * dimm() * maxi(1, lampen_zahl) * 1.44 / maxf(1.0, groesse.x * groesse.z) * (1.5 if zu else 0.95) / (1.0 + 2.2 * l)
    if zu and l <= 0.0: soll += 1.0
    var nass:= 8.0 if zu and l < 0.2 else 0.0
    for p in pflanzen(): if p.lebt() and p.wasser > 15: nass += p.wuchs * 7.5 * 1.44 / maxf(1.0, groesse.x * groesse.z)
    var r:= aussen_feuchte + nass / (1.0 + 1.6 * l) * (1.0 if zu else 0.8) - (temp - 21.0) * 1.3 - 7.5 * trocknet + (8.0 * befeuchter if strom else 0.0)
    feuchte = lerpf(feuchte, clampf(r, 25.0, 95.0), 1.0 - exp( - m / 50.0))
    temp = lerpf(temp, soll, 1.0 - exp( - m / 42.0))
    _nachher(m)

# Was in jedem Raum gleich läuft, ob Zelt, Gewächshaus oder Freiland.
func _nachher(m: float) -> void :
    if tank: _bewaessere(m)
    var k:= kronen_temp()
    if verlauf.is_empty() or absf(_uhr().minute - float(verlauf[-1][0])) >= 5.0:
        verlauf.append([_uhr().minute, k, feuchte])
        if verlauf.size() > 100: verlauf.pop_front()
    _ansteckung(m)
    if leimtafeln: _tafeln(m)
    var h:= hitze_stufe()
    if h != _h: hitze.emit(k, h)
    _h = h
    var f:= feuchte_stufe()
    if f != _f: feucht.emit(feuchte, f)
    _f = f

# Krankheiten und Schädlinge springen auf die Nachbarn über. Einmal je Spielstunde,
# und immer nur einmal über alle Pflanzen, damit auch eine Halle das verkraftet.
var _steck_uhr: = 0.0
func _ansteckung(m: float) -> void :
    _steck_uhr += m
    if _steck_uhr < 60.0: return
    var d: = _steck_uhr / 1440.0
    _steck_uhr = 0.0
    var l: = pflanzen()
    if l.size() < 2: return
    var luft: = clampf(1.4 - luftbewegung(), 0.4, 1.0)
    # Wie viel Druck von wem ausgeht.
    var druck: = {}
    var plagen: = {}
    for p in l:
        # Eine tote Pflanze ist der schlimmste Schädlingsherd: die Tiere wandern von ihr ab.
        # Viroide und Mehltau brauchen dagegen lebendes Gewebe, Knospenfäule nicht.
        var lebt: bool = p.lebt()
        for id in p.infekt:
            if not lebt and id != "botrytis": continue
            druck[id] = float(druck.get(id, 0.0)) + float(p.infekt[id].get("staerke", 0.0))
        for id in p.befall: plagen[id] = maxf(float(plagen.get(id, 0.0)), float(p.befall[id].get("zahl", 0.0)) * (1.0 if lebt else 1.3))
    var n: = float(l.size())
    # Flut- und Tropfbewässerung hängen alle an einem Wasser: der schnellste Weg fürs Viroid.
    var wasser_geteilt: = tropfer or (tank != null)
    for p in l:
        if not p.lebt(): continue
        for id in druck:
            if p.infekt.has(id): continue
            var anteil: float = float(druck[id]) / n
            var chance: = GrowSeuche.weg(id, "luft") * anteil * d * luft
            chance += GrowSeuche.weg(id, "kontakt") * anteil * d
            if wasser_geteilt: chance += GrowSeuche.weg(id, "flut") * anteil * d
            if chance > 0.0 and randf() < chance: p.bekomme_seuche(id, 0.02)
        for id in plagen:
            if p.befall.has(id): continue
            # Schädlinge laufen von Pflanze zu Pflanze. Was zählt, ist der stärkste Herd im Raum,
            # nicht der Durchschnitt: eine volle Pflanze reicht, um das Zelt anzustecken.
            if randf() < float(GrowPlage.ARTEN[id].wandert) * float(plagen[id]) * d * 5.0: p.bekomme_plage(id, 0.015)

# Die Tafeln verraten fliegende Schädlinge auch ohne Scouting, aber nur die fliegenden.
var _tafel_uhr: = 0.0
func _tafeln(m: float) -> void :
    _tafel_uhr += m
    if _tafel_uhr < 720.0: return
    _tafel_uhr = 0.0
    for p in pflanzen():
        for id in p.befall:
            if id in ["trauermuecken", "thripse", "blattlaeuse", "weisse_fliege"] and float(p.befall[id].get("zahl", 0.0)) > 0.015: p.entdeckt[id] = true

func _bewaessere(m: float) -> void :
    tank.schritt(m, temp, strom)
    if not tropfer or not strom or not tank.pumpe: return
    for p in pflanzen():
        if not p.lebt() or p.substrat.tank or p.wasser > tank.grenze: continue
        if p.botanisch() and p.boden:
            # Bis knapp über die Feldkapazität, damit etwas abläuft und kein Salz stehen bleibt.
            var l: float = tank.nimm((1.08 - p.boden.feuchte()) * p.boden.nutzbar())
            if l > 0.0: p.giesse(l / p.boden.nutzbar() * 100.0, tank.ph, tank.ec)
            continue
        var braucht: float = (tank.ziel - p.wasser) / 100.0 * p.liter_wasser()
        var g:= tank.nimm(braucht)
        if g > 0.0: p.giesse(g / p.liter_wasser() * 100.0, tank.ph, tank.ec)
func hitze_stufe() -> int:
    var k:= kronen_temp()
    return 3 if k > 34.0 else (2 if k > 31.5 else (1 if k > 29.5 else 0))
func in_bluete() -> bool: return pflanzen().any( func(p): return p.lebt() and p.bluete > 0.3)
func feuchte_stufe() -> int:
    var g:= 58.0 if in_bluete() else 72.0
    return 0 if feuchte < g else (1 if feuchte < g + 6 else (2 if feuchte < g + 13 else 3))

func trend(spalte: int) -> int:
    if verlauf.size() < 4: return 0
    var d: float = float(verlauf[-1][spalte]) - float(verlauf[maxi(0, verlauf.size() - 5)][spalte])
    var g:= 0.35 if spalte == 1 else 0.8
    return 1 if d > g else (-1 if d < - g else 0)


func speichern() -> Dictionary:
    return {"temp": temp, "feuchte": feuchte, "abstand": lampen_abstand, "dimmer": dimmer, "uhr": uhr.speichern() if uhr else null, "lampe": lampe.resource_path if lampe else "", "lampen_zahl": lampen_zahl, 
        "abluft": abluft, "ventilator": ventilator, "entfeuchter": entfeuchter, "zu": zu, "strom": strom, "befeuchter": befeuchter, "co2": co2, "netz": netz, "tropfer": tropfer, "tank": tank.speichern() if tank else null, "sonnenstunden": sonnenstunden, "kwh": kwh, "leimtafeln": leimtafeln, 
        "wetter": wetter.speichern() if wetter else null, 
        "licht": int(licht), "lichtleck": lichtleck, "raumlicht": raumlicht, "aussen_temp": aussen_temp, "aussen_feuchte": aussen_feuchte, "bewoelkt": bewoelkt, "sonne_max": sonne_max, "groesse": [groesse.x, groesse.y, groesse.z], "dunkel_seit": dunkel_seit}
func laden(d: Dictionary) -> void :
    temp = d.temp;feuchte = d.feuchte;lampen_abstand = d.abstand
    abluft = int(d.abluft);ventilator = int(d.ventilator);entfeuchter = int(d.entfeuchter);zu = d.zu
    dimmer = d.get("dimmer", 1.0);strom = d.get("strom", true);sonnenstunden = d.get("sonnenstunden", sonnenstunden);kwh = d.get("kwh", 0.0)
    lampen_zahl = int(d.get("lampen_zahl", 1))
    licht = int(d.get("licht", licht)) as Licht
    lichtleck = d.get("lichtleck", lichtleck)
    raumlicht = d.get("raumlicht", raumlicht)
    aussen_temp = d.get("aussen_temp", aussen_temp)
    aussen_feuchte = d.get("aussen_feuchte", aussen_feuchte)
    bewoelkt = d.get("bewoelkt", bewoelkt)
    sonne_max = d.get("sonne_max", sonne_max)
    dunkel_seit = d.get("dunkel_seit", 0.0)
    leimtafeln = d.get("leimtafeln", false)
    if d.get("groesse") is Array and d.groesse.size() == 3: groesse = Vector3(d.groesse[0], d.groesse[1], d.groesse[2])
    befeuchter = int(d.get("befeuchter", 0));co2 = d.get("co2", false);netz = d.get("netz", false);tropfer = d.get("tropfer", false)
    tank = GrowTank.aus(d.tank) if d.get("tank") is Dictionary else tank
    if d.has("lampe"): lampe = load(d.lampe) if d.lampe != "" else null
    if d.get("wetter") is Dictionary: wetter = GrowWetter.aus(d.wetter)
    if d.get("uhr") is Dictionary:
        uhr = GrowSchaltuhr.new()
        uhr.laden(d.uhr)
    elif d.has("stunden"): uhr = GrowSchaltuhr.neu(licht_ab, d.stunden)
    _an = licht_an()
    verlauf.clear()
