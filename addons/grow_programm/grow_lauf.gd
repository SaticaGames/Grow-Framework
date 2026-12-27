class_name GrowLauf
extends ProgSim
# Ein ganzer Grow mit einem Menschen dahinter: Er hat ein Zelt, Gewohnheiten und macht Fehler.
# Jeder Fehler hat einen Anfang und ein Ende (dann hat er ihn bemerkt und behoben).
#
# Daraus entstehen die Grow-Berichte, und daraus kommt die Antwort auf "Was bringt es, wenn ich
# jetzt eingreife?": derselbe Grow einmal mit und einmal ohne Ende des Fehlers.
#
# plan: {"saat", "sorte" (GrowSorte), "auto", "substrat", "topf", "flaeche", "ppfd", "veg_tage",
#        "temp", "feuchte_wuchs", "feuchte_bluete", "ernte_bei", "koennen" 0..1, "toppen",
#        "fehler": [{"id", "von", "bis"}]}       von und bis in Tagen ab Keimung, bis -1 = nie

const FEHLER := {
	"zuviel_wasser": "Gießt zu oft", "durst": "Gießt zu selten", "zuviel_duenger": "Düngt zu stark", "zuwenig_duenger": "Düngt zu wenig",
	"hitze": "Zu heiß im Zelt", "dunkel": "Lampe zu schwach oder zu hoch", "feucht": "Luft zu feucht", "ph": "Wasser mit falschem pH",
	"spinnmilben": "Spinnmilben", "blattlaeuse": "Blattläuse", "thripse": "Thripse", "trauermuecken": "Trauermücken", "mehltau": "Mehltau"}
const TIERE := ["spinnmilben", "blattlaeuse", "thripse", "trauermuecken"]
var plan := {}
var stunden := 0
var fertig := false
var wie := ""                    # "ernte" oder "tot"
var gegossen := 0
var liter := 0.0
var getan := []                  # was in dieser Woche geschah: [Tag, Kennung]
var _an := {}
var _behandelt := {}
var _getoppt := false
var _gebunden := false
var umgestellt := -1              # Tag, an dem auf 12 Stunden Licht gestellt wurde
var _trocken := false

func beginne(p: Dictionary) -> void:
	plan = p.duplicate(true)       # unterwegs kann ein Fehler dazukommen
	auto_klima = false
	auto_giessen = false
	flaeche = float(p.get("flaeche", 0.25))
	var s: GrowSorte = p.sorte
	if bool(p.get("auto", false)) != s.auto_bluete:
		s = s.duplicate()
		s.auto_bluete = bool(p.auto)
	seed(int(p.saat))
	starte(s, p.get("substrat", "erde"), float(p.get("topf", 11.0)), int(p.saat))
	stunden = 0
	fertig = false
	wie = ""
	gegossen = 0
	liter = 0.0
	getan = []
	_an = {}
	_behandelt = {}
	_getoppt = false
	_gebunden = false
	umgestellt = -1
	_trocken = false
	_schlimm = 0
	_seit_bluete = -1.0

# Was gerade geschah: für den Wochenbericht und für die Diagramme.
func _tat(k: String) -> void:
	getan.append([int(tag), k])
	if spur == null: return
	var t := k.split(":")
	if t.size() == 2: spur.merke(tag, "fehler" if t[0] == "an" else "gut", ("%s" if t[0] == "an" else "Behoben: %s") % FEHLER[t[1]])
	else: spur.merke(tag, "hand", {"toppen": "Getoppt", "binden": "Runtergebunden", "lst": "Runtergebunden", "lst2": "Nachgebunden", "netz": "Netz gespannt", "netz2": "Eingeflochten", "netz_voll": "Auf Blüte umgestellt"}.get(k, k))

func hat(id: String) -> bool: return bool(_an.get(id, false))

func bluetetag() -> int: return int(_seit_bluete)
var _seit_bluete := -1.0

