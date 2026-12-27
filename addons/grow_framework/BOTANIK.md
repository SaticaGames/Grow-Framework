# Der botanische Kern (Framework 3.2)

Bis 2.1 war eine Pflanze im Grunde eine Zahl: `wuchs` lief von 0 nach 1, und der
Ertrag kam aus einer Formel mit der Ertragszahl der Sorte. Alles andere waren
Zuschläge darauf. Toppen gab 4 %, Netz 14 %, Entlauben 5 %.

Ab 3.0 gibt es diese Formel nicht mehr. Eine Pflanze besteht aus Trieben, Knoten,
einzelnen Blättern und einzelnen Knospen. Jedes Blatt bekommt sein eigenes Licht,
rechnet damit seine eigene Fotosynthese und altert. Aus dem Zucker, der übrig
bleibt, baut die Pflanze Wurzeln, Stamm, Blätter und Knospen. **Der Ertrag ist
die Summe der Knospen.**

Das heißt: Toppen wirkt nicht mehr, weil irgendwo 4 % stehen, sondern weil die
Spitze weg ist, die Seitentriebe ausbrechen und das Licht anders verteilt wird.

## Die drei Stufen

| Stufe | Was sie rechnet | Wofür |
|---|---|---|
| `EINFACH` | Zahlen, wie bisher | Deko, Hintergrund |
| `ECHT` | Zahlen plus Nährstoffe, Seuchen, Genetik | große Hallen |
| `BOTANISCH` | Organe, Licht je Blatt, Boden in Litern | was der Spieler ansieht und anfasst |

`BOTANISCH` rechnet einmal je Spielstunde und braucht dafür rund 0,2 ms je Pflanze mit
120 Knoten (gemessen auf einem Server, nicht auf einem Spiele-PC). `GrowTisch` kann die
Stufe auch: vier Musterpflanzen stehen für den ganzen Tisch.

Beim Zeichnen kostet eine blühende Pflanze rund 40.000 Dreiecke. Für alles, was weiter weg
steht, `p.grob = true` setzen.

## Spielzeit oder Kalenderzeit

    GrowPflanze.zeitmassstab = 1.0   # Spielzeit: 1 Spieltag = 1 Woche für die Pflanze
    GrowPflanze.zeitmassstab = 7.0   # Kalenderzeit

Schneller laufen nur Wachsen, Reifen, Nahrung, Trocknen und Aushärten. Gießen, Licht an
und aus, Klima und Überwässern bleiben in Spieltagen: Man gießt also weiter etwa jeden
zweiten Tag. Krankheiten laufen nur doppelt so schnell, damit man reagieren kann.

| Erde, 800 µmol | Tage bis Ernte | Ertrag | Kannen | trocken nach |
|---|---|---|---|---|
| Kalenderzeit | 99 | 50 g | 42 | 8,5 Tagen |
| Spielzeit | 14,5 | 51 g | 6 | 1,2 Tagen |

Geprüft in `test/tempo.tscn`. Das Wetter kennt die Spielzeit nicht: Draußen läuft der
Kalender normal weiter, dafür Kalenderzeit nehmen.

## Wie gut es stimmt

Geeicht ist der Kern an einem echten Versuch (Rodriguez-Morrison u.a. 2021), der in
`test/jagd.gd` nachgebaut ist: Stecklinge, 0,09 m² je Pflanze, 81 Tage Blüte.

| Licht | Ertrag gemessen | Modell | Blütenanteil gemessen | Modell |
|---|---|---|---|---|
| 120 µmol | 116 g/m² | 111 g/m² | 56 % | 50 % |
| 300 µmol | 159 g/m² | 168 g/m² | 58 % | 57 % |
| 600 µmol | 231 g/m² | 225 g/m² | 61 % | 61 % |
| 900 µmol | 303 g/m² | 307 g/m² | 64 % | 65 % |
| 1200 µmol | 375 g/m² | 398 g/m² | 67 % | 68 % |
| 1500 µmol | 447 g/m² | 467 g/m² | 70 % | 69 % |
| 1800 µmol | 519 g/m² | 534 g/m² | 73 % | 70 % |

