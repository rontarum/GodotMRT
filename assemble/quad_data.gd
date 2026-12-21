class_name QuadData extends RefCounted

var object_id: int

var rect: Rect2
var depth: float

var color: Color
var emission: Color

var time: float = randf()
static func get_random_color() -> Color:
	return Color.from_hsv(randf(), randf_range(0.5, 1.0), randf_range(0.6, 1.0))

func _init(_id: int, _rect: Rect2, _depth: float, _color := get_random_color(), _emission := Color.WHITE) -> void:
	object_id = _id
	rect = _rect
	depth = _depth
	color = _color
	emission = _emission

func update(delta: float) -> void:
	time += delta
	depth = (sin(time) + 1.0) * 0.5

func to_push_constant(camera_position: Vector2, resolution: Vector2) -> PackedByteArray:
	var data := PackedFloat32Array([
		rect.position.x, rect.position.y, rect.size.x, rect.size.y,
		camera_position.x, camera_position.y, resolution.x, resolution.y,
		0.0, 0.0, depth, float(object_id),
		color.r, color.g, color.b, color.a,
		emission.r, emission.g, emission.b, 0.0,
		0.0, 0.0, 1.0, 1.0
	])
	return data.to_byte_array()
