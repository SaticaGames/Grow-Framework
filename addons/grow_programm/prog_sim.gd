class_name ProgSim
extends Node3D
# Ein Zelt oder Raum mit einer oder mehreren Pflanzen. Kein Spiel darum herum: Regler rein,
# Pflanze raus. Eine Stunde ist ein Rechenschritt.
#
# Jede Pflanze wird einzeln gerechnet: eigener Samen, eigenes Erbgut, eigene Hormone und Enzyme, eigene
# Chemie, eigenes Licht an ihrem Platz. Es gibt keine Kopien.
# pflanze, ernte, chemie und liter_ges gehören immer zu der Pflanze, die gerade gewählt ist (wahl).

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
# {"art": "zelt" oder "raum", "b", "t", "h"} in Metern. Leer: wie früher, eine Pflanze ohne Zelt herum.
var zelt := {}
var zahl := 1                  # so viele Pflanzen stehen darin
var plaetze := []              # je Pflanze {"ort": Vector2, "hell": 1.0 = so hell wie im Durchschnitt}
var stellen := []              # je Pflanze {"pflanze", "ernte", "chemie", "liter"}
var wahl := 0                  # welche davon gerade dran ist
var strom_ges := 0.0           # kWh, das ganze Zelt
var lampe_hoch := 1.0          # so hoch hängt die Lampe gerade, in Metern
var _hell := []                # je Pflanze: Licht bei jedem Abstand aus STUFEN
var _abstand := []             # je Pflanze: Zentimeter bis zur Lampe
var _ppf1 := 1.0
var _stunde := 0
var _sammel := {}              # Mittelwerte des laufenden Tages

func starte(s: GrowSorte, substrat := "erde", topf := 11.0, saat := 0, genom := {}) -> void:
	GrowPflanze.zeitmassstab = 7.0
	GrowZeit.laeuft = false
	GrowZeit.minute = 6.0 * 60.0
	for k in get_children(): k.free()
	_eng = false
	_geschickt = false
	ernte = null
	netz_gemeldet = false
	chemie = null
	tag = 0.0
	_stunde = 0
	liter_ges = 0.0
	strom_ges = 0.0
	stellen = []
	wahl = 0
	_sammel = {}
	sorte = s
	raum = Zimmer.new()
	var l := GrowLampe.new()
	l.ppf = 400.0; l.watt = 400; l.waerme = 0.0
	raum.lampe = l
	if zelt.is_empty():
		zahl = 1
		plaetze = [{"ort": Vector2.ZERO, "hell": 1.0}]
		raum.groesse = Vector3(1.0, 2.2, 1.0)
		raum.lampen_zahl = 4; raum.lampen_abstand = 70.0
	else:
		raum.groesse = Vector3(zelt.b, zelt.h, zelt.t)
		var la := GrowZelt.lampen(zelt.b, zelt.t)
		l.masse = la.masse
		raum.lampen_plaetze = la.orte
		flaeche = zelt.b * zelt.t / zahl
	raum.abluft = 3; raum.entfeuchter = 1; raum.ventilator = 1; raum.lichtstunden = 18.0
	if substrat == "hydro":
		raum.tank = GrowTank.new()
		raum.tank.groesse = 40.0 * zahl
		raum.tank.zulauf = true; raum.tank.kuehlung = true
		raum.tank.fuelle(raum.tank.groesse, 5.8, ec)
	add_child(raum)
	if zelt.is_empty(): _ppf1 = l.ppf / raum.ppfd(0.0, 0.0)
	else: _verteile()
	var erste := saat if saat > 0 else randi() % 99999 + 1
	for i in zahl:
		wahl = i
		stellen.append({"pflanze": null, "ernte": null, "chemie": null, "liter": 0.0})
		chemie = null
		_setze_pflanze(s, substrat, topf, erste if i == 0 else absi(hash([erste, i])) % 99999 + 1, genom)
	nimm(0)
	if not zelt.is_empty(): _richte_lampe()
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
	var nr := wahl
	if wahl < stellen.size(): stellen[wahl].pflanze = pflanze
	_stelle_hin()
	pflanze.problem.connect(func(t, st):
		var wer := "" if zahl == 1 else "Pflanze %d: " % (nr + 1)
		if spur and st >= 2: spur.merke(tag, "warnung", wer + t)
		ereignis.emit(wer + t, st))

