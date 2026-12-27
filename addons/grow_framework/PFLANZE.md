# Wie eine Cannabispflanze wirklich funktioniert

Grundlage für das Grow Framework 2.0. Alles hier ist Recherche für ein Spiel, keine Anbauberatung.

Ich kennzeichne jede Zahl:
**[gemessen]** steht in einer Studie, **[Praxis]** kommt von Leuten, die es beruflich machen,
**[Spielwert]** habe ich gewählt, damit es sich gut spielt, **[unsicher]** heißt: streiten sich die Fachleute.

---

## 1 Licht

- Der Ertrag steigt **fast gerade mit dem Licht**, und zwar bis mindestens 1800 µmol/m²/s an der
  Krone. Das Blatt selbst ist schon weit darunter satt, die ganze Pflanze aber nicht, weil unten
  immer noch Blätter im Schatten sitzen. **[gemessen]** (Rodriguez-Morrison, Llewellyn, Zheng 2021)
- Darum ist die Faustregel „1 % mehr Licht, 1 % mehr Ertrag" nur unten herum richtig.
- **UV bringt nichts Messbares.** Mehrere Versuche fanden 3 bis 13 % mehr Cannabinoide, aber
  statistisch nicht abgesichert, bei der höchsten Dosis sank sogar der Ertrag. **[gemessen]**
  (Westmoreland, Kusuma, Bugbee 2023; Rodriguez-Morrison 2022). Die alte UV-B-Studie von 1987
  fand bei Faserhanf gar keinen Effekt und nannte das Ergebnis selbst „zweifelhaft". **[unsicher]**
- Mehr Blau kostet Ertrag und bringt keine höheren Cannabinoidwerte. **[gemessen]** (Westmoreland 2021)
- Ertrag in einem guten Indoor-Betrieb: 500 bis 750 g pro m², das sind 0,22 bis 0,36 g je Mol
  Licht. **[gemessen]** (Westmoreland 2021)

Im Framework: `GrowBiologie.ertrag_licht()` ist eine Gerade bis 1800 µmol. `GrowRaum.ppfd()`
rechnet jede Lampe als Lambert-Strahler mit Abstandsquadrat, dazu einen Anteil für das, was von
Wänden zurückkommt: im Zelt viel, in der Halle fast nichts.

## 2 Temperatur, CO2 und Luft

- 25 bis 30 °C und etwa 1500 µmol sind für die Photosynthese am besten. **[gemessen]** (Chandra 2011)
- 750 ppm CO2 steigert die Photosynthese um etwa 50 %, senkt aber die Verdunstung um 29 % und die
  Spaltöffnungen um 42 %. **[gemessen]** (Chandra 2013)
- **Hohe Lufttemperatur drückt die Cannabinoide**, je nach Sorte um 20 bis 30 %, und beim Ertrag
  reagiert nicht jede Sorte gleich. **[gemessen]**
- Zu feuchte Luft (VPD zu niedrig) verzögert die Blüte und senkt die Cannabinoidwerte deutlich.
  **[gemessen]** (Colorado State 2025)
- Niedrige Temperatur am Ende der Blüte kann bei manchen Sorten die Werte heben. **[gemessen]**,
  aber sortenabhängig, also **[unsicher]** als allgemeiner Rat.

## 3 Wasser, Wurzeln, Nahrung

- Mehr Phosphor als 25 mg/l in der Wurzelzone bringt nichts außer Phosphor im Abwasser.
  **[gemessen]** (Westmoreland, Bugbee 2022)
- Kalzium wandert nur mit dem Wasserstrom. Steht die Luft oder ist sie zu feucht, zieht die Pflanze
  kein Wasser und bekommt Kalziummangel, obwohl genug da ist. **[Praxis, biologisch gesichert]**
- Stickstoff, Phosphor, Kalium und Magnesium sind beweglich: Die Pflanze holt sie aus alten
  Blättern, darum fängt der Mangel unten an. Kalzium und Eisen sind unbeweglich, darum fängt der
  Mangel oben an. **[gesichert]**

Im Framework: `GrowBiologie.STOFFE` hat je Nährstoff eine eigene pH-Kurve und merkt sich, was in
der Pflanze gespeichert ist. `fehlt()` sagt, was gerade am meisten fehlt, `zeichen()` sagt, was man
davon sieht.

## 4 Blüte und Tageslänge