- Zwischen den Endwerten ist der gemessene Blütenanteil als Gerade gerechnet.
- Die Modellwerte stammen von anderen Pflanzen als denen, an denen geeicht wurde. An den
  Eichpflanzen selbst liegt der Fehler im Mittel bei 3 %.
- Seit 3.6 hängt der Verlust im dichten Bestand am Licht. Vorher kamen bei 120 µmol nur 39 g/m²
  heraus. Unter 120 µmol gibt es keine Messung, dort nichts darauf geben.
- Der Eichfaktor (0,95 frei stehend, im dichten Bestand `GrowAufbau.dicht()`) ist angepasst, nicht gemessen.
- Einzelne Handgriffe sind NICHT geeicht. Im Modell bringt Toppen gleich viel Ertrag bei
  gleichmäßigeren Knospen, Entlauben macht gleichmäßiger, Schwazzing kostet zwei Drittel.
- Nährstoffaufnahme, Bodenleben, Trocknungskurve und Freiland sind auf plausible Werte
  gestellt, nicht an einem Versuch geprüft.

## Sorten sind sehr verschieden

Die Studien liegen weit auseinander, und die Eichstudie ist die niedrigste. Je Mol Licht:
Rodriguez-Morrison 2021 rund 0,10 g, Llewellyn 2022 rund 0,23 g, Westmoreland 2021
0,22 bis 0,36 g. Woran das liegt, ist nicht geklärt `[unsicher]`, Sorte und Haltung kommen
beide in Frage. Im Framework ist es ein Wert der Sorte: `sorte.bestand`.

| Studie | `bestand` | gemessen | Modell |
|---|---|---|---|
| Llewellyn 2022, 600 / 800 / 1000 µmol | 2,05 | rund 276 / 372 / 447 g/m² | 300 / 363 / 432 g/m² |
| Hershkowitz 2025, 923 µmol | 2,35 | 640 g/m² | 595 g/m² |

- An diesen Studien wurde nur `bestand` eingestellt, sonst nichts. Der Verlauf über das Licht
  ergibt sich.
- Die g/m² von Llewellyn sind aus Gramm je Pflanze und rund 10 Pflanzen je m² gerechnet.
- Offen: Erde, Coco und Tank bringen im Modell bei guter Pflege gleich viel.
- Voreingestellt ist 1, damit bestehende Spiele gleich bleiben.

## Dünger

| Versuch | gemessen | Modell |
|---|---|---|
| EC 2 gegen EC 4, Wassertank | kein Unterschied | kein Unterschied |
| EC 12 statt normal | etwa ein Drittel des Ertrags | 31 % |

Quellen: Hershkowitz, Westmoreland, Bugbee 2025 (Frontiers in Plant Science 16:1433985), darin
zitiert Baas & Wijnen 2023. Vorher verbrannte die Pflanze schon ab EC 3,2. Beide Versuche liefen
ohne Erde. In Erde ist der Wert `[unsicher]`. Wer es im Spiel strenger will:
`GrowPflanze.bonus["salz"] = 1.5`.

## Terpene

| | gemessen | Modell |
|---|---|---|
| Gesamt in getrockneter Blüte | 0,6 bis 3,3 % | im Schnitt 1,4 % |
| Myrcen nach einer Woche Trocknen | −55 % | −41 % |
| Alles nach einer Woche Trocknen | −31 % | −38 % |
| Caryophyllen und Humulen hängen zusammen | 0,88 | 1,00 (dasselbe Enzym) |
| Alpha- und Beta-Pinen | 0,78 | 0,9 |

Angenommen: Verlauf über die Blüte, Duftrichtung der eingebauten Sorten, Verlust durch Wärme.

## Schädlinge

Wachstum je Tag, im Modell ausgerechnet aus Entwicklungszeit, Eiern und Lebensdauer:

