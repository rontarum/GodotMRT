class_name SpriteTexture extends RefCounted

const TEXTURE := preload("res://biter.png")

var buffer: RenderBuffer

func _init() -> void:
	buffer = RenderBuffer.new()
	buffer.name = "BiterTexture"
	buffer.format = RenderBuffer.Format.R8G8B8A8_UNORM
	buffer.usage_bits = RenderingDevice.TextureUsageBits.TEXTURE_USAGE_SAMPLING_BIT
	
	var img: Image = TEXTURE.get_image()
	
	if img.is_compressed():
		img.decompress()
		push_warning("COMPRESSED TEXTURE! %s" % TEXTURE)
	if img.get_format() != Image.Format.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
		push_warning("WRONG FORMAT TEXTURE! %s" % TEXTURE)
		
	buffer.create(img.get_size(), [img.get_data()])
