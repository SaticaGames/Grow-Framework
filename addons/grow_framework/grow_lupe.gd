class_name GrowLupe
extends PanelContainer

# Die Lupe. Ohne sie weiß niemand, wann geerntet wird und ob Milben auf den Blättern sitzen.
#
# Zwei Ansichten:
#   Knospe           die Harzköpfe, vergrößert: klar, milchig oder bernstein
#   Blattunterseite  dort sitzen Spinnmilben, Thripse und ihre Eier
#
# Das Bild wird gezeichnet, nicht geladen. Es braucht keine Grafik.

static var BLATT: = Color("#3f6b2c")
static var BLATT_HELL: = Color("#59893d")
# Gezeichnet wird auf einer kleinen Fläche und dann ohne Weichzeichnen vergrößert.
# So passt die Lupe zum Pixel-Look. 1.0 gibt das alte, glatte Bild.
static var KORN: = 0.4
const FLAECHE: = Vector2(700, 640)

signal zu

var pflanze: GrowPflanze
var vergroesserung: = 60
var ansicht: = "knospe"
var schrift: = 0
var _bild: Control
var _links: VBoxContainer
var _seit: = 0.0


static func neu(p: GrowPflanze, gr: = 0) -> GrowLupe:
	var l: = GrowLupe.new()
	l.pflanze = p
	l.schrift = gr
	return l


func _ready() -> void:
	var s: = GrowStil.an()
	add_theme_stylebox_override("panel", s.fenster())
	custom_minimum_size = Vector2(1160, 0)
	var h: = s.reihe(24)
	add_child(h)
	_links = s.stapel(14)
	_links.custom_minimum_size.x = 390
	h.add_child(_links)
	var klein: = SubViewport.new()
	klein.size = Vector2i(FLAECHE * KORN)
	klein.disable_3d = true
	klein.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	klein.canvas_transform = Transform2D().scaled(Vector2(KORN, KORN))
	_bild = Control.new()
	_bild.size = FLAECHE
	_bild.clip_contents = true
	_bild.draw.connect(_zeichne)
	klein.add_child(_bild)
	var zeig: = TextureRect.new()
	zeig.texture = klein.get_texture()
	zeig.custom_minimum_size = FLAECHE
	zeig.stretch_mode = TextureRect.STRETCH_SCALE
	zeig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	zeig.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	zeig.add_child(klein)
	h.add_child(zeig)
	_auf()


func _auf() -> void:
	if not is_instance_valid(pflanze) or _links == null: return
	var s: = GrowStil.an()
	for c in _links.get_children():
		_links.remove_child(c)
		c.queue_free()
	var kopf: = s.flaeche(s.handeln, 14, 5)
	_links.add_child(kopf)
	var kr: = s.reihe()
	kopf.add_child(kr)
	kr.add_child(s.text(pflanze.sorte.name, s.handeln_schrift, 0, true))
	kr.add_child(s.text("Tag %d, %d-fach" % [maxi(1, int(pflanze.alter)), vergroesserung], s.handeln_schrift, 0, true, false))
	_links.add_child(s.titel(_kurz(), s.hell, roundi(s.groesse * 2.5), true))
	if ansicht == "knospe" and pflanze.bluete >= 0.45: _anteile(s)
	_links.add_child(s.text(_urteil(), s.hell, s.groesse + 1))
	_links.add_child(s.platz())
	for a in [["knospe", "Knospe"], ["blatt", "Blatt von unten"], ["erde", "Topfrand"]]:
		_links.add_child(s.knopf(a[1], func():
			ansicht = a[0]
			_auf(), "hell" if ansicht == a[0] else "still", 46))
	_links.add_child(s.knopf("Schließen", func(): zu.emit(), "still", 46))
	_bild.queue_redraw()


# Das Urteil in zwei, drei Worten. Darunter steht, woran man es sieht.
func _kurz() -> String:
	var p: = pflanze
	match ansicht:
		"knospe":
			if not p.lebt(): return "Eingegangen"
			var t: = p.trichom_anteile()
			if p.bluete < 0.45: return "Noch kein Harz"
			if float(t.bernstein) > 0.35 or p.bluete > 1.25: return "Fast zu spät"
			if p.bluete >= 1.0: return "Jetzt ernten"
			return "Bald so weit" if float(t.milchig) > 0.5 else "Noch warten"
		"blatt": return "Da sitzt etwas" if _urteil().find(": ") > 0 and not _urteil().begins_with("Nichts") else "Sieht sauber aus"
		_: return "Klatschnass" if p.nass > 0.8 else ("Feucht" if p.wasser > 55 else ("Abgetrocknet" if p.wasser > 25 else "Staubtrocken"))


