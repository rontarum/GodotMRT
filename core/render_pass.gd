@abstract
class_name RenderPass extends Resource

@export var shader_file: RDShaderFile
@export var pipeline: RenderPipeline

@export_group("Draw Flags")
@export_flags("Clear color:255","Ignore color:65280", "Clear depth:65536", "Ignore depth:131072", "Clear all:327935", "Ignore all:720640") var draw_flags: int = 0
@export_group("")

var shader: RID
var framebuffer: RID

var gbuffer: GBuffer
var sampler: UniformSampler
var uniform_sets: Dictionary[StringName, RID] = {}

var _rd := RenderingServer.get_rendering_device()

@abstract
func _create() -> void

@abstract
func _draw(draw_list: int) -> void

func create(_gbuffer: GBuffer) -> void:
	gbuffer = _gbuffer
	_create()

func draw() -> void:
	var draw_list: int = _rd.draw_list_begin(framebuffer, draw_flags, _draw_get_clear_colors())
	
	_rd.draw_list_bind_render_pipeline(draw_list, pipeline.rid)
	for i: int in uniform_sets.size():
		var ufset: RID = uniform_sets.values()[i]
		_rd.draw_list_bind_uniform_set(draw_list, ufset, i)
		
	_draw(draw_list)
	_rd.draw_list_end()

func create_shader() -> void:
	shader = _rd.shader_create_from_spirv(shader_file.get_spirv())

func create_framebuffer(output_buffers_or_textures: Array[RID]) -> void:
	framebuffer = _rd.framebuffer_create(output_buffers_or_textures)

func create_pipeline(framebuffer_format: int, attachments: Array[RDPipelineColorBlendStateAttachment]) -> void:
	pipeline.create(shader, framebuffer_format, attachments)

func create_sampler(filter := RenderingDevice.SAMPLER_FILTER_NEAREST, repeat := RenderingDevice.SamplerRepeatMode.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE) -> void:
	sampler = UniformSampler.new(filter, repeat)

func create_uniform_set(key: StringName, uniforms: Array[RDUniform]) -> void:
	var ufset: RID = _rd.uniform_set_create(uniforms, shader, uniform_sets.size())
	uniform_sets.set(key, ufset)

func free_rid() -> void:
	pipeline.free_rid()
	
	for ufset: RID in uniform_sets.values():
		if _rd.uniform_set_is_valid(ufset):
			_rd.free_rid(ufset)
	
	if _rd.framebuffer_is_valid(framebuffer):
		_rd.free_rid(framebuffer)
		framebuffer = RID()
		
	sampler.free_rid()
	
	if shader.is_valid():
		_rd.free_rid(shader)
		shader = RID()

func _draw_get_clear_colors() -> PackedColorArray:
	return PackedColorArray()
