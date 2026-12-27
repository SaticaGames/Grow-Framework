class_name ProgDiagnose
extends ProgBlick
# Was hat meine Pflanze? Erst antippen, was man sieht, dann fragt das Programm gezielt nach.

signal plan_fertig(p: Dictionary)
signal geaendert
var d := GrowDiagnose.new()
var buch: GrowTagebuch
var pflanze := {}          # aus dem Tagebuch, wenn die Frage von dort kommt
var _vorab := 0            # Antworten, die schon aus dem Tagebuch bekannt sind
var _k: Container
const ERST := {"Blätter": ["gelb_unten", "gelb_oben", "adern_gruen", "rand_braun", "rostpunkte", "dunkelgruen", "kralle", "rand_hoch", "spitze_bleich"],
	"Sie hängt oder wächst nicht": ["haengt_leicht", "haengt_schwer", "eine_seite", "kuemmert", "lang_duenn"],
	"Tiere, Beläge, Blüte": ["punkte_hell", "gespinst", "silbrig", "klebrig", "tiere_blatt", "fliegen_schwarz", "fliegen_weiss", "staub_weiss", "polster_grau", "bananen"]}
const KURZ := {"gelb_unten": "Unten gelb", "gelb_oben": "Oben hellgelb", "adern_gruen": "Gelb, Adern grün", "rand_braun": "Ränder braun", "rostpunkte": "Rostpunkte", "dunkelgruen": "Sehr dunkelgrün", "kralle": "Spitzen nach unten", "rand_hoch": "Ränder nach oben", "spitze_bleich": "Bleich unter der Lampe",
	"haengt_leicht": "Hängt, Topf leicht", "haengt_schwer": "Hängt, Topf schwer", "eine_seite": "Eine Seite welkt", "kuemmert": "Wächst kaum", "lang_duenn": "Lang und dünn",
	"punkte_hell": "Helle Pünktchen", "gespinst": "Gespinst", "silbrig": "Silbrige Kratzer", "klebrig": "Klebrig", "tiere_blatt": "Kleine Tiere", "fliegen_schwarz": "Schwarze Mücken", "fliegen_weiss": "Weiße Falter", "staub_weiss": "Weißer Staub", "polster_grau": "Graues in der Blüte", "bananen": "Gelbe Bananen"}

func baue() -> void:
	add_child(kopf("Was hat meine Pflanze?"))
	_k = seite()
	_start()

func umbau() -> void: _start()
func zurueck() -> bool:
	if d.gefragt() <= _vorab: return false
	_start()
	return true

# Diagnose für eine bestimmte Pflanze. Was im Tagebuch steht, muss niemand noch einmal beantworten.
func fuer(p: Dictionary) -> void:
	pflanze = p
	_start()

static func aus_tagebuch(p: Dictionary) -> Dictionary:
	var l := {}
	if p.is_empty(): return l
	var b := GrowTagebuch.bluetetag(p)
	l["spaete_bluete"] = b >= 0 and b > float(p.wochen) * 7.0 - 21.0
	var heute := GrowTagebuch.heute()
	var g := GrowTagebuch.werte(p, "giessen").size() + GrowTagebuch.werte(p, "duengen").size()
	var letzte: Array = GrowTagebuch.werte(p, "duengen")
	# Ohne Einträge weiß das Tagebuch nichts. Dann fragt das Programm selbst.
	if g >= 3 and p.worin != "Wassertank":
		var her: int = heute - int(letzte[-1].tag) if not letzte.is_empty() else GrowTagebuch.alter(p)
		if her > 21: l["kein_duenger"] = true
		elif not letzte.is_empty(): l["kein_duenger"] = false
		var woche := letzte.filter(func(e): return heute - int(e.tag) <= 10)
		if woche.size() >= 4 or woche.any(func(e): return float(e.wert) >= 2.6): l["viel_duenger"] = true
	return l

