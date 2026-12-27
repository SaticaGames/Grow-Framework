class_name GrowHaltung
extends RefCounted

# Wie eine Pflanze sich hält, und was Hände daran ändern.
#
# Jedes Stück Trieb hat eine eigene Richtung. Eine freie Pflanze steht, wie sie stehen will,
# da bewegt sich nichts. Wird sie gebogen, passiert dasselbe wie in echt:
#  - Junge Stücke richten sich auf. Sie spüren zwei Dinge: wie schräg sie zur Schwerkraft
#    stehen, und wie krumm sie sind. Aus beidem zusammen wird der typische Bogen mit
#    gerader Spitze. Das ist das Modell von Bastien, Bohr, Moulia & Douady 2013 (PNAS).
#  - Alte Stücke sind verholzt. Sie behalten die Form und lassen sich kaum noch biegen.
#  - Alles, was darüber sitzt, dreht sich mit.
#  - Eine Spitze hält die anderen nur klein, solange sie über ihnen steht. Liegt der Trieb,
#    treiben die Knospen darauf aus (Wareing & Nasr 1961, Kitazawa u.a. 2008).
#
# Wie schnell ein Cannabistrieb sich aufrichtet und wie steif er in welchem Alter ist, hat
# niemand gemessen. Die Zahlen hier sind geschätzt: Die Spitze steht nach ein bis zwei Tagen
# wieder, nach gut zwei Wochen ist ein Stück fest.

const RICHTET:= 3.4        # 1/Tag, so schnell zieht es ein ganz junges Stück nach oben
const GERADE:= 3.4         # 1/Tag, so schnell streckt es sich gerade
const WEICH_BIS:= 15.0     # Tage, danach ist ein Stück verholzt
const REST:= 0.0015       # so viel bewegt sich altes Holz noch, je Stück. Es summiert sich nach oben
const FREI:= 0
const SCHNUR:= 1
const NETZ:= 2
const KNICK:= 3

static func weich(alter: float) -> float: return maxf(clampf(1.0 - (alter - 2.0) / (WEICH_BIS - 2.0), 0.0, 1.0), REST if alter < 60.0 else 0.0)
# Um wie viel Grad sich ein Stück gegen das darunter biegen lässt, ohne zu brechen.
static func biegsam(alter: float) -> float: return clampf(52.0 * exp( - maxf(alter - 4.0, 0.0) / 13.0), 3.0, 52.0)

# Wohin das Stück unter Knoten i wachsen will, wenn niemand es hält.
static func soll(a: GrowAufbau, i: int, frei:= false) -> Vector3:
	var t: int = a.k_trieb[i]
	var w: float = a.t_winkel[t] * maxf(0.55, 1.0 - 0.06 * (a.k_nr[i] - 1))
	# Wer keine Spitze über sich hat, stellt sich steiler und übernimmt die Führung.
	if not frei and a.t_knoten[t] >= 0: w *= lerpf(0.30, 1.0, a.t_auf[t]) * (0.4 if a.netz_h > 0.0 and a.gebogen else 1.0)      # die Masche hält ihn gerade
	w *= PI * 0.45
	var r:= sin(w)
	# Kein Stängel wächst schnurgerade: Jedes Stück weicht ein paar Grad ab.
	var ab: Vector2 = a.k_eigen[i] if i < a.k_eigen.size() else Vector2.ZERO
	return Vector3(cos(a.t_kurs[t]) * r + ab.x, cos(w), sin(a.t_kurs[t]) * r + ab.y).normalized()

static func _dreh(von: Vector3, nach: Vector3) -> Quaternion:
	return Quaternion(von, nach) if von.dot(nach) > -0.999 else Quaternion(von.cross(Vector3(0.31, 0.2, 0.93)).normalized(), PI)
