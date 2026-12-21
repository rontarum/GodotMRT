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

@export var format: Format
@export_flags(
	"Sampling:1", "Color attach:2", "Depth stencil attach:4",
	"Storage:8", "Update:64", "Copy from:128", "Copy to:256"
) var usage_bits: int = RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT

@export var attachment: BlendStateAttachment

var rid: RID
var size: Vector2i

var _rd := RenderingServer.get_rendering_device()

func create(_size: Vector2i, _data: Array[PackedByteArray] = []) -> void:
	free_rid()
	
	size = _size
	
	var v := RDTextureView.new()
	var f := RDTextureFormat.new()
	f.width = size.x
	f.height = size.y
	f.format = DATA_FORMATS[format]
	f.usage_bits = usage_bits
	
	rid = _rd.texture_create(f, v, _data)
	_rd.set_resource_name(rid, name)
	
	assert(_rd.texture_is_valid(rid))

func get_clear_color() -> Color:
	assert(attachment)
	return attachment.get_clear_color()

func free_rid() -> void:
	if _rd.texture_is_valid(rid):
		_rd.free_rid(rid)
		rid = RID()
