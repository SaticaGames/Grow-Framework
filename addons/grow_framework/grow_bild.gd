class_name GrowBild


const T:= "res://addons/grow_framework/texturen/"
const BLATT:= ["fieder", "fieder_dunkel", "fieder_lila"]

static var material: Callable

static var eigen: Callable
static var _mat:= {}
static var _st:= {}

static func _m(tex: String, f:= Color.WHITE) -> Material:
    var k:= tex + f.to_html()
    if not _mat.has(k) and material.is_valid(): _mat[k] = material.call(tex, f)
    if not _mat.has(k):
        var m:= StandardMaterial3D.new()
        m.albedo_color = f
        m.vertex_color_use_as_albedo = true
        if fein and tex in ["", "narbe"] and f == Color.WHITE: m.vertex_color_is_srgb = true
        m.roughness = 1.0
        m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
        if tex == "narbe": m.cull_mode = BaseMaterial3D.CULL_DISABLED
        elif tex != "":
            m.albedo_texture = load(T + tex + ".png")
            m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
        if tex.begins_with("fieder"):
            m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
            m.cull_mode = BaseMaterial3D.CULL_DISABLED
            m.backlight_enabled = true
            m.backlight = Color(0.16, 0.2, 0.06)
        _mat[k] = m
    return _mat[k]

# Was die Pflanze, die gerade gemalt wird, von den anderen unterscheidet.
static var _breit:= 1.0
static var _achse:= Vector3.UP       # entlang welcher Linie eine Blüte steht
static var _ton:= Color.WHITE
static func _wie_diese(p: GrowPflanze) -> void:
    _breit = 1.0
    _ton = Color.WHITE
    if p.bau == null: return
    _breit = p.bau.blattbreite
    # Viel Chlorophyll: dunkles, bläuliches Grün. Wenig: hell und gelblich.
    _ton = Color(1.14, 1.05, 0.80).lerp(Color(0.80, 0.93, 1.05), clampf((p.bau.chlorophyll - 0.72) / 0.56, 0.0, 1.0))

static func baue(p: GrowPflanze) -> Node3D:
    _wie_diese(p)
    if eigen.is_valid(): return eigen.call(p)
    _st = {}
    if p.bau != null:
        var war: = sparsam
        sparsam = sparsam or p.grob
        var bild: = botanisch(p)
        sparsam = war
        return bild
    var r: = RandomNumberGenerator.new()
    r.seed = p.saat
    var y0: = 0.0
    var ziel: = Node3D.new()
    if p.mit_topf:
        var k: = 0.5 if p.topf_liter < 5 else 1.0
        y0 = 0.3 * k
        _rund(_m("", (Color(0.17, 0.18, 0.2) if not p.substrat.tank else Color(0.1, 0.1, 0.11)) if k == 1.0 else Color(0.66, 0.36, 0.24)), Vector3.ZERO, [[0.0, 0.0], [0.0, 0.12 * k], [0.3 * k, 0.17 * k], [0.34 * k, 0.185 * k], [0.34 * k, 0.16 * k], [0.29 * k, 0.155 * k]], 10)
        _rund(_m("erde", (Color(1.5, 1.25, 0.75) if p.gemulcht else p.substrat.farbe).darkened(clampf(p.wasser / 100.0, 0, 1) * 0.55)), Vector3.ZERO, [[0.29 * k, 0.162 * k], [0.31 * k, 0.0]], 10)
    var w: = p.wuchs
    var blu: = clampf(p.bluete, 0.0, 1.0)
    var spaet: = clampf((p.bluete - 0.95) * 2.0, 0.0, 1.0)
    var h: = lerpf(0.05, 0.92 * p.gen("hoehe"), w) * (0.7 if p.gebunden else 1.0) * (1.0 - 0.1 * p.geknickt) * (1.0 + 0.25 * minf(blu, 0.6))
    var welk: = p.wasser < 15 or not p.lebt()
    var f: = Color.WHITE
    if p.mangel > 0.15: f = f.lerp(Color(0.95, 0.92, 0.6), minf(p.mangel, 0.8) * 0.4)
    if p.brand > 0.2: f = f.lerp(Color(1.4, 0.95, 0.45), minf(p.brand * 0.6, 0.6))
    if spaet > 0.0: f = f.lerp(Color(1.55, 1.25, 0.55), spaet * 0.55)
    if not p.lebt(): f = Color(1.2, 0.8, 0.45)
    var stamm: = _m("", Color(0.36, 0.46, 0.22))
    var jung: = w < 0.07
    var blatt: = _m("fieder_jung" if jung else BLATT[p.sorte.blatt])
    var o: = Vector3(0, y0, 0)
    _rohr(stamm, o, o + Vector3(0, h, 0), lerpf(0.005, 0.017, w), 5)
    if jung:
        for s in [-1.0, 1.0]: _faecher(blatt, o + Vector3(0, h, 0), Vector3(s, 0, 0), 0.4, 0.05, 3, f)
        return _fertig(ziel)


    var krank: = blatt
    var krank_oben: = false
    if p.mangel > 0.15 and p.lebt():
        var stoff: String = p.fehlt()
        krank = _m(BLATT[p.sorte.blatt] + MANGELBILD[stoff])
        krank_oben = stoff in ["ca", "fe", "s"]
    var krank_bis: = 0.12 + p.mangel * 1.05 if p.mangel > 0.15 else 0.0
    var knoten: = int(lerpf(2.0, 9.0, w))
    var g: = lerpf(0.08, 0.24, w)
    var spitzen: Array[Vector3] = []
    var dreh: = r.randf() * TAU
    for i in knoten:
        var t: = (i + 1.0) / (knoten + 0.5)
        var bm: Material = krank if (1.0 - t if krank_oben else t) < krank_bis else blatt
        for a in 2:
            var wi: = dreh + i * PI / 2 + PI * a + r.randf_range(-0.15, 0.15)
            var aus: = Vector3(sin(wi), 0, cos(wi))
            var lang: = lerpf(0.02, 0.26, w) * ((1.15 - 0.8 * t) if p.triebe < 2 else (1.05 - 0.45 * t)) * (1.35 if p.gebunden else 1.0)
            var start: = o + Vector3(0, h * lerpf(0.12, 0.93, t), 0)
            var ende: = start + aus * lang + Vector3(0, lang * (0.25 if welk else 0.9), 0)
            if lang > 0.04: _rohr(stamm, start, ende, lerpf(0.004, 0.008, w), 4)
            if not (p.entlaubt > 0 and (i + a) % 2 == 0 and i < knoten - 2) and not (p.lolli and t < 0.38) and not (p.schwazz > 0 and i < knoten - 1):
                var q: = aus.rotated(Vector3.UP, 0.6)
                var stiel: = start + q * g * 0.45 + Vector3(0, g * 0.05, 0)
                _rohr(stamm, start, stiel, 0.003, 3)
                _faecher(bm, stiel, q, -1.0 if welk else r.randf_range(-0.1, 0.25), g * (1.2 - 0.5 * t) * r.randf_range(0.85, 1.1), 7 if w > 0.35 else 5, f * r.randf_range(0.86, 1.04))
            if lang > 0.06:
                _faecher(bm, ende, aus, 0.5, g * 0.55, 5, f * 1.04)
                if t > 0.3: spitzen.append(ende)
            for n in int(p.plage * 5) + (1 if p.plage > 0 else 0): _rund(_m("", Color(0.95, 0.95, 0.9)), ende + Vector3(r.randf_range(-0.05, 0.05), r.randf_range(-0.02, 0.04), r.randf_range(-0.05, 0.05)), [[0.0, 0.0], [0.004, 0.005], [0.008, 0.0]], 4)
    for k in 3: _faecher(blatt, o + Vector3(0, h, 0), Vector3(sin(dreh + k * 2.1), 0, cos(dreh + k * 2.1)), 0.9, g * 0.35, 5, f * 1.08)
    if not p.weiblich and blu > 0.08:
        for q in spitzen + [o + Vector3(0, h, 0)]:
            for k in 7: _rund(_m("", Color(0.72, 0.8, 0.42)), q + Vector3(r.randf_range(-0.035, 0.035), -0.03 + k * 0.016, r.randf_range(-0.035, 0.035)), [[0.0, 0.0], [0.006, 0.007 + 0.006 * blu], [0.016, 0.0]], 5)
    elif blu > 0.03:
        var kn: = _m("knospe%d" % p.sorte.knospe if p.lebt() else "knospe_trocken")
        var dick: = blu * (0.65 if p.samen else 1.0)
        if p.triebe > 1:
            for k in p.triebe:
                var wi: = TAU * k / p.triebe + dreh
                var q: = o + Vector3(sin(wi), 0, cos(wi)) * (0.08 + 0.02 * p.triebe) * (1.3 if p.gebunden else 1.0)
                _rohr(stamm, o + Vector3(0, h * 0.55, 0), q + Vector3(0, h * 0.92, 0), 0.008, 4)
                _cola(kn, blatt, q + Vector3(0, h * 0.82, 0), 0.02 + 0.045 * dick, 0.06 + 0.22 * dick, r, f)
        else: _cola(kn, blatt, o + Vector3(0, h - 0.1, 0), 0.025 + 0.05 * dick, 0.08 + 0.3 * dick, r, f)
        for i in mini(spitzen.size(), 14): _cola(kn, blatt, spitzen[spitzen.size() - 1 - i] - Vector3(0, 0.015, 0), 0.016 + 0.035 * dick, 0.04 + 0.13 * dick, r, f)
    for k in int(p.schimmel * 14) + (2 if p.schimmel > 0 else 0): _rund(_m("", Color(0.72, 0.72, 0.68)), o + Vector3(r.randf_range(-0.09, 0.09), h * r.randf_range(0.55, 0.95), r.randf_range(-0.09, 0.09)), [[0.0, 0.0], [0.015, 0.02], [0.03, 0.0]], 5)
    return _fertig(ziel)


