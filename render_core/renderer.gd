class_name Renderer extends RefCounted

const RESOLUTION: Vector2i = Vector2i(480, 270)
const TEST_RESOLUTION: Vector2i = Vector2i(270, 140)

var output_texture: Texture2DRD

var gbuffer := GBuffer.new()
var frame_data := FrameData.new()
var geometry_pass := GeometryPass.new()
var viewer := BufferViewer.new()

var rd := RenderingServer.get_rendering_device()

func create(output: Texture2DRD) -> void:
	gbuffer.create(RESOLUTION)
	frame_data.create()
	geometry_pass.create(gbuffer, frame_data)
	viewer.create(gbuffer)
	
	output_texture = output
	output_texture.texture_rd_rid = viewer.output.rid

func resize(size: Vector2i) -> void:
	output_texture.texture_rd_rid = RID()
	gbuffer.create(size)
	viewer.rebind(gbuffer)
	output_texture.texture_rd_rid = viewer.output.rid

func render(quads: Array[QuadData], camera_top_left: Vector2i) -> void:
	frame_data.update(camera_top_left, RESOLUTION)
	geometry_pass.draw(gbuffer, quads)
	viewer.draw()

func set_view_mode(mode: GBuffer.Type) -> void:
	viewer.mode = mode

func free_rid() -> void:
	output_texture.texture_rd_rid = RID()
	
	viewer.free_rid()
	geometry_pass.free_rid()
	frame_data.free_rid()
	gbuffer.free_rid()
