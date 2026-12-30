extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check_cabinet(mesh: ArrayMesh) -> void:
	var mapped := RenderingServer.get_current_rendering_method() == "forward_plus"
	assert(mesh.get_surface_count() == (4 if mapped else 3))
	var panels := false
	var patches := [0, 0]
	for index in mesh.get_surface_count():
		var material := mesh.surface_get_material(index) as StandardMaterial3D
		var arrays := mesh.surface_get_arrays(index)
		if material.normal_enabled and material.normal_texture and material.roughness_texture:
			assert(arrays[Mesh.ARRAY_TANGENT] != null)
			panels = true
		if not material.vertex_color_use_as_albedo:
			continue
		for i in range(0, arrays[Mesh.ARRAY_VERTEX].size(), 6):
			var point: Vector3 = arrays[Mesh.ARRAY_VERTEX][i]
			var normal: Vector3 = arrays[Mesh.ARRAY_NORMAL][i]
			assert(normal.x * point.x > .91)
			var color: Color = arrays[Mesh.ARRAY_COLOR][i]
			var side := int(point.x > 0)
			assert((color.g > .5) == (patches[side] % 2 == 0))
			patches[side] += 1
	assert(panels == mapped and patches == [10, 10])

func check_stack(rig) -> void:
	var spans := PackedVector3Array()
	for i in 4:
		var joint: Node3D = rig.joints[i]
		var beam := joint.get_node("Box section") as MeshInstance3D
		var length := beam.get_aabb().size.z
		spans.append(beam.to_global(Vector3.FORWARD * length * .5))
		spans.append(beam.to_global(Vector3.BACK * length * .5))
		for j in i:
			var closest := Geometry3D.get_closest_points_between_segments(
				spans[2*j], spans[2*j+1], spans[2*i], spans[2*i+1])
			var other := rig.joints[j].get_node("Box section") as MeshInstance3D
			var size := beam.get_aabb().size
			var previous := other.get_aabb().size
			var clearance := (Vector2(size.x,size.y).length() + Vector2(previous.x,previous.y).length()) * .5
			assert(closest[0].distance_to(closest[1]) > clearance, "Pump beams intersect")
	if rig.progress == 0.0:
		for point in spans:
			assert(rig.turret.to_local(point).y < 1.48)
		# The front upper corner is the closest point of the cabinet to the rising arm.
		var cabinet := rig.turret.get_parent().get_node("Pump service bay/Hydraulic cabinet") as MeshInstance3D
		var bounds := cabinet.get_aabb()
		var corner := cabinet.to_global(Vector3(0, bounds.end.y, bounds.position.z))
		var first := rig.joints[0].get_node("Box section") as MeshInstance3D
		assert(first.to_local(corner).y < first.get_aabb().position.y - .01)
	if rig.progress == 1.0:
		assert(rig.turret.to_local(rig.hose.global_position).distance_to(Vector3(.20,2.24,6.65)) < .001)

func check_bearing(turret: Node3D) -> void:
	var deck := turret.get_parent().get_node("Pump deck") as MeshInstance3D
	var top := (deck.transform * deck.get_aabb()).end.y
	var base := turret.get_node("Fixed turret base") as MeshInstance3D
	assert(base.mesh.get_surface_count() == 1)
	var seated := {}
	for vertex: Vector3 in base.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var point := base.transform * vertex
		if absf(point.y + .157) > .0001: continue
		var foot := turret.transform * point
		assert(absf(foot.y - top + .002) < .0001)
		assert(deck.get_aabb().has_point(deck.transform.affine_inverse() * foot))
		seated[point] = true
	assert(seated.size() >= 24)

