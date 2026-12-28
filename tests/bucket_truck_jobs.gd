extends SceneTree
var review_output:="user://bucket-truck-review"

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--output-dir='):review_output=arg.trim_prefix('--output-dir=')
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.BUCKET_TRUCK)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.traffic_data.clear()
	check_cab(game)
	check_front_clearance(game.vehicle_model, game.front_knuckles)
	var covers: Array[Node] = game.vehicle_model.find_children("Clear headlamp cover*", "MeshInstance3D", true, false)
	assert(covers.size() == 2 and game.headlights.size() == 2)
	for index in covers.size():
		var lamp: SpotLight3D = game.headlights[index]
		var expected: Vector3 = game.ambulance.to_local(covers[index].global_position) + Vector3.FORWARD * .035
		assert(lamp.position.is_equal_approx(expected), "Each headlight beam must align with its clear cover.")
	for side in [-1, 1]:
		var indicator := game.vehicle_model.find_child("Front amber indicator %s" % side, true, false) as MeshInstance3D
		assert(indicator != null and indicator.has_node("Amber flash"), "Each turn signal must use its modelled lens.")
	var speed_pointer := game.vehicle_model.get_meta("lift_speed_pointer") as Node3D
	var readout := game.vehicle_model.get_meta("lift_speed_readout") as Label3D
	var rev_pointer := game.vehicle_model.get_meta("lift_rev_pointer") as Node3D
	game._update_road_speed_needles(0)
	assert(is_equal_approx(speed_pointer.rotation.z, 2.2) and readout.text == "0")
	var idle_angle := rev_pointer.rotation.z
	game.road_engine_load = 1.0
	game._update_road_speed_needles(0)
	assert(rev_pointer.rotation.z < idle_angle)
	game.road_engine_load = 0.0
	game._update_road_speed_needles(60.0 / 3.6)
	assert(is_zero_approx(speed_pointer.rotation.z) and readout.text == "60")
	game._update_road_speed_needles(-20.0 / 3.6)
	assert(readout.text == "20")
	game._update_road_speed_needles(0)
	game._toggle_camera_view()
	assert(game.cockpit_view)
	var face: Node3D = game.road_driver.get_node("Face")
	assert(game.camera.global_position.distance_to(face.to_global(Vector3(0,.0139,-.1073))) < .002)
	if DisplayServer.get_name() != "headless":
		await save_view(game, "interior")
		await check_live_mirror(game)
		game._update_camera(0,true)
		game.camera.fov = 78
		game.camera.global_position = game.vehicle_model.to_global(Vector3(.10, 2.00, -4.37))
		game.camera.look_at(game.vehicle_model.to_global(Vector3(.10, 1.40, -3.25)))
		await save_view(game, "seats")
		game.camera.fov = 70
		game.camera.global_position = game.vehicle_model.to_global(Vector3(.17, 1.65, -3.55))
		game.camera.look_at(game.vehicle_model.to_global(Vector3(1.07, 1.17, -3.57)))
		await save_view(game, "door-panel")
	game._toggle_camera_view()
	assert(not game.cockpit_view)
	if DisplayServer.get_name() != "headless":
		for feed: SubViewport in game.bucket_mirrors.feeds:
			assert(feed.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	if DisplayServer.get_name() != "headless":
		game.camera.global_position = game.vehicle_model.to_global(Vector3(-7.3, 3.8, -8.7))
		game.camera.look_at(game.vehicle_model.to_global(Vector3(0, 1.3, -.65)))
		await save_view(game, "exterior")
		game.camera.fov = 53
		game.camera.global_position = game.vehicle_model.to_global(Vector3(-3.13, 1.53, -5.3))
		game.camera.look_at(game.vehicle_model.to_global(Vector3(-.84, .73, -3.58)))
		await save_view(game, "wheel-arch")
		game.camera.fov = 58
		game.camera.global_position = game.vehicle_model.to_global(Vector3(-5.41, 1.18, -6.86))
		game.camera.look_at(game.vehicle_model.to_global(Vector3(-.66, .90, -1.84)))
		await save_view(game, "lower-body")
		game.camera.global_position = game.vehicle_model.to_global(Vector3(-5.3, 1.77, 7.68))
		game.camera.look_at(game.vehicle_model.to_global(Vector3(-.25, .92, 3.08)))
		await save_view(game, "lower-rear")
		game.camera.fov = 49
		game.camera.global_position = game.vehicle_model.to_global(Vector3(-2.87, 2.19, -2.94))
		game.camera.look_at(game.vehicle_model.to_global(Vector3(-1.30,1.80,-4.29)))
		await save_view(game, "mirror")
		game._update_camera(0, true)
	var jobs = game.bucket_jobs
	game._use_town_activity()
	assert(jobs.stage == jobs.Stage.DRIVE)
	var bus: Node3D = game.parked_cars[game.BUS]
	var bus_bounds: AABB = game._model_bounds(bus, bus)
	var avenue := game.get_node("Stationsallén") as MeshInstance3D
	var avenue_bounds := avenue.global_transform * avenue.get_aabb()
	# Reserve the bus's entire passing lane beside all three work sites.
	var far_lane_center := lerpf(avenue_bounds.position.z, avenue_bounds.get_center().z, .5)
	var bus_lane := AABB(
		Vector3(avenue_bounds.position.x, avenue_bounds.end.y, far_lane_center - bus_bounds.size.x * .5),
		Vector3(avenue_bounds.size.x, bus_bounds.size.y, bus_bounds.size.x))
	var lamp: Light3D = jobs.lamp
	assert(is_instance_valid(lamp) and lamp.has_meta("service_outage") and not lamp.visible)
	var diffuser: MeshInstance3D = lamp.get_meta("street_diffuser")
	var previous_time_mode: int = game.time_mode
	game.time_mode = 1
	game._update_daylight(0)
	assert(not lamp.visible and not diffuser.get_active_material(0).emission_enabled)
	game._use_town_activity()
	assert(jobs.stage == jobs.Stage.DRIVE, "The lift must stay stowed at the depot.")
	for i in jobs.STOPS.size():
		game.ambulance.position = jobs.STOPS[i] + Vector3(.45, 0, -.30)
		game.ambulance.rotation.y = 0.0
		game.speed = .8
		game._use_town_activity()
		assert(jobs.stage == jobs.Stage.DRIVE, "The lift must stay stowed while moving.")
		game.speed = 0.0
		game._refresh_status()
		assert(game.phone.town_activity.visible)
		if i == 0:
			var before: Transform3D = game.ambulance.global_transform
			game.building_bounds.append(AABB(jobs.STOPS[i] - Vector3.ONE, Vector3.ONE * 2))
			game._use_town_activity()
			assert(jobs.stage == jobs.Stage.DRIVE and game.ambulance.global_transform == before)
			game.building_bounds.pop_back()
			# The body clears this obstacle. The right front support does not.
			var pad_obstacle := AABB(jobs.STOPS[i] + Vector3(1.25, 0, -2.13), Vector3(.20, .80, .24))
			game.building_bounds.append(pad_obstacle)
			game._use_town_activity()
			assert(jobs.stage == jobs.Stage.DRIVE and game.ambulance.global_transform == before)
			game.building_bounds.pop_back()
		if i == 0:
			game._update_camera(0.0, true)
			game._update_camera(0.0)
			game._update_camera(20.1)
			assert(game.idle_camera_active)
		game._use_town_activity()
		game.sound_on = true
		assert(jobs.stage == jobs.Stage.RAISING)
		game._update_camera(1.0 / 60.0)
		assert(not game.idle_camera_active and game.idle_camera_seconds == 0.0)
		var parked: Vector3 = game.ambulance.position
		assert(Vector2(parked.x, parked.z).distance_to(Vector2(jobs.STOPS[i].x, jobs.STOPS[i].z)) < .01)
		assert(absf(angle_difference(game.ambulance.rotation.y, -PI * .5)) < .01)
		game.mouse_gas = true
		game._drive(.05)
		assert(game.ambulance.position == parked, "The truck must stay put during lift operation.")
		game.mouse_gas = false
		var street_fixtures: Array[AABB] = []
		for part: MeshInstance3D in lamp.get_parent().find_children("Lamp *", "MeshInstance3D", true, false):
			street_fixtures.append(part.global_transform * part.get_aabb())
		check_ram(jobs.turret, jobs.boom)
		for step in 16:
			if i == 0 and step == 8:
				check_lift_pause(game, jobs)
			jobs.advance(game, .201)
			if step == 6 or step == 15:
				game.vehicle_audio.update(game, .201)
				assert(game.vehicle_audio.aerial_lift.playing == (step == 6))
				if step == 6:
					var root_pin := jobs.turret.get_node("Lift ram") as Node3D
					var end_pin := jobs.boom.get_node("Cylinder rod eye") as Node3D
					assert(game.vehicle_audio.aerial_lift.global_position.is_equal_approx(root_pin.global_position.lerp(end_pin.global_position, .5)))
			check_ram(jobs.turret, jobs.boom)
			check_lamp_clearance(jobs.boom, jobs.helper, street_fixtures)
			check_bus_clearance(jobs.boom, bus_lane)
		assert(jobs.stage == jobs.Stage.WORK and game.phone.town_activity.visible)
		assert(not game.road_driver.visible and jobs.helper.visible)
		assert(jobs.basket.global_basis.y.normalized().dot(Vector3.UP) > .999)
		var rails := jobs.basket.get_node("Basket rails and treads") as MeshInstance3D
		assert(rails.global_transform.is_equal_approx(jobs.basket.global_transform))
		assert(jobs.basket.to_global(Vector3(0, .12, .94)).distance_to(jobs.item_position(i)) < (.43 if i == 0 else .3))
		var stopped := {}
		if i == 0:
			stopped = approach_work_zone(game)
		if DisplayServer.get_name() != "headless":
			game._update_camera(0.0, true)
			game._update_daylight(0)
			await process_frame
			await RenderingServer.frame_post_draw
			var saved:=root.get_texture().get_image().save_jpg(review_output.path_join("bucket-job-%d.jpg" % i), .9)
			assert(saved==OK)
		var work_point: Vector3 = jobs.item_position(i)
		assert(not jobs.contact.playing)
		game._use_town_activity()
		assert(jobs.stage == jobs.Stage.LOWERING)
		assert(jobs.contact.playing and jobs.contact.global_position.is_equal_approx(work_point))
		assert(jobs.contact.stream.resource_path == "res://audio/basket_%s.wav" % ["latch", "kite", "ball"][i])
		game._toggle_pause()
		assert(not jobs.contact.playing)
		game._toggle_pause()
		jobs.do_work(game)
		assert(not jobs.contact.playing)
		if i == 0:
			assert(not lamp.has_meta("service_outage"))
			assert(lamp.visible and diffuser.get_active_material(0) == game.lamp_glass)
			game.time_mode = previous_time_mode
			game._update_daylight(0)
		else:
			assert(jobs.prop.get_parent() == jobs.basket)
		for step in 16:
			if i == 0 and step == 8:
				check_lift_pause(game, jobs)
			jobs.advance(game, .201)
			if step == 6 or step == 15:
				game.vehicle_audio.update(game, .201)
				assert(game.vehicle_audio.aerial_lift.playing == (step == 6))
				if step == 6:
					var root_pin := jobs.turret.get_node("Lift ram") as Node3D
					var end_pin := jobs.boom.get_node("Cylinder rod eye") as Node3D
					assert(game.vehicle_audio.aerial_lift.global_position.is_equal_approx(root_pin.global_position.lerp(end_pin.global_position, .5)))
			check_ram(jobs.turret, jobs.boom)
			check_bus_clearance(jobs.boom, bus_lane)
		assert(jobs.turret.rotation.is_zero_approx() and jobs.boom.rotation.is_zero_approx())
		assert(jobs.support_clearances.is_empty())
		if not stopped.is_empty():
			var waiting: float = stopped.distance
			for tick in 32:
				game._update_traffic(.10)
			assert(stopped.distance > waiting + 2.0, "Traffic must resume once the supports are stowed.")
			game.traffic_data.erase(stopped)
			stopped.actor.hide()

	assert(jobs.stage == jobs.Stage.OFF)
	game.time_mode = 1
	game._update_daylight(0)
	game._use_town_activity()
	assert(lamp.has_meta("service_outage"))
	var point := (lamp.get_parent() as Node3D).position
	var approach := Transform3D(Basis(Vector3.UP, -PI / 2.0), point - Vector3.RIGHT * 3.0)
	assert(game.street_signals.strike_masts(approach, point, .8, 1.0, 1.0))
	assert(lamp.get_parent().has_meta("broken_signal"))
	jobs.reset(game)
	assert(not lamp.has_meta("service_outage"))
	assert(not lamp.visible and not diffuser.get_active_material(0).emission_enabled)
	game.street_signals.restore_masts()
	assert(lamp.visible and diffuser.get_active_material(0) == game.lamp_glass)
	print("Bucket truck passed all three jobs, work zone clearance, traffic restart and basket leveling.")
	game._finish_quit(false)

func check_live_mirror(game: Node3D) -> void:
	var system: Node3D = game.bucket_mirrors
	var markers: Array[MeshInstance3D] = []
	for tint in [Color(1,0,1),Color(0,1,1)]:
		var marker := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = Vector3(.34,.34,.34)
		marker.mesh = shape
		var finish := StandardMaterial3D.new()
		finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		finish.albedo_color = tint
		marker.material_override = finish
		game.add_child(marker)
		markers.append(marker)
	for index in system.screens.size():
		var main: MeshInstance3D = system.screens[index]
		var wide: MeshInstance3D = system.wide_screens[index]
		var eye: Camera3D = system.cameras[index]
		var feed: SubViewport = system.feeds[index]
		game.camera.look_at((main.global_position+wide.global_position)*.5)
		system.hide_views()
		system.update_views(game.camera,0)
		assert(main.visible and wide.visible and feed.render_target_update_mode == SubViewport.UPDATE_ONCE)
		var centers: Array[Vector2i] = []
		for glass: MeshInstance3D in [main,wide]:
			var region: Vector4 = glass.material_override.get_shader_parameter("feed_region")
			var uv := Vector2(region.x+region.z*.5,region.y+region.w*.5)
			var marker := markers[centers.size()]
			marker.global_position = eye.global_position.lerp(glass.global_position,5.0)
			var center := uv*Vector2(feed.size)
			assert(eye.unproject_position(marker.global_position).distance_to(center) < .02)
			centers.append(Vector2i(center))
		var main_region: Vector4 = main.material_override.get_shader_parameter("feed_region")
		var wide_region: Vector4 = wide.material_override.get_shader_parameter("feed_region")
		assert(wide_region.z > main_region.z)
		await process_frame
		await RenderingServer.frame_post_draw
		var reflected := feed.get_texture().get_image()
		var primary := reflected.get_pixelv(centers[0])
		var wide_angle := reflected.get_pixelv(centers[1])
		assert(primary.r > .7 and primary.b > .7 and primary.g < .3)
		assert(wide_angle.g > .7 and wide_angle.b > .7 and wide_angle.r < .3)
		for marker in markers:
			marker.global_position += Vector3.UP*5.0
		system.update_views(game.camera,.1)
		await process_frame
		await RenderingServer.frame_post_draw
		var background := feed.get_texture().get_image()
		for pixel in centers:
			var before := reflected.get_pixelv(pixel)
			var after := background.get_pixelv(pixel)
			assert(Vector3(before.r,before.g,before.b).distance_to(Vector3(after.r,after.g,after.b)) > .25)
		await save_view(game,"live-wide-mirror-%d" % index)
	for marker in markers:
		marker.queue_free()
	system.hide_views()

func save_view(game: Node3D, view: String) -> void:
	var directory_error:=DirAccess.make_dir_recursive_absolute(review_output)
	assert(directory_error==OK)
	game._update_daylight(0)
	await process_frame
	await RenderingServer.frame_post_draw
	var saved:=root.get_texture().get_image().save_jpg(review_output.path_join("lift-cab-%s.jpg" % view), .92)
	assert(saved==OK)

func check_front_clearance(model: Node3D, knuckles: Array[Node3D]) -> void:
	assert(knuckles.size() == 2)
	for knuckle in knuckles:
		var side := signi(roundi(knuckle.position.x))
		var tire := knuckle.get_node("Wheel axle/Wheel/Tire") as MeshInstance3D
		var arch := model.get_node("Lift front wheel arch %s" % side) as MeshInstance3D
		var steps := model.get_node("Lift entry steps %s" % side) as Node3D
		var step_back := -INF
		for part: MeshInstance3D in steps.get_children():
			var bounds := steps.transform * part.transform * part.get_aabb()
			step_back = maxf(step_back,bounds.end.z)
		var arch_edge := INF
		var arch_vertices: PackedVector3Array = arch.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for vertex in arch_vertices:
			arch_edge = minf(arch_edge,Vector2(vertex.y,vertex.z).length())
		var cab := model.get_node("Glazed cab")
		var body_faces := PackedVector3Array()
		for name in ["Cab floor", "Lower door panel %s" % side, "Cab wheel well %s" % side,
			"Cab door upholstered panel %s" % side, "Door storage pocket lip %s" % side]:
			var panel := cab.get_node(name) as MeshInstance3D
			body_faces.append_array(panel.global_transform * panel.mesh.get_faces())
		var bumper := model.get_node("Lift lower bumper")
		for panel: MeshInstance3D in bumper.get_children():
			body_faces.append_array(panel.global_transform * panel.mesh.get_faces())
		var wheel_vertices: PackedVector3Array = tire.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for angle in range(-33,34,3):
			knuckle.rotation_degrees.y = angle
			var relative_pose := arch.global_transform.affine_inverse() * tire.global_transform
			for vertex in wheel_vertices:
				var point := relative_pose * vertex
				# Allow 1 mm for the chord between adjacent points in the curved arch.
				assert(arch_edge-.001-Vector2(point.y,point.z).length() > .025)
				assert(point.z+arch.position.z-step_back > .02)
			var to_tire := tire.global_transform.affine_inverse()
			for index in range(0,body_faces.size(),3):
				var triangle := PackedVector3Array([
					to_tire*body_faces[index],to_tire*body_faces[index+1],to_tire*body_faces[index+2],
				])
				assert(not touches_tire(triangle), "The cab must clear the full width of the turned tyre.")
		knuckle.rotation.y = 0
	var guards := model.find_children("Lift chassis side guard*", "MeshInstance3D", false, false)
	assert(guards.size() == 4)
	for guard: MeshInstance3D in guards:
		var bounds := guard.transform * guard.get_aabb()
		for position in [-1.36,3.53]:
			assert(bounds.end.z <= position-.18 or bounds.position.z >= position+.18)
	print("Front wheels and the new lower body clear at 23 steering positions on each side.")

func touches_tire(triangle: PackedVector3Array) -> bool:
	return preload("res://tests/helpers/tyre_clearance.gd").intersects(triangle,.50,.135)


func check_cab(game: Node3D) -> void:
	var model: Node3D = game.vehicle_model
	var cab := model.get_node("Glazed cab")
	var original_wipers := cab.find_children("Wiper -1", "MeshInstance3D", false, false) + cab.find_children("Wiper 1", "MeshInstance3D", false, false)
	assert(original_wipers.size() == 2)
	for wiper: MeshInstance3D in original_wipers:
		assert(not wiper.visible)
	var glass := cab.get_node("Lift windscreen") as MeshInstance3D
	for side in [-1,1]:
		var pillar := cab.get_node("Formed windscreen pillar %s" % side) as MeshInstance3D
		var side_glass := cab.get_node("Lift cab side window %s" % side) as MeshInstance3D
		var side_vertices: PackedVector3Array = side_glass.mesh.get_faces()
		var joins := 0
		for point in glass.mesh.get_faces():
			if signi(roundi(point.x)) == side:
				assert(pillar.get_aabb().has_point(pillar.to_local(glass.to_global(point))))
				var covered_side_edge:=false
				for edge in side_vertices:
					if absf(edge.y-point.y)<.001 and edge.distance_to(point)<.08:
						covered_side_edge=pillar.get_aabb().has_point(pillar.to_local(side_glass.to_global(edge)))
						if covered_side_edge:break
				assert(covered_side_edge,"Both glass edges must remain seated inside the A-pillar.")
				joins += 1
		assert(joins >= 2)
	for side in [-1,1]:
		var rack := cab.get_node("Lift mirror assembly %s" % side) as Node3D
		var faces := rack.find_children("Mirror glass*", "MeshInstance3D", false, false)
		assert(faces.size() == 2)
		for face: MeshInstance3D in faces:
			assert((face.material_override as StandardMaterial3D).metallic > .9)
		assert(cab.get_node("Interior latch lever %s" % side).visible)
	var floor := cab.get_node("Cab floor") as MeshInstance3D
	var roof := cab.get_node("Roof cap") as MeshInstance3D
	var to_model := model.global_transform.affine_inverse()
	var floor_top := (to_model * floor.global_transform * floor.get_aabb()).end.y
	for side in [-1,1]:
		var tunnel := cab.get_node("Cab wheel well %s" % side) as MeshInstance3D
		var mat := cab.get_node("Cab rubber mat %s" % side) as MeshInstance3D
		assert((mat.material_override as StandardMaterial3D).detail_enabled)
		assert(mat.get_aabb().end.y - floor.get_aabb().end.y < .003)
		var faces := tunnel.mesh.get_faces()
		for x in [.65,.87,1.04]:
			var contact := false
			for i in range(0,faces.size(),3):
				var crossing: Variant = Geometry3D.segment_intersects_triangle(
					Vector3(side*x,.20,-.143),Vector3(side*x,.063,-.143),faces[i],faces[i+1],faces[i+2])
				if crossing != null:
					contact = true
					break
			assert(contact, "The wheel well must cover the tapered floor joint.")
	var rear_closure := cab.get_node("Lower rear cab closure") as MeshInstance3D
	var rear_shell := cab.get_node("Rear cab shell") as MeshInstance3D
	var closure_bounds := to_model * rear_closure.global_transform * rear_closure.get_aabb()
	var shell_bounds := to_model * rear_shell.global_transform * rear_shell.get_aabb()
	assert(closure_bounds.position.y <= floor_top and closure_bounds.end.y >= shell_bounds.position.y)
	var roof_bottom := (to_model * roof.global_transform * roof.get_aabb()).position.y
	for side in [-1, 1]:
		var seat := model.get_node("Lift cab seat %s" % side) as Node3D
		var cushion := seat.get_node("Seat fabric cushion") as MeshInstance3D
		var surface := to_model * cushion.global_transform * cushion.get_aabb()
		assert(absf(surface.end.y - 1.26) < .001)
		assert((cushion.material_override as StandardMaterial3D).detail_enabled)
		var headrest := seat.get_node("Reclined upholstered back/Contoured head restraint") as MeshInstance3D
		var headrest_bounds := to_model * headrest.global_transform * headrest.get_aabb()
		assert(roof_bottom - headrest_bounds.end.y > .18)
	var wheel: Node3D = game.cabin_wheel
	assert(wheel.basis.z.y < 0.0, "The upper rim must tilt toward the windshield.")
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		var driver: Node3D = game.road_driver
		var face := driver.get_node("Face") as MeshInstance3D
		var hair := driver.get_node("Hair") as MeshInstance3D
		var head := (to_model * face.global_transform * face.get_aabb()).merge(
			to_model * hair.global_transform * hair.get_aabb())
		assert(roof_bottom - head.end.y > .10)
		assert(absf(model.to_local(driver.global_position).x - wheel.position.x) < .02)
		for shoulder: Node3D in driver.get_meta("arms"):
			var hand := shoulder.get_node("Hand") as Node3D
			var palm := wheel.to_local(hand.to_global(game.PALM_GRIP))
			assert(absf(palm.length() - game.grip_radius) < .003)
			assert(absf(palm.y) < .003)
		var legs := driver.get_node("Alma work truck legs" if alma else "Axel work truck legs")
		var shoes := legs.find_children("*boot*", "MeshInstance3D", true, false)
		assert(shoes.size() == 2)
		for shoe: MeshInstance3D in shoes:
			var bounds := to_model * shoe.global_transform * shoe.get_aabb()
			assert(absf(bounds.position.y - floor_top - .002) < .003)
	game.play_as_alma = false
	game._apply_player_appearance()
	game._refresh_ui()


func check_ram(turret: Node3D, boom: Node3D) -> void:
	var plumbing := boom.get_node("Boom plumbing") as MeshInstance3D
	assert(plumbing.global_transform.is_equal_approx(boom.global_transform))
	var yard := preload("res://environment/work_vehicle_yard.gd")
	var ram := turret.get_node("Lift ram") as Node3D
	var barrel := ram.get_node("Lift cylinder barrel") as MeshInstance3D
	var rod := ram.get_node("Lift cylinder rod") as MeshInstance3D
	var pin := boom.to_global(yard.LIFT_RAM_PIN)
	assert(barrel.scale.is_equal_approx(Vector3.ONE) and rod.scale.y > .05)
	assert(rod.to_global(Vector3.UP * .5).distance_to(pin) < .001)
	assert(rod.to_global(Vector3.DOWN * .5).distance_to(
		ram.to_global(Vector3.BACK * yard.LIFT_BARREL_LENGTH)) < .001)


func check_lamp_clearance(boom: Node3D, helper: Node3D, fixtures: Array[AABB]) -> void:
	for part: MeshInstance3D in boom.find_children("*", "MeshInstance3D", true, false):
		if helper.is_ancestor_of(part):
			continue
		var bounds := part.get_aabb()
		for x in [bounds.position.x, bounds.end.x]:
			for y in [bounds.position.y, bounds.end.y]:
				for z in [bounds.position.z, bounds.get_center().z, bounds.end.z]:
					var corner := part.to_global(Vector3(x, y, z))
					for fixture in fixtures:
						assert(not fixture.has_point(corner), "The boom and basket must clear the street lamp.")


func check_bus_clearance(boom: Node3D, bus_lane: AABB) -> void:
	for part: MeshInstance3D in boom.find_children("*", "MeshInstance3D", true, false):
		if part.is_visible_in_tree():
			var bounds := part.global_transform * part.get_aabb()
			assert(not bounds.intersects(bus_lane), "The boom and basket must clear a bus in the far lane.")


func check_lift_pause(game: Node3D, jobs: Node) -> void:
	var pose: Transform3D = jobs.basket.global_transform
	var stage: int = jobs.stage
	var elapsed: float = jobs.elapsed
	game._toggle_pause()
	assert(game.paused)
	game._process(.5)
	game._process(.5)
	assert(not game.vehicle_audio.aerial_lift.playing)
	assert(jobs.stage == stage and is_equal_approx(jobs.elapsed, elapsed))
	assert(jobs.basket.global_transform.is_equal_approx(pose), "The paused basket must hold its pose")
	game._toggle_pause()
	assert(not game.paused and jobs.basket.global_transform.is_equal_approx(pose))
	game._process(.05)
	assert(game.vehicle_audio.aerial_lift.playing)
	assert(is_equal_approx(jobs.elapsed, elapsed + .05))
	assert(not jobs.basket.global_transform.is_equal_approx(pose), "The basket must move again after unpausing")


func approach_work_zone(game: Node3D) -> Dictionary:
	var work_bounds: Array[AABB] = game.bucket_jobs.support_clearances
	assert(work_bounds.size() == 4)
	var nearest := work_bounds[0]
	for bounds in work_bounds:
		if bounds.get_center().z < nearest.get_center().z + .01 and bounds.get_center().x <= nearest.get_center().x:
			nearest = bounds
	assert(game._near_parked_vehicle(nearest.get_center(), 0.0))
	var start_x := nearest.position.x - 7.0
	var actor: Node3D = game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.QUATTRO], start_x,
		nearest.get_center().z, 1, 4.0)
	var traffic: Dictionary = game.traffic_data.back()
	var lane: float = game.ambulance.position.z - game._player_extent().y - traffic.width - .13
	assert(lane + traffic.width > nearest.position.z)
	var route := Curve3D.new()
	route.add_point(Vector3(start_x, 0, lane))
	route.add_point(Vector3(start_x + 60.0, 0, lane))
	traffic.route = route
	traffic.distance = 0.0
	game._place_traffic(traffic)
	for tick in 38:
		game._update_traffic(.10)
		assert(not game._traffic_bounds(traffic).intersects(nearest))
	assert(actor.position.x > start_x + 1.0 and traffic.speed < .12,
		"The approaching car must brake before reaching the work zone.")
	return traffic
