extends Node
# Sucht für jedes Thema Nummern, bei denen der Fehler sichtbar etwas kostet. Aufruf: -- von bis Thema ...
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	for id in a.slice(2):
		for i in range(int(a[0]), int(a[1])):
			var p := GrowBericht.thema(id, i)
			var b := GrowBericht.rechne(self, p)
			if id in GrowBericht.TECHNIK:
				var q := GrowBericht.rechne(self, b.gegenprobe())
				print("TECHNIK %s %d  %.1f g, %d cm, umgestellt Tag %d, %s nach %d Tagen  |  frei %.1f g, %d cm  |  %s  %s" % [id, i, b.ende.gramm, b.ende.hoehe, b.ende.umgestellt, b.ende.wie, b.ende.tage, q.ende.gramm, q.ende.hoehe, p.sorte.name, b.wochen.map(func(w): return w.was)])
				continue
			var ohne: float = GrowBericht.rechne(self, GrowBericht.ohne(p, id)).ende.gramm
			var an := b.wochen.any(func(w): return String(w.was) == "an:" + id)
			var aus := b.wochen.any(func(w): return String(w.was) == "aus:" + id)
			print("THEMA %s %d %.1f %.1f %s %d %d %s %d %d %s" % [id, i, b.ende.gramm, ohne, b.ende.wie, b.ende.tage, b.ende.hoehe, b.hauptfehler().get("id", "-"), int(an), int(aus), p.sorte.name.replace(" ", "_")])
	get_tree().quit()
