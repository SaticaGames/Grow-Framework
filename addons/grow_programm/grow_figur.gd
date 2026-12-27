class_name GrowFigur
# Balduin Knaster führt durch die simulierten Grow-Berichte. Er ist frei erfunden.
# Er sagt nur, was in der Pflanze passiert und was zu tun ist. Kommentare gehören ins Voiceover.

const NAME := "Balduin Knaster"
const WER := "Botaniker aus dem Jahr 1896"
const BOGEN := "res://addons/grow_programm/figuren/balduin.png"

# Zu jedem Ereignis eine Information. "an:" = der Fehler beginnt, "aus:" = gefunden und behoben.
const INFO := {
	"start": ["Samen in feuchte Erde, rund 25 Grad. Er keimt in 2 bis 7 Tagen."],
	"keim": ["Erst zwei Keimblätter, dann echte Blätter. Jetzt nur wenig gießen."],
	"wuchs": ["Sie bildet Blätter und Wurzeln, bei 18 Stunden Licht am Tag.", "Mehr Blätter fangen mehr Licht. Hier entsteht der spätere Ertrag.", "Erst gießen, wenn der Topf leicht ist."],
	"toppen": ["Spitze abgeschnitten. Statt einem wachsen jetzt zwei Haupttriebe."],
	"binden": ["Triebe heruntergebunden. So bekommen alle gleich viel Licht."],
	"lst": ["Haupttrieb flach angebunden. Die Spitze steht nach ein bis zwei Tagen wieder auf."],
	"lst2": ["Nachgebunden. Die Seitentriebe holen auf, bis alle Spitzen auf einer Höhe sind."],
	"netz": ["Netz gespannt, 22 cm über der Erde. Was hindurchwächst, kommt wieder darunter."],
	"netz2": ["Jeder Trieb wird unter dem Netz eine Masche weiter geführt. So wird sie flach und breit."],
	"netz_voll": ["Das Netz ist zu 70 % voll. Jetzt auf 12 Stunden Licht umstellen."],
	"bluete_start": ["12 Stunden Nacht am Stück. Das löst die Blüte aus."],
	"bluete": ["Weiße Fäden: Die Blüte beginnt. Sie wird noch deutlich höher.", "Die Blüten werden dicker. Jetzt nutzt sie das meiste Licht.", "Harzdrüsen bilden sich. Luft unter 55 % beugt Schimmel vor."],
	"reif": ["Milchige Harzköpfe sind das Zeichen für die Ernte."],
	"an:zuviel_wasser": ["Die Erde bleibt nass. Die Wurzeln bekommen keine Luft."],
	"aus:zuviel_wasser": ["Topf anheben. Erst gießen, wenn er deutlich leichter ist."],
	"an:durst": ["Die Erde ist trocken. Sie schließt die Spaltöffnungen und wächst kaum."],
	"aus:durst": ["Langsam gießen, bis unten etwas herausläuft."],
	"an:zuviel_duenger": ["Zu viel Salz in der Erde. Die Blattspitzen verbrennen."],
	"aus:zuviel_duenger": ["Mit klarem Wasser spülen. Danach halb so stark düngen."],
	"an:zuwenig_duenger": ["Stickstoff fehlt. Zuerst werden unten die alten Blätter gelb."],
	"aus:zuwenig_duenger": ["Volldünger ins Gießwasser. Neue Blätter bleiben dann grün."],
	"an:hitze": ["Über 30 Grad im Zelt. Die Blattränder rollen sich hoch."],
	"aus:hitze": ["Mehr Abluft, Lampe höher. Ziel an den Spitzen: 24 bis 28 Grad."],
	"an:dunkel": ["Zu wenig Licht. Sie wird lang und dünn."],
	"aus:dunkel": ["Lampe näher heran. Neue Abstände zwischen den Blättern werden kürzer."],
	"an:feucht": ["Zu feuchte Luft. In dichten Blüten wächst Schimmel."],
	"aus:feucht": ["Schimmel großzügig wegschneiden, nicht verwenden. Luft unter 50 %."],
	"an:ph": ["Falscher pH-Wert. Die Wurzeln nehmen Nährstoffe schlechter auf."],
	"aus:ph": ["Gießwasser auf pH 6,0 bis 6,8 einstellen."],
	"an:spinnmilben": ["Spinnmilben sitzen unter den Blättern. Oben sieht man helle Pünktchen."],
	"aus:spinnmilben": ["Blätter abspülen, dann Raubmilben. Nach 9 Tagen wiederholen."],
	"an:blattlaeuse": ["Blattläuse saugen an den Trieben. Die Blätter werden klebrig."],
	"aus:blattlaeuse": ["Abspülen, dann Florfliegenlarven oder Schlupfwespen."],
	"an:thripse": ["Thripse hinterlassen silbrige Kratzer mit schwarzen Punkten."],
	"aus:thripse": ["Abspülen, Blautafeln aufhängen, dann Raubmilben."],
	"an:trauermuecken": ["Trauermücken legen ihre Eier in nasse Erde. Die Larven fressen Wurzeln."],
	"aus:trauermuecken": ["Erde oben abtrocknen lassen, Nematoden ins Gießwasser."],
	"an:mehltau": ["Mehltau: weißer Belag auf den Blättern, ein Pilz."],
	"aus:mehltau": ["Befallene Blätter weg. Luft trocken halten und bewegen."]}
# Woran sie eingegangen ist.
const TOT := {"zuviel_wasser": "Ohne Luft faulen die Wurzeln. Dann kommt kein Wasser mehr oben an.", "spinnmilben": "Die Milben haben zu viel Blattfläche zerstört.", "hitze": "Die Hitze hat mehr verbraucht, als sie bilden konnte.", "durst": "Ohne Wasser welkt sie irgendwann für immer."}

# n = das wievielte Mal dieses Ereignis kommt. Zur Blüte gehören die Sätze der Reihe nach.
static func satz(was: String, saat: int, n := 1) -> String:
	var l: Array = INFO.get(was, [])
	if l.is_empty(): return ""
	if was == "bluete": return l[n - 1] if n <= l.size() else l[l.size() - 1 - n % 2]
	return l[(absi(saat) + n) % l.size()]

const MIENEN := ["ruhig", "redet", "froh", "erschrickt", "blinzelt"]
static func bild(miene := "ruhig") -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = load(BOGEN)
	t.region = Rect2(MIENEN.find(miene) * 96, 0, 96, 112)
	return t
static func miene(was: String) -> String:
	return "froh" if was in ["ernte_viel", "ernte_mittel"] else "redet"
