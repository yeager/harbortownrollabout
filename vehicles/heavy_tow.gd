extends RefCounted
## Geometry shared by heavy recovery, collision checks and its driving scenario.
## Vehicle coordinates: forward -Z; axle heights are measured from the road.

static func supported_pose(front: Vector3, yaw: float, front_axle: float, rear_axle: float, tyre_radius: float, rear_road_height: float) -> Transform3D:
	var span := front_axle + rear_axle
	assert(span > 0.0)
	var pitch := asin(clampf((front.y - rear_road_height - tyre_radius) / span, -.35, .35))
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
	return Transform3D(basis, front - basis * Vector3(0, tyre_radius, -front_axle))

static func following_yaw(front: Vector3, previous_rear: Vector3, previous_yaw: float) -> float:
	var direction := front - previous_rear
	direction.y = 0.0
	if direction.length_squared() < .0001: return previous_yaw
	return atan2(-direction.x, -direction.z)

static func footprint(pose: Transform3D, body: AABB) -> PackedVector2Array:
	# Project all eight corners: a raised roof reaches beyond the ground rectangle.
	var corners := PackedVector2Array()
	for x in [body.position.x,body.end.x]:
		for y in [body.position.y,body.end.y]:
			for z in [body.position.z,body.end.z]:
				var point: Vector3 = pose * Vector3(x,y,z)
				corners.append(Vector2(point.x,point.z))
	return Geometry2D.convex_hull(corners)

static func intersects(pose: Transform3D, body: AABB, obstacle: AABB, margin := .08) -> bool:
	return overlap_depth(pose,body,obstacle,margin)>0.0

static func overlap_depth(pose: Transform3D, body: AABB, obstacle: AABB, margin := .08) -> float:
	var broad := pose*body
	if not broad.grow(margin).intersects(obstacle): return 0.0
	if broad.end.y <= obstacle.position.y or broad.position.y >= obstacle.end.y: return 0.0
	var polygon := footprint(pose,body)
	var other := PackedVector2Array([Vector2(obstacle.position.x-margin,obstacle.position.z-margin), Vector2(obstacle.end.x+margin,obstacle.position.z-margin), Vector2(obstacle.end.x+margin,obstacle.end.z+margin), Vector2(obstacle.position.x-margin,obstacle.end.z+margin)])
	var axes: Array[Vector2] = [Vector2.RIGHT,Vector2.DOWN]
	for i in polygon.size()-1:
		var edge := polygon[i+1]-polygon[i]
		if edge.length_squared()>.000001: axes.append(Vector2(-edge.y,edge.x).normalized())
	var depth := INF
	for axis in axes:
		var a := Vector2(INF,-INF)
		var b := Vector2(INF,-INF)
		for point in polygon:
			var projection := point.dot(axis)
			a.x = minf(a.x,projection)
			a.y = maxf(a.y,projection)
		for point in other:
			var projection := point.dot(axis)
			b.x = minf(b.x,projection)
			b.y = maxf(b.y,projection)
		var penetration := minf(a.y-b.x,b.y-a.x)
		if penetration<=0.0: return 0.0
		depth = minf(depth,penetration)
	return depth
