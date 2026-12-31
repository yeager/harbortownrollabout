extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func hold(game: Node3D, action: StringName, frames: int) -> void:
	Input.action_press(action)
	for i in frames:
		game._walk(1.0/60)
	Input.action_release(action)

func hoist_lines_follow(crane) -> bool:
	if crane.hoist_falls.size() != 2:
		return false
	for i in crane.hoist_falls.size():
		var fall: MeshInstance3D = crane.hoist_falls[i]
		var upper: Vector3 = crane.HOIST_SHEAVE_EXIT if i == 0 else crane.HOIST_DEAD_END
		var lower: Vector3 = crane.HOOK_SHEAVE_CENTER
		lower.x += crane.HOOK_SHEAVE_RADIUS * (-1.0 if i == 0 else 1.0)
		if fall.to_global(Vector3.DOWN*.5).distance_to(crane.boom_tip.to_global(upper)) > .002 \
				or fall.to_global(Vector3.UP*.5).distance_to(crane.hook.to_global(lower)) > .002:
			return false
	return true

func check_stabilizer_batches(crane: Node3D) -> void:
	var hardware := crane.get_node("Stabilizer hardware") as MeshInstance3D
	assert(hardware.is_visible_in_tree() and hardware.mesh.get_surface_count() == 4)
	# Per foot, five steel cylinders, three dark cylinders, six handle boxes and three stripes.
	var expected := [5*96, 3*96, 6*12, 3*12]
	for surface in 4:
		var arrays := hardware.mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var counts := [0,0,0,0]
		for index in indices:
			var pos := vertices[index]
			var foot := (2 if pos.z > 0 else 0) + (1 if pos.x > 0 else 0)
			counts[foot] += 1
			var z := 3.85 if pos.z > 0 else -2.185
			assert(absf(pos.z-z) < .20)
			if surface == 3:
				assert(absf(absf(pos.z-z-.181*signf(z))-.003) < .00001)
		assert(counts.count(expected[surface]*3) == 4)


func check_clearances(crane: Node3D) -> void:
	var fittings: Array[AABB] = []
	for label in ["Extended stabilizer*", "Stabilizer chassis cassette*", "Stabilizer slide collar*"]:
		for part: MeshInstance3D in crane.find_children(label, "MeshInstance3D", false, false):
			fittings.append((part.transform * part.get_aabb()).grow(.005))
	assert(fittings.size() == 10)
	for tyre: MeshInstance3D in crane.find_children("Road tyre*", "MeshInstance3D", false, false):
		for fitting in fittings:
			assert(not fitting.intersects(tyre.transform * tyre.get_aabb()))
	for label in ["Crane tread blocks", "Crane wheel arch guards"]:
		var batch := crane.get_node(label) as MultiMeshInstance3D
		var pattern := batch.multimesh
		if DisplayServer.get_name() == "headless": continue
		for i in pattern.instance_count:
			var bounds := batch.transform * pattern.get_instance_transform(i) * pattern.mesh.get_aabb()
			for fitting in fittings:
				assert(not fitting.intersects(bounds), label + " touches a stabilizer")

	var winding := crane.turret.get_node("Wire rope winding") as Node3D
	var cable := winding.get_child(0) as MeshInstance3D
	var barrel := crane.turret.get_node("Hoist winch drum") as MeshInstance3D
	var distant := crane.turret.get_node("Distant wound drum") as MeshInstance3D
	assert(cable.visibility_range_end == distant.visibility_range_begin and distant.visibility_range_begin > 0)
	assert(barrel.visibility_range_end == cable.visibility_range_end)
	assert(winding.position == barrel.position and barrel.position == distant.position)
	assert(distant.material_override == cable.material_override)
	var line := crane.turret.get_node("Winch rope to boom guide") as MeshInstance3D
	var start := line.transform * (Vector3.BACK * line.get_aabb().size.z * .5)
	var exit := winding.to_local(crane.turret.to_global(start))
	assert(exit.distance_to(Vector3(.16,.18,0)) < .001)
	var radial := winding.basis.y
	assert(absf(radial.dot(line.basis.z)) < .001)
	var nearest := INF
	for point in cable.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		nearest = minf(nearest, exit.distance_to(cable.transform * point))
	assert(nearest < .010)


