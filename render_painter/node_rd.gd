@tool
class_name NodeRD extends Node2D

@export var is_flat: bool = false:
	set(val):
		is_flat = val
		_update()
@export var offset: Vector2:
	set(val):
		offset = val
		_update()

@export_range(0.0, 256.0, 1.0, "suffix:px") var elevation: float = 0.0:
	set(val):
		elevation = val
		_update()

#TEST----------------------------
@export var movable: bool = false
var speed := 100.0
#-----------------

var local_anchor: Vector2
var global_anchor: Vector2

var id: int = -1

#TEST
static func get_random_color() -> Color:
	return Color.from_hsv(randf(), randf_range(0.5, 1.0), randf_range(0.6, 1.0))

func _init() -> void:
	set_notify_transform(true)

#TEST
func _ready() -> void:
	modulate = get_random_color()

#TEST
func _physics_process(delta: float) -> void:
	if not movable:
		return
		
	var dir := Vector2(
		Input.get_axis(&"ui_left", &"ui_right"), Input.get_axis(&"ui_up", &"ui_down")
	)
	global_position += dir * speed * delta

func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		_update_anchors()
		id = RenderPainter.add_node(self)

func _exit_tree() -> void:
	if not Engine.is_editor_hint():
		RenderPainter.remove_node(self)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		_update()

func _draw() -> void:
	if not Engine.is_editor_hint():
		return
		
	var draw_pos := offset - Vector2(0.0, elevation)
	_draw_preview(draw_pos)

func fill_data(data: SpriteData, _texture_pool: TexturePool) -> void:
	data.color = modulate
	
	data.anchor = global_anchor
	data.offset = offset
	
	var t := global_transform
	data.axis_x = t.x
	data.axis_y = t.y
	data.origin = t.origin
	
	data.is_flat = is_flat
	data.elevation = elevation

func get_mesh_source() -> MeshSource:
	return null

func _update() -> void:
	if Engine.is_editor_hint():
		queue_redraw()
		return
		
	_update_anchors()
	if id >= 0:
		RenderPainter.update_node(self)

func _update_anchors() -> void:
	local_anchor = _get_local_anchor()
	global_anchor = global_position + global_scale * (local_anchor + offset)

func _get_local_anchor() -> Vector2:
	return Vector2.ZERO

func _draw_preview(_draw_pos: Vector2) -> void:
	pass
