extends Node2D

const SHADER_FILE: RDShaderFile = preload("uid://bb1kynxbmcy4m")
const TEXTURE_SIZE := Vector2i(128, 128)

@export var rect: Rect2i = Rect2i(0, 0, 128, 128)
@export var color: Color

var pipeline: RID
var shader: RID

var gbuffer := GBuffer.new()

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
	pipeline = RID()
	
	gbuffer.free_rid()
	
	_free_rid(shader)
	shader = RID()

func _create_resources() -> void:
	var spirv := SHADER_FILE.get_spirv()
	shader = rd.shader_create_from_spirv(spirv)
	
	gbuffer.create(TEXTURE_SIZE)
	
	var color_rd := color_rect.texture as Texture2DRD
	color_rd.texture_rd_rid = gbuffer.get_texture(&"color")
	
	var normal_rd := normal_rect.texture as Texture2DRD
	normal_rd.texture_rd_rid = gbuffer.get_texture(&"normal")
	
	_create_pipeline()

func _create_pipeline() -> void:
	var rasterization_state := RDPipelineRasterizationState.new()
	rasterization_state.cull_mode = RenderingDevice.POLYGON_CULL_DISABLED
	var multisample_state := RDPipelineMultisampleState.new()
	var stencil_state := RDPipelineDepthStencilState.new()
	
	var color_blend_state := RDPipelineColorBlendState.new()
	for i: int in gbuffer.ATTACHMENT_COUNT:
		color_blend_state.attachments.append(RDPipelineColorBlendStateAttachment.new())
		
	pipeline = rd.render_pipeline_create(
		shader, gbuffer.get_framebuffer_format(),
		RenderingDevice.INVALID_FORMAT_ID,
		RenderingDevice.RENDER_PRIMITIVE_TRIANGLE_STRIPS,
		rasterization_state, multisample_state, stencil_state, color_blend_state
	)
	assert(rd.render_pipeline_is_valid(pipeline))

func _draw_list() -> void:
	var list: int = rd.draw_list_begin(gbuffer.framebuffer, RenderingDevice.DRAW_CLEAR_COLOR_ALL, gbuffer.get_clear_colors())
	rd.draw_list_bind_render_pipeline(list, pipeline)
	
	var data: PackedByteArray = PackedFloat32Array([
		rect.position.x, rect.position.y, rect.size.x, rect.size.y,
		TEXTURE_SIZE.x, TEXTURE_SIZE.y, 0.0, 0.0,
		color.r, color.g, color.b, color.a,
		0.0, 0.0, 0.0, 0.0
	]).to_byte_array()
	rd.draw_list_set_push_constant(list, data, data.size())
	rd.draw_list_draw(list, false, 1, 4)
	rd.draw_list_end()


func _free_rid(rid: RID) -> void:
	RenderingServer.call_on_render_thread(rd.free_rid.bind(rid))
