class_name GrowPflanze
extends Node3D


enum Realismus{EINFACH, ECHT, BOTANISCH}
# Lernmodus erklärt, was man sieht. Profimodus zeigt nur, was man sehen und messen kann.
enum Modus{LERNEN, PROFI}
static var modus: = Modus.LERNEN
signal phase_neu(name: String)
signal problem(text: String, stufe: int)
signal erntereif
signal eingegangen
signal bestaeubt(vater: GrowSorte)
@export var sorte: GrowSorte
@export var realismus:= Realismus.EINFACH
@export var topf_liter:= 11.0
@export var substrat: GrowSubstrat
@export var sichtbar:= true
@export var mit_topf:= true
# Einfacher zeichnen: für Pflanzen, die weit weg stehen oder zu Hunderten im Bild sind.
@export var grob:= false
@export var steckling:= false
@export var feminisiert:= false
var alter:= 0.0
var wuchs:= 0.03
var bluete:= 0.0
var bluete_tag:= 0.0
var wasser:= 55.0
var naehrstoffe:= 60.0
var ph:= 6.5
var ec:= 0.8
var gesund:= 1.0
var qualitaet:= 0.85
var weiblich:= true
var geschlecht_bekannt:= false
var stress:= 0.0
var mangel:= 0.0
var brand:= 0.0
var nass:= 0.0
var schimmel:= 0.0
var plage:= 0.0
var plage_name:= ""
var lichtstress:= 0.0
var zwitter:= false
var samen:= false
var vater: GrowSorte
var pheno:= {}
var triebe:= 1
var gebunden:= false
var entlaubt:= 0
var wurzel:= 0.35
var salz:= 0.0
var bodenleben:= 0.6
var faeule:= 0.0
var geknickt:= 0
var lolli:= false
var schwazz:= 0
var gemulcht:= false
var dunkel:= 0.0
var drain:= {}
var vpd_stress:= 0.0
var speicher:= {"n": 1.0, "p": 1.0, "k": 1.0, "ca": 1.0, "mg": 1.0, "fe": 1.0}
var saft:= 1.0
var spalt:= 0.0
var reiz:= 0.0
var trockenreiz:= 0.0
var aroma:= 0.9
var samen_reif:= 0.0
var samen_weiblich:= false
var mehltau:= 0.0
# Wie gut das Netz geflochten ist, 0 bis 1. Im botanischen Modus spannt das ein echtes Netz:
# 1 zieht jeden Trieb früh nach, 0 lässt viele davonwachsen.
var netz_gut:= -1.0:
    set(v):
        netz_gut = v
        if v < 0.0 or bau == null or _laedt: return
        bau.netz_guete = clampf(v, 0.0, 1.0)
        if bau.netz_h < 0.0: spanne_netz(clampf(bau.hoehe * 0.6, 0.2, 0.45))
var _laedt: = false
# Nur Stamm, Triebe, Schnüre und Netz zeichnen, zum Ansehen, wie sie gebaut ist.
var nur_holz: = false
# Erbgut dieser einen Pflanze. Daraus kommen alle Phänotyp-Werte.
var genom: = {}
# Krankheiten: id -> {staerke, tage, bekannt, getestet}. Siehe GrowSeuche.
var infekt: = {}
# Schädlinge als Population und die Nützlinge dagegen. Siehe GrowPlage.
var befall: = {}
var helfer: = {}
# Rückstände von Spritzmitteln, landen in der Ernte.
var rueckstand: = 0.0
# Was man vom Befall schon gefunden hat. Wissen ist nicht dasselbe wie Wirklichkeit:
# Ein kleiner Befall ist da, auch wenn ihn noch niemand gesehen hat.
var entdeckt: = {}
var _seit_melden: = 0.0
# Der Bau der Pflanze und ihr Wurzelraum. Nur in der Stufe BOTANISCH.
var bau: GrowAufbau
var boden: GrowBoden
# Standfläche in m²: im Topf der Topf, in der Reihe der Pflanzabstand.
@export var standflaeche: = 0.0
var _bot_uhr: = 0.0
var _versorgt: = {"n": 1.0, "p": 1.0, "k": 1.0, "ca": 1.0, "mg": 1.0, "s": 1.0, "fe": 1.0}


# Zeitmaßstab. 1.0 heißt Spielzeit: Ein Tag im Spiel ist ein Tag, aber die Pflanze wächst
# darin eine ganze Woche. Eine 9-Wochen-Sorte blüht dann 9 Spieltage.
# 7.0 heißt Kalenderzeit: 9 Wochen sind 9 Wochen. Dazwischen ist alles erlaubt.
# Gießen, Licht an und aus, Klima und Überwässern laufen immer in echten Spieltagen.
static var zeitmassstab: = 1.0

# Pflanzentage je Spieltag.
static func raffer() -> float: return clampf(7.0 / maxf(zeitmassstab, 0.1), 1.0, 14.0)

# Ab hier hält das Salz im Topf spürbar Wasser fest.
const LAST_AB:= 4.5
static var bonus:= {}
static func b(k: String, sonst:= 1.0) -> float: return float(bonus.get(k, sonst))
var saat:= 0
var _lichtmittel:= 1.0
var _dosis:= 400.0
var _bremse:= {}
var _phase:= ""
var _bild: Node3D
var _schluessel:= ""
var _gemeldet:= {}
var _geladen:= false

func _ready() -> void :
    if sorte == null: sorte = GrowSorte.new()
    if substrat == null: substrat = GrowSubstrat.nach("erde")
    if saat == 0: saat = randi() % 99999 + 1
    if genom.is_empty(): genom = sorte.korn(saat)
    if pheno.is_empty(): pheno = GrowGenetik.pheno(genom)
    if botanisch() and bau == null: baue_auf()
    if echt() and not steckling and not feminisiert and not _geladen: weiblich = randf() < 0.5
    if steckling and not _geladen:
        wuchs = maxf(wuchs, 0.08)
        alter = maxf(alter, 0.6)
        geschlecht_bekannt = true
    zeichne()

func _init() -> void :
    add_to_group("grow_pflanzen")
    substrat = GrowSubstrat.nach("erde")

func liter_wasser() -> float: return maxf(0.3, topf_liter * 0.7)

func ec_wirkt() -> float: return ec + salz
# Wie sehr das Salz die Wurzel belastet. Reines Ballastsalz (Natrium, Chlorid) ist giftiger
# als Dünger: In Hydro zeigte Cannabis bei Dünger bis EC 12 keine Schäden, bei Kochsalz ab 9.
# Ein Spiel, das strenger sein will, setzt GrowPflanze.bonus["salz"] auf 1.5 oder 2.
func ec_last() -> float: return (ec + salz * 1.33) * b("salz")

# Stunden, bis sie wieder Wasser braucht.
func durst_in() -> float: return maxf(0.0, (wasser - 25.0) / maxf(0.01, _verbrauch * 60.0)) if _verbrauch > 0.0 else 99.0
var _verbrauch:= 0.0
func gen(f: String) -> float: return float(sorte.get(f)) * float(pheno.get(f, 1.0))

# Blüht sie nach Alter statt nach Tageslänge? Das steht im Erbgut, nicht in der Sorte.
func auto() -> bool: return GrowGenetik.auto(genom) if not genom.is_empty() else sorte.auto_bluete
func chemotyp() -> String: return GrowGenetik.chemotyp(genom) if not genom.is_empty() else "I"
func mehltaufest() -> bool: return GrowGenetik.mehltaufest(genom) if not genom.is_empty() else gen("schimmelfest") > 1.3

# CBD und CBG wachsen am selben Ast wie THC: Was in das eine geht, fehlt im anderen.
func cbd_jetzt() -> float:
    var c: = GrowGenetik.cannabinoide(genom) if not genom.is_empty() else {"cbd": 0.03}
    return gen("thc") * float(c.cbd) * GrowBiologie.thc(bluete) * (0.75 + 0.25 * gesund) if weiblich else 0.0

func raum() -> GrowRaum:
    var n:= get_parent()
    while n and not n is GrowRaum: n = n.get_parent()
    return n


func lebt() -> bool: return gesund > 0.0
func reif() -> bool: return lebt() and weiblich and bluete >= 0.7
func echt() -> bool: return realismus >= Realismus.ECHT
# Botanisch: Die Pflanze wird aus Trieben, Knoten, einzelnen Blättern und Knospen gerechnet.
func botanisch() -> bool: return realismus == Realismus.BOTANISCH
func phase() -> String:
    if not lebt(): return "Eingegangen"
    if alter < 1.5 and wuchs < 0.08: return "Keimling"
    if bluete <= 0.0: return "Wachstum"
    if bluete < 0.12: return "Vorblüte"
    return "Blüte" if bluete < 0.85 else ("Erntefenster" if bluete < 1.25 else "Überreif")
func trichome() -> String:
    if bluete < 0.45: return "Noch kaum Trichome"
    if bluete < 0.85: return "Klar: zu früh"
    if bluete < 1.0: return "Teils milchig: bald"
    return "Milchig, erste bernstein: jetzt ernten" if bluete < 1.2 else "Viel Bernstein: überreif"

func trichom_anteile() -> Dictionary: return GrowBiologie.trichome(bluete)

func thc_jetzt() -> float:
    if not weiblich: return 0.0
    var anteil: float = GrowGenetik.cannabinoide(genom).thc if not genom.is_empty() else 1.0
    if botanisch() and bau: anteil *= bau.wirkstoff()
    return gen("thc") * anteil * GrowBiologie.thc(bluete) * (1.0 + 0.08 * trockenreiz) * (0.75 + 0.25 * gesund) * (0.7 if samen else 1.0) * GrowSeuche.faktor(infekt, "thc")

# Terpene in mg je g trockener Blüte, je Stoff. Licht zählt, was die Krone im Schnitt bekommt.
func terpene() -> Dictionary:
    if not weiblich or bluete <= 0.05 or genom.is_empty(): return {}
    var oben:= 1000.0 if _dosis <= 0.0 else _dosis
    # Mehr Harzköpfe heißt auch mehr Terpene, aber nicht eins zu eins (Smith 2022: Zusammenhang 0,37).
    var menge:= float(pheno.get("terpen", 1.0)) * pow(maxf(sorte.harz * float(pheno.get("harz", 1.0)), 0.2), 0.4) * (0.7 + 0.3 * gesund) * GrowSeuche.faktor(infekt, "harz") * (0.6 if samen else 1.0)
    return GrowTerpene.an_der_pflanze(genom, menge, bluete, oben, aroma)

