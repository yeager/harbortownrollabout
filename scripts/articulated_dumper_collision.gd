extends RefCounted
## Planar or road-fitted sweep of supplied front/rear OBB volumes against world AABBs.
## Pure prediction: no actors, wheels or rig are changed before collision approval.
## Closed-bed proxies. Tipping clearance is checked separately.
const Motion = preload("res://scripts/articulated_dumper_motion.gd")
const Driver = preload("res://scripts/articulated_dumper_driver.gd")
const MIN_SECONDS := .0001
const NUMERIC_MARGIN := .00025 # 0.25mm clearance accommodates float32 city coordinates
var queries := 0
var obstacle_index := -1
var volume_index := -1

var road_pose := Callable()
var compound: Array[Dictionary] = []
var hinge_radius := 0.0
var compound_bounds: Array[Dictionary] = []


func configure_compound(path: String, expected_model_sha256: String) -> void:
	## Bake and aggregate once, outside driving frames. Treat these arrays immutable.
	compound = load_compound(path,expected_model_sha256)
	var bounds := {}
	for volume in compound:
		var box := AABB(volume.center-volume.half,volume.half*2)
		bounds[volume.frame] = bounds[volume.frame].merge(box) if bounds.has(volume.frame) else box
	compound_bounds.clear()
	hinge_radius = 0.0
	for frame in ["front","rear"]:
		assert(bounds.has(frame))
		var box: AABB = bounds[frame]
		var extent := box.position.abs().max(box.end.abs())
		hinge_radius = maxf(hinge_radius, Vector2(extent.x, extent.z).length())
		compound_bounds.append({"frame":frame,"center":box.get_center(),"half":box.size*.5})


func clip_compound(start: Dictionary, speed: float, target: float, delta: float,
		obstacles: Array[AABB], base_height := 0.0) -> Dictionary:
	assert(not compound.is_empty() and delta >= 0.0 and delta <= .25)
	var candidates: Array[AABB] = []
	var original_ids: Array[int] = []
	var target_angle := clampf(target,-Motion.LIMIT,Motion.LIMIT)
	var linear := not road_pose.is_valid() and ((float(start.articulation) == 0.0 and target_angle == 0.0) or (speed == 0.0 and float(start.articulation) == target_angle))
	# Every corner stays within hinge_radius at any articulation. The rear
	# reference travels at most |speed| * delta and stays one link from the hinge.
	var reach := (hinge_radius + 5.0 if road_pose.is_valid() else hinge_radius) + Motion.REAR_OFFSET + absf(speed)*delta + NUMERIC_MARGIN
	var rear: Vector2 = start.rear
	var low := rear - Vector2.ONE * reach
	var high := rear + Vector2.ONE * reach
	var middle := {} if linear else Motion.predict(start.rear,start.yaw,start.articulation,speed,target,delta*.5, true)
	queries = 0
	for index in obstacles.size():
		var box := obstacles[index]
		if box.position.x > high.x or box.position.z > high.y or box.end.x < low.x or box.end.z < low.y:
			continue
		var possible := false
		if linear:
			for volume in compound_bounds:
				queries += 1
				if overlaps(volume,start,obstacles[index],base_height) or translation_contact(volume,start,obstacles[index],base_height,Motion.forward(start.yaw)*(speed*delta)) != INF:
					possible = true; break
		else:
			possible = _blocked(middle,compound_bounds,[obstacles[index]],base_height,delta*.5,speed)
		if possible:
			candidates.append(obstacles[index]); original_ids.append(index)
	var broad_queries := queries
	# Narrow recursion only needs parts whose full-request swept envelopes can
	# meet a candidate. Keep source IDs for diagnostics and all shape semantics.
	var active: Array[Dictionary] = []
	var volume_ids: Array[int] = []
	queries = 0
	if not candidates.is_empty():
		for index in compound.size():
			var possible := false
			if linear:
				for obstacle in candidates:
					queries += 1
					if overlaps(compound[index],start,obstacle,base_height) or translation_contact(compound[index],start,obstacle,base_height,Motion.forward(start.yaw)*(speed*delta)) != INF:
						possible = true; break
			else:
				possible = _blocked(middle,[compound[index]],candidates,base_height,delta*.5,speed)
			if possible: active.append(compound[index]); volume_ids.append(index)
	var volume_queries := queries
	var result := clip(start.duplicate() if road_pose.is_valid() else start,speed,target,delta,active,candidates,base_height)
	if result.volume >= 0: result.volume = volume_ids[result.volume]
	if result.obstacle >= 0: result.obstacle = original_ids[result.obstacle]
	result["broadphase_queries"] = broad_queries
	result["candidate_obstacles"] = candidates.size()
	result["candidate_volumes"] = active.size()
	result["volume_filter_queries"] = volume_queries
	return result


