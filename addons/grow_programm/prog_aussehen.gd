class_name ProgAussehen
# Das ganze Aussehen vom Grow-Programm an einer Stelle: Farben, Schrift, Maße, Kästen, Knöpfe, Symbole.
# Wer das Programm umgestaltet, ändert nur diese Datei. Anleitung: UI.md im gleichen Ordner.

# --- Stile ------------------------------------------------------------------------------
# Der Nutzer wechselt den Stil in der Übersicht. Ein neuer Stil ist ein neuer Eintrag hier.
# GELB, BLAU, ROT und GRUEN sind Schriftfarben und haben auf GRUND und FELD mindestens 4,5 zu 1.
const STILE := {
	"nacht": {"name": "Nacht",
		"GRUND": "161b52", "LEISTE": "0f133d", "LEISTE_AN": "232b7a", "LEISTE_SCHRIFT": "fff6ea", "LEISTE_LEISE": "a9b1ea", "WAHL_LEISTE": "ffcf3f",
		"WAHL_LEISTE_SCHRIFT": "1a1a3a", "LEISTE_EILIG": "ff9f86", "FELD": "262f86", "FELD2": "3a45a8", "KOPF": "333ea0", "KOPF_SCHRIFT": "ffffff",
		"RAND": "0f133d", "SOCKEL": "0b0e2e", "EINGABE": "1a2064", "SPUR": "151a50", "PUNKTE": false, "PAPIER": "fff6ea",
		"LEISE": "c0c6f2", "GELB": "ffcf3f", "BLAU": "7fd4ff", "ROT": "ffa08a", "GRUEN": "93e68c", "K_BLATT": "48a132",
		"K_STIEL": "ed9ac1", "K_BLUETE": "f8d05c", "K_WURZEL": "a76ef8", "WICHTIG": "ffcf3f", "WICHTIG_HELL": "fff0a8", "WICHTIG_TIEF": "d99a1c", "WICHTIG_RAND": "0b0e2e",
		"WICHTIG_SCHRIFT": "1a1a3a", "WAHL": "fff6ea", "WAHL_RAND": "0b0e2e", "WAHL_SCHRIFT": "1a1a3a", "REGLER": "e0634a", "GRIFF": "fff6ea",
		"GRIFF_RAND": "0b0e2e"},
	"tag": {"name": "Tag",
		"GRUND": "cfe2d3", "LEISTE": "1d4a34", "LEISTE_AN": "2c6549", "LEISTE_SCHRIFT": "f4fbf2", "LEISTE_LEISE": "a5cdb4", "WAHL_LEISTE": "ffc93c",
		"WAHL_LEISTE_SCHRIFT": "17281d", "LEISTE_EILIG": "ffb09a", "FELD": "f8fcf5", "FELD2": "dcebdd", "KOPF": "e2efdf", "KOPF_SCHRIFT": "143524",
		"RAND": "5f8f73", "SOCKEL": "86ad95", "EINGABE": "ffffff", "SPUR": "c3d8c8", "PUNKTE": false, "PAPIER": "17281d",
		"LEISE": "4a6052", "GELB": "875400", "BLAU": "1c5c9e", "ROT": "b0281c", "GRUEN": "1f7032", "K_BLATT": "186100",
		"K_STIEL": "ca358b", "K_BLUETE": "cb8315", "K_WURZEL": "317cf8", "WICHTIG": "ffc93c", "WICHTIG_HELL": "fff0b0", "WICHTIG_TIEF": "e39f16", "WICHTIG_RAND": "6b4a08",
		"WICHTIG_SCHRIFT": "17281d", "WAHL": "2b7350", "WAHL_RAND": "143524", "WAHL_SCHRIFT": "ffffff", "REGLER": "3f9a63", "GRIFF": "ffffff",
		"GRIFF_RAND": "2b5a41"},
	"geraet": {"name": "Klimagerät",
		"GRUND": "b4c394", "LEISTE": "2b2c31", "LEISTE_AN": "3f4148", "LEISTE_SCHRIFT": "eceade", "LEISTE_LEISE": "a9aab0", "WAHL_LEISTE": "f28c28",
		"WAHL_LEISTE_SCHRIFT": "1c1408", "LEISTE_EILIG": "ff9a78", "FELD": "c3d1a4", "FELD2": "a7b786", "KOPF": "222a18", "KOPF_SCHRIFT": "d5e2b6",
		"RAND": "222a18", "SOCKEL": "8b9b6c", "EINGABE": "cddaaf", "SPUR": "98a878", "PUNKTE": true, "PAPIER": "1b2212",
		"LEISE": "3a4529", "GELB": "6e2f00", "BLAU": "153f74", "ROT": "8c1010", "GRUEN": "1a4f18", "K_BLATT": "0b4200",
		"K_STIEL": "a7016d", "K_BLUETE": "996f18", "K_WURZEL": "4f42c9", "WICHTIG": "f28c28", "WICHTIG_HELL": "ffc27a", "WICHTIG_TIEF": "c96a10", "WICHTIG_RAND": "222a18",
		"WICHTIG_SCHRIFT": "1c1408", "WAHL": "222a18", "WAHL_RAND": "222a18", "WAHL_SCHRIFT": "d5e2b6", "REGLER": "222a18", "GRIFF": "f28c28",
		"GRIFF_RAND": "222a18"},
}
static var jetzt := "nacht"
static var GRUND := Color("161b52")           # Hintergrund
static var LEISTE := Color("0f133d")          # Seitenleiste am PC, Leiste unten am Handy
static var LEISTE_AN := Color("232b7a")
static var LEISTE_SCHRIFT := Color("fff6ea")
static var LEISTE_LEISE := Color("a9b1ea")
static var WAHL_LEISTE := Color("ffcf3f")
static var WAHL_LEISTE_SCHRIFT := Color("1a1a3a")
static var LEISTE_EILIG := Color("ff9f86")    # Pflanze braucht heute etwas
static var FELD := Color("262f86")            # Kasten
static var FELD2 := Color("3a45a8")           # stiller Knopf, leere Spur in Balken
static var KOPF := Color("333ea0")            # Streifen hinter der Überschrift
static var KOPF_SCHRIFT := Color("ffffff")
static var RAND := Color("0f133d")            # Pixelrand
static var SOCKEL := Color("0b0e2e")          # Kante unter Kästen und Knöpfen
static var EINGABE := Color("1a2064")
static var SPUR := Color("151a50")
static var PUNKTE := false                    # Displayraster in den Kästen
static var PAPIER := Color("fff6ea")          # Schrift
static var LEISE := Color("c0c6f2")           # Nebentext
static var GELB := Color("ffcf3f")            # Ergebnis, bald fällig
static var BLAU := Color("7fd4ff")            # Vergleichswert
static var ROT := Color("ffa08a")             # Fehler, dringend
static var GRUEN := Color("93e68c")           # gut, erledigt
# Kurven. Diese vier sind für jeden Stil ausgerechnet: Auch wer Rot und Grün schlecht trennt, hält sie auf
# EINGABE auseinander. Nicht nach Gefühl ändern, siehe UI.md.
static var K_BLUETE := Color("f8d05c")
static var K_BLATT := Color("48a132")
static var K_STIEL := Color("ed9ac1")
static var K_WURZEL := Color("a76ef8")
static var WICHTIG := Color("ffcf3f")         # der eine wichtigste Knopf
static var WICHTIG_HELL := Color("fff0a8")
static var WICHTIG_TIEF := Color("d99a1c")
static var WICHTIG_RAND := Color("0b0e2e")
static var WICHTIG_SCHRIFT := Color("1a1a3a")
static var WAHL := Color("fff6ea")            # gewählt
static var WAHL_RAND := Color("0b0e2e")
static var WAHL_SCHRIFT := Color("1a1a3a")
static var REGLER := Color("e0634a")          # gefüllter Teil vom Regler
static var GRIFF := Color("fff6ea")
static var GRIFF_RAND := Color("0b0e2e")

