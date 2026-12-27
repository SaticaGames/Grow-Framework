class_name FilmBericht
extends FilmBasis
# Vorlage "Grow-Bericht": Eine Figur baut an, macht Fehler und erntet. Jede Nummer gibt einen
# anderen Film, dieselbe Nummer immer denselben. Die Pflanze ist gerechnet, der Grower erfunden.
#
# Welche Nummern sich lohnen, zeigt test/bericht_suche.gd: Es sucht Berichte mit einer guten Geschichte.

const HOCH := 1920.0
@export var name_im_bild := "SATICA"
## Nummer des Berichts. Andere Nummer, anderer Grow
@export var nummer := 1704
## Thema, leer = Zufall. Zum Beispiel lst, scrog, hitze, feucht
@export var thema := ""
## Sekunden für eine Woche, in der etwas passiert
@export_range(1.0, 5.0, 0.1) var ereignis_sekunden := 2.4
## Sekunden für eine ruhige Woche
@export_range(0.2, 2.0, 0.05) var ruhig_sekunden := 0.45
@export_range(1, 4) var pixel := 2
## Eigener Haken, leer = automatisch
@export var haken := ""

var plan := {}
var bericht := GrowBericht.new()
var kammer := ProgKammer.new()
var lauf: GrowLauf
var andere := []           # die anderen Pflanzen im Zelt, jede mit eigenem Samen: [{"lauf", "uhr"}]
var _uhr_lauf := 0.0       # die Uhr gehört jedem Lauf für sich
var _zelt := {}
var _topf := 0.24
var _lampe := 0.8          # wie hoch die Lampe hängt
var ohne := -1.0           # Ertrag ohne den größten Fehler oder ohne die Technik, -1 = es gab keinen
var ohne_hoch := 0         # und wie hoch sie dann geworden wäre, cm
var _hoehen := PackedFloat32Array()
var _woche := {}
var _bogen: Texture2D       # muss behalten werden, sonst ist es beim Malen schon weg
var _zeig_ab := 0.0
var _mat: ShaderMaterial
var _alt_h := 0.3
var _reicht := 0.0         # wie weit die Triebe zur Seite stehen
var _alt_r := 0.0
var _saetze := []          # [{"ab", "satz", "was"}]: was die Figur wann sagt
var _stunde_bei := PackedInt32Array()

signal bereit
var beschreibung := ""      # der Text zum Reel

func _ready() -> void:
	GrowZeit.laeuft = false
	GrowBild.ruhig = true
	GrowBild.fein = true
	if plan.is_empty(): plan = GrowBericht.wuerfle(nummer) if thema == "" else GrowBericht.thema(thema, nummer)
	bericht.fange_an(plan)
	# Erst einmal ganz durchrechnen: Der Film muss vorher wissen, wie es ausgeht.
	if von_hand: await _rechne_in_ruhe()
	else: _rechne()
	if not is_inside_tree(): return
	_plan_zeiten()
	kammer.baue(int(B / pixel), int(HOCH / pixel))
	add_child(kammer)
	_baue_zelt()
	var tr := TextureRect.new()
	tr.texture = kammer.get_texture()
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.size = Vector2(B, HOCH)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://addons/grow_film/raster.gdshader")
	tr.material = _mat
	add_child(tr)
	_malschicht()
	_oben.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_texte()
	print("Bericht %d: %.0f g (ohne den Fehler %.0f) nach %d Tagen, %s, Hauptfehler %s" % [nummer, bericht.ende.gramm, ohne, bericht.ende.tage, bericht.ende.wie, bericht.hauptfehler().get("id", "keiner")])
	_regie()
	bereit.emit()

