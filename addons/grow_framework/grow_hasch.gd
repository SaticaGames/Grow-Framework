class_name GrowHasch

# Haschisch als Handwerk: sieben, pressen, reifen, altern.
# Aufgebaut nach der Arbeitsweise, die Frenchy Cannoli beschrieben hat, und nach den
# gemessenen Decarboxylierungs-Raten aus der Literatur. Quellen in PFLANZE.md.
#
# Der Kern: Ungepresstes Harz ist noch kein Haschisch. Erst Hitze und Druck lassen die
# Harzköpfe platzen, dann folgt die Reifung, in der sich Geschmack und Wirkung ändern.

# Siebgrößen in Mikrometer, wie die üblichen Beutel.
const BEUTEL: = [220, 160, 120, 90, 73, 45, 25]

# Harzköpfe sind meist 40 bis 110 µm groß. Reife Köpfe sind größer und lösen sich leichter.
const KOPF_MITTE: = 76.0
const KOPF_STREUUNG: = 22.0

# Decarboxylierung von THCA zu THC, Arrhenius aus gemessenen Raten
# (80 °C: 0,18e-3/s, 95 °C: 0,66e-3/s, 110 °C: 1,83e-3/s, Ea 88 kJ/mol).
const EA: = 88000.0
const A0: = 1.88e9
const R_GAS: = 8.314

# Wie schnell THC zu CBN zerfällt, pro Tag bei 22 Grad im Dunkeln.
const CBN_TAG: = 0.0012


static func decarb_rate(grad: float) -> float:
	# Anteil pro Sekunde.
	return A0 * exp( - EA / (R_GAS * (grad + 273.15)))

# Welcher Anteil THCA wird bei dieser Hitze in dieser Zeit umgewandelt?
static func decarb(grad: float, minuten: float) -> float:
	return clampf(1.0 - exp( - decarb_rate(grad) * minuten * 60.0), 0.0, 1.0)


# --- Ein Stück Harz ----------------------------------------------------------
# gramm, reinheit (Anteil Harzköpfe, Rest ist Pflanzenmaterial), kopf (mittlere Korngröße),
# reife (wie reif die Köpfe geerntet wurden), thca/thc/cbn/aroma, gepresst, gereift, alter.
static func stueck(gramm: float, reinheit: float, kopf: float, reife: float, thc: float, aroma: float, sorte = null) -> Dictionary:
	return {"art": "hasch", "sorte": sorte, "gramm": gramm, "reinheit": clampf(reinheit, 0.0, 1.0), "kopf": kopf, "reife": clampf(reife, 0.0, 1.2),
		"thca": thc, "thc": 0.0, "cbn": 0.0, "aroma": clampf(aroma, 0.0, 1.2), "chlorophyll": clampf(1.0 - reinheit, 0.0, 1.0),
		"gepresst": 0.0, "gereift": 0.0, "alter": 0.0, "offen": 0.0, "schimmel": 0.0, "feucht": 1.0}


static func wirkstoff(h: Dictionary) -> float: return float(h.get("thca", 0.0)) + float(h.get("thc", 0.0))


# --- Trockensieb --------------------------------------------------------------
# Kalt arbeiten, sonst schmiert das Harz am Sieb fest.
static func trockensieb(gramm: float, harz: float, reife: float, grad: = 2.0, minuten: = 3.0, thc: = 20.0, aroma: = 0.9, sorte = null) -> Dictionary:
	var kalt: = clampf(remap(grad, 20.0, -5.0, 0.4, 1.0), 0.35, 1.0)
	# Je länger man siebt, desto mehr kommt mit, aber desto mehr Pflanzenstaub auch.
	var lang: = clampf(minuten / 3.0, 0.3, 3.0)
	var aus: = clampf(0.035 + 0.055 * clampf(harz - 0.6, 0.0, 1.2), 0.02, 0.16) * kalt * clampf(lang, 0.5, 1.6)
	var reinheit: = clampf(0.82 * kalt - maxf(0.0, lang - 1.3) * 0.22, 0.25, 0.95)
	return stueck(gramm * aus, reinheit, KOPF_MITTE * lerpf(0.9, 1.05, reife), reife, thc, aroma, sorte)


