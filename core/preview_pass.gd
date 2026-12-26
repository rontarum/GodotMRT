class_name PreviewPass extends RenderPass

var size: Vector2i
var preview_target: RenderTarget

var output_texture := GPUTexture.new()

var mode: GBuffer.Type

func configure(target_size: Vector2i, target: RenderTarget) -> void:
	size = target_size
	preview_target = target

func _create() -> void:
	create_shader()
	
	output_texture.create(_rd, size, preview_target.format, preview_target.usage_bits)
	
	create_framebuffer([output_texture.rid])
	var framebuffer_format: int = gpu_framebuffer.get_format()
	
	var attachments: Array[RDPipelineColorBlendStateAttachment] = [] 
	attachments.append(RDPipelineColorBlendStateAttachment.new())
	create_pipeline(framebuffer_format, RenderingDevice.INVALID_FORMAT_ID, attachments)
	
	create_sampler()
	_build_uniforms()

func _build_uniforms() -> void:
	var uniforms: Array[RDUniform] = []
	for type: GBuffer.Type in GBuffer.Type.values():
		var id := type as int
		var uf: RDUniform = GPUUniforms.texture_to_uniform(
			id, gpu_sampler.rid, gbuffer.get_texture(type)
		)
		uniforms.append(uf)
		
	create_uniform_set(uniforms)

func _early_free_rid() -> void:
	gpu_framebuffer.free_rid()
	output_texture.free_rid()

func _draw(draw_list: int) -> void:
	var data: PackedByteArray = PackedInt32Array([
		mode, 0.0, 0.0, 0.0
	]).to_byte_array()
	
	_rd.draw_list_set_push_constant(draw_list, data, data.size())
	_rd.draw_list_draw(draw_list, false, 1, 4)
