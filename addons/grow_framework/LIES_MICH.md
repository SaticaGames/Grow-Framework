# Grow Framework 4.7

Anbau, Zucht und Haschisch als Addon für Godot 4.3 oder neuer. Es braucht nichts aus einem
anderen Spiel. Die Recherche dahinter steht in `PFLANZE.md`.

## Neu in 4.7

- **Jede Pflanze ist einzigartig** (`GrowGenetik.werk()`): Jedes Korn hat eigene Mengen von elf Stoffen und Eigenschaften, von
  Auxin und Gibberellin bis RuBisCO. Sie werden vererbt, und das Wachstum hängt daran. Dazu Zufall beim Wachsen:
  Kein Trieb und kein Blatt ist genau wie das andere. Farbe, Blattform und Stiele sieht man auch.
- **Blüten werden zu Colas:** Nach dem Strecken rücken die Knoten zusammen, neue Triebe bekommen eigene Blätter. Im Scrog standen
  vorher kahle Stiele über dem Netz.
- **`GrowZelt`**: Zelt oder Raum in echter Größe als 3D-Modell, dazu `GrowZelt.plaetze()`, `lampen()`, `passt()`.
- **Für Spiele wichtig:** Pflanzen wachsen anders als in 4.6, bei gleichem Durchschnitt. Der Lichtversuch, an dem das Modell geeicht
  ist, passt weiter. Alte Spielstände laden, alte Genome bekommen feste Werte dazu. `bau.wand` hält Triebe innerhalb
  einer Fläche.

## Neu in 4.6

- **Echtes Modell fürs Biegen** (`GrowHaltung`): Heruntergebundene Triebe stehen wieder auf, verholzen und treiben auf
  dem liegenden Stück aus. Dazu `lst()`, `spanne_netz()`, `lass_frei()`, `netz_voll()`, neues `knicke()`.
  Alles Weitere in `BOTANIK.md`.
- **Chemie** (`GrowChemie`, `GrowMolekuele`): jede Reaktion mit Summenformel, kein Atom geht verloren.
- Stängel sind jetzt Bögen und so dick, wie es zu dem passt, was sie tragen. Schnüre und Netz sind zu sehen. Das Malen geht gut
  anderthalbmal so schnell.
- **Für Spiele wichtig:** `binde_runter()` gibt `false` zurück, wenn gerade nichts zu biegen ist. `netz_gut` spannt ein
  Netz, das auch gezeichnet wird (`GrowBild.netz_malen = false` schaltet es ab). `GrowRaum.netz` wirkt jetzt auch auf botanische Pflanzen.
  Unberührte Pflanzen wachsen genau wie vorher, alte Spielstände laden.

## Neu in 4.5

Nur im Programm und in der Berichte-Vorlage, für Spiele ändert sich nichts.

- **Reel aus dem Grow-Bericht** (`ProgReel`, `web/reel.js`): Im Browser entsteht direkt eine MP4-Datei
  (H.264, 1080 x 1920, 30 Bilder je Sekunde), dazu der Text für Instagram. Am PC ohne Browser wird es eine
  AVI-Datei im Ordner Videos. Der Film läuft nach Bildern: Ein langsames Gerät braucht länger, das Reel ist gleich.
- **Berichte zu einem Thema** (`GrowBericht.thema`, `THEMEN`): elf Fehler mit ausgesuchten Nummern, bei denen
  man etwas sieht. `test/bericht_themen.gd` hat sie gesucht.
- Die Tabelle aus der Auswertung kommt im Artifact als CSV-Datei.

## Neu in 4.4

Nur im Programm (`addons/grow_programm`), für Spiele ändert sich nichts.

- **Zurückspulen** (`ProgSim.foto`, `gehe_zu`, `ab_hier_neu`): Mit `sichern = true` legt die Simulation jeden
  Tag einen vollen Schnappschuss ab. Mit `fest = true` wächst die Pflanze danach auf die letzte Stelle
  genauso weiter. `test/spulen.gd` prüft das in Erde, Kokos, Tank und mit Schädlingen.
- **Aufzeichnung** (`GrowSpur`): 22 Werte je Tag, Ereignisse, was gebremst hat, Auswertung in Worten,
  Vergleich zweier Grows, Tabelle für Excel.
