extends Node
# Prüft, ob Spielstände aus 1.3 noch laden.
func _ready() -> void:
	var m: GrowSorte = load("res://addons/grow_framework/sorten/white_widow.tres")
	var r := GrowRaum.new(); r.lampe = load("res://addons/grow_framework/lampen/led_480.tres"); add_child(r)
	# So sah ein Spielstand aus 1.3 aus: kein Erbgut, kein Befall, Phänotyp als Dictionary.
	var alt := {"sorte": {"pfad": m.resource_path}, "vater": null, "substrat": "coco",
		"alter": 30.0, "wuchs": 0.7, "bluete": 0.6, "wasser": 48.0, "ph": 5.9, "ec": 1.6,
		"gesund": 0.9, "qualitaet": 0.8, "weiblich": true, "geschlecht_bekannt": true,
		"pheno": {"ertrag": 1.2, "harz": 1.4, "thc": 1.1}, "plage": 0.2, "plage_name": "Spinnmilben",
		"mehltau": 0.1, "triebe": 4, "topf_liter": 11.0, "realismus": 1, "saat": 4242, "_phase": "Blüte"}
	var p := GrowPflanze.new(); p.sichtbar = false; r.add_child(p); p.laden(alt)
	var ok := is_equal_approx(p.wuchs, 0.7) and is_equal_approx(float(p.pheno.harz), 1.4) and p.substrat.id == "coco"
	print("Spielstand 1.3 geladen: %s | Erbgut leer: %s | Chemotyp %s | Auto %s | Ertrag %.1f g" % [ok, p.genom.is_empty(), p.chemotyp(), p.auto(), p.ertrag()])
	for i in 48: 
		p.wasser = 60.0
		r._schritt(30); p._schritt(30)
	print("Nach einem Tag weitergerechnet: Blüte %.3f, gesund %.2f, THC jetzt %.1f %%" % [p.bluete, p.gesund, p.thc_jetzt()])
	var neu := p.speichern(); var q := GrowPflanze.new(); q.sichtbar = false; r.add_child(q); q.laden(JSON.parse_string(JSON.stringify(neu)))
	print("Neu gespeichert und geladen: Blüte %.3f, Erbgut da: %s" % [q.bluete, not q.genom.is_empty()])
	var ra := {"temp": 24.0, "feuchte": 55.0, "abstand": 50.0, "dimmer": 1.0, "uhr": null, "lampe": "", "lampen_zahl": 1, "abluft": 2, "ventilator": 1, "entfeuchter": 0, "zu": true, "strom": true, "befeuchter": 0, "co2": false, "netz": false, "tropfer": false, "tank": null, "sonnenstunden": 15.0, "kwh": 3.0, "stunden": 18.0}
	var r2 := GrowRaum.new(); add_child(r2); r2.laden(ra)
	print("Raum aus 1.3 geladen: %.0f °C, %.1f Std. Licht, Lampe %s" % [r2.temp, r2.uhr.stunden(), r2.lampe])
	get_tree().quit()