# --- Mehrere Pflanzen -----------------------------------------------------------------------
const HOECHSTENS := 16         # mehr rechnet das Programm nicht: Jede kostet so viel wie die erste
const LAMPE_UEBER := 0.35      # so hoch über der Spitze hängt die Lampe, solange das Zelt es hergibt
const OBEN_WEG := 0.25         # so viel brauchen Stangen, Seile und die Lampe selbst
const STUFEN := [0.10, 0.15, 0.20, 0.25, 0.30, 0.35, 0.45, 0.60, 0.80, 1.10, 1.50, 2.20]

# Ein Raum, in dem für jede Pflanze schon ausgerechnet ist, wie hell es bei ihr ist.
class Zimmer extends GrowRaum:
	var an_platz := {}         # Platz in Zentimetern -> µmol
	func ppfd(x := 0.0, z := 0.0) -> float:
		if an_platz.is_empty(): return super(x, z)
		var k := Vector2i(roundi(x * 100.0), roundi(z * 100.0))
		return float(an_platz[k]) if an_platz.has(k) else float(an_platz.values()[0])

# Eine andere gerechnete Pflanze nach vorn holen.
func nimm(i: int) -> void:
	if stellen.is_empty(): return
	if wahl < stellen.size(): _lege_weg()
	wahl = clampi(i, 0, stellen.size() - 1)
	var s: Dictionary = stellen[wahl]
	pflanze = s.pflanze if is_instance_valid(s.pflanze) else null
	ernte = s.ernte
	chemie = s.chemie
	liter_ges = s.liter
func _lege_weg() -> void: stellen[wahl] = {"pflanze": pflanze if is_instance_valid(pflanze) else null, "ernte": ernte, "chemie": chemie, "liter": liter_ges}

# Einmal für jede Pflanze.
func jede(tu: Callable) -> void:
	var w := wahl
	for i in stellen.size():
		nimm(i)
		tu.call()
	nimm(w)
# Durchschnitt über alle Pflanzen im Zelt.
func mittel(was: Callable) -> float:
	if stellen.size() <= 1: return float(was.call())
	var s := [0.0]
	jede(func(): s[0] += float(was.call()))
	return s[0] / stellen.size()
func lebt_eine() -> bool:
	if stellen.size() <= 1: return pflanze != null and is_instance_valid(pflanze) and pflanze.lebt()
	return stellen.any(func(s): return is_instance_valid(s.pflanze) and s.pflanze.lebt())
func hoechste() -> float:
	var h := 0.0
	for s in stellen: if is_instance_valid(s.pflanze) and s.pflanze.bau and s.ernte == null: h = maxf(h, s.pflanze.bau.hoehe)
	return h

# Wer steht wo, und wie hell ist es dort? Unter der Lampe mehr, in den Ecken weniger.
func _verteile() -> void:
	var orte := GrowZelt.plaetze(zahl, zelt.b, zelt.t)
	var hell := []
	raum.lampen_abstand = LAMPE_UEBER * 100.0
	for o in orte: hell.append(_hell_bei(o))
	var schnitt: float = maxf(hell.reduce(func(a, b): return a + b, 0.0) / hell.size(), 0.001)
	_ppf1 = raum.lampe.ppf / schnitt
	plaetze = []
	_hell = []
	for i in orte.size():
		plaetze.append({"ort": orte[i], "hell": hell[i] / schnitt})
		var l := []
		for a in STUFEN:
			raum.lampen_abstand = a * 100.0
			l.append(_hell_bei(orte[i]) / schnitt)
		_hell.append(l)
	raum.lampen_abstand = LAMPE_UEBER * 100.0