# Wenn sie sichtbar leidet, wacht auch der Unaufmerksamste irgendwann auf.
var _schlimm := 0
const SCHLIMM := {"Staunässe": "zuviel_wasser", "Durst": "durst", "Überdüngt": "zuviel_duenger", "Verbrannte Spitzen": "zuviel_duenger", "Hitzestress": "hitze", "Luft zu feucht (VPD)": "feucht",
	"Spinnmilben": "spinnmilben", "Hanfblattläuse": "blattlaeuse", "Thripse": "thripse", "Echter Mehltau": "mehltau"}
func _aufwachen() -> void:
	var geduld := float(plan.get("geduld", -1.0))
	if geduld < 0.0: return
	var da := []
	for x in pflanze.probleme(): if x[1] >= 3 and SCHLIMM.has(x[0]) and hat(SCHLIMM[x[0]]): da.append(SCHLIMM[x[0]])
	if pflanze.schimmel > 0.10 and hat("feucht"): da.append("feucht")
	_schlimm = _schlimm + 1 if not da.is_empty() else 0
	if _schlimm > geduld:
		for f in plan.fehler: if f.id in da: f.bis = tag
		_schlimm = 0

# Mehltau kommt auch von selbst angeflogen. Dann gehört er genauso in den Bericht wie jeder Fehler.
func _angeflogen() -> void:
	# Schimmel in der Blüte: Dann war die Luft zu feucht, auch wenn es keiner geplant hatte.
	if pflanze.schimmel > 0.08 and not hat("feucht") and not _trocken:
		var g := float(plan.get("geduld", -1.0))
		if not plan.has("fehler"): plan["fehler"] = []
		plan.fehler.append({"id": "feucht", "von": tag, "bis": -1 if g < 0.0 else tag + 1.0 + roundi(g * 0.5)})
		_an["feucht"] = true
		_tat("an:feucht")
	if not pflanze.infekt.has("mehltau"): return
	# In der Halle ist er überall. Im sauberen Zelt zu Hause trifft es geschätzt nur jeden Vierten,
	# bei dem das Klima dafür passt.
	if not plan.has("kein_mehltau"): plan["kein_mehltau"] = absi(hash([int(plan.saat), "mehltau"])) % 100 >= 25
	if bool(plan.get("kein_mehltau", false)):
		pflanze.infekt.erase("mehltau")
		return
	if not plan.has("fehler"): plan["fehler"] = []
	if plan.fehler.any(func(f): return f.id == "mehltau"): return
	var geduld := float(plan.get("geduld", -1.0))
	plan.fehler.append({"id": "mehltau", "von": tag, "bis": -1 if geduld < 0.0 else tag + 4.0 + roundi(geduld * 1.2)})
	_an["mehltau"] = true
	_tat("an:mehltau")

func _fehler_pruefen() -> void:
	_aufwachen()
	_angeflogen()
	for f in plan.get("fehler", []):
		var id: String = f.id
		var bis := float(f.get("bis", -1))
		var jetzt := tag >= float(f.von) and (bis < 0.0 or tag < bis)
		if jetzt and not hat(id):
			_an[id] = true
			_tat("an:" + id)
			if id in TIERE: pflanze.bekomme_plage(id, float(f.get("menge", 0.02)))
			if id == "mehltau": pflanze.bekomme_seuche("mehltau", 0.08)
		elif not jetzt and hat(id):
			_an[id] = false
			_tat("aus:" + id)
			_behebe(id)

# Was ein vernünftiger Grower tut, sobald er weiß, was los ist.
func _behebe(id: String) -> void:
	match id:
		"zuviel_duenger": if pflanze.boden: pflanze.giesse(260.0, 6.3, 0.0)
		"feucht": if pflanze.schimmel > 0.0:
			_trocken = true
			# Befallenes großzügig wegschneiden: Das kostet Blüte, hält den Rest aber sauber.
			pflanze.schimmel = maxf(0.02, pflanze.schimmel * 0.6)
		"zuwenig_duenger": if pflanze.boden: pflanze.giesse(80.0, 6.3, 1.8)
	if id in TIERE or id == "mehltau": _behandelt[id] = tag

