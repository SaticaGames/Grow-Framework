class_name GrowPlan
extends Node

# Der Arbeitsplan einer Halle. Das ist die Arbeit eines Head Growers:
# morgens sehen, was ansteht, einteilen, selbst mit anpacken, und abends merken,
# dass jemand das Zelt offen gelassen hat.
#
# Aufgaben entstehen von selbst aus dem Zustand der Räume. Wer sie macht, entscheidest du.
# Wer sie schlecht macht, verursacht Schaden, den man erst Wochen später sieht.

signal aufgabe_neu(a: GrowAufgabe)
signal aufgabe_fertig(a: GrowAufgabe)
signal patzer(text: String, wer: String)

class GrowAufgabe:
	extends RefCounted
	enum Stand {OFFEN, LAEUFT, FERTIG, VERPASST}
	var art: = ""
	var titel: = ""
	var ziel = null # GrowRaum, GrowTisch oder GrowPflanze
	var minuten: = 10.0
	var gemacht: = 0.0
	var dringend: = 1 # 1 kann warten, 2 heute, 3 sofort
	var frist: = 0.0 # Spieltag
	var wer: GrowPerson = null
	var stand: = Stand.OFFEN
	var notiz: = ""
	var daten: = {}
	# Was dabei herausgekommen ist: Güte, ob es schiefging, und wer es war.
	var ergebnis: = {}

	func offen() -> bool: return stand == Stand.OFFEN or stand == Stand.LAEUFT
	func rest() -> float: return maxf(0.0, minuten - gemacht)
	func name_ziel() -> String:
		if ziel == null: return ""
		if not is_instance_valid(ziel): return ""
		if ziel is GrowTisch: return ziel.anzeige()
		if ziel is GrowRaum: return ziel.anzeige()
		if ziel.has_meta("anzeige"): return ziel.get_meta("anzeige")
		if ziel is GrowPflanze and ziel.raum(): return ziel.raum().anzeige() + ", eine Pflanze"
		return "Pflanze"
	func raum() -> GrowRaum:
		if not is_instance_valid(ziel) or not ziel is Node: return null
		var n: Node = ziel
		while n != null and not n is GrowRaum: n = n.get_parent()
		return n as GrowRaum

var raeume: Array = []
var leute: Array = []
var aufgaben: Array = []
# Der Spieler. Er steht nicht in leute, weil er nicht von selbst arbeitet.
var ich: GrowPerson = null
var buch: GrowBuch = null
# Wie oft gescoutet werden soll, in Tagen.
var scout_takt: = 3.0
var _gesehen: = {}
var _letzter_tag: = -1


func _init() -> void:
	add_to_group("grow_plaene")
	ich = GrowPerson.neu("Du", GrowPerson.Art.CHEF)
	ich.koennen = 0.9
	ich.sorgfalt = 1.0
	ich.tempo = 1.0


func zeit() -> Node: return get_node_or_null("/root/GrowZeit")
func tag() -> int: return zeit().tag() if zeit() else 1


func person(n: String) -> GrowPerson:
	for p in leute: if p.name == n: return p
	return null


# --- Aufgaben erzeugen -------------------------------------------------------
# Läuft einmal am Tag und schaut, was nötig ist.
func pruefe() -> void:
	var t: = float(tag())
	for r in raeume:
		if not is_instance_valid(r): continue
		_pruefe_raum(r, t)
		for k in r.get_children():
			if k is GrowTisch: _pruefe_tisch(k, t)
			elif k is GrowPflanze: _pruefe_pflanze(k, t)


func _hat(art: String, ziel) -> bool:
	for a in aufgaben: if a.art == art and a.ziel == ziel and a.offen(): return true
	return false


func neu(art: String, titel: String, ziel, minuten: float, dringend: = 1, frist_in: = 1.0, daten: = {}) -> GrowAufgabe:
	if _hat(art, ziel): return null
	var a: = GrowAufgabe.new()
	a.art = art
	a.titel = titel
	a.ziel = ziel
	a.minuten = minuten
	a.dringend = dringend
	a.frist = float(tag()) + frist_in
	a.daten = daten
	aufgaben.append(a)
	aufgabe_neu.emit(a)
	return a


