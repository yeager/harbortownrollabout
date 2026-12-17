extends SceneTree
## Godot Physics soft-body node/face trees share DynamicBVH with rendering.
func _initialize() -> void:
	create_timer(30,true,false,true).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var mesh := ArrayMesh.new()
	var vertices := PackedVector3Array([Vector3(-1,-.5,-1),Vector3(1,-.5,-1),Vector3(0,-.5,1),Vector3(0,.5,0)])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0,2,1,0,1,3,1,2,3,2,0,3])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	for cycle in 4:
		var body := PhysicsServer3D.soft_body_create()
		PhysicsServer3D.soft_body_set_mesh(body,mesh.get_rid())
		PhysicsServer3D.soft_body_set_collision_layer(body,1)
		for index in 4: PhysicsServer3D.soft_body_pin_point(body,index,true)
		PhysicsServer3D.soft_body_set_space(body,world.get_world_3d().space)
		for phase in 3:
			var origin := Vector3(phase*3,phase,cycle*3)
			for index in 4: PhysicsServer3D.soft_body_move_point(body,index,vertices[index]+origin)
			await physics_frame
			await physics_frame
			for index in 4:
				var point := PhysicsServer3D.soft_body_get_point_global_position(body,index)
				assert(point.is_finite() and point.distance_to(vertices[index]+origin)<.01)
			var query := PhysicsRayQueryParameters3D.create(origin+Vector3(.2,5,.1),origin+Vector3(.2,-5,.1))
			query.hit_back_faces = true
			var hit := world.get_world_3d().direct_space_state.intersect_ray(query)
			if hit.get("rid") != body:
				printerr("FAIL: soft-body face ray cycle=",cycle," phase=",phase," hit=",hit," expected=",body," bounds=",PhysicsServer3D.soft_body_get_bounds(body))
				PhysicsServer3D.free_rid(body)
				world.free()
				quit(1)
				return
			query.from = origin+Vector3(2,5,0)
			query.to = origin+Vector3(2,-5,0)
			assert(world.get_world_3d().direct_space_state.intersect_ray(query).is_empty())
		PhysicsServer3D.free_rid(body)
		await physics_frame
	print("PASS: four soft-body allocation cycles, three point-movement states, 48 point positions and 24 positive/negative face-ray checks")
	world.free()
	quit()
