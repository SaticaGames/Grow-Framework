class_name GrowErnte
extends Resource

signal trocken
@export var sorte: GrowSorte
# Was die Waage zeigt. Wer hier etwas wegnimmt, nimmt auch die Trockenmasse weg.
@export var gramm:= 0.0:
    set(v):
        gramm = v
        if trockenmasse > 0.0 and not _rechnet: trockenmasse = maxf(0.000001, v * (1.0 - wasser_anteil))
var _rechnet:= false
@export var qualitaet:= 0.7
@export var getrimmt:= 0.0
@export var trocknung:= 0.0
@export var trockenzeit:= 2880.0
@export var im_glas:= 0.0
@export var seit_lueften:= 0.0
@export var samen:= false
@export var samen_zahl:= 0
@export var vater: GrowSorte
@export var verschnitt:= 0.0
@export var gefroren:= false
@export var pheno:= {}
@export var thc:= 0.0
@export var cbn:= 0.0
@export var aroma:= 0.9
@export var samen_weiblich:= false
@export var cbd: = 0.0
@export var rueckstand: = 0.0
@export var reife: = 1.0
# Terpene beim Schnitt, mg je g. Was jetzt noch da ist, sagt terpene().
@export var terpene_frisch: = {}
# Woraus die Pflanze beim Schnitt bestand, siehe GrowPflanze.massen().
@export var massen: = {}
func terpene() -> Dictionary: return GrowTerpene.danach(terpene_frisch, monoterpene)
var genom: = {}
var vater_genom: = {}

# --- Trocknen mit echtem Wassergehalt -------------------------------------
# Frisch geschnittene Blüten haben etwa 77 % Wasser. Gelagert wird bei 11 bis 13 %.
# Gemessen: hängend bei 15 bis 20 Grad und 50 bis 60 % Luftfeuchte dauert das
# 6 bis 10 Tage, im Ofen bei 45 Grad 6,5 Stunden, gefriergetrocknet einen Tag.
# Schnell ist nicht gut: je wärmer, desto mehr Terpene gehen weg.
const FRISCH:= 0.77
const LAGER:= 0.115
# Reine Trockenmasse in Gramm. Daraus und aus dem Wasseranteil kommt das Gewicht.
@export var trockenmasse: = 0.0
@export var wasser_anteil: = FRISCH
@export var am_zweig: = true       # hängt noch am Ast: trocknet langsamer, aber schöner
@export var gefriertrocknung: = false
# Wie viel von den flüchtigen Terpenen noch da ist.
@export var monoterpene: = 1.0
@export var gruen: = 1.0           # Chlorophyll: wird beim Aushärten weniger
var _warnung: = ""

# Gewicht, wie es die Waage zeigt.
func gewicht() -> float: return trockenmasse / maxf(1.0 - wasser_anteil, 0.05)

# Wasseraktivität: entscheidet, ob es schimmelt oder zu trocken ist.
# Über 0,65 wächst Schimmel, unter 0,55 wird es brüchig.
const ISOTHERME:= [[0.02, 0.10], [0.05, 0.30], [0.09, 0.47], [0.11, 0.55], [0.13, 0.63], [0.15, 0.70], [0.20, 0.83], [0.30, 0.94], [0.60, 0.99]]
func aw() -> float: return GrowBiologie._kurve(wasser_anteil, ISOTHERME)
# Umgekehrt: worauf der Wassergehalt bei dieser Luftfeuchte zuläuft.
static func gleichgewicht(feuchte: float) -> float:
    var x:= clampf(feuchte / 100.0, 0.10, 0.99)
    for i in range(1, ISOTHERME.size()):
        if x <= ISOTHERME[i][1]: return lerpf(ISOTHERME[i - 1][0], ISOTHERME[i][0], (x - ISOTHERME[i - 1][1]) / (ISOTHERME[i][1] - ISOTHERME[i - 1][1]))
    return 0.6
# Gewicht, das am Ende übrig bleibt, wenn sie auf Lagerfeuchte getrocknet ist.
func trocken_gramm() -> float: return trockenmasse / (1.0 - LAGER) if trockenmasse > 0.0 else gramm
@export var glas:= false           # liegt im verschlossenen Glas
var _nass_seit:= 0.0