static func _faecher(m: Material, p: Vector3, aus: Vector3, neig: float, g: float, finger: int, f: Color) -> void :
    var seite:= aus.cross(Vector3.UP).normalized()
    var oben:= (Vector3.UP * cos(neig) - aus * sin(neig)).normalized()
    var vor:= (aus * cos(neig) + Vector3.UP * sin(neig) * 0.4).normalized()
    var halb:= finger / 2
    for k in finger:
        var o:= float(k - halb) / maxf(halb, 1)
        var lang:= g * (1.0 - 0.55 * o * o)
        var r:= (vor * cos(o * 1.25) + seite * sin(o * 1.25) + Vector3.UP * 0.08 - oben * 0.05 * absf(o)).normalized()
        var quer:= r.cross(oben).normalized() * lang * 0.12
        var spitze:= p + r * lang - Vector3(0, lang * 0.12 * absf(o), 0)
        _quad(m, p - quer * 0.3, p + quer * 0.3, spitze + quer, spitze - quer, Vector2(0, 0), Vector2(1, 1), f, true)

static func _cola(kn: Material, blatt: Material, p: Vector3, rad: float, h: float, r: RandomNumberGenerator, f: Color) -> void :
    var n: = maxi(3, int(h / 0.022))
    for i in n:
        var t: = float(i) / (n - 1)
        var rr: = rad * (1.0 - 0.55 * t) * r.randf_range(0.85, 1.12) * (0.75 + 0.25 * sin(t * PI + 0.4))
        var o: = p + Vector3(r.randf_range(-0.2, 0.2) * rad, t * h, r.randf_range(-0.2, 0.2) * rad)
        _knolle(kn, o, rr, r, lerpf(0.86, 1.08, t))
        if i % 2 == 0 and t < 0.85: _faecher(blatt, o + Vector3(0, rr, 0), Vector3(sin(i * 2.3), 0.2, cos(i * 2.3)).normalized(), 0.7, rr * 2.4, 3, f * 1.05)




