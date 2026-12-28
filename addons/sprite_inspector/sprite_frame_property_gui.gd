@tool
extends MarginContainer

const SelectionRect := preload("res://addons/sprite_inspector/selection_rect.gd")

@onready var pick_button: Button = %PickButton

@onready var preview: TextureRect = %Preview
@onready var x_value: Label = %XValue
@onready var y_value: Label = %YValue

@onready var popup: PopupPanel = %FrameSelectionPopup
@onready var selection_preview: TextureRect = %SelectionPreview
@onready var selection_rect: SelectionRect = %SelectionRect

func _ready() -> void:
	pick_button.pressed.connect(_on_pressed)

func setup(sprite_sheet: SpriteSheet) -> void:
	selection_rect.setup(sprite_sheet.region.position, sprite_sheet.region.size)

func _on_pressed() -> void:
	popup.popup_centered()
	popup.position = get_viewport().get_mouse_position()
