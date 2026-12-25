class_name GPUTexture extends GPUItem

func create(rd: RenderingDevice, size: Vector2i, format: RenderingDevice.DataFormat, usage_bits: int, data: Array[PackedByteArray] = [], texture_name := "") -> void:
	_rd = rd
	free_rid()
	
	var f := RDTextureFormat.new()
	var v := RDTextureView.new()
	f.format = format
	f.usage_bits = usage_bits
	f.width = size.x
	f.height = size.y
	
	if not texture_name.is_empty():
		_rd.set_resource_name(rid, "")
	
	rid = _rd.texture_create(f, v, data)
	
	assert(is_valid())

func is_valid() -> bool:
	return rid.is_valid() and _rd.texture_is_valid(rid)
