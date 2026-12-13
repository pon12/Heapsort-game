extends Node

const ORDNER: String = "C:/Users/Fxkue/Desktop/Pics/"


func _unhandled_input(event: InputEvent) -> void:
	var taste: InputEventKey = event as InputEventKey
	if taste != null and taste.pressed and not taste.echo and taste.keycode == KEY_F12:
		mache_screenshot()


func mache_screenshot() -> void:
	if not OS.is_debug_build():
		return
	DirAccess.make_dir_recursive_absolute(ORDNER)
	var bild: Image = get_viewport().get_texture().get_image()
	var zeit: String = Time.get_datetime_string_from_system().replace(":", "-")
	var pfad: String = ORDNER + "screenshot_" + zeit + ".png"
	bild.save_png(pfad)
	print("Screenshot gespeichert: ", ProjectSettings.globalize_path(pfad))
