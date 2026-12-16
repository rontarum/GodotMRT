class_name GeometryPass extends RefCounted

const SHADER_FILE: RDShaderFile = preload("uid://bb1kynxbmcy4m")

var shader: RID
var sampler: RID
var uniform_set: RID
var uniform_buffer_set: RID
var pipeline: RID

var _rd := RenderingServer.get_rendering_device()

func create(gbuffer: GBuffer, frame_data: FrameData) -> void:
	free_rid()
	
	var spirv := SHADER_FILE.get_spirv()
	shader = _rd.shader_create_from_spirv(spirv)
	
	var state := RDSamplerState.new()
	state.min_filter = RenderingDevice.SAMPLER_FILTER_NEAREST
	state.mag_filter = RenderingDevice.SAMPLER_FILTER_NEAREST
	state.repeat_u = RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE
	state.repeat_v = RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE
	state.repeat_w = RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE
	sampler = _rd.sampler_create(state)
	
	_create_uniform_set(frame_data)
	_create_pipeline(gbuffer)

## Call on render thread from _process()
func draw(gbuffer: GBuffer, quads: Array[QuadData]) -> void:
	var draw_list: int = _rd.draw_list_begin(gbuffer.framebuffer, RenderingDevice.DRAW_CLEAR_COLOR_ALL | RenderingDevice.DRAW_CLEAR_DEPTH, gbuffer.get_clear_colors())
	
	_rd.draw_list_bind_render_pipeline(draw_list, pipeline)
	_rd.draw_list_bind_uniform_set(draw_list, uniform_set, 0)
	_rd.draw_list_bind_uniform_set(draw_list, uniform_buffer_set, 1)
	
	for quad: QuadData in quads:
		draw_quad(draw_list, gbuffer, quad)
		
	_rd.draw_list_end()

func draw_quad(draw_list: int, gbuffer: GBuffer, quad: QuadData) -> void:
	var data: PackedByteArray = quad.to_push_constant(Vector2(gbuffer.size))
	_rd.draw_list_set_push_constant(draw_list, data, data.size())
	_rd.draw_list_draw(draw_list, false, 1, 4)

func free_rid() -> void:
	if _rd.render_pipeline_is_valid(pipeline):
		_rd.free_rid(pipeline)
		pipeline = RID()
		
	if _rd.uniform_set_is_valid(uniform_set):
		_rd.free_rid(uniform_set)
		uniform_set = RID()
		
	if _rd.uniform_set_is_valid(uniform_buffer_set):
		_rd.free_rid(uniform_buffer_set)
		uniform_buffer_set = RID()
		
	if sampler.is_valid():
		_rd.free_rid(sampler)
		sampler = RID()
		
	if shader.is_valid():
		_rd.free_rid(shader)
		shader = RID()

func is_valid() -> bool:
	return shader.is_valid() and _rd.render_pipeline_is_valid(pipeline)

func _create_uniform_set(frame_data: FrameData) -> void:
	var sprite := SpriteTexture.new()
	var test_uf := RDUniform.new()
	test_uf.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
	test_uf.binding = 0
	test_uf.add_id(sampler)
	test_uf.add_id(sprite.buffer.rid)
	uniform_set = _rd.uniform_set_create([test_uf], shader, 0)
	
	var frame_data_uf := RDUniform.new()
	frame_data_uf.uniform_type = RenderingDevice.UNIFORM_TYPE_UNIFORM_BUFFER
	frame_data_uf.binding = 0
	frame_data_uf.add_id(frame_data.buffer)
	uniform_buffer_set = _rd.uniform_set_create([frame_data_uf], shader, 1)

func _create_pipeline(gbuffer: GBuffer) -> void:
	var rasterization_state := RDPipelineRasterizationState.new()
	rasterization_state.cull_mode = RenderingDevice.POLYGON_CULL_DISABLED
	
	var multisample_state := RDPipelineMultisampleState.new()
	var depth_stencil_state := RDPipelineDepthStencilState.new()
	depth_stencil_state.enable_depth_test = true
	depth_stencil_state.enable_depth_write = true
	depth_stencil_state.depth_compare_operator = RenderingDevice.COMPARE_OP_LESS_OR_EQUAL
	
	var color_blend_state := RDPipelineColorBlendState.new()
	for i: int in GBuffer.ATTACHMENT_COUNT:
		color_blend_state.attachments.append(RDPipelineColorBlendStateAttachment.new())
		
	pipeline = _rd.render_pipeline_create(
		shader, gbuffer.get_framebuffer_format(),
		RenderingDevice.INVALID_FORMAT_ID,
		RenderingDevice.RENDER_PRIMITIVE_TRIANGLE_STRIPS,
		rasterization_state, multisample_state, depth_stencil_state, color_blend_state
	)
	assert(_rd.render_pipeline_is_valid(pipeline))
