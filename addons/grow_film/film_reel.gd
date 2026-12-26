class_name FilmReel
extends FilmBasis
# Regie für die Vorlage "Vergleich". Läuft nach Bildern, nicht nach Uhr: So ist jede
# Aufnahme gleich und ruckelt nie, egal wie schnell der Rechner ist.

const H_BILD := 1350.0
# Echter Versuch: 116 g/m² bei 120 µmol, 519 g/m² bei 1800 µmol, dazwischen eine Gerade.
const QUELLE := "Rodriguez-Morrison, Llewellyn & Zheng 2021"

@export var vorlage: FilmVergleich

var kammern: Array[FilmKammer] = []
var _flaechen: Array[TextureRect] = []
var kurve := [[], []]
var ende := [{}, {}]
var mittel_faktor := 1.0
var stunde := 0
var _tag_jetzt := 0.0

func _ready() -> void:
	if vorlage == null: vorlage = load("res://vorlagen/licht_vergleich.tres")
	GrowZeit.laeuft = false
	GrowPflanze.zeitmassstab = 7.0
	GrowPflanze.bonus = {"schimmel": 0.0, "plage": 0.0}
	GrowBild.ruhig = true
	GrowBild.fein = true
	GrowBild._mat.clear()
	_zeiten()
	var px := vorlage.pixel
	for s in 2:
		var k := FilmKammer.new()
		add_child(k)
		k.baue(int(B / 2 / px), int(H_BILD / px))
		kammern.append(k)
		var tr := TextureRect.new()
		tr.texture = k.get_texture()
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.position = Vector2(s * B / 2, 0)
		tr.size = Vector2(B / 2, H_BILD)
		var m := ShaderMaterial.new()
		m.shader = load("res://addons/grow_film/raster.gdshader")
		tr.material = m
		add_child(tr)
		_flaechen.append(tr)
	_malschicht()
	_vorrechnen()
	_texte()
	_regie()

# Wann welcher Abschnitt beginnt. Andere Vorlagen überschreiben das.
func _zeiten() -> void:
	T = {"haken": 0.0, "aufbau": 4.2, "wuchs": 7.8}
	T["nah"] = T.wuchs + vorlage.zeitraffer_sekunden
	T["ergebnis"] = T.nah + 3.6
	T["fazit"] = T.ergebnis + 9.0
	gesamt = T.fazit + 7.6

# Was an einer Seite anders ist, außer dem Licht.
func _richte(_f: FilmPflanze, _s: int) -> void: pass
func _texte() -> void: FilmText.new().schreibe(self)

func licht(s: int) -> float: return vorlage.licht_links if s == 0 else vorlage.licht_rechts
func faktor_licht() -> float: return vorlage.licht_rechts / vorlage.licht_links
func faktor_ertrag() -> float: return ende[1].gramm / maxf(ende[0].gramm, 0.01)
func messung(ppfd: float) -> float: return 116.0 + (ppfd - 120.0) * 403.0 / 1680.0
func faktor_studie() -> float: return messung(vorlage.licht_rechts) / messung(vorlage.licht_links)
# Die Studie passt nur, wenn auch der Aufbau passt.
func gleich_hoch() -> bool: return absf(ende[0].hoehe / ende[1].hoehe - 1.0) < 0.06
func wie_studie() -> bool: return vorlage.steckling and is_equal_approx(vorlage.flaeche, 0.09) and vorlage.licht_wachstum == 425.0 and vorlage.veg_tage == 14 and vorlage.bewurzeln == 14 and vorlage.bluete_tage == 81

func _neue(v: FilmVergleich, s: int) -> FilmPflanze:
	var f := FilmPflanze.new()
	kammern[s].setze(f)
	f.starte(v, licht(s))
	_richte(f, s)
	return f

func _lauf(v: FilmVergleich, merken: bool) -> Array:
	seed(7)
	GrowZeit.minute = FilmPflanze.START
	for s in 2: _neue(v, s)
	var i := 0
	while not kammern[0].versuch.fertig:
		if merken and i % 12 == 0: for s in 2: kurve[s].append(kammern[s].versuch.werte())
		GrowZeit.minute += 60.0
		for s in 2: kammern[s].versuch.stunde(i)
		i += 1
	return [kammern[0].versuch.werte(), kammern[1].versuch.werte()]