| | 20 °C | 25 °C | 30 °C | geprüft gegen |
|---|---|---|---|---|
| Spinnmilbe | 0,13 | 0,21 | 0,33 | Entwicklung 16,6 und 7,3 Tage |
| Hanfblattlaus | 0,28 | 0,41 | bricht ein | 7,5 Junge je Tag bei 25 °C |
| Trauermücke | 0,10 | 0,14 | 0,09 | r 0,10 bis 0,12 und 0,11 bis 0,14 |

Gallmilbe, Thrips und Weiße Fliege beruhen auf Spannen aus Beratungsblättern, Wurzelläuse sind
geschätzt. Wie viele Tiere auf eine Pflanze passen und wie gut Nützlinge suchen, ist angenommen.

Quellen: Laing 1968 über mrec.ifas.ufl.edu (Spinnmilbe), Durak u.a. 2021 PMC8150316, Li u.a. 2015
PubMed 26470112, JSTAGE jjaez 63/2 (Trauermücken), Purdue E-275 und E-110, University of Kentucky
ENTFACT-162, Rodriguez-Morrison u.a. 2021 PMC8144505, Smith u.a. 2022 PMC9119530, Eyal u.a. 2023
PMC10249740, Ross & ElSohly 1996.

## Nährstoffe

Die Pflanze hat einen eigenen Vorrat je Stoff (`bau.vorrat`, `bau.stand("n")`). Neues Gewebe
verdünnt ihn. Kommt nichts nach, sinkt der Stand erst, dann sieht man es, dann bremst es.
Beweglich im Saft (N, P, K, Mg): die alten Blätter unten zuerst. Unbeweglich (Ca, Fe, S):
die jungen oben. Jeder Mangel hat eine eigene Blatt-Textur.

## Boden

Liter Wasser, Milligramm Nährstoff, pH, Salz, Humus und Bodenleben. Wer ohne Ablauf gießt,
sammelt Salz. Überwässern ist nicht die eine große Kanne, sondern tagelang nass ohne Pause.
Living Soil gibt gebundenen Stickstoff langsam frei und puffert den pH.

## Draußen und Gewächshaus

    r.wetter = GrowWetter.neu("nl", 135)   # nl, de, es, ma und der Tag im Jahr
    r.wetter.gewaechshaus = true
    r.wetter.verdunkelung = true           # Plane drüber, depri_stunden hell

Die Tageslänge kommt aus Breitengrad und Datum. Wer in Spanien im April pflanzt, dem blüht
sie sofort an und wächst dann zurück, genau wie in echt. Sturm bricht Triebe ab, angebundene
halten.

## Handarbeit am einzelnen Trieb

    p.toppe(trieb)                  # Spitze ab, zwei neue Leittriebe
    p.entlaube(0.35)                # nimmt das Laub im Schatten, nicht irgendeins
    p.binde_runter(trieb, 0.8)      # einzelnen Trieb biegen und anbinden
    p.binde_runter()                # einmal rundum herunterbinden (LST), bis alle gleich hoch enden
    p.lst()                         # und ab jetzt alle drei Tage nachbinden
    p.spanne_netz(0.25, 0.08)       # Scrog: Netz 25 cm über der Erde, 8 cm Maschen, flicht jeden Tag
    p.netz_voll()                   # 0 bis 1, ab etwa 0,7 stellt man auf Blüte um
    p.lass_frei()                   # Schnüre und Netz ab, Verholztes bleibt krumm
    p.putze_unten()                 # Lollipopping, untere Triebe raus
    p.bau.schneide_trieb(i)         # einen bestimmten Trieb wegnehmen
    p.bau.entlaube_knoten(i)        # ein einzelnes Blatt
    p.blatt_bericht()               # jedes Blatt mit Höhe, Licht, Alter, Zeichen

    p.knicke(trieb)                 # Supercropping
    p.netz_gut = 1.0                # spannt auch ein Netz, 0 schlampig bis 1 sorgfältig geflochten
    p.schwazze()                    # fast alles Laub weg
    p.mulche(); p.komposttee(); p.topfe_um(25.0)

