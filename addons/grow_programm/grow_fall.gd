class_name GrowFall
# Aus einer Vermutung wird ein Fall: was heute zu tun ist, was in den nächsten Tagen, wann man
# nachsieht und woran man merkt, ob es hilft. Hilft es nicht, kommt die nächste Vermutung dran.
#
# Ein Fall liegt bei der Pflanze im Tagebuch: {"id", "ursache", "start", "schritte": [{"tag", "text",
#   "fertig"}], "pruefe", "rang": [andere Ursachen], "stand": "offen" | "geloest" | "verworfen", "ende", "mal"}

# heute: sofort. dann: [Tage später, was]. pruefe: nach so vielen Tagen nachsehen. besser: woran man es merkt.
# modell: welcher Fehler in GrowLauf dem entspricht, damit man es durchrechnen kann.
const PLAN := {
	"stickstoff": {"heute": ["Einmal mit Volldünger gießen, etwa EC 1,2 bis 1,6.", "Ein Foto von den unteren Blättern machen."], "dann": [[4, "Wieder düngen, wenn der Topf leicht ist."]], "pruefe": 7, "besser": "Neue Blätter sind satt grün, und das Gelb wandert nicht weiter nach oben.", "modell": "zuwenig_duenger"},
	"fade": {"heute": ["Nichts ändern. Harzköpfe unter der Lupe ansehen."], "dann": [], "pruefe": 5, "besser": "Nur alte Blätter werden gelb, die Blüten bleiben fest und gesund.", "modell": ""},
	"kalium": {"heute": ["pH vom Gießwasser messen: in Erde 6,0 bis 6,8, in Kokos 5,6 bis 6,2.", "Mit Blühdünger gießen, der genug Kalium hat."], "dann": [[4, "Noch einmal düngen, wenn der Topf leicht ist."]], "pruefe": 8, "besser": "Kein neues Blatt bekommt braune Ränder.", "modell": "zuwenig_duenger"},
	"kalzium": {"heute": ["Ventilator an, Luftfeuchte unter 65 % bringen.", "Nur bei weichem Wasser, Osmosewasser oder Kokos: CalMag zugeben."], "dann": [], "pruefe": 7, "besser": "Neue Blätter bleiben ohne Rostpunkte. Alte Punkte verschwinden nicht.", "modell": ""},
	"magnesium": {"heute": ["pH messen und in den richtigen Bereich bringen.", "Magnesium über das Gießwasser geben, zum Beispiel etwa 1 g Bittersalz je Liter, einmal."], "dann": [], "pruefe": 7, "besser": "Das Gelb zwischen den Adern breitet sich nicht weiter aus.", "modell": ""},
	"eisen": {"heute": ["pH vom Wasser und vom Ablauf messen.", "Mit Wasser gießen, das auf pH 6,0 eingestellt ist."], "dann": [[5, "pH vom Ablauf noch einmal messen."]], "pruefe": 7, "besser": "Die neuesten Blätter kommen grün statt hellgelb.", "modell": ""},
	"phosphor": {"heute": ["Temperatur der Erde messen. Unter 18 Grad: Topf vom kalten Boden nehmen.", "pH prüfen, dann normal weiter düngen."], "dann": [], "pruefe": 9, "besser": "Sie wächst wieder, neue Blätter sind normal grün.", "modell": ""},
	"ueberduengt": {"heute": ["Mit klarem Wasser spülen, etwa das Doppelte vom Topfvolumen, langsam.", "Überschuss ablaufen lassen, Untersetzer leeren."], "dann": [[4, "Erst gießen, wenn der Topf leicht ist. Nur klares Wasser."], [8, "Wieder düngen, höchstens halb so stark wie vorher."]], "pruefe": 8, "besser": "Neue Blätter sind heller und haben keine verbrannten Spitzen.", "modell": "zuviel_duenger"},
	"durst": {"heute": ["Langsam in zwei Runden gießen, bis unten etwas herausläuft."], "dann": [[2, "Topf anheben und merken, wie schwer er ist."]], "pruefe": 2, "besser": "Nach wenigen Stunden stehen die Blätter wieder.", "modell": "durst"},
	"staunaesse": {"heute": ["Nicht gießen. Untersetzer leeren, Löcher im Topf prüfen.", "Ventilator so stellen, dass er über den Topf bläst."], "dann": [[3, "Topf anheben. Erst gießen, wenn er deutlich leichter ist."]], "pruefe": 6, "besser": "Die Blätter heben sich wieder, und der Topf trocknet in zwei bis vier Tagen ab.", "modell": "zuviel_wasser"},
	"wurzelfaeule": {"heute": ["Topf austrocknen lassen. Im Wassertank: Pumpe prüfen, Wasser wechseln, unter 22 Grad halten.", "Braune, matschige Wurzeln entfernen, wenn du herankommst."], "dann": [[4, "Riecht es noch faul? Dann in frische, lockere Erde umtopfen."]], "pruefe": 7, "besser": "Neue weiße Wurzelspitzen, und sie hängt nicht mehr.", "modell": "zuviel_wasser"},
	"fusarium": {"heute": ["Pflanze sofort von den anderen trennen.", "Stängel unten aufschneiden: Ist er innen braun, entsorgen, samt Erde.", "Schere und Topf mit Chlorbleiche reinigen."], "dann": [], "pruefe": 3, "besser": "Die anderen Pflanzen bleiben gesund.", "modell": ""},
	"hitze": {"heute": ["Lampe höher hängen oder dimmen, Abluft stärker stellen.", "Temperatur direkt an den Triebspitzen messen."], "dann": [[1, "Zur heißesten Zeit noch einmal messen. Ziel: unter 29 Grad."]], "pruefe": 3, "besser": "Neue Blätter liegen flach, die Ränder rollen sich nicht mehr hoch.", "modell": "hitze"},
	"lichtbrand": {"heute": ["Lampe 10 bis 15 cm höher hängen oder auf 70 % dimmen."], "dann": [], "pruefe": 5, "besser": "Neue Triebspitzen sind grün. Verbrannte Stellen bleiben, wie sie sind.", "modell": ""},
	"dunkel": {"heute": ["Lampe näher heranholen oder stärker stellen, in zwei Schritten.", "Lange Triebe stützen oder herunterbinden."], "dann": [[3, "Zweiter Schritt: noch etwas näher, Hand unter die Lampe halten."]], "pruefe": 8, "besser": "Die neuen Abstände zwischen den Blättern sind kürzer.", "modell": "dunkel"},
	"spinnmilben": {"heute": ["Pflanze trennen, Blattunterseiten kräftig abspülen.", "Raubmilben bestellen. In der Blüte nichts auf die Blüten sprühen."], "dann": [[2, "Raubmilben ausbringen, Luft nicht unter 60 % trocken werden lassen."], [5, "Zehn Blätter umdrehen und zählen."], [9, "Zweite Runde Raubmilben oder noch einmal abspülen, die Eier überleben."]], "pruefe": 12, "besser": "Keine neuen hellen Pünktchen auf jungen Blättern.", "modell": "spinnmilben"},
	"gallmilben": {"heute": ["Pflanze trennen. Mit mindestens 30-facher Lupe Triebspitzen und Blattstiele absuchen.", "Befallene Triebe abschneiden und im Beutel wegwerfen."], "dann": [[4, "Noch einmal absuchen."], [8, "Raubmilben ausbringen, wenn sie noch da sind."]], "pruefe": 10, "besser": "Neue Triebspitzen sind wieder glänzend und gerade.", "modell": "spinnmilben"},
	"thripse": {"heute": ["Blautafeln aufhängen, Blätter abspülen.", "Raubmilben und Nematoden bestellen."], "dann": [[2, "Raubmilben auf die Blätter, Nematoden ins Gießwasser."], [9, "Tafeln zählen und Raubmilben wiederholen."]], "pruefe": 14, "besser": "Weniger Tiere auf den Tafeln, keine neuen silbrigen Stellen.", "modell": "thripse"},
	"blattlaeuse": {"heute": ["Läuse mit Wasser abspülen, stark befallene Triebe wegschneiden.", "Florfliegenlarven oder Schlupfwespen bestellen."], "dann": [[2, "Nützlinge ausbringen."], [5, "Noch einmal abspülen, wo keine Nützlinge sitzen."]], "pruefe": 10, "besser": "Neue Triebe sind sauber, nichts klebt mehr.", "modell": "blattlaeuse"},
	"weisse_fliege": {"heute": ["Gelbtafeln aufhängen, Blattunterseiten abspülen.", "Schlupfwespen bestellen."], "dann": [[3, "Schlupfwespen aufhängen."], [10, "Zweite Runde."]], "pruefe": 14, "besser": "Beim Anstoßen fliegt kaum noch etwas auf.", "modell": "blattlaeuse"},
	"trauermuecken": {"heute": ["Nicht gießen, bis die obersten zwei Fingerbreit trocken sind.", "Gelbtafeln knapp über der Erde aufstellen."], "dann": [[2, "Nematoden mit dem Gießwasser geben."], [14, "Zweite Runde Nematoden."]], "pruefe": 16, "besser": "Auf den Tafeln kommen kaum neue Mücken dazu.", "modell": "trauermuecken"},
	"mehltau": {"heute": ["Befallene Blätter abschneiden und in den Müll, nicht auf den Kompost.", "Lüfter an, Luft unter 50 bis 55 % bringen."], "dann": [[3, "Absuchen und neue Stellen entfernen."], [7, "Noch einmal absuchen."]], "pruefe": 9, "besser": "Kein neuer weißer Belag. Blüten mit Belag trotzdem nicht verwenden.", "modell": "mehltau"},
	"botrytis": {"heute": ["Befallene Blüte zwei Fingerbreit ins Gesunde abschneiden, vorsichtig in einen Beutel.", "Luft unter 50 % und in Bewegung bringen.", "Harzköpfe ansehen: Ist sie fast reif, jetzt ernten."], "dann": [[1, "Alle dicken Blüten von innen kontrollieren."], [2, "Wieder kontrollieren. Ab jetzt täglich."]], "pruefe": 3, "besser": "Drei Tage lang keine neue Stelle. Verschimmeltes nie verwenden.", "modell": "feucht"},
	"viroid": {"heute": ["Pflanze trennen, keine Stecklinge von ihr nehmen.", "Schere mit Chlorbleiche reinigen.", "Labortest machen lassen, wenn du von ihr weiter vermehren willst."], "dann": [], "pruefe": 14, "besser": "Heilen kann man es nicht. Es geht darum, dass die anderen gesund bleiben.", "modell": ""},
	"zwitter": {"heute": ["Säckchen und Bananen mit der Pinzette entfernen, vorher anfeuchten.", "In der Nacht ins dunkle Zelt setzen und Lichtlecks suchen."], "dann": [[3, "Ganz absuchen."], [6, "Noch einmal absuchen. Kommen viele nach, von den anderen trennen."]], "pruefe": 9, "besser": "Es kommen keine neuen Säckchen mehr.", "modell": ""}}

