class_name BufferViewer extends RefCounted

const PREVIEW_SHADER_FILE: RDShaderFile = preload("uid://bs7e7twin6gt3")

var output: RenderBuffer

var shader: RID
var pipeline: RID
var sampler: RID
var uniform_set: RID

var framebuffer: RID

var mode: GBuffer.Type

var _rd := RenderingServer.get_rendering_device()

func _init() -> void:
	var fmt := RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM
	var usg := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT
	output = RenderBuffer.new("Preview", fmt, usg)

func create(gbuffer: GBuffer) -> void:
	free_rid()
	
	var spirv := PREVIEW_SHADER_FILE.get_spirv()
	shader = _rd.shader_create_from_spirv(spirv)
	
	var state := RDSamplerState.new()
	state.min_filter = RenderingDevice.SAMPLER_FILTER_NEAREST
	state.mag_filter = RenderingDevice.SAMPLER_FILTER_NEAREST
	sampler = _rd.sampler_create(state)
	
	rebind(gbuffer)
	_create_pipeline()

func rebind(gbuffer: GBuffer) -> void:
	if _rd.framebuffer_is_valid(framebuffer):
		_rd.free_rid(framebuffer)
		
	output.create(gbuffer.size)
	framebuffer = _rd.framebuffer_create([output.rid])
	_create_uniform_set(gbuffer)

func draw() -> void:
	var draw_list: int = _rd.draw_list_begin(framebuffer)
	_rd.draw_list_bind_uniform_set(draw_list, uniform_set, 0)
	_rd.draw_list_bind_render_pipeline(draw_list, pipeline)
	
	var data: PackedByteArray = PackedInt32Array([
		mode, 0, 0, 0
	]).to_byte_array()
	_rd.draw_list_set_push_constant(draw_list, data, data.size())
	
	_rd.draw_list_draw(draw_list, false, 1, 4)
	_rd.draw_list_end()

func free_rid() -> void:
	if _rd.uniform_set_is_valid(uniform_set):
		_rd.free_rid(uniform_set)
		uniform_set = RID()
		
	if _rd.render_pipeline_is_valid(pipeline):
		_rd.free_rid(pipeline)
		pipeline = RID()
		
	if _rd.framebuffer_is_valid(framebuffer):
		_rd.free_rid(framebuffer)
		framebuffer = RID()
		
	output.free_rid()
	
	if sampler.is_valid():
		_rd.free_rid(sampler)
		sampler = RID()
	if shader.is_valid():
		_rd.free_rid(shader)
		shader = RID()

func _create_uniform_set(gbuffer: GBuffer) -> void:
	if _rd.uniform_set_is_valid(uniform_set):
		_rd.free_rid(uniform_set)
		
	var uniforms: Array[RDUniform] = []
	for type: GBuffer.Type in GBuffer.Type.values():
		var uniform := RDUniform.new()
		uniform.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
		uniform.binding = int(type)
		uniform.add_id(sampler)
		uniform.add_id(gbuffer.get_texture(type))
		uniforms.append(uniform)
		
	uniform_set = _rd.uniform_set_create(uniforms, shader, 0)

func _create_pipeline() -> void:
	var rasterization_state := RDPipelineRasterizationState.new()
	rasterization_state.cull_mode = RenderingDevice.POLYGON_CULL_DISABLED
	
	var multisample_state := RDPipelineMultisampleState.new()
	var depth_stencil_state := RDPipelineDepthStencilState.new()
	var color_blend_state := RDPipelineColorBlendState.new()
	color_blend_state.attachments.append(RDPipelineColorBlendStateAttachment.new())
	
	pipeline = _rd.render_pipeline_create(
		shader, _rd.framebuffer_get_format(framebuffer),
		RenderingDevice.INVALID_FORMAT_ID,
		RenderingDevice.RENDER_PRIMITIVE_TRIANGLE_STRIPS,
		rasterization_state, multisample_state, depth_stencil_state, color_blend_state
	)
	
	assert(_rd.render_pipeline_is_valid(pipeline))
