class_name GrowDiagnose
extends RefCounted

# Diagnose nach festen Regeln, ohne KI.
#
# Für jede Ursache steht hier, wie oft man ein Zeichen dabei sieht (0 bis 1). Daraus rechnet der
# Satz von Bayes, was am besten zu den Antworten passt. Die nächste Frage ist immer die, die am
# meisten verrät. Man kann jeden Schritt nachrechnen: warum() zeigt, was für und gegen eine
# Ursache spricht.
#
# Die Häufigkeiten sind geschätzt, aus Beratungsblättern und Fachbüchern zusammengetragen,
# nicht an Tausenden Pflanzen gezählt.

const ZEICHEN := {
	"gelb_unten": "Werden zuerst die alten Blätter unten gelb?",
	"gelb_oben": "Sind die jüngsten Blätter oben hellgelb?",
	"adern_gruen": "Ist es zwischen den Adern gelb, während die Adern grün bleiben?",
	"rand_braun": "Sind Blattränder oder Spitzen braun und trocken?",
	"rostpunkte": "Gibt es rostbraune Punkte mitten auf dem Blatt?",
	"dunkelgruen": "Sind die Blätter sehr dunkelgrün und glänzend?",
	"kralle": "Biegen sich die Blattspitzen nach unten wie eine Kralle?",
	"rand_hoch": "Rollen sich die Blattränder nach oben?",
	"haengt_leicht": "Hängt sie, und der Topf ist leicht?",
	"haengt_schwer": "Hängt sie, obwohl der Topf schwer ist?",
	"eine_seite": "Welkt nur eine Seite oder ein einzelner Trieb?",
	"punkte_hell": "Siehst du viele feine helle Pünktchen auf den Blättern?",
	"gespinst": "Sind feine Fäden oder Gespinst zu sehen?",
	"silbrig": "Gibt es silbrige Kratzer mit kleinen schwarzen Punkten?",
	"klebrig": "Sind Blätter klebrig?",
	"tiere_blatt": "Sitzen sichtbare kleine Tiere unter den Blättern?",
	"fliegen_schwarz": "Fliegen kleine schwarze Mücken über der Erde?",
	"fliegen_weiss": "Fliegen kleine weiße Falter auf, wenn du sie anstößt?",
	"staub_weiss": "Liegt weißer Staub auf den Blättern, der sich abwischen lässt?",
	"polster_grau": "Ist in der Blüte graues, weiches Gewebe?",
	"blatt_loes": "Lassen sich einzelne Blätter leicht aus der Blüte ziehen?",
	"wurzel_braun": "Sind die Wurzeln braun, schleimig oder riechen faul?",
	"stiel_lila": "Sind Stiele und Blattadern lila, obwohl es nicht kalt ist?",
	"kuemmert": "Wächst sie kaum, ohne dass du siehst warum?",
	"brueche": "Sind Zweige brüchig, die Abstände kurz und die Blüten klein?",
	"spitze_bleich": "Sind nur die Stellen direkt unter der Lampe bleich oder verbrannt?",
	"triebe_matt": "Sind die Triebspitzen matt, stumpf oder verdreht?",
	"lang_duenn": "Ist sie lang und dünn mit großen Abständen?",
	"bananen": "Siehst du gelbe, bananenförmige Teile oder kleine Säckchen in der Blüte?",
	"schnell": "Kam es plötzlich, innerhalb von ein bis zwei Tagen?",
	"warm_trocken": "Ist es dort oft über 28 Grad oder sehr trocken?",
	"feucht": "Ist die Luft oft über 65 % feucht oder steht sie?",
	"viel_duenger": "Hast du zuletzt viel oder oft gedüngt?",
	"kein_duenger": "Hast du seit Wochen nicht gedüngt?",
	"spaete_bluete": "Ist sie in den letzten zwei, drei Wochen der Blüte?"}

