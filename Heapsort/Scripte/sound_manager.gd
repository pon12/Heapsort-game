extends Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

var click_sound: AudioStream = preload("res://Audio/Soundeffects/keksbutton click.mp3")
var grab_sound: AudioStream = preload("res://Audio/Soundeffects/kugel grab.mp3")
var level_sound: AudioStream = preload("res://Audio/Soundeffects/Level Sound.mp3")
var all_correct_sound: AudioStream = preload("res://Audio/Soundeffects/Alles richtig.mp3")

func spiele(sound: AudioStream, lautstaerke_db: float = 0.0) -> void:
	if sound == null:
		return

	var player := AudioStreamPlayer.new()
	player.stream = sound
	player.volume_db = lautstaerke_db
	player.bus = "SFX"
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

func play_click() -> void:
	spiele(click_sound, -6.0)

func play_grab() -> void:
	spiele(grab_sound, -6.0)

func play_level() -> void:
	spiele(level_sound)

func play_all_correct() -> void:
	spiele(all_correct_sound)

var swap_sound: AudioStream = preload("res://Audio/Soundeffects/Kugel Swap.mp3")

func play_swap() -> void:
	if swap_sound == null:
		return

	var player := AudioStreamPlayer.new()
	player.stream = swap_sound
	player.volume_db = -6.0
	player.bus = "SFX"
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

var menu_sound: AudioStream = preload("res://Audio/Soundeffects/Menü Sound.mp3")

func play_menu_open() -> void:
	if menu_sound == null:
		return

	var player := AudioStreamPlayer.new()
	player.stream = menu_sound
	player.bus = "SFX"
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

var error_sound: AudioStream = preload("res://Audio/FehlerSound/Fehlersound.mp3")

func play_error() -> void:
	if error_sound == null:
		return

	var player := AudioStreamPlayer.new()
	player.stream = error_sound
	player.volume_db = -8.0
	player.bus = "SFX"
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

var win_sound: AudioStream = preload("res://Audio/gewonnen.mp3")
var win_sound_active: bool = false

func play_win() -> void:
	if win_sound_active:
		return

	if win_sound == null:
		return

	win_sound_active = true

	var music_was_playing: bool = MusicManager.playing and not MusicManager.stream_paused

	MusicManager.stream_paused = true

	var player := AudioStreamPlayer.new()
	player.stream = win_sound
	player.bus = "SFX"
	add_child(player)

	player.finished.connect(
		func() -> void:
			player.queue_free()
			if music_was_playing:
				MusicManager.stream_paused = false
	)

	player.play()

func reset_win() -> void:
	win_sound_active = false
