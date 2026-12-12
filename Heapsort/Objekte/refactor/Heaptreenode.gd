class_name HeapTreeNode
extends Node2D

signal drag_started(index: int)
signal drag_finished(index: int, drop_point: Vector2)

@export var base_radius: float = 26.0
@export var min_radius: float = 16.0
@export var max_radius: float = 32.0
@export var font_size: int = 20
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

var index: int = 0
var item: HeapItem
var attributes: int = HeapItem.Attribute.NUMBER
var show_total: bool = false
var color_palette: Array[Color] = []
var sorted: bool = false
var highlighted: bool = false
var draggable: bool = true
var dragging: bool = false
var home_position := Vector2.ZERO
var drag_offset := Vector2.ZERO
var pop_tween: Tween
var flash_tween: Tween
var ball_sprite: Sprite2D


func _ready() -> void:
	ball_sprite = Sprite2D.new()
	ball_sprite.show_behind_parent = true
	ball_sprite.visible = false
	add_child(ball_sprite)


func set_home(point: Vector2) -> void:
	home_position = point
	position = point


func set_item(new_item: HeapItem, new_attributes: int, new_sorted: bool, new_highlighted: bool, new_draggable: bool) -> void:
	var changed := new_item != item
	item = new_item
	attributes = new_attributes
	sorted = new_sorted
	highlighted = new_highlighted
	draggable = new_draggable
	if changed:
		play_pop()
	update_ball()
	queue_redraw()


func uses_color() -> bool:
	return HeapItem.has_attribute(attributes, HeapItem.Attribute.COLOR)


func get_current_radius() -> float:
	if item != null and HeapItem.has_attribute(attributes, HeapItem.Attribute.SIZE):
		return lerpf(min_radius, max_radius, (item.size_rank - 1) / 14.0)
	return base_radius


func get_item_color() -> Color:
	if item != null and uses_color() and color_palette.size() >= item.color_rank:
		return color_palette[item.color_rank - 1]
	return normal_color


func get_fill() -> Color:
	var fill := get_item_color()
	if sorted:
		return fill.darkened(0.5) if uses_color() else sorted_color
	if highlighted and not uses_color():
		return highlight_color
	return fill


func get_ball_texture() -> Texture2D:
	var texture := normal_texture
	if sorted:
		texture = sorted_texture
	elif highlighted:
		texture = highlight_texture
	return texture if texture != null else normal_texture


func update_ball() -> void:
	if ball_sprite == null:
		return
	var texture := get_ball_texture()
	ball_sprite.visible = texture != null and item != null
	if not ball_sprite.visible:
		return
	var radius := get_current_radius()
	var image_size := Vector2(radius, radius) * 2.0 * texture_scale
	ball_sprite.texture = texture
	ball_sprite.position = texture_offset
	ball_sprite.scale = image_size / texture.get_size()
	ball_sprite.material = recolor_material
	ball_sprite.modulate = get_fill() if uses_color() or recolor_material != null else Color.WHITE


func is_inside(global_point: Vector2) -> bool:
	return to_local(global_point).length() <= get_current_radius()


func flash(color: Color) -> void:
	if flash_tween:
		flash_tween.kill()
	modulate = color
	flash_tween = create_tween()
	flash_tween.tween_property(self, "modulate", Color.WHITE, 0.6)


func play_pop() -> void:
	if pop_tween:
		pop_tween.kill()
	scale = Vector2(1.25, 1.25)
	pop_tween = create_tween()
	pop_tween.tween_property(self, "scale", Vector2.ONE, 0.2)


func _input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed:
			if not dragging and draggable and visible and is_inside(get_global_mouse_position()):
				dragging = true
				drag_offset = global_position - get_global_mouse_position()
				z_index = 10
				drag_started.emit(index)
				get_viewport().set_input_as_handled()
		elif dragging:
			dragging = false
			z_index = 0
			position = home_position
			drag_finished.emit(index, get_global_mouse_position())
		return
	if dragging and event is InputEventMouseMotion:
		global_position = get_global_mouse_position() + drag_offset


func _draw() -> void:
	if item == null:
		return
	var radius := get_current_radius()
	if get_ball_texture() == null:
		draw_circle(Vector2.ZERO, radius, get_fill())
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, outline_color, 3.0, true)
	if highlighted and uses_color():
		draw_arc(Vector2.ZERO, radius + 3.0, 0.0, TAU, 32, highlight_color, 4.0, true)
	var text := item.display_text(attributes, show_total)
	if text.is_empty():
		return
	var font := ThemeDB.fallback_font
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var baseline := (font.get_ascent(font_size) - font.get_descent(font_size)) / 2.0
	draw_string(font, Vector2(-text_size.x / 2.0, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)
