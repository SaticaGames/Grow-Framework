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
var spur: GrowSpur             # schreibt jeden Tag mit, wenn gesetzt
var sichern := false           # dazu je Tag ein Schnappschuss, dann kann man zurückspulen
var fest := false              # Zufall je Stunde festlegen: Dieselbe Lage ergibt dann immer dasselbe
var rechne_chemie := false     # jede Reaktion verbuchen, siehe GrowChemie
var chemie: GrowChemie
var liter_ges := 0.0
var _ppf1 := 1.0
var _stunde := 0
var _sammel := {}              # Mittelwerte des laufenden Tages

func starte(s: GrowSorte, substrat := "erde", topf := 11.0, saat := 0, genom := {}) -> void:
	GrowPflanze.zeitmassstab = 7.0
	GrowZeit.laeuft = false
	GrowZeit.minute = 6.0 * 60.0
	for k in get_children(): k.free()
	ernte = null
	netz_gemeldet = false
	chemie = null
	tag = 0.0
	_stunde = 0
	liter_ges = 0.0
	_sammel = {}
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
	_setze_pflanze(s, substrat, topf, saat, genom)
	if auto_klima: _klima_nach_phase()
	if spur or sichern: _neue_spur()

func _setze_pflanze(s: GrowSorte, substrat: String, topf: float, saat: int, genom: Dictionary) -> void:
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
	pflanze.problem.connect(func(t, st):
		if spur and st >= 2: spur.merke(tag, "warnung", t)
		ereignis.emit(t, st))

func laeuft_noch() -> bool: return ernte != null or (pflanze != null and is_instance_valid(pflanze) and pflanze.lebt())

func _klima_nach_phase() -> void:
	var b := pflanze.bluete
	if pflanze.alter < 10.0: licht = 250.0; feuchte = 68.0; ec = 0.4
	elif b <= 0.0: licht = 500.0; feuchte = 62.0; ec = 1.5
	elif b < 0.6: licht = 850.0; feuchte = 55.0; ec = 1.9
	else: licht = 900.0; feuchte = 48.0; ec = 1.7 if b < 0.9 else 1.0
	# Wachsen, bis sie eine gute Größe hat, dann in die Blüte schicken.
	# Im Scrog erst, wenn das Netz zu gut zwei Dritteln voll ist.
	if not pflanze.auto(): lichtstunden = 18.0 if b <= 0.0 and (pflanze.alter < 28.0 or (_im_netz() and pflanze.netz_voll() < NETZ_VOLL and pflanze.alter < 80.0)) else 12.0

# Ab hier stellen die meisten Grower beim Scrog auf Blüte um. Eine Faustregel, keine Messung:
# Beim Stretch füllt sich der Rest.
const NETZ_VOLL := 0.7
var netz_gemeldet := false
func _im_netz() -> bool: return pflanze.bau != null and pflanze.bau.netz_h > 0.0
func _netz_pruefen() -> void:
	if netz_gemeldet or not _im_netz() or pflanze.bluete > 0.0 or pflanze.netz_voll() < NETZ_VOLL: return
	netz_gemeldet = true
	if spur: spur.merke(tag, "gut", "Netz zu 70 % voll")
	ereignis.emit("Das Netz ist zu 70 % voll: Zeit für die Blüte", 1)

func in_bluete_schicken() -> void: lichtstunden = 12.0

func stunde() -> void:
	if fest: seed(hash([pflanze.saat if is_instance_valid(pflanze) else 0, _stunde]))
	if ernte:
		ernte.schritt(60.0, trocken_feuchte, trocken_temp)
		if chemie and _stunde % 24 == 0: chemie.trockne(ernte, GrowPflanze.raffer(), trocken_temp)
		if ernte.glas and _stunde % 24 == 0: ernte.luefte()
		_stunde += 1
		return
	if pflanze == null or not pflanze.lebt(): return
	if auto_klima and _stunde % 24 == 0: _klima_nach_phase()
	if _stunde % 24 == 0: _netz_pruefen()
	if spur and _stunde % 24 == 0: _schreibe_tag()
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
	if rechne_chemie:
		if chemie == null:
			chemie = GrowChemie.new()
			chemie.beginne(pflanze)
		elif _stunde % 24 == 23: chemie.rechne_tag(pflanze)
	if raum.tank:
		if _stunde % 72 == 0:
			raum.tank.leere()
			raum.tank.fuelle(40.0, ph if ph < 6.4 else 5.8, ec)
	elif auto_giessen and _stunde % 6 == 0 and pflanze.boden.feuchte() < 0.5: giesse()
	if spur: _sammle()
	_stunde += 1
	tag += 1.0 / 24.0
	if spur and not pflanze.lebt():
		_schreibe_tag(true)
		spur.ende = {"wie": "tot", "tag": int(tag), "gramm": 0.0}
		spur.merke(tag, "fehler", "Eingegangen")

