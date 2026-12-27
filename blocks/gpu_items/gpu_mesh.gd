class_name GPUMesh extends GPUItem

var gpu_vertex_buffer: GPUBuffer
var gpu_index_buffer: GPUBuffer
var index_count: int

var vertex_array: RID
var index_array: RID 

func create(rd: RenderingDevice, source: MeshSource) -> void:
	_rd = rd
	#var vertex_bytes: PackedByteArray
	#
	#var vertex_format: int = _rd.vertex_format_create(
	#	
	#)
	#vertex_array = _rd.vertex_array_create(
	#	source.get_vertex_count(),
	#	)

func is_valid() -> bool:
	return gpu_vertex_buffer.is_valid() and gpu_index_buffer.is_valid()

func free_rid() -> void:
	gpu_index_buffer.free_rid()
	gpu_vertex_buffer.free_rid()
