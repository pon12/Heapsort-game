extends Control

@export var heapsort: HeapSort
@export var theme_play: Theme
@export var theme_pause: Theme
@export var theme_fertig: Theme

@onready var auto_algo: Button = $Leiste/HBoxContainer/AutoAlgo
@onready var moves_label: Label = $Leiste/Zaehler/MovesLabel
@onready var errors_label: Label = $Leiste/Zaehler/ErrorsLabel
@onready var level_label: Label = $Leiste/LevelLabel
@onready var restart_button: Button = $Leiste/RestartButton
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
	pause_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	restart_button.pressed.connect(on_restart_pressed)
	$Leiste/RestartButton/InfoButton.pressed.connect($LevelInfo.zeige_erklaerung)
	for keks in $Leiste/HBoxContainer.get_children():
		if keks is BaseButton:
			keks.pressed.connect(SoundManager.play_click)

	heapsort.limits_changed.connect(on_limits_changed)
	heapsort.auto_play_changed.connect(on_auto_play_changed)
	heapsort.phase_changed.connect(func(_phase: int) -> void: aktualisiere_auto_knopf())
	aktualisiere_auto_knopf()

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
	$Leiste/HBoxContainer.hide()
	$Leiste/HBoxContainer/AutoAlgo.hide()
	$Leiste/SpeedGruppe.hide()
	$Leiste/NumbersGruppe.hide()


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
	aktualisiere_auto_knopf()


func aktualisiere_auto_knopf() -> void:
	if heapsort == null or auto_algo == null:
		return
	if heapsort.is_finished():
		auto_algo.theme = theme_fertig
		auto_algo.tooltip_text = "Fertig sortiert"
	elif heapsort.is_auto_running():
		auto_algo.theme = theme_pause
		auto_algo.tooltip_text = "Anhalten (Leertaste)"
	else:
		auto_algo.theme = theme_play
		auto_algo.tooltip_text = "Automatisch sortieren (Leertaste)"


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

	if not heapsort.level_mode:
		moves_label.text = "Züge: %d / %d" % [moves, heapsort.required_moves]
	else:
		moves_label.text = "Züge: %d / %s" % [
			moves,
			"∞" if max_moves < 0 else str(max_moves)
		]

	if max_errors >= 0 and errors > max_errors:
		errors_label.text = "Fehler\nüberschritten"
	else:
		errors_label.text = "Fehler: %d / %s" % [
			errors,
			"∞" if max_errors < 0 else str(max_errors)
		]

func on_restart_pressed() -> void:
	heapsort.reset()


func steuerung_text() -> String:
	var zeilen: Array[String] = [
		taste("ESC", "Pause-Menü"),
		taste("F", "Baum zoomen"),
	]
	if heapsort.level_mode and not heapsort.allow_auto_play:
		zeilen.append(taste("←", "1 Schritt zurück"))
	else:
		zeilen.append(taste("Leertaste", "Auto-Zug vor"))
		zeilen.append(taste("← / →", "1 Schritt zurück / weiter"))
		zeilen.append(taste("1 / 2 / 3", "Zahl / Größe / Farbe"))
	var text := "[center][table=2]"
	for zeile in zeilen:
		text += zeile
	return text + "[/table][/center]"


func taste(name: String, wirkung: String) -> String:
	return "[cell][left]%s[/left][/cell][cell][left] →  %s[/left][/cell]" % [name, wirkung]
