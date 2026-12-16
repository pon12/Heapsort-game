extends AudioStreamPlayer

@export var songs: Array[AudioStream] = []
## Anzeigename im Song-Dropdown, gleiche Reihenfolge wie "songs".
## Leerer Eintrag = automatischer Name ("Song 1", "Song 2", ...).
@export var song_namen: Array[String] = []

func _ready() -> void:
	if songs.size() > 0:
		var song_index: int = int(SettingsStartup.get_setting("audio", "song_index", 0))
		waehle_song(song_index)

func waehle_song(index: int) -> void:
	if index < 0 or index >= songs.size():
		return

	stream = songs[index]
	play()
	
func get_song_name(index: int) -> String:
	if index < 0 or index >= songs.size():
		return ""

	if index < song_namen.size() and song_namen[index] != "":
		return song_namen[index]

	var song: AudioStream = songs[index]

	if song.resource_name != "":
		return song.resource_name

	return "Song " + str(index + 1)
