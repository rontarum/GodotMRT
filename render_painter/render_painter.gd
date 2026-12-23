extends Node

const MAX_SPRITES: int = 100
const STRIDE: int = 48

var buffer := PackedByteArray()

var capacity: int = MAX_SPRITES
var free_slots: Array[int] = []

func _ready() -> void:
	buffer.resize(capacity * STRIDE)
	free_slots.resize(capacity)
	
	# В обратном порядке, чтобы pop_back() выдавал слоты 0, 1, 2...
	for i: int in capacity:
		free_slots[i] = capacity - 1 - i

func add_node(node: NodeRD) -> int:
	if free_slots.is_empty():
		_expand_capacity()
		
	var slot: int = free_slots.pop_back()
	sync(slot, node)
	
	return slot

func update_node(node: NodeRD) -> void:
	sync(node.id, node)

func sync(slot: int, node: NodeRD) -> void:
	var i: int = slot * STRIDE
	
	var color := node.modulate
	buffer.encode_float(i + 0, color.r)
	buffer.encode_float(i + 4, color.g)
	buffer.encode_float(i + 8, color.b)
	buffer.encode_float(i + 12, color.a)
	
	var tex_size: Vector2 = node.texture.get_size() # или размер региона атласа
	var t := node.global_transform

	var axis_x: Vector2 = t.x * tex_size.x
	var axis_y: Vector2 = t.y * tex_size.y
	
	buffer.encode_float(i + 16, axis_x.x)
	buffer.encode_float(i + 20, axis_x.y)
	buffer.encode_float(i + 24, axis_y.x)
	buffer.encode_float(i + 28, axis_y.y)
	buffer.encode_float(i + 32, t.origin.x)
	buffer.encode_float(i + 36, t.origin.y)
	
	buffer.encode_float(i + 40, node.depth)
	buffer.encode_float(i + 44, node.elevation)

func remove_node(node: NodeRD) -> void:
	var slot: int = node.id
	var offset: int = slot * STRIDE
	
	for i: int in range(offset, offset + STRIDE, 4):
		buffer.encode_float(i, 0.0)
		
	free_slots.append(slot)

func _expand_capacity() -> void:
	var old_capacity: int = capacity
	capacity *= 2
	buffer.resize(capacity * STRIDE)
	
	for i: int in range(capacity - 1, old_capacity - 1, -1):
		free_slots.append(i)

class SpriteData:
	var color: Color
	
	var axis_x: Vector2
	var axis_y: Vector2
	var origin: Vector2
	
	var depth: float
	var elevation: float