# Woraus die Pflanze gerade besteht, alles in g Trockenmasse.
#   bluete      die ganzen Blüten, so wie die Studien wiegen
#   zuckerblatt der Teil davon, der beim Trimmen abfällt (geschätzt)
#   blatt, stamm, wurzel, welk (in der Blüte schon abgefallen)
#   ernteanteil Blüte an allem, was über der Erde steht
func massen() -> Dictionary:
    var d:= {"bluete": 0.0, "blatt": 0.0, "stamm": 0.0, "wurzel": 0.0, "welk": 0.0}
    if bau:
        d.bluete = bau.knospen_masse(); d.blatt = bau.m_blatt; d.stamm = bau.m_stamm; d.wurzel = bau.m_wurzel; d.welk = bau.laub_abgefallen
    else:
        # Ohne Bau aus dem Ertrag zurückgerechnet, mit dem mittleren Ernteanteil der Studien.
        var fertig:= gen("ertrag") * pow(clampf(wuchs, 0.0, 1.3), 1.3)
        d.bluete = ertrag() * (1.0 - GrowErnte.LAGER) if bluete > 0.1 and weiblich else 0.0
        if bluete < 0.7: d.bluete *= clampf(bluete / 0.7, 0.0, 1.0)
        d.blatt = fertig * (0.34 - 0.14 * clampf(bluete, 0.0, 1.0)); d.stamm = fertig * 0.24; d.wurzel = fertig * 0.14
    var oben: float = d.bluete + d.blatt + d.stamm
    d["zuckerblatt"] = d.bluete * zuckerblatt_anteil()
    d["reine_bluete"] = d.bluete - d.zuckerblatt
    d["oben"] = oben
    d["ernteanteil"] = d.bluete / oben if oben > 0.001 else 0.0
    d["blatt_je_bluete"] = (d.blatt + d.zuckerblatt) / d.reine_bluete if d.reine_bluete > 0.05 else 0.0
    d["laub_m2"] = laubflaeche()
    d["lai"] = bau.lai() if bau else 0.0
    return d

# Wie viel von der Blüte aus kleinen Blättern besteht. Luftige Blüten aus dem Schatten sind
# blättriger. Dazu gibt es kaum Messungen, die Spanne 15 bis 35 % ist geschätzt.
func zuckerblatt_anteil() -> float:
    var hell:= bau.wirkstoff() if bau else 0.95
    return clampf(0.20 + (1.0 - hell) * 0.9 + (0.06 if bluete < 0.8 else 0.0), 0.15, 0.35)

# Tagebuch der Pflanze: einmal je Pflanzentag, höchstens 400 Einträge. Daraus kommen die Kurven.
var verlauf: = []
var _verlauf_tag: = -1
func _schreibe_verlauf() -> void :
    if int(alter) == _verlauf_tag: return
    _verlauf_tag = int(alter)
    var m:= massen()
    verlauf.append([_verlauf_tag, snappedf(m.blatt, 0.01), snappedf(m.stamm, 0.01), snappedf(m.wurzel, 0.01), snappedf(m.bluete, 0.01), snappedf(thc_jetzt(), 0.01), snappedf(GrowTerpene.summe(terpene()), 0.01), snappedf(plage, 0.001)])
    if verlauf.size() > 400: verlauf.pop_front()

func haltung() -> float:
    if not lebt(): return -1.0
    if saft < 0.45: return - clampf((0.45 - saft) * 3.0, 0.2, 1.0)
    if nass > 0.8: return -0.45
    return clampf((spalt - 0.35) * 1.5, -0.1, 1.0) * clampf(1.0 - mangel - brand - vpd_stress, 0.0, 1.0)

func bremse() -> Dictionary: return _bremse
func geruch() -> float: return gen("geruch") * (0.05 + clampf(bluete, 0, 1.2) * wuchs) if lebt() else 0.0
func ec_soll() -> float: return (0.7 if alter < 2.0 else (lerpf(1.0, 1.5, clampf(wuchs * 1.6, 0, 1)) if bluete <= 0.0 else (1.9 if bluete < 0.85 else 1.2))) * substrat.ec_faktor


func probleme() -> Array:
    var l: = []
    if not substrat.tank: _dazu(l, "Durst", 24.0 - wasser, 1.0, 10.0, 20.0)
    elif wasser <= 0.0: l.append(["Tank leer", 3])
    _dazu(l, "Staunässe", nass, 0.8, 1.3, 2.0)
    var r: = raum()
    if r: _dazu(l, "Hitzestress", r.kronen_temp(), 29.5, 31.5, 34.0)
    if echt():
        _dazu(l, "pH zu hoch" if ph > substrat.ph_max else ("pH zu niedrig" if ph < substrat.ph_min else "Zu wenig " + GrowBiologie.STOFFE[fehlt()].name), mangel, 0.15, 0.35, 0.6)
        _dazu(l, "Überdüngt" if ec_wirkt() > ec_soll() * 1.5 else "Verbrannte Spitzen", brand, 0.15, 0.35, 0.6)
        _dazu(l, "Lichtstress", lichtstress, 0.05, 0.28, 0.5)
        # Botanisch zählt, ob es der Pflanze schadet. Ein bisschen Salz ist in jedem gedüngten Topf.
        if botanisch(): _dazu(l, "Salz im Topf: spülen", ec_last(), 4.5, 6.0, 8.5)
        else: _dazu(l, "Salz im Topf: spülen", salz, 0.5, 0.9, 1.4)
        if substrat.lebt: _dazu(l, "Bodenleben schwach", 0.4 - bodenleben, 0.01, 0.15, 0.28)
        if r and bluete < 1.0 and r.licht_an() and vpd_stress > 0.12:
            var so: = r.vpd_soll()
            _dazu(l, "Luft zu trocken (VPD)" if r.vpd() > so[1] else "Luft zu feucht (VPD)", vpd_stress, 0.12, 0.5, 0.85)
        if geschlecht_bekannt and not weiblich: l.append(["Männchen", 3])
        if zwitter: l.append(["Zwitter", 3])
    else: _dazu(l, "Braucht Dünger", 22.0 - naehrstoffe, 1.0, 10.0, 18.0)
    # Krankheiten. Das Viroid sieht man nur, wenn die Sorte es zeigt.
    for id in infekt:
        var e: Dictionary = infekt[id]
        var sicht: bool = GrowSeuche.sieht_man(id, e, _zeigt_seuche())
        if sicht or e.get("bekannt", false):
            var st: float = e.get("staerke", 0.0)
            _dazu(l, GrowSeuche.ARTEN[id].name, st, 0.05, 0.3, 0.6)
    # Schädlinge, jeder mit eigener Zahl.
    for id in befall:
        var z: float = befall[id].get("zahl", 0.0)
        # Unter 12 % sieht man nichts, wenn man nicht gezielt nachsieht.
        if entdeckt.has(id) or z > 0.12: _dazu(l, GrowPlage.ARTEN[id].name, z, 0.01, 0.25, 0.55)
    if topf_liter < 5: _dazu(l, "Topf zu klein", wuchs, 0.2, 0.26, 0.29)
    l.sort_custom(func(a, b): return a[1] > b[1])
    return l

func _dazu(l: Array, t: String, v: float, a: float, b: float, c: float) -> void:
    if v >= a: l.append([t, 3 if v >= c else (2 if v >= b else 1)])

# Ob diese Pflanze die Viroid-Zeichen überhaupt zeigt. Etwa ein Drittel tut es.
func _zeigt_seuche() -> bool: return (saat % 3) == 0

func fehlt() -> String:
    var k:= "n"
    for q in speicher: if (1.0 - float(speicher[q])) * GrowBiologie.STOFFE[q].verlust > (1.0 - float(speicher[k])) * GrowBiologie.STOFFE[k].verlust: k = q
    return k

const DEUTUNG: = {"Durst": ["Alle Blätter hängen, der Topf ist leicht.", "Sie verdunstet mehr, als die Wurzeln finden.", "Gießen, bis unten etwas rausläuft."], 
                "Tank leer": ["Alles hängt.", "Die Wurzeln hängen trocken.", "Tank füllen."], 
                "Staunässe": ["Die Blätter hängen, obwohl der Topf schwer ist.", "Nasse Erde hat keine Luft. Die Wurzeln ersticken.", "Nicht gießen, bis der Topf leicht wird."], 
                "Hitzestress": ["Blattränder rollen sich nach oben.", "Über 30 Grad schafft sie weniger, und das Aroma verfliegt.", "Lampe höher, Abluft hoch."], 
                "Überdüngt": ["Verbrannte Spitzen, die Blätter sind dunkel und krallen nach unten.", "Zu viel Salz im Topf, sie bekommt kaum noch Wasser.", "Mit klarem Wasser durchspülen."], 
                "Verbrannte Spitzen": ["Die Spitzen oben sind braun oder bleich.", "Zu viel Licht oder Wind auf einer Stelle.", "Lampe höher oder Ventilator schwächer."], 
                "Lichtstress": ["Neue Blätter kommen glatt und mit einem Finger, die Blüte stockt.", "In der Nacht kommt Licht an die Pflanze. Sie kann männliche Blüten bilden.", "Zelt nachts zu lassen, Lücken abkleben."], 
                "Schimmel": ["Graues Polster in der Knospe, einzelne Blätter lassen sich herausziehen.", "Knospenfäule. Sie liebt feuchte Luft und dicke Knospen.", "Befallenes großzügig wegschneiden, Luft unter 50 %."], 
                "Mehltau": ["Weißer Staub auf den Blättern.", "Ein Pilz. Er mag stehende Luft und warme Tage mit feuchten Nächten.", "Einsprühen und Luft bewegen."], 
                "Wurzelfäule": ["Sie hängt trotz Wasser, die Wurzeln sind braun und riechen.", "Warmes Wasser ohne Luft.", "Pumpe an, Wasser unter 22 Grad."], 
                "Salz im Topf: spülen": ["Weiße Ränder an der Erde, braune Spitzen.", "Düngersalz sammelt sich.", "Durchspülen, bis unten klares Wasser kommt."], 
                "Bodenleben schwach": ["Sie wird blasser.", "Pilze und Bakterien füttern sie, und davon sind zu wenige da.", "Komposttee, mulchen, nicht austrocknen lassen."], 
                "Luft zu trocken (VPD)": ["Die Blätter falten sich längs wie ein Boot.", "Sie macht die Spaltöffnungen zu, um Wasser zu sparen. Dann kommt auch kein CO2 rein.", "Befeuchten oder etwas kühler."], 
                "Luft zu feucht (VPD)": ["Weiche, große Blätter, kaum Durst.", "Sie verdunstet nichts, also zieht sie auch keine Nahrung hoch.", "Lüften, entfeuchten."], 
                "Männchen": ["Kleine Kugeln statt weißer Fäden.", "Männliche Pflanze.", "Raus damit, oder absichtlich Pollen sammeln."], 
                "Zwitter": ["Gelbe Bananen in der Knospe.", "Zu viel Stress. Sie bestäubt sich selbst.", "Früh ernten. Die Samen werden fast alle weiblich."], 
                "Topf zu klein": ["Sie wächst nicht mehr weiter.", "Die Wurzeln drehen sich im Kreis.", "Umtopfen."]}

# Was man sieht, warum, und was hilft. Für Krankheiten und Schädlinge aus deren Tabellen.
func _seuche_text(t: String) -> Array:
    for id in GrowSeuche.ARTEN: if GrowSeuche.ARTEN[id].name == t: return [GrowSeuche.ARTEN[id].sieht, GrowSeuche.ARTEN[id].grund, GrowSeuche.ARTEN[id].tu]
    for id in GrowPlage.ARTEN: if GrowPlage.ARTEN[id].name == t: return [GrowPlage.ARTEN[id].sieht, GrowPlage.ARTEN[id].grund, GrowPlage.ARTEN[id].tu]
    return []

