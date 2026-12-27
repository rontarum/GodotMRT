class_name GPUUniforms extends GPUItem

# может понадобиться в будущем. Под вопросом
#enum Type {
#	TEXTURE_SAMPLER, UNIFORM_BUFFER, STORAGE_BUFFER, TEXTURE_BUFFER,
#	IMAGE, INPUT_ATTACHMENT
#	}
#
#const UNIFORM_TYPES: Dictionary[Type, RenderingDevice.UniformType] = {
#	Type.TEXTURE_SAMPLER: RenderingDevice.UniformType.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE,
#	Type.UNIFORM_BUFFER: RenderingDevice.UniformType.UNIFORM_TYPE_UNIFORM_BUFFER,
#	Type.STORAGE_BUFFER: RenderingDevice.UniformType.UNIFORM_TYPE_STORAGE_BUFFER,
#	Type.TEXTURE_BUFFER: RenderingDevice.UniformType.UNIFORM_TYPE_TEXTURE_BUFFER,
#	Type.IMAGE: RenderingDevice.UniformType.UNIFORM_TYPE_IMAGE,
#	Type.INPUT_ATTACHMENT: RenderingDevice.UniformType.UNIFORM_TYPE_INPUT_ATTACHMENT,
#}

static func texture_to_uniform(binding: int, sampler: RID, texture: RID) -> RDUniform:
	var uf := RDUniform.new()
	uf.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
	uf.binding = binding
	uf.add_id(sampler)
	uf.add_id(texture)
	return uf
 
static func buffer_to_uniform(type: GPUBuffer.Type, binding: int, buffer: RID) -> RDUniform:
	if not type in [GPUBuffer.Type.UNIFORM, GPUBuffer.Type.STORAGE]:
		push_error("Wrong buffer type for uniform!")
		return null
		
	var uf := RDUniform.new()
	uf.uniform_type = GPUBuffer.UNIFORM_TYPES[type]
	uf.binding = binding
	uf.add_id(buffer)
	return uf

func create(rd: RenderingDevice, uniforms: Array[RDUniform], shader: RID, shader_set: int) -> void:
	_rd = rd
	free_rid()
	
	rid = _rd.uniform_set_create(uniforms, shader, shader_set)
	
	assert(is_valid())

func is_valid() -> bool:
	return rid.is_valid() and _rd.uniform_set_is_valid(rid)