func giesse() -> void:
	if raum.tank: return
	var m := maxf(10.0, 118.0 - pflanze.wasser)
	pflanze.giesse(m, ph, ec)
	liter_ges += m / 100.0 * (pflanze.boden.nutzbar() if pflanze.boden else pflanze.liter_wasser())

func schneide() -> void:
	if pflanze == null or pflanze.bluete < 0.5: return
	if spur: _schreibe_tag(true)
	ernte = pflanze.ernte()
	if spur and ernte:
		spur.ende = {"wie": "ernte", "tag": int(tag), "gramm": ernte.trocken_gramm()}
		spur.merke(tag, "gut", "Geerntet")

func zeichne() -> void:
	if pflanze == null or not is_instance_valid(pflanze) or ernte: return
	pflanze.sichtbar = true
	pflanze.zeichne()
	pflanze.sichtbar = false

func hoehe() -> float: return pflanze.bau.hoehe if pflanze and is_instance_valid(pflanze) and pflanze.bau else 0.0

# --- Mitschreiben ---------------------------------------------------------------------------
func _neue_spur() -> void:
	if spur == null or spur.tage() > 0: spur = GrowSpur.new()
	if spur.name == "": spur.name = sorte.name
	spur.sorte = sorte.name
	spur.flaeche = flaeche
	spur.ph_gut = [pflanze.substrat.ph_min, pflanze.substrat.ph_max]
	spur.aufbau = "%s, %s m² Platz" % ["Wassertank" if raum.tank else "%d Liter %s" % [roundi(pflanze.topf_liter), {"erde": "Erde", "coco": "Kokos", "living_soil": "lebende Erde"}.get(pflanze.substrat.id, "Erde")], GrowStil.komma(flaeche, 2)]

func _sammle() -> void:
	for x in [["temp", temp if raum.licht_an() else temp - 3.0], ["feuchte", feuchte], ["wasser", pflanze.wasser]]: _sammel[x[0]] = float(_sammel.get(x[0], 0.0)) + x[1]
	_sammel["n"] = int(_sammel.get("n", 0)) + 1
	if not raum.licht_an(): return
	_sammel["hell"] = int(_sammel.get("hell", 0)) + 1
	_sammel["mol"] = float(_sammel.get("mol", 0.0)) + licht * 0.0036
	_sammel["vpd"] = float(_sammel.get("vpd", 0.0)) + raum.vpd()
	var b := _bremse_genau()
	if b.is_empty(): return
	var br: Dictionary = _sammel.get_or_add("bremse", {})
	br[b.name] = float(br.get(b.name, 0.0)) + 1.05 - float(b.wert)
	spur.tipps[b.name] = b.tu

# Das Modell nennt nur "Wasser" oder "Wurzeln". Für die Auswertung zählt, ob es zu viel oder zu wenig
# war. Fäule, Schädlinge und Mehltau bremsen genauso, mit den Faktoren aus GrowPflanze.
func _bremse_genau() -> Dictionary:
	var b := pflanze.bremse().duplicate()
	if b.is_empty(): return b
	if b.name == "Wasser": b.name = "Nässe" if pflanze.wasser > 85.0 or pflanze.nass > 0.8 else ("Durst" if pflanze.wasser < 35.0 else ("Salz" if pflanze.ec_last() > 4.0 else "Wasser"))
	elif b.name == "Wurzeln" and pflanze.faeule > 0.1: b.name = "Fäule"
	for x in [["Fäule", 1.0 - pflanze.faeule * 0.7], ["Schädlinge", 1.0 - GrowPlage.druck(pflanze.befall) * 0.6], ["Mehltau", 1.0 - pflanze.mehltau * 0.35]]:
		if x[1] < minf(0.95, float(b.wert)): b = {"name": x[0], "wert": x[1], "tu": ""}
	return b