func _anteile(s: GrowStil) -> void:
	var t: = pflanze.trichom_anteile()
	var teile: = [[float(t.klar), Color("#a9cfe6"), "klar, noch zu früh"], [float(t.milchig), Color("#f4f2e6"), "milchig, auf dem Höhepunkt"], [float(t.bernstein), Color("#c9811c"), "bernstein, wird schwerer"]]
	var k: = Control.new()
	k.custom_minimum_size.y = 34
	k.draw.connect(func():
		var x: = 0.0
		for e in teile:
			k.draw_rect(Rect2(roundf(x), 0, ceilf(k.size.x * e[0]), k.size.y), e[1])
			x += k.size.x * e[0])
	_links.add_child(k)
	for e in teile:
		var r: = s.reihe()
		_links.add_child(r)
		var f: = ColorRect.new()
		f.color = e[1]
		f.custom_minimum_size = Vector2(20, 20)
		f.size_flags_vertical = SIZE_SHRINK_CENTER
		r.add_child(f)
		r.add_child(s.text(e[2]))
		r.add_child(s.text("%d %%" % roundi(e[0] * 100.0), s.hell, 0, true, false))


func _urteil() -> String:
	var p: = pflanze
	match ansicht:
		"knospe":
			if p.bluete < 0.45: return "Noch kaum Harzköpfe. Zu früh, um etwas zu sehen."
			return "%s. Die Köpfe sind etwa %d µm groß." % [p.trichome(), roundi(GrowBiologie.kopf_groesse(p.bluete))]
		"blatt":
			var l: = []
			for id in p.befall:
				if not p.entdeckt.has(id) and float(p.befall[id].get("zahl", 0.0)) < 0.12: continue
				if GrowPlage.ARTEN[id].wo != "blatt": continue
				l.append("%s: %s" % [GrowPlage.ARTEN[id].name, _menge(float(p.befall[id].get("zahl", 0.0)))])
			if l.is_empty(): return "Nichts zu sehen. Das heißt nicht, dass nichts da ist: Unter 10 Tieren je Blatt findet man sie nur mit Geduld."
			return ", ".join(l) + ". Auch die Eier zählen: Die schlüpfen in ein paar Tagen."
		_:
			var l2: = []
			for id in p.befall:
				if GrowPlage.ARTEN[id].wo != "erde": continue
				if not p.entdeckt.has(id) and float(p.befall[id].get("zahl", 0.0)) < 0.12: continue
				l2.append("%s: %s" % [GrowPlage.ARTEN[id].name, _menge(float(p.befall[id].get("zahl", 0.0)))])
			var s: = "Erde ist %s." % ("klatschnass" if p.nass > 0.8 else ("feucht" if p.wasser > 55 else ("abgetrocknet" if p.wasser > 25 else "staubtrocken")))
			if p.salz > 0.5: s += " Am Rand sitzen weiße Salzränder."
			return s + ("  " + ", ".join(l2) if not l2.is_empty() else "")


func _menge(z: float) -> String:
	if z < 0.05: return "einzelne"
	if z < 0.15: return "ein paar"
	if z < 0.35: return "deutlich zu viele"
	if z < 0.6: return "überall"
	return "die Pflanze ist voll davon"


# --- Zeichnen ------------------------------------------------------------------
func _zeichne() -> void:
	if not is_instance_valid(pflanze): return
	var g: = _bild.size
	_bild.draw_rect(Rect2(Vector2.ZERO, g), GrowStil.an().tief)
	# Der runde Ausschnitt der Lupe.
	var mitte: = g * 0.5
	var r: = minf(g.x, g.y) * 0.47
	match ansicht:
		"knospe": _knospe(mitte, r)
		"blatt": _blatt(mitte, r)
		_: _erde(mitte, r)
	# Rand abdunkeln, damit es wie durch ein Okular aussieht.
	for i in 64:
		var a0: = TAU * i / 64.0
		var a1: = TAU * (i + 1) / 64.0
		_bild.draw_colored_polygon(PackedVector2Array([mitte + Vector2(cos(a0), sin(a0)) * r, mitte + Vector2(cos(a1), sin(a1)) * r,
			mitte + Vector2(cos(a1), sin(a1)) * r * 2.2, mitte + Vector2(cos(a0), sin(a0)) * r * 2.2]), GrowStil.an().tief)
	_bild.draw_arc(mitte, r, 0, TAU, 72, GrowStil.an().feld, 8.0)