func _vorrechnen() -> void:
	# Erst die Paare im Hintergrund, dann die Pflanze, die man sieht. Der Haken zeigt ihr Ende.
	var summe := 0.0
	for n in vorlage.paare:
		var v: FilmVergleich = vorlage.duplicate()
		v.saat = 1000 + n * 7919
		var e := _lauf(v, false)
		summe += e[1].gramm / e[0].gramm
	mittel_faktor = summe / vorlage.paare
	ende = _lauf(vorlage, true)
	for s in 2:
		kurve[s].append(ende[s])
		kammern[s].versuch.zeichne()
	print("Links %.0f µmol: %.1f g  |  Rechts %.0f µmol: %.1f g  |  Faktor %.2f, Mittel aus %d Paaren %.2f, Studie %.2f" % [licht(0), ende[0].gramm, licht(1), ende[1].gramm, faktor_ertrag(), vorlage.paare, mittel_faktor, faktor_studie()])

func _regie() -> void:
	var t := zeit()
	if bild == int(T.aufbau * FPS):
		seed(7)
		GrowZeit.minute = FilmPflanze.START
		stunde = 0
		for s in 2:
			_neue(vorlage, s)
			kammern[s].versuch.zeichne()
	if t >= T.wuchs and stunde < _stunden():
		var soll := int(clampf((t - T.wuchs) / (vorlage.zeitraffer_sekunden - 0.4), 0.0, 1.0) * _stunden())
		if soll > stunde:
			while stunde < soll:
				GrowZeit.minute += 60.0
				for s in 2: kammern[s].versuch.stunde(stunde)
				stunde += 1
			for s in 2: kammern[s].versuch.zeichne()
	_tag_jetzt = stunde / 24.0
	# Die Kamera geht nur so weit zurück, wie die Pflanze es braucht. Beide Seiten gleich.
	var gross := _hoehe_bis(_tag_jetzt) if t >= T.aufbau else maxf(ende[0].hoehe, ende[1].hoehe)
	var nah := 0.0
	if t >= T.nah and t < T.ergebnis + 0.4: nah = _sanft(T.nah, T.nah + 0.9, t) * (1.0 - _sanft(T.ergebnis - 0.5, T.ergebnis + 0.3, t))
	var dunkel := _sanft(T.ergebnis - 0.1, T.ergebnis + 0.4, t) * 0.72
	for s in 2:
		kammern[s].licht(kammern[s].versuch.licht_jetzt())
		kammern[s].blick(gross, nah, kammern[s].versuch.pflanze.bau.hoehe)
		kammern[s].drehe(t * 0.35)
		(_flaechen[s].material as ShaderMaterial).set_shader_parameter("dunkel", dunkel)
	_oben.queue_redraw()

func _hoehe_bis(tag: float) -> float:
	var h := 0.0
	for s in 2:
		var l: Array = kurve[s]
		for i in l.size() - 1:
			if l[i + 1].tag >= tag:
				h = maxf(h, lerpf(l[i].hoehe, l[i + 1].hoehe, clampf((tag - l[i].tag) / maxf(l[i + 1].tag - l[i].tag, 0.001), 0.0, 1.0)))
				break
			if i == l.size() - 2: h = maxf(h, l[i + 1].hoehe)
	return h

func _stunden() -> int: return (vorlage.veg_tage + vorlage.bluete_tage) * 24

# --- Malen ----------------------------------------------------------------------
func _male() -> void:
	var t := zeit()
	_oben.draw_rect(Rect2(0, H_BILD, B, 1920 - H_BILD), GRUND)
	_oben.draw_rect(Rect2(B / 2 - 3, 0, 6, H_BILD), GRUND)
	# Oben abdunkeln, damit Schrift immer lesbar ist.
	var o := _seh(GRUND, 0.9)
	var m := _seh(GRUND, 0.62)
	var u := _seh(GRUND, 0.0)
	_oben.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(B, 0), Vector2(B, 380), Vector2(0, 380)]), PackedColorArray([o, o, m, m]))
	_oben.draw_polygon(PackedVector2Array([Vector2(0, 380), Vector2(B, 380), Vector2(B, 640), Vector2(0, 640)]), PackedColorArray([m, m, u, u]))
	if t < T.aufbau: _haken(t)
	elif t < T.wuchs: _aufbau(t - T.aufbau)
	elif t < T.nah: _wuchs()
	elif t < T.ergebnis: _nah(t - T.nah)
	elif t < T.fazit: _ergebnis(t - T.ergebnis)
	else: _fazit(t - T.fazit)
	if vorlage.name_im_bild != "": _text(vorlage.name_im_bild, B / 2, 150, 40, LEISE, 1)

func _lichtschilder(y: float) -> void:
	for s in 2:
		var x := B * (0.25 + 0.5 * s)
		var f: Color = [BLAU, GELB][s]
		_text(zahl(licht(s)), x, y, 104, f, 1, 14)
		_text("PPFD", x, y + 54, 56, f, 1, 10)

