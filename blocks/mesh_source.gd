class_name MeshSource extends Resource

@export var positions: PackedVector2Array
@export var uvs: PackedVector2Array
@export var indices: PackedInt32Array

func get_vertex_count() -> int:
	return positions.size()

func get_index_count() -> int:
	return indices.size()

func is_valid() -> bool:
	return _uvs_is_valid() and _indices_is_valid()

func _uvs_is_valid() -> bool:
	return uvs.size() == positions.size()

func _indices_is_valid() -> bool:
	return indices.size() % 3 == 0
