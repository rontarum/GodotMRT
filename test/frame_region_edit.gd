@tool
class_name FrameRegionEdit extends AtlasTexture

signal region_accepted(rect: Rect2)

const _HIDDEN_PROPERTIES: Array[String] = [
	"atlas", "margin", "filter_clip"
]

@export_tool_button("Accept", "StatusSuccess") var accept_action: Callable = _accept_edit

var source: Node

func _init(atlas_texture: Texture2D, initial_region: Rect2, from: Node) -> void:
	atlas = atlas_texture
	region = initial_region
	source = from

func edit_region() -> void:
	EditorInterface.edit_resource.call_deferred(self)
	
	var tree := source.get_tree()
	await tree.process_frame
	await tree.process_frame
	
	var inspector := EditorInterface.get_inspector()
	var region_icon: Texture2D = EditorInterface.get_editor_theme().get_icon("RegionEdit", "EditorIcons")
	
	var buttons := inspector.find_children("*", "Button", true, false)
	for button: Button in buttons:
		if button.icon == region_icon or button.text == "Edit Region":
			button.pressed.emit()
			break

func _accept_edit() -> void:
	region_accepted.emit(region)
	if is_instance_valid(source):
		EditorInterface.edit_node.call_deferred(source)
	else:
		EditorInterface.inspect_object.call_deferred(null)

func _validate_property(property: Dictionary) -> void:
	if property.name in _HIDDEN_PROPERTIES:
		property.usage &= ~PROPERTY_USAGE_EDITOR
