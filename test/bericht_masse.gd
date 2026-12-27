extends Node
# Rechnet viele Berichte und schreibt eine Tabelle. -- von bis datei
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var f := FileAccess.open(a[2], FileAccess.WRITE)
	for i in range(int(a[0]), int(a[1])):
		var b := GrowBericht.rechne(self, GrowBericht.wuerfle(i))
		var e := b.ende
		f.store_line(JSON.stringify({"i": i, "stufe": b.plan.stufe, "auto": b.plan.auto, "sub": b.plan.substrat, "topf": b.plan.topf, "ppfd": b.plan.ppfd, "fl": b.plan.flaeche, "n": b.plan.pflanzen, "watt": b.plan.watt, "g": e.gramm, "tage": e.tage, "bluete": e.bluete, "wie": e.wie, "sch": e.schimmel, "gw": e.g_watt, "h": e.hoehe, "fehler": b.ende.fehler.map(func(x): return x.id), "haupt": b.hauptfehler().get("id", "")}))
		f.flush()
	get_tree().quit()