# Fünf Messpunkte: Die Triebspitzen stehen nicht alle genau über dem Topf.
func _hell_bei(o: Vector2) -> float:
	var s := 0.0
	for d in [Vector2.ZERO, Vector2(0.06, 0.06), Vector2(-0.06, 0.06), Vector2(0.06, -0.06), Vector2(-0.06, -0.06)]: s += raum._ppfd_genau(o.x + d.x, o.y + d.y)
	return s / 5.0

func _stelle_hin() -> void:
	if pflanze == null or wahl >= stellen.size() or plaetze.is_empty(): return
	var o: Vector2 = plaetze[wahl].ort
	pflanze.position = Vector3(o.x, 0, o.y)
	if zelt.is_empty(): return
	if pflanze.bau == null: pflanze.baue_auf()
	var frei := Vector2(zelt.b, zelt.t) - Vector2(0.16, 0.16)
	pflanze.bau.wand = Rect2(-frei * 0.5 - o, frei)

# Die Lampe hängt 35 cm über der höchsten Spitze, aber nicht höher, als das Zelt es zulässt.
# Danach steht fest, wie viel Licht bei jeder Pflanze ankommt. Kleine Nachbarn bekommen weniger.
func _richte_lampe() -> void:
	var topf := GrowZelt.topf_hoch(pflanze.topf_liter) if pflanze else 0.24
	lampe_hoch = minf(topf + hoechste() + LAMPE_UEBER, float(zelt.h) - OBEN_WEG)
	var da := {}
	_abstand = []
	for i in stellen.size():
		var h: float = stellen[i].pflanze.bau.hoehe if is_instance_valid(stellen[i].pflanze) and stellen[i].pflanze.bau else 0.0
		var a := lampe_hoch - topf - h
		_abstand.append(a * 100.0)
		var o: Vector2 = plaetze[i].ort
		da[Vector2i(roundi(o.x * 100.0), roundi(o.y * 100.0))] = licht * _schein(i, a)
	raum.an_platz = da

# Wie viel vom eingestellten Licht bei Pflanze i ankommt, wenn die Lampe a Meter über ihr hängt.
func _schein(i: int, a: float) -> float:
	if zelt.is_empty(): return 1.0
	var l: Array = _hell[i]
	# Näher als 10 cm: Blätter liegen an der Lampe an und verbrennen. Wie stark, ist geschätzt.
	if a <= STUFEN[0]: return l[0] * lerpf(2.5, 1.0, clampf(a / STUFEN[0], 0.0, 1.0))
	for k in range(1, STUFEN.size()): if a <= STUFEN[k]: return lerpf(l[k - 1], l[k], inverse_lerp(STUFEN[k - 1], STUFEN[k], a))
	return l[-1]
func licht_an_der_spitze() -> float: return licht if zelt.is_empty() or _abstand.size() <= wahl else licht * _schein(wahl, _abstand[wahl] / 100.0)
func abstand() -> float: return _abstand[wahl] if wahl < _abstand.size() else 35.0
func watt() -> float: return raum.lampe.ppf * maxi(1, raum.lampen_zahl) / GrowSpur.LED

# Bis hierhin darf sie wachsen, ohne dass die Lampe näher als 20 cm hängt.
func hoehe_erlaubt() -> float: return 9.0 if zelt.is_empty() else float(zelt.h) - OBEN_WEG - 0.20 - (GrowZelt.topf_hoch(pflanze.topf_liter) if pflanze else 0.24)

var _eng := false
func _an_der_lampe() -> void:
	if zelt.is_empty() or _abstand.is_empty(): return
	var nah: float = _abstand.min()
	if nah > 12.0:
		if nah > 18.0: _eng = false
		return
	if auto_klima:
		# So machen es Grower: Was an die Lampe stößt, wird in der Mitte geknickt und umgelegt.
		var g := [0]
		jede(func(): if pflanze and pflanze.lebt() and _abstand[wahl] <= 12.0: for k in 3: if pflanze.knicke(): g[0] += 1)
		if g[0] > 0:
			if spur: spur.merke(tag, "hand", "Geknickt, sie stieß an die Lampe")
			ereignis.emit("Sie stieß an die Lampe. Die höchsten Triebe wurden geknickt.", 2)
			return
	if _eng: return
	_eng = true
	if spur: spur.merke(tag, "warnung", "Zu nah an der Lampe")
	ereignis.emit("Sie stößt an die Lampe. Knicken oder runterbinden, sonst verbrennt die Spitze.", 2)

