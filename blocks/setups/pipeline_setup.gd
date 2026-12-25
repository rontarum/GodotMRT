class_name PipelineSetup extends Resource

@export var primitive := RenderingDevice.RenderPrimitive.RENDER_PRIMITIVE_TRIANGLE_STRIPS

@export_group("Depth")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var enable_depth_test: bool = false
@export var enable_depth_write: bool = false
@export var depth_compare_operator := RenderingDevice.CompareOperator.COMPARE_OP_LESS_OR_EQUAL
@export_group("")