func _rechne() -> void:
	var l := GrowLauf.new()
	add_child(l)
	l.beginne(plan)
	while not l.fertig:
		l.stunde_weiter()
		bericht.merke(l)
		_hoehen.append(l.hoehe())
	var je := [l.gramm()]
	l.free()
	if bericht.ende.wie == "ernte" and int(plan.pflanzen) > 1:
		for g2 in bericht.geschwister(): je.append(GrowBericht.rechne(self, g2).ende.gramm)
		bericht.alle(je)
	# Derselbe Grow ohne den größten Fehler: Das zeigt, was er gekostet hat.
	var q := bericht.gegenprobe()
	if q.is_empty(): return
	var g := GrowBericht.rechne(self, q)
	ohne = g.ende.gramm
	ohne_hoch = g.ende.hoehe

# Dasselbe in Häppchen, damit das Programm bedienbar bleibt.
func _rechne_in_ruhe() -> void:
	var l: GrowLauf = await GrowLauf.laufe(self, self, plan, func(x):
		_hoehen.append(x.hoehe())
		return bericht.merke(x))
	if l == null: return
	var je := [l.gramm()]
	l.free()
	if bericht.ende.wie == "ernte" and int(plan.pflanzen) > 1:
		for g2 in bericht.geschwister():
			l = await GrowLauf.laufe(self, self, g2)
			if l == null: return
			je.append(l.gramm())
			l.free()
		bericht.alle(je)
	var q := bericht.gegenprobe()
	if q.is_empty(): return
	l = await GrowLauf.laufe(self, self, q)
	if l == null: return
	ohne = l.gramm()
	ohne_hoch = roundi(l.hoehe() * 100.0)
	l.free()

# Wochen mit einem Ereignis bekommen Zeit zum Lesen, ruhige laufen schnell durch.
func _plan_zeiten() -> void:
	T = {"haken": 0.0, "wuchs": 2.8}
	_stunde_bei.clear()
	_saetze.clear()
	var ab := 0
	for w in bericht.wochen:
		var bis := mini(_hoehen.size(), int(w.woche) * 168)
		var wichtig: bool = String(w.was).begins_with("an:") or String(w.was).begins_with("aus:") or w.was in ["lst", "lst2", "netz", "netz2", "netz_voll"]
		var d := ereignis_sekunden if wichtig else (1.6 if w.woche == 1 or w.was in ["bluete_start", "toppen"] else ruhig_sekunden)
		var n := maxi(1, roundi(d * FPS))
		w["ab"] = T.wuchs + _stunde_bei.size() / FPS
		# Ein ruhiger Satz kommt nur, wenn der vorige lange genug zu lesen war.
		var letzter: Dictionary = _saetze[-1] if not _saetze.is_empty() else {"ab": -9.0}
		if w.satz != "" and (d > ruhig_sekunden or w.ab - letzter.ab > 1.9) and not _saetze.any(func(x): return x.satz == w.satz): _saetze.append({"ab": w.ab, "satz": w.satz, "was": String(w.was)})
		for k in n: _stunde_bei.append(ab + int((bis - ab) * float(k + 1) / n))
		ab = bis
	T["ernte"] = T.wuchs + _stunde_bei.size() / FPS
	# Was sofort wieder verschwinden würde, sagt sie gar nicht erst.
	for i in range(_saetze.size() - 2, -1, -1): if _saetze[i + 1].ab - _saetze[i].ab < 1.3: _saetze.remove_at(i)
	T["fazit"] = T.ernte + 4.2 + _halt() * 0.6
	gesamt = T.fazit + 3.8

# Das Zelt in echter Größe. Wird die Pflanze zu hoch dafür, nimmt er ein höheres.
func _baue_zelt() -> void:
	var b := 1.0
	var tief := 1.0
	var w := String(plan.zelt).split(" x ")
	if w.size() == 2 and w[0].is_valid_int():
		b = int(w[0]) / 100.0
		tief = int(w[1]) / 100.0
	else:
		b = sqrt(plan.m2)
		tief = b
	_topf = GrowZelt.topf_hoch(plan.topf)
	var hoch := 0.0
	for x in _hoehen: hoch = maxf(hoch, x)
	var h := 1.6 if b < 0.7 else (1.8 if b < 0.9 else 2.0)
	while h < 2.8 and _topf + hoch + 0.24 + 0.25 > h: h += 0.2
	_zelt = {"art": "zelt" if b * tief < 4.6 else "raum", "b": b, "t": tief, "h": h}
	var orte := GrowZelt.plaetze(int(plan.pflanzen), b, tief)
	kammer.stelle_zelt(_zelt, plan.topf, orte)
	kammer.zeige("zelt")
	kammer.zelt.offen = true
	kammer._umwelt.background_color = Color(0.10, 0.115, 0.12)
	GrowBild.netz_malen = false
	lauf = _pflanze(plan, orte[0])
	_uhr_lauf = GrowZeit.minute
	for q in bericht.geschwister():
		var l := _pflanze(q, orte[andere.size() + 1])
		andere.append({"lauf": l, "uhr": GrowZeit.minute})

