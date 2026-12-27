class_name GrowTagebuch
extends RefCounted

# Das Tagebuch für echte Pflanzen. Nur Daten und Rechnen, keine Oberfläche.
#
# Eine Pflanze: {"id", "name", "sorte", "auto", "topf", "worin", "wochen", "start", "bluete",
#   "ende", "wie", "eintraege": [{"tag", "art", "wert", "text", "foto"}]}
# Tage sind laufende Nummern (Tage seit 1970), bluete und ende sind -1, solange nichts war.

const ARTEN := {"giessen": "Gegossen", "duengen": "Gedüngt", "gewicht": "Topf gewogen", "hoehe": "Gemessen", "notiz": "Notiz", "foto": "Foto",
	"kontrolle": "Blätter kontrolliert", "schnitt": "Geschnitten", "umtopfen": "Umgetopft", "bluete": "Blüte begonnen", "ernte": "Geerntet", "trocken": "Trocken gewogen", "tot": "Eingegangen"}
var pflanzen := []
# Für Tests lässt sich der heutige Tag festlegen.
static var fest := -1

static func heute() -> int:
	if fest >= 0: return fest
	var d := Time.get_date_dict_from_system()
	return tag_von(d.year, d.month, d.day)
static func tag_von(j: int, m: int, t: int) -> int: return int(Time.get_unix_time_from_datetime_dict({"year": j, "month": m, "day": t, "hour": 12, "minute": 0, "second": 0}) / 86400)
static func datum(tag: int) -> String:
	var d := Time.get_datetime_dict_from_unix_time(tag * 86400 + 43200)
	return "%d.%d.%d" % [d.day, d.month, d.year]

func neue(name: String, sorte: String, auto: bool, topf: float, worin: String, wochen: float, vor_tagen: int) -> Dictionary:
	var hoch := 0
	for p in pflanzen: hoch = maxi(hoch, int(p.id))
	var p := {"id": hoch + 1, "name": name if name != "" else "Pflanze %d" % (hoch + 1), "sorte": sorte, "auto": auto, "topf": topf, "worin": worin, "wochen": wochen, "start": heute() - vor_tagen, "bluete": -1, "ende": -1, "wie": "", "eintraege": []}
	pflanzen.append(p)
	return p

func finde(id: int) -> Dictionary:
	for p in pflanzen: if int(p.id) == id: return p
	return {}
func lebende() -> Array: return pflanzen.filter(func(p): return int(p.ende) < 0)
func fertige() -> Array: return pflanzen.filter(func(p): return int(p.ende) >= 0)

func trage_ein(p: Dictionary, art: String, wert := 0.0, text := "", foto := "") -> Dictionary:
	var e := {"tag": heute(), "art": art, "wert": wert, "text": text, "foto": foto}
	p.eintraege.append(e)
	match art:
		"bluete": p.bluete = heute()
		"ernte", "tot":
			p.ende = heute()
			p.wie = art
		"umtopfen": if wert > 0.0: p.topf = wert
	return e

# Einen Eintrag wieder wegnehmen, samt dem, was er ausgelöst hat.
func streiche(p: Dictionary, e: Dictionary) -> void:
	p.eintraege.erase(e)
	if e.art == "bluete": p.bluete = -1
	if e.art in ["ernte", "tot"]:
		p.ende = -1
		p.wie = ""

static func alter(p: Dictionary, tag := -1) -> int: return (tag if tag >= 0 else (int(p.ende) if int(p.ende) >= 0 else heute())) - int(p.start)
static func bluetetag(p: Dictionary) -> int: return -1 if int(p.bluete) < 0 else (int(p.ende) if int(p.ende) >= 0 else heute()) - int(p.bluete)
static func letzter(p: Dictionary, arten: Array) -> Dictionary:
	for i in range(p.eintraege.size() - 1, -1, -1): if p.eintraege[i].art in arten: return p.eintraege[i]
	return {}
static func werte(p: Dictionary, art: String) -> Array: return p.eintraege.filter(func(e): return e.art == art)

static func phase(p: Dictionary) -> String:
	if int(p.ende) >= 0: return "Geerntet" if p.wie == "ernte" else "Eingegangen"
	if bluetetag(p) >= 0: return "Blüte, Tag %d" % (bluetetag(p) + 1)
	return "Keimling" if alter(p) < 14 else "Wachstum"


# --- Gießen ------------------------------------------------------------------------------
# Wie oft du sonst gießt: mittlerer Abstand der letzten Male. 0 = noch zu wenig Einträge.
static func rhythmus(p: Dictionary) -> float:
	var t := []
	for e in p.eintraege: if e.art in ["giessen", "duengen"] and (t.is_empty() or int(e.tag) != t[-1]): t.append(int(e.tag))
	t = t.slice(-5)
	return float(t[-1] - t[0]) / (t.size() - 1) if t.size() >= 3 else 0.0

