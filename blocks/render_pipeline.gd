class_name RenderPipeline extends Resource

@export_group("Depth")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var enable_depth_test: bool = false
@export var enable_depth_write: bool = false
@export var depth_compare_operator := RenderingDevice.CompareOperator.COMPARE_OP_LESS_OR_EQUAL
@export_group("")

var rid: RID

var _rd := RenderingServer.get_rendering_device()

func create(shader: RID, framebuffer_format: int, attachments: Array[RDPipelineColorBlendStateAttachment]) -> void:
	var rasterization_state := RDPipelineRasterizationState.new()
	rasterization_state.cull_mode = RenderingDevice.POLYGON_CULL_DISABLED
	
	var multisample_state := RDPipelineMultisampleState.new()
	var depth_stencil_state := RDPipelineDepthStencilState.new()
	depth_stencil_state.enable_depth_test = enable_depth_test
	depth_stencil_state.enable_depth_write = enable_depth_write
	depth_stencil_state.depth_compare_operator = depth_compare_operator
	
	var color_blend_state := RDPipelineColorBlendState.new()
	if not attachments.is_empty():
		color_blend_state.attachments.append_array(attachments)
	else:
		color_blend_state.attachments.append(RDPipelineColorBlendStateAttachment.new())
		
	rid = _rd.render_pipeline_create(
		shader, framebuffer_format,
		RenderingDevice.INVALID_FORMAT_ID,
		RenderingDevice.RENDER_PRIMITIVE_TRIANGLE_STRIPS,
		rasterization_state, multisample_state, depth_stencil_state, color_blend_state
	)
	
	assert(_rd.render_pipeline_is_valid(rid))

func free_rid() -> void:
	if _rd.render_pipeline_is_valid(rid):
		_rd.free_rid(rid)
		rid = RID()
