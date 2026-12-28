@tool
extends EditorProperty

const GUI_SCENE := preload("res://addons/sprite_inspector/sprite_frame_property_gui.tscn")

const SpriteFramePropertyGui: Script = preload("res://addons/sprite_inspector/sprite_frame_property_gui.gd")

var _gui: SpriteFramePropertyGui

func _init() -> void:
	_gui = GUI_SCENE.instantiate()
	add_child(_gui)

func setup_gui(sprite_sheet: SpriteSheet) -> void:
	_gui.setup(sprite_sheet)
