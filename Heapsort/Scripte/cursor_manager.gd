extends Node
## Weihnachtshand als Mauszeiger im ganzen Spiel (Autoload "CursorManager").
## Offene Hand normal, geschlossene Hand solange eine Maustaste gedrückt ist.
## Läuft auch, wenn das Spiel pausiert ist (Pausemenü, Einstellungen).

const HAND_OFFEN: Texture2D = preload("res://Assets/UI/Cursor/cursor_offen.png")
const HAND_ZU: Texture2D = preload("res://Assets/UI/Cursor/cursor_zu.png")
## Klickpunkt im Bild = Spitze des Zeigefingers. Gilt für beide Hände,
## damit die Hand beim Wechsel nicht springt.
const KLICKPUNKT: Vector2 = Vector2(8, 1)

var gedrueckt: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	setze_cursor(false)


## Fragt den Maustasten-Zustand direkt ab. So klappt der Wechsel überall,
## auch in eigenen Fenstern wie den Einstellungen, die Klicks selbst verarbeiten.
func _process(_delta: float) -> void:
	var jetzt: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) \
		or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if jetzt != gedrueckt:
		gedrueckt = jetzt
		setze_cursor(jetzt)


func setze_cursor(zu: bool) -> void:
	var bild: Texture2D = HAND_ZU if zu else HAND_OFFEN
	# Normaler Zeiger und "Hand über Button" bekommen beide die Weihnachtshand
	Input.set_custom_mouse_cursor(bild, Input.CURSOR_ARROW, KLICKPUNKT)
	Input.set_custom_mouse_cursor(bild, Input.CURSOR_POINTING_HAND, KLICKPUNKT)
