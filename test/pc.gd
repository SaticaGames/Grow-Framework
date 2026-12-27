extends Node
# Bedienung am PC ohne Bildschirm: Umschalten der Anordnung, Seitenleiste, Tasten, Spalten.
var schlecht := 0
var g: GrowProgramm
func pr(name: String, gut: bool, mehr := "") -> void:
	if not gut: schlecht += 1
	print("%s %s  %s" % ["OK    " if gut else "FEHLER", name, mehr])
func _warte(n := 4) -> void: for i in n: await get_tree().process_frame
func _groesse(x: int, y: int) -> void:
	get_window().size = Vector2i(x, y)
	g._richte()
	await _warte()
func _taste(k: Key, strg := false) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.ctrl_pressed = strg
	e.pressed = true
	get_viewport().push_input(e)
	await _warte(2)
func _wisch(von: Vector2, weg: Vector2, schritt: float) -> void:
	var n := maxi(1, int(weg.length() / schritt))
	for i in n + 2:
		var e: InputEventMouse
		if i == 0 or i == n + 1:
			e = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = i == 0
			e.button_mask = MOUSE_BUTTON_MASK_LEFT if i == 0 else 0
		else:
			e = InputEventMouseMotion.new()
			e.relative = weg / n
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
		e.position = von + weg * minf(1.0, float(i) / n)
		e.global_position = e.position
		get_viewport().push_input(e, true)
		await _warte(1)
	await _warte(3)
