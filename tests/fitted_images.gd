extends SceneTree
## Check every embedded map and mip level against the serial image path.
## Run with HARBORTOWN_VEHICLE_BODIES=res://vehicle_bodies in the editor.

const Catalog := preload("res://scripts/vehicle_body_catalog.gd")
const Maps := preload("res://scripts/fitted_images.gd")
const Loader := preload("res://scripts/local_vehicle_bodies.gd")


func _initialize() -> void:
	run.call_deferred()


func check(path: String, parked: bool) -> int:
	var state := GLTFState.new()
	if parked:
		state.set_meta(&"parking_textures", true)
	var document := GLTFDocument.new()
	assert(document.append_from_file(path, state) == OK)
	var textures := state.get_images()
	var views := state.get_buffer_views()
	var descriptors: Array = state.json.get("images", [])
	assert(textures.size() == descriptors.size())
	if not textures.is_empty():
		assert(state.has_meta(Maps.PENDING) and state.get_meta(Maps.PENDING).is_empty())
	for i in textures.size():
		var view := views[int(descriptors[i].bufferView)]
		var bytes := state.glb_data.slice(view.byte_offset, view.byte_offset + view.byte_length)
		var reference := Image.new()
		if descriptors[i].mimeType == "image/jpeg":
			assert(reference.load_jpg_from_buffer(bytes) == OK)
		else:
			assert(reference.load_png_from_buffer(bytes) == OK)
		while parked and maxi(reference.get_width(), reference.get_height()) > 1024:
			reference.shrink_x2()
		assert(reference.generate_mipmaps() == OK)
		var actual := textures[i].get_image()
		assert(actual.get_size() == reference.get_size() and actual.get_format() == reference.get_format(), path)
		assert(actual.has_mipmaps() and actual.get_data() == reference.get_data(), "%s map %d" % [path, i])
	return textures.size()


func check_mismatched_map() -> void:
	var state := GLTFState.new()
	var original := Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
	original.fill(Color.RED)
	var stale := Maps.Map.new()
	stale.mime = "image/png"
	stale.bytes = original.save_png_to_buffer()
	assert(Maps.decode(stale.bytes, stale.mime, stale.image, false) == OK)
	stale.result = OK
	var pending: Array[Maps.Map] = [stale]
	state.set_meta(Maps.PENDING, pending)
	original.fill(Color.BLUE)
	var actual := Image.new()
	assert(Maps.parse(state, original.save_png_to_buffer(), "image/png", actual) == OK)
	assert(actual.has_mipmaps() and actual.get_pixel(0, 0) == Color.BLUE)
	assert(pending.is_empty())


func run() -> void:
	check_mismatched_map()
	assert(Catalog.directory() == Catalog.ROOT)
	var extension := Loader.ParkingImages.new()
	GLTFDocument.register_gltf_document_extension(extension)
	var total := 0
	for path in Catalog.files():
		if path.get_extension() == "glb":
			var maps := check(path, false)
			assert(check(path, true) == maps)
			total += maps
			print("MAPS ", path, " ", maps)
			await process_frame
	GLTFDocument.unregister_gltf_document_extension(extension)
	assert(total > 0)
	print("Verified ", total, " maps at driving and parking resolutions.")
	quit()
