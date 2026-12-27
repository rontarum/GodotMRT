class_name MeshSource extends Resource

@export var positions: PackedVector2Array
@export var uvs: PackedVector2Array
@export var indices: PackedInt32Array

func get_vertex_count() -> int:
	return positions.size()

func get_index_count() -> int:
	return indices.size()

func get_anchor_position() -> Vector2:
	if positions.is_empty():
		return Vector2.ZERO
		
	var min_x: float = positions[0].x
	var max_x: float = positions[0].x
	var max_y: float = positions[0].y
	
	for point: Vector2 in positions:
		min_x = minf(min_x, point.x)
		max_x = maxf(max_x, point.x)
		max_y = maxf(max_y, point.y)
		
	return Vector2((min_x + max_x) * 0.5, max_y)

func is_valid() -> bool:
	return _uvs_is_valid() and _indices_is_valid()

func _uvs_is_valid() -> bool:
	return uvs.size() == positions.size()

func _indices_is_valid() -> bool:
	return indices.size() % 3 == 0