func haken() -> Array:
	var l := faktor_licht()
	var oben := "%s× so viel Licht" % zahl(l, 0 if absf(l - roundf(l)) < 0.05 else 1)
	var unten := "= %s× so viel Ertrag?" % zahl(l, 0 if absf(l - roundf(l)) < 0.05 else 1)
	if absf(l - 2.0) < 0.05:
		oben = "Doppelt so viel Licht"
		unten = "= doppelter Ertrag?"
	return [vorlage.haken_oben if vorlage.haken_oben != "" else oben, vorlage.haken_unten if vorlage.haken_unten != "" else unten]

func _haken(t: float) -> void:
	var h := haken()
	_text("CANNABIS UND LICHT", B / 2, 232, 46, LEISE, 1, 8)
	_text(h[0], B / 2, 330, _pass(h[0], 116, 940), PAPIER, 1, 14)
	if t > 0.7: _text(h[1], B / 2, 440, _pass(h[1], 116, 940), GELB, 1, 14)
	for s in 2:
		var x := B * (0.25 + 0.5 * s)
		var f: Color = [BLAU, GELB][s]
		_text(zahl(licht(s)) + " PPFD", x, 1450, 96, f, 1)
	_text("Simulation, nachgebaut nach echtem Versuch" if wie_studie() else "Computersimulation", B / 2, 1530, 44, LEISE, 1)

func _aufbau(t: float) -> void:
	_text("Gleiche Pflanze.", B / 2, 270, 104, PAPIER, 1, 14)
	if t > 0.9: _text("Gleicher Topf. Gleiches Klima.", B / 2, 360, 66, PAPIER, 1, 12)
	if t > 1.9: _text("Nur das Licht ist anders.", B / 2, 445, 80, GELB, 1, 12)
	_lichtschilder(1450)
	_text("PPFD = Licht, das an der Pflanze ankommt", B / 2, 1580, 46, LEISE, 1)

func abschnitt(tag: float) -> String:
	if tag < vorlage.veg_tage: return "Wachstum: 18 Stunden Licht am Tag"
	var b := tag - vorlage.veg_tage
	if b < 8.0: return "Umstellung auf 12 Stunden Licht"
	if b < 21.0: return "Streckung: Sie schießt in die Höhe"
	if b < 50.0: return "Blüte: Die Knospen legen zu"
	return "Reife: Die Knospen werden schwerer"

func _wuchs() -> void:
	_text("TAG %d" % int(_tag_jetzt), B / 2, 290, 150, PAPIER, 1, 16)
	_text(abschnitt(_tag_jetzt), B / 2, 362, 54, PAPIER, 1, 12)
	for s in 2:
		var f: Color = [BLAU, GELB][s]
		var x := B * (0.25 + 0.5 * s)
		var w: Dictionary = kammern[s].versuch.werte()
		_text(zahl(w.ppfd) + " PPFD", x, 450, 64, f, 1, 12)
		_text(zahl(w.gramm) + " g", x, 1330, 108, f, 1, 16)
	_graph(Rect2(80, 1440, 800, 140))

func _nah(t: float) -> void:
	var gleich := gleich_hoch()
	_text("Fast gleich hoch." if gleich else "Nah dran:", B / 2, 290, 100, _seh(PAPIER, t * 3.0), 1, 14)
	if t > 0.9: _text("Aber mehr Blüte dran." if gleich else "Mehr Licht, mehr Blüte.", B / 2, 390, 88, GELB, 1, 14)
	for s in 2: _text(zahl(ende[s].gramm) + " g", B * (0.25 + 0.5 * s), 1330, 108, [BLAU, GELB][s], 1, 16)
	_graph(Rect2(80, 1440, 800, 140))

func _deckt() -> bool: return absf(ende[0].gramm / maxf(ende[1].gramm, 0.01) - 1.0) < 0.03