func _pflanze(p: Dictionary, o: Vector2) -> GrowLauf:
	var l := GrowLauf.new()
	kammer.stelle_hinein(l)
	l.position = Vector3(o.x, 0, o.y)
	l.beginne(p)
	var frei := Vector2(_zelt.b, _zelt.t) - Vector2(0.16, 0.16)
	if l.pflanze.bau == null: l.pflanze.baue_auf()
	l.pflanze.bau.wand = Rect2(-frei * 0.5 - o, frei)
	return l

# Alle bis zur Stunde soll wachsen lassen. Gibt zurück, ob sich etwas getan hat.
func _wachse(soll: int) -> bool:
	var ja := false
	GrowZeit.minute = _uhr_lauf
	while lauf.stunden < soll and not lauf.fertig:
		lauf.stunde_weiter()
		ja = true
	_uhr_lauf = GrowZeit.minute
	for x in andere:
		var l: GrowLauf = x.lauf
		GrowZeit.minute = x.uhr
		# Geerntet wird an einem Tag: Wer früher reif ist, steht noch so lange im Zelt.
		while l.stunden < soll and not l.fertig: l.stunde_weiter()
		x.uhr = GrowZeit.minute
	return ja

func _zeichne_alle() -> void:
	lauf.zeichne()
	for x in andere: x.lauf.zeichne()
	_reicht = 0.0
	for l in [lauf] + andere.map(func(x): return x.lauf):
		if l.pflanze and l.pflanze.bau: _reicht = maxf(_reicht, Vector2(l.position.x, l.position.z).length() + l.pflanze.bau.ausladung + 0.05)
	var netz := -1.0
	if lauf.pflanze and lauf.pflanze.bau and lauf.pflanze.bau.netz_h > 0.0: netz = lauf.pflanze.bau.netz_h + _topf
	kammer.zelt.netz(netz)

func _hoechste() -> float:
	var h := lauf.hoehe()
	for x in andere: h = maxf(h, x.lauf.hoehe())
	return h

func _regie() -> void:
	var t := zeit()
	if t >= T.wuchs and t < T.ernte:
		var soll := _stunde_bei[clampi(bild - int(T.wuchs * FPS), 0, _stunde_bei.size() - 1)]
		if _wachse(soll): _zeichne_alle()
		for w in bericht.wochen: if t >= w.ab: _woche = w
	var h := _hoechste() if t >= T.wuchs else 0.12
	_alt_h = lerpf(_alt_h, maxf(h, 0.16), 0.10) if bild > 0 else 0.3
	_alt_r = lerpf(_alt_r, _reicht if t >= T.wuchs else 0.0, 0.10)
	kammer.licht(clampf(lauf.licht, 260.0, 850.0) if t >= T.wuchs else 300.0)
	kammer.zelt.leuchte(1.0)
	kammer.zelt.dreh_ventilator(1.0 / FPS)
	# Die Lampe hängt fest und wird nur ab und zu ein Stück hochgezogen, wie im echten Zelt.
	var soll_h := minf(ceilf((_topf + h + 0.26) / 0.1) * 0.1, float(_zelt.h) - 0.25)
	_lampe = move_toward(_lampe, maxf(soll_h, 0.7), 0.5 / FPS)
	_blick(_alt_h, t)
	_mat.set_shader_parameter("dunkel", 0.42 * (1.0 - _sanft(T.wuchs - 0.5, T.wuchs, t)) + 0.72 * _sanft(T.ernte - 0.1 + _halt(), T.ernte + 0.4 + _halt(), t))
	_oben.queue_redraw()

