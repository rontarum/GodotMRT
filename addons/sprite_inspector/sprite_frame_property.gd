@tool
extends EditorProperty

const GUI_SCENE := preload("res://addons/sprite_inspector/sprite_frame_property_gui.tscn")

const SpriteFramePropertyGui: Script = preload("res://addons/sprite_inspector/sprite_frame_property_gui.gd")

var _gui: SpriteFramePropertyGui
var _sprite_sheet: SpriteSheet
var _last_region: Rect2

func _init() -> void:
	_gui = GUI_SCENE.instantiate()
	add_child(_gui)
	_gui.frame_position_changed.connect(_on_frame_position_changed)
	tree_exiting.connect(_disconnect_sprite_sheet)

func setup_gui(sprite_sheet: SpriteSheet) -> void:
	_gui.setup(sprite_sheet)
	_last_region = sprite_sheet.region
	if _sprite_sheet != sprite_sheet:
		_disconnect_sprite_sheet()
		_sprite_sheet = sprite_sheet
		sprite_sheet.changed.connect(_on_sprite_sheet_changed)
	if sprite_sheet.current_frame == Vector2.ZERO and sprite_sheet.next_frame == Vector2.ZERO and sprite_sheet.region.position != Vector2.ZERO:
		_apply_default_frames(sprite_sheet)
		sprite_sheet.emit_changed()
	_update_property()

func _update_property() -> void:
	var edited_object := get_edited_object()
	if edited_object == null:
		return
	_gui.set_frame_position(edited_object.get(get_edited_property()))

func _on_frame_position_changed(frame_position: Vector2) -> void:
	emit_changed(get_edited_property(), frame_position)

func _on_sprite_sheet_changed() -> void:
	var sprite_sheet := get_edited_object() as SpriteSheet
	if sprite_sheet == null:
		return
	if sprite_sheet.region != _last_region:
		_last_region = sprite_sheet.region
		_apply_default_frames(sprite_sheet)
	_gui.setup(sprite_sheet)
	_update_property()

func _disconnect_sprite_sheet() -> void:
	if _sprite_sheet != null and _sprite_sheet.changed.is_connected(_on_sprite_sheet_changed):
		_sprite_sheet.changed.disconnect(_on_sprite_sheet_changed)

func _apply_default_frames(sprite_sheet: SpriteSheet) -> void:
	var default_frame := sprite_sheet.region.position
	sprite_sheet.current_frame = default_frame
	sprite_sheet.next_frame = default_frame