- Cannabis ist eine Kurztagpflanze. Entscheidend ist die **längste ununterbrochene Nacht**, nicht
  die Summe der Lichtstunden. **[gesichert]**
- „Autoflower" ist ein **einzelner rezessiver Genort** (Autoflower1, auf Chromosom 1). Kreuzt man
  Autoflower mit photoperiodisch, ist die ganze F1 photoperiodisch, und in der F2 spalten etwa
  25 % wieder als Autoflower auf. **[gemessen]** (Toth, Stack, Carlson, Smart 2022; Patent US 12002546)
- Daneben gibt es einen zweiten großen Genort für Frühreife (Early1). **[gemessen]**

Im Framework: `GrowSchaltuhr.nacht()` sucht die längste Nacht. Autoflower sitzt im Erbgut
(`GrowGenetik` Genort A), nicht in der Sorte. Fällt der Strom aus, meldet der Raum ehrlich
0 Stunden Tag, und die Pflanzen fangen an zu blühen. (Das war in 1.3 ein Fehler.)

## 5 Harzdrüsen

- Die Köpfe wachsen bis Woche 8 der Blüte. Ab etwa Woche 5 fangen die ersten an zu platzen und
  abzufallen. **[gemessen]** (Punja 2023)
- Die Farbe geht von klar über milchig nach bernsteinfarben, zusammen mit einem UV-Leuchten, das
  mit der Reife nachlässt. **[gemessen]**
- Auf der **Unterseite** der Blütenblätter sitzen mehr gestielte Köpfe als oben. **[gemessen]**
- Beim Trocknen verändert sich die Form der Köpfe. **[gemessen]**
- Typische Kopfgröße etwa 40 bis 110 µm. **[gemessen]**, Verteilung im Framework **[Spielwert]**

## 6 Krankheiten, besonders das Viroid

Das Hop Latent Viroid ist das größte Problem der Branche und im Spiel der Gegner, den man nicht
sieht.

- 2021 waren in einer Erhebung etwa **90 % der kalifornischen Betriebe** betroffen, und in jedem
  Betrieb zeigten etwa 30 % der Pflanzen Zeichen. Von fast 16.000 Proben in Kanada waren 26 %
  positiv. **[gemessen]** (Oregon State Extension 2024)
- **Wie es wandert** (alles **[gemessen]**, Punja u. a. 2025):
  - Stecklinge von einer befallenen Mutter: bis 100 % innerhalb von vier Wochen
  - Wurzelkontakt im Kloner oder auf dem Flutbrett: nach zwei Wochen angesteckt
  - Samen: alle 16 geprüften Samen positiv, bei einer Kreuzung bis 100 % der Sämlinge
  - Pollen und Staubbeutel: nachgewiesen, ohne Zahl
  - Saft auf Werkzeug: 5 bis 7 Tage ansteckend, getrocknetes Blatt noch vier Wochen nachweisbar
  - Von Blatt zu Blatt durch Berührung: **nicht** nachgewiesen
- **Was hilft** (**[gemessen]**): Chlorbleiche 10 bis 20 % in 1 bis 2 Minuten, hypochlorige Säure
  1000 ppm in 1 Minute, Magermilchpulver 20 % nach 20 Minuten. **Virkon 2 % wirkt im Saft nicht.**
  Alkohol ist schwach. Auf ganzen Blättern und Wurzeln half in zwei Minuten gar nichts.
- **Meristemkultur** ist der einzige Weg, eine Linie zu retten: 91 Meristeme, 40,7 % sauber, je nach
  Sorte zwischen 0 und 100 %. **[gemessen]** Dauer etwa ein halbes Jahr. **[Praxis]**
- Schaden: kurze Internodien, brüchige Zweige, kleinere und lockerere Blüten, **weniger und
  kleinere Harzköpfe**. **[gemessen]** Die oft genannten 50 bis 70 % THC-Verlust stammen aus
  Branchenblättern, nicht aus einer Studie. **[unsicher]** Das Framework rechnet mit 35 % THC- und
  42 % Ertragsverlust bei voller Stärke. **[Spielwert]**

Weitere Krankheiten, alle **[gemessen]** als Hauptprobleme im Gewächshaus (Punja 2021, Buirs 2024):
Wurzelfäule durch Fusarium und Pythium, Knospenfäule durch Botrytis, echter Mehltau
(Golovinomyces ambrosiae).

