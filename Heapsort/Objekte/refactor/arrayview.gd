class_name ArrayView
extends Node2D

@export var cell_size := Vector2(54, 54)
@export var font_size: int = 20
@export var index_font_size: int = 12
@export var show_total: bool = false
@export var color_palette: Array[Color] = []
@export var heap_color := Color(0.2, 0.45, 0.85)
@export var sorted_color := Color(0.4, 0.4, 0.45)
@export var outline_color := Color(1, 1, 1)
@export var text_color := Color(1, 1, 1)
@export var size_dot_color := Color(1, 1, 1, 0.35)
@export var cell_texture: Texture2D
@export var sorted_texture: Texture2D
@export var texture_scale: float = 1.0
@export var texture_offset := Vector2.ZERO
@export var recolor_material: Material

var items: Array[HeapItem] = []
var sorted_count: int = 0
var attributes: int = HeapItem.Attribute.NUMBER
var ball_sprites: Array[Sprite2D] = []


func _ready() -> void:
	for index in HeapSort.MAX_NODES:
		var new_sprite := Sprite2D.new()
		new_sprite.show_behind_parent = true
		new_sprite.visible = false
		add_child(new_sprite)
		ball_sprites.append(new_sprite)


func show_items(new_items: Array[HeapItem], new_sorted_count: int, new_attributes: int) -> void:
	items.assign(new_items)
	sorted_count = new_sorted_count
	attributes = new_attributes
	update_sprites()
	queue_redraw()


func get_palette() -> Array[Color]:
	return color_palette if color_palette.size() >= HeapSort.MAX_RANK else HeapItem.default_palette()


func uses_color() -> bool:
	return HeapItem.has_attribute(attributes, HeapItem.Attribute.COLOR)


func get_cell_fill(item: HeapItem, is_sorted_cell: bool) -> Color:
	var fill := sorted_color if is_sorted_cell else heap_color
	if uses_color():
		fill = get_palette()[item.color_rank - 1]
		if is_sorted_cell:
			fill = fill.darkened(0.5)
	return fill


func get_cell_texture(is_sorted_cell: bool) -> Texture2D:
	var texture := sorted_texture if is_sorted_cell else cell_texture
	return texture if texture != null else cell_texture


func get_cell_rect(index: int) -> Rect2:
	var total_width := cell_size.x * items.size()
	return Rect2(Vector2(index * cell_size.x - total_width / 2.0, 0.0), cell_size)


func update_sprites() -> void:
	var heap_size := items.size() - sorted_count
	for index in ball_sprites.size():
		var sprite := ball_sprites[index]
		if index >= items.size():
			sprite.visible = false
			continue
		var is_sorted_cell := index >= heap_size
		var texture := get_cell_texture(is_sorted_cell)
		sprite.visible = texture != null
		if texture == null:
			continue
		var image_size := cell_size * texture_scale
		sprite.texture = texture
		sprite.position = get_cell_rect(index).get_center() + texture_offset
		sprite.scale = image_size / texture.get_size()
		sprite.material = recolor_material
		var fill := get_cell_fill(items[index], is_sorted_cell)
		sprite.modulate = fill if uses_color() or recolor_material != null else Color.WHITE


func _draw() -> void:
	var count := items.size()
	var heap_size := count - sorted_count
	var font := ThemeDB.fallback_font
	var uses_size := HeapItem.has_attribute(attributes, HeapItem.Attribute.SIZE)
	for index in count:
		var item := items[index]
		var is_sorted_cell := index >= heap_size
		var rect := get_cell_rect(index)
		var center := rect.get_center()
		if get_cell_texture(is_sorted_cell) == null:
			draw_rect(rect, get_cell_fill(item, is_sorted_cell))
		draw_rect(rect, outline_color, false, 2.0)
		if uses_size:
			var dot_radius := lerpf(cell_size.y * 0.12, cell_size.y * 0.45, (item.size_rank - 1) / 14.0)
			draw_circle(center, dot_radius, size_dot_color)
		var text := item.display_text(attributes, show_total)
		if not text.is_empty():
			var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
			var baseline := (font.get_ascent(font_size) - font.get_descent(font_size)) / 2.0
			draw_string(font, Vector2(center.x - text_size.x / 2.0, center.y + baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)
		var index_text := str(index)
		var index_size := font.get_string_size(index_text, HORIZONTAL_ALIGNMENT_LEFT, -1, index_font_size)
		draw_string(font, Vector2(center.x - index_size.x / 2.0, rect.end.y + index_font_size + 4.0), index_text, HORIZONTAL_ALIGNMENT_LEFT, -1, index_font_size, outline_color)
