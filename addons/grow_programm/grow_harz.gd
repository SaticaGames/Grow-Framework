class_name GrowHarz
extends RefCounted
# Das Harzbuch im Programm: 32 Hasch-Arten mit Quellen und die eigene Sammlung.
# Texte und Zeichnungen stammen aus dem Harzbuch (der Web-App) und sind dort entstanden.
#
# Ein Stück: {"id", "name", "art", "land", "form", "farbe", "macher", "erhalten", "weg", "sterne" (1 bis 6),
#   "notiz", "echt", "her": {"sorte", "pflanze", "methode", "ein", "raus"} oder {}}     Tage wie im Tagebuch

const FORMEN := ["Platte", "Ei", "Loses Sift", "Brocken"]
const FARBEN := ["Hellblond", "Goldbraun", "Rotbraun", "Olivgrün", "Dunkelbraun", "Schwarz"]
const LAENDER := ["Marokko", "USA", "Libanon", "Afghanistan", "Pakistan", "Indien", "Nepal", "Türkei", "Weltweit"]
const METHODEN := ["Trockensieb", "Frozen Sift", "Static Sift", "Eiswasser", "Handgerieben", "Rosin"]
const CODE := {"Marokko": "MA", "USA": "US", "Libanon": "LB", "Afghanistan": "AF", "Pakistan": "PK", "Indien": "IN", "Nepal": "NP", "Türkei": "TR", "Deutschland": "DE", "Spanien": "ES", "Niederlande": "NL", "Eigener Anbau": "EA"}
const BOGEN := ["beldia", "khardala", "critical", "gaouriya", "savonnette", "zerozero", "fullmelt", "liverosin", "freshpress", "coldcure", "frenchy", "libanon-gelb", "libanon-rot", "afghane", "shirak", "awal", "charas", "malana", "templeball", "tuerke", "drysift", "static", "bubble", "fullspectrum", "mousse", "workerdry", "premiumdry", "workerfrozen", "premiumfrozen", "doublestatic", "wpff", "wpss", "f0_0", "f0_1", "f0_2", "f0_3", "f0_4", "f0_5", "f1_0", "f1_1", "f1_2", "f1_3", "f1_4", "f1_5", "f2_0", "f2_1", "f2_2", "f2_3", "f2_4", "f2_5", "f3_0", "f3_1", "f3_2", "f3_3", "f3_4", "f3_5"]
const ARTEN := [
	{"id": "beldia", "name": "Beldia", "auch": "Beldiya, Kif, Ketama", "land": "Marokko", "region": "Rif", "methode": "Trockensieb", "form": "Platte", "farbe": "Hellblond", "kurz": "Hasch aus dem heimischen Kif des Rif", "text": "Beldia heißt die traditionelle Pflanze des Rif. Sie wird im Winter gesät und kommt mit Regen aus. Der Ertrag ist klein: rund ein Kilo Hasch aus hundert Kilo Pflanze, moderne Hybride schaffen das Fünf- bis Zehnfache. Forscher warnen, dass die alten Linien durch Einkreuzung verschwinden. Wie ursprünglich der heutige Kif noch ist, ist umstritten: Eine Quelle vermutet, dass schon in den 1980ern Sorten aus dem Nahen Osten den alten Kif ersetzt haben.", "q": ["Jordan Times, Hybride verdrängen marokkanischen Kif", "Africanews 2019, Marokko und die Hybride", "Bachir u. a. 2021, Geschichte und Merkmale der marokkanischen Sorten", "Chouvy und Macfarlane 2018, Neuerungen im marokkanischen Anbau"]},
	{"id": "khardala", "name": "Khardala", "auch": "Khardela, Berraniya", "land": "Marokko", "region": "Rif", "methode": "Trockensieb", "form": "Platte", "farbe": "Goldbraun", "kurz": "Der Hybrid, der das Rif verändert hat", "text": "Der Name bedeutet Mischung. Manche nennen die Sorte auch Berraniya, die Fremde. Feldbesuche zeigten sie 2013 als meistverbreitete Sorte im Rif. Ihr Stammbaum ist unbekannt, beschrieben wird sie als sativa-betonter Hybrid.", "q": ["Chouvy, The New Moroccan Hashish", "Chouvy, Hybride im Rif"]},
	{"id": "critical", "name": "Critical (Marokko)", "auch": "Critikal", "land": "Marokko", "region": "Rif", "methode": "Trockensieb", "form": "Platte", "farbe": "Goldbraun", "kurz": "Ertragreich, aber durstig", "text": "Diese Hybridsorte wächst anders als Beldia im trockenen Sommer und muss stark bewässert werden. Das ist im Rif ein Streitpunkt, weil Wasser dort knapp ist und größere Produzenten den Anbau auch in dürren Lagen durchsetzen sollen.", "q": ["Jordan Times, Hybride verdrängen marokkanischen Kif"]},
	{"id": "gaouriya", "name": "Gaouriya und Romiya", "auch": "Gawriya, Rumiya", "land": "Marokko", "region": "Rif", "methode": "Trockensieb", "form": "Platte", "farbe": "Goldbraun", "kurz": "Hybride mit Namen für „die Europäische“ und „die Fremde“", "text": "Mehrere neue Sorten im Rif tragen ihre Herkunft im Namen. Gaouriya steht umgangssprachlich für europäisch, Romiya kommt von den Römern und meint die Fremde. Beide gehören zur Welle importierter Hybride, die den Kif verdrängt hat.", "q": ["Chouvy, Hybride im Rif"]},
	{"id": "savonnette", "name": "Savonnette", "auch": "Seife, Soap Bar, Standard-Marokkaner", "land": "Marokko", "region": "Rif", "methode": "Trockensieb", "form": "Platte", "farbe": "Dunkelbraun", "kurz": "Die klassische Seifenform der Exportware", "text": "Savonnette heißt Seifenstück, nach der Form der gepressten Blöcke. Die klassische Exportware galt als schwach, mit rund 8 Prozent THC. Durch die neuen Hybride lag der Schnitt bei Funden in Frankreich 2012 schon bei etwa 16 Prozent.", "q": ["Chouvy, The New Moroccan Hashish"]},
	{"id": "zerozero", "name": "Zero Zero (00)", "auch": "00, Double Zero, 0-0", "land": "Marokko", "region": "Rif", "methode": "Trockensieb", "form": "Platte", "farbe": "Hellblond", "kurz": "Die feinste Güte aus den ersten Siebungen", "text": "00 ist keine Sorte, sondern eine Güte. Gemeint sind die ersten, saubersten Siebungen mit wenig Pflanzenresten. Ein alter Reisebericht nennt zwei bis drei Kilo davon aus hundert Kilo Pflanzen und beschreibt gelblich blonde Platten, die kaum Druck brauchen, weil das Pulver von selbst klebt. Seine eigene, noch feinere Auslese taufte der Autor einfach selbst 0000.", "q": ["Reisebericht über die Haschherstellung in Marokko (Textarchiv)", "Green Rush News, Geschichte des Haschs"]},
	{"id": "fullmelt", "name": "6 Star Hash", "auch": "Full Melt, Six Star, Ice Wax", "land": "USA", "region": "", "methode": "Eiswasser", "form": "Loses Sift", "farbe": "Hellblond", "kurz": "Eiswasser-Hasch, das restlos schmilzt", "text": "In den USA wird Eiswasser-Hasch meist mit ein bis sechs Sternen bewertet. Sechs Sterne heißt, dass es beim Erhitzen flüssig wird und fast nichts zurückbleibt. Die Skala ist üblich, aber nicht amtlich geregelt.", "q": ["Weedmaps, Full melt hash", "Leafly, What is hash", "Northwest Leaf, Dab Vocab"]},
	{"id": "liverosin", "name": "Live Rosin", "auch": "Live Hash Rosin", "land": "USA", "region": "", "methode": "Rosin", "form": "Brocken", "farbe": "Hellblond", "kurz": "Aus frisch gefrorenem Material, erst gewaschen, dann gepresst", "text": "Frisch gefrorene Blüten werden zu Eiswasser-Hasch gewaschen und dieses dann zu Rosin gepresst. Weil die Pflanze nie getrocknet wurde, gilt das Aroma als heller und vielschichtiger als bei Rosin aus getrockneten Blüten. Es ist aufwendiger und deshalb meist teurer.", "q": ["Weedmaps, Solventless concentrates"]},
	{"id": "freshpress", "name": "Fresh Press Rosin", "auch": "Fresh Press", "land": "USA", "region": "", "methode": "Rosin", "form": "Brocken", "farbe": "Goldbraun", "kurz": "Direkt vom Papier ins Glas", "text": "Rosin, das nach dem Pressen ohne Reifung ins Glas kommt. Beschrieben wird es als glasig und dehnbar, fast wie Karamell.", "q": ["Northwest Leaf, Dab Vocab"]},
	{"id": "coldcure", "name": "Cold Cure Rosin", "auch": "Cold Cure", "land": "USA", "region": "", "methode": "Rosin", "form": "Brocken", "farbe": "Hellblond", "kurz": "Kalt gereift, bis es cremig wird", "text": "Nach dem Pressen ruht das Rosin kühl im Glas, je nach Macher von knapp über dem Gefrierpunkt bis fast Raumtemperatur. Das dauert Tage bis Wochen. Zum Schluss wird gerührt, dadurch entsteht die cremige Masse.", "q": ["Emerald Sun, Glossary of solventless cannabis"]},
	{"id": "frenchy", "name": "Temple Ball nach Frenchy Cannoli", "auch": "Cannoli, Kalifornischer Temple Ball", "land": "USA", "region": "Kalifornien, Emerald Triangle", "methode": "Eiswasser", "form": "Ei", "farbe": "Schwarz", "kurz": "Mit der heißen Flasche gerollt und als Kugel gereift", "text": "Frenchy Cannoli lernte in den alten Anbauländern und brachte das Pressen nach Kalifornien. Er rollte das Harz mit einer Glasflasche voll kochendem Wasser aus. Früher formte er daraus Röllchen, daher sein Name, später vor allem Temple Balls. Er starb 2021, seine Schülerin Laura Bell führt die Arbeit weiter.", "q": ["The Weed Blog, Frenchy Cannoli", "Leafly, Temple ball hash tutorial", "High Times, Frenchy Cannoli", "Weedmaps, Laura Bell"]},
	{"id": "libanon-gelb", "name": "Gelber Libanese", "auch": "Blonder Libanese, Lebanese Blonde", "land": "Libanon", "region": "Bekaa", "methode": "Trockensieb", "form": "Platte", "farbe": "Hellblond", "kurz": "Heller Bekaa-Klassiker von früher geernteten Pflanzen", "text": "Kommt aus der Bekaa-Ebene. Die Blüten werden getrocknet, gesiebt und zu festen, eher spröden Platten gepresst, früher eingenäht in Stoffbeutel. Die gelbe Variante stammt nach den meisten Beschreibungen von jüngeren Pflanzen. Der Geruch gilt als würzig.", "q": ["Zamnesia, Haschisch-Arten der Welt", "Lowtemp, Types of hash", "Drug Library, Guide to the different types of hash"]},
	{"id": "libanon-rot", "name": "Roter Libanese", "auch": "Red Leb, Red Lebanese", "land": "Libanon", "region": "Bekaa", "methode": "Trockensieb", "form": "Platte", "farbe": "Rotbraun", "kurz": "Von reiferen Pflanzen, rotbraun und schwerer", "text": "Gleiche Gegend und gleiche Machart wie der Gelbe, aber von Pflanzen, die länger reifen durften. Daher die rotbraune Farbe. Ihm wird die ruhigere, körperlichere Wirkung nachgesagt. In den 1980ern hing im Norden der Bekaa ein großer Teil der Bevölkerung am Hasch.", "q": ["Drug Library, Guide to the different types of hash", "Zamnesia, Haschisch-Arten der Welt", "Christian Science Monitor 1985, Bekaa"]},
	{"id": "afghane", "name": "Schwarzer Afghane", "auch": "Afghan Black, Chars, Garda", "land": "Afghanistan", "region": "Balkh und andere Provinzen", "methode": "Trockensieb", "form": "Platte", "farbe": "Schwarz", "kurz": "Gesiebt, erwärmt und von Hand geknetet", "text": "Die Pflanzen hängen monatelang zum Trocknen, dann werden sie gedroschen und gesiebt. Das Pulver heißt Garda. Es wird erwärmt und mit etwas Wasser oder Tee von Hand geknetet, bis die Masse dunkel, weich und ölig ist.", "q": ["Afghanistan Analysts Network über ecoi.net", "Herb, Garda aus Afghanistan", "Zamnesia, Hasch rund um die Welt", "Drug Library, Guide to the different types of hash"]},
	{"id": "shirak", "name": "Shirak-e Mazar", "auch": "Mazar-i-Sharif", "land": "Afghanistan", "region": "Balkh", "methode": "Trockensieb", "form": "Ei", "farbe": "Dunkelbraun", "kurz": "Das berühmteste Hasch aus Nordafghanistan", "text": "Stammt aus der Provinz Balkh rund um Mazar-i-Sharif. Beschrieben wird es als dunkelbraun mit stechendem Geruch. Was im Ausland als Schwarzer Afghane bekannt wurde, kommt weitgehend aus dieser Gegend.", "q": ["Afghan Studies Center, Haschisch in Balkh"]},
	{"id": "awal", "name": "Awal Namber Garda", "auch": "Pakistani, Chitral, Tirah", "land": "Pakistan", "region": "Stammesgebiete, Tirah", "methode": "Trockensieb", "form": "Platte", "farbe": "Schwarz", "kurz": "In Tierhaut gereiftes Hasch aus dem Grenzland", "text": "Der Name bedeutet erstklassiges Pulver. Familien im Grenzgebiet reifen das Garda nach alter Technik in Ziegen- oder Schafshaut. Das Ergebnis ist schwarz und klebrig.", "q": ["Radio Free Europe, Awal Namber Garda", "Zamnesia, Hasch rund um die Welt"]},
	{"id": "charas", "name": "Charas", "auch": "Handgeriebenes, Finger", "land": "Indien", "region": "Himachal Pradesh, Kaschmir", "methode": "Handgerieben", "form": "Brocken", "farbe": "Dunkelbraun", "kurz": "Von der lebenden Pflanze gerieben", "text": "Der Unterschied zu gesiebtem Hasch ist die Pflanze: Für Charas werden lebende, blühende Pflanzen zwischen den Handflächen gerieben, bis das Harz an der Haut klebt. In Indien wird es oft zu dunklen Stangen gerollt.", "q": ["Wikipedia, Charas", "Sensi Seeds, Types of hash"]},
	{"id": "malana", "name": "Malana Cream", "auch": "Malana", "land": "Indien", "region": "Parvati-Tal, Malana", "methode": "Handgerieben", "form": "Brocken", "farbe": "Dunkelbraun", "kurz": "Langsam geriebenes Charas aus einem Bergdorf", "text": "Kommt aus dem abgelegenen Dorf Malana im Parvati-Tal. Es wird besonders langsam gerieben und braucht für dieselbe Menge mindestens doppelt so lange wie normales Charas. Kenner zählen es zu den besten der Welt. Im Tal wird inzwischen viel auf Menge statt auf Güte gearbeitet.", "q": ["Chouvy, Himalayan Highs", "Leafly, What is charas"]},
	{"id": "templeball", "name": "Nepalesischer Temple Ball", "auch": "Tempelkugel", "land": "Nepal", "region": "", "methode": "Handgerieben", "form": "Ei", "farbe": "Schwarz", "kurz": "Glänzende Kugel mit cremigem Kern", "text": "Handgeriebenes Harz, zu Kugeln gerollt und gelagert. Außen entsteht eine glänzende Schale, innen bleibt es cremig. Überliefert sind Reifezeiten von einem Jahr und mehr. Heute formen auch Macher anderer Hasch-Arten ihre Ware zu Temple Balls.", "q": ["Zamnesia, Haschisch-Arten der Welt", "Sensi Seeds, Types of hash", "Lowtemp, Types of hash"]},
	{"id": "tuerke", "name": "Türkisches Hasch", "auch": "Türke", "land": "Türkei", "region": "", "methode": "Trockensieb", "form": "Brocken", "farbe": "Goldbraun", "kurz": "Gesiebt und gepresst, oft pulvrig", "text": "Trocken gesiebt und gepresst. Beschrieben wird es als heller, oft pulvrig und eher mild. Verlässliche Quellen sind dünn, hier fehlt noch Wissen.", "q": ["Zamnesia, Haschisch-Arten der Welt"]},
	{"id": "drysift", "name": "Dry Sift", "auch": "Trockensieb, Kief", "land": "Weltweit", "region": "", "methode": "Trockensieb", "form": "Loses Sift", "farbe": "Hellblond", "kurz": "Harzköpfe, durch feine Siebe getrennt", "text": "Getrocknete Blüten werden über Siebe mit feiner Maschenweite bewegt. Die erste, sanfte Siebung ist am saubersten, spätere enthalten mehr Pflanzenreste. Je nach Güte reicht das Ergebnis von Backware bis zu Hasch, das vollständig schmilzt.", "q": ["Zamnesia, Haschisch-Arten der Welt", "Weedmaps, Dry sift"]},
	{"id": "static", "name": "Static", "auch": "Static Sift, Static Dry Sift, Static Tech", "land": "Weltweit", "region": "", "methode": "Static Sift", "form": "Loses Sift", "farbe": "Hellblond", "kurz": "Trockensieb, mit statischer Aufladung gereinigt", "text": "Eine Weiterentwicklung des Trockensiebs. Harzköpfe und Pflanzenreste laden sich verschieden auf, dadurch lassen sie sich trennen. Am besten gelingt das kalt und trocken, weil die Trichome dann spröde bleiben.", "q": ["Norddampf, Static Hash", "Trimleaf, Dry sift und Bubble Hash"]},
	{"id": "bubble", "name": "Bubble Hash", "auch": "Ice-O-Lator, Eiswasser-Hasch, Ice", "land": "Weltweit", "region": "", "methode": "Eiswasser", "form": "Brocken", "farbe": "Goldbraun", "kurz": "Mit Eiswasser gelöst, in Beuteln nach Größe getrennt", "text": "Kaltes Wasser und Bewegung lösen die Harzköpfe. Gestapelte Beutel trennen sie nach Mikron: Grobe Maschen halten Pflanzenreste zurück, feine sammeln die Köpfe. Oft wird frisch gefrorenes Material genommen. Typisch ist, dass es beim Erhitzen Blasen wirft.", "q": ["Norddampf, Bubble Hash und Ice-O-Lator", "Trimleaf, Dry sift und Bubble Hash"]},
	{"id": "fullspectrum", "name": "Full Spectrum Bubble Hash", "auch": "Full Spec", "land": "Weltweit", "region": "", "methode": "Eiswasser", "form": "Loses Sift", "farbe": "Goldbraun", "kurz": "Mehrere Mikron-Stufen zusammen", "text": "Statt einer einzelnen Beutelgröße werden fast alle Stufen vereint. Nur die gröbste und die feinste bleiben draußen, weil dort die meisten Pflanzenreste landen. Dem Mix wird ein vielschichtigerer Geschmack nachgesagt.", "q": ["Lowtemp, Types of hash"]},
	{"id": "mousse", "name": "La Mousse", "auch": "Mousse", "land": "Marokko", "region": "Rif", "methode": "Trockensieb", "form": "Platte", "farbe": "Hellblond", "kurz": "Weich, luftig, kaum gepresst", "text": "Der Name ist Französisch für Schaum. Gemeint ist eine lockere, fluffige Konsistenz, die sich leicht zerbröseln lässt, statt einer hart gepressten Platte. Händler verkaufen Mousse als edel. Eine kritische Quelle sagt dagegen, dass dafür oft Stängel und Siebreste verarbeitet werden, die früher im Müll landeten. Im Forum steht Mousse in der Rangfolge weit unten. Hier lohnt es sich, genau hinzuschauen.", "q": ["Curelab, Was die Begriffe wirklich bedeuten", "Erfahrungsbericht im Forum grower.ch, wegen Preisangaben nicht verlinkt", "Beschreibungen von Händlern, absichtlich nicht verlinkt"]},
	{"id": "workerdry", "name": "Worker Drysift", "auch": "Worker Dry", "land": "Marokko", "region": "Rif", "methode": "Trockensieb", "form": "Platte", "farbe": "Goldbraun", "kurz": "Die Alltagsgüte aus späteren Siebungen", "text": "Worker ist eine Güte, keine Sorte. Beschrieben wird Material aus weiteren Siebdurchgängen mit mehr Pflanzenanteil, dunkler und erdiger als Premium. In der Rangfolge im Forum liegt Worker Dry über Semi Dry und unter normalem Dry. Eine feste Regel gibt es nicht.", "q": ["Beschreibungen von Händlern, absichtlich nicht verlinkt", "Erfahrungsbericht im Forum grower.ch, wegen Preisangaben nicht verlinkt"]},
	{"id": "premiumdry", "name": "Premium Drysift", "auch": "Premium Dry, Farm Dry", "land": "Marokko", "region": "Rif", "methode": "Trockensieb", "form": "Platte", "farbe": "Hellblond", "kurz": "Sauberes Trockensieb aus den ersten Durchgängen", "text": "Das Gegenstück zu Worker: frühe Siebungen durch feine Maschen, meist zwischen 70 und 160 Mikron, mit wenig Pflanzenresten. Auch Premium ist ein Verkaufswort ohne feste Regel. Aussagekräftiger sind Mikron, Farm und wie sauber es schmilzt.", "q": ["Beschreibungen von Händlern, absichtlich nicht verlinkt", "Zamnesia, Haschisch-Arten der Welt"]},
	{"id": "workerfrozen", "name": "Worker Frozen", "auch": "", "land": "Marokko", "region": "Rif", "methode": "Frozen Sift", "form": "Platte", "farbe": "Goldbraun", "kurz": "Frozen in der einfacheren Güte", "text": "Frozen Sift heißt: Die Pflanze wird direkt nach der Ernte eingefroren und dann trocken und kalt gesiebt. Worker meint vermutlich dieselbe Abstufung wie beim Drysift, also spätere Siebungen mit mehr Pflanzenanteil. Eine eigene Quelle dafür fehlt noch. Vorsicht beim Wort Frozen: Laut einer Quelle wird oft normales Trockensieb so verkauft.", "q": ["Pevgrow, Alles über Frozen Hash", "Newsweed, Types de haschisch", "Curelab, Was die Begriffe wirklich bedeuten"]},
	{"id": "premiumfrozen", "name": "Premium Frozen", "auch": "Frozen Sift, Frozen", "land": "Marokko", "region": "Rif", "methode": "Frozen Sift", "form": "Platte", "farbe": "Hellblond", "kurz": "Kalt gesiebt aus frisch gefrorenen Pflanzen", "text": "Frisch gefrorene Pflanzen werden trocken und kalt gesiebt, ohne Wasser. Kälte macht die Harzköpfe spröde, sie brechen sauberer ab, und mehr vom frischen Aroma bleibt. Premium steht für die sauberen ersten Durchgänge. Ob wirklich gefroren gearbeitet wurde, sieht man dem Stück nicht an.", "q": ["Pevgrow, Alles über Frozen Hash", "Newsweed, Types de haschisch", "Curelab, Was die Begriffe wirklich bedeuten"]},
	{"id": "doublestatic", "name": "Double Static", "auch": "2x Static", "land": "Weltweit", "region": "", "methode": "Static Sift", "form": "Loses Sift", "farbe": "Hellblond", "kurz": "Zweimal statisch gereinigt", "text": "Dasselbe Material läuft zweimal durch die statische Reinigung. Dadurch bleiben noch weniger Pflanzenreste übrig, und die Farbe wird heller. Der Begriff ist nicht genormt.", "q": ["Lowtemp, What is static hash", "Newsweed, Types de haschisch"]},
	{"id": "wpff", "name": "WPFF", "auch": "Whole Plant Fresh Frozen", "land": "Weltweit", "region": "", "methode": "Eiswasser", "form": "Brocken", "farbe": "Hellblond", "kurz": "Whole Plant Fresh Frozen: ganze Pflanze, frisch gefroren", "text": "Die ganze Pflanze wird direkt nach der Ernte eingefroren statt getrocknet, damit flüchtige Terpene erhalten bleiben. WPFF beschreibt also das Ausgangsmaterial, nicht das fertige Hasch und auch keine Güte. Daraus wird meistens Eiswasser-Hasch.", "q": ["Third Shift Resin, WPFF", "Curelab, Was die Begriffe wirklich bedeuten", "Pevgrow, Alles über Frozen Hash"]},
	{"id": "wpss", "name": "WPSS", "auch": "Whole Plant Static Sift", "land": "Weltweit", "region": "", "methode": "Static Sift", "form": "Loses Sift", "farbe": "Hellblond", "kurz": "Whole Plant Static Sift: ganze Pflanze, statisch gereinigt", "text": "Steht sehr wahrscheinlich für Whole Plant Static Sift. Zwei Hash-Marken benutzen genau diesen Ausdruck, eine unabhängige Erklärung der Abkürzung wurde nicht gefunden. Gemeint ist Static, für das die ganze Pflanze verwendet wurde und nicht nur Reste.", "q": ["Selbstbeschreibung zweier Hash-Marken, absichtlich nicht verlinkt"]}]

