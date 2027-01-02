extends RefCounted
## Decode embedded maps concurrently. Only the importer touches GLTFState or creates textures.

const PENDING := &"fitted_pending_maps"


class Map:
	var bytes: PackedByteArray
	var mime: String
	var image := Image.new()
	var result := FAILED


static func decode(bytes: PackedByteArray, mime: String, image: Image, parked: bool) -> Error:
	var result := image.load_jpg_from_buffer(bytes) if mime == "image/jpeg" else image.load_png_from_buffer(bytes)
	if result != OK:
		return result
	while parked and maxi(image.get_width(), image.get_height()) > 1024:
		image.shrink_x2()
	return image.generate_mipmaps()


static func parse(state: GLTFState, bytes: PackedByteArray, mime: String, image: Image) -> Error:
	if mime not in ["image/jpeg", "image/png"]:
		return OK
	var parked := state.has_meta(&"parking_textures")
	if state.has_meta(PENDING):
		var pending: Array[Map] = state.get_meta(PENDING)
		if not pending.is_empty():
			var item: Map = pending.pop_front()
			if item.mime == mime and item.bytes == bytes and item.result == OK:
				image.copy_from(item.image)
				return OK
			pending.clear()
		return decode(bytes, mime, image, parked)

	# Start at most two other maps. Later callbacks consume the completed images.
	var maps: Array[Map] = []
	state.set_meta(PENDING, maps)
	var images: Array = state.json.get("images", [])
	var views := state.get_buffer_views()
	var blob := state.glb_data
	if OS.get_processor_count() >= 4 and not blob.is_empty():
		for i in range(1, mini(images.size(), 3)):
			var index := int(images[i].get("bufferView", -1))
			if index < 0 or index >= views.size() or images[i].get("mimeType") not in ["image/jpeg", "image/png"]:
				break
			var view := views[index]
			var end := view.byte_offset + view.byte_length
			if view.buffer != 0 or view.byte_offset < 0 or view.byte_length <= 0 or end > blob.size():
				break
			var item := Map.new()
			item.mime = images[i].mimeType
			item.bytes = blob.slice(view.byte_offset, end)
			maps.append(item)
	if maps.is_empty():
		return decode(bytes, mime, image, parked)
	var threads: Array[Thread] = []
	for item in maps:
		var thread := Thread.new()
		if thread.start(decode.bind(item.bytes, item.mime, item.image, parked)) != OK:
			break
		threads.append(thread)
	var result := decode(bytes, mime, image, parked)
	for i in threads.size():
		maps[i].result = threads[i].wait_to_finish()
	return result
