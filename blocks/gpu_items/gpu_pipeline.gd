class_name GPUPipeline extends GPUItem

func create(rd: RenderingDevice, setup: PipelineSetup, shader: RID, framebuffer_format: int, vertex_format: int, attachments: Array[RDPipelineColorBlendStateAttachment]) -> void:
	_rd = rd
	free_rid()
	
	var rasterization_state := RDPipelineRasterizationState.new()
	rasterization_state.cull_mode = RenderingDevice.POLYGON_CULL_DISABLED
	
	var multisample_state := RDPipelineMultisampleState.new()
	var depth_stencil_state := RDPipelineDepthStencilState.new()
	depth_stencil_state.enable_depth_test = setup.enable_depth_test
	depth_stencil_state.enable_depth_write = setup.enable_depth_write
	depth_stencil_state.depth_compare_operator = setup.depth_compare_operator
	
	var color_blend_state := RDPipelineColorBlendState.new()
	color_blend_state.attachments.append_array(attachments)
	
	rid = _rd.render_pipeline_create(
		shader, framebuffer_format,
		vertex_format,
		setup.primitive,
		rasterization_state, multisample_state, depth_stencil_state, color_blend_state
	)
	
	assert(is_valid())

func is_valid() -> bool:
	return rid.is_valid() and _rd.render_pipeline_is_valid(rid)
