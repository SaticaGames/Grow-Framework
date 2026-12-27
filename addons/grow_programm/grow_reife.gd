class_name GrowReife

# Wie lange noch? Die häufigste Frage überhaupt. Die Antwort ist immer eine Spanne, nie ein Tag.
#
# Drei Hinweise, vom schwächsten zum stärksten:
#   Kalender  Angabe vom Züchter. Meist zu knapp: Grower berichten von zwei bis sechs Wochen mehr.
#   Fäden     wie viele Blütenfäden braun und eingerollt sind
#   Köpfe     Farbe der Harzköpfe unter der Lupe
# Die Umrechnung der Köpfe kommt aus GrowBiologie.trichome(), die Spannen sind Erfahrung.

# Nur nach Kalender, für das Tagebuch: Tage als laufende Nummern.
static func kalender(p: Dictionary) -> Dictionary:
	var b := int(p.bluete)
	return {"von": b + int(float(p.wochen) * 7.0), "bis": b + int(float(p.wochen) * 7.0) + (28 if p.auto else 21)}

# d: "auto", "bluetetag" (seit den ersten Fäden), "wochen" (Züchterangabe),
#    "faeden" 0 bis 100 oder -1, "koepfe" "" / "klar" / "gemischt" / "milchig" / "bernstein" / "viel"
# Gibt {"von", "bis"} in Tagen ab heute, "satz", "warum" und "stufe" (0 warten, 1 bald, 2 jetzt, 3 überfällig).
static func schaetze(d: Dictionary) -> Dictionary:
	var ges: float = float(d.wochen) * 7.0
	var rest_k: float = ges - float(d.bluetetag)
	var von := rest_k
	var bis := rest_k + (28.0 if d.auto else 21.0)
	var warum := ["Nach der Angabe vom Züchter wären es noch %d Tage. Oft dauert es zwei bis vier Wochen länger." % maxi(0, roundi(rest_k))]
	var f: float = d.get("faeden", -1.0)
	if f >= 0.0:
		var x: float = GrowBiologie._kurve(f, [[0.0, 0.40], [25.0, 0.62], [50.0, 0.80], [75.0, 0.93], [90.0, 1.0], [100.0, 1.08]])
		var r := (1.0 - x) * ges
		von = lerpf(maxf(von, 0.0), r - 7.0, 0.7)
		bis = lerpf(maxf(bis, 0.0), r + 10.0, 0.7)
		warum.append("%d %% braune Fäden passen zu %s." % [roundi(f), "früher Blüte" if f < 35 else ("den letzten Wochen" if f < 80 else "der Reife")])
	var k: String = d.get("koepfe", "")
	if k != "":
		var s: Array = {"klar": [14.0, 35.0], "gemischt": [7.0, 18.0], "milchig": [0.0, 8.0], "bernstein": [0.0, 3.0], "viel": [-7.0, 0.0]}[k]
		von = s[0]
		bis = s[1]
		warum.append({"klar": "Klare Köpfe: Das Harz wird noch gebildet.", "gemischt": "Klar und milchig gemischt: Sie ist auf dem Weg.", "milchig": "Die meisten Köpfe sind milchig: Sie ist reif.", "bernstein": "Milchig mit etwas Bernstein: Das ist das übliche Erntefenster.", "viel": "Viel Bernstein: Ab jetzt wird THC eher weniger."}[k])
		if float(d.bluetetag) < 35.0 and k in ["milchig", "bernstein", "viel"]: warum.append("Für Blütetag %d wäre das sehr früh. Schau auf den Blüten nach, nicht auf den Blättern: Dort werden die Köpfe früher braun." % int(d.bluetetag))
	elif f < 0.0: warum.append("Genauer wird es mit den Harzköpfen. Dafür reicht eine Lupe mit 40- bis 60-facher Vergrößerung.")
	von = roundf(von)
	bis = roundf(maxf(bis, von + 2.0))
	var st := 0
	if bis <= 0.0: st = 3
	elif von <= 0.0: st = 2
	elif von <= 14.0: st = 1
	var satz := ""
	if st == 3: satz = "Jetzt ernten."
	elif st == 2: satz = "Reif oder kurz davor. Du kannst in den nächsten %d Tagen ernten." % maxi(2, int(bis))
	elif bis < 14.0: satz = "Noch etwa %d bis %d Tage." % [int(von), int(bis)]
	else: satz = "Noch etwa %s bis %s Wochen." % [GrowStil.komma(maxf(1.0, roundf(von / 7.0)), 0), GrowStil.komma(maxf(2.0, ceilf(bis / 7.0)), 0)]
	# Ohne Blick auf Fäden oder Köpfe keine Erlaubnis zum Schneiden.
	if k == "" and f < 0.0 and st >= 2:
		st = 1
		satz = "Nach dem Kalender wäre sie so weit. Schneide erst, wenn die Harzköpfe es bestätigen."
	return {"von": von, "bis": bis, "satz": satz, "warum": warum, "stufe": st}
