class_name GBuffer extends RefCounted

const ATTACHMENT_COUNT: int = 4 # depth is free

var framebuffer: RID

#var list: Dictionary[StringName, BufferData]

var color: RenderBuffer
var normal: RenderBuffer
var emission: RenderBuffer
var object_id: RenderBuffer
var depth: RenderBuffer

var size: Vector2i

var _rd := RenderingServer.get_rendering_device()

func _init() -> void:
	var color_fmt := RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM
	var color_usg := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT
	color = RenderBuffer.new("Color", color_fmt, color_usg)
	
	var normal_fmt := RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM
	var normal_usg := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT
	normal = RenderBuffer.new("Normal", normal_fmt, normal_usg)
	
	var emission_fmt := RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT
	var emission_usg := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT
	emission = RenderBuffer.new("Emission", emission_fmt, emission_usg)
	
	var object_id_fmt := RenderingDevice.DATA_FORMAT_R32_UINT
	var object_id_usg := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT
	object_id = RenderBuffer.new("ObjectID", object_id_fmt, object_id_usg)
	
	var depth_fmt := RenderingDevice.DATA_FORMAT_D32_SFLOAT
	var depth_usg := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT
	depth = RenderBuffer.new("Depth", depth_fmt, depth_usg)

func create(_size: Vector2i) -> void:
	free_rid()
	size = _size
	
	color.create(_size)
	normal.create(_size)
	emission.create(_size)
	object_id.create(_size)
	depth.create(_size)
	
	# buffers order = glsl layout order. depth go last
	framebuffer = _rd.framebuffer_create([color.rid, normal.rid, emission.rid, object_id.rid, depth.rid])

func free_rid() -> void:
	if is_valid():
		_rd.free_rid(framebuffer)
		framebuffer = RID()
	
	depth.free_rid()
	object_id.free_rid()
	emission.free_rid()
	normal.free_rid()
	color.free_rid()

func is_valid() -> bool:
	return _rd.framebuffer_is_valid(framebuffer)

#HACK ВРЕМЕННО, с разрастанием буфферов, появится нормальный словарь, вместо полей
func get_texture(name: StringName) -> RID:
	var buffer: RenderBuffer = get(name)
	assert(buffer)
	return buffer.rid

func get_framebuffer_format() -> int:
	return _rd.framebuffer_get_format(framebuffer)

func get_clear_colors() -> PackedColorArray:
	return PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.0), Color(0.5, 0.5, 1.0, 1.0), 
		Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 
		])