func laeuft_noch() -> bool: return ernte != null or lebt_eine()

func _klima_nach_phase() -> void:
	var b := pflanze.bluete
	if pflanze.alter < 10.0: licht = 250.0; feuchte = 68.0; ec = 0.4
	elif b <= 0.0: licht = 500.0; feuchte = 62.0; ec = 1.5
	elif b < 0.6: licht = 850.0; feuchte = 55.0; ec = 1.9
	else: licht = 900.0; feuchte = 48.0; ec = 1.7 if b < 0.9 else 1.0
	# Wachsen, bis sie eine gute Größe hat, dann in die Blüte schicken.
	# Im Scrog erst, wenn das Netz zu gut zwei Dritteln voll ist.
	if pflanze.auto(): return
	var war := lichtstunden
	# Einmal umgestellt heißt umgestellt: Hin und her würde sie nur durcheinanderbringen.
	if _zu_hoch(): _geschickt = true
	lichtstunden = 18.0 if b <= 0.0 and not _geschickt and (pflanze.alter < 28.0 or (_im_netz() and pflanze.netz_voll() < NETZ_VOLL and pflanze.alter < 80.0)) else 12.0
	if war > 12.0 and lichtstunden <= 12.0 and pflanze.alter < 28.0 and b <= 0.0:
		if spur: spur.merke(tag, "hand", "In die Blüte, sonst wird sie zu hoch")
		ereignis.emit("In die Blüte geschickt, sonst wird sie zu hoch fürs Zelt.", 2)

# Nach dem Umstellen streckt sie sich noch kräftig: Im Modell wird sie etwa dreimal so hoch, kleine
# noch etwas mehr.
var _geschickt := false
func _zu_hoch() -> bool: return not zelt.is_empty() and pflanze.alter >= 12.0 and not _im_netz() and hoechste() * (3.0 if pflanze.alter < 18.0 else 2.6) > hoehe_erlaubt()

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
	var w := wahl
	nimm(0)
	_rechne_stunde()
	nimm(w)

func _rechne_stunde() -> void:
	if fest: seed(hash([pflanze.saat if is_instance_valid(pflanze) else 0, _stunde]))
	if ernte:
		for i in stellen.size():
			nimm(i)
			if ernte == null: continue
			ernte.schritt(60.0, trocken_feuchte, trocken_temp)
			if chemie and _stunde % 24 == 0: chemie.trockne(ernte, GrowPflanze.raffer(), trocken_temp)
			if ernte.glas and _stunde % 24 == 0: ernte.luefte()
		_stunde += 1
		return
	if not lebt_eine(): return
	if auto_klima and _stunde % 24 == 0 and pflanze: _klima_nach_phase()
	if _stunde % 24 == 0 and pflanze: _netz_pruefen()
	if spur and _stunde % 24 == 0: _schreibe_tag()
	GrowPflanze.bonus["plage"] = 1.0 if plagen_kommen else 0.0
	# Pilze kommen mit den Plagen, oder wenn jemand die Luft selbst einstellt und es übertreibt.
	GrowPflanze.bonus["schimmel"] = 1.0 if plagen_kommen or not auto_klima else 0.0
	raum.lampe.ppf = _ppf1 * licht
	raum.lampe.watt = int(raum.lampe.ppf / 2.7)
	if absf(raum.lichtstunden - lichtstunden) > 0.01: raum.lichtstunden = lichtstunden
	if not zelt.is_empty():
		_richte_lampe()
		if _stunde % 24 == 12: _an_der_lampe()
	var t := temp if raum.licht_an() else temp - 3.0
	raum.temp = t - (raum.kronen_temp() - raum.temp)
	raum.feuchte = feuchte
	GrowZeit.minute += 60.0
	raum._schritt(60.0)
	raum.temp = t - (raum.kronen_temp() - raum.temp)
	raum.feuchte = feuchte
	for i in stellen.size():
		if i > 0:
			nimm(i)
			if fest and pflanze: seed(hash([pflanze.saat, _stunde]))
		if pflanze == null or not pflanze.lebt(): continue
		pflanze._schritt(60.0)
		if rechne_chemie:
			if chemie == null:
				chemie = GrowChemie.new()
				chemie.beginne(pflanze)
			elif _stunde % 24 == 23: chemie.rechne_tag(pflanze)
		if raum.tank == null and auto_giessen and _stunde % 6 == 0 and pflanze.boden.feuchte() < 0.5: giesse()
	nimm(0)
	if raum.tank and _stunde % 72 == 0:
		raum.tank.leere()
		raum.tank.fuelle(raum.tank.groesse, ph if ph < 6.4 else 5.8, ec)
	if not zelt.is_empty() and raum.licht_an(): strom_ges += watt() / 1000.0
	if spur: _sammle()
	_stunde += 1
	tag += 1.0 / 24.0
	if spur and not lebt_eine():
		_schreibe_tag(true)
		spur.ende = {"wie": "tot", "tag": int(tag), "gramm": 0.0}
		spur.merke(tag, "fehler", "Eingegangen" if zahl == 1 else "Alle eingegangen")

