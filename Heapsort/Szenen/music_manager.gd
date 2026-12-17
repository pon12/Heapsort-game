extends AudioStreamPlayer

signal song_changed(index: int)
@export var songs: Array[AudioStream] = []
## Anzeigename im Song-Dropdown, gleiche Reihenfolge wie "songs".
## Leerer Eintrag = automatischer Name ("Song 1", "Song 2", ...).
@export var song_namen: Array[String] = []

var current_song_index: int = 0


func _ready() -> void:
	finished.connect(_on_song_finished)

	if songs.size() > 0:
		var song_index: int = int(SettingsStartup.get_setting("audio", "song_index", 0))
		waehle_song(clampi(song_index, 0, songs.size() - 1))


func waehle_song(index: int) -> void:
	if index < 0 or index >= songs.size():
		return

	if songs[index] == null:
		return

	current_song_index = index

	stream = songs[index].duplicate() as AudioStream

	if stream is AudioStreamMP3:
		stream.loop = false

	elif stream is AudioStreamOggVorbis:
		stream.loop = false

	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_DISABLED

	play()
	song_changed.emit(current_song_index)

func _on_song_finished() -> void:
	if songs.is_empty():
		return

	for i in range(1, songs.size() + 1):
		var next_index: int = (current_song_index + i) % songs.size()

		if songs[next_index] != null:
			waehle_song(next_index)
			return


func get_song_name(index: int) -> String:
	if index < 0 or index >= songs.size():
		return ""

	if index < song_namen.size() and song_namen[index] != "":
		return song_namen[index]

	var song: AudioStream = songs[index]

	if song == null:
		return ""

	if song.resource_name != "":
		return song.resource_name

	return "Song " + str(index + 1)