static func _knolle(m: Material, p: Vector3, rr: float, r: RandomNumberGenerator, hell: float) -> void :
    var ringe: = [[-0.1, 0.42], [0.45, 1.0], [1.15, 0.94], [2.0, 0.0]]
    var pkt: = []
    for i in 4:
        var reihe: = []
        for s in 6:
            var w: = TAU * s / 6.0 + i * 0.4
            var q: float = ringe[i][1] * rr * r.randf_range(0.8, 1.16)
            reihe.append(p + Vector3(sin(w) * q, ringe[i][0] * rr + r.randf_range(-0.12, 0.12) * rr, cos(w) * q))
        pkt.append(reihe)
    var u0: = r.randf()
    var v0: = r.randf()
    var breit: = TAU * rr / 6.0 / 0.11
    for i in 3:
        var f: Color = Color.WHITE * (hell * float([0.86, 1.08, 1.18][i]))
        for s in 6:
            var t: int = (s + 1) % 6
            _quad(m, pkt[i][s], pkt[i][t], pkt[i + 1][t], pkt[i + 1][s], Vector2(u0 + s * breit, v0 - ringe[i + 1][0] * rr / 0.11), Vector2(u0 + (s + 1) * breit, v0 - ringe[i][0] * rr / 0.11), f)

# Sammelt die Vierecke eines Materials. Von Hand gefüllte Felder statt SurfaceTool: Eine Pflanze
# im Netz hat zehntausende davon, so malt sie gut anderthalbmal so schnell.
class Haufen:
    var v:= PackedVector3Array()
    var n:= PackedVector3Array()
    var u:= PackedVector2Array()
    var c:= PackedColorArray()
    var x:= PackedInt32Array()
    var k:= 0
    var platz:= 0
    func viereck(a: Vector3, b: Vector3, c1: Vector3, d: Vector3, nn: Vector3, u0: Vector2, u1: Vector2, f: Color) -> void :
        var i:= k
        if i + 4 > platz:
            platz = maxi(256, platz * 2)
            v.resize(platz)
            n.resize(platz)
            u.resize(platz)
            c.resize(platz)
            x.resize(platz / 4 * 6)
        v[i] = a; v[i + 1] = b; v[i + 2] = c1; v[i + 3] = d
        n[i] = nn; n[i + 1] = nn; n[i + 2] = nn; n[i + 3] = nn
        u[i] = Vector2(u0.x, u1.y); u[i + 1] = u1; u[i + 2] = Vector2(u1.x, u0.y); u[i + 3] = u0
        c[i] = f; c[i + 1] = f; c[i + 2] = f; c[i + 3] = f
        var j:= i / 4 * 6
        x[j] = i; x[j + 1] = i + 3; x[j + 2] = i + 2; x[j + 3] = i; x[j + 4] = i + 2; x[j + 5] = i + 1
        k = i + 4
    func gib(mesh: ArrayMesh) -> void :
        if k == 0: return
        v.resize(k); n.resize(k); u.resize(k); c.resize(k); x.resize(k / 4 * 6)
        var l:= []
        l.resize(Mesh.ARRAY_MAX)
        l[Mesh.ARRAY_VERTEX] = v; l[Mesh.ARRAY_NORMAL] = n; l[Mesh.ARRAY_TEX_UV] = u; l[Mesh.ARRAY_COLOR] = c; l[Mesh.ARRAY_INDEX] = x
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l)

static func _quad(m: Material, a: Vector3, b: Vector3, c: Vector3, d: Vector3, u0:= Vector2.ZERO, u1:= Vector2.ONE, f:= Color.WHITE, hoch:= false) -> void :
    if not _st.has(m): _st[m] = Haufen.new()
    var n:= (b - a).cross(d - a)
    if n.length() < 1e-12: n = (c - b).cross(d - b)
    n = n.normalized()
    if hoch and n.y < 0: n = - n
    f.a = 1.0
    _st[m].viereck(a, b, c, d, n, u0, u1, f)

static func _rund(m: Material, p: Vector3, ringe: Array, seiten:= 6) -> void :
    for i in ringe.size() - 1:
        for s in seiten:
            var w0:= TAU * s / seiten
            var w1:= TAU * (s + 1) / seiten
            var d0:= Vector3(sin(w0), 0, cos(w0))
            var d1:= Vector3(sin(w1), 0, cos(w1))
            var u:= Vector3(0, ringe[i][0], 0)
            var o:= Vector3(0, ringe[i + 1][0], 0)
            _quad(m, p + d0 * ringe[i][1] + u, p + d1 * ringe[i][1] + u, p + d1 * ringe[i + 1][1] + o, p + d0 * ringe[i + 1][1] + o, Vector2(float(s) / seiten, 0), Vector2(float(s + 1) / seiten, 1))

static func _rohr(m: Material, a: Vector3, b: Vector3, r: float, seiten:= 4) -> void :
    var y:= (b - a).normalized()
    var x:= y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
    var z:= x.cross(y)
    for s in seiten:
        var w0:= TAU * s / seiten
        var w1:= TAU * (s + 1) / seiten
        var d0:= (x * sin(w0) + z * cos(w0)) * r
        var d1:= (x * sin(w1) + z * cos(w1)) * r
        _quad(m, a + d0, a + d1, b + d1, b + d0)

# Ein Stück Trieb als Bogen: Anfang, Ende, die Richtungen dort und die Dicken.
static func _bogen(m: Material, a: Vector3, b: Vector3, ta: Vector3, tb: Vector3, ra: float, rb: float, seiten:= 5) -> void :
    var lang:= a.distance_to(b)
    if lang < 0.0005: return
    var n:= clampi(int(ceil(rad_to_deg(ta.angle_to(tb)) / 9.0)) + 1, 1, 2 if sparsam else 6)
    var ringe:= []
    var x:= ta.cross(Vector3.FORWARD if absf(ta.z) < 0.9 else Vector3.RIGHT).normalized()
    for k in n + 1:
        var t:= float(k) / n
        var t2:= t * t
        var t3:= t2 * t
        var p:= a * (2 * t3 - 3 * t2 + 1) + ta * lang * (t3 - 2 * t2 + t) + b * (-2 * t3 + 3 * t2) + tb * lang * (t3 - t2)
        var y:= (a * (6 * t2 - 6 * t) + ta * lang * (3 * t2 - 4 * t + 1) + b * (-6 * t2 + 6 * t) + tb * lang * (3 * t2 - 2 * t)).normalized()
        x = (x - y * x.dot(y)).normalized()
        var z:= x.cross(y)
        var ring:= []
        for s in seiten: ring.append(p + (x * sin(TAU * s / seiten) + z * cos(TAU * s / seiten)) * lerpf(ra, rb, t))
        ringe.append(ring)
    for k in n: for s in seiten:
        var s1:= (s + 1) % seiten
        _quad(m, ringe[k][s], ringe[k][s1], ringe[k + 1][s1], ringe[k + 1][s])