func _pruefe_raum(r: GrowRaum, t: float) -> void:
	if r.tank and r.tank.voll() < 0.35: neu("tank", "Tank auffüllen", r, 12.0, 2 if r.tank.voll() < 0.15 else 1)
	if r.tank and r.tank.kippt(): neu("tankwechsel", "Nährlösung wechseln", r, 25.0, 2)
	if r.lichtleck > 0.0 and r.in_bluete(): neu("dicht", "Lichtleck abkleben", r, 15.0, 3, 0.5)
	# Scouting: regelmäßig nachsehen, sonst findet man Schädlinge zu spät.
	var zuletzt: float = _gesehen.get(r, -99.0)
	if t - zuletzt >= scout_takt: neu("scouten", "Blätter umdrehen", r, 20.0, 2 if t - zuletzt > scout_takt * 2.0 else 1)
	if r.feuchte_stufe() >= 2 and r.in_bluete(): neu("feuchte", "Luftfeuchte senken", r, 10.0, 3, 0.5)
	if r.hitze_stufe() >= 2: neu("hitze", "Wärme senken", r, 10.0, 3, 0.5)


func _pruefe_tisch(ti: GrowTisch, _t: float) -> void:
	if ti.muster.is_empty(): return
	# Ist alles eingegangen, muss der Tisch frei werden. Sonst blockiert er den Platz für immer.
	if ti.lebende() == 0:
		neu("leeren", "Toten Tisch abräumen", ti, 25.0, 2, 3.0)
		return
	var p: GrowPflanze = ti.muster[0]
	# Geprüft wird einmal am Tag, und eine große Pflanze trinkt an einem Tag den halben Topf leer.
	# Darum zählt, ob das Wasser bis morgen reicht, nicht ob jetzt noch welches da ist.
	var trinkt: = 45.0 + 25.0 * clampf(ti.mittel("wuchs"), 0.0, 1.0)
	if not p.substrat.tank and ti.mittel("wasser") < trinkt: neu("giessen", "Gießen", ti, 6.0 + ti.zahl * 0.12, 2 if ti.mittel("wasser") < 40.0 else 1, 0.5)
	if ti.mittel("mangel") > 0.25: neu("duengen", "Düngen", ti, 10.0, 2)
	if p.bluete > 0.02 and p.bluete < 0.2 and p.entlaubt == 0: neu("entlauben", "Entlauben", ti, ti.zahl * 0.4, 1, 3.0)
	if p.bluete <= 0.0 and p.wuchs > 0.35 and p.triebe < 4: neu("toppen", "Toppen", ti, ti.zahl * 0.25, 1, 2.0)
	if ti.bluete() >= 1.0 and ti.mittel("wuchs") > 0.35: neu("ernten", "Ernten", ti, ti.zahl * 1.2, 3, 2.0)
	for id in p.befall:
		if p.entdeckt.has(id) and float(p.befall[id].get("zahl", 0.0)) > 0.05:
			neu("behandeln", "%s behandeln" % GrowPlage.ARTEN[id].name, ti, 15.0, 3 if float(p.befall[id].zahl) > 0.3 else 2, 1.0, {"plage": id})
	for id in p.infekt:
		if p.infekt[id].get("bekannt", false) and id == "hlvd": neu("raus", "Kranke Pflanzen raus", ti, ti.zahl * 0.3, 3, 1.0)
	if p.steckling and p.alter < 3.0 and not p.infekt.has("hlvd") and not _hat("testen", ti): neu("testen", "Auf Viroid testen", ti, 20.0, 2, 4.0)


func _pruefe_pflanze(p: GrowPflanze, _t: float) -> void:
	if not p.lebt(): return
	if not p.substrat.tank and p.wasser < 40.0: neu("giessen", "Gießen", p, 3.0, 2 if p.wasser < 22.0 else 1, 0.5)
	if p.reif() and p.bluete >= 1.0: neu("ernten", "Ernten", p, 25.0, 3, 2.0)


# --- Einteilen ---------------------------------------------------------------
func verteile(a: GrowAufgabe, wer: GrowPerson) -> bool:
	if wer == null:
		# Zurück an die offene Spalte.
		a.wer = null
		a.stand = GrowAufgabe.Stand.OFFEN
		return true
	if wer != ich and not a.art in wer.kann:
		a.notiz = "%s kann das nicht" % wer.name
		return false
	a.wer = wer
	a.stand = GrowAufgabe.Stand.LAEUFT
	return true

# Alles automatisch verteilen: dringend zuerst, an den, der es kann, gut macht und noch Zeit hat.
# Mehr als einen Arbeitstag bekommt niemand, der Rest bleibt offen.
const TAG_LANG: = 480.0

