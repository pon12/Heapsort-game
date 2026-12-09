extends Control

@export var heapsort: HeapSort
@onready var auto_algo: Button = $VBoxContainer/AutoAlgo
@onready var moves_label: Label = $VBoxContainer/MovesLabel
@onready var errors_label: Label = $VBoxContainer/ErrorsLabel


func _ready() -> void:
	heapsort.limits_changed.connect(on_limits_changed)
	on_limits_changed(heapsort.moves_used, heapsort.move_limit, heapsort.errors_used, heapsort.error_limit)
	heapsort.auto_play_changed.connect(on_auto_play_changed)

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
	auto_algo.text = "Stop" if running else "Start"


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
	moves_label.visible = heapsort.challenge_mode
	errors_label.visible = heapsort.challenge_mode

	moves_label.text = "Züge: %d / %s" % [
		moves,
		"∞" if max_moves < 0 else str(max_moves)
	]

	errors_label.text = "Fehler: %d / %s" % [
		errors,
		"∞" if max_errors < 0 else str(max_errors)
	]
