class_name GrowRechner

# Rechnen ohne Raten. Alles statische Funktionen, damit Spiele und Tests sie auch nutzen können.

# Tageslichtmenge in mol je m² und Tag.
static func dli(ppfd: float, stunden: float) -> float: return ppfd * stunden * 3600.0 / 1000000.0
static func ppfd_fuer(dli_ziel: float, stunden: float) -> float: return dli_ziel * 1000000.0 / maxf(stunden * 3600.0, 1.0)

# Licht einer Lampe im Schnitt auf der Fläche. anteil = was wirklich auf den Pflanzen landet.
static func ppfd_schnitt(watt: float, wirkung: float, flaeche: float, anteil := 0.9) -> float: return watt * wirkung * anteil / maxf(flaeche, 0.01)

# Ertrag nach der Geraden von Rodriguez-Morrison u.a. 2021 (120 bis 1800 µmol, eine Sorte).
static func ertrag_studie(ppfd: float) -> float: return 116.0 + (clampf(ppfd, 120.0, 1800.0) - 120.0) * 403.0 / 1680.0

# Sättigungsdampfdruck in kPa und VPD. blatt = wie viel kühler das Blatt ist als die Luft.
static func svp(t: float) -> float: return 0.6108 * exp(17.27 * t / (t + 237.3))
static func vpd(temp: float, feuchte: float, blatt := 1.6) -> float: return maxf(0.0, svp(temp - blatt) - svp(temp) * clampf(feuchte, 0.0, 100.0) / 100.0)
# Welche Luftfeuchte man für einen VPD braucht.
static func feuchte_fuer(temp: float, ziel: float, blatt := 1.6) -> float: return clampf((svp(temp - blatt) - ziel) / svp(temp) * 100.0, 0.0, 100.0)
static func taupunkt(temp: float, feuchte: float) -> float:
	var g := log(clampf(feuchte, 1.0, 100.0) / 100.0) + 17.27 * temp / (237.3 + temp)
	return 237.3 * g / (17.27 - g)
const VPD_ZIEL := {"Steckling": [0.4, 0.8], "Wachstum": [0.8, 1.2], "Blüte": [1.0, 1.5]}

static func strom(watt: float, stunden: float, tage: float) -> float: return watt * stunden * tage / 1000.0

# Nährlösung: wie viel Milliliter Konzentrat, wenn 1 ml je Liter den EC um "je_ml" hebt.
static func duenger_ml(liter: float, ec_wasser: float, ec_ziel: float, je_ml: float) -> float: return maxf(0.0, ec_ziel - ec_wasser) / maxf(je_ml, 0.01) * liter
static func ppm500(ec: float) -> float: return ec * 500.0
static func ppm700(ec: float) -> float: return ec * 700.0

# Frisch zu trocken. Wasseranteil frisch und am Ende.
static func trocken(frisch: float, wasser_frisch := 0.77, wasser_ende := 0.115) -> float: return frisch * (1.0 - wasser_frisch) / (1.0 - wasser_ende)

# Wann eine Bevölkerung von Schädlingen eine Menge erreicht. r je Tag.
static func tage_bis(start: float, ziel: float, r: float) -> float: return log(ziel / maxf(start, 0.01)) / r if r > 0.0001 else INF

# Anbaukalender: [[Tag, Name, was zu tun ist], ...]. bluete_tage in Kalendertagen.
static func kalender(wachstum: int, bluete_tage: int, auto := false) -> Array:
	var l := [[0, "Keimen", "Feucht und warm halten, 22 bis 25 Grad."], [4, "Keimling", "Wenig Licht (100 bis 300 µmol), wenig gießen, noch kein Dünger in vorgedüngter Erde."], [14, "Wachstum", "Mehr Licht, langsam mit Dünger anfangen."]]
	if not auto: l.append([maxi(wachstum - 14, 20), "Formen", "Jetzt toppen oder herunterbinden, danach zwei Wochen Ruhe geben."])
	l.append([wachstum, "Blüte beginnt", "Sie fängt nach ihrem Alter an zu blühen." if auto else "Licht auf 12 Stunden. Ab jetzt nachts wirklich dunkel."])
	l.append([wachstum + 7, "Geschlecht", "Männliche Pflanzen erkennen und entfernen, wenn keine Samen gewollt sind."])
	l.append([wachstum + 21, "Streckung vorbei", "Höhe steht fest. Luft trockener, auf Schädlinge kontrollieren."])
	l.append([wachstum + roundi(bluete_tage * 0.62), "Dicke Blüten", "Höchste Gefahr für Knospenfäule. Luft unter 55 % und in Bewegung."])
	l.append([wachstum + roundi(bluete_tage * 0.85), "Lupe holen", "Harzköpfe ansehen: klar, milchig, Bernstein."])
	l.append([wachstum + bluete_tage, "Ernte", "Der genaue Tag hängt von der Pflanze ab."])
	l.append([wachstum + bluete_tage + 10, "Trocken", "Etwa 8 bis 13 Tage bei 15 bis 18 Grad und 55 bis 60 %."])
	l.append([wachstum + bluete_tage + 38, "Ausgehärtet", "Vier Wochen im Glas, anfangs täglich lüften."])
	return l

# Deutschland, Konsumcannabisgesetz, Stand Dezember 2026. Gibt [in Ordnung, Text] zurück.
static func recht(pflanzen: int, gramm_daheim: float, gramm_unterwegs: float) -> Array:
	var l := []
	l.append([pflanzen <= 3, "%d Pflanzen. Erlaubt sind je erwachsener Person höchstens drei gleichzeitig, am eigenen Wohnsitz (§ 9)." % pflanzen])
	l.append([gramm_daheim + gramm_unterwegs <= 50.0, "%s g insgesamt. Erlaubt sind höchstens 50 g getrocknet (§ 3)." % GrowStil.komma(gramm_daheim + gramm_unterwegs, 0)])
	l.append([gramm_unterwegs <= 25.0, "%s g unterwegs. Erlaubt sind höchstens 25 g (§ 3)." % GrowStil.komma(gramm_unterwegs, 0)])
	return l