func giesse() -> void:
	if raum.tank or pflanze == null: return
	var m := maxf(10.0, 118.0 - pflanze.wasser)
	pflanze.giesse(m, ph, ec)
	liter_ges += m / 100.0 * (pflanze.boden.nutzbar() if pflanze.boden else pflanze.liter_wasser())

# Reif sind sie, wenn der Durchschnitt es ist. Geschnitten wird alles am selben Tag.
func reife() -> float: return mittel(func(): return pflanze.bluete if pflanze and pflanze.lebt() else 0.0)

func schneide() -> void:
	if ernte or reife() < 0.5: return
	if spur: _schreibe_tag(true)
	jede(func(): if pflanze and pflanze.lebt() and pflanze.bluete >= 0.2: ernte = pflanze.ernte())
	if ernte == null: for i in stellen.size(): if stellen[i].ernte: nimm(i)
	if spur == null or ernte == null: return
	var je := []
	jede(func(): je.append(ernte.trocken_gramm() if ernte else 0.0))
	var summe: float = je.reduce(func(x, y): return x + y, 0.0)
	spur.ende = {"wie": "ernte", "tag": int(tag), "gramm": summe / je.size()}
	if zahl > 1:
		spur.ende["gesamt"] = summe
		spur.ende["je"] = je
	spur.merke(tag, "gut", "Geerntet")

func trocken_gesamt() -> float: return mittel(func(): return ernte.trocken_gramm() if ernte else 0.0) * zahl

# nur_eine: nur die gewählte Pflanze, sonst reihum immer eine. Neu gemalt wird nur, was sich verändert hat.
var _malt := 0
func zeichne(nur_eine := true) -> void:
	if stellen.is_empty(): return
	var i := wahl
	if not nur_eine:
		_malt = (_malt + 1) % stellen.size()
		i = _malt
	var q = pflanze if i == wahl else stellen[i].pflanze
	if not is_instance_valid(q) or q == null or (ernte if i == wahl else stellen[i].ernte): return
	q.sichtbar = true
	q.zeichne()
	q.sichtbar = false

# Was im Bild zu sehen ist: alle, oder nur eine.
func zeige_nur(nr: int) -> void:
	for i in stellen.size():
		var q = pflanze if i == wahl else stellen[i].pflanze
		if is_instance_valid(q): q.visible = nr < 0 or nr == i

func hoehe() -> float: return pflanze.bau.hoehe if pflanze and is_instance_valid(pflanze) and pflanze.bau else 0.0