# Übliche Abstände in Erde, in Tagen. Kokos will öfter.
static func ueblich(p: Dictionary) -> Array:
	var a: Array = [3, 7] if alter(p) < 14 else ([2, 4] if bluetetag(p) < 0 else [1, 3])
	return [1, 2] if p.worin == "Kokos" else a

# Wie voll der Topf nach dem letzten Wiegen ist. Schwerstes Gewicht = voll, leichtestes = leer.
# Gibt -1, wenn die Messungen noch nichts sagen.
static func topf_voll(p: Dictionary) -> float:
	var w := werte(p, "gewicht").map(func(e): return float(e.wert))
	if w.size() < 2: return -1.0
	var hi: float = w.max()
	var lo: float = w.min()
	# Unter einem Fünftel Unterschied war der Topf noch nie wirklich leer oder nie wirklich voll.
	if hi - lo < hi * 0.2: return -1.0
	return (w[-1] - lo) / (hi - lo)

# So viel Wasser ist je Gang sinnvoll: 10 bis 20 % vom Topf. Keimlinge weit weniger.
static func menge(p: Dictionary) -> Array:
	var t: float = p.topf
	return [maxf(0.05, t * 0.01), maxf(0.1, t * 0.03)] if alter(p) < 10 else [t * 0.1, t * 0.2]


# --- Was heute ansteht: [[Stufe 1..3, Text], ...] --------------------------------------------
# ohne_plan: Der Plan steht schon daneben, dann nicht noch einmal.
func heute_dran(p: Dictionary, ohne_plan := false) -> Array:
	var l := []
	var h := heute()
	if int(p.ende) >= 0:
		if p.wie == "ernte" and letzter(p, ["trocken"]).is_empty() and h - int(p.ende) >= 7: l.append([1, "Hängt seit %d Tagen. Knacken die dünnen Stiele? Dann wiegen und ins Glas." % (h - int(p.ende))])
		return l
	var a := alter(p)
	var b := bluetetag(p)
	# Ein laufender Plan geht vor.
	var f := GrowFall.fall(p)
	if not f.is_empty() and not ohne_plan:
		var wo: String = GrowDiagnose.URSACHEN[f.ursache].name
		if GrowFall.soll_pruefen(f, h): l.append([3, "%s: Ist es besser geworden? Schau nach und antworte." % wo])
		for x in GrowFall.faellig(f, h).slice(0, 2): l.append([2, "%s: %s" % [wo, x.text]])
	# Gießen
	if p.worin != "Wassertank":
		var g := letzter(p, ["giessen", "duengen"])
		var voll := topf_voll(p)
		var gw := letzter(p, ["gewicht"])
		if voll >= 0.0 and not gw.is_empty() and int(gw.tag) >= h - 1 and (g.is_empty() or int(g.tag) <= int(gw.tag)):
			if voll < 0.25: l.append([2, "Der Topf ist fast so leicht wie nie. Jetzt gießen."])
			elif voll > 0.6: l.append([1, "Der Topf ist noch schwer. Nicht gießen."])
		elif not g.is_empty():
			var her := h - int(g.tag)
			var r := rhythmus(p)
			var ab: float = r if r > 0.0 else float(ueblich(p)[0])
			if her >= ab:
				l.append([2 if her >= maxf(ab * 1.6, ab + 1.5) else 1, "Vor %s zuletzt gegossen%s. Topf anheben: Ist er leicht, dann gießen." % [_tage(her), ", sonst alle %s" % _tage_dativ(r) if r > 0.0 else ""]])
		elif a >= 2: l.append([1, "Noch kein Gießen eingetragen. Topf anheben und schauen."])
	# Kontrolle
	var k := letzter(p, ["kontrolle"])
	if a >= 14 and (k.is_empty() or h - int(k.tag) >= 7): l.append([1, "Zehn Blätter umdrehen und nach Schädlingen sehen."])
	# Was zum Alter passt
	if p.auto and b < 0 and a >= 28: l.append([1, "Schau nach weißen Fäden an den Trieben. Autoflower fangen meist zwischen Tag 21 und 45 an zu blühen."])
	if b >= 0:
		var r2 := GrowReife.kalender(p)
		if b == 14 or b == 15 or b == 21 or b == 22: l.append([1, "Säckchen statt Fäden? Männliche Teile jetzt suchen."])
		if float(b) >= float(p.wochen) * 7.0 * 0.6: l.append([1, "Dicke Blüten schimmeln leicht. Luft unter 55 % und in Bewegung."])
		if h >= int(r2.von) - 14: l.append([2, "Harzköpfe unter der Lupe ansehen, die Ernte kommt näher."])
	l.sort_custom(func(x, y): return x[0] > y[0])
	return l