func check_ram(rig) -> void:
	var barrel := rig.cylinder as MeshInstance3D
	var rod := rig.piston as MeshInstance3D
	var half_barrel := Vector3.UP * (barrel.mesh as CylinderMesh).height * .5
	var half_rod := Vector3.UP * (rod.mesh as CylinderMesh).height * .5
	var base := barrel.transform * -half_barrel
	var head := rod.transform * half_rod
	var mouth := barrel.transform * half_barrel
	var hidden := rod.transform * -half_rod
	assert(base.distance_to(Vector3(-.26,.20,.63)) < .001)
	assert(head.distance_to(rig.piston_pin.position) < .001)
	assert(head.distance_to(rig.joints[0].transform * Vector3(-.26,1.38,1.27)) < .001)
	assert(absf(base.distance_to(mouth) - .98) < .001)
	assert(absf(head.distance_to(hidden) - .78) < .001)
	assert(Geometry3D.get_closest_point_to_segment(hidden, base, mouth).distance_to(hidden) < .001)
	assert(mouth.distance_to(hidden) > .20 and head.distance_to(mouth) > .26)

func check_inlet(inlet: Node3D) -> void:
	var assembly := inlet.get_node("Fixed pump parts") as MeshInstance3D
	assert(assembly.mesh.get_surface_count() == 2 and assembly.mesh.get_faces().size() == 196 * 3)
	var grate := inlet.get_node("Inlet grating") as MeshInstance3D
	var rim := inlet.get_node("Hopper lip") as MeshInstance3D
	var rim_bounds := rim.transform * rim.get_aabb()
	var rails := grate.get_aabb()
	assert(rails.end.y < rim_bounds.end.y and rails.position.y > rim_bounds.position.y)
	assert(absf(rim_bounds.get_center().z) - rim_bounds.size.z * .5 < rails.end.z and rails.end.z < absf(rim_bounds.get_center().z))
	assert(grate.mesh.get_faces().size() == 11 * 8 * 3)

