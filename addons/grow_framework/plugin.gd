@tool
extends EditorPlugin

func _enable_plugin() -> void : add_autoload_singleton("GrowZeit", "res://addons/grow_framework/grow_zeit.gd")
func _disable_plugin() -> void : remove_autoload_singleton("GrowZeit")
