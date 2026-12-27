class_name FilmErnte
extends FilmHasch
# Vorlage "Wann ist sie reif?": Harzköpfe von klar über milchig zu bernstein.
# Anteile und THC-Kurve kommen aus GrowBiologie.trichome() und GrowBiologie.thc().
# Belegt ist die Reihenfolge der Farben (Sutton, Punja & Hamarneh 2023; Punja u.a. 2023) und
# dass braune Köpfe weniger THC haben (Mahlberg & Kim 2004). Der genaue Tag ist je Sorte anders.

const STUDIEN := "Sutton u.a. 2023, Punja u.a. 2023"
const F_KLAR := Color("a9d3dc")
const F_MILCH := Color("f1ead2")
const F_BERN := Color("f0963a")
var _x := 0.5

func _ready() -> void:
	_rng.seed = saat
	GrowZeit.laeuft = false
	T = {"haken": 0.0, "klar": 3.0, "milch": 6.8, "bern": 10.8, "kurve": 14.8, "fazit": 18.6}
	gesamt = 22.0
	for k in T: T[k] *= dehnung
	gesamt *= dehnung
	_fenster_auf()
	var g := Node3D.new()
	_vp.add_child(g)
	_baue_feld(g)
	_kopf_stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	_kopf_stoff.rim_enabled = true
	_kopf_stoff.rim = 0.5
	# Reihenfolge, in der die Köpfe reifen. Gleichmäßig verteilt, damit die Anteile stimmen.
	var reihe := range(_dr.size())
	for i in range(reihe.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var t: int = reihe[i]; reihe[i] = reihe[j]; reihe[j] = t
	for i in _dr.size(): _dr[i]["rang"] = (float(reihe[i]) + 0.5) / _dr.size()
	_fenster_zu()
	_texte()
	_regie()

# Farbe eines Kopfes mit diesem Rang. Übergänge sind weich, sonst schaltet er wie eine Ampel.
func _kopf_farbe(rang: float, a: Dictionary) -> Color:
	var bern := smoothstep(-0.05, 0.05, a.bernstein - rang)
	var milch := smoothstep(-0.07, 0.07, a.bernstein + a.milchig - rang)
	if a.klar <= 0.001: milch = 1.0
	if a.bernstein <= 0.001: bern = 0.0
	var c := Color(0.62, 0.78, 0.80, 0.34).lerp(Color(0.60, 0.57, 0.47, 1.0), milch)
	return c.lerp(Color(0.72, 0.34, 0.08, 1.0), bern)

func _regie() -> void:
	var t := zeit()
	# Reife: 1.0 ist der übliche Erntezeitpunkt der Sorte.
	if t < T.klar: _x = 0.98
	elif t < T.milch: _x = lerpf(0.48, 0.66, _sanft(T.klar, T.milch, t))
	elif t < T.bern: _x = lerpf(0.66, 1.05, _sanft(T.milch, T.milch + 2.6 * dehnung, t))
	elif t < T.kurve: _x = lerpf(1.05, 1.55, _sanft(T.bern, T.bern + 2.8 * dehnung, t))
	else: _x = 1.0
	var a := GrowBiologie.trichome(_x)
	for i in _dr.size():
		var k: Dictionary = _dr[i]
		var q: Vector3 = k.o
		# Reife Köpfe sind größer, siehe GrowBiologie.kopf_groesse().
		var r: float = k.r * GrowBiologie.kopf_groesse(_x) / 86.0
		q -= k.ri * (k.r - r)   # kleine Köpfe sitzen sonst nicht auf dem Stiel
		if t > T.bern and t < T.kurve and k.rang < 0.10:
			var s: float = (t - T.bern) / dehnung - 2.0 - float(k.ab) * 1.6
			if s > 0.0: q += k.v * s * 0.6 + Vector3(0, -1.9 * s * s, 0)
		_dr_kopf.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * r), q))
		_dr_kopf.set_instance_color(i, _kopf_farbe(k.rang, a))
	var c := _kopf_farbe(0.22, a)
	_huelle.albedo_color = Color(c.r, c.g, c.b, lerpf(0.26, 0.93, inverse_lerp(0.34, 1.0, c.a)))
	_held_kopf.scale = Vector3.ONE * GrowBiologie.kopf_groesse(_x) / 86.0
	var ho: Vector3 = _held.o
	_held_kopf.position = ho - Vector3(0, 0.175 * (1.0 - _held_kopf.scale.y), 0)
	var nah := _sanft(T.klar - 0.4, T.klar + 0.8, t)
	var dreh := sin(t * 0.35) * 0.35
	var o := Vector3(-0.4 + t * 0.1, 0.95, 4.0).lerp(ho + Vector3(dreh, 0.22, 2.05), nah)
	var z := Vector3(0, 0.40, 0.6).lerp(ho + Vector3(0, -0.12, 0), nah)
	_seh_auf(o, z)
	_mat.set_shader_parameter("dunkel", _sanft(T.kurve - 0.1, T.kurve + 0.5, t) * 0.80)
	_oben.queue_redraw()

