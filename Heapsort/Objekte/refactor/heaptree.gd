class_name HeapTree
extends Node2D

signal swap_requested(a: int, b: int)

@export var level_height: float = 110.0
@export var leaf_spacing: float = 80.0
@export_range(0.3, 1.5, 0.01) var level_2_width: float = 1.0
@export_range(0.3, 1.5, 0.01) var level_3_width: float = 1.0
@export_range(0.3, 1.5, 0.01) var level_4_width: float = 1.0
@export var node_radius: float = 26.0
@export var min_radius: float = 16.0
@export var max_radius: float = 32.0
@export_category("Kugeln")
@export var font_size: int = 20
@export var show_total: bool = false
@export var color_palette: Array[Color] = []
@export var normal_color := Color(0.2, 0.45, 0.85)
@export var sorted_color := Color(0.4, 0.4, 0.45)
@export var highlight_color := Color(0.95, 0.65, 0.15)
@export var outline_color := Color(1, 1, 1)
@export var text_color := Color(1, 1, 1)
@export var normal_texture: Texture2D
@export var sorted_texture: Texture2D
@export var highlight_texture: Texture2D
@export var texture_scale: float = 1.0
@export var texture_offset := Vector2.ZERO
@export var recolor_material: Material
@export var partner_color := Color(1.0, 0.82, 0.25)
@export_category("Lichterkette")
@export var edge_frames: SpriteFrames
@export var edge_thickness: float = 6.0

var tree_nodes: Array[HeapTreeNode] = []
var edges: Array[HeapEdge] = []
var layout_node_count: int = HeapSort.MAX_NODES
var partner_index: int = -1
var partner_ring: Node2D
var puls: float = 0.0

func _ready() -> void:
	build_edges()
	build_nodes()
	partner_ring = Node2D.new()
	partner_ring.draw.connect(zeichne_partner_ring)
	add_child(partner_ring)


func zeige_partner(index: int) -> void:
	partner_index = index
	partner_ring.queue_redraw()


func _process(delta: float) -> void:
	if partner_index < 0:
		return
	puls += delta
	partner_ring.queue_redraw()


func zeichne_partner_ring() -> void:
	if partner_index < 0 or partner_index >= tree_nodes.size():
		return
	var node := tree_nodes[partner_index]
	if not node.visible:
		return
	var welle := 0.5 + 0.5 * sin(puls * 4.0)
	var farbe := partner_color
	farbe.a = 0.5 + 0.5 * welle
	var radius := node.get_current_radius() + 5.0 + welle * 4.0
	partner_ring.draw_arc(node.position, radius, 0.0, TAU, 48, farbe, 4.0, true)


func slot_position(index: int) -> Vector2:
	var level := int(floor(log(index + 1) / log(2.0)))
	var level_start := (1 << level) - 1
	var slots_in_level := 1 << level

	var last_level := int(floor(
		log(maxi(layout_node_count, 1)) / log(2.0)
	))

	if last_level == 0:
		return Vector2(0, level_height * 1.5)

	var visual_level: float

	match last_level:
		1:
			visual_level = 0.6 + float(level) * 1.6
		2:
			visual_level = 0.3 + float(level) * 1.35
		_:
			visual_level = float(level)

	var widths: Array[float] = [
		0.0,
		4.0 * leaf_spacing * level_2_width,
		6.0 * leaf_spacing * level_3_width,
		7.0 * leaf_spacing * level_4_width
	]

	var lower := floori(visual_level)
	var upper := mini(lower + 1, 3)

	var width := lerpf(
		widths[lower],
		widths[upper],
		visual_level - lower
	)

	var x: float = 0.0

	if slots_in_level > 1:
		x = (
			float(index - level_start)
			/ float(slots_in_level - 1)
			- 0.5
		) * width

	return Vector2(x, visual_level * level_height)


func build_edges() -> void:
	for index in range(1, HeapSort.MAX_NODES):
		var edge := HeapEdge.new()
		edge.custom_frames = edge_frames
		edge.thickness = edge_thickness
		add_child(edge)
		edge.connect_points(slot_position((index - 1) >> 1), slot_position(index))
		edges.append(edge)


func build_nodes() -> void:
	var palette := color_palette if color_palette.size() >= HeapSort.MAX_RANK else HeapItem.default_palette()
	for index in HeapSort.MAX_NODES:
		var node := HeapTreeNode.new()
		node.index = index
		node.base_radius = node_radius
		node.min_radius = min_radius
		node.max_radius = max_radius
		node.font_size = font_size
		node.color_palette = palette
		node.normal_color = normal_color
		node.sorted_color = sorted_color
		node.highlight_color = highlight_color
		node.outline_color = outline_color
		node.text_color = text_color
		node.normal_texture = normal_texture
		node.sorted_texture = sorted_texture
		node.highlight_texture = highlight_texture
		node.texture_scale = texture_scale
		node.texture_offset = texture_offset
		node.recolor_material = recolor_material
		add_child(node)
		node.set_home(slot_position(index))
		node.drag_finished.connect(on_drag_finished)
		node.drag_started.connect(func(_index: int) -> void: SoundManager.play_grab())
		tree_nodes.append(node)


func show_items(items: Array[HeapItem], sorted_count: int, current_index: int, attributes: int) -> void:
	var count := items.size()
	var heap_size := count - sorted_count
	update_layout(count)
	for index in tree_nodes.size():
		var node := tree_nodes[index]
		node.visible = index < count
		if index < count:
			node.show_total = show_total
			node.set_item(items[index], attributes, index >= heap_size, index == current_index, index < heap_size)
	for index in range(1, tree_nodes.size()):
		var edge := edges[index - 1]
		edge.visible = index < count
		if index >= count:
			continue
		var parent_index := (index - 1) >> 1
		if index >= heap_size:
			edge.set_state(HeapEdge.State.SORTED)
		elif items[parent_index].key(attributes) >= items[index].key(attributes):
			edge.set_state(HeapEdge.State.VALID)
		else:
			edge.set_state(HeapEdge.State.INVALID)


func flash(a: int, b: int, color: Color) -> void:
	if a >= 0 and a < tree_nodes.size():
		tree_nodes[a].flash(color)
	if b >= 0 and b < tree_nodes.size():
		tree_nodes[b].flash(color)


func node_at(point: Vector2, ignore: int) -> int:
	for node in tree_nodes:
		if node.index != ignore and node.visible and node.is_inside(point):
			return node.index
	return -1


func on_drag_finished(index: int, drop_point: Vector2) -> void:
	var target := node_at(drop_point, index)
	if target >= 0:
		swap_requested.emit(index, target)

func update_layout(count: int) -> void:
	if count <= 0 or count == layout_node_count:
		return

	layout_node_count = count

	for index in count:
		tree_nodes[index].set_home(slot_position(index))

	for index in range(1, count):
		edges[index - 1].connect_points(
			slot_position((index - 1) >> 1),
			slot_position(index)
		)
