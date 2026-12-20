extends SceneTree

const TILE_SIZE := Vector2i(256, 128)
const COLUMN_COUNT := 6
const ROAD_COUNT := 66
const GALLERY_COUNT := 69

func _initialize() -> void:
	var road_dir := OS.get_environment("MENU_ROAD_CAPTURE_DIR")
	var extra_dir := OS.get_environment("MENU_EXTRA_CAPTURE_DIR")
	var output := OS.get_environment("MENU_ATLAS_OUT")
	assert(not road_dir.is_empty() and not extra_dir.is_empty() and not output.is_empty())
	var atlas := Image.create(COLUMN_COUNT * TILE_SIZE.x, 12 * TILE_SIZE.y, false, Image.FORMAT_RGBA8)
	atlas.fill(Color.TRANSPARENT)
	for index in GALLERY_COUNT:
		var path := road_dir.path_join("vehicle-%02d.png" % index) if index < ROAD_COUNT else extra_dir.path_join("%d.png" % index)
		var picture := Image.load_from_file(path)
		assert(picture != null and picture.get_size() == TILE_SIZE, "Invalid gallery capture: " + path)
		picture.convert(Image.FORMAT_RGBA8)
		atlas.blit_rect(picture, Rect2i(Vector2i.ZERO, TILE_SIZE), Vector2i(index % COLUMN_COUNT, index / COLUMN_COUNT) * TILE_SIZE)
	assert(atlas.save_png(output) == OK)
	print("Built 69-location menu atlas: ", output)
	quit()
