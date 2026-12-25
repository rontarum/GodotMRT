class_name GPUTexture extends GPUItem

func create(rd: RenderingDevice, format: RenderingDevice.DataFormat, usage_bits: int, data: Array[PackedByteArray] = []) -> void:
	_rd = rd
	free_rid()
	
	var f := RDTextureFormat.new()
	var v := RDTextureView.new()
	f.format = format
	f.usage_bits = usage_bits
	rid = _rd.texture_create(f, v, data)

func free_rid() -> void:
	if _rd.texture_is_valid(rid):
		_free_rid()
