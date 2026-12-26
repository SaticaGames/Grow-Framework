class_name FilmVergleich
extends Resource
# Vorlage "Vergleich": zwei gleiche Pflanzen, nur das Licht ist verschieden.
# Voreingestellt ist der Aufbau eines echten Versuchs (Rodriguez-Morrison u.a. 2021), an dem
# das Framework geeicht ist: Stecklinge, 14 Tage bewurzelt, 0,09 m² je Pflanze, 14 Tage Wachstum, 81 Tage Blüte.
# Alles hier lässt sich im Inspektor ändern.

@export_group("Versuch")
## Licht an der linken Pflanze, in µmol/m²/s (PPFD)
@export_range(200, 1700, 50) var licht_links := 600.0
## Licht an der rechten Pflanze
@export_range(200, 1700, 50) var licht_rechts := 1200.0
@export var sorte: GrowSorte
## Wie ertragreich die Sorte im dichten Bestand ist. 1 = Eichstudie, 2 bis 3 = Profisorten
@export_range(0.5, 3.5, 0.05) var bestand := 1.0
## Statt Erde ein belüfteter Tank, wie in vielen Versuchen
@export var hydro := false
@export var topf_liter := 6.0
## Tage mit 18 Stunden Licht, bevor auf 12 Stunden umgestellt wird
@export_range(7, 60) var veg_tage := 14
## Licht im Wachstum, für beide Seiten gleich. 0 heißt: schon im Wachstum verschieden
@export var licht_wachstum := 425.0
## Tage von der Umstellung bis zur Ernte
@export_range(45, 100) var bluete_tage := 81
## Start als bewurzelter Steckling statt als Samen
@export var steckling := true
## Tage zum Bewurzeln vor Tag 0, bei schwachem Licht
@export_range(0, 21) var bewurzeln := 14
## Platz je Pflanze in m²
@export var flaeche := 0.09
## Andere Zahl, andere Pflanze. Beide Seiten bekommen immer dieselbe.
@export var saat := 77
## So viele Pflanzenpaare laufen im Hintergrund mit. Ihr Mittelwert steht am Ende im Bild
@export_range(3, 40) var paare := 12
@export_group("Film")
## Wie lange der Zeitraffer dauert
@export_range(8, 60) var zeitraffer_sekunden := 17.0
## 3 ist grob wie im Spiel, 2 ist feiner
@export_range(1, 4) var pixel := 2
## Kleiner Name im Bild, z.B. dein Instagram-Name. Leer: nichts
@export var name_im_bild := ""
@export_group("Eigene Texte (leer = automatisch)")
@export var haken_oben := ""
@export var haken_unten := ""
