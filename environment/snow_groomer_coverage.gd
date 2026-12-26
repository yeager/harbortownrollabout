extends RefCounted
## Compact, persistent groomed-snow coverage on a half-metre grid.

const WIDTH := 44
const HEIGHT := 24
const CELL := .5
const COUNT := WIDTH * HEIGHT
const HALF := Vector2(WIDTH, HEIGHT) * CELL * .5
const PACKED_SIZE := COUNT / 8
const GOAL := .90

var pixels := PackedByteArray()
var directions := PackedByteArray()
var texture_data := PackedByteArray()
var covered := 0
var revision := 0

func _init() -> void:
	pixels.resize(COUNT)
	pixels.fill(0)
	directions.resize(COUNT)
	directions.fill(0)
	texture_data.resize(COUNT * 2)
	texture_data.fill(0)

func stamp(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	var polygon := PackedVector2Array([a,b,d,c])
	for point in polygon:
		if not point.is_finite(): return
	if a.distance_to(c) > 2 or b.distance_to(d) > 2 or a.distance_to(b) > 4.3: return
	var low := a
	var high := a
	for point in polygon:
		low = low.min(point)
		high = high.max(point)
	var first := Vector2i((low + HALF) / CELL)
	var last := Vector2i((high + HALF) / CELL)
	var changed := false
	var width := b - a
	var angle := fposmod(atan2(width.y,width.x),PI)
	var direction := roundi(angle / PI * 8) % 8
	for row in range(clampi(first.y,0,HEIGHT-1),clampi(last.y,0,HEIGHT-1)+1):
		for col in range(clampi(first.x,0,WIDTH-1),clampi(last.x,0,WIDTH-1)+1):
			var index := row * WIDTH + col
			var encoded := roundi(direction * 255.0 / 8.0)
			if pixels[index] != 0 and directions[index] == encoded: continue
			var point := Vector2((col+.5)*CELL,(row+.5)*CELL) - HALF
			if Geometry2D.is_point_in_polygon(point,polygon):
				if pixels[index] == 0: covered += 1
				pixels[index] = 255
				directions[index] = encoded
				texture_data[index*2] = 255
				texture_data[index*2+1] = encoded
				changed = true
	if changed: revision += 1

func fraction() -> float:
	return float(covered) / COUNT

func image() -> Image:
	return Image.create_from_data(WIDTH,HEIGHT,false,Image.FORMAT_RG8,texture_data)

func checkpoint() -> Dictionary:
	var bits := PackedByteArray()
	bits.resize(PACKED_SIZE)
	bits.fill(0)
	for index in COUNT:
		if pixels[index] != 0: bits[index / 8] |= 1 << (index % 8)
	return {"version":1,"bits":Marshalls.raw_to_base64(bits),"directions":Marshalls.raw_to_base64(directions)}

func restore(saved: Variant) -> bool:
	if not saved is Dictionary or saved.get("version") != 1 or not saved.get("bits") is String: return false
	var bits := Marshalls.base64_to_raw(saved.bits)
	if bits.size() != PACKED_SIZE or not saved.get("directions") is String: return false
	var restored_directions := Marshalls.base64_to_raw(saved.directions)
	if restored_directions.size() != COUNT: return false
	directions = restored_directions
	covered = 0
	for index in COUNT:
		pixels[index] = 255 if bits[index / 8] & (1 << (index % 8)) else 0
		if pixels[index] != 0: covered += 1
		texture_data[index*2] = pixels[index]
		texture_data[index*2+1] = directions[index]
	revision += 1
	return true
