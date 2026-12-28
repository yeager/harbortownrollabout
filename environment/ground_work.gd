extends RefCounted
## One texel per quarter metre. Both tools stamp in world coordinates.
const DENSITY := 4
const WINTER_TILE_SIZE := 32
const PICNIC_MEADOW := Rect2(-28,52,8,6)
var meadow_pixels := 0
var mown_pixels := 0
var area: Rect2
var image: Image
var texture: ImageTexture
var grass_surfaces: Array[ShaderMaterial] = []
var winter_surfaces: Array[ShaderMaterial] = []
var winter_map_active := false
var worked_pixels := Rect2i()
var mown_region := Rect2i()
var uploaded_region := Rect2i()
var work_map_active := false
var has_ploughed := false
var plough_revision := 0
var has_gritted := false
var winter_tiles := {}
var dirty := false
var upload_time := 0.0

func _init(bounds: Rect2) -> void:
	area = bounds
	image = Image.create_empty(int(bounds.size.x)*DENSITY, int(bounds.size.y)*DENSITY, false, Image.FORMAT_RGB8)
	texture = ImageTexture.create_from_image(Image.create_empty(1, 1, false, Image.FORMAT_RGB8))

func attach(surface: ShaderMaterial, reads_mowing := false) -> void:
	# Only grass reads the green channel. All surfaces can read winter work.
	var surfaces := grass_surfaces if reads_mowing else winter_surfaces
	surfaces.append(surface)
	var active := work_map_active if reads_mowing else winter_map_active
	surface.set_shader_parameter("work_map_active", active)
	surface.set_shader_parameter("work_map", texture)
	surface.set_shader_parameter("work_limits", Vector4(area.position.x, area.position.y, area.end.x, area.end.y))
	if active:
		surface.set_shader_parameter("work_bounds", _uploaded_world_bounds())

func sweep(start: Transform3D, finish: Transform3D, left: Vector3, right: Vector3, mowing: bool, gritting := false) -> bool:
	var travel := maxf((start * left).distance_to(finish * left), (start * right).distance_to(finish * right))
	var steps := maxi(1, ceili(travel*DENSITY*2))
	var samples := maxi(1, ceili(left.distance_to(right)*DENSITY*2))
	var last_winter_tile := Vector2i(-1, -1)
	var last_pixel := Vector2i(-1, -1)
	var first_changed := image.get_size()
	var last_changed := Vector2i.ZERO
	var changed := false
	for i in range(steps+1):
		var pose := start.interpolate_with(finish,float(i)/steps)
		for j in range(samples+1):
			var point := pose * left.lerp(right,float(j)/samples)
			var flat := Vector2(point.x,point.z)
			if not area.has_point(flat):
				continue
			var p := Vector2i((flat-area.position)*DENSITY)
			if p == last_pixel:
				continue
			last_pixel = p
			var colour := image.get_pixelv(p)
			if mowing:
				if colour.g == 1.0: continue
				colour.g = 1.0
				mown_pixels += 1
				if PICNIC_MEADOW.has_point(flat): meadow_pixels += 1
			elif gritting:
				if colour.b == 1.0: continue
				colour.b = 1.0
				has_gritted = true
			else:
				if colour.r == 1.0: continue
				colour.r = 1.0
				has_ploughed = true
			if not mowing:
				@warning_ignore("integer_division")
				var tile := p / WINTER_TILE_SIZE
				if tile != last_winter_tile:
					winter_tiles[tile] = true
					last_winter_tile = tile
			image.set_pixelv(p,colour)
			first_changed = first_changed.min(p)
			last_changed = last_changed.max(p)
			changed = true
	if changed:
		var region := Rect2i(first_changed, last_changed - first_changed + Vector2i.ONE)
		worked_pixels = worked_pixels.merge(region) if worked_pixels.has_area() else region
		if mowing:
			mown_region = mown_region.merge(region) if mown_region.has_area() else region
		elif not gritting:
			plough_revision += 1
		dirty = true
	return changed

func save_meadow() -> PackedByteArray:
	var meadow := Rect2i((PICNIC_MEADOW.position - area.position) * DENSITY, PICNIC_MEADOW.size * DENSITY)
	return _save_channel_mask(meadow, 1)

