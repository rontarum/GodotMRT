@tool
extends Button

signal frame_position_changed(frame_position: Vector2)

@onready var selection_preview: TextureRect = %SelectionPreview

var _frame_position: Vector2
var _frame_size: Vector2
var _is_dragging: bool
var _drag_start: Vector2
var _raw_offset: Vector2

func _ready() -> void:
	selection_preview.resized.connect(_update_view_geometry)

func setup(frame_position: Vector2, frame_size: Vector2) -> void:
	_frame_position = frame_position
	_frame_size = frame_size
	_update_view_geometry()

func _update_view_geometry() -> void:
	position = _get_atlas_view_rect().position + _frame_position * _get_zoom()
	size = _frame_size * _get_zoom()

func place_at_preview_point(preview_point: Vector2) -> void:
	var atlas_point := (preview_point - _get_atlas_view_rect().position) / _get_zoom()
	var new_position := _clamp_to_atlas((atlas_point - _frame_size * 0.5).round())
	if new_position == _frame_position:
		return
	setup(new_position, _frame_size)
	frame_position_changed.emit(new_position)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_is_dragging = event.pressed
		if _is_dragging:
			_raw_offset = Vector2.ZERO
			_drag_start = _frame_position
	elif event is InputEventMouseMotion and _is_dragging:
		_raw_offset += event.relative / _get_zoom()
		var new_position := _clamp_to_atlas(_drag_start + _raw_offset.round())
		if new_position == _frame_position:
			return
		setup(new_position, _frame_size)
		frame_position_changed.emit(new_position)

func _get_atlas_size() -> Vector2:
	if selection_preview.texture == null:
		return Vector2.ZERO
	return selection_preview.texture.get_size()

func _get_atlas_view_rect() -> Rect2:
	var atlas_size := _get_atlas_size()
	if atlas_size.x <= 0.0 or atlas_size.y <= 0.0:
		return Rect2(Vector2.ZERO, selection_preview.size)
	var view_size := atlas_size * _get_zoom()
	return Rect2((selection_preview.size - view_size) * 0.5, view_size)

func _get_zoom() -> float:
	var atlas_size := _get_atlas_size()
	if atlas_size.x <= 0.0 or atlas_size.y <= 0.0:
		return 1.0
	return minf(selection_preview.size.x / atlas_size.x, selection_preview.size.y / atlas_size.y)

func _clamp_to_atlas(frame_position: Vector2) -> Vector2:
	var atlas_size := _get_atlas_size()
	if atlas_size.x <= 0.0 or atlas_size.y <= 0.0:
		return frame_position
	var last_position := (atlas_size - _frame_size).max(Vector2.ZERO)
	return frame_position.clamp(Vector2.ZERO, last_position)
