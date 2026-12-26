extends Node
func _ready() -> void:
	seed(99)
	var L := GrowLabor.new(); add_child(L)
	var m: GrowSorte = load("res://addons/grow_framework/sorten/white_widow.tres")
	var t0 := Time.get_ticks_msec()

	print("\n### Versuch 1: Bringt mehr Licht wirklich mehr?")
	var a := L.versuch({"sorte": m, "tage": 100, "wiederholungen": 10, "gruppen": {
		"600 µmol": {"raum": {"dimmer": 0.55}},
		"1000 µmol": {"raum": {"dimmer": 1.0}}}})
	print(GrowLabor.bericht(a))

	print("\n### Versuch 2: Was kostet das Hop Latent Viroid?")
	var b := L.versuch({"sorte": m, "tage": 100, "wiederholungen": 10, "gruppen": {
		"Gesund": {},
		"HLVd ab Tag 1": {"start": func(p): p.bekomme_seuche("hlvd", 0.08)}}})
	print(GrowLabor.bericht(b))

	print("\n### Versuch 3: Woran liegt es gerade?")
	print(GrowLabor.bericht(L.grenzen(m, 100.0, 6)))

	print("\n### Versuch 4: Acht Generationen auf Harz auslesen")
	print(GrowLabor.bericht(L.zucht(m, "harz", 8, 40, "kreuz")))
	print("\n### Dasselbe, aber immer selbst bestäubt")
	print(GrowLabor.bericht(L.zucht(m, "harz", 8, 40, "selbst")))
	print("\n### Zwei getrennte Linien, am Ende gekreuzt")
	print(GrowLabor.bericht(L.zucht(m, "harz", 8, 40, "linie")))
	print("\nRechenzeit gesamt: %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	get_tree().quit()