func _knospe(mitte: Vector2, r: float) -> void:
	var p: = pflanze
	var rng: = RandomNumberGenerator.new()
	rng.seed = p.saat
	var t: = p.trichom_anteile()
	var reife: = clampf(p.bluete, 0.0, 1.3)
	# Blütenblatt als Untergrund.
	_bild.draw_circle(mitte, r, Color("#24401c"))
	for i in 26:
		var w: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r
		var pos: = mitte + Vector2(cos(w), sin(w)) * d
		_bild.draw_colored_polygon(PackedVector2Array([pos + Vector2(-26, -8), pos + Vector2(24, -16), pos + Vector2(30, 10), pos + Vector2(-18, 14)]),
			Color("#2e5422").lerp(Color("#6a3a52"), 0.35 if GrowGenetik.lila(p.genom) and reife > 0.8 else 0.0))
	# Narben, die mit der Reife braun werden.
	for i in 9:
		var w: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r * 0.85
		var pos: = mitte + Vector2(cos(w), sin(w)) * d
		var farbe: = Color("#f2efe6").lerp(Color("#9a5a28"), clampf((reife - 0.55) * 1.6, 0.0, 1.0))
		_bild.draw_line(pos, pos + Vector2(cos(w) * 34, sin(w) * 34), farbe, 2.5)
	# Die Harzköpfe. Anzahl und Größe hängen an Reife und Harzmenge.
	if p.bluete < 0.35: return
	var menge: = int(GrowBiologie.harz_menge(p.bluete) * 130.0 * clampf(p.gen("harz") / maxf(p.sorte.harz, 0.01), 0.5, 1.6))
	var kopf: = GrowBiologie.kopf_groesse(p.bluete)
	var groesse: = kopf / 76.0 * (r * 0.055) * (vergroesserung / 60.0)
	var krank: = GrowSeuche.faktor(p.infekt, "harz")
	menge = int(menge * krank)
	for i in menge:
		var w: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r * 0.93
		var pos: = mitte + Vector2(cos(w), sin(w)) * d
		var s: = groesse * rng.randf_range(0.75, 1.25) * krank
		# Stiel
		_bild.draw_line(pos, pos - Vector2(0, s * 1.9), Color("#cfd8c0", 0.55), maxf(1.0, s * 0.3))
		var k: = pos - Vector2(0, s * 2.4)
		# Farbe nach Anteilen: klar, milchig, bernstein
		var x: = rng.randf()
		var f: Color
		if x < float(t.klar): f = Color("#cfe6f2", 0.85)
		elif x < float(t.klar) + float(t.milchig): f = Color("#f3f0e2", 0.95)
		else: f = Color("#c08a2e", 0.95)
		_bild.draw_circle(k, s, f)
		_bild.draw_circle(k - Vector2(s * 0.3, s * 0.3), s * 0.35, Color(1, 1, 1, 0.45))
	# Mehltau legt sich als Staub darüber.
	if p.mehltau > 0.05:
		for i in int(p.mehltau * 60.0):
			var w: = rng.randf() * TAU
			var d: = sqrt(rng.randf()) * r * 0.9
			_bild.draw_circle(mitte + Vector2(cos(w), sin(w)) * d, r * 0.04, Color(1, 1, 1, 0.5))


