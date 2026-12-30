class_name GeometryPass extends RenderPass

var gpu_meshes: Array[GPUMesh] = []
var sprite_buffer := GPUBuffer.new()

var mesh_sources: Array[MeshSource] = []

var sprite_data: PackedByteArray
var slot_meshes: PackedInt32Array
var camera_position: Vector2i
var instance_capacity: int
var instance_stride: int

var _texture_pool: TexturePool

func configure(capacity: int, sources: Array[MeshSource], texture_pool: TexturePool) -> void:
	instance_capacity = capacity
	mesh_sources = sources
	_texture_pool = texture_pool
	instance_stride = SpriteData.new().get_stride()

func update(_sprite_data: PackedByteArray, _slot_meshes: PackedInt32Array, _camera_position: Vector2i) -> void:
	sprite_data = _sprite_data
	slot_meshes = _slot_meshes
	camera_position = _camera_position

func _create() -> void:
	gpu_framebuffer = gbuffer.gpu_framebuffer
	var empty_data := PackedByteArray()
	empty_data.resize(instance_capacity * instance_stride)
	sprite_buffer.create(_rd, GPUBuffer.Type.STORAGE, empty_data)
	
	create_shader()
	create_sampler()
	
	for source: MeshSource in mesh_sources:
		var gpu_mesh := GPUMesh.new()
		gpu_mesh.create(_rd, source)
		gpu_meshes.append(gpu_mesh)
	
	_build_uniforms()
	
	var vertex_format: int = RenderingDevice.INVALID_FORMAT_ID
	if not gpu_meshes.is_empty():
		vertex_format = gpu_meshes[0].vertex_format
	create_pipeline(gbuffer.get_framebuffer_format(), vertex_format, gbuffer.get_attachments())

func _build_uniforms() -> void:
	var sprites_uf: RDUniform = GPUUniforms.buffer_to_uniform(
		GPUBuffer.Type.STORAGE, 0, sprite_buffer.rid
	)
	
	var pool_uf: RDUniform = GPUUniforms.texture_to_uniform(
		1, _texture_pool.gpu_sampler.rid, _texture_pool.gpu_texture.rid
	)
	
	create_uniform_set([sprites_uf, pool_uf])

func _late_free_rid() -> void:
	sprite_buffer.free_rid()
	for gpu_mesh: GPUMesh in gpu_meshes:
		gpu_mesh.free_rid()
	gpu_meshes.clear()

func _pre_draw() -> void:
	var capacity_bytes: int = instance_capacity * instance_stride
	assert(sprite_data.size() <= capacity_bytes, "Достигнут лимит инстансов: рост GPU-буфера пока не реализован")
	
	var byte_count: int = mini(sprite_data.size(), capacity_bytes)
	if byte_count == 0:
		return
		
	_rd.buffer_update(sprite_buffer.rid, 0, byte_count, sprite_data)

func _draw(draw_list: int) -> void:
	var sprite_count: int = mini(sprite_data.size(), instance_capacity * instance_stride) / instance_stride
	sprite_count = mini(sprite_count, slot_meshes.size())
	if sprite_count == 0:
		return
		
	var run_mesh: int = -1
	var run_start: int = 0
	
	for slot: int in sprite_count:
		var mesh_index: int = slot_meshes[slot]
		if mesh_index >= gpu_meshes.size():
			mesh_index = -1
			
		if mesh_index == run_mesh:
			continue
			
		if run_mesh >= 0:
			_draw_run(draw_list, run_mesh, run_start, slot - run_start)
		run_mesh = mesh_index
		run_start = slot
		
	if run_mesh >= 0:
		_draw_run(draw_list, run_mesh, run_start, sprite_count - run_start)

func _draw_run(draw_list: int, mesh_index: int, first_slot: int, count: int) -> void:
	var gpu_mesh: GPUMesh = gpu_meshes[mesh_index]
	_rd.draw_list_bind_vertex_array(draw_list, gpu_mesh.vertex_array)
	_rd.draw_list_bind_index_array(draw_list, gpu_mesh.index_array)
	
	var pos := Vector2(camera_position)
	var res := Vector2(gbuffer.size)
	
	var data := PackedFloat32Array([
		pos.x, pos.y, res.x, res.y,
	]).to_byte_array()
	data.append_array(PackedInt32Array([first_slot]).to_byte_array())
	
	_rd.draw_list_set_push_constant(draw_list, data, data.size())
	_rd.draw_list_draw(draw_list, true, count, 0)

func _draw_get_clear_colors() -> PackedColorArray:
	return gbuffer.get_clear_colors()
