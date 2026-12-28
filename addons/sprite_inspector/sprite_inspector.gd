@tool
extends EditorInspectorPlugin

const SpriteFrameProperty := preload("res://addons/sprite_inspector/sprite_frame_property.gd")

func _can_handle(object: Object) -> bool:
	if object is SpriteSheet:
		return true
	return false

func _parse_property(object: Object, type: Variant.Type, name: String, hint_type: PropertyHint, hint_string: String, usage_flags: int, wide: bool) -> bool:
	if name == "current_frame":
		var property := SpriteFrameProperty.new()
		add_property_editor(name, property)
		property.setup_gui.call_deferred(object)
	return false
