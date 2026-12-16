class_name FrameData extends RefCounted

var buffer: RenderBuffer

var _rd := RenderingServer.get_rendering_device()

func create() -> void:
	buffer.create()

func update(camera_top_left: Vector2i, target_size: Vector2i) -> void:
	_rd.buffer_update(buffer, 0, 0, [])
