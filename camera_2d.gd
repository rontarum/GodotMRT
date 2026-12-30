extends Camera2D

var is_freeze := false

func _process(_delta: float) -> void:
	if is_freeze:
		return
		
	var mouse := get_local_mouse_position()
	position = mouse

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept"):
		is_freeze = !is_freeze
