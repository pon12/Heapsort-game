class_name HeapEdge
extends AnimatedSprite2D

enum State { VALID, INVALID, SORTED }

const ANIMATIONS: Array[StringName] = [&"valid", &"invalid", &"sorted"]

@export var custom_frames: SpriteFrames
@export var thickness: float = 6.0

var edge_state: State = State.VALID
var length: float = 1.0


func _ready() -> void:
	z_index = -1
	sprite_frames = custom_frames if custom_frames != null else build_default_frames()
	set_state(State.VALID, true)


func connect_points(from: Vector2, to: Vector2) -> void:
	position = (from + to) / 2.0
	rotation = (to - from).angle()
	length = from.distance_to(to)
	applyScale()


func set_state(new_state: State, force: bool = false) -> void:
	if new_state == edge_state and not force:
		return
	edge_state = new_state
	play(ANIMATIONS[new_state])
	applyScale()


func applyScale() -> void:
	if sprite_frames == null:
		return
	var texture := sprite_frames.get_frame_texture(animation, 0)
	if texture == null:
		return
	scale = Vector2(length / texture.get_width(), thickness / texture.get_height())


static func build_default_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	add_colored_frames(frames, &"valid", [Color(0.25, 0.8, 0.35)], 1.0)
	add_colored_frames(frames, &"invalid", [Color(0.9, 0.2, 0.2), Color(0.55, 0.1, 0.1)], 3.0)
	add_colored_frames(frames, &"sorted", [Color(0.45, 0.45, 0.5)], 1.0)
	return frames


static func add_colored_frames(frames: SpriteFrames, animation_name: StringName, colors: Array, speed: float) -> void:
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, speed)
	frames.set_animation_loop(animation_name, true)
	for color in colors:
		frames.add_frame(animation_name, solid_texture(color))


static func solid_texture(color: Color) -> ImageTexture:
	var image := Image.create(16, 4, false, Image.FORMAT_RGBA8)
	image.fill(color)
	return ImageTexture.create_from_image(image)