- Gegen Mehltau gibt es **echte Resistenzgene**: PM1 und PM2, jeweils ein einzelner **dominanter**
  Genort. **[gemessen]** (Mihalyov, Garfinkel 2021; Seifi u. a. 2025) Darum sitzt im Framework
  Mehltaufestigkeit als dominanter Genort M im Erbgut.

## 7 Schädlinge

- Spinnmilben sind indoor der Hauptschädling, im Freiland kaum. Sie mögen es warm und trocken.
  **[gemessen]** (Colorado State)
- Die Hanfblattlaus vermehrt sich am besten bei 20 bis 25 °C: etwa 25 Tage Leben, davon 15 Tage
  Vermehrung, 54 bis 112 Junge je Weibchen. **Bei 28 °C bricht sie ein.** **[gemessen]** (Insects 2021)
- Raubmilben arbeiten am besten zwischen 20 und 30 °C, weil sie sich dort schneller entwickeln als
  ihre Beute. **[gemessen]** (Cloyd)
- Wer immer dasselbe spritzt, züchtet sich Resistenzen heran. **[gesichert]**

Im Framework: `GrowPlage` rechnet Tiere und Eier getrennt, mit einer Temperaturkurve je Art, mit
Wanderung auf Nachbarpflanzen, mit Nützlingen, die selbst verhungern, und mit Resistenz.

## 8 Haschisch

Hier gibt es wenig Forschung und viel Handwerk. Das meiste stammt von Frenchy Cannoli, der bei
marokkanischen Meistern gelernt und sein Wissen offen weitergegeben hat.

- **Ungepresstes Harz ist noch kein Haschisch.** Erst Hitze und Druck lassen die Köpfe platzen,
  und der ganze Zellinhalt wird Teil des Produkts. Frenchys Vergleich: Trauben sind noch kein Wein.
  **[Praxis]**
- **Sieben immer kalt**, pressen mit Hitze: 80 bis 90 °C, Harz in Pflanzenzellophan, mit einer
  Glasflasche voll kochendem Wasser rollen, 3 bis 5 Mal falten und neu rollen. **[Praxis]**
- **Reifen**: nach dem Pressen die Rolle 3 bis 4 Wochen täglich einmal öffnen, danach kleiner
  Behälter mit wenig Luft. Beim Curing: mindestens drei Monate, die ersten drei Monate um 32 °C,
  luftdicht, jeden zweiten Tag öffnen, kein Plastik. **[Praxis]**
- **Altern**: 3 bis 5 Jahre sind üblich, bis zu 12 Jahre kommen vor. Frenchy sagt selbst, dass es
  dazu kaum wissenschaftliche Daten gibt. **[unsicher]**
- Beim Reifen baut sich Chlorophyll ab, und der Geruch wird klarer und tiefer. **[Praxis]**

Dazu passen die gemessenen Zahlen:

- **Decarboxylierung von THCA zu THC** verläuft erster Ordnung. Gemessene Raten: 0,18·10⁻³/s bei
  80 °C, 0,66·10⁻³/s bei 95 °C, 1,83·10⁻³/s bei 110 °C, Aktivierungsenergie 88 kJ/mol.
  **[gemessen]** (Wang u. a. 2016) CBDA und CBGA sind nur etwa halb so schnell.
  → Daraus folgt: Frenchys Flasche mit 85 °C für ein paar Minuten decarbt nur rund 10 %. Das ist
  kein Mangel, sondern Absicht: Der Rest kommt über Monate beim Reifen.
- **THC zerfällt zu CBN.** Nach vier Jahren bei Zimmertemperatur im Licht oder im Dunkeln war
  praktisch das gesamte THC abgebaut, der Verlauf passt zu einer Kurve erster Ordnung. Kühl und
  dunkel hält deutlich besser. **[gemessen]** (Zamengo u. a. 2019)
- Licht ist der größte Einzelfaktor, stärker als Wärme. Gut verschlossenes Harz hält ein bis zwei
  Jahre im Dunkeln bei Zimmertemperatur. **[gemessen]** (Fairbairn 1976)
- Die Harzköpfe selbst sind „gut gefüllte, gut verschlossene Döschen": Wer sie nicht zerstört,
  verliert weniger. **[gemessen]** (Fairbairn 1976) Darum altert gepresstes Haschisch im Framework
  schneller als loses Harz.
