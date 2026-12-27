class_name GrowRat

# "Soll ich ...?" Feste Regeln für die Entscheidungen, bei denen Anfänger am häufigsten fragen.
#
# Jede Frage hat ein paar Angaben. Die Regeln werden von oben nach unten geprüft, die erste, die
# zutrifft, gilt. Jede Regel: [Bedingung, Ampel, Antwort, Grund]
#   Ampel: "ja", "warte", "nein", "egal"

# Angaben: Name -> [Wort, Art, ...]. Art "ja" ist ja/nein, "zahl" ist [von, bis, Schritt, Vorgabe, Einheit].
const ANGABEN := {
	"auto": ["Autoflower?", "ja"], "krank": ["Krank, schlapp oder frisch umgetopft?", "ja"], "bluete": ["Blüht sie schon?", "ja"],
	"knoten": ["Blattpaare am Haupttrieb", "zahl", [1, 12, 1, 5, ""]], "bluetetag": ["Blütetag", "zahl", [0, 90, 1, 21, ""]],
	"hoehe": ["Höhe", "zahl", [5, 150, 1, 40, " cm"]], "platz": ["Platz bis zur Lampe, vom Topfrand", "zahl", [30, 220, 5, 120, " cm"]],
	"dicht": ["Blätter liegen dicht aufeinander?", "ja"], "feucht": ["Luft oft über 60 %?", "ja"],
	"wurzeln": ["Wurzeln schauen unten heraus?", "ja"], "schnell_trocken": ["Topf nach einem Tag wieder leicht?", "ja"],
	"spitzen": ["Spitzen braun und Blätter dunkelgrün?", "ja"], "hell": ["Neue Blätter hellgrün?", "ja"], "unten_gelb": ["Untere Blätter gelb?", "ja"],
	"erde": ["Frische, vorgedüngte Erde?", "ja"], "wochen_erde": ["Wochen in dieser Erde", "zahl", [0, 12, 1, 2, ""]],
	"weich": ["Weiches Wasser oder Osmosewasser?", "ja"], "kokos": ["Wächst sie in Kokos?", "ja"], "rost": ["Rostpunkte auf den Blättern?", "ja"], "ph_ok": ["pH gemessen und in Ordnung?", "ja"],
	"reif": ["In zwei Wochen Ernte?", "ja"]}

const FRAGEN := {
	"toppen": ["Soll ich toppen?", ["auto", "krank", "bluete", "knoten"]],
	"entlauben": ["Soll ich entlauben?", ["krank", "auto", "dicht", "feucht", "bluete", "bluetetag"]],
	"umstellen": ["Soll ich auf 12 Stunden umstellen?", ["auto", "krank", "hoehe", "platz"]],
	"spuelen": ["Soll ich spülen?", ["spitzen", "reif", "erde"]],
	"duengen": ["Soll ich düngen?", ["spitzen", "erde", "wochen_erde", "hell", "unten_gelb", "reif"]],
	"calmag": ["Brauche ich CalMag?", ["rost", "ph_ok", "weich", "kokos"]],
	"umtopfen": ["Soll ich umtopfen?", ["bluete", "auto", "wurzeln", "schnell_trocken"]]}

static func antworte(frage: String, a: Dictionary) -> Dictionary:
	var r := _regel(frage, a)
	return {"ampel": r[0], "satz": r[1], "grund": r[2]}

static func _j(a: Dictionary, k: String) -> bool: return bool(a.get(k, false))
static func _z(a: Dictionary, k: String) -> float: return float(a.get(k, ANGABEN[k][2][3]))

