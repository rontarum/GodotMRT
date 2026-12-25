class_name GPUUniforms extends GPUItem

static func texture_to_uniform(binding: int, sampler: RID, texture: RID) -> RDUniform:
	var uf := RDUniform.new()
	uf.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
	uf.binding = binding
	uf.add_id(sampler)
	uf.add_id(texture)
	return uf
 
static func buffer_to_uniform(type: GPUBuffer.Type, binding: int, buffer: RID) -> RDUniform:
	var uf := RDUniform.new()
	uf.uniform_type = GPUBuffer.UNIFORM_TYPES[type]
	uf.binding = binding
	uf.add_id(buffer)
	return uf

func create(rd: RenderingDevice, uniforms: Array[RDUniform], shader: RID, shader_set: int) -> void:
	_rd = rd
	free_rid()
	
	rid = _rd.uniform_set_create(uniforms, shader, shader_set)

func free_rid() -> void:
	if _rd.uniform_set_is_valid(rid):
		_free_rid()
