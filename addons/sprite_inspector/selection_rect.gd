@tool
extends Button

var is_dragging: bool
var drag_start: Vector2
var raw_offset: Vector2

@onready var selection_preview: TextureRect = %SelectionPreview

func setup(_position: Vector2, _size: Vector2) -> void:
	var t := get_global_transform_with_canvas() * get_viewport_transform()
	position = t * _position
	size = t * _size

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		is_dragging = event.pressed
		if is_dragging:
			raw_offset = Vector2.ZERO
			drag_start = position
			
	elif event is InputEventMouseMotion:
		if not is_dragging or not selection_preview.texture:
			return
			
		raw_offset += event.relative
		
		var tex_size := selection_preview.texture.get_size()
		var rect_size := selection_preview.get_global_rect().size
		var pixel_size := rect_size / tex_size
		
		var snapped_delta := (raw_offset / pixel_size).round() * pixel_size
		
		position = drag_start + snapped_delta