# Topfboden bei Bildzeile 1330, Pflanzenspitze nie höher als etwa 600: Darüber steht Text,
# darunter spricht die Figur. Das Zelt schwenkt langsam, damit man alle Seiten sieht.
func _blick(h: float, t: float) -> void:
	kammer.blick_zelt(_lampe, sin(t * 0.38 + 0.5) * 0.62)
	var v := maxf(1.25, maxf(2.65 * (_topf + 0.03 + h), maxf(0.55 + h * 0.9, _alt_r * 1.9) / 0.5625))
	var mitte := v * 370.0 / 1920.0
	var weit := v * 0.5 / tan(deg_to_rad(kammer.kamera.fov * 0.5))
	var w := deg_to_rad(12.0)
	kammer.kamera.position = Vector3(0, mitte + sin(w) * weit, cos(w) * weit)
	kammer.kamera.look_at(Vector3(0, mitte, 0))
	kammer.zelt.sieh_von(kammer.kamera.global_position)

# --- Malen --------------------------------------------------------------------------------
func _kasten(r: Rect2, f: Color) -> void:
	_oben.draw_rect(Rect2(r.position + Vector2(8, 0), r.size - Vector2(16, 0)), f)
	_oben.draw_rect(Rect2(r.position + Vector2(0, 8), r.size - Vector2(0, 16)), f)

func _figur(x: float, y: float, gross: float, miene: String) -> void:
	# y ist die Unterkante.
	if _bogen == null: _bogen = load(GrowFigur.BOGEN)
	_oben.draw_texture_rect_region(_bogen, Rect2(x, y - 112.0 * gross, 96.0 * gross, 112.0 * gross), Rect2(GrowFigur.MIENEN.find(miene) * 96, 0, 96, 112))

# Bricht einen Satz in Zeilen, die passen.
func _zeilen(t: String, g: int, platz: float) -> PackedStringArray:
	var l := PackedStringArray()
	var z := ""
	for w in t.split(" "):
		var n := w if z == "" else z + " " + w
		if _breit(n, g) > platz and z != "":
			l.append(z)
			z = w
		else: z = n
	if z != "": l.append(z)
	return l

func _spricht(t: float, ab: float, satz: String) -> String:
	if t - ab > satz.length() * 0.045 + 0.2: return "blinzelt" if fmod(t, 2.7) < 0.12 else "ruhig"
	return "redet" if fmod(t - ab, 0.28) < 0.15 else "ruhig"

func _blase(satz: String, ab: float, t: float, f := PAPIER) -> void:
	var g := 66
	var l := _zeilen(satz, g, 560.0)
	if l.size() > 4:
		g = 56
		l = _zeilen(satz, g, 570.0)
	var hoch := l.size() * (g + 6.0) + 44.0
	var unten := 1530.0
	var r := Rect2(410, unten - hoch, 620, hoch)
	var a := clampf((t - ab) / 0.15, 0.0, 1.0)
	_kasten(r.grow(6), _seh(GRUND, a))
	_kasten(r, _seh(f, a))
	_oben.draw_colored_polygon(PackedVector2Array([Vector2(412, unten - 74), Vector2(376, unten - 38), Vector2(412, unten - 34)]), _seh(f, a))
	var y := r.position.y + g + 8.0
	for z in l:
		_text(z, r.position.x + 28, y, g, _seh(GRUND, a))
		y += g + 6.0

# Hinter der Schrift ist es dunkel, sonst liegen Lampe und Seile wie ein Strich durch den Text.
func _oben_dunkel() -> void:
	var o := _seh(GRUND, 0.93)
	var u := _seh(GRUND, 0.0)
	_oben.draw_rect(Rect2(0, 0, B, 440), o)
	_oben.draw_polygon(PackedVector2Array([Vector2(0, 440), Vector2(B, 440), Vector2(B, 600), Vector2(0, 600)]), PackedColorArray([o, o, u, u]))

