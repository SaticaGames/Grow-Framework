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
		pr("Aussehen " + id, ProgAussehen.jetzt == id and g.seiten.size() == 11 and g._pflanzen.get_child_count() == 2 and ProgBlick.GRUND == Color(ProgAussehen.STILE[id].GRUND))
		pr("Pflanze im Zelt bleibt", z.sim.pflanze.get_instance_id() == alt[0] and z.sim.tag >= alt[1] and z.sim.is_inside_tree(), "Tag %.1f" % z.sim.tag)
		for x in g.seiten: g.zeige(x); await _warte(2)
		for i in 24: z.sim.stunde()
	print("==== %d Fehler ====" % schlecht)
	get_tree().quit(1 if schlecht > 0 else 0)
