class_name GBuffer extends RefCounted

enum Type {COLOR, NORMAL, EMISSION, OBJECT_ID, DEPTH}

const ATTACHMENT_COUNT: int = 4 # depth is free

var framebuffer: RID

#var data: Dictionary[Type, BufferData]
var list: Dictionary[Type, RenderBuffer] = {}

var size: Vector2i

var _rd := RenderingServer.get_rendering_device()

func _init() -> void:
	var color_fmt := RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM
	var color_usg := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT
	list[Type.COLOR] = RenderBuffer.new("Color", color_fmt, color_usg)
	
	var normal_fmt := RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM
	var normal_usg := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT
	list[Type.NORMAL] = RenderBuffer.new("Normal", normal_fmt, normal_usg)
	
	var emission_fmt := RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT
	var emission_usg := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT
	list[Type.EMISSION] = RenderBuffer.new("Emission", emission_fmt, emission_usg)
	
	var object_id_fmt := RenderingDevice.DATA_FORMAT_R32_UINT
	var object_id_usg := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT
	list[Type.OBJECT_ID] = RenderBuffer.new("ObjectID", object_id_fmt, object_id_usg)
	
	var depth_fmt := RenderingDevice.DATA_FORMAT_D32_SFLOAT
	var depth_usg := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT
	list[Type.DEPTH] = RenderBuffer.new("Depth", depth_fmt, depth_usg)

func create(_size: Vector2i) -> void:
	free_rid()
	size = _size
	
	# buffers order = glsl layout order. depth go last
	var textures: Array[RID] = []
	for type: GBuffer.Type in GBuffer.Type.values():
		list[type].create(size)
		textures.append(list[type].rid)
	framebuffer = _rd.framebuffer_create(textures)

func free_rid() -> void:
	if is_valid():
		_rd.free_rid(framebuffer)
		framebuffer = RID()
		
	for type: GBuffer.Type in GBuffer.Type.values():
		list[type].free_rid()

func is_valid() -> bool:
	return _rd.framebuffer_is_valid(framebuffer)

func get_buffer(type: Type) -> RenderBuffer:
	return list.get(type)

func get_texture(type: Type) -> RID:
	var buffer: RenderBuffer = get_buffer(type)
	assert(buffer)
	return buffer.rid

func get_framebuffer_format() -> int:
	return _rd.framebuffer_get_format(framebuffer)

func get_clear_colors() -> PackedColorArray:
	return PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.0), Color(0.5, 0.5, 1.0, 1.0), 
		Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 
		])
