class_name DebugPreviewPass extends RenderPass

@export var output_buffer: RenderBuffer

var mode: GBuffer.Type

func create(_gbuffer: GBuffer) -> void:
	gbuffer = _gbuffer
	_create()

func _create() -> void:
	create_shader()
	
	output_buffer.create(gbuffer.size)
	create_framebuffer([output_buffer.rid])
	
	var framebuffer_format: int = _rd.framebuffer_get_format(framebuffer)
	var attachments: Array[RDPipelineColorBlendStateAttachment] = [] 
	attachments.append(RDPipelineColorBlendStateAttachment.new())
	create_pipeline(framebuffer_format, attachments)
	
	create_sampler()
	_build_uniforms()

func _build_uniforms() -> void:
	var uniforms: Array[RDUniform] = []
	for type: GBuffer.Type in GBuffer.Type.values():
		var id := type as int
		var uf: RDUniform = Uniform.create(
			Uniform.Type.TEXTURE_SAMPLER, id, gbuffer.get_texture(type), sampler.rid
			)
		uniforms.append(uf)
		
	create_uniform_set(&"preview", uniforms)

func free_rid() -> void:
	super()
	output_buffer.free_rid()

func _draw(draw_list: int) -> void:
	var data: PackedByteArray = PackedInt32Array([
		mode, 0.0, 0.0, 0.0
	]).to_byte_array()
	
	_rd.draw_list_set_push_constant(draw_list, data, data.size())
	_rd.draw_list_draw(draw_list, false, 1, 4)