static func fall(p: Dictionary) -> Dictionary:
	for f in p.get("faelle", []): if f.stand == "offen": return f
	return {}

static func eroeffne(p: Dictionary, ursache: String, rang: Array, heute: int) -> Dictionary:
	if not p.has("faelle"): p["faelle"] = []
	var alt := fall(p)
	if not alt.is_empty(): schliesse(alt, "verworfen", heute)
	var pl: Dictionary = PLAN[ursache]
	var s := []
	for t in pl.heute: s.append({"tag": heute, "text": t, "fertig": false})
	for x in pl.dann: s.append({"tag": heute + int(x[0]), "text": x[1], "fertig": false})
	var f := {"id": p.faelle.size() + 1, "ursache": ursache, "start": heute, "schritte": s, "pruefe": heute + int(pl.pruefe), "rang": rang.filter(func(u): return u != ursache).slice(0, 4), "stand": "offen", "ende": -1, "mal": 1}
	p.faelle.append(f)
	return f

static func schliesse(f: Dictionary, wie: String, heute: int) -> void:
	f.stand = wie
	f.ende = heute

# Schritte, die heute oder früher dran waren und noch offen sind.
static func faellig(f: Dictionary, heute: int) -> Array: return f.schritte.filter(func(s): return not s.fertig and int(s.tag) <= heute)
static func naechster(f: Dictionary, heute: int) -> Dictionary:
	for s in f.schritte: if not s.fertig and int(s.tag) > heute: return s
	return {}