func trockengrad() -> float: return clampf((FRISCH - wasser_anteil) / (FRISCH - LAGER), 0.0, 1.4)

func ist_trocken() -> bool:
    if trockenmasse > 0.0: return wasser_anteil <= 0.135
    return trocknung >= trockenzeit
func thc_jetzt() -> float: return thc if thc > 0.0 else sorte.thc

func wasseraktivitaet(feuchte:= 55.0) -> float: return GrowBiologie.wasseraktivitaet(trocknung / maxf(trockenzeit, 1.0), feuchte)
func harz() -> float: return sorte.harz * float(pheno.get("harz", 1.0))
func ungetrimmt() -> float: return maxf(0.0, gramm - getrimmt)


func schritt(m: float, feuchte:= 52.0, temp:= 19.0, luftzug:= 0.4) -> void :
    if gefroren: return
    if trockenmasse > 0.0:
        _trocknen(m, feuchte, temp, luftzug)
        return
    var warm:= pow(2.0, (temp - 20.0) / 5.0)
    var alt:= thc_jetzt() * m / 1440.0 * 0.0012 * warm
    if ist_trocken():
        thc = maxf(0.5, thc_jetzt() - alt)
        cbn += alt * 0.8
    aroma = maxf(0.05, aroma - m / 1440.0 * (0.004 if ist_trocken() else (0.012 if feuchte > 48.0 else 0.05)) * warm)
    if not ist_trocken():
        trocknung += m * clampf(remap(feuchte, 40.0, 65.0, 1.35, 0.75), 0.6, 1.5)
        if feuchte < 42.0: qualitaet = maxf(0.05, qualitaet - m / 1440.0 * 0.05)
        if feuchte > 62.0 and randf() < m / 1440.0 * 0.22:
            gramm *= 0.6
            getrimmt = minf(getrimmt, gramm)
            qualitaet *= 0.75
        if ist_trocken(): trocken.emit()
        return
    var d:= m / 1440.0
    im_glas += d
    seit_lueften += d
    if im_glas < 4.0:
        if seit_lueften < 1.3: qualitaet = minf(1.0, qualitaet + 0.03 * d)
        elif seit_lueften > 2.0: qualitaet = maxf(0.1, qualitaet - 0.07 * d)
func luefte() -> void :
    seit_lueften = 0.0
    # Beim Lüften geht ein wenig Feuchte mit raus.
    if glas and wasser_anteil > 0.12: wasser_anteil = maxf(0.12, wasser_anteil - 0.003 * GrowPflanze.raffer())