static func _fertig(ziel: Node3D) -> Node3D:
    var mesh:= ArrayMesh.new()
    for m in _st:
        if _st[m].k == 0: continue
        _st[m].gib(mesh)
        mesh.surface_set_material(mesh.get_surface_count() - 1, m)
    var mi:= MeshInstance3D.new()
    mi.mesh = mesh
    ziel.add_child(mi)
    _st = {}
    return ziel


# ---------------------------------------------------------------------------
# Die botanische Zeichnung: gezeichnet wird, was wirklich da ist.
# Jeder Trieb, jeder Knoten, jedes Blatt mit seiner Fingerzahl und seiner
# eigenen Farbe, jede Knospe mit ihrer eigenen Größe.
# ---------------------------------------------------------------------------

# Weniger Dreiecke, wenn viele Pflanzen im Bild sind.
static var sparsam:= false
# Für Filme und Nahaufnahmen: Kelche mit runder Form, nach außen geneigt, mit Harz darauf.
# Kostet etwa das Dreifache an Dreiecken je Blüte, darum im Spiel aus.
static var fein:= false
# Für Filme: Jedes Organ würfelt mit eigener Saat. Sonst springen beim Wachsen alle Blätter,
# sobald irgendwo eines dazukommt.
static var ruhig:= false
# Nur Stamm, Triebe, Schnüre und Netz: So sieht man, wie sie gebaut ist.
static var nur_holz:= false
# Zeichnet ein Spiel sein eigenes Netz, hier ausschalten.
static var netz_malen:= true

# Zeichen am Blatt -> eigene Textur. Über die Farbe allein ginge es nicht: Vertexfarben
# werden bei 1,0 abgeschnitten, ein grünes Blatt wird so nie gelb.
const MANGELBILD:= {"n": "_n", "s": "_n", "p": "_p", "k": "_k", "mg": "_mg", "ca": "_ca", "fe": "_fe", "hitze": "_k", "licht": "_fe", "wind": "_ca", "frass": "_frass"}

static var _genau:= 1.0