func restore_meadow(saved: PackedByteArray) -> void:
	var meadow := Rect2i((PICNIC_MEADOW.position - area.position) * DENSITY, PICNIC_MEADOW.size * DENSITY)
	var restore_cut := saved.size() == meadow.size.x * meadow.size.y
	if not restore_cut and meadow_pixels == 0:
		return
	mown_pixels -= meadow_pixels
	meadow_pixels = 0
	var first := meadow.end
	var last := meadow.position
	for y in meadow.size.y:
		for x in meadow.size.x:
			var point := meadow.position + Vector2i(x, y)
			var colour := image.get_pixelv(point)
			var cut := restore_cut and saved[y * meadow.size.x + x] != 0
			colour.g = 1.0 if cut else 0.0
			image.set_pixelv(point, colour)
			if cut:
				meadow_pixels += 1
				first = first.min(point)
				last = last.max(point)
	mown_pixels += meadow_pixels
	if meadow_pixels > 0:
		var clipped := Rect2i(first, last - first + Vector2i.ONE)
		worked_pixels = worked_pixels.merge(clipped) if worked_pixels.has_area() else clipped
		mown_region = mown_region.merge(clipped) if mown_region.has_area() else clipped
	elif mown_pixels == 0:
		mown_region = Rect2i()
	dirty = true

func save_snow(bounds: Rect2) -> PackedByteArray:
	if not has_ploughed:
		return PackedByteArray()
	var region := Rect2i((bounds.position - area.position) * DENSITY, bounds.size * DENSITY)
	return _save_channel_mask(region, 0)

func _save_channel_mask(region: Rect2i, channel: int) -> PackedByteArray:
	var pixels := PackedByteArray()
	if not region.has_area():
		return pixels
	var rgb := image.get_region(region).get_data()
	pixels.resize(region.get_area())
	for index in pixels.size():
		pixels[index] = int(rgb[index * 3 + channel] >= 128)
	return pixels

func restore_snow(bounds: Rect2, pixels: PackedByteArray) -> void:
	var region := Rect2i((bounds.position - area.position) * DENSITY, bounds.size * DENSITY)
	if pixels.size() != region.size.x * region.size.y:
		return
	var first := region.end
	var last := region.position
	var restored := false
	for y in region.size.y:
		for x in region.size.x:
			if pixels[y * region.size.x + x] != 1:
				continue
			var point := region.position + Vector2i(x, y)
			var colour := image.get_pixelv(point)
			colour.r = 1.0
			image.set_pixelv(point, colour)
			@warning_ignore("integer_division")
			winter_tiles[point / WINTER_TILE_SIZE] = true
			first = first.min(point)
			last = last.max(point)
			restored = true
	if restored:
		var cleared := Rect2i(first, last - first + Vector2i.ONE)
		worked_pixels = worked_pixels.merge(cleared) if worked_pixels.has_area() else cleared
		has_ploughed = true
		plough_revision += 1
		dirty = true

func refill_snow(bounds: Rect2) -> void:
	if not has_ploughed:
		return
	var overlap := bounds.intersection(area)
	if not overlap.has_area():
		return
	var start := Vector2i(((overlap.position - area.position) * DENSITY).floor())
	var end := Vector2i(((overlap.end - area.position) * DENSITY).ceil())
	var changed := false
	for y in range(start.y, end.y):
		for x in range(start.x, end.x):
			var colour := image.get_pixel(x, y)
			if colour.r > 0.0:
				colour.r = 0.0
				image.set_pixel(x, y, colour)
				changed = true
	if changed:
		dirty = true
		plough_revision += 1

func cleared_at(point: Vector3) -> bool:
	var flat := Vector2(point.x,point.z)
	return has_ploughed and area.has_point(flat) and image.get_pixelv(Vector2i((flat-area.position)*DENSITY)).r > .5

func gritted_at(point: Vector3) -> bool:
	var flat := Vector2(point.x,point.z)
	return has_gritted and area.has_point(flat) and image.get_pixelv(Vector2i((flat-area.position)*DENSITY)).b > .5

