class_name GrowKatalog

# Alles, was man kaufen kann. Die Marken sind erfunden, die Zahlen nicht:
# Effizienz in µmol/J, Preise, Lieferzeiten und Mindestbestellwerte sind an echte
# Angebote von 2026 angelehnt. Quellen und Einordnung stehen in PFLANZE.md.
#
# Wichtig fürs Spiel: Messgeräte sind keine Deko. Ohne pH-Meter siehst du keinen pH,
# ohne Lupe keine Trichome, ohne Testkit kein Viroid. Wissen muss man kaufen.

# --- Händler -----------------------------------------------------------------
# tage = Lieferzeit, mindest = Mindestbestellwert, aufschlag = Preisfaktor,
# versand = Versandkosten, frei_ab = ab diesem Wert versandfrei.
const HAENDLER: = {
	"growshop": {"name": "Van Dijk Growshop", "kurz": "Van Dijk", "info": "Der Laden zwei Straßen weiter. Teurer, aber du stehst morgen davor.", "tage": 1, "mindest": 0.0, "aufschlag": 1.15, "versand": 0.0, "frei_ab": 0.0, "web": "vandijk-grow.nl"},
	"grosshandel": {"name": "HortiPro Groothandel", "kurz": "HortiPro", "info": "Großhandel für Betriebe. Günstig, aber erst ab 250 Euro und nur auf Rechnung.", "tage": 4, "mindest": 250.0, "aufschlag": 0.82, "versand": 19.9, "frei_ab": 750.0, "web": "hortipro.nl/b2b"},
	"online": {"name": "GrowDirect.eu", "kurz": "GrowDirect", "info": "Versandhandel. Mittelpreis, zwei bis drei Tage, alles auf Lager.", "tage": 3, "mindest": 0.0, "aufschlag": 1.0, "versand": 7.9, "frei_ab": 150.0, "web": "growdirect.eu"},
	"labor": {"name": "Biolab Diagnostics", "kurz": "Biolab", "info": "Labor für Pflanzenkrankheiten. Teuer, langsam, aber eine echte Antwort.", "tage": 9, "mindest": 0.0, "aufschlag": 1.0, "versand": 14.5, "frei_ab": 0.0, "web": "biolab-diagnostics.nl"},
	"nuetzlinge": {"name": "Insecta Bio", "kurz": "Insecta", "info": "Lebende Tiere. Werden an festen Tagen verschickt und müssen kühl ankommen.", "tage": 2, "mindest": 45.0, "aufschlag": 1.0, "versand": 12.5, "frei_ab": 300.0, "web": "insecta-bio.nl"},
	"samen": {"name": "Amsterdam Seed Vault", "kurz": "Seed Vault", "info": "Samenbank. Gute Genetik kostet, und manches ist monatelang ausverkauft.", "tage": 4, "mindest": 0.0, "aufschlag": 1.0, "versand": 6.5, "frei_ab": 120.0, "web": "seedvault.amsterdam"}}


# --- Abteilungen --------------------------------------------------------------
const ABTEILUNGEN: = {
	"licht": "Licht", "klima": "Klima und Luft", "raum": "Zelte, Tische, Töpfe", "substrat": "Substrat",
	"duenger": "Dünger und Zusätze", "wasser": "Bewässerung", "messen": "Messen und Prüfen",
	"schutz": "Pflanzenschutz", "labor": "Labor und Hygiene", "ernte": "Ernte und Trocknung",
	"hasch": "Haschisch und Extrakte", "samen": "Samen und Stecklinge"}


