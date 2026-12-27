extends Node
# Bilder von jeder Seite in PC-Größe, mit Beispieldaten. Fenstergröße über --resolution.
# Aufruf: xvfb-run ... godot --resolution 1600x900 test/bilder_pc.tscn [-- seite seite ...]
var g: GrowProgramm
var nur := OS.get_cmdline_user_args()
func will(n: String) -> bool: return nur.is_empty() or n in nur
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/b/pc")
	g = load("res://programm.tscn").instantiate()
	add_child(g)
	g._bereit = false
	await _warte(4)
	var hh := GrowTagebuch.heute()
	var tb: ProgTagebuch = g.seiten.tagebuch
	var b := tb.buch
	b.pflanzen.clear()
	var p1 := b.neue("Links hinten", "Testsorte", false, 11.0, "Erde", 9.0, 75)
	for i in [70, 63, 56, 49, 42]: GrowTagebuch.fest = hh - i; b.trage_ein(p1, "hoehe", 90.0 - i)
	GrowTagebuch.fest = hh - 30; b.trage_ein(p1, "bluete")
	for i in [9, 6, 3]: GrowTagebuch.fest = hh - i; b.trage_ein(p1, "giessen", 1.5)
	GrowTagebuch.fest = hh - 1; b.trage_ein(p1, "notiz", 0.0, "Untere Blätter werden etwas heller.")
	GrowTagebuch.fest = -1
	GrowFall.eroeffne(p1, "staunaesse", ["staunaesse", "wurzelfaeule"], hh - 6)
	b.neue("Rechts", "", true, 7.0, "Kokos", 10.0, 9)
	b.neue("Fensterbank", "Testsorte 2", true, 5.0, "Erde", 9.0, 34)
	for q in [["Erste", 41.0, 110], ["Zweite", 28.0, 95]]:
		var f := b.neue(q[0], "", false, 11.0, "Erde", 9.0, q[2] + 20)
		f.ende = hh - 20; f.wie = "ernte"; f.bluete = hh - 85
		b.trage_ein(f, "trocken", q[1])
	tb.geaendert.emit()
	if will("tagebuch"):
		g.zeige("tagebuch"); tb.liste(); await _bild("01_tagebuch")
		tb.zeige(1); await _bild("02_pflanze")
	if will("hilfe"):
		g.zeige("diagnose"); g.seiten.diagnose.fuer(p1); await _bild("03_diagnose")
		g.seiten.diagnose.d.antworte("haengt_schwer", true); g.seiten.diagnose._weiter(); await _bild("04_frage")
		for i in 14:
			var q: GrowDiagnose = g.seiten.diagnose.d
			if q.sicher() or q.naechste_frage() == "": break
			q.antworte(q.naechste_frage(), false)
		g.seiten.diagnose._weiter(); await _bild("05_befund")
		g.seiten.diagnose.plan("staunaesse"); await _bild("06_plan")
		g.zeige("reife"); g.seiten.reife.fuer(p1); await _bild("07_reife")
		g.zeige("rat"); await _bild("08_rat")
		g.seiten.rat._frage("umstellen"); await _bild("09_rat2")
	if will("wissen"):
		g.zeige("nachschlag"); await _bild("10_wissen")
		g.seiten.nachschlag._suche("spinmilben"); await _bild("11_wissen2")
		for x in [["Beldia vom Markt", "Marokko", "Platte", "Hellblond", 5], ["Khardala", "Marokko", "Platte", "Goldbraun", 4], ["Drittes", "Marokko", "Brocken", "Rotbraun", 3], ["Mein erstes Ei", "Eigener Anbau", "Ei", "Dunkelbraun", 6], ["Static", "USA", "Loses Sift", "Hellblond", 5]]: g.seiten.harzbuch.harz.neues({"name": x[0], "land": x[1], "form": x[2], "farbe": x[3], "sterne": x[4], "erhalten": hh - 40, "her": {"sorte": "Testsorte", "pflanze": "Erste", "methode": "Trockensieb", "ein": 30.0, "raus": 3.6} if x[1] == "Eigener Anbau" else {}})
		g.zeige("harzbuch"); g.seiten.harzbuch.liste(); await _bild("12_harz")
		g.seiten.harzbuch.zeige(4); await _bild("13_stueck")
		g.seiten.harzbuch.formular({}); await _bild("14_harzform")
		g.seiten.harzbuch._seite = "arten"; g.seiten.harzbuch.liste(); await _bild("15_arten")
		g.seiten.harzbuch.art("beldia"); await _bild("16_art")
	if will("rechner"):
		g.zeige("rechner"); await _bild("17_rechner")
	if will("zelt"):
		g.zeige("pflanze")
		var p: ProgPflanze = g.seiten.pflanze
		seed(3)
		p.laufe(0)
		p.neue_pflanze("white_widow"); p.laufe(0)
		for h in 24 * 78: p.sim.stunde()
		p.p().bekomme_plage("spinnmilben", 0.12)
		for h in 24 * 4: p.sim.stunde()
		var i := 18
		for r in ProgPflanze.REITER:
			p.zeige(r[0]); await _bild("%d_zelt_%s" % [i, r[0]])
			i += 1
	if will("chemie"):
		var p: ProgPflanze = g.seiten.pflanze
		g.zeige("pflanze")
		p.neue_pflanze("white_widow", {}, 4711); p.laufe(0)
		for h in 24 * 70: p.sim.stunde()
		g.zeige("chemie"); await _bild("50_chemie")
		g.rollen.zelt.scroll_vertical = 900; await _bild("51_chemie2")
		g.rollen.zelt.scroll_vertical = 1900; await _bild("52_chemie3")
		g.rollen.zelt.scroll_vertical = 0
		var c: ProgChemie = g.seiten.chemie
		for x in [["bau", "chlorophyll_a"], ["duft", "limonen"], ["harz", "cbn"]]:
			c._gruppe = x[0]; c._stoff = x[1]; c._zeige(); await _bild("53_" + x[1])
		g.rollen.zelt.scroll_vertical = 3200; await _bild("54_chemie4")
		g.rollen.zelt.scroll_vertical = 4600; await _bild("55_chemie5")
	if will("formen"):
		g.zeige("pflanze")
		var p: ProgPflanze = g.seiten.pflanze
		p._zelt = {"art": "zelt", "b": 0.6, "t": 0.6, "h": 1.6}; p._topf = 20.0; p._form = "netz"; p._netz_hoch = 22.0
		p.neue_pflanze("white_widow", {}, 4711); p.laufe(0)
		p.zeige("steuern")
		for h in 24 * 22: p.sim.stunde()
		p._tu(func(): return p.p().toppe(), "Spitze abgeschnitten.")
		for h in 24 * 15: p.sim.stunde()
		await _bild("40_netz")
		p._nur_holz = true; p._malen = 0.0; p.zeige("steuern"); await _bild("41_netz_holz")
		for h in 24 * 45: p.sim.stunde()
		p._nur_holz = false; p._malen = 0.0; p.zeige("steuern"); await _bild("42_netz_bluete")
		p._form = "lst"; p._zelt = {"art": "zelt", "b": 0.6, "t": 0.6, "h": 1.6}; p._topf = 11.0
		p.neue_pflanze("white_widow", {}, 4711); p.laufe(0)
		for h in 24 * 34: p.sim.stunde()
		p.zeige("steuern"); await _bild("43_lst")
		for h in 24 * 40: p.sim.stunde()
		p.zeige("zustand"); await _bild("44_lst_bluete")
		var be: ProgBericht = g.seiten.bericht
		g.zeige("bericht")
		be._thema = "scrog"; be.uebersicht(); await _bild("45_themen")
		be._neuer()
		while be.bericht == null or be.bericht.ende.is_empty(): await get_tree().process_frame
		await _warte(6); await _bild("46_scrog_bericht")
	if will("anbau"):
		g.zeige("pflanze")
		var p: ProgPflanze = g.seiten.pflanze
		p._zelt = {"art": "zelt", "b": 1.2, "t": 1.2, "h": 2.0}; p._anzahl = 4; p._topf = 11.0
		p.neue_pflanze("white_widow", {}, 4711); p.laufe(0)
		for h in 24 * 44: p.sim.stunde()
		for i in 4: p.sim.zeichne(false)
		p.zeige("zustand"); await _bild("60_anbau")
		p.waehle(2); p._zeig_an("nah"); await _bild("61_nah")
		p.zeige("duft"); await _bild("61_erbgut")
		p.zeige("zustand"); p._zeig_an("oben"); await _bild("62_oben")
		g.zeige("chemie"); await _bild("62_chemie")
		g.zeige("pflanze"); p._zeig_an("zelt"); p.zeige("steuern"); await _bild("63_steuern")
		for i in 3:
			g.rollen.zelt.scroll_vertical = 900 * (i + 1); await _bild("64_steuern%d" % i)
		g.rollen.zelt.scroll_vertical = 0
		p._zelt = {"art": "raum", "b": 3.0, "t": 2.0, "h": 2.4}; p._anzahl = 6; p._topf = 25.0
		p.neue_pflanze("super_lemon_haze", {}, 99); p.laufe(0)
		for h in 24 * 60: p.sim.stunde()
		for i in 6: p.sim.zeichne(false)
		p.zeige("zustand"); await _bild("65_raum")
		p._zelt = {"art": "zelt", "b": 1.0, "t": 1.0, "h": 2.0}; p._anzahl = 3; p._topf = 11.0
		p.neue_pflanze("white_widow", {}, 5); p.laufe(0)
		while p.sim.reife() < 1.0: p.sim.stunde()
		for i in 3: p.sim.zeichne(false)
		p.zeige("zustand"); await _bild("66_reif")
		p.sim.schneide(); p.lauf_fertig.emit(p.sim.spur); p.zeige("anteil"); await _bild("67_ernte")
		g.zeige("auswertung"); await _bild("68_auswertung")
	if will("auswertung"):
		g.zeige("auswertung"); await _bild("24_auswertung_leer")
		g.zeige("pflanze")
		var p: ProgPflanze = g.seiten.pflanze
		p.neue_pflanze("white_widow", {}, 4711); p.laufe(0)
		for h in 24 * 25: p.sim.stunde()
		p._tu(func(): return p.p().toppe(), "Spitze abgeschnitten.")
		while p.p().bluete < 1.0: p.sim.stunde()
		p.sim.schneide(); p.lauf_fertig.emit(p.sim.spur)
		p._springe(48.0); p.zeige("verlauf"); await _bild("25_zelt_rueckblick")
		g.zeige("auswertung"); await _bild("26_auswertung")
		g.rollen.zelt.scroll_vertical = 860; await _bild("27_auswertung2")
		g.rollen.zelt.scroll_vertical = 1700; await _bild("28_auswertung3")
		g.zeige("pflanze"); p._stelle_ein("auto_klima", false); p._stelle_ein("licht", 350.0)
		while p.p() and p.p().bluete < 1.0: p.sim.stunde()
		p.sim.schneide(); p.lauf_fertig.emit(p.sim.spur)
		g.seiten.auswertung._fest = 60.0
		g.zeige("auswertung"); g.seiten.auswertung.oeffne(p.sim.spur, g.seiten.auswertung.liste[1]); await _bild("29_vergleich")
		g.rollen.zelt.scroll_vertical = 900; g.seiten.auswertung._stelle(60.0); await _bild("29_vergleich2")
	if will("labor"):
		g.zeige("bericht"); await _bild("30_berichte")
		var be: ProgBericht = g.seiten.bericht
		for x in [[30.0, "lampe"], [42.0, "lampe"], [12.0, "draussen"]]: be.grows.dazu({"gramm": x[0], "wo": x[1], "pflanzen": 3, "m2": 1.0, "watt": 200, "tage": 100, "probleme": ["zuviel_wasser"], "stufe": 0, "lehre": "Weniger gießen."})
		be.uebersicht(); await _bild("31_berichte2")
		be.formular({}); await _bild("32_formular")
		be.starte(1052)
		while be.bericht == null or be.bericht.ende.is_empty(): await get_tree().process_frame
		await _warte(6); await _bild("33_bericht")
		be.uebersicht()
		g.zeige("versuch"); await _bild("34_versuch")
		g.seiten.versuch.zahl = 1; await g.seiten.versuch._los(); await _warte(3); await _bild("35_versuch2")
		g.zeige("zucht"); g.seiten.zucht._kreuze(); await _bild("36_zucht")
	get_tree().quit()
func _warte(n: int) -> void: for i in n: await get_tree().process_frame
func _bild(n: String) -> void:
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/b/pc/%s.png" % n)