func last(p: GrowPerson) -> float:
	var m: float = p.stunden_heute * 60.0
	for a in aufgaben: if a.wer == p and a.offen(): m += a.rest()
	return m

func verteile_alles() -> int:
	var sortiert: = aufgaben.filter(func(a): return a.stand == GrowAufgabe.Stand.OFFEN)
	sortiert.sort_custom(func(a, b): return a.dringend > b.dringend)
	var n: = 0
	var voll: = {}
	for p in leute: voll[p] = last(p)
	for a in sortiert:
		var beste: GrowPerson = null
		var wert: = -99.0
		for p in leute:
			if not a.art in p.kann or not p.frisch() or voll[p] + a.minuten > TAG_LANG: continue
			var w: float = p.guete(a.art) - p.patzer(a.art) - voll[p] / TAG_LANG * 3.0
			if w > wert:
				wert = w
				beste = p
		if beste != null:
			verteile(a, beste)
			voll[beste] += a.minuten
			n += 1
	return n


# Gleiche Arbeiten im selben Raum als eine Karte. Dreißig einzelne Zeilen liest niemand.
func gruppen(nur_raum: GrowRaum = null) -> Array:
	var l: = []
	var da: = {}
	for a in offene():
		var r: GrowRaum = a.raum()
		if nur_raum != null and r != nur_raum: continue
		var k: = "%s|%s|%s|%d" % [a.art, a.titel, a.wer.name if a.wer else "", r.get_instance_id() if r else 0]
		if not da.has(k):
			da[k] = {"schluessel": k, "art": a.art, "titel": a.titel, "wer": a.wer, "raum": r, "aufgaben": [], "minuten": 0.0, "dringend": 0, "frist": 9999.0}
			l.append(da[k])
		var g: Dictionary = da[k]
		g.aufgaben.append(a)
		g.minuten += a.rest()
		g.dringend = maxi(g.dringend, a.dringend)
		g.frist = minf(g.frist, a.frist)
	for g in l: g["wo"] = _wo(g)
	return l


# "Blüte, Tisch 1 bis 3" statt dreimal derselben Karte.
func _wo(g: Dictionary) -> String:
	var r: String = g.raum.anzeige() if g.raum else g.aufgaben[0].name_ziel()
	var nr: = []
	for a in g.aufgaben: if a.ziel is GrowTisch: nr.append(a.ziel.nummer())
	if nr.is_empty(): return r if g.aufgaben.size() < 2 else "%s, %d Mal" % [r, g.aufgaben.size()]
	nr.sort()
	var t: = ""
	if nr.size() == 1: t = "Tisch %d" % nr[0]
	elif nr[-1] - nr[0] == nr.size() - 1: t = "Tisch %d %s %d" % [nr[0], "und" if nr.size() == 2 else "bis", nr[-1]]
	else: t = "Tisch " + ", ".join(nr.slice(0, -1).map(func(x): return str(x))) + " und %d" % nr[-1]
	return "%s, %s" % [r, t] if r != "" else t


# --- Arbeiten ----------------------------------------------------------------
# Lässt alle eingeteilten Leute so viele Minuten arbeiten.
func arbeite(minuten: float) -> void:
	if float(tag()) != _letzter_tag:
		_letzter_tag = tag()
		for p in leute: p.feierabend()
		ich.feierabend()
		_frist_pruefen()
		pruefe()
	for p in leute:
		var rest: float = minuten * p.tempo
		for a in aufgaben:
			if rest <= 0.0: break
			if a.wer != p or not a.offen(): continue
			var tut: float = minf(rest, a.rest())
			a.gemacht += tut
			rest -= tut
			p.stunden_heute += tut / 60.0
			p.uebt(a.art, tut)
			if a.rest() <= 0.0: _fertig(a, p)


# Der Spieler selbst macht eine Aufgabe. Er ist immer gut, aber seine Zeit ist knapp.
func selbst(a: GrowAufgabe, minuten: float, koennen: = 0.9) -> bool:
	a.gemacht += minuten
	if a.rest() > 0.0: return false
	ich.koennen = koennen
	ich.stunden_heute += a.minuten / 60.0
	_fertig(a, ich)
	return true


