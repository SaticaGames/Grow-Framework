class_name ProgTagebuch
extends ProgBlick
# Deine echten Pflanzen: eintragen, sehen, was heute ansteht, und am Ende vergleichen.

signal geaendert
signal gezeigt          # eine andere Pflanze oder die Übersicht ist offen
signal frage_reife(p: Dictionary)
signal frage_diagnose(p: Dictionary)
signal hasch_daraus(p: Dictionary)
var buch := GrowTagebuch.new()
var _k: Container
var _l: Container         # Hauptteil einer Pflanze
var _r: Container         # am PC rechts daneben: Kurven und Einträge
var _offen := -1        # id der geöffneten Pflanze
var _meldung := ""

func baue() -> void:
	_k = seite()
	liste()

func auf() -> void:
	if _offen >= 0 and not buch.finde(_offen).is_empty(): zeige(_offen)
	else: liste()

func _stufe(s: int) -> Color: return [LEISE, PAPIER, GELB, ROT][clampi(s, 0, 3)]

func umbau() -> void: auf()
func zurueck() -> bool:
	if _offen < 0: return false
	liste()
	return true

# --- Übersicht --------------------------------------------------------------------------------
func liste() -> void:
	_offen = -1
	neu_von_oben(_k)
	_k.add_child(kopf("Meine Pflanzen"))
	gezeigt.emit()
	if breit: knopf(_k, "Neue Pflanze", _neu, "handeln")
	var l := buch.lebende()
	if l.is_empty():
		_k.add_child(text("Trag deine echten Pflanzen ein. Das Tagebuch merkt sich alles und sagt dir, was heute ansteht. Es bleibt auf diesem Gerät, ohne Konto.", LEISE))
	for p in l:
		var id := int(p.id)
		var k := kasten(_k, p.name)
		k.add_child(text("%sTag %d, %s" % [p.sorte + ", " if p.sorte != "" else "", GrowTagebuch.alter(p) + 1, GrowTagebuch.phase(p)], LEISE))
		var h := buch.heute_dran(p)
		if h.is_empty(): k.add_child(text("Heute steht nichts an.", GRUEN))
		for x in h.slice(0, 2): k.add_child(text(x[1], _stufe(x[0])))
		knopf(k, "Öffnen", func(): zeige(id), "handeln")
	if l.size() > 3: _k.add_child(text("Du hast %d Pflanzen eingetragen. In Deutschland sind je erwachsener Person drei gleichzeitig erlaubt." % l.size(), GELB))
	if not breit: knopf(_k, "Neue Pflanze", _neu, "handeln" if l.is_empty() else "still")
	_fertige()
	_sicherung()
	_aussehen()

func _fertige() -> void:
	var f := buch.fertige().filter(func(p): return p.wie == "ernte")
	var tot := buch.fertige().filter(func(p): return p.wie == "tot")
	if f.is_empty() and tot.is_empty(): return
	var k := kasten(_k, "Fertig")
	var hoch := 1.0
	for p in f: hoch = maxf(hoch, GrowTagebuch.bilanz(p).gramm)
	for p in f:
		var id := int(p.id)
		var b := GrowTagebuch.bilanz(p)
		knopf(k, p.name, func(): zeige(id), "still")
		k.add_child(text("%s, %d Tage, davon %d Blüte, %d-mal gegossen" % ["%s g" % GrowStil.komma(b.gramm, 0) if b.gramm > 0.0 else "noch nicht gewogen", b.tage, maxi(0, b.bluete), b.gegossen], LEISE))
		if b.gramm > 0.0: balken(k, b.gramm / hoch, GELB)
	if f.filter(func(p): return GrowTagebuch.bilanz(p).gramm > 0.0).size() >= 2:
		var beste: Dictionary = f.reduce(func(x, y): return x if GrowTagebuch.bilanz(x).gramm >= GrowTagebuch.bilanz(y).gramm else y)
		k.add_child(text("Am meisten brachte bisher %s." % beste.name))
	for p in tot:
		var id := int(p.id)
		knopf(k, "%s (eingegangen an Tag %d)" % [p.name, GrowTagebuch.alter(p) + 1], func(): zeige(id), "still")

