class_name GrowSchaltuhr
extends Resource


enum Modus{AUTO, IMMER_AN, IMMER_AUS}
const FELDER:= 48
@export var stifte:= PackedByteArray():
    set(v):
        stifte = v.duplicate()
        if stifte.size() != FELDER: stifte.resize(FELDER)
        emit_changed()
@export var modus:= Modus.AUTO:
    set(v): modus = clampi(v, 0, 2) as Modus;emit_changed()

func _init() -> void :
    if stifte.size() != FELDER: stifte.resize(FELDER)

static func neu(ab:= 6.0, stunden:= 18.0) -> GrowSchaltuhr:
    var u:= GrowSchaltuhr.new()
    u.stelle(ab, stunden)
    return u


func stelle(ab: float, stunden: float) -> void :
    var s:= PackedByteArray()
    s.resize(FELDER)
    var a:= roundi(ab * 2.0)
    for i in clampi(roundi(stunden * 2.0), 0, FELDER): s[posmod(a + i, FELDER)] = 1
    modus = Modus.AUTO
    stifte = s
func stift(i: int, an: bool) -> void :
    var s:= stifte
    s[posmod(i, FELDER)] = 1 if an else 0
    stifte = s

func dreh(halbe_stunden: int) -> void :
    var s:= PackedByteArray()
    s.resize(FELDER)
    for i in FELDER: s[posmod(i + halbe_stunden, FELDER)] = stifte[i]
    stifte = s

func feld(stunde: float) -> int: return posmod(int(floorf(stunde * 2.0 + 0.0001)), FELDER)
func ist_an(stunde: float) -> bool: return modus == Modus.IMMER_AN or (modus == Modus.AUTO and stifte[feld(stunde)] == 1)
func stunden() -> float:
    if modus != Modus.AUTO: return 24.0 if modus == Modus.IMMER_AN else 0.0
    return stifte.count(1) / 2.0

func nacht() -> float:
    if modus != Modus.AUTO: return 0.0 if modus == Modus.IMMER_AN else 24.0
    if stifte.count(1) == 0: return 24.0
    var best:= 0
    var n:= 0
    for i in FELDER * 2:
        n = 0 if stifte[i % FELDER] else n + 1
        best = maxi(best, n)
    return best / 2.0

func beginn() -> float:
    for i in FELDER: if stifte[i] and not stifte[posmod(i - 1, FELDER)]: return i / 2.0
    return -1.0

func minuten_bis_wechsel(stunde: float) -> float:
    if modus != Modus.AUTO: return -1.0
    var f:= feld(stunde)
    for i in range(1, FELDER + 1):
        if stifte[(f + i) % FELDER] != stifte[f]: return i * 30.0 - fposmod(stunde * 60.0, 30.0)
    return -1.0
static func zeit(h: float) -> String: return "%02d:%02d" % [int(fposmod(h, 24.0)), int(round(fposmod(h, 1.0) * 60.0))]
func text(stunde:= -1.0) -> String:
    if modus != Modus.AUTO: return "Dauerlicht" if modus == Modus.IMMER_AN else "Immer aus"
    var t:= "%s an, %s aus" % [_st(stunden()), _st(24.0 - stunden())]
    var b:= minuten_bis_wechsel(stunde) if stunde >= 0 else -1.0
    if b >= 0: t += ". Geht um %s %s" % [zeit(stunde + b / 60.0), "aus" if ist_an(stunde) else "an"]
    return t
static func _st(h: float) -> String: return ("%d Std." % int(h)) if is_equal_approx(h, roundf(h)) else ("%.1f Std." % h).replace(".5", ",5")
func speichern() -> Dictionary: return {"stifte": Array(stifte), "modus": modus}
func laden(d: Dictionary) -> void :
    var s:= PackedByteArray()
    for x in d.stifte: s.append(int(x))
    stifte = s
    modus = int(d.modus) as Modus
