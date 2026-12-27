class_name ProgHarz
extends ProgBlick
# Harzbuch: Hasch-Arten nachschlagen und die eigene Sammlung führen, verbunden mit den
# Pflanzen aus dem Tagebuch.

signal geaendert
var harz := GrowHarz.new()
var buch: GrowTagebuch
var _k: Container
var _oben := true        # Sammlung oder Arten, nicht ein einzelnes Stück
var _seite := "sammlung"
var _land := ""
var _frage := ""

func baue() -> void:
	_k = seite()
	liste()

func umbau() -> void: liste()
func zurueck() -> bool:
	if _oben: return false
	liste()
	return true
func auf() -> void: if _k.get_child_count() == 0: liste()

func _bild(t: Texture2D, hoch := 150) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(hoch * 4.0 / 3.0, hoch)
	return r
static func sterne(n: int) -> String: return "%d von 6 Sternen" % n

func liste() -> void:
	neu_von_oben(_k)
	_oben = true
	_k.add_child(kopf("Harzbuch"))
	_schmal(auswahl(_k, [["sammlung", "Meine Sammlung"], ["arten", "Hasch-Arten"]], _seite, func(x):
		_seite = x
		liste(), 2), 612.0)
	if _seite == "arten": _arten()
	else: _sammlung()

# Am PC sollen Umschalter nicht über den ganzen Schirm laufen.
func _schmal(g: Control, b: float) -> void:
	if not breit: return
	var h := stil.reihe(0)
	var p := g.get_parent()
	p.add_child(h)
	p.move_child(h, g.get_index())
	g.reparent(h, false)
	g.size_flags_horizontal = Control.SIZE_FILL
	g.custom_minimum_size.x = b

# --- Sammlung ------------------------------------------------------------------------------------
func _sammlung() -> void:
	if harz.stuecke.is_empty(): _k.add_child(text("Dein Museum ist noch leer. Leg ein Stück an, oder hol deine Sammlung aus der Harzbuch-App herüber.", LEISE))
	var laender := []
	for s in harz.stuecke: if not s.land in laender: laender.append(s.land)
	laender.sort_custom(func(a, b): return a == "Marokko" or (b != "Marokko" and a < b))
	for land in laender:
		var k := kasten(_k, land)
		k.get_parent().set_meta("breit", true)      # ein Raum geht über die ganze Seite
		var g := reihen(k, 6 if breit else 2)
		for s in harz.stuecke.filter(func(x): return x.land == land):
			var id := int(s.id)
			var v := stil.stapel(4)
			v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			g.add_child(v)
			v.add_child(_bild(GrowHarz.bild_von(s.form, s.farbe), 130))
			knopf(v, s.name, func(): zeige(id))
			v.add_child(text("%s, %s%s" % [harz.inventar(s), sterne(s.sterne), ", nicht mehr da" if int(s.weg) >= 0 else ""], LEISE, 20))
			if s.echt == "fake": v.add_child(text("Fälschung", ROT, 20))
	if breit and harz.stuecke.size() > 0:
		# Leere Plätze, damit ein einzelnes Stück nicht die ganze Reihe füllt.
		for k in _k.find_children("*", "GridContainer", true, false):
			if k.columns == 6: while k.get_child_count() < 6: k.add_child(_platz())
	knopf(_k, "Neues Stück", func(): formular({}), "handeln")
	var u := kasten(_k, "Aus der Harzbuch-App übernehmen")
	u.add_child(text("Öffne dort „Konto“ und sichere deine Sammlung als Datei. Dann wähl die Datei hier aus. Fotos und Reife-Verlauf bleiben in der App.", LEISE))
	var m := text("", GRUEN)
	var fertig := func(t: String):
		var n := harz.hole_sicherung(t)
		if n > 0:
			geaendert.emit()
			liste()
			return
		m.add_theme_color_override("font_color", ROT if n < 0 else PAPIER)
		m.text = "Das ist keine Sicherung aus dem Harzbuch." if n < 0 else "Alle Stücke daraus sind schon da."
	knopf(u, "Datei auswählen", func(): _datei(fertig))
	u.add_child(m)

func _platz() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c

func _datei(fertig: Callable) -> void:
	if OS.has_feature("web"):
		var s := JavaScriptBridge.get_interface("window")
		if s == null or s.growDatei == null: return
		s.growDateiDaten = ""
		s.growDatei()
		for i in 1500:
			await get_tree().create_timer(0.2).timeout
			var d := str(s.growDateiDaten)
			if d == "": continue
			s.growDateiDaten = ""
			fertig.call(d)
			return
		return
	var f := FileDialog.new()
	f.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	f.access = FileDialog.ACCESS_FILESYSTEM
	f.use_native_dialog = true
	f.filters = PackedStringArray(["*.json ; Harzbuch-Sicherung"])
	add_child(f)
	f.file_selected.connect(func(p):
		fertig.call(FileAccess.get_file_as_string(p))
		f.queue_free())
	f.canceled.connect(func(): f.queue_free())
	f.popup_centered_ratio(0.8)

