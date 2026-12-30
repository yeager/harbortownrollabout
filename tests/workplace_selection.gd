extends SceneTree

func _initialize() -> void:
	probe.call_deferred()

func state(game, key: String) -> Vector3:
	match key:
		"combine": return game.harvest_landmark.combine.position
		"mobile_crane": return Vector3(game.mobile_crane.swing,game.mobile_crane.hook_height,0)
		"warehouse_forklift": return Vector3(0,0,game.warehouse.loader.position.z)
		"ice_resurfacer": return game.hockey_rink.machine.position
	return machine_job(game, key).machine.position

func machine_job(game, key: String):
	match key:
		"road_grader": return game.road_grader_job
		"forestry_harvester": return game.forestry_harvester_job
		"round_baler": return game.baler_job
		"tree_spade": return game.tree_spade_job
		"watering_tanker": return game.tanker_job
		"wood_chipper": return game.wood_chipper_job
		"snow_groomer": return game.snow_groomer_job
		"road_rail": return game.road_rail_job
		"track_tamper": return game.track_tamper_job
		"amphibious_rescue": return game.amphibious_rescue_job
		"rescue_hovercraft": return game.rescue_hovercraft_job
		"telescopic_handler": return game.telehandler_job
	return null

func verify_glazing(job, key: String) -> void:
	var panes := 0
	var sheets := 0
	for part: MeshInstance3D in job.machine.find_children("*", "MeshInstance3D", true, false):
		if job.operator.is_ancestor_of(part):
			continue
		var material := part.material_override as StandardMaterial3D
		if not material or material.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA:
			continue
		if part.mesh is BoxMesh:
			assert(material.cull_mode == BaseMaterial3D.CULL_BACK, key + " draws both surfaces of a closed window")
			panes += 1
		elif key == "road_grader" and part.name.begins_with("Side window"):
			assert(material.cull_mode == BaseMaterial3D.CULL_DISABLED, "Grader side window missing from one direction")
			sheets += 1
	var open_cab := key in ["amphibious_rescue", "rescue_hovercraft"]
	assert(panes + sheets == (1 if open_cab else 4), key + " incomplete glazing")

func verify_spokes(wheel: Node3D) -> void:
	var rim := wheel.get_node("Steering rim") as MeshInstance3D
	var ring := rim.mesh as TorusMesh
	var spider := rim.get_node("Steering spider/Spider") as MeshInstance3D
	var column := wheel.get_parent().get_node("Steering column") as MeshInstance3D
	var tip := column.to_global(Vector3.UP * (column.mesh as CylinderMesh).height * .5)
	assert(tip.distance_to(spider.global_position) < .001, "Column missed the wheel centre")
	var major := (ring.outer_radius + ring.inner_radius) * .5
	var minor := (ring.outer_radius - ring.inner_radius) * .5
	var contacts := {}
	var local := rim.global_transform.affine_inverse() * spider.global_transform
	for vertex in spider.mesh.get_faces():
		var point: Vector3 = local * vertex
		var radial := Vector2(point.x, point.z)
		# Require penetration inside the torus, not contact with its bounding box.
		if Vector2(radial.length() - major, point.y).length() < minor - .002:
			contacts[roundi(radial.angle() / (TAU / 3.0))] = true
	assert(contacts.size() == 3, "All three spokes must meet the rim")

func verify_backrest(driver: Node3D, cab: Node3D) -> void:
	var jacket := driver.find_child("Jacket", true, false) as MeshInstance3D
	var bounds := cab.global_transform.affine_inverse() * jacket.global_transform * jacket.get_aabb()
	var origin := bounds.get_center()
	var nearest := INF
	for part in cab.get_children():
		if not part is MeshInstance3D or not part.visible:
			continue
		var faces: PackedVector3Array = part.mesh.get_faces()
		for i in range(0, faces.size(), 3):
			var hit = Geometry3D.ray_intersects_triangle(origin, Vector3.BACK,
				part.transform * faces[i], part.transform * faces[i+1], part.transform * faces[i+2])
			if hit != null:
				nearest = minf(nearest, hit.z - bounds.end.z)
	assert(absf(nearest) < .015, "Jacket to backrest clearance in metres: %s" % nearest)

