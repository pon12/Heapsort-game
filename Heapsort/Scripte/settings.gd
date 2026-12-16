extends Window

@export var screen_mode_button: OptionButton
@export var mute_button: CheckBox
@export var song_button: OptionButton
@export var music_slider: HSlider
@export var music_spinbox: SpinBox
@export var sfx_slider: HSlider
@export var sfx_spinbox: SpinBox

## Wie viele Songs die aufgeklappte Liste zeigt, der Rest wird gescrollt.
const SICHTBARE_SONGS: float = 4.0

func _ready() -> void:
	match_config()
	song_button.get_popup().about_to_popup.connect(begrenze_song_liste)

func match_config() -> void:
	var screen_value: Variant = SettingsStartup.get_setting("display", "fullscreen", false)
	match screen_value:
		false:
			screen_mode_button.select(0)
		true:
			screen_mode_button.select(1)
	var muted: bool = SettingsStartup.get_setting("audio", "muted", false)
	mute_button.set_pressed_no_signal(muted)
	lade_songs()
	var volume: float = float(SettingsStartup.get_setting("audio", "volume", 50.0))
	music_slider.set_value_no_signal(volume)
	music_spinbox.set_value_no_signal(volume)
	var sfx_volume: float = float(
	SettingsStartup.get_setting("audio", "sfx_volume", 50.0)
)
	sfx_slider.set_value_no_signal(sfx_volume)
	sfx_spinbox.set_value_no_signal(sfx_volume)

func _on_close_requested() -> void:
	visible = false
func on_button_save_exit_pressed() -> void:
	SettingsStartup.save_settings()
	visible = false


func on_window_screen_setting(index: int) -> void:
	match index:
		0:
			SettingsStartup.set_setting("display", "fullscreen", false)
			#DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		1:
			SettingsStartup.set_setting("display", "fullscreen", true)
			#DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	SettingsStartup.apply_all_settings()

func _on_mute_button_toggled(toggled_on: bool) -> void:
	SettingsStartup.set_setting("audio", "muted", toggled_on)
	SettingsStartup.apply_audio()
	
func lade_songs() -> void:
	song_button.clear()

	for i in range(MusicManager.songs.size()):
		song_button.add_item(MusicManager.get_song_name(i), i)

	if MusicManager.songs.size() > 0:
		var index: int = int(SettingsStartup.get_setting("audio", "song_index", 0))
		song_button.select(clampi(index, 0, MusicManager.songs.size() - 1))
		
## Macht die aufgeklappte Song-Liste so klein, dass sie unter das Dropdown passt.
## Läuft jedes Mal kurz bevor die Liste aufgeht.
func begrenze_song_liste() -> void:
	var popup: PopupMenu = song_button.get_popup()
	if popup.item_count == 0:
		return
	popup.max_size = Vector2i.ZERO # erst ohne Grenze messen
	# Innenrand oben/unten der Liste getrennt rechnen, sonst fehlt unten ein Stück
	var panel: StyleBox = popup.get_theme_stylebox("panel")
	var rand: float = panel.get_margin(SIDE_TOP) + panel.get_margin(SIDE_BOTTOM)
	var eintrag_hoehe: float = (popup.get_contents_minimum_size().y - rand) / popup.item_count
	popup.max_size = Vector2i(16384, ceili(eintrag_hoehe * SICHTBARE_SONGS + rand) + 4)

func _on_song_selected(index: int) -> void:
	MusicManager.waehle_song(index)
	SettingsStartup.set_setting("audio", "song_index", index)

func _on_music_slider_value_changed(value: float) -> void:
	music_spinbox.set_value_no_signal(value)
	SettingsStartup.set_setting("audio", "volume", value)
	SettingsStartup.apply_audio()

func _on_music_spinbox_value_changed(value: float) -> void:
	music_slider.set_value_no_signal(value)
	SettingsStartup.set_setting("audio", "volume", value)
	SettingsStartup.apply_audio()
	
func _on_sfx_slider_value_changed(value: float) -> void:
	sfx_spinbox.set_value_no_signal(value)
	SettingsStartup.set_setting("audio", "sfx_volume", value)
	SettingsStartup.apply_sfx()

func _on_sfx_spinbox_value_changed(value: float) -> void:
	sfx_slider.set_value_no_signal(value)
	SettingsStartup.set_setting("audio", "sfx_volume", value)
	SettingsStartup.apply_sfx()
