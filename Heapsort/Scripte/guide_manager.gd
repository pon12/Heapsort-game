extends Node

const SAVE_PATH := "user://guide_progress.cfg"
const GUIDE_PATH := "res://Szenen/Guide.tscn"

var guide_seen: bool = false
var guide_layer: CanvasLayer
var was_paused: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	var config := ConfigFile.new()

	if config.load(SAVE_PATH) == OK:
		guide_seen = config.get_value("guide", speicher_schluessel(), false)


func speicher_schluessel() -> String:
	return "seen" if OS.has_feature("editor") else "seen_build"


func show_first_time() -> void:
	if not guide_seen:
		open_guide()


func is_open() -> bool:
	return is_instance_valid(guide_layer)


func open_guide() -> void:
	if is_open():
		return

	var scene := load(GUIDE_PATH) as PackedScene

	if scene == null:
		push_error("Guide-Szene wurde nicht gefunden.")
		return

	was_paused = get_tree().paused

	guide_layer = CanvasLayer.new()
	guide_layer.layer = 100
	guide_layer.process_mode = Node.PROCESS_MODE_ALWAYS

	add_child(guide_layer)

	var guide := scene.instantiate()
	guide.process_mode = Node.PROCESS_MODE_ALWAYS

	guide.connect("guide_beendet", close_guide)

	get_tree().paused = true

	guide_layer.add_child(guide)


func close_guide() -> void:
	if not is_open():
		return

	guide_layer.queue_free()
	guide_layer = null

	get_tree().paused = was_paused

	guide_seen = true

	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("guide", speicher_schluessel(), true)

	if config.save(SAVE_PATH) != OK:
		push_warning("Guide-Fortschritt konnte nicht gespeichert werden.")
