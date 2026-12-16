extends Control

@export_file("*.tscn") var vorherige_szene: String
@export_file("*.tscn") var level_szenen: Array[String] = []

@export var completed_texture: Texture2D
@export var completed_hover_texture: Texture2D
@export var completed_pressed_texture: Texture2D

## Levelnummer auf den Säckchen
const NUMMER_FARBE := Color(0.98, 0.949, 0.91)
const NUMMER_FARBE_GESPERRT := Color(0.8, 0.8, 0.8)
const NUMMER_KONTUR := Color(0.11, 0.078, 0.047)


func _ready() -> void:
	$ZurueckButton.pressed.connect(_on_zurueck_pressed)

	var buttons = $LevelButtons.get_children()

	for i in buttons.size():
		buttons[i].pressed.connect(_on_level_pressed.bind(i))
		setze_levelnummer(buttons[i], i + 1)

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
		var nummer: Label = level_button.get_node_or_null("Nummer")
		if nummer != null:
			nummer.add_theme_color_override("font_color", NUMMER_FARBE_GESPERRT if level_button.disabled else NUMMER_FARBE)

		if LevelProgress.is_level_completed(level):
			if completed_texture != null:
				level_button.texture_normal = completed_texture

			if completed_hover_texture != null:
				level_button.texture_hover = completed_hover_texture

			if completed_pressed_texture != null:
				level_button.texture_pressed = completed_pressed_texture


## Schreibt die Levelnummer mittig auf das Säckchen (über dem Schloss bei gesperrten Levels).
func setze_levelnummer(button: TextureButton, level: int) -> void:
	var nummer := Label.new()
	nummer.name = "Nummer"
	nummer.text = str(level)
	nummer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nummer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nummer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nummer.add_theme_font_size_override("font_size", 18)
	nummer.add_theme_color_override("font_color", NUMMER_FARBE)
	nummer.add_theme_color_override("font_outline_color", NUMMER_KONTUR)
	nummer.add_theme_constant_override("outline_size", 6)
	button.add_child(nummer)
	# Bauch des Säckchens: horizontal mittig, vertikal bei 52 % der Höhe
	nummer.anchor_left = 0.0
	nummer.anchor_right = 1.0
	nummer.anchor_top = 0.42
	nummer.anchor_bottom = 0.62
	nummer.offset_left = 0.0
	nummer.offset_right = 0.0
	nummer.offset_top = 0.0
	nummer.offset_bottom = 0.0
