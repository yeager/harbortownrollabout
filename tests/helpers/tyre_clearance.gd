extends RefCounted

static func intersects(triangle: PackedVector3Array, radius: float, half_width: float, margin := .01) -> bool:
	# The tyre mesh is a cylinder along its local Y axis. Clip to its width,
	# adding the requested clearance to the cap positions and rolling radius.
	var polygon := triangle
	for side in [-1,1]:
		var clipped := PackedVector3Array()
		for index in polygon.size():
			var first := polygon[index]
			var second := polygon[(index+1)%polygon.size()]
			var first_dist: float = first.y*side-(half_width+margin)
			var second_dist: float = second.y*side-(half_width+margin)
			if first_dist <= 0.0:
				clipped.append(first)
			if (first_dist < 0.0 and second_dist > 0.0) or (first_dist > 0.0 and second_dist < 0.0):
				clipped.append(first.lerp(second,first_dist/(first_dist-second_dist)))
		polygon = clipped
		if polygon.is_empty():
			return false
	var projected := PackedVector2Array()
	for vertex in polygon:
		projected.append(Vector2(vertex.x,vertex.z))
	if projected.size() >= 3 and Geometry2D.is_point_in_polygon(Vector2.ZERO,projected):
		return true
	for index in projected.size():
		var closest := Geometry2D.get_closest_point_to_segment(Vector2.ZERO,projected[index],projected[(index+1)%projected.size()])
		if closest.length_squared() <= (radius+margin)**2:
			return true
	return false
