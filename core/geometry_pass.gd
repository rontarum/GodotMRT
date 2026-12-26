class_name GeometryPass extends RenderPass

const SPRITE_STRIDE_BYTES: int = 48

var sprite_buffer := GPUBuffer.new()

var temp_sprite := SpriteTexture.new()

var sprite_data: PackedByteArray
var camera_position: Vector2i
var instance_capacity: int

func configure(capacity: int) -> void:
	instance_capacity = capacity

func update(_sprite_data: PackedByteArray, _camera_position: Vector2i) -> void:
	sprite_data = _sprite_data
	camera_position = _camera_position

func _create() -> void:
	gpu_framebuffer = gbuffer.gpu_framebuffer
	var empty_data := PackedByteArray()
	empty_data.resize(instance_capacity * SPRITE_STRIDE_BYTES)
	sprite_buffer.create(_rd, GPUBuffer.Type.STORAGE, empty_data)
	
	create_shader()
	create_sampler()
	
	temp_sprite.create()
	
	_build_uniforms()
	
	create_pipeline(gbuffer.get_framebuffer_format(), RenderingDevice.INVALID_FORMAT_ID, gbuffer.get_attachments())

func _build_uniforms() -> void:
	var sprites_uf: RDUniform = GPUUniforms.buffer_to_uniform(
		GPUBuffer.Type.STORAGE, 0, sprite_buffer.rid
	)
	
	var test_uf: RDUniform = GPUUniforms.texture_to_uniform(
		1, gpu_sampler.rid, temp_sprite.texture.rid
	)
	
	create_uniform_set([sprites_uf, test_uf])

func _late_free_rid() -> void:
	if temp_sprite:
		temp_sprite.free_rid()
	sprite_buffer.free_rid()

func _pre_draw() -> void:
	var capacity_bytes: int = instance_capacity * SPRITE_STRIDE_BYTES
	assert(sprite_data.size() <= capacity_bytes, "Достигнут лимит инстансов: рост GPU-буфера пока не реализован")
	var byte_count: int = mini(sprite_data.size(), capacity_bytes)
	if byte_count == 0:
		return
	_rd.buffer_update(sprite_buffer.rid, 0, byte_count, sprite_data)

func _draw(draw_list: int) -> void:
	var pos := Vector2(camera_position)
	var res := Vector2(gbuffer.size)
	
	var data := PackedFloat32Array([
		pos.x, pos.y, res.x, res.y,
		0.0, 0.0, 1.0, 1.0,
	]).to_byte_array()
	
	var sprite_count: int = mini(sprite_data.size(), instance_capacity * SPRITE_STRIDE_BYTES) / SPRITE_STRIDE_BYTES
	if sprite_count == 0:
		return
	
	_rd.draw_list_set_push_constant(draw_list, data, data.size())
	_rd.draw_list_draw(draw_list, false, sprite_count, 4)

func _draw_get_clear_colors() -> PackedColorArray:
	return gbuffer.get_clear_colors()