# Wasser geht raus, Terpene gehen mit. Gerechnet auf Trockenbasis (Wasser je Gramm
# Trockenmasse), weil nur dann eine gleichmäßige Trocknungskurve herauskommt.
func _trocknen(m: float, feuchte: float, temp: float, luftzug: float) -> void :
    # Trocknen und Aushärten laufen im selben Tempo wie die Pflanze.
    var d:= m / 1440.0 * GrowPflanze.raffer()
    var warm:= pow(2.0, (temp - 20.0) / 10.0)
    var war_trocken:= ist_trocken()
    var alt_w:= wasser_anteil
    if not glas:
        var x:= wasser_anteil / (1.0 - wasser_anteil)
        var ziel:= gleichgewicht(feuchte)
        ziel = ziel / (1.0 - ziel)
        # Bei 18 Grad, 55 % und leichter Umluft am Zweig dauert das 8 bis 10 Tage.
        var k:= 0.86 * pow(2.2, (temp - 18.0) / 10.0) * (0.7 + 0.5 * clampf(luftzug, 0.0, 3.0)) * (0.7 if am_zweig else 1.0)
        k *= pow(clampf((100.0 - feuchte) / 45.0, 0.1, 2.0), 0.7)
        if gefriertrocknung: k = 5.5
        x = ziel + (x - ziel) * exp( - k * d)
        wasser_anteil = x / (1.0 + x)
        var raus:= maxf(0.0, alt_w - wasser_anteil)
        if gefriertrocknung: monoterpene = maxf(0.05, monoterpene - raus * 0.05)
        else: monoterpene = maxf(0.05, monoterpene - raus * (0.24 + 0.5 * clampf((temp - 18.0) / 12.0, 0.0, 1.6)))
        # Zu warm oder zu trocken: außen hart, innen feucht, schmeckt nach Heu.
        if not war_trocken and not gefriertrocknung:
            if temp > 24.0: qualitaet = maxf(0.08, qualitaet - d * (temp - 24.0) * 0.012)
            if feuchte < 45.0: qualitaet = maxf(0.08, qualitaet - d * (45.0 - feuchte) * 0.004)
        if wasser_anteil < 0.09: qualitaet = maxf(0.08, qualitaet - d * 0.01)
    # Schimmel: Frisch ist sie immer nass, das ist normal. Gefährlich wird es, wenn sie
    # nach fünf Tagen noch nass ist oder die Luft im Trockenraum zu feucht steht.
    _nass_seit = _nass_seit + d if aw() > 0.8 else 0.0
    var gefahr:= maxf(0.0, _nass_seit - 8.0) * 0.05 + (maxf(0.0, feuchte - 66.0) * 0.012 if aw() > 0.7 and not glas else 0.0)
    if glas and aw() > 0.68: gefahr += (aw() - 0.68) * 2.5 * clampf(seit_lueften, 0.0, 3.0)
    if gefahr > 0.0 and temp > 8.0 and randf() < d * gefahr:
        trockenmasse *= 0.8
        qualitaet *= 0.75
        _warnung = "Schimmel an den Blüten"
    if ist_trocken():
        im_glas += d
        seit_lueften += d
        # Beim Aushärten baut sich das Blattgrün ab, das nimmt die Schärfe raus.
        gruen = maxf(0.15, gruen - d * (0.045 if glas else 0.02) * clampf(aw() / 0.6, 0.3, 1.2))
        if glas:
            if aw() > 0.54 and aw() < 0.66 and im_glas < 28.0 and seit_lueften < 3.0: qualitaet = minf(1.0, qualitaet + d * 0.006)
            elif aw() > 0.62 and seit_lueften > 3.0 and im_glas < 14.0:
                qualitaet = maxf(0.1, qualitaet - d * 0.02)
                _warnung = "Glas lüften"
        monoterpene = maxf(0.05, monoterpene - monoterpene * d * (0.004 if glas else 0.02) * warm)
        # THC wird langsam zu CBN.
        var alt:= thc_jetzt() * d * 0.0006 * warm
        thc = maxf(0.5, thc_jetzt() - alt)
        cbn += alt * 0.8
    aroma = clampf(monoterpene * 0.75 + (1.0 - gruen) * 0.25, 0.05, 1.0)
    # Die alten Felder mitführen, damit vorhandener Spielcode weiterläuft.
    var vorher:= gramm
    _rechnet = true
    gramm = gewicht()
    _rechnet = false
    if vorher > 0.0: getrimmt = minf(gramm, getrimmt * gramm / vorher)
    trocknung = trockenzeit if ist_trocken() else minf(clampf(trockengrad(), 0.0, 1.0), 0.99) * trockenzeit
    if not war_trocken and ist_trocken(): trocken.emit()

func warnung() -> String:
    var w:= _warnung
    _warnung = ""
    return w

# Von den Zweigen nehmen. Danach trocknet es schneller und kann ins Glas.
func abrebeln() -> void : am_zweig = false

# Auch zu früh möglich: Dann schimmelt es, wenn man nicht ständig lüftet.
func ins_glas() -> bool:
    if wasser_anteil > 0.25: return false
    am_zweig = false
    glas = true
    im_glas = 0.0
    seit_lueften = 0.0
    return true


func trimme(menge: float, sauber:= 1.0) -> void :
    var g:= minf(menge, ungetrimmt())
    if g <= 0.0: return
    getrimmt += g
    verschnitt += g * 0.12
    qualitaet = clampf(qualitaet + g / maxf(gramm, 1.0) * lerpf(-0.04, 0.05, sauber), 0.05, 1.0)


