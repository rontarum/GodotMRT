class_name GPUSampler extends GPUItem

func create(rd: RenderingDevice, filter := RenderingDevice.SamplerFilter.SAMPLER_FILTER_NEAREST, repeat := RenderingDevice.SamplerRepeatMode.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE) -> void:
	_rd = rd
	free_rid()
	
	var state := RDSamplerState.new()
	state.min_filter = filter
	state.mag_filter = filter
	state.repeat_u = repeat
	state.repeat_v = repeat
	state.repeat_w = repeat
	
	rid = _rd.sampler_create(state)

func free_rid() -> void:
	if rid.is_valid():
		_free_rid()