static func closed_model_volumes(model: Node3D, rig: RefCounted) -> Array[Dictionary]:
	## Coarse conservative envelopes from the actual closed imported model. These
	## deliberately fill voids; narrow proxies need a separate usability review.
	assert(is_zero_approx(rig.steering_degrees) and is_zero_approx(rig.tip_degrees))
	var frame: Node3D = rig.roles.front
	var bounds := {}
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if part.mesh == null: continue
		var front := frame.is_ancestor_of(part)
		var key := "front" if front else "rear"
		var reference: Node3D = frame if front else model
		var local: AABB = rig.relative_transform(part, reference) * part.mesh.get_aabb()
		bounds[key] = bounds[key].merge(local) if bounds.has(key) else local
	var result: Array[Dictionary] = []
	for key in ["front", "rear"]:
		assert(bounds.has(key))
		var box: AABB = bounds[key]
		# Small fixed numerical margin for imported vertex/pivot precision.
		box = box.grow(.002)
		result.append({"frame": key, "center": box.get_center(), "half": box.size*.5})
	return result


static func load_compound(path: String, expected_model_sha256: String) -> Array[Dictionary]:
	var payload: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(int(payload.schema) == 2 and float(payload.bed_tip_degrees) == 0.0, "Rebuild proxies with the current profile-aware baker")
	var seat: Array = payload.alma_seat_offset
	var foot: Array = payload.alma_footrest_offset
	assert(Vector3(seat[0],seat[1],seat[2]).is_equal_approx(Driver.ALMA_SEAT_OFFSET), "Rebake changed seat adjustment")
	assert(Vector3(foot[0],foot[1],foot[2]).is_equal_approx(Driver.ALMA_FOOTREST_OFFSET), "Rebake changed footboard adjustment")
	assert((not OS.has_feature("editor") and expected_model_sha256.is_empty()) or payload.model_sha256 == expected_model_sha256, "Collision bake does not match model")
	var result: Array[Dictionary] = []
	for entry: Dictionary in payload.proxies:
		assert(entry.frame in ["front", "rear"])
		var center := Vector3(entry.center[0],entry.center[1],entry.center[2])
		var half := Vector3(entry.half[0],entry.half[1],entry.half[2])
		assert(center.is_finite() and half.is_finite() and half.x > 0 and half.y > 0 and half.z > 0)
		result.append({"frame":String(entry.frame),"center":center,"half":half,"kind":entry.kind})
	assert(not result.is_empty())
	return result


func clip(start: Dictionary, speed: float, target: float, delta: float,
		volumes: Array[Dictionary], obstacles: Array[AABB], base_height := 0.0) -> Dictionary:
	assert(delta >= 0.0 and delta <= .25 and is_finite(base_height))
	queries = 0
	obstacle_index = -1
	volume_index = -1
	for volume in volumes:
		assert(volume.frame in ["front", "rear"])
		assert(volume.center.is_finite() and volume.half.is_finite())
		assert(volume.half.x > 0 and volume.half.y > 0 and volume.half.z > 0)
	# Do not hide an invalid spawn by allowing deeper overlaps. Entry/parking must
	# first guarantee a clear pose. Recovery from an invalid spawn is caller policy.
	if _blocked(start, volumes, obstacles, base_height, 0.0, speed):
		return {"state": Motion.predict(start.rear, start.yaw, start.articulation, speed, target, 0.0),
			"accepted_seconds": 0.0, "blocked": true, "initial_overlap": true,
			"obstacle": obstacle_index, "volume": volume_index, "queries": queries}
	var result: Dictionary
	if road_pose.is_valid() and start.articulation == 0.0 and target == 0.0 and not volumes.is_empty():
		# Predict from the original pose so sub-millimetre steps cannot disappear
		# through repeated rounding of world coordinates beside a kerb.
		var accepted := _straight_clear_time(start, speed, 0.0, delta, volumes, obstacles, base_height)
		var blocked := accepted < delta
		if blocked:
			# Leave 1 mm to allow the first reverse step to clear the contact margin.
			accepted = maxf(0.0, accepted - .001 / maxf(absf(speed), .001))
		result = {"state": Motion.predict(start.rear, start.yaw, 0.0, speed, 0.0, accepted),
			"accepted_seconds": accepted, "blocked": blocked}
	else:
		result = _advance(start, speed, target, delta, volumes, obstacles, base_height)
	result["initial_overlap"] = false
	result["obstacle"] = obstacle_index if result.blocked else -1
	result["volume"] = volume_index if result.blocked else -1
	result["queries"] = queries
	return result