func zeichen() -> Array:
    var l:= []
    var r:= raum()
    for x in probleme():
        var t: String = x[0]
        var z:= {"stufe": x[1], "sieht": t, "grund": "", "tu": ""}
        var erde:= not substrat.id in ["coco", "hydro"]
        if t.begins_with("Zu wenig") or t.begins_with("pH"):
            var st: Dictionary = GrowBiologie.STOFFE[fehlt()]
            z.sieht = st.sieht
            z.grund = st.grund if t.begins_with("Zu wenig") else ("Der pH ist zu hoch (%.1f). %s ist zwar da, kommt aber nicht in die Wurzel." if t.ends_with("hoch") else "Der pH ist zu niedrig (%.1f). %s kommt nicht in die Wurzel.") % [ph, st.name]
            z.tu = ("Mehr Dünger ins Gießwasser." if not substrat.lebt else "Komposttee geben, das Bodenleben füttert sie.") if t.begins_with("Zu wenig") else "Ein paar Mal mit pH %.1f gießen." % substrat.ph_ideal
            if fehlt() == "ca" and r and r.vpd() < 0.5: z.tu = "Die Luft ist zu feucht, sie zieht kein Wasser. Lüften oder entfeuchten."
        else:
            var e: Array = DEUTUNG.get(t, _seuche_text(t))
            if not e.is_empty(): z.merge({"sieht": e[0], "grund": e[1], "tu": e[2]}, true)
        l.append(z)
    return l



# Gießen. menge ist in Prozent des Topfes, damit alter Spielcode weiterläuft.
# Im botanischen Modus werden daraus echte Liter.
func giesse(menge:= 40.0, wasser_ph:= 6.5, wasser_ec:= 0.0) -> void :
    if menge <= 0.0 or substrat.tank: return
    if botanisch() and boden:
        var liter: float = menge / 100.0 * boden.nutzbar()
        var d: Dictionary = boden.giesse(liter, wasser_ph, wasser_ec, _duenger_aus_ec(wasser_ec, liter))
        drain = {"menge": float(d.ablauf) / maxf(boden.nutzbar(), 0.01) * 100.0, "ph": boden.ph, "ec": boden.ec()} if float(d.ablauf) > 0.01 else {}
        _uebernimm_boden()
        zeichne()
        return
    var alt:= maxf(wasser, 5.0)
    var ueber:= maxf(0.0, wasser + menge - 100.0)
    wasser = minf(100.0, wasser + menge)
    drain = {"menge": ueber, "ph": lerpf(wasser_ph, ph, 0.5), "ec": lerpf(wasser_ec, ec_wirkt(), 0.6)} if ueber > 0.5 else {}
    if echt() and substrat.salz > 0.0: salz = maxf(0.0, salz + wasser_ec * menge / 100.0 * 0.07 * substrat.salz - salz * minf(ueber / 28.0, 0.85))
    if substrat.lebt and wasser_ec > 1.2: bodenleben = maxf(0.0, bodenleben - (wasser_ec - 1.0) * 0.1 * menge / 40.0)
    var a:= menge / (alt + menge)
    ph = lerpf(ph, wasser_ph, a * 0.8)
    ec = lerpf(ec, wasser_ec, a * 0.6)
    zeichne()
func duenge(menge:= 30.0) -> void :
    if botanisch() and boden:
        # Trockendünger: 10 "Punkte" entsprechen etwa 1 g NPK 16-8-16 auf 11 Liter Erde.
        var g: float = menge / 10.0 * boden.liter / 11.0 * 1000.0
        for e in {"n": 0.16, "p": 0.035, "k": 0.13, "ca": 0.05, "mg": 0.02, "s": 0.05, "fe": 0.002}: boden.naehr[e] = float(boden.naehr[e]) + g * {"n": 0.16, "p": 0.035, "k": 0.13, "ca": 0.05, "mg": 0.02, "s": 0.05, "fe": 0.002}[e]
        _uebernimm_boden()
        return
    naehrstoffe = minf(100.0, naehrstoffe + menge)
    ec += menge * 0.02

# Mulch auflegen: hält Wasser und füttert das Bodenleben.
func mulche() -> void :
    gemulcht = true
    if boden: boden.mulchen()
    zeichne()
func komposttee() -> void :
    if botanisch() and boden:
        boden.giesse(boden.nutzbar() * 0.12, 6.5, 0.4, {"n": 12.0, "p": 5.0, "k": 18.0, "ca": 8.0, "mg": 3.0, "s": 3.0, "fe": 0.5})
        boden.organik.n = float(boden.organik.n) + 25.0 * boden.liter
        boden.leben = minf(1.0, boden.leben + 0.15)
        _uebernimm_boden()
        return
    for k in speicher: speicher[k] = minf(1.0, float(speicher[k]) + 0.08)
    if substrat.lebt: bodenleben = minf(1.0, bodenleben + 0.3)
    else: ec += 0.15
    wasser = minf(100.0, wasser + 12.0)
func _belaste(x: float) -> void : stress = minf(1.0, stress + x * b("stress"))
func toppe(trieb: = 0) -> bool:
    if botanisch() and bau:
        if not lebt() or bluete > 0.08: return false
        if not bau.toppe(trieb): return false
        triebe = bau.triebe_lebend()
        _belaste(0.3)
        zeichne()
        return true
    if not lebt() or bluete > 0.05 or wuchs < 0.18 or triebe >= int(b("triebe", 8.0)): return false
    triebe = mini(int(b("triebe", 8.0)), triebe * 2)
    _belaste(0.35)
    zeichne()
    return true
func binde_runter(trieb: = -1, winkel: = 0.8) -> bool:
    if botanisch() and bau:
        if not lebt(): return false
        if not (bau.binde(winkel) > 0 if trieb < 0 else bau.biege(trieb, winkel)): return false
        gebunden = true
        _belaste(0.1)
        zeichne()
        return true
    if gebunden or wuchs < 0.2 or bluete > 0.2: return false
    gebunden = true
    _belaste(0.15)
    zeichne()
    return true
# Scrog: ein waagerechtes Netz über dem Topf. Wer hindurchwächst, wird darunter zurückgezogen und
# in die nächste freie Masche geführt, jeden Tag, bis der Stretch vorbei ist.
# hoch: Meter über der Erde. masche: Weite in Metern. kante: Länge des Netzes, 0 = der ganze Platz.
func spanne_netz(hoch:= 0.25, masche:= 0.08, kante:= 0.0) -> bool:
    if not lebt() or bau == null: return false
    bau.spanne_netz(hoch, masche, kante)
    if netz_gut >= 0.0: bau.netz_guete = clampf(netz_gut, 0.0, 1.0)
    gebunden = true
    _schluessel = ""
    zeichne()
    return true
func nimm_netz_ab() -> void:
    if bau: bau.netz_ab()
    _schluessel = ""
    zeichne()
# Alle drei Tage nachbinden, wie man es bei LST macht.
func lst(an:= true) -> bool:
    if bau == null or not lebt(): return false
    bau.lst_dauer = an
    # Eine junge Pflanze ist noch zu klein. Sobald sie sieben Knoten hat, geht es von selbst los.
    return binde_runter() if an and bau.t_nr[0] >= 7 else true
# Alles wieder frei: Schnüre ab, Netz ab. Was verholzt ist, bleibt krumm.
func lass_frei() -> void:
    if bau == null: return
    bau.lst_dauer = false
    bau.netz_ab()
    GrowHaltung.loese(bau)
    gebunden = false
    _schluessel = ""
    zeichne()
# "frei", "lst" oder "netz"
func form() -> String: return "frei" if bau == null else ("netz" if bau.netz_h > 0.0 else ("lst" if bau.lst_dauer else "frei"))
func netz_voll() -> float: return bau.netz_voll() if bau else 0.0

# anteil 0..0.8: wie viel vom Laub runter soll. Genommen wird, was im Schatten hängt.
func entlaube(anteil: = 0.0) -> void :
    if botanisch() and bau:
        var n: int = bau.entlaube(anteil if anteil > 0.0 else 0.3)
        if n > 0:
            entlaubt += 1
            _belaste(0.12 + 0.0015 * n)
            zeichne()
        return
    entlaubt += 1
    _belaste(0.18 * entlaubt)
    zeichne()

# Supercropping: den Trieb innen weich drücken und umlegen. trieb -1 nimmt den höchsten.
func knicke(trieb: = -1) -> bool:
    if botanisch() and bau:
        if not lebt() or bluete > 0.3 or bau.knoten_zahl() < 8: return false
        var t: = trieb
        if t < 0:
            var hoch: = -1.0
            for i in bau.k_trieb.size():
                var q: int = bau.k_trieb[i]
                if bau.t_leben[q] == 1 and bau.t_nr[q] >= 4 and bau.knoten_hoehe(i) > hoch:
                    hoch = bau.knoten_hoehe(i)
                    t = q
        if t < 0 or not GrowHaltung.knicke(bau, t): return false
        geknickt += 1
        _belaste(0.3)
        zeichne()
        return true
    if not lebt() or geknickt >= 2 or wuchs < 0.3 or bluete > 0.15: return false
    geknickt += 1
    _belaste(0.3)
    zeichne()
    return true

func putze_unten() -> bool:
    if botanisch() and bau:
        if not lebt() or lolli: return false
        # Die untersten Triebe raus, die sowieso kein Licht sehen.
        var ab: = []
        for t in bau.t_leben.size():
            if t == 0 or bau.t_leben[t] == 0: continue
            var hell: = 0.0
            for i in bau.k_trieb.size(): if bau.k_trieb[i] == t: hell = maxf(hell, bau.k_licht[i])
            ab.append([t, hell])
        ab.sort_custom(func(x, y): return x[1] < y[1])
        for n in mini(3, ab.size() / 2): bau.schneide_trieb(ab[n][0])
        lolli = true
        triebe = bau.triebe_lebend()
        _belaste(0.18)
        zeichne()
        return true
    if not lebt() or lolli or wuchs < 0.35 or bluete > 0.35: return false
    lolli = true
    _belaste(0.2)
    zeichne()
    return true

func schwazze() -> bool:
    if botanisch() and bau:
        if not lebt() or schwazz >= 2 or not kann_schwazzen(): return false
        bau.entlaube(0.85)
        schwazz += 1
        _belaste(0.5)
        zeichne()
        return true
    if not lebt() or schwazz >= 2 or not kann_schwazzen(): return false
    schwazz += 1
    entlaubt = maxi(entlaubt, 1)
    _belaste(0.5)
    zeichne()
    return true
func kann_schwazzen() -> bool: return bluete > 0.0 and (schwazz == 0 and bluete < 0.14 or schwazz == 1 and bluete > 0.28 and bluete < 0.48)
func topfe_um(liter: float) -> void :
    wurzel = clampf(wurzel * maxf(0.35, topf_liter / maxf(liter, 0.1)), 0.05, 1.0)
    topf_liter = liter
    if boden: boden.umtopfen(liter)
    if bau and standflaeche <= 0.0: bau.flaeche = _topfflaeche()
    salz *= 0.5
    _belaste(0.25)
    zeichne()

func bestaeube(von: GrowSorte, von_zwitter:= false, erbgut: = {}) -> bool:
    if not lebt() or not weiblich or samen or bluete <= 0.05 or bluete >= 0.9: return false
    samen = true
    samen_reif = 0.0
    samen_weiblich = von_zwitter
    vater = von
    vater_genom = erbgut if not erbgut.is_empty() else (von.erbgut() if von else {})
    # Pollen trägt das Viroid weiter.
    for id in infekt.keys(): pass
    bestaeubt.emit(von)
    return true

