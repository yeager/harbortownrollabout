extends SceneTree
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var game=preload('res://main.tscn').instantiate();root.add_child(game)
	game._on_vehicle_selected(game.REFUSE);await game._start_game();game.set_process(false);game.set_physics_process(false)
	var model:Node3D=game.vehicle_model
	var inverse:=model.global_transform.affine_inverse()
	var shell:=model.find_child('Cab shell',true,false) as MeshInstance3D
	var faces:PackedVector3Array=inverse*shell.global_transform*shell.mesh.get_faces()
	for alma in [false,true]:
		game.play_as_alma=alma;game._apply_player_appearance();game._refresh_ui()
		var driver:Node3D=game.road_driver
		var face:=driver.get_node('Face') as MeshInstance3D;var hair:=driver.get_node('Hair') as MeshInstance3D
		var bounds:AABB=(inverse*face.global_transform*face.get_aabb()).merge(inverse*hair.global_transform*hair.get_aabb())
		var clearance:=INF
		for sample in [Vector2.ZERO,Vector2(-1,-1),Vector2(-1,1),Vector2(1,-1),Vector2(1,1)]:
			var point:=Vector3(bounds.get_center().x+sample.x*bounds.size.x*.5,bounds.end.y,bounds.get_center().z+sample.y*bounds.size.z*.5)
			var nearest:=INF
			for i in range(0,faces.size(),3):
				var hit:Variant=Geometry3D.segment_intersects_triangle(point+Vector3.UP*2,point,faces[i],faces[i+1],faces[i+2])
				if hit!=null:nearest=minf(nearest,hit.y-point.y)
			assert(is_finite(nearest),'Head must be underneath real cab roof geometry')
			clearance=minf(clearance,nearest)
		assert(clearance>.08,'Less than 80 mm overhead clearance')
		print('PASS refuse actual roof headroom Alma=',alma,' minimum_mm=',roundi(clearance*1000))
	game._finish_quit(false)
