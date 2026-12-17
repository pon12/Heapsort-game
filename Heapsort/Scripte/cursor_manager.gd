extends Node

const HAND_OFFEN: Texture2D = preload("res://Assets/UI/Cursor/cursor_offen.png")
const HAND_ZU: Texture2D = preload("res://Assets/UI/Cursor/cursor_zu.png")
const KLICKPUNKT: Vector2 = Vector2(8, 1)

var gedrueckt: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	setze_cursor(false)


func _process(_delta: float) -> void:
	var jetzt: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) \
		or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if jetzt != gedrueckt:
		gedrueckt = jetzt
		setze_cursor(jetzt)


func setze_cursor(zu: bool) -> void:
	var bild: Texture2D = HAND_ZU if zu else HAND_OFFEN
	Input.set_custom_mouse_cursor(bild, Input.CURSOR_ARROW, KLICKPUNKT)
	Input.set_custom_mouse_cursor(bild, Input.CURSOR_POINTING_HAND, KLICKPUNKT)
