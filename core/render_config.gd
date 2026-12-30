class_name RenderConfig extends Resource

@export var gbuffer_setup: GBufferSetup

@export var geometry_pass_setup: RenderPassSetup

@export var preview_pass_setup: RenderPassSetup
@export var preview_target: RenderTarget

@export var textures: Array[Texture2D]
@export var mesh_sources: Array[MeshSource]
