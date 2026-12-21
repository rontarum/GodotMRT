class_name BlendStateAttachment extends Resource

enum BlendMode { DEFAULT, MIX, ADD, MULTIPLY, SUBTRACT, PREMUL_ALPHA }
enum ClearColorType { ZERO, NORMAL, VELOCITY }

@export var blend_mode := BlendMode.DEFAULT
@export var clear_color_type := ClearColorType.ZERO

func create() -> RDPipelineColorBlendStateAttachment:
	var attachment := RDPipelineColorBlendStateAttachment.new()
	
	match blend_mode:
		BlendMode.DEFAULT:
			attachment.enable_blend = false
		BlendMode.MIX:
			attachment.enable_blend = true
			attachment.color_blend_op = RenderingDevice.BLEND_OP_ADD
			attachment.src_color_blend_factor = RenderingDevice.BLEND_FACTOR_SRC_ALPHA
			attachment.dst_color_blend_factor = RenderingDevice.BLEND_FACTOR_ONE_MINUS_SRC_ALPHA
			attachment.alpha_blend_op = RenderingDevice.BLEND_OP_ADD
			attachment.src_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_ONE
			attachment.dst_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_ONE_MINUS_SRC_ALPHA
		BlendMode.ADD:
			attachment.enable_blend = true
			attachment.alpha_blend_op = RenderingDevice.BLEND_OP_ADD
			attachment.color_blend_op = RenderingDevice.BLEND_OP_ADD
			attachment.src_color_blend_factor = RenderingDevice.BLEND_FACTOR_SRC_ALPHA
			attachment.dst_color_blend_factor = RenderingDevice.BLEND_FACTOR_ONE
			attachment.src_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_SRC_ALPHA
			attachment.dst_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_ONE
		BlendMode.MULTIPLY:
			attachment.enable_blend = true
			attachment.alpha_blend_op = RenderingDevice.BLEND_OP_ADD
			attachment.color_blend_op = RenderingDevice.BLEND_OP_ADD
			attachment.src_color_blend_factor = RenderingDevice.BLEND_FACTOR_DST_COLOR
			attachment.dst_color_blend_factor = RenderingDevice.BLEND_FACTOR_ZERO
			attachment.src_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_DST_ALPHA
			attachment.dst_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_ZERO
		BlendMode.SUBTRACT:
			attachment.enable_blend = true
			attachment.alpha_blend_op = RenderingDevice.BLEND_OP_REVERSE_SUBTRACT
			attachment.color_blend_op = RenderingDevice.BLEND_OP_REVERSE_SUBTRACT
			attachment.src_color_blend_factor = RenderingDevice.BLEND_FACTOR_SRC_ALPHA
			attachment.dst_color_blend_factor = RenderingDevice.BLEND_FACTOR_ONE
			attachment.src_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_SRC_ALPHA
			attachment.dst_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_ONE
		BlendMode.PREMUL_ALPHA:
			attachment.enable_blend = true
			attachment.alpha_blend_op = RenderingDevice.BLEND_OP_ADD
			attachment.color_blend_op = RenderingDevice.BLEND_OP_ADD
			attachment.src_color_blend_factor = RenderingDevice.BLEND_FACTOR_ONE
			attachment.dst_color_blend_factor = RenderingDevice.BLEND_FACTOR_ONE_MINUS_SRC_ALPHA
			attachment.src_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_ONE
			attachment.dst_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_ONE_MINUS_SRC_ALPHA
		
	return attachment

func get_clear_color() -> Color:
	match clear_color_type:
		ClearColorType.ZERO:
			return Color(0.0, 0.0, 0.0, 0.0)
		ClearColorType.NORMAL:
			return Color(0.5, 0.5, 1.0, 1.0)
		ClearColorType.VELOCITY:
			return Color(0.5, 0.5, 0.0, 1.0)
	return Color.WHITE