static func _zieh(d: Vector3, ziel: Vector3, f: float) -> Vector3:
	var c:= d.dot(ziel)
	if c > 0.99999: return ziel
	if c < -0.999: ziel = (ziel + Vector3(0.05, 0.02, 0.05)).normalized()
	return d.slerp(ziel, f).normalized()
# Höchstens so viele Grad auf das Ziel zu.
static func _bis(d: Vector3, ziel: Vector3, grad: float) -> Vector3:
	var w:= d.angle_to(ziel)
	return ziel if w <= deg_to_rad(grad) else _zieh(d, ziel, deg_to_rad(grad) / w)

# Wie das Stück stünde, wenn es natürlich an dem darunter säße.
static func natuerlich(a: GrowAufbau, i: int) -> Vector3:
	var v: int = a.k_vor[i]
	var s:= soll(a, i)
	if v < 0 or not a.gebogen: return s
	var sv:= soll(a, v)
	return s if sv.is_equal_approx(a.k_ri[v]) else (_dreh(sv, a.k_ri[v]) * s).normalized()

# Ein Durchgang vom Boden zur Spitze. neu: Knoten -> Richtung, die jemand vorgibt.
# Gibt zurück, um wie viel Grad sich das am stärksten bewegte Stück gedreht hat.
static func bewege(a: GrowAufbau, tage: float, neu:= {}) -> float:
	var alt: PackedVector3Array = a.k_ri.duplicate()
	var meist:= 1.0
	for i in a.k_leben.size():
		if a.t_leben[a.k_trieb[i]] == 0: continue
		var v: int = a.k_vor[i]
		var d: Vector3 = alt[i]
		if neu.has(i): d = neu[i]
		elif a.k_halt[i] == FREI or a.k_halt[i] == KNICK:
			if v >= 0 and not a.k_ri[v].is_equal_approx(alt[v]): d = (_dreh(alt[v], a.k_ri[v]) * d).normalized()
			if tage > 0.0 and a.k_halt[i] == FREI:
				var w:= weich(a.k_alter[i] * a.lignin)
				if w > 0.0:
					d = _zieh(d, soll(a, i), 1.0 - exp( - RICHTET * w * tage))
					d = _zieh(d, natuerlich(a, i), 1.0 - exp( - GERADE * w * tage))
		if d != alt[i]:
			a.k_ri[i] = d
			meist = minf(meist, d.dot(alt[i]))
	a._alt = true
	return rad_to_deg(acos(clampf(meist, -1.0, 1.0)))

# Wie sehr die Spitze des Triebs noch über Knoten i steht: 1 senkrecht darüber wie von Natur
# aus, 0 auf gleicher Höhe. So stark hält sie die Knospe dort zurück.
static func ueberragt(a: GrowAufbau, i: int, spitze: int, frei_hoch: float) -> float:
	if not a.gebogen or spitze < 0: return 1.0
	return clampf((a._orte[spitze].y - a._orte[i].y + 0.004) / (frei_hoch + 0.004), 0.0, 1.0)

# Triebe neigen sich dahin, wo mehr Licht ist, also weg von ihren Nachbarn.
static func weiche_aus(a: GrowAufbau, spitzen: PackedInt32Array, tage: float) -> void:
	var p:= PackedVector2Array()
	for t in spitzen.size(): p.append(Vector2(a._orte[spitzen[t]].x, a._orte[spitzen[t]].z) if spitzen[t] >= 0 else Vector2.ZERO)
	for t in range(1, spitzen.size()):
		if a.t_leben[t] == 0 or spitzen[t] < 0: continue
		var weg:= p[t] * (1.5 if a.netz_h < 0.0 else 0.3)
		for q in spitzen.size():
			if q == t or a.t_leben[q] == 0 or spitzen[q] < 0: continue
			var ab:= p[t] - p[q]
			var d:= ab.length()
			if d > 0.001 and d < 0.25: weg += ab / d * exp( - d * d / 0.008)
		if weg.length() > 0.05: a.t_kurs[t] = lerp_angle(a.t_kurs[t], weg.angle(), clampf(tage * 0.3 * minf(weg.length(), 1.0), 0.0, 1.0))

