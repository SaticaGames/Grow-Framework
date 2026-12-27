class_name ProgVersuch
extends ProgBlick
# Zwei Gruppen gegeneinander, mit derselben Genetik in beiden. Das Ergebnis kommt mit Streuung
# und Prüfung, ob der Unterschied Zufall sein könnte.

# Was man vergleichen kann: Name, von, bis, Schritt, Vorgabe A und B, Anzeige
const FRAGEN := {
	"licht": ["Licht in der Blüte", 100.0, 1800.0, 50.0, 500.0, 900.0, "%d µmol"],
	"temp": ["Temperatur", 15.0, 36.0, 1.0, 25.0, 31.0, "%d Grad"],
	"ec": ["Dünger", 0.2, 10.0, 0.2, 1.8, 6.0, "EC %.1f"],
	"topf": ["Topfgröße", 2.0, 40.0, 1.0, 5.0, 15.0, "%d Liter"],
	"wachstum": ["Tage Wachstum vor der Blüte", 14.0, 60.0, 1.0, 21.0, 42.0, "%d Tage"],
	"milben": ["Spinnmilben am Tag 40", 0.0, 500.0, 10.0, 0.0, 50.0, "%d Tiere"],
	"entlauben": ["Entlauben in Blütewoche 3", 0.0, 80.0, 10.0, 0.0, 40.0, "%d %% weg"]}
const ZIELE := [["g", "Ertrag", "g"], ["hi", "Blütenanteil", "%"], ["thc", "THC", "%"], ["terp", "Terpene", "%"], ["laub", "Blatt am Ende", "g"]]
var was := "licht"
var a := 500.0
var b := 900.0
var zahl := 4
var _k: VBoxContainer
var _erg: Container
var _laeuft := false
var _knopf: Button

func baue() -> void:
	add_child(kopf("Versuch"))
	add_child(text("Vergleiche zwei Bedingungen. Beide Gruppen bekommen dieselben Samen.", LEISE))
	var t := zwei(self, 0.46)
	var f := kasten(t[0], "Was willst du wissen?")
	var w := []
	for id in FRAGEN: w.append([id, FRAGEN[id][0]])
	auswahl(f, w, was, func(x):
		was = x
		a = FRAGEN[x][4]
		b = FRAGEN[x][5]
		_regler(), 2)
	_k = kasten(t[0], "Die beiden Gruppen")
	_regler()
	var z := kasten(t[0], "Pflanzen je Gruppe")
	auswahl(z, [[4, "4"], [8, "8"], [16, "16"]], zahl, func(x): zahl = x)
	_knopf = knopf(z, "Versuch starten", _los, "handeln")
	_erg = t[1]
	_hinweis()

# Am PC steht das Ergebnis rechts. Vor dem ersten Versuch sagt der Platz, was dort kommt.
func _hinweis() -> void: if breit: kasten(_erg, "Ergebnis").add_child(text("Hier stehen nach dem Versuch Ertrag, Blütenanteil, THC, Terpene und Blatt beider Gruppen, mit Streuung.", LEISE))

func _regler() -> void:
	leer(_k)
	_k.add_child(text("Die beiden Gruppen", PAPIER, 28))
	var q: Array = FRAGEN[was]
	regler(_k, "Gruppe A", q[1], q[2], q[3], a, func(x): return String(q[6]) % x, func(x): a = x)
	regler(_k, "Gruppe B", q[1], q[2], q[3], b, func(x): return String(q[6]) % x, func(x): b = x)

func _los() -> void:
	if _laeuft: return
	_laeuft = true
	leer(_erg)
	var fort := text("", GELB)
	_erg.add_child(fort)
	var roh := {"a": [], "b": []}
	var frage := was
	var werte := {"a": a, "b": b}
	for i in zahl:
		for g in ["a", "b"]:
			fort.text = "Pflanze %d von %d wächst ..." % [i * 2 + (2 if g == "b" else 1), zahl * 2]
			roh[g].append(await _eine(frage, werte[g], 500 + i * 37))
	_laeuft = false
	if is_instance_valid(_erg): _zeig(frage, werte, roh)

