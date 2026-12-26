class_name FilmPflanze
extends Node3D
# Eine Pflanze für den Film: eigener Raum, festes Licht an der Pflanze, gutes Klima,
# gleichmäßige Pflege. So ist in einem Vergleich wirklich nur das anders, was anders sein soll.

const START := 8.0 * 60.0
var raum: GrowRaum
var pflanze: GrowPflanze
var ppfd := 600.0
var veg_tage := 28.0
var tag := 0.0
var kwh := 0.0
var fertig := false
var flaeche := 0.25
var bluete_dauer := 81.0
var veg_licht := 425.0
var _ppf := 0.0
# Dünger im Gießwasser. Ab diesem Tag gilt der eigene Wert, davor bekommen alle 1,9.
var duenger_ec := 1.9
var ec_ab := 0.0
var blueh_tag := -1.0
# µmol je Joule einer aktuellen LED. Nur für die Stromrechnung.
var led_ausbeute := 2.6

func starte(v: FilmVergleich, licht: float) -> void:
	ppfd = licht
	veg_tage = v.veg_tage
	flaeche = v.flaeche
	bluete_dauer = v.bluete_tage
	veg_licht = v.licht_wachstum if v.licht_wachstum > 0.0 else licht
	raum = GrowRaum.new()
	raum.groesse = Vector3(1.0, 2.2, 1.0)
	var l := GrowLampe.new()
	l.ppf = 400.0; l.watt = 400; l.waerme = 0.0
	raum.lampe = l; raum.lampen_zahl = 4; raum.lampen_abstand = 70.0
	raum.abluft = 3; raum.entfeuchter = 1; raum.lichtstunden = 18.0
	raum.visible = true
	if v.hydro:
		raum.tank = GrowTank.new()
		raum.tank.zulauf = true
		raum.tank.kuehlung = true
		raum.tank.fuelle(40.0, 5.8, 1.9)
	add_child(raum)
	_ppf = l.ppf * licht / raum.ppfd(0.0, 0.0)
	l.ppf = _ppf * veg_licht / licht
	pflanze = GrowPflanze.new()
	pflanze.sorte = (v.sorte if v.sorte else load("res://addons/grow_framework/sorten/white_widow.tres")).duplicate()
	pflanze.sorte.bestand = v.bestand
	pflanze.realismus = GrowPflanze.Realismus.BOTANISCH
	pflanze.topf_liter = v.topf_liter
	if v.hydro: pflanze.substrat = GrowSubstrat.nach("hydro")
	pflanze.standflaeche = v.flaeche
	pflanze.feminisiert = true
	pflanze.steckling = v.steckling
	pflanze.saat = v.saat
	pflanze.sichtbar = false
	raum.add_child(pflanze)
	# Die Reife auf die gewählte Blütezeit stellen, sonst ist sie am Ende überreif.
	pflanze.pheno["bluete_tage"] = (v.bluete_tage / 7.0) / pflanze.sorte.bluete_tage

	if v.steckling and v.bewurzeln > 0: _bewurzle(v.bewurzeln)

# Zwei Wochen schwaches Licht und feuchte Luft, bis der Steckling Wurzeln hat. Vor Tag 0.
func _bewurzle(tage: int) -> void:
	var uhr: Node = get_node("/root/GrowZeit")
	var war: float = uhr.minute
	raum.lampe.ppf = _ppf * 100.0 / ppfd
	for i in tage * 24:
		uhr.minute += 60.0
		raum.temp = 25.0
		raum.feuchte = 80.0
		raum._schritt(60.0)
		pflanze._schritt(60.0)
		_giesse(i)
	uhr.minute = war
	raum.lampe.ppf = _ppf * veg_licht / ppfd

func _giesse(i: int) -> void:
	if raum.tank:
		# Alle drei Tage frische Lösung, wie im Versuch: Der Gehalt bleibt gleich.
		if i % 72 == 0:
			raum.tank.leere()
			raum.tank.fuelle(40.0, 5.8, duenger_ec if tag >= ec_ab else 1.9)
		return
	if i % 6 == 0 and pflanze.boden.feuchte() < 0.6: pflanze.giesse(125.0 - pflanze.wasser, 6.0, duenger_ec if tag >= ec_ab else 1.9)

# Eine Stunde weiter. Die Uhr stellt der Film, damit beide Seiten dieselbe Zeit haben.
func stunde(i: int) -> void:
	if fertig: return
	raum.temp = 26.0
	raum.feuchte = 58.0
	if tag >= veg_tage and raum.lichtstunden > 12.0:
		raum.lichtstunden = 12.0
		raum.lampe.ppf = _ppf
	if raum.licht_an(): kwh += licht_jetzt() * flaeche / led_ausbeute / 1000.0
	raum._schritt(60.0)
	pflanze._schritt(60.0)
	_giesse(i)
	tag += 1.0 / 24.0
	if blueh_tag < 0.0 and pflanze.bluete > 0.0: blueh_tag = tag
	if tag >= veg_tage + bluete_dauer: fertig = true

func licht_jetzt() -> float: return ppfd if tag >= veg_tage else veg_licht

func werte() -> Dictionary:
	return {"tag": tag, "gramm": pflanze.ertrag() if pflanze.bluete > 0.0 else 0.0, "hoehe": pflanze.bau.hoehe,
		"laub": pflanze.bau.blattflaeche(), "bluete": pflanze.bluete, "phase": pflanze.phase(), "kwh": kwh, "ppfd": licht_jetzt(),
		"thc": pflanze.thc_jetzt(), "gesund": pflanze.gesund, "mangel": pflanze.mangel, "brand": pflanze.brand, "ec": pflanze.ec_wirkt(), "saft": pflanze.saft, "schaden": _schaden()}

# Anteil der Blätter mit sichtbarem Schaden.
func _schaden() -> float:
	var n := 0
	var k := 0
	for b in pflanze.blatt_bericht():
		n += 1
		if b.zeichen != "": k += 1
	return float(k) / maxi(n, 1)

func zeichne() -> void:
	pflanze.sichtbar = true
	pflanze._schluessel = ""
	pflanze.zeichne()
	pflanze.sichtbar = false