func check() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.PUMP_TRUCK)
	game.start_button.pressed.emit()
	for joint in game.pump_boom.joints:
		assert(joint.get_node("Fixed pump parts").get_meta("fixed_source_meshes") == 8)
		assert(joint.get_node("Fixed pump parts").mesh.get_surface_count() == 1)
		var finish := joint.get_node("Box section").material_override as StandardMaterial3D
		assert(finish.normal_enabled and finish.normal_texture and finish.roughness_texture)
		assert(is_equal_approx(finish.roughness, .50))
	assert(game.pump_boom.turret.get_node("Fixed turret base").get_meta("fixed_source_meshes") == 3)
	check_bearing(game.pump_boom.turret)
	assert(game.pump_boom.cylinder.layers and game.pump_boom.piston.layers and game.pump_boom.piston_pin.layers)
	check_cabinet(game.vehicle_model.get_node("Pump service bay/Fixed pump parts").mesh)
	check_inlet(game.vehicle_model.get_node("Rear concrete inlet"))
	var guards := game.vehicle_model.get_node("Supported rear wheel bodywork/Rear bodywork grouped finishes") as MeshInstance3D
	var rear_limit := (guards.transform * guards.get_aabb()).end.z
	var rear_supports := 0
	assert(game.pump_boom.supports.size() == 4)
	for support in game.pump_boom.supports:
		var stripes := support.get_node("Outrigger warning stripes") as MeshInstance3D
		assert(stripes.mesh.get_faces().size() == 6 * 12 * 3)
		if support.position.z > 0:
			rear_supports += 1
			for part: MeshInstance3D in support.find_children("*", "MeshInstance3D", false, false):
				var bounds: AABB = support.transform * part.transform * part.get_aabb()
				assert(bounds.position.z > rear_limit, "Rear jack must clear the splash flap")
	assert(rear_supports == 2)
	for deploy in [true, false]:
		game.pump_boom.active = deploy
		for step in 150:
			game.pump_boom.advance(1.0 / 60.0, 0.0, Vector4.ZERO)
			check_ram(game.pump_boom)
			check_stack(game.pump_boom)
			for support in game.pump_boom.supports:
				if support.position.z > 0:
					var pad := support.get_node("Jack pad") as MeshInstance3D
					var foot_bounds: AABB = support.transform * pad.transform * pad.get_aabb()
					assert(foot_bounds.position.z > rear_limit)
					assert(foot_bounds.position.y >= -.001)
		assert(game.pump_boom.progress == (1.0 if deploy else 0.0))
		if deploy:
			var rig = game.pump_boom
			var steady: Transform3D = rig.hose.global_transform
			rig.advance(.1, 0.0, Vector4.ZERO)
			assert(rig.hose.global_transform.is_equal_approx(steady))
			rig.slew = .14
			rig.advance(.1, 0.0, Vector4.ZERO)
			assert(is_equal_approx(rig.turret.rotation.y, .14))
			check_bearing(rig.turret)
			rig.advance(.1, 0.0, Vector4(1, 0, 0, 0))
			assert(is_equal_approx(rig.joints[0].rotation.x, .035))
			rig.slew = 0.0
			rig.advance(.1, 0.0, Vector4(-1, 0, 0, 0))
			assert(rig.hose.global_transform.is_equal_approx(steady))
			for trim in [-.16, .16, 0.0]:
				rig.trim.x = trim
				rig.advance(0.0, 0.0, Vector4.ZERO)
				check_ram(rig)
			assert(rig.hose.global_transform.is_equal_approx(steady))
	if not game.route_arrows[0].visible or game.route_arrows[0].position.z <= game.ambulance.position.z \
			or game.turn_preview.text != tr("Reverse") or not game.turn_preview.visible:
		printerr("The pump must show reverse guidance out of the bay")
		quit(1)
		return
	var exit_point := Vector2(-174.5, 77.35)
	game.ambulance.position = Vector3(exit_point.x,game._surface_height(exit_point.x,exit_point.y),exit_point.y)
	game.ambulance.rotation.y = 1.01
	game._update_route_arrows()
	if not game.route_arrows[0].visible or game.route_arrows[0].position.x <= exit_point.x \
			or game.turn_preview.text != tr("Reverse"):
		printerr("Reverse guidance must stay visible through the last part of the pump bay exit")
		quit(1)
		return
	var pad: Vector3 = game.ConstructionSite.PUMP_PAD
	var lineup := Vector2(pad.x + 6.3, pad.z - 12.0)
	game.ambulance.rotation.y = -PI*.5
	game.ambulance.position = Vector3(pad.x,game._surface_height(pad.x,lineup.y),lineup.y)
	game._update_route_arrows()
	if not game.route_arrows[0].visible or game.route_arrows[0].position.x <= pad.x \
			or game.turn_preview.text == tr("Reverse"):
		printerr("The pump must guide the eastbound driver past the construction entrance")
		quit(1)
		return
	game.ambulance.position = Vector3(lineup.x,game._surface_height(lineup.x,lineup.y),lineup.y)
	game._update_route_arrows()
	if not game.route_arrows[0].visible or game.route_arrows[0].position.x >= lineup.x \
			or game.route_arrows[0].position.z <= lineup.y or game.turn_preview.text != tr("Reverse"):
		printerr("At the lineup point the arrows must show the reverse turn into the construction entrance")
		quit(1)
		return
	var near_pad := Vector2(pad.x - .80, pad.z - 4.65)
	game.ambulance.rotation.y = 0.0
	game.ambulance.position = Vector3(near_pad.x,game._surface_height(near_pad.x,near_pad.y),near_pad.y)
	game._update_route_arrows()
	if not game.route_arrows[0].visible or game.turn_preview.text != tr("Reverse"):
		printerr("Reverse guidance must stay visible inside the generic arrival radius")
		quit(1)
		return
	var approach_z := pad.z - 11.0
	game.ambulance.position = Vector3(pad.x, game._surface_height(pad.x,approach_z), approach_z)
	game.ambulance.rotation.y = 0.0
	game._update_route_arrows()
	if not game.route_arrows[0].visible or game.route_arrows[0].position.z <= approach_z \
			or game.turn_preview.text != tr("Reverse") or not game.turn_preview.visible:
		printerr("The pump must show reverse guidance from the avenue into the work bay")
		quit(1)
		return
	Input.action_press("ui_down")
	for frame in 480:
		game._drive(1.0 / 60.0)
		if game.ambulance.position.z >= pad.z - .28:
			break
	Input.action_release("ui_down")
	for frame in 90:
		game._drive(1.0 / 60.0)
	if game.ambulance.position.distance_to(pad) >= .5 or absf(game.speed) >= .02:
		printerr("The pump must be able to reverse off the avenue and stop at the work bay")
		quit(1)
		return
	var balance: int = game.wallet
	game._help_at_target()
	game.sound_on = true
	var sleeve := game.pump_boom.hose.get_node("End hose") as MeshInstance3D
	var stream := game.construction_site.pump_stream as MeshInstance3D
	var flow := stream.mesh as CylinderMesh
	assert(flow.top_radius < .055 and flow.bottom_radius <= flow.top_radius)
	var lip := false
	for vertex in sleeve.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var point: Vector3 = sleeve.transform * vertex
		assert(Vector2(point.x, point.z).length() >= .0549)
		if is_equal_approx(point.y, -1.25): lip = true
	assert(lip)
	var pump_audio = game.vehicle_audio
	var poured := 0
	var lifted := false
	for frame in 640:
		game._drive(1.0 / 60.0)
		for i in 4:
			var joint: Node3D = game.pump_boom.joints[i]
			var swivel := joint.get_node("Delivery swivel") as MeshInstance3D
			var pipe := joint.get_node("Delivery pipe") as MeshInstance3D
			var ends := [pipe.to_global(Vector3.UP * pipe.get_aabb().size.y * .5), game.pump_boom.hose.global_position]
			if i < 3:
				var next := game.pump_boom.joints[i+1].get_node("Delivery pipe") as MeshInstance3D
				ends[1] = next.to_global(Vector3.DOWN * next.get_aabb().size.y * .5)
			for point in ends:
				var local := swivel.to_local(point)
				assert(Vector2(local.x, local.z).length() < .001)
				assert(absf(local.y) < swivel.get_aabb().size.y * .5)
		pump_audio.update(game, 1.0 / 60.0)
		lifted = lifted or (is_instance_valid(pump_audio.boom_hydraulics) and pump_audio.boom_hydraulics.playing)
		var flowing: bool = is_instance_valid(pump_audio.concrete_flow) and pump_audio.concrete_flow.playing
		if flowing != game.construction_site.pump_stream.visible:
			printerr("Concrete sound out of sync at frame ", frame)
			quit(1)
			return
		if pump_audio.boom_hydraulics and pump_audio.boom_hydraulics.playing:
			assert(pump_audio.boom_hydraulics.global_position.is_equal_approx(game.pump_boom.cylinder.global_position))
		if flowing:
			var outlet: Vector3 = game.pump_boom.hose.to_global(Vector3.DOWN * 1.25)
			assert(stream.to_global(Vector3.UP * .5).distance_to(outlet) < .001)
			var slab: MeshInstance3D = game.construction_site.pump_slab
			assert(absf(stream.to_global(Vector3.DOWN * .5).y - slab.to_global(Vector3.UP * .135).y) < .001)
			assert(pump_audio.concrete_flow.global_position.is_equal_approx(game.construction_site.pump_stream.global_position))
			poured += 1
			if poured == 40:
				game.paused = true
				pump_audio.update(game, 0.0)
				assert(not pump_audio.concrete_flow.playing)
				game.paused = false
	if not lifted or abs(poured - 300) > 2 or pump_audio.boom_hydraulics.playing or pump_audio.concrete_flow.playing:
		printerr("Unexpected pump cycle, flow frames ", poured)
		quit(1)
		return
	print("Concrete flow frames ", poured)
	if game.construction_site.pump_fill < 1.0 or game.wallet != balance + 20:
		printerr("One press at the marked pump bay must deploy and complete the pour in gentle driving mode")
		quit(1)
		return
	game._help_at_target()
	var folding := false
	for frame in 180:
		game._drive(1.0 / 60.0)
		pump_audio.update(game, 1.0 / 60.0)
		folding = folding or pump_audio.boom_hydraulics.playing
		assert(not pump_audio.concrete_flow.playing)
	assert(folding and not pump_audio.boom_hydraulics.playing)
	if game.pump_boom.blocks_driving():
		printerr("The pump must fold before the player leaves")
		quit(1)
		return

	game.mode = "menu"
	var sawmill_model := game.find_child("Sawmill", true, false) as Node3D
	var hall := sawmill_model.get_node("Sawmill hall") as MeshInstance3D
	var mill_doors := sawmill_model.find_children("Mill door*", "MeshInstance3D", false, false)
	assert(mill_doors.size() == 2)
	for door: MeshInstance3D in mill_doors:
		assert(door.material_override == mill_doors[0].material_override)
		assert(door.material_override.shader == preload("res://environment/sawmill_door.gdshader"))
		assert(door.get_aabb().size.is_equal_approx(Vector3(3.2, 3, .1)))
		assert((door.global_transform * door.get_aabb()).position.y <= -.02)
	var hall_min_x := (hall.global_transform * hall.get_aabb()).position.x
	var loading_edge := sawmill_model.global_position.x + 2.2
	var logs := sawmill_model.get_children().filter(func(node: Node) -> bool:
		return node is MeshInstance3D and node.mesh is CylinderMesh)
	if logs.size() != 9:
		printerr("The sawmill needs all nine logs in its stockpile")
		quit(1)
		return
	var lowest_log := INF
	var pile_contacts := 0
	for log: MeshInstance3D in logs:
		var bounds := log.global_transform * log.get_aabb()
		var finish := log.material_override as ShaderMaterial
		assert(finish.shader == preload("res://environment/timber_end_grain.gdshader"))
		assert(is_equal_approx(finish.get_shader_parameter("radius"), log.mesh.top_radius))
		for other: MeshInstance3D in logs:
			if other.get_index() >= log.get_index(): continue
			var gap := log.position.distance_to(other.position) - float(log.mesh.top_radius + other.mesh.top_radius)
			assert(gap > -.0001, "Sawmill logs interpenetrate")
			if gap < .0001: pile_contacts += 1
		lowest_log = minf(lowest_log, bounds.position.y)
		if hall_min_x - bounds.end.x < .45 or bounds.position.x - loading_edge < .35:
			printerr("Sawmill logs obstruct the wall or marked delivery lane")
			quit(1)
			return
	assert(pile_contacts == 16, "Six lateral contacts and ten diagonal supports")
	for index in range(2):
		var sleeper := sawmill_model.get_node("Log pile sleeper %d" % index) as MeshInstance3D
		var bounds := sleeper.global_transform * sleeper.get_aabb()
		if absf(bounds.end.y - lowest_log) > .005:
			printerr("The lowest logs do not rest on their timber supports")
			quit(1)
			return
	game._on_vehicle_selected(game.TIMBER_TRUCK)
	game.start_button.pressed.emit()
	balance = game.wallet
	game._help_at_target()
	game.sound_on = true
	var audio = game.vehicle_audio
	audio.update(game, 0.0)
	var contacts: Array[String] = []
	var moving := false
	for frame in 620:
		game._drive(1.0 / 60.0)
		audio.update(game, 1.0 / 60.0)
		moving = moving or audio.timber_pump.playing
		if audio.timber_pump.playing:
			assert(audio.timber_pump.global_position.is_equal_approx(game.timber_crane.ram.global_position))
		if audio.timber_contact.playing:
			assert(audio.timber_contact.global_position.is_equal_approx(game.timber_crane.stock.global_position))
			contacts.append(audio.timber_contact.stream.resource_path.get_file())
			audio.timber_contact.stop()
	if not moving or audio.timber_pump.playing or contacts != ["log_grip.wav", "log_settle.wav"]:
		printerr("Unexpected crane audio ", contacts)
		quit(1)
		return
	game.timber_crane.advance(Vector4(1, 0, 0, 0), .1)
	audio.update(game, .1)
	if not audio.timber_pump.playing or audio.timber_contact.playing:
		printerr("Manual slewing should run the pump without repeating the log impact")
		quit(1)
		return
	game.paused = true
	audio.update(game, 0.0)
	if audio.timber_pump.playing:
		printerr("Timber crane still audible during pause")
		quit(1)
		return
	game.paused = false
	audio.update(game, .1)
	if audio.timber_pump.playing or audio.timber_contact.playing:
		printerr("Stationary crane replayed a sound on resume")
		quit(1)
		return
	if not game.timber_crane.loaded or not game.timber_loaded:
		printerr("One press at the timber bay must load the log in gentle driving mode")
		quit(1)
		return
	check_timber_stack(game.vehicle_model)
	game.phone._show_action_rows(game.phone._active_jobs())
	var destination := game.phone.action_rows.get_child(0).get_child(1) as Label
	if not game.mission_marker.visible or game.phone.current_job != "Sawmill" \
			or not destination.can_auto_translate() or destination.tr(destination.text) != tr("Sawmill") \
			or not game.route_arrows.any(func(arrow: Node3D) -> bool: return arrow.visible):
		printerr("Loading must show the sawmill as the next stop")
		quit(1)
		return
	game._update_route_arrows()
	if not game.route_arrows[0].visible or game.route_arrows[0].position.z <= game.ambulance.position.z \
			or game.turn_preview.text != tr("Reverse") or not game.turn_preview.visible:
		printerr("Loaded timber truck must show reverse guidance out of the bay")
		quit(1)
		return
	game._help_at_target()
	if OS.get_cmdline_user_args().has("--timber-route"):
		if not drive_timber_to_sawmill(game):
			quit(1)
			return
	else:
		var sawmill: Vector3 = game.WorkVehicleYard.TIMBER_DELIVERY
		game.ambulance.position = Vector3(-237.65, game._surface_height(-237.65, 46), 46)
		game.ambulance.rotation.y = 0.0
		game._update_route_arrows()
		if not game.route_arrows[0].visible or absf(game.route_arrows[0].position.x + 237.65) > .05:
			printerr("Loaded timber truck must cross the tracks at the street junction")
			quit(1)
			return
		game.ambulance.position = Vector3(sawmill.x, game._surface_height(sawmill.x, 53), 53)
		game.ambulance.rotation.y = PI
		game._update_route_arrows()
		if not game.route_arrows[0].visible or absf(game.route_arrows[0].position.x - sawmill.x) > .35:
			printerr("Timber guidance did not line the truck up with the receiving bay")
			quit(1)
			return
		game.ambulance.position = sawmill
		game.ambulance.rotation.y = 0.0
	var unloading_at: Vector3 = game.timber_crane.stock.global_position
	game._help_at_target()
	audio.update(game, .016)
	assert(audio.timber_contact.playing and audio.timber_contact.stream == preload("res://audio/log_unload.wav"))
	assert(audio.timber_contact.global_position.is_equal_approx(unloading_at))
	audio.timber_contact.stop()
	game._help_at_target()
	assert(not audio.timber_contact.playing)
	if not game.timber_delivered or game._vehicle_payload() != 0.0 or game.wallet != balance + 20:
		printerr("Timber handover must unload and pay once")
		quit(1)
		return
	print("The boom aimed and poured, and the grapple collected, secured and delivered the log in gentle driving mode.")
	game._finish_quit(false)

