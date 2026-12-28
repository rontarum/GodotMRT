@tool
extends EditorPlugin

const SpriteInspector := preload("res://addons/sprite_inspector/sprite_inspector.gd")

var sprite_inspector: SpriteInspector

func _enter_tree() -> void:
	sprite_inspector = SpriteInspector.new()
	add_inspector_plugin(sprite_inspector)

func _exit_tree() -> void:
	if sprite_inspector:
		remove_inspector_plugin(sprite_inspector)