func pollen() -> GrowSorte: return GrowSorte.von_genom(sorte, genom, sorte.name) if lebt() and not weiblich and bluete > 0.38 else null
var vater_genom: = {}
func behandle(mittel: = "spray") -> float:
    var w: = GrowPlage.behandle(befall, helfer, mittel)
    rueckstand = clampf(rueckstand + GrowPlage.rueckstand(mittel), 0.0, 1.0)
    for id in infekt.keys():
        if GrowSeuche.ARTEN[id].heilbar: infekt[id].staerke = maxf(0.0, float(infekt[id].staerke) - 0.4 * b("behandeln"))
    mehltau = maxf(0.0, mehltau - 0.4 * b("behandeln"))
    plage = GrowPlage.druck(befall)
    if plage <= 0.02: plage_name = ""
    return w

# Nachsehen: Blätter umdrehen, Leimtafeln kontrollieren. Je genauer, desto eher findet man etwas.
# Gibt zurück, was neu gefunden wurde.
func scoute(genauigkeit: = 0.8) -> Array:
    var neu_gefunden: = []
    for id in befall:
        if entdeckt.has(id): continue
        var z: float = befall[id].get("zahl", 0.0)
        # Viele Tiere findet jeder, wenige nur, wer wirklich sucht.
        var chance: = clampf(genauigkeit * (0.35 + 4.0 * z), 0.0, 0.98)
        if GrowPlage.ARTEN[id].wo == "erde": chance *= 0.65
        if randf() < chance:
            entdeckt[id] = true
            neu_gefunden.append(id)
    # Sichtbare Krankheiten fallen beim Durchgehen auf.
    for id in infekt:
        if GrowSeuche.sieht_man(id, infekt[id], _zeigt_seuche()) and not infekt[id].get("bekannt", false):
            infekt[id].bekannt = true
            neu_gefunden.append(id)
    return neu_gefunden

# Nützlinge ausbringen. Sie fressen über Tage, wirken also nicht sofort.
func setze_nuetzlinge(art: String, menge: = 1.0) -> void: GrowPlage.setze_nuetzling(helfer, art, menge)

# Ein Schädling kommt dazu, von außen oder von der Nachbarin.
func bekomme_plage(id: String, menge: = 0.03) -> void:
    if not GrowPlage.ARTEN.has(id): return
    var b: Dictionary = befall.get(id, {"zahl": 0.0, "eier": 0.0, "resistenz": 0.0})
    b.zahl = clampf(float(b.zahl) + menge, 0.0, 1.0)
    befall[id] = b
    plage_name = GrowPlage.ARTEN[id].name
    plage = GrowPlage.druck(befall)

# Eine Krankheit kommt dazu. Beim Viroid merkt man davon erst mal nichts.
func bekomme_seuche(id: String, staerke: = 0.02) -> bool:
    if not GrowSeuche.ARTEN.has(id) or infekt.has(id): return false
    if id == "mehltau" and mehltaufest(): return false
    infekt[id] = GrowSeuche.neu(id, staerke)
    return true

# Ein Test auf das Viroid. Kostet im Spiel Geld und ein Blatt.
func teste_auf(id: = "hlvd") -> bool:
    var da: = infekt.has(id) and GrowSeuche.teste(infekt[id])
    if da: infekt[id].bekannt = true
    if infekt.has(id): infekt[id].getestet = true
    return da

func schneide_steckling(werkzeug = null) -> GrowPflanze:
    if botanisch() and bau:
        # Es braucht einen Seitentrieb mit mindestens drei Knoten. Der ist danach weg.
        var t: = -1
        for q in range(1, bau.t_leben.size()): if bau.t_leben[q] == 1 and bau.t_nr[q] >= 3 and (t < 0 or bau.t_nr[q] < bau.t_nr[t]): t = q
        if t < 0 or bluete > 0.05 or not lebt(): return null
        bau.schneide_trieb(t)
        zeichne()
    elif wuchs < 0.25 or bluete > 0.1 or not lebt(): return null
    var p:= GrowPflanze.new()
    p.sorte = sorte
    p.realismus = realismus
    p.steckling = true
    p.weiblich = weiblich
    p.genom = genom.duplicate(true)
    p.pheno = pheno.duplicate()
    p.topf_liter = 1.0
    p.wurzel = 0.02
    p.saat = saat
    # Ein Steckling nimmt alles mit, was die Mutter hat. Genau so läuft das Viroid durch einen Betrieb.
    for id in infekt:
        if randf() < GrowSeuche.weg(id, "steckling"): p.infekt[id] = GrowSeuche.neu(id, float(infekt[id].staerke))
    if werkzeug != null:
        for id in werkzeug.steckt_an(): p.bekomme_seuche(id, 0.02)
        werkzeug.benutze_an(infekt)
    stress = minf(1.0, stress + 0.12)
    return p


func ernte() -> GrowErnte:
    if not lebt() or not weiblich or bluete < 0.5: return null
    var e:= GrowErnte.new()
    e.sorte = sorte
    e.gramm = ertrag()
    if botanisch() and bau:
        # Frisch geschnitten wiegt sie das Vierfache: der Rest ist Wasser.
        e.trockenmasse = ertrag() * (1.0 - GrowErnte.LAGER)
        e.wasser_anteil = GrowErnte.FRISCH
        e.gramm = e.gewicht()
    e.qualitaet = guete()
    e.samen = samen
    e.thc = thc_jetzt()
    e.aroma = clampf(aroma, 0.1, 1.0)
    e.terpene_frisch = terpene()
    e.massen = massen()
    e.pheno = pheno.duplicate()
    e.pheno["harz"] = float(e.pheno.get("harz", 1.0)) * b("harz") * (1.02 if dunkel >= 30.0 else 1.0) * (1.0 + 0.1 * trockenreiz) * GrowSeuche.faktor(infekt, "harz")
    e.genom = genom.duplicate(true)
    e.cbd = cbd_jetzt()
    e.rueckstand = rueckstand
    e.reife = clampf(bluete, 0.0, 1.3)
    if samen:
        e.vater = vater if vater else sorte
        e.vater_genom = vater_genom.duplicate(true) if not vater_genom.is_empty() else {}
        e.samen_zahl = int(clampf(wuchs * bluete, 0.2, 1.0) * randf_range(25, 60) * clampf((samen_reif - 0.35) / 0.45, 0.15, 1.0))
        e.samen_weiblich = samen_weiblich
    queue_free()
    return e

func ertrag() -> float:
    if botanisch() and bau:
        # Kein Ertragswert mehr: Das ist die Summe dessen, was wirklich gewachsen ist.
        var k: float = bau.knospen_masse()
        # Knospen haben am Ende 11,5 % Restfeuchte, das wiegt mit. Krankheiten und
        # Schädlinge haben schon beim Wachsen gebremst und zählen hier nicht noch einmal.
        k *= (1.0 - schimmel) / (1.0 - GrowErnte.LAGER)
        if samen: k *= 0.72
        return k * b("ertrag")
    var g:= gen("ertrag") * pow(clampf(wuchs, 0, 1.3), 1.3) * GrowBiologie.ertrag_licht(_dosis) * (0.4 + 0.6 * gesund)
    g *= 0.86 + 0.06 * mini(triebe, 5)
    var r:= raum()
    if netz_gut >= 0.0: g *= lerpf(1.04, 1.3, netz_gut) * (1.03 if gebunden else 1.0)
    elif gebunden or r and r.netz: g *= 1.14 if not (gebunden and r and r.netz) else 1.22
    g *= 1.0 + 0.04 * geknickt + (0.01 if lolli else 0.0) + 0.05 * schwazz
    g *= b("ertrag") * (1.0 - faeule * 0.5) * GrowSeuche.faktor(infekt, "ertrag") * (1.0 - GrowPlage.druck(befall) * 0.35)
    if entlaubt == 1: g *= 1.05
    elif entlaubt > 2: g *= 0.85
    if samen: g *= 0.65
    return g * clampf(remap(bluete, 0.6, 1.0, 0.55, 1.0), 0.4, 1.0) * (1.0 - schimmel)
func guete() -> float:
    var f:= clampf(remap(bluete, 0.7, 1.0, 0.6, 1.0), 0.5, 1.0) if bluete < 1.0 else clampf(remap(bluete, 1.2, 1.6, 1.0, 0.7), 0.7, 1.0)
    return clampf((qualitaet * f + substrat.guete * (bodenleben if substrat.lebt else 1.0) + (0.05 if lolli else 0.0) + (0.01 if dunkel >= 30.0 else 0.0) - maxf(0.0, 0.85 - aroma) * 0.25 - mehltau * 0.4) * GrowSeuche.faktor(infekt, "guete") * b("guete") * (0.55 if samen else 1.0) * (1.0 - schimmel * 0.6), 0.05, 1.0)


