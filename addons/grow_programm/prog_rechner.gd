class_name ProgRechner
extends ProgBlick
# Rechner für den Alltag. Jeder Regler wirkt sofort.

func baue() -> void:
	add_child(kopf("Rechner"))
	_licht(); _luft(); _strom(); _duenger(); _trocken(); _kalender(); _recht()

func _erg(k: VBoxContainer) -> Label:
	var l := stil.text("", GELB, 30)
	k.add_child(l)
	return l

func _licht() -> void:
	var k := kasten(self, "Licht am Tag (DLI)")
	var w := {"p": 600.0, "h": 12.0}
	var e := _erg(k)
	var n := text("", LEISE)
	var tu := func():
		var d := GrowRechner.dli(w.p, w.h)
		e.text = "%s mol je m² und Tag" % GrowStil.komma(d)
		n.text = "In der Eichstudie wären das bei 12 Stunden rund %d g/m². Ertragreiche Sorten schafften in anderen Versuchen das Doppelte bis Dreifache." % roundi(GrowRechner.ertrag_studie(w.p))
	regler(k, "Licht an der Spitze", 50, 1800, 10, w.p, func(x): return "%d µmol" % x, func(x): w.p = x; tu.call())
	regler(k, "Stunden", 8, 24, 0.5, w.h, func(x): return GrowStil.komma(x), func(x): w.h = x; tu.call())
	k.add_child(n)
	tu.call()

func _luft() -> void:
	var k := kasten(self, "Luft (VPD)")
	var w := {"t": 25.0, "f": 58.0}
	var e := _erg(k)
	var n := text("", LEISE)
	var tu := func():
		var v := GrowRechner.vpd(w.t, w.f)
		e.text = "%s kPa" % GrowStil.komma(v, 2)
		var passt := []
		for z in GrowRechner.VPD_ZIEL: if v >= GrowRechner.VPD_ZIEL[z][0] and v <= GrowRechner.VPD_ZIEL[z][1]: passt.append(z)
		var tau := GrowRechner.taupunkt(w.t, w.f)
		n.text = ("Passt für: %s." % ", ".join(passt) if not passt.is_empty() else ("Zu trocken." if v > 1.5 else "Zu feucht.")) + " Unter %s Grad setzt sich Wasser ab, dann droht Schimmel. Blatt 1,6 Grad kühler gerechnet als die Luft." % GrowStil.komma(tau)
	regler(k, "Temperatur", 12, 36, 0.5, w.t, func(x): return "%s Grad" % GrowStil.komma(x), func(x): w.t = x; tu.call())
	regler(k, "Luftfeuchte", 20, 95, 1, w.f, func(x): return "%d %%" % x, func(x): w.f = x; tu.call())
	k.add_child(n)
	tu.call()

func _strom() -> void:
	var k := kasten(self, "Strom")
	var w := {"w": 240.0, "h": 14.0, "t": 100.0, "c": 34.0}
	var e := _erg(k)
	var n := text("", LEISE)
	var tu := func():
		var kwh := GrowRechner.strom(w.w, w.h, w.t)
		e.text = "%s Euro" % GrowStil.komma(kwh * w.c / 100.0, 0)
		n.text = "%s kWh. Abluft und Ventilator kommen dazu, die laufen rund um die Uhr." % GrowStil.tausend(kwh)
	regler(k, "Lampe", 20, 1000, 10, w.w, func(x): return "%d Watt" % x, func(x): w.w = x; tu.call())
	regler(k, "Stunden am Tag", 1, 24, 0.5, w.h, func(x): return GrowStil.komma(x), func(x): w.h = x; tu.call())
	regler(k, "Tage", 1, 200, 1, w.t, func(x): return "%d" % x, func(x): w.t = x; tu.call())
	regler(k, "Strompreis", 10, 60, 1, w.c, func(x): return "%d Cent je kWh" % x, func(x): w.c = x; tu.call())
	k.add_child(n)
	tu.call()