func _male() -> void:
	var t := zeit()
	var o := _seh(GRUND, 0.88)
	var m := _seh(GRUND, 0.60)
	var u := _seh(GRUND, 0.0)
	_oben.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(B, 0), Vector2(B, 400), Vector2(0, 400)]), PackedColorArray([o, o, m, m]))
	_oben.draw_polygon(PackedVector2Array([Vector2(0, 400), Vector2(B, 400), Vector2(B, 640), Vector2(0, 640)]), PackedColorArray([m, m, u, u]))
	if name_im_bild != "": _text(name_im_bild, B / 2, 160, 44, LEISE, 1, 6)
	if t < T.klar:
		_text("CANNABIS ERNTEN", B / 2, 246, 46, GELB, 1, 8)
		_text("Wann ist sie reif?", B / 2, 355, 128, PAPIER, 1, 16)
		if t > 0.8: _text("Schau auf die Harzköpfe.", B / 2, 455, 84, GELB, 1, 14)
	elif t < T.milch:
		_text("Klar: unreif", B / 2, 310, 136, F_KLAR, 1, 16)
		_text("Das Harz wird noch gebildet.", B / 2, 405, 70, PAPIER, 1, 12)
		_anteile()
	elif t < T.bern:
		_text("Milchig: reif", B / 2, 310, 136, F_MILCH, 1, 16)
		if t > T.milch + 1.2 * dehnung: _text("Die Köpfe sind voll mit Harz.", B / 2, 405, 70, PAPIER, 1, 12)
		_anteile()
	elif t < T.kurve:
		_text("Bernstein: überreif", B / 2, 310, 122, F_BERN, 1, 16)
		if t > T.bern + 1.0 * dehnung: _text("Alte Köpfe haben weniger THC.", B / 2, 405, 70, PAPIER, 1, 12)
		_anteile()
	else: _kurve_und_fazit(t)

func _anteile() -> void:
	var a := GrowBiologie.trichome(_x)
	var x := 80.0
	var y := 1440.0
	_oben.draw_rect(Rect2(60, y - 84, 960, 176), _seh(GRUND, 0.86))
	_text("So viele Köpfe sind", 80, y - 34, 44, LEISE)
	for k in [["klar", F_KLAR], ["milchig", F_MILCH], ["bernstein", F_BERN]]:
		var b: float = 920.0 * float(a[k[0]])
		if b < 1.0: continue
		_oben.draw_rect(Rect2(x, y - 12, b, 46), k[1])
		var n := "%d %% %s" % [int(roundf(float(a[k[0]]) * 100.0)), {"klar": "klar", "milchig": "milchig", "bernstein": "Bernstein"}[k[0]]]
		if b > _breit(n, 40) + 10.0: _text(n, x + b * 0.5, y + 74, 40, k[1], 1)
		x += b

