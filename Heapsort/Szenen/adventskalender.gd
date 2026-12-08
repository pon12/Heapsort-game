extends Control

@export_file("*.tscn") var vorherige_szene: String
@export_file("*.tscn") var level_szenen: Array[String] = []

func _ready() -> void:
	$ZurueckButton.pressed.connect(_on_zurueck_pressed)

	var buttons = $LevelButtons.get_children()
	for i in buttons.size():
		buttons[i].pressed.connect(_on_level_pressed.bind(i))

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
