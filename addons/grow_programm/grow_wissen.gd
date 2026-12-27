class_name GrowWissen

# Das Nachschlagewerk. Läuft ohne Internet und ohne KI.
#
# Jeder Eintrag sagt, wie sicher er ist:
#   gemessen  steht in einer Studie
#   fachwissen allgemeines Pflanzenwissen oder Lehrbuch
#   praxis    Erfahrung von Leuten, die es machen, kaum geprüft
#   offen     niemand weiß es genau, oder Studien widersprechen sich
# Schädlinge, Nährstoffe, Krankheiten und Terpene kommen direkt aus den Tabellen der Simulation.

const SICHER := {"gemessen": "In Studien gemessen", "fachwissen": "Gesichertes Fachwissen", "praxis": "Erfahrung, kaum geprüft", "offen": "Nicht geklärt"}
const GRUPPEN := ["Licht", "Klima", "Wasser und Nahrung", "Wachstum", "Blüte und Ernte", "Terpene", "Nährstoffe", "Schädlinge", "Nützlinge", "Krankheiten", "Zucht", "Trocknen und Lagern", "Recht", "Irrtümer"]

const TEXTE := [
	# --- Licht
	["Licht", "PPFD: wie viel Licht ankommt", "fachwissen", "PPFD zählt, wie viele nutzbare Lichtteilchen je Sekunde auf einen Quadratmeter fallen, in µmol. Lumen und Watt sagen das nicht: Lumen misst, was das menschliche Auge hell findet, Watt nur den Stromverbrauch. Gemessen wird an den Triebspitzen, nicht an der Lampe.", ""],
	["Licht", "DLI: Licht am ganzen Tag", "fachwissen", "DLI ist PPFD mal Zeit: alles Licht eines Tages in mol je Quadratmeter. 600 µmol bringen in 18 Stunden 39 mol, in 12 Stunden nur 26. Deshalb braucht die Blüte stärkeres Licht als das Wachstum, um auf dieselbe Menge zu kommen.", ""],
	["Licht", "Mehr Licht, mehr Ertrag", "gemessen", "In einem Versuch mit einer Sorte stieg der Ertrag gerade von 116 auf 519 g/m², als das Licht von 120 auf 1800 µmol stieg. Ein Ende war nicht erreicht. Ein einzelnes Blatt ist viel früher satt, aber unten hängen immer noch Blätter im Schatten. Mehr Licht braucht auch mehr Wasser, Nahrung und Kühlung.", "Rodriguez-Morrison u.a. 2021"],
	["Licht", "Mehr Licht, mehr Blüte am Gewicht", "gemessen", "Derselbe Versuch: Bei wenig Licht waren 56 % der Pflanze über der Erde Blüte, bei viel Licht 73 %. Die Blüten wurden auch dichter. Der THC-Gehalt änderte sich nicht.", "Rodriguez-Morrison u.a. 2021"],
	["Licht", "Bringt UV mehr THC?", "gemessen", "Nein, jedenfalls nicht messbar. Mehrere neuere Versuche fanden keinen gesicherten Zuwachs, bei hoher Dosis sank der Ertrag. Die oft genannte alte Studie von 1987 hat das nie sauber belegt.", "Rodriguez-Morrison u.a. 2022; Westmoreland u.a. 2023"],
	["Licht", "Blaues Licht", "gemessen", "Viel Blau hält Pflanzen kurz, kostet aber Ertrag und bringt nicht mehr Cannabinoide.", "Westmoreland u.a. 2021"],
	["Licht", "Lampe: Abstand und Fläche", "fachwissen", "Eine kleine helle Lampe macht in der Mitte einen Fleck und lässt die Ecken dunkel. Eine Lampe, die so breit ist wie das Zelt, darf viel näher hängen und verteilt gleichmäßiger. Helle Zeltwände werfen einen großen Teil des Lichts zurück.", ""],
	["Licht", "Licht in der Nacht", "fachwissen", "Cannabis misst die ununterbrochene Nacht. Schon schwaches Licht in der Dunkelzeit kann die Blüte stören und Zwitter auslösen. Prüfen: ins dunkle Zelt setzen und fünf Minuten warten.", ""],
	# --- Aus Fragen von Growern (GrowDiaries, Hanf Magazin, Growforen), Dezember 2026
	["Blüte und Ernte", "Erst strecken, dann verdichten", "gemessen", "Nach dem Umstellen auf 12 Stunden Licht passieren zwei Dinge nacheinander. Etwa vom fünften bis zum zehnten Tag strecken sich die Stängel schnell. Danach bleiben die neuen Stücke kurz, die Knoten rücken zusammen, und daraus wird die dichte Blüte. Dabei sinken Gibberellin und Auxin in der Spitze. Mit aufgesprühtem Gibberellin blieb die Blüte lang und locker.", "Alter u.a. 2024"],
	["Blüte und Ernte", "Wann blüht eine Autoflower?", "praxis", "Meist zwischen Tag 21 und 45 nach dem Keimen. Manche fangen erst in Woche 6 an. Ist nach sieben Wochen noch nichts zu sehen, war es vielleicht doch eine normale Sorte: Dann hilft es, auf 12 Stunden Licht umzustellen.", ""],
	["Blüte und Ernte", "Warum dauert es länger als auf der Packung?", "praxis", "Züchter rechnen oft ab den ersten Fäden und mit besten Bedingungen. Viele Grower berichten von zwei bis sechs Wochen mehr, vor allem bei Autoflowern und Haze-Sorten. Eine Angabe wie 65 Tage meint außerdem oft nur die Blüte und nicht die Zeit ab dem Samen. Verlass dich auf die Harzköpfe, nicht auf den Kalender.", "Nutzerberichte auf GrowDiaries"],
	["Blüte und Ernte", "Braune Fäden reichen nicht", "praxis", "Blütenfäden werden auch durch Berührung, Hitze und Bestäubung braun. Sie zeigen nur grob, wie weit die Pflanze ist. Sind drei Viertel braun und eingerollt, lohnt sich der Blick durch die Lupe.", ""],
	["Blüte und Ernte", "Keine bernsteinfarbenen Köpfe", "praxis", "Manche Pflanzen werden kaum bernsteinfarben, egal wie lange man wartet. Sind fast alle Köpfe milchig und die Kelche dick, ist sie reif. Schau auf die Blüten: Auf den kleinen Blättern färben sich die Köpfe früher.", ""],
	["Blüte und Ernte", "Fuchsschwänze", "fachwissen", "Wachsen aus einer fast fertigen Blüte lange, dünne Türme, ist es oft zu heiß oder zu hell an der Spitze. Bei einigen Sorten, vor allem mit viel Haze, ist es einfach Veranlagung.", ""],
	["Blüte und Ernte", "Normales Vergilben oder Mangel?", "fachwissen", "Normal: Es ist in den letzten zwei bis drei Wochen, fängt unten an und geht langsam. Mangel: Es passiert mitten im Wachstum oder früh in der Blüte, geht schnell nach oben, oder es kommen Flecken und braune Ränder dazu.", ""],
	["Blüte und Ernte", "Woran sieht man das Geschlecht?", "fachwissen", "An den Trieben, wo der Blattstiel ansitzt, meist ab Woche vier bis sechs. Zwei weiße Fäden heißen weiblich, kleine runde Säckchen am Stiel heißen männlich. Feminisierte Samen werden fast immer weiblich.", ""],
	["Licht", "Wie viel Licht am Tag in der Blüte?", "gemessen", "Einen besten Wert gibt es nicht: Im Versuch stieg der Ertrag gerade weiter bis 78 mol am Tag. Zu Hause sind 30 bis 45 mol üblich, das sind bei 12 Stunden etwa 700 bis 1000 µmol. Darüber werden Strom, Wärme und Wasser zum Problem.", "Rodriguez-Morrison u.a. 2021"],
	["Wasser und Nahrung", "Wie viel Wasser auf einmal?", "praxis", "Etwa 10 bis 20 % vom Topf: bei 11 Litern also 1 bis 2 Liter, langsam, bis unten etwas herausläuft. Ein Keimling im großen Topf bekommt nur ein kleines Glas rund um den Stiel.", "Hanf Magazin"],
	["Wasser und Nahrung", "Zu viel oder zu wenig? Beides hängt", "praxis", "Zu viel: Blätter prall und nach unten gebogen, Topf schwer, nach dem Gießen wird es nicht besser. Zu wenig: Blätter schlaff und dünn, Topf leicht, nach ein paar Stunden steht sie wieder. Der Topf entscheidet.", "Hanf Magazin"],
	["Wasser und Nahrung", "Topf wiegen", "praxis", "Einmal wiegen, wenn er richtig leicht ist, und einmal eine Viertelstunde nach gründlichem Gießen. Danach sagt eine Kofferwaage genauer als jeder Finger, wann Wasser fällig ist. Das Tagebuch rechnet das für dich aus.", ""],
	["Wasser und Nahrung", "pH im Ablauf sinkt immer weiter", "praxis", "Was unten herausläuft, zeigt grob, was sich im Topf angesammelt hat. Fällt der pH und steigt der EC, liegt meist zu viel Salz in der Erde. Dann einmal kräftig spülen und schwächer düngen. In Erde ist der Ablaufwert ungenau: Entscheidend ist, ob die Pflanze Zeichen zeigt.", ""],
	["Wasser und Nahrung", "CalMag", "praxis", "Nötig bei Osmosewasser, sehr weichem Wasser und in Kokos. Mit hartem Leitungswasser in Erde fast nie. Rostpunkte kommen oft von stehender, feuchter Luft oder falschem pH, dann hilft mehr CalMag nicht.", ""],
	["Wachstum", "Gelbliche Keimblätter", "fachwissen", "Frisch geschlüpfte Keimblätter sind oft noch blass und werden im Licht in ein bis zwei Tagen grün. Später, nach zwei bis drei Wochen, werden sie wieder gelb und fallen ab. Beides ist normal.", ""],
	["Wachstum", "Keimling lang und dünn", "fachwissen", "Er sucht Licht. Lampe näher oder stärker, und den Stiel bis kurz unter die Keimblätter mit lockerer Erde stützen. Ein sanfter Ventilator macht ihn kräftiger.", ""],
	["Wachstum", "Soll ich toppen, entlauben oder biegen?", "praxis", "Kurz gesagt: Gesunde normale Sorten ab vier bis sechs Blattpaaren kann man toppen. Autoflower lieber nur biegen. Entlauben nur bei dichtem Laub und feuchter Luft. Unter Hilfe fragt das Programm dich nach deiner Pflanze und sagt dir, was passt.", ""],
	# --- Klima
	["Klima", "Temperatur", "gemessen", "Die Fotosynthese läuft bei etwa 25 bis 30 Grad am besten, wenn viel Licht da ist. Über 30 Grad schafft sie weniger, und leichte Terpene verfliegen. In der Blüte sind viele mit 22 bis 26 Grad gut unterwegs.", "Chandra u.a. 2011"],
	["Klima", "VPD: wie durstig die Luft ist", "fachwissen", "VPD verbindet Temperatur und Luftfeuchte zu einer Zahl. Hoher VPD: Die Luft saugt, die Pflanze trinkt viel oder macht die Poren zu. Niedriger VPD: Sie verdunstet kaum, und Kalzium kommt nicht oben an. Übliche Ziele: Stecklinge 0,4 bis 0,8, Wachstum 0,8 bis 1,2, Blüte 1,0 bis 1,5 kPa.", ""],
	["Klima", "CO2", "gemessen", "Mehr CO2 steigert die Fotosynthese, bei 750 ppm um rund die Hälfte. Das lohnt nur mit viel Licht und dichtem Raum. Achtung: CO2 aus Flaschen kann in Kellern und kleinen Räumen lebensgefährlich werden. Ohne Warngerät nicht machen.", "Chandra u.a. 2013"],
	["Klima", "Luft bewegen", "fachwissen", "Bewegte Luft nimmt die feuchte Schicht vom Blatt, kühlt und hält Mehltau und Knospenfäule fern. Der Ventilator soll die Blätter zittern lassen, nicht flattern. Dauerwind auf eine Stelle trocknet sie aus.", ""],
	["Klima", "Geruch und Abluft", "praxis", "Aktivkohlefilter an der Abluft, und immer etwas mehr Luft raus als rein, dann zieht das Zelt sich leicht zusammen und Geruch bleibt drin. Über etwa 70 % Luftfeuchte arbeitet Aktivkohle schlechter.", ""],
	["Klima", "Strom und Wasser", "fachwissen", "Steckdosen nie auf den Boden, Kabel mit Tropfschleife, FI-Schalter davor. Keine Mehrfachsteckdosen hintereinander. Lampen und Netzteile nicht abdecken. Das ist die häufigste echte Gefahr in einem Zelt.", ""],
	# --- Wasser und Nahrung
	["Wasser und Nahrung", "Richtig gießen", "praxis", "Topf anheben: leicht heißt gießen, schwer heißt warten. Dann langsam gießen, bis unten etwas herausläuft. Nicht jeden Tag ein Schluck, denn dann ist es oben nass und unten trocken. Nicht im Untersetzer stehen lassen.", ""],
	["Wasser und Nahrung", "Überwässern", "fachwissen", "Zu viel ist nicht eine große Kanne, sondern tagelang nasse Erde ohne Pause. Wurzeln brauchen Sauerstoff. Zeichen: Sie hängt, obwohl der Topf schwer ist.", ""],
	["Wasser und Nahrung", "pH-Wert", "fachwissen", "Der pH entscheidet, welche Nährstoffe in die Wurzel kommen. Erde etwa 6,0 bis 7,0, Kokos und Hydro etwa 5,5 bis 6,3. Bei zu hohem pH fehlt zuerst Eisen, obwohl genug da ist.", ""],
	["Wasser und Nahrung", "EC: wie stark die Lösung ist", "fachwissen", "EC misst, wie viel Salz im Wasser ist, in mS/cm. Er sagt nicht, welche Nährstoffe das sind. Leitungswasser bringt oft schon 0,3 bis 0,8 mit.", ""],
	["Wasser und Nahrung", "Mehr Dünger, mehr Ertrag?", "gemessen", "In Hydro brachte EC 4 nicht mehr als EC 2, schadete aber auch nicht. Bei EC 12 blieb nur etwa ein Drittel. In Erde sind die Grenzen vermutlich enger, gemessen ist das kaum.", "Hershkowitz u.a. 2025"],
	["Wasser und Nahrung", "Viel Phosphor für dicke Blüten?", "gemessen", "Ein verbreiteter Irrtum. Mehr als etwa 25 bis 30 mg Phosphor je Liter an der Wurzel brachte nichts mehr, außer Phosphor im Abwasser.", "Westmoreland, Bugbee 2022"],
	["Wasser und Nahrung", "Spülen vor der Ernte", "offen", "Viele gießen die letzten ein bis zwei Wochen nur Wasser, damit es besser schmeckt. Blindversuche haben bisher keinen klaren Vorteil gezeigt. Es schadet meist wenig, kostet aber etwas Ertrag, wenn man zu früh anfängt.", ""],
	["Wasser und Nahrung", "Lebende Erde", "praxis", "Kompost, Wurmhumus und Mulch füttern Pilze und Bakterien, die wiederum die Pflanze füttern. Braucht große Töpfe und immer etwas Feuchte. Verzeiht pH-Fehler. Ob es besser schmeckt, ist nicht gemessen.", ""],
	["Wasser und Nahrung", "Kokos", "fachwissen", "Kokos hat fast keine eigene Nahrung und hält Kalzium fest. Deshalb bei jedem Gießen düngen, etwas ablaufen lassen und Kalzium zugeben. Dafür kommt viel Luft an die Wurzeln, und Überwässern ist schwer.", ""],
	# --- Wachstum
	["Wachstum", "Vom Samen zum Keimling", "fachwissen", "Ein Samen braucht Wasser, Luft und 20 bis 25 Grad. Nach zwei bis sieben Tagen zeigt sich die Wurzel. In den ersten zehn Tagen lebt der Keimling fast nur vom Vorrat im Korn: kaum gießen, nicht düngen.", ""],
	["Wachstum", "Toppen", "praxis", "Die Spitze abschneiden, dann übernehmen zwei Seitentriebe. Die Pflanze wird breiter und flacher. In einem Versuch mit 36 Pflanzen einer CBD-Sorte brachten getoppte 18,5 g Blüte, unbeschnittene 16,3 g. Beim CBD insgesamt war der Unterschied nicht sicher (Crispim Massuela u.a. 2022).", ""],
	["Wachstum", "LST: Herunterbinden", "praxis", "Junge Triebe flach anbinden, statt sie abzuschneiden. Die Spitze spürt die Schwerkraft und steht nach ein bis zwei Tagen wieder auf. Weil sie nicht mehr über den anderen steht, treiben die Knospen auf dem liegenden Stück aus. So werden aus einer Spitze viele auf einer Höhe. Nach gut zwei Wochen ist ein Stück verholzt und behält die Form, deshalb früh anfangen und alle paar Tage nachbinden. Einen sauberen Versuch zum Ertrag haben wir nicht gefunden.", ""],
	["Wachstum", "Scrog: das Netz", "praxis", "Ein waagerechtes Netz, meist 20 bis 40 cm über der Erde. Was hindurchwächst, wird wieder darunter gezogen und eine Masche weiter geführt. Eine Pflanze füllt so eine ganze Fläche. Faustregel: Bei etwa 70 % vollem Netz auf Blüte umstellen, noch gut eine Woche weiter flechten, dann nach oben wachsen lassen. Unter dem Netz ist es dunkel, dort lohnt sich nichts mehr. Ob es mehr Ertrag bringt als frei wachsen, ist nicht sauber gemessen. Sicher ist: Die Pflanze bleibt niedrig.", ""],
	["Wachstum", "Warum gleicht keine Pflanze der anderen?", "fachwissen", "Jeder Samen mischt das Erbgut seiner Eltern neu. Dadurch hat jede Pflanze etwas mehr oder weniger von jedem Enzym und Hormon: Auxin hält die Seitentriebe klein, Cytokinin treibt sie aus, Gibberellin streckt die Stängel. Dazu kommt Zufall beim Wachsen, deshalb sehen auch Stecklinge derselben Mutter nicht völlig gleich aus. Im Zelt zeigt die Seite Duft, Erbgut, was eine Pflanze von ihren Geschwistern unterscheidet.", ""],
	["Wachstum", "Hormone aufsprühen?", "gemessen", "In einem Versuch mit drei Hanf- und Cannabissorten machte ein künstliches Auxin die Seitentriebe um 58 % kürzer und die Pflanzen um 28 % niedriger. Bei zwei der drei Sorten brach dabei der Ertrag ein. Gebraucht wird so etwas zu Hause nicht.", "Burgel u.a. 2020"],
	["Wachstum", "Wie viele Pflanzen ins Zelt?", "praxis", "Bei gleichem Licht zählt am Ende die Fläche, nicht die Zahl der Töpfe. Wenige große Pflanzen brauchen länger, bis das Zelt voll ist, viele kleine machen mehr Arbeit und sind schneller zu dicht. Üblich sind eine bis vier auf einem Quadratmeter. In den Ecken ist es dunkler als in der Mitte: Tausch die Plätze ab und zu. In Deutschland sind je Erwachsenem höchstens drei Pflanzen erlaubt.", ""],
	["Wachstum", "Wann wird das Zelt zu niedrig?", "praxis", "Zieh von der Zelthöhe ab, was nicht der Pflanze gehört: den Topf, etwa 25 cm für Lampe und Seile und 20 bis 35 cm Abstand zur Lampe. In einem Zelt mit 180 cm bleibt gut ein Meter. Nach dem Umstellen auf 12 Stunden wächst sie oft noch auf das Doppelte bis Dreifache. Wer zu spät dran ist, bindet herunter, knickt die höchsten Triebe oder spannt ein Netz.", ""],
	["Wachstum", "Warum sich ein Trieb wieder aufrichtet", "fachwissen", "In der Rinde liegen schwere Stärkekörner. Kippt der Trieb, sinken sie zur neuen Unterseite. Dort sammelt sich Auxin, die Unterseite wächst schneller, der Trieb biegt sich nach oben. Gleichzeitig spürt er, wie krumm er schon ist, und streckt sich wieder gerade. Beides zusammen ergibt den typischen Bogen mit gerader Spitze (Bastien u.a. 2013).", ""],
	["Wachstum", "Woraus eine Pflanze gemacht ist", "fachwissen", "Fast alles ist Luft und Wasser. Aus 6 CO2 und 6 Wasser macht das Licht einen Zucker und 6 Sauerstoff. Aus dem Zucker baut sie Zellulose, Holzstoff, Fett, Harz und, mit Nitrat aus der Erde, Eiweiß. Nährstoffe machen nur rund ein Zehntel der Trockenmasse aus. Im Zelt zeigt die Seite Chemie jede Reaktion mit ihren Atomen.", ""],
	["Blüte und Ernte", "Vom Zucker zum THC", "fachwissen", "Die Harzdrüse baut aus Zucker zwei Hälften, Olivetolsäure und GPP. Zusammen ergeben sie CBGA. Ein Enzym macht daraus THCA, ein anderes CBDA. Beide haben dieselben 56 Atome. Erst Wärme spaltet ein CO2 ab, dann wird aus THCA THC und das Harz wird 12 % leichter. An Licht und Luft verliert THC mit der Zeit vier Wasserstoffe und wird zu CBN.", ""],
	["Wachstum", "Entlauben", "offen", "Blätter sind die Kraftwerke. Blätter im tiefen Schatten bringen wenig, und dichtes Laub hält Feuchte. Ein paar davon wegzunehmen hilft gegen Schimmel. Ob starkes Entlauben mehr Ertrag bringt, ist umstritten.", ""],
	["Wachstum", "Topfgröße", "praxis", "Der Topf begrenzt, wie groß sie wird. 7 bis 11 Liter reichen drinnen für drei Monate. Im zu kleinen Topf drehen die Wurzeln im Kreis und man muss ständig gießen.", ""],
	["Wachstum", "Stecklinge", "fachwissen", "Ein Steckling ist genetisch dieselbe Pflanze. Er übernimmt auch alles Schlechte: Viroide, Gallmilben, Pilze. Schere vorher reinigen und neue Pflanzen zwei Wochen getrennt halten.", ""],
	["Wachstum", "Warum sie nach dem Umstellen schießt", "fachwissen", "In den ersten zwei bis drei Wochen der Blüte streckt sie sich, oft auf das Anderthalb- bis Dreifache. Wer das vergisst, hat die Spitzen in der Lampe.", ""],
	# --- Blüte und Ernte
	["Blüte und Ernte", "Was die Blüte auslöst", "fachwissen", "Die meisten Sorten blühen, wenn die Nacht lang genug ist, drinnen üblich 12 Stunden. Autoflower blühen nach ihrem Alter. Dahinter steckt ein einzelnes rezessives Gen.", "Toth u.a. 2022"],
	["Blüte und Ernte", "Harzköpfe lesen", "gemessen", "Die Köpfe werden erst klar, dann milchig, dann bernsteinfarben. Die Reihenfolge ist gut belegt. Der genaue Tag ist je Sorte anders, und Hitze oder Trockenheit können Köpfe früher braun werden lassen.", "Punja u.a. 2023; Sutton u.a. 2023"],
	["Blüte und Ernte", "Wann ernten?", "offen", "Einen perfekten Tag gibt es nicht. Meist erntet man, wenn die meisten Köpfe milchig und einige bernsteinfarben sind. Wartet man lange, wird THC weniger und das Schimmelrisiko größer.", ""],
	["Blüte und Ernte", "Blatt und Blüte", "gemessen", "Der Ernteanteil sagt, wie viel vom Gewicht über der Erde Blüte ist. Gute Pflanzen liegen drinnen bei 55 bis 75 %. Mehr Licht hebt ihn. Viel Blatt und Stiel heißt meistens: zu dunkel, zu warm oder zu lange gewachsen.", "Rodriguez-Morrison u.a. 2021"],
	["Blüte und Ernte", "Oben stärker als unten", "gemessen", "Blüten oben im Licht hatten in einer Untersuchung etwa doppelt so viel THC wie Blüten unten an derselben Pflanze.", "Richins u.a. 2018"],
	["Blüte und Ernte", "Zwitter", "fachwissen", "Unter Stress oder aus Veranlagung bildet eine weibliche Pflanze männliche Teile und bestäubt sich selbst. Danach steckt sie Kraft in Samen, und Harz und Terpene werden weniger.", ""],
	# --- Terpene
	["Terpene", "Was Terpene sind", "fachwissen", "Terpene sind die Duftstoffe. Sie sitzen mit den Cannabinoiden in den Harzköpfen. Monoterpene sind klein und verfliegen leicht, Sesquiterpene sind schwerer und bleiben. In der Blüte sind es zusammen meist 0,6 bis 3,3 % des Gewichts.", "Richins u.a. 2018; Smith u.a. 2022"],
	["Terpene", "Drei Duftgruppen", "gemessen", "In Tausenden Proben aus den USA fielen THC-reiche Sorten in drei Gruppen: Caryophyllen mit Limonen, Myrcen mit Pinen, und Terpinolen mit Myrcen. Zwei Stoffe treten fast immer zusammen auf: Caryophyllen und Humulen.", "Smith u.a. 2022"],
	["Terpene", "Sagt der Sortenname etwas?", "gemessen", "Wenig. Dieselbe Untersuchung zeigte: Indica, Sativa und Hybrid auf der Packung passen nicht verlässlich zu dem, was chemisch drin ist.", "Smith u.a. 2022"],
	["Terpene", "Licht und Terpene", "gemessen", "Mit mehr Licht stieg der Terpengehalt von 0,9 auf 1,3 %. Das lag vor allem an Myrcen und etwas an Limonen. Caryophyllen, Humulen und Linalool blieben gleich.", "Rodriguez-Morrison u.a. 2021"],
	["Terpene", "Verlust beim Trocknen", "gemessen", "Nach einer Woche Trocknen fehlte in einer Untersuchung rund ein Drittel der Terpene und gut die Hälfte vom Myrcen. Kühl und langsam am Stiel hält mehr als warm und schnell. Bei 50 Grad im Ofen ging die Hälfte des Öls verloren.", "Ross, ElSohly 1996; University of Georgia"],
	["Terpene", "Der Skunk-Geruch", "gemessen", "Der typische Geruch kommt nicht von Terpenen, sondern von winzigen Mengen Schwefelverbindungen, ähnlich wie beim Stinktier und bei Knoblauch.", "Oswald u.a. 2021"],
	["Terpene", "Steuern Terpene die Wirkung?", "offen", "Oft behauptet, wenig belegt. In den Mengen, die in Blüten stecken, fehlen gute Versuche am Menschen. Deshalb macht dieses Programm dazu keine Versprechen.", ""],
	# --- Schädlinge allgemein
	["Schädlinge", "Vorbeugen ist die halbe Miete", "fachwissen", "Neue Pflanzen zwei Wochen getrennt halten. Saubere Hände, Schuhe und Schere. Gelb- und Blautafeln zeigen, was fliegt. Einmal in der Woche zehn Blätter umdrehen und mit der Lupe ansehen.", ""],
	["Schädlinge", "Warum einmal spritzen nicht reicht", "fachwissen", "Die meisten Mittel treffen Eier nicht. Ein paar Tage später schlüpfen sie, und alles geht von vorn los. Deshalb wird im Abstand von wenigen Tagen wiederholt und das Mittel gewechselt, sonst überleben nur die Widerstandsfähigen.", ""],
	["Schädlinge", "Nichts auf Blüten sprühen", "fachwissen", "Was auf der Blüte landet, bleibt im Harz und wird später erhitzt und eingeatmet. In der Blüte helfen Nützlinge, Absammeln und Klima. Nur Mittel nehmen, die für den Zweck zugelassen sind.", ""],
	# --- Zucht
	["Zucht", "F1, F2 und Phänotyp", "fachwissen", "Kreuzt man zwei stabile Linien, sieht die F1 recht einheitlich aus. Kreuzt man F1 mit F1, spaltet die F2 weit auf. Der Phänotyp ist, was eine einzelne Pflanze davon wirklich zeigt.", ""],
	["Zucht", "Rückkreuzung (BX)", "fachwissen", "Man kreuzt einen Nachkommen wieder mit einem Elternteil. BX1 trägt im Schnitt 75 % von diesem Elternteil, BX2 87,5 %. So holt man eine Eigenschaft in eine Linie, ohne den Rest zu verlieren.", ""],
	["Zucht", "THC oder CBD: ein Genort", "gemessen", "Ob eine Pflanze THC, CBD oder beides macht, hängt vor allem an einem Genort. Kreuzt man zwei Mischtypen, kommen THC, gemischt und CBD im Verhältnis 1 zu 2 zu 1 heraus.", "de Meijer u.a. 2003"],
	["Zucht", "Autoflower vererben", "gemessen", "Das Merkmal ist rezessiv. Autoflower mal normale Pflanze gibt in der F1 keine Autoflower. Erst in der F2 kommt ungefähr jede vierte wieder.", "Toth u.a. 2022"],
	["Zucht", "Inzucht", "fachwissen", "Wer immer eng verwandt kreuzt, macht die Linie einheitlich, aber auch schwächer, weil versteckte schlechte Gene doppelt auftauchen. Zwei getrennte Linien zu kreuzen bringt die Kraft zurück.", ""],
	["Zucht", "Wie viele Pflanzen braucht Auslese?", "fachwissen", "Je mehr, desto besser. Mit drei Pflanzen findet man kaum die beste aus hundert. Zu Hause ist deshalb ein guter Steckling oft mehr wert als eine eigene Auslese. Im Programm kannst du große Zuchten nachrechnen.", ""],
	# --- Trocknen und Lagern
	["Trocknen und Lagern", "Trocknen", "praxis", "Ganze Zweige hängen, 15 bis 18 Grad, 55 bis 60 % Luftfeuchte, dunkel, leichte Luftbewegung im Raum, aber nicht direkt darauf. Fertig nach etwa acht bis dreizehn Tagen, wenn dünne Stiele knacken.", ""],
	["Trocknen und Lagern", "Frisch zu trocken", "fachwissen", "Frische Blüten bestehen zu gut drei Vierteln aus Wasser. Aus 100 g frisch werden ungefähr 25 g trocken.", ""],
	["Trocknen und Lagern", "Wasseraktivität", "fachwissen", "Sie sagt, wie viel Wasser für Schimmel verfügbar ist. Unter 0,65 wächst fast nichts mehr, unter 0,55 bröselt es. Im geschlossenen Glas zeigt ein Hygrometer das direkt: 55 bis 62 % sind gut.", ""],
	["Trocknen und Lagern", "Lagern", "gemessen", "Licht schadet am meisten, dann Wärme und Luft. Dunkel, kühl und luftdicht hält es am längsten. Mit der Zeit wird aus THC CBN.", "Fairbairn u.a. 1976; Zamengo u.a. 2019"],
	["Trocknen und Lagern", "Schimmel ist eine Grenze", "fachwissen", "Verschimmelte Blüten wegwerfen, auch wenn nur eine Stelle grau ist. Manche Schimmelpilze sind für Menschen mit schwachem Immunsystem lebensgefährlich, und Erhitzen macht ihre Gifte nicht sicher unschädlich.", ""],
	# --- Recht
	["Recht", "Was in Deutschland erlaubt ist", "fachwissen", "Erwachsene dürfen am eigenen Wohnsitz bis zu drei Pflanzen gleichzeitig anbauen und dort bis zu 50 g getrocknet haben, unterwegs bis zu 25 g. Zusammen höchstens 50 g. Stand Dezember 2026, keine Rechtsberatung.", "KCanG §§ 3 und 9"],
	["Recht", "Schutz und Weitergabe", "fachwissen", "Pflanzen, Samen und Ernte müssen vor fremdem Zugriff geschützt sein, besonders vor Kindern und Jugendlichen. Selbst Angebautes darf man nicht weitergeben, auch nicht verschenken.", "KCanG §§ 9 und 10"],
	["Recht", "Samen", "fachwissen", "Der Umgang mit Samen ist erlaubt, solange sie nicht für verbotenen Anbau gedacht sind. Einführen darf man sie für den Eigenanbau nur aus EU-Ländern.", "KCanG § 4"],
	["Recht", "Werbung", "fachwissen", "Werbung und Sponsoring für Cannabis und für Anbauvereinigungen sind verboten. Wer online etwas zeigt, sollte informieren und nichts anpreisen.", "KCanG § 6"],
	# --- Irrtümer
	["Irrtümer", "\"48 Stunden Dunkelheit vor der Ernte\"", "offen", "Soll mehr Harz bringen. Belastbare Messungen, die das zeigen, sind selten und uneinheitlich. Harz bildet sich über Wochen, nicht in zwei Nächten.", ""],
	["Irrtümer", "\"Lila heißt stärker\"", "fachwissen", "Lila ist ein Farbstoff, Anthocyan. Er kommt vom Erbgut und von kühlen Nächten und sagt nichts über THC.", ""],
	["Irrtümer", "\"Nur gelbe Blätter: mehr düngen\"", "fachwissen", "Gelb kann Mangel sein, aber auch zu viel Wasser, falscher pH, Wurzelfäule oder das normale Ende der Blüte. Erst nachsehen, wo es gelb ist, dann handeln.", ""],
	["Irrtümer", "\"Kies unten in den Topf\"", "fachwissen", "Eine Schicht Steine verbessert den Abfluss nicht. Das Wasser staut sich in der Erde darüber, und die Wurzeln haben weniger Platz. Löcher im Topf reichen.", ""],
	["Irrtümer", "\"Wassertropfen verbrennen Blätter\"", "fachwissen", "Tropfen auf glatten Blättern bündeln das Licht nicht stark genug. Flecken nach dem Sprühen kommen eher vom Mittel oder vom Salz im Wasser.", ""]]

