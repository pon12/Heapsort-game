extends Control
@onready var bilder_box: Control = %BilderBox
@onready var bild_vor: TextureRect = %BildVor
@onready var pfeil: Control = %Pfeil
@onready var bild_nach: TextureRect = %BildNach
@onready var titel: Label = %Titel
@onready var text: RichTextLabel = %Text
@onready var seiten_label: Label = %SeitenLabel
@onready var zurueck_button: Button = %ZurueckButton
@onready var weiter_button: Button = %WeiterButton
@onready var ueberspringen_button: Button = %UeberspringenButton
signal guide_beendet

const BILD_ORDNER: String = "res://Assets/Guide/"

const SEITEN: Array[Dictionary] = [
	{
		"titel": "WILLKOMMEN IM HEAPSORT-WEIHNACHTSZIMMER!",
		"bild": "",
		"text": "Hier lernst du den Heapsort-Algorithmus auf eine spielerische Art und Weise kennen."
	},
	{
		"titel": "DAS WEIHNACHTSZIMMER",
		"bild": "seite_2_zimmer.png",
		"text": "Der Weihnachtsbaum auf der linken Seite zeigt dir die Zahlen als Kugeln an, welche zu sortieren sind. Am Kamin hängen die Socken, die das Array abbilden. Sie dienen nur der Anschauung und sind kein Bedienelement. Gewerkelt wird einzig und allein am Baum."
	},
	{
		"titel": "WAS IST HEAPSORT",
		"bild": "",
		"text": """Heapsort ist ein Sortieralgorithmus, der eine spezielle Baumstruktur verwendet: den sogenannten Heap.

In unserem Spiel sind die Zahlen Kugeln in einem Binärbaum. Ziel ist es, sie mithilfe des Heap-Prinzips in aufsteigender Reihenfolge zu sortieren.

Heapsort besteht aus zwei Phasen:
1. [b]Max-Heap aufbauen:[/b] Die größte Zahl wird an die Spitze des Baumes gebracht.
2. [b]Sortieren:[/b] Die größte Zahl wird schrittweise aus dem Heap entfernt und im sortierten Bereich abgelegt."""
	},
	{
		"titel": "WAS IST EIN MAX-HEAP?",
		"bild": "seite_4_heap_bedingung.png",
		"text": """Ein Max-Heap ist ein Binärbaum, in dem jeder Elternknoten mindestens so groß ist wie seine Kinder.

• Elternknoten ≥ linkes Kind
• Elternknoten ≥ rechtes Kind
• Die größte Zahl steht immer an der Wurzel (ganz oben)

[b]Merke:[/b] Der Baum muss nicht vollständig sortiert sein. Es zählt nur, dass die Bedingung an jedem Knoten erfüllt ist."""
	},
	{
		"titel": "BAUM UND ARRAY",
		"bild": "seite_5_baum_array.png",
		"text": """Der Baum und die Socken am Kamin zeigen dieselben Zahlen. Die Socken sind das Array, der Baum ist nur eine andere Sicht darauf.

Der Baum wird Ebene für Ebene von links nach rechts in das Array gelesen: erst die Wurzel, dann die zweite Ebene, dann die dritte und so weiter.

Für den Knoten an Position [b]i[/b] gilt:
• linkes Kind: [b]2i[/b]
• rechtes Kind: [b]2i + 1[/b]
• Elternknoten: [b]i ÷ 2[/b] (abgerundet)

[b]Beispiel:[/b] Der Knoten auf Socke 3 hat die Kinder auf Socke 6 und 7. Sein Elternknoten ist Socke 1.

[b]Merke:[/b] Wenn du einen Knoten im Baum tauschst, tauschen auch die Socken ihre Plätze."""
	},
	{
		"titel": "MAX-HEAP AUFBAUEN",
		"bild": "seite_6_heap_aufbauen.png",
		"text": """Bevor sortiert wird, muss aus den Zahlen ein gültiger Max-Heap entstehen. Dazu prüfst du den Baum von unten nach oben, beginnend beim letzten Elternknoten.

[b]So funktioniert es (Sift-Down):[/b] Ein Knoten sinkt im Baum nach unten, bis er passt.
1. Wähle einen Elternknoten
2. Vergleiche ihn mit seinen Kindern
3. Ist ein Kind größer, tausche mit dem größeren Kind
4. Wiederhole das an der neuen Position, bis die Bedingung erfüllt ist
5. Gehe zum nächsten Elternknoten in Richtung Wurzel

[b]Ziel:[/b] Jeder Elternknoten ist größer oder gleich seinen Kindern, die größte Zahl steht an der Wurzel."""
	},
	{
		"titel": "SORTIEREN",
		"bild": "seite_7_sortieren.png",
		"text": """Die größte Zahl steht an der Wurzel. Sie wandert jetzt an ihren endgültigen Platz.

[b]Entnehmen:[/b]
1. Tausche die Wurzel mit dem letzten Element des unsortierten Bereichs.
2. Dieses Element gehört nun zum sortierten Bereich und wird nicht mehr beachtet.
3. Der aktive Heap wird um ein Element kleiner.

[b]Reparieren:[/b] Durch den Tausch kann die Heap-Bedingung an der Wurzel verletzt sein. Mache an der Wurzel Sift-Down, bis die Bedingung wieder erfüllt ist.

[b]Wiederhole[/b] Entnehmen und Reparieren, bis nur noch ein Element im Heap übrig ist."""
	},
	{
		"titel": "DIE SPIELMODI",
		"bild": "seite_8_modi.png",
		"text": """[b]Freier Modus[/b]
• Hier gibst du die Zahlen selbst ein, bis zu 15 Stück.
• Du sortierst sie mit Heapsort, so oft du willst, ohne feste Vorgaben und ohne Zuglimit.
• Ideal zum Ausprobieren und Üben.

[b]Simulation (im freien Modus)[/b]
• Mit dem Start-Button lässt du Heapsort automatisch ablaufen. Der Algorithmus löst deine Zahlen Schritt für Schritt von selbst.
• Mit Weiter und Zurück gehst du manuell einen Schritt vor oder zurück.
• So kannst du jeden Tausch in Ruhe nachvollziehen.

[b]Levelmodus[/b]
• Du erreichst ihn über das Hauptmenü und wählst dort dein Level aus.
• Jedes Level hat feste Vorgaben. Je nach Level baust du nur den Heap auf oder sortierst den ganzen Baum.
• Die Kugeln unterscheiden sich in Zahl, Farbe und später auch in der Größe. Welche Farbe mehr zählt, steht direkt am Baum. Die Farbe geht immer vor der Zahl.
• Jede Farbe hat ein Symbol (wie bei Spielkarten), damit du die Kugeln auch ohne Farbsehen unterscheiden kannst.
• Das Tauschen zweier Kugeln ist ein Zug. Der letzte Tausch jeder Phase zählt nicht mit. In schweren Leveln sind die Züge begrenzt. Sind sie aufgebraucht, musst du das Level wiederholen."""
	},
	{
		"titel": "DIE EINSTELLUNGEN",
		"bild": "seite_9_einstellungen.png",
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
		"text": "Dann viel Spaß beim Sortieren!"
	},
]

var seite: int = 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	zurueck_button.pressed.connect(zurueck)
	weiter_button.pressed.connect(weiter)
	ueberspringen_button.pressed.connect(beenden)
	zeige_seite()


func zeige_seite() -> void:
	var daten: Dictionary = SEITEN[seite]
	var ist_letzte: bool = seite == SEITEN.size() - 1
	titel.text = daten["titel"]
	text.text = daten["text"]
	zeige_bilder(daten["bild"], daten.get("bild_nachher", ""))
	seiten_label.text = "%d / %d" % [seite + 1, SEITEN.size()]
	zurueck_button.disabled = seite == 0
	weiter_button.text = "Los geht's" if ist_letzte else "Weiter"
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
