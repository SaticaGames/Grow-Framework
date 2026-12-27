extends Node
# Vergleicht die Schädlinge mit gemessenen Zahlen.
var schlecht := 0
func pr(name: String, gut: bool, mehr := "") -> void:
	if not gut: schlecht += 1
	print("%s %s  %s" % ["OK    " if gut else "FEHLER", name, mehr])
func lebe(id: String, tage: int, temp: float, helfer := {}, rf := 60.0, start := 20.0) -> Array:
	var bf := {id: {"zahl": sqrt(start / GrowPlage.platz(id, 0.5, 11.0)), "eier": 0.0, "resistenz": 0.0}}
	var l := []
	for t in tage:
		for h in 24: GrowPlage.schritt(bf, helfer, 1.0 / 24.0, temp, rf, 1.0, 0.5, 11.0, 0.9)
		l.append(GrowPlage.zaehle(id, bf[id]).alle if bf.has(id) else 0.0)
	return l
func _ready() -> void:
	seed(3)
	print("-- Wachstumsraten je Tag (r)")
	for id in GrowPlage.ARTEN:
		var z := ""
		for t: float in [15.0, 20.0, 25.0, 28.0, 30.0, 35.0]: z += "  %d°: %.3f" % [t, GrowPlage.tempo(id, t, 60.0)]
		print("   %-14s%s  Entwicklung 25°: %.1f Tage" % [id, z, GrowPlage.entwicklung(id, 25.0)])
	pr("Spinnmilbe braucht bei 20 Grad 16,6 Tage", absf(GrowPlage.entwicklung("spinnmilben", 20.0) - 16.6) < 0.1)
	pr("Spinnmilbe braucht bei 30 Grad 7,3 Tage", absf(GrowPlage.entwicklung("spinnmilben", 30.0) - 7.3) < 0.1)
	# Li u.a. 2015, Bradysia odoriphaga: r 0,117 bei 20, 0,137 bei 25 Grad. B. impatiens (JSTAGE 2019): 0,103 und 0,111.
	for x: Array in [[20.0, 0.09, 0.125], [25.0, 0.10, 0.145]]:
		var r := GrowPlage.tempo("trauermuecken", x[0], 60.0)
		pr("Trauermücke r bei %d Grad im gemessenen Bereich" % x[0], r > x[1] and r < x[2], "%.3f" % r)
	pr("Trauermücke: Ei bis Mücke bei 25 Grad 21 bis 27 Tage", GrowPlage.entwicklung("trauermuecken", 25.0) > 20.9 and GrowPlage.entwicklung("trauermuecken", 25.0) < 26.7)
	pr("Hanfblattlaus am schnellsten bei 25, bricht bei 28 ein", GrowPlage.tempo("blattlaeuse", 25.0, 60.0) > GrowPlage.tempo("blattlaeuse", 20.0, 60.0) and GrowPlage.tempo("blattlaeuse", 28.0, 60.0) < GrowPlage.tempo("blattlaeuse", 25.0, 60.0) * 0.5)
	print("-- Verlauf")
	var a := lebe("spinnmilben", 40, 26.0)
	print("   20 Milben, 26 Grad: ", a.filter(func(_x): return true).map(func(x): return int(x)))
	pr("Unbehandelt wird es viel", a[25] > 1000.0 and a[39] < 21000.0)
	var h := {}; GrowPlage.setze_nuetzling(h, "persimilis", 1.0)
	var b := lebe("spinnmilben", 40, 25.0, h, 70.0, 200.0)
	print("   200 Milben und 20 Phytoseiulus: ", b.map(func(x): return int(x)), h)
	pr("Früh ausgesetzt räumt Phytoseiulus auf", b[30] < 20.0)
	var h2 := {}; GrowPlage.setze_nuetzling(h2, "persimilis", 0.25)
	var c := lebe("spinnmilben", 40, 30.0, h2, 40.0, 4000.0)
	print("   4000 Milben, 5 Räuber, heiß und trocken: ", c.map(func(x): return int(x)))
	pr("Zu spät, zu wenig, zu trocken: klappt nicht", c[20] > 4000.0)
	# Einmal spritzen reicht nicht, weil die Eier bleiben.
	var bf := {"spinnmilben": {"zahl": 0.2, "eier": 0.2, "resistenz": 0.0}}
	for i in 24: GrowPlage.schritt(bf, {}, 1.0 / 24.0, 26.0, 55.0)
	var vor: float = GrowPlage.zaehle("spinnmilben", bf.spinnmilben).alle
	GrowPlage.behandle(bf, {}, "kaliseife")
	var direkt: float = GrowPlage.zaehle("spinnmilben", bf.spinnmilben).alle
	for i in 24 * 7: GrowPlage.schritt(bf, {}, 1.0 / 24.0, 26.0, 55.0)
	var nach: float = GrowPlage.zaehle("spinnmilben", bf.spinnmilben).alle
	pr("Einmal spritzen: nach einer Woche wieder da", direkt < vor * 0.4 and nach > vor * 0.8, "%d, gleich danach %d, nach 7 Tagen %d" % [vor, direkt, nach])
	# Alte Spielstände ohne Stadien
	var alt := {"spinnmilben": {"zahl": 0.3, "eier": 0.1, "resistenz": 0.0}}
	GrowPlage.schritt(alt, {}, 0.01, 22.0, 55.0)
	pr("Alter Spielstand bleibt gleich", absf(alt.spinnmilben.zahl - 0.3) < 0.01, "%.3f" % alt.spinnmilben.zahl)
	var js: Dictionary = JSON.parse_string(JSON.stringify(alt))
	GrowPlage.schritt(js, {}, 0.01, 22.0, 55.0)
	pr("Übersteht Speichern als JSON", absf(js.spinnmilben.zahl - alt.spinnmilben.zahl) < 0.01)
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