func verify_driver(game, job, key: String) -> void:
	var driver: Node3D = job.operator
	var lids := driver.find_child("EyelidRims", true, false) as MeshInstance3D
	var mount: Node3D = job.front if key == "forestry_harvester" else job.machine
	var eyes := mount.to_local(lids.to_global(lids.get_aabb().get_center()))
	assert(eyes.z < driver.position.z - .05, key + " operator faces backwards")
	var municipal := key in ["tree_spade", "watering_tanker", "wood_chipper"]
	if municipal:
		verify_backrest(driver, job.wheel.get_parent())
	var limit := .48 if municipal else .35
	for angle in [0.0, -limit, limit, 0.0]:
		match key:
			"track_tamper":
				pass # The rail control is fixed.
			"rescue_hovercraft", "snow_groomer":
				job.turn = angle
				job._pose_controls()
			"amphibious_rescue", "road_rail":
				job.steering_angle = angle
				job._pose_controls()
			_:
				job.steering = angle
				job._pose_steering()
		if municipal:
			var column := Vector3(-.46, 1.90, -3.15)
			var axis: Vector3 = column.direction_to(job.wheel.position)
			assert(job.wheel.basis.z.dot(axis) > .9999, key + " wheel tilted away from its column")
			var rim := job.wheel.get_child(0) as MeshInstance3D
			assert(rim.mesh.get_faces().size() <= 550 * 3)
		if key in ["forestry_harvester", "telescopic_handler"]:
			verify_spokes(job.wheel)
		if key == "forestry_harvester":
			assert(driver.get_parent() == job.front)
			var previous: bool = job.cab_view
			job.cab_view = true
			game._update_camera(.016, true)
			game._sync_machine_listener()
			var view: Vector3 = job.front.to_local(game.camera.global_position)
			var forward: Vector3 = -job.front.global_basis.z
			assert(view.distance_to(driver.transform * driver.get_node("Face").position + Vector3.FORWARD * .18) < .001)
			assert(forward.dot(-game.camera.global_basis.z) > .989, "View lost cab heading")
			assert(game.listener.global_position.distance_to(game.camera.global_position) < .002)
			job.cab_view = previous
		for arm: Node3D in driver.get_meta("arms"):
			var side := signf(arm.position.x)
			var index := 0 if side < 0 else 1
			var target: Vector3
			match key:
				"snow_groomer":
					target = job.controls[index].get_meta("grip_target").global_position
				"tree_spade", "watering_tanker", "wood_chipper", "rescue_hovercraft":
					var wheel: Node3D = job.steering if key == "rescue_hovercraft" else job.wheel
					var parts := wheel.find_children("*", "MeshInstance3D", false, false)
					assert(parts.size() == 1)
					var rim: MeshInstance3D = parts[0]
					var vertices := rim.mesh.get_faces()
					for radius in [.14, .18]:
						var found := false
						for vertex in vertices:
							if (rim.transform * vertex).distance_to(Vector3.RIGHT * side * radius) < .001:
								found = true
								break
						assert(found, key + " missing rim at hand position")
					target = wheel.to_global(Vector3.RIGHT * side * .16)
					if key == "rescue_hovercraft":
						assert(target.distance_to(job.grips[index].global_position) < .001)
				"amphibious_rescue", "road_rail", "track_tamper":
					target = job.grips[index].global_position
				_:
					var wheel: Node3D = job.steering_wheel if key == "road_grader" else job.wheel
					var rim := wheel.get_child(0) as MeshInstance3D
					var ring := rim.mesh as TorusMesh
					target = rim.to_global(Vector3.RIGHT * side * (ring.inner_radius + ring.outer_radius) * .5)
			var palm: Vector3 = arm.get_node("Hand").to_global(game.PALM_GRIP)
			assert(palm.distance_to(target) < .001, key + " palm missed the grip")
			if angle == 0:
				assert(driver.to_local(palm).x * side > 0, key + " arms crossed at rest")

func verify_cab(game, job, key: String) -> void:
	verify_glazing(job, key)
	verify_driver(game, job, key)
	var face := job.operator.get_node("Face") as Node3D
	var previous: bool = job.cab_view
	job.cab_view = true
	game._update_camera(.016, true)
	game._sync_machine_listener()
	var offset: Vector3 = job.machine.to_local(game.camera.global_position) - job.machine.to_local(face.global_position)
	assert(absf(offset.y) < .03 and absf(offset.x) < .03, key + " camera is not at eye height")
	assert(offset.z < -.10 and offset.z > -.30, key + " camera must clear the face")
	assert(game.listener.global_position.distance_to(game.camera.global_position) < .002, key + " listener lost the driver")
	job.cab_view = previous
	game._update_camera(.016, true)