- **Auswertung** (`ProgAuswertung`, `ProgDiagramm`): 13 Diagramme mit gemeinsamem Zeiger. Auch Balduins
  Berichte lassen sich öffnen und ab jedem Tag im Zelt weiterführen.

## Neu in 4.3.1

- Neues Aussehen mit drei Stilen zum Umschalten: Nacht, Tag und Klimagerät (`ProgAussehen.STILE`).

## Neu in 4.3

Nur im Programm (`addons/grow_programm`) und in der Berichte-Vorlage, für Spiele ändert sich nichts.

- **Anordnung am PC:** Leiste links mit allen Seiten und den eigenen Pflanzen, Inhalt in bis zu drei
  Spalten (`ProgSpalten`), Auswahl neben dem Ergebnis. Esc, Strg+F und F11. Handy wie bisher.
- **Aussehen an einer Stelle** (`ProgAussehen`): Farben, Schrift, Maße, Kästen, Knöpfe. Anleitung in
  `addons/grow_programm/UI.md`.
- **Berichte nur noch mit Balduin.** `GrowBericht.fange_an(plan)` hat keinen zweiten Wert mehr.
- `ProgKammer` rückt so weit weg, dass auch runtergebundene Pflanzen ganz im Bild sind.

## Neu in 4.2

- **Grow-Berichte** (`GrowBericht`, `GrowLauf`, `ProgBericht`): ein erfundener Grower mit Gewohnheiten
  und Fehlern, eine gerechnete Pflanze, Woche für Woche mit Bild. Gleiche Nummer, gleicher Bericht.
- **Figur** (`GrowFigur`): Balduin Knaster mit fünf Mienen. Er sagt nur Fakten.
- **Film-Vorlage** `filme/bericht.tscn` (`FilmBericht`) macht aus jeder Nummer ein Reel.
- **Problemlöser** (`GrowFall`): Aus der Diagnose wird ein Plan im Tagebuch mit Schritten, Terminen und
  Nachkontrolle. Hilft es nicht, kommt die nächste Vermutung. Das Modell rechnet vor, was Handeln bringt.
- **Echte Grows** (`GrowGrows`, `GrowDaten`): Eckdaten eintragen, mit Befragungen vergleichen, im Modell nachbauen.
- **Harzbuch** (`GrowHarz`, `ProgHarz`): 32 Hasch-Arten mit Quellen und die eigene Sammlung, samt Übernahme
  der Sicherung aus der Harzbuch-App.
- **Kern:** Nasse Erde bremst das Wachstum jetzt nach einigen Tagen, nicht erst, wenn die Wurzeln faulen.
  Dass es so ist, ist belegt, die Stärke ist geschätzt.

## Neu in 4.1

Nur im Programm (`addons/grow_programm`), für Spiele ändert sich nichts. Grundlage waren Fragen von
Growern auf GrowDiaries, im Hanf Magazin und in App-Beschreibungen. Reddit war nicht zugänglich.

- **Tagebuch** (`GrowTagebuch`, `ProgTagebuch`): echte Pflanzen, was heute ansteht, Fotos, Vergleich,
  Sicherung als Text. Bleibt auf dem Gerät.
- **Wie lange noch?** (`GrowReife`): Spanne aus Kalender, Fäden und Harzköpfen.
- **Soll ich ...?** (`GrowRat`): sieben Entscheidungen nach festen Regeln.
- **Rechner** für Lampe und Ablaufwasser, 16 neue Einträge im Wissen.

Übliche Höhen, Gießabstände und Zeiten im Tagebuch sind Erfahrungswerte, keine Messungen.

## Neu in 4.0

- **Terpene.** `GrowTerpene`: zehn Stoffe, acht Genorte, vererbbar. `pflanze.terpene()` gibt mg/g,
  `ernte.terpene()` nach Trocknen und Lagern, `GrowTerpene.geruch(t)` den Geruch in Worten.
- **Blatt und Blüte.** `pflanze.massen()` sagt in Gramm, woraus sie besteht. `GrowAnteil` zeigt es
  als 100 Kästchen, `GrowDuft` die Terpene als Balken. `pflanze.verlauf` ist ihr Tagebuch.
- **Ernteanteil stimmt.** Vorher 34 bis 39 %, jetzt 51 bis 72 % (gemessen 56 bis 73 %). In der Blüte
  räumt sie altes Laub leer. Der Stretch ist etwas kürzer.