func _straight_clear_time(start: Dictionary, speed: float, begin: float, end: float,
		volumes: Array[Dictionary], obstacles: Array[AABB], height: float) -> float:
	var mid := (begin + end) * .5
	var pose := Motion.predict(start.rear, start.yaw, 0.0, speed, 0.0, mid, true)
	if not _blocked(pose, volumes, obstacles, height, mid - begin, speed, true):
		return end
	if end - begin <= MIN_SECONDS:
		return begin
	var first := _straight_clear_time(start, speed, begin, mid, volumes, obstacles, height)
	if first < mid:
		return first
	return _straight_clear_time(start, speed, mid, end, volumes, obstacles, height)


func _advance(start: Dictionary, speed: float, target: float, duration: float,
		volumes: Array[Dictionary], obstacles: Array[AABB], height: float) -> Dictionary:
	var target_angle := clampf(target, -Motion.LIMIT, Motion.LIMIT)
	if not road_pose.is_valid() and ((float(start.articulation) == 0.0 and target_angle == 0.0) or (speed == 0.0 and float(start.articulation) == target_angle)):
		# Exact translational SAT avoids recursive conservative margins beside a
		# close parallel wall when the two frames have no angular motion.
		var motion := Motion.forward(start.yaw)*(speed*duration)
		var fraction := INF
		for index in volumes.size():
			for other in obstacles.size():
				queries += 1
				var contact := translation_contact(volumes[index], start, obstacles[other], height, motion)
				if contact < fraction:
					fraction = contact; volume_index = index; obstacle_index = other
		var accepted := duration
		if fraction != INF:
			accepted = maxf(0.0, duration*fraction - NUMERIC_MARGIN/maxf(absf(speed), .001))
		return {"state": Motion.predict(start.rear,start.yaw,start.articulation,speed,target,accepted),
			"accepted_seconds": accepted, "blocked": fraction != INF}
	var middle := Motion.predict(start.rear, start.yaw, start.articulation, speed, target, duration*.5, true)
	if not _blocked(middle, volumes, obstacles, height, duration*.5, speed):
		return {"state": Motion.predict(start.rear, start.yaw, start.articulation, speed, target, duration),
			"accepted_seconds": duration, "blocked": false}
	if duration <= MIN_SECONDS:
		return {"state": Motion.predict(start.rear, start.yaw, start.articulation, speed, target, 0.0),
			"accepted_seconds": 0.0, "blocked": true}
	var first := _advance(start, speed, target, duration*.5, volumes, obstacles, height)
	if first.blocked: return first
	# At low speeds a half-step can round back to exactly the same world pose.
	# Its twin then has identical inputs, including the road and obstacle set.
	if first.state.rear == start.rear and first.state.yaw == start.yaw and first.state.articulation == start.articulation:
		first.accepted_seconds *= 2.0
		var paths: PackedFloat64Array = first.state.wheel_paths
		for wheel in paths.size():
			paths[wheel] *= 2.0
		first.state.wheel_paths = paths
		return first
	var second := _advance(first.state, speed, target, duration*.5, volumes, obstacles, height)
	second.accepted_seconds += first.accepted_seconds
	var distances: PackedFloat64Array = second.state.wheel_paths
	for index in 6: distances[index] += first.state.wheel_paths[index]
	second.state.wheel_paths = distances
	second.state.maximum_tandem_lateral_speed = maxf(first.state.maximum_tandem_lateral_speed,second.state.maximum_tandem_lateral_speed)
	return second


func _blocked(pose: Dictionary, volumes: Array[Dictionary], obstacles: Array[AABB],
		height: float, half_duration: float, speed: float, straight := false) -> bool:
	# Bounds every point's speed for all allowed joint angles/slew, including
	# stationary articulation. Project this swept Euclidean ball on each SAT axis.
	if volumes.is_empty() or obstacles.is_empty(): return false
	var tilted := road_pose.is_valid()
	if tilted and not pose.has("frames"):
		pose.frames = road_pose.call(pose)
	var rear_rate := (absf(speed)*sin(Motion.LIMIT) + Motion.FRONT_OFFSET*Motion.MAX_STEER_RATE) / (Motion.REAR_OFFSET*cos(Motion.LIMIT) + Motion.FRONT_OFFSET)
	for index in volumes.size():
		var volume: Dictionary = volumes[index]
		var front: bool = volume.frame == "front"
		var branch_rate := rear_rate + Motion.MAX_STEER_RATE if front else rear_rate
		var radius := Vector2(volume.half.x, volume.half.z).length()
		var reach := Vector2(volume.center.x, volume.center.z).length() + radius
		var margin := absf(speed) * half_duration
		if not straight:
			margin += (Motion.REAR_OFFSET * rear_rate + reach * branch_rate) * half_duration
		var frame := Transform3D.IDENTITY
		if tilted:
			# Allow additional vertical travel and rotation on the ramps.
			margin *= 3.0
			frame = pose.frames[volume.frame]
			if volume.has("wheel_index"):
				frame.origin.y += pose.frames.travel[volume.wheel_index]
			elif not volume.has("kind"):
				# Broad frame bounds must include the full suspension stroke.
				margin += .36
		if half_duration > 0: margin += NUMERIC_MARGIN
		for other in obstacles.size():
			queries += 1
			var hit := overlaps_3d(volume, frame, obstacles[other], margin) if tilted else overlaps(volume, pose, obstacles[other], height, margin)
			if hit:
				obstacle_index = other; volume_index = index
				return true
	return false