func abwiegen(menge: float) -> Dictionary:
    if menge <= 0.0 or menge > gramm + 0.001 or not ist_trocken(): return {}
    gramm = maxf(0.0, gramm - menge)
    getrimmt = minf(getrimmt, gramm)
    return {"sorte": sorte, "gramm": menge, "qualitaet": qualitaet, "art": "gras", "thc": thc_jetzt(), "cbd": cbd, "aroma": aroma, "rueckstand": rueckstand, "monoterpene": monoterpene, "terpene": terpene()}

func samen_raus() -> Dictionary:
    if samen_zahl <= 0: return {}
    var n:= samen_zahl
    samen_zahl = 0
    var v: GrowSorte = vater if vater else sorte
    # Das Erbgut der beiden echten Pflanzen wird weitergegeben, nicht nur der Sortenname.
    var gm: = genom if not genom.is_empty() else sorte.erbgut()
    var gv: = vater_genom if not vater_genom.is_empty() else v.erbgut()
    var neu: = GrowSorte.kreuze_erbgut(sorte, v, gm, gv)
    return {"sorte": neu, "zahl": n, "feminisiert": samen_weiblich, "mutter_genom": gm, "vater_genom": gv}

# Einzelne Körner aus dieser Ernte. Jedes fällt anders aus: das ist Phenohunting.
func koerner(zahl: int) -> Array:
    var l: = []
    var gm: = genom if not genom.is_empty() else sorte.erbgut()
    var gv: = vater_genom if not vater_genom.is_empty() else (vater.erbgut() if vater else gm)
    for i in zahl: l.append(GrowGenetik.kreuze(gm, gv, randi()))
    return l

# Trockensieb über den Verschnitt. Kalt arbeiten lohnt sich.
func siebe(grad: = 2.0, minuten: = 3.0) -> Dictionary:
    var h:= GrowHasch.trockensieb(verschnitt, harz(), reife, grad, minuten, thc_jetzt(), aroma, sorte)
    verschnitt = 0.0
    return h

# Eiswasser über Blüten oder Verschnitt. Gibt für jeden Beutel ein eigenes Stück zurück.
func wasche(menge: float, gefroren: = true, kalt: = 1.0, gaenge: = 3, ruehren: = 1.0) -> Dictionary:
    var g: = minf(menge, gramm + verschnitt)
    if g <= 0.0: return {}
    var aus_blueten: = minf(g, gramm)
    gramm -= aus_blueten
    getrimmt = minf(getrimmt, gramm)
    verschnitt = maxf(0.0, verschnitt - (g - aus_blueten))
    return GrowHasch.wasche(g, harz(), reife, gefroren, kalt, gaenge, ruehren, thc_jetzt(), aroma, sorte)

func speichern() -> Dictionary:
    var d:= {"sorte": sorte.speichern(), "vater": vater.speichern() if vater else null, "pheno": pheno.duplicate()}
    for f in ["gramm", "qualitaet", "getrimmt", "trocknung", "trockenzeit", "im_glas", "seit_lueften", "samen", "samen_zahl", "verschnitt", "gefroren", "thc", "cbn", "aroma", "samen_weiblich", "cbd", "rueckstand", "reife", "trockenmasse", "wasser_anteil", "am_zweig", "gefriertrocknung", "monoterpene", "gruen", "glas", "_nass_seit", "terpene_frisch", "massen"]: d[f] = get(f)
    d["genom"] = GrowGenetik.speichern(genom) if not genom.is_empty() else null
    d["vater_genom"] = GrowGenetik.speichern(vater_genom) if not vater_genom.is_empty() else null
    return d
static func aus(d: Dictionary) -> GrowErnte:
    var e:= GrowErnte.new()
    for f in d: if not f in ["sorte", "vater", "genom", "vater_genom"]: e.set(f, d[f])
    e.genom = GrowGenetik.laden(d.get("genom"))
    e.vater_genom = GrowGenetik.laden(d.get("vater_genom"))
    e.sorte = GrowSorte.aus(d.sorte)
    if d.get("vater") is Dictionary: e.vater = GrowSorte.aus(d.vater)
    return e