func zeige(id: int) -> void:
	var s := harz.finde(id)
	if s.is_empty():
		liste()
		return
	neu_von_oben(_k)
	_oben = false
	knopf(_k, "Zurück zur Sammlung", liste)
	var t := zwei(_k, 0.4, false, [1, 2])
	t[0].add_child(_bild(GrowHarz.bild_von(s.form, s.farbe), 420 if breit else 260))
	t[0].add_child(kopf(s.name))
	var k := kasten(t[1], "Nummer %s" % harz.inventar(s))
	var z := [["Herkunft", s.land], ["Form", s.form], ["Farbe", s.farbe], ["Bewertung", sterne(s.sterne)]]
	if s.macher != "": z.insert(1, ["Farm oder Macher", s.macher])
	if int(s.erhalten) >= 0: z.append(["Seit", GrowTagebuch.datum(int(s.erhalten))])
	if int(s.weg) >= 0: z.append(["Nicht mehr da seit", GrowTagebuch.datum(int(s.weg))])
	elif int(s.erhalten) >= 0: z.append(["Alter", "%d Tage" % maxi(0, GrowTagebuch.heute() - int(s.erhalten))])
	for x in z:
		var w: String = x[1]
		zeile(k, x[0], func(): return w)
	if s.echt == "fake": k.add_child(text("Als Fälschung markiert.", ROT))
	if s.notiz != "": k.add_child(text(s.notiz, GELB))
	if not s.her.is_empty():
		var h := kasten(t[1], "Selbst gemacht")
		var a := GrowHarz.ausbeute(s)
		if s.her.pflanze != "": h.add_child(text("Aus deiner Pflanze: %s" % s.her.pflanze))
		if s.her.sorte != "": h.add_child(text("Sorte: %s" % s.her.sorte))
		if s.her.methode != "": h.add_child(text("Verfahren: %s" % s.her.methode))
		if a > 0.0:
			h.add_child(text("%s g Pflanze gaben %s g Hasch: %s %%." % [GrowStil.komma(s.her.ein), GrowStil.komma(s.her.raus), GrowStil.komma(a)]))
			balken(h, a / 25.0, GELB)
	if s.art != "" and not GrowHarz.art(s.art).is_empty(): knopf(t[0], "Was ist %s?" % GrowHarz.art(s.art).name, func(): art(s.art))
	var r := reihen(t[0], 2)
	knopf(r, "Ändern", func(): formular(s))
	knopf(r, "Ist noch da" if int(s.weg) >= 0 else "Nicht mehr da", func():
		s.weg = -1 if int(s.weg) >= 0 else GrowTagebuch.heute()
		geaendert.emit()
		zeige(id))
	knopf(r, "Doch echt" if s.echt == "fake" else "Ist eine Fälschung", func():
		s.echt = "" if s.echt == "fake" else "fake"
		geaendert.emit()
		zeige(id))
	var weg := knopf(r, "Löschen", func(): pass)
	weg.pressed.connect(func():
		if weg.text == "Löschen":
			weg.text = "Wirklich löschen?"
			return
		harz.stuecke.erase(s)
		geaendert.emit()
		liste())