# --- Mit Schnur ------------------------------------------------------------------------------
static func _knoten(a: GrowAufbau, t: int) -> PackedInt32Array:
	var l:= PackedInt32Array()
	for i in a.k_trieb.size(): if a.k_trieb[i] == t: l.append(i)
	return l

# Legt einen Trieb in Richtung kurs flach und bindet ihn an. Die letzten Stücke bleiben frei.
# steil: wie viel er dabei noch ansteigt (Bogenmaß). ab_hoehe: nur was darüber ist. grenze: so weit
# vom Stamm darf er weg, danach geht es im Bogen außen herum, wie man es am Topfrand macht.
static func lege(a: GrowAufbau, t: int, kurs: Vector3, steil: float, art: int, decke: float, frei:= 2, ab_hoehe:= -1.0, grenze:= -1.0) -> bool:
	var l:= _knoten(a, t)
	var neu:= {}
	var gelegt:= {}
	var ort:= {}
	var k:= kurs
	for j in l.size() - frei:
		var i: int = l[j]
		if a.k_halt[i] != FREI or a._orte[i].y < ab_hoehe: continue
		var v: int = a.k_vor[i]
		var d: Vector3 = a.k_ri[i]
		var dv: Vector3 = Vector3.UP
		if v >= 0:
			dv = gelegt.get(v, a.k_ri[v])
			if gelegt.has(v): d = (_dreh(a.k_ri[v], dv) * d).normalized()
		var p: Vector3 = ort.get(v, a._orte[v] if v >= 0 else Vector3.ZERO)
		if grenze > 0.0: k = _herum(a, p, k, a.k_intern[i], grenze, art == NETZ)
		d = _bis(d, (k * cos(steil) + Vector3.UP * sin(steil)).normalized(), biegsam(a.k_alter[i] * a.lignin))
		ort[i] = p + d * a.k_intern[i]
		neu[i] = d
		gelegt[i] = d
	if neu.is_empty(): return false
	a.gebogen = true
	bewege(a, 0.0, neu)
	for i in neu: a.k_halt[i] = art
	for i in neu: a.k_decke[i] = 9.0
	a._gestalt()
	for i in neu: a.k_decke[i] = decke if decke > 0.0 else a._orte[i].y
	a.t_fest[t] = 1
	# Was an dem gedrehten Stück sitzt, wächst jetzt dahin, wohin es von dort aus zeigt.
	for s in a.t_knoten.size():
		var an: int = a.t_knoten[s]
		if an < 0 or not neu.has(an): continue
		_neue_seite(a, s, kurs)
	a._unruhe = true
	a.haltung_nr += 1
	a._gestalt()
	return true

# Käme das nächste Stück über die Grenze, dreht der Kurs an ihr entlang.
static func _herum(a: GrowAufbau, p: Vector3, k: Vector3, lang: float, grenze: float, eckig: bool) -> Vector3:
	var q:= p + k * lang * 1.3
	var weit:= maxf(absf(q.x), absf(q.z)) if eckig else Vector2(q.x, q.z).length()
	if weit <= grenze: return k
	var aus:= Vector3(q.x, 0, q.z).normalized()
	if eckig: aus = Vector3(signf(q.x), 0, 0) if absf(q.x) > absf(q.z) else Vector3(0, 0, signf(q.z))
	if k.dot(aus) <= 0.0: return k
	var quer:= aus.cross(Vector3.UP)
	var s:= k.dot(quer)
	if absf(s) < 0.05: s = 1.0 if a.saat % 2 == 0 else -1.0
	return (quer * signf(s) - aus * clampf((weit - grenze) / 0.08, 0.05, 0.8)).normalized()

