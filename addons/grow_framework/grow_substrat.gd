class_name GrowSubstrat
extends Resource

@export var id:= "erde"
@export var name:= "Vorgedüngte Erde"
@export_multiline var info:= ""
@export var ph_min:= 5.9
@export var ph_max:= 7.0
@export var ph_ideal:= 6.4
@export_range(0.0, 1.0) var puffer:= 0.0
@export var ec_faktor:= 1.0
@export var trocknet:= 1.0
@export var naesse:= 1.0
@export var wuchs:= 1.0
@export var guete:= 0.0
@export var salz:= 0.4
@export var lebt:= false
@export var tank:= false
@export var ernten:= 1
@export var farbe:= Color(1, 1, 1)
const EINGEBAUT:= {
    "erde": {}, 
    "living_soil": {"name": "Living Soil", "info": "Kompost, Wurmhumus, Mulch. Nur klares Wasser und Komposttee. Verzeiht pH-Fehler, wächst ruhig, schmeckt am besten. Braucht große Töpfe und wird mit jeder Ernte besser.", "ph_min": 5.6, "ph_max": 7.4, "ph_ideal": 6.6, "puffer": 0.6, "ec_faktor": 0.6, "trocknet": 0.8, "naesse": 0.8, "wuchs": 0.98, "guete": 0.07, "salz": 0.0, "lebt": true, "ernten": 99, "farbe": Color(0.72, 0.62, 0.55)}, 
    "coco": {"name": "Coco mit Perlite", "info": "Hat keine eigene Nahrung: bei jedem Gießen düngen, pH 5,8. Täglich gießen, bis 10 bis 20 % unten rauslaufen, sonst sammelt sich Salz. Dafür wächst sie sichtbar schneller.", "ph_min": 5.5, "ph_max": 6.4, "ph_ideal": 5.9, "ec_faktor": 1.0, "trocknet": 1.7, "naesse": 0.12, "wuchs": 1.16, "salz": 1.0, "ernten": 3, "farbe": Color(1.75, 1.2, 0.85)}, 
    "hydro": {"name": "Hydro (DWC)", "info": "Wurzeln hängen im belüfteten Tank. Schnellster Wuchs, größter Ertrag. Fällt der Strom oder der Sprudelstein aus oder wird das Wasser wärmer als 22 Grad, faulen die Wurzeln.", "ph_min": 5.4, "ph_max": 6.3, "ph_ideal": 5.8, "ec_faktor": 0.85, "trocknet": 1.0, "naesse": 0.0, "wuchs": 1.3, "salz": 0.0, "tank": true, "ernten": 99, "farbe": Color(1.5, 1.45, 1.4)}}
static var _da:= {}
static func nach(kennung: String) -> GrowSubstrat:
    if not _da.has(kennung):
        var s:= GrowSubstrat.new()
        s.id = kennung
        for f in EINGEBAUT.get(kennung, {}): s.set(f, EINGEBAUT[kennung][f])
        _da[kennung] = s
    return _da[kennung]
