@tool
class_name GBuffer extends Resource

enum Type {COLOR, NORMAL, EMISSION, OBJECT_ID, DEPTH}

var framebuffer: RID

@export var list: Dictionary[Type, RenderBuffer] = {}

var size: Vector2i

var _rd := RenderingServer.get_rendering_device()

func create(_size: Vector2i) -> void:
	free_rid()
	
	assert(!list.is_empty(), "GBuffer.list is empty! Assign RenderBuffers in the inspector.")
	size = _size
	
	# buffers order = glsl layout order. depth go last
	var textures: Array[RID] = []
	for buffer: RenderBuffer in list.values():
		buffer.create(size)
		textures.append(buffer.rid)
		
	framebuffer = _rd.framebuffer_create(textures)
	assert(_rd.framebuffer_is_valid(framebuffer))

func get_render_buffer(type: Type) -> RenderBuffer:
	return list.get(type)

func get_texture(type: Type) -> RID:
	var buffer: RenderBuffer = get_render_buffer(type)
	return buffer.rid

func get_framebuffer_format() -> int:
	return _rd.framebuffer_get_format(framebuffer)

func get_attachments() -> Array[RDPipelineColorBlendStateAttachment]:
	var attachments: Array[RDPipelineColorBlendStateAttachment] = []
	
	for buffer: RenderBuffer in list.values():
		if not buffer.attachment:
			continue
			
		var attachment := buffer.attachment.create()
		attachments.append(attachment)
		
	return attachments

func get_clear_colors() -> PackedColorArray:
	var colors := PackedColorArray()
	for buffer: RenderBuffer in list.values():
		if not buffer.attachment:
			continue
			
		colors.append(buffer.get_clear_color())
	return colors

func free_rid() -> void:
	if _rd.framebuffer_is_valid(framebuffer):
		_rd.free_rid(framebuffer)
		framebuffer = RID()
		
	for buffer: RenderBuffer in list.values():
		buffer.free_rid()
