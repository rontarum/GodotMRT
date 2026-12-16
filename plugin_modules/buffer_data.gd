@tool
class_name BufferData extends Resource

@export var format: RenderingDevice.DataFormat

@export_flags(
	"Sampling:1", "Color attach:2", "Depth stencil attach:4",
	"Storage:8", "Update:64", "Copy from:128", "Copy to:256"
	) var usage_bits: int

@export var has_attachment: bool = true:
	set(val):
		has_attachment = val
		notify_property_list_changed()
@export var clear_color: Color = Color(0.0, 0.0, 0.0, 0.0)

func _validate_property(property: Dictionary) -> void:
	if property.name == "clear_color":
		if !has_attachment:
			property.usage &= ~PROPERTY_USAGE_EDITOR