static func _neue_seite(a: GrowAufbau, s: int, _kurs: Vector3) -> void:
	var an: int = a.t_knoten[s]
	var dreh:= _dreh(soll(a, an), a.k_ri[an])
	var aus: Vector3 = dreh * Vector3(cos(a.t_azimut[s]), 0, sin(a.t_azimut[s]))
	# Zeigt die Knospe nach oben oder unten, kommt der Trieb an der Seite heraus.
	if Vector2(aus.x, aus.z).length() < 0.45: aus = a.k_ri[an].cross(Vector3.UP) * (1.0 if s % 2 == 0 else -1.0)
	a.t_azimut[s] = atan2(aus.z, aus.x)
	a.t_kurs[s] = a.t_azimut[s]

# Wo ist von hier aus am meisten Platz? Nie über die Grenze, ungern scharf um die Ecke.
static func kurs(a: GrowAufbau, ort: Vector3, vorher: Vector3, grenze: float, eigen: int, schritt:= 0.10, hinaus:= 0.35, nur_spitzen:= false) -> Vector3:
	var punkte:= PackedVector2Array()
	for i in a.k_trieb.size():
		if a.t_leben[a.k_trieb[i]] == 0 or a.k_trieb[i] == eigen: continue
		if (a.k_halt[i] != FREI and not nur_spitzen) or a.k_nr[i] >= a.t_nr[a.k_trieb[i]]: punkte.append(Vector2(a._orte[i].x, a._orte[i].z))
	var aussen:= Vector2(ort.x, ort.z)
	# Hängt die Pflanze zu einer Seite, wird zur anderen gebunden.
	var mitte:= Vector2.ZERO
	for q in punkte: mitte += q / punkte.size()
	var best:= -99.0
	var wahl:= Vector3.RIGHT
	for n in 24:
		var w:= TAU * n / 24.0
		var ri:= Vector3(cos(w), 0, sin(w))
		var wert:= 0.0
		if vorher != Vector3.ZERO:
			var ab:= ri.angle_to(vorher)
			if ab > PI * (0.8 if nur_spitzen else 0.62): continue
			wert -= 0.7 * pow(ab / (PI * 0.5), 2.0)
		var p:= aussen + Vector2(ri.x, ri.z) * schritt
		var raus:= maxf(absf(p.x), absf(p.y)) - grenze
		if raus > 0.0: wert -= 0.6 + 40.0 * raus
		for q in punkte: wert -= exp( - p.distance_squared_to(q) / 0.0072)
		if aussen.length() > 0.02: wert += hinaus * aussen.normalized().dot(Vector2(ri.x, ri.z))
		wert -= 9.0 * mitte.dot(Vector2(ri.x, ri.z))
		if wert > best + 0.0001:
			best = wert
			wahl = ri
	return wahl

static func _lage(a: GrowAufbau, t: int) -> Vector3:
	# In welche Richtung liegt der Trieb schon?
	var r:= Vector3.ZERO
	for i in a.k_trieb.size(): if a.k_trieb[i] == t and (a.k_halt[i] == SCHNUR or a.k_halt[i] == NETZ): r = a.k_ri[i]
	r.y = 0.0
	return r.normalized() if r.length() > 0.2 else Vector3.ZERO

static func _spitzen(a: GrowAufbau) -> Dictionary:
	var d:= {}
	for i in a.k_trieb.size(): if a.t_leben[a.k_trieb[i]] == 1: d[a.k_trieb[i]] = i
	return d

