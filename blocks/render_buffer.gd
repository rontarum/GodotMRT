@tool
class_name RenderBuffer extends Resource

enum Format { R8G8B8A8_UNORM, R16G16B16A16_SFLOAT, R32_UINT, D32_SFLOAT, RG16_SFLOAT }

const DATA_FORMATS: Dictionary[Format, RenderingDevice.DataFormat] = {
	Format.R8G8B8A8_UNORM: RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM,
	Format.R16G16B16A16_SFLOAT: RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT,
	Format.R32_UINT: RenderingDevice.DATA_FORMAT_R32_UINT,
	Format.D32_SFLOAT: RenderingDevice.DATA_FORMAT_D32_SFLOAT,
	Format.RG16_SFLOAT: RenderingDevice.DATA_FORMAT_R16G16_SFLOAT,
}

@export var name: StringName = "Color":
	set(val):
		name = val
		resource_name = name + "Buffer"

@export var _format: Format
@export_flags(
	"Sampling:1", "Color attach:2", "Depth stencil attach:4",
	"Storage:8", "Update:64", "Copy from:128", "Copy to:256"
) var usage_bits: int = RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT

@export var attachment: BlendStateAttachment

var format: RenderingDevice.DataFormat:
	get: return DATA_FORMATS[_format]

var size: Vector2i

func get_clear_color() -> Color:
	assert(attachment)
	return attachment.get_clear_color()
