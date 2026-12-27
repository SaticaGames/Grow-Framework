extends Node
# Simulierte Berichte, Problemlöser, echte Grows und Harzbuch.
var schlecht := 0
func pr(name: String, gut: bool, mehr := "") -> void:
	if not gut: schlecht += 1
	print("%s %s  %s" % ["OK    " if gut else "FEHLER", name, mehr])

func _ready() -> void:
	GrowStil.setze(ProgBlick.mache_stil())
	print("-- Berichte")
	var a := GrowBericht.rechne(self, GrowBericht.wuerfle(4711))
	var b := GrowBericht.rechne(self, GrowBericht.wuerfle(4711))
	pr("Gleiche Nummer, gleicher Bericht", a.ende.gramm == b.ende.gramm and a.wochen.size() == b.wochen.size() and str(a.wochen) == str(b.wochen), "%.2f g, %d Wochen" % [a.ende.gramm, a.wochen.size()])
	var g := []
	var ernte := []
	var leer := 0
	var tot := 0
	for i in 60:
		var x := GrowBericht.rechne(self, GrowBericht.wuerfle(20000 + i), GrowFigur.LISTE.keys()[i % 3])
		g.append(x.ende.gramm)
		ernte.append(x.ende.gesamt)
		if x.ende.wie == "tot": tot += 1
		for w in x.wochen: if w.satz == "" or w.hoehe < 0: leer += 1
		if x.ende.satz == "": leer += 1
		for k in range(1, x.wochen.size()): if x.wochen[k].woche != x.wochen[k - 1].woche + 1: leer += 1
	var m := GrowDaten.mitte(g)
	pr("Ertrag nahe an der Studie (35 g)", m > 22.0 and m < 50.0, "Mitte %.0f g aus 60, Viertel %.0f bis %.0f" % [m, GrowDaten.anteil(g, 0.25), GrowDaten.anteil(g, 0.75)])
	pr("Ganze Ernte in der Größe von EKOCAN", GrowDaten.mitte(ernte) > 40.0 and GrowDaten.mitte(ernte) < 110.0, "Mitte %.0f g, dort 50 g" % GrowDaten.mitte(ernte))
	pr("Wenige gehen ein", tot <= 9, "%d von 60" % tot)
	pr("Jede Woche hat einen Satz", leer == 0, "%d Lücken" % leer)
	for f in GrowLauf.FEHLER: for w in ["an:", "aus:"]: if GrowFigur.satz(w + f, 1) == "": pr("Info fehlt: " + w + f, false)
	var an: float = GrowBericht.rechne(self, GrowBericht.wuerfle(5, {"fehler": []})).ende.gramm
	for id in ["zuviel_duenger", "hitze", "spinnmilben", "feucht", "zuviel_wasser"]:
		var mit: float = GrowBericht.rechne(self, GrowBericht.wuerfle(5, {"geduld": -1.0, "fehler": [{"id": id, "von": 40 if id != "feucht" else 60, "bis": -1}]})).ende.gramm
		pr("%s kostet Ertrag" % GrowLauf.FEHLER[id], mit < an * 0.9, "%.0f statt %.0f g" % [mit, an])

	print("-- Problemlöser")
	for u in GrowDiagnose.URSACHEN:
		if not GrowFall.PLAN.has(u): pr("Plan fehlt: " + u, false); continue
		var pl: Dictionary = GrowFall.PLAN[u]
		if pl.heute.is_empty() or pl.besser == "" or int(pl.pruefe) < 1 or (pl.modell != "" and not GrowLauf.FEHLER.has(pl.modell)): pr("Plan unvollständig: " + u, false)
		for x in pl.dann: if int(x[0]) > int(pl.pruefe): pr("Schritt nach der Kontrolle: %s Tag %d" % [u, x[0]], false)
	GrowTagebuch.fest = 20000
	var buch := GrowTagebuch.new()
	var p := buch.neue("Links", "Test", false, 11.0, "Erde", 9.0, 50)
	var f := GrowFall.eroeffne(p, "staunaesse", ["staunaesse", "wurzelfaeule", "stickstoff"], 20000)
	pr("Plan steht im Tagebuch oben", buch.heute_dran(p)[0][1].begins_with("Zu viel Wasser"), buch.heute_dran(p)[0][1])
	for s in f.schritte: if int(s.tag) <= 20000: s.fertig = true
	GrowTagebuch.fest = 20003
	pr("Späterer Schritt kommt an seinem Tag", GrowFall.faellig(f, 20003).size() == 1, GrowFall.faellig(f, 20003)[0].text)
	GrowTagebuch.fest = 20006
	pr("Nachkontrolle meldet sich", buch.heute_dran(p)[0][0] == 3, buch.heute_dran(p)[0][1])
	var r := GrowFall.pruefe(f, "gleich", 20006)
	pr("Erst abwarten", r.stand == "offen" and int(f.pruefe) > 20006, r.satz)
	r = GrowFall.pruefe(f, "gleich", int(f.pruefe))
	pr("Dann die nächste Vermutung", r.stand == "verworfen" and r.neu == "wurzelfaeule", r.satz)
	var f2 := GrowFall.eroeffne(p, r.neu, f.rang.slice(1), 20010)
	r = GrowFall.pruefe(f2, "besser", 20017)
	pr("Gelöst", r.stand == "geloest" and GrowFall.fall(p).is_empty(), r.satz)
	var neu := GrowTagebuch.new()
	neu.laden(JSON.parse_string(JSON.stringify(buch.speichern())))
	pr("Fälle überstehen Speichern", neu.pflanzen[0].faelle.size() == 2 and neu.pflanzen[0].faelle[1].stand == "geloest")
	for i in 4: GrowTagebuch.fest = 20020 + i * 2; buch.trage_ein(p, "giessen", 1.0)
	var vor := ProgDiagnose.aus_tagebuch(p)
	pr("Tagebuch beantwortet Fragen selbst", vor.get("kein_duenger", false) == true and vor.get("spaete_bluete") == false, str(vor))
	buch.trage_ein(p, "duengen", 3.2)
	vor = ProgDiagnose.aus_tagebuch(p)
	pr("Starker Dünger fällt auf", vor.get("viel_duenger", false) and vor.kein_duenger == false, str(vor))
	GrowTagebuch.fest = -1
	var di := ProgDiagnose.new(); add_child(di); di.baue()
	for x in [["spinnmilben", {"alter": 45, "bluetetag": 5, "topf": 11.0, "worin": "Erde", "auto": false, "seit": 7}], ["ueberduengt", {"alter": 30, "bluetetag": -1, "topf": 7.0, "worin": "Kokos", "auto": true, "seit": 10}], ["hitze", {"alter": 60, "bluetetag": 20, "topf": 11.0, "worin": "Erde", "auto": false, "seit": 5}], ["staunaesse", {"alter": 50, "bluetetag": 10, "topf": 11.0, "worin": "Erde", "auto": false, "seit": 6}]]:
		var q: Dictionary = await di.rechne(x[0], x[1])
		pr("Handeln ist besser als nichts tun: " + x[0], q.hilfe > q.nichts + 0.05, "mit %d %%, ohne %d %%" % [q.hilfe * 100, q.nichts * 100])
	pr("Ohne Modell keine Rechnung", (await di.rechne("viroid", {"alter": 40})).is_empty())

	print("-- Echte Grows")
	var eg := GrowGrows.new()
	for x in [[30.0, "lampe"], [42.0, "lampe"], [12.0, "draussen"], [90.0, "lampe"]]: eg.dazu({"gramm": x[0], "wo": x[1], "pflanzen": 3, "m2": 1.0, "watt": 200, "tage": 100, "probleme": ["zuviel_wasser", "quatsch"]})
	pr("Mitte je Ort", GrowGrows.mitten(eg.liste).lampe == [3, 42.0], str(GrowGrows.mitten(eg.liste)))
	pr("Unbekanntes fliegt raus", eg.liste[0].probleme == ["zuviel_wasser"])
	var nb := GrowBericht.rechne(self, GrowGrows.plan(eg.liste[0], 77))
	pr("Nachbauen im Modell", nb.ende.gramm > 3.0 and nb.plan.pflanzen == 3 and nb.plan.watt == 200, "%.0f g, in echt 30" % nb.ende.gramm)
	pr("Draußen wird nicht nachgebaut", GrowGrows.plan(eg.liste[2], 1).is_empty())
	var eg2 := GrowGrows.new(); eg2.laden(JSON.parse_string(JSON.stringify(eg.speichern())))
	pr("Übersteht Speichern", eg2.liste.size() == 4 and eg2.liste[3].gramm == 90.0)

	print("-- Harzbuch")
	pr("32 Arten, jede mit Bild und Text", GrowHarz.ARTEN.size() == 32 and GrowHarz.ARTEN.all(func(x): return GrowHarz.bild(x.id) != null and x.text.length() > 60 and x.form in GrowHarz.FORMEN))
	pr("Suche", GrowHarz.suche("beldia")[0].id == "beldia" and GrowHarz.suche("piatella").size() >= 0 and GrowHarz.suche("nepal")[0].land == "Nepal")
	var hz := GrowHarz.new()
	var datei := JSON.stringify({"app": "harzbuch", "v": 3, "konto": {}, "eintraege": [{"id": "e1", "name": "Testplatte", "land": "Marokko", "form": "Platte", "farbe": "Hellblond", "rating": 5, "skala": 6, "erhalten": "2026-11-03", "weg": "", "echt": "fake", "fotos": ["x"], "her": {"methode": "Trockensieb", "ein": 50, "raus": 6, "sorte": "Test"}}, {"id": "e2", "name": "Ei", "land": "USA", "form": "Ei", "farbe": "Schwarz", "rating": 6, "erhalten": "2026-01-01", "her": null}], "fotos": []})
	pr("Sicherung aus der App", hz.hole_sicherung(datei) == 2 and hz.stuecke[0].sterne == 5 and hz.stuecke[0].echt == "fake" and GrowTagebuch.datum(hz.stuecke[0].erhalten) == "3.11.2026" and hz.stuecke[0].weg == -1)
	pr("Zweimal einlesen verdoppelt nichts", hz.hole_sicherung(datei) == 0 and hz.hole_sicherung("{}") == -1 and hz.hole_sicherung("abc") == -1)
	pr("Inventarnummer und Ausbeute", hz.inventar(hz.stuecke[1]) == "US-001" and is_equal_approx(GrowHarz.ausbeute(hz.stuecke[0]), 12.0))
	var h2 := GrowHarz.new(); h2.laden(JSON.parse_string(JSON.stringify(hz.speichern())))
	pr("Übersteht Speichern", h2.stuecke.size() == 2 and h2.stuecke[0].erhalten == hz.stuecke[0].erhalten and h2.stuecke[0].her.raus == 6.0)
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
