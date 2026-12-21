class_name GeometryPass extends RenderPass

var uniform_set: RID
var uniform_buffer_set: RID

var quads: Array[QuadData]

var camera_position: Vector2i

func update(_quads: Array[QuadData], _camera_position: Vector2i) -> void:
	quads = _quads
	camera_position = _camera_position

func _create() -> void:
	create_shader()
	create_sampler()
	
	_build_uniforms()
	framebuffer = gbuffer.framebuffer
	create_pipeline(gbuffer.get_framebuffer_format(), gbuffer.get_attachments())

func _draw(draw_list: int) -> void:
	var pos := Vector2(camera_position)
	var res := Vector2(gbuffer.size)
	
	for quad: QuadData in quads:
		_draw_quad(draw_list, quad, pos, res)

func _draw_get_clear_colors() -> PackedColorArray:
	return gbuffer.get_clear_colors()

func _draw_quad(draw_list: int, quad: QuadData, camera_pos: Vector2, resolution: Vector2) -> void:
	var data: PackedByteArray = quad.to_push_constant(camera_pos, resolution)
	_rd.draw_list_set_push_constant(draw_list, data, data.size())
	_rd.draw_list_draw(draw_list, false, 1, 4)

func _build_uniforms() -> void:
	var sprite := SpriteTexture.new()
	var test_uf: RDUniform = Uniform.create(
		Uniform.Type.TEXTURE_SAMPLER, 0, sprite.buffer.rid, sampler.rid
	)
	create_uniform_set(&"textures", [test_uf])
