class_name GrowBiologie




const RAFFER:= 6.0




static func ertrag_licht(ppfd: float) -> float: return 0.42 + 0.00116 * clampf(ppfd, 0.0, 1800.0)

static func blatt_licht(ppfd: float) -> float: return 1.0 - exp( - ppfd / 480.0)



static func temperatur(t: float, ppm:= 420.0) -> float:
    var x:= t - clampf((ppm - 420.0) / 400.0, 0.0, 1.5)
    return _kurve(x, [[5.0, 0.05], [12.0, 0.4], [18.0, 0.82], [21.0, 0.96], [24.0, 1.0], [29.5, 1.0], [32.0, 0.86], [35.0, 0.62], [40.0, 0.2], [46.0, 0.0]])

static func aroma_waerme(t: float) -> float: return clampf(1.0 - maxf(0.0, t - 26.5) * 0.045, 0.5, 1.0)


static func co2(ppm: float) -> float: return clampf(1.0 + (ppm - 420.0) / 3200.0, 0.9, 1.26)

static func spalt(vpd: float, saft: float, hell: bool, ppm:= 420.0) -> float:
    if not hell: return 0.12
    var v:= 1.0 if vpd <= 1.3 else maxf(0.22, 1.0 - (vpd - 1.3) * 0.42)
    return clampf(v * clampf(saft * 1.25, 0.08, 1.0) * clampf(1.0 - (ppm - 420.0) / 3000.0, 0.7, 1.05), 0.05, 1.0)



static func bluehreiz(tag: float, tag_max:= 14.0) -> float:
    if tag > tag_max + 0.001: return 0.0
    return clampf(0.7 + (tag_max - tag) * 0.35, 0.7, 1.2)

static func reifetempo(tag: float) -> float: return _kurve(tag, [[8.0, 0.96], [11.0, 1.0], [12.5, 1.0], [13.0, 0.97], [14.0, 0.88], [16.0, 0.6]])




const STOFFE:= {
    "n": {"name": "Stickstoff", "mobil": true, "verlust": 0.72, "sieht": "Die unteren Blätter werden gleichmäßig gelb und fallen ab.", "grund": "Stickstoff fehlt. Sie holt ihn aus den alten Blättern."}, 
    "p": {"name": "Phosphor", "mobil": true, "verlust": 0.63, "sieht": "Unten kleine helle Flecken, die braun werden, die Blätter rollen sich.", "grund": "Phosphor fehlt."}, 
    "k": {"name": "Kalium", "mobil": true, "verlust": 0.52, "sieht": "Blattränder und Spitzen werden braun, die Blattmitte bleibt grün.", "grund": "Kalium fehlt."}, 
    "ca": {"name": "Kalzium", "mobil": false, "verlust": 0.44, "sieht": "Rostige Punkte mit gelbem Rand, neue Blätter sind verdreht.", "grund": "Kalzium kommt nicht an. Es wandert nur mit dem Wasserstrom nach oben."}, 
    "mg": {"name": "Magnesium", "mobil": true, "verlust": 0.33, "sieht": "Zwischen den Blattadern wird es gelb, die Adern bleiben grün.", "grund": "Magnesium fehlt."}, 
    "fe": {"name": "Eisen", "mobil": false, "verlust": 0.16, "sieht": "Die jüngsten Blätter kommen hellgelb raus.", "grund": "Eisen fehlt, meistens weil der pH zu hoch ist."}}

const PH:= {
    "n": [[4.6, 0.2], [5.3, 1.0], [7.6, 1.0], [8.4, 0.5]], 
    "p": [[4.6, 0.2], [5.3, 1.0], [6.7, 1.0], [7.6, 0.3], [8.4, 0.15]], 
    "k": [[4.6, 0.25], [5.3, 1.0], [8.0, 1.0], [8.4, 0.8]], 
    "ca": [[4.7, 0.1], [5.6, 1.0], [8.0, 1.0], [8.4, 0.9]], 
    "mg": [[4.7, 0.1], [5.6, 1.0], [8.0, 1.0], [8.4, 0.8]], 
    "fe": [[4.6, 1.0], [6.6, 1.0], [7.4, 0.3], [8.4, 0.05]]}
static func ph_kommt_an(stoff: String, ph: float, erde:= true) -> float: return _kurve(ph - (0.35 if erde else 0.0), PH[stoff])



static func trichome(bluete: float) -> Dictionary:
    var bern:= _kurve(bluete, [[0.88, 0.0], [1.0, 0.1], [1.2, 0.3], [1.6, 0.8]])
    var klar:= _kurve(bluete, [[0.45, 1.0], [0.7, 0.75], [0.85, 0.35], [1.0, 0.07], [1.15, 0.0]])
    return {"klar": klar, "milchig": maxf(0.0, 1.0 - klar - bern), "bernstein": bern}

static func thc(bluete: float) -> float: return _kurve(bluete, [[0.2, 0.05], [0.45, 0.35], [0.7, 0.72], [0.85, 0.9], [1.0, 1.0], [1.15, 1.0], [1.35, 0.9], [1.6, 0.74]])

static func faeule_anfaellig(bluete: float) -> float: return _kurve(bluete, [[0.42, 0.0], [0.55, 0.8], [0.62, 1.35], [0.74, 1.25], [0.85, 0.95], [1.1, 1.0], [1.4, 1.4]])



# Wie groß die Harzköpfe im Schnitt sind, in Mikrometer. Reife Köpfe sind größer,
# überreife platzen und fallen ab. Davon hängt ab, welcher Siebbeutel sich füllt.
static func kopf_groesse(bluete: float) -> float:
    return _kurve(bluete, [[0.4, 48.0], [0.7, 64.0], [0.9, 76.0], [1.05, 88.0], [1.25, 92.0], [1.6, 86.0]])

# Wie viel Harz überhaupt dran ist, als Faktor. Vor der Reife wenig, am Ende fällt es ab.
static func harz_menge(bluete: float) -> float:
    return _kurve(bluete, [[0.3, 0.05], [0.6, 0.45], [0.85, 0.82], [1.0, 1.0], [1.2, 1.0], [1.5, 0.86]])

static func wasseraktivitaet(fertig: float, feuchte:= 55.0) -> float: return lerpf(0.97, clampf(feuchte / 100.0 + 0.03, 0.4, 0.8), clampf(1.0 - exp(-3.2 * fertig), 0.0, 1.0))

static func _kurve(x: float, p: Array) -> float:
    if x <= p[0][0]: return p[0][1]
    for i in range(1, p.size()):
        if x <= p[i][0]: return lerpf(p[i - 1][1], p[i][1], (x - p[i - 1][0]) / (p[i][0] - p[i - 1][0]))
    return p[-1][1]
