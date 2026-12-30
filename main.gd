extends Node2D

const BITER_TEXTURE: Texture2D = preload("uid://cmb4qmsdjdp0s")

@export var render_config: RenderConfig
@export var resolution: Vector2i = Vector2i(480, 270)
@export var test_resolution: Vector2i = Vector2i(270, 140)

var renderer: Renderer
var texture_rd: Texture2DRD

var test_res: bool = false

@onready var preview: TextureRect = %Preview
@onready var camera: Camera2D = %Camera2D

func _enter_tree() -> void:
	renderer = Renderer.new(render_config)
	RenderPainter.texture_pool = renderer.texture_pool
	RenderPainter.mesh_sources = renderer.config.mesh_sources

func _ready() -> void:
	texture_rd = preview.texture
	RenderingServer.call_on_render_thread(renderer.create.bind(resolution, texture_rd, RenderPainter.buffer))
	
	preview.show()

func _process(_delta: float) -> void:
	var camera_center: Vector2 = camera.get_screen_center_position()
	var camera_top_left: Vector2i = (camera_center - Vector2(resolution) * 0.5).round()
	
	renderer.update(RenderPainter.buffer, RenderPainter.slot_meshes, camera_top_left)
	
	RenderingServer.call_on_render_thread(renderer.render)

func _exit_tree() -> void:
	RenderingServer.call_on_render_thread(renderer.free_rid)
	
func _setup() -> void:
	renderer.create(resolution, texture_rd, RenderPainter.buffer)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed():
		var type := -1
		match event.keycode:
			KEY_1:
				type = GBuffer.Type.COLOR
			KEY_2:
				type = GBuffer.Type.NORMAL
			KEY_3:
				type = GBuffer.Type.EMISSION
			KEY_4:
				type = GBuffer.Type.OBJECT_ID
			KEY_5:
				type = GBuffer.Type.DEPTH
			KEY_6:
				type = GBuffer.Type.HEIGHT
			KEY_7:
				test_res = !test_res
				var res: Vector2i = test_resolution if test_res else resolution
				RenderingServer.call_on_render_thread(renderer.resize.bind(res))
			KEY_ESCAPE:
				get_tree().quit()
			
		if type != -1:
			RenderingServer.call_on_render_thread(renderer.set_view_mode.bind(type as GBuffer.Type))