static var _alle := []

# Alle Einträge als Dictionary: gruppe, titel, sicher, text, quelle
static func alle() -> Array:
	if not _alle.is_empty(): return _alle
	for t in TEXTE: _alle.append({"gruppe": t[0], "titel": t[1], "sicher": t[2], "text": t[3], "quelle": t[4]})
	for id in GrowBiologie.STOFFE:
		var s: Dictionary = GrowBiologie.STOFFE[id]
		_dazu("Nährstoffe", "%s fehlt" % s.name, "fachwissen", "%s %s Der Stoff ist in der Pflanze %s, deshalb fängt es %s an." % [s.sieht, s.grund, "beweglich" if s.mobil else "unbeweglich", "unten bei den alten Blättern" if s.mobil else "oben bei den jungen Blättern"], "")
	for id in GrowPlage.ARTEN:
		var a: Dictionary = GrowPlage.ARTEN[id]
		var t := "Größe etwa %s mm. %s\n%s\nWas hilft: %s\nVom %s bis zum fertigen Tier: %d Tage bei 20 Grad, %d Tage bei 25 Grad." % [GrowStil.komma(a.mm, 1), a.sieht, a.grund, a.tu, "Neugeborenen" if a.get("lebendgebaerend", false) else "Ei", roundi(GrowPlage.entwicklung(id, 20.0)), roundi(GrowPlage.entwicklung(id, 25.0))]
		var r := GrowPlage.tempo(id, 25.0, 60.0)
		t += " Im Modell verdoppeln sie sich bei 25 Grad etwa alle %s Tage." % GrowStil.komma(log(2.0) / r, 1)
		_dazu("Schädlinge", "%s (%s)" % [a.name, a.latein], {"gemessen": "gemessen", "lose": "fachwissen", "geschaetzt": "praxis"}[a.beleg], t, {"spinnmilben": "Universität Florida, nach Laing 1968", "blattlaeuse": "Durak u.a. 2021", "trauermuecken": "Li u.a. 2015; Japanese Journal of Applied Entomology 2019", "gallmilben": "University of Kentucky, ENTFACT", "thripse": "Purdue E-110; Universität Florida", "weisse_fliege": "Purdue E-275"}.get(id, ""))
	for id in GrowPlage.NUETZLINGE:
		var n: Dictionary = GrowPlage.NUETZLINGE[id]
		_dazu("Nützlinge", n.name, "fachwissen", "%s\nHilft gegen: %s. Arbeitet zwischen %d und %d Grad%s." % [n.kann, ", ".join(n.frisst.map(func(x): return GrowPlage.ARTEN[x].name)), n.min, n.max, ", braucht über %d %% Luftfeuchte" % n.feucht if n.feucht > 0.0 else ""], "")
	for id in GrowSeuche.ARTEN:
		var k: Dictionary = GrowSeuche.ARTEN[id]
		_dazu("Krankheiten", k.name, "fachwissen", "%s\n%s\nWas hilft: %s" % [k.sieht, k.grund, k.tu], "Punja u.a. 2025" if id == "hlvd" else "")
	for id in GrowTerpene.STOFFE:
		var s2: Dictionary = GrowTerpene.STOFFE[id]
		_dazu("Terpene", s2.name, "fachwissen", "Riecht nach: %s. Kommt auch vor in: %s.\nSiedepunkt etwa %d Grad. %s" % [s2.duft, s2.auch, s2.siede, "Leichtes Monoterpen: verfliegt schnell beim Trocknen und Lagern." if s2.art == "mono" else "Schweres Sesquiterpen: bleibt beim Trocknen fast ganz erhalten."], "Eyal u.a. 2023" if not s2.get("geschaetzt", false) else "")
	return _alle