func _duenger() -> void:
	var k := kasten(self, "Dünger mischen")
	var w := {"l": 5.0, "a": 0.5, "z": 1.6, "m": 0.4}
	var e := _erg(k)
	var n := text("", LEISE)
	var tu := func():
		e.text = "%s ml" % GrowStil.komma(GrowRechner.duenger_ml(w.l, w.a, w.z, w.m))
		n.text = "EC %s sind %d ppm auf Geräten mit 500er-Skala, %d mit 700er. Nach dem Mischen immer nachmessen." % [GrowStil.komma(w.z), roundi(GrowRechner.ppm500(w.z)), roundi(GrowRechner.ppm700(w.z))]
	regler(k, "Wasser", 1, 50, 1, w.l, func(x): return "%d Liter" % x, func(x): w.l = x; tu.call())
	regler(k, "EC vom Leitungswasser", 0, 1.2, 0.1, w.a, func(x): return GrowStil.komma(x), func(x): w.a = x; tu.call())
	regler(k, "Ziel", 0.4, 3.5, 0.1, w.z, func(x): return "EC %s" % GrowStil.komma(x), func(x): w.z = x; tu.call())
	regler(k, "1 ml je Liter hebt den EC um", 0.1, 1.5, 0.05, w.m, func(x): return GrowStil.komma(x, 2), func(x): w.m = x; tu.call())
	k.add_child(n)
	tu.call()

func _trocken() -> void:
	var k := kasten(self, "Frisch zu trocken")
	var e := _erg(k)
	var tu := func(x): e.text = "%s g trocken" % GrowStil.komma(GrowRechner.trocken(x), 0)
	regler(k, "Frisch gewogen", 10, 1000, 10, 200, func(x): return "%d g" % x, tu)
	k.add_child(text("Gerechnet mit 77 % Wasser frisch und 11,5 % am Ende.", LEISE))
	tu.call(200.0)

func _kalender() -> void:
	var k := kasten(self, "Anbaukalender")
	var w := {"v": 35, "b": 63, "a": false}
	var l := stil.stapel(6)
	var heute := Time.get_unix_time_from_system()
	var tu := func():
		leer(l)
		for x in GrowRechner.kalender(w.v if not w.a else 25, w.b, w.a):
			var z := Time.get_datetime_dict_from_unix_time(int(heute) + int(x[0]) * 86400)
			l.add_child(text("%d.%d.  %s" % [z.day, z.month, x[1]], GELB))
			l.add_child(text(x[2], LEISE))
	auswahl(k, [[false, "Normale Sorte"], [true, "Autoflower"]], false, func(x): w.a = x; tu.call(), 2)
	regler(k, "Wachstum", 21, 70, 1, w.v, func(x): return "%d Tage" % x, func(x): w.v = int(x); tu.call())
	regler(k, "Blütezeit der Sorte", 42, 100, 1, w.b, func(x): return "%d Tage" % x, func(x): w.b = int(x); tu.call())
	k.add_child(text("Wenn du heute anfängst:"))
	k.add_child(l)
	tu.call()

func _recht() -> void:
	var k := kasten(self, "Was ist erlaubt?")
	var w := {"p": 3, "d": 25.0, "u": 0.0}
	var l := stil.stapel(6)
	var tu := func():
		leer(l)
		for x in GrowRechner.recht(w.p, w.d, w.u): l.add_child(text(x[1], GRUEN if x[0] else ROT))
	regler(k, "Pflanzen", 0, 10, 1, w.p, func(x): return "%d" % x, func(x): w.p = int(x); tu.call())
	regler(k, "Getrocknet zu Hause", 0, 200, 1, w.d, func(x): return "%d g" % x, func(x): w.d = x; tu.call())
	regler(k, "Unterwegs dabei", 0, 60, 1, w.u, func(x): return "%d g" % x, func(x): w.u = x; tu.call())
	k.add_child(l)
	k.add_child(text("Deutschland, Stand Dezember 2026, ab 18. Keine Rechtsberatung. Eine einzige gute Pflanze kann mehr als 50 g bringen.", LEISE))
	tu.call()