static func bild(id: String) -> AtlasTexture:
	var i := BOGEN.find(id)
	if i < 0: return null
	var t := AtlasTexture.new()
	t.atlas = load("res://addons/grow_programm/harz/stuecke.png")
	t.region = Rect2((i % 8) * 160, (i / 8) * 120, 160, 120)
	return t
static func bild_von(form: String, farbe: String) -> AtlasTexture: return bild("f%d_%d" % [maxi(0, FORMEN.find(form)), maxi(0, FARBEN.find(farbe))])
static func art(id: String) -> Dictionary:
	for a in ARTEN: if a.id == id: return a
	return {}

static func suche(t: String) -> Array:
	t = t.strip_edges().to_lower()
	if t == "": return ARTEN.duplicate()
	var l := []
	for a in ARTEN:
		var n := 0
		if String(a.name).to_lower().contains(t): n = 3
		elif String(a.auch).to_lower().contains(t): n = 2
		elif (a.land + " " + a.region + " " + a.methode + " " + a.kurz + " " + a.text).to_lower().contains(t): n = 1
		if n > 0: l.append([n, a])
	l.sort_custom(func(x, y): return x[0] > y[0])
	return l.map(func(x): return x[1])


# --- Die eigene Sammlung -------------------------------------------------------------------
var stuecke := []

