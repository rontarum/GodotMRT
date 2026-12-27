class_name Renderer extends RefCounted

var config: RenderConfig

var gbuffer := GBuffer.new()
var geometry_pass := GeometryPass.new()
var preview_pass := PreviewPass.new()

var output_texture: Texture2DRD

var _rd: RenderingDevice

func _init(_config: RenderConfig) -> void:
	config = _config

func create(size: Vector2i, output: Texture2DRD, sprite_data: PackedByteArray) -> void:
	_rd = RenderingServer.get_rendering_device()
	
	gbuffer.create(_rd, config.gbuffer_setup, size)
	
	geometry_pass.configure(sprite_data.size() / GeometryPass.SPRITE_STRIDE_BYTES, config.mesh_source)
	geometry_pass.create(_rd, config.geometry_pass_setup, gbuffer)
	preview_pass.configure(size, config.preview_target)
	preview_pass.create(_rd, config.preview_pass_setup, gbuffer)
	
	output_texture = output
	output_texture.texture_rd_rid = preview_pass.output_texture.rid

func resize(size: Vector2i) -> void:
	free_rid()
	create(size, output_texture, geometry_pass.sprite_data)

func update(sprite_data: PackedByteArray, camera_top_left: Vector2i) -> void:
	geometry_pass.update(sprite_data, camera_top_left)

func render() -> void:
	geometry_pass.draw()
	preview_pass.draw()

func set_view_mode(mode: GBuffer.Type) -> void:
	preview_pass.mode = mode

func free_rid() -> void:
	output_texture.texture_rd_rid = RID()
	
	preview_pass.free_rid()
	geometry_pass.free_rid()
	gbuffer.free_rid()