# --- Aussehen: programm.gd baut die Oberfläche danach neu auf ------------------------------------------
signal stil_gewaehlt(id: String)
func _aussehen() -> void:
	var k := kasten(_k, "Aussehen")
	auswahl(k, ProgAussehen.STILE.keys().map(func(x): return [x, ProgAussehen.STILE[x].name]), ProgAussehen.jetzt, func(x):
		if x != ProgAussehen.jetzt: stil_gewaehlt.emit.call_deferred(x))

# --- Sicherung: als Text kopieren und wieder einfügen ----------------------------------------------
func _sicherung() -> void:
	var k := kasten(_k, "Sicherung")
	k.add_child(text("Das Tagebuch liegt nur auf diesem Gerät. Leerst du den Browser oder wechselst das Gerät, ist es weg. Kopier es ab und zu als Text in deine Notizen. Fotos sind nicht dabei.", LEISE))
	var r := reihen(k, 2)
	var m := text("", GRUEN)
	var inhalt := func(): return "GROWBUCH1" + JSON.stringify(buch.speichern())
	if OS.has_feature("web") and JavaScriptBridge.get_interface("window").growText != null:
		# Im Browser macht das die Seite: Dort gehen Kopieren und Einfügen wie gewohnt.
		var tu := func(t: String):
			var s := JavaScriptBridge.get_interface("window")
			s.growTextDaten = ""
			s.growText(t)
			if t != "": return
			for i in 1500:
				await get_tree().create_timer(0.2).timeout
				var d := str(s.growTextDaten)
				if d == "": continue
				s.growTextDaten = ""
				if d != "zu": _stelle_her(d, m)
				return
		knopf(r, "Sichern", func(): tu.call(inhalt.call()))
		knopf(r, "Wiederherstellen", func(): tu.call(""))
	else:
		knopf(r, "Kopieren", func():
			DisplayServer.clipboard_set(inhalt.call())
			m.text = "Kopiert. Füg es jetzt in deine Notizen ein.")
		knopf(r, "Wiederherstellen", func(): _stelle_her(DisplayServer.clipboard_get(), m))
		k.add_child(text("Zum Wiederherstellen erst den Text in den Notizen kopieren, dann hier drücken.", LEISE))
	k.add_child(m)

func _stelle_her(t: String, m: Label) -> void:
	t = t.strip_edges()
	var d = JSON.parse_string(t.trim_prefix("GROWBUCH1")) if t.begins_with("GROWBUCH1") else null
	var probe := GrowTagebuch.new()
	if not (d is Array) or not probe.laden(d) or probe.pflanzen.is_empty():
		if is_instance_valid(m):
			m.add_theme_color_override("font_color", ROT)
			m.text = "Das ist keine Sicherung vom Tagebuch."
		return
	# Nichts überschreiben: Die Pflanzen kommen dazu, außer sie sind genau so schon da.
	var da := buch.pflanzen.map(func(q): return "%s|%d|%d" % [q.name, q.start, q.eintraege.size()])
	for p in probe.pflanzen:
		if "%s|%d|%d" % [p.name, p.start, p.eintraege.size()] in da: continue
		var hoch := 0
		for q in buch.pflanzen: hoch = maxi(hoch, int(q.id))
		p.id = hoch + 1
		buch.pflanzen.append(p)
	geaendert.emit()
	liste()

