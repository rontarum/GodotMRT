class_name Renderer extends Resource

var output_texture: Texture2DRD

@export var gbuffer: GBuffer
@export var geometry_pass: GeometryPass
@export var preview_pass: DebugPreviewPass

var rd := RenderingServer.get_rendering_device()

func create(size: Vector2i, output: Texture2DRD, sprite_data: PackedByteArray) -> void:
	gbuffer.create(size)
	
	geometry_pass.create(gbuffer, sprite_data)
	preview_pass.create(gbuffer)
	
	output_texture = output
	output_texture.texture_rd_rid = preview_pass.output_buffer.rid

func resize(size: Vector2i) -> void:
	free_rid()
	create(size, output_texture, geometry_pass.sprite_data)

func update(sprite_data: PackedByteArray, camera_top_left: Vector2i) -> void:
	geometry_pass.update(sprite_data, camera_top_left)

func render() -> void:
	geometry_pass._update_buffers()
	geometry_pass.draw()
	preview_pass.draw()

func set_view_mode(mode: GBuffer.Type) -> void:
	preview_pass.mode = mode

func free_rid() -> void:
	output_texture.texture_rd_rid = RID()
	
	preview_pass.free_rid()
	geometry_pass.free_rid()
	gbuffer.free_rid()