func neues(d: Dictionary) -> Dictionary:
	var hoch := 0
	for s in stuecke: hoch = maxi(hoch, int(s.id))
	var s := sauber(d)
	s.id = hoch + 1
	stuecke.append(s)
	return s

func finde(id: int) -> Dictionary:
	for s in stuecke: if int(s.id) == id: return s
	return {}

static func _tag(x) -> int:
	if x is float or x is int: return int(x)
	var t := str(x).split("-")
	return GrowTagebuch.tag_von(int(t[0]), int(t[1]), int(t[2])) if t.size() == 3 and int(t[0]) > 1900 else -1

# Nimmt eigene Stücke und auch die aus einer Sicherung der Web-App.
static func sauber(d: Dictionary) -> Dictionary:
	var h = d.get("her", {})
	if not h is Dictionary: h = {}
	var her := {}
	if not h.is_empty(): her = {"sorte": str(h.get("sorte", "")).left(60), "pflanze": str(h.get("pflanze", "")).left(60), "methode": str(h.get("methode", "")).left(30), "ein": _zahl(h.get("ein")), "raus": _zahl(h.get("raus"))}
	var land := str(d.get("land", "")).left(40)
	return {"id": 0, "name": str(d.get("name", "")).left(60) if str(d.get("name", "")) != "" else "Ohne Namen", "art": str(d.get("art", "")).left(60), "land": land if land != "" else "Unbekannt",
		"form": d.form if d.get("form", "") in FORMEN else "Platte", "farbe": d.farbe if d.get("farbe", "") in FARBEN else "Goldbraun", "macher": str(d.get("macher", "")).left(60),
		"erhalten": _tag(d.get("erhalten", -1)), "weg": _tag(d.get("weg", -1)) if str(d.get("weg", "")) != "" else -1, "sterne": clampi(int(_zahl(d.get("sterne", d.get("rating", 4)))), 1, 6), "notiz": str(d.get("notiz", "")).left(2000), "echt": str(d.get("echt", "")) if d.get("echt", "") in ["echt", "fake"] else "", "her": her}