func _kurve_und_fazit(t: float) -> void:
	var s: float = (t - T.kurve) / dehnung
	var schluss: float = (t - T.fazit) / dehnung
	if schluss < 0.0:
		_text("So läuft die Reife ab", B / 2, 320, 104, PAPIER, 1, 14)
	else:
		_text("Die Farbe zeigt die Reife.", B / 2, 320, 92, PAPIER, 1, 14)
		_text("Der Tag hängt von der Sorte ab.", B / 2, 420, 76, GELB, 1, 14)
	var r := Rect2(80, 640, 920, 520)
	var bis := clampf(s / 2.6, 0.0, 1.0)
	const X0 := 0.45
	const X1 := 1.6
	var n := 116
	var br := r.size.x / n
	for i in int(n * bis):
		var a := GrowBiologie.trichome(lerpf(X0, X1, (i + 0.5) / n))
		var y := r.end.y
		for k in [["bernstein", F_BERN], ["milchig", F_MILCH], ["klar", F_KLAR]]:
			var h: float = r.size.y * float(a[k[0]])
			_oben.draw_rect(Rect2(r.position.x + i * br, y - h, br + 0.6, h), (k[1] as Color).darkened(0.32))
			y -= h
	var pk := PackedVector2Array()
	for i in int(n * bis) + 1:
		var x := lerpf(X0, X1, float(i) / n)
		pk.append(Vector2(r.position.x + i * br, r.end.y - r.size.y * 0.94 * GrowBiologie.thc(x)))
	if pk.size() > 1:
		_oben.draw_polyline(pk, GRUND, 22.0)
		_oben.draw_polyline(pk, ROT, 10.0)
		var e := pk[pk.size() - 1]
		_oben.draw_rect(Rect2(e - Vector2(12, 12), Vector2(24, 24)), ROT)
	_text("früh", r.position.x, r.end.y + 48, 44, LEISE)
	_text("spät", r.end.x, r.end.y + 48, 44, LEISE, 2)
	if bis > 0.2: _text("klar", 130, 720, 60, GRUND)
	if bis > 0.62: _text("milchig", 520, 800, 60, GRUND)
	if bis > 0.97: _text("Bernstein", 760, 1120, 60, GRUND)
	_oben.draw_rect(Rect2(80, 1262, 60, 14), ROT)
	_text("THC-Gehalt", 160, 1284, 54, ROT)
	_text("Kurven: Rechenmodell, keine Messung", 80, 1420, 44, LEISE)
	_text("Farbfolge: " + STUDIEN, 80, 1478, 40, LEISE)
	_text("THC in alten Köpfen: Mahlberg & Kim 2004", 80, 1532, 40, LEISE)

func _texte() -> void:
	var z := PackedStringArray(["SPRECHTEXT (Gesamtlänge %s Sekunden)" % zahl(gesamt), "Fang bei jeder Zeile zur angegebenen Zeit an.", ""])
	for s in [
		[T.haken, "Wann ist Cannabis reif? Schau dir die Harzköpfe an."],
		[T.klar, "Sind sie klar wie Glas, ist die Pflanze noch nicht so weit."],
		[T.milch, "Werden sie milchig, sind sie reif und voll mit Harz."],
		[T.bern, "Bernstein heißt: überreif. In alten Köpfen steckt weniger THC."],
		[T.kurve, "Das passiert nicht auf einmal, sondern Kopf für Kopf."],
		[T.fazit, "Der genaue Tag ist bei jeder Sorte anders."]]: z.append("%s s   %s" % [zahl(s[0], 1).lpad(5), s[1]])
	z.append_array(["", "", "BESCHREIBUNG (zum Kopieren)", "", "Wann ist Cannabis reif? Die Farbe der Trichome zeigt es: klar, milchig, Bernstein.", "",
		"Trichome sind die Harzdrüsen der Cannabisblüte. Ihre Köpfe sind erst klar, dann milchig und am Ende bernsteinfarben. Braune, alte Köpfe enthalten weniger THC. Das läuft nicht bei allen gleichzeitig ab, deshalb findet man auf einer Blüte immer mehrere Farben.", "",
		"Was offen ist: An welchem Tag das passiert, ist je Sorte verschieden. Auch Hitze und Trockenheit können Köpfe früh braun werden lassen. Die Kurven im Video sind ein Rechenmodell, keine Messung.", "",
		"Quellen: Sutton, Punja & Hamarneh 2023 (Smart Agricultural Technology), Punja u.a. 2023 (Journal of Cannabis Research), Mahlberg & Kim 2004.", "",
		"Welche Farbe hattest du schon unter der Lupe?", "", "#cannabis #trichome #harzdrüsen #pflanzenwissenschaft #homegrow", "", "",
		"TEXT FÜR DAS TITELBILD", "Klar, milchig, Bernstein: Wann ist sie reif?", "", "",
		"ALT-TEXT", "Animation: Harzköpfe einer Cannabisblüte wechseln die Farbe von klar über milchig zu Bernstein, dazu Kurven für Reife und THC-Gehalt.", "", "",
		"VOR DEM POSTEN", "- Nichts zur Wirkung versprechen. Aussagen wie \"Bernstein macht müde\" sind nicht gut belegt.", "- Nichts verkaufen, keine Shops verlinken."])
	speichere("ernte_text.txt", z)