static func botanisch(p: GrowPflanze) -> Node3D:
    var a: GrowAufbau = p.bau
    _wie_diese(p)
    a._sortiere()
    var r:= RandomNumberGenerator.new()
    r.seed = p.saat
    var ziel:= Node3D.new()
    var y0:= 0.0
    if p.mit_topf:
        var k: float = clampf(pow(p.topf_liter / 11.0, 0.333), 0.42, 2.2) * 0.8
        y0 = 0.3 * k
        var feucht: float = clampf(p.wasser / 100.0, 0.0, 1.0)
        _rund(_m("", Color(0.17, 0.18, 0.2) if p.topf_liter >= 5.0 else Color(0.66, 0.36, 0.24)), Vector3.ZERO, 
            [[0.0, 0.0], [0.0, 0.12 * k], [0.3 * k, 0.17 * k], [0.34 * k, 0.185 * k], [0.34 * k, 0.16 * k], [0.29 * k, 0.155 * k]], 10)
        var erde: Color = (Color(1.5, 1.25, 0.75) if p.gemulcht else p.substrat.farbe).darkened(snappedf(feucht, 0.2) * 0.5)
        _rund(_m("erde", erde), Vector3.ZERO, [[0.29 * k, 0.162 * k], [0.31 * k, 0.0]], 10)
    var o:= Vector3(0, y0, 0)
    var lebt:= p.lebt()
    var welk: float = clampf((0.55 - p.saft) * 2.2, 0.0, 1.0) if lebt else 1.0
    # Anthocyan färbt Stängel und Stiele rötlich, bei manchen kaum, bei manchen kräftig.
    var lila: bool = not p.genom.is_empty() and GrowGenetik.lila(p.genom)
    var rot: float = snappedf(clampf((a.anthocyan - 0.95) * 0.9 + (0.22 if lila else 0.0), 0.0, 0.8), 0.1)
    var holz:= _m("", Color(0.36, 0.46, 0.22).lerp(Color(0.42, 0.24, 0.24), rot * 0.7) if lebt else Color(0.5, 0.42, 0.26))
    var stielfarbe:= _m("", Color(0.45, 0.55, 0.26).lerp(Color(0.60, 0.25, 0.32), rot) if lebt else Color(0.5, 0.42, 0.26))
    var stiel_lila:= _m("", Color(0.5, 0.2, 0.38))
    var tex: String = BLATT[p.sorte.blatt]
    var n:= a.k_leben.size()

    # Keimblätter: rund und glatt, nicht gezackt.
    if n <= 4 and lebt:
        var q: Vector3 = o + a._orte[0]
        _rohr(holz, o, q, 0.0018, 4)
        for s in [0.0, PI]:
            var ri:= Vector3(cos(a.t_azimut[0] + s), 0.18, sin(a.t_azimut[0] + s)).normalized()
            _blatt(_m("", Color(0.42, 0.62, 0.26)), q, ri, 0.017, 0.006, 0.0, Color.WHITE)

    # Stamm und Zweige. Wie dick ein Stück ist, sagt, was darüber hängt: Der Querschnitt trägt
    # und versorgt alles, was von ihm abgeht (Rohrmodell, Shinozaki u.a. 1964).
    var stammdicke: float = clampf(0.0035 + 0.0042 * sqrt(a.m_stamm * 0.35), 0.0018, 0.02)
    var last:= PackedFloat32Array()
    last.resize(n)
    for i in range(n - 1, -1, -1):
        if a.t_leben[a.k_trieb[i]] == 0: continue
        last[i] += 1.0
        if a.k_vor[i] >= 0: last[a.k_vor[i]] += last[i]
    var alles: float = maxf(last[0], 1.0) if n > 0 else 1.0
    # Die Richtung am Knoten ist die Mitte zwischen dem Stück darunter und dem darüber.
    var tangente:= PackedVector3Array()
    tangente.resize(n)
    for i in n: tangente[i] = a.k_ri[i]
    for i in n:
        var v: int = a.k_vor[i]
        if v >= 0 and a.k_trieb[v] == a.k_trieb[i]: tangente[v] = (a.k_ri[v] + a.k_ri[i]).normalized() if a.k_ri[v].dot(a.k_ri[i]) > -0.95 else a.k_ri[v]
    for i in n:
        var t: int = a.k_trieb[i]
        if a.t_leben[t] == 0: continue
        var v: int = a.k_vor[i]
        var hier: float = maxf(stammdicke * lerpf(0.05, 1.0, pow(last[i] / alles, 0.5)), 0.0014)
        var eigen_unten:= v >= 0 and a.k_trieb[v] == t
        var unten: float = maxf(stammdicke * lerpf(0.05, 1.0, pow((last[v] if eigen_unten else last[i] + 0.5) / alles, 0.5)), 0.0014) if v >= 0 else hier * 1.12
        # Ein Seitentrieb kommt schräg aus der Achsel und dreht dann in seine Richtung.
        var ta: Vector3 = tangente[v] if eigen_unten else (Vector3.UP if v < 0 else (a.k_ri[i] + a.k_ri[v] * 0.25).normalized())
        _bogen(holz, o + (a._orte[v] if v >= 0 else Vector3.ZERO), o + a._orte[i], ta, tangente[i], unten, hier, 4 if sparsam else 6)
    _schnuere(a, o, y0)
    if nur_holz or p.nur_holz: return _fertig(ziel)

    # Blätter: jedes an seinem Knoten, mit seiner Fingerzahl, Größe und seinem Mangelbild.
    for i in n:
        if a.k_leben[i] == 0 or a.k_blatt[i] < 0.0003: continue
        if ruhig: r.seed = p.saat * 4099 + i
        var t: int = a.k_trieb[i]
        if a.t_leben[t] == 0: continue
        var nr: int = a.k_nr[i]
        if nr == 1 and a.t_knoten[t] < 0: continue
        var paar:= GrowAufbau.paarweise(nr)
        var finger: int = a.finger_an(i)
        if sparsam: finger = mini(finger, 5)
        var eins: float = a.k_blatt[i] * (0.5 if paar else 1.0)
        # Länge des Mittelfingers aus der echten Fläche.
        var quadrate:= 0.0
        for k in finger: quadrate += pow(_fingerlaenge(k, finger), 2.0)
        var lang: float = sqrt(eins / (0.165 * quadrate))
        var zeichen: String = GrowAufbau.ZEICHEN[a.k_zeichen[i]]
        var bild:= tex
        if not lebt: bild = tex + "_welk"
        elif zeichen != "" and (a.k_mangel[i] > 0.22 or a.k_schaden[i] > 0.12): bild = tex + MANGELBILD[zeichen]
        elif a.k_alter[i] < 5.0 and p.sorte.blatt != 2: bild = "fieder_jung"
        var az: float = a.t_azimut[t] + float(nr) * (PI * 0.5 if paar else 2.399)
        var hell: float = r.randf_range(0.86, 1.0)
        for s in ([0.0, PI] if paar else [0.0]):
            var aus:= _blattseite(a, i, az + s)
            var stiel: float = lang * lerpf(0.2, 0.55, clampf(lang / 0.16, 0.0, 1.0))
            var kopf: Vector3 = o + a._orte[i] + aus * stiel * 0.85 + Vector3(0, stiel * lerpf(0.5, -0.5, welk), 0)
            _rohr(stiel_lila if zeichen == "p" else stielfarbe, o + a._orte[i], kopf, 0.0012, 3)
            # Pralle Blätter stehen leicht schräg nach oben, durstige hängen am Stiel herunter.
            var neig: float = lerpf(0.12, -1.25, welk) - lang * 0.9 + r.randf_range(-0.1, 0.1)
            _hand(_m(bild), kopf, aus, neig, lang, finger, Color(hell, hell, hell) * (_ton if lebt and bild == tex else Color.WHITE))

    # Blüten: jede so dick, wie sie wirklich ist. Bei sehr vielen bekommt jede weniger Kelche,
    # sonst dauert das Malen zu lange. Auf dem Bild sind sie dann ohnehin kleiner.
    var bluehend:= 0
    for g in a.k_knospe: if g >= 0.01: bluehend += 1
    _genau = clampf(110.0 / maxf(bluehend, 1.0), 0.3, 1.0)
    var darueber:= PackedInt32Array()     # der nächste Knoten am selben Trieb
    darueber.resize(n)
    darueber.fill(-1)
    for i in n: if a.k_vor[i] >= 0 and a.k_trieb[a.k_vor[i]] == a.k_trieb[i]: darueber[a.k_vor[i]] = i
    var kn: Material = _m("knospe%d" % p.sorte.knospe if lebt else "knospe_trocken")
    var reif: float = snappedf(clampf(p.bluete, 0.0, 1.4), 0.1)
    var narbe: Color = Color(0.95, 0.94, 0.85).lerp(Color(0.86, 0.45, 0.16), clampf((reif - 0.45) * 1.9, 0.0, 1.0)).lerp(Color(0.5, 0.26, 0.14), clampf((reif - 1.0) * 2.2, 0.0, 1.0))
    if lila: _ton = _ton * Color.WHITE.lerp(Color(1.10, 0.62, 1.25), clampf((reif - 0.55) * 1.6, 0.0, 1.0) * clampf(0.35 * a.anthocyan, 0.15, 0.7))
    for i in n:
        if a.t_leben[a.k_trieb[i]] == 0: continue
        if a.k_pollen[i] == 1:
            _pollen(o + a._orte[i], a.k_reife[i], r)
            continue
        if a.k_knospe[i] < 0.01: continue
        if ruhig: r.seed = p.saat * 8209 + i
        # Die oberste Knospe eines Triebes sitzt auf der Spitze, die anderen in der Achsel.
        var az2: float = a.t_azimut[a.k_trieb[i]] + float(a.k_nr[i]) * (PI * 0.5 if GrowAufbau.paarweise(a.k_nr[i]) else 2.399)
        var spitze: bool = a.k_nr[i] >= a.t_nr[a.k_trieb[i]]
        # 1 g trockene Blüte sind frisch gut 4 g. Mit der Luft zwischen den Kelchen füllt das etwa
        # 20 cm³, bei lockeren Blüten mehr, bei festen weniger. Geschätzt nach Größe und Gewicht üblicher Colas.
        var voll: float = a.k_knospe[i] * 20.0e-6 / a.dichte
        var rad: float = pow(voll / 6.2, 0.3333)
        var fuss: Vector3 = o + a._orte[i]
        if spitze:
            _bluete(kn, _m(tex), narbe, fuss - Vector3(0, rad * 0.8, 0), rad, rad * 3.4, reif, r)
            continue
        var ueber: int = darueber[i]
        var platz: float = a._orte[i].distance_to(a._orte[ueber]) if ueber >= 0 else rad * 3.0
        if a.k_knospe[i] > 0.12:
            # Die Blüten eines Knotens wachsen am Stängel hoch, bis sie an die nächsten stoßen.
            var lang: float = clampf(platz * 1.12, rad * 1.9, rad * 5.0)
            _achse = ((a._orte[ueber] - a._orte[i]).normalized() if ueber >= 0 else Vector3.UP)
            _bluete(kn, _m(tex), narbe, fuss - _achse * rad * 0.35, sqrt(voll / (lang * 2.3)), lang, reif, r)
            _achse = Vector3.UP
        else: for s in [0.0, PI]: _bluete(kn, _m(tex), narbe, fuss + Vector3(cos(az2 + s), 0.2, sin(az2 + s)) * rad * 0.9, rad * 0.8, rad * 2.2, reif, r)
    if p.schimmel > 0.0:
        var dickste:= 0
        for i in n: if a.k_knospe[i] > a.k_knospe[dickste]: dickste = i
        for k in int(p.schimmel * 12.0) + 2: _rund(_m("", Color(0.72, 0.72, 0.68)), o + a._orte[dickste] + Vector3(r.randf_range(-0.02, 0.02), r.randf_range(0.0, 0.05), r.randf_range(-0.02, 0.02)), [[0.0, 0.0], [0.006, 0.009], [0.013, 0.0]], 5)
    # Schädlinge sieht man als helle Punkte auf den Blättern, wenn es viele sind.
    if p.plage > 0.15:
        for k in int(p.plage * 30.0):
            var i: int = r.randi() % n
            if a.k_leben[i] == 1: _rund(_m("", Color(0.93, 0.92, 0.85)), o + a._orte[i] + Vector3(r.randf_range(-0.05, 0.05), 0.01, r.randf_range(-0.05, 0.05)), [[0.0, 0.0], [0.002, 0.003], [0.004, 0.0]], 4)
    return _fertig(ziel)

