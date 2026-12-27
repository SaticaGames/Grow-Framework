extends Node
# Biegen, Anbinden, Netz: Verhält sich die Pflanze so, wie man es kennt?
var schlecht := 0
func pr(was: String, ok: bool, dazu := "") -> void:
	if not ok: schlecht += 1
	print(("OK     " if ok else "FEHLER ") + was + ("  " + dazu if dazu else ""))

func neu(fl := 0.36, saat := 77, topf := 15.0) -> ProgSim:
	var s := ProgSim.new()
	s.flaeche = fl
	add_child(s)
	s.fest = true
	s.starte(load("res://addons/grow_framework/sorten/white_widow.tres"), "erde", topf, saat)
	return s
func bis(s: ProgSim, tag: float) -> void: while s.tag < tag - 0.001: s.stunde()
func spitze(a: GrowAufbau, t: int) -> int: return a._oberster(t)
func hoehen(a: GrowAufbau) -> Array:
	var l := []
	for t in a.t_leben.size(): if a.t_leben[t] == 1 and a.t_nr[t] >= 4: l.append(a.knoten_hoehe(spitze(a, t)))
	l.sort()
	return l
# Wie viele Triebe es bis an die Oberkante schaffen.
func oben(a: GrowAufbau) -> int:
	var n := 0
	for h in hoehen(a): if h > a.hoehe * 0.75: n += 1
	return n