func _ready() -> void:
	g = load("res://programm.tscn").instantiate()
	add_child(g)
	g._bereit = false
	await _warte()
	for x in [[405, 720, false], [1600, 900, true], [1100, 700, true], [800, 700, false], [1920, 1080, true], [3440, 1440, true], [900, 1400, false]]:
		await _groesse(x[0], x[1])
		pr("%d x %d" % [x[0], x[1]], ProgBlick.breit == x[2] and g._links.visible == x[2] and g._unten.visible != x[2], "Einheiten %s" % get_window().content_scale_size)
	await _groesse(1600, 900)
	pr("Schrift nie zu klein", 900.0 / get_window().content_scale_size.y >= ProgAussehen.PC_KLEINSTE)
	# Jede Seite steht in der Leiste und keine ragt rechts hinaus.
	var tb: ProgTagebuch = g.seiten.tagebuch
	tb.buch.pflanzen.clear()
	var p := tb.buch.neue("Eins", "", false, 11.0, "Erde", 9.0, 40)
	tb.buch.neue("Zwei", "", true, 7.0, "Kokos", 9.0, 20)
	tb.geaendert.emit()
	pr("Alle Seiten in der Leiste", g.eintraege.size() == g.seiten.size(), "%d" % g.eintraege.size())
	pr("Pflanzen in der Leiste", g._pflanzen.get_child_count() == 2)
	for groesse in [Vector2i(1600, 900), Vector2i(1100, 700), Vector2i(3440, 1440), Vector2i(405, 720)]:
		await _groesse(groesse.x, groesse.y)
		for id in g.seiten:
			g.zeige(id)
			await _warte(6)
			var b: float = g.rollen[g.jetzt].size.x
			var ende := 0.0
			var wer := ""
			for c in g.seiten[id].find_children("*", "Control", true, false):
				if not c.is_visible_in_tree(): continue
				var e: float = c.get_global_rect().end.x - g.rollen[g.jetzt].global_position.x
				if e > ende:
					ende = e
					wer = "%s %s" % [c.get_class(), c.get("text") if c.get("text") else ""]
			pr("%s bei %d" % [id, groesse.x], g._teil == id and ende <= b + 1.0, "" if ende <= b + 1.0 else "%.0f von %.0f %s" % [ende, b, wer])
	await _groesse(1600, 900)
	# Eine Pflanze öffnen, mit Esc zurück
	g._pflanzen.get_child(0).pressed.emit()
	await _warte()
	pr("Pflanze aus der Leiste", tb._offen == int(p.id) and g._teil == "tagebuch")
	await _taste(KEY_ESCAPE)
	pr("Esc schließt die Pflanze", tb._offen < 0)
	await _taste(KEY_F, true)
	pr("Strg+F springt in die Suche", g._teil == "nachschlag" and g.seiten.nachschlag._feld.has_focus())
	g.seiten.nachschlag._feld.text = "milben"
	g.seiten.nachschlag._suche("milben")
	await _warte()
	var zahl: int = g.seiten.nachschlag._liste.get_child_count()
	await _taste(KEY_ESCAPE)
	pr("Esc leert die Suche", g.seiten.nachschlag._feld.text == "" and zahl > 0)
	# Mitten in der Diagnose das Fenster umstellen
	g.zeige("diagnose")
	g.seiten.diagnose.d.antworte(GrowDiagnose.ZEICHEN.keys()[0], true)
	g.seiten.diagnose._weiter()
	await _warte()
	pr("Diagnose läuft", g.seiten.diagnose.d.gefragt() == 1)
	await _taste(KEY_ESCAPE)
	pr("Esc beginnt die Diagnose neu", g.seiten.diagnose.d.gefragt() == 0)
	for i in 3:
		await _groesse(405, 720)
		await _groesse(1600, 900)
	pr("Mehrmals umgestellt", ProgBlick.breit and g._links.visible)
	# Zeit im Zelt: laufen, spulen, eingreifen, auswerten
	g.zeige("pflanze")
	var zt: ProgPflanze = g.seiten.pflanze
	zt.neue_pflanze("white_widow", {}, 4711)
	zt.laufe(0)
	for i in 24 * 40: zt.sim.stunde()
	zt.taste(KEY_LEFT)
	pr("Pfeil links: ein Tag zurück", zt.sim.im_rueckblick() and absf(zt.sim.tag - 39.0) < 0.01, "Tag %.2f" % zt.sim.tag)
	zt.tempo = 12.0
	zt.laufe(-1)
	for i in 40: zt._bewege(0.1)
	pr("Rückwärts bis zum Anfang", zt.richtung == 0 and zt.sim.tag < 0.01, "Tag %.2f" % zt.sim.tag)
	zt.laufe(1)
	for i in 34: zt._bewege(0.1)
	pr("Vorwärts bis heute, dann wächst sie weiter", not zt.sim.im_rueckblick() and zt.sim.tag > 39.9 and zt.richtung == 1, "Tag %.2f" % zt.sim.tag)
	zt.laufe(0)
	zt._zeige_zeit()
	zt._leiste.value = 20
	await _warte()
	pr("Zeitleiste gezogen", absf(zt.sim.tag - 20.0) < 0.01 and zt._neu_ab.visible, "Tag %.2f" % zt.sim.tag)
	zt._tu(func(): return zt.p().toppe(), "Spitze abgeschnitten.")
	var aw: ProgAuswertung = g.seiten.auswertung
	pr("Eingriff in der Vergangenheit", not zt.sim.im_rueckblick() and aw.liste.size() == 1 and aw.liste[0].tage() >= 40 and zt.sim.spur.tage() == 21, "%d und %d Tage" % [aw.liste[0].tage(), zt.sim.spur.tage()])
	zt._vorspulen()
	for i in 4000:
		if zt.richtung == 0: break
		zt._process(0.016)
	pr("Vorspulen bis reif", zt.p() != null and zt.p().bluete >= 1.0, "Tag %.1f" % zt.sim.tag)
	zt.sim.schneide()
	zt.lauf_fertig.emit(zt.sim.spur)
	for groesse in [Vector2i(1600, 900), Vector2i(1100, 700), Vector2i(405, 720)]:
		await _groesse(groesse.x, groesse.y)
		g.zeige("auswertung")
		aw.oeffne(zt.sim.spur, aw.liste[1])
		await _warte(8)
		var b: float = g.rollen.zelt.size.x
		var ende := 0.0
		for c in aw.find_children("*", "Control", true, false): if c.is_visible_in_tree(): ende = maxf(ende, c.get_global_rect().end.x - g.rollen.zelt.global_position.x)
		pr("Auswertung bei %d" % groesse.x, aw._bilder.size() == 13 and ende <= b + 1.0, "%d Diagramme, %.0f von %.0f" % [aw._bilder.size(), ende, b])
		aw._bilder[0][0].gewaehlt.emit(30.0)
		aw._bilder[0][0].zeigt.emit(-1.0)
		pr("Zeiger in allen Diagrammen", aw._bilder.all(func(x): return x[0].zeiger == 30.0))
	await _groesse(1600, 900)
	aw.ins_zelt.emit(aw.liste[1], 33.0)
	await _warte()
	pr("Alter Verlauf im Zelt", g._teil == "pflanze" and absf(zt.sim.tag - 33.0) < 0.01 and zt.sim.letzter_tag() > 39.9 and zt.p() != null, "Tag %.1f von %.1f" % [zt.sim.tag, zt.sim.letzter_tag()])
	zt.laufe(1)
	for i in 30: zt._process(0.1)
	pr("Und wächst weiter", zt.sim.tag > 41.0 and zt.p().lebt(), "Tag %.1f" % zt.sim.tag)
	zt.laufe(0)
	var js = JSON.parse_string(JSON.stringify(g._alles()))
	var neu := ProgAuswertung.new()
	neu.laden(js.laeufe)
	pr("Grows überstehen Speichern", neu.liste.size() == aw.liste.size() and neu.liste[0].urteil() == aw.liste[0].urteil(), "%d Grows, %d kB" % [neu.liste.size(), JSON.stringify(js.laeufe).length() / 1024])
	neu.free()
	# Einen Bericht von Balduin auswerten und seine Pflanze ins Zelt holen
	var be: ProgBericht = g.seiten.bericht
	g.zeige("bericht")
	be._malt = false
	await be.starte(1704)
	pr("Bericht schreibt mit", be._spur != null and not be._spur.ende.is_empty() and be._spur.ereignisse.size() > 0, "%s, %s, %d Ereignisse" % [be._spur.name, be._spur.ende, be._spur.ereignisse.size()])
	be.auswerten.emit(be._spur, null)
	await _warte()
	pr("Bericht in der Auswertung", g._teil == "auswertung" and aw._a == be._spur)
	for x in aw._a.urteil(): print("     ", x[0])
	var mitte := float(int(be._spur.tage() / 2))
	aw.ins_zelt.emit(be._spur, mitte)
	await _warte()
	pr("Balduins Pflanze im Zelt", absf(zt.sim.tag - mitte) < 0.01 and zt.p() != null and zt.sim.sorte.name == be._spur.sorte, "%s, Tag %.0f" % [zt.sim.sorte.name, zt.sim.tag])
	zt._greife_ein()
	zt.sim.auto_klima = true
	for i in 24 * 10: zt.sim.stunde()
	be._thema = "hitze"
	g.zeige("bericht")
	be._neuer()
	while be._spur == null or be._spur.bericht.get("thema", "") != "hitze" or be._spur.ende.is_empty(): await _warte(5)
	pr("Bericht zum Thema Hitze", be.bericht.hauptfehler().id == "hitze" and be._spur.gramm() > 1.0, "%s, %.0f g" % [be._spur.name, be._spur.gramm()])
	var art := []
	be.reel.connect(func(x): art.append(x))
	g._filmt = true          # ohne Bildschirm keinen Film anfangen
	for b2 in be.find_children("*", "Button", true, false): if b2.text == "Reel machen" and b2.is_visible_in_tree(): b2.pressed.emit()
	g._filmt = false
	pr("Knopf Reel machen", art.size() == 1 and art[0].plan.fehler[0].id == "hitze" and art[0].name == "SATICA")
	pr("Und lässt sich retten", zt.p().lebt() and zt.sim.spur != be._spur and zt.sim.spur.tage() >= int(mitte) + 10, "%s" % zt.sim.spur.name)
	var zahl_laeufe := aw.liste.size()
	# Formen: Knöpfe für LST und Netz
	zt._form = "frei"
	g.zeige("pflanze")
	zt.neue_pflanze("white_widow", {}, 4711); zt.laufe(0)
	for i in 24 * 22: zt.sim.stunde()
	zt.zeige("steuern")
	await _warte(4)
	var klick := func(t: String):
		for b3 in zt.find_children("*", "Button", true, false): if b3.text == t and b3.is_visible_in_tree(): b3.pressed.emit(); return true
		return false
	var vor: float = zt.p().bau.hoehe
	pr("Knopf Scrog-Netz spannt", klick.call("Scrog-Netz") and zt.p().form() == "netz")
	await _warte(4)
	for i in 24 * 6: zt.sim.stunde()
	pr("und die Pflanze wird flach", zt.p().bau.hoehe < vor + 0.05 and zt.p().bau.gebogen, "%.2f -> %.2f m, Netz %.2f" % [vor, zt.p().bau.hoehe, zt.p().netz_voll()])
	pr("Nur die Triebe zeigen", klick.call("Nur die Triebe") and zt._nur_holz)
	klick.call("Ganze Pflanze")
	pr("Knopf Frei nimmt das Netz ab", klick.call("Frei") and zt.p().form() == "frei" and zt.p().bau.netz_h < 0.0)
	# Chemie: Seite steht, und nach dem Zurückspulen stimmt das Buch auch
	g.zeige("chemie")
	await _warte(4)
	var fo: Array = g.seiten.chemie.find_children("*", "ProgFormel", true, false)
	for gr in ProgChemie.GRUPPEN:
		for st in ProgChemie.MITGLIED[gr[0]]: g.seiten.chemie._gruppe = gr[0]; g.seiten.chemie._stoff = st; g.seiten.chemie._zeige(); await _warte(1)
	for el in GrowChemie.ELEMENTE: g.seiten.chemie._element = el; g.seiten.chemie._zeige()
	pr("Chemie zeigt alle Moleküle und Elemente", fo.size() > 8 and zt.sim.chemie.stimmt(), "%d Gleichungen" % fo.size())
	var stand: String = GrowChemie.text(zt.sim.chemie.zaehle("C", "blatt"))
	var ende2: float = zt.sim.tag
	zt.sim.gehe_zu(12.0)
	var frueh: String = GrowChemie.text(zt.sim.chemie.zaehle("C", "blatt"))
	zt.sim.gehe_zu(ende2)
	pr("Chemie macht beim Spulen mit", frueh != stand and GrowChemie.text(zt.sim.chemie.zaehle("C", "blatt")) == stand and zt.sim.chemie.stimmt(), "%s Atome C im Blatt" % stand)
	# Mehrere Pflanzen im Zelt
	zt._zelt = {"art": "zelt", "b": 1.2, "t": 1.2, "h": 2.0}; zt._anzahl = 3; zt._form = "frei"; zt._topf = 11.0
	zt.neue_pflanze("white_widow", {}, 4711); zt.laufe(0)
	for i in 24 * 15: zt.sim.stunde()
	zt._malen = 0.0; zt._process(0.1)
	pr("Drei Pflanzen, Zelt steht", zt.sim.zahl == 3 and zt.kammer.zelt != null and zt.kammer.ansicht == "zelt" and zt._pfeile[1].visible)
	zt._pfeile[1].pressed.emit()
	pr("Pfeil holt die nächste", zt.sim.wahl == 1)
	zt._sicht.nah.pressed.emit(); zt._malen = 0.0; zt._process(0.1)
	pr("Nah zeigt nur sie", zt.kammer.ansicht == "nah" and zt.sim.stellen.filter(func(x): return x.pflanze.visible).size() == 1 and zt.p().visible)
	zt._sicht.oben.pressed.emit(); zt._malen = 0.0; zt._process(0.1)
	var orte: Array = zt.sim.plaetze.map(func(x): return x.ort)
	var wo: Vector2 = zt.kammer.kamera.unproject_position(zt.kammer._teller.global_transform * Vector3(orte[2].x, 0.1, orte[2].y)) / Vector2(zt.kammer.size)
	pr("Antippen von oben trifft die dritte", zt.kammer.triff(wo, orte, 0.4) == 2, str(wo))
	zt._alle = false
	zt._tu(func(): return zt.p().toppe(), "Spitze abgeschnitten.", "Geht nicht")
	var getoppt := []
	zt.sim.jede(func(): getoppt.append(zt.p().bau.t_spitze[0] == 0))
	pr("Nur die gewählte wird getoppt", getoppt == [false, true, false], str(getoppt))
	zt._alle = true
	zt._tu(func(): return zt.p().toppe(), "Spitze abgeschnitten.", "Geht nicht")
	getoppt.clear()
	zt.sim.jede(func(): getoppt.append(zt.p().bau.t_spitze[0] == 0))
	pr("Alle auf einmal", getoppt == [true, true, true], str(getoppt))
	zt._zelt = {"art": "zelt", "b": 0.6, "t": 0.6, "h": 1.6}; zt._anzahl = 9; zt._topf = 25.0
	zt.neue_pflanze("white_widow", {}, 4711); zt.laufe(0)
	pr("Mehr Töpfe als Platz geht nicht", zt.sim.zahl == 1, "%d Pflanzen" % zt.sim.zahl)
	zt._anzahl = 1; zt._topf = 11.0; zt._sicht.zelt.pressed.emit()
	zahl_laeufe = aw.liste.size()
	# Aussehen wechseln: gleiche Daten, gleiche Pflanze, alle Seiten noch da
	var z: ProgPflanze = g.seiten.pflanze
	for i in 24 * 20: z.sim.stunde()
	var alt := [z.sim.pflanze.get_instance_id(), z.sim.tag]
	for id in ["tag", "geraet", "nacht"]:
		g.zeige("tagebuch")
		tb = g.seiten.tagebuch
		tb.stil_gewaehlt.emit(id)
		await _warte(8)
		z = g.seiten.pflanze
		pr("Aussehen " + id, ProgAussehen.jetzt == id and g.seiten.size() == 13 and g._pflanzen.get_child_count() == 2 and ProgBlick.GRUND == Color(ProgAussehen.STILE[id].GRUND))
		pr("Pflanze im Zelt bleibt", z.sim.pflanze.get_instance_id() == alt[0] and z.sim.tag >= alt[1] and z.sim.is_inside_tree(), "Tag %.1f" % z.sim.tag)
		for x in g.seiten: g.zeige(x); await _warte(2)
		for i in 24: z.sim.stunde()
	pr("Auswertung nach dem Wechsel", g.seiten.auswertung.liste.size() == zahl_laeufe and g.seiten.auswertung.zelt == g.seiten.pflanze.sim)
	# Handy: Wischen, das auf einem Knopf anfängt, rollt nur. Ein kurzes Tippen drückt ihn.
	await _groesse(405, 720)
	g.zeige("pflanze")
	z = g.seiten.pflanze
	z.zeige("zustand")
	g.rollen.zelt.scroll_vertical = 0
	await _warte(6)
	for schritt in [4.0, 40.0]:
		z.zeige("zustand")
		g.rollen.zelt.scroll_vertical = 0
		g._schwung = 0.0
		await _warte(4)
		await _wisch(z._reiter.steuern.get_global_rect().get_center(), Vector2(0, -160), schritt)
		pr("Wischen drückt keinen Knopf (%d)" % schritt, z._jetzt == "zustand" and g.rollen.zelt.scroll_vertical > 60, "%s, %d gerollt" % [z._jetzt, g.rollen.zelt.scroll_vertical])
	g.rollen.zelt.scroll_vertical = 0
	g._schwung = 0.0
	await _warte(4)
	await _wisch(z._reiter.steuern.get_global_rect().get_center(), Vector2(0, -6), 3.0)
	pr("Tippen drückt den Knopf", z._jetzt == "steuern", z._jetzt)
	print("==== %d Fehler ====" % schlecht)
	get_tree().quit(1 if schlecht > 0 else 0)