- Terpene verlieren sich unter allen Lagerbedingungen schnell, am besten hält noch 4 °C.
  **[gemessen]** (Milay u. a. 2020)

## 9 Chemotypen und Vererbung

- Das Verhältnis THC zu CBD hängt an **einem einzigen Genort B** mit zwei kodominanten Allelen:
  B_T macht THCA-Synthase, B_D macht CBDA-Synthase. T/T ist Typ I, T/D ist Typ II, D/D ist Typ III.
  Ein kaputtes Allel führt zu Typ IV mit CBG. **[gemessen]** (de Meijer 2003, viele Bestätigungen)
- In der F2 spaltet es sauber 1:2:1 auf. **[gemessen]**
- Ob dahinter wirklich nur ein Genort sitzt oder mehrere gekoppelte, ist nicht abschließend
  geklärt. **[unsicher]** (Weiblen 2015)
- Die kleinen Merkmale wie Ertrag, Harzmenge und Geruch sind **polygen**: viele Genorte mit je
  kleinem Beitrag. Darum streut eine F2 stärker als eine F1, und darum flacht Auslese nach wenigen
  Generationen ab.
- Inzucht deckt rezessive Erblasten auf und kostet Kraft, die Kreuzung zweier getrennter Linien
  bringt sie wieder zum Verschwinden (Heterosis). **[für Nutzpflanzen allgemein gesichert]**, für
  Cannabis wenig publiziert **[unsicher]**

## 10 Was niemand weiß

Das ist der Teil, für den das Versuchslabor (`GrowLabor`) da ist. Diese Fragen sind offen, weil
Cannabisforschung jahrzehntelang verboten war:

1. Welches Licht und welches Spektrum jede einzelne Sorte wirklich will.
2. Ob Spülen vor der Ernte irgendetwas bringt. Die vorhandenen Versuche sagen: kaum.
3. Wann genau der beste Erntezeitpunkt ist, und ob Trichomfarbe dafür überhaupt taugt.
4. Was Entlauben wirklich bringt.
5. Was beim Altern von Haschisch chemisch passiert, außer dass THC zu CBN wird.
6. Wie groß der Schaden durch das Viroid bei Ertrag und Terpenen genau ist.
7. Welche Rolle die Mikroben an den Wurzeln spielen.

**Wichtig:** Das Labor beantwortet diese Fragen nicht. Es sagt nur, was in diesem Modell
herauskommt. Wenn das Modell falsch liegt, liegt das Ergebnis falsch. Was das Labor kann:
Versuche zeigen, die in echt unbezahlbar wären, etwa 200 gleiche Pflanzen unter zwei Bedingungen,
zwölf Generationen Zucht oder zwanzig Jahre Reifung, und dabei ehrlich mit Streuung, Vertrauens-
bereich und p-Wert rechnen. Es ist eine Denkmaschine, kein Messgerät.

## 11 Biegen, Schwerkraft, Netz

- Ein Trieb richtet sich nicht nur nach der Schwerkraft. Er spürt auch seine eigene Krümmung und streckt sich
  wieder gerade. Das Modell mit beidem beschrieb 11 Pflanzenarten gut (gemessen, Cannabis war nicht dabei) [36].
- Ein Trieb hält die unteren nur klein, solange er senkrecht oben steht. Legt man ihn flach, übernimmt ein anderer
  die Führung (gemessen an Obstbäumen) [37]. Biegt man die Prunkwinde herunter, treibt die Knospe am höchsten Punkt
  des Bogens aus, und zwar nur, wenn die Pflanze die Schwerkraft spürt [38].
- Toppen brachte in einem Versuch mit einer CBD-Sorte 18,5 statt 16,3 g Blüte je Pflanze. Beim CBD insgesamt war der
  Unterschied nicht sicher [39].
- Zu LST und Scrog haben wir keinen Versuch mit unbehandelten Pflanzen zum Vergleich gefunden. In Neuseeland zog
  man 18 Pflanzen im Scrog-Netz, im Schnitt 687 g je Pflanze [40]. Wie viel Platz jede hatte, steht nicht im Abstract.
- Geschätzt: wie schnell ein Cannabistrieb aufsteht, wie steif er in welchem Alter ist, 70 % Netz als Zeitpunkt
  zum Umstellen (Faustregel aus der Praxis).