# Einmal herunterbinden, wie man es bei LST macht: erst den Haupttrieb, dann jeden, der über
# die anderen hinausragt. Alles soll auf einer Höhe enden. Gibt zurück, wie viele Schnüre es sind.
static func binde(a: GrowAufbau, flach:= 0.8) -> int:
	a._sortiere()
	var grenze:= 0.5 * sqrt(a.flaeche) - 0.04
	var steil:= lerpf(PI * 0.42, 0.0, clampf(flach / 0.8, 0.0, 1.0))
	var zahl:= 0
	if a.t_leben[0] == 1 and _lage(a, 0) == Vector3.ZERO and a.t_nr[0] >= 5:
		var k:= Vector3(cos(a.t_azimut[0]), 0, sin(a.t_azimut[0]))
		if lege(a, 0, k, steil, SCHNUR, 0.0, 2, -1.0, grenze): zahl += 1
	# Die anderen, von oben nach unten.
	for runde in 24:
		var sp:= _spitzen(a)
		var hoch:= []
		for t in sp: if a.t_nr[t] >= 3: hoch.append(a._orte[sp[t]].y)
		if hoch.size() < 2: break
		hoch.sort()
		var ebene: float = hoch[int(hoch.size() * 0.35)]
		var wer:= -1
		var wer_y:= ebene + 0.04
		for t in sp:
			if a._gebunden_heute.has(t) or a.t_nr[t] < 4: continue
			if a._orte[sp[t]].y > wer_y:
				wer_y = a._orte[sp[t]].y
				wer = t
		if wer < 0: break
		a._gebunden_heute[wer] = true
		var erster:= -1
		var lang:= 0.0
		for i in _knoten(a, wer):
			if a.k_halt[i] != FREI: continue
			if erster < 0: erster = i
			lang += a.k_intern[i]
		if erster < 0 or lang < 0.05: continue
		var fuss: Vector3 = a._orte[a.k_vor[erster]] if a.k_vor[erster] >= 0 else Vector3.ZERO
		var k2:= kurs(a, fuss, _lage(a, wer), grenze, wer)
		var st:= clampf(asin(clampf((ebene - fuss.y) / lang, -0.1, 0.95)), steil, PI * 0.42)
		if lege(a, wer, k2, st, SCHNUR, 0.0, 2, -1.0, grenze): zahl += 1
	a._gebunden_heute = {}
	return zahl

# Schnüre ab. Was verholzt ist, bleibt liegen, der Rest steht wieder auf.
static func loese(a: GrowAufbau, t:= -1, art:= SCHNUR) -> void:
	for i in a.k_halt.size(): if a.k_halt[i] == art and (t < 0 or a.k_trieb[i] == t): a.k_halt[i] = FREI
	for n in a.t_fest.size(): a.t_fest[n] = 0
	for i in a.k_halt.size(): if a.k_halt[i] == SCHNUR or a.k_halt[i] == NETZ: a.t_fest[a.k_trieb[i]] = 1
	a._unruhe = true
	a._alt = true

# Supercropping: innen weich drücken und umlegen. Der Knick bleibt, die Spitze steht wieder auf.
static func knicke(a: GrowAufbau, t: int) -> bool:
	a._sortiere()
	var l:= _knoten(a, t)
	if l.size() < 4: return false
	var i: int = l[int(l.size() * 0.5)]
	var k:= kurs(a, a._orte[i], _lage(a, t), 0.5 * sqrt(a.flaeche) - 0.04, t)
	a.gebogen = true
	bewege(a, 0.0, {i: (k + Vector3(0, -0.1, 0)).normalized()})
	a.k_halt[i] = KNICK
	a._unruhe = true
	a.haltung_nr += 1
	a._gestalt()
	return true

# --- Im Netz (Scrog) -----------------------------------------------------------------------------
# Das Netz liegt waagerecht. Wächst ein Trieb hindurch, wird er wieder darunter gezogen und zur
# nächsten freien Masche geführt. So wird aus einer Tanne eine Fläche.
static func spanne(a: GrowAufbau, hoch: float, masche:= 0.08, kante:= 0.0) -> void:
	a.netz_h = maxf(hoch, 0.08)
	a.netz_masche = clampf(masche, 0.03, 0.25)
	a.netz_kante = kante if kante > 0.0 else sqrt(a.flaeche)
	a.netz_flechten = true

static func nimm_ab(a: GrowAufbau) -> void:
	a.netz_h = -1.0
	loese(a, -1, NETZ)

