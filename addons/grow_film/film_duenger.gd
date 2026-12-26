class_name FilmDuenger
extends FilmReel
# Vorlage "Dünger": zwei gleiche Pflanzen, eine bekommt doppelt so viel.
# Aufbau nach Hershkowitz, Westmoreland & Bugbee 2025: Tank, 14 Tage Wachstum, 56 Tage Blüte,
# 20 Pflanzen je m², rund 920 PPFD. Die Studie nahm EC 2 und EC 4 und fand keinen Unterschied.

const STUDIE := "Hershkowitz, Westmoreland & Bugbee 2025"
@export var ec_links := 2.0
@export var ec_rechts := 4.0

func ec(s: int) -> float: return ec_links if s == 0 else ec_rechts
func licht(_s: int) -> float: return vorlage.licht_links
func faktor_duenger() -> float: return ec_rechts / ec_links
func wie_versuch() -> bool: return ec_links == 2.0 and ec_rechts == 4.0 and vorlage.hydro and vorlage.bluete_tage == 56

func _zeiten() -> void:
	T = {"haken": 0.0, "aufbau": 2.9, "wuchs": 5.5}
	T["nah"] = T.wuchs + vorlage.zeitraffer_sekunden
	T["ergebnis"] = T.nah + 2.2
	T["fazit"] = T.ergebnis + 4.2
	gesamt = T.fazit + 3.6

func _richte(f: FilmPflanze, s: int) -> void:
	f.duenger_ec = ec(s)
	f.ec_ab = float(vorlage.veg_tage)

func gleich() -> bool: return absf(mittel_faktor - 1.0) < 0.05

func _haken(t: float) -> void:
	var l := faktor_duenger()
	var a := "Doppelt so viel Dünger" if absf(l - 2.0) < 0.05 else "%s× so viel Dünger" % zahl(l, 1)
	_text("CANNABIS DÜNGEN", B / 2, 232, 46, LEISE, 1, 8)
	_text(a, B / 2, 330, _pass(a, 116, 940), PAPIER, 1, 14)
	if t > 0.6: _text("= mehr Ertrag?", B / 2, 440, 116, GELB, 1, 14)
	_schilder(1450)
	_text("Simulation, nachgebaut nach echtem Versuch" if wie_versuch() else "Computersimulation", B / 2, 1530, 44, LEISE, 1)

func _schilder(y: float) -> void:
	for s in 2: _text("EC " + zahl(ec(s), 1), B * (0.25 + 0.5 * s), y, 96, [BLAU, GELB][s], 1)

func _aufbau(t: float) -> void:
	_text("Gleiche Pflanze, gleiches Licht.", B / 2, 280, 74, PAPIER, 1, 14)
	if t > 0.8: _text("Rechts doppelt so viel Dünger." if absf(faktor_duenger() - 2.0) < 0.05 else "Rechts mehr Dünger.", B / 2, 380, 78, GELB, 1, 12)
	_schilder(1450)
	_text("EC = wie viel Düngersalz im Wasser ist", B / 2, 1530, 46, LEISE, 1)

func abschnitt(tag: float) -> String:
	if tag < vorlage.veg_tage: return "Wachstum: noch bekommen beide gleich viel"
	var b := tag - vorlage.veg_tage
	if b < 14.0: return "Ab jetzt rechts die doppelte Menge" if absf(faktor_duenger() - 2.0) < 0.05 else "Ab jetzt rechts mehr"
	if b < 38.0: return "Blüte: Die Knospen legen zu"
	return "Reife: Siehst du einen Unterschied?"

func _wuchs() -> void:
	_text("TAG %d" % int(_tag_jetzt), B / 2, 290, 150, PAPIER, 1, 16)
	_text(abschnitt(_tag_jetzt), B / 2, 362, 52, PAPIER, 1, 12)
	for s in 2:
		var x := B * (0.25 + 0.5 * s)
		var w: Dictionary = kammern[s].versuch.werte()
		_text("EC " + zahl(ec(s) if _tag_jetzt >= vorlage.veg_tage else 1.9, 1), x, 450, 64, [BLAU, GELB][s], 1, 12)
		_text(zahl(w.gramm) + " g", x, 1330, 108, [BLAU, GELB][s], 1, 16)
	_graph(Rect2(80, 1440, 800, 140))

func _nah(t: float) -> void:
	_text("Tag %d: Ernte" % int(vorlage.veg_tage + vorlage.bluete_tage), B / 2, 290, 100, _seh(PAPIER, t * 3.0), 1, 14)
	if t > 0.7: _text("Kein Unterschied." if gleich() else "Schau auf die Blüten.", B / 2, 390, 88, GELB, 1, 14)
	for s in 2: _text(zahl(ende[s].gramm) + " g", B * (0.25 + 0.5 * s), 1330, 108, [BLAU, GELB][s], 1, 16)
	_graph(Rect2(80, 1440, 800, 140))