# Zu welcher Seite ein Blatt geht. Liegt der Trieb, sitzen manche Blätter oben oder unten dran:
# Der Stiel dreht sich dann zur Seite, die Fläche schaut wieder ins Licht.
static func _blattseite(a: GrowAufbau, i: int, az: float) -> Vector3:
    var aus:= Vector3(cos(az), 0, sin(az))
    if not a.gebogen: return aus
    var d: Vector3 = a.k_ri[i]
    if d.y > 0.94: return aus
    var q: Vector3 = GrowHaltung._dreh(Vector3.UP, d) * aus
    var f:= Vector3(q.x, 0, q.z)
    var quer:= d.cross(Vector3.UP).normalized() * (1.0 if fposmod(az, TAU) < PI else -1.0)
    return (f + quer * (1.0 - clampf(f.length(), 0.0, 1.0)) * 1.4).normalized()

# Die Schnüre beim LST: vom Trieb zum Topfrand. Und das Netz beim Scrog.
static func _schnuere(a: GrowAufbau, o: Vector3, topf_oben: float) -> void :
    if sparsam: return
    var schnur:= _m("", Color(0.78, 0.74, 0.62))
    if a.gebogen and a.k_halt.has(GrowHaltung.SCHNUR):
        var rand: float = topf_oben / 0.3 * 0.18
        for t in a.t_leben.size():
            if a.t_leben[t] == 0 or a.t_fest[t] == 0: continue
            var seit:= 0
            var letzter:= -1
            var stellen:= []
            for i in a.k_trieb.size():
                if a.k_trieb[i] != t or a.k_halt[i] != GrowHaltung.SCHNUR: continue
                letzter = i
                seit += 1
                if seit % 4 == 0: stellen.append(i)
            if letzter >= 0 and not stellen.has(letzter): stellen.append(letzter)
            for i in stellen:
                var p: Vector3 = o + a._orte[i]
                var weg:= Vector3(p.x, 0, p.z)
                if weg.length() < 0.03: weg = Vector3(a.k_ri[i].x, 0, a.k_ri[i].z)
                var fest:= weg.normalized() * rand + Vector3(0, topf_oben + 0.012, 0) if topf_oben > 0.0 else weg.normalized() * maxf(weg.length(), 0.1)
                _rohr(schnur, p + Vector3(0, 0.004, 0), fest, 0.0009, 3)
                _rohr(schnur, p - a.k_ri[i] * 0.003, p + a.k_ri[i] * 0.003, 0.0045, 5)
    if a.netz_h > 0.0 and netz_malen:
        var netz:= _m("", Color(0.88, 0.88, 0.84))
        var halb: float = a.netz_kante * 0.5
        var seite:= maxi(1, int(round(a.netz_kante / a.netz_masche)))
        var y: float = o.y + a.netz_h
        for k in seite + 1:
            var w: float = -halb + a.netz_kante * k / seite
            _rohr(netz, Vector3(w, y, -halb), Vector3(w, y, halb), 0.0011, 3)
            _rohr(netz, Vector3( - halb, y, w), Vector3(halb, y, w), 0.0011, 3)
        # Der Rahmen steht auf vier Stäben.
        var stab:= _m("", Color(0.72, 0.60, 0.38))
        for x in [-halb, halb]:
            _rohr(stab, Vector3(x, y, -halb), Vector3(x, y, halb), 0.0045, 6)
            _rohr(stab, Vector3( - halb, y, x), Vector3(halb, y, x), 0.0045, 6)
            for z in [-halb, halb]: _rohr(stab, Vector3(x, 0, z), Vector3(x, y + 0.02, z), 0.0055, 6)

