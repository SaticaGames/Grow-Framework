extends Node
var ziel: Control
func _ready() -> void:
	seed(5)
	get_window().size = Vector2i(1640, 1000)
	var Z = get_node("/root/GrowZeit"); Z.laeuft = false; Z.minute = 14.0 * 60.0
	var m: GrowSorte = load("res://addons/grow_framework/sorten/white_widow.tres")
	# Ein Raum mit Tisch, Befall und Krankheit, damit die Reiter etwas zu zeigen haben.
	var r := GrowRaum.new()
	r.name = "Bluete 1"; r.titel = "Blüte 1"
	r.lampe = load("res://addons/grow_framework/lampen/led_720.tres")
	r.groesse = Vector3(6, 3.2, 4); r.lampen_zahl = 8; r.lampen_abstand = 70.0
	r.lichtstunden = 12.0; r.abluft = 2; r.ventilator = 1; r.entfeuchter = 1
	r.tank = GrowTank.new(); r.tank.liter = 60.0; r.leimtafeln = true
	add_child(r)
	var ti := GrowTisch.new(); ti.sorte = m; ti.zahl = 120; ti.muster_zahl = 4
	r.add_child(ti)
	for p in ti.muster:
		p.alter = 46.0; p.wuchs = 0.8; p.bluete = 0.95; p.wasser = 38.0; p.triebe = 4
		p.bekomme_plage("spinnmilben", 0.22); p.entdeckt["spinnmilben"] = true
		p.befall["spinnmilben"]["eier"] = 0.12
		p.bekomme_plage("trauermuecken", 0.05)
		p.setze_nuetzlinge("raubmilben", 0.8)
	ti.muster[0].bekomme_seuche("hlvd", 0.5); ti.muster[0].infekt["hlvd"]["bekannt"] = true
	ti.muster[1].bekomme_seuche("mehltau", 0.2)
	var einzel := GrowPflanze.new(); einzel.sorte = m; einzel.realismus = 1; einzel.sichtbar = false
	einzel.feminisiert = true; einzel.saat = 99; r.add_child(einzel)
	einzel.alter = 50.0; einzel.wuchs = 0.9; einzel.bluete = 1.05; einzel.wasser = 62.0
	einzel.salz = 0.7
	for i in 20: r._schritt(30); ti._schritt(30)

	# Plan mit Leuten
	var plan := GrowPlan.new(); add_child(plan)
	plan.raeume = [r]
	plan.buch = GrowBuch.new()
	for x in [["Joost", GrowPerson.Art.GELERNT], ["Fatima", GrowPerson.Art.HILFSKRAFT], ["Kevin", GrowPerson.Art.LEIHARBEITER]]:
		var pe := GrowPerson.neu(x[0], x[1]); pe.werkzeug = GrowSeuche.werkzeug(); plan.leute.append(pe)
	plan.leute[2].werkzeug.benutze_an(ti.muster[0].infekt)
	plan.pruefe(); plan.verteile_alles()
	plan.buch.schreib(plan.tag() - 1, "giessen", "Bluete 1", "Kevin", "Gießen – daneben gegangen: zu viel gegossen, die Töpfe stehen im Wasser", {"patzer": true})
	plan.buch.schreib(plan.tag() - 1, "scouten", "Bluete 1", "Joost", "Durchgegangen, Spinnmilben gefunden", {})
	plan.buch.charge_neu("WW-14", m, "Bluete 1", 120, plan.tag() - 46)

	var c := CanvasLayer.new(); add_child(c)
	var mitte := CenterContainer.new(); mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(mitte)

	var pult := GrowPult.neu(r)
	pult.plan = plan; pult.buch = plan.buch

	await get_tree().process_frame
	for reiter in ["pflanzen", "gesundheit", "arbeit", "lampe", "abluft", "wasser"]:
		await _zeig(mitte, pult, "pult_" + reiter, func(): pult.zeige(reiter))
	var brett := GrowBrett.neu(plan)
	await _zeig(mitte, brett, "brett", func(): pass)
	var et := GrowEtikett.new(); et.ziel = ti
	await _zeig(mitte, et, "etikett", func(): et.tasten([["E", "Lupe"]]))
	var lupe := GrowLupe.neu(ti.muster[0])
	for ans in ["knospe", "blatt", "erde"]:
		await _zeig(mitte, lupe, "lupe_" + ans, func():
			lupe.ansicht = ans
			lupe._auf())
	for h in ["growshop", "grosshandel", "nuetzlinge", "labor"]:
		var laden := GrowLaden.neu(h, 2400.0, plan.tag())
		laden.bestand = {"lupe": 1}
		await _zeig(mitte, laden, "laden_" + h, func(): laden.zeige("licht" if h != "nuetzlinge" else "schutz"))
	var laden2 := GrowLaden.neu("online", 2400.0, 12)
	laden2.korb = {"bar480": 1, "beutel5": 2, "lupe": 1}
	await _zeig(mitte, laden2, "laden_korb", func(): laden2.zeige("hasch"))
	print("fertig")
	get_tree().quit()

func _zeig(wo: Control, ui: Control, name: String, tu: Callable) -> void:
	for c in wo.get_children(): if c != ui: wo.remove_child(c)
	if ui.get_parent() == null: wo.add_child(ui)
	tu.call()
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var bild := get_viewport().get_texture().get_image()
	bild.save_png("/tmp/ui/%s.png" % name)
