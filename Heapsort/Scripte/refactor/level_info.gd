class_name LevelInfo
extends Control
## Level-Infos:
## - Start-Zettel mit Levelname, Beschreibung und Wertigkeit, schließt mit "Los geht's"
## - kompakte Wertigkeits-Legende unten links während des Levels
## - im freien Modus nur die Legende, und nur wenn Größe oder Farbe zählen (Tasten 2/3)
## Die Wertigkeit wird automatisch aus den Level-Daten gebaut (aktive Eigenschaften,
## vorkommende Farben und Größen). Nur die Beschreibung steht pro Level hier im Skript.

@export var heap_sort: HeapSort

## Kurzbeschreibung je Level-Nummer.
const BESCHREIBUNGEN := {
	1: "Nur die Zahlen zählen. Bau einen Max-Heap: Die größte Zahl gehört nach oben.",
	2: "Hier gibt es keine Zahlen – nur Farben. Die wertvollere Farbe gehört nach oben.",
	3: "Drei Farben, acht Kugeln. Merk dir, welche Farbe wie viel wert ist.",
	4: "Zahl und Farbe zählen zusammen. Eine kleine Zahl auf einer blauen Kugel kann mehr wert sein als eine große auf einer roten.",
	5: "Grün ist zurück: Zahl und Farbe zählen zusammen, jetzt mit drei Farben.",
	6: "Die Zahlen sind nur 0 oder 1 – die Farbe entscheidet fast alles.",
	7: "Die Zahlen sind nur 6 oder 7 – schau genau auf die Farben.",
	8: "Volles Haus: 15 Kugeln und vier Farben. Zahl und Farbe zählen zusammen.",
	9: "Keine Zahlen: Größe und Farbe zählen zusammen. Ist größer immer besser?",
	10: "Zahl und Größe zählen zusammen. Eine große Kugel ist viel wert.",
	11: "Alles zählt: Zahl + Größe + Farbe.",
	12: "Das Finale: Zahl + Größe + Farbe, 15 Kugeln – und nur 1 Fehler erlaubt.",
}

const BRAUN := Color(0.231, 0.141, 0.094)
const GROESSEN_NAMEN := {1: "klein", 8: "mittel", 15: "groß"}

var zettel: Control
var legende: RichTextLabel
var legende_panel: PanelContainer
## Ab so vielen verschiedenen Werten wird statt jedes Werts eine Skala gezeigt (freier Modus).
const MAX_EINZELWERTE := 5
## Je ein Wert pro Farbname der Kugel-Farbskala: Rot, Orange, Gelb, Grün, Türkis, Blau, Lila
const SKALA := [1, 3, 4, 7, 10, 12, 15]
## Höchstens so viele Farbpunkte pro Zeile in der kleinen Legende
const PUNKTE_PRO_ZEILE := 4


func _ready() -> void:
	if heap_sort == null:
		heap_sort = get_node_or_null("../../HeapSort") as HeapSort
	if heap_sort == null:
		hide()
		return
	# Ganze Bildschirmfläche (die HUD-Wurzel selbst hat keine Größe)
	position = Vector2.ZERO
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# HeapSort lädt die Level-Daten verzögert -> einen Frame warten
	await get_tree().process_frame
	await get_tree().process_frame
	baue_legende()
	if heap_sort.level_mode:
		baue_zettel()
	else:
		# Freier Modus: Legende folgt den Tasten 1/2/3 und neuen Kugeln
		heap_sort.attributes_changed.connect(func(_a: int) -> void: aktualisiere_legende())
		heap_sort.array_changed.connect(func(_i: Array[HeapItem], _s: int) -> void: aktualisiere_legende())
		aktualisiere_legende()


# ---------------------------------------------------------------- Inhalte

func formel(kurz: bool = false) -> String:
	var teile: Array[String] = []
	if heap_sort.use_numbers:
		teile.append("Zahl")
	if heap_sort.use_sizes:
		teile.append("Größe")
	if heap_sort.use_colors:
		teile.append("Farbe")
	if teile.size() == 1:
		return ("Wert = %s" if kurz else "Es zählt nur die %s.") % teile[0]
	return ("Wert = " if kurz else "Wert einer Kugel = ") + " + ".join(teile)


## Farbwerte, die in diesem Level vorkommen: Kreis in der Kugelfarbe + Wert.
func farb_zeile(kurz: bool = false) -> String:
	if not heap_sort.use_colors:
		return ""
	var raenge := vorkommende_werte(func(item: HeapItem) -> int: return item.color_rank)
	if raenge.size() > MAX_EINZELWERTE:
		raenge.assign(SKALA)
	var palette := HeapItem.default_palette()
	var teile: Array[String] = []
	for rang in raenge:
		var farbe: Color = palette[rang - 1].darkened(0.15)
		teile.append("[font_size=20][color=#%s]●[/color][/font_size] %d" % [farbe.to_html(false), rang])
	if not kurz:
		return "Farbe:  " + "   ".join(teile)
	var zeilen: Array[String] = []
	for start in range(0, teile.size(), PUNKTE_PRO_ZEILE):
		zeilen.append("   ".join(teile.slice(start, start + PUNKTE_PRO_ZEILE)))
	return "Farbe:\n" + "\n".join(zeilen)


func groessen_zeile(kurz: bool = false) -> String:
	if not heap_sort.use_sizes:
		return ""
	var raenge := vorkommende_werte(func(item: HeapItem) -> int: return item.size_rank)
	if raenge.size() > MAX_EINZELWERTE:
		return ("Größe:\n" if kurz else "Größe:  ") + "klein 1 → groß 15"
	var teile: Array[String] = []
	for rang in raenge:
		var name: String = GROESSEN_NAMEN.get(rang, "Größe %d" % rang)
		teile.append("%s %d" % [name, rang])
	return ("Größe:\n" if kurz else "Größe:  ") + " · ".join(teile)