# Erst abspülen oder einsprühen, zwei Tage später Nützlinge, nach einer Woche noch einmal.
const HELFER := {"spinnmilben": ["persimilis"], "blattlaeuse": ["florfliegen", "schlupfwespen"], "thripse": ["raubmilben"], "trauermuecken": ["nematoden"]}
func _behandeln() -> void:
	if stunden % 24 != 0: return
	for id in _behandelt:
		var seit := roundi(tag - float(_behandelt[id]))
		if id == "mehltau":
			# Mehltau kommt gern wieder. Wer ihn einmal hatte, sucht bis zur Ernte weiter ab.
			if seit % 3 == 0 and pflanze.infekt.has("mehltau"): pflanze.behandle("kaliseife")
		elif seit == 0: pflanze.behandle("spray" if id != "trauermuecken" else "bti")
		elif seit == 2 or seit == 9 or seit == 18:
			for h in HELFER[id]: pflanze.setze_nuetzlinge(h, 1.0)

func stunde_weiter() -> void:
	if fertig: return
	# Jeden Tag frisch gesät: So kommt immer derselbe Grow heraus, auch wenn nebenbei etwas anderes rechnet.
	if stunden % 24 == 0:
		seed(int(plan.saat) * 1009 + int(tag))
		_fehler_pruefen()
	var b := pflanze.bluete
	var auto: bool = plan.get("auto", false)
	var lange: bool = auto or tag < float(plan.get("veg_tage", 28))
	if plan.get("form", "") == "scrog" and umgestellt < 0: lange = tag < 28.0 or (tag < 80.0 and not netz_gemeldet)
	if not lange and umgestellt < 0:
		umgestellt = int(tag)
		if plan.get("form", "") == "scrog": _tat("netz_voll")
	lichtstunden = 18.0 if lange else 12.0
	var voll := float(plan.get("ppfd", 600.0))
	licht = minf(voll, 250.0) if tag < 10.0 else (minf(voll, 450.0) if b <= 0.0 else voll)
	if hat("dunkel"): licht *= 0.35
	temp = float(plan.get("temp", 25.0)) + (9.0 if hat("hitze") else 0.0)
	feuchte = float(plan.get("feuchte_wuchs", 60.0)) if b <= 0.0 else float(plan.get("feuchte_bluete", 50.0))
	if _trocken: feuchte = minf(feuchte, 45.0)                        # nach Schimmel hält er die Luft trocken
	if _behandelt.has("mehltau"): feuchte = minf(feuchte, 45.0)     # trockenere Luft bremst ihn
	if hat("feucht"): feuchte = minf(88.0, feuchte + 20.0)
	if hat("hitze"): feuchte = maxf(25.0, feuchte - 12.0)
	ph = 8.4 if hat("ph") else 6.3
	ec = 0.3 if tag < 10.0 else (1.4 if b <= 0.0 else (1.7 if b < 0.85 else 0.8))
	if hat("zuviel_duenger"): ec = 5.5
	if hat("zuwenig_duenger"): ec = 0.0
	plagen_kommen = false
	stunde()
	# Schimmel in der Blüte hängt an der Luft, nicht an "Plagen kommen".
	if raum.tank == null and stunden % 12 == 0: _giesse()
	_behandeln()
	stunden += 1
	if b > 0.0: _seit_bluete = 0.0 if _seit_bluete < 0.0 else _seit_bluete + 1.0 / 24.0
	if bool(plan.get("toppen", false)) and not _getoppt and tag >= 22.0 and pflanze.bluete <= 0.0:
		_getoppt = true
		if pflanze.toppe(0): _tat("toppen")
	_formen()
	# Wird sie fürs Zelt zu hoch, werden die Triebe heruntergebunden.
	if not _gebunden and stunden % 24 == 0 and hoehe() > float(plan.get("binden_ab", 9.0)) and pflanze.bluete < 0.35:
		_gebunden = true
		if pflanze.binde_runter(): _tat("binden")
	if not pflanze.lebt():
		fertig = true
		wie = "tot"
	elif pflanze.bluete >= float(plan.get("ernte_bei", 1.0)) or tag > 200.0:
		fertig = true
		wie = "ernte"
		if spur:
			_schreibe_tag(true)
			spur.ende = {"wie": "ernte", "tag": int(tag), "gramm": gramm()}
			spur.merke(tag, "gut", "Geerntet")

