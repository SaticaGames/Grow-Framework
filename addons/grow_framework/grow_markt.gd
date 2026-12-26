class_name GrowMarkt


const ART:= {"gras": 1.0, "hasch": 1.4, "eishasch": 2.6, "rosin": 4.5}
static func preis(ware: Dictionary) -> float:
    var g: float = ware.gramm
    var rabatt:= lerpf(1.0, 0.7, clampf(log(maxf(g, 1.0)) / log(100.0), 0, 1))
    return ware.sorte.preis * g * rabatt * ART.get(ware.get("art", "gras"), 1.0)

static func reaktion(ware: Dictionary, bestellt: float, mindest:= 0.4) -> float:
    var x: float = 1.0 + (ware.qualitaet - mindest) * (0.8 if ware.qualitaet >= mindest else 2.0)
    return clampf(x * minf(1.0, ware.gramm / maxf(bestellt, 0.01)), 0.0, 1.3)