# --- Eiswasser ----------------------------------------------------------------
# Gibt für jeden Beutel ein eigenes Stück zurück. Die mittleren Siebe tragen das beste Harz.
static func wasche(gramm: float, harz: float, reife: float, gefroren: = true, kalt: = 1.0, gaenge: = 3, ruehren: = 1.0, thc: = 20.0, aroma: = 0.9, sorte = null) -> Dictionary:
	var gesamt: = clampf(0.045 + 0.075 * clampf(harz - 0.6, 0.0, 1.2), 0.025, 0.2)
	gesamt *= lerpf(0.72, 1.0, clampf(kalt, 0.0, 1.0)) * (1.12 if gefroren else 1.0)
	gesamt *= clampf(0.55 + 0.2 * gaenge, 0.5, 1.25)
	# Zu kräftig rühren reißt Pflanzenmaterial mit und drückt die Reinheit.
	var dreck: = clampf((ruehren - 1.0) * 0.45, 0.0, 0.5) + (0.12 if not gefroren else 0.0)
	var mitte: = KOPF_MITTE * lerpf(0.86, 1.08, clampf(reife, 0.0, 1.2))
	var raus: = {}
	for i in BEUTEL.size():
		var oben: float = float(BEUTEL[i - 1]) if i > 0 else 400.0
		var unten: float = float(BEUTEL[i])
		var teil: = _anteil(mitte, KOPF_STREUUNG, unten, oben)
		if teil < 0.004: continue
		# 220 und 160 fangen vor allem grobes Zeug, 25 vor allem zerbrochene Köpfe.
		var sauber: = 1.0
		if unten >= 160: sauber = 0.3
		elif unten >= 120: sauber = 0.78
		elif unten >= 73: sauber = 1.0
		elif unten >= 45: sauber = 0.86
		else: sauber = 0.5
		var h: = stueck(gramm * gesamt * teil, clampf(0.95 * sauber - dreck, 0.1, 0.98), (unten + oben) / 2.0, reife, thc, aroma, sorte)
		h["beutel"] = BEUTEL[i]
		h["feucht"] = 1.0
		raus[BEUTEL[i]] = h
	return raus

static func _anteil(mitte: float, s: float, unten: float, oben: float) -> float:
	return clampf(_phi((oben - mitte) / s) - _phi((unten - mitte) / s), 0.0, 1.0)

static func _phi(x: float) -> float:
	# Normalverteilung, Näherung über tanh.
	return 0.5 * (1.0 + tanh(0.7978845608 * (x + 0.044715 * x * x * x)))


# Wie gut das Zeug schmilzt, 1 bis 6 Sterne. Reinheit und Korngröße entscheiden.
static func sterne(h) -> int:
	# Alter Aufruf mit einer Zahl bleibt gültig.
	if not h is Dictionary: return clampi(int(float(h) * 5.3) + 1, 1, 6)
	return _sterne(h)

static func _sterne(h: Dictionary) -> int:
	var k: float = h.get("kopf", KOPF_MITTE)
	var passt: = clampf(1.0 - absf(k - 96.0) / 90.0, 0.0, 1.0)
	var w: = float(h.get("reinheit", 0.5)) * 0.72 + passt * 0.2 + clampf(float(h.get("reife", 0.8)), 0.0, 1.0) * 0.12
	w *= 1.0 - float(h.get("schimmel", 0.0)) * 0.6
	return clampi(int(w * 6.2), 1, 6)


# --- Trocknen -----------------------------------------------------------------
# Nass gepresstes Harz schimmelt. Erst trocknen, dann pressen.
static func trockne(h: Dictionary, tage: float, gefriertrockner: = false, feuchte: = 45.0) -> void:
	var weg: = tage * (3.0 if gefriertrockner else clampf(remap(feuchte, 30.0, 70.0, 0.55, 0.2), 0.15, 0.6))
	h.feucht = maxf(0.0, float(h.get("feucht", 1.0)) - weg)
	if not gefriertrockner and float(h.feucht) > 0.35 and tage > 1.0:
		# Luftgetrocknetes verliert Aroma, und es kann kippen.
		h.aroma = maxf(0.05, float(h.get("aroma", 0.9)) - tage * 0.015)
		if float(h.get("kopf", 80.0)) > 150.0 or feuchte > 60.0: h.schimmel = clampf(float(h.get("schimmel", 0.0)) + tage * 0.05, 0.0, 1.0)

static func ist_trocken(h: Dictionary) -> bool: return float(h.get("feucht", 1.0)) < 0.2