# grund = wie häufig die Ursache überhaupt ist. zeichen = wie oft man es dabei sieht.
# Was nicht dasteht, kommt mit SONST vor.
const SONST := 0.03
const URSACHEN := {
	"stickstoff": {"name": "Stickstoffmangel", "grund": 0.11, "zeichen": {"gelb_unten": 0.95, "kein_duenger": 0.7, "kuemmert": 0.3, "stiel_lila": 0.2, "spaete_bluete": 0.2, "adern_gruen": 0.08},
		"tu": "Etwas Volldünger ins Gießwasser. Die gelben Blätter werden nicht wieder grün, aber die nächsten bleiben es."},
	"fade": {"name": "Normales Vergilben zum Schluss", "grund": 0.06, "zeichen": {"gelb_unten": 0.9, "spaete_bluete": 0.98, "stiel_lila": 0.3, "rand_braun": 0.25},
		"tu": "Nichts. Zum Ende räumt sie ihre alten Blätter selbst leer."},
	"kalium": {"name": "Kaliummangel", "grund": 0.05, "zeichen": {"rand_braun": 0.92, "gelb_unten": 0.5, "kein_duenger": 0.5, "adern_gruen": 0.15, "rand_hoch": 0.2},
		"tu": "Volldünger mit genug Kalium, pH prüfen."},
	"kalzium": {"name": "Kalziummangel", "grund": 0.07, "zeichen": {"rostpunkte": 0.93, "triebe_matt": 0.35, "feucht": 0.45, "rand_braun": 0.2},
		"tu": "Luft bewegen und nicht zu feucht halten, denn Kalzium kommt nur mit dem Wasserstrom. Bei weichem Wasser Kalzium zugeben."},
	"magnesium": {"name": "Magnesiummangel", "grund": 0.07, "zeichen": {"adern_gruen": 0.95, "gelb_unten": 0.7, "rostpunkte": 0.2, "rand_hoch": 0.15},
		"tu": "pH prüfen, dann Magnesium über das Gießwasser."},
	"eisen": {"name": "Eisenmangel, meist durch zu hohen pH", "grund": 0.05, "zeichen": {"gelb_oben": 0.96, "adern_gruen": 0.75, "kuemmert": 0.25},
		"tu": "pH im Topf messen und senken. Eisen ist meistens da, aber bei hohem pH kommt es nicht in die Wurzel."},
	"phosphor": {"name": "Phosphormangel", "grund": 0.02, "zeichen": {"dunkelgruen": 0.6, "stiel_lila": 0.6, "rostpunkte": 0.35, "kuemmert": 0.55, "kein_duenger": 0.5},
		"tu": "Selten bei normalem Dünger. Erst pH und Temperatur der Erde prüfen: Unter 15 Grad nimmt sie kaum Phosphor auf."},
	"ueberduengt": {"name": "Überdüngt", "grund": 0.10, "zeichen": {"dunkelgruen": 0.85, "kralle": 0.85, "rand_braun": 0.75, "viel_duenger": 0.9},
		"tu": "Mit klarem Wasser durchspülen, bis unten viel herausläuft. Danach halb so stark düngen."},
	"durst": {"name": "Durst", "grund": 0.07, "zeichen": {"haengt_leicht": 0.97, "schnell": 0.85, "rand_braun": 0.2, "warm_trocken": 0.4},
		"tu": "Langsam gießen, bis unten etwas herausläuft. Nach ein paar Stunden steht sie wieder."},
	"staunaesse": {"name": "Zu viel Wasser", "grund": 0.10, "zeichen": {"haengt_schwer": 0.95, "gelb_unten": 0.35, "fliegen_schwarz": 0.3, "kuemmert": 0.4, "kralle": 0.2, "wurzel_braun": 0.15},
		"tu": "Nicht gießen, bis der Topf wieder leicht ist. Der Topf braucht Löcher und darf nicht im Wasser stehen."},
	"wurzelfaeule": {"name": "Wurzelfäule", "grund": 0.04, "zeichen": {"wurzel_braun": 0.95, "haengt_schwer": 0.8, "kuemmert": 0.6, "gelb_unten": 0.4, "schnell": 0.3},
		"tu": "Wurzeln brauchen Luft: weniger gießen, im Tank Pumpe an und Wasser unter 22 Grad."},
	"fusarium": {"name": "Fusarium-Welke", "grund": 0.02, "zeichen": {"eine_seite": 0.85, "haengt_schwer": 0.5, "gelb_unten": 0.45, "schnell": 0.45, "wurzel_braun": 0.35},
		"tu": "Stängel aufschneiden: Ist er innen braun, ist es wahrscheinlich. Pflanze und Erde wegwerfen, Topf nicht wieder nehmen."},
	"hitze": {"name": "Hitzestress", "grund": 0.06, "zeichen": {"rand_hoch": 0.9, "warm_trocken": 0.95, "schnell": 0.45, "rand_braun": 0.25},
		"tu": "Temperatur an den Triebspitzen messen. Lampe höher oder dimmen, mehr Abluft."},
	"lichtbrand": {"name": "Zu viel Licht von oben", "grund": 0.05, "zeichen": {"spitze_bleich": 0.96, "rand_hoch": 0.4, "warm_trocken": 0.3},
		"tu": "Lampe höher hängen oder dimmen."},
	"dunkel": {"name": "Zu wenig Licht", "grund": 0.05, "zeichen": {"lang_duenn": 0.96, "kuemmert": 0.3, "gelb_unten": 0.25},
		"tu": "Mehr Licht: Lampe näher oder stärker."},
	"spinnmilben": {"name": "Spinnmilben", "grund": 0.07, "zeichen": {"punkte_hell": 0.95, "gespinst": 0.55, "warm_trocken": 0.65, "tiere_blatt": 0.45, "gelb_unten": 0.2},
		"tu": "Mit der Lupe die Blattunterseiten ansehen. Raubmilben, oder mehrmals einsprühen, weil die Eier überleben. In der späten Blüte nichts mehr auf die Blüten sprühen."},
	"gallmilben": {"name": "Hanfgallmilben", "grund": 0.02, "zeichen": {"triebe_matt": 0.85, "rand_hoch": 0.75, "kuemmert": 0.6, "warm_trocken": 0.4},
		"tu": "Ohne starke Lupe unsichtbar. Triebspitzen und Blattstiele absuchen, befallene Pflanzen trennen."},
	"thripse": {"name": "Thripse", "grund": 0.06, "zeichen": {"silbrig": 0.96, "punkte_hell": 0.3, "tiere_blatt": 0.45},
		"tu": "Blaue Tafeln, Raubmilben, Nematoden gegen die Puppen in der Erde."},
	"blattlaeuse": {"name": "Blattläuse", "grund": 0.05, "zeichen": {"klebrig": 0.85, "tiere_blatt": 0.95, "triebe_matt": 0.25},
		"tu": "Abspülen, Florfliegenlarven oder Schlupfwespen. Ameisen fernhalten, die schützen die Läuse."},
	"weisse_fliege": {"name": "Weiße Fliegen", "grund": 0.03, "zeichen": {"fliegen_weiss": 0.97, "klebrig": 0.6, "tiere_blatt": 0.5},
		"tu": "Gelbtafeln, Schlupfwespen, Blattunterseiten einsprühen."},
	"trauermuecken": {"name": "Trauermücken", "grund": 0.06, "zeichen": {"fliegen_schwarz": 0.97, "haengt_schwer": 0.35, "kuemmert": 0.25},
		"tu": "Oben abtrocknen lassen, Gelbtafeln, Nematoden angießen."},
	"mehltau": {"name": "Echter Mehltau", "grund": 0.05, "zeichen": {"staub_weiss": 0.97, "feucht": 0.6},
		"tu": "Befallene Blätter weg, Luft bewegen. Blüten mit Mehltau nicht verwenden."},
	"botrytis": {"name": "Knospenfäule", "grund": 0.05, "zeichen": {"polster_grau": 0.93, "blatt_loes": 0.85, "feucht": 0.8, "spaete_bluete": 0.75, "schnell": 0.5},
		"tu": "Großzügig wegschneiden und wegwerfen, auch das Gesunde daneben. Luft trockener. Verschimmelte Blüten nicht verwenden, auch nicht den Rest davon."},
	"viroid": {"name": "Hop Latent Viroid", "grund": 0.03, "zeichen": {"brueche": 0.85, "kuemmert": 0.8, "triebe_matt": 0.2},
		"tu": "Sicher sagt es nur ein Labortest. Bis dahin keine Stecklinge davon und Schere mit Chlorbleiche reinigen."},
	"zwitter": {"name": "Zwitter", "grund": 0.03, "zeichen": {"bananen": 0.97, "warm_trocken": 0.2, "spaete_bluete": 0.4},
		"tu": "Lichtlecks in der Nacht suchen. Einzelne Säckchen entfernen, bei vielen von anderen Pflanzen trennen."}}