# Stil wechseln. Danach muss sich die Oberfläche neu aufbauen, siehe programm.gd.
static func setze(id: String) -> void:
	jetzt = id if STILE.has(id) else "nacht"
	var p: Dictionary = STILE[jetzt]
	GRUND = Color(p.GRUND)
	LEISTE = Color(p.LEISTE)
	LEISTE_AN = Color(p.LEISTE_AN)
	LEISTE_SCHRIFT = Color(p.LEISTE_SCHRIFT)
	LEISTE_LEISE = Color(p.LEISTE_LEISE)
	WAHL_LEISTE = Color(p.WAHL_LEISTE)
	WAHL_LEISTE_SCHRIFT = Color(p.WAHL_LEISTE_SCHRIFT)
	LEISTE_EILIG = Color(p.LEISTE_EILIG)
	FELD = Color(p.FELD)
	FELD2 = Color(p.FELD2)
	KOPF = Color(p.KOPF)
	KOPF_SCHRIFT = Color(p.KOPF_SCHRIFT)
	RAND = Color(p.RAND)
	SOCKEL = Color(p.SOCKEL)
	EINGABE = Color(p.EINGABE)
	SPUR = Color(p.SPUR)
	PUNKTE = p.PUNKTE
	PAPIER = Color(p.PAPIER)
	LEISE = Color(p.LEISE)
	GELB = Color(p.GELB)
	BLAU = Color(p.BLAU)
	ROT = Color(p.ROT)
	GRUEN = Color(p.GRUEN)
	K_BLATT = Color(p.K_BLATT)
	K_STIEL = Color(p.K_STIEL)
	K_BLUETE = Color(p.K_BLUETE)
	K_WURZEL = Color(p.K_WURZEL)
	WICHTIG = Color(p.WICHTIG)
	WICHTIG_HELL = Color(p.WICHTIG_HELL)
	WICHTIG_TIEF = Color(p.WICHTIG_TIEF)
	WICHTIG_RAND = Color(p.WICHTIG_RAND)
	WICHTIG_SCHRIFT = Color(p.WICHTIG_SCHRIFT)
	WAHL = Color(p.WAHL)
	WAHL_RAND = Color(p.WAHL_RAND)
	WAHL_SCHRIFT = Color(p.WAHL_SCHRIFT)
	REGLER = Color(p.REGLER)
	GRIFF = Color(p.GRIFF)
	GRIFF_RAND = Color(p.GRIFF_RAND)
	_griff = null
	ProgBlick.hole_farben()

