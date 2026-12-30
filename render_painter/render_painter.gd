extends Node

const MAX_SPRITES: int = 100

var buffer := PackedByteArray()
var sprites: Array[SpriteData] = []
var slot_meshes: PackedInt32Array

var capacity: int = MAX_SPRITES
var free_slots: Array[int] = []

var texture_pool: TexturePool
var mesh_sources: Array[MeshSource] = []

var _stride: int

func _init() -> void:
	sprites.resize(capacity)
	for slot_index: int in capacity:
		sprites[slot_index] = SpriteData.new()
		
	_stride = sprites[0].get_stride()
	buffer.resize(capacity * _stride)
	slot_meshes.resize(capacity)
	slot_meshes.fill(-1)
	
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
	var source: MeshSource = node.get_mesh_source()
	var mesh_index: int = mesh_sources.find(source) if source else -1
	if source and mesh_index < 0:
		push_error("MeshSource %s не найден в RenderConfig.mesh_sources" % source.resource_path)
	slot_meshes[slot] = mesh_index
	
	node.fill_data(data, texture_pool)
	data.write_to(buffer, slot * _stride)

func remove_node(node: NodeRD) -> void:
	if node.id < 0:
		return
	
	var slot: int = node.id
	var offset: int = slot * _stride
	
	for i: int in range(offset, offset + _stride):
		buffer[i] = 0
	slot_meshes[slot] = -1
		
	free_slots.append(slot)