func _blatt(mitte: Vector2, r: float) -> void:
	var p: = pflanze
	var rng: = RandomNumberGenerator.new()
	rng.seed = p.saat + 7
	_bild.draw_circle(mitte, r, BLATT)
	# Blattadern: eine Mittelrippe, davon gehen die Seitenadern ab.
	var unten: = mitte + Vector2(0, r)
	_bild.draw_line(unten, mitte - Vector2(0, r), BLATT_HELL, 4.0)
	for i in 9:
		var t: = 0.1 + i * 0.1
		var y: = mitte.y + r - 2.0 * r * t
		for seite in [-1.0, 1.0]:
			var lang: = r * 0.85 * sin(t * PI) 
			_bild.draw_line(Vector2(mitte.x, y), Vector2(mitte.x + seite * lang, y - lang * 0.55), BLATT_HELL, 2.0)
	# Saugschäden: helle Punkte, wo die Tiere gesaugt haben.
	var milben: float = p.befall.get("spinnmilben", {}).get("zahl", 0.0)
	var thripse: float = p.befall.get("thripse", {}).get("zahl", 0.0)
	var laeuse: float = p.befall.get("blattlaeuse", {}).get("zahl", 0.0)
	for i in int((milben + thripse) * 220.0):
		var w: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r * 0.95
		_bild.draw_circle(mitte + Vector2(cos(w), sin(w)) * d, 2.0, Color("#d8dba0", 0.8))
	# Die Tiere selbst.
	for i in int(milben * 45.0):
		var w: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r * 0.9
		var pos: = mitte + Vector2(cos(w), sin(w)) * d
		_bild.draw_circle(pos, 6.0, Color("#a8873f"))
		_bild.draw_circle(pos + Vector2(-2.0, -1.4), 2.0, Color("#3a2c14"))
		_bild.draw_circle(pos + Vector2(2.0, -1.4), 2.0, Color("#3a2c14"))
		for b in 6:
			var bw: = -1.2 + b * 0.48
			_bild.draw_line(pos, pos + Vector2(cos(bw) * 9.0, sin(bw) * 9.0 * (1.0 if b % 2 == 0 else -1.0)), Color("#7a6230"), 1.3)
	# Eier: kleine Perlen, die man leicht übersieht.
	var eier: float = p.befall.get("spinnmilben", {}).get("eier", 0.0)
	for i in int(eier * 90.0):
		var w: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r * 0.9
		_bild.draw_circle(mitte + Vector2(cos(w), sin(w)) * d, 2.2, Color("#e8e4cf", 0.9))
	for i in int(thripse * 30.0):
		var w: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r * 0.85
		var pos: = mitte + Vector2(cos(w), sin(w)) * d
		_bild.draw_colored_polygon(PackedVector2Array([pos + Vector2(-8, -2), pos + Vector2(8, -3), pos + Vector2(8, 3), pos + Vector2(-8, 2)]), Color("#3b2f1c"))
	for i in int(laeuse * 25.0):
		var w: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r * 0.85
		var pos: = mitte + Vector2(cos(w), sin(w)) * d
		_bild.draw_circle(pos, 6.0, Color("#86a34a"))
		_bild.draw_line(pos + Vector2(2, -4), pos + Vector2(7, -8), Color("#5d7232"), 1.4)
	# Gespinst bei starkem Milbenbefall.
	if milben > 0.3:
		for i in 18:
			var a: = rng.randf() * TAU
			var b: = a + rng.randf_range(0.6, 2.4)
			_bild.draw_line(mitte + Vector2(cos(a), sin(a)) * r * 0.9, mitte + Vector2(cos(b), sin(b)) * r * 0.9, Color(1, 1, 1, 0.22), 1.5)
	# Nützlinge, wenn welche ausgebracht wurden.
	for art in p.helfer:
		for i in int(float(p.helfer[art].get("zahl", 0.0)) * 6.0):
			var w: = rng.randf() * TAU
			var d: = sqrt(rng.randf()) * r * 0.8
			var pos: = mitte + Vector2(cos(w), sin(w)) * d
			_bild.draw_circle(pos, 6.0, Color("#c8502e") if art == "marienkaefer" else Color("#d8a93a"))


func _erde(mitte: Vector2, r: float) -> void:
	var p: = pflanze
	var rng: = RandomNumberGenerator.new()
	rng.seed = p.saat + 13
	var f: = p.substrat.farbe.darkened(clampf(p.wasser / 100.0, 0, 1) * 0.5)
	_bild.draw_circle(mitte, r, Color(clampf(f.r, 0, 1) * 0.55 + 0.12, clampf(f.g, 0, 1) * 0.5 + 0.1, clampf(f.b, 0, 1) * 0.45 + 0.08))
	for i in 240:
		var w: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r
		_bild.draw_circle(mitte + Vector2(cos(w), sin(w)) * d, rng.randf_range(2.0, 7.0), Color(0, 0, 0, 0.18))
	if p.salz > 0.4:
		for i in int(p.salz * 50.0):
			var w: = rng.randf() * TAU
			_bild.draw_circle(mitte + Vector2(cos(w), sin(w)) * r * rng.randf_range(0.8, 0.98), rng.randf_range(2.0, 5.0), Color(1, 1, 1, 0.5))
	var muecken: float = p.befall.get("trauermuecken", {}).get("zahl", 0.0)
	for i in int(muecken * 40.0):
		var w: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r * 0.9
		var pos: = mitte + Vector2(cos(w), sin(w)) * d
		_bild.draw_circle(pos, 3.0, Color("#1b1b20"))
		_bild.draw_line(pos, pos + Vector2(9, -5), Color("#55555f", 0.8), 1.2)
	var wurzel: float = p.befall.get("wurzellaeuse", {}).get("zahl", 0.0)
	for i in int(wurzel * 35.0):
		var w: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r * 0.92
		_bild.draw_circle(mitte + Vector2(cos(w), sin(w)) * d, 4.0, Color("#e4e0cc", 0.85))
	if p.faeule > 0.1:
		for i in int(p.faeule * 30.0):
			var w: = rng.randf() * TAU
			var d: = sqrt(rng.randf()) * r * 0.7
			_bild.draw_circle(mitte + Vector2(cos(w), sin(w)) * d, 6.0, Color("#6a4a22", 0.7))


func _process(_d: float) -> void:
	if not is_instance_valid(pflanze): return
	_seit += _d
	if _seit < 0.5: return
	_seit = 0.0
	_bild.queue_redraw()
