class_name RenderBuffer extends RefCounted

var name: String

var rid: RID
var format: RenderingDevice.DataFormat
var usage_bits: int

var size: Vector2i
var _rd := RenderingServer.get_rendering_device()

func _init(_name: String, _format: RenderingDevice.DataFormat, _usage_bits: int) -> void:
	name = _name
	format = _format
	usage_bits = _usage_bits

func create(_size: Vector2i, _data: Array[PackedByteArray] = []) -> void:
	free_rid()
	
	size = _size
	
	var v := RDTextureView.new()
	var f := RDTextureFormat.new()
	f.width = size.x
	f.height = size.y
	f.format = format
	f.usage_bits = usage_bits
	rid = _rd.texture_create(f, v, _data)
	_rd.set_resource_name(rid, name)

func free_rid() -> void:
	if is_valid():
		_rd.free_rid(rid)
		rid = RID()

func is_valid() -> bool:
	return _rd.texture_is_valid(rid)
