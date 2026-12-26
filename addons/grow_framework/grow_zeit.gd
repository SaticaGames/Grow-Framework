extends Node


signal schritt(minuten: float)
signal neuer_tag(tag: int)
var minute:= 8.0 * 60.0
var tempo:= 1.0
var laeuft:= true
var _springt:= false

func _process(delta: float) -> void :
    if laeuft and tempo > 0.0: springe(delta * tempo)



func springe(minuten: float) -> void :
    if _springt: return
    _springt = true
    while minuten > 0.0:
        var m:= minf(5.0, minuten)
        var t:= tag()
        minute += m
        minuten -= m
        get_tree().call_group("grow_raeume", "_schritt", m)
        get_tree().call_group("grow_pflanzen", "_schritt", m)
        get_tree().call_group("grow_tische", "_schritt", m)
        schritt.emit(m)
        if tag() != t:
            get_tree().call_group("grow_raeume", "_tag_weiter")
            neuer_tag.emit(tag())
    _springt = false

func _exit_tree() -> void :
    GrowBild.material = Callable()
    GrowBild.eigen = Callable()
    GrowBild._mat.clear()
    GrowBild._st.clear()
func tag() -> int: return int(minute / 1440.0) + 1
func stunde() -> float: return fmod(minute, 1440.0) / 60.0
func uhr() -> String: return "%02d:%02d" % [int(stunde()), int(fmod(minute, 60.0))]

func bis(h: float) -> float: return fposmod(h * 60.0 - fmod(minute, 1440.0) - 0.01, 1440.0) + 0.01
func speichern() -> Dictionary: return {"minute": minute}
func laden(d: Dictionary) -> void : minute = d.minute
