# Grow Framework

Anbau, Zucht und Haschisch als Addon für Godot 4.3 oder neuer. Jede Pflanze besteht aus einzelnen
Trieben, Blättern und Knospen und wächst aus ihrem eigenen Licht, Wasser und Futter. Der Kern ist
an veröffentlichten Versuchen geeicht. Von Satica.

## Das Programm

F5 startet `programm.tscn`. Sechs Seiten, alles auf dem Gerät, ohne KI, ohne Internet, ohne Konto:

| Seite | Was sie kann |
|---|---|
| Pflanze | Wachsen lassen, eingreifen, Blatt und Blüte, Duft, Schädlinge, Verlauf, Trocknen |
| Diagnose | Fragt gezielt nach und rechnet aus, was am besten passt |
| Wissen | 100 Einträge zum Suchen, bei jedem steht, wie sicher er ist |
| Rechner | Licht, Luft, Strom, Dünger, Trocknen, Kalender, was erlaubt ist |
| Versuch | Zwei Gruppen gegeneinander, mit Prüfung auf Zufall |
| Zucht | Kreuzen, bis 200 Samen auslesen, die beste behalten |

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

1. Szene öffnen und im Inspektor Werte ändern. Bei Licht und Dünger stehen sie in `vorlagen/`.
2. Oben rechts die Filmklappe (Movie Maker) einschalten und F6 drücken.
3. In `ausgabe/` liegen dann `reel.avi` ohne Ton und die Texte zum Posten. Jede Aufnahme
   überschreibt die vorige AVI.

Licht, Dünger und Zelt sind gerechnet. Hasch ist eine vereinfachte Erklärung, bei der Ernte sind die
Kurven ein Modell.

## Tests

```
godot --headless test/jagd.tscn        # Pflanze gegen Versuche
godot --headless test/plage.tscn       # Schädlinge gegen gemessene Raten
godot --headless test/terpene.tscn     # Terpene
godot --headless test/wissen.tscn      # Suche, Diagnose, Rechner
godot --headless test/programm.tscn    # jede Sorte bis zur Ernte, jede Seite
```

Vergleicht das Modell mit den Versuchen und sucht nach bekannten Fehlern.

## Ehrlich bleiben

Das ist ein Modell, kein Messgerät und keine Anbauberatung. Was gemessen, was Praxis und was
geschätzt ist, steht in PFLANZE.md an jeder Zahl.

Schrift: Jersey 15, SIL Open Font License, siehe `schrift/OFL.txt`.
