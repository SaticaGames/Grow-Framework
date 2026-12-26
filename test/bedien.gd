extends Node
# Prüft die Bedienung: Tut jeder Knopf, was draufsteht, und passt alles auf den Bildschirm?
var fehler := 0
func ok(was: String, gut: bool, mehr := "") -> void:
	if not gut: fehler += 1
	print("  %s %s%s" % ["ok   " if gut else "FEHLT", was, "  (" + mehr + ")" if mehr != "" else ""])

func knopf(wo: Node, t: String) -> Button:
	for b in wo.find_children("*", "Button", true, false): if t in b.text and b.is_visible_in_tree(): return b
	return null

func _ready() -> void:
	seed(3)
	get_window().size = Vector2i(1600, 900)
	var z = get_node("/root/GrowZeit"); z.laeuft = false; z.minute = 600.0
	var sorte: GrowSorte = load("res://addons/grow_framework/sorten/white_widow.tres")
	var r := GrowRaum.new(); r.name = "Bluete"; r.lampe = load("res://addons/grow_framework/lampen/led_720.tres")
	if "titel" in r: r.set("titel", "Blüte")
	r.groesse = Vector3(6, 3, 5); r.lampen_zahl = 6; r.lampen_abstand = 75.0; r.lichtstunden = 12.0; r.lichtleck = 0.2
	add_child(r)
	for i in 6:
		var t := GrowTisch.new(); t.sorte = sorte; t.zahl = 60; t.muster_zahl = 3; r.add_child(t)
		for p in t.muster: p.alter = 44.0; p.wuchs = 0.8; p.bluete = 0.6; p.wasser = 30.0; p.triebe = 4
	var plan := GrowPlan.new(); add_child(plan); plan.raeume = [r]; plan.buch = GrowBuch.new()
	for x in [["Joost", GrowPerson.Art.GELERNT], ["Fatima", GrowPerson.Art.HILFSKRAFT], ["Kevin", GrowPerson.Art.LEIHARBEITER]]:
		var pe := GrowPerson.neu(x[0], x[1]); pe.werkzeug = GrowSeuche.werkzeug(); plan.leute.append(pe)

	print("== Arbeitsplan")
	for art in ["giessen", "duengen", "scouten", "entlauben", "toppen", "ernten", "behandeln", "raus", "testen", "tank", "tankwechsel", "dicht", "feuchte", "hitze", "raeumen", "stecklinge"]:
		ok("jemand kann „%s“" % art, plan.leute.any(func(p): return art in p.kann))
	plan.pruefe()
	ok("Aufgabe nennt den Raum richtig", plan.offene().any(func(a): return a.name_ziel().begins_with("Blüte, Tisch")), plan.offene()[-1].name_ziel())
	plan.buch.schreib(1, "tag", "", "", "Tag 1 beginnt")
	ok("Tagesbericht zählt den Tagesbeginn nicht als Arbeit", not "eine Arbeit erledigt" in plan.buch.tagesbericht(1), plan.buch.tagesbericht(1))
	plan.verteile_alles()
	var last := {}
	for a in plan.offene(): if a.wer: last[a.wer.name] = float(last.get(a.wer.name, 0.0)) + a.minuten
	ok("niemand bekommt mehr als acht Stunden", last.values().all(func(m): return m <= 480.0), str(last))

	var tot: GrowTisch = r.get_children().filter(func(x): return x is GrowTisch)[5]
	for p in tot.muster: p.gesund = 0.0
	plan.aufgaben.clear(); plan.pruefe()
	var weg = plan.offene().filter(func(a): return a.ziel == tot)
	ok("ein toter Tisch wird abgeräumt", weg.size() == 1 and weg[0].art == "leeren")
	if weg.size() == 1: plan.selbst(weg[0], 99.0)
	ok("danach ist er frei", tot.muster.is_empty())
	print("== Bedienpult")
	var c := CanvasLayer.new(); add_child(c)
	var mitte := CenterContainer.new(); mitte.set_anchors_preset(Control.PRESET_FULL_RECT); c.add_child(mitte)
	var pult := GrowPult.neu(r, Callable(), 18); pult.plan = plan; pult.buch = plan.buch; mitte.add_child(pult)
	for t in ["uhr", "lampe", "abluft", "ventilator", "entfeuchter", "wasser", "tuer", "pflanzen", "gesundheit", "arbeit"]:
		pult.zeige(t)
		for i in 3: await get_tree().process_frame
		ok("„%s“ passt auf 1600 mal 900" % t, pult.size.y <= 900.0 and pult.size.x <= 1600.0, "%d x %d" % [pult.size.x, pult.size.y])
	pult.zeige("pflanzen")
	for i in 3: await get_tree().process_frame
	var b := knopf(pult, "Gießen")
	ok("es gibt einen Gießknopf", b != null)
	if b: b.pressed.emit()
	var ti: GrowTisch = r.get_children().filter(func(x): return x is GrowTisch)[0]
	ok("Gießen erreicht jede Pflanze am Tisch", ti.muster.all(func(p): return p.wasser > 95.0), str(ti.muster.map(func(p): return int(p.wasser))))
	for p in ti.muster: p.bluete = 1.05
	pult.zeige("pflanzen")
	for i in 3: await get_tree().process_frame
	b = knopf(pult, "Ernten")
	var vorher: int = plan.aufgaben.size()
	if b: b.pressed.emit()
	ok("Ernten legt eine Aufgabe an", plan.aufgaben.size() > vorher and plan.offene().any(func(a): return a.art == "ernten"))
	print("\n%s" % ("Alles in Ordnung." if fehler == 0 else "%d Punkte gehen nicht." % fehler))
	get_tree().quit(0 if fehler == 0 else 1)
