class_name GPUMesh extends GPUItem

var vertex_count: int
var index_count: int

var vertex_format: int

var vertex_array: RID
var index_array: RID

var gpu_vertex_buffer := GPUBuffer.new()
var gpu_index_buffer := GPUBuffer.new()

func create(rd: RenderingDevice, source: MeshSource) -> void:
	_rd = rd
	free_rid()
	_create_vertex_buffer(source)
	_create_index_buffer(source)
	_create_arrays()

func is_valid() -> bool:
	var arrays_check := vertex_array.is_valid() && index_array.is_valid()
	var buffers_check := gpu_vertex_buffer.is_valid() && gpu_index_buffer.is_valid()
	return arrays_check and buffers_check

func free_rid() -> void:
	if index_array.is_valid():
		_rd.free_rid(index_array)
		index_array = RID()
		
	if vertex_array.is_valid():
		_rd.free_rid(vertex_array)
		vertex_array = RID()
		
	gpu_index_buffer.free_rid()
	gpu_vertex_buffer.free_rid()

func _create_vertex_buffer(source: MeshSource) -> void:
	vertex_count = source.get_vertex_count()
	var data := PackedFloat32Array()
	
	for vertex_index: int in vertex_count:
		var position: Vector2 = source.positions[vertex_index]
		var uv: Vector2 = source.uvs[vertex_index]
		data.append_array(PackedFloat32Array([position.x, position.y, uv.x, uv.y]))
		
	gpu_vertex_buffer.create(_rd, GPUBuffer.Type.VERTEX, data.to_byte_array())

func _create_index_buffer(source: MeshSource) -> void:
	index_count = source.get_index_count()
	var data: PackedByteArray = source.indices.to_byte_array()
	gpu_index_buffer.create(_rd, GPUBuffer.Type.INDEX, data)

func _create_arrays() -> void:
	var position_attribute := RDVertexAttribute.new()
	position_attribute.location = 0
	position_attribute.binding = 0
	position_attribute.offset = 0
	position_attribute.stride = 16
	position_attribute.format = RenderingDevice.DATA_FORMAT_R32G32_SFLOAT
	
	var uv_attribute := RDVertexAttribute.new()
	uv_attribute.location = 1
	uv_attribute.binding = 0
	uv_attribute.offset = 8
	uv_attribute.stride = 16
	uv_attribute.format = RenderingDevice.DATA_FORMAT_R32G32_SFLOAT
	
	vertex_format = _rd.vertex_format_create([position_attribute, uv_attribute])
	
	vertex_array = _rd.vertex_array_create(vertex_count, vertex_format, [gpu_vertex_buffer.rid], [0])
	index_array = _rd.index_array_create(gpu_index_buffer.rid, 0, index_count)
