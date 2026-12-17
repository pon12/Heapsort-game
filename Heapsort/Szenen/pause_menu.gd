extends CanvasLayer

@export_file("*.tscn") var level_selection_path: String
@export var abdeckung_normal: Texture2D
@export var abdeckung_hover: Texture2D
@export var abdeckung_pressed: Texture2D
@onready var settings: Window = $Settings
@onready var overlay: Control = $Overlay
@onready var guide: Control = $HeapsortGuide
@onready var heap_sort: HeapSort = $"../HeapSort"

# Knoten des Limit-Popups
@onready var limit_popup: Control = $LimitPopup

@onready var limit_title: Label = $LimitPopup/Title
@onready var limit_message: Label = $LimitPopup/VBoxContainer/MessageLabel
@onready var limit_counter: Label = $LimitPopup/VBoxContainer/CounterLabel

@onready var retry_button: Button = $LimitPopup/VBoxContainer/RetryButton
@onready var random_button: Button = $LimitPopup/VBoxContainer/RandomButton
@onready var limit_main_menu_button: Button = $LimitPopup/VBoxContainer/MainMenuButton

@onready var win_popup: Control = $WinPopup

@onready var win_message: Label = $WinPopup/VBoxContainer/MessageLabel
@onready var win_counter: Label = $WinPopup/VBoxContainer/CounterLabel

@onready var win_next_button: Button = $WinPopup/VBoxContainer/NextButton
@onready var win_retry_button: Button = $WinPopup/VBoxContainer/RetryButton
@onready var win_selection_button: Button = $WinPopup/VBoxContainer/LevelSelectionButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10

	overlay.hide()
	guide.hide()
	settings.hide()
	limit_popup.hide()
	win_popup.hide()

	# Bisherige Signalverbindungen
	settings.visibility_changed.connect(_on_settings_visibility_changed)
	guide.get_node("VBoxContainer/BackButton").pressed.connect(_on_guide_back_button_pressed)
	guide.get_node("VBoxContainer/ReplayGuideButton").pressed.connect(_on_replay_guide_pressed)

	# Signal fuer das Limit-Popup
	heap_sort.limit_reached.connect(_on_limit_reached)

	# Buttons des Limit-Popups verbinden
	retry_button.pressed.connect(_on_retry_pressed)
	random_button.pressed.connect(_on_random_pressed)
	limit_main_menu_button.pressed.connect(_on_main_menu_button_pressed)

	if heap_sort.level_mode:
		var menu_button := overlay.find_child("MainMenuButton", true, false) as Button

		if menu_button != null:
			menu_button.text = "   Levelauswahl"

		limit_main_menu_button.text = "   Levelauswahl"


	heap_sort.finished.connect(_on_level_finished)

	win_next_button.pressed.connect(_on_next_level_pressed)
	win_retry_button.pressed.connect(_on_retry_pressed)
	win_selection_button.pressed.connect(_on_main_menu_button_pressed)

	for knopf in [$Overlay/GridContainer/MainMenuButton, limit_main_menu_button, win_selection_button]:
		richte_haus_knopf_ein(knopf)

func _input(event: InputEvent) -> void:
	if GuideManager.is_open():
		return

	if event.is_action_pressed("ui_cancel"):
		if win_popup.visible:
			get_viewport().set_input_as_handled()
			return

		if limit_popup.visible or heap_sort.limit_locked:
			get_viewport().set_input_as_handled()
			return

		if not get_tree().paused:
			pausieren()
		elif MenuManager.get_current_menu() == overlay:
			fortsetzen()
		else:
			MenuManager.go_back()

		get_viewport().set_input_as_handled()

func pausieren() -> void:
	if heap_sort.limit_locked:
		return

	get_tree().paused = true
	MenuManager.open_menu(overlay)
	SoundManager.play_menu_open()


func fortsetzen() -> void:
	if heap_sort.limit_locked:
		return

	MenuManager.clear_menus()
	get_tree().paused = false


func _on_resume_button_pressed() -> void:
	fortsetzen()


func _on_main_menu_button_pressed() -> void:
	var target_scene := "res://Szenen/main_menu.tscn"

	if heap_sort.level_mode:
		if level_selection_path.is_empty():
			push_error("Pfad zur Levelauswahl fehlt.")
			return

		target_scene = level_selection_path

	heap_sort.pause_auto()

	MenuManager.clear_menus()
	get_tree().paused = false
	get_tree().change_scene_to_file(target_scene)