# --- Mitschreiben ---------------------------------------------------------------------------
func _neue_spur() -> void:
	if spur == null or spur.tage() > 0: spur = GrowSpur.new()
	if spur.name == "": spur.name = sorte.name
	spur.sorte = sorte.name
	spur.flaeche = flaeche
	spur.zelt = zelt.duplicate()
	spur.zahl = zahl
	spur.ph_gut = [pflanze.substrat.ph_min, pflanze.substrat.ph_max]
	spur.aufbau = "%s, %s m² Platz" % ["Wassertank" if raum.tank else "%d Liter %s" % [roundi(pflanze.topf_liter), {"erde": "Erde", "coco": "Kokos", "living_soil": "lebende Erde"}.get(pflanze.substrat.id, "Erde")], GrowStil.komma(flaeche, 2)]
	if not zelt.is_empty(): spur.aufbau = "%s im %s, %s" % ["1 Pflanze" if zahl == 1 else "%d Pflanzen" % zahl, zelt_name(zelt), spur.aufbau.get_slice(",", 0)]

static func zelt_name(z: Dictionary) -> String:
	if z.is_empty(): return "Zelt"
	if z.art == "raum": return "Raum mit %s x %s m" % [GrowStil.komma(z.b, 1), GrowStil.komma(z.t, 1)]
	return "Zelt %d x %d x %d cm" % [roundi(z.b * 100.0), roundi(z.t * 100.0), roundi(z.h * 100.0)]

func _sammle() -> void:
	for x in [["temp", temp if raum.licht_an() else temp - 3.0], ["feuchte", feuchte], ["wasser", mittel(func(): return pflanze.wasser if pflanze else 0.0)]]: _sammel[x[0]] = float(_sammel.get(x[0], 0.0)) + x[1]
	_sammel["n"] = int(_sammel.get("n", 0)) + 1
	if not raum.licht_an(): return
	_sammel["hell"] = int(_sammel.get("hell", 0)) + 1
	_sammel["mol"] = float(_sammel.get("mol", 0.0)) + mittel(licht_an_der_spitze) * 0.0036
	_sammel["vpd"] = float(_sammel.get("vpd", 0.0)) + raum.vpd()
	jede(func():
		if pflanze == null or not pflanze.lebt(): return
		var b := _bremse_genau()
		if b.is_empty(): return
		var br: Dictionary = _sammel.get_or_add("bremse", {})
		br[b.name] = float(br.get(b.name, 0.0)) + (1.05 - float(b.wert))
		spur.tipps[b.name] = b.tu)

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
	# Bei mehreren Pflanzen ist jede Zahl der Durchschnitt.
	var je := []
	jede(func(): if pflanze: je.append(_messe()))
	var m: Dictionary = je[0]
	if je.size() > 1: for k in m: m[k] = je.reduce(func(a, x): return a + float(x[k]), 0.0) / je.size()
	spur.schreibe({"hoehe": m.hoehe, "bluete": m.bluete, "blatt": m.blatt, "stamm": m.stamm, "wurzel": m.wurzel, "laub": m.laub_m2,
		"thc": m.thc, "terpene": m.terpene, "gesund": m.gesund, "wasser": m.wasser if erst else _sammel.wasser / n, "ph": m.ph, "ec": m.ec,
		"ppfd": m.ppfd, "stunden": lichtstunden if erst else hell * 24.0 / n, "dli": m.ppfd * lichtstunden * 0.0036 if erst else float(_sammel.get("mol", 0.0)) * 24.0 / n,
		"temp": temp - 3.0 * (24.0 - lichtstunden) / 24.0 if erst else _sammel.temp / n, "feuchte": feuchte if erst else _sammel.feuchte / n, "vpd": raum.vpd() if hell == 0 else _sammel.vpd / hell,
		"liter": m.liter, "plage": m.plage, "schimmel": m.schimmel, "reife": m.reife, "strom": strom_ges / zahl})
	if zelt.is_empty(): spur.werte.strom[-1] = spur.strom_gerechnet()
	var br: Dictionary = _sammel.get("bremse", {})
	var wer := ""
	for k in br: if wer == "" or br[k] > br[wer]: wer = k
	spur.bremse.append(wer)
	var ph_ := pflanze.phase() if pflanze else String(spur.phasen[-1][1] if not spur.phasen.is_empty() else "")
	if spur.phasen.is_empty() or spur.phasen[-1][1] != ph_: spur.phasen.append([t, ph_])
	_sammel = {}
	if not sichern or schluss: return
	# Bei vielen Pflanzen nur jeden zweiten oder dritten Tag, sonst läuft der Speicher voll.
	var alle := 1 if zahl <= 6 else (2 if zahl <= 12 else 3)
	spur.fotos.append(foto() if t % alle == 0 or spur.fotos.is_empty() else spur.fotos[-1])

