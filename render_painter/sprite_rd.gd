@tool
class_name SpriteRD extends NodeRD

@export var texture: SpriteSheet:
	set(val):
		if texture and texture.changed.is_connected(_update):
			texture.changed.disconnect(_update)
			
		texture = val
		if texture and not texture.changed.is_connected(_update):
			texture.changed.connect(_update)
			
		_update()

@export var mesh_source: MeshSource:
	set(val):
		mesh_source = val
		_update()

func fill_data(data: SpriteData, texture_pool: TexturePool) -> void:
	super.fill_data(data, texture_pool)
	
	if not texture or not texture.atlas or not texture_pool:
		return
		
	var sprite_uv := texture_pool.get_sprite_uv(texture.atlas, texture.get_atlas_rect())
	data.sprite_uv = sprite_uv
	
	var atlas_size := texture.atlas.get_size()
	data.frame_size_uv = sprite_uv.size * texture.get_atlas_units()
	data.current_frame = texture.current_frame / atlas_size
	data.next_frame = texture.next_frame / atlas_size
	data.progress = texture.progress

func get_mesh_source() -> MeshSource:
	return mesh_source

func _get_local_anchor() -> Vector2:
	return mesh_source.get_anchor_position() if mesh_source else Vector2.ZERO

func _draw_preview(draw_pos: Vector2) -> void:
	var rect_size := Vector2.ZERO
	if texture:
		rect_size = texture.get_size()
		
		var frame_rect: Rect2 = texture.get_preview_rect()
		var shifted_rect := Rect2(draw_pos, frame_rect.size)
		draw_texture_rect_region(
			texture.atlas, shifted_rect, frame_rect, modulate
		)
		
	draw_rect(Rect2(draw_pos, rect_size), Color.BISQUE, false)