# Eine Zeile je Tag. Klima, Licht und Wasser sind Mittelwerte der letzten 24 Stunden.
# schluss: Der letzte Tag ist nicht voll. Dann gilt der Endstand für diesen Tag.
func _schreibe_tag(schluss := false) -> void:
	var t := int(_stunde / 24.0)
	if t < spur.tage():
		if not schluss: return
		spur.streiche_letzten()
	var n := maxi(1, int(_sammel.get("n", 0)))
	var hell := int(_sammel.get("hell", 0))
	var erst := int(_sammel.get("n", 0)) < 24
	var m := pflanze.massen()
	spur.schreibe({"hoehe": hoehe() * 100.0, "bluete": m.bluete, "blatt": m.blatt, "stamm": m.stamm, "wurzel": m.wurzel, "laub": m.laub_m2,
		"thc": pflanze.thc_jetzt(), "terpene": GrowTerpene.summe(pflanze.terpene()) / 10.0, "gesund": pflanze.gesund * 100.0,
		"wasser": pflanze.wasser if erst else _sammel.wasser / n, "ph": pflanze.ph, "ec": pflanze.ec_wirkt(),
		"ppfd": licht, "stunden": lichtstunden if erst else hell * 24.0 / n, "dli": licht * lichtstunden * 0.0036 if erst else float(_sammel.get("mol", 0.0)) * 24.0 / n,
		"temp": temp - 3.0 * (24.0 - lichtstunden) / 24.0 if erst else _sammel.temp / n, "feuchte": feuchte if erst else _sammel.feuchte / n, "vpd": raum.vpd() if hell == 0 else _sammel.vpd / hell,
		"liter": liter_ges, "plage": pflanze.plage * 100.0, "schimmel": pflanze.schimmel * 100.0, "reife": clampf(pflanze.bluete, 0.0, 1.5) * 100.0})
	var br: Dictionary = _sammel.get("bremse", {})
	var wer := ""
	for k in br: if wer == "" or br[k] > br[wer]: wer = k
	spur.bremse.append(wer)
	var ph_ := pflanze.phase()
	if spur.phasen.is_empty() or spur.phasen[-1][1] != ph_: spur.phasen.append([t, ph_])
	_sammel = {}
	if sichern and not schluss: spur.fotos.append(foto())

# --- Schnappschuss --------------------------------------------------------------------------
# Alles, was eine Pflanze und ihr Zelt ausmacht, als Kopie. Nicht über speichern(): Dort fehlt, was
# ein Spielstand nicht braucht, und dann käme beim Weiterrechnen etwas anderes heraus.
const EINSTELLUNG := ["licht", "lichtstunden", "temp", "feuchte", "ec", "ph", "auto_giessen", "auto_klima", "plagen_kommen", "trocken_temp", "trocken_feuchte", "tag", "_stunde", "liter_ges", "netz_gemeldet"]
static var _felder := {}
static func _namen(o: Object) -> Array:
	var k: Script = o.get_script()
	if not _felder.has(k):
		var l := []
		for p in o.get_property_list(): if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: l.append(p.name)
		_felder[k] = l
	return _felder[k]

static func _kopie(o: Object) -> Dictionary:
	var d := {}
	for n in _namen(o):
		var v = o.get(n)
		if v is Object:
			if v is RandomNumberGenerator: d[n] = {"_zufall": [v.seed, v.state]}
			elif v is GrowBoden or v is GrowAufbau or v is GrowTank or v is GrowSchaltuhr: d[n] = {"_teil": _kopie(v)}
			elif not v is Node: d[n] = {"_selbst": v}
		elif v is Array or v is Dictionary: d[n] = v.duplicate() if n == "verlauf" else v.duplicate(true)
		elif typeof(v) >= TYPE_PACKED_BYTE_ARRAY: d[n] = v.duplicate()
		else: d[n] = v
	return d