func _schritt(m: float) -> void :
    if not lebt(): return
    if botanisch():
        _schritt_botanisch(m)
        return
    var d:= m / 1440.0
    var r:= raum()
    var o:= r.to_local(global_position) if r else Vector3.ZERO
    var an:= r != null and r.licht_an()
    var l:= r.lichtstaerke(o.x, o.z) if an else 0.0
    if r == null:
        var h: float = get_node("/root/GrowZeit").stunde()
        an = h > 8 and h < 18
        l = 0.3 if an else 0.0
    var temp:= r.kronen_temp() if r else 20.0
    var rf:= r.feuchte if r else 52.0
    var luft:= r.luftbewegung() if r else 1.0
    alter += d
    dunkel = 0.0 if an else dunkel + m / 60.0
    var war:= wasser
    var ppm:= r.co2_ppm() if r else 420.0
    var mol:= (r.ppfd(o.x, o.z) if r else 140.0) if an else 0.0
    var v_luft:= r.vpd() if r else 1.0

    var liefert:= clampf(wasser / 22.0, 0.0, 1.0) * clampf(1.15 - faeule, 0.1, 1.0) * (0.55 if nass > 1.2 else 1.0) * clampf(wurzel * 6.0 + 0.4, 0.4, 1.0)
    if steckling and wurzel < 0.12: liefert = minf(liefert, clampf(rf / 75.0, 0.4, 1.0))
    saft = lerpf(saft, clampf(liefert * (1.0 - maxf(0.0, v_luft * spalt - 1.5) * 0.35), 0.0, 1.0), clampf(m / 50.0, 0.0, 1.0))
    spalt = GrowBiologie.spalt(v_luft, saft, an, ppm)
    var fv:= 1.0
    var zug:= 1.0
    if echt() and r:
        var so:= r.vpd_soll()
        zug = clampf(v_luft / 1.1 * (0.45 + 0.55 * spalt if an else 1.0), 0.55, 1.7)
        var weg:= maxf(maxf(so[0] - v_luft, 0.0) / 0.45, maxf(v_luft - so[1], 0.0) / 0.9)
        if an:
            vpd_stress = lerpf(vpd_stress, clampf(weg, 0.0, 1.0), clampf(d * 6.0, 0.0, 1.0))
            fv = 1.0 - 0.28 * clampf(weg, 0.0, 1.0)
    _verbrauch = (12.0 + (62.0 if echt() else 40.0) * wuchs) * (1.25 if an else 0.55) * (1.0 + maxf(0, temp - 24) * 0.05) * (2.0 if topf_liter < 5 else 11.0 / clampf(topf_liter, 11.0, 40.0)) * substrat.trocknet * zug * (0.8 if gemulcht else 1.0) * b("durst") / 1440.0
    if substrat.tank: _hydro(m, r, an)
    else:
        wasser = maxf(0.0, wasser - m * _verbrauch)
        nass = clampf(nass + (d * substrat.naesse if wasser > (80.0 if echt() else 95.0) else - d * 1.5), 0.0, 3.0)
    if bluete > 0.62 and bluete < 1.0 and wasser < 26.0 and wasser > 7.0: trockenreiz = minf(1.0, trockenreiz + d * 0.9)
    wurzel = minf(1.0, wurzel + d * 0.15 * clampf(1.0 - faeule, 0.0, 1.0))
    var fw:= wasser / 18.0 if wasser < 18 else (0.55 if nass > 1.0 else 1.0)
    var fn:= 1.0
    if echt():
        if not substrat.tank: ec = maxf(0.0, ec - d * (0.05 + 0.3 * wuchs) * clampf((war - wasser) / maxf(d * 12.0, 0.0001), 0.0, 1.0))
        if substrat.puffer > 0.0: ph = lerpf(ph, substrat.ph_ideal, clampf(d * substrat.puffer, 0.0, 1.0))
        var v:= ec_wirkt() / ec_soll()
        if substrat.lebt:
            var wohl:= wasser > 32.0 and wasser < 88.0 and temp > 14.0 and temp < 30.0
            bodenleben = clampf(bodenleben + d * (0.09 if wohl else -0.16) * (b("bodenleben") if wohl else 1.0) * (1.4 if gemulcht else 1.0) - d * 0.075 * wuchs * 20.0 / clampf(topf_liter, 8.0, 60.0), 0.0, 1.0)
            v = maxf(v if v > 1.5 else 0.0, 0.25 + bodenleben * 1.1)
        if v > 1.7: fn = maxf(0.25, 1.0 - (v - 1.7) * 0.7)

        var kraft:= clampf(1.1 - faeule, 0.05, 1.0) * clampf((temp - 6.0) / 10.0, 0.25, 1.0)
        var rauf:= clampf(v_luft / 0.55, 0.35, 1.0)
        mangel = 0.0
        for k in speicher:
            var da:= (0.2 + 0.8 * clampf(v / 0.6, 0.0, 1.0)) * lerpf(1.0, GrowBiologie.ph_kommt_an(k, ph, not substrat.id in ["coco", "hydro"]), 0.3 if substrat.lebt else 1.0) * kraft * (rauf if k == "ca" else 1.0)
            if war <= 0.0: da = minf(da, float(speicher[k]))
            speicher[k] = move_toward(float(speicher[k]), minf(1.0, da * 1.15), d * (0.42 if da > float(speicher[k]) else 0.16 + 0.22 * wuchs))
            mangel = maxf(mangel, (1.0 - float(speicher[k])) * GrowBiologie.STOFFE[k].verlust / 0.72)
        brand = move_toward(brand, maxf(1.0 - fn if v > 1.7 else 0.0, maxf(r.verbrennung(o.x, o.z), 0.38 if r.windbrand() else 0.0) if r and an else minf(brand, 0.9)), d * 0.4)
    else:
        naehrstoffe = maxf(0.0, naehrstoffe - d * 15.0 * (0.25 + 0.75 * wuchs))
        mangel = 0.0 if naehrstoffe > 18 else (1.0 - naehrstoffe / 18.0) * 0.6
    var fk:= GrowBiologie.temperatur(temp, ppm)
    if an: aroma = lerpf(aroma, GrowBiologie.aroma_waerme(temp), clampf(d * (0.35 if bluete > 0.4 else 0.0), 0.0, 1.0))
    stress = maxf(0.0, stress - d * 0.7)
    var schaedlinge: = GrowPlage.druck(befall)
    var pflege:= clampf(minf(fw, minf(fk, 1.0 - maxf(mangel, brand) * 0.75)) * (1.0 - maxf(plage, schaedlinge) * 0.6) * (1.0 - mehltau * 0.35) * (1.0 - minf(stress, 0.7)) * (1.0 - faeule * 0.8) * GrowSeuche.faktor(infekt, "wuchs"), 0.03, 1.0)
    var grenze:= 0.3 if topf_liter < 5 else (1.12 if substrat.tank else 1.0 + clampf((topf_liter - 11.0) * 0.008, 0.0, 0.14))
    var schub:= substrat.wuchs * b("wuchs") * fv * (lerpf(0.94, 1.03, wurzel) if wurzel >= 0.12 else 0.12) * (GrowBiologie.co2(ppm) if l > 0.7 else 1.0)
    var lang:= r.tageslaenge() if r else 24.0
    var kurz:= r != null and lang <= sorte.tag_max
    if an: _merke_bremse(l, mol, fk, fw, fv, ppm)
    if auto(): kurz = alter > 5.0
    elif not echt(): kurz = kurz or wuchs > 0.62
    if alter < 1.5 and not steckling: wuchs = minf(0.06, wuchs + d * 0.02 * pflege)
    elif bluete <= 0.0:
        if an: wuchs = minf(grenze, wuchs + m / 1080.0 * 1.08 * gen("wuchs") * schub * wuchs * (1.0 - wuchs / (grenze * 1.05)) * pflege * clampf(l, 0, 1.35))
        reiz = maxf(0.0, reiz + d * 2.2 * (GrowBiologie.bluehreiz(lang, sorte.tag_max) if echt() and not auto() else 1.0)) if kurz else maxf(0.0, reiz - d * 4.0)
        if reiz >= 1.0 and wuchs > 0.12: bluete = 0.001
    else:
        bluete_tag += d
        geschlecht_bekannt = geschlecht_bekannt or bluete > 0.15
        if bluete < 0.35: wuchs = minf(grenze * 1.1, wuchs + d * 0.5 * schub * wuchs * (1.0 - wuchs / (grenze * 1.2)) * pflege)
        if kurz or bluete > 0.85: bluete = minf(1.6, bluete + d / maxf(gen("bluete_tage") * zeitmassstab, 0.1) * (0.7 + 0.3 * pflege) * (GrowBiologie.reifetempo(lang) if echt() and not auto() else 1.0) * (0.92 if echt() and float(speicher.n) > 0.97 and ec_wirkt() > ec_soll() * 1.45 and bluete > 0.6 else 1.0))
        else:
            stress = minf(1.0, stress + d * 0.9)
            if bluete < 0.3: bluete = maxf(0.0, bluete - d * 0.05)
            if bluete <= 0.0: reiz = 0.0
        if samen: samen_reif = minf(1.0, samen_reif + d / maxf(gen("bluete_tage") * zeitmassstab * 0.55, 0.1))
        if an and bluete < 1.0: qualitaet = lerpf(qualitaet, pflege * lerpf(0.93, 1.0, fv) * (0.6 + 0.4 * (r.lampe.guete if r and r.lampe and r.licht == GrowRaum.Licht.LAMPE else 1.0)), clampf(m / 720.0 / maxf(gen("bluete_tage") * zeitmassstab, 0.1) * 1.6, 0, 1))
        if an:
            _lichtmittel = lerpf(_lichtmittel, l, clampf(d / 3.0, 0, 1))
            _dosis = lerpf(_dosis, mol * clampf(lang, 0.0, 18.0) / 12.0 * GrowBiologie.co2(ppm), clampf(d / 3.0, 0.0, 1.0))
        if echt(): _bluetenrisiko(d, r, an, rf, luft)
    _schaedlinge(d, temp, rf, luft)
    var schaden:= 0.0
    if wasser <= 0.0: schaden += 0.6 if echt() else 0.35
    if nass > 2.0: schaden += 0.2
    if faeule > 0.7: schaden += 0.3
    if maxf(plage, GrowPlage.druck(befall)) > 0.7: schaden += 0.25
    if maxf(mangel, brand) > 0.7: schaden += 0.12
    if temp > 38: schaden += 0.6
    gesund = clampf(gesund + (0.18 * pflege if schaden == 0.0 else - schaden) * d, 0.0, 1.0)
    rueckstand = maxf(0.0, rueckstand - d * 0.06)
    _seit_melden += m
    if _seit_melden >= 59.0:
        _seit_melden = 0.0
        _melde()
        _schreibe_verlauf()
    zeichne()

func _bluetenrisiko(d: float, r: GrowRaum, an: bool, rf: float, luft: float) -> void :
    if r and not an and r.leck() > 0.0 and bluete < 0.95:
        lichtstress = minf(1.0, lichtstress + d * r.leck())
        if lichtstress > 0.7: zwitter = true
    else: lichtstress = maxf(0.0, lichtstress - d * 0.06)
    if r and (( not weiblich and bluete > 0.38) or (zwitter and bluete > 0.6)):
        for p in r.pflanzen():
            if p != self or zwitter: p.bestaeube(sorte, weiblich, genom)
    if weiblich and bluete > 0.42:
        if schimmel <= 0.0:
            if randf() < d * maxf(0.0, rf - 60.0) / 16.0 * GrowBiologie.faeule_anfaellig(bluete) * (1.0 + mangel) * luft * (0.6 if entlaubt > 0 else 1.0) * (0.8 if lolli else 1.0) * b("schimmel") * (1.0 - clampf(gen("schimmelfest"), 0, 1)): schimmel = 0.06
        elif rf > 52: schimmel = minf(0.85, schimmel + d * 0.12 * clampf((rf - 48) / 15.0, 0, 1.5))
        elif rf < 46: schimmel = maxf(0.0, schimmel - d * 0.02)


func _hydro(m: float, r: GrowRaum, _an: bool) -> void :
    var d:= m / 1440.0
    var t: GrowTank = r.tank if r else null
    if t == null or t.liter < 0.5:
        wasser = maxf(0.0, wasser - d * 260.0)
        return
    wasser = 100.0
    nass = 0.0
    var l:= _verbrauch * m * 0.077
    var salze:= t.ec * t.liter
    t.nimm(l)
    if t.liter > 0.5: t.ec = maxf(0.0, (salze - l * ec_soll() * 0.95) / t.liter)
    ph = t.ph
    ec = t.ec
    if not echt(): return
    var luft:= t.pumpe and r.strom
    var gift:= (0.0 if luft else 0.9) + maxf(0.0, t.temp - 22.0) * 0.12 + (0.25 if t.kippt() else 0.0)
    faeule = clampf(faeule + d * (gift * b("faeule") if gift > 0.0 else -0.22), 0.0, 1.0)

func _merke_bremse(l: float, mol: float, fk: float, fw: float, fv: float, ppm: float) -> void :
    var q:= [["Licht", clampf(l / 1.15, 0.0, 1.0), "Mehr Lampe oder die Lampe tiefer (gerade %d µmol)." % mol], ["Temperatur", fk, "24 bis 29 Grad an den Kronen sind ideal."], ["Wasser", minf(clampf(fw, 0.0, 1.0), clampf(saft * 1.3, 0.0, 1.0)), "Topf anheben: leicht heißt gießen, schwer heißt warten."], ["Luft", fv, "Temperatur und Feuchte passen nicht zusammen (VPD)."], 
        ["Nahrung", 1.0 - maxf(mangel, brand) * 0.75, "Blätter ansehen: Mangel oder Überdüngung."], ["Wurzeln", clampf(1.0 - faeule, 0.0, 1.0) * clampf(wurzel * 1.6 + 0.35, 0.0, 1.0), "Wurzeln brauchen Luft und Platz."], ["Ruhe", 1.0 - minf(stress, 0.7), "Nach jedem Schnitt braucht sie ein, zwei Tage."]]
    q.sort_custom( func(a, c): return a[1] < c[1])
    _bremse = {"name": q[0][0], "wert": q[0][1], "tu": q[0][2]} if q[0][1] < 0.96 else ({"name": "CO2", "wert": 0.96, "tu": "Alles passt. Mehr ginge nur noch mit CO2."} if ppm < 700.0 else {"name": "Nichts", "wert": 1.0, "tu": "Schneller geht es nicht."})

