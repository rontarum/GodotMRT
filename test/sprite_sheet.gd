@tool
class_name SpriteSheet extends AtlasTexture

const _HIDDEN_PROPERTIES: Array[String] = [
	"atlas", "margin", "filter_clip"
]

@export var current_frame: Vector2
@export var next_frame: Vector2
@export_range(0.0, 1.0, 1.0) var progress: float:
	set(val):
		progress = val

func _validate_property(property: Dictionary) -> void:
	if property.name in _HIDDEN_PROPERTIES:
		property.usage = PROPERTY_USAGE_READ_ONLY

func get_rect() -> Rect2:
	var edge: bool = progress > 0.5
	var pos: Vector2 = lerp(current_frame, next_frame, edge)
	return Rect2(pos, region.size)
