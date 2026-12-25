@abstract
class_name RenderPass extends Resource

enum ClearMode { NONE, COLOR, DEPTH, COLOR_AND_DEPTH }

@export var shader_file: RDShaderFile
@export var pipeline_setup: PipelineSetup

@export var clear_mode: ClearMode = ClearMode.NONE

var gbuffer: GBuffer

var gpu_shader := GPUShader.new()
var gpu_sampler := GPUSampler.new()
var gpu_framebuffer := GPUFramebuffer.new()
var gpu_pipeline := GPUPipeline.new()

var uniform_sets: Array[GPUUniforms] = []

var _rd := RenderingServer.get_rendering_device()

@abstract
func _create() -> void

@abstract
func _draw(draw_list: int) -> void

func draw() -> void:
	_pre_draw()
	
	
	var draw_list: int = _rd.draw_list_begin(gpu_framebuffer.rid, _draw_flags(), _draw_get_clear_colors())
	
	_rd.draw_list_bind_render_pipeline(draw_list, gpu_pipeline.rid)
	
	for i: int in uniform_sets.size():
		var ufset: RID = uniform_sets[i].rid
		_rd.draw_list_bind_uniform_set(draw_list, ufset, i)
		
	_draw(draw_list)
	
	_rd.draw_list_end()
	_post_draw()

func create_shader() -> void:
	gpu_shader.create(_rd, shader_file)

func create_framebuffer(output_textures: Array[RID]) -> void:
	gpu_framebuffer.create(_rd, output_textures)

func create_pipeline(framebuffer_format: int, vertex_format: int, attachments: Array[RDPipelineColorBlendStateAttachment]) -> void:
	gpu_pipeline.create(_rd, pipeline_setup, gpu_shader.rid, framebuffer_format, vertex_format, attachments)

func create_sampler(filter := RenderingDevice.SAMPLER_FILTER_NEAREST, repeat := RenderingDevice.SamplerRepeatMode.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE) -> void:
	gpu_sampler.create(_rd, filter, repeat)

func create_uniform_set(uniforms: Array[RDUniform], shader_set: int = 0) -> void:
	var gpu_ufset := GPUUniforms.new()
	gpu_ufset.create(_rd, uniforms, gpu_shader.rid, shader_set)
	uniform_sets.append(gpu_ufset)

func free_rid() -> void:
	_early_free_rid()
	
	gpu_pipeline.free_rid()
	for gpu_ufset: GPUUniforms in uniform_sets:
		gpu_ufset.free_rid()
	uniform_sets.clear()
		
	_late_free_rid()
	
	gpu_sampler.free_rid()
	gpu_shader.free_rid()

func _update_buffers() -> void:
	pass

func _pre_draw() -> void:
	pass

func _post_draw() -> void:
	pass

func _early_free_rid() -> void:
	pass

func _late_free_rid() -> void:
	pass

func _draw_get_clear_colors() -> PackedColorArray:
	return PackedColorArray()

func _draw_flags() -> int:
	match clear_mode:
		ClearMode.NONE:
			return RenderingDevice.DRAW_DEFAULT_ALL
		ClearMode.COLOR:
			return RenderingDevice.DRAW_CLEAR_COLOR_ALL
		ClearMode.DEPTH:
			return RenderingDevice.DRAW_CLEAR_DEPTH
		ClearMode.COLOR_AND_DEPTH:
			return RenderingDevice.DRAW_CLEAR_COLOR_ALL | RenderingDevice.DRAW_CLEAR_DEPTH
	return -1