func _schaedlinge(d: float, temp: float, rf: float, luft: float) -> void :
    if wuchs < 0.06: return
    var wasser_temp: float = 19.0
    var pumpe: = true
    var r: = raum()
    if r and r.tank:
        wasser_temp = r.tank.temp
        pumpe = r.tank.pumpe and r.strom
    # Krankheiten laufen weiter.
    var umwelt: = {"temp": temp, "feuchte": rf, "nass": nass, "wassertemp": wasser_temp, "luft": pumpe, "fest": mehltaufest()}
    for id in infekt.keys():
        GrowSeuche.waechst(id, infekt[id], d, umwelt)
        if float(infekt[id].staerke) <= 0.0 and GrowSeuche.ARTEN[id].heilbar: infekt.erase(id)
    # Pilze von außen.
    if echt() and not infekt.has("mehltau") and not mehltaufest():
        if randf() < d * 0.05 * luft * luft * (1.0 if rf > 55.0 and temp > 18.0 and temp < 28.0 else 0.15) * b("schimmel"): bekomme_seuche("mehltau", 0.05)
    # Alte Felder mitführen, damit vorhandener Spielcode weiterläuft.
    mehltau = float(infekt.get("mehltau", {}).get("staerke", 0.0))
    if infekt.has("pythium"): faeule = maxf(faeule, float(infekt.pythium.staerke))

    # Schädlingspopulationen.
    var laub_m2: float = laubflaeche()
    GrowPlage.schritt(befall, helfer, d, temp, rf, luft, laub_m2, topf_liter, clampf(maxf(nass, (wasser - 45.0) / 45.0), 0.0, 1.0))
    # Neuer Befall von außen. Trockene warme Luft holt Milben, nasse Erde holt Mücken.
    if befall.is_empty() and randf() < b("plage"):
        var n: = ""
        if echt() and nass > 0.8 and randf() < d * 0.3: n = "trauermuecken"
        elif rf < 45.0 and temp > 25.0 and randf() < d * 0.09 * luft * luft: n = "spinnmilben"
        elif temp > 19.0 and temp < 27.0 and randf() < d * 0.05: n = "blattlaeuse"
        elif randf() < d * 0.04 * luft * luft: n = "thripse"
        elif echt() and randf() < d * 0.012: n = "weisse_fliege"
        if n != "": bekomme_plage(n, 0.02)
    plage = GrowPlage.druck(befall)
    # Ab einem gewissen Punkt sieht es jeder, auch ohne zu suchen.
    for id in befall: if float(befall[id].get("zahl", 0.0)) > 0.3: entdeckt[id] = true
    if not befall.is_empty():
        var staerkste: = ""
        var hoch: = 0.0
        for id in befall:
            if float(befall[id].get("zahl", 0.0)) > hoch:
                hoch = float(befall[id].zahl)
                staerkste = id
        plage_name = GrowPlage.ARTEN[staerkste].name if staerkste != "" else ""
    else: plage_name = ""

func _melde() -> void :
    var p:= phase()
    if p != _phase:
        _phase = p
        phase_neu.emit(p)
        if p == "Erntefenster" and weiblich: erntereif.emit()
        if p == "Eingegangen": eingegangen.emit()
    var da:= {}
    for x in probleme():
        da[x[0]] = x[1]
        if x[1] > _gemeldet.get(x[0], 0): problem.emit(x[0], x[1])
    _gemeldet = da


func zeichne() -> void :
    if not sichtbar or not is_inside_tree(): return
    if bau != null:
        # Die Zeichnung hängt am Bau: Knoten, Laub, Knospen, Mangelbilder.
        var z: int = 0
        for i in bau.k_zeichen.size(): z += bau.k_zeichen[i] * (i + 1) + (3 if bau.k_mangel[i] > 0.5 else 0)
        var kb: = str(["b", bau.k_leben.size(), bau.t_leben.size(), int(log(maxf(bau.blattflaeche(), 0.0001)) * 12.0), int(log(maxf(bau.knospen_masse(), 0.05)) * 8.0), z, 
            int(clampf(saft, 0.0, 1.0) * 6.0), int(clampf(bluete, 0.0, 1.6) * 14.0), lebt(), grob, int(schimmel * 6.0), mit_topf, gemulcht, int(clampf(wasser, 0.0, 130.0) / 25.0), topf_liter, substrat.id, bau.haltung_nr, bau.netz_h, bau.netz_masche, nur_holz])
        if kb == _schluessel: return
        _schluessel = kb
        if _bild: _bild.free()
        _bild = GrowBild.baue(self)
        add_child(_bild)
        return
    var k:= str([int(wuchs * 26), int(bluete * 18), int(gesund * 5), wasser < 15, triebe, gebunden, entlaubt, int(mangel * 5), int(brand * 5), ceil(plage * 4), ceil(schimmel * 6), topf_liter, weiblich, int(wasser / 25), roundi(haltung() * 3.0), ceil(mehltau * 4), int(float(speicher.n) * 4), mit_topf, substrat.id, geknickt, lolli, schwazz, gemulcht])
    if k == _schluessel: return
    _schluessel = k
    if _bild: _bild.free()
    _bild = GrowBild.baue(self)
    add_child(_bild)


const FELDER:= ["alter", "wuchs", "bluete", "bluete_tag", "wasser", "naehrstoffe", "ph", "ec", "gesund", "qualitaet", "weiblich", "geschlecht_bekannt", "stress", "mangel", "brand", "nass", "schimmel", "plage", "plage_name", "lichtstress", "zwitter", "samen", "triebe", "gebunden", "entlaubt", "saat", "topf_liter", "realismus", "steckling", "feminisiert", "pheno", "_lichtmittel", "_phase", "wurzel", "salz", "bodenleben", "faeule", "geknickt", "lolli", "schwazz", "gemulcht", "dunkel", "speicher", "saft", "reiz", "trockenreiz", "aroma", "samen_reif", "samen_weiblich", "mehltau", "_dosis", "netz_gut", "rueckstand", "_bot_uhr", "spalt", "vpd_stress", "_verlauf_tag"]
func speichern() -> Dictionary:
    var d:= {"sorte": sorte.speichern(), "vater": vater.speichern() if vater else null, "substrat": substrat.id, 
        "genom": GrowGenetik.speichern(genom) if not genom.is_empty() else null, "vater_genom": GrowGenetik.speichern(vater_genom) if not vater_genom.is_empty() else null, 
        "infekt": infekt.duplicate(true), "befall": befall.duplicate(true), "helfer": helfer.duplicate(true), "entdeckt": entdeckt.duplicate(), 
        "bau": bau.speichern() if bau else null, "boden": boden.speichern() if boden else null, "standflaeche": standflaeche, "versorgt": _versorgt.duplicate(), "verlauf": verlauf.duplicate(true)}
    for f in FELDER: d[f] = get(f).duplicate() if get(f) is Dictionary else get(f)
    return d
func laden(d: Dictionary) -> void :
    _laedt = true
    if d.get("sorte") is Dictionary: sorte = GrowSorte.aus(d.sorte)
    elif d.get("sorte", "") != "": sorte = load(d.sorte)
    if d.get("vater") is Dictionary: vater = GrowSorte.aus(d.vater)
    for f in FELDER: if d.has(f): set(f, d[f].duplicate() if d[f] is Dictionary else d[f])
    genom = GrowGenetik.laden(d.get("genom"))
    vater_genom = GrowGenetik.laden(d.get("vater_genom"))
    infekt = d.get("infekt", {}).duplicate(true) if d.get("infekt") is Dictionary else {}
    befall = d.get("befall", {}).duplicate(true) if d.get("befall") is Dictionary else {}
    helfer = d.get("helfer", {}).duplicate(true) if d.get("helfer") is Dictionary else {}
    entdeckt = d.get("entdeckt", {}).duplicate() if d.get("entdeckt") is Dictionary else {}
    verlauf = d.get("verlauf", []).duplicate(true) if d.get("verlauf") is Array else []
    if not d.has("_dosis"): _dosis = pow(maxf(_lichtmittel, 0.05), 1.0 / 0.6) * 316.0
    substrat = GrowSubstrat.nach(d.get("substrat", "erde"))
    standflaeche = d.get("standflaeche", 0.0)
    if d.get("versorgt") is Dictionary: _versorgt = d.versorgt.duplicate()
    if d.get("bau") is Dictionary: bau = GrowAufbau.aus(d.bau)
    if d.get("boden") is Dictionary: boden = GrowBoden.aus(d.boden)
    if botanisch() and bau == null: baue_auf()
    _geladen = true
    _schluessel = ""
    # Was beim Speichern schon da war, ist nichts Neues: sonst meldet das Spiel beim Laden alles noch einmal.
    _gemeldet = {}
    for x in probleme(): _gemeldet[x[0]] = x[1]
    _phase = phase()
    _laedt = false
    zeichne()


# ---------------------------------------------------------------------------
# Die botanische Stufe: Die Pflanze wird aus ihren Organen gerechnet.
# ---------------------------------------------------------------------------

func _topfflaeche() -> float: return clampf(0.055 + topf_liter * 0.016, 0.03, 1.8)

func baue_auf() -> void :
    var fl: float = standflaeche if standflaeche > 0.0 else _topfflaeche()
    bau = GrowAufbau.new(fl, saat)
    # Ein Viertel weniger Fotosynthese summiert sich über drei Monate zu einem Drittel vom Ertrag.
    # Darum gedämpft: Geschwister liegen am Ende etwa 15 bis 20 % um ihr Mittel.
    bau.wuchs_sorte = clampf(sorte.wuchs * pow(float(pheno.get("wuchs", 1.0)), 0.55), 0.5, 1.5)
    # Geschwister sind verschieden hoch, aber nicht dreimal so hoch: Die Streuung ums Mittel ist gedämpft.
    bau.hoehe_sorte = clampf(sorte.hoehe / 0.78 * pow(float(pheno.get("hoehe", 1.0)), 0.75), 0.4, 2.0)
    bau.ertrag_sorte = clampf(gen("ertrag") / 80.0, 0.4, 1.6)
    var eigen: Dictionary = GrowGenetik.werk(genom) if not genom.is_empty() else {}
    for w in eigen: bau.set(w, eigen[w])
    bau.bestand_sorte = sorte.bestand
    boden = GrowBoden.neu(substrat.id, topf_liter, raffer())
    if steckling:
        # Ein Steckling hat vier Knoten mit Blättern, aber noch so gut wie keine Wurzel.
        bau.saat_vorrat = 0.0
        for n in 4: bau._neuer_knoten(0, 1.0, 0.8)
        for i in bau.k_blatt.size():
            bau.k_alter[i] = 14.0 - i * 2.0
            bau.k_intern[i] = bau.k_isoll[i] * 0.7
            bau.k_blatt[i] = bau.k_soll[i] * 0.6
        bau.m_blatt = bau.blattflaeche() / GrowAufbau.SLA
        bau.m_stamm = 0.15
        bau.m_wurzel = 0.002
        bau.reserve = 0.12
        bau.saettige()
        bau.laub_hoch = bau.blattflaeche()
    _uebernimm_boden()