# --- Neue Pflanze --------------------------------------------------------------------------------------
func _neu() -> void:
	neu_von_oben(_k)
	_k.add_child(kopf("Neue Pflanze"))
	var w := {"a": false, "t": 11.0, "o": "Erde", "w": 9.0, "v": 0}
	var a := kasten(_k)
	var fn := eingabe(a, "Name, zum Beispiel: Links hinten")
	var fs := eingabe(a, "Sorte (kann leer bleiben)")
	auswahl(a, [[false, "Normale Sorte"], [true, "Autoflower"]], false, func(x): w.a = x, 2)
	auswahl(a, [["Erde", "Erde"], ["Kokos", "Kokos"], ["Wassertank", "Wassertank"]], "Erde", func(x): w.o = x, 3)
	a = kasten(_k)
	regler(a, "Gekeimt vor", 0, 150, 1, 0, func(x): return "heute" if x < 1 else "%d Tagen" % x, func(x): w.v = int(x))
	regler(a, "Topf", 1, 60, 1, 11, func(x): return "%d Liter" % x, func(x): w.t = x)
	regler(a, "Blütezeit laut Packung", 6, 16, 0.5, 9, func(x): return "%s Wochen" % GrowStil.komma(x), func(x): w.w = x)
	var r := reihen(_k, 2)
	knopf(r, "Abbrechen", liste)
	knopf(r, "Anlegen", func():
		var p := buch.neue(fn.text.strip_edges(), fs.text.strip_edges(), w.a, w.t, w.o, w.w, w.v)
		geaendert.emit()
		zeige(int(p.id)), "handeln")

# --- Eine Pflanze -----------------------------------------------------------------------------------------
func zeige(id: int) -> void:
	var p := buch.finde(id)
	if p.is_empty():
		liste()
		return
	_offen = id
	neu_von_oben(_k)
	gezeigt.emit()
	if not breit: knopf(_k, "Alle Pflanzen", liste)
	_k.add_child(kopf(p.name))
	_k.add_child(text("%sTag %d, %s. %d Liter %s." % [p.sorte + ", " if p.sorte != "" else "", GrowTagebuch.alter(p) + 1, GrowTagebuch.phase(p), roundi(p.topf), p.worin], LEISE))
	if _meldung != "":
		_k.add_child(text(_meldung, GRUEN))
		_meldung = ""
	var t := zwei(_k, 0.62, false, [2, 1])
	_l = t[0]
	_r = t[1]
	if int(p.ende) < 0: _lebt(p)
	else: _vorbei(p)
	_kurven(p)
	_eintraege(p)

# Der offene Fall: abhaken, was erledigt ist, und zum Termin sagen, ob es geholfen hat.
func _fall(p: Dictionary) -> void:
	var f := GrowFall.fall(p)
	if f.is_empty(): return
	var h := GrowTagebuch.heute()
	var k := kasten(_l, "Plan gegen: %s" % GrowDiagnose.URSACHEN[f.ursache].name)
	k.add_child(text("Seit %s. Nachsehen: %s." % ["heute" if h == int(f.start) else GrowTagebuch.datum(f.start), "jetzt" if GrowFall.soll_pruefen(f, h) else GrowTagebuch.datum(f.pruefe)], LEISE))
	for s in f.schritte:
		var x: Dictionary = s
		if x.fertig: k.add_child(text("Erledigt: %s" % x.text, GRUEN))
		elif int(x.tag) > h: k.add_child(text("Ab %s: %s" % [GrowTagebuch.datum(x.tag), x.text], LEISE))
		else:
			k.add_child(text(x.text))
			knopf(k, "Erledigt", func():
				x.fertig = true
				geaendert.emit()
				zeige(int(p.id)))
	k.add_child(text("Daran merkst du, dass es hilft: %s" % GrowFall.PLAN[f.ursache].besser, LEISE))
	var frage := func(ziel: Node):
		ziel.add_child(stil.text("Ist es besser geworden?", GELB, ProgAussehen.ERGEBNIS))
		var g := reihen(ziel, 3)
		for a in [["besser", "Ja"], ["gleich", "Wie vorher"], ["schlechter", "Schlimmer"]]:
			var wort: String = a[0]
			knopf(g, a[1], func():
				var r := GrowFall.pruefe(f, wort, h)
				_meldung = r.satz
				buch.trage_ein(p, "notiz", 0.0, "%s: %s" % [GrowDiagnose.URSACHEN[f.ursache].name, r.satz])
				if r.neu != "": GrowFall.eroeffne(p, r.neu, f.rang.slice(1), h)
				geaendert.emit()
				zeige(int(p.id)), "handeln")
	if GrowFall.soll_pruefen(f, h): frage.call(k)
	else:
		var r := reihen(k, 2)
		var frueh := knopf(r, "Schon vorher antworten", func(): pass)
		frueh.pressed.connect(func():
			frueh.get_parent().visible = false
			frage.call(k))
		knopf(r, "Plan abbrechen", func():
			GrowFall.schliesse(f, "verworfen", h)
			geaendert.emit()
			zeige(int(p.id)))

