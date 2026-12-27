extends Node
# Das Programm ohne Bildschirm: jede Sorte bis zur Ernte, jede Seite einmal, Zucht speichern.
var schlecht := 0
func pr(name: String, gut: bool, mehr := "") -> void:
	if not gut: schlecht += 1
	print("%s %s  %s" % ["OK    " if gut else "FEHLER", name, mehr])
func _ready() -> void:
	seed(12)
	GrowStil.setze(ProgBlick.mache_stil())
	for id in ProgPflanze.SORTEN:
		var s := ProgSim.new(); add_child(s)
		s.starte(load("res://addons/grow_framework/sorten/%s.tres" % id), "erde", 11.0, 77)
		while s.tag < 170.0 and s.pflanze.lebt() and s.pflanze.bluete < 1.0: s.stunde()
		var m := s.pflanze.massen()
		var lebt := s.pflanze.lebt()
		var h := s.hoehe(); var thc := s.pflanze.thc_jetzt(); var tage := s.tag; var pro := str(s.pflanze.probleme())
		s.schneide()
		var ok := s.ernte != null
		if ok: for i in 24 * 12: s.stunde()
		pr(id, lebt and ok and s.ernte.trocken_gramm() > 8.0 and m.ernteanteil > 0.45 and m.ernteanteil < 0.85, "Tag %d, %.0f cm, %.0f g trocken, %d %% Blüte, THC %.1f, Terpene %.1f %%, %s %s" % [tage, h * 100, s.ernte.trocken_gramm() if ok else 0.0, m.ernteanteil * 100, thc, GrowTerpene.summe(s.ernte.terpene()) / 10.0 if ok else 0.0, GrowTerpene.geruch(s.ernte.terpene()) if ok else "", pro])
		s.free()
	for sub in ["living_soil", "coco", "hydro"]:
		var s := ProgSim.new(); add_child(s)
		s.starte(load("res://addons/grow_framework/sorten/white_widow.tres"), sub, 11.0, 77)
		while s.tag < 150.0 and s.pflanze.lebt() and s.pflanze.bluete < 1.0: s.stunde()
		pr("White Widow in " + sub, s.pflanze.lebt() and s.pflanze.ertrag() > 15.0, "Tag %d, %.0f g, %s" % [s.tag, s.pflanze.ertrag(), s.pflanze.probleme()])
		s.free()
	# Schädlinge: ohne Hilfe leidet sie, mit Raubmilben kaum.
	var erg := {}
	for v in ["ohne", "milben", "milben und Räuber"]:
		var s := ProgSim.new(); add_child(s); seed(5)
		s.starte(load("res://addons/grow_framework/sorten/white_widow.tres"), "erde", 11.0, 77)
		s.auto_klima = true
		var tat := false
		while s.tag < 150.0 and s.pflanze.lebt() and s.pflanze.bluete < 1.0:
			s.stunde()
			if s.tag > 30.0 and not tat:
				tat = true
				if v != "ohne": s.pflanze.bekomme_plage("spinnmilben", 0.05)
				if v.ends_with("Räuber"): s.pflanze.setze_nuetzlinge("persimilis", 1.0)
		erg[v] = s.pflanze.ertrag() if s.pflanze.lebt() else 0.0
		print("     %s: %.0f g, Tiere %s" % [v, erg[v], s.pflanze.tiere()])
		s.free()
	pr("Milben kosten Ertrag, Räuber retten ihn", erg["milben"] < erg["ohne"] * 0.8 and erg["milben und Räuber"] > erg["ohne"] * 0.85)
	# Alle Seiten bauen
	var g: GrowProgramm = load("res://programm.tscn").instantiate(); add_child(g)
	await get_tree().process_frame
	for x in GrowProgramm.SEITEN: g.zeige(x[0]); await get_tree().process_frame
	for x in g.seiten: g.zeige(x); await get_tree().process_frame; if not g.seiten[x].is_visible_in_tree(): pr("Seite sichtbar: " + x, false)
	g.zeige("pflanze")
	for x in ProgPflanze.REITER: g.seiten.pflanze.zeige(x[0]); g.seiten.pflanze.frische(); await get_tree().process_frame
	g._bereit = false
	g.zeige("zucht"); g.seiten.zucht._kreuze(); await get_tree().process_frame
	var li := GrowSorte.kreuze(g.seiten.zucht.eltern[0].sorte, g.seiten.zucht.eltern[1].sorte)
	g.seiten.zucht._behalte(li, {"genom": li.genom})
	var js = JSON.parse_string(JSON.stringify(g.seiten.zucht.sichern()))
	var vorher: int = g.seiten.zucht.eltern.size()
	g.seiten.zucht.holen(js)
	pr("Zucht übersteht Speichern", g.seiten.zucht.eltern.size() == vorher + 1 and GrowTerpene.mischung(g.seiten.zucht.eltern[-1].genom) == GrowTerpene.mischung(li.genom))
	g.zeige("pflanze"); g.seiten.pflanze.neue_pflanze("eigen0"); for i in 200: g.seiten.pflanze.sim.stunde()
	var ez: GrowPflanze = g.seiten.pflanze.sim.pflanze
	pr("Eigene Zucht wächst", ez.lebt() and ez.bau.masse() > 0.08, "Tag %.1f, %.2f g, Wuchs %.3f, Gesund %.2f" % [ez.alter, ez.bau.masse(), ez.wuchs, ez.gesund])
	# Pflanze speichern und laden, samt Tagebuch
	var a: GrowPflanze = g.seiten.pflanze.sim.pflanze
	var b := GrowPflanze.new(); b.sichtbar = false; add_child(b); b.laden(JSON.parse_string(JSON.stringify(a.speichern())))
	pr("Pflanze übersteht Speichern als JSON", b.verlauf.size() == a.verlauf.size() and a.verlauf.size() > 3 and absf(b.massen().oben - a.massen().oben) < 0.001)
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