# --- Die Ware -------------------------------------------------------------------
# preis in Euro netto beim Standardhändler, werte = technische Angaben,
# wirkt = was es im Spiel bewirkt, lager = wie viel vorrätig ist (-1 heißt unbegrenzt).
const WARE: = {
	# ---- Licht ----
	"hps600": {"ab": "licht", "name": "Sunblast 600 W HPS Komplettset", "preis": 149.0, "haendler": ["growshop", "online"],
		"werte": {"watt": 600, "ppf": 870, "effizienz": 1.45, "waerme": 10.0, "dimmbar": false},
		"info": "Vorschaltgerät, Reflektor, Leuchtmittel. Billig in der Anschaffung, teuer im Betrieb, und sie heizt wie ein Ofen.",
		"wirkt": "lampe"},
	"qb240": {"ab": "licht", "name": "Mond Hydra QB-240", "preis": 119.0, "haendler": ["online", "growshop"],
		"werte": {"watt": 240, "ppf": 600, "effizienz": 2.5, "waerme": 4.5, "dimmbar": true},
		"info": "Günstiges Quantum Board. Für ein kleines Zelt völlig in Ordnung.", "wirkt": "lampe"},
	"bar480": {"ab": "licht", "name": "Lumatec Attis 480", "preis": 349.0, "haendler": ["online", "growshop", "grosshandel"],
		"werte": {"watt": 480, "ppf": 1344, "effizienz": 2.8, "waerme": 8.6, "dimmbar": true},
		"info": "Sechs Balken, gleichmäßiges Licht, dimmbar. Der Standard für 120 mal 120.", "wirkt": "lampe"},
	"bar720": {"ab": "licht", "name": "Gravita Pro 720e", "preis": 629.0, "haendler": ["online", "grosshandel"],
		"werte": {"watt": 720, "ppf": 2160, "effizienz": 3.0, "waerme": 11.5, "dimmbar": true},
		"info": "Für Tische ab 1,5 Quadratmetern. Lässt sich über einen Regler zentral steuern.", "wirkt": "lampe"},
	"bar1000": {"ab": "licht", "name": "Fluent Spyder 1000", "preis": 899.0, "haendler": ["grosshandel"],
		"werte": {"watt": 1000, "ppf": 3100, "effizienz": 3.1, "waerme": 15.0, "dimmbar": true},
		"info": "Das Beste, was man kaufen kann: 3,1 µmol je Joule. Rechnet sich erst über den Strompreis.", "wirkt": "lampe"},
	"stecklicht": {"ab": "licht", "name": "Röhrenleiste 2x18 W", "preis": 39.0, "haendler": ["growshop", "online"],
		"werte": {"watt": 36, "ppf": 72, "effizienz": 2.0, "waerme": 1.5, "dimmbar": false},
		"info": "Für Stecklinge und Keimlinge. Mehr brauchen die nicht.", "wirkt": "lampe"},

	# ---- Klima ----
	"filter250": {"ab": "klima", "name": "Carbon-Kill 250 mm Aktivkohlefilter", "preis": 89.0, "haendler": ["growshop", "online", "grosshandel"],
		"werte": {"durchmesser": 250, "luft": 1200, "standzeit_monate": 18},
		"info": "Hält den Geruch zurück. Nach anderthalb Jahren ist die Kohle durch, dann riecht man euch.", "wirkt": "geruch"},
	"abluft": {"ab": "klima", "name": "Silent-Flow EC 250", "preis": 229.0, "haendler": ["online", "grosshandel"],
		"werte": {"watt": 95, "luft": 1300, "db": 42, "regelbar": true},
		"info": "EC-Motor, regelbar, leise. Billige Rohrlüfter kosten ein Drittel und sind dreimal so laut.", "wirkt": "abluft"},
	"entfeuchter": {"ab": "klima", "name": "DryMax 50 Entfeuchter", "preis": 549.0, "haendler": ["online", "grosshandel"],
		"werte": {"liter_tag": 50, "watt": 650},
		"info": "Zieht 50 Liter am Tag aus der Luft. In der Blüte das wichtigste Gerät gegen Knospenfäule.", "wirkt": "entfeuchter"},
	"befeuchter": {"ab": "klima", "name": "Nebel 6 L Ultraschall", "preis": 79.0, "haendler": ["growshop", "online"],
		"werte": {"liter_tag": 12, "watt": 30}, "info": "Für Stecklinge und trockene Winterluft.", "wirkt": "befeuchter"},
	"klimaanlage": {"ab": "klima", "name": "CoolGrow 3,5 kW Splitgerät", "preis": 1290.0, "haendler": ["grosshandel"],
		"werte": {"kuehlleistung_w": 3500, "watt": 1100},
		"info": "Die einzige ehrliche Lösung, wenn draußen 35 Grad sind. Muss ein Fachbetrieb anschließen.", "wirkt": "kuehlung"},
	"co2flasche": {"ab": "klima", "name": "CO2-Flasche 10 kg mit Regler", "preis": 319.0, "haendler": ["grosshandel", "online"],
		"werte": {"kg": 10, "ppm_ziel": 1200},
		"info": "Bringt bei viel Licht etwa 15 bis 20 Prozent mehr. Nur sinnvoll, wenn der Raum dicht ist und die Abluft steht.", "wirkt": "co2"},
	"regler": {"ab": "klima", "name": "ClimaBox Controller", "preis": 189.0, "haendler": ["online", "grosshandel"],
		"werte": {"kanaele": 4, "sensoren": ["temp", "feuchte", "vpd"]},
		"info": "Steuert Abluft und Entfeuchter nach VPD statt nach Gefühl. Spart mehr, als er kostet.", "wirkt": "regler"},
	"ventilator": {"ab": "klima", "name": "Umluft-Clip 20 cm", "preis": 24.0, "haendler": ["growshop", "online"],
		"werte": {"watt": 18}, "info": "Bewegte Luft kühlt die Kronen und hält Schimmel fern. Nie direkt draufhalten.", "wirkt": "ventilator"},

	# ---- Raum ----
	"zelt120": {"ab": "raum", "name": "HomeBoxx Ambient 120x120x200", "preis": 169.0, "haendler": ["growshop", "online"],
		"werte": {"breite": 1.2, "tiefe": 1.2, "hoehe": 2.0}, "info": "Dichtes Zelt, stabile Stangen, Mylar innen.", "wirkt": "raum"},
	"zelt240": {"ab": "raum", "name": "HomeBoxx Ambient 240x120x220", "preis": 279.0, "haendler": ["growshop", "online"],
		"werte": {"breite": 2.4, "tiefe": 1.2, "hoehe": 2.2}, "info": "Doppelt so lang. Zwei Lampen passen rein.", "wirkt": "raum"},
	"tisch": {"ab": "raum", "name": "Ebbe-Flut-Tisch 120x240", "preis": 219.0, "haendler": ["grosshandel"],
		"werte": {"flaeche": 2.88, "ablauf": true},
		"info": "Flutbrett mit Ablauf. Bequem, aber alle Töpfe hängen am selben Wasser: Ein Viroid läuft darüber durch den ganzen Tisch.", "wirkt": "tisch"},
	"topf11": {"ab": "raum", "name": "Topf 11 Liter, eckig", "preis": 1.9, "haendler": ["growshop", "online", "grosshandel"],
		"werte": {"liter": 11}, "info": "Standardgröße für eine Pflanze mit zwei Monaten Wachstum.", "wirkt": "topf"},
	"topf25": {"ab": "raum", "name": "Stofftopf 25 Liter", "preis": 4.5, "haendler": ["growshop", "online"],
		"werte": {"liter": 25, "stoff": true}, "info": "Wurzeln bekommen Luft und drehen sich nicht im Kreis. Trocknet schneller aus.", "wirkt": "topf"},
	"netz": {"ab": "raum", "name": "ScrOG-Netz 120x120", "preis": 12.0, "haendler": ["growshop", "online"],
		"werte": {"maschen_cm": 15}, "info": "Alle Triebe auf eine Höhe. Bringt zuverlässig mehr als jeder Dünger.", "wirkt": "netz"},

	# ---- Substrat ----
	"erde50": {"ab": "substrat", "name": "Pflanzgro Growmix 50 L", "preis": 19.8, "haendler": ["growshop", "online", "grosshandel"],
		"werte": {"liter": 50, "substrat": "erde"}, "info": "Vorgedüngte Erde mit Perlite. Reicht zwei bis drei Wochen ohne Dünger.", "wirkt": "substrat"},
	"livingsoil": {"ab": "substrat", "name": "Terra Viva Living Soil 50 L", "preis": 34.0, "haendler": ["online", "grosshandel"],
		"werte": {"liter": 50, "substrat": "living_soil"},
		"info": "Kompost, Wurmhumus, Gesteinsmehl. Nur Wasser und Komposttee, verzeiht fast alles, schmeckt am besten.", "wirkt": "substrat"},
	"coco": {"ab": "substrat", "name": "CocoBrick gepuffert, 6 Stück zu 60 L", "preis": 16.5, "haendler": ["online", "grosshandel"],
		"werte": {"liter": 60, "substrat": "coco"},
		"info": "Gepuffert, also schon mit Kalzium abgesättigt. Täglich gießen und bei jedem Mal düngen.", "wirkt": "substrat"},
	"perlite": {"ab": "substrat", "name": "Perlite 100 L", "preis": 42.0, "haendler": ["online", "grosshandel"],
		"werte": {"liter": 100}, "info": "Unter die Erde mischen, damit die Wurzeln Luft bekommen.", "wirkt": "zusatz"},
	"steinwolle": {"ab": "substrat", "name": "Grodam Steinwollwürfel, 77 Stück", "preis": 18.9, "haendler": ["growshop", "online"],
		"werte": {"stueck": 77}, "info": "Zum Bewurzeln von Stecklingen. Vorher in Wasser mit pH 5,5 einweichen.", "wirkt": "stecklinge"},
	"blaehton": {"ab": "substrat", "name": "Blähton 45 L", "preis": 22.0, "haendler": ["online"],
		"werte": {"liter": 45}, "info": "Für Hydro und als Drainage unten im Topf.", "wirkt": "zusatz"},

	# ---- Dünger ----
	"duenger2": {"ab": "duenger", "name": "Athene Pro Line A+B, 2x5 L", "preis": 89.0, "haendler": ["online", "grosshandel"],
		"werte": {"liter": 10, "art": "mineralisch", "reicht_fuer": 2000},
		"info": "Zweikomponenten-Mineraldünger. Immer A und B getrennt anrühren, nie zusammen im Konzentrat.", "wirkt": "duenger"},
	"duengerbio": {"ab": "duenger", "name": "BioBiss Try-Pack Indoor", "preis": 44.9, "haendler": ["growshop", "online"],
		"werte": {"liter": 1.5, "art": "organisch"}, "info": "Organische Linie zum Ausprobieren: Grow, Bloom, Wurzel.", "wirkt": "duenger"},
	"calmag": {"ab": "duenger", "name": "CalMag Pro 1 L", "preis": 16.9, "haendler": ["growshop", "online", "grosshandel"],
		"werte": {"liter": 1}, "info": "Muss bei Coco und bei Osmosewasser dazu, sonst fehlt Kalzium.", "wirkt": "calmag"},
	"phdown": {"ab": "duenger", "name": "pH Down 1 L", "preis": 9.9, "haendler": ["growshop", "online", "grosshandel"],
		"werte": {"liter": 1}, "info": "Säure zum Einstellen. Immer verdünnt und nie in die Augen.", "wirkt": "ph"},
	"phup": {"ab": "duenger", "name": "pH Up 1 L", "preis": 9.9, "haendler": ["growshop", "online"], "werte": {"liter": 1},
		"info": "Lauge. Braucht man seltener als man denkt.", "wirkt": "ph"},
	"enzyme": {"ab": "duenger", "name": "Wurzel-Enzym 1 L", "preis": 24.9, "haendler": ["online"], "werte": {"liter": 1},
		"info": "Baut abgestorbene Wurzeln ab. Hilft in Coco und Hydro, nicht in Living Soil.", "wirkt": "zusatz"},
	"komposttee": {"ab": "duenger", "name": "Komposttee-Set mit Sprudler", "preis": 64.0, "haendler": ["online"],
		"werte": {"liter": 20}, "info": "Lebende Mikroben für Living Soil. 24 Stunden sprudeln und am selben Tag gießen.", "wirkt": "komposttee"},

	# ---- Wasser ----
	"osmose": {"ab": "wasser", "name": "PureFlow 500 Umkehrosmose", "preis": 296.0, "haendler": ["online", "grosshandel"],
		"werte": {"liter_tag": 500},
		"info": "Macht aus hartem Leitungswasser weiches. Danach muss CalMag wieder rein.", "wirkt": "osmose"},
	"autopot": {"ab": "wasser", "name": "AutoPot 4-Topf-System", "preis": 165.0, "haendler": ["growshop", "online"],
		"werte": {"toepfe": 4, "ohne_strom": true},
		"info": "Gießt von selbst, ganz ohne Pumpe, über ein Schwimmerventil. Vier Töpfe am Tank.", "wirkt": "tropfer"},
	"pumpe": {"ab": "wasser", "name": "Tauchpumpe 1000 l/h", "preis": 34.0, "haendler": ["growshop", "online"],
		"werte": {"liter_stunde": 1000, "watt": 20}, "info": "Für Tank und Tropfer.", "wirkt": "pumpe"},
	"sprudler": {"ab": "wasser", "name": "Luftpumpe mit zwei Steinen", "preis": 29.0, "haendler": ["growshop", "online"],
		"werte": {"watt": 8}, "info": "Hydro ohne Sprudelstein ist Wurzelfäule mit Ansage.", "wirkt": "pumpe"},
	"tank100": {"ab": "wasser", "name": "Nährlösungstank 100 L", "preis": 69.0, "haendler": ["online", "grosshandel"],
		"werte": {"liter": 100}, "info": "Lichtdicht, sonst wachsen Algen drin.", "wirkt": "tank"},
	"dosierer": {"ab": "wasser", "name": "DosaTron Dosierpumpe", "preis": 420.0, "haendler": ["grosshandel"],
		"werte": {"kanaele": 2}, "info": "Hält pH und EC automatisch. Ab vier Räumen spart das einen halben Arbeitstag die Woche.", "wirkt": "dosierer"},

	# ---- Messen ----
	"phstift": {"ab": "messen", "name": "AquaMeister pH-Stift", "preis": 84.0, "haendler": ["growshop", "online"],
		"werte": {"misst": ["ph"], "genauigkeit": 0.1},
		"info": "Ohne den tappst du im Dunkeln. Alle zwei Wochen mit Eichlösung nachstellen.", "wirkt": "messen"},
	"ecstift": {"ab": "messen", "name": "Bluelabor EC-Stift", "preis": 110.0, "haendler": ["growshop", "online"],
		"werte": {"misst": ["ec"], "genauigkeit": 0.1}, "info": "Zeigt, wie viel Salz im Wasser ist. Das wichtigste Gerät nach dem pH-Meter.", "wirkt": "messen"},
	"combo": {"ab": "messen", "name": "Bluelabor Combo pH+EC", "preis": 279.0, "haendler": ["online", "grosshandel"],
		"werte": {"misst": ["ph", "ec", "temp"], "genauigkeit": 0.05}, "info": "Beides in einem Gerät, genauer und schneller.", "wirkt": "messen"},
	"guardian": {"ab": "messen", "name": "Bluelabor Guardian Dauermessung", "preis": 487.0, "haendler": ["grosshandel"],
		"werte": {"misst": ["ph", "ec", "temp"], "dauerhaft": true, "alarm": true},
		"info": "Hängt fest im Tank und schlägt Alarm, bevor es zu spät ist.", "wirkt": "messen"},
	"ppfdmeter": {"ab": "messen", "name": "Apogäum MQ-610 Quantenmessgerät", "preis": 545.0, "haendler": ["labor", "grosshandel"],
		"werte": {"misst": ["ppfd"], "bereich": "400-750 nm"},
		"info": "Misst wirklich, was an der Krone ankommt. Billige Luxmeter raten nur.", "wirkt": "messen"},
	"lupe": {"ab": "messen", "name": "Taschenmikroskop 60x mit LED", "preis": 23.0, "haendler": ["growshop", "online"],
		"werte": {"vergroesserung": 60},
		"info": "Damit siehst du Trichome und Spinnmilben. Für 23 Euro das Beste, was man kaufen kann.", "wirkt": "lupe"},
	"aw": {"ab": "messen", "name": "Wasseraktivität-Messgerät", "preis": 690.0, "haendler": ["labor"],
		"werte": {"misst": ["aw"], "genauigkeit": 0.01},
		"info": "Sagt, ob die Blüten wirklich trocken sind. Zwischen 0,55 und 0,65 ist richtig, darüber schimmelt es.", "wirkt": "messen"},
	"waage": {"ab": "messen", "name": "Feinwaage 0,01 g", "preis": 39.0, "haendler": ["growshop", "online"],
		"werte": {"max_g": 500, "schritt": 0.01}, "info": "Geeicht wäre besser, aber die reicht.", "wirkt": "waage"},
	"thermo": {"ab": "messen", "name": "Datenlogger Temperatur und Feuchte", "preis": 59.0, "haendler": ["online"],
		"werte": {"misst": ["temp", "feuchte"], "speichert": true},
		"info": "Zeichnet auf, was nachts passiert, wenn niemand da ist.", "wirkt": "messen"},
	"infrarot": {"ab": "messen", "name": "Infrarot-Thermometer", "preis": 32.0, "haendler": ["growshop", "online"],
		"werte": {"misst": ["blatt_temp"]},
		"info": "Misst die Blattoberfläche. Die ist ein bis drei Grad kühler als die Luft, und darauf kommt es beim VPD an.", "wirkt": "messen"},

	# ---- Pflanzenschutz ----
	"neem": {"ab": "schutz", "name": "Neemöl 250 ml", "preis": 18.9, "haendler": ["growshop", "online"],
		"werte": {"mittel": "neem", "ml": 250, "wartezeit_tage": 14},
		"info": "Wirkt gut, riecht streng und hinterlässt Rückstände. In der Blüte besser nicht mehr.", "wirkt": "mittel"},
	"kaliseife": {"ab": "schutz", "name": "Kaliseife 500 ml", "preis": 12.5, "haendler": ["growshop", "online"],
		"werte": {"mittel": "kaliseife", "ml": 500, "wartezeit_tage": 3},
		"info": "Einfach, billig, kaum Rückstände. Muss man dafür oft wiederholen.", "wirkt": "mittel"},
	"bt": {"ab": "schutz", "name": "Bacillus thuringiensis 100 g", "preis": 29.0, "haendler": ["online", "nuetzlinge"],
		"werte": {"mittel": "bt", "g": 100}, "info": "Bakterium gegen Raupen und Mückenlarven. Für Nützlinge harmlos.", "wirkt": "mittel"},
	"raubmilben": {"ab": "schutz", "name": "Raubmilben, 25.000 Stück", "preis": 38.0, "haendler": ["nuetzlinge"],
		"werte": {"art": "raubmilben", "stueck": 25000, "haltbar_tage": 2},
		"info": "Gegen Spinnmilben und Thripse. Arbeiten zwischen 20 und 30 Grad, darüber nicht mehr.", "wirkt": "nuetzling"},
	"nematoden": {"ab": "schutz", "name": "Nematoden 50 Mio.", "preis": 32.0, "haendler": ["nuetzlinge"],
		"werte": {"art": "nematoden", "haltbar_tage": 14},
		"info": "Werden ins Gießwasser gerührt, gegen Trauermücken und Wurzelläuse. Gekühlt lagern.", "wirkt": "nuetzling"},
	"florfliegen": {"ab": "schutz", "name": "Florfliegenlarven, 1.000 Stück", "preis": 44.0, "haendler": ["nuetzlinge"],
		"werte": {"art": "florfliegen", "stueck": 1000, "haltbar_tage": 1},
		"info": "Fressen Blattläuse im Akkord. Müssen am Tag der Lieferung raus.", "wirkt": "nuetzling"},
	"marienkaefer": {"ab": "schutz", "name": "Marienkäferlarven, 500 Stück", "preis": 36.0, "haendler": ["nuetzlinge"],
		"werte": {"art": "marienkaefer", "stueck": 500, "haltbar_tage": 2}, "info": "Gegen Blattläuse, auch für Kinder spannend anzusehen.", "wirkt": "nuetzling"},
	"gelbtafeln": {"ab": "schutz", "name": "Gelbtafeln, 20 Stück", "preis": 9.9, "haendler": ["growshop", "online", "nuetzlinge"],
		"werte": {"stueck": 20},
		"info": "Fangen nichts weg, zeigen aber früh, dass etwas fliegt. Billigste Versicherung im Laden.", "wirkt": "leimtafeln"},
	"schwefel": {"ab": "schutz", "name": "Schwefelverdampfer", "preis": 68.0, "haendler": ["online"],
		"werte": {"gegen": "mehltau", "nur_im_wachstum": true},
		"info": "Hält Mehltau zuverlässig weg. Nur im Wachstum, in der Blüte versaut er den Geschmack.", "wirkt": "mittel"},

	# ---- Labor und Hygiene ----
	"hlvdkit": {"ab": "labor", "name": "HLVd RT-qPCR Testkit, 84 Tests", "preis": 700.0, "haendler": ["labor"],
		"werte": {"tests": 84, "je_test": 8.3, "braucht": "pcr"},
		"info": "Eigene Tests im Haus. Lohnt ab etwa 50 Proben, braucht aber ein qPCR-Gerät.", "wirkt": "test"},
	"hlvdlabor": {"ab": "labor", "name": "Laboranalyse HLVd, erste Probe", "preis": 50.0, "haendler": ["labor"],
		"werte": {"tests": 1, "weitere": 25.0, "dauer_tage": 10},
		"info": "Blatt einschicken, nach ein bis zwei Wochen kommt die Antwort. Jede weitere Probe kostet 25 Euro.", "wirkt": "test"},
	"pcr": {"ab": "labor", "name": "qPCR-Tischgerät 16 Proben", "preis": 4900.0, "haendler": ["labor"],
		"werte": {"proben": 16, "dauer_stunden": 2},
		"info": "Damit testest du selbst, am selben Tag. Die Anschaffung tut weh, die Sicherheit ist es wert.", "wirkt": "geraet"},
	"chlor": {"ab": "labor", "name": "Natriumhypochlorit 5 L", "preis": 14.0, "haendler": ["grosshandel", "online"],
		"werte": {"mittel": "chlor10", "liter": 5},
		"info": "Auf 10 Prozent verdünnt tötet es das Viroid auf Werkzeug in zwei Minuten. Das Einzige, was zuverlässig wirkt.", "wirkt": "hygiene"},
	"hocl": {"ab": "labor", "name": "Hypochlorige Säure 1000 ppm, 5 L", "preis": 39.0, "haendler": ["labor", "grosshandel"],
		"werte": {"mittel": "hocl1000", "liter": 5},
		"info": "Wirkt wie Chlor, greift aber Hände und Metall weniger an.", "wirkt": "hygiene"},
	"milchpulver": {"ab": "labor", "name": "Magermilchpulver 2 kg", "preis": 18.0, "haendler": ["grosshandel"],
		"werte": {"mittel": "milch20", "kg": 2},
		"info": "Klingt nach Hausmittel, ist aber im Versuch wirksam: 20 Prozent, 20 Minuten.", "wirkt": "hygiene"},
	"handschuhe": {"ab": "labor", "name": "Nitrilhandschuhe, 100 Stück", "preis": 11.0, "haendler": ["grosshandel", "online"],
		"werte": {"stueck": 100}, "info": "Je Raum ein frisches Paar. Billiger als eine Charge.", "wirkt": "hygiene"},
	"schere": {"ab": "labor", "name": "Bypass-Schere, 5 Stück", "preis": 45.0, "haendler": ["growshop", "online"],
		"werte": {"stueck": 5},
		"info": "Für jeden Raum eine eigene. Eine Schere für alles ist der schnellste Weg, ein Viroid zu verteilen.", "wirkt": "werkzeug"},

	# ---- Ernte ----
	"trockennetz": {"ab": "ernte", "name": "Trocknungsnetz, vier Etagen", "preis": 29.0, "haendler": ["growshop", "online"],
		"werte": {"etagen": 4}, "info": "Platzsparend, aber die Blüten liegen auf. Am Ast trocknen ist langsamer und besser.", "wirkt": "trocknen"},
	"trimmer": {"ab": "ernte", "name": "Trimmaschine 2 kg/h", "preis": 1790.0, "haendler": ["grosshandel"],
		"werte": {"kg_stunde": 2.0, "guete": 0.75},
		"info": "Spart enorm Zeit und kostet Güte. Für Handarbeit bekommt man am Ende mehr.", "wirkt": "trimmen"},
	"trimschale": {"ab": "ernte", "name": "Trimmschale mit Pollensieb", "preis": 74.0, "haendler": ["growshop", "online"],
		"werte": {"sieb_mikron": 150}, "info": "Was beim Schneiden abfällt, landet im Sieb. Daraus wird später Hasch.", "wirkt": "trimmen"},
	"glaeser": {"ab": "ernte", "name": "Bügelgläser 2 L, 12 Stück", "preis": 36.0, "haendler": ["online", "grosshandel"],
		"werte": {"stueck": 12, "liter": 2}, "info": "Zum Aushärten. Die ersten zwei Wochen täglich kurz öffnen.", "wirkt": "lagern"},
	"hygropack": {"ab": "ernte", "name": "Feuchtepads 62 %, 12 Stück", "preis": 18.0, "haendler": ["growshop", "online"],
		"werte": {"stueck": 12, "prozent": 62}, "info": "Hält die Gläser auf 62 Prozent. Kein Ersatz fürs richtige Trocknen.", "wirkt": "lagern"},
	"vakuum": {"ab": "ernte", "name": "Vakuumierer mit Beuteln", "preis": 129.0, "haendler": ["online"],
		"werte": {}, "info": "Für die Langzeitlagerung. Ohne Sauerstoff altert fast nichts.", "wirkt": "lagern"},

	# ---- Haschisch ----
	"beutel5": {"ab": "hasch", "name": "Siebbeutel-Satz 8 Stück, 19 L", "preis": 69.0, "haendler": ["online", "growshop"],
		"werte": {"beutel": [220, 190, 160, 120, 90, 73, 45, 25], "liter": 19},
		"info": "Acht Mikrongrößen von 220 bis 25. Für kleine Waschgänge im Eimer.", "wirkt": "beutel"},
	"beutel20": {"ab": "hasch", "name": "Siebbeutel-Satz 8 Stück, 75 L", "preis": 239.0, "haendler": ["online", "grosshandel"],
		"werte": {"beutel": [220, 190, 160, 120, 90, 73, 45, 25], "liter": 75},
		"info": "Für ein bis zwei Kilo Material je Durchgang.", "wirkt": "beutel"},
	"waschmaschine": {"ab": "hasch", "name": "Waschmaschine 19 L mit Beutelsatz", "preis": 199.0, "haendler": ["online"],
		"werte": {"liter": 19, "ruehren": 1.0},
		"info": "Rührt gleichmäßiger als jede Hand. Zu kräftig eingestellt reißt sie Pflanzenmaterial mit.", "wirkt": "waschen"},
	"edelstahlfass": {"ab": "hasch", "name": "Waschfass Edelstahl 150 L", "preis": 1190.0, "haendler": ["grosshandel"],
		"werte": {"liter": 150}, "info": "Profigerät. Lässt sich wirklich sauber machen, und das ist bei Harz alles.", "wirkt": "waschen"},
	"gefriertrockner": {"ab": "hasch", "name": "Gefriertrockner, mittlere Größe", "preis": 3290.0, "haendler": ["grosshandel", "online"],
		"werte": {"kg": 4, "stunden": 30},
		"info": "Trocknet in 24 bis 36 Stunden ohne Wärme. Terpene bleiben drin, Schimmel hat keine Chance. Der eine Kauf, der Hasch wirklich besser macht.", "wirkt": "trocknen"},
	"presse": {"ab": "hasch", "name": "Rosinpresse 20 Tonnen", "preis": 649.0, "haendler": ["online"],
		"werte": {"tonnen": 20, "grad_max": 120}, "info": "Mit Temperaturregelung. Zwischen 70 und 90 Grad liegt der Punkt.", "wirkt": "rosin"},
	"zellophan": {"ab": "hasch", "name": "Pflanzenzellophan, 100 Blatt", "preis": 14.0, "haendler": ["online"],
		"werte": {"blatt": 100},
		"info": "Zum Pressen von Hand nach alter Art. Harz dazwischen, heiße Flasche darüber, falten und wieder rollen.", "wirkt": "pressen"},
	"siebkasten": {"ab": "hasch", "name": "Trockensieb-Kasten 150 µm", "preis": 89.0, "haendler": ["online"],
		"werte": {"mikron": 150}, "info": "Kalt arbeiten, am besten im Winter oder im Froster. Warm schmiert das Harz am Sieb fest.", "wirkt": "sieben"},

	# ---- Samen ----
	"samen_fem": {"ab": "samen", "name": "Feminisierte Samen, 10er Pack", "preis": 89.0, "haendler": ["samen"],
		"werte": {"stueck": 10, "feminisiert": true},
		"info": "Alle weiblich, alle ähnlich. Bequem, aber ohne Männchen kann man nicht züchten.", "wirkt": "samen"},
	"samen_reg": {"ab": "samen", "name": "Reguläre Samen, 12er Pack", "preis": 65.0, "haendler": ["samen"],
		"werte": {"stueck": 12, "feminisiert": false},
		"info": "Halb Männchen. Genau die brauchst du, wenn du eigene Sorten machen willst.", "wirkt": "samen"},
	"samen_auto": {"ab": "samen", "name": "Autoflower, 5er Pack", "preis": 45.0, "haendler": ["samen"],
		"werte": {"stueck": 5, "auto": true}, "info": "Blühen nach Alter statt nach Tageslänge. Schnell, dafür weniger Ertrag.", "wirkt": "samen"},
	"stecklinge": {"ab": "samen", "name": "Stecklinge aus Gewebekultur, 10 Stück", "preis": 150.0, "haendler": ["samen", "labor"],
		"werte": {"stueck": 10, "viroidfrei": true},
		"info": "Aus dem Reagenzglas, nachweislich viroidfrei und mit Prüfbericht. Dreimal so teuer wie normale Stecklinge und jeden Cent wert.", "wirkt": "steckling"},
	"stecklinge_billig": {"ab": "samen", "name": "Stecklinge vom Kollegen, 20 Stück", "preis": 60.0, "haendler": ["growshop"],
		"werte": {"stueck": 20, "viroidfrei": false, "risiko": 0.35},
		"info": "Billig und sofort da. Niemand weiß, was da mitkommt. Vorher testen oder in Quarantäne stellen.", "wirkt": "steckling"}}


