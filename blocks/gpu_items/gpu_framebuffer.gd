class_name GPUFramebuffer extends GPUItem

func create(rd: RenderingDevice, textures: Array[RID]) -> void:
	_rd = rd
	free_rid()
	
	rid = _rd.framebuffer_create(textures)

func get_format() -> int:
	return _rd.framebuffer_get_format(rid)

func free_rid() -> void:
	if _rd.framebuffer_is_valid(rid):
		_free_rid()
