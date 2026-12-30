class_name TexturePool extends RefCounted

var sprite_region_list: Dictionary[Texture2D, Rect2]
var pool_size: Vector2

var gpu_sampler := GPUSampler.new()
var gpu_texture := GPUTexture.new()

var _atlas_data: PackedByteArray

func prepare(textures: Array[Texture2D], sheet_size: Vector2i) -> void:
	pool_size = Vector2(sheet_size)
	
	var texture_count: int = textures.size()
	var images: Array[Image] = []
	images.resize(texture_count)
	
	for i: int in texture_count:
		var img := textures[i].get_image()
		images[i] = img
		
	var result: AtlasPacker.Result = AtlasPacker.pack(images, sheet_size)
	if not result:
		push_error("AtlasPacker.Result is null")
		return
		
	for i: int in texture_count:
		sprite_region_list.set(textures[i], result.rects[i])
		
	_atlas_data = result.image.get_data()

func create(rd: RenderingDevice) -> void:
	if _atlas_data.is_empty():
		push_error("TexturePool: prepare() не был вызван или атлас не упакован")
		return
		
	gpu_sampler.create(rd)
	gpu_texture.create(
		rd, Vector2i(pool_size), RenderingDevice.DataFormat.DATA_FORMAT_R8G8B8A8_UNORM, RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT, [_atlas_data]
	)
	_atlas_data = PackedByteArray()


func get_sprite_uv(atlas: Texture2D, sprite_region: Rect2) -> Rect2:
	if not sprite_region_list.has(atlas):
		push_error("No atlas %s in sprite_region_list" % atlas)
		
	var sheet_rect: Rect2 = sprite_region_list.get(atlas)
	var atlas_size := atlas.get_size()
	
	var norm_position := sprite_region.position / atlas_size
	var norm_size := sprite_region.size / atlas_size
	
	var uv := Rect2()
	uv.position = (sheet_rect.position + norm_position * sheet_rect.size) / pool_size
	uv.size = (sheet_rect.size * norm_size) / pool_size
	
	return uv


func free_rid() -> void:
	gpu_texture.free_rid()
	gpu_sampler.free_rid()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		if gpu_texture.is_valid() or gpu_sampler.is_valid():
			push_error("TexturePool: RID ещё жив, кто-то забыл освободить")