func _ready() -> void:
	var frei := neu()
	bis(frei, 24.0)
	pr("Unberührt steht sie, wie sie will", not frei.pflanze.bau.gebogen and range(frei.pflanze.bau.k_ri.size()).all(func(i): return frei.pflanze.bau.k_ri[i].is_equal_approx(GrowHaltung.soll(frei.pflanze.bau, i))) and frei.pflanze.form() == "frei")
	# --- Runterbinden
	var s := neu()
	bis(s, 24.0)
	var a := s.pflanze.bau
	var h0 := a.hoehe
	var ging := s.pflanze.binde_runter()
	pr("Runterbinden macht sie viel niedriger", ging and a.hoehe < h0 * 0.62, "%.2f -> %.2f m" % [h0, a.hoehe])
	var sp := spitze(a, 0)
	var schraeg := a.k_ri[sp].y
	bis(s, 24.5)
	var halb := a.k_ri[spitze(a, 0)].y
	bis(s, 26.0)
	var steht := a.k_ri[spitze(a, 0)].y
	pr("Die Spitze steht nach zwei Tagen wieder", schraeg < 0.75 and halb > schraeg and steht > 0.9, "%.0f, nach 12 Stunden %.0f, nach 2 Tagen %.0f Grad über der Waagerechten" % [rad_to_deg(asin(schraeg)), rad_to_deg(asin(halb)), rad_to_deg(asin(steht))])
	var liegt := 0
	for i in a.k_halt.size(): if a.k_trieb[i] == 0 and a.k_halt[i] == 1 and a.k_ri[i].y < 0.35: liegt += 1
	pr("Was angebunden ist, bleibt liegen", liegt >= 3, "%d Stücke liegen flach" % liegt)
	bis(s, 40.0)
	bis(frei, 40.0)
	var b := frei.pflanze.bau
	pr("Auf dem liegenden Trieb treiben mehr Seitentriebe aus", a.triebe_lebend() >= b.triebe_lebend() + 4, "%d statt %d" % [a.triebe_lebend(), b.triebe_lebend()])
	pr("Mehrere Spitzen teilen sich das Licht", oben(a) >= 2 and oben(b) == 1, "%d statt %d enden im oberen Viertel" % [oben(a), oben(b)])
	# --- Nachbinden
	var d := neu()
	bis(d, 24.0)
	d.pflanze.lst()
	bis(d, 40.0)
	var c := d.pflanze.bau
	pr("Wer nachbindet, bekommt eine flachere Pflanze", c.hoehe < a.hoehe - 0.05 and oben(c) >= 5, "%.2f statt %.2f m, frei %.2f m, %d Spitzen oben" % [c.hoehe, a.hoehe, b.hoehe, oben(c)])
	# --- Holz merkt sich die Form
	var mitte := -1
	for i in c.k_halt.size(): if c.k_trieb[i] == 0 and c.k_halt[i] == 1 and c.k_ri[i].y < 0.3 and c.k_alter[i] > 16.0: mitte = i
	var war := c.k_ri[mitte] if mitte >= 0 else Vector3.UP
	d.pflanze.lass_frei()
	bis(d, 46.0)
	pr("Verholztes bleibt krumm, auch ohne Schnur", mitte >= 0 and rad_to_deg(c.k_ri[mitte].angle_to(war)) < 25.0 and not c.k_halt.has(1) and d.pflanze.form() == "frei", "%.0f Grad bewegt" % rad_to_deg(c.k_ri[mitte].angle_to(war)))
	# --- Altes Holz lässt sich nicht mehr flach legen
	var alt := neu()
	alt.auto_klima = false
	alt.lichtstunden = 18.0
	alt.licht = 450.0
	bis(alt, 50.0)
	var ha := alt.pflanze.bau.hoehe
	alt.pflanze.binde_runter()
	pr("Spät gebunden biegt sich nur noch der obere Teil", alt.pflanze.bau.k_ri[2].y > 0.93 and alt.pflanze.bau.hoehe > ha * 0.4, "%.2f -> %.2f m" % [ha, alt.pflanze.bau.hoehe])
	# --- Knicken
	var kn := neu()
	bis(kn, 26.0)
	var hk := kn.pflanze.bau.hoehe
	var ok := kn.pflanze.knicke()
	var hk2 := kn.pflanze.bau.hoehe
	bis(kn, 29.0)
	pr("Geknickt: runter, dann steht die Spitze wieder auf", ok and hk2 < hk * 0.9 and kn.pflanze.bau.k_halt.has(3) and kn.pflanze.bau.k_ri[spitze(kn.pflanze.bau, 0)].y > 0.85, "%.2f -> %.2f m" % [hk, hk2])
	# --- Netz
	var n := neu(0.36, 77, 20.0)
	bis(n, 15.0)
	n.pflanze.spanne_netz(0.22, 0.08)
	bis(n, 22.0)
	n.pflanze.toppe()
	var voll := []
	for t in range(24, 90, 2):
		bis(n, t)
		if n.pflanze.bluete > 0.0: break
		voll.append(n.pflanze.netz_voll())
	var g := n.pflanze.bau
	pr("Das Netz füllt sich", voll[0] < 0.45 and voll[-1] > 0.6 and n.netz_gemeldet, "%.2f -> %.2f bis Tag %d" % [voll[0], voll[-1], n.tag])
	var drueber := 0.0
	var draussen := 0.0
	var im := 0
	for i in g.k_halt.size():
		if g.k_halt[i] != 2: continue
		im += 1
		drueber = maxf(drueber, g._orte[i].y - g.netz_h)
		draussen = maxf(draussen, maxf(absf(g._orte[i].x), absf(g._orte[i].z)) - g.netz_kante * 0.5)
	pr("Was eingeflochten ist, bleibt unter dem Netz und innerhalb", im > 20 and drueber < 0.001 and draussen < 0.05, "%d Stücke, %.3f m darüber, %.3f m daneben" % [im, drueber, draussen])
	var flach := g.hoehe
	bis(n, n.tag + 30.0)
	pr("In der Blüte wächst sie durch das Netz nach oben", g.hoehe > flach + 0.04 and g.hoehe < 0.65 and oben(g) >= 8, "%.2f -> %.2f m, %d Spitzen oben" % [flach, g.hoehe, oben(g)])
	pr("Danach lässt sie sich nicht mehr formen", not g.formbar())
	# --- Speichern
	var text := JSON.stringify(g.speichern())
	var q := GrowAufbau.aus(JSON.parse_string(text))
	q._gestalt(); g._gestalt()
	var ab := 0.0
	for i in g._orte.size(): ab = maxf(ab, g._orte[i].distance_to(q._orte[i]))
	pr("Speichern und laden: steht genauso da", ab < 0.004 and q.netz_h == g.netz_h and q.k_halt == g.k_halt and q.t_auf.size() == g.t_auf.size(), "%.4f m, %d kB" % [ab, text.length() / 1024])
	# --- Stand vor 4.6: nur ein Winkel je Trieb
	var e: Dictionary = JSON.parse_string(JSON.stringify(b.speichern()))
	for f in ["k_ri", "k_halt", "k_decke", "t_auf", "t_kurs", "gebogen", "rundum"]: e.erase(f)
	for i in e.t_fest.size(): e.t_fest[i] = 1; e.t_winkel[i] = 0.8 if i > 0 else 0.56
	var u := GrowAufbau.aus(e)
	u._gestalt()
	pr("Alter Spielstand mit flachen Trieben lädt", u.gebogen and u.k_ri.size() == u.k_trieb.size() and u.hoehe > 0.1 and u.hoehe < b.hoehe * 0.9, "%.2f m statt %.2f" % [u.hoehe, b.hoehe])
	# --- Netz im Raum
	var r := neu()
	r.raum.netz = true
	bis(r, 20.0)
	pr("Netz im Raum spannt sich von selbst", r.pflanze.bau.netz_h > 0.0)
	# --- Zurückspulen mit Netz
	var z := neu()
	z.sichern = true
	z.spur = GrowSpur.new()
	z.starte(z.sorte, "erde", 15.0, 77)
	bis(z, 14.0)
	z.pflanze.spanne_netz(0.2, 0.08)
	bis(z, 34.0)
	var vorher := z.pflanze.bau._orte.duplicate()
	z.gehe_zu(20.0)
	var weg := z.pflanze.bau.knoten_zahl() < vorher.size()
	z.gehe_zu(34.0)
	z.pflanze.bau._gestalt()
	pr("Zurück und wieder vor: dieselbe Pflanze im Netz", weg and z.pflanze.bau._orte == vorher)
	print("==== %d Fehler" % schlecht)
	get_tree().quit()