## 12 Chemie

- Atommassen: IUPAC. Avogadro-Zahl: seit 2019 exakt festgelegt. Damit sind Molmassen und Gleichungen gesichert.
- Wie viel Zucker ein Stoff kostet, folgt aus den Elektronen darin. Harz ist teuer: 1 g CBGA braucht 2,3 g Zucker.
- RuBisCO bindet manchmal Sauerstoff statt CO2. Wie oft, hängt an Temperatur und CO2 [41]. Bei 25 Grad und normaler
  Luft gehen so im Modell rund 15 % der Fotosynthese verloren.
- Stickstoff, Kalzium und Magnesium sammeln sich im Blatt mehr als in Wurzel und Stängel [42]. Im Laub stecken 1,1 bis
  2,1 % Cannabinoide, in der Blüte 15,8 bis 20,4 % [43].
- Aus THCA wird THC: Raten bei 80, 95 und 110 Grad gemessen [23]. Für Zimmertemperatur ist es geschätzt.
- Geschätzt: Holzstoff, Fett, Saft je Organ, Blattgrün je Fläche, Aufteilung der übrigen Nährstoffe.

---

## Quellen

Licht, Klima, Nährstoffe
1. Rodriguez-Morrison, Llewellyn, Zheng 2021, Lichtstärke und Ertrag, https://pmc.ncbi.nlm.nih.gov/articles/PMC8144505
2. Rodriguez-Morrison u. a. 2022, Licht und UV, https://pmc.ncbi.nlm.nih.gov/articles/PMC9551646
3. Westmoreland, Kusuma, Bugbee 2021, Blauanteil und Ertrag, https://pmc.ncbi.nlm.nih.gov/articles/PMC7987162
4. Westmoreland, Kusuma, Bugbee 2023, UV-Photonen, https://pmc.ncbi.nlm.nih.gov/articles/PMC10452874
5. Westmoreland 2024, Dissertation zu Spektrum, Phosphor, Temperatur, CO2, https://digitalcommons.usu.edu/etd2023/243
6. Chandra u. a. 2011 und 2013, Photosynthese und CO2, https://pmc.ncbi.nlm.nih.gov/articles/PMC3550641 und PMC3550578
7. Colorado State 2025, Luftfeuchte und Cannabinoide, https://www.frontiersin.org/articles/10.3389/fpls.2025.1678142/full
8. Backer u. a. 2019, Meta-Analyse zum Ertrag, https://pmc.ncbi.nlm.nih.gov/articles/PMC6491815

Krankheiten
9. Punja u. a. 2025, Übertragung und Bekämpfung von HLVd, https://pmc.ncbi.nlm.nih.gov/articles/PMC11902214
10. Adkar-Purushothama u. a. 2023, Übersicht HLVd, https://pmc.ncbi.nlm.nih.gov/articles/PMC10053334
11. Atallah, Yassin, Verchot 2023, Nachweis und Wirtsspektrum, https://pmc.ncbi.nlm.nih.gov/articles/PMC10819085
12. Oregon State Extension 2024, HLVd im Hanf, https://extension.oregonstate.edu/crop-production/hemp/hop-latent-viroid-hemp
13. Punja 2021, Krankheiten in Nordamerika, https://pmc.ncbi.nlm.nih.gov/articles/PMC8451794
14. Buirs, Punja 2024, Krankheitsmanagement im Gewächshaus, https://pmc.ncbi.nlm.nih.gov/articles/PMC10974757
15. Punja u. a. 2019, Pilze und Schimmel, https://pmc.ncbi.nlm.nih.gov/articles/PMC6811654
16. Mihalyov, Garfinkel 2021, Mehltau-Resistenzgen PM1, https://www.frontiersin.org/articles/10.3389/fagro.2021.720215
17. Seifi u. a. 2025, zweites Resistenzgen PM2, https://www.frontiersin.org/articles/10.3389/fpls.2025.1543229

Schädlinge
18. Purdue Extension E-275, Schädlinge im Gewächshaushanf, https://www.extension.entm.purdue.edu/publications/E-275/E-275.pdf
19. Insects 2021, Hanfblattlaus und Temperatur, https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8150316
20. Colorado State, Spinnmilben im Hanf, https://agsci.colostate.edu/agbio/ipm-pests/twospotted-spider-mite
21. Punja, Scott-Dupree 2022, Insekten im Indoor-Anbau, https://www.frontiersin.org/journals/agronomy/articles/10.3389/fagro.2022.1052181/pdf

