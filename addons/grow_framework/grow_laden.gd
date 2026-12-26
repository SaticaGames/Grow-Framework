class_name GrowLaden
extends PanelContainer

# Die Bestellseiten im Spiel. Jeder Händler hat seine eigene Seite, eigene Preise,
# eigenes Sortiment und eigene Lieferzeit. Man bestellt und wartet.
#
# Aufruf:
#   var seite := GrowLaden.neu("growshop", 1250.0)
#   seite.bestellt.connect(func(b): spiel.bestellung_aufgeben(b))
#   add_child(seite)

signal bestellt(bestellung: Dictionary)
signal gewechselt(haendler: String)
signal geschlossen

static var GRUND: = Color("#e9e6de")
static var WEISS: = Color("#f7f5f0")
static var RAHMEN: = Color("#c3bfb4")
static var SCHRIFT: = Color("#23201c")
static var LEISE: = Color("#6f6a60")
static var GELD: = Color("#1d6b3a")
static var WARN: = Color("#b23a28")

# Jeder Laden hat seine eigene Farbe, damit man sofort sieht, wo man ist.
const FARBEN: = {"growshop": "#2f7d4f", "grosshandel": "#1f4e79", "online": "#b4631a", "labor": "#4a3a7a", "nuetzlinge": "#6b8f1e", "samen": "#8a2f4f"}

var haendler: = "growshop"
var geld: = 0.0
var tag: = 1
# Was schon im Haus ist: id -> Anzahl. Wird nur angezeigt, damit man nicht doppelt kauft.
var bestand: = {}
var schrift: = 17

var korb: = {}
var _abteilung: = ""
var _suche: = ""
var _inhalt: VBoxContainer
var _korbfeld: VBoxContainer
var _adresse: Label
var _links: VBoxContainer


static func neu(haendler_: String, geld_: = 0.0, tag_: = 1, gr: = 17) -> GrowLaden:
	var l: = GrowLaden.new()
	l.haendler = haendler_
	l.geld = geld_
	l.tag = tag_
	l.schrift = gr
	return l


func farbe() -> Color: return Color(FARBEN.get(haendler, "#2f7d4f"))
func h() -> Dictionary: return GrowKatalog.HAENDLER[haendler]


# Geldbetrag auf deutsche Art: Komma statt Punkt.
static func eur(x: float) -> String: return ("%.2f €" % x).replace(".", ",")
static func zahl(x: float, nach: = 1) -> String: return ("%.*f" % [nach, x]).replace(".", ",")

static func _kasten(f: Color, rand: = 8, rahmen: = 0, rf: = Color.BLACK) -> StyleBoxFlat:
	var s: = StyleBoxFlat.new()
	s.bg_color = f
	s.set_content_margin_all(rand)
	if rahmen > 0:
		s.set_border_width_all(rahmen)
		s.border_color = rf
	return s


func text(t: String, gr: = 0, f: = SCHRIFT, fett: = false) -> Label:
	var l: = Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", (gr if gr > 0 else schrift) + (1 if fett else 0))
	l.add_theme_color_override("font_color", f)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	return l


func knopf(t: String, tu: Callable, art: = "normal") -> Button:
	var b: = Button.new()
	b.text = t
	b.add_theme_font_size_override("font_size", schrift)
	b.focus_mode = FOCUS_NONE
	var f: = WEISS
	var s: = SCHRIFT
	match art:
		"kaufen":
			f = farbe()
			s = WEISS
		"aus":
			f = RAHMEN
			s = LEISE
	for z in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(z, _kasten(f.lightened(0.12) if z == "hover" else f, 7, 1, RAHMEN))
	for z in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(z, s)
	if art != "aus": b.pressed.connect(tu)
	else: b.disabled = true
	return b


