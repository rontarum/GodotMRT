extends Node2D

const BITER_TEXTURE: Texture2D = preload("uid://cmb4qmsdjdp0s")

@export var rect1: Rect2i = Rect2i(0, 0, 128, 128)
@export var color1: Color = Color.WHITE
@export var depth1: float = 0.0

@export var rect2: Rect2i = Rect2i(0, 0, 128, 128)
@export var color2: Color = Color.WHITE
@export var depth2: float = 0.5

var texture_rd: Texture2DRD
var quads: Array[QuadData] = []

var renderer := Renderer.new()

var test_res: bool = false

@onready var preview: TextureRect = %Preview
@onready var camera: Camera2D = %Camera2D

func _ready() -> void:
	texture_rd = preview.texture
	quads.append(QuadData.new(1, rect1, depth1))
	quads.append(QuadData.new(2, rect2, depth2))
	quads.append(QuadData.new(3, rect2, depth2))
	for i: int in range(4, 10000):
		quads.append(QuadData.new(i, Rect2i(randi_range(0, 1600), randi_range(0, 800), 128, 128), depth2))
	RenderingServer.call_on_render_thread(renderer.create.bind(texture_rd))

func _process(_delta: float) -> void:
	quads[0].update(rect1, depth1)
	quads[1].update(rect2, depth2)
	
	var camera_center: Vector2 = camera.get_screen_center_position()
	var camera_top_left: Vector2i = (camera_center - Vector2(Renderer.RESOLUTION) * 0.5).round()
	
	RenderingServer.call_on_render_thread(renderer.render.bind(quads, camera_top_left))

func _exit_tree() -> void:
	RenderingServer.call_on_render_thread(renderer.free_rid)
	
func _setup() -> void:
	renderer.create(texture_rd)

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
				test_res = !test_res
				var res: Vector2i = renderer.TEST_RESOLUTION if test_res else renderer.RESOLUTION
				RenderingServer.call_on_render_thread(renderer.resize.bind(res))
			KEY_ESCAPE:
				get_tree().quit()
			
		if type != -1:
			RenderingServer.call_on_render_thread(renderer.set_view_mode.bind(type as GBuffer.Type))
