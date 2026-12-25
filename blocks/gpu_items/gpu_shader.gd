class_name GPUShader extends GPUItem

func create(rd: RenderingDevice, shader_file: RDShaderFile) -> void:
	_rd = rd
	free_rid()
	
	var spirv := shader_file.get_spirv()
	rid = _rd.shader_create_from_spirv(spirv)

func is_valid() -> bool:
	return rid.is_valid()