Harz und Haschisch
22. Punja u. a. 2023, Harzdrüsen über die Blütezeit, https://pmc.ncbi.nlm.nih.gov/articles/PMC10071647
23. Wang u. a. 2016, Decarboxylierung mit Ratenkonstanten, https://pmc.ncbi.nlm.nih.gov/articles/PMC5549281
24. Zamengo u. a. 2019, vier Jahre Lagerung von Haschisch, https://pubmed.ncbi.nlm.nih.gov/30901710
25. Fairbairn, Liebmann, Rowan 1976, Stabilität von Cannabis bei Lagerung, https://pubmed.ncbi.nlm.nih.gov/6643
26. Milay u. a. 2020, beste Lagerbedingungen, https://www.frontiersin.org/articles/10.3389/fpls.2020.583605/full
27. Kiatkoski u. a. 2022, Zerfall von THC und CBD im Harz, https://pmc.ncbi.nlm.nih.gov/articles/PMC9418372
28. Frenchy Cannoli, Pressen, Curing und Altern, https://thepressclub.co/blogs/tips-tricks/the-lost-art-of-the-hashishin-pressing-curing-and-aging
29. Frenchy Cannoli im Interview, https://hightimes.com/?p=168036
30. Ed Rosenthal, Temple Balls, https://www.edrosenthal.com/ask-ed-blog/2018/7/12/the-lost-art-of-temple-balls-a-hashish-master-and-his-student-explore-the-preservation-of-resin

Genetik
31. de Meijer u. a. 2003, Vererbung des Chemotyps, https://pmc.ncbi.nlm.nih.gov/articles/PMC1462421
32. Toth u. a. 2022, Autoflower1 und Early1, https://www.frontiersin.org/articles/10.3389/fpls.2022.991680/full
33. Vergara u. a. 2020, Vererbungsmodelle der Cannabinoide, https://pmc.ncbi.nlm.nih.gov/articles/PMC7173683
34. Patent US 12002546, Autoflower spaltet 3:1 in der F2
35. Weiblen u. a. 2015 und Nachfolger, mehrere gekoppelte Genorte, https://www.nature.com/articles/s41598-019-47812-2

Von den Studien habe ich überwiegend Zusammenfassungen gelesen, bei HLVd und der
Decarboxylierung auch die Ergebnisteile. Alle Formeln im Code sind eigene Näherungen für ein
Spiel.

Biegen und Chemie
36. Bastien, Bohr, Moulia, Douady 2013, Schwerkraft und eigene Krümmung, https://pmc.ncbi.nlm.nih.gov/articles/PMC3545775
37. Wareing, Nasr 1961, Schwerkraft und Führung bei Obstbäumen, https://doi.org/10.1093/oxfordjournals.aob.a083754
38. Kitazawa u. a. 2008, Knospen an der gebogenen Prunkwinde, https://doi.org/10.1093/pcp/pcn063
39. Crispim Massuela u. a. 2022, Toppen und Erntezeit, https://pmc.ncbi.nlm.nih.gov/articles/PMC8747189
40. Knight u. a. 2010, Scrog in Neuseeland, https://doi.org/10.1016/j.forsciint.2010.04.022
41. Bernacchi u. a. 2001, Temperatur und RuBisCO, https://doi.org/10.1111/j.1365-3040.2001.00668.x
42. Saloner, Bernstein 2020, Stickstoff und Verteilung in Cannabis, https://pmc.ncbi.nlm.nih.gov/articles/PMC7704455
43. Jin u. a. 2020, Inhaltsstoffe in Blüte, Laub, Rinde und Wurzel, https://doi.org/10.1038/s41598-020-60172-6

Verschieden und dicht
44. Alter u. a. 2024, Tageslänge und Gibberellin formen den Blütenstand, https://pmc.ncbi.nlm.nih.gov/articles/PMC11560369
45. Spitzer-Rimon u. a. 2019, Aufbau der weiblichen Pflanze, https://pmc.ncbi.nlm.nih.gov/articles/PMC6454139
46. Burgel u. a. 2020, Auxin und Cytokinin auf drei Sorten, https://pmc.ncbi.nlm.nih.gov/articles/PMC7355821