func _lebt(p: Dictionary) -> void:
	_fall(p)
	var h := kasten(_l, "Heute")
	var l := buch.heute_dran(p, true)
	if l.is_empty(): h.add_child(text("Nichts steht an. Schau sie dir trotzdem an." if GrowFall.fall(p).is_empty() else "Außer dem Plan steht nichts an.", GRUEN))
	for x in l: h.add_child(text(x[1], _stufe(x[0])))
	for x in GrowTagebuch.normal(p): h.add_child(text(x[1], [GRUEN, LEISE, GELB][x[0]]))
	var e := kasten(_l, "Eintragen")
	var g := reihen(e, 3)
	var m := GrowTagebuch.menge(p)
	knopf(g, "Gegossen", func(): _form(p, "giessen", "Wie viel Wasser?", 0.0, maxf(1.0, p.topf * 0.5), 0.05 if p.topf < 6 else 0.1, GrowTagebuch.letzter(p, ["giessen"]).get("wert", snappedf((m[0] + m[1]) * 0.5, 0.1)), func(x): return "%s Liter" % GrowStil.komma(x, 2 if x < 1.0 else 1), "Üblich sind bei deinem Topf jetzt %s bis %s Liter." % [GrowStil.komma(m[0]), GrowStil.komma(m[1])]), "handeln")
	knopf(g, "Gedüngt", func(): _form(p, "duengen", "Wie stark war die Lösung?", 0.0, 4.0, 0.1, GrowTagebuch.letzter(p, ["duengen"]).get("wert", 1.2), func(x): return "EC %s" % GrowStil.komma(x) if x > 0.0 else "nicht gemessen", "Zählt auch als Gießen."))
	knopf(g, "Gewogen", func(): _form(p, "gewicht", "Was wiegt der Topf?", 0.2, maxf(5.0, p.topf * 1.6), 0.1, GrowTagebuch.letzter(p, ["gewicht"]).get("wert", p.topf * 0.6), func(x): return "%s kg" % GrowStil.komma(x), "Einmal ganz leicht und einmal eine Viertelstunde nach dem Gießen wiegen. Ab dann weiß das Tagebuch, wann Wasser fällig ist."))
	knopf(g, "Höhe", func(): _form(p, "hoehe", "Wie hoch über der Erde?", 1, 250, 1, GrowTagebuch.letzter(p, ["hoehe"]).get("wert", 20), func(x): return "%d cm" % x, ""))
	knopf(g, "Kontrolliert", func(): _sofort(p, "kontrolle", "Gut. In einer Woche wieder."))
	knopf(g, "Notiz", func(): _notiz(p))
	if ProgFoto.geht(): knopf(g, "Foto", func(): _foto(p))
	knopf(g, "Geschnitten", func(): _sofort(p, "schnitt", "Eingetragen. Gib ihr ein paar Tage Ruhe."))
	knopf(g, "Umgetopft", func(): _form(p, "umtopfen", "Neue Topfgröße?", 1, 60, 1, p.topf * 2.0, func(x): return "%d Liter" % x, ""))
	var v := kasten(_l, "Wie geht es weiter?")
	var g2 := reihen(v, 2)
	if int(p.bluete) < 0: knopf(g2, "Erste weiße Fäden", func(): _sofort(p, "bluete", "Blüte eingetragen. Ab jetzt zählt das Tagebuch die Blütetage."))
	else: knopf(g2, "Wie lange noch?", func(): frage_reife.emit(p))
	knopf(g2, "Etwas stimmt nicht", func(): frage_diagnose.emit(p))
	knopf(g2, "Geerntet", func(): _sicher("Hast du sie wirklich geerntet?", "Ja, geerntet", func(): _sofort(p, "ernte", "Glückwunsch! Trag das Trockengewicht ein, wenn sie fertig getrocknet ist.")))
	knopf(g2, "Eingegangen", func(): _sicher("Ist sie wirklich eingegangen?", "Ja, leider", func(): _sofort(p, "tot", "Schade. Schau in die Einträge, oft sieht man hinterher, woran es lag.")))