func _graph(r: Rect2) -> void:
	_text("Blüten, getrocknet (Gramm je Pflanze)", r.position.x, r.position.y - 26, 40, LEISE)
	var tage := float(vorlage.veg_tage + vorlage.bluete_tage)
	var top: float = maxf(ende[0].gramm, ende[1].gramm) * 1.08
	_oben.draw_rect(Rect2(r.position.x, r.end.y, r.size.x, 3), Color("3a423a"))
	var xu := r.position.x + r.size.x * vorlage.veg_tage / tage
	_oben.draw_rect(Rect2(xu, r.position.y, 3, r.size.y), Color("3a423a"))
	_text("12 h Licht", xu + 12, r.position.y + 24, 32, LEISE)
	for s in 2:
		var pk := PackedVector2Array()
		var f: Color = [BLAU, GELB][s]
		for w in kurve[s]:
			if w.tag > _tag_jetzt: break
			pk.append(Vector2(r.position.x + r.size.x * w.tag / tage, r.end.y - r.size.y * w.gramm / top))
		if pk.size() > 1:
			_oben.draw_polyline(pk, f, 17.0 if s == 0 and _deckt() else 7.0)   # liegen beide Kurven aufeinander, sieht man so noch beide
			var e := pk[pk.size() - 1]
			_oben.draw_rect(Rect2(e - Vector2(9, 9), Vector2(18, 18)), f)
	_text("Tag 0", r.position.x, r.end.y + 38, 32, LEISE)
	_text("Tag %d" % int(tage), r.end.x, r.end.y + 38, 32, LEISE, 2)

func _zeile(y: float, name: String, wert: String, sub: String, anteil: float, f: Color, a: float) -> void:
	if a <= 0.0: return
	var k := 1.0 - pow(1.0 - clampf(a, 0.0, 1.0), 3.0)
	_text(name, 80, y, 58, _seh(PAPIER, a * 2.0))
	_text(wert, 1000, y, 104, _seh(f, a * 2.0), 2)
	# Der längste Balken ist immer der fürs Licht, danach richtet sich der Maßstab.
	var eins := 920.0 / maxf(2.0, maxf(faktor_licht(), maxf(faktor_ertrag(), ende[1].kwh / ende[0].kwh)))
	# Links die 600er Seite als Maß, darunter was dazukommt.
	_oben.draw_rect(Rect2(80, y + 26, eins * k, 34), _seh(BLAU, a * 2.0))
	if anteil > 1.0: _oben.draw_rect(Rect2(80 + eins * k + 6, y + 26, maxf(eins * (anteil - 1.0) * k - 6.0, 0.0), 34), _seh(GELB, a * 2.0))
	_text(sub, 80, y + 106, 42, _seh(LEISE, a * 2.0))

func prozent(f: float) -> String: return "%+d %%" % int(roundf((f - 1.0) * 100.0))

func _ergebnis(t: float) -> void:
	_text("Tag %d: Ernte" % int(vorlage.veg_tage + vorlage.bluete_tage), B / 2, 300, 104, PAPIER, 1, 14)
	_zeile(500, "Licht in der Blüte", prozent(faktor_licht()), "%s gegen %s PPFD" % [zahl(licht(0)), zahl(licht(1))], faktor_licht(), GELB, (t - 0.3) / 0.7)
	_zeile(770, "Strom für die Lampe", prozent(ende[1].kwh / ende[0].kwh), "%s gegen %s kWh, ganzer Durchgang" % [zahl(ende[0].kwh), zahl(ende[1].kwh)], ende[1].kwh / ende[0].kwh, GELB, (t - 1.4) / 0.7)
	_zeile(1040, "Ertrag dieser Pflanze", prozent(faktor_ertrag()), "%s gegen %s Gramm" % [zahl(ende[0].gramm), zahl(ende[1].gramm)], faktor_ertrag(), GELB, (t - 2.5) / 0.7)
	if t > 4.0:
		_text("Mittel aus %d simulierten Paaren: %s" % [vorlage.paare, prozent(mittel_faktor)], 80, 1450, 54, PAPIER)
		if wie_studie(): _text("Im echten Versuch: rund %s" % prozent(faktor_studie()), 80, 1530, 54, PAPIER)

func _fazit(t: float) -> void:
	var doppelt := absf(faktor_licht() - 2.0) < 0.05
	_text("Mehr Licht, mehr Ertrag.", B / 2, 480, 98, PAPIER, 1, 14)
	if t > 0.8: _text("Aber nicht doppelt." if doppelt else "Aber nicht im selben Maß.", B / 2, 590, 98, GELB, 1, 14)
	if t > 1.9:
		_text("Und der THC-Gehalt?", B / 2, 800, 76, PAPIER, 1, 12)
		_text("Blieb im echten Versuch gleich.", B / 2, 885, 70, BLAU, 1, 12)
	_text("Echter Versuch: " + QUELLE, 80, 1440, 42, LEISE)
	_text("Eine Sorte, 81 Tage Blüte. Andere Sorten können abweichen.", 80, 1495, 38, LEISE)
	_text("Bilder: Computersimulation", 80, 1550, 38, LEISE)