- **Schädlinge als Tiere.** Eier, Junge, Puppen, Erwachsene, je nach Temperatur. Neu:
  Hanfgallmilben, Weiße Fliegen, die Nützlinge Phytoseiulus und Schlupfwespen, `pflanze.blattprobe(10)`
  und `pflanze.tiere()`. `befall[id].zahl` gibt es weiter, alte Spielstände laufen.
- **Programm.** `addons/grow_programm` mit `programm.tscn`. Spiele brauchen es nicht.

**Was sich für Spiele ändert:** Pflanzen haben weniger Blatt und Stiel, bleiben etwas kleiner, und
Schädlinge starten langsamer, werden aber heftiger, wenn man nichts tut.

```gdscript
var a := GrowAnteil.new(); a.zeige(pflanze.massen())
var d := GrowDuft.new();   d.zeige(ernte.terpene(), ernte.terpene_frisch)
sorte.duft = "terpinolen"  # oder karyo_limonen, myrcen_pinen
print(GrowPlage.tempo("spinnmilben", 25.0, 60.0))  # Wachstum je Tag, wird ausgerechnet
```

## Neu in 3.6

- **Schwachlicht neu geeicht.** Bei 120 µmol kamen 39 statt gemessener 116 g/m² heraus.
- **Dünger an Studien angepasst.** Bis EC 4 passiert nichts, bei EC 12 bleibt ein Drittel.
  Gilt nur für die Stufe BOTANISCH.
- **Fehler behoben:** Normal gedüngte Pflanzen meldeten "Salz im Topf: spülen" als Notfall.
- **Flächenlicht.** `lampe.masse = Vector2(1.0, 1.0)` rechnet die Lampe in echter Größe und
  spiegelt das Licht an den Zeltwänden (`raum.wand_wirft`). Ohne `masse` bleibt alles wie vorher.
- **Sorten im dichten Bestand.** `sorte.bestand` sagt, wie ertragreich eine Sorte in der Halle ist.
  1 ist die schwache Sorte der Eichstudie, Profisorten liegen bei 2 bis 3.
- **Feine Blüten.** `GrowBild.fein = true` für Nahaufnahmen, `GrowBild.ruhig = true` für
  Zeitraffer ohne Springen. Beides ist im Spiel aus und kostet dort nichts.
- **Filme.** Der Ordner `addons/grow_film` macht Hochformat-Videos aus dem Framework.
  Spiele brauchen ihn nicht.

## Neu in 2.1: Bedienung und Spielablauf

Aus der Anbau-Simulation wird die Arbeit eines Head Growers.

| Klasse | Wofür |
|---|---|
| `GrowPerson` | Leute mit Können, Sorgfalt, Tempo und Laune |
| `GrowPlan` | Arbeitsplan: Aufgaben entstehen von selbst, du teilst ein |
| `GrowBuch` | Logbuch und Chargen: jeder Handgriff wird mitgeschrieben |
| `GrowLupe` | Lupe mit 60-facher Vergrößerung: Trichome, Blattunterseite, Topfrand |
| `GrowKatalog` | Alles, was man kaufen kann, mit echten technischen Werten |
| `GrowLaden` | Die Bestellseiten im Spiel, je Händler eine eigene |

**Scouting.** Ein kleiner Befall ist da, auch wenn ihn niemand sieht. Unter etwa 12 Prozent
steht er in keiner Problemliste, bis jemand nachsieht (`pflanze.scoute()`). Wer alle drei Tage
durchgeht, findet Spinnmilben früh. Wer es lässt, findet sie, wenn die Pflanze voll ist.
Gelbtafeln (`raum.leimtafeln = true`) verraten fliegende Schädlinge von selbst.

**Fehler von Mitarbeitern.** Jede Aufgabe kann schiefgehen, je nach Sorgfalt der Person:
zu viel gegossen, eine Reihe vergessen, zu scharf gedüngt, mit der dreckigen Schere
weitergearbeitet, das Zelt offen gelassen, die Probe falsch genommen. Das sieht man nicht
sofort, sondern zwei Wochen später an der Pflanze. Im Logbuch steht, wer es war.