func vorkommende_werte(wert: Callable) -> Array[int]:
	var gesehen: Array[int] = []
	for item in heap_sort.initial_items:
		var w: int = wert.call(item)
		if not gesehen.has(w):
			gesehen.append(w)
	gesehen.sort()
	return gesehen


func wertigkeit_bbcode(kurz: bool = false) -> String:
	var zeilen: Array[String] = ["[b]" + formel(kurz) + "[/b]"]
	for z in [farb_zeile(kurz), groessen_zeile(kurz)]:
		if not z.is_empty():
			zeilen.append(z)
	return "\n".join(zeilen)


# ---------------------------------------------------------------- Legende unten links

## Kleiner Teig-Zettel auf dem Boden links neben dem Topf.
func baue_legende() -> void:
	var panel := PanelContainer.new()
	legende_panel = panel
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stil: StyleBox = get_theme_stylebox("normal", "HinweisLabel").duplicate()
	stil.content_margin_left = 8
	stil.content_margin_right = 8
	stil.content_margin_top = 6
	stil.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", stil)
	add_child(panel)
	legende = RichTextLabel.new()
	legende.bbcode_enabled = true
	legende.fit_content = true
	legende.scroll_active = false
	legende.autowrap_mode = TextServer.AUTOWRAP_OFF
	legende.mouse_filter = Control.MOUSE_FILTER_IGNORE
	legende.add_theme_font_size_override("normal_font_size", 12)
	legende.add_theme_font_size_override("bold_font_size", 12)
	legende.add_theme_color_override("default_color", BRAUN)
	legende.text = wertigkeit_bbcode(true)
	panel.add_child(legende)
	await get_tree().process_frame
	platziere_legende()


## Unten links, die Unterkante bleibt fest, egal wie viele Zeilen die Legende hat.
func platziere_legende() -> void:
	legende_panel.reset_size()
	legende_panel.position = Vector2(4, size.y - legende_panel.size.y - 6)


## Freier Modus: nur zeigen, wenn Größe oder Farbe mitzählen.
func aktualisiere_legende() -> void:
	if legende_panel == null:
		return
	legende_panel.visible = heap_sort.use_sizes or heap_sort.use_colors
	if not legende_panel.visible:
		return
	legende.text = wertigkeit_bbcode(true)
	await get_tree().process_frame
	platziere_legende()


# ---------------------------------------------------------------- Start-Zettel

func baue_zettel() -> void:
	# Eigene Ebene, damit nichts (z. B. der Hinweiskasten) darüber liegt
	var ebene := CanvasLayer.new()
	ebene.layer = 5
	add_child(ebene)
	zettel = Control.new()
	zettel.set_anchors_preset(Control.PRESET_FULL_RECT)
	zettel.mouse_filter = Control.MOUSE_FILTER_STOP # Spiel dahinter nicht anklickbar
	zettel.theme = find_parent_theme()
	ebene.add_child(zettel)
	zettel.tree_exited.connect(ebene.queue_free)

	var dunkel := ColorRect.new()
	dunkel.color = Color(0, 0, 0, 0.45)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	zettel.add_child(dunkel)

	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	zettel.add_child(mitte)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(430, 0)
	panel.add_theme_stylebox_override("panel", get_theme_stylebox("normal", "HinweisLabel"))
	mitte.add_child(panel)

	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override("separation", 10)
	panel.add_child(spalte)

	var titel := Label.new()
	titel.text = "Level %d – %s" % [heap_sort.level_number, heap_sort.level_name]
	titel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titel.add_theme_font_size_override("font_size", 24)
	titel.add_theme_color_override("font_color", BRAUN)
	titel.add_theme_constant_override("outline_size", 0)
	spalte.add_child(titel)

	var text := RichTextLabel.new()
	text.bbcode_enabled = true
	text.fit_content = true
	text.scroll_active = false
	text.custom_minimum_size = Vector2(400, 0)
	text.add_theme_font_size_override("normal_font_size", 17)
	text.add_theme_font_size_override("bold_font_size", 17)
	text.add_theme_color_override("default_color", BRAUN)
	text.text = BESCHREIBUNGEN.get(heap_sort.level_number, "") + "\n\n" + wertigkeit_bbcode()
	spalte.add_child(text)

	var grenzen := Label.new()
	var zuege := "unbegrenzt" if heap_sort.move_limit < 0 else str(heap_sort.move_limit)
	var fehler := "unbegrenzt" if heap_sort.error_limit < 0 else str(heap_sort.error_limit)
	grenzen.text = "Züge: %s   ·   Fehler erlaubt: %s" % [zuege, fehler]
	grenzen.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	grenzen.add_theme_font_size_override("font_size", 15)
	grenzen.add_theme_color_override("font_color", BRAUN)
	grenzen.add_theme_constant_override("outline_size", 0)
	spalte.add_child(grenzen)

	var los := Button.new()
	los.text = "Los geht's!"
	los.custom_minimum_size = Vector2(180, 44)
	los.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	los.add_theme_font_size_override("font_size", 18)
	los.pressed.connect(zettel.queue_free)
	spalte.add_child(los)


## Theme der Spieloberfläche weitergeben (eine CanvasLayer erbt es nicht).
func find_parent_theme() -> Theme:
	var knoten: Node = self
	while knoten != null:
		if knoten is Control and (knoten as Control).theme != null:
			return (knoten as Control).theme
		knoten = knoten.get_parent()
	return null