func _vorbei(p: Dictionary) -> void:
	var k := kasten(_l, "Bilanz")
	var b := GrowTagebuch.bilanz(p)
	k.add_child(text("%d Tage vom Keimen bis zum Ende%s." % [b.tage, ", davon %d in der Blüte" % b.bluete if b.bluete >= 0 else ""]))
	if p.wie == "ernte":
		if b.gramm > 0.0: k.add_child(stil.text("%s g getrocknet" % GrowStil.komma(b.gramm, 0), GELB, ProgAussehen.ERGEBNIS))
		for x in buch.heute_dran(p): k.add_child(text(x[1], _stufe(x[0])))
		knopf(k, "Trockengewicht eintragen", func(): _form(p, "trocken", "Wie viel getrocknet?", 1, 500, 1, maxf(b.gramm, 30.0), func(x): return "%d g" % x, "Zu Hause erlaubt sind höchstens 50 g getrocknet je erwachsener Person."), "handeln")
	if p.wie == "ernte": knopf(k, "Hasch daraus gemacht", func(): hasch_daraus.emit(p))
	knopf(k, "Pflanze löschen", func(): _sicher("%s mit allen Einträgen und Fotos löschen? Das geht nicht rückgängig." % p.name, "Löschen", func():
		for e in p.eintraege: ProgFoto.weg(e.foto)
		buch.pflanzen.erase(p)
		geaendert.emit()
		liste()))

# Was sie schon hatte und was geholfen hat. Beim nächsten Mal weiß man es dann schneller.
func _geschichte(p: Dictionary) -> void:
	var l: Array = p.get("faelle", []).filter(func(f): return f.stand != "offen")
	if l.is_empty(): return
	var k := kasten(_l, "Frühere Probleme")
	for f in l: k.add_child(text("%s: %s" % [GrowDiagnose.URSACHEN[f.ursache].name, "gelöst nach %d Tagen" % maxi(1, int(f.ende) - int(f.start)) if f.stand == "geloest" else "hat nicht geholfen oder abgebrochen"], GRUEN if f.stand == "geloest" else LEISE))

func _kurven(p: Dictionary) -> void:
	_geschichte(p)
	for x in [["hoehe", "Höhe", "cm", GRUEN], ["gewicht", "Topfgewicht", "kg", BLAU]]:
		var w := GrowTagebuch.werte(p, x[0])
		if w.size() < 2: continue
		var k := kasten(_r, x[1])
		var pk := w.map(func(e): return Vector2(maxf(0.0, int(e.tag) - int(p.start)), float(e.wert)))
		kurve(k, func(): return [[x[1], x[3], pk]], x[2], 180)

