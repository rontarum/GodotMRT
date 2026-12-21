@abstract
class_name Uniform extends Object

enum Type {
	TEXTURE_SAMPLER, UNIFORM_BUFFER, STORAGE_BUFFER, TEXTURE_BUFFER,
	IMAGE, INPUT_ATTACHMENT
	}

const UNIFORM_TYPES: Dictionary[Type, RenderingDevice.UniformType] = {
	Type.TEXTURE_SAMPLER: RenderingDevice.UniformType.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE,
	Type.UNIFORM_BUFFER: RenderingDevice.UniformType.UNIFORM_TYPE_UNIFORM_BUFFER,
	Type.STORAGE_BUFFER: RenderingDevice.UniformType.UNIFORM_TYPE_STORAGE_BUFFER,
	Type.TEXTURE_BUFFER: RenderingDevice.UniformType.UNIFORM_TYPE_TEXTURE_BUFFER,
	Type.IMAGE: RenderingDevice.UniformType.UNIFORM_TYPE_IMAGE,
	Type.INPUT_ATTACHMENT: RenderingDevice.UniformType.UNIFORM_TYPE_INPUT_ATTACHMENT,
}

static func create(type: Type, binding: int, buffer_or_texture := RID(), sampler := RID()) -> RDUniform:
	var uniform := RDUniform.new()
	uniform.uniform_type = UNIFORM_TYPES[type]
	uniform.binding = binding
	
	if sampler.is_valid():
		uniform.add_id(sampler)
	if buffer_or_texture.is_valid():
		uniform.add_id(buffer_or_texture)
		
	return uniform
