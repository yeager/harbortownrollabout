extends RefCounted
## Frozen pre-reuse turn search for differential testing only.
var game: Node3D
func _init(city: Node3D) -> void:game=city

func reference_depth(pose: Transform3D, half: Vector2, other: Transform3D, other_half: Vector2) -> float:
	var offset := pose.origin - other.origin
	var radius_bound := half.x + half.y + other_half.x + other_half.y
	if absf(offset.x) > radius_bound or absf(offset.z) > radius_bound:
		return -1.0
	var depth := INF
	for axis in [pose.basis.x, pose.basis.z, other.basis.x, other.basis.z]:
		var radius := absf(axis.dot(pose.basis.x)) * half.x
		radius += absf(axis.dot(pose.basis.z)) * half.y
		radius += absf(axis.dot(other.basis.x)) * other_half.x
		radius += absf(axis.dot(other.basis.z)) * other_half.y
		depth = minf(depth, radius - absf(axis.dot(offset)))
		if depth < 0.0:
			return depth
	return depth

func _traffic_turn_safe_travel(item: Dictionary, travel: float, parked_bounds: Array[AABB], supports: Array[AABB] = []) -> float:
	if travel <= 0.0:
		return travel
	var actor: Node3D = item.actor
	var route: Curve3D = item.route
	var distance := float(item.distance)
	var length := route.get_baked_length()
	var next_distance := fposmod(distance + travel, length)
	var next_position := route.sample_baked(next_distance)
	var direction := next_position.direction_to(route.sample_baked(fposmod(next_distance + .12, length)))
	if (actor.basis.z + direction).length_squared() <= 1e-12:
		return travel
	var low := 0.0
	# Check short intervals so a long update cannot skip across another car.
	var steps := maxi(1, ceili(travel / .15))
	for step in range(1, steps + 1):
		var high := travel * step / steps
		if _traffic_turn_pose_clear(item, high, parked_bounds, supports):
			low = high
			continue
		for iteration in 8:
			var middle := (low + high) * .5
			if _traffic_turn_pose_clear(item, middle, parked_bounds, supports):
				low = middle
			else:
				high = middle
		return maxf(0.0, low - .002)
	return travel

func _traffic_turn_pose_clear(item: Dictionary, travel: float, parked_bounds: Array[AABB], supports: Array[AABB] = []) -> bool:
	var route: Curve3D = item.route
	var length := route.get_baked_length()
	var distance := fposmod(float(item.distance) + travel, length)
	var position := route.sample_baked(distance)
	var direction := position.direction_to(route.sample_baked(fposmod(distance + .12, length)))
	var orientation := Basis(Vector3.UP, atan2(-direction.x, -direction.z))
	position += orientation.x * float(item.get("yield_offset", 0.0))
	var pose := Transform3D(orientation, position)
	var half := Vector2(item.width, item.length)
	var before: Transform3D = item.actor.transform
	for other: Dictionary in game._road_traffic_vehicles():
		if other.actor == item.actor:
			continue
		var other_half := Vector2(other.width, other.length)
		var depth: float = game._traffic_footprint_depth(pose, half, other.actor.transform, other_half)
		if depth > .0001 and depth > maxf(.0001, game._traffic_footprint_depth(before, half, other.actor.transform, other_half)):
			return false
	if game.ambulance.visible:
		var depth: float = game._traffic_footprint_depth(pose, half, game.ambulance.transform, game.player_half_size)
		if depth > .0001 and depth > maxf(.0001, game._traffic_footprint_depth(before, half, game.ambulance.transform, game.player_half_size)):
			return false
	for box: AABB in parked_bounds:
		var other := Transform3D(Basis.IDENTITY, box.get_center())
		var other_half := Vector2(box.size.x, box.size.z) * .5
		var depth: float = game._traffic_footprint_depth(pose, half, other, other_half)
		if depth > .0001 and depth > maxf(.0001, game._traffic_footprint_depth(before, half, other, other_half)):
			return false
	for box: AABB in supports:
		var other := Transform3D(Basis.IDENTITY, box.get_center())
		var other_half := Vector2(box.size.x, box.size.z) * .5
		var depth: float = game._traffic_footprint_depth(pose, half, other, other_half)
		if depth > .0001 and depth > maxf(.0001, game._traffic_footprint_depth(before, half, other, other_half)):
			return false
	return true
