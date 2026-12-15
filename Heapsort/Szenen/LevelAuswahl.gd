extends Control


@export_file("*.tscn") var vorherige_szene: String
@export_file("*.tscn") var level_szenen: Array[String] = []

func _ready() -> void:
	$ZurueckButton.pressed.connect(_on_zurueck_pressed)

	var buttons = $LevelButtons.get_children()
	for i in buttons.size():
		buttons[i].pressed.connect(_on_level_pressed.bind(i))
		update_level_buttons()

func _on_level_pressed(index: int) -> void:
	if index >= level_szenen.size() or level_szenen[index].is_empty():
		print("Level ", index + 1, " ist noch nicht verknüpft")
		return
	get_tree().change_scene_to_file(level_szenen[index])

func _on_zurueck_pressed() -> void:
	if vorherige_szene.is_empty():
		print("Noch keine vorherige Szene verknüpft")
		return
	get_tree().change_scene_to_file(vorherige_szene)

func update_level_buttons() -> void:
	var buttons = $LevelButtons.get_children()

	for index in buttons.size():
		var level: int = index + 1
		var level_button = buttons[index]

		level_button.disabled = not LevelProgress.is_level_unlocked(level)

		if LevelProgress.is_level_completed(level):
			level_button.modulate = Color(0.7, 1.0, 0.7)

		elif LevelProgress.is_level_unlocked(level):
			level_button.modulate = Color.WHITE

		else:
			level_button.modulate = Color(0.5, 0.5, 0.5)
