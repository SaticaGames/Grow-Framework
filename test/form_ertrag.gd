extends Node
# Was bringt das Formen? Gleiche Körner, gleiches Licht, gleiche Tage, nur die Hand ist anders.
func _ready() -> void:
	var arg := OS.get_cmdline_user_args()
	var veg := float(arg[0]) if arg.size() > 0 else 40.0
	for fl in [0.25, 0.6, 1.0]:
		for was in ["nichts", "toppen", "lst", "dauer", "scrog"]:
			var g := 0.0; var h := 0.0; var gl := 0.0; var wi := 0.0; var tr := 0.0; var kn := 0; var v := 0.0; var t0 := Time.get_ticks_msec(); var tage := 0.0
			for s in 3:
				var sim := ProgSim.new(); sim.flaeche = fl; add_child(sim); sim.fest = true
				sim.starte(load("res://addons/grow_framework/sorten/white_widow.tres"), "erde", 11.0 if fl < 0.5 else 25.0, 40 + s)
				sim.auto_klima = false; sim.temp = 25.0; sim.ph = 6.3
				while sim.tag < 200.0 and sim.pflanze.bluete < 1.0:
					var p := sim.pflanze; var b := p.bluete
					if sim._stunde % 24 == 0:
						sim.licht = 250.0 if p.alter < 10.0 else (500.0 if b <= 0.0 else 850.0)
						sim.ec = 0.4 if p.alter < 10.0 else (1.5 if b <= 0.0 else 1.9)
						sim.feuchte = 65.0 if b <= 0.0 else 52.0
						sim.lichtstunden = 18.0 if sim.tag < veg else 12.0
						var tag := roundi(sim.tag)
						if tag == 22 and was in ["toppen", "scrog"]: p.toppe()
						if tag == 24 and was == "lst": p.binde_runter()
						if tag == 24 and was == "dauer": p.lst()
						if tag == 22 and was == "scrog": p.spanne_netz(0.22, 0.08)
						if is_equal_approx(sim.tag, veg + 14.0) or tag == int(veg) + 14: if was == "scrog" and v < s + 1: v += p.netz_voll()
					sim.stunde()
				var a := sim.pflanze.bau
				g += sim.pflanze.ertrag() / 3; h += a.hoehe / 3; gl += a.gleichmass() / 3; wi += a.wirkstoff() / 3; tr += a.triebe_lebend() / 3.0; kn += a.knoten_zahl() / 3; tage += sim.tag / 3
				sim.free()
			print("%.2f m² %-7s %5.0f g  %4.0f g/m²  Höhe %.2f  Gleichmaß %.2f  Wirkstoff %.3f  Triebe %2.0f  Knoten %d  Tage %.0f  Netz %.2f  %d ms" % [fl, was, g, g / fl, h, gl, wi, tr, kn, tage, v / 3, (Time.get_ticks_msec() - t0) / 3])
	get_tree().quit()
