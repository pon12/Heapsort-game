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

var items: Array[HeapItem] = []
var sorted_count: int = 0
var attributes: int = HeapItem.Attribute.NUMBER


func show_items(new_items: Array[HeapItem], new_sorted_count: int, new_attributes: int) -> void:
	items.assign(new_items)
	sorted_count = new_sorted_count
	attributes = new_attributes
	queue_redraw()


func _draw() -> void:
	var count := items.size()
	var heap_size := count - sorted_count
	var total_width := cell_size.x * count
	var font := ThemeDB.fallback_font
	var palette := color_palette if color_palette.size() >= HeapSort.MAX_RANK else HeapItem.default_palette()
	var uses_color := HeapItem.has_attribute(attributes, HeapItem.Attribute.COLOR)
	var uses_size := HeapItem.has_attribute(attributes, HeapItem.Attribute.SIZE)
	for index in count:
		var item := items[index]
		var is_sorted_cell := index >= heap_size
		var rect := Rect2(Vector2(index * cell_size.x - total_width / 2.0, 0.0), cell_size)
		var center := rect.get_center()
		var fill := sorted_color if is_sorted_cell else heap_color
		if uses_color:
			fill = palette[item.color_rank - 1]
			if is_sorted_cell:
				fill = fill.darkened(0.5)
		var texture := sorted_texture if is_sorted_cell else cell_texture
		if texture == null:
			texture = cell_texture
		if texture != null:
			var image_size := cell_size * texture_scale
			var tint := fill if uses_color else Color.WHITE
			draw_texture_rect(texture, Rect2(center - image_size / 2.0 + texture_offset, image_size), false, tint)
		else:
			draw_rect(rect, fill)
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