static func _dazu(g: String, t: String, s: String, x: String, q: String) -> void: _alle.append({"gruppe": g, "titel": t, "sicher": s, "text": x, "quelle": q})

static func gruppe(g: String) -> Array: return alle().filter(func(e): return e.gruppe == g)

# --- Suche ohne KI: gleiche Wörter, Wortanfänge, kleine Tippfehler, Alltagswörter -------------
const MEINT := {"calmag": "calmag kalzium", "ablauf": "ablauf salz", "runoff": "ablauf", "fuchsschwanz": "fuchsschwänze", "foxtail": "fuchsschwänze", "fertig": "ernte reif", "automatik": "autoflower", "hängt": "hängt zu viel zu wenig", "hängen": "hängt zu viel zu wenig", "topping": "toppen", "lst": "biegen herunterbinden", "scrog": "netz", "photosynthese": "zucker co2 licht", "chemie": "zucker co2 atome", "decarb": "thca wärme co2", "decarboxylierung": "thca wärme co2", "geschlecht": "geschlecht männlich weiblich", "seedling": "keimling", "sämling": "keimling", "faul": "wurzelfäule", "stinkt": "wurzelfäule geruch", "läuse": "blattläuse", "mücken": "trauermücken", "fliegen": "trauermücken weiße", "milben": "spinnmilben gallmilben", "schimmel": "knospenfäule schimmel botrytis", "budrot": "knospenfäule", "gelb": "stickstoff eisen gelb", "dünger": "ec dünger", "duft": "terpene", "geruch": "terpene geruch", "riecht": "terpene geruch", "stark": "thc", "lampe": "licht lampe", "led": "licht lampe", "feuchtigkeit": "luftfeuchte vpd", "ernten": "ernte harzköpfe", "trichome": "harzköpfe", "klon": "stecklinge", "auto": "autoflower", "gesetz": "erlaubt recht", "legal": "erlaubt recht", "kalk": "kalzium", "buds": "blüte", "blüten": "blüte", "curing": "aushärten lagern glas", "männlich": "zwitter männliche"}