func drive_timber_to_sawmill(game: Node) -> bool:
	const STEP := 1.0 / 60.0
	var car := game.ambulance as Node3D
	var mill: Vector3 = game.WorkVehicleYard.TIMBER_DELIVERY
	var arrow := Vector3.INF
	var reverse := false
	var crossed_tracks := false
	var last := car.position
	var stalled := 0.0
	for frame in 15000:
		var distance := Vector2(car.position.x - mill.x, car.position.z - mill.z).length()
		if frame % 8 == 0:
			game._update_route_arrows()
			reverse = game.turn_preview.visible and game.turn_preview.text == tr("Reverse")
			arrow = game.route_arrows[0].position if game.route_arrows[0].visible else Vector3.INF
		if car.position.z > 37 and car.position.z < 46 and absf(car.position.x + 237.65) < 1:
			crossed_tracks = true
		var goal := mill if distance < 4.0 else arrow
		game.mouse_gas = false
		game.mouse_brake = false
		if distance < .9 and absf(car.basis.z.z) > .94:
			game.mouse_brake = game.speed > .06
			if absf(game.speed) <= .06:
				game.mouse_steering = 0.0
				return crossed_tracks
		elif goal.is_finite():
			var offset := goal - car.position
			offset.y = 0.0
			var heading := car.basis.z * (1.0 if reverse else -1.0)
			var error := heading.signed_angle_to(offset.normalized(), Vector3.UP)
			game.mouse_steering = clampf(error * (2.4 if reverse else -2.4), -1.0, 1.0)
			var pace := 1.6 if reverse else lerpf(5.5, 1.4, clampf(absf(error) * 2.1, 0.0, 1.0))
			game.mouse_gas = not reverse and game.speed < minf(pace, maxf(.7, distance * .45))
			game.mouse_brake = reverse and game.speed > -pace and not (game.brake_held and is_zero_approx(game.speed))
		game._process(STEP)
		if car.position.distance_to(last) > .3:
			last = car.position
			stalled = 0.0
		else:
			stalled += STEP
		if stalled > 18:
			break
	printerr("Loaded timber truck stalled at ", car.position, ", next arrow ", arrow,
		", heading ", -car.basis.z, ", speed ", game.speed, ", crossing wait ", game.waiting_for_clear_crossing)
	var parked: Array[AABB] = game._visible_parked_bounds()
	for obstacle: AABB in game._road_obstacles(parked):
		if obstacle.grow(6.0).has_point(car.position):
			print("Nearby road obstacle: ", obstacle)
	var nearby_vehicles: Array = game.traffic_data + game.tram.road_cars
	for item: Dictionary in nearby_vehicles:
		if item.actor.position.distance_to(car.position) < 14.0:
			print("Nearby traffic: ", item.model.scene_file_path, ", position ", item.actor.position, ", speed ", item.speed)
	return false

