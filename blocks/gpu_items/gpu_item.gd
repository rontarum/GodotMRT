@abstract
class_name GPUItem extends RefCounted

var rid: RID

@warning_ignore("unused_private_class_variable")
var _rd: RenderingDevice


@abstract
func is_valid() -> bool

func free_rid() -> void:
	if is_valid():
		_rd.free_rid(rid)
		rid = RID()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		if rid.is_valid():
			push_error("%s: RID ещё жив, кто-то забыл освободить" % self)

func _to_string() -> String:
	var script: Script = get_script()
	return script.get_global_name()