func check_service_deck(crane: Node3D) -> void:
	var frame := crane.get_node("Crane carrier") as MeshInstance3D
	var bounds := frame.transform * frame.get_aabb()
	assert(bounds.size.is_equal_approx(Vector3(2.74,.61,8.35)))
	assert(bounds.get_center().is_equal_approx(Vector3(0,.92,0)))
	var faces := frame.transform * frame.mesh.get_faces()
	for side in [-1,1]:
		for axle in [-2.9,-1.47,1.56,2.95]:
			for dz in [-.36,0.0,.36]:
				var top := .54 + sqrt(.545*.545-dz*dz)
				var start := Vector3(side*.88,top,axle+dz)
				var stop := Vector3(side*1.38,top,axle+dz)
				for i in range(0,faces.size(),3):
					assert(Geometry3D.segment_intersects_triangle(start,stop,faces[i],faces[i+1],faces[i+2]) == null)
	var deck := crane.get_node("Carrier service deck") as MeshInstance3D
	assert(deck.mesh.get_surface_count() == 3)
	var doors := {}
	var bars := {}
	for surface in 3:
		var finish := deck.get_active_material(surface) as StandardMaterial3D
		assert((finish.metallic > .6) == (surface == 2))
		var points: PackedVector3Array = deck.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
		for point in points:
			# Below the tread plate, keep clear of both inner wheel arches.
			if point.y < 1.2:
				assert(point.z > -.875 and point.z < .965)
			assert(point.y < 1.4)
			var side := signf(point.x)
			if surface == 1:
				doors[Vector2(side,roundf((point.z-.04)/.59))] = true
			if point.y > 1.33:
				bars[Vector2(side,roundf((point.z-.04)/.118))] = true
	assert(doors.size() == 6 and bars.size() == 30)

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game._start_game()
	var crane = game.mobile_crane
	check_service_deck(crane)
	var shell := crane.get_node("Carrier cab") as Node3D
	var panes := 0
	var steel_parts := 0
	var rim_sectors := {}
	var wheel_pose := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(36)), Vector3(-.71,1.68,-3.56)).affine_inverse()
	var lip_corners := [{}, {}, {}]
	var windscreen := shell.get_node("Carrier windscreen") as MeshInstance3D
	for part: MeshInstance3D in shell.get_children():
		var finish := part.get_active_material(0) as BaseMaterial3D
		if finish.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
			assert(finish.albedo_color.a < .5 and part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
			assert(finish.cull_mode == BaseMaterial3D.CULL_DISABLED and finish.vertex_color_use_as_albedo)
			var colors: PackedColorArray = part.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
			assert(colors.size() == 6 and colors[0].a < colors[4].a)
			panes += 1
		elif finish.metallic > .5:
			steel_parts += 1
		else:
			# The four rear corners of each rubber lip must touch the actual pane.
			var points: PackedVector3Array = part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for point in points:
				var wheel_point := wheel_pose * part.transform * point
				var wheel_radius := Vector2(wheel_point.x, wheel_point.z).length()
				if absf(wheel_point.y) < .02 and absf(wheel_radius - .191) < .019:
					rim_sectors[posmod(roundi(atan2(wheel_point.z, wheel_point.x) * 12 / TAU), 12)] = true
				var local := windscreen.transform.affine_inverse() * part.transform * point
				if absf(local.z) > .0001 or absf(local.y + .1565) > .045:
					continue
				for i in 3:
					if absf(local.x - [-.5685,.1715,.9115][i]) < .19:
						lip_corners[i][local] = true
	for corners in lip_corners:
		assert(corners.size() == 4)
	assert(rim_sectors.size() >= 12, "The merged rim should surround the column on the driver side")
	assert(panes == 3 and steel_parts == 1 and shell.get_child_count() == 6)
	for time in [1,0]:
		game.time_mode = time
		game._update_daylight(0.0)
		if (crane.rear_tail_finish.emission_energy_multiplier > 0) != (time == 1) \
				or (crane.rear_plate_finish.emission_energy_multiplier > 0) != (time == 1) \
				or (crane.rear_plate_lens_finish.emission_energy_multiplier > 0) != (time == 1):
			fail("The crane's rear lights did not follow daylight")
			return
		if crane.boom_work_light.visible != (time == 1) \
				or (crane.boom_work_light.light_energy > 0) != (time == 1):
			fail("The crane's boom work light did not follow daylight")
			return
		for beam: SpotLight3D in crane.carrier_headlights:
			if beam.visible != (time == 1) or (beam.light_energy > 0) != (time == 1):
				fail("The crane's headlights did not follow daylight")
				return
	if crane.carrier_headlights.size() != 2:
		fail("The crane needs two front headlights")
		return
	var rear_bumper := crane.find_child("Rear carrier bumper", true, false) as MeshInstance3D
	var bumper_bounds := rear_bumper.transform * rear_bumper.get_aabb()
	for label in ["Axle", "Axle center casting", "Axle casting flange", "Suspension lower pin",
			"Suspension piston rod", "Suspension cylinder", "Suspension cylinder collar", "Wheel rim", "Wheel hub"]:
		var batch := crane.get_node(label) as MultiMeshInstance3D
		var expected := 4 if label in ["Axle", "Axle center casting"] else 8
		assert(batch.multimesh.instance_count == expected)
		# The dummy renderer returns identity for every MultiMesh transform.
		if DisplayServer.get_name() == "headless": continue
		for i in expected:
			var pose := batch.multimesh.get_instance_transform(i)
			var crosswise: bool = not label.begins_with("Suspension") or label == "Suspension lower pin"
			assert(pose.basis.y.is_equal_approx(Vector3.LEFT if crosswise else Vector3.UP))
			if label in ["Wheel rim", "Wheel hub"]:
				var z := float([-2.9,-1.47,1.56,2.95][i >> 1])
				var x := (1.38 if label == "Wheel rim" else 1.43) * (-1 if i % 2 == 0 else 1)
				assert(pose.origin.is_equal_approx(Vector3(x,.54,z)))
	var road_tyres: Array[Node] = crane.find_children("Road tyre*", "MeshInstance3D", true, false)
	if road_tyres.size() != 8:
		fail("The four-axle carrier needs eight road tyres")
		return
	var initial_carrier: Transform3D = crane.global_transform
	var initial_tyres: Array[Transform3D] = []
	var rear_tyre_edge := -INF
	for tyre: MeshInstance3D in road_tyres:
		initial_tyres.append(tyre.global_transform)
		var tyre_bounds: AABB = (crane.global_transform.affine_inverse() * tyre.global_transform) * tyre.get_aabb()
		rear_tyre_edge = maxf(rear_tyre_edge, tyre_bounds.end.z)
	check_stabilizer_batches(crane)
	check_clearances(crane)
	var rear_jacks := 0
	for jack: MeshInstance3D in crane.find_children("Stabilizer jack housing*", "MeshInstance3D", true, false):
		if jack.position.z <= 0.0:
			continue
		rear_jacks += 1
		var jack_bounds := jack.transform * jack.get_aabb()
		if jack_bounds.position.z <= rear_tyre_edge or jack_bounds.end.z >= bumper_bounds.position.z:
			fail("A rear stabilizer must sit between the rear tyres and bumper")
			return
	if rear_jacks != 2 or not is_finite(rear_tyre_edge):
		fail("Expected two rear stabilizers and mounted tyres")
		return
	print("Both rear stabilizers cleared the tyres and sat ahead of the rear bumper.")
	var pads: Array[Node] = crane.find_children("Composite stabilizer pad*", "MeshInstance3D", false, false)
	if pads.size() != 4:
		fail("The four stabilizers need ground pads")
		return
	for pad: MeshInstance3D in pads:
		var bounds := pad.global_transform * pad.get_aabb()
		var center := bounds.get_center()
		if absf(bounds.position.y - game._surface_height(center.x, center.z)) > .002:
			fail("A stabilizer pad is not resting on the ground")
			return
		var stabilizer_id := String(pad.name).trim_prefix("Composite stabilizer pad ")
		var foot := crane.get_node("Round stabilizer foot "+stabilizer_id) as MeshInstance3D
		var housing := crane.get_node("Stabilizer jack housing "+stabilizer_id) as MeshInstance3D
		var foot_bounds := foot.global_transform * foot.get_aabb()
		var lateral := Vector2(center.x,center.z)
		var foot_center := foot_bounds.get_center()
		var jack_center := housing.global_position
		if lateral.distance_to(Vector2(foot_center.x,foot_center.z)) > .002 \
				or lateral.distance_to(Vector2(jack_center.x,jack_center.z)) > .002 \
				or absf(foot_bounds.position.y - bounds.end.y) > .002:
			fail("A stabilizer foot must sit centred on its ground pad under the jack")
			return
	game.ambulance.hide()
	game.walker.show()
	game.walker.position = crane.to_global(crane.CONSOLE)
	if not game._on_foot_clear(game.walker.position):
		fail("The crane console is blocked")
		return
	game._help_at_target()
	if not crane.working:
		fail("The crane did not start from the site console")
		return
	game._toggle_camera_view()
	if not crane.cab_view or game.camera.global_position.distance_to(crane.turret.to_global(crane.OPERATOR_EYE)) > .002:
		fail("The crane camera did not move to the operator's eye position")
		return
	assert(game.listener.is_current() and game.listener.get_parent() == crane.turret)
	assert(game.listener.global_transform.is_equal_approx(game.camera.global_transform))
	var saved_rain: Vector2 = game.weather.intensity
	game.weather.intensity = Vector2.RIGHT
	game.vehicle_audio.update(game, .3)
	game._update_weather_audio(2.0, false, false)
	assert(game.weather.roof_audio.playing and is_equal_approx(game.vehicle_audio.street_loss_db, 8.0))
	game._toggle_camera_view()
	game.vehicle_audio.update(game, .3)
	game._update_weather_audio(2.0, false, false)
	assert(game.listener.position.is_equal_approx(crane.OPERATOR_EYE))
	assert(game.listener.global_basis.is_equal_approx(game.camera.global_basis))
	assert(not game.weather.roof_audio.playing and is_zero_approx(game.vehicle_audio.street_loss_db))
	game.weather.intensity = saved_rain
	game._toggle_camera_view()
	game._update_camera(0.0, true)
	if not game.camera_button.visible:
		fail("The camera button disappeared while operating the crane")
		return
	var hook_direction: Vector3 = game.camera.global_position.direction_to(crane.hook.global_position)
	if game.camera.global_basis.z.dot(hook_direction) > -.999:
		fail("The operator camera did not follow the hook")
		return
	game._toggle_camera_view()
	if crane.cab_view or game.camera.global_position.distance_to(crane.to_global(Vector3(10,9,-11))) > .002:
		fail("The crane camera did not return to the overview")
		return
	game._help_at_target()
	if crane.attached:
		fail("The hook picked up the beam from too high")
		return
	assert(not crane.coupling)
	hold(game,&"ui_down",40)
	assert(crane.winch.playing and crane.winch.get_parent() == crane.turret)
	var empty_pitch: float = crane.winch.pitch_scale
	hold(game,&"ui_down",65)
	assert(not crane.winch.playing)
	if not hoist_lines_follow(crane):
		fail("The two hoist lines detached from their reeving points")
		return
	game._help_at_target()
	if not crane.attached:
		fail("The lowered hook did not latch onto the beam")
		return
	check_slings(crane)
	assert(crane.coupling.playing and crane.coupling.get_parent() == crane.hook)
	var latch_pitch: float = crane.coupling.pitch_scale
	var initial_angle: float = crane.swing
	hold(game,&"ui_right",12)
	if not is_equal_approx(crane.swing,initial_angle):
		fail("The crane swung an unraised load")
		return
	assert(not crane.hydraulics)
	hold(game,&"ui_up",50)
	assert(crane.winch.playing and crane.winch.pitch_scale < empty_pitch)
	game.paused = true
	game.vehicle_audio.update(game, .01)
	assert(not crane.winch.playing and not crane.coupling.playing)
	game.paused = false
	hold(game,&"ui_up",50)
	assert(crane.winch.playing)
	if not hoist_lines_follow(crane):
		fail("The two hoist lines detached from their reeving points")
		return
	game.phone.toggle()
	game.vehicle_audio.update(game, .01)
	assert(not crane.winch.playing)
	hold(game,&"ui_right",12)
	game.phone.toggle()
	if not is_equal_approx(crane.swing,initial_angle):
		fail("The crane responded with the phone open")
		return
	hold(game,&"ui_right",221)
	check_slings(crane)
	game._update_camera(.016)
	assert(game.listener.global_position.distance_to(crane.turret.to_global(crane.OPERATOR_EYE)) < .002)
	assert(game.listener.global_basis.is_equal_approx(game.camera.global_basis))
	assert(crane.hydraulics.playing and not crane.winch.playing)
	if not hoist_lines_follow(crane):
		fail("The two hoist lines detached from their reeving points")
		return
	if absf(crane.swing-crane.DROP_ANGLE) > .052:
		fail("The controls could not position the crane over the drop pad")
		return
	# Check both ground-level landings from the cab, even when the hook is raised.
	var mixer_bounds: AABB = game.building_bounds[game.construction_site.pump_mixer_bounds]
	for angle: float in [crane.PICKUP_ANGLE, crane.DROP_ANGLE]:
		var station: Vector3 = crane.to_global(crane._at_angle(angle))
		var eye: Vector3 = crane.to_global(Vector3.UP * crane.turret.position.y + crane.OPERATOR_EYE.rotated(Vector3.UP, angle))
		var beam_space := AABB(station + Vector3(-2.01,.19,-.25), Vector3(4.02,.47,.50))
		if mixer_bounds.intersects(beam_space):
			fail("The beam or its 32 cm clearance overlapped the pump supply mixer")
			return
		for edge: float in [-1.69, 0.0, 1.69]:
			if mixer_bounds.intersects_segment(eye, station + Vector3(edge, .40, 0.0)) != null:
				printerr("Mixer bounds: ", mixer_bounds, " beam station: ", station)
				fail("The pump supply mixer blocked the beam from the operator cab")
				return
	var before: int = game.wallet
	game._help_at_target()
	if not crane.attached or crane.delivered or game.wallet != before \
			or game.phone.delivery_receipts.has(crane.HINT_DONE):
		fail("Trying to release too high must keep the beam attached without a payout")
		return
	hold(game,&"ui_down",160)
	game._help_at_target()
	game._help_at_target()
	assert(crane.coupling.playing and crane.coupling.pitch_scale < latch_pitch)
	if crane.attached or not crane.delivered or game.wallet != before+15 \
			or game.phone.delivery_receipts.count(crane.HINT_DONE) != 1:
		fail("Dropping the beam did not award once")
		return
	assert(not crane.master_link.visible and not crane.slings.visible)
	if not crane.global_transform.is_equal_approx(initial_carrier):
		fail("The carrier moved during the lift")
		return
	for i in road_tyres.size():
		if not road_tyres[i].global_transform.is_equal_approx(initial_tyres[i]):
			fail("A carrier tyre moved during the lift")
			return
	game._change_seat()
	assert(game.listener.is_current() and game.listener.get_parent() == game.walker and game.listener.position.is_equal_approx(Vector3.UP * 1.6))
	assert(not crane.coupling.playing and not crane.hydraulics.playing)
	game.queue_free()
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	if not resume:
		fail("The completed lift did not save a checkpoint")
		return
	resume.pressed.emit()
	crane = game.mobile_crane
	if game.wallet != before + 15:
		fail("The completed lift reward did not survive reloading")
		return
	var receipt: int = game.phone.delivery_receipts.find(crane.HINT_DONE)
	if receipt < 0 or game.phone.delivery_receipts.count(crane.HINT_DONE) != 1 \
			or game.phone.delivery_receipt_vehicles.get(receipt) != "Mobile crane":
		fail("The completed lift must restore exactly one delivery receipt")
		return
	if crane.working or not crane.delivered or crane.beam_load.position.x <= 0.0:
		fail("The completed lift could not be restored")
		return
	print("Crane pickup, safe swing, phone lockout, drop and saved completion verified.")
	game._finish_quit(false)

func check_slings(crane) -> void:
	assert(crane.master_link.visible and crane.slings.visible)
	var near_rig := crane.slings.get_child(0) as MeshInstance3D
	var far_rig := crane.slings.get_child(1) as MeshInstance3D
	assert(near_rig.mesh.get_surface_count() == 1 and far_rig.mesh.get_faces().size() == 72)
	assert(near_rig.visibility_range_end == far_rig.visibility_range_begin)
	var ring: TorusMesh = crane.master_link.mesh
	var joint: Vector3 = crane.master_link.global_position - Vector3.UP * (ring.outer_radius + ring.inner_radius) * .5
	var vertices: PackedVector3Array = near_rig.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var half := vertices.size() >> 1
	for i in 2:
		var x := -1.21 if i == 0 else 1.21
		var eye: Vector3 = crane.beam_load.to_global(Vector3(x,.245,0))
		var pin := eye + eye.direction_to(joint) * .026
		var pin_ends := 0
		var rim := 0
		for vertex in vertices.slice(i * half, (i + 1) * half):
			var point: Vector3 = crane.slings.to_global(vertex)
			if absf(absf(vertex.z) - .046) < .0001 and Vector2(point.x,point.y).distance_to(Vector2(pin.x,pin.y)) < .001:
				pin_ends += 1
			if point.distance_to(joint) < .012:
				rim += 1
		assert(pin_ends == 2 and rim > 0)