func _male() -> void:
	var t := zeit()
	_oben_dunkel()
	if name_im_bild != "": _text(name_im_bild, B / 2, 160, 44, LEISE, 1, 6)
	if t < T.wuchs: _anfang(t)
	elif t < T.ernte: _waechst(t)
	elif t < T.fazit: _erntet(t)
	else: _schluss(t)
	# Immer im Bild: Das ist kein echter Grow.
	_text("Simulierter Grow, Figur erfunden", B / 2, 1604, 38, LEISE, 1, 6)

# Der Haken nennt das Thema, keine Pointe.
const TITEL := {"zuviel_wasser": "Zu viel gegossen", "durst": "Zu wenig gegossen", "zuviel_duenger": "Zu viel Dünger", "zuwenig_duenger": "Zu wenig Dünger", "hitze": "Zu heiß im Zelt", "dunkel": "Zu wenig Licht", "feucht": "Zu feuchte Luft",
	"spinnmilben": "Spinnmilben", "blattlaeuse": "Blattläuse", "thripse": "Thripse", "trauermuecken": "Trauermücken", "mehltau": "Mehltau", "ph": "Falscher pH-Wert"}
const TECHNIK := {"lst": ["LST: runterbinden", "So wächst sie danach weiter."], "scrog": ["Scrog: ein Netz, eine Pflanze", "So füllt sie die ganze Fläche."]}
func _technik() -> String: return plan.get("form", "")
func _haken() -> PackedStringArray:
	if haken != "": return PackedStringArray([haken, ""])
	if _technik() != "": return PackedStringArray(TECHNIK[_technik()])
	var f := bericht.hauptfehler()
	if f.is_empty(): return PackedStringArray(["Vom Samen zur Ernte", "%d Tage im Zeitraffer" % bericht.ende.tage])
	return PackedStringArray([TITEL[f.id], "Das passiert mit der Pflanze."])

func _anfang(t: float) -> void:
	var h := _haken()
	_text(h[0], B / 2, 310, _pass(h[0], 128, 980), PAPIER, 1, 16)
	if t > 0.7: _text(h[1], B / 2, 420, _pass(h[1], 92, 980), GELB, 1, 14)
	_figur(B / 2 - 96 * 3.5, 1290, 7.0, _spricht(t, 0.0, "Ein ganzer Satz zum Anfang, lang genug."))
	_kasten(Rect2(110, 1290, 860, 214), _seh(GRUND, 0.94))
	var a := "%s, %s" % [GrowFigur.NAME, GrowFigur.WER]
	_text(a, B / 2, 1358, _pass(a, 60, 800), GELB, 1)
	var b := "%s, %d Watt, %s" % ["Zelt " + String(plan.zelt) if " x " in String(plan.zelt) else "%s m² Zelt" % zahl(plan.m2, 1 if plan.m2 >= 1.0 else 2), plan.watt, "1 Pflanze" if plan.pflanzen == 1 else "%d Pflanzen" % plan.pflanzen]
	_text(b, B / 2, 1424, _pass(b, 56, 800), PAPIER, 1)
	var c := "%s, %s" % [String(plan.sorte.name) + (" als Autoflower" if plan.auto else ""), GrowDaten.ERFAHRUNG_NAME[plan.stufe]]
	_text(c, B / 2, 1482, _pass(c, 48, 800), LEISE, 1)

