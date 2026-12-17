extends Node

signal hinweise_geaendert(aus: bool)
signal fehlerlimit_geaendert(aus: bool)

const PATH: String = "user://settings.cfg"

var config: ConfigFile = ConfigFile.new()
var letzte_fenstergroesse: Vector2i = Vector2i.ZERO

func _ready() -> void:
	var error: Error = config.load(PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Settings: could not read %s (error %d)" % [PATH, error])
	apply_all_settings()
	var fenster := get_window()
	letzte_fenstergroesse = fenster.size
	fenster.min_size = Vector2i(576, 324)
	fenster.size_changed.connect(halte_seitenverhaeltnis)


func halte_seitenverhaeltnis() -> void:
	var fenster := get_window()
	if fenster.mode != Window.MODE_WINDOWED:
		letzte_fenstergroesse = fenster.size
		return
	var verhaeltnis: float = float(ProjectSettings.get_setting("display/window/size/viewport_width")) / float(ProjectSettings.get_setting("display/window/size/viewport_height"))
	var groesse := fenster.size
	var ziel := groesse
	if absi(groesse.x - letzte_fenstergroesse.x) >= absi(groesse.y - letzte_fenstergroesse.y):
		ziel.y = roundi(groesse.x / verhaeltnis)
	else:
		ziel.x = roundi(groesse.y * verhaeltnis)
	letzte_fenstergroesse = ziel
	if ziel != groesse:
		fenster.set_deferred("size", ziel)

func apply_all_settings() -> void:
	apply_display()
	apply_audio()
	apply_sfx()


func apply_audio() -> void:
		var muted: bool = get_setting("audio", "muted", false)
		var volume: float = float(get_setting("audio", "volume", 50.0))

		var music_bus: int = AudioServer.get_bus_index("Music")
		if music_bus != -1:
			AudioServer.set_bus_mute(music_bus, muted)

		if is_instance_valid(MusicManager):
			MusicManager.volume_linear = volume / 100.0
	
func apply_display() -> void:
	var fullscreen: bool = get_setting("display", "fullscreen", false)
	if fullscreen == true:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif fullscreen == false:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func get_setting(section: String, key: String, default_value: Variant) -> Variant:
	return config.get_value(section, key, default_value)

func set_setting(section: String, key: String, value: Variant) -> void:
	config.set_value(section, key, value)

func hinweise_aus() -> bool:
	return bool(get_setting("gameplay", "hinweise_aus", false))

func setze_hinweise_aus(aus: bool) -> void:
	set_setting("gameplay", "hinweise_aus", aus)
	hinweise_geaendert.emit(aus)

func fehlerlimit_aus() -> bool:
	return bool(get_setting("gameplay", "fehlerlimit_aus", false))

func setze_fehlerlimit_aus(aus: bool) -> void:
	set_setting("gameplay", "fehlerlimit_aus", aus)
	fehlerlimit_geaendert.emit(aus)

func setze_fehlerlimit(wert: int) -> void:
	set_setting("gameplay", "error_limit", wert)
	fehlerlimit_geaendert.emit(fehlerlimit_aus())

func save_settings() -> void:
	var error: Error = config.save(PATH)
	if error != OK:
		push_error("Settings: save failed (error %d)" % error)

func apply_sfx() -> void:
	var volume: float = float(get_setting("audio", "sfx_volume", 50.0))
	var bus_index: int = AudioServer.get_bus_index("SFX")

	if bus_index == -1:
		push_warning("Audiobus SFX wurde nicht gefunden.")
		return

	AudioServer.set_bus_volume_linear(
		bus_index,
		clampf(volume / 100.0, 0.0, 1.0)
	)
