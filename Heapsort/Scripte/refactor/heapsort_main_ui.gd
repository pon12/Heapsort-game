extends Control

@export var heapsort: HeapSort
@onready var auto_algo: Button = $VBoxContainer/AutoAlgo

func on_forward_pressed() -> void:
	heapsort.step_forward()
	
func on_backward_pressed() -> void:
	heapsort.step_backward()
	
func on_auto_algo_toggled(toggled_on: bool) -> void:
	heapsort.toggle_auto()
	if toggled_on:
		auto_algo.text = "Stop"
	else:
		auto_algo.text = "Start"
	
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
