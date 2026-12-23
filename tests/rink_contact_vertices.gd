extends SceneTree
func _initialize():run.call_deferred()
func run():
	var model=load("res://environment/hockey_rink.glb").instantiate()
	root.add_child(model)
	var ice:MeshInstance3D=model.find_child("Rink ice",true,false)
	print("ICE_ACTUAL_MODEL_Y ",(ice.global_transform*ice.get_aabb()))
	var machine=load("res://vehicles/ice_resurfacer.glb").instantiate()
	root.add_child(machine)
	machine.find_child("Conditioner lift",true,false).rotation.x=0
	var maximum:=0.0
	var worst:=Vector3.ZERO
	var low_y:=INF
	for part:MeshInstance3D in machine.find_children("*","MeshInstance3D",true,false):
		var pose:Transform3D=machine.global_transform.affine_inverse()*part.global_transform
		if "wheel" in String(part.name).to_lower():low_y=minf(low_y,(pose*part.get_aabb()).position.y)
		if "conditioner" not in String(part.name).to_lower():continue
		for surface in part.mesh.get_surface_count():
			var points:PackedVector3Array=part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
			for vertex in points:
				var p:Vector3=pose*vertex
				if p.y>.03:continue
				var radius:=Vector2(7.03-p.x,p.z-.514).length()
				if radius>maximum:maximum=radius;worst=p
	print("LOW_CONDITIONER_OUTER_RADIUS ",maximum," vertex=",worst," board_radius=8.55 wheel_low_y=",low_y)
	model.queue_free();machine.queue_free()
	await process_frame
	quit()