func _messe() -> Dictionary:
	var m := pflanze.massen()
	return {"hoehe": hoehe() * 100.0, "bluete": m.bluete, "blatt": m.blatt, "stamm": m.stamm, "wurzel": m.wurzel, "laub_m2": m.laub_m2, "thc": pflanze.thc_jetzt(), "terpene": GrowTerpene.summe(pflanze.terpene()) / 10.0,
		"gesund": pflanze.gesund * 100.0, "wasser": pflanze.wasser, "ph": pflanze.ph, "ec": pflanze.ec_wirkt(), "ppfd": licht_an_der_spitze(), "liter": liter_ges, "plage": pflanze.plage * 100.0,
		"schimmel": pflanze.schimmel * 100.0, "reife": clampf(pflanze.bluete, 0.0, 1.5) * 100.0}

# --- Schnappschuss --------------------------------------------------------------------------
# Alles, was eine Pflanze und ihr Zelt ausmacht, als Kopie. Nicht über speichern(): Dort fehlt, was
# ein Spielstand nicht braucht, und dann käme beim Weiterrechnen etwas anderes heraus.
const EINSTELLUNG := ["licht", "lichtstunden", "temp", "feuchte", "ec", "ph", "auto_giessen", "auto_klima", "plagen_kommen", "trocken_temp", "trocken_feuchte", "tag", "_stunde", "netz_gemeldet", "flaeche", "zahl", "strom_ges", "lampe_hoch", "_ppf1", "_eng", "_geschickt"]
const LISTEN := ["zelt", "plaetze", "_hell", "_abstand"]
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
	for e in LISTEN: d[e] = get(e).duplicate(true)
	d["stellen"] = []
	jede(func():
		var x := {"liter": liter_ges}
		if chemie: x["chemie"] = chemie.foto()
		if ernte: x["ernte"] = _kopie(ernte)
		elif pflanze: x["pflanze"] = _kopie(pflanze)
		d.stellen.append(x))
	return d

func _stelle_her(d: Dictionary) -> void:
	var w := wahl
	for e in EINSTELLUNG: set(e, d[e])
	for e in LISTEN: set(e, d[e].duplicate(true))
	if absf(tag - roundf(tag)) < 0.0001: tag = roundf(tag)      # 48 statt 47,9999
	_sammel = d.sammel.duplicate(true)
	GrowZeit.minute = d.uhr
	_setze(raum, d.raum)
	nimm(0)
	# Ein anderer Grow kann mehr oder weniger Pflanzen haben.
	while stellen.size() > d.stellen.size():
		var weg = stellen.pop_back().pflanze
		if is_instance_valid(weg): weg.free()
	while stellen.size() < d.stellen.size(): stellen.append({"pflanze": null, "ernte": null, "chemie": null, "liter": 0.0})
	for i in d.stellen.size():
		nimm(i)
		_stelle_eine_her(d.stellen[i])
	nimm(w)

func _stelle_eine_her(d: Dictionary) -> void:
	liter_ges = d.liter
	chemie = GrowChemie.aus_foto(d.chemie) if d.has("chemie") else null
	if not d.has("pflanze"):
		if d.has("ernte"):
			if ernte == null: ernte = GrowErnte.new()
			_setze(ernte, d.ernte)
		else: ernte = null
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
	_stelle_hin()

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
