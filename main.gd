extends Node2D

const SHADER_FILE: RDShaderFile = preload("uid://bb1kynxbmcy4m")
const TEXTURE_SIZE := Vector2i(128, 128)

@export var rect: Rect2i = Rect2i(0, 0, 128, 128)
@export var color: Color

var pipeline: RID
var shader: RID
var framebuffer: RID

var color_texture: RID
var normal_texture: RID

var rd := RenderingServer.get_rendering_device()


@onready var color_rect: TextureRect = %ColorBuffer
@onready var normal_rect: TextureRect = %NormalBuffer

func _ready() -> void:
	RenderingServer.call_on_render_thread(_create_resources)

func _process(_delta: float) -> void:
	RenderingServer.call_on_render_thread(_draw_list)

func _exit_tree() -> void:
	var color_rd := color_rect.texture as Texture2DRD
	color_rd.texture_rd_rid = RID()
	color_rect.texture = null
	
	var normal_rd := normal_rect.texture as Texture2DRD
	normal_rd.texture_rd_rid = RID()
	normal_rect.texture = null
	
	_free_rid(pipeline)
	_free_rid(framebuffer)
	_free_rid(color_texture)
	_free_rid(normal_texture)
	_free_rid(shader)
	
	pipeline = RID()
	framebuffer = RID()
	color_texture = RID()
	normal_texture = RID()
	shader = RID()

func _create_resources() -> void:
	var spirv := SHADER_FILE.get_spirv()
	shader = rd.shader_create_from_spirv(spirv)
	
	var color_fmt := RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM
	var color_usage := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT
	color_texture = _create_texture(color_fmt, color_usage)
	
	var normal_fmt := RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM
	var normal_usage := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT
	normal_texture = _create_texture(normal_fmt, normal_usage)
	
	framebuffer = rd.framebuffer_create([color_texture, normal_texture])
	
	var color_rd := color_rect.texture as Texture2DRD
	color_rd.texture_rd_rid = color_texture
	
	var normal_rd := normal_rect.texture as Texture2DRD
	normal_rd.texture_rd_rid = normal_texture
	
	_create_pipeline()

func _create_texture(format: RenderingDevice.DataFormat, usage: int) -> RID:
	var view := RDTextureView.new()
	var fmt := RDTextureFormat.new()
	fmt.width = TEXTURE_SIZE.x
	fmt.height = TEXTURE_SIZE.y
	fmt.format = format
	fmt.usage_bits = usage
	
	return rd.texture_create(fmt, view)

func _create_pipeline() -> void:
	var rasterization_state := RDPipelineRasterizationState.new()
	rasterization_state.cull_mode = RenderingDevice.POLYGON_CULL_DISABLED
	var multisample_state := RDPipelineMultisampleState.new()
	var stencil_state := RDPipelineDepthStencilState.new()
	
	var color_blend_state := RDPipelineColorBlendState.new()
	color_blend_state.attachments.append(RDPipelineColorBlendStateAttachment.new())
	color_blend_state.attachments.append(RDPipelineColorBlendStateAttachment.new())
	
	pipeline = rd.render_pipeline_create(
		shader, rd.framebuffer_get_format(framebuffer),
		RenderingDevice.INVALID_FORMAT_ID,
		RenderingDevice.RENDER_PRIMITIVE_TRIANGLE_STRIPS,
		rasterization_state, multisample_state, stencil_state, color_blend_state
	)
	assert(rd.render_pipeline_is_valid(pipeline))

func _draw_list() -> void:
	var list: int = rd.draw_list_begin(framebuffer, RenderingDevice.DRAW_CLEAR_COLOR_ALL, 
	PackedColorArray([Color(0.0, 0.0, 0.0, 0.0), Color(0.5, 0.5, 1.0, 1.0)]))
	rd.draw_list_bind_render_pipeline(list, pipeline)
	
	var data: PackedByteArray = PackedFloat32Array([
		rect.position.x, rect.position.y,
		rect.size.x, rect.size.y,
		TEXTURE_SIZE.x, TEXTURE_SIZE.y,
		0.0, 0.0,
		color.r, color.g, color.b, color.a
	]).to_byte_array()
	rd.draw_list_set_push_constant(list, data, data.size())
	rd.draw_list_draw(list, false, 1, 4)
	rd.draw_list_end()


func _free_rid(rid: RID) -> void:
	RenderingServer.call_on_render_thread(rd.free_rid.bind(rid))
