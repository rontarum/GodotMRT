@tool
extends MarginContainer

signal frame_position_changed(frame_position: Vector2)

const SelectionRect := preload("res://addons/sprite_inspector/selection_rect.gd")

const POPUP_MIN_SIZE := Vector2i(320, 240)

@onready var pick_button: Button = %PickButton

@onready var preview: TextureRect = %Preview
@onready var x_value: Label = %XValue
@onready var y_value: Label = %YValue

@onready var popup: PopupPanel = %FrameSelectionPopup
@onready var selection_preview: TextureRect = %SelectionPreview
@onready var selection_rect: SelectionRect = %SelectionRect

var _sprite_sheet: SpriteSheet
var _preview_texture := AtlasTexture.new()
var _is_placing: bool

func _ready() -> void:
	pick_button.pressed.connect(_on_pressed)
	selection_rect.frame_position_changed.connect(_on_selection_rect_frame_position_changed)
	selection_preview.gui_input.connect(_on_selection_preview_gui_input)
	popup.popup_hide.connect(_on_popup_hide)
	
	selection_preview.mouse_filter = Control.MOUSE_FILTER_STOP
	selection_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	popup.unresizable = false
	popup.min_size = POPUP_MIN_SIZE
	popup.reset_size()
	
	_preview_texture.filter_clip = true
	preview.texture = _preview_texture

func setup(sprite_sheet: SpriteSheet) -> void:
	_sprite_sheet = sprite_sheet
	if _preview_texture.atlas == sprite_sheet.atlas:
		return
		
	_preview_texture.atlas = sprite_sheet.atlas
	selection_preview.texture = sprite_sheet.atlas

func set_frame_position(frame_position: Vector2) -> void:
	if _sprite_sheet == null:
		return
	_preview_texture.region = Rect2(frame_position, _sprite_sheet.region.size)
	selection_rect.setup(frame_position, _sprite_sheet.region.size)
	x_value.text = str(roundi(frame_position.x))
	y_value.text = str(roundi(frame_position.y))

func _on_pressed() -> void:
	var view_size := Vector2i(get_viewport().get_visible_rect().size)
	var mouse_position := Vector2i(get_viewport().get_mouse_position())
	var popup_size := popup.size
	var popup_position := mouse_position
	if popup_position.x + popup_size.x > view_size.x:
		popup_position.x = mouse_position.x - popup_size.x
	if popup_position.y + popup_size.y > view_size.y:
		popup_position.y = mouse_position.y - popup_size.y
	popup_position = popup_position.clamp(Vector2i.ZERO, (view_size - popup_size).max(Vector2i.ZERO))
	popup.popup(Rect2i(popup_position, popup_size))

func _on_selection_preview_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				_is_placing = event.pressed
				if _is_placing:
					selection_rect.place_at_preview_point(event.position)
			MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT:
				popup.hide()
			
	elif event is InputEventMouseMotion and _is_placing:
		selection_rect.place_at_preview_point(event.position)

func _on_selection_rect_frame_position_changed(frame_position: Vector2) -> void:
	set_frame_position(frame_position)
	frame_position_changed.emit(frame_position)

func _on_popup_hide() -> void:
	_is_placing = false
	popup.gui_release_focus()
