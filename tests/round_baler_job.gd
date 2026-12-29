extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game, "round_baler")
	game._start_game()
	var job = game.baler_job
	assert(job.driving and not game.walker.visible)
	assert(job.pose_allowed(job.machine.transform))
	# The tractor, press and gate project one finish at the same physical density.
	var covers: Array[Node] = job.machine.find_children("Bob rounded enclosure", "MeshInstance3D", true, false)
	assert(covers.size() == 3)
	for cover: MeshInstance3D in covers:
		var enamel := cover.material_override as StandardMaterial3D
		assert(enamel.uv1_triplanar and not enamel.detail_enabled)
		assert(enamel.normal_enabled and enamel.normal_texture and enamel.roughness_texture)
		assert((enamel.uv1_scale / cover.scale.abs()).is_equal_approx(Vector3.ONE * 5.0))
	# Each lamp sits inside the grille perimeter and overlaps its front plane.
	var lamps := job.machine.get_node("Tractor/Sealed beam pair") as MeshInstance3D
	assert(lamps.mesh.get_surface_count() == 1)
	assert(lamps.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	var lens_finish := lamps.material_override as StandardMaterial3D
	assert(lens_finish.normal_enabled and lens_finish.normal_texture != null)
	var lens_data := lamps.mesh.surface_get_arrays(0)
	var lens_vertices: PackedVector3Array = lens_data[Mesh.ARRAY_VERTEX]
	assert(lens_data[Mesh.ARRAY_TEX_UV].size() == lens_vertices.size())
	assert(lens_data[Mesh.ARRAY_TANGENT].size() == 4 * lens_vertices.size())
	assert(lens_data[Mesh.ARRAY_INDEX].size() == 320 * 3)
	for side in [-1, 1]:
		var lens := AABB(Vector3(side * .30, 1.33, -2.245), Vector3.ZERO)
		for point in lens_vertices:
			if point.x * side > 0:
				lens = lens.expand(point)
		assert(lens.size.x > .19 and lens.size.y > .19)
		assert(lens.position.x > -.41 and lens.end.x < .41)
		assert(lens.position.z < -2.29 and lens.end.z > -2.2455)
	# The cover, dark hardware and lenses each use one surface on the moving gate.
	var gate_parts := job.gate.find_children("*", "MeshInstance3D", false, false) as Array
	assert(gate_parts.size() == 3)
	var lens_count := 0
	for part: MeshInstance3D in gate_parts:
		assert(part.mesh.get_surface_count() == 1)
		if part.material_override.albedo_color != Color("#ce1422"):
			continue
		var bounds := part.transform * part.get_aabb()
		assert(absf(bounds.get_center().x) < .001 and bounds.size.x > 1.57)
		assert(bounds.position.z > .326 and bounds.position.z < .329)
		assert(bounds.end.z < .34 and bounds.end.z > .335)
		assert(part.material_override.roughness < .3)
		var rest := part.transform
		for step in 61:
			job.gate.rotation.x = -.01 * step
			var relative: Transform3D = job.gate.global_transform.affine_inverse() * part.global_transform
			assert(relative.basis.is_equal_approx(rest.basis))
			assert(relative.origin.distance_to(rest.origin) < .0001)
		job.gate.rotation.x = 0.0
		lens_count += 1
	assert(lens_count == 1)
	# Each pair shares its rubber surface but retains independent wheel transforms.
	var tyres := {}
	assert(job.wheels.size() == 6)
	for pivot: Node3D in job.wheels:
		var tyre := pivot.get_node("Tyre") as MeshInstance3D
		assert(tyre.transform == Transform3D.IDENTITY and tyre.mesh.get_surface_count() == 1)
		var radius := float(pivot.get_meta("radius"))
		var shadow := pivot.get_node("Tyre shadow") as MeshInstance3D
		assert(tyre.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		assert(shadow.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY)
		assert(is_equal_approx(shadow.mesh.top_radius, radius*.985))
		if tyres.has(radius):
			assert(tyres[radius] == tyre.mesh)
			continue
		tyres[radius] = tyre.mesh
		var vertices: PackedVector3Array = tyre.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var outer := 0.0
		for point in vertices:
			outer = maxf(outer, Vector2(point.y, point.z).length())
		assert(outer >= radius*.999 and outer <= radius*1.007)
		if pivot.has_node("Tractor hub"):
			# Sample the rolling envelope every half degree, including between lugs.
			for step in 720:
				var down := Vector3.DOWN.rotated(Vector3.RIGHT, TAU * step / 720)
				var reach := 0.0
				for point in vertices:
					reach = maxf(reach, point.dot(down))
				assert(absf(radius - reach) < .002, "Tractor tread exceeds the 2 mm contact tolerance")
			# At the crown the centre of the chevron leads both shoulders toward -Z.
			for x in [-.22, 0.0, .22]:
				var z := -.135 if x == 0 else -.005
				var expected := Vector3(x, sqrt(1.0 - z*z), z) * radius
				var found := false
				for point in vertices:
					if expected.distance_to(point) < .0001:
						found = true
						break
				assert(found, "Missing forward tractor tread edge")
	assert(tyres.size() == 3)
	var hubs: Array[Node] = job.machine.find_children("Tractor hub", "MeshInstance3D", true, false)
	assert(hubs.size() == 4)
	for angle in [-.5, .5, 0.0]:
		for knuckle in job.knuckles:
			knuckle.rotation.y = angle
		for hub: MeshInstance3D in hubs:
			var rolling := hub.get_parent() as Node3D
			assert(rolling in job.wheels and hub.mesh == hubs[0].mesh)
			var rim := rolling.get_node("Wheel rim") as MeshInstance3D
			var width: float = rim.mesh.height
			var side := signf(hub.position.x)
			assert(side == signf(job.machine.to_local(rolling.global_position).x))
			var bounds := hub.transform * hub.get_aabb()
			var seat := bounds.position.x if side > 0 else -bounds.end.x
			assert(seat < width*.5 and seat > width*.5 - .01)
			var centre := hub.global_position
			var axis := hub.global_basis.x.normalized()
			assert(axis.dot(rolling.global_basis.x) * side > .999)
			rolling.rotate_x(.3)
			assert(centre.distance_to(hub.global_position) < .001)
			rolling.rotate_x(-.3)
	var home: Vector3 = job.machine.position
	for frame in 15: job.advance(Vector2(.6, -1), .05)
	assert(job.machine.position.distance_to(home) > .3)
	assert(not is_zero_approx(job.knuckles[0].rotation.y))
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.driving)
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	game.walker.global_position = job.boarding.global_position
	assert(job.board())
	for x in job.ROW_X:
		# Place at each row entrance, then collect through normal driving.
		var pose := Transform3D(Basis.IDENTITY, Vector3(x,0,3.2))
		assert(job.pose_allowed(pose))
		job.machine.transform = pose
		game.replace_building_bound(job.machine_bound, job.machine.global_transform * job.HULL)
		for frame in 190:
			job.advance(Vector2(0,-1), .05)
			if job.machine.position.z < -13.1: break
	assert(job.made == 3, "All windrows must produce three bales")
	for frame in 30: job.advance(Vector2.ZERO, .05)
	var points: int = game.delivery_points
	for i in 3: job.harvest()
	assert(job.completed and job.ejected == 3 and game.delivery_points == points + 30)
	job.harvest()
	assert(game.delivery_points == points + 30)
	var finished: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(finished, false) and job.completed)
	job.reset()
	assert(not job.completed and job.made == 0 and job.machine.position == job.HOME)
	print("ROUND_BALER_JOB_PASS driving steering collection eject reward restore reset")
	game._finish_quit(false)