## Biegen und Netz (seit 4.6)

`GrowHaltung` gibt jedem Stück Trieb eine eigene Richtung. Wer gebogen wird, verhält sich so:

- Junge Stücke richten sich auf, nach dem Modell von Bastien u. a. 2013: Sie spüren, wie schräg sie stehen,
  und wie krumm sie sind. Die Spitze steht nach ein bis zwei Tagen wieder.
- Nach gut zwei Wochen ist ein Stück verholzt. Es behält die Form und lässt sich kaum noch biegen.
- Eine Spitze hält die anderen nur klein, solange sie über ihnen steht. Liegt sie, treiben auf dem liegenden
  Stück die Knospen aus.
- Triebe neigen sich weg von ihren Nachbarn.

Tempo, Steifheit und wie stark die Triebe ausweichen sind geschätzt.

Im Modell bringt beides nicht mehr Ertrag, gleiche Tage und gleiches Licht vorausgesetzt (`test/form_ertrag.gd`,
je 3 Pflanzen, 40 Tage Wachstum):

| Platz | frei | getoppt | LST, alle 3 Tage | Scrog |
|---|---|---|---|---|
| 0,25 m² | 48 g, 144 cm | 49 g, 101 cm | 48 g, 76 cm | 47 g, 51 cm |
| 0,6 m² | 119 g, 147 cm | 120 g, 104 cm | 117 g, 70 cm | 115 g, 55 cm |
| 1,0 m² | 209 g, 149 cm | 214 g, 102 cm | 203 g, 65 cm | 198 g, 54 cm |

Sicher ist also nur, dass sie niedrig bleibt. Einen sauberen Versuch dazu haben wir nicht gefunden. Getoppte
Pflanzen brachten in einem Versuch 13 % mehr Blüte (Crispim Massuela u. a. 2022), das zeigt das Modell nicht.

Zeichnet dein Spiel sein eigenes Netz: `GrowBild.netz_malen = false`.

## Jede Pflanze ist anders (seit 4.7)

`GrowGenetik.werk(genom)` sagt, wie viel ein Korn von elf Dingen hat. 1.0 ist der Durchschnitt der Sorte. Je
Eintrag gibt es vier Genorte mit zwei Allelen, vererbt wie alles andere. `GrowAufbau` rechnet damit:

| Stoff oder Eigenschaft | Geschwister streuen um | was viel davon macht |
|---|---|---|
| `auxin` | 20 % | Die Spitze hält die Seitentriebe klein |
| `cytokinin` | 18 % | Mehr Knospen treiben aus |
| `gibberellin` | 11 % | Längere Stücke, stärkeres Strecken |
| `rubisco` | 6 % | Mehr Zucker je Blatt |
| `atmung` | 7 % | Mehr Zucker geht für den Erhalt drauf |
| `chlorophyll` | 10 % | Dunkler, nutzt schwaches Licht besser |
| `lignin` | 15 % | Verholzt früher, steht gerader |
| `anthocyan` | 30 % | Rötliche Stiele, mit dem Gen P lila Blüten |
| `winkel` | 16 % | Zweige stehen weiter ab |
| `blattbreite` | 13 % | Breitere Blattfinger |
| `dichte` | 15 % | Knoten rücken in der Blüte enger zusammen, Blüten fester |

Dazu `bau.zufall(nr, was)`: Entwicklungsrauschen für jeden Trieb und jeden Knoten, fest an die Saat gebunden. Darum
werden auch Stecklinge einer Mutter nicht gleich.

Belegt ist die Richtung: Auxin auf Cannabis macht Seitentriebe kürzer (Burgel u. a. 2020), Gibberellin streckt
(Alter u. a. 2024). Wie stark Geschwister streuen, hat niemand gemessen, das ist geschätzt. Am Ende liegen
Geschwister in Höhe und Ertrag meist 12 bis 25 % um ihr Mittel.

