extends Control

@export_file("*.tscn") var vorherige_szene: String
@export_file("*.tscn") var level_szenen: Array[String] = []

@export var completed_texture: Texture2D
@export var completed_hover_texture: Texture2D
@export var completed_pressed_texture: Texture2D


func _ready() -> void:
	$ZurueckButton.pressed.connect(_on_zurueck_pressed)

	var buttons = $LevelButtons.get_children()

	for i in buttons.size():
		buttons[i].pressed.connect(_on_level_pressed.bind(i))

	update_level_buttons()


func _on_level_pressed(index: int) -> void:
	if not LevelProgress.is_level_unlocked(index + 1):
		return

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
		level_button.modulate = Color.WHITE

		if LevelProgress.is_level_completed(level):
			if completed_texture != null:
				level_button.texture_normal = completed_texture

			if completed_hover_texture != null:
				level_button.texture_hover = completed_hover_texture

			if completed_pressed_texture != null:
				level_button.texture_pressed = completed_pressed_texture
