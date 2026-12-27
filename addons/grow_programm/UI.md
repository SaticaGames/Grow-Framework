# UI: Aussehen und Anordnung

Für alle, die das Aussehen vom Grow-Programm gestalten. Die Anordnung steht, das Aussehen ist frei.

## Was du ändern darfst

| Datei | Inhalt | Ändern? |
|---|---|---|
| `prog_aussehen.gd` | Farben, Schrift, Größen, Abstände, Kästen, Knöpfe, Regler, Seitenleiste | Ja, alles |
| `schrift/`, `figuren/`, `harz/` | Schrift und Bilder | Ja, gleiche Dateinamen und Maße |
| `prog_blick.gd` | Bausteine: Kasten, Knopf, Auswahl, Regler, Zeile, Kurve | Nur, wenn `prog_aussehen.gd` nicht reicht |
| `prog_spalten.gd`, `programm.gd` | Spalten, Seitenleiste, Umschalten Handy und PC | Nein |
| `prog_*.gd` (Seiten) | Was wo steht | Nein |
| `grow_*.gd` | Modell, Wissen, Zahlen | Nein |

In den Seiten steht (außer der Schrift über dem 3D-Bild) keine Farbe und keine Schriftgröße. Alles kommt aus `ProgAussehen`.
Die Namen dort bleiben, die Werte sind frei. Neue Werte und Funktionen sind erlaubt.

## So ist der PC aufgebaut

    +------------+---------------------------------------------+
    | Leiste     | Titel                                       |
    | 250 breit  | Kasten      Kasten      Kasten              |
    |            | Kasten      Kasten                          |
    +------------+---------------------------------------------+

- Bezugsgröße 1760 x 990 Einheiten, das Fenster vergrößert alles gleichmäßig.
- Links stehen immer alle 13 Seiten in vier Gruppen, dazu die eigenen Pflanzen.
- Schmal oder hochkant gilt die Handy-Anordnung: 540 breit, eine Spalte, Leiste unten.
- Kästen verteilen sich auf ein bis drei Spalten, je nach Platz.

| Seite | Links | Rechts |
|---|---|---|
| Übersicht | alle Pflanzen als Kästen | |
| Eine Pflanze | Plan, Heute, Eintragen | Kurven, Einträge |
| Was hat sie? | Zeichen oder Frage | Pflanze, Vermutungen |
| Wie lange noch? | Angaben | Antwort |
| Soll ich ...? | Fragen | Antwort und Angaben |
| Wissen | Suche und Gebiete | Einträge |
| Harzbuch | Sammlung in Reihen, ein Stück: Bild | Daten |
| Rechner | drei Spalten | |
| Zelt | Zelt oder Pflanze in 3D mit den Knöpfen Zelt, Nah, Oben, Zeitleiste, Spulknöpfe | Reiter und Kästen |
| Auswertung | welcher Grow, Vergleich, Tag | Kennzahlen, Text, 13 Diagramme |
| Chemie | drei Spalten: Molekül, Reaktionen, Atome | |
| Grow-Berichte | Balduin, Aufbau, Ernte | Wochen |
| Versuch, Zucht | Einstellungen | Ergebnis |

## Stile

In der Übersicht unten wählt man das Aussehen: `nacht` (Standard), `tag` oder `geraet`. Alle drei stehen in
`ProgAussehen.STILE`. Ein weiterer Stil ist ein weiterer Eintrag mit denselben Namen, der Knopf dafür kommt
von selbst. Gespeichert wird die Wahl in `user://programm.json` unter `stil`.

Beim Wechsel baut `programm.gd` alle Seiten mit denselben Daten neu auf. Die Pflanze im Zelt zieht um
(`ProgPflanze.abgeben`). Farben sind deshalb `static var`: In Seiten nie eine Farbe in `const` festhalten.

- `GELB`: Ergebnis, bald fällig. `ROT`: dringend oder Fehler. `GRUEN`: gut oder erledigt. `BLAU`: Vergleichswert.
  Diese vier sind Schriftfarben und brauchen auf `GRUND` und `FELD` mindestens 4,5 zu 1.
- `LEISE`: Nebentext und Quellen.
- `WICHTIG`: der wichtigste Knopf, er ragt heraus. `WAHL`: gewählt, eingedrückt.
- `K_BLUETE`, `K_BLATT`, `K_STIEL`, `K_WURZEL`: in Kurven und Anteilen überall gleich. Die Kurven liegen auf
  `EINGABE`. Die vier sind je Stil ausgerechnet, damit auch Leute mit Rot-Grün-Schwäche sie trennen können
  (Abstand in OKLab mindestens 15, Kontrast mindestens 3 zu 1). Neue Werte bitte genauso prüfen.
- In Diagrammen trägt nie der Text die Farbe, sondern ein Kästchen daneben. Durchgezogen ist der gewählte
  Grow, gestrichelt der Vergleich.
- `BILDER`: die Symbole der Leisten als 12 x 12 Pixel, `#` ist gesetzt.

## Regeln

- Am Handy bleiben Knöpfe mindestens 58 Einheiten hoch (`H_KNOPF`, erster Wert), sonst trifft der Finger daneben.
- Deutsche Wörter sind lang. Prüfe „Runterbinden“, „Kaliummangel“ und „Bleich unter der Lampe“.
- Der Pixelschrift fehlen µ und ². Die kommen aus einer Ersatzschrift und sitzen etwas tiefer. Eine neue Schrift sollte beide haben.
- Der Hinweis „simuliert“ und die Quellen bleiben lesbar.
- Keine Marken, keine Shops, keine Aussagen zur Wirkung.
- Nichts aus dem Internet laden. Das Programm läuft ohne Netz.

## Ansehen und prüfen

    godot --headless --import
    godot --resolution 1600x900 test/bilder_pc.tscn          # 30 Bilder nach /tmp/b/pc
    godot --resolution 1600x900 test/bilder_pc.tscn -- zelt  # nur eine Gruppe
    godot --resolution 540x960 test/bilder.tscn              # Handy, nach /tmp/b
    godot --headless test/pc.tscn                            # muss mit 0 Fehler enden
    godot --resolution 1600x900 test/bilder_stil.tscn        # Zelt und Auswertung in allen Stilen, nach /tmp/s
    godot --resolution 1600x900 test/stil.tscn               # wechselt den Stil per Klick, Bilder nach /tmp/s

Gruppen: `tagebuch hilfe wissen rechner zelt auswertung labor`.

Arbeite auf einem eigenen Zweig (`ui`), der von `ausbau` abgeht. So kommen sich Aussehen und
Inhalt nicht in die Quere.

## Neu in 4.7: Zelt und mehrere Pflanzen

- `GrowZelt` (im Framework) ist das 3D-Modell von Zelt und Raum. Farben stehen oben in der Datei als Konstanten.
- `ProgKammer.zeige("zelt" / "nah" / "oben")` wechselt die Ansicht, `blick_zelt()` setzt Kamera und Licht.
- `ProgGrundriss` malt das Zelt von oben (Töpfe, Lampen, Tür) in den Farben des Stils, zum Antippen.
- `ProgVorschau` zeigt das leere Zelt mit einer Figur von 1,75 m. Gemalt wird nur, wenn sich etwas ändert.
- `ProgEigenart` baut den Kasten mit den Hormonen und Enzymen, im Zelt und auf der Seite Chemie.
- Die acht Bilder zum Auswählen liegen in `zelte/` und kommen aus `test/zelt_symbole.tscn`. Nach Änderungen an
  `GrowZelt` neu malen lassen.
- Bilder zum Prüfen: `test/bilder_pc.tscn -- anbau`