func _on_settings_button_pressed() -> void:
	MenuManager.open_menu(settings)


func _on_settings_visibility_changed() -> void:
	if not settings.visible:
		if MenuManager.get_current_menu() == settings:
			MenuManager.go_back()


func _on_guide_button_pressed() -> void:
	MenuManager.open_menu(guide)


func _on_guide_back_button_pressed() -> void:
	MenuManager.go_back()


# Limit-Popup oeffnen
func _on_limit_reached(reason: String) -> void:
	match reason:
		"errors":
			limit_title.text = "Fehlerlimit überschritten!"

			limit_message.text = "Du hast zu viele falsche Züge gemacht."

			limit_counter.text = "%d / %d Fehler" % [
				heap_sort.errors_used,
				heap_sort.error_limit
			]

		"moves":
			limit_title.text = "Zuglimit erreicht!"

			limit_message.text = "Du hast alle verfügbaren Züge verbraucht."

			limit_counter.text = "%d / %d Züge" % [
				heap_sort.moves_used,
				heap_sort.move_limit
			]

		_:
			return
	limit_counter.visible = reason != "errors"
	random_button.visible = not heap_sort.level_mode
	heap_sort.pause_auto()
	get_tree().paused = true

	MenuManager.clear_menus()
	MenuManager.open_menu(limit_popup)


# Neustart mit gleicher urspruenglicher Kugelverteilung
func _on_retry_pressed() -> void:
	heap_sort.reset()

	MenuManager.clear_menus()
	get_tree().paused = false


# Neustart mit neuer zufaelliger Kugelverteilung
func _on_random_pressed() -> void:
	if heap_sort.level_mode:
		return
	var count: int = heap_sort.initial_items.size()

	heap_sort.set_node_count(count)

	MenuManager.clear_menus()
	get_tree().paused = false

func _on_level_finished() -> void:
	if not heap_sort.level_mode:
		return

	var level: int = heap_sort.level_number

	LevelProgress.complete_level(level)

	var moves_text := "∞" if heap_sort.move_limit < 0 else str(heap_sort.move_limit)
	var errors_text := "∞" if heap_sort.error_limit < 0 else str(heap_sort.error_limit)

	win_message.text = "Level %d – %s" % [
		level,
		heap_sort.level_name
	]

	win_counter.text = "Züge: %d / %s\nFehler: %d / %s" % [
		heap_sort.moves_used,
		moves_text,
		heap_sort.errors_used,
		errors_text
	]

	win_next_button.visible = (
		level < LevelProgress.LEVEL_COUNT
		and LevelProgress.is_level_unlocked(level + 1)
	)

	if level == LevelProgress.LEVEL_COUNT:
		win_message.text += "\nAlle Level abgeschlossen!"

	heap_sort.pause_auto()

	get_tree().paused = true

	MenuManager.clear_menus()
	MenuManager.open_menu(win_popup)
	
func _on_next_level_pressed() -> void:
	var next_level: int = heap_sort.level_number + 1

	if not LevelProgress.is_level_unlocked(next_level):
		return

	var current_path: String = get_tree().current_scene.scene_file_path
	var level_folder: String = current_path.get_base_dir()

	var next_path: String = level_folder.path_join(
		"level_%02d.tscn" % next_level
	)

	if not ResourceLoader.exists(next_path):
		push_error("Level nicht gefunden: " + next_path)
		return

	heap_sort.pause_auto()

	MenuManager.clear_menus()
	get_tree().paused = false

	SoundManager.play_level()
	get_tree().change_scene_to_file(next_path)

func _on_replay_guide_pressed() -> void:
	GuideManager.open_guide()


func richte_haus_knopf_ein(knopf: Button) -> void:
	var abdeckung := knopf.get_node_or_null("Abdeckung") as TextureRect
	if abdeckung == null:
		return
	knopf.draw.connect(func() -> void:
		match knopf.get_draw_mode():
			BaseButton.DRAW_HOVER:
				abdeckung.texture = abdeckung_hover
			BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED:
				abdeckung.texture = abdeckung_pressed
			_:
				abdeckung.texture = abdeckung_normal
	)
