extends RefCounted
## One texel per quarter metre. Both tools stamp in world coordinates.
const DENSITY := 4
const WINTER_TILE_SIZE := 32
const PICNIC_MEADOW := Rect2(-28,52,8,6)
var meadow_pixels := 0
var area: Rect2
var image: Image
var texture: ImageTexture
var has_ploughed := false
var has_gritted := false
var winter_tiles := {}
var dirty := false
var upload_time := 0.0

func _init(bounds: Rect2) -> void:
	area = bounds
	image = Image.create_empty(int(bounds.size.x)*DENSITY, int(bounds.size.y)*DENSITY, false, Image.FORMAT_RGB8)
	texture = ImageTexture.create_from_image(image)

func attach(surface: ShaderMaterial) -> void:
	surface.set_shader_parameter("work_map", texture)
	surface.set_shader_parameter("work_bounds", Vector4(area.position.x,area.position.y,area.size.x,area.size.y))

func sweep(start: Transform3D, finish: Transform3D, left: Vector3, right: Vector3, mowing: bool, gritting := false) -> bool:
	var travel := maxf((start * left).distance_to(finish * left), (start * right).distance_to(finish * right))
	var steps := maxi(1, ceili(travel*DENSITY*2))
	var samples := maxi(1, ceili(left.distance_to(right)*DENSITY*2))
	var last_winter_tile := Vector2i(-1, -1)
	var last_pixel := Vector2i(-1, -1)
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
			dirty = true
			changed = true
	return changed

func save_meadow() -> PackedByteArray:
	var meadow := Rect2i((PICNIC_MEADOW.position - area.position) * DENSITY, PICNIC_MEADOW.size * DENSITY)
	var pixels := PackedByteArray()
	pixels.resize(meadow.size.x * meadow.size.y)
	for y in meadow.size.y:
		for x in meadow.size.x:
			pixels[y * meadow.size.x + x] = int(image.get_pixelv(meadow.position + Vector2i(x, y)).g > .5)
	return pixels

func restore_meadow(saved: PackedByteArray) -> void:
	var meadow := Rect2i((PICNIC_MEADOW.position - area.position) * DENSITY, PICNIC_MEADOW.size * DENSITY)
	var restore_cut := saved.size() == meadow.size.x * meadow.size.y
	if not restore_cut and meadow_pixels == 0:
		return
	meadow_pixels = 0
	for y in meadow.size.y:
		for x in meadow.size.x:
			var point := meadow.position + Vector2i(x, y)
			var colour := image.get_pixelv(point)
			var cut := restore_cut and saved[y * meadow.size.x + x] != 0
			colour.g = 1.0 if cut else 0.0
			image.set_pixelv(point, colour)
			meadow_pixels += int(cut)
	dirty = true

func refill_snow(bounds: Rect2) -> void:
	if not has_ploughed:
		return
	var overlap := bounds.intersection(area)
	if not overlap.has_area():
		return
	var start := Vector2i(((overlap.position - area.position) * DENSITY).floor())
	var end := Vector2i(((overlap.end - area.position) * DENSITY).ceil())
	for y in range(start.y, end.y):
		for x in range(start.x, end.x):
			var colour := image.get_pixel(x, y)
			if colour.r > 0.0:
				colour.r = 0.0
				image.set_pixel(x, y, colour)
				dirty = true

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

func update(delta: float, snow: float) -> void:
	if snow <= .01 and (has_ploughed or has_gritted):
		# Preserve the green mowing channel when the snow melts.
		var data := image.get_data()
		var stride := image.get_width() * 3
		var image_size := image.get_size()
		for tile: Vector2i in winter_tiles:
			var start := tile * WINTER_TILE_SIZE
			var end := (start + Vector2i.ONE * WINTER_TILE_SIZE).min(image_size)
			for y in range(start.y, end.y):
				var row := y * stride
				for i in range(row + start.x * 3, row + end.x * 3, 3):
					data[i] = 0
					data[i+2] = 0
		winter_tiles.clear()
		image.set_data(image.get_width(),image.get_height(),false,Image.FORMAT_RGB8,data)
		has_ploughed = false
		has_gritted = false
		dirty = true
	upload_time -= delta
	if dirty and upload_time <= 0:
		texture.update(image)
		dirty = false
		upload_time = .10
