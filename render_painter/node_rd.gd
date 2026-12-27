@tool
class_name NodeRD extends Node2D

@export var offset: Vector2:
	set(val):
		offset = val
		queue_redraw()
		if id >= 0:
			RenderPainter.update_node(self)
@export var is_flat: bool = false
@export_range(0.0, 256.0, 1.0, "suffix:px") var elevation: float:
	set(val):
		elevation = val
		queue_redraw()

#HACK
@export var texture: Texture2D
@export var movable: bool = false
var speed := 100.0

var id: int = -1

static func get_random_color() -> Color:
	return Color.from_hsv(randf(), randf_range(0.5, 1.0), randf_range(0.6, 1.0))

func _init() -> void:
	set_notify_transform(true)

func _ready() -> void:
	modulate = get_random_color()

func _physics_process(delta: float) -> void:
	if not movable:
		return
		
	var dir := Vector2(
		Input.get_axis(&"ui_left", &"ui_right"), Input.get_axis(&"ui_up", &"ui_down")
	)
	global_position += dir * speed * delta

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
		var draw_pos := offset - Vector2(0.0, elevation)
		draw_texture(texture, draw_pos, modulate)
		draw_rect(Rect2(draw_pos, texture.get_size()), Color.BISQUE, false)
