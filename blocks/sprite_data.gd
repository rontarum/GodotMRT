class_name SpriteData extends Std430Struct

var color: Color = Color.WHITE
var sprite_uv: Rect2 = Rect2()

var anchor: Vector2 = Vector2.ZERO
var offset: Vector2 = Vector2.ZERO

var axis_x: Vector2 = Vector2.ZERO
var axis_y: Vector2 = Vector2.ZERO
var origin: Vector2 = Vector2.ZERO

var frame_size_uv: Vector2 = Vector2.ZERO
var current_frame: Vector2 = Vector2.ZERO
var next_frame: Vector2 = Vector2.ZERO
var progress: float = 0.0

var is_flat: float = 0.0
var elevation: float = 0.0