func _ready() -> void:
	add_theme_stylebox_override("panel", _kasten(GRUND, 0))
	custom_minimum_size = Vector2(1000, 620)
	var alles: = VBoxContainer.new()
	alles.add_theme_constant_override("separation", 0)
	add_child(alles)

	# Adressleiste, damit es sich wie ein Browser anfühlt.
	var bar: = PanelContainer.new()
	bar.add_theme_stylebox_override("panel", _kasten(Color("#d6d2c8"), 7))
	alles.add_child(bar)
	var bz: = HBoxContainer.new()
	bz.add_theme_constant_override("separation", 8)
	bar.add_child(bz)
	bz.add_child(knopf("◀", func(): zeige(""), "normal"))
	var feld: = PanelContainer.new()
	feld.add_theme_stylebox_override("panel", _kasten(WEISS, 6, 1, RAHMEN))
	feld.size_flags_horizontal = SIZE_EXPAND_FILL
	bz.add_child(feld)
	_adresse = text("", schrift - 1, LEISE)
	feld.add_child(_adresse)
	var suchfeld: = LineEdit.new()
	suchfeld.placeholder_text = "Suchen"
	suchfeld.custom_minimum_size.x = 200
	suchfeld.add_theme_font_size_override("font_size", schrift - 1)
	suchfeld.text_submitted.connect(func(t):
		_suche = t
		zeige("suche"))
	bz.add_child(suchfeld)
	bz.add_child(knopf("Schließen", func(): geschlossen.emit()))

	# Kopf des Shops
	var kopf: = PanelContainer.new()
	kopf.add_theme_stylebox_override("panel", _kasten(farbe(), 12))
	alles.add_child(kopf)
	var kz: = VBoxContainer.new()
	kopf.add_child(kz)
	kz.add_child(text(String(h().name), schrift + 9, WEISS, true))
	kz.add_child(text(String(h().info), schrift - 2, WEISS))

	# Reiter für die anderen Läden
	var reiter: = HBoxContainer.new()
	reiter.add_theme_constant_override("separation", 2)
	alles.add_child(reiter)
	for k in GrowKatalog.HAENDLER:
		var b: = knopf(String(GrowKatalog.HAENDLER[k].get("kurz", GrowKatalog.HAENDLER[k].name)), func(): wechsle(k), "kaufen" if k == haendler else "normal")
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		reiter.add_child(b)

	var mitte: = HBoxContainer.new()
	mitte.add_theme_constant_override("separation", 0)
	mitte.size_flags_vertical = SIZE_EXPAND_FILL
	alles.add_child(mitte)

	_links = VBoxContainer.new()
	_links.custom_minimum_size.x = 185
	_links.add_theme_constant_override("separation", 2)
	var lp: = PanelContainer.new()
	lp.add_theme_stylebox_override("panel", _kasten(Color("#ddd9cf"), 8))
	lp.add_child(_links)
	mitte.add_child(lp)

	var roll: = ScrollContainer.new()
	roll.size_flags_horizontal = SIZE_EXPAND_FILL
	roll.size_flags_vertical = SIZE_EXPAND_FILL
	mitte.add_child(roll)
	_inhalt = VBoxContainer.new()
	_inhalt.size_flags_horizontal = SIZE_EXPAND_FILL
	_inhalt.add_theme_constant_override("separation", 6)
	roll.add_child(_inhalt)

	var rechts: = PanelContainer.new()
	rechts.add_theme_stylebox_override("panel", _kasten(Color("#ddd9cf"), 10))
	rechts.custom_minimum_size.x = 290
	mitte.add_child(rechts)
	_korbfeld = VBoxContainer.new()
	_korbfeld.add_theme_constant_override("separation", 5)
	rechts.add_child(_korbfeld)

	zeige("")


func wechsle(k: String) -> void:
	if k == haendler: return
	haendler = k
	korb.clear()
	for c in get_children(): c.queue_free()
	_ready()
	gewechselt.emit(k)


# --- Seiten -------------------------------------------------------------------
func zeige(was: String) -> void:
	_abteilung = was
	for c in _links.get_children(): c.queue_free()
	for c in _inhalt.get_children(): c.queue_free()
	_links.add_child(text("Abteilungen", schrift - 2, LEISE, true))
	var meine: = {}
	for a in GrowKatalog.ABTEILUNGEN:
		if not GrowKatalog.abteilung(a, haendler).is_empty(): meine[a] = GrowKatalog.ABTEILUNGEN[a]
	for a in meine:
		var b: = knopf(String(meine[a]), func(): zeige(a), "kaufen" if a == was else "normal")
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_links.add_child(b)
	_links.add_child(text(" ", schrift - 6))
	_links.add_child(text("Lieferung %s\nVersand %s\n%s" % [
		("ein Tag" if int(h().tage) == 1 else "%d Tage" % int(h().tage)), 
		eur(float(h().versand)) if float(h().versand) > 0 else "frei", 
		("ab %.0f € frei" % h().frei_ab) if float(h().frei_ab) > 0 else ""], schrift - 3, LEISE))
	if float(h().mindest) > 0.0: _links.add_child(text("Mindestbestellwert %.0f €" % h().mindest, schrift - 3, WARN))

	var liste: Array = []
	var titel: = ""
	if was == "suche":
		titel = "Suche nach %s" % _suche
		for a in GrowKatalog.suche(_suche): if haendler in a.haendler: liste.append(a)
	elif was == "" or not meine.has(was):
		titel = "Startseite"
		_startseite()
	else:
		titel = String(GrowKatalog.ABTEILUNGEN[was])
		liste = GrowKatalog.abteilung(was, haendler)
	_adresse.text = "https://%s/%s" % [h().web, was if was != "" else ""]
	if was != "":
		_inhalt.add_child(text(titel, schrift + 5, SCHRIFT, true))
		if liste.is_empty(): _inhalt.add_child(text("Nichts gefunden.", schrift, LEISE))
		for a in liste: _zeile(a)
	_korb_zeichnen()


