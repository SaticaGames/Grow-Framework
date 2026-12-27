extends Node
var schlecht := 0
func pr(name: String, gut: bool, mehr := "") -> void:
	if not gut: schlecht += 1
	print("%s %s  %s" % ["OK    " if gut else "FEHLER", name, mehr])
func _ready() -> void:
	seed(8)
	print("   %d Einträge" % GrowWissen.alle().size())
	for e in GrowWissen.alle(): if not e.gruppe in GrowWissen.GRUPPEN or not GrowWissen.SICHER.has(e.sicher) or String(e.text).length() < 40: pr("Eintrag kaputt: " + e.titel, false)
	for x in [["spinmilben", "Spinnmilben"], ["blätter gelb", "Stickstoff"], ["wann ernten", "Wann ernten"], ["wie viele pflanzen erlaubt", "erlaubt"], ["limonen", "Limonen"], ["vpd", "VPD"], ["mein topf riecht faul", "Wurzel"], ["schimmel", "chimmel"], ["ph", "pH"], ["läuse", "läuse"]]:
		var l := GrowWissen.suche(x[0])
		pr("Suche \"%s\"" % x[0], l.slice(0, 4).any(func(e): return String(e.titel).contains(x[1]) or String(e.text).contains(x[1])), str(l.slice(0, 3).map(func(e): return e.titel)))
	# Diagnose: Für jede Ursache eine typische Pflanze spielen und schauen, ob sie erkannt wird.
	var fragen := 0; var gut := 0; var drei := 0; var alle := 0
	for u in GrowDiagnose.URSACHEN:
		var hier := 0
		for i in 20:
			var d := GrowDiagnose.new()
			var echt := {}
			for z in GrowDiagnose.ZEICHEN: echt[z] = randf() < GrowDiagnose._p(u, z)
			# Wer das Programm öffnet, hat schon etwas gesehen: das nennt er zuerst.
			var da: Array = GrowDiagnose.ZEICHEN.keys().filter(func(z): return echt[z] and GrowDiagnose._p(u, z) > 0.5)
			if da.is_empty(): continue
			d.antworte(da.pick_random(), true)
			while d.gefragt() < 14 and not d.sicher():
				var f := d.naechste_frage()
				if f == "": break
				d.antworte(f, echt[f])
			alle += 1; fragen += d.gefragt()
			var e := d.ergebnis()
			if e[0][0] == u: gut += 1; hier += 1
			if u in [e[0][0], e[1][0], e[2][0]]: drei += 1
		if hier < 11: print("     schwach bei %s: %d von 20" % [u, hier])
	pr("Diagnose trifft im eigenen Modell", float(gut) / alle > 0.75, "%d %% genau, %d %% unter den ersten drei, im Schnitt %.1f Fragen" % [gut * 100 / alle, drei * 100 / alle, float(fragen) / alle])
	var d2 := GrowDiagnose.new(); d2.antworte("gespinst", true); d2.antworte("punkte_hell", true)
	pr("Gespinst und Punkte sind Spinnmilben", d2.ergebnis()[0][0] == "spinnmilben", str(d2.warum("spinnmilben")))
	d2.zurueck(); d2.zurueck(); pr("Zurück räumt alles auf", d2.antworten.is_empty() and d2.gefragt() == 0)
	# Rechner gegen bekannte Werte
	pr("DLI 600 µmol, 18 h = 38,9", absf(GrowRechner.dli(600, 18) - 38.88) < 0.01)
	pr("VPD 25 Grad, 60 %, Blatt gleich warm = 1,27", absf(GrowRechner.vpd(25, 60, 0) - 1.267) < 0.01, "%.3f" % GrowRechner.vpd(25, 60, 0))
	pr("Taupunkt 25 Grad, 60 % = 16,7", absf(GrowRechner.taupunkt(25, 60) - 16.7) < 0.1, "%.2f" % GrowRechner.taupunkt(25, 60))
	pr("Feuchte und VPD passen zusammen", absf(GrowRechner.vpd(26, GrowRechner.feuchte_fuer(26, 1.2)) - 1.2) < 0.001)
	pr("100 g frisch sind rund 26 g trocken", absf(GrowRechner.trocken(100) - 26.0) < 0.1)
	pr("Recht: 4 Pflanzen zu viel", not GrowRechner.recht(4, 10, 0)[0][0] and GrowRechner.recht(3, 25, 25).all(func(x): return x[0]))
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