func _fertig(a: GrowAufgabe, p: GrowPerson) -> void:
	a.stand = GrowAufgabe.Stand.FERTIG
	var guete: = p.guete(a.art)
	var schief: = randf() < p.patzer(a.art)
	a.ergebnis = {"guete": guete, "patzer": schief, "wer": p.name}
	_tu(a, p, guete, schief)
	if buch: buch.schreib(tag(), a.art, a.name_ziel(), p.name, a.titel + (". Patzer: " + a.notiz if schief else ""), {"guete": guete, "patzer": schief})
	if schief and a.notiz != "": patzer.emit(a.notiz, p.name)
	aufgabe_fertig.emit(a)


func _frist_pruefen() -> void:
	for a in aufgaben:
		if a.offen() and float(tag()) > a.frist:
			a.stand = GrowAufgabe.Stand.VERPASST
			if buch: buch.schreib(tag(), "verpasst", a.name_ziel(), a.wer.name if a.wer else "niemand", a.titel + " wurde nicht gemacht", {"dringend": a.dringend})


# --- Was eine Aufgabe tatsächlich bewirkt ------------------------------------
func _pflanzen(ziel) -> Array:
	if ziel is GrowTisch: return ziel.muster
	if ziel is GrowPflanze: return [ziel]
	if ziel is GrowRaum: return ziel.pflanzen()
	return []


func _tu(a: GrowAufgabe, p: GrowPerson, guete: float, schief: bool) -> void:
	var l: = _pflanzen(a.ziel)
	match a.art:
		"giessen":
			for x in l:
				if schief:
					# Zu viel gegossen: Staunässe, oder eine Reihe vergessen.
					if randf() < 0.5:
						x.giesse(100.0, x.substrat.ph_ideal, x.ec_soll())
						x.nass = minf(3.0, x.nass + 1.2)
						a.notiz = "zu viel gegossen, die Töpfe stehen im Wasser"
					else: a.notiz = "eine Reihe vergessen"
				else: x.giesse(100.0 - x.wasser, x.substrat.ph_ideal, x.ec_soll() if x.echt() else 0.0)
		"duengen":
			for x in l:
				if schief:
					x.ec += 1.1
					a.notiz = "zu scharf angesetzt, der EC ist zu hoch"
				else:
					x.duenge(35.0)
					if x.substrat.lebt: x.komposttee()
		"scouten":
			if a.ziel is GrowRaum: _gesehen[a.ziel] = float(tag())
			for x in l: x.scoute(guete * (0.35 if schief else 1.0))
			if schief: a.notiz = "nur flüchtig geschaut"
		"entlauben":
			for x in l:
				x.entlaube()
				if schief:
					x.entlaube()
					x.entlaube()
					a.notiz = "zu viel abgerissen"
		"toppen":
			for x in l:
				if schief:
					x.knicke()
					a.notiz = "Trieb abgeknickt statt getoppt"
				else: x.toppe()
		"netz":
			for x in l: x.netz_gut = clampf(guete, 0.0, 1.0)
			if schief: a.notiz = "Netz hängt schief"
		"trimmen":
			if schief: a.notiz = "hastig geschnitten, die Blüten sehen gerupft aus"
		"behandeln":
			var mittel: String = a.daten.get("mittel", "neem")
			for x in l: x.behandle(mittel)
			if schief: a.notiz = "ungleichmäßig gespritzt, ein Teil blieb verschont"
		"nuetzlinge":
			for x in l: x.setze_nuetzlinge(a.daten.get("art", "raubmilben"), 1.0 * guete)
			if schief: a.notiz = "zu spät ausgebracht, die Tütchen lagen zu lange warm"
		"testen":
			for x in l:
				if schief:
					# Falsch negativ. Der häufigste und teuerste Fehler.
					if x.infekt.has("hlvd"): x.infekt.hlvd.getestet = true
					a.notiz = "Probe falsch genommen, Ergebnis wertlos"
				else: x.teste_auf("hlvd")
		"raus":
			for x in l:
				if x.infekt.has("hlvd") and x.infekt.hlvd.get("bekannt", false):
					if schief:
						a.notiz = "mit derselben Schere weitergearbeitet"
						if p.werkzeug: p.werkzeug.benutze_an(x.infekt)
					else: x.gesund = 0.0
		"leeren":
			if a.ziel is GrowTisch:
				for x in l: x.queue_free()
				a.ziel.muster.clear()
		"putzen":
			if p.werkzeug: p.werkzeug.reinige(a.daten.get("mittel", "chlor10"), 2.0)
			for q in leute:
				if q.werkzeug and not schief: q.werkzeug.reinige("chlor10", 2.0)
			if schief: a.notiz = "nur abgewischt, nicht desinfiziert"
		"tank":
			if a.ziel is GrowRaum and a.ziel.tank: a.ziel.tank.fuelle(a.ziel.tank.groesse - a.ziel.tank.liter, 6.0, 1.4)
		"tankwechsel":
			if a.ziel is GrowRaum and a.ziel.tank:
				a.ziel.tank.leere()
				a.ziel.tank.fuelle(a.ziel.tank.groesse * 0.9, 5.9, 1.4)
		"dicht":
			if a.ziel is GrowRaum:
				a.ziel.lichtleck = 0.0 if not schief else a.ziel.lichtleck * 0.5
				if schief: a.notiz = "eine Stelle übersehen"
		"feuchte":
			if a.ziel is GrowRaum:
				a.ziel.entfeuchter = mini(3, a.ziel.entfeuchter + 1)
				a.ziel.abluft = mini(3, a.ziel.abluft + 1)
		"hitze":
			if a.ziel is GrowRaum:
				a.ziel.abluft = mini(3, a.ziel.abluft + 1)
				a.ziel.lampen_abstand = clampf(a.ziel.lampen_abstand + 10.0, 15.0, 90.0)
		"ernten":
			# Das Abernten selbst macht das Spiel, hier nur die Güte und der klassische Patzer.
			if schief:
				a.notiz = "Zelt offen gelassen"
				if a.ziel is GrowRaum: a.ziel.zu = false
				elif a.ziel is GrowTisch and a.ziel.get_parent() is GrowRaum: a.ziel.get_parent().zu = false