# --- Schrift und Maße --------------------------------------------------------------------
const SCHRIFT := "res://schrift/jersey-15.ttf"
const TEXT := 24
const TITEL := 42
const KASTENTITEL := 28
const ERGEBNIS := 36
const KLEIN := 20
const LINIE := 4.0
const LUFT := 14
const RAND_HANDY := 14
const RAND_PC := 28
const H_KNOPF := [58, 46]
const H_FELD := [62, 46]
const H_REGLER := [46, 32]
const BEZUG_HANDY := Vector2i(540, 960)
const BEZUG_PC := Vector2i(1760, 990)
const PC_KLEINSTE := 0.7
const PC_GROESSTE := 1.2
const PC_AB := 1180
const LEISTE_BREIT := 250
const SPALTE_MIN := 420
const INHALT_MAX := 1960

# --- Pixelkästen ------------------------------------------------------------------------
# Ein Bild aus wenigen Zellen, jede Z Einheiten groß. Die Ecken fehlen, das macht die Pixelform.
const Z := 3
static var _lager := {}
static func pixel(fuell: Color, rand: Color, hell: Color, dunkel: Color, sockel: Color, tief := 0, punkte := false) -> StyleBoxTexture:
	var k := [fuell, rand, hell, dunkel, sockel, tief, punkte]
	if _lager.has(k): return _lager[k].duplicate()
	var n := 12
	var i := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var u := n - tief            # hier endet der Kasten, darunter liegt der Sockel
	for y in n:
		for x in n:
			var f := fuell
			if y >= u: f = sockel
			elif y == u - 1 or y == 0 or x == 0 or x == n - 1: f = rand
			elif y == 1 or x == 1: f = hell
			elif y == u - 2 or x == n - 2: f = dunkel
			elif punkte and x % 2 == 0 and y % 2 == 0: f = fuell.darkened(0.035)
			if (x == 0 or x == n - 1) and (y == 0 or y == n - 1): f = Color(0, 0, 0, 0)
			i.set_pixel(x, y, f)
	i.resize(n * Z, n * Z, Image.INTERPOLATE_NEAREST)
	var s := StyleBoxTexture.new()
	s.texture = ImageTexture.create_from_image(i)
	s.set_texture_margin_all(2 * Z)
	s.texture_margin_bottom = (2 + tief) * Z
	if punkte:
		s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	_lager[k] = s
	return s.duplicate()