func _waechst(t: float) -> void:
	if _woche.is_empty(): return
	var w := _woche
	_text("Woche %d" % w.woche, B / 2, 290, 132, PAPIER, 1, 16)
	var wasser := ", %d-mal gegossen" % w.male if w.male > 0 else ""
	_text("%s, %d cm%s" % [w.phase, roundi(lauf.hoehe() * 100.0), wasser], B / 2, 370, 60, LEISE, 1, 10)
	# Leiste mit allen Wochen, Fehler sind rot.
	var n := bericht.wochen.size()
	var br := 900.0 / n
	for i in n:
		var x: Dictionary = bericht.wochen[i]
		var f := Color("39443c")
		if x.woche <= w.woche:
			f = GELB if x.phase == "Blüte" else Color("8fcf6d")
			if not x.laeuft.is_empty(): f = ROT
		_oben.draw_rect(Rect2(90 + i * br, 408, br - 8, 20), f)
	var ereignis := String(w.was)
	if ereignis.begins_with("an:") or ereignis.begins_with("aus:"):
		var an := ereignis.begins_with("an:")
		var was: String = GrowLauf.FEHLER[ereignis.split(":")[1]]
		# Ging sie kurz danach ein, war es eben nicht behoben.
		var zu_spaet: bool = bericht.ende.wie == "tot" and int(bericht.ende.tage) - int(w.tag) < 14
		var z := ("Fehler: " if an else ("Zu spät bemerkt: " if zu_spaet else "Behoben: ")) + was
		var g := _pass(z, 72, 900)
		var bz := _breit(z, g)
		_kasten(Rect2(B / 2 - bz / 2 - 28, 458, bz + 56, 92), ROT if an or zu_spaet else Color("8fcf6d"))
		_text(z, B / 2, 526, g, GRUND, 1)
	var z2 := {}
	for x in _saetze: if t >= x.ab: z2 = x
	if not z2.is_empty():
		var m := GrowFigur.miene(z2.was)
		_figur(18, 1560, 4.0, m if m == "erschrickt" and fmod(t - z2.ab, 1.2) > 0.6 else _spricht(t, z2.ab, z2.satz))
		_blase(z2.satz, z2.ab, t)

# Ist sie eingegangen, sieht man sie erst einen Moment lang so, wie sie jetzt aussieht.
func _halt() -> float: return 1.1 if bericht.ende.wie == "tot" else 0.0
func _erntet(t: float) -> void:
	var s: float = t - T.ernte
	var e := bericht.ende
	if e.wie == "tot":
		_text("Eingegangen", B / 2, 330, 150, ROT, 1, 16)
		_text("an Tag %d" % e.tage, B / 2, 430, 84, PAPIER, 1, 12)
	else:
		_text("Ernte nach %d Tagen" % e.tage, B / 2, 300, 92, PAPIER, 1, 14)
		var hoch := clampf(s / 1.1, 0.0, 1.0)
		_text("%d g" % roundi((e.gesamt if e.has("je") else e.gramm) * (1.0 - pow(1.0 - hoch, 3.0))), B / 2, 520, 240, GELB, 1, 20)
		_text(("getrocknet, je Pflanze" if int(plan.pflanzen) > 1 and not e.has("je") else ("getrocknet" if int(plan.pflanzen) == 1 else "getrocknet: %s" % bericht.einzeln())) if _technik() == "" else "getrocknet, %d cm hoch statt %d cm" % [e.hoehe, ohne_hoch], B / 2, 590, 56, LEISE, 1, 10)
	if s > 1.3 + _halt() * 0.4:
		s -= _halt() * 0.4
		var mittel: float = e.get("mittel", e.gramm)
		var l := [["Dieser Grow, je Pflanze" if e.has("je") else "Dieser Grow", mittel, GELB], ["Üblich in Deutschland", 35.0, BLAU]]
		if _technik() != "":
			l[0][0] = "Mit LST" if _technik() == "lst" else "Mit Netz"
			l.insert(1, ["Frei gewachsen", ohne, Color("8fcf6d")])
		elif ohne > float(e.gramm) + 1.0: l.insert(1, ["Ohne den Fehler", ohne * mittel / maxf(e.gramm, 0.01), Color("8fcf6d")])
		var gr := 1.0
		for x in l: gr = maxf(gr, x[1])
		for i in l.size():
			var a := clampf((s - 1.3 - i * 0.35) / 0.5, 0.0, 1.0)
			var y := 710.0 + i * 118.0
			_text(l[i][0], 90, y, 56, _seh(PAPIER, a))
			_text("%d g" % roundi(l[i][1]), 990, y, 56, _seh(l[i][2], a), 2)
			_oben.draw_rect(Rect2(90, y + 18, 900, 30), _seh(Color("2b342e"), a))
			_oben.draw_rect(Rect2(90, y + 18, 900.0 * l[i][1] / gr * a, 30), _seh(l[i][2], a))
		_text("Median drinnen mit Lampe, Geisenheim 2025", 90, 1055, 40, _seh(LEISE, clampf((s - 2.0) / 0.4, 0.0, 1.0)), 0, 6)
	_figur(18, 1560, 4.0, GrowFigur.miene(e.was) if fmod(s, 1.0) > 0.45 else "redet")
	_blase(e.satz, T.ernte + 0.4, t)