func _duenger_aus_ec(wasser_ec: float, liter: float) -> Dictionary:
    # Was ein Volldünger bei diesem EC ungefähr mitbringt, in Milligramm.
    if wasser_ec <= 0.15: return {}
    var mg: float = (wasser_ec - 0.1) * 640.0 * liter
    return {"n": mg * 0.16, "p": mg * 0.035, "k": mg * 0.20, "ca": mg * 0.11, "mg": mg * 0.035, "s": mg * 0.04, "fe": mg * 0.004}

# Die Werte, die der alte Spielcode und die Anzeigen lesen, aus dem Boden füllen.
func _uebernimm_boden() -> void :
    if boden == null or substrat.tank: return
    wasser = clampf(boden.feuchte() * 100.0, 0.0, 130.0)
    nass = clampf(boden.nass_tage * 0.6, 0.0, 3.0)
    ph = boden.ph
    salz = boden.ec_salz()
    ec = maxf(0.0, boden.ec() - salz)
    bodenleben = boden.leben
    if gemulcht: boden.gemulcht = true
    gemulcht = boden.gemulcht

func _umwelt() -> Dictionary:
    var r:= raum()
    if r:
        var o:= r.to_local(global_position)
        var an:= r.licht_an()
        return {"hell": an, "licht_oben": r.ppfd(o.x, o.z) if an else 0.0, "temp": r.kronen_temp(), "feuchte": r.feuchte, "vpd": r.vpd(), "co2": r.co2_ppm(), "luft": r.luftbewegung(), "tageslaenge": r.tageslaenge(), "brennt": maxf(r.verbrennung(o.x, o.z), 0.38 if r.windbrand() else 0.0) if an else 0.0}
    var h: float = get_node("/root/GrowZeit").stunde()
    var an2:= h > 6.0
    return {"hell": an2, "licht_oben": 600.0 if an2 else 0.0, "temp": 24.0 if an2 else 20.0, "feuchte": 55.0, "vpd": 1.1, "co2": 420.0, "luft": 1.0, "tageslaenge": 18.0, "brennt": 0.0}

func _schritt_botanisch(m: float) -> void :
    # Gerechnet wird einmal je Stunde. Das reicht für Pflanzen und spart in einer Halle sehr viel.
    _bot_uhr += m
    if _bot_uhr < 59.9: return
    var mm:= _bot_uhr
    _bot_uhr = 0.0
    var d:= mm / 1440.0
    if bau == null: baue_auf()
    # d zählt Spieltage, dp Pflanzentage. Wachsen, reifen und Nahrung laufen in dp.
    var schnell:= raffer()
    var dp:= d * schnell
    alter += dp
    boden.raffer = schnell
    var u:= _umwelt()
    var r:= raum()
    var hell: bool = u.hell
    var temp: float = u.temp
    var rf: float = u.feuchte
    var vpd: float = u.vpd
    var luft: float = u.luft
    var tank: GrowTank = r.tank if r and substrat.tank else null
    dunkel = 0.0 if hell else dunkel + mm / 60.0

    # 1. Boden: Mikroben, Mineralisierung, pH, Verdunstung, Regen.
    boden.wurzeln_melden(bau.m_wurzel)
    boden.wurzelkraft = clampf(1.05 - faeule, 0.05, 1.0) * boden.luft() * clampf((temp - 6.0) / 10.0, 0.2, 1.0)
    if not substrat.tank:
        boden.draussen = r != null and r.wetter != null and not r.wetter.gewaechshaus
        boden.schritt(d, temp if hell else temp - 2.0)
        if r and r.wetter and r.wetter.regen_mm > 0.0: boden.giesse(r.wetter.regen_liter(bau.flaeche) * d, 6.2, 0.05)
        # Dauernasse Erde ohne Luft lässt die Wurzeln faulen.
        faeule = clampf(faeule + d * (0.12 * b("faeule") if boden.luft() < 0.3 else -0.1), 0.0, 1.0)

    # 2. Wasser: Was die Spaltöffnungen hergeben, muss die Wurzel nachliefern.
    var laub:= bau.blattflaeche()
    var sicht:= bau.krone() * (1.0 - exp( - 0.5 * laub / bau.krone())) / 0.5
    var durst: float = sicht * maxf(vpd, 0.05) * 0.11 * (mm / 60.0) * (1.0 if hell else 0.18) * clampf(spalt / (0.12 if not hell else 1.0), 0.1, 1.0) * b("durst")
    var schafft: float = (bau.m_wurzel * 0.65 + 0.004) * d * clampf(1.0 - faeule, 0.05, 1.0)
    var bekommen: float = 0.0
    if tank:
        bekommen = tank.nimm(minf(durst, schafft))
        wasser = 100.0 if tank.liter > 0.5 else maxf(0.0, wasser - d * 260.0)
        nass = 0.0
        var pumpt:= tank.pumpe and r.strom
        var gift:= (0.0 if pumpt else 0.9) + maxf(0.0, tank.temp - 22.0) * 0.12 + (0.25 if tank.kippt() else 0.0)
        faeule = clampf(faeule + d * (gift * b("faeule") if gift > 0.0 else -0.22), 0.0, 1.0)
        if tank.liter <= 0.5: bekommen = 0.0
    else:
        # Viel Salz im Boden hält das Wasser fest, dann verdurstet sie in nasser Erde.
        # Bis EC 4 bringt mehr Dünger nichts und schadet nichts (Hershkowitz, Bugbee 2025),
        # bei EC 12 blieb nur etwa ein Drittel des Ertrags (Baas & Wijnen 2023).
        var salzbremse:= clampf(1.0 - maxf(0.0, ec_last() - LAST_AB) * 0.095, 0.15, 1.0)
        bekommen = boden.nimm_wasser(minf(durst, schafft) * boden.zugkraft() * salzbremse * clampf(boden.luft() * 1.4, 0.1, 1.0))
    bau.chem_wasser += bekommen
    _verbrauch = durst / maxf(boden.nutzbar(), 0.05) * 100.0 / mm
    var wassernot: float = clampf(bekommen / durst, 0.0, 1.0) if durst > 0.000001 else 1.0
    if steckling and bau.m_wurzel < 0.05: wassernot = maxf(wassernot, clampf((rf - 40.0) / 35.0, 0.0, 0.7))
    saft = lerpf(saft, wassernot, clampf(mm / 150.0, 0.0, 1.0))
    spalt = GrowBiologie.spalt(vpd, saft, hell, float(u.co2))

    # 3. Nährstoffe: Sie nimmt, was ihr fehlt, so schnell der Boden es hergibt.
    var gramm: float = bau.masse()
    var alltag: float = maxf(maxf(bau.letzte_bilanz, 0.0), gramm * 0.012) + 0.004
    var mangel_neu:= 0.0
    for e in GrowAufbau.STOFFE:
        var bed: float = GrowBoden.BEDARF[e]
        var offen: float = bau.bedarf(e, gramm)
        var kam:= 0.0
        if tank:
            var anteil: float = {"n": 0.16, "p": 0.035, "k": 0.20, "ca": 0.11, "mg": 0.035, "s": 0.04, "fe": 0.004}[e]
            var dichte: float = tank.ec * 640.0 * anteil
            kam = minf(offen, bed * alltag * 2.2 * dp * dichte / (dichte + float(GrowBoden.HALB[e])) * GrowBiologie.ph_kommt_an(e, tank.ph, false) * clampf(1.05 - faeule, 0.05, 1.0)) if e != "s" else offen
            if tank.liter > 0.5: tank.ec = maxf(0.0, tank.ec - kam / schnell / 640.0 / tank.liter)
        else: kam = boden.aufnahme(e, offen, bed * alltag, dp)
        bau.vorrat[e] = float(bau.vorrat.get(e, 0.0)) + kam
        var st: float = bau.stand(e, gramm)
        _versorgt[e] = clampf(st, 0.0, 1.0)
        if speicher.has(e): speicher[e] = _versorgt[e]
        # Bis 15 % unter satt sieht und merkt man nichts.
        mangel_neu = maxf(mangel_neu, clampf((0.85 - st) / 0.55, 0.0, 1.0))
    mangel = mangel_neu
    if tank:
        ph = tank.ph
        ec = tank.ec
        salz = 0.0
    else: _uebernimm_boden()

    # 4. Blühreiz nach Tageslänge, bei Automatik nach Alter.
    var lang: float = u.tageslaenge
    var selbst:= auto()
    var kurz: bool = alter > 21.0 if selbst else lang <= sorte.tag_max
    if not bau.bluete_an:
        reiz = maxf(0.0, reiz + dp * (1.0 if selbst else GrowBiologie.bluehreiz(lang, sorte.tag_max)) * 0.5) if kurz else maxf(0.0, reiz - dp * 0.5)
        if reiz >= 1.0 and bau.knoten_zahl() >= 5: bau.bluete_beginnen()
    elif not kurz and bau.reife_uhr < 0.6:
        # Zu viel Licht in der Blüte: Sie hört auf zu blühen und wächst nach zwei Wochen wieder.
        stress = minf(0.6, stress + dp * 0.8)
        reiz -= dp / 14.0
        if reiz <= 0.0:
            bau.bluete_beenden()
            reiz = 0.0
            bluete = 0.0
            bluete_tag = 0.0
    elif kurz: reiz = 1.0

    if r and r.netz and bau.netz_h < 0.0 and bau.t_nr[0] >= 5 and not bau.bluete_an: spanne_netz()
    # 5. Der eigentliche Rechenschritt.
    var so: Array = r.vpd_soll() if r else [0.7, 1.3]
    if hell: vpd_stress = lerpf(vpd_stress, clampf(maxf(maxf(so[0] - vpd, 0.0) / 0.45, maxf(vpd - so[1], 0.0) / 0.9), 0.0, 1.0), clampf(d * 6.0, 0.0, 1.0))
    var bl_tage: float = maxf(gen("bluete_tage") * 7.0, 20.0)
    # Wurzeln ohne Luft bremsen das Wachstum schon nach einigen nassen Tagen, lange vor der Fäule.
    # Dass es so ist, ist gut belegt. Wie stark bei Cannabis, ist geschätzt.
    var atem: float = 1.0 if tank or boden == null else 1.0 - 0.5 * clampf((boden.nass_tage - 0.7) / 1.5, 0.0, 1.0)
    var kraft: float = atem * (1.0 - GrowPlage.druck(befall) * 0.6) * (1.0 - mehltau * 0.35) * (1.0 - faeule * 0.7) * GrowSeuche.faktor(infekt, "wuchs") * b("wuchs") * clampf(gesund * 1.5, 0.2, 1.0)
    u["wasser"] = clampf(minf(wassernot * 1.1, saft * 1.25), 0.0, 1.0)
    u["stress"] = stress
    u["kraft"] = kraft
    u["wurzelraum"] = clampf(1.0 - bau.m_wurzel / maxf(boden.liter * (2.2 if not tank else 6.0), 0.3), 0.0, 1.0)
    u["bluete_tage"] = bl_tage
    u["reifetempo"] = 0.0 if not kurz and bau.reife_uhr < 0.6 else (GrowBiologie.reifetempo(lang) if not selbst else 1.0)
    u["weiblich"] = 1.0 if weiblich else 0.0
    # Eine Pflanze mit viel Platz wird breiter: draußen im Beet hat sie mehr Triebe als im Zelt.
    u["max_triebe"] = int(b("triebe", clampf(9.0 + bau.flaeche * 11.0, 9.0, 32.0)))
    u["max_knoten"] = int(clampf(70.0 + bau.flaeche * 200.0, 80.0, 320.0))
    bau.rechne(dp, u)

    # 6. Abgeleitete Werte für Anzeigen, Aufgaben und alten Spielcode.
    laub = bau.blattflaeche()
    wuchs = clampf(maxf(laub / maxf(bau.flaeche * 3.6, 0.1), pow(bau.masse() / 190.0, 0.62)), 0.02, 1.3)
    triebe = bau.triebe_lebend()
    wurzel = clampf(bau.m_wurzel / maxf(boden.liter * 1.2, 0.3), 0.0, 1.0)
    if bau.bluete_an:
        bluete_tag += d
        bluete = maxf(0.002, bau.reife_uhr)
        geschlecht_bekannt = geschlecht_bekannt or bluete > 0.08
        if samen: samen_reif = minf(1.0, samen_reif + dp / maxf(bl_tage * 0.55, 1.0))
    if bluete > 0.62 and bluete < 1.0 and wasser < 26.0 and wasser > 5.0: trockenreiz = minf(1.0, trockenreiz + dp * 0.15)

    # 7. Verbrennung: durch Salz an den Spitzen, durch Licht oben.
    var zuviel: float = clampf((ec_last() - (6.5 if bau.masse() > 5.0 else 3.0)) / (6.0 if bau.masse() > 5.0 else 2.5), 0.0, 1.0)
    brand = move_toward(brand, maxf(zuviel, float(u.brennt)), d * 0.4)
    if float(u.brennt) > 0.05: bau.schaden("licht", float(u.brennt) * d * 1.6, true)
    if temp > 33.0 and hell: bau.schaden("hitze", (temp - 33.0) * d * 0.12, true)
    if zuviel > 0.1: bau.schaden("hitze", zuviel * d * 0.35, true)
    _frass(d)
    if r and r.wetter and not r.wetter.gewaechshaus: _unwetter(d, r.wetter)
    stress = maxf(0.0, stress - dp * 0.45)
    if hell: aroma = lerpf(aroma, GrowBiologie.aroma_waerme(temp), clampf(dp * (0.3 if bluete > 0.4 else 0.0), 0.0, 1.0))

    # 8. Pflege und Güte.
    var fk:= GrowBiologie.temperatur(temp, float(u.co2))
    var pflege:= clampf(minf(clampf(saft * 1.3, 0.0, 1.0), minf(fk if hell else 1.0, 1.0 - maxf(mangel, brand) * 0.7)) * kraft * (1.0 - minf(stress, 0.7)) * (1.0 - vpd_stress * 0.12), 0.03, 1.0)
    if hell:
        var lx: float = clampf(pow(maxf(float(u.licht_oben), 1.0) / 316.0, 0.6), 0.0, 1.4)
        _merke_bremse(lx, float(u.licht_oben), fk, saft, 1.0 - vpd_stress * 0.3, float(u.co2))
        _lichtmittel = lerpf(_lichtmittel, lx, clampf(dp / 3.0, 0.0, 1.0))
        _dosis = lerpf(_dosis, float(u.licht_oben) * clampf(lang, 0.0, 18.0) / 12.0, clampf(dp / 3.0, 0.0, 1.0))
    if bluete > 0.0 and bluete < 1.0: qualitaet = lerpf(qualitaet, pflege * (0.86 + 0.14 * bau.gleichmass()), clampf(dp / maxf(bl_tage, 1.0) * 2.4, 0.0, 1.0))

    # 9. Schädlinge, Pilze, Licht im Dunkeln, Pollen.
    # Läuse und Pilze dürfen nicht siebenmal so schnell sein, sonst ist die Pflanze hin,
    # bevor man am nächsten Morgen überhaupt nachsehen kann.
    var ds:= d * pow(schnell, 0.35)
    _schaedlinge(ds, temp, rf, luft)
    if bluete > 0.0: _bluetenrisiko(ds, r, hell, rf, luft)

    # 10. Gesundheit.
    var schaden:= 0.0
    if saft < 0.1: schaden += 0.5
    if faeule > 0.5 and not tank: schaden += 0.15
    if faeule > 0.7: schaden += 0.3
    if GrowPlage.druck(befall) > 0.7: schaden += 0.25
    if mangel > 0.9: schaden += 0.05
    if temp > 40.0: schaden += 0.6
    elif temp < 0.0: schaden += - temp * 1.2
    gesund = clampf(gesund + (0.16 * pflege if schaden == 0.0 else - schaden) * d, 0.0, 1.0)
    rueckstand = maxf(0.0, rueckstand - d * 0.06)
    _seit_melden += mm
    if _seit_melden >= 59.0:
        _seit_melden = 0.0
        _melde()
        _schreibe_verlauf()
    zeichne()

