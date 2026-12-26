extends "res://test/jagd.gd"
# Spielzeit gegen Kalenderzeit: gleiche Pflanze, gleiche Ernte, nur schneller.
func durchgang(mass: float, saat: int, sub: String) -> Dictionary:
	GrowPflanze.zeitmassstab = mass
	var r7 := 7.0 / mass
	seed(saat)
	var r := kammer(800.0); var p := neu(r, sub, 11.0, 700 + saat)
	var tage := 0; var kannen := 0; var liter := 0.0; var laub := 0.0; var tief := 1.0
	while p.bluete < 1.0 and p.lebt() and tage < 200:
		if tage >= int(round(28.0 / r7)): r.lichtstunden = 12.0
		if tage == int(round(21.0 / r7)): p.toppe()
		for h in 24:
			klima(r, 26.0, 57.0); z().springe(60.0)
			# Einmal am Morgen nachsehen, wie ein Spieler
			if h == 8 and p.boden.feuchte() < 0.62:
				var l: float = maxf(0.0, 1.15 - p.boden.feuchte()) * p.boden.nutzbar()
				p.giesse(115.0 - p.wasser, 6.3, 0.2 if sub == "living_soil" else (1.8 if p.bluete > 0 else 1.4)); kannen += 1; liter += l
			tief = minf(tief, p.boden.feuchte())
		laub = maxf(laub, p.bau.lai())
		tage += 1
	var e := p.ernte(); var g := e.trocken_gramm() if e else 0.0; var tr := 0
	if e:
		while not e.ist_trocken() and tr < 24 * 30: e.schritt(60.0, 55.0, 18.0); tr += 1
	r.free()
	return {"tage": tage, "g": g, "kannen": kannen, "liter": liter, "lai": laub, "trocken": tr / 24.0, "gute": e.qualitaet if e else 0.0, "tief": tief}
func _ready() -> void:
	GrowPflanze.bonus = {"schimmel": 0.0, "plage": 0.0}
	for sub in ["erde", "living_soil"]:
		var s := {1.0: 0.0, 7.0: 0.0}
		for mass in [7.0, 2.0, 1.0]:
			var m := {}
			for i in 4:
				var d := durchgang(mass, i + 1, sub)
				for k in d: m[k] = float(m.get(k, 0.0)) + float(d[k]) / 4.0
			s[mass] = m.g
			print("%-11s Maßstab %.0f: %5.1f Tage bis Ernte, %3.0f g, %2.0f Kannen mit %.0f L, LAI %.1f, trocken nach %.1f Tagen, Güte %.2f, trockenster Punkt %.2f" % [sub, mass, m.tage, m.g, m.kannen, m.liter, m.lai, m.trocken, m.gute, m.tief])
		pr("Gleiche Ernte in Spielzeit, " + sub, absf(s[1.0] / s[7.0] - 1.0) < 0.2, "%.0f gegen %.0f g" % [s[1.0], s[7.0]])
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