func _startseite() -> void:
	_inhalt.add_child(text("Willkommen", schrift + 6, SCHRIFT, true))
	_inhalt.add_child(text(String(h().info), schrift, LEISE))
	_inhalt.add_child(text(" ", schrift - 8))
	# Ein paar Angebote, damit die Seite nicht leer wirkt.
	var alles: = GrowKatalog.sortiment(haendler)
	alles.shuffle()
	_inhalt.add_child(text("Aus dem Sortiment", schrift + 2, SCHRIFT, true))
	for a in alles.slice(0, 5): _zeile(a)


func _zeile(a: Dictionary) -> void:
	var p: = PanelContainer.new()
	p.add_theme_stylebox_override("panel", _kasten(WEISS, 10, 1, RAHMEN))
	_inhalt.add_child(p)
	var z: = HBoxContainer.new()
	z.add_theme_constant_override("separation", 12)
	p.add_child(z)
	var links: = VBoxContainer.new()
	links.size_flags_horizontal = SIZE_EXPAND_FILL
	links.add_theme_constant_override("separation", 3)
	z.add_child(links)
	links.add_child(text(String(a.name), schrift + 1, SCHRIFT, true))
	var w: = _werte_zeile(a)
	if w != "": links.add_child(text(w, schrift - 3, farbe().darkened(0.25)))
	links.add_child(text(String(a.info), schrift - 2, LEISE))
	if bestand.has(a.id): links.add_child(text("Du hast davon schon %d im Lager." % int(bestand[a.id]), schrift - 3, GELD))

	var rechts: = VBoxContainer.new()
	rechts.custom_minimum_size.x = 150
	rechts.alignment = BoxContainer.ALIGNMENT_CENTER
	z.add_child(rechts)
	var pr: = GrowKatalog.preis(String(a.id), haendler)
	var pl: = text(eur(pr), schrift + 4, SCHRIFT, true)
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rechts.add_child(pl)
	# Wo es billiger wäre, sagt die Seite natürlich nicht. Der Vergleich steht im Korb.
	var bi: = GrowKatalog.billigster(String(a.id))
	if bi != haendler and GrowKatalog.preis(String(a.id), bi) < pr * 0.95:
		var hin: = text("woanders ab " + eur(GrowKatalog.preis(String(a.id), bi)), schrift - 4, LEISE)
		hin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rechts.add_child(hin)
	var reihe: = HBoxContainer.new()
	rechts.add_child(reihe)
	reihe.add_child(knopf(" − ", func(): _legen(String(a.id), -1)))
	var anz: = text(str(int(korb.get(a.id, 0))), schrift + 1, SCHRIFT, true)
	anz.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	anz.custom_minimum_size.x = 38
	reihe.add_child(anz)
	reihe.add_child(knopf(" + ", func(): _legen(String(a.id), 1), "kaufen"))


func _werte_zeile(a: Dictionary) -> String:
	var w: Dictionary = a.get("werte", {})
	var t: = []
	if w.has("watt") and w.has("ppf"): t.append("%d W, %d µmol/s, %s µmol/J" % [int(w.watt), int(w.ppf), zahl(float(w.effizienz), 2)])
	if w.has("liter") and not w.has("watt"): t.append("%d Liter" % int(w.liter))
	if w.has("stueck"): t.append("%d Stück" % int(w.stueck))
	if w.has("tests"): t.append("%d Tests" % int(w.tests))
	if w.has("beutel"): t.append("%d bis %d µm" % [int(w.beutel[-1]), int(w.beutel[0])])
	if w.has("misst"): t.append("misst " + ", ".join(Array(w.misst)))
	if w.has("liter_tag"): t.append("%d L am Tag" % int(w.liter_tag))
	if w.has("luft"): t.append("%d m³/h" % int(w.luft))
	if w.has("mittel"): t.append("Mittel: " + String(w.mittel))
	if w.has("art"): t.append(String(w.art))
	if w.has("wartezeit_tage"): t.append("%d Tage Wartezeit bis zur Ernte" % int(w.wartezeit_tage))
	if w.has("haltbar_tage"): t.append("hält nur %d Tage" % int(w.haltbar_tage))
	if a.get("wirkt", "") == "lampe":
		var id: String = a.id
		t.append("Strom bei 12 Std.: %.0f € im Monat" % GrowKatalog.lampe_monat(id))
	return "  ·  ".join(t)