static func _setze(o: Object, d: Dictionary) -> void:
	for n in d:
		var v = d[n]
		if v is Dictionary and v.has("_zufall"):
			var r: RandomNumberGenerator = o.get(n)
			r.seed = v._zufall[0]
			r.state = v._zufall[1]
		elif v is Dictionary and v.has("_teil"):
			# Eine andere Pflanze kann einen Tank haben, wo hier keiner ist.
			if o.get(n) == null: o.set(n, GrowTank.new() if n == "tank" else (GrowBoden.new() if n == "boden" else GrowAufbau.new(0.12, 1)))
			_setze(o.get(n), v._teil)
		elif v is Dictionary and v.has("_selbst"): o.set(n, v._selbst)
		elif v is Array or v is Dictionary: o.set(n, v.duplicate() if n == "verlauf" else v.duplicate(true))
		elif typeof(v) >= TYPE_PACKED_BYTE_ARRAY: o.set(n, v.duplicate())
		else: o.set(n, v)

func foto() -> Dictionary:
	var d := {"uhr": GrowZeit.minute, "raum": _kopie(raum), "sammel": _sammel.duplicate(true)}
	for e in EINSTELLUNG: d[e] = get(e)
	if chemie: d["chemie"] = chemie.foto()
	if ernte: d["ernte"] = _kopie(ernte)
	else: d["pflanze"] = _kopie(pflanze)
	return d

func _stelle_her(d: Dictionary) -> void:
	for e in EINSTELLUNG: set(e, d[e])
	if absf(tag - roundf(tag)) < 0.0001: tag = roundf(tag)      # 48 statt 47,9999
	_sammel = d.sammel.duplicate(true)
	GrowZeit.minute = d.uhr
	_setze(raum, d.raum)
	chemie = GrowChemie.aus_foto(d.chemie) if d.has("chemie") else null
	if d.has("ernte"):
		if ernte == null: ernte = GrowErnte.new()
		_setze(ernte, d.ernte)
		if is_instance_valid(pflanze): pflanze.queue_free()
		return
	ernte = null
	if is_instance_valid(pflanze) and pflanze.is_queued_for_deletion(): raum.remove_child(pflanze)
	if not is_instance_valid(pflanze) or pflanze.is_queued_for_deletion():
		var s: GrowSorte = d.pflanze.sorte._selbst
		_setze_pflanze(s, d.pflanze.substrat._selbst.id, d.pflanze.topf_liter, d.pflanze.saat, d.pflanze.genom)
	pflanze._laedt = true
	_setze(pflanze, d.pflanze)
	pflanze._laedt = false
	pflanze._schluessel = ""       # neu zeichnen
	pflanze.sichtbar = false

# --- Vor und zurück ---------------------------------------------------------------------------
# Der letzte Tag, den es schon gibt. Im Rückblick liegt er in der Zukunft.
func im_rueckblick() -> bool: return spur != null and not spur.heute.is_empty()
func letzter_tag() -> float: return spur.heute.tag if im_rueckblick() else tag

func gehe_zu(t: float) -> void:
	if spur == null or spur.fotos.is_empty(): return
	if t >= letzter_tag() - 0.001:
		if im_rueckblick(): _stelle_her(spur.heute)
		spur.heute = {}
		return
	if not im_rueckblick(): spur.heute = foto()
	_stelle_her(spur.fotos[clampi(int(t), 0, spur.fotos.size() - 1)])

# Einen anderen aufgezeichneten Grow ins Zelt stellen, an einem bestimmten Tag.
func oeffne(s: GrowSpur, t: float) -> void:
	if s == null or s.fotos.is_empty(): return
	if s != spur:
		if spur and spur.heute.is_empty() and not spur.fotos.is_empty(): spur.heute = foto()
		spur = s
		if s.heute.is_empty(): s.heute = s.fotos[-1]
		_stelle_her(s.fotos[0])      # damit letzter_tag() zu diesem Grow gehört
	gehe_zu(t)
	sorte = pflanze.sorte if ernte == null else ernte.sorte

# Von hier an neu. Der alte Verlauf kommt zurück, damit man vergleichen kann.
func ab_hier_neu() -> GrowSpur:
	if not im_rueckblick(): return null
	var alt := spur
	spur = alt.bis(int(tag))
	spur.merke(tag, "neu", "Ab hier neu")
	return alt
