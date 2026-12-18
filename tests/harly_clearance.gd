extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.HARLY)
	game._start_game()
	var bike: Node3D = game.ambulance
	var fork: Node3D = game.front_knuckles[0]
	var points := PackedVector3Array()
	for part: MeshInstance3D in fork.find_children("*", "MeshInstance3D", true, false):
		var local := fork.global_transform.affine_inverse() * part.global_transform
		for surface in part.mesh.get_surface_count():
			points.append_array(local * part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX])
	var failures := 0
	var straight: float = game.player_half_size.x
	for angle in range(-33,34):
		game.mouse_steering = angle / 33.0
		game.steering = game.mouse_steering
		game._drive(1.0 / 60)
		var transform := bike.global_transform.affine_inverse() * fork.global_transform
		var edge := Vector3.ZERO
		for p in transform * points:
			if absf(p.x) > absf(edge.x):
				edge = p
		var width: float = game.player_half_size.x
		# A narrow post touching the outer grip should collide. A gap must remain usable.
		var center := bike.to_global(Vector3(edge.x,0,edge.z))
		var post := AABB(center - Vector3(.001,1,.001),Vector3(.002,3,.002))
		var extent: Vector2 = game._player_extent()
		var contact: float = game._vehicle_overlap_depth(post,extent,bike.basis)
		post.position += bike.basis.x * signf(edge.x) * .006
		if not is_equal_approx(fork.rotation.y,deg_to_rad(-angle)) or width < absf(edge.x) - .0001 \
				or contact <= 0 or game._vehicle_overlap_depth(post,extent,bike.basis) > 0 \
				or (angle == 0 and not is_equal_approx(width, straight)):
			failures += 1
	print("Harly handlebar clearance failures ", failures, " / 67")
	game._finish_quit(false, int(failures != 0))