```gdscript
var plan := GrowPlan.new()
plan.raeume = [raum1, raum2]
plan.buch = GrowBuch.new()
plan.leute = [GrowPerson.neu("Joost", GrowPerson.Art.GELERNT), GrowPerson.neu("Kevin", GrowPerson.Art.LEIHARBEITER)]
add_child(plan)
plan.pruefe()                 # schaut, was ansteht
plan.verteile_alles()         # teilt ein
plan.arbeite(60.0)            # eine Stunde Arbeit
print(plan.kopf_zahl())       # "7 Aufgaben offen, 2 davon sofort, zusammen 3,4 Stunden Arbeit"
print(plan.buch.tagesbericht(plan.tag() - 1))
```

**Chargen.** Jede Pflanzung bekommt eine Nummer, und am Ende vergleicht das Buch sie mit dem
Schnitt: `buch.vergleich(charge)` sagt, wie viel schlechter sie war und was im Logbuch dazu steht.

**Bedienpult.** Drei neue Reiter: Pflanzen (Zustand, Bremse, Gießen, Nachsehen, Lupe),
Gesundheit (Schädlinge, Nützlinge, Krankheiten, Tests, Werkzeughygiene) und Arbeit
(Aufgaben verteilen, Leute, Tagesbericht). Pult bekommt `plan` und `buch` zugewiesen.

**Einkaufen.** `GrowLaden.neu("growshop", geld, tag)` öffnet eine Seite mit Adressleiste,
Abteilungen, Warenkorb und Lieferzeit. Sechs Händler mit eigenen Preisen, Mindestbestellwerten
und Lieferzeiten: der Laden um die Ecke ist 15 Prozent teurer und morgen da, der Großhandel ist
18 Prozent billiger und will 250 Euro Mindestbestellwert. Lebende Nützlinge gehen kaputt, wenn
die Lieferung zu lange dauert.

Die Werte im Katalog sind recherchiert, nicht geraten: LED-Balken mit 2,5 bis 3,1 µmol/J,
HPS mit 1,45, dazu Stromkosten je Monat bei 34 Cent die Kilowattstunde. Ein HLVd-Testkit mit
84 Tests kostet 700 Euro, eine einzelne Laborprobe 50 Euro und dauert zehn Tage.

```gdscript
var seite := GrowLaden.neu("grosshandel", geld, tag)
seite.bestellt.connect(func(b): print("Kommt am Tag ", b.kommt_am))
add_child(seite)
GrowKatalog.lampe("bar720")        # fertige GrowLampe aus dem Katalog
GrowKatalog.lampe_monat("bar720")  # was sie im Monat an Strom kostet
```

**Lupe.** `GrowLupe.neu(pflanze)` zeigt Harzköpfe mit ihrer Farbe und Größe, die Blattunterseite
mit Milben, Eiern und Gespinst und den Topfrand mit Trauermücken und Salzrändern. Alles
gezeichnet, keine Grafikdateien nötig.

## Neu in 2.0

**Zehn Fehler aus 1.3 behoben**

1. **Stromausfall ließ nicht blühen.** War die Lampe tagelang aus, meldete der Raum trotzdem
   18 Stunden Tag. Jetzt zählt `tageslaenge()` nur Licht, das wirklich brennt, und `dunkel_seit`
   sagt, wie lange es schon dunkel ist.
2. **Lampen hingen alle in einer Reihe.** In einer 12-mal-12-Meter-Halle kamen in der Mitte fast
   5000 µmol an und am Rand 222. Jetzt hängen sie im Raster (`lampen_orte()`), und das Licht wird
   einmal als Raster gerechnet statt für jede Pflanze neu.
3. **Zucht vererbte nichts.** Eine besonders harzige Mutter gab vorher denselben Nachwuchs wie eine
   schwache. Jetzt gibt es echtes Erbgut (`GrowGenetik`).
4. **Autoflower verschwand für immer.** Jetzt ist es ein rezessiver Genort: F1 photoperiodisch,
   F2 zu etwa 25 % Autoflower.
5. **Raum-Speichern vergaß** Lichtleck, Außentemperatur, Außenfeuchte, Bewölkung, Raumgröße und ob
   Lampe oder Sonne.
6. **Nach dem Laden** meldete die Pflanze alle alten Probleme noch einmal als neu.
7. **Hasch trug kein THC und kein Aroma** mit, nur Gramm und Güte.
8. **Schädlinge sprangen nie über.** Jetzt wandern sie, und eine tote Pflanze ist der schlimmste
   Herd, weil die Tiere von ihr abwandern.
