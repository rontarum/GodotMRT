extends Node

const MAX_SPRITES: int = 100
const STRIDE: int = 64

var anchor_local: Vector2
var buffer := PackedByteArray()

var capacity: int = MAX_SPRITES
var free_slots: Array[int] = []

func _init() -> void:
	buffer.resize(capacity * STRIDE)
	free_slots.resize(capacity)
	
	# В обратном порядке, чтобы pop_back() выдавал слоты 0, 1, 2...
	for slot_index: int in capacity:
		free_slots[slot_index] = capacity - 1 - slot_index

func add_node(node: NodeRD) -> int:
	assert(!free_slots.is_empty(), "Достигнут лимит инстансов: рост GPU-буфера пока не реализован")
	if free_slots.is_empty():
		return -1
		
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
	
	var t := node.global_transform
	buffer.encode_float(i + 16, t.x.x)
	buffer.encode_float(i + 20, t.x.y)
	buffer.encode_float(i + 24, t.y.x)
	buffer.encode_float(i + 28, t.y.y)
	buffer.encode_float(i + 32, t.origin.x)
	buffer.encode_float(i + 36, t.origin.y)
	
	buffer.encode_float(i + 40, 1.0 if node.is_flat else 0.0)
	buffer.encode_float(i + 44, node.elevation)
	
	var anchor_world: Vector2 = node.global_position + node.global_scale * (anchor_local + node.offset)
	buffer.encode_float(i + 48, anchor_world.x)
	buffer.encode_float(i + 52, anchor_world.y)
	
	buffer.encode_float(i + 56, node.offset.x)
	buffer.encode_float(i + 60, node.offset.y)

func remove_node(node: NodeRD) -> void:
	if node.id < 0:
		return
	
	var slot: int = node.id
	var offset: int = slot * STRIDE
	
	for i: int in range(offset, offset + STRIDE, 4):
		buffer.encode_float(i, 0.0)
		
	free_slots.append(slot)
