class_name GrowSorte
extends Resource

@export var name:= "Unbekannt"
@export_multiline var info:= ""
@export var zuechter:= ""
@export var bluete_tage:= 10.0
@export var wuchs:= 1.0
@export var ertrag:= 72.0
@export var hoehe:= 0.8
@export var geruch:= 1.0
@export var preis:= 10.0
@export var thc:= 18.0
@export var harz:= 1.0
@export_range(0.0, 1.0) var schimmelfest:= 0.5
## Leistung im dichten Bestand. 1 ist die eher schwache Sorte der Eichstudie von 2021.
## Ertragreiche Sorten im Profianbau liegen bei 2 bis 3 (siehe BOTANIK.md).
@export_range(0.5, 3.5, 0.05) var bestand:= 1.0
@export_range(12.0, 16.0, 0.25) var tag_max:= 14.0
@export var auto_bluete:= false
## Duftrichtung der Linie, siehe GrowTerpene.RICHTUNGEN. Leer: aus dem Namen gewürfelt, aber immer gleich.
@export var duft:= ""
@export_enum("Hell", "Dunkel", "Lila") var blatt:= 0
@export_enum("Orange", "Frostig", "Violett") var knospe:= 0
@export_group("Zucht")
@export_range(0.0, 0.5) var streuung:= 0.05
@export var generation:= 0
@export var eltern:= PackedStringArray()
# Das Erbgut der Linie. Leer heißt: wird beim ersten Gebrauch aus den Werten oben erzeugt.
var genom: = {}
const VERERBT:= ["bluete_tage", "wuchs", "ertrag", "hoehe", "geruch", "thc", "harz", "schimmelfest", "bestand"]
const FELDER:= ["name", "info", "zuechter", "bluete_tage", "wuchs", "ertrag", "hoehe", "geruch", "preis", "thc", "harz", "schimmelfest", "bestand", "auto_bluete", "tag_max", "duft", "blatt", "knospe", "streuung", "generation", "eltern"]


# Das Erbgut dieser Linie, bei Bedarf erzeugt.
func erbgut() -> Dictionary:
    if genom.is_empty():
        var saat: = hash(name + zuechter) & 0x7fffffff
        genom = GrowGenetik.neu(saat, maxf(streuung, 0.03), auto_bluete, "I", schimmelfest > 0.85, duft)
    return genom

# Ein einzelnes Samenkorn dieser Linie. Jede Saat fällt anders aus, so wie in echt.
func korn(saat: int) -> Dictionary:
    var g: = erbgut()
    return GrowGenetik.kreuze(g, g, saat)

static func kreuze(mutter: GrowSorte, vater: GrowSorte, neuer_name:= "") -> GrowSorte:
    return kreuze_erbgut(mutter, vater, mutter.erbgut(), vater.erbgut(), neuer_name)

# Kreuzen mit dem Erbgut zweier echter Pflanzen statt nur mit den Sortenwerten.
# Nur so wird aus einer besonders harzigen Mutter auch harziger Nachwuchs.
static func kreuze_erbgut(mutter: GrowSorte, vater: GrowSorte, g_mutter: Dictionary, g_vater: Dictionary, neuer_name:= "") -> GrowSorte:
    var s:= GrowSorte.new()
    var selbst:= mutter == vater or mutter.name == vater.name
    # Die Grundwerte der Sorte sind der Mittelwert, das Erbgut macht den Unterschied je Korn.
    for f in VERERBT: s.set(f, (float(mutter.get(f)) + float(vater.get(f))) / 2.0)
    s.genom = GrowGenetik.kreuze(g_mutter, g_vater, randi())
    s.auto_bluete = GrowGenetik.auto(s.genom)
    s.tag_max = (mutter.tag_max + vater.tag_max) / 2.0
    s.blatt = [mutter, vater].pick_random().blatt
    s.knospe = [mutter, vater].pick_random().knospe
    s.eltern = PackedStringArray([mutter.name, vater.name])
    s.zuechter = "Eigenzucht"
    s.generation = maxi(mutter.generation, vater.generation) + 1
    s.streuung = maxf(0.03, maxf(mutter.streuung, vater.streuung) * 0.6) if selbst else 0.16
    s.preis = maxf(4.0, (mutter.preis + vater.preis) / 2.0 * 1.1)
    s.name = neuer_name if neuer_name != "" else (mutter.name.trim_suffix(" F%d" % mutter.generation) + " F%d" % s.generation if selbst else "%s x %s" % [mutter.name, vater.name])
    s.info = "%s x %s. %s" % [mutter.name, vater.name, "Streut stark: Viele Samen ansetzen, die beste behalten." if s.streuung > 0.1 else "Fällt schon recht gleichmäßig."]
    return s

func phaeno(saat: int) -> Dictionary:
    return GrowGenetik.pheno(korn(saat))

func als_phaeno(d: Dictionary, neuer_name: String) -> GrowSorte:
    var s: GrowSorte = duplicate()
    for f in VERERBT: s.set(f, float(get(f)) * float(d.get(f, 1.0)))
    s.schimmelfest = clampf(s.schimmelfest, 0.0, 1.0)
    s.name = neuer_name
    return s
func speichern() -> Dictionary:
    if resource_path != "" and not resource_path.contains("::") and genom.is_empty(): return {"pfad": resource_path}
    var d:= {}
    for f in FELDER: d[f] = Array(get(f)) if f == "eltern" else get(f)
    if resource_path != "" and not resource_path.contains("::"): d["pfad_basis"] = resource_path
    if not genom.is_empty(): d["genom"] = GrowGenetik.speichern(genom)
    return d
static func aus(d: Dictionary) -> GrowSorte:
    if d.has("pfad"): return load(d.pfad)
    var s:= GrowSorte.new()
    for f in FELDER: if d.has(f): s.set(f, PackedStringArray(d[f]) if f == "eltern" else d[f])
    if d.has("genom"): s.genom = GrowGenetik.laden(d.genom)
    return s

# Eine Sorte, die genau einen Phänotyp festhält: der Steckling, den du behalten hast.
static func von_genom(basis: GrowSorte, g: Dictionary, neuer_name: String) -> GrowSorte:
    var s: GrowSorte = basis.duplicate()
    s.genom = g
    s.name = neuer_name
    s.streuung = 0.0
    s.auto_bluete = GrowGenetik.auto(g)
    return s