# --- Pressen ------------------------------------------------------------------
# Frenchy-Art: Harz in Zellophan, mit einer Flasche voll kochendem Wasser rollen,
# 80 bis 90 Grad, mehrmals falten und wieder rollen.
# Gibt einen kurzen Bericht zurück.
static func presse(h: Dictionary, grad: float, minuten: float, faltungen: = 4) -> Dictionary:
	if not ist_trocken(h):
		h.schimmel = clampf(float(h.get("schimmel", 0.0)) + 0.25, 0.0, 1.0)
	var anteil: = decarb(grad, minuten)
	var umgewandelt: float = float(h.get("thca", 0.0)) * anteil
	h.thca = float(h.get("thca", 0.0)) - umgewandelt
	h.thc = float(h.get("thc", 0.0)) + umgewandelt * 0.88
	h.cbn = float(h.get("cbn", 0.0)) + umgewandelt * 0.12
	# Köpfe platzen: Das ist der eigentliche Zweck. Zu kalt und sie bleiben ganz.
	var platzt: = clampf(remap(grad, 55.0, 95.0, 0.1, 1.0), 0.0, 1.0) * clampf(float(faltungen) / 4.0, 0.3, 1.2)
	h.gepresst = clampf(float(h.get("gepresst", 0.0)) + platzt, 0.0, 1.0)
	# Terpene gehen bei Hitze flüchten.
	h.aroma = maxf(0.05, float(h.get("aroma", 0.9)) * (1.0 - clampf((grad - 70.0) / 100.0, 0.0, 0.5) * clampf(minuten / 10.0, 0.2, 1.5) * 0.35))
	var t: = ""
	if grad < 60.0: t = "Zu kalt. Das Harz lässt sich kneten, aber die Köpfe bleiben ganz."
	elif grad > 105.0: t = "Zu heiß. Es riecht nach Rauch, das Aroma ist zum Teil weg."
	elif float(h.gepresst) > 0.85: t = "Es ist dunkel, glänzend und riecht tief. Jetzt in Folie rollen und reifen lassen."
	else: t = "Es wird dunkler und klebt. Noch ein paar Mal falten und rollen."
	return {"decarb": anteil, "gepresst": float(h.gepresst), "text": t}


# --- Reifen und Altern ---------------------------------------------------------
# Nach dem Pressen die Rolle drei bis vier Wochen täglich einmal öffnen.
# Danach kleiner Behälter, wenig Luft, kühl und dunkel.
# tage = Spieltage, grad = Lagertemperatur, licht = 0 dunkel bis 1 am Fenster,
# luft = wie viel Sauerstoff im Behälter ist (kleiner Behälter = wenig).
static func reife(h: Dictionary, tage: float, grad: = 20.0, licht: = 0.0, luft: = 0.3, geoeffnet: = false) -> void:
	var warm: = pow(2.0, (grad - 22.0) / 10.0)
	if geoeffnet: h.offen = 0.0
	else: h.offen = float(h.get("offen", 0.0)) + tage

	if float(h.get("gepresst", 0.0)) > 0.25 and float(h.get("gereift", 0.0)) < 30.0:
		# Die ersten Wochen: Chlorophyll baut sich ab, der Geruch wird klarer.
		# Wer nicht lüftet, bekommt muffiges Zeug oder Schimmel.
		h.gereift = float(h.get("gereift", 0.0)) + tage
		h.chlorophyll = maxf(0.0, float(h.get("chlorophyll", 0.3)) - tage * 0.035 * warm)
		if float(h.offen) > 2.5 or float(h.get("feucht", 0.0)) > 0.25:
			h.schimmel = clampf(float(h.get("schimmel", 0.0)) + tage * 0.02 * (1.0 + float(h.feucht)), 0.0, 1.0)
	else:
		h.gereift = float(h.get("gereift", 0.0)) + tage
	h.alter = float(h.get("alter", 0.0)) + tage

	# THC zerfällt zu CBN. Licht ist der größte Hebel, dann Wärme, dann Sauerstoff.
	var k: = CBN_TAG * warm * (1.0 + licht * 2.8) * (0.75 + 0.9 * clampf(luft, 0.0, 1.0))
	# Ungepresstes Harz ist besser geschützt: die Köpfe sind geschlossene Döschen.
	k *= lerpf(0.55, 1.0, float(h.get("gepresst", 0.0)))
	var weg: float = float(h.get("thc", 0.0)) * clampf(k * tage, 0.0, 0.9)
	h.thc = float(h.get("thc", 0.0)) - weg
	h.cbn = float(h.get("cbn", 0.0)) + weg
	# THCA wandelt sich auch bei Zimmertemperatur langsam um.
	var dec: = decarb(grad, tage * 1440.0) * 0.35
	var um: float = float(h.get("thca", 0.0)) * dec
	h.thca = float(h.get("thca", 0.0)) - um
	h.thc = float(h.get("thc", 0.0)) + um

	# Aroma: in den ersten Wochen wird es runder, danach verliert es langsam.
	var junge: = float(h.get("gereift", 0.0))
	if junge < 90.0 and float(h.get("gepresst", 0.0)) > 0.25 and float(h.get("schimmel", 0.0)) < 0.1:
		h.aroma = minf(1.25, float(h.get("aroma", 0.9)) + tage * 0.0016 * clampf(1.0 - licht, 0.3, 1.0))
	else:
		h.aroma = maxf(0.05, float(h.get("aroma", 0.9)) - tage * 0.0009 * warm * (1.0 + licht))


