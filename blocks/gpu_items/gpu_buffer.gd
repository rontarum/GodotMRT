class_name GPUBuffer extends GPUItem

enum Type { UNIFORM, STORAGE, VERTEX, INDEX }

const UNIFORM_TYPES: Dictionary[Type, RenderingDevice.UniformType] = {
	Type.UNIFORM: RenderingDevice.UniformType.UNIFORM_TYPE_UNIFORM_BUFFER,
	Type.STORAGE: RenderingDevice.UniformType.UNIFORM_TYPE_STORAGE_BUFFER
}

func create(rd: RenderingDevice, type: Type, data: PackedByteArray, count_indices: int = -1) -> void:
	_rd = rd
	free_rid()
	
	match type:
		Type.UNIFORM:
			rid = _rd.uniform_buffer_create(data.size(), data)
		Type.STORAGE:
			rid = _rd.storage_buffer_create(data.size(), data)
		Type.VERTEX:
			rid = _rd.vertex_buffer_create(data.size(), data)
		Type.INDEX:
			rid = _rd.index_buffer_create(count_indices, RenderingDevice.INDEX_BUFFER_FORMAT_UINT32, data)

func is_valid() -> bool:
	return rid.is_valid()
