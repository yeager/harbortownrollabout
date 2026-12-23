extends RefCounted
## Fixed-resolution blade coverage for soil, sand, and winter work.

const WIDTH := 60
const HEIGHT := 24
const CELL := .5
const COUNT := WIDTH * HEIGHT
const PACKED_SIZE := COUNT / 8
const HALF := Vector2(WIDTH * CELL * .5, HEIGHT * CELL * .5)
const GOAL := .90

var earth := PackedByteArray()
var snow := PackedByteArray()
var earth_count := PackedInt32Array([0, 0])
var snow_count := 0
var revision := 0

func _init() -> void:
	earth.resize(COUNT)
	earth.fill(0)
	snow.resize(COUNT)
	snow.fill(0)

func stamp(before_left: Vector2, before_right: Vector2, after_left: Vector2, after_right: Vector2, winter: bool) -> int:
	var polygon := PackedVector2Array([before_left, before_right, after_right, after_left])
	for point in polygon:
		if not point.is_finite(): return 0
	if before_left.distance_to(after_left) > 2.0 or before_right.distance_to(after_right) > 2.0: return 0
	if before_left.distance_to(before_right) > 3.8 or after_left.distance_to(after_right) > 3.8: return 0
	var low := before_left
	var high := before_left
	for point in polygon:
		low = low.min(point)
		high = high.max(point)
	var first := Vector2i((low + HALF) / CELL)
	var last := Vector2i((high + HALF) / CELL)
	var changed := 0
	for row in range(clampi(first.y, 0, HEIGHT - 1), clampi(last.y, 0, HEIGHT - 1) + 1):
		for column in range(clampi(first.x, 0, WIDTH - 1), clampi(last.x, 0, WIDTH - 1) + 1):
			var point := Vector2((column + .5) * CELL, (row + .5) * CELL) - HALF
			if not Geometry2D.is_point_in_polygon(point, polygon): continue
			var index := row * WIDTH + column
			if winter:
				if snow[index] != 0: continue
				snow[index] = 255
				snow_count += 1
			else:
				if earth[index] != 0: continue
				earth[index] = 255
				earth_count[0 if column < WIDTH / 2 else 1] += 1
			changed += 1
	if changed > 0: revision += 1
	return changed

func fraction(winter: bool, side := -1) -> float:
	if winter: return float(snow_count) / COUNT
	if side < 0: return float(earth_count[0] + earth_count[1]) / COUNT
	return float(earth_count[side]) / (COUNT / 2)

func complete(winter: bool) -> bool:
	return fraction(true) >= GOAL if winter else fraction(false, 0) >= GOAL and fraction(false, 1) >= GOAL

func image(winter: bool) -> Image:
	return Image.create_from_data(WIDTH, HEIGHT, false, Image.FORMAT_R8, snow if winter else earth)

func checkpoint() -> Dictionary:
	return {"version": 1, "earth": _encode(earth), "snow": _encode(snow)}

func restore(saved: Variant) -> bool:
	if not saved is Dictionary or saved.get("version") != 1: return false
	var restored_earth := _decode(saved.get("earth"))
	var restored_snow := _decode(saved.get("snow"))
	if restored_earth.size() != COUNT or restored_snow.size() != COUNT: return false
	earth = restored_earth
	snow = restored_snow
	earth_count = PackedInt32Array([0, 0])
	snow_count = 0
	for index in COUNT:
		if earth[index] != 0: earth_count[0 if index % WIDTH < WIDTH / 2 else 1] += 1
		if snow[index] != 0: snow_count += 1
	revision += 1
	return true

func _encode(pixels: PackedByteArray) -> String:
	var bits := PackedByteArray()
	bits.resize(PACKED_SIZE)
	bits.fill(0)
	for index in COUNT:
		if pixels[index] != 0: bits[index / 8] |= 1 << (index % 8)
	return Marshalls.raw_to_base64(bits)

func _decode(encoded: Variant) -> PackedByteArray:
	if not encoded is String: return PackedByteArray()
	var bits := Marshalls.base64_to_raw(encoded)
	if bits.size() != PACKED_SIZE: return PackedByteArray()
	var pixels := PackedByteArray()
	pixels.resize(COUNT)
	for index in COUNT:
		pixels[index] = 255 if bits[index / 8] & (1 << (index % 8)) else 0
	return pixels
