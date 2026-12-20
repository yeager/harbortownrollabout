extends SceneTree

const Fleet := preload("res://environment/fleet_parking.gd")

func _initialize() -> void:
	create_timer(45).timeout.connect(func(): quit(1))
	check_mount.call_deferred()

func check_mount() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var plate: MeshInstance3D = game.find_child("FleetSignPlate",true,false)
	assert(plate != null)
	var post: Node3D = plate.find_parent("Fleet entrance post")
	assert(post != null)
	assert(post.global_position.is_equal_approx(Fleet.PARKING_SIGN))
	var mast: MeshInstance3D = post.get_node("Signpost")
	var mast_box := mast.global_transform * mast.get_aabb()
	# Inside corners of both bands wrap the rear corners of the square post.
	var vertices := plate.mesh.get_faces()
	for height in [.137, .613]:
		for x in [mast_box.position.x, mast_box.end.x]:
			var corner := Vector3(x, plate.global_position.y + height, mast_box.end.z)
			assert(mast_box.end.y > corner.y + .016)
			var attached := false
			for v in vertices:
				if plate.to_global(v).distance_to(corner + Vector3.UP * .016) < .001:
					attached = true
					break
			assert(attached, "Fleet sign clamp misses the post")
	assert((plate.global_transform * plate.get_aabb()).position.z < mast_box.position.z - .06)
	print("Fleet entrance sign faces the avenue and both clamps meet the breakaway post.")
	game._finish_quit(false)