const LEHRE := {"zuviel_wasser": ["Heb den Topf an.", "Erst gießen, wenn er leicht ist."], "durst": ["Heb den Topf an.", "Ist er leicht, braucht sie Wasser."], "zuviel_duenger": ["Erst wenig düngen.", "Braune Spitzen heißen: zu viel."],
	"zuwenig_duenger": ["Unten gelb?", "Dann fehlt ihr meistens Stickstoff."], "hitze": ["Miss an den Triebspitzen.", "Über 30 Grad kostet Ertrag."], "dunkel": ["Lang und dünn?", "Dann will sie mehr Licht."], "feucht": ["Blüte heißt: Luft trocken halten.", "Unter 55 % und in Bewegung."],
	"spinnmilben": ["Dreh jede Woche Blätter um.", "Helle Pünktchen sind Milben."], "blattlaeuse": ["Dreh jede Woche Blätter um.", "Klebrige Blätter sind Läuse."], "thripse": ["Dreh jede Woche Blätter um.", "Silbrige Kratzer sind Thripse."], "trauermuecken": ["Lass die Erde oben trocknen.", "Dann bleiben die Mücken weg."], "mehltau": ["Weißer Belag ist kein Staub.", "Blätter weg, Luft bewegen."]}
# Erste Zeile der Beschreibung: so, wie Leute danach suchen.
const SUCHE := {"zuviel_wasser": "Cannabis überwässert? Daran erkennst du es, und so rettest du die Pflanze.", "durst": "Cannabis lässt die Blätter hängen: zu wenig Wasser oder zu viel?", "zuviel_duenger": "Cannabis überdüngt: braune Blattspitzen und was dann hilft.",
	"zuwenig_duenger": "Gelbe Blätter unten an der Cannabispflanze: Stickstoffmangel erkennen.", "hitze": "Zu heiß im Growzelt: Was Hitze mit der Cannabispflanze macht.", "dunkel": "Cannabispflanze zu lang und dünn? Meist fehlt Licht.", "feucht": "Schimmel in der Cannabisblüte: Welche Luftfeuchtigkeit richtig ist.",
	"spinnmilben": "Spinnmilben an Cannabis erkennen und bekämpfen.", "blattlaeuse": "Blattläuse an Cannabis erkennen und loswerden.", "thripse": "Thripse an Cannabis: silbrige Blätter erkennen.", "trauermuecken": "Trauermücken im Growzelt: Woher sie kommen und was hilft.", "mehltau": "Weißer Belag auf Cannabisblättern: Mehltau erkennen."}
func _lehre() -> Array:
	if _technik() == "lst": return ["Biegen, solange es weich ist.", "Nach zwei Wochen ist es Holz."]
	if _technik() == "scrog": return ["Erst das Netz füllen.", "Dann auf Blüte umstellen."]
	var f := bericht.hauptfehler()
	return LEHRE[f.id] if not f.is_empty() else ["Gleichmäßig gießen und düngen.", "Mehr braucht sie nicht."]

