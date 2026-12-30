extends Node

const MAX_SPRITES: int = 100

var buffer := PackedByteArray()
var sprites: Array[SpriteData] = []

var capacity: int = MAX_SPRITES
var free_slots: Array[int] = []

var texture_pool: TexturePool

var _stride: int

func _init() -> void:
	sprites.resize(capacity)
	for slot_index: int in capacity:
		sprites[slot_index] = SpriteData.new()
		
	_stride = sprites[0].get_stride()
	buffer.resize(capacity * _stride)
	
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
	var data: SpriteData = sprites[slot]
	
	data.color = node.modulate
	
	var t := node.global_transform
	data.axis_x = t.x
	data.axis_y = t.y
	data.origin = t.origin
	
	data.is_flat = 1.0 if node.is_flat else 0.0
	data.elevation = node.elevation
	
	data.anchor = node.global_anchor
	data.offset = node.offset
	
	data.write_to(buffer, slot * _stride)

func remove_node(node: NodeRD) -> void:
	if node.id < 0:
		return
	
	var slot: int = node.id
	var offset: int = slot * _stride
	
	for i: int in range(offset, offset + _stride):
		buffer[i] = 0
		
	free_slots.append(slot)
