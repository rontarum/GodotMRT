class_name SpriteTexture extends RefCounted

const TEXTURE := preload("res://biter.png")

var texture: GPUTexture

var rd := RenderingServer.get_rendering_device()

func create() -> void:
	if not texture:
		texture = GPUTexture.new()
		
	free_rid()
	
	var img: Image = TEXTURE.get_image()
	
	if img.is_compressed():
		img.decompress()
		push_warning("COMPRESSED TEXTURE! %s" % TEXTURE)
	if img.get_format() != Image.Format.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
		push_warning("WRONG FORMAT TEXTURE! %s" % TEXTURE)
		
	texture.create(rd, img.get_size(), RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM, RenderingDevice.TextureUsageBits.TEXTURE_USAGE_SAMPLING_BIT, [img.get_data()])

func free_rid() -> void:
	if texture:
		texture.free_rid()