# --- Übersicht ---------------------------------------------------------------
func offene() -> Array:
	var l: = aufgaben.filter(func(a): return a.offen())
	l.sort_custom(func(a, b): return a.dringend > b.dringend or (a.dringend == b.dringend and a.frist < b.frist))
	return l

func heute() -> Array: return offene().filter(func(a): return a.frist <= float(tag()) + 0.01)

func arbeit_offen() -> float:
	var s: = 0.0
	for a in offene(): s += a.rest()
	return s

func kopf_zahl() -> String:
	var o: = offene().size()
	var d: = offene().filter(func(a): return a.dringend >= 3).size()
	return "%d Aufgaben offen, %d davon sofort, zusammen %s Stunden Arbeit" % [o, d, GrowLaden.zahl(arbeit_offen() / 60.0)]

func aufraeumen() -> void:
	aufgaben = aufgaben.filter(func(a): return a.offen() or float(tag()) - a.frist < 3.0)


func speichern() -> Dictionary:
	var l: = []
	for p in leute: l.append(p.speichern())
	var g: = {}
	for r in _gesehen: if is_instance_valid(r): g[String(get_path_to(r))] = _gesehen[r]
	var au: = []
	for a in aufgaben:
		if not a.offen() or not is_instance_valid(a.ziel): continue
		au.append({"art": a.art, "titel": a.titel, "ziel": String(get_path_to(a.ziel)), "minuten": a.minuten, "gemacht": a.gemacht, "dringend": a.dringend, 
			"frist": a.frist, "wer": a.wer.name if a.wer else "", "stand": int(a.stand), "notiz": a.notiz, "daten": a.daten.duplicate(true)})
	return {"leute": l, "ich": ich.speichern(), "gesehen": g, "scout_takt": scout_takt, "letzter_tag": _letzter_tag, "aufgaben": au}

func laden(d: Dictionary) -> void :
	leute.clear()
	for x in d.get("leute", []): leute.append(GrowPerson.aus(x))
	if d.get("ich") is Dictionary: ich = GrowPerson.aus(d.ich)
	scout_takt = d.get("scout_takt", 3.0)
	_letzter_tag = int(d.get("letzter_tag", -1))
	_gesehen.clear()
	for k in d.get("gesehen", {}):
		var n: = get_node_or_null(NodePath(k))
		if n: _gesehen[n] = d.gesehen[k]
	aufgaben.clear()
	for x in d.get("aufgaben", []):
		var ziel: = get_node_or_null(NodePath(x.ziel))
		if ziel == null: continue
		var a: = GrowAufgabe.new()
		for f in ["art", "titel", "minuten", "gemacht", "dringend", "frist", "notiz", "daten"]: a.set(f, x[f])
		a.ziel = ziel
		a.wer = ich if x.wer == ich.name else person(x.wer)
		a.stand = (int(x.stand) if a.wer else 0) as GrowAufgabe.Stand
		aufgaben.append(a)