static func overlaps(volume: Dictionary, pose: Dictionary, obstacle: AABB,
		height: float, margin := 0.0) -> bool:
	var center: Vector3 = volume.center
	var half: Vector3 = volume.half
	if height + center.y + half.y <= obstacle.position.y or height + center.y - half.y >= obstacle.end.y:
		return false
	var yaw: float = pose.yaw + (float(pose.articulation) if volume.frame == "front" else 0.0)
	var along := Motion.forward(yaw)
	var across := Motion.left(yaw)
	var hinge: Vector2 = pose.rear + Motion.forward(pose.yaw)*Motion.REAR_OFFSET
	var world_center := hinge + across*center.x + along*center.z
	var other := Vector2(obstacle.get_center().x, obstacle.get_center().z)
	var offset := world_center - other
	for axis: Vector2 in [Vector2.RIGHT, Vector2.DOWN, across, along]:
		var radius := absf(axis.dot(across))*half.x + absf(axis.dot(along))*half.z
		radius += (absf(axis.x)*obstacle.size.x + absf(axis.y)*obstacle.size.z)*.5
		if absf(offset.dot(axis)) >= radius + margin: return false
	return true


static func translation_contact(volume: Dictionary, pose: Dictionary, obstacle: AABB,
		height: float, motion: Vector2) -> float:
	var center: Vector3 = volume.center
	var half: Vector3 = volume.half
	if height + center.y + half.y <= obstacle.position.y or height + center.y - half.y >= obstacle.end.y:
		return INF
	var yaw: float = pose.yaw + (float(pose.articulation) if volume.frame == "front" else 0.0)
	var across := Motion.left(yaw)
	var along := Motion.forward(yaw)
	var hinge: Vector2 = pose.rear + Motion.forward(pose.yaw)*Motion.REAR_OFFSET
	var relative := hinge + across*center.x + along*center.z - Vector2(obstacle.get_center().x,obstacle.get_center().z)
	var enter := -INF
	var leave := INF
	for axis: Vector2 in [Vector2.RIGHT, Vector2.DOWN, across, along]:
		var radius := absf(axis.dot(across))*half.x + absf(axis.dot(along))*half.z
		radius += (absf(axis.x)*obstacle.size.x + absf(axis.y)*obstacle.size.z)*.5
		var separation := relative.dot(axis)
		var travel := motion.dot(axis)
		if absf(travel) < .000000000001:
			if absf(separation) >= radius: return INF
			continue
		var a := (-radius-separation)/travel
		var b := (radius-separation)/travel
		enter = maxf(enter,minf(a,b)); leave = minf(leave,maxf(a,b))
		if leave <= maxf(enter,0.0): return INF
	if enter > 1.0 or leave <= 0.0: return INF
	return maxf(0.0,enter)


# Full box SAT. Cross products are needed for oblique edge-to-edge gaps.
static func overlaps_3d(volume: Dictionary, frame: Transform3D, obstacle: AABB, margin: float) -> bool:
	var half: Vector3 = volume.half
	var other := obstacle.size * .5
	var offset := frame * Vector3(volume.center) - obstacle.get_center()
	var axes := frame.basis
	var extent := axes.x.abs()*half.x + axes.y.abs()*half.y + axes.z.abs()*half.z + other + Vector3.ONE*margin
	if absf(offset.x) >= extent.x or absf(offset.y) >= extent.y or absf(offset.z) >= extent.z:
		return false
	for i in 3:
		var axis := axes[i]
		if absf(offset.dot(axis)) >= half[i] + other.dot(axis.abs()) + margin:
			return false
		for j in 3:
			var edge := axis.cross(Basis.IDENTITY[j])
			if edge.length_squared() < 1e-10: continue
			var radius := other.dot(edge.abs()) + half.dot((edge * axes).abs())
			if absf(offset.dot(edge)) >= radius + margin * edge.length():
				return false
	return true