func _ergebnis(t: float) -> void:
	_text("Was hat es gebracht?", B / 2, 300, 96, PAPIER, 1, 14)
	_zeile(520, "Dünger in der Blüte", prozent(faktor_duenger()), "EC %s gegen EC %s" % [zahl(ec(0), 1), zahl(ec(1), 1)], faktor_duenger(), GELB, (t - 0.2) / 0.6)
	_zeile(820, "Ertrag", "0 %" if gleich() else prozent(mittel_faktor), "Mittel aus %d simulierten Paaren" % vorlage.paare, mittel_faktor, GELB, (t - 1.2) / 0.6)
	if t > 2.2 and wie_versuch():
		_text("Im echten Versuch genauso:", 80, 1110, 58, PAPIER)
		_text("kein messbarer Unterschied.", 80, 1180, 58, BLAU)

func faktor_ertrag() -> float: return mittel_faktor

func _fazit(t: float) -> void:
	_text("Mehr Dünger macht", B / 2, 460, 104, PAPIER, 1, 14)
	_text("nicht mehr Ertrag.", B / 2, 570, 104, GELB, 1, 14)
	if t > 0.9:
		_text("Der Rest bleibt als Salz", B / 2, 790, 72, PAPIER, 1, 12)
		_text("im Wasser zurück.", B / 2, 870, 72, PAPIER, 1, 12)
	_text("Echter Versuch: " + STUDIE, 80, 1440, 40, LEISE)
	_text("Eine Sorte, im Wassertank. In Erde kann es anders sein.", 80, 1495, 38, LEISE)
	_text("Bilder: Computersimulation", 80, 1550, 38, LEISE)

func _texte() -> void:
	var z := PackedStringArray(["SPRECHTEXT (Gesamtlänge %s Sekunden)" % zahl(gesamt), "Fang bei jeder Zeile zur angegebenen Zeit an.", ""])
	var m := int(roundf((faktor_duenger() - 1.0) * 100.0))
	for s in [
		[T.haken, "Bringt doppelt so viel Dünger mehr Ertrag?" if m == 100 else "Bringt mehr Dünger auch mehr Ertrag?"],
		[T.aufbau, "Links EC %s, rechts EC %s." % [zahl(ec(0), 0), zahl(ec(1), 0)]],
		[T.wuchs, "EC heißt: So viel Düngersalz ist im Wasser. In der Blüte bekommt rechts %d Prozent mehr. Achte auf die Knospen." % m],
		[T.nah, "Siehst du was? Eben." if gleich() else "Jetzt sieht man es."],
		[T.ergebnis, ("Gleicher Ertrag." if gleich() else "Der Ertrag ändert sich um %s." % prozent(mittel_faktor)) + (" In einem echten Versuch war es genauso." if wie_versuch() else "")],
		[T.fazit, "Mehr Dünger macht also nicht mehr Ertrag. Nur mehr Salz."]]: z.append("%s s   %s" % [zahl(s[0], 1).lpad(5), s[1]])
	z.append_array(["", "", "BESCHREIBUNG (zum Kopieren)", "", "Wie viel Dünger braucht Cannabis? Doppelt so viel bringt nicht mehr Ertrag." if gleich() and m == 100 else "Wie viel Dünger braucht Cannabis?", "",
		"Zwei gleiche Cannabispflanzen in einer Computersimulation: links EC %s, rechts EC %s. Der Blütenertrag ist %s." % [zahl(ec(0), 1), zahl(ec(1), 1), "gleich" if gleich() else "verschieden (%s)" % prozent(mittel_faktor)]])
	if wie_versuch(): z.append("In einem echten Versuch an der Utah State University kam dasselbe heraus: kein messbarer Unterschied bei Ertrag und Cannabinoiden.")
	z.append_array(["", "EC ist die elektrische Leitfähigkeit. Sie zeigt, wie viel Düngersalz im Wasser gelöst ist.", "", "Studie: %s, Frontiers in Plant Science. Eine Sorte im Wassertank. In Erde kann es anders sein." % STUDIE, "",
		"Nach welchem EC-Wert düngst du?", "", "#cannabis #dünger #ecwert #pflanzenwissenschaft #homegrow", "", "", "TEXT FÜR DAS TITELBILD", "Doppelt Dünger = mehr Ertrag?", "", "",
		"ALT-TEXT", "Animation: zwei Cannabispflanzen im Zeitraffer, links EC %s, rechts EC %s, mit Kurve zum Blütenertrag." % [zahl(ec(0), 1), zahl(ec(1), 1)]])
	speichere("duenger_text.txt", z)
