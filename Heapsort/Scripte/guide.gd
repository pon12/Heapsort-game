extends Control

signal guide_beendet

const SEITEN: Array[Dictionary] = [
	{
		"titel": "WILLKOMMEN IM HEAPSORT-WEIHNACHTSZIMMER!",
		"text": "Hier lernst du den Heapsort-Algorithmus auf eine spielerische Art und Weise kennen."
	},
	{
		"titel": "DAS WEIHNACHTSZIMMER",
		"text": "Der Weihnachtsbaum auf der linken Seite zeigt dir die Zahlen als Kugeln an ..."
	},
	# ... weitere Seiten
]

var seite: int = 0

@onready var titel: Label = %Titel
@onready var text: RichTextLabel = %Text
@onready var seiten_label: Label = %SeitenLabel
@onready var zurueck_button: Button = %ZurueckButton
@onready var weiter_button: Button = %WeiterButton
@onready var ueberspringen_button: Button = %UeberspringenButton


func _ready() -> void:
	zurueck_button.pressed.connect(zurueck)
	weiter_button.pressed.connect(weiter)
	ueberspringen_button.pressed.connect(beenden)
	zeige_seite()


func zeige_seite() -> void:
	var daten: Dictionary = SEITEN[seite]
	var ist_letzte: bool = seite == SEITEN.size() - 1
	titel.text = daten["titel"]
	text.text = daten["text"]
	seiten_label.text = "%d / %d" % [seite + 1, SEITEN.size()]
	zurueck_button.disabled = seite == 0
	weiter_button.text = "Los geht's" if ist_letzte else "Weiter"
	ueberspringen_button.visible = not ist_letzte


func weiter() -> void:
	if seite == SEITEN.size() - 1:
		beenden()
		return
	seite += 1
	zeige_seite()


func zurueck() -> void:
	seite -= 1
	zeige_seite()


func beenden() -> void:
	guide_beendet.emit()