# LST: ab Tag 21 herunterbinden und alle drei Tage nachbinden. Scrog: Netz drauf, jeden Tag flechten.
func _formen() -> void:
	var f: String = plan.get("form", "")
	if f == "" or stunden % 24 != 0: return
	_gebunden = true
	if f == "lst":
		if int(tag) == 21 and pflanze.lst(): _tat("lst")
		elif int(tag) == 31 and pflanze.bau.formbar(): _tat("lst2")
	elif f == "scrog":
		if int(tag) == 15 and pflanze.spanne_netz(float(plan.get("netz_hoch", 0.22)), 0.08): _tat("netz")
		elif int(tag) == 29 and umgestellt < 0: _tat("netz2")

func _giesse() -> void:
	# Kokos hält weniger Wasser und will öfter etwas. Keimlinge bekommen nur kleine Mengen.
	var ab := 0.62 if pflanze.substrat.id == "coco" else 0.45
	var bis := 112.0 if tag > 12.0 else 75.0
	if hat("zuviel_wasser"):
		ab = 0.97
		bis = 135.0
	elif hat("durst"):
		ab = 0.13
		bis = 60.0
	if pflanze.boden.feuchte() < ab:
		var m := maxf(10.0, bis - pflanze.wasser)
		pflanze.giesse(m, ph, ec)
		gegossen += 1
		liter += m / 100.0 * pflanze.boden.nutzbar()
		liter_ges += m / 100.0 * pflanze.boden.nutzbar()

# Trocken und getrimmt, so wie Leute zu Hause wiegen.
func gramm() -> float: return 0.0 if wie == "tot" or not pflanze.lebt() else pflanze.ertrag() * (1.0 - pflanze.zuckerblatt_anteil())
func gramm_frisch() -> float: return pflanze.ertrag() * (1.0 - GrowErnte.LAGER) / (1.0 - GrowErnte.FRISCH) if pflanze.lebt() else 0.0

# Rechnet einen ganzen Grow in Häppchen, damit das Programm bedienbar bleibt. Die Uhr gehört auch
# der Pflanze auf der Seite "Zelt", deshalb ist sie nur geliehen. nach wird jede Stunde gerufen.
# s: eine leere GrowSpur, wenn der Grow für die Diagramme mitgeschrieben werden soll.
static func laufe(wo: Node, ziel: Node, p: Dictionary, nach := Callable(), s: GrowSpur = null) -> GrowLauf:
	var l := GrowLauf.new()
	l.spur = s
	l.sichern = s != null
	ziel.add_child(l)
	var war: float = GrowZeit.minute
	l.beginne(p)
	var uhr: float = GrowZeit.minute
	GrowZeit.minute = war
	while not l.fertig:
		war = GrowZeit.minute
		GrowZeit.minute = uhr
		var t := Time.get_ticks_msec()
		var halt := false
		while not l.fertig and not halt and Time.get_ticks_msec() - t < 22:
			l.stunde_weiter()
			if nach.is_valid(): halt = nach.call(l) == true
		uhr = GrowZeit.minute
		GrowZeit.minute = war
		if halt and is_instance_valid(wo) and wo.has_method("_bei_halt"): await wo._bei_halt(l)
		if not is_instance_valid(wo) or not wo.is_inside_tree(): return null
		await wo.get_tree().process_frame
		if not is_instance_valid(l): return null
	randomize()
	return l
