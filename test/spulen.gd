extends Node
# Zurückspulen: Ein gesicherter Tag muss genau so weiterlaufen wie beim ersten Mal.
var schlecht := 0
func pr(name: String, gut: bool, mehr := "") -> void:
	if not gut: schlecht += 1
	print("%s %s  %s" % ["OK    " if gut else "FEHLER", name, mehr])
func _werte(s: ProgSim) -> Array:
	var p := s.pflanze
	var m := p.massen()
	return [s.hoehe(), m.blatt, m.bluete, m.stamm, m.wurzel, p.wasser, p.ph, p.ec_wirkt(), p.gesund, p.thc_jetzt(), GrowTerpene.summe(p.terpene()), p.plage, p.schimmel, s.raum.temp, s.raum.feuchte, s.liter_ges, s.tag]
func _gleich(a: Array, b: Array) -> int:
	for i in a.size(): if absf(a[i] - b[i]) > 1e-9 * maxf(1.0, absf(a[i])): return i
	return -1
func _lauf(substrat: String, plagen: bool) -> ProgSim:
	var s := ProgSim.new()
	s.fest = true
	s.sichern = true
	s.plagen_kommen = plagen
	add_child(s)
	s.starte(load("res://addons/grow_framework/sorten/white_widow.tres"), substrat, 11.0, 4711)
	return s
func _ready() -> void:
	for fall in [["erde", false], ["coco", false], ["hydro", false], ["erde", true]]:
		var s := _lauf(fall[0], fall[1])
		var n: String = "%s%s" % [fall[0], " mit Plagen" if fall[1] else ""]
		var soll := {}
		for h in 24 * 70 + 7:
			if h == 24 * 25: s.pflanze.toppe()
			s.stunde()
			if h in [24 * 30 + 5, 24 * 50 + 5, 24 * 70 + 6]: soll[h] = _werte(s)
		var t0 := Time.get_ticks_usec()
		s.gehe_zu(28.0)
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		pr("%s: zurück auf Tag 28" % n, absf(s.tag - 28.0) < 0.01 and s.im_rueckblick(), "%.1f ms" % ms)
		s.gehe_zu(99.0)
		pr("%s: wieder nach heute" % n, _gleich(_werte(s), soll[24 * 70 + 6]) < 0 and not s.im_rueckblick())
		s.gehe_zu(28.0)
		var alt := s.ab_hier_neu()
		for h in range(24 * 28, 24 * 70 + 7):
			s.stunde()
			if soll.has(h):
				var i := _gleich(_werte(s), soll[h])
				pr("%s: gleicher Weg bis Tag %d" % [n, h / 24], i < 0, "" if i < 0 else "Wert %d: %s statt %s" % [i, _werte(s)[i], soll[h][i]])
		pr("%s: alter Verlauf bleibt" % n, alt.tage() == 71 and s.spur.tage() == 71 and alt.gleich_bis(s.spur) == 70, "%d und %d, gleich bis %d" % [alt.tage(), s.spur.tage(), alt.gleich_bis(s.spur)])
		s.free()
	# Anders weitermachen
	var s := _lauf("erde", false)
	for h in 24 * 60: s.stunde()
	s.gehe_zu(30.0)
	var alt := s.ab_hier_neu()
	s.auto_klima = false
	s.licht = 200.0
	for h in 24 * 30: s.stunde()
	pr("Weniger Licht ab Tag 30", s.spur.gleich_bis(alt) in [29, 30] and s.spur.letzter("bluete") < alt.letzter("bluete"), "gleich bis %d, Blüte %.1f gegen %.1f" % [s.spur.gleich_bis(alt), s.spur.letzter("bluete"), alt.letzter("bluete")])
	for x in s.spur.gegen(alt): print("   ", x[0])
	# Nach der Ernte zurück
	s.auto_klima = true
	while s.pflanze.bluete < 1.0 and s.tag < 160.0: s.stunde()
	var tag := s.tag
	s.schneide()
	for h in 48: s.stunde()
	pr("Geerntet", s.ernte != null and s.spur.ende.wie == "ernte", str(s.spur.ende))
	s.gehe_zu(50.0)
	pr("Zurück vor die Ernte", s.ernte == null and is_instance_valid(s.pflanze) and absf(s.tag - 50.0) < 0.01)
	await get_tree().process_frame
	pr("Nur eine Pflanze im Zelt", s.raum.pflanzen().size() == 1)
	s.gehe_zu(tag)
	pr("Wieder zur Ernte", s.ernte != null and not s.im_rueckblick())
	s.gehe_zu(50.0)
	s.ab_hier_neu()
	for h in 24 * 5: s.stunde()
	pr("Von dort weiter", s.spur.tage() == 56 or s.spur.tage() == 55, "%d Tage" % s.spur.tage())
	# Auswertung
	for x in s.spur.urteil(): print("   ", x[0])
	var d := GrowSpur.aus(JSON.parse_string(JSON.stringify(s.spur.speichern())))
	pr("Speichern und laden", d.tage() == s.spur.tage() and absf(d.letzter("blatt") - s.spur.letzter("blatt")) < 0.01 and d.urteil().size() == s.spur.urteil().size(), "%d kB" % (JSON.stringify(s.spur.speichern()).length() / 1024))
	print("   ", s.spur.tabelle().split("\n")[0])
	print("   ", s.spur.tabelle().split("\n")[40])
	print("==== %d Fehler ====" % schlecht)
	get_tree().quit(1 if schlecht > 0 else 0)
