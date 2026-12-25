class_name GPUBuffer extends GPUItem

enum Type { UNIFORM, STORAGE }

const UNIFORM_TYPES: Dictionary[Type, RenderingDevice.UniformType] = {
	Type.UNIFORM: RenderingDevice.UniformType.UNIFORM_TYPE_UNIFORM_BUFFER,
	Type.STORAGE: RenderingDevice.UniformType.UNIFORM_TYPE_STORAGE_BUFFER
}

func create(rd: RenderingDevice, type: Type, data: PackedByteArray) -> void:
	_rd = rd
	free_rid()
	
	match type:
		Type.UNIFORM:
			rid = _rd.uniform_buffer_create(data.size(), data)
		Type.STORAGE:
			rid = _rd.storage_buffer_create(data.size(), data)

func is_valid() -> bool:
	return rid.is_valid()