static func _zahl(x) -> float: return float(x) if x is float or x is int else (str(x).replace(",", ".").to_float() if x != null else 0.0)

func inventar(s: Dictionary) -> String:
	var n := 0
	for x in stuecke:
		if x.land == s.land: n += 1
		if int(x.id) == int(s.id): break
	return "%s-%03d" % [CODE.get(s.land, "XX"), n]

# Wie viel Harz aus der Pflanze kam, in Prozent.
static func ausbeute(s: Dictionary) -> float: return float(s.her.raus) / float(s.her.ein) * 100.0 if s.her.get("ein", 0.0) > 0.0 and s.her.get("raus", 0.0) > 0.0 else 0.0

# Eine Sicherung aus der Web-App. Gibt zurück, wie viele Stücke neu dazukamen, -1 bei falscher Datei.
func hole_sicherung(t: String) -> int:
	var j = JSON.parse_string(t)
	if not j is Dictionary or j.get("app", "") != "harzbuch" or not j.get("eintraege") is Array: return -1
	var n := 0
	for e in j.eintraege:
		if not e is Dictionary: continue
		var s := sauber(e)
		if stuecke.any(func(x): return x.name == s.name and x.erhalten == s.erhalten and x.land == s.land): continue
		neues(s)
		n += 1
	return n

func speichern() -> Array: return stuecke.duplicate(true)
func laden(l) -> void:
	stuecke = []
	if l is Array: for d in l: if d is Dictionary: neues(d)