static func _zelle(a: GrowAufbau, p: Vector3, seite: int) -> int:
	var x:= int(floor((p.x + a.netz_kante * 0.5) / a.netz_kante * seite))
	var z:= int(floor((p.z + a.netz_kante * 0.5) / a.netz_kante * seite))
	return x + z * seite if x >= 0 and z >= 0 and x < seite and z < seite else -1

# Wie viele Maschen schon Grün haben, 0 bis 1.
static func voll(a: GrowAufbau) -> float:
	if a.netz_h < 0.0: return 0.0
	a._sortiere()
	var seite:= maxi(1, int(round(a.netz_kante / a.netz_masche)))
	var da:= {}
	for i in a.k_trieb.size():
		if a.t_leben[a.k_trieb[i]] == 0 or a.k_leben[i] == 0 or a._orte[i].y < a.netz_h - 0.04: continue
		da[_zelle(a, a._orte[i], seite)] = true
		# Ein großes Blatt deckt mehr als die Masche, aus der es kommt.
		if a.k_blatt[i] > 0.6 * a.netz_masche * a.netz_masche:
			var w: float = a.t_azimut[a.k_trieb[i]] + a.k_nr[i] * (PI * 0.5 if GrowAufbau.paarweise(a.k_nr[i]) else 2.399)
			for s in ([0.0, PI] if GrowAufbau.paarweise(a.k_nr[i]) else [0.0]): da[_zelle(a, a._orte[i] + Vector3(cos(w + s), 0, sin(w + s)) * a.netz_masche, seite)] = true
	da.erase(-1)
	return float(da.size()) / float(seite * seite)

# Einmal alle Triebe nachziehen, die zu weit herausschauen. Gibt zurück, wie viele es waren.
static func flechte(a: GrowAufbau) -> int:
	if a.netz_h < 0.0: return 0
	a._sortiere()
	var grenze:= a.netz_kante * 0.5 - a.netz_masche * 0.5
	var sp:= _spitzen(a)
	var l:= []
	for t in sp: l.append([ - a._orte[sp[t]].y, t])
	l.sort()
	var zahl:= 0
	# Wer sorgfältig flicht, zieht früh nach. Wer schludert, lässt manche davonwachsen.
	var spiel:= lerpf(0.22, maxf(0.05, a.netz_masche * 0.7), clampf(a.netz_guete, 0.0, 1.0))
	for x in l:
		var t: int = x[1]
		var hier: Vector3 = a._orte[sp[t]]
		# Die Triebe von unten werden nach außen geführt. Was aus einem liegenden Trieb nach oben
		# kommt, darf in seiner Masche bleiben, solange dort Platz ist: Das werden die Spitzen.
		var an: int = a.t_knoten[t]
		var nachwuchs: bool = an >= 0 and a.k_halt[an] == NETZ
		if nachwuchs:
			var eng:= false
			for q in sp: if q != t and Vector2(a._orte[sp[q]].x - hier.x, a._orte[sp[q]].z - hier.z).length() < a.netz_masche * 0.9: eng = true
			if hier.y < a.netz_h + (spiel if eng else maxf(spiel * 2.2, 0.13)): continue
		elif hier.y < a.netz_h + spiel: continue
		var k:= _knoten(a, t)
		var ueber:= 0
		var fuss:= Vector3.ZERO
		for i in k:
			if a.k_halt[i] == FREI and a._orte[i].y >= a.netz_h - 0.005: ueber += 1
			else: fuss = a._orte[i]
		if ueber < 2: continue
		if fuss == Vector3.ZERO and a.t_knoten[t] >= 0: fuss = a._orte[a.t_knoten[t]]
		var ri:= kurs(a, fuss, _lage(a, t), grenze, t, maxf(a.netz_masche, 0.08), 0.0 if nachwuchs else 0.35, nachwuchs)
		if lege(a, t, ri, 0.0, NETZ, a.netz_h, 1, a.netz_h - 0.005, grenze): zahl += 1
	return zahl
