extends Node
# Geht jede Gleichung auf? Geht über einen ganzen Grow kein Atom verloren? Passt es zum Modell?
var schlecht := 0
func pr(was: String, ok: bool, dazu := "") -> void:
	if not ok: schlecht += 1
	print(("OK     " if ok else "FEHLER ") + was + ("  " + dazu if dazu else ""))
func _ready() -> void:
	var C := GrowChemie
	pr("Molmassen aus Atomen", absf(C.molmasse("h2o") - 18.015) < 0.001 and absf(C.molmasse("glucose") - 180.156) < 0.001 and absf(C.molmasse("thc") - 314.469) < 0.002 and absf(C.molmasse("thca") - 358.478) < 0.002, "THC %.3f, THCA %.3f g/mol, Verhältnis %.3f" % [C.molmasse("thc"), C.molmasse("thca"), C.molmasse("thc") / C.molmasse("thca")])
	var kaputt := []
	for id in C.REAKTION: if not C.pruefe(C.REAKTION[id]).is_empty(): kaputt.append([id, C.pruefe(C.REAKTION[id])])
	pr("Alle %d festen Reaktionen gehen auf, Atome und Ladung" % C.REAKTION.size(), kaputt.is_empty(), str(kaputt))
	kaputt = []
	for st in ["zellulose", "hemi", "coniferyl", "eiweiss", "rna", "linolensaeure", "phaeophytin", "aepfelsaeure", "olivetolsaeure", "cbga", "gpp"] + C.DUFT:
		for re in [C.bilde(st), C.verbrenne(st)]: if not C.pruefe(re).is_empty(): kaputt.append([st, C.pruefe(re)])
		print("   ", C.gleichung(C.bilde(st)))
	print("   ", C.gleichung(C.verbrenne("eiweiss")))
	pr("Alle gebauten Reaktionen gehen auf", kaputt.is_empty(), str(kaputt))
	for id in GrowMolekuele.BAU:
		var d := {}
		var a: Array = GrowMolekuele.BAU[id].a
		for i in range(0, a.size(), 4): d[a[i]] = int(d.get(a[i], 0)) + 1
		if d != C.atome(id): pr("Molekül " + id, false, "%s statt %s" % [d, C.atome(id)])
	pr("Gezeichnete Moleküle haben genau die Atome der Formel", true, "%d Moleküle" % GrowMolekuele.BAU.size())
	# Große Zahlen
	var m := C.aus_mol(1.0)
	pr("Ein Mol sind 602.214.076.000.000.000.000.000 Teilchen", C.text(m) == "602.214.076.000.000.000.000.000", C.text(m))
	var z := C.plus(C.plus(C.zahl(3, 999999999999999), C.zahl(0, 1)), C.zahl(5, 7), -1)
	pr("Rechnen mit Übertrag und Minus", C.text(z) == "-1.000.000.000.000.007", C.text(z))
	pr("Teilen ohne Verlust", C.kleiner(C.plus(C.zahl(), C.teile(m, 7), 7), C.plus(m, C.zahl(0, 1))) and not C.kleiner(C.plus(C.zahl(), C.teile(m, 7), 7), C.plus(m, C.zahl(0, 7), -1)))
	# Ein ganzer Grow
	for fall in ["still", "hand"]:
		var s := ProgSim.new()
		add_child(s)
		s.fest = true
		s.flaeche = 0.36
		s.starte(load("res://addons/grow_framework/sorten/white_widow.tres"), "erde", 15.0, 77)
		var ch := C.new()
		var immer := true
		var luecke := 0.0
		var t0 := 0
		var schief := 0.0
		s.stunde()
		ch.beginne(s.pflanze)
		while s.pflanze.lebt() and s.pflanze.bluete < 1.0 and s.tag < 150.0:
			s.stunde()
			if fall == "hand":
				if s._stunde == 24 * 24: s.pflanze.toppe(); s.pflanze.lst()
				if s._stunde == 24 * 50: s.pflanze.entlaube(0.3)
				if s._stunde == 24 * 52: s.pflanze.putze_unten()
			if s._stunde % 24 == 0:
				var u := Time.get_ticks_usec()
				ch.rechne_tag(s.pflanze)
				t0 += Time.get_ticks_usec() - u
				immer = immer and ch.stimmt()
				luecke = maxf(luecke, ch.luecke * C.molmasse("glucose"))
				var a := s.pflanze.bau
				var im_buch := ch.gramm("blatt") + ch.gramm("stamm") + ch.gramm("wurzel") + ch.gramm("bluete") + ch.gramm("speicher") - ch.hat("speicher", "glucose") * C.molmasse("glucose") - ch.hat("speicher", "staerke") * C.molmasse("staerke")
				var soll := a.masse()
				if s.tag > 5.0: schief = maxf(schief, absf(im_buch / soll - 1.0))
				if int(s.tag) % 20 == 0: print("   Tag %d: Buch %.2f g, Modell %.2f g, Vorrat %.2f / %.2f g, Lücke %.4f g, Laub %.2f g, C %.1f %% N %.2f %%" % [s.tag, im_buch, soll, (ch.hat("speicher", "glucose") + ch.hat("speicher", "staerke")) * 180.0 * 0.7, a.reserve, ch.luecke * 180.0, ch.gramm("laub"), C.mol(C.plus(C.plus(ch.zaehle("C", "blatt"), ch.zaehle("C", "stamm")), ch.zaehle("C", "bluete"))) * 12.011 / (ch.gramm("blatt") + ch.gramm("stamm") + ch.gramm("bluete")) * 100.0, C.mol(C.plus(ch.zaehle("N", "blatt"), ch.zaehle("N", "stamm"))) * 14.007 / (ch.gramm("blatt") + ch.gramm("stamm")) * 100.0])
		pr("%s: Kein Atom verloren, an keinem Tag" % fall, immer, "Kohlenstoff in der Pflanze: %s" % C.text(ch.zaehle("C", "bluete")))
		pr("%s: Das Buch wiegt so viel wie das Modell" % fall, schief < 0.03, "größte Abweichung %.2f %%" % (schief * 100.0))
		pr("%s: Der Zucker reicht für alles, was gebaut wurde" % fall, luecke < 0.3, "größte Lücke %.3f g" % luecke)
		print("   ", (t0 / maxf(s.tag, 1.0) / 1000.0), " ms je Tag")
		for x in ch.liste(ch.gesamt).slice(0, 40): print("   %8.2f g  %-28s %s" % [x[2], C.reaktion(x[0]).name, C.gleichung(C.reaktion(x[0]))])
		for o in C.ORTE: print("   %-9s %9.2f g   %s" % [o, ch.gramm(o), ch.konto[o].keys().filter(func(q): return ch.hat(o, q) != 0.0).map(func(q): return "%s %.3f" % [q, ch.hat(o, q) * C.molmasse(q)])])
		if fall == "still":
			s.schneide()
			for h in 24 * 20:
				s.stunde()
				if h % 24 == 0: ch.trockne(s.ernte, 1.0, 18.0); immer = immer and ch.stimmt()
			pr("Beim Trocknen geht auch keins verloren", immer, "THCA %.2f g, THC %.3f g, CBN %.4f g, Wasser %.1f g" % [ch.hat("bluete", "thca") * 358.5, ch.hat("bluete", "thc") * 314.5, ch.hat("bluete", "cbn") * 310.4, ch.hat("bluete", "h2o") * 18.015])
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
