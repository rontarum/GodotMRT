@tool
class_name NodeRD extends Node2D

@export var is_plain: bool = false
@export_range(0.0, 256.0, 1.0, "suffix:px") var elevation: float = 0.0

#HACK
@export var texture: Texture2D
var depth: float = 1.0
var time: float = randf()

var id: int = -1

static func get_random_color() -> Color:
	return Color.from_hsv(randf(), randf_range(0.5, 1.0), randf_range(0.6, 1.0))

func _init() -> void:
	set_notify_transform(true)

func _ready() -> void:
	modulate = get_random_color()

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	time += delta
	depth = (sin(time) + 1.0) * 0.5
	RenderPainter.update_node(self)

func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		id = RenderPainter.add_node(self)

func _exit_tree() -> void:
	if not Engine.is_editor_hint():
		RenderPainter.remove_node(self)

func _notification(what: int) -> void:
	if Engine.is_editor_hint():
		return
		
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		RenderPainter.update_node(self)

func _draw() -> void:
	if not Engine.is_editor_hint():
		return
		
	if texture:
		draw_texture(texture, Vector2.ZERO, modulate)
		draw_rect(Rect2(Vector2.ZERO, texture.get_size()), Color.BISQUE, false)
