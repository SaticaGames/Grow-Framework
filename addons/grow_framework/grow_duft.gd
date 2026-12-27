class_name GrowDuft
extends Control

# Das Terpenprofil als Balken, die stärksten zuerst.
#
#	var d := GrowDuft.new()
#	d.zeige(pflanze.terpene())                       # nur jetzt
#	d.zeige(ernte.terpene(), ernte.terpene_frisch)   # mit dem, was verloren ging

@export var hoechstens := 8
var jetzt := {}
var frisch := {}

func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func zeige(a: Dictionary, vorher := {}) -> void:
	jetzt = a
	frisch = vorher
	custom_minimum_size.y = mini(hoechstens, maxi(a.size(), 1)) * GrowStil.an().groesse * 1.75
	queue_redraw()

func _draw() -> void:
	var st := GrowStil.an()
	var f: Font = st.textschrift if st.textschrift else ThemeDB.fallback_font
	var gr := st.groesse
	var l := GrowTerpene.rangliste(frisch if not frisch.is_empty() else jetzt).slice(0, hoechstens)
	if l.is_empty(): return
	var hoch := maxf(l[0][1], 0.5)
	var links := size.x * 0.42
	var platz := size.x * 0.40
	var y := 0.0
	for x in l:
		var s: Dictionary = GrowTerpene.STOFFE[x[0]]
		var w := float(jetzt.get(x[0], 0.0))
		draw_string(f, Vector2(0, y + gr * 1.05), s.name, HORIZONTAL_ALIGNMENT_LEFT, links - 6.0, gr, st.hell)
		if not frisch.is_empty(): draw_rect(Rect2(links, y + gr * 0.3, platz * float(x[1]) / hoch, gr * 0.85), Color(s.farbe, 0.28))
		draw_rect(Rect2(links, y + gr * 0.3, maxf(2.0, platz * w / hoch), gr * 0.85), Color(s.farbe))
		draw_string(f, Vector2(links + platz, y + gr * 1.05), GrowStil.komma(w, 1 if w >= 0.1 else 2), HORIZONTAL_ALIGNMENT_RIGHT, size.x - links - platz, gr, st.hell)
		y += gr * 1.75