static func _regel(f: String, a: Dictionary) -> Array:
	match f:
		"toppen":
			if _j(a, "bluete"): return ["nein", "Nein, sie blüht schon.", "Ein Schnitt in der Blüte kostet Blüten und bringt keine neuen Triebe mehr."]
			if _j(a, "krank"): return ["warte", "Warte, bis sie wieder gesund wächst.", "Nach einem Schnitt braucht sie ein paar Tage Kraft, um neu auszutreiben."]
			if _z(a, "knoten") < 4: return ["warte", "Warte, bis sie vier bis sechs Blattpaare hat.", "Vorher ist sie zu klein und verliert zu viel Blatt."]
			if _j(a, "auto"): return ["warte", "Lieber nicht. Bieg sie stattdessen sanft herunter.", "Autoflower blühen nach ihrem Alter. Die Tage zum Erholen holt sie nicht wieder auf."]
			return ["ja", "Ja, über dem vierten bis sechsten Blattpaar.", "Zwei Triebe übernehmen, sie wird breiter. Gib ihr danach zwei Wochen, bevor du sie blühen lässt."]
		"entlauben":
			if _j(a, "krank"): return ["nein", "Nein, erst muss sie gesund sein.", "Blätter sind ihre Kraftwerke. Nur ganz abgestorbene dürfen weg."]
			if _j(a, "bluete") and _z(a, "bluetetag") > 45: return ["nein", "Nein, jetzt nicht mehr viel.", "Zum Schluss räumt sie ihre Blätter selbst leer und steckt alles in die Blüten. Nur faule oder nasse Stellen freimachen."]
			if _j(a, "dicht") and _j(a, "feucht"): return ["ja", "Ja, ein paar Blätter in der Mitte.", "Dichtes Laub und feuchte Luft führen zu Schimmel. Nimm höchstens ein Fünftel auf einmal, zuerst die im Schatten."]
			if _j(a, "auto"): return ["warte", "Nur wenn Blätter die Blüten ganz verdecken. Zur Seite stecken reicht oft.", "Autoflower haben wenig Zeit, sich zu erholen."]
			if _j(a, "dicht"): return ["egal", "Kannst du, musst du nicht.", "Ob starkes Entlauben mehr bringt, ist nicht geklärt. Ein paar Schattenblätter schaden nicht."]
			return ["nein", "Nein, lass sie dran.", "Licht kommt durch und Luft auch. Dann bringt jedes Blatt Zucker."]
		"umstellen":
			if _j(a, "auto"): return ["egal", "Nicht nötig. Autoflower blühen von selbst.", "Lass das Licht bei 18 Stunden, das bringt mehr als 12."]
			if _j(a, "krank"): return ["warte", "Warte, bis sie wieder gesund wächst.", "In der Blüte holt sie einen schlechten Start nicht mehr auf."]
			# Nach dem Umstellen wird sie anderthalb- bis dreimal so hoch, dazu 30 cm Abstand zur Lampe.
			var frei := _z(a, "platz") - 30.0
			var hoch := _z(a, "hoehe")
			if hoch * 1.5 > frei: return ["ja", "Ja, sofort. Es wird schon eng.", "Bei %d cm wird sie mindestens %d cm hoch, frei sind mit Abstand zur Lampe %d. Bieg sie zusätzlich herunter." % [int(hoch), int(hoch * 1.5), int(frei)]]
			if hoch * 2.0 >= frei: return ["ja", "Ja, jetzt ist ein guter Zeitpunkt.", "Sie wird meist etwa doppelt so hoch, also rund %d cm. Frei sind mit Abstand zur Lampe %d." % [int(hoch * 2.0), int(frei)]]
			return ["warte", "Du kannst noch warten, bis sie etwa %d cm hoch ist." % int(frei / 2.0), "Je größer sie in die Blüte geht, desto mehr trägt sie. Etwa die Hälfte vom freien Platz ist ein gutes Maß."]
		"spuelen":
			if _j(a, "spitzen"): return ["ja", "Ja. Mit viel klarem Wasser, bis unten etwa das Doppelte vom Topf durch ist.", "Dunkle Blätter mit braunen Spitzen heißen zu viel Dünger. Danach erst wieder gießen, wenn der Topf leicht ist, und halb so stark düngen."]
			if _j(a, "reif"): return ["egal", "Muss nicht sein.", "Spülen vor der Ernte soll den Geschmack verbessern. Blindversuche haben das bisher nicht klar gezeigt. Den Dünger wegzulassen spart Geld."]
			return ["nein", "Nein, es gibt keinen Grund.", "Ohne Überdüngung wäscht Spülen nur Nahrung heraus und macht die Erde tagelang nass."]
		"duengen":
			if _j(a, "spitzen"): return ["nein", "Nein, sie hat schon zu viel.", "Braune Spitzen an dunklen Blättern. Zwei- bis dreimal nur Wasser geben."]
			if _j(a, "reif"): return ["nein", "Nein, nicht mehr nötig.", "In den letzten zwei Wochen lebt sie von dem, was in Blättern und Erde ist. Gelbe Blätter sind jetzt normal."]
			if _j(a, "erde") and _z(a, "wochen_erde") < 3: return ["warte", "Noch nicht.", "Vorgedüngte Erde reicht meist drei bis vier Wochen. Zu frühes Düngen verbrennt junge Pflanzen."]
			if _j(a, "unten_gelb") or _j(a, "hell"): return ["ja", "Ja, mit halber Menge anfangen.", "Hellgrün oder unten gelb heißt meistens Hunger. Prüf vorher, ob der Topf nicht dauernd nass ist, das sieht ähnlich aus."]
			if _j(a, "erde"): return ["warte", "Noch nicht nötig, solange sie sattgrün ist.", "Schau auf die unteren Blätter. Werden sie heller, dann fang mit halber Menge an."]
			return ["ja", "Ja, bei jedem zweiten Gießen und eher schwach.", "Auf der Packung steht meist die Höchstmenge. Mit der Hälfte anfangen, dann steigern."]
		"calmag":
			if _j(a, "rost") and not _j(a, "ph_ok"): return ["warte", "Erst den pH messen.", "Kalzium und Magnesium sind oft da, kommen aber bei falschem pH nicht in die Wurzel. Dann hilft mehr davon nicht."]
			if _j(a, "kokos"): return ["ja", "Ja, in Kokos gehört es dazu.", "Kokos hält Kalzium und Magnesium fest. Viele Kokos-Dünger haben es schon drin, schau auf die Packung."]
			if _j(a, "weich"): return ["ja", "Ja, eine kleine Menge.", "In weichem Wasser ist kaum Kalzium. Bis EC 0,3 bis 0,4 aufdüngen, dann den normalen Dünger dazu."]
			if _j(a, "rost"): return ["warte", "Vermutlich liegt es an der Luft, nicht am Dünger.", "Kalzium wandert nur mit dem Wasserstrom. Steht feuchte Luft, kommt es oben nicht an. Erst Ventilator und Luftfeuchte prüfen."]
			return ["nein", "Nein.", "Hartes Leitungswasser bringt genug mit. Ohne Zeichen auf den Blättern brauchst du nichts extra."]
		"umtopfen":
			if _j(a, "bluete"): return ["nein", "Nein, nicht mehr in der Blüte.", "Sie bildet jetzt kaum neue Wurzeln und verliert Zeit. Lieber öfter gießen."]
			if _j(a, "auto"): return ["nein", "Lieber nicht. Autoflower gleich in den Endtopf.", "Jede Störung kostet Tage, die sie nicht aufholt. Wenn es sein muss, den Ballen ganz lassen."]
			if _j(a, "wurzeln") or _j(a, "schnell_trocken"): return ["ja", "Ja, etwa auf die doppelte Größe.", "Der Topf ist durchwurzelt. Vorher nicht gießen, dann hält der Ballen zusammen, danach angießen."]
			return ["warte", "Noch nicht.", "Im viel zu großen Topf bleibt die Erde zu lange nass. Warte, bis unten Wurzeln kommen oder der Topf schnell trocken wird."]
	return ["egal", "", ""]
