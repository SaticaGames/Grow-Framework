class_name GrowTank
extends Resource

@export var groesse:= 40.0
@export var liter:= 0.0
@export var ph:= 6.0
@export var ec:= 1.2
@export var temp:= 19.0
@export var pumpe:= true
@export var grenze:= 45.0
@export var ziel:= 85.0
@export var zulauf:= false
@export var dosierer:= false
@export var ec_soll:= 1.4
@export var ph_soll:= 5.9
@export var kuehlung:= false
var seit_wechsel:= 0.0
const FELDER:= ["groesse", "liter", "ph", "ec", "temp", "pumpe", "grenze", "ziel", "zulauf", "dosierer", "ec_soll", "ph_soll", "kuehlung", "seit_wechsel"]
func fuelle(menge: float, wasser_ph: float, wasser_ec: float) -> float:
    var m:= clampf(menge, 0.0, groesse - liter)
    if m <= 0.0: return 0.0
    ph = (ph * liter + wasser_ph * m) / (liter + m)
    ec = (ec * liter + wasser_ec * m) / (liter + m)
    liter += m
    return m
func nimm(menge: float) -> float:
    var m:= minf(menge, liter)
    liter -= m
    return m
func leere() -> void :
    liter = 0.0
    seit_wechsel = 0.0
func voll() -> float: return liter / maxf(groesse, 0.1)
func kippt() -> bool: return seit_wechsel > 10.0
func schritt(m: float, raumtemp: float, strom: bool) -> void :
    var d:= m / 1440.0
    seit_wechsel += d
    temp = lerpf(temp, minf(raumtemp, 19.0) if kuehlung and strom else raumtemp - 0.5, 1.0 - exp( - m / 600.0))
    if zulauf and voll() < 0.7: fuelle(groesse * 0.9 - liter, 7.4, 0.6)
    if dosierer and strom and liter > 0.5:
        ph = move_toward(ph, ph_soll, d * 6.0)
        ec = move_toward(ec, ec_soll, d * 6.0)
    elif liter > 0.5: ph = minf(8.0, ph + d * (0.1 if not kippt() else 0.3))
func speichern() -> Dictionary:
    var d:= {}
    for f in FELDER: d[f] = get(f)
    return d
static func aus(d: Dictionary) -> GrowTank:
    var t:= GrowTank.new()
    for f in FELDER: if d.has(f): t.set(f, d[f])
    return t
