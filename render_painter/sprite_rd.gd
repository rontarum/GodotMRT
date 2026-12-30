@tool
class_name SpriteRD extends NodeRD

@export var texture: SpriteSheet:
	set(val):
		texture = val
		if texture:
			texture.changed.connect(_update)
			
		_update()

@export var mesh_source: MeshSource:
	set(val):
		mesh_source = val
		_update()

func _get_local_anchor() -> Vector2:
	return mesh_source.get_anchor_position() if mesh_source else Vector2.ZERO

func _draw_preview(draw_pos: Vector2) -> void:
	var rect_size := Vector2.ZERO
	if texture:
		rect_size = texture.get_size()
		
		var frame_rect: Rect2 = texture.get_rect()
		var shifted_rect := Rect2(draw_pos, frame_rect.size)
		draw_texture_rect_region(
			texture.atlas, shifted_rect, frame_rect, modulate
		)
		
	draw_rect(Rect2(draw_pos, rect_size), Color.BISQUE, false)