func _start() -> void:
	d = GrowDiagnose.new()
	neu_von_oben(_k)
	var vor := aus_tagebuch(pflanze)
	for z in vor: d.antworte(z, vor[z])
	_vorab = vor.size()
	# Am PC stehen die Zeichen links und die Pflanze rechts, am Handy die Pflanze oben.
	var t := zwei(_k, 0.32, true, [1, 2])
	if pflanze.is_empty() and breit:
		var v := kasten(t[0], "Um welche Pflanze geht es?")
		var l: Array = buch.lebende() if buch else []
		v.add_child(text("Dann beantwortet das Tagebuch schon ein paar Fragen." if not l.is_empty() else "Leg deine Pflanze im Tagebuch an, dann muss das Programm weniger fragen.", LEISE))
		for p in l:
			var q: Dictionary = p
			knopf(v, p.name, func(): fuer(q))
	if not pflanze.is_empty():
		var v := kasten(t[0], "Es geht um: %s" % pflanze.name)
		var weiss := []
		if vor.get("spaete_bluete", false): weiss.append("sie ist spät in der Blüte")
		if vor.has("kein_duenger"): weiss.append("lange nicht gedüngt" if vor.kein_duenger else "vor Kurzem gedüngt")
		if vor.has("viel_duenger"): weiss.append("zuletzt viel gedüngt")
		v.add_child(text("Aus dem Tagebuch bekannt: %s." % ", ".join(weiss) if not weiss.is_empty() else "Tag %d, %s." % [GrowTagebuch.alter(pflanze) + 1, GrowTagebuch.phase(pflanze)], LEISE))
		knopf(v, "Andere oder keine Pflanze", func(): fuer({}))
	t[1].add_child(text("Was ist dir zuerst aufgefallen? Danach fragt das Programm gezielt nach.", LEISE))
	for g in ERST:
		var b := kasten(t[1], g)
		var r := reihen(b, 2)
		for z in ERST[g]:
			var id: String = z
			knopf(r, KURZ[id], func():
				d.antworte(id, true)
				_weiter())

func _weiter() -> void:
	neu_von_oben(_k)
	var t := zwei(_k, 0.58)
	var f := "" if d.sicher() or d.gefragt() >= 14 + _vorab else d.naechste_frage()
	if f != "":
		var b := kasten(t[0], "", FELD)
		b.add_child(stil.text(GrowDiagnose.ZEICHEN[f], GELB, ProgAussehen.ERGEBNIS))
		var r := reihen(b, 3)
		knopf(r, "Ja", func(): _antwort(f, true), "handeln")
		knopf(r, "Nein", func(): _antwort(f, false), "handeln")
		knopf(r, "Weiß nicht", func(): _antwort(f, null))
	else:
		var u: String = d.ergebnis()[0][0]
		var b := kasten(t[0], "Wahrscheinlich: %s" % GrowDiagnose.URSACHEN[u].name)
		b.add_child(text(GrowDiagnose.URSACHEN[u].tu))
		var w := d.warum(u)
		if not w.dafuer.is_empty(): b.add_child(text("Dafür spricht: %s." % ", ".join(w.dafuer.map(_wort)), LEISE))
		if not w.dagegen.is_empty(): b.add_child(text("Passt nicht dazu: %s." % ", ".join(w.dagegen.map(_wort)), LEISE))
		knopf(b, "Plan starten", func(): plan(u), "handeln")
		if d.ergebnis()[0][1] < 0.6: b.add_child(text("Das ist nicht eindeutig. Schau dir auch die anderen Möglichkeiten an.", GELB))
	var e := kasten(t[1], "So sieht es gerade aus")
	for x in d.ergebnis().slice(0, 4):
		var h := stil.reihe(8)
		e.add_child(h)
		h.add_child(text(GrowDiagnose.URSACHEN[x[0]].name))
		h.add_child(stil.text("%d %%" % roundi(x[1] * 100.0), PAPIER, 0, false, false))
		balken(e, x[1], GELB if x == d.ergebnis()[0] else BLAU)
	var r2 := reihen(t[0], 2)
	knopf(r2, "Zurück", func():
		d.zurueck()
		if d.gefragt() <= _vorab: _start()
		else: _weiter())
	knopf(r2, "Von vorn", _start)
	t[1].add_child(text("Gerechnet wird mit festen, geschätzten Häufigkeiten, nicht mit KI. Bei Verdacht auf Schimmel nichts davon verwenden.", LEISE))

# --- Vom Befund zum Plan ----------------------------------------------------------------------
var _seit := 7
func plan(u: String) -> void:
	neu_von_oben(_k)
	knopf(_k, "Zurück zur Diagnose", _weiter)
	var pl: Dictionary = GrowFall.PLAN[u]
	_k.add_child(kopf("Plan: %s" % GrowDiagnose.URSACHEN[u].name))
	var a := kasten(_k, "Heute")
	for t in pl.heute: a.add_child(text(t))
	if not pl.dann.is_empty():
		var b := kasten(_k, "Danach")
		for x in pl.dann: b.add_child(text("In %d %s: %s" % [x[0], "Tag" if x[0] == 1 else "Tagen", x[1]]))
	var c := kasten(_k, "Nachsehen in %d %s" % [pl.pruefe, "Tag" if pl.pruefe == 1 else "Tagen"])
	c.add_child(text("Daran merkst du, dass es hilft: %s" % pl.besser))
	c.add_child(text("Hilft es nicht, geht es mit der nächsten Vermutung weiter.", LEISE))
	var rang: Array = d.ergebnis().slice(0, 5).map(func(x): return x[0])
	var l: Array = buch.lebende() if buch else []
	var e := kasten(_k, "Für welche Pflanze?")
	if l.is_empty(): e.add_child(text("Leg deine Pflanze im Tagebuch an. Dann erinnert es dich an jeden Schritt und fragt nach, ob es geholfen hat.", LEISE))
	if not pflanze.is_empty(): l = [pflanze]
	for p in l:
		var q: Dictionary = p
		knopf(e, "Ins Tagebuch: %s" % p.name, func():
			GrowFall.eroeffne(q, u, rang, GrowTagebuch.heute())
			geaendert.emit()
			plan_fertig.emit(q), "handeln")
	if pl.modell != "": _modell(u, pflanze if not pflanze.is_empty() else (l[0] if l.size() == 1 else {}))

