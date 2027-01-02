extends SceneTree
var capture_dir := ""
var capture_records := []

func matrix_entries(pose: Transform3D) -> Array:
	return [pose.basis.x.x,pose.basis.x.y,pose.basis.x.z,pose.basis.y.x,pose.basis.y.y,pose.basis.y.z,pose.basis.z.x,pose.basis.z.y,pose.basis.z.z,pose.origin.x,pose.origin.y,pose.origin.z]

func audit_matrices(groups: Array, label: String, camera: Camera3D) -> void:
	if not "--audit-matrices" in OS.get_cmdline_user_args() and not "--audit-vertices" in OS.get_cmdline_user_args():return
	var records:=[]
	for group: MultiMeshInstance3D in groups:
		var sources: Array=group.get_meta(preload("res://scripts/static_mesh_instances.gd").SOURCES_META)
		for index in sources.size():
			var source: MeshInstance3D=sources[index]
			var original:=matrix_entries(source.global_transform)
			var local:=group.multimesh.get_instance_transform(index)
			var composed:=matrix_entries(group.global_transform*local)
			var maximum:=0.0
			for entry in original.size():maximum=maxf(maximum,absf(original[entry]-composed[entry]))
			var record:={"source":str(source.name),"group":str(group.name),"maximum_cpu_matrix_difference":maximum,"source_global":original,"group_global":matrix_entries(group.global_transform),"instance_local":matrix_entries(local),"cpu_composed":composed}
			if "--audit-vertices" in OS.get_cmdline_user_args():
				var vertices: PackedVector3Array=source.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				var max_world:=0.0
				var max_screen:=0.0
				var changed:=0
				var front:=0
				var concatenated:=group.global_transform*local
				for vertex: Vector3 in vertices:
					var original_world:=source.global_transform*vertex
					var composed_world:=concatenated*vertex
					max_world=maxf(max_world,original_world.distance_to(composed_world))
					if original_world!=composed_world:changed+=1
					if not camera.is_position_behind(original_world) and not camera.is_position_behind(composed_world):
						front+=1
						max_screen=maxf(max_screen,camera.unproject_position(original_world).distance_to(camera.unproject_position(composed_world)))
				record["cpu_vertex_control"]={"vertices":vertices.size(),"changed_world_vertices":changed,"front_vertices":front,"maximum_world_distance":max_world,"maximum_screen_distance_pixels":max_screen,"source_conformal":source.global_basis.is_conformal(),"group_conformal":group.global_basis.is_conformal(),"note":"CPU float32 concatenation/projection only; not GPU operation order or triangle coverage proof. No render state changed."}
			records.append(record)
	var file:=FileAccess.open(capture_dir.path_join(label+"-matrices.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(records,"  "))

func capture_structure(game: Node3D, groups: Array, label: String) -> void:
	if capture_dir.is_empty():return
	assert(DisplayServer.get_name()!="headless")
	Engine.time_scale=0
	game.ui.hide()
	for node in game.find_children("*","",true,false):
		node.set_process(false)
		node.set_physics_process(false)
	game.time_mode=0
	game._update_daylight(0)
	game.lights_on=false
	game._update_emergency_lights()
	game.camera.position=game.pancake_rescue.ROOF+Vector3(7,3.2,-8.5)
	game.camera.look_at(game.pancake_rescue.ROOF.lerp(game.ambulance.position,.33))
	audit_matrices(groups,label,game.camera)
	if "--native-world-lod-control" in OS.get_cmdline_user_args():
		assert(not "--full-detail-control" in OS.get_cmdline_user_args())
		if "--native-world-lod-continuous" in OS.get_cmdline_user_args() and label=="first-raised":
			await preload("res://tools/ladder_world_lod_continuous.gd").capture(game,groups,capture_dir,root)
		if "--native-world-lod-motion" in OS.get_cmdline_user_args() and label=="first-raised":
			await preload("res://tools/ladder_world_lod_motion.gd").capture(game,groups,capture_dir,root)
		capture_records.append_array(await preload("res://tools/ladder_world_lod_control.gd").capture(game,groups,label,capture_dir,root))
		game.ui.show()
		return
	var matrix_controls: Array=[]
	if "--native-world-matrix-control" in OS.get_cmdline_user_args():
		assert("--full-detail-control" in OS.get_cmdline_user_args())
		assert(not "--world-matrix-control" in OS.get_cmdline_user_args())
		assert(OS.get_environment("GODOT_NG_WORLD_MATRIX_CONTROL")=="1")
		assert(OS.get_environment("GODOT_NG_WORLD_MATRIX_CONTROL_RIDS").is_empty())
		var whitelist:=","
		for group: MultiMeshInstance3D in groups:
			var original_pose:=group.global_transform
			matrix_controls.append({"group":group,"mesh":group.multimesh,"pose":group.transform})
			group.multimesh=group.multimesh.duplicate()
			matrix_controls[-1]["native_mesh"]=group.multimesh
			var sources: Array=group.get_meta(preload("res://scripts/static_mesh_instances.gd").SOURCES_META)
			for index in sources.size():
				var source: MeshInstance3D=sources[index]
				assert(source.get_active_material(0) is BaseMaterial3D)
				group.multimesh.set_instance_transform(index,source.global_transform)
				assert(group.multimesh.get_instance_transform(index)==source.global_transform)
			# Keep original group transform and LOCAL custom bounds: native culling,
			# mirror and normal flags must follow the unchanged group, not identity.
			assert(group.global_transform==original_pose)
			assert(group.multimesh.custom_aabb==matrix_controls[-1].mesh.custom_aabb)
			whitelist+=str(group.multimesh.get_rid().get_id())+","
		OS.set_environment("GODOT_NG_WORLD_MATRIX_CONTROL_RIDS",whitelist)
	if "--world-matrix-control" in OS.get_cmdline_user_args():
		assert("--full-detail-control" in OS.get_cmdline_user_args())
		for group: MultiMeshInstance3D in groups:
			matrix_controls.append({"group":group,"mesh":group.multimesh,"pose":group.transform})
			group.multimesh=group.multimesh.duplicate()
			group.top_level=true
			group.global_transform=Transform3D.IDENTITY
			var bounds:=AABB()
			var sources: Array=group.get_meta(preload("res://scripts/static_mesh_instances.gd").SOURCES_META)
			for index in sources.size():
				var source: MeshInstance3D=sources[index]
				group.multimesh.set_instance_transform(index,source.global_transform)
				var box:=source.global_transform*source.get_aabb()
				bounds=box if index==0 else bounds.merge(box)
			group.multimesh.custom_aabb=bounds
	var native_control:="--native-world-matrix-control" in OS.get_cmdline_user_args()
	for stage in (4 if native_control else 3):
		# Same process/shader/camera: sources, original LOCAL instances, WORLD
		# instances, restored sources. Do not compare separate compiler baselines.
		var enabled:=stage in [1,2] if native_control else stage==1
		if native_control:
			for control: Dictionary in matrix_controls:
				control.group.multimesh=control.mesh if stage==1 else control.native_mesh
		for group: MultiMeshInstance3D in groups:
			group.visible=enabled
			for source: MeshInstance3D in group.get_meta(preload("res://scripts/static_mesh_instances.gd").SOURCES_META):source.visible=not enabled
		if "--lod-inventory" in OS.get_cmdline_user_args() and label=="first-stowed" and stage==0:
			assert(root.mesh_lod_threshold>0 and not "--full-detail-control" in OS.get_cmdline_user_args())
			assert(not OS.get_environment("GODOT_NG_OPAQUE_PROFILE_PATH").is_empty())
			var inputs:=[]
			for group: MultiMeshInstance3D in groups:
				for source: MeshInstance3D in group.get_meta(preload("res://scripts/static_mesh_instances.gd").SOURCES_META):
					inputs.append({"source":str(source.name),"group":str(group.name),"base_rid":str(source.mesh.get_rid().get_id()),"origin":[source.global_position.x,source.global_position.y,source.global_position.z],"lod_bias":source.lod_bias,"lod_levels":RenderingServer.mesh_get_surface(source.mesh.get_rid(),0).get("lods",[]).size(),"visible":source.is_visible_in_tree()})
			var inventory_file:=FileAccess.open(capture_dir.path_join("first-stowed-lod-sources.json"),FileAccess.WRITE)
			inventory_file.store_string(JSON.stringify(inputs,"  "));inventory_file.close()
			OS.set_environment("GODOT_NG_OPAQUE_PROFILE_READY","1")
		for frame in 12:
			await process_frame
			await RenderingServer.frame_post_draw
		OS.set_environment("GODOT_NG_OPAQUE_PROFILE_READY","0")
		var filename:="%s-pass-%d.png"%[label,stage]
		assert(root.get_texture().get_image().save_png(capture_dir.path_join(filename))==OK)
		capture_records.append({"label":label,"stage":stage,"representation":("local_instances" if stage==1 else "world_instances" if stage==2 else "sources") if native_control else "legacy","enabled":enabled,"image":filename,"draws":root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),"shadow_draws":root.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),"primitives":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),"actor":str(game.ambulance.global_transform),"camera":str(game.camera.global_transform)})
	OS.set_environment("GODOT_NG_WORLD_MATRIX_CONTROL_RIDS", "")
	for control: Dictionary in matrix_controls:
		control.group.top_level=false
		control.group.transform=control.pose
		control.group.multimesh=control.mesh
	for group: MultiMeshInstance3D in groups:
		group.show()
		for source: MeshInstance3D in group.get_meta(preload("res://scripts/static_mesh_instances.gd").SOURCES_META):source.hide()
	game.ui.show()

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-dir="):capture_dir=arg.trim_prefix("--capture-dir=")
	if not capture_dir.is_empty():
		assert(capture_dir.is_absolute_path() and "--instanced-ladder" in OS.get_cmdline_user_args())
		assert(DirAccess.make_dir_recursive_absolute(capture_dir)==OK)
	create_timer(300,true,false,true).timeout.connect(func():quit(1))
	verify.call_deferred()