9. **Sieben und Pressen** kannten keine Siebgrößen, kein Decarb und keine Reifung.
10. **Getrimmt konnte mehr sein als vorhanden**, wenn Schimmel Gramm wegnahm.

**Neue Bausteine**

| Klasse | Wofür |
|---|---|
| `GrowGenetik` | Erbgut: große Genorte, viele kleine, rezessive Erblasten |
| `GrowSeuche` | Krankheiten, Hop Latent Viroid, Werkzeughygiene, Meristemkultur |
| `GrowPlage` | Schädlinge als Population, Nützlinge, Resistenz |
| `GrowTisch` | Ein Tisch voller Pflanzen, damit eine ganze Halle rechenbar bleibt |
| `GrowLabor` | Versuche mit Wiederholungen, Statistik und Zuchtsimulation |

## Einbauen (2 Minuten)

1. Ordner `addons/grow_framework` ins Projekt kopieren.
2. Projekt, Projekteinstellungen, Plugins: "Grow Framework" einschalten. Damit läuft `GrowZeit`.
3. `GrowRaum` in die Szene, `GrowPflanze` als Kind hinein.
4. Im Inspektor eine Sorte aus `sorten/` und eine Lampe aus `lampen/` wählen. Fertig.

```gdscript
var zelt := GrowRaum.new()
zelt.lampe = load("res://addons/grow_framework/lampen/led_480.tres")
add_child(zelt)
var p := GrowPflanze.new()
p.sorte = load("res://addons/grow_framework/sorten/white_widow.tres")
p.realismus = GrowPflanze.Realismus.ECHT
zelt.add_child(p)
p.erntereif.connect(func(): print("Jetzt ernten!"))
```

## Erbgut und Zucht

Jede Pflanze hat ein eigenes Erbgut. Daraus kommen alle Phänotyp-Werte.

```gdscript
print(GrowGenetik.bericht(p.genom))
# -> "Chemotyp I, trägt Autoflower verdeckt, wird lila, Erblast 20%"

p.chemotyp()          # "I" bis "IV"
p.auto()              # blüht nach Alter?
p.mehltaufest()       # trägt sie PM1?
GrowGenetik.inzuchtlast(p.genom)   # wie viele Erblasten doppelt vorliegen
```

Große Genorte: **B** Chemotyp (T und D kodominant, 0 = CBG), **A** Autoflower (rezessiv),
**M** Mehltaufestigkeit (dominant), **F** Frühreife, **P** Lila.
Kleine Genorte: zehn Stück je Merkmal für Ertrag, Harz, Geruch, Blütezeit, Höhe, Wuchs, THC,
Schimmelfestigkeit, Wurzelkraft, Terpene.

Kreuzen läuft über die echten Pflanzen, nicht über die Sortennamen:

```gdscript
# Männchen bestäubt Weibchen, das Erbgut geht mit
weibchen.bestaeube(maennchen.sorte, false, maennchen.genom)
var ernte := weibchen.ernte()
var samen := ernte.samen_raus()        # neue Sorte aus beiden Erbgütern
var koerner := ernte.koerner(20)       # 20 einzelne Erbgüter zum Aussuchen

# Den besten Phänotyp als Linie festhalten (Mutterpflanze behalten)
var linie := GrowSorte.von_genom(p.sorte, p.genom, "Satica Nr. 7")
```

Was dabei herauskommt, ist echte Mendel-Genetik: Typ I mal Typ III gibt eine F1 aus lauter Typ II,
und die F2 spaltet 1:2:1. Selbsten macht homozygot und deckt Erblasten auf, zwei getrennte Linien
gekreuzt geben eine kräftige F1.

## Krankheiten

```gdscript
p.bekomme_seuche("hlvd", 0.05)
p.teste_auf("hlvd")             # ein Test, sonst sieht man es meist nicht
GrowSeuche.faktor(p.infekt, "ertrag")   # wie viel Ertrag die Krankheit kostet

# Werkzeug: der häufigste Weg im echten Betrieb
var schere := GrowSeuche.werkzeug("Schere")
var steckling := mutter.schneide_steckling(schere)   # Schere merkt sich den Saft
schere.reinige("chlor10", 2.0)                       # Chlorbleiche 10 %, zwei Minuten
schere.altert(5.0)                                   # nach fünf Tagen ist der Saft tot
```

