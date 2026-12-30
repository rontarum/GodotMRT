class_name Std430Struct extends RefCounted

const _TYPE_INFO: Dictionary[Variant.Type, Dictionary] = {
	TYPE_FLOAT:   { size = 4,  align = 4  },
	TYPE_VECTOR2: { size = 8,  align = 8  },
	TYPE_VECTOR4: { size = 16, align = 16 },
	TYPE_COLOR:   { size = 16, align = 16 },
	TYPE_RECT2:   { size = 16, align = 16 },
}

var _fields: Array[Dictionary] = []
var _stride: int

func _init() -> void:
	var offset := 0
	var max_align := 4
	var fields: Array[Dictionary] = []
	
	var script: Script = get_script()
	for prop: Dictionary in script.get_script_property_list():
		if not (prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		if String(prop.name).begins_with("_"):
			continue
			
		var info := _type_info(prop.type)
		offset = _align_up(offset, info.align)
		
		fields.append({
			name = prop.name,
			type = prop.type,
			offset = offset,
		})
		
		offset += info.size
		max_align = maxi(max_align, info.align)
		
	_fields = fields
	_stride = _align_up(offset, max_align)

func get_stride() -> int:
	return _stride

func to_bytes() -> PackedByteArray:
	var bytes := PackedByteArray()
	bytes.resize(_stride)
	write_to(bytes, 0)
	return bytes

func write_to(buffer: PackedByteArray, base_offset: int) -> void:
	for i in range(base_offset, base_offset + _stride):
		buffer[i] = 0
		
	for field in _fields:
		var value: Variant = get(field.name)
		var pos: int = base_offset + field.offset
		
		match field.type:
			TYPE_FLOAT:
				buffer.encode_float(pos, value)
			TYPE_VECTOR2:
				buffer.encode_float(pos, value.x)
				buffer.encode_float(pos + 4, value.y)
			TYPE_VECTOR4:
				buffer.encode_float(pos, value.x)
				buffer.encode_float(pos + 4, value.y)
				buffer.encode_float(pos + 8, value.z)
				buffer.encode_float(pos + 12, value.w)
			TYPE_COLOR:
				buffer.encode_float(pos, value.r)
				buffer.encode_float(pos + 4, value.g)
				buffer.encode_float(pos + 8, value.b)
				buffer.encode_float(pos + 12, value.a)
			TYPE_RECT2:
				buffer.encode_float(pos, value.position.x)
				buffer.encode_float(pos + 4, value.position.y)
				buffer.encode_float(pos + 8, value.size.x)
				buffer.encode_float(pos + 12, value.size.y)
			_: 
				push_error("Неподдерживаемый тип поля: %s" % field.type)
				return

func _type_info(type: Variant.Type) -> Dictionary:
	if not _TYPE_INFO.has(type):
		push_error("Неподдерживаемый тип поля: %s" % type)
		return {}
	return _TYPE_INFO[type]

func _align_up(offset: int, align: int) -> int:
	return (offset + align - 1) / align * align