static func _tage(n: int) -> String: return "einem Tag" if n == 1 else "%d Tagen" % n
static func _tage_dativ(x: float) -> String: return "%s Tage" % GrowStil.komma(x, 0 if absf(x - roundf(x)) < 0.05 else 1)

# --- Ist das normal? ---------------------------------------------------------------------------
# Vergleicht mit groben üblichen Spannen. Die sind Erfahrung, keine Messung.
static func normal(p: Dictionary) -> Array:
	var l := []
	var a := alter(p)
	var b := bluetetag(p)
	if int(p.ende) >= 0: return l
	if p.auto:
		if b < 0 and a > 49: l.append([2, "Tag %d und noch keine Blüte: für eine Autoflower ungewöhnlich spät. Vielleicht ist es eine normale Sorte. Probier 12 Stunden Licht." % (a + 1)])
		elif b < 0 and a > 35: l.append([1, "Tag %d ohne Blüte ist bei Autoflowern noch normal. Viele fangen erst in Woche 5 bis 6 an." % (a + 1)])
	elif b < 0 and a > 70: l.append([1, "Sie wächst schon %d Tage. Bedenke: Nach dem Umstellen wird sie oft noch anderthalb- bis dreimal so hoch." % a])
	var h := letzter(p, ["hoehe"])
	if not h.is_empty() and b < 0:
		var s := spanne_hoehe(a)
		var alt := int(h.tag) - int(p.start)
		s = spanne_hoehe(alt)
		if float(h.wert) < s[0]: l.append([2, "%d cm an Tag %d sind wenig. Häufig ist es zu viel Wasser, zu wenig Licht oder Kälte." % [roundi(h.wert), alt + 1]])
		elif float(h.wert) > s[1]: l.append([1, "%d cm an Tag %d sind viel. Lange, dünne Abstände heißen: mehr Licht." % [roundi(h.wert), alt + 1]])
		else: l.append([0, "%d cm an Tag %d liegen im üblichen Rahmen." % [roundi(h.wert), alt + 1]])
	if b >= 0 and float(b) > float(p.wochen) * 7.0 + 28.0: l.append([1, "Schon vier Wochen über der Angabe vom Züchter. Das kommt oft vor. Entscheidend sind die Harzköpfe."])
	return l

# Höhe im Wachstum in cm, grob [von, bis].
static func spanne_hoehe(tag: int) -> Array:
	return [GrowBiologie._kurve(tag, [[0, 0.0], [7, 2.0], [14, 4.0], [21, 8.0], [28, 14.0], [42, 25.0], [60, 35.0]]), GrowBiologie._kurve(tag, [[0, 4.0], [7, 10.0], [14, 20.0], [21, 38.0], [28, 60.0], [42, 100.0], [60, 150.0]])]


# --- Vergleich fertiger Pflanzen ------------------------------------------------------------------
static func bilanz(p: Dictionary) -> Dictionary:
	var g := letzter(p, ["trocken"])
	var gramm: float = float(g.wert) if not g.is_empty() else 0.0
	return {"tage": alter(p), "bluete": bluetetag(p), "gramm": gramm, "gegossen": werte(p, "giessen").size() + werte(p, "duengen").size(), "g_liter": gramm / maxf(float(p.topf), 0.1)}

# --- Speichern -------------------------------------------------------------------------------------
func speichern() -> Array: return pflanzen.duplicate(true)
func laden(l) -> bool:
	if not l is Array: return false
	var neu := []
	for d in l:
		if not d is Dictionary or not d.has("start") or not d.has("name"): continue
		var p := {"id": neu.size() + 1, "name": str(d.name).left(60), "sorte": str(d.get("sorte", "")).left(60), "auto": bool(d.get("auto", false)), "topf": float(d.get("topf", 11.0)), "worin": str(d.get("worin", "Erde")), "wochen": float(d.get("wochen", 9.0)),
			"start": int(d.start), "bluete": int(d.get("bluete", -1)), "ende": int(d.get("ende", -1)), "wie": str(d.get("wie", "")), "eintraege": [], "faelle": GrowFall.lade(d.get("faelle", []))}
		for e in d.get("eintraege", []):
			if e is Dictionary and ARTEN.has(e.get("art", "")): p.eintraege.append({"tag": int(e.get("tag", p.start)), "art": str(e.art), "wert": float(e.get("wert", 0.0)), "text": str(e.get("text", "")).left(2000), "foto": str(e.get("foto", "")).get_file()})
		neu.append(p)
	pflanzen = neu
	return true
