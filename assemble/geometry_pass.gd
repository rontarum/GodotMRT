class_name GeometryPass extends RenderPass

var sprite_buffer: RID

var sprite_data: PackedByteArray
var camera_position: Vector2i

func create(_gbuffer: GBuffer, _sprite_data: PackedByteArray, _camera_position := Vector2i.ZERO) -> void:
	gbuffer = _gbuffer
	print(gbuffer)
	sprite_data = _sprite_data
	camera_position = _camera_position
	sprite_buffer = _rd.storage_buffer_create(_sprite_data.size(), _sprite_data)
	
	_create()

func update(_sprite_data: PackedByteArray, _camera_position: Vector2i) -> void:
	sprite_data = _sprite_data
	camera_position = _camera_position

func _create() -> void:
	create_shader()
	create_sampler()
	
	_build_uniforms()
	framebuffer = gbuffer.framebuffer
	create_pipeline(gbuffer.get_framebuffer_format(), gbuffer.get_attachments())

func _update_buffers() -> void:
	_rd.buffer_update(sprite_buffer, 0, sprite_data.size(), sprite_data)

func _draw(draw_list: int) -> void:
	var pos := Vector2(camera_position)
	var res := Vector2(gbuffer.size)
	
	var data := PackedFloat32Array([
		pos.x, pos.y, res.x, res.y,
		0.0, 0.0, 1.0, 1.0,
	]).to_byte_array()
	
	_rd.draw_list_set_push_constant(draw_list, data, data.size())
	_rd.draw_list_draw(draw_list, false, 1, 4)

func _draw_get_clear_colors() -> PackedColorArray:
	return gbuffer.get_clear_colors()

func _draw_quad(draw_list: int, quad: QuadData, camera_pos: Vector2, resolution: Vector2) -> void:
	var data: PackedByteArray = quad.to_push_constant(camera_pos, resolution)
	_rd.draw_list_set_push_constant(draw_list, data, data.size())
	_rd.draw_list_draw(draw_list, false, 1, 4)

func _build_uniforms() -> void:
	var sprites_uf: RDUniform = Uniform.create(
		Uniform.Type.STORAGE_BUFFER, 0, sprite_buffer
	)
	
	var sprite := SpriteTexture.new()
	var test_uf: RDUniform = Uniform.create(
		Uniform.Type.TEXTURE_SAMPLER, 1, sprite.buffer.rid, sampler.rid
	)
	create_uniform_set(&"textures", [sprites_uf, test_uf])
	