# Eine Pflanze von vorn bis hinten. Gibt zwischendurch das Bild frei, damit nichts einfriert.
func _eine(frage: String, wert: float, saat: int) -> Dictionary:
	var war: float = GrowZeit.minute
	var s := ProgSim.new()
	s.visible = false
	add_child(s)
	s.auto_klima = false
	s.starte(load("res://addons/grow_framework/sorten/white_widow.tres"), "erde", wert if frage == "topf" else 11.0, saat)
	var veg := wert if frage == "wachstum" else 28.0
	var erledigt := false
	var minute := GrowZeit.minute
	seed(saat)
	for h in 130 * 24:
		var t := s.tag
		s.licht = 250.0 if t < 10.0 else (500.0 if t < veg else (wert if frage == "licht" else 850.0))
		s.lichtstunden = 18.0 if t < veg else 12.0
		s.temp = wert if frage == "temp" else 25.0
		s.feuchte = 65.0 if t < veg else 52.0
		s.ec = 0.4 if t < 10.0 else (wert if frage == "ec" else 1.8)
		if frage == "milben" and not erledigt and t >= 40.0:
			erledigt = true
			if wert > 0.0: s.pflanze.bekomme_plage("spinnmilben", sqrt(wert / GrowPlage.platz("spinnmilben", s.pflanze.laubflaeche(), 11.0)))
		if frage == "entlauben" and not erledigt and t >= veg + 21.0:
			erledigt = true
			if wert > 0.0: s.pflanze.entlaube(wert / 100.0)
		# Die Uhr gehört auch der Pflanze auf der ersten Seite. Deshalb nur geliehen.
		GrowZeit.minute = minute
		GrowPflanze.bonus["schimmel"] = 0.0
		s.stunde()
		minute = GrowZeit.minute
		if s.pflanze.bluete >= 1.0 or not s.pflanze.lebt(): break
		if h % 96 == 0:
			GrowZeit.minute = war
			await get_tree().process_frame
			war = GrowZeit.minute
	var p := s.pflanze
	var m := p.massen()
	var d := {"g": p.ertrag() if p.lebt() else 0.0, "hi": float(m.ernteanteil) * 100.0, "thc": p.thc_jetzt() if p.lebt() else 0.0, "terp": GrowTerpene.summe(p.terpene()) / 10.0, "laub": m.blatt, "lebt": p.lebt()}
	GrowZeit.minute = war
	s.queue_free()
	return d

func _zeig(frage: String, w: Dictionary, roh: Dictionary) -> void:
	leer(_erg)
	var q: Array = FRAGEN[frage]
	var k := kasten(_erg, "%s: %s gegen %s" % [q[0], String(q[6]) % w.a, String(q[6]) % w.b])
	var tot := [roh.a.filter(func(x): return not x.lebt).size(), roh.b.filter(func(x): return not x.lebt).size()]
	if tot[0] + tot[1] > 0: k.add_child(text("Eingegangen: %d in A, %d in B." % tot, ROT))
	for z in ZIELE:
		var x: Array = roh.a.map(func(r): return r[z[0]])
		var y: Array = roh.b.map(func(r): return r[z[0]])
		var ma := GrowLabor.mittel(x)
		var mb := GrowLabor.mittel(y)
		k.add_child(text("%s in %s" % [z[1], z[2]], LEISE))
		var hoch := maxf(maxf(ma, mb), 0.01)
		for v in [["A", ma, x, BLAU], ["B", mb, y, GELB]]:
			var h := stil.reihe(8)
			k.add_child(h)
			var n := stil.text(v[0], v[3], 0, false, false)
			h.add_child(n)
			h.add_child(stil.balken(v[1] / hoch, v[3], FELD2, 22))
			h.add_child(stil.text("%s ± %s" % [GrowStil.komma(v[1]), GrowStil.komma(GrowLabor.streuung(v[2]))], PAPIER, 0, false, false))
		if ma > 0.01:
			var t := GrowLabor.vergleich(x, y, true)
			var pz := float(t.get("p", 1.0))
			var pr := (mb / ma - 1.0) * 100.0
			k.add_child(text("B: %s%d %%. %s" % ["+" if pr >= 0.0 else "−", absi(roundi(pr)), "Praktisch gleich." if absf(pr) < 1.5 else ("Der Unterschied ist deutlich." if pz < 0.05 else "Das kann Zufall sein.")], PAPIER if pz < 0.05 and absf(pr) >= 1.5 else LEISE))
	k.add_child(text("Das ist ein Ergebnis aus dem Rechenmodell, kein echter Versuch. Es zeigt, was nach heutigem Wissen zu erwarten ist, und kann falsch liegen.", LEISE))