static func innen(s: StyleBox, quer: int, hoch: int, unten := -1) -> StyleBox:
	s.content_margin_left = quer
	s.content_margin_right = quer
	s.content_margin_top = hoch
	s.content_margin_bottom = hoch if unten < 0 else unten
	return s
static func flaeche(f: Color, quer := 16, hoch := 14) -> StyleBox:
	var s := StyleBoxFlat.new()
	s.bg_color = f
	return innen(s, quer, hoch)

static func kasten(f := FELD) -> StyleBox:
	var innerer := f != FELD
	return innen(pixel(f, RAND, f if PUNKTE else f.lightened(0.10), f if PUNKTE else f.darkened(0.06), SOCKEL, 0 if innerer else 1, PUNKTE), 18, 15, 19)
# Der Streifen hinter der Überschrift. Er reicht über den Innenrand bis an die Kante.
static func kopfband() -> StyleBox:
	var s := StyleBoxFlat.new()
	s.bg_color = KOPF
	s.expand_margin_left = 18 - Z
	s.expand_margin_right = 18 - Z
	s.expand_margin_top = 15 - Z
	return innen(s, 0, 0, 6)
static func leiste() -> StyleBox: return flaeche(LEISTE, 10, 10)
static func eingabe() -> StyleBox:
	return innen(pixel(EINGABE, RAND, EINGABE.darkened(0.16), EINGABE, RAND), 16, 8)

# art: "handeln" ragt heraus, "gewaehlt" ist eingedrückt, "still" ist ruhig.
static func knopf_art(art: String, zustand: String, quer := 8) -> StyleBox:
	if art == "handeln":
		var f := WICHTIG if zustand == "normal" else WICHTIG.lightened(0.18)
		if zustand == "pressed": return innen(pixel(WICHTIG, WICHTIG_RAND, WICHTIG_TIEF, WICHTIG, WICHTIG_RAND), quer, 8, 4)
		return innen(pixel(f, WICHTIG_RAND, WICHTIG_HELL, WICHTIG_TIEF, WICHTIG_RAND, 1), quer, 5, 8)
	if art == "gewaehlt":
		return innen(pixel(WAHL, WAHL_RAND, WAHL.darkened(0.2), WAHL, WAHL_RAND), quer, 7, 5)
	var g := FELD2 if zustand == "normal" else FELD2.lightened(0.12)
	if zustand == "pressed": return innen(pixel(g.darkened(0.1), RAND, g.darkened(0.25), g, RAND), quer, 8, 4)
	return innen(pixel(g, RAND, g.lightened(0.16), g.darkened(0.16), SOCKEL, 1), quer, 5, 8)
static func schrift_art(art: String) -> Color:
	return WICHTIG_SCHRIFT if art == "handeln" else (WAHL_SCHRIFT if art == "gewaehlt" else PAPIER)
static func knopf(an: bool, zustand: String, quer := 8) -> StyleBox: return knopf_art("gewaehlt" if an else "still", zustand, quer)
static func knopf_schrift(an: bool) -> Color: return schrift_art("gewaehlt" if an else "still")

static func eintrag(an: bool, zustand: String) -> StyleBox:
	if an: return innen(pixel(WAHL_LEISTE, WAHL_LEISTE, WAHL_LEISTE, WAHL_LEISTE, WAHL_LEISTE), 12, 4)
	if zustand != "normal": return innen(pixel(LEISTE_AN, LEISTE_AN, LEISTE_AN, LEISTE_AN, LEISTE_AN), 12, 4)
	return flaeche(LEISTE, 12, 4)

static func spur(voll: bool) -> StyleBox:
	var f := REGLER if voll else SPUR
	return innen(pixel(f, RAND, f.lightened(0.2) if voll else f.darkened(0.2), f, RAND), 0, 7)
