class_name BaumFokus
extends Node

const KNOPF_AN: Texture2D = preload("res://Assets/UI/HUD/fokus_an.png")
const KNOPF_AN_HOVER: Texture2D = preload("res://Assets/UI/HUD/fokus_an_hover.png")
const KNOPF_AN_PRESSED: Texture2D = preload("res://Assets/UI/HUD/fokus_an_pressed.png")
const KNOPF_AUS: Texture2D = preload("res://Assets/UI/HUD/fokus_aus.png")
const KNOPF_AUS_HOVER: Texture2D = preload("res://Assets/UI/HUD/fokus_aus_hover.png")
const KNOPF_AUS_PRESSED: Texture2D = preload("res://Assets/UI/HUD/fokus_aus_pressed.png")

@export var baum: Node2D
@export var heap_tree: HeapTree
@export var knopf: TextureButton
## Unscharfer Hintergrund, wird im Fokus eingeblendet.
@export var unscharf: CanvasItem
@export var hint_label: Control
## Socken-Reihe am Kamin (Array-Anzeige), wandert im Fokus nach oben rechts.
@export var array_anzeige: Node2D
## Wird im Fokus ausgeblendet (z. B. Socken, Mistel-Box, ESC-Hinweis).
@export var ausblenden: Array[CanvasItem] = []

@export_group("Fokus")
## Wie viel größer Baum und Kugeln im Fokus werden.
@export_range(1.0, 2.0, 0.01) var fokus_skalierung: float = 1.18
## Position des Baum-Bildes im Fokus (Mitte des Bildschirms = 0, 0).
@export var fokus_position: Vector2 = Vector2(0, 12)
## Abstand der Kugeln im Fokus (normal steht er am HeapTree als "Leaf Spacing").
@export var fokus_abstand: float = 58.0
## Position des Hinweiskastens im Fokus.
@export var hinweis_position: Vector2 = Vector2(885, 368)
## Höhe der Socken-Reihe im Fokus (gleiche Koordinaten wie im Editor).
@export var array_hoehe: float = -188.0
## Rechter Rand der Socken-Reihe im Fokus. Die Reihe steht rechtsbündig, bündig mit dem Hinweiskasten.
@export var array_rechter_rand: float = 546.0
## Dauer der Animation in Sekunden.
@export var dauer: float = 0.45
## Taste zum Umschalten.
@export var taste: Key = KEY_F

var aktiv: bool = false
var tween: Tween

var normal_baum_position: Vector2
var normal_baum_skalierung: Vector2
var normal_tree_position: Vector2
var normal_tree_skalierung: Vector2
var normal_abstand: float
var normal_hinweis_position: Vector2
var normal_array_position: Vector2


func _ready() -> void:
	normal_baum_position = baum.position
	normal_baum_skalierung = baum.scale
	normal_tree_position = heap_tree.position
	normal_tree_skalierung = heap_tree.scale
	normal_abstand = heap_tree.leaf_spacing
	if array_anzeige != null:
		normal_array_position = array_anzeige.position
	if hint_label != null:
		await get_tree().process_frame
		normal_hinweis_position = hint_label.position
	if unscharf != null:
		unscharf.modulate.a = 0.0
		unscharf.visible = true
	if knopf != null:
		knopf.pressed.connect(umschalten)
	setze_knopf_grafik()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == taste:
		umschalten()
		get_viewport().set_input_as_handled()


func umschalten() -> void:
	setze_fokus(not aktiv)


func setze_fokus(an: bool) -> void:
	if an == aktiv:
		return
	aktiv = an
	setze_knopf_grafik()
	if tween != null:
		tween.kill()
	tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

	var faktor := fokus_skalierung if an else 1.0
	var ziel_baum := fokus_position if an else normal_baum_position
	var versatz := (normal_tree_position - normal_baum_position) * faktor
	tween.tween_property(baum, "position", ziel_baum, dauer)
	tween.tween_property(baum, "scale", normal_baum_skalierung * faktor, dauer)
	tween.tween_property(heap_tree, "position", ziel_baum + versatz, dauer)
	tween.tween_property(heap_tree, "scale", normal_tree_skalierung * faktor, dauer)
	tween.tween_method(setze_abstand, heap_tree.leaf_spacing, fokus_abstand if an else normal_abstand, dauer)

	if unscharf != null:
		tween.tween_property(unscharf, "modulate:a", 1.0 if an else 0.0, dauer)
	if hint_label != null:
		tween.tween_method(setze_hinweis_position, hint_label.position, hinweis_position if an else normal_hinweis_position, dauer)
	if array_anzeige != null:
		tween.tween_property(array_anzeige, "position", array_ziel() if an else normal_array_position, dauer)
	for item in ausblenden:
		if item == null:
			continue
		if not an:
			item.visible = true
		tween.tween_property(item, "modulate:a", 0.0 if an else 1.0, dauer)
	if an:
		tween.tween_callback(verstecke_ausgeblendete).set_delay(dauer)


func array_ziel() -> Vector2:
	var breite := 0.0
	var view := array_anzeige as ArrayView
	if view != null:
		breite = view.cell_size.x * view.items.size() * absf(view.scale.x)
	return Vector2(array_rechter_rand - breite / 2.0, array_hoehe)


func _process(_delta: float) -> void:
	if not aktiv or array_anzeige == null or (tween != null and tween.is_running()):
		return
	var ziel := array_ziel()
	if not array_anzeige.position.is_equal_approx(ziel):
		array_anzeige.position = ziel


func verstecke_ausgeblendete() -> void:
	if not aktiv:
		return
	for item in ausblenden:
		if item != null:
			item.visible = false


func setze_hinweis_position(punkt: Vector2) -> void:
	hint_label.position = punkt.round()
	hint_label.reset_size()


func setze_abstand(wert: float) -> void:
	heap_tree.leaf_spacing = wert
	var anzahl := mini(heap_tree.layout_node_count, heap_tree.tree_nodes.size())
	for index in anzahl:
		var node := heap_tree.tree_nodes[index]
		var ziel := heap_tree.slot_position(index)
		if node.dragging:
			node.home_position = ziel
		else:
			node.set_home(ziel)
	for index in range(1, anzahl):
		heap_tree.edges[index - 1].connect_points(
			heap_tree.slot_position((index - 1) >> 1),
			heap_tree.slot_position(index)
		)


func setze_knopf_grafik() -> void:
	if knopf == null:
		return
	knopf.texture_normal = KNOPF_AUS if aktiv else KNOPF_AN
	knopf.texture_hover = KNOPF_AUS_HOVER if aktiv else KNOPF_AN_HOVER
	knopf.texture_pressed = KNOPF_AUS_PRESSED if aktiv else KNOPF_AN_PRESSED
	knopf.tooltip_text = "Zurück zur normalen Ansicht (F)" if aktiv else "Baum hervorheben (F)"