# vor: schon bekannte Angaben, zum Beispiel aus einer Ernte im Tagebuch.
func formular(alt: Dictionary, vor := {}) -> void:
	neu_von_oben(_k)
	_oben = false
	var s := GrowHarz.sauber(alt if not alt.is_empty() else {"land": "Marokko", "erhalten": GrowTagebuch.heute()}.merged(vor, true))
	_k.add_child(kopf("Stück ändern" if not alt.is_empty() else "Neues Stück"))
	var bild := _bild(GrowHarz.bild_von(s.form, s.farbe), 200)
	var t := zwei(_k, 0.34, false, [1, 2])
	t[0].add_child(bild)
	var neu := func(): bild.texture = GrowHarz.bild_von(s.form, s.farbe)
	var a := kasten(t[0])
	eingabe(a, "Name", "" if s.name == "Ohne Namen" else s.name, func(t): s.name = t)
	eingabe(a, "Farm oder Macher (kann leer bleiben)", s.macher, func(t): s.macher = t)
	var b := kasten(t[1], "Form")
	auswahl(b, GrowHarz.FORMEN.map(func(x): return [x, x]), s.form, func(x):
		s.form = x
		neu.call(), 2)
	var c := kasten(t[1], "Farbe")
	auswahl(c, GrowHarz.FARBEN.map(func(x): return [x, x]), s.farbe, func(x):
		s.farbe = x
		neu.call(), 3)
	var d := kasten(t[1], "Woher?")
	auswahl(d, ["Marokko", "USA", "Eigener Anbau", "Libanon", "Afghanistan", "Pakistan", "Indien", "Nepal", "Spanien"].map(func(x): return [x, x]), s.land, func(x): s.land = x, 3)
	var e := kasten(t[1], "Bewertung")
	regler(e, "Sterne", 1, 6, 1, s.sterne, func(x): return "%d von 6" % x, func(x): s.sterne = int(x))
	var heute := GrowTagebuch.heute()
	regler(e, "Erhalten vor", 0, 400, 1, clampi(heute - int(s.erhalten), 0, 400) if int(s.erhalten) >= 0 else 0, func(x): return "heute" if x < 1 else "%d Tagen" % x, func(x): s.erhalten = heute - int(x))
	eingabe(e, "Notiz: Geruch, Konsistenz, Geschichte", s.notiz, func(t): s.notiz = t)
	var h := kasten(t[1], "Selbst gemacht?")
	var her := {"sorte": "", "pflanze": "", "methode": "Trockensieb", "ein": 0.0, "raus": 0.0}
	her.merge(s.her, true)
	eingabe(h, "Sorte (leer, wenn nicht selbst gemacht)", her.sorte, func(t): her.sorte = t)
	auswahl(h, GrowHarz.METHODEN.map(func(x): return [x, x]), her.methode, func(x): her.methode = x, 3)
	regler(h, "Pflanze hinein", 0, 200, 1, her.ein, func(x): return "%d g" % x if x > 0 else "nicht gewogen", func(x): her.ein = x)
	regler(h, "Hasch heraus", 0, 40, 0.1, her.raus, func(x): return "%s g" % GrowStil.komma(x) if x > 0 else "nicht gewogen", func(x): her.raus = x)
	h.add_child(text("Zu Hause erlaubt sind in Deutschland zusammen höchstens 50 g getrocknetes Cannabis je erwachsener Person, Hasch zählt mit.", LEISE))
	var z := reihen(_k, 2)
	knopf(z, "Abbrechen", func(): zeige(int(alt.id)) if not alt.is_empty() else liste())
	knopf(z, "Speichern", func():
		s.her = her if her.sorte.strip_edges() != "" or her.pflanze != "" or her.raus > 0.0 else {}
		var id := 0
		if alt.is_empty(): id = int(harz.neues(s).id)
		else:
			id = int(alt.id)
			var x := GrowHarz.sauber(s)
			x.id = id
			for i in harz.stuecke.size(): if int(harz.stuecke[i].id) == id: harz.stuecke[i] = x
		geaendert.emit()
		_seite = "sammlung"
		zeige(id), "handeln")

# --- Arten ------------------------------------------------------------------------------------------------
var _treffer: Container
func _arten() -> void:
	_k.add_child(text("%d Hasch-Arten mit Herkunft und Machart. Was nicht gut belegt ist, steht dabei." % GrowHarz.ARTEN.size(), LEISE))
	eingabe(_k, "Suchen: Beldia, Static, Nepal ...", _frage, func(t):
		_frage = t
		_fuelle())
	auswahl(_k, [["", "Alle"]] + GrowHarz.LAENDER.map(func(x): return [x, x]), _land, func(x):
		_land = x
		_fuelle(), 10 if breit else 3)
	_treffer = seite(_k)
	_fuelle()

func _fuelle() -> void:
	leer(_treffer)
	var l := GrowHarz.suche(_frage).filter(func(a): return _land == "" or a.land == _land)
	if l.is_empty(): _treffer.add_child(text("Nichts gefunden."))
	for a in l:
		var id: String = a.id
		var k := kasten(_treffer)
		var h := stil.reihe(12)
		k.add_child(h)
		h.add_child(_bild(GrowHarz.bild(id), 96))
		var v := stil.stapel(4)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(v)
		v.add_child(stil.text(a.name, PAPIER, ProgAussehen.KASTENTITEL))
		v.add_child(text(a.kurz, LEISE))
		knopf(k, "Mehr lesen", func(): art(id))

func art(id: String) -> void:
	var a := GrowHarz.art(id)
	neu_von_oben(_k)
	_oben = false
	knopf(_k, "Alle Arten", func():
		_seite = "arten"
		liste())
	var t := zwei(_k, 0.42)
	t[0].add_child(_bild(GrowHarz.bild(id), 420 if breit else 240))
	t[0].add_child(kopf(a.name))
	if a.auch != "": t[0].add_child(text("Auch: %s" % a.auch, LEISE))
	var k := kasten(t[1])
	for x in [["Herkunft", a.land + (", " + a.region if a.region != "" else "")], ["Machart", a.methode], ["Form", a.form]]:
		var w: String = x[1]
		zeile(k, x[0], func(): return w)
	k.add_child(text(a.text))
	if not a.q.is_empty(): k.add_child(text("Quellen: %s." % "; ".join(a.q), LEISE))
	knopf(t[1], "Davon habe ich ein Stück", func(): formular({}, {"art": id, "name": a.name, "land": a.land if a.land != "Weltweit" else "Marokko", "form": a.form, "farbe": a.farbe}), "handeln")

# Aus einer Ernte im Tagebuch.
func aus_pflanze(p: Dictionary) -> void:
	formular({}, {"land": "Eigener Anbau", "name": "%s, eigenes Hasch" % p.name, "her": {"sorte": p.sorte, "pflanze": p.name, "methode": "Trockensieb"}})
