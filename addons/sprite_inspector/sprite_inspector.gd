@tool
extends EditorInspectorPlugin

const SpriteFrameProperty := preload("res://addons/sprite_inspector/sprite_frame_property.gd")

const FRAME_PROPERTIES: Array[StringName] = [&"current_frame", &"next_frame"]

func _can_handle(object: Object) -> bool:
	return object is SpriteSheet

func _parse_property(object: Object, type: Variant.Type, name: String, hint_type: PropertyHint, hint_string: String, usage_flags: int, wide: bool) -> bool:
	if name in FRAME_PROPERTIES:
		var property := SpriteFrameProperty.new()
		add_property_editor(name, property)
		property.setup_gui.call_deferred(object)
		return true
	return false