# Antworten: Zeichen -> true oder false. Was fehlt, ist unbekannt.
var antworten := {}
var _gefragt := []


static func _p(u: String, z: String) -> float: return float(URSACHEN[u].zeichen.get(z, SONST))

func antworte(zeichen: String, ja) -> void:
	_gefragt.append(zeichen)
	if ja == null: antworten.erase(zeichen)
	else: antworten[zeichen] = bool(ja)

func zurueck() -> void:
	if _gefragt.is_empty(): return
	antworten.erase(_gefragt.pop_back())

func gefragt() -> int: return _gefragt.size()

# Alle Ursachen mit ihrer Wahrscheinlichkeit, die beste zuerst: [[id, p], ...]
func ergebnis() -> Array:
	var l := []
	var summe := 0.0
	for u in URSACHEN:
		var p: float = URSACHEN[u].grund
		for z in antworten: p *= _p(u, z) if antworten[z] else 1.0 - _p(u, z)
		l.append([u, p])
		summe += p
	for x in l: x[1] /= summe
	l.sort_custom(func(a, b): return a[1] > b[1])
	return l

static func _unordnung(l: Array) -> float:
	var s := 0.0
	for x in l: if x[1] > 0.0000001: s -= x[1] * log(x[1])
	return s

# Die Frage, nach der man im Schnitt am meisten weiß. Leer, wenn keine mehr hilft.
func naechste_frage() -> String:
	var l := ergebnis()
	var jetzt := _unordnung(l)
	var beste := ""
	var gewinn := 0.015
	for z in ZEICHEN:
		if z in _gefragt: continue
		var ja := []
		var nein := []
		var p_ja := 0.0
		for x in l:
			ja.append([x[0], x[1] * _p(x[0], z)])
			nein.append([x[0], x[1] * (1.0 - _p(x[0], z))])
			p_ja += x[1] * _p(x[0], z)
		for x in ja: x[1] /= p_ja
		for x in nein: x[1] /= 1.0 - p_ja
		var g := jetzt - p_ja * _unordnung(ja) - (1.0 - p_ja) * _unordnung(nein)
		if g > gewinn:
			gewinn = g
			beste = z
	return beste

# Genug gewusst? Ab 85 % und wenigstens einem Zeichen, das man wirklich gesehen hat.
func sicher() -> bool: return ergebnis()[0][1] > 0.85 and true in antworten.values()

# Hat man überhaupt etwas gesehen? Wer alles verneint, bekommt keine Diagnose.
func nichts_gesehen() -> bool: return not (true in antworten.values())

# Was dafür und dagegen spricht, in Worten.
func warum(u: String) -> Dictionary:
	var d := {"dafuer": [], "dagegen": []}
	for z in antworten:
		var p := _p(u, z)
		if antworten[z] and p > 0.3: d.dafuer.append(z)
		elif antworten[z] and p < 0.1: d.dagegen.append(z)
		elif not antworten[z] and p > 0.6: d.dagegen.append(z)
	return d