Arten: `hlvd`, `mehltau`, `botrytis`, `fusarium`, `pythium`. Mittel gegen Viroid-Reste:
`chlor20`, `chlor10`, `hocl1000`, `milch20` wirken, `virkon2` und `alkohol` kaum. Steht so in den
Versuchen, siehe `PFLANZE.md`.

Das Viroid zeigt sich nur bei etwa jeder dritten Pflanze. Alle anderen sehen gesund aus und geben
es trotzdem weiter. Das ist Absicht.

## Schädlinge

```gdscript
p.bekomme_plage("spinnmilben", 0.03)
p.setze_nuetzlinge("raubmilben", 1.0)
p.behandle("neem")     # wirkt stark, kostet Nützlinge und hinterlässt Rückstand
GrowPlage.druck(p.befall)
```

Arten: `spinnmilben`, `thripse`, `blattlaeuse`, `trauermuecken`, `wurzellaeuse`.
Nützlinge: `raubmilben`, `florfliegen`, `marienkaefer`, `nematoden`.
Jede Art hat ihre eigene Temperaturkurve. Blattläuse brechen über 28 Grad ein, Milben werden bei
29 Grad am schnellsten. Wer dreimal dasselbe spritzt, züchtet Resistenz.

## Haschisch

```gdscript
var beutel := ernte.wasche(500.0, true, 1.0, 3, 1.0)   # Eiswasser, gefrorenes Material
var h = beutel[73]                                     # der 73-µm-Beutel
GrowHasch.trockne(h, 3.0, true)                        # Gefriertrockner
GrowHasch.presse(h, 85.0, 6.0, 4)                      # Flasche mit kochendem Wasser
for tag in 28: GrowHasch.reife(h, 1.0, 22.0, 0.0, 0.4, true)   # täglich öffnen
for monat in 36: GrowHasch.reife(h, 30.0, 18.0, 0.0, 0.1)      # drei Jahre altern
print(GrowHasch.zustand(h))
```

Was dabei zählt: kalt sieben, warm pressen, dunkel und dicht lagern. Die Decarboxylierung rechnet
mit gemessenen Raten, darum wandelt Frenchys Flasche bei 85 Grad in sechs Minuten nur rund 10 %
um. Der Rest kommt über Monate. Licht ist der größte Feind: vier Jahre am Fenster und das THC ist
praktisch vollständig CBN.

## Halle

Ab etwa 400 einzelnen Pflanzen wird es eng. Dann nimmt man Tische:

```gdscript
var tisch := GrowTisch.new()
tisch.sorte = sorte
tisch.zahl = 150          # so viele stehen drauf
tisch.muster_zahl = 4     # so viele werden wirklich gerechnet
halle.add_child(tisch)
tisch.giesse(60.0, 5.9, 1.6)
print(tisch.probleme())   # [{was: "Spinnmilben", stufe: 2, pflanzen: 112}]
var e := tisch.ernte()
```

Gemessen auf einem Kern: 300 Einzelpflanzen rund 40 ms je halber Spielstunde, 1200 rund 160 ms,
20 Tische mit zusammen 3000 Pflanzen rund 12 ms.

## Versuchslabor

```gdscript
var L := GrowLabor.new()
add_child(L)
print(GrowLabor.bericht(L.versuch({
    "sorte": sorte, "tage": 100, "wiederholungen": 20,
    "gruppen": {
        "Kontrolle": {},
        "Mit CO2": {"raum": {"co2": true, "abluft": 1}}}})))

print(GrowLabor.bericht(L.grenzen(sorte)))          # was bringt gerade am meisten
print(GrowLabor.bericht(L.zucht(sorte, "harz", 10, 40, "linie")))
```

Das Labor rechnet mit Wiederholungen, gepaart (dieselbe Genetik in beiden Gruppen), und gibt
Mittelwert, Streuung, Vertrauensbereich und p-Wert aus. Die Uhr des Spiels wird vorher gemerkt und
hinterher zurückgestellt.

**Ehrlich bleiben:** Das Labor sagt, was dieses Modell tut, nicht was die Natur tut. Jeder Bericht
trägt diesen Hinweis. Es ist eine Denkmaschine, kein Messgerät.

## Zeitmaßstab