# Fraß sitzt da, wo die Tiere sitzen, nicht einfach unten.
func _frass(d: float) -> void :
    for id in befall:
        var z: float = befall[id].get("zahl", 0.0)
        if z < 0.05 or GrowPlage.ARTEN[id].wo != "blatt": continue
        var w:= GrowPlage.auf_blaettern(bau, id, befall[id])
        var hoch:= 0.0
        for x in w: hoch = maxf(hoch, x)
        if hoch <= 0.0: continue
        for i in w.size():
            if w[i] <= 0.0: continue
            bau.k_schaden[i] = clampf(bau.k_schaden[i] + z * float(GrowPlage.ARTEN[id].schaden) * d * 0.7 * w[i] / hoch, 0.0, 1.0)
            if bau.k_schaden[i] > 0.12 and bau.k_mangel[i] < 0.1: bau.k_zeichen[i] = GrowAufbau.ZEICHEN.find("frass")

# Blattfläche in m². Ohne botanischen Bau wird sie aus dem Wuchs geschätzt.
func laubflaeche() -> float: return maxf(0.02, bau.blattflaeche() if bau else wuchs * 0.6)

# Schädlinge in Tieren gezählt, für Berichte und die Lupe.
func tiere() -> Dictionary:
    var l:= {}
    for id in befall: if GrowPlage.ARTEN.has(id): l[id] = GrowPlage.zaehle(id, befall[id], laubflaeche(), topf_liter)
    return l

# n Blätter umdrehen und zählen. So kontrolliert ein Profi.
func blattprobe(n:= 10) -> Dictionary:
    if bau == null: return {"blaetter": 0, "arten": {}}
    var p:= GrowPlage.blattprobe(bau, befall, n, laubflaeche(), topf_liter)
    for id in p.arten: entdeckt[id] = true
    return p

# Sturm bricht Triebe. Angebundene halten.
func _unwetter(d: float, w: GrowWetter) -> void :
    var st:= w.sturmschaden()
    if st <= 0.0 or bau.hoehe < 0.3: return
    bau.schaden("wind", st * d * 0.5, true)
    if randf() < d * st * 0.9 * (0.25 if gebunden else 1.0):
        var l:= []
        for t in range(1, bau.t_leben.size()): if bau.t_leben[t] == 1 and bau.t_fest[t] == 0: l.append(t)
        if l.is_empty(): return
        bau.schneide_trieb(l.pick_random())
        _belaste(0.25)
        problem.emit("Sturm hat einen Trieb abgebrochen", 2)

# Was an welchem Blatt zu sehen ist. Für die Lupe und die Gesundheitsanzeige.
func blatt_bericht() -> Array:
    if bau == null: return []
    var l:= []
    bau._sortiere()
    for i in bau._reihe:
        if bau.k_leben[i] == 0: continue
        l.append({"knoten": i, "nr": bau.k_nr[i], "trieb": bau.k_trieb[i], "hoehe": bau.knoten_hoehe(i), 
            "flaeche": bau.k_blatt[i], "finger": bau.finger_an(i), "alter": bau.k_alter[i], 
            "licht": bau.k_lichtm[i], "mangel": bau.k_mangel[i], "zeichen": GrowAufbau.ZEICHEN[bau.k_zeichen[i]], "schaden": bau.k_schaden[i], 
            "knospe": bau.k_knospe[i], "reife": bau.k_reife[i]})
    return l

# Was man ohne Messgerät sehen kann. Im Profimodus steht nur das in der Anzeige.
func sichtbares() -> Dictionary:
    var d:= {"phase": phase(), "haltung": haltung(), "hoehe": bau.hoehe if bau else wuchs * 0.9, 
        "triebe": triebe, "knoten": bau.knoten_zahl() if bau else 0}
    if bau:
        var zahl:= {}
        for i in bau.k_leben.size():
            if bau.k_leben[i] == 0 or bau.k_zeichen[i] == 0: continue
            var z: String = GrowAufbau.ZEICHEN[bau.k_zeichen[i]]
            zahl[z] = int(zahl.get(z, 0)) + 1
        d["blattzeichen"] = zahl
        d["laub"] = bau.blattflaeche()
        d["lai"] = bau.lai()
    return d


# ---------------------------------------------------------------------------
# Lernmodus und Profimodus
# ---------------------------------------------------------------------------
# Im Lernmodus steht bei jedem Zeichen, woher es kommt und was zu tun ist.
# Im Profimodus steht nur, was man sehen kann, und was ein vorhandenes
# Messgerät anzeigt. Niemand sagt einem dann, was es bedeutet.

# Welche Geräte im Raum oder im Betrieb vorhanden sind.
static var geraete: = {"ph_meter": true, "ec_meter": true, "waage": true, "lupe": true, "thermometer": true, "feuchtemesser": true, "lichtmesser": false, "labor": false}
static func hat(geraet: String) -> bool: return bool(geraete.get(geraet, false))

# Messwerte, die der Spieler wirklich ablesen kann. Ohne Gerät kein Wert.
func messwerte() -> Dictionary:
    var m: = {}
    if modus == Modus.LERNEN:
        m = {"pH": ph, "EC": ec_wirkt(), "Wasser": wasser, "Blattfläche": bau.blattflaeche() if bau else 0.0, 
            "Höhe": bau.hoehe if bau else 0.0, "Triebe": triebe, "Knoten": bau.knoten_zahl() if bau else 0}
        if boden: m["Liter im Topf"] = boden.wasser
        return m
    if hat("ph_meter"): m["pH"] = ph
    if hat("ec_meter"): m["EC"] = ec_wirkt()
    if hat("waage") and boden: m["Topfgewicht kg"] = boden.wasser + boden.liter * 0.25
    if hat("lichtmesser"):
        var r: = raum()
        if r:
            var o:= r.to_local(global_position)
            m["µmol am Blatt"] = r.ppfd(o.x, o.z)
    if hat("lupe") and bluete > 0.3: m["Trichome"] = trichome()
    return m

# Was im Profimodus über die Pflanze gesagt werden darf: nur das Sichtbare.
func befund() -> Array:
    if modus == Modus.LERNEN: return zeichen()
    var l: = []
    for z in zeichen():
        # Erklärung und Anleitung bleiben weg. Was man sieht, bleibt.
        l.append({"stufe": z.stufe, "sieht": z.sieht, "grund": "", "tu": ""})
    return l
