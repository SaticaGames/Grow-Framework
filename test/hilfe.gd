extends Node
# Tagebuch, "Wie lange noch?" und "Soll ich ...?", geprüft an echten Fragen aus Foren.
var schlecht := 0
func pr(name: String, gut: bool, mehr := "") -> void:
	if not gut: schlecht += 1
	print("%s %s  %s" % ["OK    " if gut else "FEHLER", name, mehr])
func r(auto: bool, tag: int, wochen: float, koepfe := "", faeden := -1.0) -> Dictionary: return GrowReife.schaetze({"auto": auto, "bluetetag": tag, "wochen": wochen, "koepfe": koepfe, "faeden": faeden})
func _ready() -> void:
	print("-- Wie lange noch?")
	# "Just started week 5 of flowering", Antworten dort: drei bis vier Wochen, vielleicht mehr
	var a := r(false, 29, 8.0)
	pr("Woche 5 der Blüte", a.von <= 28 and a.bis >= 28 and a.stufe == 0, a.satz)
	# "Trichomes milky, hardly any amber", Antworten: jederzeit in der nächsten Woche
	a = r(true, 55, 9.0, "milchig")
	pr("Milchig, kaum Bernstein", a.stufe == 2 and a.bis <= 14, a.satz)
	a = r(false, 70, 8.0)
	pr("Über der Zeit, aber nicht geschaut: keine Freigabe", a.stufe == 1, a.satz)
	a = r(false, 70, 8.0, "klar")
	pr("Klare Köpfe schlagen den Kalender", a.stufe == 0 or a.stufe == 1 and a.von >= 7, a.satz)
	a = r(false, 60, 9.0, "viel"); pr("Viel Bernstein: ernten", a.stufe == 3, a.satz)
	a = r(false, 25, 9.0, "milchig"); pr("Tag 25 und milchig: Warnung", a.warum.size() >= 3, a.warum[-1])
	var schief := 0
	for au in [true, false]: for t in range(0, 131, 5): for w in [6.0, 9.0, 16.0]: for k in ["", "klar", "gemischt", "milchig", "bernstein", "viel"]: for f in [-1.0, 10.0, 60.0, 95.0]:
		var x := r(au, t, w, k, f)
		if x.bis < x.von or x.satz == "" or x.satz.contains("-") or (k == "" and f < 0.0 and x.stufe >= 2): schief += 1
	pr("Alle Kombinationen geben eine sinnvolle Antwort", schief == 0, "%d schief" % schief)
	print("-- Soll ich?")
	for x in [["toppen", {"auto": true, "knoten": 5}, "warte"], ["toppen", {"knoten": 5}, "ja"], ["toppen", {"knoten": 2}, "warte"], ["toppen", {"bluete": true}, "nein"],
		["entlauben", {"dicht": true, "feucht": true}, "ja"], ["entlauben", {}, "nein"], ["entlauben", {"bluete": true, "bluetetag": 60, "dicht": true}, "nein"],
		["umstellen", {"hoehe": 40, "platz": 120}, "warte"], ["umstellen", {"hoehe": 50, "platz": 120}, "ja"], ["umstellen", {"auto": true}, "egal"],
		["spuelen", {"spitzen": true}, "ja"], ["spuelen", {"reif": true}, "egal"], ["spuelen", {}, "nein"], ["duengen", {"erde": true, "wochen_erde": 1}, "warte"], ["duengen", {"unten_gelb": true}, "ja"], ["duengen", {"unten_gelb": true, "reif": true}, "nein"],
		["calmag", {}, "nein"], ["calmag", {"rost": true}, "warte"], ["calmag", {"kokos": true}, "ja"], ["umtopfen", {"wurzeln": true}, "ja"], ["umtopfen", {"wurzeln": true, "auto": true}, "nein"]]:
		var g := GrowRat.antworte(x[0], x[1])
		pr("%s %s" % [x[0], x[1]], g.ampel == x[2] and g.satz != "" and g.grund != "", "%s: %s" % [g.ampel, g.satz])
	for f in GrowRat.FRAGEN: for n in GrowRat.FRAGEN[f][1]: if not GrowRat.ANGABEN.has(n): pr("Angabe fehlt: " + n, false)
	print("-- Tagebuch")
	var b := GrowTagebuch.new()
	GrowTagebuch.fest = 20000
	var p := b.neue("Links", "Test", true, 11.0, "Erde", 9.0, 30)
	pr("Alter", GrowTagebuch.alter(p) == 30 and GrowTagebuch.phase(p) == "Wachstum")
	for t in [20000, 20003, 20006]: GrowTagebuch.fest = t; b.trage_ein(p, "giessen", 1.5)
	pr("Gießrhythmus wird gelernt", is_equal_approx(GrowTagebuch.rhythmus(p), 3.0))
	GrowTagebuch.fest = 20007; pr("Am Tag danach kein Gießen", not b.heute_dran(p).any(func(x): return String(x[1]).contains("gegossen")))
	GrowTagebuch.fest = 20009; pr("Nach drei Tagen erinnern", b.heute_dran(p).any(func(x): return String(x[1]).contains("Vor 3 Tagen")), str(b.heute_dran(p)))
	b.trage_ein(p, "gewicht", 4.0); GrowTagebuch.fest = 20010; b.trage_ein(p, "giessen", 2.0); b.trage_ein(p, "gewicht", 8.0)
	pr("Voller Topf: nicht gießen", b.heute_dran(p).any(func(x): return String(x[1]).contains("noch schwer")), str(b.heute_dran(p)))
	GrowTagebuch.fest = 20013; b.trage_ein(p, "gewicht", 4.3)
	pr("Leichter Topf: gießen, und zwar zuerst", String(b.heute_dran(p)[0][1]).contains("Jetzt gießen"))
	GrowTagebuch.fest = 20025; pr("Autoflower an Tag 56 ohne Blüte fällt auf", GrowTagebuch.normal(p).any(func(x): return x[0] == 2), str(GrowTagebuch.normal(p)))
	var e := b.trage_ein(p, "bluete"); GrowTagebuch.fest = 20035
	pr("Blütetage", GrowTagebuch.bluetetag(p) == 10 and GrowTagebuch.phase(p) == "Blüte, Tag 11")
	b.streiche(p, e); pr("Blüte lässt sich zurücknehmen", GrowTagebuch.bluetetag(p) == -1)
	b.trage_ein(p, "bluete"); GrowTagebuch.fest = 20100
	pr("Kurz vor der Ernte an die Lupe erinnern", b.heute_dran(p).any(func(x): return String(x[1]).contains("Lupe")))
	b.trage_ein(p, "ernte"); GrowTagebuch.fest = 20110; pr("Trocknen wird verfolgt", b.heute_dran(p).size() == 1)
	b.trage_ein(p, "trocken", 38.0); pr("Bilanz", GrowTagebuch.bilanz(p).gramm == 38.0 and GrowTagebuch.bilanz(p).tage == 130, str(GrowTagebuch.bilanz(p)))
	var c := GrowTagebuch.new(); var ok := c.laden(JSON.parse_string(JSON.stringify(b.speichern())))
	pr("Sicherung hin und zurück", ok and c.pflanzen.size() == 1 and c.pflanzen[0].eintraege.size() == p.eintraege.size() and GrowTagebuch.bilanz(c.pflanzen[0]).gramm == 38.0)
	pr("Kaputte Sicherung schadet nicht", not c.laden("Unsinn") and c.laden([1, {"x": 2}, {"name": "A", "start": 5, "eintraege": ["?", {"art": "boese"}, {"art": "notiz", "text": "ok", "foto": "../../geheim"}]}]) and c.pflanzen.size() == 1 and c.pflanzen[0].eintraege.size() == 1 and c.pflanzen[0].eintraege[0].foto == "geheim")
	pr("Datum", GrowTagebuch.datum(GrowTagebuch.tag_von(2026, 12, 27)) == "27.12.2026")
	GrowTagebuch.fest = -1
	print("-- Rechner")
	pr("Ablauf: viel Salz", GrowRechner.ablauf(1.6, 3.5, 6.3, 5.4, false)[0][0] == 2 and GrowRechner.ablauf(1.6, 1.7, 6.3, 6.3, false).all(func(x): return x[0] == 0))
	# Fotos: verkleinern, speichern, laden, löschen
	var im := Image.create(3000, 2000, false, Image.FORMAT_RGB8); im.fill(Color.DARK_GREEN)
	var n := ProgFoto.lege_ab(im); var tx := ProgFoto.lade(n)
	pr("Foto wird verkleinert gespeichert", tx != null and tx.get_width() == 900 and tx.get_height() == 600)
	ProgFoto.weg(n); pr("Foto lässt sich löschen", ProgFoto.lade(n) == null)
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
