class_name ProgSim
extends Node3D
# Eine Pflanze im Zelt, die das Programm wachsen lässt. Kein Spiel darum herum: Regler rein,
# Pflanze raus. Eine Stunde ist ein Rechenschritt.

signal ereignis(text: String, stufe: int)

var licht := 600.0
var lichtstunden := 18.0
var temp := 25.0
var feuchte := 60.0
var ec := 1.6
var ph := 6.3
var auto_giessen := true
var auto_klima := true         # Licht und Luft passen sich der Phase an, wie es ein guter Grower täte
var plagen_kommen := false
var flaeche := 0.25            # Platz je Pflanze in m²
var sorte: GrowSorte
var raum: GrowRaum
var pflanze: GrowPflanze
var ernte: GrowErnte
var trocken_temp := 18.0
var trocken_feuchte := 57.0
var tag := 0.0
var _ppf1 := 1.0
var _stunde := 0

func starte(s: GrowSorte, substrat := "erde", topf := 11.0, saat := 0, genom := {}) -> void:
	GrowPflanze.zeitmassstab = 7.0
	GrowZeit.laeuft = false
	GrowZeit.minute = 6.0 * 60.0
	for k in get_children(): k.free()
	ernte = null
	tag = 0.0
	_stunde = 0
	sorte = s
	raum = GrowRaum.new()
	raum.groesse = Vector3(1.0, 2.2, 1.0)
	var l := GrowLampe.new()
	l.ppf = 400.0; l.watt = 400; l.waerme = 0.0
	raum.lampe = l; raum.lampen_zahl = 4; raum.lampen_abstand = 70.0
	raum.abluft = 3; raum.entfeuchter = 1; raum.ventilator = 1; raum.lichtstunden = 18.0
	if substrat == "hydro":
		raum.tank = GrowTank.new()
		raum.tank.zulauf = true; raum.tank.kuehlung = true
		raum.tank.fuelle(40.0, 5.8, ec)
	add_child(raum)
	_ppf1 = l.ppf / raum.ppfd(0.0, 0.0)
	pflanze = GrowPflanze.new()
	pflanze.sorte = s
	pflanze.realismus = GrowPflanze.Realismus.BOTANISCH
	pflanze.substrat = GrowSubstrat.nach(substrat)
	pflanze.topf_liter = topf
	pflanze.standflaeche = flaeche
	pflanze.feminisiert = true
	pflanze.saat = saat if saat > 0 else randi() % 99999 + 1
	if not genom.is_empty(): pflanze.genom = genom.duplicate(true)
	pflanze.sichtbar = false
	raum.add_child(pflanze)
	pflanze.problem.connect(func(t, st): ereignis.emit(t, st))
	if auto_klima: _klima_nach_phase()

func laeuft_noch() -> bool: return ernte != null or (pflanze != null and is_instance_valid(pflanze) and pflanze.lebt())

func _klima_nach_phase() -> void:
	var b := pflanze.bluete
	if pflanze.alter < 10.0: licht = 250.0; feuchte = 68.0; ec = 0.4
	elif b <= 0.0: licht = 500.0; feuchte = 62.0; ec = 1.5
	elif b < 0.6: licht = 850.0; feuchte = 55.0; ec = 1.9
	else: licht = 900.0; feuchte = 48.0; ec = 1.7 if b < 0.9 else 1.0
	# Wachsen, bis sie eine gute Größe hat, dann in die Blüte schicken.
	if not pflanze.auto(): lichtstunden = 18.0 if b <= 0.0 and pflanze.alter < 28.0 else 12.0

func in_bluete_schicken() -> void: lichtstunden = 12.0

func stunde() -> void:
	if ernte:
		ernte.schritt(60.0, trocken_feuchte, trocken_temp)
		if ernte.glas and _stunde % 24 == 0: ernte.luefte()
		_stunde += 1
		return
	if pflanze == null or not pflanze.lebt(): return
	if auto_klima and _stunde % 24 == 0: _klima_nach_phase()
	GrowPflanze.bonus["plage"] = 1.0 if plagen_kommen else 0.0
	# Pilze kommen mit den Plagen, oder wenn jemand die Luft selbst einstellt und es übertreibt.
	GrowPflanze.bonus["schimmel"] = 1.0 if plagen_kommen or not auto_klima else 0.0
	raum.lampe.ppf = _ppf1 * licht
	raum.lampe.watt = int(raum.lampe.ppf / 2.7)
	if absf(raum.lichtstunden - lichtstunden) > 0.01: raum.lichtstunden = lichtstunden
	var t := temp if raum.licht_an() else temp - 3.0
	raum.temp = t - (raum.kronen_temp() - raum.temp)
	raum.feuchte = feuchte
	GrowZeit.minute += 60.0
	raum._schritt(60.0)
	raum.temp = t - (raum.kronen_temp() - raum.temp)
	raum.feuchte = feuchte
	pflanze._schritt(60.0)
	if raum.tank:
		if _stunde % 72 == 0:
			raum.tank.leere()
			raum.tank.fuelle(40.0, ph if ph < 6.4 else 5.8, ec)
	elif auto_giessen and _stunde % 6 == 0 and pflanze.boden.feuchte() < 0.5: giesse()
	_stunde += 1
	tag += 1.0 / 24.0

func giesse() -> void: if not raum.tank: pflanze.giesse(maxf(10.0, 118.0 - pflanze.wasser), ph, ec)

func schneide() -> void:
	if pflanze and pflanze.bluete >= 0.5: ernte = pflanze.ernte()

func zeichne() -> void:
	if pflanze == null or not is_instance_valid(pflanze) or ernte: return
	pflanze.sichtbar = true
	pflanze.zeichne()
	pflanze.sichtbar = false

func hoehe() -> float: return pflanze.bau.hoehe if pflanze and is_instance_valid(pflanze) and pflanze.bau else 0.0
