# Grow Framework

Anbau, Zucht und Haschisch als Addon für Godot 4.3 oder neuer. Jede Pflanze besteht aus einzelnen
Trieben, Blättern und Knospen und wächst aus ihrem eigenen Licht, Wasser und Futter. Der Kern ist
an veröffentlichten Versuchen geeicht. Von Satica.

## Das Programm

F5 startet `programm.tscn`. Sechs Seiten, alles auf dem Gerät, ohne KI, ohne Internet, ohne Konto:

| Seite | Was sie kann |
|---|---|
| Tagebuch | Echte Pflanzen eintragen, Fotos, was heute ansteht, laufender Plan bei Problemen, Ernten vergleichen |
| Hilfe | Was hat sie? Dann ein Plan mit Terminen und Nachkontrolle, und im Modell: Was bringt es, jetzt zu handeln? Wie lange noch? Soll ich toppen, entlauben, umstellen, spülen ...? |
| Wissen | 125 Einträge zum Suchen, bei jedem steht, wie sicher er ist. Dazu das Harzbuch: 32 Hasch-Arten und die eigene Sammlung |
| Rechner | Licht, Lampe, Luft, Strom, Dünger, Ablaufwasser, Trocknen, Kalender, was erlaubt ist |
| Zelt | Zelt oder Raum in eigener Größe aufstellen, 1 bis 16 Pflanzen hinein, jede ein eigenes Korn und einzeln gerechnet. Zu sehen in 3D von vorn, von nahem und von oben. Eingreifen, mit LST oder Scrog-Netz formen, Blatt und Blüte, Duft, Schädlinge. Vor- und zurückspulen, in der Vergangenheit etwas ändern und von dort neu wachsen lassen |
| Auswertung | Ein simulierter Grow, auch mit mehreren Pflanzen, in 13 Diagrammen, was gebremst hat, Vergleich mit einem anderen Grow, Tabelle für Excel |
| Chemie | Was diese Pflanze von ihren Geschwistern unterscheidet (Auxin, Gibberellin, RuBisCO und mehr). Jede Reaktion mit Gleichung, 32 Moleküle zum Drehen, Atome zählen: Keins geht verloren. Harz erhitzen |
| Labor | Grow-Berichte simulieren, echte Grows von Freunden eintragen und nachbauen, zwei Gruppen gegeneinander testen, Sorten kreuzen und auslesen |

Am PC stehen alle Seiten in einer Leiste links, der Inhalt in bis zu drei Spalten. Esc geht zurück,
Strg+F springt in die Suche, F11 macht das Bild voll. Am Handy bleibt es eine Spalte mit Leiste unten.
Das Aussehen steht in einer Datei, Anleitung: [UI.md](addons/grow_programm/UI.md)

Die Webseite dazu liegt in `web/index.html` und `web/reel.js` (Fotos, Sicherung, geteilter Motor).

## Einbauen

1. `addons/grow_framework` ins eigene Projekt kopieren.
2. Projekteinstellungen, Plugins: "Grow Framework" einschalten.

Anleitung: [LIES_MICH.md](addons/grow_framework/LIES_MICH.md) ·
Pflanzenkern und wie gut er stimmt: [BOTANIK.md](addons/grow_framework/BOTANIK.md) ·
Recherche mit Quellen: [PFLANZE.md](addons/grow_framework/PFLANZE.md)

## Filme machen

`addons/grow_film` nimmt kurze Videos im Hochformat (1080 × 1920) auf.

| Szene | Thema | Länge |
|---|---|---|
| `filme/licht.tscn` | Doppelt so viel Licht, doppelter Ertrag? | 45 s |
| `filme/duenger.tscn` | Doppelt so viel Dünger, mehr Ertrag? | 24 s |
| `filme/zelt.tscn` | Wo kommt das Licht im Zelt an? | 21 s |
| `filme/hasch.tscn` | Wie Hasch entsteht | 21 s |
| `filme/ernte.tscn` | Wann ist sie reif? | 22 s |
| `filme/bericht.tscn` | Balduin Knaster baut an, macht Fehler und erntet. Jede Nummer ist ein anderer Film | 20 bis 30 s |
| `filme/lst.tscn`, `filme/scrog.tscn` | Dasselbe über Herunterbinden und das Netz | 25 s |

1. Szene öffnen und im Inspektor Werte ändern. Bei Licht und Dünger stehen sie in `vorlagen/`.
2. Oben rechts die Filmklappe (Movie Maker) einschalten und F6 drücken.
3. In `ausgabe/` liegen dann `reel.avi` ohne Ton und die Texte zum Posten. Jede Aufnahme
   überschreibt die vorige AVI.

Licht, Dünger und Zelt sind gerechnet. Hasch ist eine vereinfachte Erklärung, bei der Ernte sind die
Kurven ein Modell.

## Grow-Berichte

Im Programm macht der Knopf **Reel machen** aus jedem Bericht ein fertiges Video im Hochformat, im Browser als MP4.
Mit Editor geht es wie bisher über `filme/bericht.tscn`.

`GrowBericht` würfelt einen Grower mit Zelt, Lampe, Erfahrung und Fehlern, `GrowLauf` rechnet seine
Pflanze Stunde für Stunde. Vorlage für den Aufbau sind Grow-Tagebücher, die Zahlen zum Abgleich
kommen aus Befragungen (`GrowDaten`, mit Quellen). Es sind keine Berichte, Texte oder Bilder von
GrowDiaries oder anderen Seiten enthalten.

400 simulierte Grows ergeben 41 g je Pflanze (Median). Befragungen nennen 35 g für Deutschland
drinnen mit Lampe und 54 g in 18 Ländern. Zeltgrößen, Lampen und Fehlerhäufigkeit sind geschätzt.

Gute Nummern für einen Film findet `godot --headless test/bericht_suche.tscn -- 1000 1200 teuer`.
Der Hinweis "Simulierter Grow" im Bild soll bleiben.

## Tests

```
godot --headless test/jagd.tscn        # Pflanze gegen Versuche
godot --headless test/plage.tscn       # Schädlinge gegen gemessene Raten
godot --headless test/terpene.tscn     # Terpene
godot --headless test/wissen.tscn      # Suche, Diagnose, Rechner
godot --headless test/hilfe.tscn       # Tagebuch, Wie lange noch, Soll ich
godot --headless test/spulen.tscn      # Zurückspulen und Auswertung
godot --headless test/form.tscn        # Biegen, Schnüre, Netz
godot --headless test/chemie.tscn      # jede Gleichung, jedes Atom über einen ganzen Grow
godot --headless test/bericht.tscn     # Berichte, Problemlöser, echte Grows, Harzbuch
godot --headless test/programm.tscn    # jede Sorte bis zur Ernte, jede Seite
```

Vergleicht das Modell mit den Versuchen und sucht nach bekannten Fehlern.

## Ehrlich bleiben

Das ist ein Modell, kein Messgerät und keine Anbauberatung. Was gemessen, was Praxis und was
geschätzt ist, steht in PFLANZE.md an jeder Zahl.

Schrift: Jersey 15, SIL Open Font License, siehe `schrift/OFL.txt`.
