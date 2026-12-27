extends Node
# Der Weg am PC: ein Reel als AVI. Nur mit Bildschirm (oder xvfb). -- voll macht den ganzen Film.
func _ready() -> void:
	GrowStil.setze(ProgBlick.mache_stil())
	var r := ProgReel.new()
	add_child(r)
	r.mache({"nummer": 1704, "ruhig": false})
	await r.film.bereit
	print("Länge ", r.film.gesamt, " s, ", r.film.bilder(), " Bilder, ohne Fehler ", r.film.ohne)
	if not OS.get_cmdline_user_args().has("voll"): r.film.gesamt = 6.0
	var t := Time.get_ticks_msec()
	while r._reihe.get_child_count() < 2: await get_tree().process_frame
	print("Fertig nach %.1f s: %s" % [(Time.get_ticks_msec() - t) / 1000.0, r._wort.text])
	r._zu.emit()
	get_tree().quit()
