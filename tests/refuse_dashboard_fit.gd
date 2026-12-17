extends SceneTree
## Verify the real seated cockpit against the new static fascia/hood geometry.
func _initialize() -> void: run.call_deferred()
func closest_triangle(point:Vector3,a:Vector3,b:Vector3,c:Vector3) -> Vector3:
	var normal:Vector3=(b-a).cross(c-a)
	if normal.length_squared()>1e-14:
		var projected:=point-normal*((point-a).dot(normal)/normal.length_squared())
		var bary:=Geometry3D.get_triangle_barycentric_coords(projected,a,b,c)
		if minf(bary.x,minf(bary.y,bary.z))>=0: return projected
	var closest:=Geometry3D.get_closest_point_to_segment(point,a,b)
	for edge in [[b,c],[c,a]]:
		var candidate:=Geometry3D.get_closest_point_to_segment(point,edge[0],edge[1])
		if point.distance_squared_to(candidate)<point.distance_squared_to(closest): closest=candidate
	return closest
func run() -> void:
	assert(closest_triangle(Vector3(.5,.5,1),Vector3.ZERO,Vector3(2,0,0),Vector3(0,2,0)).is_equal_approx(Vector3(.5,.5,0)))
	assert(closest_triangle(Vector3(2,2,0),Vector3.ZERO,Vector3(2,0,0),Vector3(0,2,0)).is_equal_approx(Vector3(1,1,0)))
	assert(closest_triangle(Vector3(-1,-1,0),Vector3.ZERO,Vector3(2,0,0),Vector3(0,2,0)).is_equal_approx(Vector3.ZERO))
	assert(closest_triangle(Vector3.UP,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO).is_equal_approx(Vector3.ZERO))
	var game=preload('res://main.tscn').instantiate(); root.add_child(game)
	game._on_vehicle_selected(game.REFUSE); await game._start_game()
	game.set_process(false); game.set_physics_process(false)
	var model:Node3D=game.vehicle_model
	var screen:=model.find_child('Refuse instrument screen',true,false) as MeshInstance3D
	var shell_faces:Array[PackedVector3Array]=[]
	for name in ['Cab dashboard','Refuse instrument mount']:
		var shell:=model.find_child(name,true,false) as MeshInstance3D
		assert(shell!=null and not (shell.mesh is BoxMesh),'Require the formed export, not legacy box')
		shell_faces.append(shell.global_transform*shell.mesh.get_faces())
	var ray_count:=0; var nearest:=INF
	for alma in [false,true]:
		game.play_as_alma=alma; game._apply_player_appearance(); game._refresh_ui()
		game.cockpit_view=true; game._update_camera(0,true)
		var box:=screen.get_aabb()
		for sample in [Vector2.ZERO,Vector2(-.4,-.4),Vector2(.4,-.4),Vector2(-.4,.4),Vector2(.4,.4)]:
			var point:=screen.to_global(Vector3(sample.x*box.size.x,sample.y*box.size.y,box.position.z-.002))
			for faces in shell_faces:
				for i in range(0,faces.size(),3):
					assert(Geometry3D.segment_intersects_triangle(game.camera.global_position,point,faces[i],faces[i+1],faces[i+2])==null,'Dashboard obscures the seated speed display')
			ray_count+=1
		for steering in [-1.0,0.0,1.0]:
			game.cabin_wheel.basis=game.cabin_wheel_rest_basis*Basis(game.cabin_wheel_axis,-steering*1.2)
			var rim:=game.cabin_wheel.find_child('Steering wheel rim*',true,false) as MeshInstance3D
			assert(rim!=null)
			for vertex:Vector3 in rim.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				var world:=rim.to_global(vertex)
				for faces in shell_faces:
					for i in range(0,faces.size(),3):
						nearest=minf(nearest,world.distance_to(closest_triangle(world,faces[i],faces[i+1],faces[i+2])))
	assert(nearest>.015,'Less than 15mm steering-rim clearance from the fascia')
	print('PASS seated dashboard visibility rays=',ray_count,' both drivers, steering-limit minimum_mm=',nearest*1000)
	game._finish_quit(false)
