extends Camera2D

func _physics_process(delta: float) -> void:
	var axis: Vector2 = Vector2(Input.get_axis(&"ui_left", &"ui_right"), Input.get_axis(&"ui_up", &"ui_down"))
	if axis != Vector2.ZERO:
		global_position += axis * 100.0 * delta