func probe() -> void:
	seed(74)
	var negative := "--legacy-dispatch" in OS.get_cmdline_user_args()
	var game=Node3D.new() if negative else load("res://main.tscn").instantiate()
	game.name="AxelsUtryckning"
	if negative:
		var legacy:=GDScript.new()
		legacy.source_code=FileAccess.get_file_as_string("res://scripts/main.gd").replace("elif walker.visible or harvest_landmark.driving or mobile_crane.working or warehouse.forklift_job:","elif walker.visible:")
		assert(legacy.reload()==OK)
		game.set_script(legacy)
	root.add_child(game)
	game.set_process(false)
	for key in ["combine","mobile_crane","warehouse_forklift","ice_resurfacer","road_grader","telescopic_handler","forestry_harvester","round_baler","tree_spade","watering_tanker","wood_chipper","snow_groomer","amphibious_rescue","rescue_hovercraft","road_rail","track_tamper"]:
		game.mode="menu"
		game._on_vehicle_selected(0)
		game.workplace_activities.select(game,key)
		assert(game.selected_activity==key)
		game._start_game()
		assert(game.workplace_activities.active(game)==key,"Did not start at selected workplace")
		assert(not game.ambulance.visible and game.parked_cars[0].visible)
		assert(game.ambulance.position.is_equal_approx(game.parked_cars[0].position),"Inactive road vehicle started on a road")
		var job = machine_job(game, key)
		if job != null: verify_cab(game, job, key)
		var before:=state(game,key)
		Input.action_press("ui_left" if key=="mobile_crane" else "ui_up")
		for frame in 30: game._process(.02)
		Input.action_release("ui_up")
		Input.action_release("ui_left")
		var moved:=state(game,key).distance_to(before)>.01
		if negative:
			assert(key=="combine" and not moved,"Negative control did not reproduce hidden-walker defect")
			print("WORKPLACE_NEGATIVE_CONTROL hidden_walker_combine_does_not_move")
			game._finish_quit(false)
			return
		assert(moved,"Normal game._process did not control selected machine")
		for frame in 40: game._process(.02)
		before=state(game,key)
		game.paused=true
		game._on_vehicle_selected(8)
		assert(game.vehicle_index==0 and game.workplace_activities.active(game)==key,"Paused gallery stole site operator")
		Input.action_press("ui_left" if key=="mobile_crane" else "ui_up")
		for frame in 10: game._process(.02)
		assert(state(game,key).is_equal_approx(before),"Paused machine moved")
		game.paused=false
		game.phone.handset.show()
		for frame in 10: game._process(.02)
		assert(state(game,key).is_equal_approx(before),"Phone operated machine")
		game.phone.handset.hide()
		var town_map:Window=game.get_node("TownMap")
		town_map.show()
		for frame in 10: game._process(.02)
		assert(state(game,key).is_equal_approx(before),"Map operated machine")
		town_map.hide()
		Input.action_release("ui_up")
		Input.action_release("ui_left")
		game._save_checkpoint()
		var saved:Dictionary=game.road_checkpoint.duplicate(true)
		game.mode="menu"
		game._resume_road_checkpoint()
		assert(game.workplace_activities.active(game)==key,"Workplace checkpoint lost operator")
		assert(state(game,key).distance_to(before)<.002,"Workplace checkpoint changed pose")
		game._change_seat()
		assert(game.workplace_activities.active(game).is_empty() and game.walker.visible)
		game.mode="menu"
		game.workplace_activities.select(game,key)
		game._start_game()
		assert(game.workplace_activities.active(game)==key)
		game._select_player_profile(not game.play_as_alma,true)
		assert(game.workplace_activities.active(game).is_empty(),"Profile switch retained previous operator")
		print("WORKPLACE_PROCESS_PASS ",key," saved_keys=",saved.workplace_activity_v1.keys())
	game.mode="menu"
	game.excavator.position=Vector3(20,game._surface_height(20,0),0)
	game.vehicle_selector.get_child(66).pressed.emit()
	game._start_game()
	assert(game.operating_excavator and game.excavator.transform.is_equal_approx(game.excavator.get_meta("workplace_home").pose),"Excavator selection retained previous road position")
	game.mode="menu"
	game._on_vehicle_selected(8)
	assert(game.selected_activity.is_empty())
	game._start_game()
	assert(game.ambulance.visible and not game.walker.visible and game.vehicle_index==8)
	assert(game.vehicle_selector.get_child_count()==game.VEHICLE_NAMES_ALL.size()+3+game.WorkplaceActivities.ENTRIES.size() and game.LEGACY_ROAD_COUNT==66 and game.EXTRA_GALLERY_NAMES.size()==3)
	for number in game.WorkplaceActivities.ENTRIES.size():
		var tile:Button=game.vehicle_selector.get_child(69+number)
		assert(tile.icon is Texture2D and not tile.icon is AtlasTexture,"Site card reused an unrelated atlas cell")
		assert(tile.icon.resource_path==game.WorkplaceActivities.ENTRIES[number].thumbnail)
	for malformed in [null, [], {}, {"version":true,"id":"mobile_crane"}, {"version":1,"id":"unknown"}, {"version":1,"id":"mobile_crane","swing":NAN,"height":3.8,"attached":false,"cab_view":false}]:
		game.workplace_activities.restore(game,malformed)
		assert(game.workplace_activities.active(game).is_empty() and game.ambulance.visible)
	game.mode="menu"
	game.warehouse.dispatch_in_progress=true
	game.warehouse.truck.position.z=game.warehouse.TRUCK_Z+5
	var delivery_pose:Transform3D=game.warehouse.truck.transform
	game.workplace_activities.select(game,"warehouse_forklift")
	game._start_game()
	assert(game.walker.visible and not game.ambulance.visible and not game.warehouse.forklift_job)
	assert(game.warehouse.truck.transform.is_equal_approx(delivery_pose),"Site selection stole an active delivery reservation")
	assert(game.walker.global_position.distance_to(game.warehouse.to_global(game.warehouse.JOB_CONSOLE))<.01)
	print("WORKPLACE_SELECTION_PASS legacy_road_ids66 extras66_67_68_preserved process resume profile pause phone exit road_selection")
	game._finish_quit(false)
