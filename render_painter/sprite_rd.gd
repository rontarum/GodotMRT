@tool
class_name SpriteRD extends NodeRD

@export var texture: SpriteSheet:
	set(val):
		texture = val
		queue_redraw()

@export var mesh_source: MeshSource:
	set(val):
		mesh_source = val
		_update()

func _get_local_anchor() -> Vector2:
	return mesh_source.get_anchor_position() if mesh_source else Vector2.ZERO

func _draw_preview(draw_pos: Vector2) -> void:
	var rect_size := size
	if texture:
		rect_size = texture.get_size()
		draw_texture(texture, draw_pos, modulate)
	draw_rect(Rect2(draw_pos, rect_size), Color.BISQUE, false)

func _validate_property(property: Dictionary) -> void:
	if property.name == "size":
		property.usage &= ~PROPERTY_USAGE_EDITOR
