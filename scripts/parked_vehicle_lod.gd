extends RefCounted
## Keep original parked geometry nearby and merged geometry in the background.
## Visibility selects the representation; render layers remain owned by whole-car culling.
const FAR_DISTANCE := 50.0
const NEAR_DISTANCE := 45.0
var records: Array[Dictionary] = []

func add(car: Node3D, cache_path := "", separate_parts: Array[Node3D] = [], trace_startup := false) -> Vector2i:
	for record in records:
		if record.car == car:
			return Vector2i.ZERO
	if car.has_node("Batched park geometry"):
		return Vector2i.ZERO
	var layers_before := {}
	for part: MeshInstance3D in car.find_children("*", "MeshInstance3D", true, false):
		layers_before[part] = part.layers
	var count := preload("res://scripts/parked_vehicle_batch.gd").build(car, cache_path, separate_parts, trace_startup)
	if count.x == 0:
		return count
	var batch := car.get_node("Batched park geometry") as MeshInstance3D
	var originals: Array[MeshInstance3D] = []
	for part: MeshInstance3D in layers_before:
		if part.layers != layers_before[part]:
			assert(layers_before[part] == 1 and part.layers == 0)
			originals.append(part)
			part.layers = layers_before[part]
	assert(originals.size() == count.x)
	batch.hide()
	records.append({"car": car, "batch": batch, "originals": originals, "far": false})
	return count

func update(camera_position: Vector3) -> void:
	for record in records:
		var car: Node3D = record.car
		if not car.is_visible_in_tree():
			continue
		var distance_squared := car.global_position.distance_squared_to(camera_position)
		var far: bool = record.far
		if far and distance_squared <= NEAR_DISTANCE * NEAR_DISTANCE:
			far = false
		elif not far and distance_squared >= FAR_DISTANCE * FAR_DISTANCE:
			far = true
		if far == record.far:
			continue
		record.far = far
		record.batch.visible = far
		for part: MeshInstance3D in record.originals:
			part.visible = not far