static func soll_pruefen(f: Dictionary, heute: int) -> bool: return heute >= int(f.pruefe)

# Antwort auf "Ist es besser geworden?". Gibt zurück, wie es weitergeht:
# {"stand", "satz", "neu": Ursache oder ""}
static func pruefe(f: Dictionary, antwort: String, heute: int) -> Dictionary:
	if antwort == "besser":
		schliesse(f, "geloest", heute)
		return {"stand": "geloest", "neu": "", "satz": "Gelöst nach %d Tagen. Es war sehr wahrscheinlich: %s." % [maxi(1, heute - int(f.start)), GrowDiagnose.URSACHEN[f.ursache].name]}
	if antwort == "gleich" and int(f.mal) < 2:
		f.mal = int(f.mal) + 1
		var mehr := maxi(2, int(PLAN[f.ursache].pruefe) / 2)
		f.pruefe = heute + mehr
		return {"stand": "offen", "neu": "", "satz": "Pflanzen brauchen Zeit. Alte Blätter erholen sich nicht, schau nur auf neue. In %d Tagen noch einmal nachsehen." % mehr}
	# Es hilft nicht: Dann war es wahrscheinlich etwas anderes.
	schliesse(f, "verworfen", heute)
	var n: String = f.rang[0] if not f.rang.is_empty() else ""
	return {"stand": "verworfen", "neu": n, "satz": "%s war es wohl nicht.%s" % [GrowDiagnose.URSACHEN[f.ursache].name, " Als Nächstes kommt infrage: %s." % GrowDiagnose.URSACHEN[n].name if n != "" else " Stell die Diagnose neu, am besten mit frischem Blick."]}

