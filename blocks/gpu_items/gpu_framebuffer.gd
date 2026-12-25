class_name GPUFramebuffer extends GPUItem

func create(rd: RenderingDevice, textures: Array[RID]) -> void:
	_rd = rd
	free_rid()
	
	rid = _rd.framebuffer_create(textures)
	
	assert(is_valid())

func get_format() -> int:
	return _rd.framebuffer_get_format(rid)

func is_valid() -> bool:
	return rid.is_valid() and _rd.framebuffer_is_valid(rid)