static func _worte(t: String) -> PackedStringArray:
	var s := t.to_lower()
	for z in ".,;:!?()\"'/-–\n": s = s.replace(z, " ")
	return s.split(" ", false)

static func _aehnlich(a: String, b: String) -> float:
	if a == b: return 1.0
	if a.length() >= 3 and b.begins_with(a): return 0.8
	if a.length() >= 4 and b.contains(a): return 0.6
	if a.length() >= 5 and absi(a.length() - b.length()) <= 2 and a.similarity(b) > 0.72: return 0.45
	return 0.0

static func suche(frage: String, hoechstens := 12) -> Array:
	var w := []
	for x in _worte(frage):
		if x.length() < 2 or x in ["wie", "was", "der", "die", "das", "ist", "und", "ein", "eine", "ich", "mein", "meine", "bei", "im", "in", "zu", "den", "man", "warum", "wann", "hat", "haben", "sind", "es", "auf", "mit", "von", "für", "viel", "mir", "sie"]: continue
		w.append([x, 1.0])
		if MEINT.has(x): for y in _worte(MEINT[x]): w.append([y, 0.7])
	if w.is_empty(): return []
	var l := []
	for e in alle():
		var punkte := 0.0
		var ti := _worte(e.titel)
		var gr := _worte(e.gruppe)
		var te := _worte(e.text)
		for x in w:
			var b := 0.0
			for t in ti: b = maxf(b, _aehnlich(x[0], t) * 5.0)
			for t in gr: b = maxf(b, _aehnlich(x[0], t) * 2.0)
			var im := 0.0
			for t in te: im = maxf(im, _aehnlich(x[0], t))
			punkte += (b + im * 1.2) * float(x[1])
		if punkte > 0.7: l.append([punkte, e])
	l.sort_custom(func(a, b): return a[0] > b[0])
	return l.slice(0, hoechstens).map(func(x): return x[1])
