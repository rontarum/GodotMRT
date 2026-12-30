@tool
class_name SpriteSheet extends AtlasTexture

const _HIDDEN_PROPERTIES: Array[String] = [
	"margin", "filter_clip"
]

@export var current_frame: Vector2:
	set(val):
		current_frame = val
		emit_changed()
@export var next_frame: Vector2:
	set(val):
		next_frame = val
		emit_changed()
@export_range(0.0, 1.0, 1.0) var progress: float:
	set(val):
		progress = val
		emit_changed()

func _validate_property(property: Dictionary) -> void:
	if property.name in _HIDDEN_PROPERTIES:
		property.usage = PROPERTY_USAGE_READ_ONLY

func get_atlas_units() -> Vector2:
	return region.size / atlas.get_size()

func get_atlas_rect() -> Rect2:
	return Rect2(Vector2.ZERO, atlas.get_size())

func get_preview_rect() -> Rect2:
	var edge: bool = progress > 0.5
	var pos: Vector2 = lerp(current_frame, next_frame, edge)
	return Rect2(pos, region.size)
