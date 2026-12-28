@tool
class_name SpriteRD extends NodeRD

@export_tool_button("Frame Test") var button_action: Callable = frame_test_button

@export var texture: AtlasTexture:
	set(val):
		texture = val
		queue_redraw()

@export var mesh_source: MeshSource:
	set(val):
		mesh_source = val
		_update()

@export var frame: int
@export var next_frame: int

func _get_local_anchor() -> Vector2:
	return mesh_source.get_anchor_position() if mesh_source else Vector2.ZERO

func _draw_preview(draw_pos: Vector2) -> void:
	var rect_size := size
	if texture:
		rect_size = texture.get_size()
		draw_texture(texture, draw_pos, modulate)
	draw_rect(Rect2(draw_pos, rect_size), Color.BISQUE, false)

func frame_test_button() -> void:
	if not texture or not texture.atlas:
		return
		
	var proxy := FrameRegionEdit.new(texture.atlas, texture.region, self)
	var accept_region := func(region: Rect2) -> void:
		print(region.position)
	proxy.region_accepted.connect(accept_region, CONNECT_ONE_SHOT | CONNECT_DEFERRED)
	proxy.edit_region()

func _validate_property(property: Dictionary) -> void:
	if property.name == "size":
		property.usage &= ~PROPERTY_USAGE_EDITOR
