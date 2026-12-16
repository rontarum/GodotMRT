class_name FrameData extends RefCounted

var buffer: RID

var _rd := RenderingServer.get_rendering_device()

func create() -> void:
	buffer = _rd.uniform_buffer_create(16, [])
	_rd.set_resource_name(buffer, "FrameData")

func update(camera_position: Vector2i, render_resolution: Vector2i) -> void:
	var pos := Vector2(camera_position)
	var res := Vector2(render_resolution)
	
	var data: PackedByteArray = PackedFloat32Array([
		pos.x, pos.y,
		res.x, res.y
	]).to_byte_array()
	_rd.buffer_update(buffer, 0, data.size(), data)

func free_rid() -> void:
	if buffer.is_valid():
		_rd.free_rid(buffer)
		buffer = RID()