```gdscript
GrowPflanze.zeitmassstab = 1.0   # Spielzeit: eine Pflanze steht etwa zwei Wochen
GrowPflanze.zeitmassstab = 7.0   # Kalenderzeit: eine 9-Wochen-Sorte blüht neun Wochen
```

## Umstieg von 1.3

- `GrowHasch.trockensieb()` und `waschgang()` haben neue Parameter. `waschgang()` gibt es
  unverändert weiter, `trockensieb()` nicht: Der dritte Parameter ist jetzt die Reife, der vierte
  die Temperatur. Alte Aufrufe anpassen.
- `GrowHasch` gibt jetzt Stücke mit `thca`, `thc`, `cbn`, `aroma`, `reinheit` und `kopf` zurück
  statt nur `gramm` und `qualitaet`. `GrowHasch.sterne()` nimmt beides an.
- `pflanze.behandle()` nimmt jetzt ein Mittel und gibt zurück, wie viel gewirkt hat.
- `pflanze.plage` und `plage_name` gibt es weiter, sie werden aus der Population gefüllt.
- Spielstände aus 1.3 laden. Pflanzen ohne Erbgut rechnen mit ihren alten Phänotyp-Werten weiter,
  gelten als Chemotyp I und nehmen Autoflower aus der Sorte.

## Gut zu wissen

- Eigene Sorte: Rechtsklick im Dateibaum, Neu, Ressource, `GrowSorte`.
- Eigene Pflanzenmodelle: `sichtbar = false` setzen und `wuchs`, `bluete`, `gesund` selbst auswerten.
- 600-Watt-Lampe bei 45 cm verbrennt die Spitzen. Auf 65 bis 75 cm hängen.
- Eigener Shader: `GrowBild.material = func(textur, farbe): return dein_material`.
- Nicht drin: Menüs, Steuerung, Kunden, Polizei. Das bleibt Sache des Spiels.
- Selbsttest: `godot --headless test/test.tscn` im Projekt dieses Frameworks.

---

# Neu in 3.0: der botanische Kern

Eine Pflanze ist keine Zahl mehr, sondern Triebe, Knoten, einzelne Blätter und
einzelne Knospen. Der Ertrag ist die Summe dessen, was wirklich gewachsen ist.
Dazu ein Boden in Litern und Milligramm, Wetter nach Breitengrad und Datum,
Trocknen mit echtem Wassergehalt, Handarbeit am einzelnen Trieb und ein
Profimodus ohne Erklärungen.

Alles Neue steht in **BOTANIK.md**. Kurz:

    var p := GrowPflanze.new()
    p.realismus = GrowPflanze.Realismus.BOTANISCH
    p.standflaeche = 0.25          # m², Topf oder Pflanzabstand

    p.toppe(0)                     # Spitze ab
    p.entlaube(0.3)                # Laub im Schatten runter
    p.binde_runter(-1, 0.85)       # alles flach ins Netz
    p.blatt_bericht()              # jedes Blatt einzeln

Draußen:

    var r := GrowRaum.new()
    r.licht = GrowRaum.Licht.SONNE
    r.wetter = GrowWetter.neu("nl", 130)   # nl, de, es, ma

Die Stufen EINFACH und ECHT laufen unverändert weiter, alte Spielstände auch.


# Neu in 3.1: Fehlerjagd

Behoben, jeder Punkt mit einer Prüfung in `test/jagd.tscn` oder `test/rund.tscn`:

- Mangel bremste das Wachstum nicht. Hydro-Pflanzen verhungerten.
- Trocknen wurde nie fertig und schimmelte fast immer. Gewaschene Blüten waren danach wieder da.
- Sorten blühten viel kürzer als auf der Karte. Karte = Mittelwert der Linie, jetzt genau.
- Keine Männchen im botanischen Modus, und wenn doch, trugen sie Knospen.
- Düngen, Komposttee, Mulch, Umtopfen, Knicken, Schwazzing, Netz und Stecklinge wirkten nicht.
- Abgeschnittene Triebe ließen ihre Seitentriebe in der Luft hängen.
- Verbrennungszeichen gingen nie weg. Überwässern war unmöglich.
- Lichtmesser und Lichtbrand maßen in der Raummitte statt an der Pflanze.
- Lampe tauschen in Räumen mit mehr als vier Lampen änderte das Licht nicht.
- Blattfarben über 1,0 wurden abgeschnitten: Stickstoff- und Eisenmangel sahen gleich aus.
- Tisch, Logbuch und Labor zählten das Frischgewicht als Ertrag.

