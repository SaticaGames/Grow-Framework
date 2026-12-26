class_name FilmText
extends RefCounted
# Schreibt zu jedem Reel die Texte: Sprechtext mit Zeiten, Beschreibung, Titelbild, Alt-Text.
# Alle Zahlen kommen aus dem Lauf, der auch im Video zu sehen ist.
#
# Wo Suchwörter hingehören: in den ersten Satz der Beschreibung, in den Text im Bild, in den
# Alt-Text und in das, was gesprochen wird. Hashtags nur 3 bis 5, und nur passende.

func schreibe(r: FilmReel) -> void:
	var v := r.vorlage
	var l := r.faktor_licht()
	var doppelt := absf(l - 2.0) < 0.05
	var mal := "doppelt so viel Licht" if doppelt else "%s-mal so viel Licht" % FilmBasis.zahl(l, 1)
	var mehr: String = r.prozent(r.mittel_faktor)
	var a := FilmBasis.zahl(v.licht_links)
	var b := FilmBasis.zahl(v.licht_rechts)
	var st := "%d Prozent" % int(roundf((r.faktor_studie() - 1.0) * 100.0))
	var z := PackedStringArray()
	z.append("SPRECHTEXT (Gesamtlänge %s Sekunden)" % FilmBasis.zahl(r.gesamt, 0))
	z.append("Fang bei jeder Zeile zur angegebenen Zeit an.")
	z.append("")
	var sprech := [
		[r.T.haken, "Bringt %s auch %s Ertrag bei Cannabis?" % [mal, "doppelt so viel" if doppelt else "genauso viel mehr"]],
		[r.T.aufbau, "Zwei gleiche Pflanzen. Links %s PPFD, rechts %s." % [a, b]],
		[r.T.wuchs, "PPFD heißt: So viel Licht kommt wirklich an der Pflanze an." + (" Zwei Wochen wachsen beide gleich." if v.licht_wachstum > 0.0 and v.veg_tage == 14 else "")],
		[r.T.wuchs + v.zeitraffer_sekunden * 0.36, "Dann zwölf Stunden Licht am Tag, und die Blüte beginnt. " + ("In der Höhe siehst du fast keinen Unterschied. Bei den Knospen schon." if r.gleich_hoch() else "Achte auf die Knospen: Da geht der Unterschied auf.")],
		[r.T.nah, "Mehr Licht, dickere Blüten."],
		[r.T.ergebnis, "Aber: %s Licht macht in der Simulation nur etwa %d Prozent mehr Ertrag.%s" % ["Hundert Prozent mehr" if doppelt else "%d Prozent mehr" % int(roundf((l - 1.0) * 100.0)), int(roundf((r.mittel_faktor - 1.0) * 100.0)), " Ein echter Versuch kam auf rund %s." % st if r.wie_studie() else ""]],
		[r.T.fazit, "Mehr Licht bringt also mehr, aber nicht eins zu eins. Und der THC-Gehalt? Der blieb im Versuch gleich."]]
	for s in sprech: z.append("%s s   %s" % [FilmBasis.zahl(s[0], 1).lpad(5), s[1]])
	z.append_array(["", "", "BESCHREIBUNG (zum Kopieren)", ""])
	z.append("Wie viel Licht braucht Cannabis? %s bringt mehr Ertrag, aber nicht %s." % [mal.left(1).to_upper() + mal.substr(1), "doppelt so viel" if doppelt else "im selben Maß"])
	z.append("")
	z.append("Hier wachsen zwei gleiche Cannabispflanzen in einer Computersimulation: links %s PPFD, rechts %s PPFD. Ergebnis: %s Blütenertrag im Mittel aus %d Pflanzenpaaren." % [a, b, mehr, v.paare])
	if r.wie_studie(): z.append("In einem echten Versuch stieg der Ertrag bei diesem Schritt um rund %s. Der THC-Gehalt änderte sich nicht." % st)
	z.append_array(["", "PPFD sagt, wie viel nutzbares Licht pro Sekunde auf einem Quadratmeter an der Pflanze ankommt. Watt sagen nur, was die Growlampe verbraucht.", ""])
	z.append("Studie: %s, Frontiers in Plant Science. Eine Sorte, 81 Tage Blüte. Andere Sorten können anders reagieren." % FilmReel.QUELLE)
	z.append_array(["", "Mit wie viel PPFD würdest du es testen?", "", "#cannabis #ppfd #growlampe #pflanzenwissenschaft #homegrow", "", ""])
	z.append_array(["TEXT FÜR DAS TITELBILD", "%s = %s?" % [mal.left(1).to_upper() + mal.substr(1), "doppelter Ertrag" if doppelt else "mehr Ertrag"], "", ""])
	z.append_array(["ALT-TEXT", "Animation: zwei Cannabispflanzen im Zeitraffer unter LED-Licht, links %s PPFD, rechts %s PPFD, mit Kurve zum Blütenertrag in Gramm." % [a, b], "", ""])
	z.append_array(["VOR DEM POSTEN", "- Untertitel in Instagram einschalten, die liest die Suche mit.", "- Suchwörter wirklich aussprechen: Cannabis, Licht, PPFD, Ertrag, Blüte.", "- Nichts verkaufen, keine Preise, keine Shops, kein Aufruf zum Konsum.", "- Das ist Wissen über die Pflanze, keine Anleitung. So bleiben."])
	FilmBasis.speichere("reel_text.txt", z)
