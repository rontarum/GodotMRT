class_name UniformSampler extends RefCounted

var rid: RID

var _rd := RenderingServer.get_rendering_device()

func _init(filter := RenderingDevice.SAMPLER_FILTER_NEAREST, repeat := RenderingDevice.SamplerRepeatMode.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE) -> void:
	var state := RDSamplerState.new()
	state.min_filter = filter
	state.mag_filter = filter
	state.repeat_u = repeat
	state.repeat_v = repeat
	state.repeat_w = repeat
	
	rid = _rd.sampler_create(state)
	assert(rid.is_valid())

func free_rid() -> void:
	if rid.is_valid():
		_rd.free_rid(rid)
		rid = RID()
