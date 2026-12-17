extends Control
@onready var bilder_box: Control = %BilderBox
@onready var bild_vor: TextureRect = %BildVor
@onready var pfeil: Control = %Pfeil
@onready var bild_nach: TextureRect = %BildNach
@onready var titel: Label = %Titel
@onready var text: RichTextLabel = %Text
@onready var seiten_label: Label = %SeitenLabel
@onready var zurueck_button: BaseButton = %ZurueckButton
@onready var weiter_button: BaseButton = %WeiterButton
@onready var ueberspringen_button: BaseButton = %UeberspringenButton
signal guide_beendet

const BILD_ORDNER: String = "res://Assets/Guide/"

const SEITEN: Array[Dictionary] = [
	{
		"titel": "WILLKOMMEN IM HEAPSORT-WEIHNACHTSZIMMER!",
		"bild": "seite_1_2_zimmer.png",
		"v": "mitte",
		"text": "Hier lernst du den Heapsort-Algorithmus auf eine spielerische Art und Weise kennen."
	},
	{
		"titel": "WILLKOMMEN IM HEAPSORT-WEIHNACHTSZIMMER!",
		"bild": "seite_1_2_zimmer.png",
		"text": "Der Weihnachtsbaum auf der linken Seite zeigt dir die Zahlen als Kugeln an, welche zu sortieren sind. Oben an der Wand hängen die Socken, die das Array abbilden. Sie dienen nur der Anschauung und sind kein Bedienelement. Gewerkelt wird einzig und allein am Baum."
	},
	{
		"titel": "WAS IST HEAPSORT?",
		"bild": "idee_vorher.png",
		"bild_nachher": "idee_nachher.png",
		"text": """Heapsort sortiert Zahlen von klein nach groß.
Der Trick: Du holst immer die [b]größte[/b] Zahl und legst sie hinten ab. Dann die nächstgrößte, und so weiter.
Unser Beispiel: 4, 7, 2, 3, 9, 8, 13, 5, 6, 14, 12, 11, 15, 10, 1"""
	},
	{
		"titel": "DER BAUM",
		"bild": "baum_begriffe.png",
		"text": """Die Zahlen sitzen als Kugeln in einem Baum.
[b]Wurzel:[/b] die Kugel ganz oben        |        [b]Kinder:[/b] die zwei Kugeln direkt darunter        |        [b]Elternkugel:[/b] die Kugel direkt darüber
Jede Kugel hat höchstens zwei Kinder."""
	},
	{
		"titel": "BAUM UND ARRAY",
		"bild": "baum_array.png",
		"text": """Die Socken zeigen dieselben Zahlen in einer Reihe.
Der Baum wird Ebene für Ebene von links nach rechts in die Socken gelesen. Gezählt wird ab 1.
[b]Merke:[/b] Tauschst du Kugeln im Baum, tauschen auch die Socken."""
	},
	{
		"titel": "KINDER FINDEN",
		"bild": "kinder.png",
		"text": """Für die Position [b]i[/b] gilt:
• linkes Kind: [b]2i[/b]   |   rechtes Kind: [b]2i + 1[/b]   |   Elternkugel: [b]i ÷ 2[/b] (abgerundet)
[b]Beispiel:[/b] Die [b]2[/b] liegt auf Position 3. Ihre Kinder liegen auf Position 6 (die [b]8[/b]) und Position 7 (die [b]13[/b])."""
	},
	{
		"titel": "WAS IST EIN MAX-HEAP?",
		"bild": "maxheap_nein.png",
		"bild_nachher": "maxheap_ja.png",
		"text": """Ein Max-Heap hat nur eine Regel:
[b]Jede Kugel ist mindestens so groß wie ihre Kinder.[/b] Darum sitzt die größte Zahl immer ganz oben.
[b]Links[/b]: Die [b]4[/b] ist kleiner als ihr Kind [b]7[/b] -> Kein Max-Heap.   |   [b]Rechts[/b]: Die [b]13[/b] ist größer als ihre Kinder [b]10[/b] und [b]1[/b] -> Dieses Stück ist ein Max-Heap."""
	},
	{
		"titel": "DIE KUGEL SINKT",
		"bild": "",
		"v": "mitte",
		"text": """Ist eine Kugel zu klein, sinkt sie nach unten (Sift-Down):
1. Vergleiche sie mit ihren zwei Kindern.
2. Ist ein Kind größer, tausche mit dem [b]größeren[/b] Kind.
3. Wiederhole das, bis sie passt oder unten ankommt."""
	},
	{
		"titel": "SINKEN: EIN BEISPIEL",
		"bild": "sinken_vorher.png",
		"bild_nachher": "sinken_nachher.png",
		"text": """Die [b]8[/b] hat die Kinder [b]11[/b] und [b]15[/b].
Die [b]15[/b] ist größer, also tauschen [b]8[/b] und [b]15[/b].   |   Die [b]8[/b] sitzt jetzt ganz unten. [b]Fertig[/b].
[b]Warum das größere Kind?[/b] Sonst wäre das andere Kind größer als seine neue Elternkugel."""
	},
	{
		"titel": "SCHRITT 1: HEAP AUFBAUEN",
		"bild": "aufbauen_vorher.png",
		"bild_nachher": "aufbauen_nachher.png",
		"text": """Zuerst machst du aus den Zahlen einen Max-Heap:
1. Starte bei der letzten Elternkugel: Position 7.   |   2. Lass sie absinken.
3. Gehe eine Position zurück (6, 5, 4 ...) und wiederhole.   |   4. Die Wurzel ist als Letzte dran.
Die Kugeln ab Position [b]8[/b] haben keine Kinder und müssen nichts tun."""
	},
	{
		"titel": "HEAP AUFBAUEN: LOS GEHT'S",
		"bild": "aufbauen_tausche.png",
		"bild_nachher": "aufbauen_zwischen.png",
		"text": """Bei uns passiert zuerst Folgendes:
Position 7: Die [b]13[/b] passt schon. Kein Tausch.   |   Position 6: Die [b]8[/b] tauscht mit der [b]15[/b].
Position 5: Die [b]9[/b] tauscht mit der [b]14[/b].   |   Position 4: Die [b]3[/b] tauscht mit der [b]6[/b].
Dann sind Position 3, 2 und 1 dran."""
	},
	{
		"titel": "HEAP AUFBAUEN: DIE WURZEL",
		"bild": "aufbauen_wurzel.png",
		"bild_nachher": "aufbauen_nachher.png",
		"text": """Zuletzt sinkt die [b]4[/b] an der Wurzel ganz nach unten:
Die [b]4[/b] tauscht mit der [b]15[/b].   |   Die [b]4[/b] tauscht mit der [b]13[/b].   |   Die [b]4[/b] tauscht mit der [b]10[/b].
Der Max-Heap steht! Die Socken zeigen jetzt:
15, 14, 13, 6, 12, 11, 10, 5, 3, 9, 7, 2, 8, 4, 1"""
	},
	{
		"titel": "SCHRITT 2: TAUSCHEN",
		"bild": "tauschen_vorher.png",
		"bild_nachher": "tauschen_nachher.png",
		"text": """Jetzt legst du die größte Zahl ab: Bei uns tauschst du die [b]15[/b] mit der [b]1[/b]
1. Tausche die Wurzel mit der letzten Kugel des Heaps.
2. Die große Zahl ist damit [b]sortiert[/b]. Sie bleibt dort für immer.
3. Der Heap ist jetzt eine Kugel kleiner."""
	},
	{
		"titel": "SCHRITT 2: REPARIEREN",
		"bild": "reparieren_vorher.png",
		"bild_nachher": "reparieren_nachher.png",
		"text": """Oben sitzt jetzt eine zu kleine Kugel. Der Heap stimmt nicht mehr. Lass die [b]1[/b] absinken:
Tausch mit der [b]14[/b]   |   Tausch mit der [b]12[/b]   |   Tausch mit der [b]9[/b]
Jetzt sitzt die [b]14[/b] an der Spitze und der Heap stimmt wieder."""
	},
	{
		"titel": "SCHRITT 2: WIEDERHOLEN",
		"bild": "reparieren_nachher.png",
		"bild_nachher": "wiederholen_nachher.png",
		"text": """Wiederhole Tauschen und Reparieren, jedes Mal mit einer Kugel weniger im Heap:
Runde 2: Die [b]14[/b] geht auf Position 14.   |   Runde 3: Die [b]13[/b] geht auf Position 13.   |   ... und so weiter.
Am Ende steht alles von klein nach groß in den Socken."""
	},
	{
		"titel": "ZUSAMMENFASSUNG",
		"bild": "",
		"v": "mitte",
		"text": """[b]1.[/b] Baue einen Max-Heap.
[b]2.[/b] Tausche die Wurzel mit der letzten Kugel des Heaps.
[b]3.[/b] Lass die neue Wurzel absinken.
[b]4.[/b] Wiederhole 2 und 3, bis alles sortiert ist."""
	},
	{
		"titel": "DIE SPIELMODI",
		"bild": "seite_17_freeplay.png",
		"v": "mitte",
		"text": """[b]Freier Modus[/b]
• Hier gibst du die Zahlen selbst ein, bis zu 15 Stück.
• Du sortierst sie mit Heapsort, so oft du willst, ohne feste Vorgaben und ohne Zuglimit.
• Ideal zum Ausprobieren und Üben."""
	},
	{
		"titel": "DIE SPIELMODI",
		"bild": "seite_18_simulation.png",
		"v": "mitte",
		"text": """[b]Simulation (im freien Modus)[/b]
• Mit dem Start-Button lässt du Heapsort automatisch ablaufen. Der Algorithmus löst deine Zahlen Schritt für Schritt von selbst.
• Mit Weiter und Zurück gehst du manuell einen Schritt vor oder zurück.
• So kannst du jeden Tausch in Ruhe nachvollziehen."""
	},
	{
		"titel": "DIE SPIELMODI",
		"bild": "seite_19_level.png",
		"v": "mitte",
		"text": """[b]Levelmodus[/b]
• Du erreichst ihn über das Hauptmenü und wählst dort dein Level aus.
• Jedes Level hat feste Vorgaben. Je nach Level baust du nur den Heap auf oder sortierst den ganzen Baum.
• Die Kugeln unterscheiden sich in Zahl, Farbe und später auch in der Größe. 
• Welche Farbe mehr zählt, steht direkt am Baum. Die Farbe geht immer vor der Zahl.
• Jede Farbe hat ein Symbol (wie bei Spielkarten), damit du die Kugeln auch ohne Farbsehen unterscheiden kannst.
• Das Tauschen zweier Kugeln ist ein Zug. Der letzte Tausch jeder Phase zählt nicht mit. In schweren Leveln sind die Züge begrenzt."""
	},
	{
		"titel": "DIE EINSTELLUNGEN",
		"bild": "seite_20_einstellungen.png",
		"text": """• [b]Bildschirm Modus:[/b] Wähle, ob das Spiel im Fenster oder im Vollbild läuft.
• [b]Hintergrundmusik:[/b] Wähle den Song, der im Hintergrund läuft.
• [b]Musik-Lautstärke:[/b] Stelle ein, wie laut die Musik ist. Nutze den Regler oder gib einen Wert ein.
• [b]Soundeffekt-Lautstärke:[/b] Stelle die Lautstärke der Effekte ein, z. B. beim Tauschen von Kugeln.
• [b]Musik stummschalten:[/b] Schaltet die Musik aus. Die Soundeffekte bleiben an.
• [b]Speichern und Verlassen:[/b] Speichert deine Einstellungen und bringt dich zurück."""
	},
	{
		"titel": "BEREIT?",
		"bild": "",
		"v": "mitte",
		"text": "Dann viel Spaß beim Sortieren!"
	},
]

