class_name ProgAussehen
# Das ganze Aussehen vom Grow-Programm an einer Stelle: Farben, Schrift, Maße, Kästen, Knöpfe.
# Wer das Programm umgestaltet, ändert nur diese Datei. Wo etwas steht, regeln programm.gd
# (Seitenleiste) und die Seiten selbst. Anleitung: UI.md im gleichen Ordner.

# --- Farben ---------------------------------------------------------------------------
const GRUND := Color("121612")         # Hintergrund
const LEISTE := Color("0b0e0b")        # Seitenleiste am PC, Leiste unten am Handy
const FELD := Color("1f2820")          # Kasten
const FELD2 := Color("334034")         # Knopf, Eingabe, leere Spur vom Regler
const PAPIER := Color("f1eee2")        # Schrift
const LEISE := Color("a3aa9f")         # Nebentext
const GELB := Color("ffc14d")          # gewählt, wichtigster Knopf, Ergebnis
const BLAU := Color("8cc7d9")
const ROT := Color("ff7d5c")           # Fehler, dringend
const GRUEN := Color("8fcf6d")         # gut, erledigt
# In Kurven. Blüte, Blatt, Stiel sind überall dieselben.
const K_BLATT := Color("6fc068")
const K_STIEL := Color("b48c60")
const K_BLUETE := Color("e8b23c")

# --- Schrift und Maße --------------------------------------------------------------------
const SCHRIFT := "res://schrift/jersey-15.ttf"
const TEXT := 24                       # normaler Text
const TITEL := 34                      # Überschrift einer Seite
const KASTENTITEL := 28
const ERGEBNIS := 32                   # die Antwort, die man zuerst lesen soll
const KLEIN := 20
const LINIE := 4.0                      # Dicke der Kurven
const LUFT := 12                       # Abstand zwischen Kästen
const RAND_HANDY := 14                 # Rand um die Seite
const RAND_PC := 28
# Höhe von Knöpfen, Eingabefeldern und Reglern: [Handy, PC]. Finger brauchen mehr als eine Maus.
const H_KNOPF := [58, 44]
const H_FELD := [62, 46]
const H_REGLER := [46, 32]
# Bezugsgröße: So viele Einheiten ist das Fenster breit und hoch. Größere Zahl, kleineres Programm.
const BEZUG_HANDY := Vector2i(540, 960)
const BEZUG_PC := Vector2i(1760, 990)
# Am PC wächst alles mit dem Fenster, aber nur in diesen Grenzen. 0.7 heißt: Text mit 24 wird
# nie kleiner als 17 Bildpunkte. Ist dafür zu wenig Platz, kommt die Handy-Anordnung.
const PC_KLEINSTE := 0.7
const PC_GROESSTE := 1.2
const PC_AB := 1180                    # so viele Einheiten braucht die PC-Anordnung in der Breite
const LEISTE_BREIT := 250
const SPALTE_MIN := 420                # so breit ist eine Spalte am PC mindestens
const INHALT_MAX := 1960               # breiter wird der Inhalt nie, auch nicht am Breitbildschirm

# --- Kästen und Knöpfe -----------------------------------------------------------------------
static func flaeche(f: Color, quer := 16, hoch := 14) -> StyleBox:
	var s := StyleBoxFlat.new()
	s.bg_color = f
	s.content_margin_left = quer
	s.content_margin_right = quer
	s.content_margin_top = hoch
	s.content_margin_bottom = hoch
	return s

static func kasten(f := FELD) -> StyleBox: return flaeche(f, 16, 14)
static func leiste() -> StyleBox: return flaeche(LEISTE, 8, 8)
static func eingabe() -> StyleBox: return flaeche(FELD2, 16, 8)

# an: gewählt. zustand: "normal", "hover" oder "pressed".
static func knopf(an: bool, zustand: String, quer := 8) -> StyleBox:
	var f := GELB if an else FELD2
	return flaeche(f if zustand == "normal" else f.lightened(0.08), quer, 6)
static func knopf_schrift(an: bool) -> Color: return GRUND if an else PAPIER
# Einträge in der Seitenleiste am PC.
static func eintrag(an: bool, zustand: String) -> StyleBox:
	if an: return flaeche(GELB, 14, 4)
	return flaeche(LEISTE if zustand == "normal" else FELD, 14, 4)

# Regler: die Spur, davon der gefüllte Teil, und der Griff.
static func spur(voll: bool) -> StyleBox: return flaeche(GELB if voll else FELD2, 0, 6)
static var _griff: ImageTexture
static func griff() -> Texture2D:
	if _griff == null:
		var i := Image.create(26, 38, false, Image.FORMAT_RGBA8)
		i.fill(PAPIER)
		_griff = ImageTexture.create_from_image(i)
	return _griff

# Farben und Schrift für die Bausteine aus dem Framework (GrowStil).
static func stil() -> GrowStil:
	var s := GrowStil.new()
	s.brett = GRUND
	s.tief = LEISTE
	s.feld = FELD2
	s.karte = FELD
	s.karte_feld = FELD2
	s.hell = PAPIER
	s.dunkel = GRUND
	s.handeln = GELB
	s.handeln_schrift = GRUND
	s.gewaehlt = GELB
	s.gut = GRUEN
	s.groesse = TEXT
	var f: FontFile = load(SCHRIFT)
	# Der Pixelschrift fehlen µ und ², die kommen aus der eingebauten Schrift.
	if f.fallbacks.is_empty(): f.fallbacks = [ThemeDB.fallback_font]
	s.textschrift = f
	return s