func _eintraege(p: Dictionary) -> void:
	if p.eintraege.is_empty(): return
	var k := kasten(_r, "Einträge")
	var l: Array = p.eintraege.duplicate()
	l.reverse()
	var tag := -99999
	for e in l.slice(0, 60):
		if int(e.tag) != tag:
			tag = int(e.tag)
			k.add_child(text("Tag %d, %s" % [tag - int(p.start) + 1, GrowTagebuch.datum(tag)], GELB))
		var h := stil.reihe(8)
		k.add_child(h)
		h.add_child(text(_satz(e)))
		var b := stil.knopf("x", func(): _sicher("Diesen Eintrag löschen? %s" % _satz(e), "Löschen", func():
			ProgFoto.weg(e.foto)
			buch.streiche(p, e)
			geaendert.emit()
			zeige(int(p.id))), "still", 40)
		b.custom_minimum_size.x = 48
		b.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		h.add_child(b)
		var t := ProgFoto.lade(e.foto)
		if t:
			var i := TextureRect.new()
			i.texture = t
			i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			i.custom_minimum_size.y = 340
			i.mouse_filter = Control.MOUSE_FILTER_IGNORE
			k.add_child(i)
	if l.size() > 60: k.add_child(text("Ältere Einträge sind gespeichert, werden hier aber nicht gezeigt.", LEISE))

static func _satz(e: Dictionary) -> String:
	var w := float(e.wert)
	var n: String = GrowTagebuch.ARTEN[e.art]
	match e.art:
		"giessen": n = "Gegossen, %s Liter" % GrowStil.komma(w, 2 if w < 1.0 else 1)
		"duengen": n = "Gedüngt" + (", EC %s" % GrowStil.komma(w) if w > 0.0 else "")
		"gewicht": n = "Topf wiegt %s kg" % GrowStil.komma(w)
		"hoehe": n = "%d cm hoch" % roundi(w)
		"umtopfen": n = "Umgetopft in %d Liter" % roundi(w)
		"trocken": n = "Getrocknet %d g" % roundi(w)
		"notiz": n = e.text
	return n

# --- Eingaben ---------------------------------------------------------------------------------------------
func _sofort(p: Dictionary, art: String, satz: String, wert := 0.0) -> void:
	buch.trage_ein(p, art, wert)
	_meldung = satz
	geaendert.emit()
	zeige(int(p.id))

func _form(p: Dictionary, art: String, frage: String, von: float, bis: float, schritt: float, wert, zeig: Callable, hilfe: String) -> void:
	neu_von_oben(_k)
	_k.add_child(kopf(p.name))
	var k := kasten(_k, frage)
	var w := {"x": clampf(snappedf(float(wert), schritt), von, bis)}
	regler(k, "", von, bis, schritt, w.x, zeig, func(x): w.x = x)
	if hilfe != "": k.add_child(text(hilfe, LEISE))
	var r := reihen(k, 2)
	knopf(r, "Abbrechen", func(): zeige(int(p.id)))
	knopf(r, "Eintragen", func(): _sofort(p, art, "Eingetragen.", w.x), "handeln")

func _notiz(p: Dictionary) -> void:
	neu_von_oben(_k)
	_k.add_child(kopf(p.name))
	var k := kasten(_k, "Notiz")
	var f := eingabe(k, "Was ist dir aufgefallen?")
	var r := reihen(k, 2)
	knopf(r, "Abbrechen", func(): zeige(int(p.id)))
	knopf(r, "Eintragen", func():
		if f.text.strip_edges() == "": return
		buch.trage_ein(p, "notiz", 0.0, f.text.strip_edges())
		geaendert.emit()
		zeige(int(p.id)), "handeln")

func _foto(p: Dictionary) -> void:
	var id := int(p.id)
	ProgFoto.hole(self, func(n):
		if n == "": _meldung = "Das Foto ließ sich nicht lesen."
		else:
			buch.trage_ein(p, "foto", 0.0, "", n)
			_meldung = "Foto gespeichert. Es bleibt auf diesem Gerät, Ortsangaben sind entfernt."
			geaendert.emit()
		if _offen == id: zeige(id))

func _sicher(frage: String, ja: String, tu: Callable) -> void:
	var id := _offen
	neu_von_oben(_k)
	var k := kasten(_k, "")
	k.add_child(stil.text(frage, GELB, ProgAussehen.ERGEBNIS))
	var r := reihen(k, 2)
	knopf(r, "Nein", func(): zeige(id))
	knopf(r, ja, tu, "handeln")