static func _fingerlaenge(k: int, finger: int) -> float:
    var mitte:= finger / 2
    var ab:= absf(float(k - mitte)) / maxf(mitte, 1)
    return 1.0 - 0.62 * pow(ab, 1.5) if finger > 1 else 1.0

# Ein Cannabisblatt: Die Finger gehen alle von einem Punkt aus, der mittlere ist am
# längsten, die äußersten zeigen schräg nach hinten.
static func _hand(m: Material, p: Vector3, aus: Vector3, neig: float, lang: float, finger: int, f: Color) -> void :
    var seite:= aus.cross(Vector3.UP).normalized()
    var vor:= (aus * cos(neig) + Vector3.UP * sin(neig)).normalized()
    var hoch:= seite.cross(vor).normalized()
    var mitte:= finger / 2
    var weit: float = {1: 0.0, 3: 0.75, 5: 1.25, 7: 1.75, 9: 2.15}.get(finger, 1.5)
    for k in finger:
        var ab: float = float(k - mitte) / maxf(mitte, 1)
        var ri: Vector3 = vor * cos(ab * weit) + seite * sin(ab * weit)
        var l: float = lang * _fingerlaenge(k, finger)
        _blatt(m, p, ri, l, l * 0.135 * _breit, l * 0.13, f, hoch)

# Ein Finger: zwei Stücke, damit er sich nach unten biegt. Die Zacken macht die Textur.
static func _blatt(m: Material, p: Vector3, ri: Vector3, lang: float, breit: float, haengt: float, f: Color, hoch:= Vector3.UP) -> void :
    var quer:= ri.cross(hoch).normalized() * breit
    var a:= p + ri * lang * 0.5
    var b:= p + ri * lang - Vector3(0, haengt, 0)
    if m is StandardMaterial3D and m.albedo_texture == null:
        # Ohne Textur: die Blattform selbst zeichnen.
        _quad(m, p, a + quer, b, a - quer, Vector2.ZERO, Vector2.ONE, f, true)
        _quad(m, p, a - quer, b, a + quer, Vector2.ZERO, Vector2.ONE, f, true)
        return
    if sparsam:
        _quad(m, p - quer, p + quer, b + quer, b - quer, Vector2(0, 0), Vector2(1, 1), f, true)
        return
    _quad(m, p - quer, p + quer, a + quer, a - quer, Vector2(0, 0.5), Vector2(1, 1), f, true)
    _quad(m, a - quer, a + quer, b + quer, b - quer, Vector2(0, 0), Vector2(1, 0.5), f, true)

# Eine Blüte aus einzelnen Kelchen, in der Spirale um den Stiel gestapelt, dazu Narben
# und ein paar Zuckerblätter.
static func _bluete(kn: Material, blatt: Material, narbe: Color, p: Vector3, rad: float, h: float, reif: float, r: RandomNumberGenerator) -> void :
    var kelch: float = clampf(rad * 0.5, 0.0028, 0.0085)
    var zahl:= clampi(int(h * rad / (kelch * kelch) * 0.85), 2, 8 if sparsam else 30)
    if fein:
        _bluete_fein(kn, blatt, narbe, p, rad, h, reif, r)
        return
    var nm:= _m("narbe", narbe)
    for i in zahl:
        var t: float = (float(i) + 0.5) / zahl
        var w: float = i * 2.399 + r.randf() * 0.4
        # Tropfenform: unten rund, nach oben spitz.
        var rr: float = rad * 0.62 * sqrt(maxf(sin(pow(t, 0.75) * PI), 0.0)) + kelch * 0.15
        var aus:= Vector3(sin(w), 0, cos(w))
        var q: Vector3 = p + aus * rr + _achse * (t * h)
        var g: float = kelch * r.randf_range(0.85, 1.25)
        var hell: float = r.randf_range(0.82, 1.0) * lerpf(0.86, 1.0, t)
        _rund_farbe(kn, q - Vector3(0, g * 0.6, 0), [[0.0, g * 0.5], [g * 0.8, g], [g * 2.3, 0.0]], 4, Color(hell, hell, hell))
        if not sparsam and i % 2 == 0:
            for s in 2:
                var ri: Vector3 = (aus.rotated(Vector3.UP, 0.7 * (s * 2 - 1)) + Vector3(0, r.randf_range(0.5, 1.1), 0)).normalized()
                var l: float = g * lerpf(2.3, 1.1, clampf(reif, 0.0, 1.0))
                var c: Vector3 = q + Vector3(0, g * 1.2, 0)
                var d: Vector3 = ri.cross(Vector3.UP).normalized() * 0.0007
                _quad(nm, c - d, c + d, c + ri * l + d, c + ri * l - d)
    for i in clampi(int(h / 0.016), 1, 5):
        var w2: float = i * 2.4 + 0.5
        _hand(blatt, p + Vector3(0, h * (0.1 + 0.16 * i), 0), Vector3(sin(w2), 0, cos(w2)), 0.35, clampf(rad * 2.3, 0.012, 0.05), 3, Color(0.95, 0.95, 0.95))