static func lade(l) -> Array:
	var r := []
	if not l is Array: return r
	for f in l:
		if not f is Dictionary or not PLAN.has(f.get("ursache", "")): continue
		var s := []
		for x in f.get("schritte", []): if x is Dictionary: s.append({"tag": int(x.get("tag", 0)), "text": str(x.get("text", "")).left(300), "fertig": bool(x.get("fertig", false))})
		r.append({"id": r.size() + 1, "ursache": str(f.ursache), "start": int(f.get("start", 0)), "schritte": s, "pruefe": int(f.get("pruefe", 0)), "rang": (f.get("rang", []) as Array).filter(func(u): return PLAN.has(u)), "stand": str(f.get("stand", "offen")) if f.get("stand", "") in ["offen", "geloest", "verworfen"] else "offen", "ende": int(f.get("ende", -1)), "mal": int(f.get("mal", 1))})
	return r


# --- Im Modell durchrechnen --------------------------------------------------------------------
# Drei Mal derselbe Grow: ohne das Problem, mit dem Problem und Hilfe ab heute, mit dem Problem
# und ohne Hilfe. Gibt den Ertrag im Verhältnis zur gesunden Pflanze zurück.
#
# lage: {"alter", "auto", "topf", "substrat", "seit"}     seit = wie viele Tage es schon besteht
static func plaene(ursache: String, lage: Dictionary, saat: int) -> Dictionary:
	var m: String = PLAN[ursache].modell
	if m == "": return {}
	var heute := float(lage.alter)
	var veg := roundi(clampf(heute - 7.0, 24.0, 60.0)) if bool(lage.get("bluete", false)) else roundi(clampf(heute + 7.0, 28.0, 60.0))
	if lage.has("bluetetag") and int(lage.bluetetag) >= 0: veg = clampi(int(lage.alter) - int(lage.bluetetag), 14, 90)
	var sub: String = {"Kokos": "coco", "Wassertank": "hydro"}.get(lage.get("worin", "Erde"), "erde")
	var g := {"saat": saat, "sorte": load("res://addons/grow_framework/sorten/white_widow.tres"), "auto": bool(lage.get("auto", false)), "substrat": sub, "topf": clampf(float(lage.get("topf", 11.0)), 3.0, 40.0), "flaeche": 0.25, "ppfd": 550.0, "veg_tage": veg, "temp": 25.0, "feuchte_wuchs": 60.0, "feuchte_bluete": 50.0, "ernte_bei": 1.0, "binden_ab": 0.8}
	var von := maxf(12.0, heute - float(lage.get("seit", 7)))
	var menge := 0.10 if float(lage.get("seit", 7)) >= 10.0 else 0.04
	var r := {}
	for x in [["gesund", []], ["hilfe", [{"id": m, "von": von, "bis": maxf(heute, von + 1.0), "menge": menge}]], ["nichts", [{"id": m, "von": von, "bis": -1, "menge": menge}]]]:
		var q := g.duplicate()
		q["fehler"] = x[1]
		q["kein_mehltau"] = m != "mehltau" or x[0] == "gesund"
		r[x[0]] = q
	return r
