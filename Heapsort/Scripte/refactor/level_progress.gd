extends Node

const SAVE_PATH := "user://level_progress.cfg"
const LEVEL_COUNT := 12

var highest_completed_level: int = 0


func _ready() -> void:
	load_progress()


func is_level_unlocked(level: int) -> bool:
	return level >= 1 and level <= LEVEL_COUNT and level <= highest_completed_level + 1


func is_level_completed(level: int) -> bool:
	return level >= 1 and level <= highest_completed_level


func complete_level(level: int) -> void:
	if not is_level_unlocked(level):
		return

	if level > highest_completed_level:
		highest_completed_level = level
		save_progress()


func save_progress() -> void:
	var config := ConfigFile.new()

	config.set_value(
		"progress",
		"highest_completed_level",
		highest_completed_level
	)

	var error := config.save(SAVE_PATH)

	if error != OK:
		push_warning("Spielfortschritt konnte nicht gespeichert werden.")


func load_progress() -> void:
	var config := ConfigFile.new()

	if config.load(SAVE_PATH) == OK:
		highest_completed_level = clampi(
			int(config.get_value("progress", "highest_completed_level", 0)),
			0,
			LEVEL_COUNT
		)
