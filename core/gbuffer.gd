class_name GBuffer extends RefCounted

enum Type {COLOR, NORMAL, EMISSION, OBJECT_ID, HEIGHT, DEPTH}

var setup: GBufferSetup
var size: Vector2i

var texture_list: Dictionary[Type, GPUTexture] = {}
var gpu_framebuffer := GPUFramebuffer.new()

var _rd: RenderingDevice

func create(rd: RenderingDevice, _setup: GBufferSetup, _size: Vector2i) -> void:
	_rd = rd
	setup = _setup
	assert(!setup.list.is_empty(), "GBuffer.list is empty! Assign RenderTargets in the inspector.")
	size = _size
	
	free_rid()
	
	var textures: Array[RID] = []
	
	for type: Type in Type.values():
		var target: RenderTarget = setup.list.get(type)
		if not target:
			continue
			
		texture_list.set(type, GPUTexture.new())
		
		var gtex: GPUTexture = texture_list[type]
		gtex.create(_rd, size, target.format, target.usage_bits)
		textures.append(gtex.rid)
		
	gpu_framebuffer.create(_rd, textures)

func get_render_target(type: Type) -> RenderTarget:
	return setup.list.get(type)

func get_texture(type: Type) -> RID:
	return texture_list[type].rid

func get_framebuffer_format() -> int:
	return gpu_framebuffer.get_format()

func get_attachments() -> Array[RDPipelineColorBlendStateAttachment]:
	var attachments: Array[RDPipelineColorBlendStateAttachment] = []
	
	for type: Type in Type.values():
		var target: RenderTarget = setup.list.get(type)
		if not target or not target.attachment:
			continue
			
		var attachment := target.attachment.create()
		attachments.append(attachment)
		
	return attachments

func get_clear_colors() -> PackedColorArray:
	var colors := PackedColorArray()
	for type: Type in Type.values():
		var target: RenderTarget = setup.list.get(type)
		if not target or not target.attachment:
			continue
			
		colors.append(target.get_clear_color())
	return colors

func free_rid() -> void:
	gpu_framebuffer.free_rid()
	
	for gtex: GPUTexture in texture_list.values():
		gtex.free_rid()
		
	texture_list.clear()
