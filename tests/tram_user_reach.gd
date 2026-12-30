extends SceneTree

# The prefilter must preserve the original order, duplicates and touch cases.
func _initialize() -> void:
	const Tram := preload("res://scripts/tram.gd")
	var checks := 0
	for origin: Vector3 in [Vector3.ZERO, Vector3(-420, .3, -48), Vector3(-150, .1, 35)]:
		for reach: float in [9.0, 9.0 + 7.0 / 60.0, 10.25, Tram.CAB_REACH + 2.9 + .25]:
			var users: Array[AABB] = []
			for size: Vector3 in [Vector3.ZERO, Vector3(.64, 2, .64), Vector3(2.5, 3, 11)]:
				for axis in 3:
					for side in [-1, 1]:
						for gap: float in [-.02, -.0001, 0.0, .0001, .02, 250.0]:
							var corner := origin - size * .5
							corner[axis] = origin[axis] + side * (reach + gap)
							if side < 0:
								corner[axis] -= size[axis]
							users.append(AABB(corner, size))
			users.append(users[0])
			var expected: Array[AABB] = []
			for body in users:
				if body.grow(reach).has_point(origin):
					expected.append(body)
			assert(Tram._nearby_tram_users(users, origin, reach) == expected)
			checks += users.size()
	print("Tram reach checks passed ", checks)
	quit()