func check_ladder_exterior(game, deployed: bool) -> void:
	# Processing is disabled during this scenario. Run the normal exterior sync.
	var job = game.pancake_rescue
	var model: Node3D = game.vehicle_model
	var articulated: bool = not game.local_bodies.fixed_ladder
	if game.local_bodies.shell:
		game.local_bodies.update(game)
		assert(game.local_bodies.shell.visible == (articulated or not deployed))
		if articulated:
			var chassis: MeshInstance3D = game.local_bodies.shell.find_child("Aerial chassis", true, false)
			assert(chassis and chassis.is_visible_in_tree())
			assert(chassis.get_active_material(0) == game.local_bodies.finish)
			# Earlier articulated bodies have only the painted surface.
			if chassis.mesh.get_surface_count() > 1:
				var shutters := chassis.get_active_material(1) as StandardMaterial3D
				assert(shutters and shutters == chassis.mesh.surface_get_material(1))
				assert(shutters.vertex_color_use_as_albedo and shutters.metallic > 0.0)
	var groups: Array = model.get_meta(job.ROAD_GROUPS, [])
	var total := 0
	for group: MultiMeshInstance3D in groups:
		assert(group.is_visible_in_tree() == (not deployed))
		var sources: Array = group.get_meta(job.Instances.SOURCES_META)
		assert(group.multimesh.instance_count == sources.size())
		for i in sources.size():
			var source: MeshInstance3D = sources[i]
			assert(source.is_visible_in_tree() == deployed)
			assert(source.mesh == group.multimesh.mesh)
			assert(source.get_active_material(0) == group.material_override)
			if deployed:
				assert(job.movable_ladder.is_ancestor_of(source))
			elif DisplayServer.get_name() != "headless":
				assert((group.global_transform * group.multimesh.get_instance_transform(i)).is_equal_approx(source.global_transform))
		total += sources.size()
	if articulated and not model.has_meta(&"ladder_structure_candidate"):
		assert(groups.size() == 2 and total == 62)
	var panel := model.find_child("Rescue basket front panel", true, false) as MeshInstance3D
	var plate := model.find_child("Basket designation plate", true, false) as MeshInstance3D
	var number := model.find_child("Unit designation", true, false) as MeshInstance3D
	assert(plate and number)
	var text_box := (plate.global_transform.affine_inverse() * number.global_transform) * number.get_aabb()
	assert(absf(text_box.position.z - plate.get_aabb().end.z) < .002)
	assert(absf(text_box.get_center().x) < .01 and absf(text_box.get_center().y) < .02)
	if articulated or deployed:
		assert(number.is_visible_in_tree() and (number.layers & game.camera.cull_mask) != 0)
	if deployed:
		assert(job.level_basket.is_ancestor_of(number))
	var markings := model.find_children("Rescue basket hazard markings*", "MeshInstance3D", true, false)
	assert(panel and markings.size() == 2)
	for mark: MeshInstance3D in markings:
		var local := panel.global_transform.affine_inverse() * mark.global_transform
		var stripe := local * mark.get_aabb()
		var front := panel.get_aabb().end.z
		assert(stripe.position.z <= front and stripe.end.z > front, "Basket stripes must seat on the panel")
		if deployed:
			assert(job.level_basket.is_ancestor_of(mark))
	for pattern in ["Ladder rung*", "Rescue basket floor"]:
		var part: GeometryInstance3D = model.find_child(pattern, true, false)
		assert(part and ((part.layers & game.camera.cull_mask) != 0) == (articulated or deployed))
		if pattern == "Rescue basket floor" or (deployed and not model.has_meta(&"ladder_structure_candidate")):
			if articulated or deployed:
				assert(part.is_visible_in_tree() and part.is_transform_notification_enabled())