# --- Zugriff ------------------------------------------------------------------
static func artikel(id: String) -> Dictionary:
	var d: Dictionary = WARE.get(id, {}).duplicate(true)
	if not d.is_empty(): d["id"] = id
	return d

static func abteilung(ab: String, haendler: = "") -> Array:
	var l: = []
	for id in WARE:
		if WARE[id].ab != ab: continue
		if haendler != "" and not haendler in WARE[id].haendler: continue
		l.append(artikel(id))
	l.sort_custom(func(a, b): return float(a.preis) < float(b.preis))
	return l

static func sortiment(haendler: String) -> Array:
	var l: = []
	for id in WARE: if haendler in WARE[id].haendler: l.append(artikel(id))
	return l

static func suche(text: String) -> Array:
	var t: = text.to_lower()
	var l: = []
	for id in WARE:
		var w: Dictionary = WARE[id]
		if t in String(w.name).to_lower() or t in String(w.info).to_lower() or t in id: l.append(artikel(id))
	return l


# Was dieser Händler für diesen Artikel verlangt.
static func preis(id: String, haendler: String) -> float:
	var w: Dictionary = WARE.get(id, {})
	if w.is_empty() or not haendler in w.haendler: return -1.0
	return snappedf(float(w.preis) * float(HAENDLER[haendler].aufschlag), 0.01)

