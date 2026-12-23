extends SceneTree
const Navigation := preload("res://environment/rink_navigation.gd")
const Coverage := preload("res://environment/rink_ice_coverage.gd")

func _initialize() -> void:
	var home := Transform3D(Basis(Vector3.UP, PI * .5), Vector3(36, 0, 4))
	assert(Navigation.pose_allowed(home, 0, false))
	var gate := Transform3D(home.basis, Vector3(30, 0, 4))
	assert(Navigation.pose_allowed(gate, 0, true))
	assert(not Navigation.pose_allowed(gate, 0, false))
	assert(not Navigation.pose_allowed(Transform3D(home.basis, Vector3(30, 0, 0)), 0, true), "Corner-only containment must not allow passage through the wall")
	assert(not Navigation.pose_allowed(Transform3D(Basis.IDENTITY, Vector3(31.3, 0, 2)), 0, true), "Open gate leaf remains solid")
	assert(not Navigation.pose_allowed(Transform3D(Basis.IDENTITY, Vector3(29, 0, 14)), 0, true))
	for steering in [-Navigation.MAX_CURVATURE, -.1, 0.0, .1, Navigation.MAX_CURVATURE]:
		var pose := Transform3D(Basis(Vector3.UP, .32), Vector3(1, 0, 2))
		var moved := Navigation.moved_pose(pose, 2.0, steering)
		var reversed := Navigation.moved_pose(moved, -2.0, steering)
		assert(pose.is_equal_approx(reversed), "Forward and reverse share the same exact steering geometry")
		for x in [-.866, .866]:
			for z in [-.98, .98]:
				assert(absf(Navigation.wheel_angle(Vector3(x, 0, z), steering)) < deg_to_rad(33))
	# Probe the flexible edge beyond the expanded board limit.
	var reverse_start := Transform3D(Basis(Vector3.UP, -PI * .5), Vector3(-20.7, 0, -13.78))
	reverse_start.origin -= reverse_start.basis.z * Navigation.PIVOT_Z
	assert(not Navigation.pose_allowed(reverse_start, 0, false))
	reverse_start.origin.x += .3
	assert(Navigation.pose_allowed(reverse_start, 0, false))
	var ice := Coverage.new()
	var radius := 7.03
	var poses := 0
	for centre: Vector2 in [Vector2(21.5, 6.5), Vector2(-21.5, 6.5), Vector2(21.5, -6.5), Vector2(-21.5, -6.5)]:
		var previous_left := Vector2.ZERO
		var previous_right := Vector2.ZERO
		for sample in 1441:
			var angle := TAU * sample / 1440.0
			var basis := Basis(Vector3.UP, PI - angle)
			var pivot := Vector3(centre.x + radius * cos(angle), 0, centre.y + radius * sin(angle))
			var pose := Transform3D(basis, pivot - basis.z * Navigation.PIVOT_Z)
			assert(Navigation.pose_allowed(pose, 1.0 / radius, false), "Actual body and steered tyres must clear the rounded boards")
			poses += 1
			var left := pose * Vector3(-1.11, 0, 2.958)
			var right := pose * Vector3(1.11, 0, 2.958)
			if sample > 0:
				ice.sweep(previous_left, previous_right, Vector2(left.x, left.z), Vector2(right.x, right.z))
			previous_left = Vector2(left.x, left.z)
			previous_right = Vector2(right.x, right.z)
	var edge_cells := 0
	for row in Coverage.HEIGHT:
		for column in Coverage.WIDTH:
			var point := Coverage.cell_centre(column, row)
			var outer := point.abs() - Vector2(21.5, 6.5)
			if outer.x <= 0 or outer.y <= 0 or outer.length() < 7.0 or outer.length() > 8.5:
				continue
			var index := row * Coverage.WIDTH + column
			assert(ice.pixels[index] == 255, "Felt edges must reach every outer curved ice cell")
			edge_cells += 1
	# Independent valid straight passes cover the remaining surface. These
	# establish reach, not a connected autopilot route between each pass.
	for row in 21:
		var z := lerpf(-13.78, 13.78, row / 20.0)
		for heading in [-PI * .5, PI * .5]:
			var previous_left := Vector2.ZERO
			var previous_right := Vector2.ZERO
			var previous_valid := false
			for sample in 6001:
				var x := lerpf(30 if heading > 0 else -30, -30 if heading > 0 else 30, sample / 6000.0)
				var pose := Transform3D(Basis(Vector3.UP, heading), Vector3(x, 0, z))
				if not Navigation.pose_allowed(pose, 0, false):
					previous_valid = false
					continue
				poses += 1
				var left := pose * Vector3(-1.11, 0, 2.958)
				var right := pose * Vector3(1.11, 0, 2.958)
				if previous_valid:
					ice.sweep(previous_left, previous_right, Vector2(left.x, left.z), Vector2(right.x, right.z))
				previous_left = Vector2(left.x, left.z)
				previous_right = Vector2(right.x, right.z)
				previous_valid = true
	assert(ice.covered_count == ice.eligible_count, "Every mission cell must be reachable by the actual felt from valid machine poses")
	print("Rink navigation: gate/wall/tyre checks, reversible steering and ", poses, " valid poses covering every cell, including ", edge_cells, " curved-edge cells passed")
	quit(0)
