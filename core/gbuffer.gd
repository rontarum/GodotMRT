@tool
class_name GBuffer extends Resource

enum Type {COLOR, NORMAL, EMISSION, OBJECT_ID, DEPTH}


@export var list: Dictionary[Type, RenderBuffer] = {}

var texture_list: Dictionary[Type, GPUTexture] = {}

var size: Vector2i

var gpu_framebuffer := GPUFramebuffer.new()

var _rd := RenderingServer.get_rendering_device()

func create(_size: Vector2i) -> void:
	free_rid()
	
	assert(!list.is_empty(), "GBuffer.list is empty! Assign RenderBuffers in the inspector.")
	size = _size
	
	var textures: Array[RID] = []
	for key: Type in list.keys():
		texture_list.set(key, GPUTexture.new())
		
		var target: RenderBuffer = list[key]
		var gtex: GPUTexture = texture_list[key]
		gtex.create(_rd, target.format, target.usage_bits)
		textures.append(gtex.rid)
			
	# buffers order = glsl layout order. depth go last
	gpu_framebuffer.create(_rd, textures)

func get_render_target(type: Type) -> RenderBuffer:
	return list.get(type)

func get_texture(type: Type) -> RID:
	var target: RenderBuffer = get_render_target(type)
	return target.rid

func get_framebuffer_format() -> int:
	return gpu_framebuffer.get_format()

func get_attachments() -> Array[RDPipelineColorBlendStateAttachment]:
	var attachments: Array[RDPipelineColorBlendStateAttachment] = []
	
	for target: RenderBuffer in list.values():
		if not target.attachment:
			continue
			
		var attachment := target.attachment.create()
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
	gpu_framebuffer.free_rid()
	
	for buffer: RenderBuffer in list.values():
		buffer.free_rid()