# Lohnt es sich? Dieselbe Pflanze mit und ohne Hilfe zu Ende gerechnet.
func _modell(u: String, p: Dictionary) -> void:
	var k := kasten(_k, "Was bringt es, jetzt zu handeln?")
	var lage := {"alter": 45, "auto": false, "topf": 11.0, "worin": "Erde", "bluetetag": 5, "seit": _seit}
	if not p.is_empty(): lage = {"alter": GrowTagebuch.alter(p), "auto": p.auto, "topf": p.topf, "worin": p.worin, "bluetetag": GrowTagebuch.bluetetag(p), "seit": _seit}
	regler(k, "Das Problem besteht seit", 1, 21, 1, _seit, func(x): return "einem Tag" if x < 2 else "%d Tagen" % x, func(x):
		_seit = int(x)
		lage.seit = _seit)
	var erg := stil.stapel(8)
	var kn := knopf(k, "Im Modell durchrechnen", func(): pass)
	k.add_child(erg)
	kn.pressed.connect(func():
		if kn.disabled: return
		kn.disabled = true
		kn.text = "Rechnet ..."
		var r: Dictionary = await rechne(u, lage)
		if not is_instance_valid(kn): return
		kn.disabled = false
		kn.text = "Noch einmal durchrechnen"
		leer(erg)
		if r.is_empty(): return
		for x in [["Wenn du heute handelst", r.hilfe, GRUEN], ["Wenn du nichts tust", r.nichts, ROT]]:
			var h := stil.reihe(8)
			erg.add_child(h)
			h.add_child(text(x[0], LEISE))
			h.add_child(stil.text("%d %% der Ernte" % roundi(x[1] * 100.0) if x[1] > 0.01 else "geht ein", PAPIER, 0, false, false))
			balken(erg, x[1], x[2])
		var unter: float = r.hilfe - r.nichts
		erg.add_child(text("Handeln lohnt sich deutlich." if unter > 0.15 else ("Handeln hilft etwas." if unter > 0.04 else "Im Modell macht es kaum einen Unterschied. Beobachte sie."), PAPIER))
		erg.add_child(text("Verglichen mit einer gesunden Pflanze. Das ist eine Rechnung mit deinen Eckdaten, keine Vorhersage.", LEISE)))

# Mittel aus zwei Pflanzen. Gibt Anteile an der gesunden Ernte zurück.
func rechne(u: String, lage: Dictionary) -> Dictionary:
	var s := {"gesund": 0.0, "hilfe": 0.0, "nichts": 0.0}
	for i in 2:
		var pl := GrowFall.plaene(u, lage, 301 + i * 77)
		if pl.is_empty(): return {}
		for x in pl:
			var l: GrowLauf = await GrowLauf.laufe(self, self, pl[x])
			if l == null: return {}
			s[x] += l.gramm()
			l.queue_free()
	return {"hilfe": clampf(s.hilfe / maxf(s.gesund, 0.1), 0.0, 1.0), "nichts": clampf(s.nichts / maxf(s.gesund, 0.1), 0.0, 1.0)}

func _antwort(z: String, a) -> void:
	d.antworte(z, a)
	_weiter()

func _wort(z: String) -> String: return KURZ[z] if KURZ.has(z) else String({"wurzel_braun": "Wurzeln braun", "stiel_lila": "Stiele lila", "brueche": "Zweige brüchig", "triebe_matt": "Triebspitzen matt", "schnell": "kam plötzlich", "warm_trocken": "warm oder trocken", "feucht": "feuchte Luft", "viel_duenger": "viel gedüngt", "kein_duenger": "lange nicht gedüngt", "spaete_bluete": "späte Blüte", "blatt_loes": "Blätter lösen sich"}.get(z, z))