func check_timber_stack(model: Node3D) -> void:
	var grain_map := preload("res://art/surfaces/timber_grain.png")
	assert(grain_map.get_image().has_mipmaps())
	var variations := {}
	var sections: Array[Vector3] = []
	var bunk := model.get_node("Log bunk") as MeshInstance3D
	var top := bunk.position.y + bunk.get_aabb().end.y
	for layer in 2:
		for i in 4 - layer:
			var stock := model.get_node("Timber stock %d %d" % [layer, i]) as Node3D
			var bark := stock.get_node("Bark") as MeshInstance3D
			var radius := (bark.mesh as CylinderMesh).top_radius
			assert(stock.visible and stock.get_child_count() == 1)
			assert(is_equal_approx(radius, bark.material_override.get_shader_parameter("radius")))
			assert(bark.material_override.get_shader_parameter("grain_map") == grain_map)
			var phase: float = bark.material_override.get_shader_parameter("variation")
			assert(not variations.has(phase))
			variations[phase] = true
			var p := Vector2(stock.position.x, stock.position.y)
			var contacts := 0
			for other in sections:
				var gap := p.distance_to(Vector2(other.x, other.y)) - radius - other.z
				assert(gap > -.001, "Stacked logs overlap")
				if absf(gap) < .001 and other.y < top + .3:
					contacts += 1
			if layer == 0:
				assert(absf(p.y - radius - top) < .001, "Log misses its bunk")
			else:
				assert(contacts == 2, "Top log must bridge two lower logs")
			sections.append(Vector3(p.x, p.y, radius))