var seite: int = 0

func _ready() -> void:
	$Hintergrund.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	zurueck_button.pressed.connect(zurueck)
	weiter_button.pressed.connect(weiter)
	ueberspringen_button.pressed.connect(beenden)
	zeige_seite()


func zeige_seite() -> void:
	var daten: Dictionary = SEITEN[seite]
	var ist_letzte: bool = seite == SEITEN.size() - 1
	titel.text = daten["titel"]
	var inhalt: String = daten["text"]
	if daten.get("mitte", false):
		inhalt = "[center]" + inhalt + "[/center]"
	elif daten.get("block", false):
		inhalt = "[fill]" + inhalt + "[/fill]"
	else:
		inhalt = "[center]" + inhalt + "[/center]"
	text.bbcode_enabled = true
	text.text = inhalt
	match daten.get("v", "oben"):
		"mitte":
			text.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
		"unten":
			text.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
		_:
			text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	zeige_bilder(daten["bild"], daten.get("bild_nachher", ""))
	seiten_label.text = "%d / %d" % [seite + 1, SEITEN.size()]
	zurueck_button.disabled = seite == 0
	ueberspringen_button.visible = not ist_letzte




func zeige_bilder(vorher: String, nachher: String) -> void:
	var vor: Texture2D = lade_bild(vorher)
	var nach: Texture2D = lade_bild(nachher)
	bild_vor.texture = vor
	bild_nach.texture = nach
	bild_vor.visible = vor != null
	bild_nach.visible = nach != null
	pfeil.visible = vor != null and nach != null
	bilder_box.visible = vor != null


func lade_bild(dateiname: String) -> Texture2D:
	if dateiname == "":
		return null
	var pfad: String = BILD_ORDNER + dateiname
	if not ResourceLoader.exists(pfad):
		push_warning("Guide-Bild nicht gefunden: " + pfad)
		return null
	return load(pfad) as Texture2D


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