static func billigster(id: String) -> String:
	var w: Dictionary = WARE.get(id, {})
	var best: = ""
	for h in w.get("haendler", []):
		if best == "" or preis(id, h) < preis(id, best): best = h
	return best


# Aus einem Artikel eine Lampe fürs Framework machen.
static func lampe(id: String) -> GrowLampe:
	var w: Dictionary = WARE.get(id, {})
	if w.is_empty() or w.get("wirkt", "") != "lampe": return null
	var l: = GrowLampe.new()
	l.name = w.name
	l.ppf = float(w.werte.ppf)
	l.watt = int(w.werte.watt)
	l.waerme = float(w.werte.waerme)
	l.dimmbar = bool(w.werte.get("dimmbar", false))
	l.breite = 0.3 if float(w.werte.watt) >= 400 else 0.0
	l.guete = clampf(0.75 + float(w.werte.effizienz) * 0.09, 0.8, 1.05)
	return l


# Stromkosten, der zweitgrößte Posten nach der Miete.
const STROMPREIS: = 0.34 # Euro je kWh, Stand 2026

static func stromkosten(kwh: float, preis_kwh: = STROMPREIS) -> float: return kwh * preis_kwh

# Was eine Lampe im Monat kostet, bei dieser Lichtzeit.
static func lampe_monat(id: String, stunden_tag: = 12.0, preis_kwh: = STROMPREIS) -> float:
	var w: Dictionary = WARE.get(id, {})
	if w.is_empty(): return 0.0
	return float(w.werte.watt) / 1000.0 * stunden_tag * 30.0 * preis_kwh

# Wie viel Licht man je Euro Strom bekommt. Damit vergleicht man Lampen ehrlich.
static func mol_je_euro(id: String, preis_kwh: = STROMPREIS) -> float:
	var w: Dictionary = WARE.get(id, {})
	if w.is_empty(): return 0.0
	return float(w.werte.ppf) * 3600.0 / 1000000.0 / (float(w.werte.watt) / 1000.0 * preis_kwh)