static var _griff: ImageTexture
static func griff() -> Texture2D:
	if _griff == null:
		var b := 9
		var h := 12
		var i := Image.create(b, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in b:
				var f := GRIFF
				if x == 0 or y == 0 or x == b - 1 or y >= h - 2: f = GRIFF_RAND
				elif x == 1 or y == 1: f = GRIFF.lightened(0.5)
				elif x == 4 and y > 2 and y < 8: f = GRIFF_RAND
				if (x == 0 or x == b - 1) and (y == 0 or y == h - 1): f = Color(0, 0, 0, 0)
				i.set_pixel(x, y, f)
		i.resize(b * Z, h * Z, Image.INTERPOLATE_NEAREST)
		_griff = ImageTexture.create_from_image(i)
	return _griff

# --- Zeichen für die Leisten, je 12 x 12 Pixel ----------------------------------------------
const BILDER := {
	"tagebuch": ".....##.........####.....#..####..#..##.####.##..##########...########......####......########...##..##..##......##..........##.................",
	"diagnose": "...####.......#....#.....#..##..#...#...##...#..#.######.#..#.######.#...#..##..#.....#.##.##......######..........###..........###..........##.",
	"reife": "..########.....######......#....#......######.......####.........##..........##.........#..#.......#.##.#......######.....########..............",
	"rat": "...######.....########...###....###..##......##........###........###........###.........##......................##..........##.................",
	"nachschlag": ".............####..####.######.######....###...##.##.##.##.##....##....##.##.##.##.##....##....#############.#####.####......##.................",
	"harzbuch": "................####......########...##..######..#.########.####################################.##########...########......####................",
	"rechner": ".##########..#........#..#.######.#..#.######.#..#........#..#.#.##.#.#..#........#..#.#.##.#.#..#........#..##########.........................",
	"pflanze": ".....##.........####.......##..##.....##....##....#..##..#...##.####.##..#...##...#.##.######.###....##....##...####...#############............",
	"bericht": "..#######.....#.....##....#.###.###...#.......#...#.#####.#...#.......#...#.#####.#...#.......#...#.###...#...#.......#...#########.............",
	"versuch": "...######.......#..#........#..#........#..#.......#....#......#....#.....#......#....########...##########..####.#####...########..............",
	"zucht": ".###....###.#####..##########..#####.###....###...##....##.....##..##.......####.........##.........####.......######......######.......####....",
	"chemie": "..............##.........####....##..####...####..##.##.####....###..##....####........#####........###.##.........####........####.........##..",
	"auswertung": ".............#...........#.......##..#......###..#.....##....#.##.##.....#.#####.....###..##.....##..........#...........###########............",
	"weiter": "..............##..........####........######......########....#########...#########...########....######......####........##....................",
	"halt": "..............###..###....###..###....###..###....###..###....###..###....###..###....###..###....###..###....###..###....###..###..............",
	"zurueck": ".............................#....#....###..###...####.####.#####.#####.#####.#####...####.####....###..###......#....#.........................",
	"tag_zurueck": ".........................##......##..##....####..##..######..##.#######..##.#######..##..######..##....####..##......##.........................",
	"tag_vor": ".........................##......##..####....##..######..##..#######.##..#######.##..######..##..####....##..##......##.........................",
	"vor": ".........................#....#......###..###....####.####...#####.#####.#####.#####.####.####...###..###....#....#.............................",
	"hilfe": "....####........####........####........####....################################################....####........####........####........####...."}
static func bild(id: String, f: Color) -> Texture2D:
	id = {"wissen": "nachschlag", "labor": "versuch", "zelt": "pflanze"}.get(id, id)
	var k := [id, f]
	if _lager.has(k): return _lager[k]
	var i := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	var t: String = BILDER[id]
	for n in mini(144, t.length()): if t[n] == "#": i.set_pixel(n % 12, n / 12, f)
	i.resize(24, 24, Image.INTERPOLATE_NEAREST)
	_lager[k] = ImageTexture.create_from_image(i)
	return _lager[k]

static func stil() -> GrowStil:
	var s := GrowStil.new()
	s.brett = GRUND
	s.tief = LEISTE
	s.feld = FELD2
	s.karte = FELD
	s.karte_feld = FELD2
	s.hell = PAPIER
	s.dunkel = PAPIER if GRUND.get_luminance() > 0.4 else GRUND
	s.handeln = WICHTIG
	s.handeln_schrift = WICHTIG_SCHRIFT
	s.gewaehlt = WAHL
	s.gut = GRUEN
	s.groesse = TEXT
	var f: FontFile = load(SCHRIFT)
	if f.fallbacks.is_empty(): f.fallbacks = [ThemeDB.fallback_font]
	s.textschrift = f
	return s
