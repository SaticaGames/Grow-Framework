class_name GrowBuch
extends RefCounted

# Das Logbuch. Jeder Handgriff wird mitgeschrieben, nach Charge geordnet.
#
# Darum geht es in echt: Wenn eine Ernte schlecht ist, will man wissen, warum.
# Das Buch ist das einzige, was einem das hinterher noch sagen kann.
# Im Spiel ist es gleichzeitig der Beweis, dass man selbst den Fehler gemacht hat.

class Charge:
	extends RefCounted
	var nummer: = 1
	var name: = ""
	var sorte: GrowSorte
	var start_tag: = 1
	var ende_tag: = 0
	var raum: = ""
	var pflanzen: = 0
	var substrat: = "erde"
	var quelle: = "" # Samen, Steckling von welcher Mutter
	var gramm: = 0.0
	var guete: = 0.0
	var thc: = 0.0
	var kwh: = 0.0
	var kosten: = 0.0
	var offen: = true

	func tage() -> int: return maxi(0, (ende_tag if ende_tag > 0 else start_tag) - start_tag)
	func gramm_je_watt() -> float: return gramm / maxf(kwh, 0.001)
	func zeile() -> String:
		if offen: return "#%d %s, Tag %d, %d Pflanzen in %s" % [nummer, name, tage(), pflanzen, raum]
		return "#%d %s: %.0f g, Güte %.2f, THC %.1f %%, %.0f Tage, %.2f g je kWh" % [nummer, name, gramm, guete, thc, tage(), gramm_je_watt()]

var eintraege: Array = []
var chargen: Array = []
var _naechste: = 1
# Wie viele Einträge aufgehoben werden. Danach fällt das Älteste raus.
var grenze: = 4000


func charge_neu(name: String, sorte: GrowSorte, raum: String, pflanzen: int, tag: int, quelle: = "Samen", substrat: = "erde") -> Charge:
	var c: = Charge.new()
	c.nummer = _naechste
	_naechste += 1
	c.name = name if name != "" else "%s %d" % [sorte.name if sorte else "Unbekannt", c.nummer]
	c.sorte = sorte
	c.raum = raum
	c.pflanzen = pflanzen
	c.start_tag = tag
	c.quelle = quelle
	c.substrat = substrat
	chargen.append(c)
	schreib(tag, "start", raum, "", "Charge %s angesetzt: %d Pflanzen, %s, %s" % [c.name, pflanzen, sorte.name if sorte else "?", quelle], {"charge": c.nummer})
	return c


func charge(nummer: int) -> Charge:
	for c in chargen: if c.nummer == nummer: return c
	return null


func offene_chargen() -> Array: return chargen.filter(func(c): return c.offen)


func charge_zu(c: Charge, tag: int, e: GrowErnte, kwh: = 0.0) -> void:
	if c == null: return
	c.offen = false
	c.ende_tag = tag
	c.kwh = kwh
	if e:
		c.gramm = e.trocken_gramm()
		c.guete = e.qualitaet
		c.thc = e.thc_jetzt()
	schreib(tag, "ernte", c.raum, "", "Charge %s abgeerntet: %.0f g, Güte %.2f" % [c.name, c.gramm, c.guete], {"charge": c.nummer})


# Ein Eintrag. was = Art der Handlung, wo = Raum oder Tisch, wer = Name.
func schreib(tag: int, was: String, wo: String, wer: String, text: String, daten: = {}) -> void:
	eintraege.append({"tag": tag, "was": was, "wo": wo, "wer": wer, "text": text, "daten": daten.duplicate()})
	if eintraege.size() > grenze: eintraege = eintraege.slice(eintraege.size() - grenze)


# Alles zu einer Charge, oder zu einem Tag, oder zu einer Art.
func suche(nach: = {}) -> Array:
	return eintraege.filter(func(e):
		for k in nach:
			if k == "charge":
				if int(e.daten.get("charge", -1)) != int(nach[k]): return false
			elif k == "von":
				if int(e.tag) < int(nach[k]): return false
			elif k == "bis":
				if int(e.tag) > int(nach[k]): return false
			elif str(e.get(k, "")) != str(nach[k]): return false
		return true)