**Achtung:** Weil die Sortenkarten jetzt stimmen, blühen neue Pflanzen länger als in 2.1 und 3.0.

# Neu in 3.2: Spielzeit für botanische Pflanzen

Ein Spieltag ist ein Tag, die Pflanze wächst darin eine Woche. Gleiche Ernte wie in
Kalenderzeit, nur nach 14 bis 16 Spieltagen. Siehe BOTANIK.md, "Spielzeit oder Kalenderzeit".

# Neu in 3.3: Bedienung

Alle Fenster sind neu gebaut und bekommen ihr Aussehen von einer Stelle.

| Klasse | Wofür |
|---|---|
| `GrowStil` | Farben, Schriften und Bausteine für alle Fenster. Jedes Spiel setzt seinen eigenen. |
| `GrowBrett` | Steckbrett: eine Spalte je Person, gleiche Arbeiten als eine Karte, klicken oder ziehen |
| `GrowEtikett` | Topfschild für die Ich-Ansicht: Sorte, Wasser, Reife, auffälligstes Zeichen |
| `GrowPult` | Vier Werte mit gutem Bereich immer oben, sechs Reiter, feste Größe |
| `GrowLupe` | Erst das Urteil, dann der Grund. Gezeichnet in groben Pixeln (`GrowLupe.KORN = 1.0` für glatt) |

    var s := GrowStil.new()
    s.brett = Color("#143a30")
    s.titelschrift = load("res://assets/schrift/jersey15.ttf")
    GrowStil.setze(s)                     # einmal beim Start, vor dem ersten Fenster

    var brett := GrowBrett.neu(plan)
    brett.mache_selbst.connect(func(aufgaben, minuten): ...)   # Zeit vergehen lassen, dann plan.selbst()

    var raum := GrowRaum.new()
    raum.titel = "Blüte"                  # so heißt der Raum für den Spieler

Neu im Arbeitsplan: `plan.gruppen()` fasst gleiche Arbeiten zusammen ("Blüte, Tisch 1 bis 3"),
`plan.ich` ist der Spieler, `plan.verteile(a, null)` steckt eine Aufgabe zurück.

**Behoben**, geprüft in `test/bedien.tscn`:

- Acht Arten von Aufgaben konnte niemand übernehmen: Toppen, Behandeln, Kranke raus, Tank auffüllen,
  Nährlösung wechseln, Lichtleck, Feuchte und Wärme. Sie blieben liegen, bis die Frist um war.
- Gegossen wurde erst unter 45 % Wasser, geprüft aber nur einmal am Tag. Große Pflanzen vertrockneten
  über Nacht. Jetzt zählt, ob das Wasser bis morgen reicht.
- Ein eingegangener Tisch wurde nie abgeräumt und blockierte seinen Platz für immer. Neue Aufgabe `leeren`.
- „Gießen“ im Pult erreichte nur eine der Musterpflanzen, „Ernten“ tat gar nichts.
- Pflanzen und Arbeit liefen im Pult unten aus dem Bildschirm.
- „Tisch 3“ sagte nicht, in welchem Raum. Der Tagesbericht zählte den Tagesbeginn als Arbeit.
- Verteilt wurde ohne Rücksicht auf die Zeit. Jetzt bekommt niemand mehr als acht Stunden.

**Beim Umstieg beachten:** Aufgabentitel sind kürzer ("Ernten" statt "Abernten"). Wer Texte vergleicht,
nimmt besser `aufgabe.art`. Die Farben `GrowPult.GRUND`, `STUFE` und so weiter gibt es nicht mehr,
sie stehen in `GrowStil`.

# Neu in 3.3.1

- Mangel zeigt sich auch bei Pflanzen der Stufe ECHT an den Blättern, mit den Mangelbildern des
  botanischen Kerns: Stickstoff, Phosphor, Kalium und Magnesium von unten, Eisen und Kalzium von
  oben. Vorher blieb das Blatt grün, weil Vertexfarben über 1,0 abgeschnitten werden.
- `GrowStil`: `kontur` für Tuschelinien, `rahmen` für eigene Fensterrahmen, `titel_mass` für breite Schriften.