**Strecken und Verdichten:** Nach dem Umstellen strecken sich die Stücke erst schnell, danach bleiben neue kurz
(Alter u. a. 2024, Spitzer-Rimon u. a. 2019). Im Modell schrumpfen sie auf etwa ein Viertel. Liegt die Pflanze im
Netz, geht in dieser Zeit mehr Zucker in die Blätter der neuen Triebe.

## Zelt und Raum (seit 4.7)

    var z := GrowZelt.new()
    add_child(z)
    z.baue(Vector3(1.2, 2.0, 1.2), "zelt", 11.0, GrowZelt.plaetze(4, 1.2, 1.2))   # Breite, Höhe, Tiefe
    z.lampe_auf(1.4)                # Meter über dem Boden
    z.netz(0.46)                    # Netz über die ganze Fläche
    z.sieh_von(kamera.global_position)   # jede Wand, die im Weg steht, verschwindet
    z.offen = true                  # für Nahaufnahmen auch die vorderen Pfosten

`GrowZelt.lampen(b, t)` verteilt Lampen passend zur Fläche, `passt(n, b, t, liter)` sagt, ob so viele Töpfe
nebeneinander stehen können. Alles besteht aus Formen mit Farben an den Ecken, ohne Bilddateien.

## Chemie (seit 4.6)

`GrowChemie` verbucht, was das Wachstumsmodell rechnet, als Reaktionen mit Summenformeln. Gezählt wird in
ganzen Molekülen (bis 33 Stellen), darum fehlt am Ende kein Atom:

    var c := GrowChemie.new()
    c.beginne(p)                    # am ersten Tag
    c.rechne_tag(p)                 # einmal je Pflanzentag
    c.stimmt()                      # true, solange jedes Element und die Ladung aufgehen
    c.zaehle("C", "bluete")         # Kohlenstoffatome in den Blüten
    c.liste()                       # die Reaktionen des Tages, die größte zuerst
    GrowChemie.gleichung(GrowChemie.reaktion("cbga"))   # 14 C6H12O6 -> 3 C22H32O4 + 18 CO2 + 36 H2O

Das Buch schreibt mit, es ändert nichts am Wachstum. Was die Pflanzen unterscheidet, steht in `GrowGenetik.werk()`. Das Buch wiegt an jedem Tag auf 0,1 % so viel wie das Modell, und der Zucker
reicht immer für alles, was gebaut wird (`test/chemie.gd`). Kostet rund 2,5 ms je Pflanzentag.

## Trocknen, Trimmen, Aushärten

    var e := p.ernte()              # frisch: das Vierfache des späteren Gewichts
    e.schritt(60.0, 55.0, 18.0)     # Minuten, Luftfeuchte, Grad
    e.trocken_gramm()               # was am Ende übrig bleibt
    if e.ist_trocken(): e.trimme(e.gramm); e.ins_glas()
    e.luefte()                      # in den ersten zwei Wochen täglich

| Raum | Dauer im Modell |
|---|---|
| 15 °C, 60 % | 13 Tage |
| 18 °C, 55 % | 8,5 Tage |
| 25 °C, 45 % | 3,6 Tage, kostet Terpene und Güte |

Ins Glas gehört sie bei einer Wasseraktivität (`aw()`) von 0,55 bis 0,65. Zu feucht
eingefüllt und nicht gelüftet schimmelt sie.

## Lernmodus und Profimodus

    GrowPflanze.modus = GrowPflanze.Modus.PROFI
    GrowPflanze.geraete["lichtmesser"] = true

Im Lernmodus steht bei jedem Zeichen, woher es kommt und was zu tun ist
(`zeichen()`). Im Profimodus (`befund()`) steht nur, was man sieht — keine
Erklärung, keine Anleitung. `messwerte()` zeigt nur das, wofür ein Gerät da ist.

## Was noch fehlt

- Bestäuben und Samenreife laufen noch über einfache Zahlen, nicht je Knospe.
- Harz wird nicht je Trichom gezeichnet, nur über die Textur.
- Die Anzeigen im Pult zeigen noch keine einzelnen Triebe.
- Nichts davon ist auf einem Windows-Rechner gestartet worden.