func _schluss(t: float) -> void:
	var l := _lehre()
	_text("Merk dir", B / 2, 270, 64, LEISE, 1, 10)
	_text(l[0], B / 2, 400, _pass(l[0], 112, 980), PAPIER, 1, 16)
	if t - T.fazit > 0.6: _text(l[1], B / 2, 505, _pass(l[1], 84, 980), GELB, 1, 14)
	_figur(B / 2 - 96 * 4.0, 1540, 8.0, _spricht(t, T.fazit, l[0] + l[1]))

func _texte() -> void:
	var f := bericht.hauptfehler()
	var wer := GrowFigur.NAME
	var e := bericht.ende
	var l := _lehre()
	var h := _haken()
	var z := PackedStringArray(["INFOS IM BILD (Gesamtlänge %s Sekunden)" % zahl(gesamt), "Das sind nur die Fakten, die im Bild stehen. Kommentare machst du selbst dazu. Die Zeit sagt, wann der Text erscheint.", ""])
	z.append("%s s   %s. %s" % [zahl(0.0, 1).lpad(5), h[0], h[1]])
	for x in _saetze: z.append("%s s   %s" % [zahl(x.ab, 1).lpad(5), x.satz])
	z.append("%s s   %s" % [zahl(T.ernte, 1).lpad(5), "An Tag %d ist sie eingegangen.%s" % [e.tage, " Ohne den Fehler wären es etwa %d Gramm gewesen." % roundi(ohne) if ohne > 1.0 else ""] if e.wie == "tot" else "Nach %d Tagen: %d Gramm.%s Üblich sind in Deutschland etwa 35 je Pflanze." % [e.tage, roundi(e.gramm), " Frei gewachsen wären es %d Gramm bei %d statt %d cm Höhe." % [roundi(ohne), ohne_hoch, e.hoehe] if _technik() != "" else (" Ohne den Fehler wären es %d gewesen." % roundi(ohne) if ohne > e.gramm + 1.0 else "")]])
	z.append("%s s   %s %s" % [zahl(T.fazit, 1).lpad(5), l[0], l[1]])
	var thema: String = {"lst": "LST bei Cannabis: So wächst die Pflanze weiter, wenn du sie runterbindest.", "scrog": "Scrog bei Cannabis: So füllt eine einzige Pflanze das ganze Netz."}[_technik()] if _technik() != "" else SUCHE[f.id] if not f.is_empty() else "Cannabis anbauen, Woche für Woche: Was kommt raus?"
	z.append_array(["", "", "BESCHREIBUNG (zum Kopieren)", "", thema, "",
		"Die Pflanze im Video ist gerechnet: Licht, Wasser, Nährstoffe und Klima bestimmen Stunde für Stunde, wie sie wächst. %s ist eine erfundene Figur." % wer, "",
		"Was du mitnehmen kannst: %s %s" % [l[0], l[1]], "",
		"Vergleichszahl: Hobbygrower in Deutschland ernten drinnen mit Lampe im Mittel 35 g getrocknet je Pflanze (Median, Hochschule Geisenheim 2025, 159 Befragte, nicht repräsentativ).", "",
		"Welcher Fehler ist dir beim ersten Mal passiert?" if _technik() == "" else "Bindest du runter oder lässt du sie frei wachsen?", "", "#cannabis #homegrow #eigenanbau #growtagebuch #pflanzenwissen", "", "",
		"TEXT FÜR DAS TITELBILD", h[0] + ". " + h[1], "", "",
		"ALT-TEXT", "Pixel-Animation: %s baut eine Cannabispflanze an. Zeitraffer über %d Wochen mit Sprechblasen, am Ende das Ergebnis." % [wer, bericht.wochen.size()], "", "",
		"VOR DEM POSTEN", "- „Simulierter Grow“ muss im Bild bleiben, sonst halten es Leute für echt.", "- Im Post nichts verkaufen und keine Shops verlinken.", "- In Deutschland sind drei Pflanzen je Erwachsenem und 50 g zu Hause erlaubt."])
	beschreibung = "\n".join(z)
	if not von_hand: speichere("bericht_%d_text.txt" % nummer, z)