func _legen(id: String, d: int) -> void:
	var n: = int(korb.get(id, 0)) + d
	if n <= 0: korb.erase(id)
	else: korb[id] = n
	zeige(_abteilung)


# --- Warenkorb -------------------------------------------------------------------
func summe() -> float:
	var s: = 0.0
	for id in korb: s += GrowKatalog.preis(id, haendler) * int(korb[id])
	return s

func versand() -> float:
	if korb.is_empty(): return 0.0
	if float(h().frei_ab) > 0.0 and summe() >= float(h().frei_ab): return 0.0
	return float(h().versand)

func gesamt() -> float: return summe() + versand()
func lieferung_am() -> int: return tag + int(h().tage)
func bestellbar() -> bool: return not korb.is_empty() and summe() >= float(h().mindest) and gesamt() <= geld


func _korb_zeichnen() -> void:
	for c in _korbfeld.get_children(): c.queue_free()
	_korbfeld.add_child(text("Warenkorb", schrift + 3, SCHRIFT, true))
	if korb.is_empty():
		_korbfeld.add_child(text("Noch nichts drin.", schrift - 2, LEISE))
	for id in korb:
		var a: = GrowKatalog.artikel(id)
		var z: = HBoxContainer.new()
		_korbfeld.add_child(z)
		z.add_child(text("%dx %s" % [int(korb[id]), a.name], schrift - 3))
		var pl: = text(zahl(GrowKatalog.preis(id, haendler) * int(korb[id]), 2), schrift - 3, SCHRIFT, true)
		pl.custom_minimum_size.x = 62
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		pl.size_flags_horizontal = SIZE_SHRINK_END
		z.add_child(pl)
	_korbfeld.add_child(text("─────────────", schrift - 4, RAHMEN))
	_korbfeld.add_child(text("Waren   " + eur(summe()), schrift - 1))
	_korbfeld.add_child(text("Versand " + eur(versand()), schrift - 1, LEISE if versand() <= 0.0 else SCHRIFT))
	_korbfeld.add_child(text("Gesamt  " + eur(gesamt()), schrift + 2, SCHRIFT, true))
	_korbfeld.add_child(text("Dein Geld: " + eur(geld), schrift - 2, GELD if gesamt() <= geld else WARN))
	if not korb.is_empty():
		_korbfeld.add_child(text("Lieferung am Tag %d" % lieferung_am(), schrift - 2, LEISE))
		if summe() < float(h().mindest): _korbfeld.add_child(text("Noch " + eur(float(h().mindest) - summe()) + " bis zum Mindestbestellwert.", schrift - 2, WARN))
		if gesamt() > geld: _korbfeld.add_child(text("Das Geld reicht nicht.", schrift - 2, WARN))
	_korbfeld.add_child(text(" ", schrift - 8))
	if bestellbar(): _korbfeld.add_child(knopf("Kostenpflichtig bestellen", _bestellen, "kaufen"))
	else: _korbfeld.add_child(knopf("Kostenpflichtig bestellen", _bestellen, "aus"))
	if not korb.is_empty(): _korbfeld.add_child(knopf("Korb leeren", func():
		korb.clear()
		zeige(_abteilung)))


func _bestellen() -> void:
	if not bestellbar(): return
	var b: = {"haendler": haendler, "ware": korb.duplicate(), "summe": summe(), "versand": versand(), "gesamt": gesamt(),
		"bestellt_am": tag, "kommt_am": lieferung_am(), "web": h().web}
	geld -= gesamt()
	korb.clear()
	bestellt.emit(b)
	zeige(_abteilung)


# --- Für das Spiel ----------------------------------------------------------------
# Eine Bestellung kommt an: Gibt zurück, was geliefert wurde, und ob etwas kaputt ist.
static func liefere(b: Dictionary, tag_: int) -> Dictionary:
	var kaputt: = {}
	for id in b.get("ware", {}):
		var a: = GrowKatalog.artikel(id)
		var halt: float = a.get("werte", {}).get("haltbar_tage", -1.0)
		# Lebende Nützlinge halten die Lieferung nicht ewig aus.
		if halt > 0.0 and float(tag_ - int(b.bestellt_am)) > halt + 1.0: kaputt[id] = b.ware[id]
	return {"ware": b.get("ware", {}), "kaputt": kaputt, "am": tag_}