# Alle Patzer. Das ist die Liste, die man dem Chef lieber nicht zeigt.
func patzer() -> Array: return eintraege.filter(func(e): return e.daten.get("patzer", false) or e.was == "verpasst")


# Was gestern lief, in Worten. Für den Morgen, wenn man reinkommt.
func tagesbericht(tag: int) -> String:
	var l: = suche({"tag": tag})
	if l.is_empty(): return "Am Tag %d ist nichts eingetragen." % tag
	var gut: = 0
	var schlecht: = []
	for e in l:
		if e.daten.get("patzer", false) or e.was == "verpasst": schlecht.append(e)
		elif not e.was in ["tag", "budget", "start"]: gut += 1
	var s: = "Tag %d: %s erledigt" % [tag, ("eine Arbeit" if gut == 1 else ("nichts" if gut == 0 else "%d Arbeiten" % gut))]
	if schlecht.is_empty(): return s + ", nichts schiefgegangen."
	s += (", eine Sache lief schief:\n" if schlecht.size() == 1 else ", %d Sachen liefen schief:\n" % schlecht.size())
	for e in schlecht: s += "  %s%s: %s\n" % [e.wo, (" (" + e.wer + ")") if e.wer != "" else "", e.text]
	return s


# Vergleicht eine Charge mit dem Schnitt aller fertigen. So findet man Ausreißer.
func vergleich(c: Charge) -> String:
	var fertig: = chargen.filter(func(x): return not x.offen and x.gramm > 0.0)
	if fertig.size() < 2 or c == null: return "Noch zu wenige Chargen zum Vergleichen."
	var s: = 0.0
	for x in fertig: s += x.gramm / maxf(x.pflanzen, 1)
	var schnitt: = s / fertig.size()
	var meins: = c.gramm / maxf(c.pflanzen, 1)
	var ab: = (meins / maxf(schnitt, 0.01) - 1.0) * 100.0
	var t: = "Charge %s: %.1f g je Pflanze, Schnitt %.1f g (%+.0f %%)." % [c.name, meins, schnitt, ab]
	if ab < -12.0:
		t += " Das ist deutlich weniger. Im Logbuch stehen dazu:"
		for e in suche({"charge": c.nummer}):
			if e.daten.get("patzer", false) or e.was == "verpasst": t += "\n  Tag %d: %s" % [e.tag, e.text]
	return t


func speichern() -> Dictionary:
	var cs: = []
	for c in chargen: cs.append({"nummer": c.nummer, "name": c.name, "sorte": c.sorte.speichern() if c.sorte else null, "start_tag": c.start_tag, "ende_tag": c.ende_tag,
		"raum": c.raum, "pflanzen": c.pflanzen, "substrat": c.substrat, "quelle": c.quelle, "gramm": c.gramm, "guete": c.guete, "thc": c.thc, "kwh": c.kwh, "kosten": c.kosten, "offen": c.offen})
	return {"eintraege": eintraege.duplicate(true), "chargen": cs, "naechste": _naechste}


static func aus(d: Dictionary) -> GrowBuch:
	var b: = GrowBuch.new()
	b.eintraege = d.get("eintraege", []).duplicate(true)
	b._naechste = int(d.get("naechste", 1))
	for x in d.get("chargen", []):
		var c: = Charge.new()
		for f in ["nummer", "name", "start_tag", "ende_tag", "raum", "pflanzen", "substrat", "quelle", "gramm", "guete", "thc", "kwh", "kosten", "offen"]: if x.has(f): c.set(f, x[f])
		if x.get("sorte") is Dictionary: c.sorte = GrowSorte.aus(x.sorte)
		b.chargen.append(c)
	return b