func winter_coverage_at(point: Vector3) -> Vector2:
	var flat := Vector2(point.x, point.z)
	if not area.has_point(flat):
		return Vector2.ZERO
	var work := image.get_pixelv(Vector2i((flat - area.position) * DENSITY))
	return Vector2(work.r if has_ploughed else 0.0, work.b if has_gritted else 0.0)

func _clear_winter_tiles() -> void:
	var size := image.get_size()
	var first := size
	var last := Vector2i.ZERO
	for tile: Vector2i in winter_tiles:
		var from := tile * WINTER_TILE_SIZE
		first = first.min(from)
		last = last.max((from + Vector2i.ONE * WINTER_TILE_SIZE).min(size))
	var bounds := Rect2i(first, last - first)
	var use_patch := bounds.get_area() * 2 < size.x * size.y
	if not use_patch:
		bounds = Rect2i(Vector2i.ZERO, size)
	var patch := image.get_region(bounds) if use_patch else image
	var data := patch.get_data()
	var stride := bounds.size.x * 3
	# Clear snow and grit while preserving the green mowing channel.
	for tile: Vector2i in winter_tiles:
		var start := tile * WINTER_TILE_SIZE - bounds.position
		var end := (start + Vector2i.ONE * WINTER_TILE_SIZE).min(bounds.size)
		for y in range(start.y, end.y):
			var row := y * stride
			for i in range(row + start.x * 3, row + end.x * 3, 3):
				data[i] = 0
				data[i + 2] = 0
	patch.set_data(bounds.size.x, bounds.size.y, false, Image.FORMAT_RGB8, data)
	if use_patch:
		image.blit_rect(patch, Rect2i(Vector2i.ZERO, bounds.size), bounds.position)
	winter_tiles.clear()

func _uploaded_world_bounds() -> Vector4:
	var origin := area.position + Vector2(uploaded_region.position) / DENSITY
	var size := Vector2(uploaded_region.size) / DENSITY
	return Vector4(origin.x, origin.y, size.x, size.y)

func _upload_work_region() -> void:
	var image_bounds := Rect2i(Vector2i.ZERO, image.get_size())
	var region := image_bounds
	if worked_pixels.has_area():
		# Keep one texel of padding for bilinear filtering, then round to tile boundaries.
		var padded := worked_pixels.grow(1)
		var start := Vector2i((Vector2(padded.position) / WINTER_TILE_SIZE).floor()) * WINTER_TILE_SIZE
		var end := Vector2i((Vector2(padded.end) / WINTER_TILE_SIZE).ceil()) * WINTER_TILE_SIZE
		region = Rect2i(start, end - start).intersection(image_bounds)
	var patch := image if region == image_bounds else image.get_region(region)
	if region == uploaded_region:
		texture.update(patch)
	else:
		texture.set_image(patch)
		uploaded_region = region

func _sync_surfaces(surfaces: Array[ShaderMaterial], active: bool, changed: bool, resized: bool) -> void:
	if not changed and not (active and resized):
		return
	var bounds := _uploaded_world_bounds()
	for surface in surfaces:
		if active:
			surface.set_shader_parameter("work_bounds", bounds)
		if changed:
			surface.set_shader_parameter("work_map_active", active)

func update(delta: float, snow: float) -> void:
	if snow <= .01 and (has_ploughed or has_gritted):
		_clear_winter_tiles()
		if has_ploughed:
			plough_revision += 1
		has_ploughed = false
		has_gritted = false
		worked_pixels = mown_region
		dirty = true
	upload_time -= delta
	if dirty and upload_time <= 0:
		var previous := uploaded_region
		var winter := has_ploughed or has_gritted
		var has_work := winter or mown_pixels > 0
		if has_work:
			_upload_work_region()
		else:
			worked_pixels = Rect2i()
			if uploaded_region.has_area():
				# Keep the resource bound to the materials and release its old allocation.
				texture.set_image(Image.create_empty(1, 1, false, Image.FORMAT_RGB8))
				uploaded_region = Rect2i()
		# A plough can start inside an already uploaded meadow tile.
		_sync_surfaces(grass_surfaces, has_work, work_map_active != has_work, previous != uploaded_region)
		_sync_surfaces(winter_surfaces, winter, winter_map_active != winter, previous != uploaded_region)
		work_map_active = has_work
		winter_map_active = winter
		dirty = false
		upload_time = .10