func verify() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed=74
	root.add_child(game)
	game._on_vehicle_selected(game.LADDER_TRUCK)
	await game._start_game()
	assert(not game.sound_on and not game.lights_on and not game.siren_player.playing)
	game.set_process(false)
	if not capture_dir.is_empty():
		Engine.time_scale=0
		for node in game.find_children("*","",true,false):
			node.set_process(false)
			node.set_physics_process(false)
		root.borderless=true
		root.mode=Window.MODE_WINDOWED
		for frame in 3:await process_frame
		root.size=Vector2i(960,600)
		# Diagnostic control: disable viewport LOD equally for sources and instances.
		if "--full-detail-control" in OS.get_cmdline_user_args():
			root.mesh_lod_threshold=0.0
		for frame in 3:await process_frame
	if "--native-world-lod-motion" in OS.get_cmdline_user_args() or "--native-world-lod-continuous" in OS.get_cmdline_user_args():
		root.grab_focus()
		for frame in 3:await process_frame
		var startup:={"mode":game.mode,"paused":game.paused,"free_drive":game.free_drive,"vehicle_index":game.vehicle_index,"expected_vehicle":game.LADDER_TRUCK,"walker_visible":game.walker.visible,"boating":game.boating,"tram_mode":game.tram_mode,"operating_excavator":game.operating_excavator,"town_activity_visible":game.phone.town_activity.visible,"focused":root.has_focus()}
		var startup_file:=FileAccess.open(capture_dir.path_join("startup-state.json"),FileAccess.WRITE)
		startup_file.store_string(JSON.stringify(startup,"  "));startup_file.close()
		# A resize/focus notification can pause the ordinary game. The controlled
		# image fixture explicitly starts unpaused after its window setup.
		if game.paused:game._toggle_pause()
		game._refresh_dispatch()
		assert(game._pancake_rescue_available())
	var instance_groups: Array=[]
	var instance_rest:={}
	if "--instanced-ladder" in OS.get_cmdline_user_args():
		# The full experimental set includes the deployed ladder. Isolate it
		# from the smaller production groups used only for road travel.
		game.pancake_rescue.set_stowed_groups(game.vehicle_model, false)
		if game.vehicle_model.has_meta(game.pancake_rescue.ROAD_GROUPS):
			game.vehicle_model.remove_meta(game.pancake_rescue.ROAD_GROUPS)
		var candidate:=preload("res://tools/ladder_structure_candidate.gd").prepare(game.vehicle_model)
		assert(candidate.counts==Vector2i(90,11), "Current structural candidate must retain all 90 selected sources")
		instance_groups=candidate.groups
		for group: MultiMeshInstance3D in instance_groups:instance_rest[group]=game.vehicle_model.global_transform.affine_inverse()*group.global_transform
		print("LADDER_STRUCTURE_CANDIDATE ",candidate.counts)
	var job = game.pancake_rescue
	assert(game.phone.town_activity.visible)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.WAITING and job.pancake.position == job.ROOF)
	assert(not job.sweep.playing and not job.landing.playing and not job.chime.playing)
	game.ambulance.position = job.STOP - Vector3.RIGHT * 18
	game.ambulance.rotation.y = -PI * .5
	game._update_route_arrows()
	assert(game.route_arrows[0].visible)
	game._use_pancake_rescue()
	assert(job.stage == job.Stage.WAITING)
	game.ambulance.position = job.STOP
	game.speed = 0.0
	game._refresh_status()
	var rung: Node3D = game.vehicle_model.find_child("Ladder rung*", true, false)
	var rung_pose := rung.global_transform
	if "--local-bodies" in OS.get_cmdline_user_args():
		assert(game.local_bodies.shell and game.local_bodies.selected[game.LADDER_TRUCK] == "fireiq")
		assert(not game.local_bodies.fixed_ladder)
	check_ladder_exterior(game, false)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.RAISING and job.movable_parts.size() > 35)
	check_ladder_exterior(game, true)
	game._update_siren()
	assert(not game.siren_player.playing)
	job.advance(game, 1.4)
	game.vehicle_audio.update(game, .016)
	var lift: AudioStreamPlayer3D = game.vehicle_audio.aerial_lift
	assert(lift.playing)
	assert(lift.global_position.is_equal_approx(job.movable_ladder.global_position))
	var rising_pitch := lift.pitch_scale
	job.advance(game, 1.4)
	game.vehicle_audio.update(game, .016)
	assert(not lift.playing)
	assert(job.stage == job.Stage.READY and job.spatula.visible and job.helper.visible)
	check_ladder_exterior(game, true)
	assert(not rung.global_transform.is_equal_approx(rung_pose))
	assert(job.level_basket.global_basis.y.normalized().dot(Vector3.UP) > .999)
	for group: MultiMeshInstance3D in instance_groups:
		assert(job.movable_ladder.is_ancestor_of(group) and group.is_visible_in_tree())
		assert(not (game.vehicle_model.global_transform.affine_inverse()*group.global_transform).is_equal_approx(instance_rest[group]))
		for index in group.multimesh.instance_count:
			var source: MeshInstance3D=group.get_meta(preload("res://scripts/static_mesh_instances.gd").SOURCES_META)[index]
			assert(job.movable_ladder.is_ancestor_of(source) and not source.visible)
			if DisplayServer.get_name()!="headless":
				assert((group.global_transform*group.multimesh.get_instance_transform(index)).is_equal_approx(source.global_transform))
	await capture_structure(game,instance_groups,"first-raised")
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.FLIPPING)
	check_ladder_exterior(game, true)
	var roof_pose: Transform3D = job.level_basket.global_transform
	var stop_pose: Transform3D = game.ambulance.global_transform
	var blade_start: Vector3 = job.spatula.position
	job.advance(game, .50)
	assert(job.level_basket.global_transform.is_equal_approx(roof_pose))
	assert(job.spatula.position.z > blade_start.z)
	# If the chassis shifts, the basket should still reach the roof.
	game.ambulance.position.x += .12
	job.advance(game, 0.0)
	assert(job.level_basket.global_position.distance_to(roof_pose.origin) < .001)
	game.ambulance.global_transform = stop_pose
	job.advance(game, 0.0)
	assert(job.level_basket.global_transform.is_equal_approx(roof_pose))
	assert(not job.sweep.playing and not job.landing.playing)
	job.advance(game, .40)
	assert(job.sweep.playing and job.sweep.global_position.is_equal_approx(job.pancake.global_position))
	game._toggle_pause()
	assert(job.sweep.stream_paused or job.sweep in game.pending_work_audio)
	game._toggle_pause()
	assert(job.sweep.playing and not job.sweep.stream_paused)
	game.vehicle_audio.update(game, .016)
	assert(not lift.playing)
	assert(job.pancake.position.distance_to(job.ROOF) > .15)
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		game.camera.position = job.ROOF + Vector3(7, 3.2, -8.5)
		game.camera.look_at(job.ROOF.lerp(game.ambulance.position, .33))
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(".cache/pancake-rescue.jpg")
	job.advance(game, 1.0)
	assert(job.stage == job.Stage.LOWERING and job.pancake.position.distance_to(job.PLATE) < .15)
	check_ladder_exterior(game, true)
	assert(not job.sweep.playing and job.landing.playing and job.chime.playing)
	assert(job.landing.global_position.is_equal_approx(job.PLATE))
	job.advance(game, 1.175)
	game.vehicle_audio.update(game, .016)
	assert(lift.playing and lift.pitch_scale < rising_pitch)
	job.advance(game, 1.175)
	game.vehicle_audio.update(game, .016)
	assert(not lift.playing)
	assert(job.stage == job.Stage.DONE and rung.global_transform.is_equal_approx(rung_pose))
	check_ladder_exterior(game, false)
	for group: MultiMeshInstance3D in instance_groups:
		assert((game.vehicle_model.global_transform.affine_inverse()*group.global_transform).is_equal_approx(instance_rest[group]) and group.is_visible_in_tree())
	await capture_structure(game,instance_groups,"first-stowed")
	assert(game.phone.messages.front() == job.DONE and game.phone.town_activity.visible)
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.WAITING and job.pancake.position == job.ROOF)
	assert(not job.sweep.playing and not job.landing.playing and not job.chime.playing)
	if not instance_groups.is_empty():
		game.phone.town_activity.pressed.emit()
		assert(job.stage==job.Stage.RAISING)
		job.advance(game,2.8)
		assert(job.stage==job.Stage.READY)
		for group: MultiMeshInstance3D in instance_groups:
			assert(job.movable_ladder.is_ancestor_of(group) and group.is_visible_in_tree())
		await capture_structure(game,instance_groups,"second-raised")
		job.begin_flip()
		job.advance(game,1.9)
		job.advance(game,2.35)
		assert(job.stage==job.Stage.DONE)
		for group: MultiMeshInstance3D in instance_groups:
			assert((game.vehicle_model.global_transform.affine_inverse()*group.global_transform).is_equal_approx(instance_rest[group]))
		await capture_structure(game,instance_groups,"second-stowed")
		print("Instanced ladder: model-relative restore and two rescue cycles passed")
	print("Pancake rescue: route, ladder, basket, spatula, pancake landing, stowing and replay verified.")
	if not capture_dir.is_empty():
		var file:=FileAccess.open(capture_dir.path_join("metadata.json"),FileAccess.WRITE)
		file.store_string(JSON.stringify({"engine":Engine.get_version_info().string,"mesh_lod_threshold":root.mesh_lod_threshold,"native_world_lod_control":"--native-world-lod-control" in OS.get_cmdline_user_args(),"native_world_matrix_control":"--native-world-matrix-control" in OS.get_cmdline_user_args(),"world_matrix_control":"--world-matrix-control" in OS.get_cmdline_user_args(),"groups":instance_groups.size(),"two_cycles_passed":true,"records":capture_records},"  "))
		file.close()
	game._finish_quit(false)
