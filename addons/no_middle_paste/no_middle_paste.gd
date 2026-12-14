@tool
extends EditorPlugin


func _enter_tree() -> void:
	get_tree().node_added.connect(_disable_paste)
	_disable_recursive(get_tree().root)


func _exit_tree() -> void:
	get_tree().node_added.disconnect(_disable_paste)

func _disable_recursive(node: Node) -> void:
	_disable_paste(node)
	for child in node.get_children(true):
		_disable_recursive(child)

func _disable_paste(node: Node) -> void:
	if node is LineEdit or node is TextEdit:
		node.middle_mouse_paste_enabled = false