# Wie es gerade schmeckt und wirkt, als Text und als Zahlen.
static func zustand(h: Dictionary) -> Dictionary:
	var ges: = wirkstoff(h) + float(h.get("cbn", 0.0))
	var cbn_anteil: = float(h.get("cbn", 0.0)) / maxf(ges, 0.01)
	var text: = ""
	if float(h.get("schimmel", 0.0)) > 0.2: text = "Riecht muffig. Das ist Schimmel, weg damit."
	elif float(h.get("gepresst", 0.0)) < 0.25: text = "Loses Harz. Noch kein Haschisch."
	elif float(h.get("gereift", 0.0)) < 21.0: text = "Frisch gepresst, riecht noch grün und scharf."
	elif float(h.get("chlorophyll", 0.0)) > 0.25: text = "Wird besser, schmeckt aber noch etwas nach Pflanze."
	elif cbn_anteil > 0.45: text = "Alt und weich. Macht eher müde als high."
	elif float(h.get("alter", 0.0)) > 365.0: text = "Gereift. Weicher Rauch, tiefes Aroma, wirkt ruhiger."
	else: text = "Sauber und rund. So soll es sein."
	return {"sterne": sterne(h), "thc": float(h.get("thc", 0.0)), "thca": float(h.get("thca", 0.0)), "cbn": float(h.get("cbn", 0.0)),
		"cbn_anteil": cbn_anteil, "aroma": float(h.get("aroma", 0.9)), "text": text}


# --- Rosin ---------------------------------------------------------------------
static func rosin(h: Dictionary, grad: float, sekunden: float, druck: = 1.0) -> Dictionary:
	var hitze: = clampf((grad - 60.0) / 60.0, 0.0, 1.0)
	var zeit: = clampf(sekunden / 90.0, 0.2, 2.0)
	var aus: = clampf(0.35 + 0.45 * hitze + 0.12 * (minf(zeit, 1.4) - 1.0), 0.15, 0.85) * lerpf(0.6, 1.0, float(h.get("reinheit", 0.6))) * clampf(druck, 0.5, 1.2)
	var r: = stueck(float(h.get("gramm", 0.0)) * aus, clampf(float(h.get("reinheit", 0.6)) * 1.25, 0.1, 1.0), 0.0, float(h.get("reife", 0.8)), float(h.get("thca", 20.0)), float(h.get("aroma", 0.9)) * (1.0 - hitze * 0.3), h.get("sorte"))
	r.art = "rosin"
	r.gepresst = 1.0
	r.feucht = 0.0
	var anteil: = decarb(grad, sekunden / 60.0)
	r.thc = float(r.thca) * anteil
	r.thca = float(r.thca) * (1.0 - anteil)
	return r


# --- Altes Framework ------------------------------------------------------------
# Damit Spielstände und alter Code weiterlaufen.
static func waschgang(gramm: float, harz: float, qualitaet: float, gang: int, kalt: float, gefroren: = false) -> Dictionary:
	var ausbeute: float = [0.045, 0.06, 0.03, 0.015, 0.007][clampi(gang, 1, 5) - 1]
	return {"gramm": gramm * ausbeute * harz * lerpf(0.55, 1.0, kalt), "qualitaet": clampf(qualitaet * (1.3 if gefroren else 1.12) * lerpf(0.6, 1.0, kalt) * (1.05 - 0.09 * (gang - 1)), 0.05, 1.0)}
