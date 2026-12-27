extends Node
# Sucht Nummern mit einer guten Geschichte für den Film: ein klarer Fehler, der bemerkt wird und
# spürbar kostet. Aufruf: -- von bis
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	for i in range(int(a[0]) if a.size() > 0 else 1000, int(a[1]) if a.size() > 1 else 1060):
		var p := GrowBericht.wuerfle(i)
		if p.fehler.is_empty() or p.fehler.size() > 2 or p.fehler.any(func(f): return int(f.bis) < 0): continue
		var b := GrowBericht.rechne(self, p)
		var an := b.wochen.filter(func(w): return String(w.was).begins_with("an:")).size()
		var aus := b.wochen.filter(func(w): return String(w.was).begins_with("aus:")).size()
		if an == 0 or aus == 0 or b.ende.fehler.size() > 2: continue
		var hf := b.hauptfehler()
		var ohne: float = GrowBericht.rechne(self, GrowBericht.ohne(p, hf.id)).ende.gramm
		if OS.get_cmdline_user_args().has("teuer") and ohne < b.ende.gramm * 1.25 + 3.0: continue
		print("Nr. %d  %-14s %3.0f g statt %3.0f, %d Tage, %d cm, %s, %s, %d Fehler, Stufe %d, Laub bis %.1f m2, am Ende %.1f" % [i, b.hauptfehler().id, b.ende.gramm, ohne, b.ende.tage, b.ende.hoehe, p.sorte.name, b.ende.wie, b.ende.fehler.size(), p.stufe, b.wochen.map(func(w): return w.laub).max(), b.wochen[-1].laub])
	get_tree().quit()