# Dieselbe Blüte für die Nahaufnahme. Die Zahl der Kelche wächst stetig mit, und jeder Kelch
# behält seinen Platz in der Spirale: So quillt sie auf, statt zu flackern.
static func _bluete_fein(_kn: Material, blatt: Material, narbe: Color, p: Vector3, rad: float, h: float, reif: float, r: RandomNumberGenerator) -> void :
    var grund: int = r.randi()
    var haut:= _m("", Color.WHITE)
    var nm:= _m("narbe", Color.WHITE)
    var kelch: float = clampf(rad * 0.42, 0.0026, 0.0068) / pow(_genau, 0.35)
    var voll: float = clampf(h * rad / (kelch * kelch) * 1.25 * _genau, 3.0, 64.0)
    var zahl: int = ceili(voll)
    var quer1:= Vector3.RIGHT
    var quer2:= Vector3.BACK
    if _achse != Vector3.UP:
        quer1 = _achse.cross(Vector3.BACK if absf(_achse.z) < 0.9 else Vector3.RIGHT).normalized()
        quer2 = quer1.cross(_achse)
    for i in zahl:
        r.seed = grund + i * 131
        var da: float = clampf(voll - i, 0.0, 1.0)   # der jüngste Kelch wächst gerade erst
        var t: float = (float(i) + 0.5) / voll
        if t > 1.0: t = 1.0
        var w: float = i * 2.399 + r.randf() * 0.5
        var rr: float = rad * 0.72 * sqrt(maxf(sin(pow(t, 0.72) * PI * 0.96 + 0.06), 0.0))
        var aus: Vector3 = quer1 * sin(w) + quer2 * cos(w)
        var g: float = kelch * r.randf_range(0.9, 1.25) * (0.35 + 0.65 * da)
        var achse: Vector3 = (aus * lerpf(0.95, 0.15, t) + _achse).normalized()
        var q: Vector3 = p + aus * rr + _achse * (t * h * 0.94)
        var ton: float = r.randf()
        var f: Color = Color(0.25, 0.40, 0.17).lerp(Color(0.46, 0.58, 0.30), ton).lerp(Color(0.52, 0.52, 0.28), clampf((reif - 0.8) * 0.8, 0.0, 0.5)) * _ton
        _tropfen(haut, q, achse, g, g * 2.5, f)
        if i % 2 == 0:
            for s in 2:
                var ri: Vector3 = (achse * 0.8 + aus.rotated(Vector3.UP, 0.8 * (s * 2 - 1)) * r.randf_range(0.4, 0.9) + Vector3(0, r.randf_range(-0.1, 0.4), 0)).normalized()
                var l: float = g * lerpf(2.8, 1.5, clampf(reif, 0.0, 1.0))
                var c: Vector3 = q + achse * g * 1.8
                var d: Vector3 = ri.cross(Vector3.UP).normalized() * 0.00055
                _quad(nm, c - d, c + d, c + ri * l + d, c + ri * l - d, Vector2.ZERO, Vector2.ONE, narbe)
        # Harz: helle Punkte auf der Haut. Milchig, mit der Reife mehr Bernstein.
        for k in int(lerpf(1.0, 7.0 * _genau, clampf(reif * 1.3, 0.0, 1.0))):
            var e:= Vector3(r.randf_range(-1, 1), r.randf_range(-0.6, 1), r.randf_range(-1, 1)).normalized()
            var o: Vector3 = q + achse * g * 1.05 + e * Vector3(1.0, 1.35, 1.0) * g * 1.02
            var hc:= Color(0.93, 0.92, 0.82) if r.randf() > clampf((reif - 0.7) * 0.7, 0.0, 0.6) else Color(0.86, 0.60, 0.24)
            var x: Vector3 = e.cross(Vector3.UP if absf(e.y) < 0.9 else Vector3.RIGHT).normalized() * 0.00042
            var y: Vector3 = e.cross(x).normalized() * 0.00042
            _quad(nm, o - x - y, o + x - y, o + x + y, o - x + y, Vector2.ZERO, Vector2.ONE, hc)
    for i in clampi(int(h / 0.014 * _genau), 1, 6):
        r.seed = grund - 17 * (i + 1)
        var w2: float = i * 2.4 + 0.5
        var aus2: Vector3 = quer1 * sin(w2) + quer2 * cos(w2)
        _hand(blatt, p + aus2 * rad * 0.5 + _achse * (h * (0.08 + 0.15 * i)), aus2, 0.45, clampf(rad * 2.4, 0.012, 0.05), 3, Color(0.95, 0.95, 0.95) * _ton)

# Ein Kelch: unten rund, oben spitz, entlang einer Achse.
static func _tropfen(m: Material, p: Vector3, achse: Vector3, rad: float, lang: float, f: Color) -> void :
    var x:= achse.cross(Vector3.FORWARD if absf(achse.z) < 0.9 else Vector3.RIGHT).normalized()
    var z:= x.cross(achse)
    const FORM:= [[0.0, 0.35], [0.28, 0.98], [0.6, 0.78], [1.0, 0.05]]
    for i in 3:
        var a: float = FORM[i][0] * lang
        var b: float = FORM[i + 1][0] * lang
        for s in 6:
            var w0:= TAU * s / 6
            var w1:= TAU * (s + 1) / 6
            var d0:= x * sin(w0) + z * cos(w0)
            var d1:= x * sin(w1) + z * cos(w1)
            var ra: float = FORM[i][1] * rad
            var rb: float = FORM[i + 1][1] * rad
            _quad(m, p + achse * a + d0 * ra, p + achse * a + d1 * ra, p + achse * b + d1 * rb, p + achse * b + d0 * rb, Vector2.ZERO, Vector2.ONE, f * (0.86 + 0.1 * i))

# Männliche Blüten: kleine hängende Säckchen in Trauben.
static func _pollen(p: Vector3, reif: float, r: RandomNumberGenerator) -> void :
    var m:= _m("", Color(0.72, 0.78, 0.4) if reif < 0.45 else Color(0.86, 0.82, 0.5))
    var g: float = lerpf(0.0018, 0.004, clampf(reif * 2.0, 0.0, 1.0))
    for k in 6:
        var q: Vector3 = p + Vector3(r.randf_range(-0.014, 0.014), - 0.002 - k * 0.003, r.randf_range(-0.014, 0.014))
        _rund(m, q, [[0.0, 0.0], [g, g], [g * 2.2, g * 0.5], [g * 2.5, 0.0]], 5)

static func _rund_farbe(m: Material, p: Vector3, ringe: Array, seiten: int, f: Color) -> void :
    for i in ringe.size() - 1:
        for s in seiten:
            var w0:= TAU * s / seiten
            var w1:= TAU * (s + 1) / seiten
            var d0:= Vector3(sin(w0), 0, cos(w0))
            var d1:= Vector3(sin(w1), 0, cos(w1))
            var u:= Vector3(0, ringe[i][0], 0)
            var o:= Vector3(0, ringe[i + 1][0], 0)
            # Nur ein Stück der Textur je Kelch, sonst flimmert es.
            _quad(m, p + d0 * ringe[i][1] + u, p + d1 * ringe[i][1] + u, p + d1 * ringe[i + 1][1] + o, p + d0 * ringe[i + 1][1] + o, Vector2(s * 0.12, i * 0.2), Vector2(s * 0.12 + 0.12, i * 0.2 + 0.2), f)
