extends Control

@export var heapsort: HeapSort

@onready var auto_algo: Button = $VBoxContainer/HBoxContainer/AutoAlgo
@onready var moves_label: Label = $VBoxContainer/MovesLabel
@onready var errors_label: Label = $VBoxContainer/ErrorsLabel
@onready var level_label: Label = $VBoxContainer/LevelLabel
@onready var restart_button: Button = $RestartButton
@onready var pause_hint_label: RichTextLabel = $PauseHintLabel

func _ready() -> void:
	if heapsort == null:
		heapsort = get_node_or_null("../HeapSort") as HeapSort

	if heapsort == null:
		push_error("HeapSort wurde nicht gefunden.")
		return
	restart_button.visible = heapsort.level_mode
	pause_hint_label.visible = true
	pause_hint_label.text = steuerung_text()

	restart_button.pressed.connect(on_restart_pressed)

	heapsort.limits_changed.connect(on_limits_changed)
	heapsort.auto_play_changed.connect(on_auto_play_changed)

	on_limits_changed(
		heapsort.moves_used,
		heapsort.move_limit,
		heapsort.errors_used,
		heapsort.error_limit
	)

	level_label.visible = heapsort.level_mode

	if heapsort.level_mode:
		level_label.text = "Level %d\n%s" % [
			heapsort.level_number,
			heapsort.level_name
		]

		hide_level_controls()


func hide_level_controls() -> void:
	$VBoxContainer/HBoxContainer.hide()
	$VBoxContainer/HBoxContainer/AutoAlgo.hide()
	$VBoxContainer/AutoAlgoSpeed.hide()
	$VBoxContainer/SpeedLabel.hide()
	$VBoxContainer/NumbersLabel.hide()
	$VBoxContainer/Numbers.hide()


func on_forward_pressed() -> void:
	heapsort.step_forward()


func on_backward_pressed() -> void:
	heapsort.step_backward()


func on_auto_algo_toggled(toggled_on: bool) -> void:
	if toggled_on:
		heapsort.start_auto()
	else:
		heapsort.pause_auto()

	on_auto_play_changed(heapsort.is_auto_running())


func on_auto_play_changed(running: bool) -> void:
	auto_algo.set_pressed_no_signal(running)
	# Bild-Button: kein Text auf dem Keks, gedrückt = läuft gerade
	auto_algo.tooltip_text = "Anhalten (Leertaste)" if running else "Automatisch sortieren (Leertaste)"


func on_auto_algo_speed_value_changed(value: float) -> void:
	match value:
		1.0:
			heapsort.set_step_interval(3)
		2.0:
			heapsort.set_step_interval(2)
		3.0:
			heapsort.set_step_interval(1)
		4.0:
			heapsort.set_step_interval(0.5)
		5.0:
			heapsort.set_step_interval(0.1)


func on_numbers_text_submitted(new_text: String) -> void:
	heapsort.set_custom_numbers(new_text)


func on_limits_changed(moves: int, max_moves: int, errors: int, max_errors: int) -> void:
	moves_label.visible = heapsort.challenge_mode or heapsort.level_mode
	errors_label.visible = heapsort.challenge_mode or heapsort.level_mode

	moves_label.text = "Züge: %d / %s" % [
		moves,
		"∞" if max_moves < 0 else str(max_moves)
	]

	errors_label.text = "Fehler: %d / %s" % [
		errors,
		"∞" if max_errors < 0 else str(max_errors)
	]

func on_restart_pressed() -> void:
	heapsort.reset()


## Tafel am Kamin: Steuerung in zwei Spalten (Taste | Wirkung).

func steuerung_text() -> String:
	var zeilen: Array[String] = [
		taste("ESC", "Pause-Menü"),
		taste("F", "Baum zoomen"),
		taste("Leertaste", "Auto-Zug vor"),
		taste("← / →", "1 Schritt zurück / weiter"),
	]
	var text := "[table=2]"
	for zeile in zeilen:
		text += zeile
	return text + "[/table]"


func taste(name: String, wirkung: String) -> String:
	return "[cell]%s[/cell][cell] →  %s[/cell]" % [name, wirkung]
