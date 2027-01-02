extends SceneTree
## Exercise each road vehicle through the menu and the normal driving routine.

func _initialize() -> void:
	call_deferred("check_gallery")

# Spinning an empty hub would pass the distance check even with a missing tyre.
func visible_wheel(pivot: Node3D) -> bool:
	var diameter := 2.0 * float(pivot.get_meta("radius"))
	for part: MeshInstance3D in pivot.find_children("*", "MeshInstance3D", true, false):
		if not part.layers or not part.is_visible_in_tree() or not part.mesh:
			continue
		var size := (part.global_transform * part.get_aabb()).size
		if size.y >= diameter * .85:
			return true
	return false


# The gallery drives synchronously, so flush the same body update as _process
# after each input change. Keep checking the fleet if one variant fails.
var local_failures := 0

func local_failure(game, problem: String) -> void:
	local_failures += 1
	printerr("Local body ", game.vehicle_index, "/", game.local_bodies.selected[game.vehicle_index], " ", problem)


# Exercise the background path before selecting any vehicle from the gallery.
# Each tyre already owns its nested fittings. Check both parking paths.
func check_parked_wheel_parts(exterior: Node3D) -> void:
	var wheels := exterior.find_children("Parked wheel*", "Node3D", false, false)
	assert(wheels.size() == 4)
	for wheel in wheels:
		match exterior.get_meta("body_key"):
			"crew":
				assert(wheel.find_children("Staggered tire tread*", "MeshInstance3D", true, false).size() == 1)
				assert(wheel.find_children("Brake rotor behind spokes*", "MeshInstance3D", true, false).size() == 1)
			"rallyec":
				assert(wheel.find_children("Moulded sidewall line*", "MeshInstance3D", true, false).size() == 2)
				assert(wheel.find_children("Tyre valve cap*", "MeshInstance3D", true, false).size() == 1)


func check_parked_trim(exterior: Node3D) -> void:
	var key: String = exterior.get_meta("body_key")
	if key not in ["crew", "rallyec"]:
		return
	var covered := {}
	for batch: MultiMeshInstance3D in exterior.find_children("Static detail instances*", "MultiMeshInstance3D", true, false):
		var sources: Array = batch.get_meta("static_detail_sources")
		assert(batch.visible and batch.multimesh.instance_count == sources.size())
		var finish := batch.material_override as BaseMaterial3D
		assert(finish and not finish.vertex_color_use_as_albedo)
		for slot in BaseMaterial3D.TEXTURE_MAX:
			assert(not finish.get_texture(slot))
		var mesh := batch.multimesh.mesh
		var faces := mesh.get_faces()
		var normals: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
		for index in sources.size():
			var part: MeshInstance3D = sources[index]
			assert(not covered.has(part) and not part.visible and part.get_parent() == batch.get_parent())
			covered[part] = true
			assert(part.get_active_material(0) == finish and part.mesh.get_faces() == faces)
			var other: PackedVector3Array = part.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
			assert(normals.size() == other.size())
			for i in normals.size():
				assert(normals[i].distance_to(other[i]) < .001)
			if DisplayServer.get_name() != "headless":
				assert(part.transform.is_equal_approx(batch.multimesh.get_instance_transform(index)))
	assert(covered.size() == (56 if key == "crew" else 79))


# Background fixtures surrender their branches. Parking the live car must
# instead leave its wheels intact for the next driving frame.
func check_wheel_transfer(game) -> void:
	var pivot := Node3D.new()
	game.add_child(pivot)
	pivot.position = Vector3(3, 1, -5)
	var mount := Node3D.new()
	pivot.add_child(mount)
	mount.rotation.y = .3
	var tyre := MeshInstance3D.new()
	tyre.mesh = CylinderMesh.new()
	tyre.position.x = .27
	mount.add_child(tyre)
	var hub := MeshInstance3D.new()
	hub.mesh = BoxMesh.new()
	tyre.add_child(hub)
	var inverse := pivot.global_transform.affine_inverse()
	var expected := inverse * tyre.global_transform
	for transfer in [false, true]:
		var wheel := Node3D.new()
		game.local_bodies._park_wheel_parts(pivot, wheel, inverse, transfer)
		assert(wheel.get_child_count() == 1)
		var parked := wheel.get_child(0) as MeshInstance3D
		assert(parked.transform.is_equal_approx(expected) and parked.mesh == tyre.mesh)
		assert((parked == tyre) == transfer and (parked.get_child(0) == hub) == transfer)
		assert(mount.get_child_count() == (0 if transfer else 1))
		wheel.free()
	pivot.free()


func check_local_bays(game) -> void:
	check_wheel_transfer(game)
	var local = game.local_bodies
	var original: Node3D = game.vehicle_model
	var original_wheels: Array = game.player_wheels.duplicate()
	var limited: bool = game.limit_parked_vehicle_view
	game.limit_parked_vehicle_view = false
	game._update_parked_render_distance()
	var deadline := Time.get_ticks_msec() + 45000
	while Time.get_ticks_msec() < deadline:
		local.prepare_bays(game, .25)
		if not local.decoder and local.pending_id < 0:
			break
		await process_frame
	assert(not local.decoder and local.failed.is_empty())
	assert(game.vehicle_model == original and game.player_wheels == original_wheels)
	var count := 0
	for id: int in local.PARKABLE:
		var parked: Node3D = game.parked_cars[id]
		if not parked.visible:
			continue
		var exterior := parked.get_node("Parked exterior")
		assert(exterior.get_meta("body_key") == local.selected[id])
		var panel: MeshInstance3D = exterior.get_child(0).find_children("*", "MeshInstance3D", true, false)[0]
		if local.selected[id] in ["red", "orange"]:
			var cluster := exterior.find_child("Rear light clusters", true, false) as MeshInstance3D
			if cluster:
				assert(cluster.lod_bias > 1.0)
				for surface in cluster.mesh.get_surface_count():
					var data := RenderingServer.mesh_get_surface(cluster.mesh.get_rid(), surface)
					assert(not data.get("lods", []).is_empty())
		if local.selected[id] == "wing":
			assert(is_equal_approx(panel.lod_bias, .5))
		if id == game.VACUUM_TRUCK:
			assert(exterior.find_children("Rolling wheel*", "Node3D", true, false).size() == 8)
			assert(is_equal_approx(game._parked_driver_door_z(id), -4.06))
			assert(not parked.get_child(0).visible)
			count += 1
			continue
		var paint: Texture2D = panel.get_active_material(0).get_shader_parameter("paint")
		assert(paint and maxi(paint.get_width(), paint.get_height()) <= 1024)
		if id == game.PETERBILD:
			check_parked_sleeper(parked)
			count += 1
			continue
		assert(not parked.get_child(0).visible)
		check_parked_wheel_parts(exterior)
		check_parked_trim(exterior)
		count += 1
	assert(count >= local.PARKABLE.size() - 1)
	# Exercise shutdown while the renderer is no longer advancing frames.
	assert(local.parking_images)
	local.decoder = Thread.new()
	var path: String = local.folder.path_join(local.selected[game.FAMILY_ESTATE] + ".glb")
	var started: Error = local.decoder.start(local._decode.bind(path))
	assert(started == OK)
	local.stop_loading()
	assert(not local.decoder and not local.parking_images)
	game.limit_parked_vehicle_view = limited
	game._update_parked_render_distance()
	print("Prepared ", count, " parked bodies without changing the driving rig.")


func check_parked_sleeper(parked: Node3D) -> void:
	var host := parked.get_child(0) as Node3D
	assert(host.visible and not host.find_child("Long hood", true, false).visible)
	assert(parked.find_children("Trailer articulation", "Node3D", true, false).size() == 1)
	assert(host.find_child("Trailer articulation", true, false).visible)
	assert(host.find_children("Rolling wheel*", "Node3D", true, false).size() == 18)
	var cab := parked.get_node("Parked exterior").find_child("Sleeper tractor", true, false) as MeshInstance3D
	assert(cab.visible and cab.mesh.get_surface_count() == 3)
	var pods := host.find_children("Trailer tail lamps*", "MeshInstance3D", true, false)
	assert(pods.size() == 2)
	for pod: MeshInstance3D in pods:
		var lens := pod.get_active_material(0) as ShaderMaterial
		assert(lens and lens.get_shader_parameter("lamps") == Vector4.ZERO)


func check_local_parking(game) -> void:
	var id: int = game.vehicle_index
	if id not in game.local_bodies.PARKABLE:
		return
	var parked: Node3D = game.parked_cars[id]
	var shell: Node3D = game.local_bodies.shell
	var live: MeshInstance3D = shell.find_children("*", "MeshInstance3D", true, false)[0]
	if shell.get_meta("body_key") == "wing":
		assert(is_equal_approx(live.lod_bias, 1.0))
	var hubs: Array[Vector3] = []
	for pivot: Node3D in game.player_wheels:
		hubs.append(game.ambulance.to_local(pivot.global_position))
	for interior in [true, false]:
		game.cockpit_view = interior
		game.local_bodies.update(game)
		game._set_parked_pose(id, parked.transform)
		assert(game.cockpit_view == interior and shell.visible == (not interior or id in [game.GOLF_CART, game.PETERBILD] or shell.get_meta("body_key") in ["midsize", "trail"]))
		assert(shell.get_parent() == game.vehicle_model)
		var exterior := parked.get_node("Parked exterior")
		if id == game.PETERBILD:
			check_parked_sleeper(parked)
			assert(hubs.size() == 10 and game.semitrailer.wheels.size() == 8)
			continue
		assert(not parked.get_child(0).visible)
		var panels := exterior.get_node("Local coachwork")
		if id == game.VACUUM_TRUCK:
			var optics := panels.find_child("Tanker optics", true, false) as MeshInstance3D
			var dark := optics.get_active_material(0) as ShaderMaterial
			assert(dark and dark != game.local_bodies.finish)
			assert(dark.get_shader_parameter("lamps") == Vector4.ZERO)
			assert(hubs.size() == 8 and game.local_bodies.tag_axle.size() == 2)
			continue
		var body: MeshInstance3D = panels.find_children("*", "MeshInstance3D", true, false)[0]
		assert(body.mesh == live.mesh)
		var idle := body.get_active_material(0) as ShaderMaterial
		assert(idle and idle != game.local_bodies.finish)
		assert(idle.get_shader_parameter("lamps") == Vector4.ZERO)
		assert(idle.get_shader_parameter("front_beam") == 0.0)
		var wheels := exterior.find_children("Parked wheel*", "Node3D", false, false)
		check_parked_wheel_parts(exterior)
		assert(hubs.size() == 4)
		for i in wheels.size():
			var wheel := wheels[i] as Node3D
			assert(wheel.position.distance_to(hubs[i]) < .001)
			assert(wheel.get_child_count() > 0)
		assert(exterior.has_node("Roof warning bar") == (id == game.XC60_POLICE and game.local_bodies.selected[id] == "x5"))


func check_pumper_locker(game) -> void:
	var locker = game.driven_fire_locker
	var shell: Node3D = game.local_bodies.shell
	var panel := shell.find_child("Rescue pumper", true, false) as MeshInstance3D
	assert(panel and panel.mesh.get_surface_count() == 2)
	var shutter := panel.get_active_material(1) as ShaderMaterial
	assert(shutter and shutter == locker.fitted_shutter and is_zero_approx(locker.lift))
	var coil: MeshInstance3D = locker.hose_pack.get_node("Continuous wound hose")
	for delta in [.15, .32, 1.0]:
		locker.advance(delta, true)
		game.local_bodies.update(game)
		assert(shell.visible and not locker.panel.layers and coil.layers and coil.is_visible_in_tree())
		assert(is_equal_approx(shutter.get_shader_parameter("lift"), locker.lift))
		assert(locker.work_lights.all(func(lamp): return lamp.visible))
	assert(locker.lift > 1.4 and locker.equipment_case.visible and locker.couplings.visible)
	for group in [locker.hose_pack, locker.couplings, locker.equipment_case]:
		for part: MeshInstance3D in group.find_children("*", "MeshInstance3D", true, false):
			var box := panel.global_transform.affine_inverse() * part.global_transform * part.get_aabb()
			assert(box.position.x > .77 and box.end.x < 1.198)
			assert(box.position.y > .59 and box.end.y < .59 + locker.lift)
			assert(box.position.z > .02 and box.end.z < 1.69)
	game.cockpit_view = true
	game.local_bodies.update(game)
	assert(not shell.visible and not locker.fitted_shutter and locker.position.is_zero_approx())
	locker.advance(.24, false)
	game.cockpit_view = false
	game.local_bodies.update(game)
	assert(shell.visible and is_equal_approx(shutter.get_shader_parameter("lift"), locker.lift))
	locker.advance(2.0, false)
	game.local_bodies.update(game)
	assert(shell.visible and is_zero_approx(shutter.get_shader_parameter("lift")))
	assert(not coil.is_visible_in_tree() and not locker.couplings.visible and not locker.equipment_case.visible)


func check_local_headlights(game) -> void:
	# Several hosts batch both lenses in a single mesh. A beam at the
	# combined bounding-box centre would light the road from the grille.
	var sides := {}
	for beam: SpotLight3D in game.headlights:
		var origin: Vector3 = game.ambulance.to_local(beam.global_position)
		if origin.z < 0 and absf(origin.x) > .1:
			sides[signf(origin.x)] = true
	if not sides.has_all([-1.0, 1.0]):
		local_failure(game, "expected dipped beams on both sides, got %d beams" % game.headlights.size())
	var previous_time: int = game.time_mode
	for night in [true, false]:
		game.time_mode = 1 if night else 0
		game._update_daylight(0)
		game.local_bodies.update(game)
		var tail: Vector4 = game.local_bodies.finish.get_shader_parameter("lamps")
		if not is_equal_approx(tail.x, .75 if night else .18):
			local_failure(game, "fitted rear position lights must follow daylight, got %s" % tail.x)
		var beam_energy: float = game.local_bodies.finish.get_shader_parameter("front_beam")
		if (beam_energy > 0) != night or not game.headlights.all(
				func(beam: SpotLight3D): return beam.is_visible_in_tree() == night and (beam.light_energy > 0) == night):
			local_failure(game, "dipped beams and fitted headlights must follow daylight")
	game.time_mode = previous_time
	game._update_daylight(0)
	game.local_bodies.update(game)


func check_local_lamps(game, brake: bool, reverse: bool, indicator: int) -> void:
	var bodies = game.local_bodies
	bodies.update(game)
	var lamps: Vector4 = bodies.finish.get_shader_parameter("lamps")
	if not bodies.shell.is_visible_in_tree() or (lamps.x < 2.39 if brake else lamps.x >= 1.0) \
			or (lamps.y < 1.99 if reverse else lamps.y > 0) or lamps.z != indicator:
		local_failure(game, "expected brake=%s reverse=%s indicator=%d, got %s" % [brake, reverse, indicator, lamps])
	for lens in bodies.lens_finishes:
		if lens.get_shader_parameter("lamps") != lamps:
			local_failure(game, "rear lens did not follow the body lamps")


func check_local_steering(game, direction: int) -> void:
	for joint: Node3D in game.local_bodies.tag_axle:
		assert(signf(joint.rotation.y) == direction)
	if signf(game.steering) != direction:
		local_failure(game, "unexpected steering input %s" % game.steering)
	var sides := {}
	for pivot: Node3D in game.player_wheels:
		var joint := pivot.get_parent() as Node3D
		if joint not in game.front_knuckles:
			continue
		var hub: Vector3 = game.ambulance.to_local(pivot.global_position)
		if hub.z < 0 and visible_wheel(pivot) and is_equal_approx(joint.rotation.y, -game.steering * deg_to_rad(33)):
			sides[signf(hub.x)] = true
	if not sides.has_all([-1.0, 1.0]):
		local_failure(game, "both visible front tyres must follow steering %s" % game.steering)
	var wheel: Node3D = game.cabin_wheel
	if not wheel:
		local_failure(game, "missing steering wheel")
		return
	if game.local_bodies.shell.get_meta("body_key") in ["graphite", "pearl", "x5", "touring", "executive", "roadster", "yellow", "steel", "cart", "farmcab", "citrine", "patrol", "e30", "turboj", "rallyec", "medkl", "response", "tridem", "midsize", "trail"]:
		var arms: Array = game.road_driver.get_meta("arms")
		for i in 2:
			var hand: Node3D = arms[i].get_node("Hand")
			var side := -1.0 if i == 0 else 1.0
			var radial := Vector3.RIGHT * side
			if game.vehicle_index in [0, 73]:
				radial = radial.rotated(game.cabin_wheel_axis, side * deg_to_rad(18.0))
			var target := wheel.to_global(radial * game.grip_radius)
			if game.vehicle_index == game.DOCTOR_CAR:
				target = wheel.to_global(game.driver_control_grip_points[i])
			if game.local_bodies.shell.get_meta("body_key") in ["executive", "steel", "cart"]:
				target = wheel.get_node("Left grip" if i == 0 else "Right grip").global_position
			if hand.to_global(game.PALM_GRIP).distance_to(target) >= .005:
				local_failure(game, "Driver lost contact with the turning wheel")
	var turn: Basis = game.cabin_wheel_rest_basis.inverse() * wheel.basis
	var angle := turn.get_rotation_quaternion().get_angle()
	if direction == 0:
		if angle > .001:
			local_failure(game, "steering wheel did not centre")
	elif angle < .01 or turn.get_rotation_quaternion().get_axis().dot(game.cabin_wheel_axis) * direction > -.99:
		local_failure(game, "steering wheel did not follow steering %s" % game.steering)


func check_local_cabin(game, character: String) -> void:
	var wheel: Node3D = game.cabin_wheel
	if not wheel or game.local_bodies.shell.is_visible_in_tree() != (game.vehicle_index in [game.GOLF_CART, game.PETERBILD] or game.local_bodies.shell.get_meta("body_key") in ["midsize", "trail"]):
		local_failure(game, "missing cockpit or obstructing exterior for " + character)
		return
	if game.local_bodies.shell.get_meta("body_key") == "yellow":
		var rim := wheel.get_node("Steering rim") as MeshInstance3D
		var controls := TriangleMesh.new()
		controls.create_from_faces(rim.mesh.get_faces())
		var origin := rim.to_local(game.camera.global_position)
		for needle: Node3D in [game.analog_speed_needle, game.e33_tachometer_needle]:
			assert(controls.intersect_segment(origin, rim.to_local(needle.global_position)).is_empty(),
				"Wheel hides a dial center for " + character)
	var eye: Vector3 = game.ambulance.to_local(game.camera.global_position)
	var hub: Vector3 = game.ambulance.to_local(wheel.global_position)
	if eye.y <= hub.y or eye.z <= hub.z or absf(eye.x - hub.x) > .15:
		local_failure(game, "%s camera at %s is not behind the steering wheel at %s" % [character, eye, hub])
	var parts := wheel.find_children("*", "MeshInstance3D", true, false)
	if wheel is MeshInstance3D:
		parts.append(wheel)
	for part: MeshInstance3D in parts:
		if part.mesh and part.is_visible_in_tree() and (part.layers & game.camera.cull_mask) \
				and (part.global_transform * part.get_aabb()).size.length() > .2:
			return
	local_failure(game, "no visible steering rim for " + character)


func check_patrol_hubs(shell: Node3D, rims: Array, moving: bool) -> void:
	var corners := {}
	for rim: MeshInstance3D in rims:
		var hub := shell.to_local(rim.global_position)
		var track := 1.653 if hub.z < 0 else 1.657
		assert((shell.global_basis.inverse() * rim.global_basis.x).x * hub.x > 0)
		assert(absf(absf(hub.x) * 2 - track) < .002)
		assert(absf(absf(hub.z) - 1.4325) < .001 and absf(hub.y - .37055) < .001)
		assert(rim.layers and rim.mesh == preload("res://scripts/cross_spoke_wheel.gd").split_spoke())
		if moving:
			assert(absf(rim.get_parent().get_meta("radius") - .37055) < .001)
			assert(rim.position.length() < .001)
		corners[Vector2(signf(hub.x), signf(hub.z))] = true
	assert(corners.size() == 4)


func check_permanent_shell(host: Node3D, shell: Node3D) -> void:
	assert(shell and host.is_ancestor_of(shell))
	if shell.find_child("Patrol SUV", true, false):
		var moving := host.name != &"VolvaPatrolSUV"
		check_patrol_hubs(shell, host.find_children("Performance tire*", "MeshInstance3D", true, false), moving)
		if moving:
			var driver := host.get_node("TrafficOccupants/Driver") as Node3D
			var rim := host.find_child("Patrol steering rim", true, false) as MeshInstance3D
			assert(rim.layers and driver.get_node("Hair").layers)
			var bounds := (host.global_transform.affine_inverse() * rim.global_transform) * rim.get_aabb()
			for arm in driver.get_meta("arms"):
				var hand := arm.get_node("Hand") as Node3D
				assert(bounds.grow(.005).has_point(host.to_local(hand.to_global(preload("res://scripts/main.gd").PALM_GRIP))))
	var hidden := 0
	var live := 0
	for part: GeometryInstance3D in host.find_children("*", "GeometryInstance3D", true, false):
		if shell.is_ancestor_of(part):
			assert(part.layers and part.is_transform_notification_enabled())
			live += 1
		elif not part.layers and part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			assert(not part.is_transform_notification_enabled(), String(part.name))
			hidden += 1
	assert(hidden > 0 and live > 0)


func check_warning_flash(game, finish: ShaderMaterial) -> bool:
	var carrier := game.local_bodies.shell.find_child("Roadside carrier", true, false) as MeshInstance3D
	var board: ShaderMaterial
	if carrier:
		if carrier.mesh.get_surface_count() != 2:
			printerr("Missing the warning board on the roadside carrier")
			return false
		board = carrier.get_active_material(1) as ShaderMaterial
		if not board or board.shader != preload("res://scripts/roadside_board.gdshader"):
			printerr("Missing the roadside warning light shader")
			return false
		# Check the actual lens positions and keep the module above the rear lights.
		var arrays := carrier.mesh.surface_get_arrays(1)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var groups: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var lights := {}
		if points.size() != groups.size():
			return false
		for i in points.size():
			var point := points[i]
			if point.y < .79:
				printerr("Warning board overlaps the lower light cluster")
				return false
			var group := roundi(groups[i].x)
			if group > 3:
				group -= 3
			if group == 1:
				var station := Vector2i(roundi(point.x / .172), roundi((point.y - 2.03) / .172))
				if absi(station.x) != absi(station.y) or absi(station.x) > 4:
					return false
				lights[station] = true
			elif group != 0:
				if point.y < 3.0 or group != (2 if point.x < 0 else 3):
					return false
				lights[group] = true
		if lights.size() != 19:
			printerr("Expected seventeen cross lenses and two warning beacons")
			return false
	var prior_lights: bool = game.lights_on
	var prior_steady: bool = game.steady_player_lights
	var prior_calm: bool = game.calm_mode
	var prior_phase: float = game.light_phase
	var matched := true
	for state in ["off", "left", "right", "steady", "calm", "off"]:
		game.lights_on = state != "off"
		game.steady_player_lights = state == "steady"
		game.calm_mode = state == "calm"
		game.light_phase = .6 if state == "right" else 0.0
		game.local_bodies.update(game)
		var lamps: Vector4 = finish.get_shader_parameter("lamps")
		if board and board.get_shader_parameter("lamps") != lamps:
			printerr("Roadside warning board out of sync in ", state)
			matched = false
		if lamps.w != {"off":0, "left":-1, "right":1, "steady":2, "calm":2}[state]:
			printerr("Incorrect fitted warning lamps in ", state)
			matched = false
	game.lights_on = prior_lights
	game.steady_player_lights = prior_steady
	game.calm_mode = prior_calm
	game.light_phase = prior_phase
	game.local_bodies.update(game)
	return matched

func check_classic_tail(panel: MeshInstance3D, finish: ShaderMaterial) -> bool:
	var bounds := panel.get_aabb()
	var shell := TriangleMesh.new()
	if not shell.create_from_faces(panel.mesh.get_faces()):
		return false
	# Match each circuit to the crown of its own lens, clear of the metal surround.
	var lenses := {"rear_glass": Vector3(.866,.074,.076), "rear_indicator": Vector3(.746,.062,.025), "rear_reverse": Vector3(.687,.044,.026)}
	for circuit in lenses:
		var lens: Vector3 = lenses[circuit]
		var zone: Vector4 = finish.get_shader_parameter(circuit)
		var radius := Vector2(zone.z * bounds.size.x * .5, zone.w * bounds.size.y)
		if radius.x > lens.y or radius.y > lens.z or radius.x < .8 * lens.y or radius.y < .8 * lens.z:
			return false
		for side in [-1, 1]:
			var x: float = bounds.position.x + bounds.size.x * (.5 + .5 * side * zone.x)
			var y := bounds.position.y + bounds.size.y * zone.y
			if absf(x - side * .878) > .003 or absf(y - lens.x) > .003:
				return false
			var hit := shell.intersect_segment(Vector3(x,y,3.0), Vector3(x,y,2.5))
			if hit.is_empty() or absf(hit.position.z - 2.783) > .003:
				return false
	return true


func check_winged_coupe(game, supercar: bool) -> bool:
	var expected := "Yellow supercar" if supercar else "Winged coupe"
	var body := game.local_bodies.shell.find_child(expected, true, false) as MeshInstance3D
	if not body or body.mesh.get_faces().size() > 75000 * 3:
		return false
	var bounds := body.get_aabb()
	var length := 4.943 if supercar else 4.572
	var height := 1.136 if supercar else 1.322
	if supercar and (absf(bounds.size.x - 2.273) > .005 or absf(bounds.position.z + 2.581) > .005):
		return false
	if absf(bounds.size.z - length) > .005 or absf(bounds.end.y - height) > .005:
		return false
	if supercar:
		if not game.local_bodies.finish.get_shader_parameter("supercar_lamps"):
			return false
		# Each outlet must have a raised circular lip and a recessed bore.
		var panel := TriangleMesh.new()
		if not panel.create_from_faces(body.mesh.get_faces()):
			return false
		for side in [-1, 1]:
			var centre := Vector3(side * .303, .633, 2.4)
			for step in 12:
				var radial := Vector3.RIGHT.rotated(Vector3.BACK, (step * 3 + .5) * TAU / 36.0)
				var lip := centre + radial * .058
				var bore := centre + radial * .036
				var rim_hit := panel.intersect_segment(lip, lip + Vector3.FORWARD * .4)
				var bore_hit := panel.intersect_segment(bore, bore + Vector3.FORWARD * .4)
				if rim_hit.is_empty() or bore_hit.is_empty():
					return false
				if rim_hit.position.z < 2.264 or rim_hit.position.z - bore_hit.position.z < .04:
					return false
	# A reversed shell still fits the axles. Check both ends of the high wing in vehicle space.
	var transform: Transform3D = game.ambulance.global_transform.affine_inverse() * body.global_transform
	var corners := {}
	var vertices: PackedVector3Array = body.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for point in vertices:
		var local := transform * point
		if local.y > (1.0 if supercar else 1.18) and absf(local.x) > (.75 if supercar else .65):
			if local.z < 1.7:
				return false
			corners[signf(local.x)] = true
	return corners.size() == 2 and local_wheels_clear(game, true, true, .12 if supercar else .155)


func local_wheels_clear(game, include_rear: bool, check_liners: bool = false, half_width: float = .1, liner_x := .45) -> bool:
	# Enclose each spinning wheel throughout the normal +/-33 degree steering range.
	var panels: Array = game.local_bodies.shell.find_children("*", "MeshInstance3D", true, false)
	if panels.is_empty() or game.front_knuckles.size() != 2:
		return false
	var inverse: Transform3D = game.ambulance.global_transform.affine_inverse()
	var faces := PackedVector3Array()
	for panel: MeshInstance3D in panels:
		faces.append_array(inverse * panel.global_transform * panel.mesh.get_faces())
	if faces.is_empty():
		return false
	var shell := TriangleMesh.new() if check_liners else null
	if check_liners and not shell.create_from_faces(faces):
		return false
	var pivots: Array = game.front_knuckles.duplicate()
	if include_rear:
		for wheel: Node3D in game.player_wheels:
			if (inverse * wheel.global_position).z > 0.0:
				pivots.append(wheel)
		if pivots.size() != (6 if game.vehicle_index in [game.LADDER_TRUCK, game.REFUSE] else 4):
			return false
	for pivot: Node3D in pivots:
		var hub := inverse * pivot.global_position
		var steers := hub.z < 0.0
		var radius := 0.0
		var reach := 0.0
		for part: MeshInstance3D in pivot.find_children("*", "MeshInstance3D", true, false):
			if not part.layers or not part.is_visible_in_tree():
				continue
			for vertex: Vector3 in inverse * part.global_transform * part.mesh.get_faces():
				var p := vertex - hub
				var rolling := Vector2(p.y, p.z).length()
				var lateral := absf(p.x)
				var angle := minf(deg_to_rad(33.0), atan2(rolling, lateral)) if steers else 0.0
				reach = maxf(reach, lateral * cos(angle) + rolling * sin(angle))
				radius = maxf(radius, p.length() if steers else rolling)
		if check_liners:
			# Check both the recessed backing and curved roof at three stations.
			var key: String = game.local_bodies.selected.get(game.vehicle_index, "")
			var min_reach: float = {"cart": .183, "hatch": .215, "steel": .226}.get(key, .23)
			var min_radius: float = {"cart": .225, "hatch": .289}.get(key, .292)
			if radius < min_radius or reach < (min_reach if steers else half_width):
				return false
			# Keep the outer sampling rays inside the smaller cart tyre's radius.
			for offset in [-.10, 0.0, .10]:
				var start := hub + Vector3(0, .16 if key == "cart" else .22, offset)
				var back := shell.intersect_ray(start, Vector3.LEFT * signf(hub.x))
				var roof := shell.intersect_ray(start, Vector3.UP)
				if back.is_empty() or roof.is_empty() or absf(back.position.x - liner_x * signf(hub.x)) > .001:
					return false
		elif radius < .35 or reach < (.25 if steers else .1):
			return false
		# Separate each triangle from the swept volume laterally or along
		# a radial axis through its centre. Leave at least 5 mm of clearance.
		for i in range(0, faces.size(), 3):
			var a := faces[i] - hub
			var b := faces[i+1] - hub
			var c := faces[i+2] - hub
			if minf(a.x, minf(b.x, c.x)) > reach + .005 or maxf(a.x, maxf(b.x, c.x)) < -reach - .005:
				continue
			if minf(a.y, minf(b.y, c.y)) > radius + .005:
				continue
			# A tall carrier panel can clear the entire sweep along the longitudinal
			# axis even when its centre points well above the back edge of the tyre.
			if minf(a.z, minf(b.z, c.z)) > radius + .005 or maxf(a.z, maxf(b.z, c.z)) < -radius - .005:
				continue
			var axis := a + b + c
			# The steering radius encloses the whole wheel in a sphere.
			# Try a 3D separating plane for recessed corners before the radial test.
			if steers:
				var direction := axis.normalized()
				if minf(direction.dot(a), minf(direction.dot(b), direction.dot(c))) >= radius + .005:
					continue
			axis.x = 0.0
			axis = axis.normalized()
			if minf(axis.dot(a), minf(axis.dot(b), axis.dot(c))) < radius + .005:
				printerr("Local wheel envelope reaches shell triangle ", i / 3, " at hub ", hub)
				return false
	return true

func check_coupe_controls(game) -> void:
	assert(not game.paint_surfaces.is_empty())
	for surface in game.paint_surfaces:
		assert(surface.original == Color("#e5c661"))
		var tint: Color = game.saved_vehicle_paint.get(game._paint_model_name(), surface.original)
		assert(surface.paint.albedo_color == tint and surface.coat.albedo_color == tint)
	var pivot: Node3D = game.cabin_wheel
	var rim := pivot.get_node("Steering rim") as MeshInstance3D
	var bar := pivot.get_node("Steering wheel hub") as MeshInstance3D
	assert(rim.visible and rim.layers != 0 and bar.layers == 0)
	assert(bar.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	assert(rim.mesh.get_surface_count() == 1 and rim.get_active_material(0).vertex_color_use_as_albedo)
	assert(rim.position.is_zero_approx() and rim.basis.z.dot(game.cabin_wheel_axis) > .9999)
	assert(absf(rim.get_aabb().size.x - .302) < .0001)
	assert(absf(rim.get_aabb().size.y - .302) < .0001)
	var points: PackedVector3Array = rim.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for side in [-1, 1]:
		var grip: Vector3 = Vector3.RIGHT * side * game.grip_radius
		var distance := INF
		for vertex in points:
			distance = minf(distance, grip.distance_to(rim.transform * vertex))
		assert(absf(distance - .015) < .001, "Hand target left the leather grip")


func check_wheel_trim(pivot: Node3D, cockpit: bool, steering: bool) -> bool:
	var electric := steering and pivot.has_node("Teslo steering wheel hub")
	var suv := steering and pivot.has_node("Steering wheel airbag pad")
	var label := "Rally wheel trim"
	var patterns := ["Wheel spoke*", "Wheel bolt*"]
	var counts := [15, 5]
	if suv:
		label = "SUV steering controls"
		patterns = ["Steering wheel thumb key*", "Steering wheel thumb control pod*", "Steering wheel lower fork*"]
		counts = [9, 2, 2]
		if not pivot.get_node("Steering wheel rim").layers:
			return false
	elif steering:
		label = "Grouped steering spokes" if electric else "Steering hub and spokes"
		patterns = ["Teslo steering spoke*" if electric else "Saav steering spoke*"]
		counts = [3 if electric else 4]
	var trim := pivot.get_node_or_null(label) as MeshInstance3D
	if steering and (not trim or trim.lod_bias != .5):
		return false
	if not trim or trim.visible == cockpit or not trim.layers or trim.mesh.get_surface_count() != counts.size():
		return false
	var combined := trim.mesh.get_faces()
	var offset := 0
	var inverse := pivot.global_transform.affine_inverse()
	for surface in counts.size():
		var pieces := pivot.find_children(patterns[surface], "MeshInstance3D", true, false)
		if suv:
			if surface == 0:
				pieces.append(pivot.get_node("Steering wheel airbag pad"))
		elif electric:
			if not pivot.get_node("Teslo steering wheel hub").layers:
				return false
		elif steering:
			pieces.append(pivot.get_node("Saav steering hub"))
		if pieces.size() != counts[surface]:
			return false
		for part: MeshInstance3D in pieces:
			if (part.layers != 0) != cockpit or part.get_active_material(0) != trim.get_active_material(surface):
				return false
			var points := inverse * part.global_transform * part.mesh.get_faces()
			for point in points:
				if offset >= combined.size() or point.distance_to(combined[offset]) > .0005:
					return false
				offset += 1
	return offset == combined.size()


func check_red_coupe_size(game, panel: MeshInstance3D) -> bool:
	var relative: Transform3D = game.ambulance.global_transform.affine_inverse() * panel.global_transform
	# Measure the wings below the mirrors. The tyres set ground level.
	var lower := AABB()
	var roof := 0.0
	for point: Vector3 in relative * panel.mesh.get_faces():
		roof = maxf(roof, point.y)
		if point.y < .8:
			lower = lower.expand(point)
	return absf(lower.size.z - 4.345) < .001 and absf(lower.size.x - 1.680) < .001 and absf(roof - 1.370) < .001


func check_fitted_wheel(game, wheel: MeshInstance3D, width: float, diameter: float) -> bool:
	if wheel.get_parent() not in game.player_wheels:
		return false
	# Measure the rubber outside the alloy lip. The centre cap projects beyond it.
	var bounds := AABB()
	for point in wheel.mesh.get_faces():
		if Vector2(point.y, point.z).length() > .21:
			bounds = bounds.expand(point * wheel.scale)
	return bounds.size.is_equal_approx(Vector3(width, diameter, diameter))


func check_glazed_loader(game, cab: MeshInstance3D) -> bool:
	if cab.mesh.get_surface_count() != 4:
		return false
	var glass := cab.get_active_material(2) as StandardMaterial3D
	if not glass or glass.transparency not in [BaseMaterial3D.TRANSPARENCY_ALPHA, BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS] \
			or glass.albedo_color.a <= .1 or glass.albedo_color.a >= .7:
		return false
	var to_vehicle: Transform3D = game.ambulance.global_transform.affine_inverse() * cab.global_transform
	# Sight lines from outside must cross glass before any opaque panel.
	for surface in 4:
		var arrays := cab.mesh.surface_get_arrays(surface)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var faces := PackedVector3Array()
		for index in arrays[Mesh.ARRAY_INDEX]:
			faces.append(to_vehicle * points[index])
		var panel := TriangleMesh.new()
		if not panel.create_from_faces(faces):
			return false
		if surface == 0 or surface == 3:
			var comb := game.vehicle_model.find_child("LoadingCombPivot", true, false) as Node3D
			if not comb:
				return false
			var pivot: Vector3 = game.ambulance.to_local(comb.global_position)
			var carrier := comb.find_child("Loading comb carrier", true, false) as MeshInstance3D
			if not carrier or not carrier.layers:
				return false
			var arm: Vector3 = game.ambulance.to_local(carrier.global_position) - pivot
			# Test the crossbar at each degree, including the rest and dump poses.
			for degree in 146:
				var centre := pivot + arm.rotated(Vector3.LEFT, deg_to_rad(degree))
				for station in range(-10, 11):
					var rear := centre + Vector3(station * .1, 0, -.105)
					if not panel.intersect_segment(rear + Vector3.BACK * 2, rear).is_empty():
						printerr("Loading comb blocked at ", degree, " degrees, station ", station)
						return false
		for side in [-1.0, 1.0]:
			for height in [2.4, 2.61]:
				var front := Vector3(side * .55, height, -4.25)
				var door := Vector3(side * 1.6, height, -3.32)
				# Stop the lower ray in front of the steering column.
				var depth := .70 if height < 2.5 else 1.15
				for ray in [[front, Vector3.BACK * depth], [door, Vector3.LEFT * side]]:
					if panel.intersect_segment(ray[0], ray[0] + ray[1]).is_empty() == (surface == 2):
						return false
	for label in ["Driver seat back", "Cab dashboard", "Steering wheel rim"]:
		var part := game.vehicle_model.find_child(label, true, false) as MeshInstance3D
		if not part or not part.layers or not part.is_visible_in_tree():
			return false
	return true

func check_rally_intakes(car: Node3D) -> bool:
	# UV islands differ between bars. Check the finish after vehicle setup.
	var groups := car.find_children("Bumper intake*", "MultiMeshInstance3D", true, false)
	if groups.size() != 6:
		return false
	for group: MultiMeshInstance3D in groups:
		var finish := group.material_override as StandardMaterial3D
		if not finish or finish.next_pass or group.material_overlay:
			return false
		for slot in BaseMaterial3D.TEXTURE_MAX:
			if finish.get_texture(slot):
				return false
	return true

func check_rally_wells(car: Node3D) -> bool:
	var wells := car.find_child("Rally wheel wells", true, false) as MeshInstance3D
	var liner := TriangleMesh.new()
	if not wells or not liner.create_from_faces(wells.transform * wells.mesh.get_faces()):
		return false
	var body := car.find_child("Sculpted body and open wheel arches", true, false) as MeshInstance3D
	var panel := TriangleMesh.new()
	if not body or not panel.create_from_faces(body.transform * body.mesh.get_faces()):
		return false
	# Each outer rim must stay behind the body panel, including at the sills.
	for point: Vector3 in wells.transform * wells.mesh.get_faces():
		if absf(point.x) < .75 or Vector2(point.y - .293, absf(point.z) - 1.112).length() < .35:
			continue
		var outward := Vector3.RIGHT * signf(point.x)
		var hit := panel.intersect_ray(point + outward * .15, -outward)
		if hit.is_empty() or absf(hit.position.x) < absf(point.x):
			return false
	for side in [-1, 1]:
		for axle in [-1.112, 1.112]:
			var center := Vector3(side * .75, .293, axle)
			for offset in [-.10, 0., .10]:
				var start := center + Vector3(0, .28, offset)
				var back := liner.intersect_ray(start, Vector3.LEFT * side)
				var roof := liner.intersect_ray(start, Vector3.UP)
				if back.is_empty() or roof.is_empty():
					return false
				var expected_x := .625 if axle < 0 else .455
				if absf(back.position.x - side * expected_x) > .001 or roof.position.y < .585:
					return false
		# Looking past the rear tire must hit the lining before the cabin paint.
		for angle in [-.15, -.30, -.45]:
			var sample_point := Vector3(side * .75, .293 + .30 * cos(angle), -1.112 - .30 * sin(angle))
			var direction: Vector3 = Vector3.LEFT * side
			var lining_hit := liner.intersect_ray(sample_point, direction)
			var body_hit := panel.intersect_ray(sample_point, direction)
			if lining_hit.is_empty() or body_hit.is_empty():
				return false
			if absf(lining_hit.position.x) <= absf(body_hit.position.x):
				return false
	return true


func check_rally_spoiler(car: Node3D) -> bool:
	var wing := car.find_child("Trailing edge spoiler", true, false) as MeshInstance3D
	var body := car.find_child("Sculpted body and open wheel arches", true, false) as MeshInstance3D
	var supports := car.find_children("Molded rear spoiler pedestal*", "MeshInstance3D", true, false)
	if not wing or not body or supports.size() != 2:
		return false
	var blade := wing.transform * wing.get_aabb()
	if not is_equal_approx(blade.end.y, .973) or not is_equal_approx(blade.size.y, .070):
		return false
	var deck := TriangleMesh.new()
	var lip := TriangleMesh.new()
	if not deck.create_from_faces(body.transform * body.mesh.get_faces()) or not lip.create_from_faces(wing.transform * wing.mesh.get_faces()):
		return false
	for support: MeshInstance3D in supports:
		var post := TriangleMesh.new()
		if not post.create_from_faces(support.transform * support.mesh.get_faces()):
			return false
		var x := (support.transform * support.get_aabb()).get_center().x
		for z in [-1.635, -1.71, -1.80, -1.90, -1.935]:
			var above := Vector3(x, 1.5, z)
			var below := Vector3(x, .6, z)
			var foot := post.intersect_ray(below, Vector3.UP)
			var top := post.intersect_ray(above, Vector3.DOWN)
			var hatch := deck.intersect_ray(above, Vector3.DOWN)
			var underside := lip.intersect_ray(below, Vector3.UP)
			if foot.is_empty() or top.is_empty() or hatch.is_empty() or underside.is_empty():
				return false
			if foot.position.y > hatch.position.y or top.position.y < underside.position.y or underside.position.y <= hatch.position.y:
				return false
	return true

func check_tourer_front(model: Node3D) -> bool:
	for pattern in ["Grille clipped diamond bar*", "Lower intake clipped diamond bar*"]:
		if model.find_children(pattern, "MeshInstance3D", true, false).size() != 1:
			return false
	var body := model.find_child("Pressed coupe body", true, false) as MeshInstance3D
	var bonnet := TriangleMesh.new()
	if not bonnet.create_from_faces(body.transform * body.mesh.get_faces()):
		return false
	var housings := model.find_children("Inset headlamp bezel*", "MeshInstance3D", true, false)
	for housing: MeshInstance3D in housings:
		var direction := housing.basis.y
		var vertices: PackedVector3Array = housing.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for vertex in vertices:
			if vertex.y < 0:
				continue
			var point := housing.transform * vertex
			var hit := bonnet.intersect_ray(point + direction * .1, -direction)
			if hit.is_empty():
				return false
			var gap := direction.dot(point - hit.position)
			if gap < .001 or gap > .045:
				printerr("Lamp clearance ", gap, " at ", vertex)
				return false
	return housings.size() == 4

func check_camper_lamps(game) -> bool:
	var signals = game.driven_turn_signals
	var hitch := game.vehicle_model.get_node_or_null("Trailer articulation") as Node3D
	var expected := 3 if hitch else 2
	var trim := game.vehicle_model.find_child("Coach window seals and vent trim", true, false) as MeshInstance3D
	if trim == null or trim.mesh.get_surface_count() != 1 or trim.get_aabb().size.x < 2.31:
		return false
	if game.camper_glazing.get_shader_parameter("skyline") != preload("res://environment/portland_landing_pad.exr"):
		return false
	var finish := trim.get_active_material(0) as ShaderMaterial
	if not finish or finish.shader != preload("res://environment/camper_trim.gdshader"):
		return false
	var trim_faces := trim.mesh.get_faces()
	var blades := Vector2i.ZERO
	for i in range(0, trim_faces.size(), 3):
		var normal := (trim_faces[i + 2] - trim_faces[i]).cross(trim_faces[i + 1] - trim_faces[i]).normalized()
		if normal.y > .55 and normal.y < .59 and absf(normal.x) > .8:
			blades[0 if normal.x < 0 else 1] += 1
	# Two triangles per blade, eight blades per vent, two vents per side.
	if blades != Vector2i(32, 32):
		return false
	var glass := game.vehicle_model.find_child("Living area and overcab glass", true, false) as MeshInstance3D
	if not glass or glass.mesh.get_surface_count() != 1 or glass.get_active_material(0) != game.camper_glazing:
		return false
	for index in [game.MATREX, game.AIRSTRIM]:
		var parked: Node3D = game.parked_cars[index]
		for part: MeshInstance3D in [glass, trim]:
			var other := parked.find_child(String(part.name), true, false) as MeshInstance3D
			if not other or other == part or other.mesh != part.mesh:
				printerr("Expected shared motorhome geometry with separate nodes for ", part.name)
				return false
	# Check the actual glazing in each opening after combining the seven panes.
	var panes := {}
	for point: Vector3 in glass.mesh.get_faces():
		if point.y > 2.4:
			panes["roof"] = true
		elif absf(point.x) > 1.15:
			var bay := 0 if point.z > 0 else (1 if point.z > -2.0 else 2)
			panes[Vector2i(int(signf(point.x)), bay)] = true
	if panes.size() != 7 or (hitch != null) != (game.vehicle_index == game.AIRSTRIM):
		return false
	for side in [-1, 1]:
		signals.advance(side, 0, true)
		var lamps: Array = signals.left if side < 0 else signals.right
		if lamps.size() != expected:
			return false
		var mounts := {}
		for lamp: MeshInstance3D in lamps:
			var lens := lamp.get_parent() as MeshInstance3D
			var rim := lens.get_parent() as MeshInstance3D
			if not lamp.visible or game.ambulance.to_local(lamp.global_position).x * side <= 0:
				return false
			if hitch and str(rim.name).begins_with("Rear lamp surround") != hitch.is_ancestor_of(lens):
				return false
			mounts[str(rim.name).get_slice("_", 0)] = true
			var faces: PackedVector3Array = lens.transform.affine_inverse() * rim.mesh.get_faces()
			var half: Vector3 = lens.mesh.size * .5
			var depth := Vector3.BACK * half.z
			for dx in [-.95, 0, .95]:
				for dy in [-.95, 0, .95]:
					var point := Vector3(dx * half.x, dy * half.y, 0)
					var hit := false
					for i in range(0, faces.size(), 3):
						if Geometry3D.segment_intersects_triangle(point-depth, point+depth, faces[i], faces[i+1], faces[i+2]) != null:
							hit = true
							break
					if not hit:
						printerr("Unsupported camper indicator ", rim.name, point)
						return false
		if not mounts.has_all(["Headlamp housing", "Rear LED housing"]) or (hitch and not mounts.has("Rear lamp surround")):
			return false
	signals.advance(0, 0, false)
	return true


func check_left_indicator_cycle(game) -> bool:
	var signals = game.driven_turn_signals
	var prior_steady: bool = game.steady_player_lights
	var prior_calm: bool = game.calm_mode
	game.steady_player_lights = false
	game.calm_mode = false
	var prior_steering: float = game.steering
	game.steering = -.65
	game._update_traffic(0.0)
	var only_left_lit: bool = signals.direction == -1 \
		and signals.left.all(func(lamp: MeshInstance3D): return lamp.visible) \
		and not signals.right.any(func(lamp: MeshInstance3D): return lamp.visible)
	game._update_traffic(.41)
	var blinked_off: bool = signals.direction == -1 \
		and not (signals.left + signals.right).any(func(lamp: MeshInstance3D): return lamp.visible)
	game.steering = 0.0
	game._update_traffic(0.0)
	var cancelled: bool = signals.direction == 0 \
		and not (signals.left + signals.right).any(func(lamp: MeshInstance3D): return lamp.visible)
	game.steering = prior_steering
	game.steady_player_lights = prior_steady
	game.calm_mode = prior_calm
	return only_left_lit and blinked_off and cancelled

func check_coupe_lights(game) -> bool:
	var model: Node3D = game.vehicle_model
	var signals = game.driven_turn_signals
	for side in [-1, 1]:
		signals.advance(side, 0, true)
		var lamps: Array = signals.left if side < 0 else signals.right
		var ends := {}
		for lamp: MeshInstance3D in lamps:
			if not lamp.visible or game.ambulance.to_local(lamp.global_position).x * side <= 0:
				return false
			var front := model.to_local(lamp.global_position).z > 0
			ends[front] = true
			var target := "Moulded front apron*" if front else "Wraparound smoked tail light housing*"
			var panel := model.find_child(target, true, false) as MeshInstance3D
			if not panel:
				return false
			var lens := lamp.get_parent() as MeshInstance3D
			var faces: PackedVector3Array = (lens.global_transform.affine_inverse() * panel.global_transform) * panel.mesh.get_faces()
			var half: Vector3 = lens.mesh.size * .5
			var span := Vector3.BACK * .06
			for dx in [-.95, 0, .95]:
				for dy in [-.95, 0, .95]:
					var p := Vector3(dx * half.x, dy * half.y, 0)
					var hit := false
					for i in range(0, faces.size(), 3):
						var contact = Geometry3D.segment_intersects_triangle(p-span, p+span, faces[i], faces[i+1], faces[i+2])
						if contact != null and absf(contact.z) <= half.z:
							hit = true
							break
					if not hit:
						printerr("Unsupported coupe lens ", side, front, p)
						return false
		if lamps.size() != 2 or ends.size() != 2:
			return false
	signals.advance(0, 0, false)
	return true

func check_y5_wheels(game) -> bool:
	for scene in [
		preload("res://vehicles/luxury_suv.glb"),
		preload("res://vehicles/traffic_suv_blue.glb"),
		preload("res://vehicles/traffic_suv_silver.glb"),
	]:
		var model := scene.instantiate() as Node3D
		root.add_child(model)
		var front := 0
		var rear := 0
		for mesh in model.find_children("*", "MeshInstance3D", true, false):
			if not (mesh.name.begins_with("Performance tire") or mesh.get_parent().name.begins_with("Performance tire")):
				continue
			var bounds: AABB = (model.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
			var axle := bounds.get_center().z
			if absf(bounds.size.y - bounds.size.z) > .001 or absf(absf(axle) - 1.4875) > .001 or absf(bounds.position.y) > .001:
				printerr("Y5 tire is out of round, off its axle, or above the road in ", scene.resource_path)
				model.free()
				return false
			if axle < 0.0:
				front += 1
			else:
				rear += 1
		if front != 2 or rear != 2:
			printerr("Expected two Y5 tires per axle in ", scene.resource_path)
			model.free()
			return false
		var pivots: Array[Node3D] = game._rig_wheels(model)
		if pivots.size() != 4:
			printerr("Expected four rolling Y5 wheels in ", scene.resource_path)
			model.free()
			return false
		for pivot in pivots:
			var valves := pivot.find_children("Tire valve*", "MeshInstance3D", false, false)
			var caliper := pivot.get_parent().find_child("Red brake caliper*", false, false)
			if valves.size() != 3 or not caliper:
				printerr("Y5 wheel valves must roll with the rim and calipers must stay on the knuckle in ", scene.resource_path)
				model.free()
				return false
		model.free()
	return true

func check_wipers(game, spindle_pattern: String) -> bool:
	var spindles: Array[Node] = game.vehicle_model.find_children(spindle_pattern, "MeshInstance3D", true, false)
	var pivots: Array[Node3D] = game.wiper_pivots
	var expected_count := 2
	if game.vehicle_index in [game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE]:
		spindles.append_array(game.vehicle_model.find_children("Rear wiper spindle", "MeshInstance3D", true, false))
		expected_count = 3
	if game.vehicle_index == game.QUATTRO:
		spindles.append_array(game.vehicle_model.find_children("Rear wiper spindle cap", "MeshInstance3D", true, false))
		expected_count = 3
	if game.vehicle_index == game.XC60_POLICE:
		spindles.append_array(game.vehicle_model.find_children("Rear wiper pivot cap", "MeshInstance3D", true, false))
		expected_count = 3
	if spindles.size() != expected_count or pivots.size() != expected_count:
		return false
	for i in pivots.size():
		var spindle := spindles[i] as MeshInstance3D
		if not pivots[i].global_position.is_equal_approx(spindle.to_global(spindle.get_aabb().get_center())):
			return false
	game.weather.intensity = Vector2.RIGHT
	if game.vehicle_index in [game.QUATTRO, game.FAMILY_ESTATE]:
		var window_name := "Hatch glass" if game.vehicle_index == game.QUATTRO else "Tailgate glass"
		if not check_rear_wiper_clearance(game, window_name):
			return false
	elif game.vehicle_index == game.A_TRACTOR:
		if not check_tractor_wiper_clearance(game):
			return false
	else:
		game._advance_wipers(PI / 5.4)
	if game.vehicle_index == game.XC60_POLICE:
		var model: Node3D = game.vehicle_model
		var blade := pivots.back().find_child("Rear wiper rubber edge", false, false) as MeshInstance3D
		var brake_lamp := model.find_child("Centre brake lamp", true, false) as MeshInstance3D
		if not blade or not brake_lamp:
			return false
		var inverse := model.global_transform.affine_inverse()
		var blade_bounds := (inverse * blade.global_transform) * blade.get_aabb()
		var lamp_bounds := (inverse * brake_lamp.global_transform) * brake_lamp.get_aabb()
		if blade_bounds.end.y+.01 >= lamp_bounds.position.y:
			return false
	var swept := pivots.all(func(pivot: Node3D): return not pivot.basis.is_equal_approx(Basis.IDENTITY))
	game.weather.intensity = Vector2.ZERO
	game._advance_wipers(TAU)
	return swept and pivots.all(func(pivot: Node3D): return pivot.basis.is_equal_approx(Basis.IDENTITY))

func check_tractor_wiper_clearance(game) -> bool:
	var model: Node3D = game.vehicle_model
	var screen := model.find_child("Raked wraparound windscreen", true, false) as MeshInstance3D
	var blades := model.find_children("Windscreen wiper rubber edge*", "MeshInstance3D", true, false)
	if not screen or blades.size() != 2:
		return false
	var screen_to_model := model.global_transform.affine_inverse() * screen.global_transform
	var vertices := screen.mesh.get_faces()
	var plane := Plane(screen_to_model * vertices[0], screen_to_model * vertices[1], screen_to_model * vertices[2])
	var outline := PackedVector2Array()
	for vertex in vertices:
		var point := screen_to_model * vertex
		outline.append(Vector2(point.x, point.y))
	outline = Geometry2D.convex_hull(outline)
	for sample in range(17):
		if sample:
			game._advance_wipers(PI / (16.0 * 5.4))
		for blade: MeshInstance3D in blades:
			var blade_to_model := model.global_transform.affine_inverse() * blade.global_transform
			for vertex in blade.mesh.get_faces():
				var point := blade_to_model * vertex
				var gap := plane.distance_to(point)
				if gap < -.0005 or gap > .01 or not Geometry2D.is_point_in_polygon(Vector2(point.x, point.y), outline):
					printerr("A-tractor wiper misses the windscreen at sweep sample ", sample, ", gap=", gap)
					return false
	return true

func check_rear_wiper_clearance(game, window_name: String) -> bool:
	var car: Node3D = game.vehicle_model
	var window := car.find_child(window_name, true, false) as MeshInstance3D
	var blade := car.find_child("Rear wiper rubber edge", true, false) as MeshInstance3D
	if not window or not blade:
		return false
	var glass_to_car := car.global_transform.affine_inverse() * window.global_transform
	var glass_vertices := window.mesh.get_faces()
	var glass_triangles: Array[PackedVector2Array] = []
	for i in range(0, glass_vertices.size(), 3):
		var triangle := PackedVector2Array()
		for vertex in glass_vertices.slice(i, i + 3):
			var point := glass_to_car * vertex
			triangle.append(Vector2(point.x, point.z))
		glass_triangles.append(triangle)
	for sample in range(9):
		if sample > 0:
			game._advance_wipers(PI / (8.0 * 5.4))
		var blade_to_car := car.global_transform.affine_inverse() * blade.global_transform
		for vertex in blade.mesh.get_faces():
			var point := blade_to_car * vertex
			var projected := Vector2(point.x, point.z)
			if not glass_triangles.any(func(triangle: PackedVector2Array): return Geometry2D.is_point_in_polygon(projected, triangle)):
				printerr("The rear wiper blade left ", window_name, " at sweep sample ", sample)
				return false
	return true

func check_estate_mirrors(model: Node3D) -> void:
	var pair := model.find_child("Estate mirrors", true, false)
	assert(pair and not model.find_child("Mirror", true, false))
	var housing := pair.get_node("Housing") as MeshInstance3D
	var pane := pair.get_node("Glass") as MeshInstance3D
	var shell := housing.mesh.get_faces()
	var glass := pane.mesh.get_faces()
	assert(shell.size() + glass.size() <= 376 * 3)
	# Probe from behind the car, including the corners nearest the arm.
	for side in [-1, 1]:
		for dx in [-.069, 0.0, .069]:
			for dy in [-.034, 0.0, .034]:
				var offset := Vector3(dx, dy, -.035).rotated(Vector3.UP, deg_to_rad(13.0))
				var point := Vector3(.946, 1.108, .590) + offset
				point.x *= side
				var start := point + Vector3.FORWARD * .10
				var end := point + Vector3.BACK * .001
				for faces in [shell, glass]:
					var hit := false
					for i in range(0, faces.size(), 3):
						if Geometry3D.segment_intersects_triangle(start, end, faces[i], faces[i+1], faces[i+2]) != null:
							hit = true
							break
					assert(hit == (faces == glass), "Estate mirror glass missing or obstructed")


func check_convertible_reflectors(car: Node3D) -> bool:
	var inserts := car.find_child("Passive ruby reflector", true, false) as MeshInstance3D
	if not inserts or not inserts.mesh or not is_equal_approx(inserts.lod_bias, .65) \
			or inserts.mesh.surface_get_array_index_len(0) > 6500 * 3:
		return false
	var points: PackedVector3Array = inserts.transform * inserts.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	# Each moulded rib should stand about a millimetre above the curved insert.
	for side in [-1, 1]:
		for rib in range(-4, 5):
			var offset := rib * .011
			var depth := 1.878 + .008 * sqrt(1.0 - pow(offset / .061, 2))
			var tip := Vector3(side * .340 + offset, .269, -depth - .001)
			var found := false
			for point in points:
				if point.distance_squared_to(tip) < .0004 * .0004:
					found = true
					break
			if not found:
				printerr("Missing convertible reflector rib at ", tip)
				return false
	return true

func check_family_estate_identity(car: Node3D) -> bool:
	var shell := car.find_child("White estate body", true, false) as MeshInstance3D
	if not shell:
		return false
	var enamel := shell.get_active_material(0) as StandardMaterial3D
	if not enamel:
		return false
	# Match the post-import enamel that preserves panel contrast in direct sunlight.
	if enamel.resource_name != "Glacier white enamel" or enamel.albedo_color.to_html(false) != "bec1c2":
		return false
	var lettering := car.find_children("ARASH lettering*", "MeshInstance3D", true, false)
	if lettering.size() != 2:
		return false
	for plate_name in ["Front registration plate", "Rear registration plate"]:
		var plate := car.find_child(plate_name, true, false) as MeshInstance3D
		if not plate:
			return false
		var plate_center := car.to_local(plate.to_global(plate.get_aabb().get_center()))
		var centered_text := false
		for part: MeshInstance3D in lettering:
			var text_center := car.to_local(part.to_global(part.get_aabb().get_center()))
			var delta := text_center - plate_center
			if absf(delta.x) < .04 and absf(delta.y) < .04 and delta.z * signf(plate_center.z) > 0 and absf(delta.z) < .03:
				centered_text = true
				break
		if not centered_text:
			return false
	return true

func gallery_groups_cover_tiles(game, categories: Array) -> bool:
	var seen := {}
	for category: String in categories:
		if category != "Favorite vehicles":
			for vehicle_name: String in game.GALLERY_GROUPS[category]:
				seen[vehicle_name] = true
	for workplace: Dictionary in game.WorkplaceActivities.ENTRIES:
		seen[workplace.name] = true
	for tile: Button in game.vehicle_selector.get_children():
		if not seen.has(tile.get_meta("vehicle_name")):
			printerr("Vehicle is missing from the gallery categories: ", tile.text)
			return false
	return true

func gallery_tab_matches(game, category: String) -> bool:
	var expected: Array = Array(game.favorites) if category == "Favorite vehicles" else game.GALLERY_GROUPS[category].duplicate()
	for workplace: Dictionary in game.WorkplaceActivities.ENTRIES:
		if game.WorkplaceActivities.gallery_category(workplace.id) == category:
			expected.append(workplace.name)
	for tile: Button in game.vehicle_selector.get_children():
		var vehicle_name: String = tile.get_meta("vehicle_name")
		if tile.visible != (vehicle_name in expected):
			printerr("Incorrect visibility for ", vehicle_name, " in ", category)
			return false
	return true

func check_gallery_tabs(game) -> bool:
	await process_frame
	await process_frame
	var panel_rect: Rect2 = game.overlay_panel.get_global_rect()
	var window_size := root.size
	var categories: Array = game.GALLERY_GROUPS.keys() + ["Favorite vehicles"]
	if game.category_tabs.columns != 6 or game.category_tabs.get_child_count() > 12:
		printerr("Category tabs must fit in two rows")
		return false
	for category: String in game.GALLERY_GROUPS:
		var count: int = game.GALLERY_GROUPS[category].size()
		for workplace: Dictionary in game.WorkplaceActivities.ENTRIES:
			if game.WorkplaceActivities.gallery_category(workplace.id) == category:
				count += 1
		if count > game.vehicle_selector.columns * 2:
			printerr("Gallery category still requires vehicle scrolling: ", category)
			return false
	if game.gallery_category != "Emergency vehicles" or game.category_tabs.get_child_count() != categories.size():
		printerr("The gallery must open on Emergency vehicles and show all category tabs")
		return false
	if not gallery_groups_cover_tiles(game, categories):
		return false
	for index in categories.size():
		var tab: Button = game.category_tabs.get_child(index)
		tab.button_pressed = true
		tab.pressed.emit()
		await process_frame
		await process_frame
		var category: String = categories[index]
		if game.gallery_category != category or game.overlay_panel.get_global_rect() != panel_rect or root.size != window_size:
			printerr("The gallery must keep its size when switching to ", category)
			return false
		if not gallery_tab_matches(game, category):
			return false
		if category != "Favorite vehicles":
			var scroll_bar: VScrollBar = game.gallery_scroll.get_v_scroll_bar()
			if scroll_bar.max_value > scroll_bar.page + 1.0:
				printerr("Vehicle gallery still scrolls in ", category)
				return false
	TranslationServer.set_locale("fi")
	await process_frame
	var construction_tab: Button = game.category_tabs.get_child(categories.find("Construction"))
	if construction_tab.accessibility_name != "Rakennuskoneet":
		printerr("Category accessibility name did not follow the language change")
		return false
	var specialist_tab: Button = game.category_tabs.get_child(categories.find("Specialist machines"))
	if specialist_tab.accessibility_name != "Erikoiskoneet":
		printerr("Specialist category accessibility name did not follow the language change")
		return false
	TranslationServer.set_locale("en")
	await process_frame
	var first_tab: Button = game.category_tabs.get_child(0)
	first_tab.button_pressed = true
	first_tab.pressed.emit()
	var favorite_tab: Button = game.category_tabs.get_child(-1)
	var first_vehicle := game.vehicle_selector.get_children().filter(func(tile: Button): return tile.visible)[0] as Button
	var star := first_vehicle.get_node("Favorite") as Button
	star.button_pressed = true
	favorite_tab.button_pressed = true
	favorite_tab.pressed.emit()
	await process_frame
	await process_frame
	if not first_vehicle.is_visible_in_tree() or game.overlay_panel.get_global_rect() != panel_rect or root.size != window_size:
		printerr("Adding a favorite must show it without resizing the gallery")
		return false
	star.grab_focus()
	star.button_pressed = false
	await process_frame
	await process_frame
	if first_vehicle.visible or not favorite_tab.has_focus() or game.overlay_panel.get_global_rect() != panel_rect or root.size != window_size:
		printerr("Removing the last favorite must keep the gallery size and return focus to the tab")
		return false
	first_tab.button_pressed = true
	first_tab.pressed.emit()
	print("All gallery tabs retain their size and vehicle visibility, including adding and removing a favorite.")
	return true

func check_gallery() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if not await check_gallery_tabs(game):
		quit(1)
		return
	if OS.get_cmdline_user_args().has("--tabs-only"):
		game._finish_quit(false)
		return
	call_deferred("check_driving", game)

func check_patrol_suv_glass(model: Node3D) -> void:
	var cabin := model.find_child("Curved glazing and pressed roof", true, false) as MeshInstance3D
	assert(cabin != null)
	var panes := 0
	for i in cabin.mesh.get_surface_count():
		var source := cabin.mesh.surface_get_material(i) as StandardMaterial3D
		if source and source.resource_name == "Laminated blue grey windshield":
			var glass := cabin.get_active_material(i) as StandardMaterial3D
			assert(glass != source and glass.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
			assert(glass.albedo_color.is_equal_approx(Color(.18, .28, .33, .39)))
			assert(glass.metallic == 0.0 and is_equal_approx(glass.metallic_specular, .28))
			assert(is_equal_approx(glass.roughness, .175))
			panes += 1
	assert(panes == 1)


func check_driving(game) -> void:
	if not check_y5_wheels(game):
		quit(1)
		return
	for item: Dictionary in game.traffic_data + game.tram.road_cars:
		var model: Node3D = item.model
		var driver := model.get_node_or_null("TrafficOccupants/Driver") as Node3D
		if item.pedals != null:
			driver = item.pedals.rider
		elif item.has("rider"):
			driver = item.rider
		if driver == null or not driver.visible:
			printerr("Missing driver in automatic traffic for ", model.scene_file_path)
			quit(1)
			return
		if game.culled_traffic_models.has(model):
			assert(not model.visible and item.actor.visible)
			# A culled car keeps its driver. Showing it again must restore the driver too.
			model.show()
			assert(driver.is_visible_in_tree(), "A restored traffic model must show its driver")
			model.hide()
			print("Verified retained driver in camera-culled traffic: ",model.scene_file_path)
		elif not driver.is_visible_in_tree():
			printerr("Driver hidden inside visible automatic traffic for ",model.scene_file_path)
			quit(1)
			return
	var passenger_counts := {}
	var random: RandomNumberGenerator = game.traffic_occupant_random
	var saved_state := random.state
	random.seed = 4518
	const TRAFFIC_SUV := preload("res://vehicles/traffic_suv_blue.glb")
	for sample in 20:
		var suv := TRAFFIC_SUV.instantiate() as Node3D
		game.add_child(suv)
		game._add_traffic_occupants(suv, TRAFFIC_SUV.resource_path)
		var occupants := suv.get_node("TrafficOccupants")
		if not occupants.get_node("Driver").is_visible_in_tree() or occupants.get_child_count() > 4:
			printerr("The traffic SUV needs one driver and at most three passengers")
			quit(1)
			return
		var driver := occupants.get_node("Driver") as Node3D
		var rim := suv.find_child("Steering wheel rim", true, false) as MeshInstance3D
		var rim_bounds := (suv.global_transform.affine_inverse() * rim.global_transform) * rim.get_aabb()
		var palm_positions: Array[Vector3] = []
		for shoulder: Node3D in driver.get_meta("arms"):
			var hand := shoulder.get_node("Hand") as Node3D
			palm_positions.append(suv.to_local(hand.to_global(game.PALM_GRIP)))
		if palm_positions[0].x <= rim_bounds.get_center().x or palm_positions[1].x >= rim_bounds.get_center().x \
				or palm_positions.any(func(palm): return not rim_bounds.has_point(palm)):
			printerr("The traffic SUV driver must grip both sides of the actual steering rim")
			quit(1)
			return
		var occupied_seats: Array[Vector3] = []
		for person: Node3D in occupants.get_children():
			if not person.is_visible_in_tree() or occupied_seats.has(person.position):
				printerr("Traffic SUV occupants must be visible and use separate seats")
				quit(1)
				return
			var pelvis := suv.to_local(person.to_global(Vector3.UP*.69))
			var cushion_fits := false
			for seat: MeshInstance3D in suv.find_children("Seat cushion*", "MeshInstance3D", true, false):
				var bounds := (suv.global_transform.affine_inverse() * seat.global_transform) * seat.get_aabb()
				cushion_fits = cushion_fits or (absf(pelvis.y - bounds.end.y) < .02 and bounds.grow(.02).has_point(pelvis))
			if not cushion_fits:
				printerr("The traffic SUV occupant's pelvis must rest on a seat cushion")
				quit(1)
				return
			occupied_seats.append(person.position)
		passenger_counts[occupants.get_child_count() - 1] = true
		suv.free()
	random.state = saved_state
	if not passenger_counts.has(0) or passenger_counts.size() < 3:
		printerr("Traffic SUVs need varied passenger counts, including driver-only trips")
		quit(1)
		return
	game.steady_player_lights = true
	var legacy_tiles: int = game.LEGACY_ROAD_COUNT + game.EXTRA_GALLERY_NAMES.size()
	var expected_tiles: int = legacy_tiles + game.WorkplaceActivities.ENTRIES.size() + game.VEHICLE_NAMES_ALL.size() - game.LEGACY_ROAD_COUNT
	if game.vehicle_selector.get_child_count() != expected_tiles:
		printerr("Missing vehicle picture buttons")
		quit(1)
		return
	var generic_names := {
		3: "Luxury SUV",
		game.MULTUM: "Compact MPV",
		game.VOVLO_434: "Classic saloon",
		game.FAMILY_ESTATE: "Family estate",
		game.GRAND_TOURER: "V12 grand tourer",
		game.STAINLESS_COUPE: "Stainless coupe",
		game.TUK_TUK: "Tuk-tuk",
		game.PERFORMANCE_4X4: "Performance 4x4",
		game.MOTOCROSS: "Motocross bike",
		game.TRAIL_BUGGY: "Trail buggy",
		game.MUSCLE_COUPE: "Muscle coupe",
		game.CLASSIC_PICKUP: "Classic pickup",
		game.TRAIL_SUV: "Trail SUV",
	}
	for index in generic_names:
		var tile: Button = game.vehicle_selector.get_child(game._road_card(index))
		if tile.text != generic_names[index]:
			printerr("Unexpected generic description in the vehicle menu: ", tile.text)
			quit(1)
			return
	var road_indices := []
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--vehicle="):
			var index: int = game.VEHICLE_NAMES_ALL.find(argument.trim_prefix("--vehicle="))
			if index < 0:
				printerr("Unknown gallery vehicle ", argument)
				quit(1)
				return
			if index not in road_indices:
				road_indices.append(index)
	var local_keys: Array[String] = []
	if "--local-bodies" in OS.get_cmdline_user_args():
		if not game.helicopter.has_node("Local patrol fuselage") or not game.harvest_landmark.combine.find_child("Local combine panels",true,false):
			printerr("Missing local patrol fuselage or combine panels")
			quit(1)
			return
		assert(game.local_bodies.selected[game.XC60_POLICE] == "patrol")
		var yard_suv := game.find_child("VolvaPatrolSUV", true, false) as Node3D
		check_permanent_shell(yard_suv, yard_suv.get_node("Local patrol exterior"))
		check_permanent_shell(game.helicopter, game.helicopter.get_node("Local patrol fuselage"))
		check_permanent_shell(game.medical_helicopter, game.medical_helicopter.find_child("Local medical fuselage", true, false))
		for unit in game.emergency_traffic:
			if unit.traffic.has("patrol_finish"):
				check_permanent_shell(unit.traffic.model, unit.traffic.model.get_node("Local patrol exterior"))
		assert(game.emergency_traffic.any(func(unit): return unit.traffic.has("patrol_finish")))
		await check_local_bays(game)
		# Keep the preview and parking audits global, but allow a focused drive.
		var requested := road_indices.duplicate()
		for id in requested:
			if not game.local_bodies.BODIES.has(id):
				printerr("No local body for ", game.VEHICLE_NAMES_ALL[id])
				quit(1)
				return
		road_indices.clear()
		for id in game.local_bodies.BODIES:
			if not requested.is_empty() and id not in requested:
				continue
			var card: Button = game.vehicle_selector.get_child(game._road_card(id))
			var cycle := card.get_node_or_null("Body") as Button
			var keys: Array = game.local_bodies.BODIES[id]
			if (cycle != null) != (keys.size() > 1) or "" in keys or keys.is_empty():
				printerr("Incorrect local body choices on ", card.text)
				quit(1)
				return
			for key in keys:
				if game.local_bodies.selected.get(id) != key:
					printerr("Incorrect selection order on ", card.text)
					quit(1)
					return
				road_indices.append(id)
				local_keys.append(key)
				if cycle:
					cycle.pressed.emit()
			if game.local_bodies.selected[id] != keys[0]:
				printerr("Could not restore the default body on ", card.text)
				quit(1)
				return
	var filtered := not road_indices.is_empty()
	if not filtered:
		road_indices = range(game.VEHICLE_NAMES_ALL.size())
	var atlas := preload("res://vehicles/menu_gallery_atlas.png")
	var atlas_image := atlas.get_image()
	if atlas_image.get_size() != Vector2i(1536, 1536):
		printerr("Vehicle gallery atlas must be six columns and twelve rows")
		quit(1)
		return
	var regions := {}
	var site_pictures := {}
	var local_legacy := 0
	var local_extra := 0
	for tile: Button in game.vehicle_selector.get_children():
		var index := tile.get_index()
		var road_id: int = tile.get_meta("road_id", -1)
		var key: String = game.local_bodies.selected.get(road_id, "")
		if not key.is_empty():
			var preview := Image.load_from_file(game.local_bodies.folder.path_join(key + ".png"))
			if not tile.icon or not preview or tile.icon.get_image().get_data() != preview.get_data():
				printerr("Wrong local preview on ", tile.text)
				quit(1)
				return
			if index < legacy_tiles:
				local_legacy += 1
			else:
				local_extra += 1
			continue
		if index >= legacy_tiles:
			var workplace: Dictionary
			if tile.has_meta("road_id"):
				var id: int = tile.get_meta("road_id")
				workplace = {"name":game.VEHICLE_NAMES_ALL[id], "thumbnail":String(game.VEHICLE_SCENES_ALL[id]).get_basename()+"_thumbnail.png"}
			else:
				workplace = game.WorkplaceActivities.ENTRIES[index - legacy_tiles]
			var picture: Texture2D = tile.icon
			if picture == null or picture is AtlasTexture or picture.resource_path != workplace.thumbnail \
					or site_pictures.has(picture.resource_path) or tile.get_meta("vehicle_name") != workplace.name:
				printerr("Missing, reused or mismatched gallery picture on ", tile.text)
				quit(1)
				return
			var site_image := picture.get_image()
			if site_image == null or not site_image.get_used_rect().has_area() or site_image.get_width() < 256 or site_image.get_height() < 128:
				printerr("Empty or undersized gallery picture on ", tile.text)
				quit(1)
				return
			site_pictures[picture.resource_path] = true
			continue
		var picture := tile.icon as AtlasTexture
		var expected_region := Rect2(index % 6 * 256, floori(index / 6.0) * 128, 256, 128)
		if not picture or picture.atlas != atlas or picture.region != expected_region or regions.has(picture.region):
			printerr("Missing or reused gallery picture on ", tile.text)
			quit(1)
			return
		if not atlas_image.get_region(Rect2i(picture.region)).get_used_rect().has_area():
			printerr("Empty gallery picture on ", tile.text)
			quit(1)
			return
		regions[picture.region] = true
	if regions.size() + local_legacy != legacy_tiles or legacy_tiles + site_pictures.size() + local_extra != expected_tiles:
		printerr("Gallery picture coverage mismatch")
		quit(1)
		return
	for run_index in road_indices.size():
		var index: int = road_indices[run_index]
		game.mode = "menu"
		var tile: Button = game.vehicle_selector.get_child(game._road_card(index))
		if not local_keys.is_empty():
			for step in game.local_bodies.BODIES[index].size():
				if game.local_bodies.selected[index] == local_keys[run_index]:
					break
				tile.get_node("Body").pressed.emit()
		tile.pressed.emit()
		if not local_keys.is_empty():
			var picture := tile.icon.get_image()
			if game.local_bodies.selected[index] != local_keys[run_index] or not game.local_bodies.shell \
					or not picture or not picture.get_used_rect().has_area():
				printerr("Local body selection failed on ",tile.text)
				quit(1)
				return
		if not local_keys.is_empty() and local_keys[run_index] == "midsize":
			assert(index == game.DAM_PICKUP)
			var panel := game.local_bodies.shell.find_child("Midsize pickup", true, false) as MeshInstance3D
			assert(panel and absf(panel.get_aabb().size.z - 5.349) < .002)
			assert(absf(panel.get_aabb().end.y - 1.890) < .002)
			assert(absf(panel.get_aabb().size.x - 2.202) < .002)
			assert(game.headlights.size() == 2)
			for beam in game.headlights:
				assert(absf(beam.position.z + 2.68) < .001)
			for wheel: Node3D in game.player_wheels:
				var hub: Vector3 = game.ambulance.to_local(wheel.global_position)
				assert(absf(absf(hub.x) - .81026) < .001)
				assert(absf(hub.z - (-1.8085 if hub.z < 0 else 1.4605)) < .001)
				assert(absf(hub.y - .39435) < .001 and absf(wheel.get_meta("radius") - hub.y) < .001)
			assert(local_wheels_clear(game, true, false, .1275))
			print("Driving local body midsize")
		elif not local_keys.is_empty() and local_keys[run_index] == "trail":
			assert(index == 73 and game._has_driver_view())
			var panel := game.local_bodies.shell.get_node("Classic crossover") as MeshInstance3D
			var box := panel.get_aabb()
			assert(absf(box.size.z - 4.25) < .002 and absf(box.size.x - 1.782) < .002)
			assert(absf(box.end.y - 1.735) < .002)
			assert(game.headlights.size() == 2)
			for beam in game.headlights:
				assert(absf(beam.position.z + 1.99) < .001)
			assert(game.player_wheels.size() == 4)
			for wheel: Node3D in game.player_wheels:
				var hub: Vector3 = game.ambulance.to_local(wheel.global_position)
				assert(absf(absf(hub.x) - (.705 if hub.z < 0 else .675)) < .001)
				assert(absf(absf(hub.z) - 1.26) < .001)
				assert(absf(hub.y - .302) < .001 and absf(wheel.get_meta("radius") - hub.y) < .001)
				var corner := ("Front" if hub.z < 0 else "Rear") + ("Left" if hub.x < 0 else "Right")
				var tyre := wheel.get_node(corner) as MeshInstance3D
				assert(tyre.is_visible_in_tree() and tyre.layers and tyre.position.is_zero_approx())
				for vertex: Vector3 in tyre.mesh.get_faces():
					assert(Vector2(vertex.y, vertex.z).length() <= .303)
			print("Driving local body trail")
		elif not local_keys.is_empty() and local_keys[run_index] == "sleeper":
			assert(index == game.PETERBILD)
			assert(game.local_bodies.shell.find_child("Sleeper tractor", true, false))
			assert(not game.vehicle_model.find_child("Long hood", true, false).visible)
			assert(game.vehicle_model.find_child("Trailer articulation", true, false).visible)
			print("Driving local body sleeper")
		elif not local_keys.is_empty() and local_keys[run_index] == "tridem":
			assert(game.local_bodies.shell.find_child("Tanker optics", true, false))
			assert(game.vacuum_hose.has_node("Suction coupling"))
			print("Driving local body tridem")
		elif not local_keys.is_empty():
			if local_keys[run_index] in ["red", "orange"]:
				var cluster := game.local_bodies.shell.find_child("Rear light clusters", true, false) as MeshInstance3D
				if cluster:
					for surface in cluster.mesh.get_surface_count():
						var data := RenderingServer.mesh_get_surface(cluster.mesh.get_rid(), surface)
						assert(data.get("lods", []).is_empty())
			if local_keys[run_index] == "patrol":
				var fitted := game.local_bodies.shell.find_child("Patrol SUV", true, false) as MeshInstance3D
				if fitted:
					var bounds := fitted.get_aabb()
					assert(absf(bounds.size.z - 4.688) < .002 and absf(bounds.size.x - 2.117) < .002)
					assert(absf(bounds.end.y - 1.728) < .002)
					check_patrol_hubs(game.local_bodies.shell, game.local_bodies.fitted_wheel_parts, true)
					for rim in game.local_bodies.fitted_wheel_parts:
						assert(check_fitted_wheel(game, rim, .235, .7411))
					assert(local_wheels_clear(game, true, true, .1174, .466))
			if local_keys[run_index] == "touring":
				var touring := game.local_bodies.shell.find_child("Touring SUV", true, false) as MeshInstance3D
				assert(index == game.SCHOOL_CAR and touring and touring.mesh.get_surface_count() == 3)
				var bounds := touring.get_aabb()
				assert(absf(bounds.size.z - 4.924) < .002 and absf(bounds.end.y - 1.797) < .002)
				assert(absf(bounds.size.x - 2.157) < .002)
				assert(game.local_bodies.fitted_wheel_parts.size() == 4)
				for rim: MeshInstance3D in game.local_bodies.fitted_wheel_parts:
					var hub: Vector3 = game.ambulance.to_local(rim.global_position)
					var front := hub.z < 0
					var radius := .39045 if front else .3927
					assert(absf(absf(hub.x) - (.842 if front else .829)) < .001)
					assert(absf(hub.z - (-1.5578 if front else 1.4373)) < .001)
					assert(absf(rim.get_parent().get_meta("radius") - radius) < .001)
					assert(absf(hub.y - radius) < .001)
					assert(check_fitted_wheel(game, rim, .275 if front else .315, radius * 2))
				assert(local_wheels_clear(game, true, true, .1374, .466))
			if local_keys[run_index] == "x5":
				var police_variant: bool = index == game.XC60_POLICE
				assert(game.local_bodies.finish.get_shader_parameter("patrol_wrap") == police_variant)
				var suv := game.local_bodies.shell.find_child("Fitted luxury SUV", true, false) as MeshInstance3D
				if suv:
					var bounds := suv.get_aabb()
					assert(absf(bounds.size.z - 4.938) < .002 and absf(bounds.end.y - 1.747) < .002)
					assert(absf(bounds.size.x - 2.218) < .002)
					var lower := AABB()
					for point in suv.mesh.get_faces():
						if point.y < 1.08:
							lower = lower.expand(point)
					assert(absf(lower.size.x - 2.015) < .003)
					assert(game.local_bodies.fitted_wheel_parts.size() == 4)
					for rim: MeshInstance3D in game.local_bodies.fitted_wheel_parts:
						var hub: Vector3 = game.ambulance.to_local(rim.global_position)
						var front := hub.z < 0
						var radius := .36995 if front else .37695
						assert(absf(absf(hub.x) - (.8495 if front else .844)) < .001)
						assert(absf(absf(hub.z) - 1.486) < .001 and absf(hub.y - radius) < .001)
						assert(check_fitted_wheel(game, rim, .295 if front else .315, radius * 2))
					assert(local_wheels_clear(game, true, true, .1474, .466))
					if police_variant:
						var bar := game.vehicle_model.get_node("Roof warning bar") as Node3D
						assert(absf(suv.to_local(bar.global_position).y - 1.758) < .001)
				elif police_variant:
					assert(game.local_bodies.patrol_wheels.size() == 4)
					for pivot in game.player_wheels:
						var hub: Vector3 = game.ambulance.to_local(pivot.global_position)
						assert(absf(absf(hub.z) - 1.4875) < .001)
						assert(absf(hub.y - pivot.get_meta("radius")) < .001)
			if local_keys[run_index] == "wagon" and game.local_bodies.shell.find_children("Estate ARASH lettering*", "MeshInstance3D", true, false).size() != 2:
				printerr("The local estate needs front and rear ARASH plates")
				quit(1)
				return
			var red_panel := game.local_bodies.shell.find_child("Red cross-spoke coupe", true, false) as MeshInstance3D
			var red_coupe := local_keys[run_index] == "e30" and red_panel != null
			if red_coupe and not check_red_coupe_size(game, red_panel):
				printerr("Incorrect length, body width or roof height on red coupe")
				quit(1)
				return
			var two_door := local_keys[run_index] == "car1w" and game.local_bodies.shell.find_child("Classic two-door", true, false) != null
			var saloon := local_keys[run_index] == "turboj" and game.local_bodies.shell.find_child("Turbo saloon", true, false) != null
			var response := local_keys[run_index] == "response"
			if response:
				var panel := game.local_bodies.shell.find_child("Medical response SUV", true, false) as MeshInstance3D
				assert(panel and panel.mesh.get_surface_count() == 3)
				assert(absf(panel.get_aabb().size.z - 4.953) < .005)
				assert(absf(panel.get_aabb().size.x - 2.140) < .005)
				# Keep the mirrors opaque when cutting the front door glazing.
				for vertex: Vector3 in panel.mesh.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]:
					assert(absf(vertex.x) < .83)
			var medical_van := local_keys[run_index] == "medkl"
			var fitted_ambulance := medical_van and game.local_bodies.shell.find_child("Ambulance van", true, false) != null
			var conversion_van := local_keys[run_index] == "vanp"
			var lined_van := conversion_van and game.local_bodies.shell.find_child("Conversion van", true, false) != null
			if conversion_van and not local_wheels_clear(game, true, lined_van, .1159, .55):
				printerr("Conversion van tyre reaches body")
				quit(1)
				return
			var winged := local_keys[run_index] == "wing"
			if winged or local_keys[run_index] == "sun":
				if not check_winged_coupe(game, not winged):
					printerr("Check track coupe proportions, orientation, liners and tyre sweep")
					quit(1)
					return
			var hatch := local_keys[run_index] == "hatch"
			if local_keys[run_index] == "crew":
				var panel := game.local_bodies.shell.find_child("Crew cab pickup", true, false) as MeshInstance3D
				assert(panel and absf(panel.get_aabb().size.z - 6.030) < .005)
				assert(absf(panel.get_aabb().end.y - 2.027) < .005)
				assert(absf(panel.get_aabb().size.x - 2.560) < .005)
				for wheel: Node3D in game.player_wheels:
					var centre: Vector3 = game.ambulance.to_local(wheel.global_position)
					assert(absf(absf(centre.x) - .866) < .001)
					assert(absf(absf(centre.z) - 1.89865) < .001)
					assert(absf(centre.y - wheel.get_meta("radius")) < .001)
				if not local_wheels_clear(game, true, true, .162, .45):
					printerr("Check pickup liners and tyre sweep")
					quit(1)
					return
			var pearl := local_keys[run_index] == "pearl"
			var electric := local_keys[run_index] in ["graphite", "pearl"]
			var executive := local_keys[run_index] == "executive"
			var sports_sedan := executive or local_keys[run_index] == "slate"
			var citrine := local_keys[run_index] == "citrine"
			var striped := local_keys[run_index] == "bluewing"
			var fastback := local_keys[run_index] == "orange" and game.local_bodies.shell.find_child("Orange fastback", true, false) != null
			if fastback:
				var panel := game.local_bodies.shell.find_child("Orange fastback", true, false) as MeshInstance3D
				assert(absf(panel.get_aabb().size.x - 1.690) < .001 and absf(panel.get_aabb().end.y - 1.419) < .001)
			var roadster := local_keys[run_index] == "roadster"
			var yellow := local_keys[run_index] == "yellow"
			var farmcab := local_keys[run_index] == "farmcab"
			var stainless := local_keys[run_index] == "steel"
			var cart := local_keys[run_index] == "cart"
			var fitted_axles := roadster or yellow or stainless or farmcab or response or cart
			var fitted_car := fitted_axles or electric or citrine or striped or sports_sedan or fastback or saloon or two_door or red_coupe or hatch
			var tyre_width := .232 if conversion_van else (.205 if red_coupe else .175)
			var tyre_diameter := .73 if conversion_van else .64
			if response:
				tyre_width = .235
				tyre_diameter = .758
			if fitted_ambulance:
				tyre_width = .307
				tyre_diameter = .94
			if hatch:
				tyre_width = .185
				tyre_diameter = .58
				var panel := game.local_bodies.shell.find_child("Classic hatchback", true, false) as MeshInstance3D
				assert(panel and absf(panel.get_aabb().size.z - 4.04) < .005 and absf(panel.get_aabb().end.y - 1.405) < .005)
			if pearl:
				tyre_width = .235
				tyre_diameter = .6687
				var panel := game.local_bodies.shell.find_child("Pearl electric sedan", true, false) as MeshInstance3D
				assert(panel and absf(panel.get_aabb().size.z - 4.720) < .005)
				assert(absf(panel.get_aabb().end.y - 1.440) < .005)
				assert(absf(panel.get_aabb().size.x - 2.089) < .005)
			elif electric:
				tyre_width = .265
				tyre_diameter = .708
				var panel := game.local_bodies.shell.find_child("Graphite electric sedan", true, false) as MeshInstance3D
				assert(panel and absf(panel.get_aabb().size.z - 5.021) < .005)
				assert(absf(panel.get_aabb().end.y - 1.430) < .005)
				assert(absf(panel.get_aabb().size.x - 2.189) < .02)
			if cart:
				tyre_width = .205
				tyre_diameter = .452
				var panel := game.local_bodies.shell.find_child("Electric golf cart", true, false) as MeshInstance3D
				assert(index == game.GOLF_CART and panel and panel.mesh.get_surface_count() == 4)
				var mirror := panel.get_active_material(3) as StandardMaterial3D
				assert(mirror and mirror.resource_name == "Convex mirror glass")
				assert(mirror.metallic > .8 and mirror.roughness < .2)
				var lenses := panel.mesh.surface_get_arrays(3)
				var points: PackedVector3Array = lenses[Mesh.ARRAY_VERTEX]
				var normals: PackedVector3Array = lenses[Mesh.ARRAY_NORMAL]
				var sides := Vector2i.ZERO
				for i in points.size():
					var point := points[i]
					assert(absf(absf(point.x) - .544) < .055 and absf(point.y - 1.332) < .071)
					assert(absf(point.z + .464) < .014)
					assert(normals[i].z > .9 and point.x * normals[i].x < 0.)
					sides[int(point.x > 0.)] += 1
				assert(sides.x >= 16 and sides.x == sides.y)
				assert(panel.get_active_material(2).resource_name == "Cart trim")
				var bounds := panel.get_aabb()
				assert(absf(bounds.size.z - 2.320) < .005 and absf(bounds.size.x - 1.238) < .005)
				assert(absf(bounds.end.y - 1.800) < .005)
			if stainless:
				tyre_width = .195
				tyre_diameter = .5896
				var panel := local_coupe_panel(game, "steel")
				assert(index == game.STAINLESS_COUPE and panel and panel.mesh.get_surface_count() == 3)
				assert(panel.get_active_material(2).resource_name == "Stainless upholstery")
				var bounds := panel.get_aabb()
				assert(absf(bounds.position.z + 2.176) < .005 and absf(bounds.end.z - 2.037) < .005)
				assert(absf(bounds.end.y - 1.140) < .005 and absf(bounds.size.x - 2.028) < .015)
				# Measure the body below the mirrors, separately from its full span.
				var edges := Vector2.ZERO
				for point: Vector3 in panel.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					if point.y < .75:
						edges.x = minf(edges.x, point.x)
						edges.y = maxf(edges.y, point.x)
				assert(absf(edges.y - edges.x - 1.856) < .012)
			if yellow or farmcab:
				tyre_width = .225 if yellow else .195
				tyre_diameter = .6597 if yellow else .626
				var panel := local_coupe_panel(game, local_keys[run_index])
				assert(index == (game.SPORT_SEDAN if yellow else game.A_TRACTOR))
				assert(panel and panel.mesh.get_surface_count() == 3)
				var bounds := panel.get_aabb()
				assert(absf(bounds.size.z - (4.492 if yellow else 4.785)) < .005)
				assert(absf(bounds.size.x - (1.924 if yellow else 2.020)) < .005)
				assert(absf(bounds.end.y - (1.372 if yellow else 1.430)) < .005)
			if roadster:
				tyre_width = .225
				tyre_diameter = .634
				var panel := local_coupe_panel(game, "roadster")
				assert(index == game.MINI_CABRIO and panel and panel.mesh.get_surface_count() == 3)
				assert(game.vehicle_model.find_children("Mino rear legs", "Node3D", true, false).is_empty())
				assert(panel.get_active_material(2).resource_name == "Roadster upholstery")
				# Keep the raised front registration centred on the bumper mount.
				var fittings: PackedVector3Array = panel.mesh.surface_get_arrays(2)[Mesh.ARRAY_VERTEX]
				var plate_bottom := INF
				var plate_top := -INF
				for point in fittings:
					if point.z < -2.0:
						plate_bottom = minf(plate_bottom, point.y)
						plate_top = maxf(plate_top, point.y)
				assert(absf(plate_bottom - .330) < .001 and absf(plate_top - .456) < .001)
				var bounds: AABB = (game.ambulance.global_transform.affine_inverse() * panel.global_transform) * panel.get_aabb()
				assert(absf(bounds.size.z - 4.091) < .005 and absf(bounds.end.y - 1.299) < .005)
				assert(absf(bounds.size.x - 1.904) < .005)
			if executive:
				tyre_width = .255
				tyre_diameter = .712
				var panel := local_coupe_panel(game, "executive")
				assert(panel and absf(panel.get_aabb().size.z - 5.469) < .003)
				assert(absf(panel.get_aabb().size.x - 2.109) < .003 and absf(panel.get_aabb().end.y - 1.510) < .003)
			elif sports_sedan:
				tyre_width = .275
				tyre_diameter = .72
				var panel := game.local_bodies.shell.find_child("Sports sedan", true, false) as MeshInstance3D
				assert(panel and absf(panel.get_aabb().size.z - 5.096) < .005 and absf(panel.get_aabb().end.y - 1.51) < .005)
				assert(absf(panel.get_aabb().size.x - 2.156) < .005)
			if citrine:
				tyre_width = .275
				tyre_diameter = .6751
				var panel := local_coupe_panel(game, "citrine")
				assert(panel and absf(panel.get_aabb().size.z - 4.794) < .003)
				assert(absf(panel.get_aabb().end.y - 1.393) < .003)
				assert(absf(panel.get_aabb().size.x - 2.081) < .003)
				assert(absf(panel.get_aabb().position.z + 2.2885) < .003)
			if striped:
				tyre_width = .245
				tyre_diameter = .6532
				var panel := game.local_bodies.shell.find_child("Striped coupe", true, false) as MeshInstance3D
				assert(panel and absf(panel.get_aabb().size.z - 4.60) < .005)
				assert(absf(panel.get_aabb().end.y - 1.36) < .005)
				var lower := AABB()
				for vertex in panel.mesh.get_faces():
					if vertex.y < .85:
						lower = lower.expand(vertex)
				assert(absf(lower.size.x - 1.780) < .01)
			var long_coupe := local_keys[run_index] in ["blower", "closedhood"]
			var striped_fastback := local_keys[run_index] == "stripes"
			if striped_fastback:
				var panel := local_coupe_panel(game, "stripes")
				assert(panel and absf(panel.get_aabb().size.z - 4.740) < .005)
				assert(absf(panel.get_aabb().size.x - 1.801) < .005)
				assert(absf(panel.get_aabb().end.y - 1.311) < .005)
			if long_coupe:
				var panel := local_coupe_panel(game, local_keys[run_index])
				var height := 1.387 if local_keys[run_index] == "closedhood" else 1.359
				assert(panel and absf(panel.get_aabb().size.z - 5.314) < .005)
				assert(absf(panel.get_aabb().size.x - 1.935) < .005 and absf(panel.get_aabb().end.y - height) < .005)
			var split_finish := fitted_axles or electric or citrine or striped or sports_sedan or hatch or two_door or red_coupe or conversion_van or fitted_ambulance
			var liner_x := .41 if response else .45
			if farmcab:
				liner_x = .409
			elif cart:
				liner_x = .185
			elif hatch or roadster or yellow or stainless:
				liner_x = .40
			elif electric:
				liner_x = .47 if pearl else .51
			elif executive:
				liner_x = .466
			if (fitted_car or fitted_ambulance) and not local_wheels_clear(game, true, true, tyre_width * .5 - .0001, liner_x):
				printerr("Check wheel clearance and liners on ", local_keys[run_index])
				quit(1)
				return
			if local_keys[run_index] == "truck2":
				var stepside := game.local_bodies.shell.find_child("Stepside pickup", true, false) as MeshInstance3D
				if stepside:
					var fitted_box: AABB = (game.ambulance.global_transform.affine_inverse() * stepside.global_transform) * stepside.get_aabb()
					assert(absf(fitted_box.size.z - 4.801) < .001 and absf(fitted_box.size.x - 1.930) < .001)
					assert(absf(fitted_box.end.y - 1.918) < .001)
					assert(local_wheels_clear(game, true, true, .10, .401))
					for pivot: Node3D in game.player_wheels:
						var steel := pivot.get_node("Domed steel wheel") as MeshInstance3D
						assert(steel.is_visible_in_tree() and steel.layers != 0)
						var hub: Vector3 = game.ambulance.to_local(pivot.global_position)
						var cap: Vector3 = game.ambulance.to_local(steel.to_global(Vector3(.126, 0, 0)))
						assert(absf(cap.x) > absf(hub.x) + .12)
						assert(absf(steel.get_aabb().size.y * .5 - pivot.get_meta("radius")) < .001)
			if fitted_car or long_coupe or striped_fastback or local_keys[run_index] in ["truck2", "silverm", "classs", "muscleb", "muscleh"]:
				var corners := {}
				for wheel: Node3D in game.player_wheels:
					var hub: Vector3 = game.ambulance.to_local(wheel.global_position)
					var expected := Vector2(.73025, 1.385)
					if response:
						expected = Vector2(.834 if hub.z < 0 else .8355, 1.492)
						assert(absf(hub.y - .379) < .001 and absf(hub.y - wheel.get_meta("radius")) < .001)
					elif electric:
						expected = Vector2(.792, 1.4375) if pearl else Vector2(.845, 1.480)
					elif cart:
						expected = Vector2(.450, .822) if hub.z < 0 else Vector2(.505, .842)
						assert(absf(hub.y - .226) < .001 and absf(hub.y - wheel.get_meta("radius")) < .001)
					elif stainless:
						expected = Vector2(.795 if hub.z < 0 else .797, 1.205)
						assert(absf(hub.y - (.2948 if hub.z < 0 else .3315)) < .001 and absf(hub.y - wheel.get_meta("radius")) < .001)
					elif yellow:
						expected = Vector2(.754 if hub.z < 0 else .7625, 1.3655)
						assert(absf(hub.y - (.32985 if hub.z < 0 else .3306)) < .001 and absf(hub.y - wheel.get_meta("radius")) < .001)
					elif farmcab:
						expected = Vector2(.730, 1.385)
						assert(absf(hub.y - .313) < .001 and absf(hub.y - wheel.get_meta("radius")) < .001)
					elif roadster:
						expected = Vector2(.7365 if hub.z < 0 else .7615, 1.2475)
						assert(absf(hub.y - .317) < .001 and absf(hub.y - wheel.get_meta("radius")) < .001)
					elif executive:
						expected = Vector2(.818, 1.825) if hub.z < 0 else Vector2(.812, 1.571)
					elif sports_sedan:
						expected = Vector2(.835, 1.503)
					elif citrine:
						expected = Vector2(.8085 if hub.z < 0 else .8025, 1.4285)
					elif striped:
						expected = Vector2(.740 if hub.z < 0 else .745, 1.3325)
					elif hatch:
						expected = Vector2(.715 if hub.z < 0.0 else .711, 1.2375)
					elif red_coupe:
						expected = Vector2(.706 if hub.z < 0.0 else .7165, 1.281)
					elif two_door:
						expected = Vector2(.710 if hub.z < 0.0 else .675, 1.32)
					elif fastback:
						expected = Vector2(.7185 if hub.z < 0.0 else .720, 1.2585)
					elif saloon:
						expected = Vector2(.705 if hub.z < 0.0 else .715, 1.2365)
					elif local_keys[run_index] == "truck2":
						expected = Vector2(.706, 1.397)
					elif local_keys[run_index] == "classs":
						expected = Vector2(.7366, 1.464943) if hub.z < 0.0 else Vector2(.74803, 1.456062)
					elif striped_fastback:
						expected = Vector2(.7366, 1.3715)
					elif long_coupe:
						expected = Vector2(.75565 if hub.z < 0.0 else .75184, 1.486)
					elif local_keys[run_index] == "muscleb":
						expected = Vector2(.75311, 1.37088) if hub.z < 0.0 else Vector2(.7493, 1.44812)
					elif local_keys[run_index] == "muscleh":
						expected = Vector2(.77724, 1.33538) if hub.z < 0.0 else Vector2(.76581, 1.41062)
					if absf(absf(hub.x) - expected.x) > .0005 or absf(absf(hub.z) - expected.y) > .0005:
						printerr("Incorrect track or wheelbase for ", local_keys[run_index], " at ", hub)
						quit(1)
						return
					corners[Vector2(signf(hub.x), signf(hub.z))] = true
				if corners.size() != 4:
					printerr("Missing wheel position for ", local_keys[run_index])
					quit(1)
					return
			if local_keys[run_index] == "refusev":
				var glazed := game.local_bodies.shell.find_child("Glazed rear loader", true, false) as MeshInstance3D
				assert((game.local_bodies.finish.get_shader_parameter("glazed_loader") == true) == (glazed != null))
				if glazed and (not check_glazed_loader(game, glazed) or not local_wheels_clear(game, true, true)):
					printerr("Check rear loader glazing, cab interior and lift clearance")
					quit(1)
					return
			var finish: ShaderMaterial = game.local_bodies.finish
			assert(finish.get_shader_parameter("round_tail_pair") == striped)
			var roadside := local_keys[run_index] == "redx9"
			var pumper := local_keys[run_index] == "redg9"
			if pumper:
				var console := game.local_bodies.shell.find_child("US pump engine", true, false) as MeshInstance3D
				if console:
					assert(console.mesh.get_surface_count() == 2)
					assert(console.get_active_material(1).resource_name == "Control panel")
					var points: PackedVector3Array = console.mesh.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]
					assert(not points.is_empty())
					for point in points:
						assert(AABB(Vector3(-1.25, 1.61, -.83), Vector3(.38, .79, 1.23)).has_point(point))
			assert((finish.get_shader_parameter("two_door") == true) == two_door)
			assert((finish.get_shader_parameter("white_roadster") == true) == (roadster and game.local_bodies.shell.find_child("White roadster", true, false) != null))
			var tourer := local_keys[run_index] == "red"
			assert((finish.get_shader_parameter("tourer") == true) == tourer)
			assert((finish.get_shader_parameter("orange_registration") == true) == fastback)
			if fastback:
				assert(finish.get_shader_parameter("skyline") == preload("res://environment/portland_landing_pad.exr"))
				var registration := finish.get_shader_parameter("registration_plate") as Texture2D
				assert(registration == preload("res://art/fastback_plate.svg") and registration.get_image().has_mipmaps())
			if tourer:
				assert(finish.get_shader_parameter("skyline") == preload("res://environment/portland_landing_pad.exr"))
				var cluster := game.local_bodies.shell.find_child("Rear light clusters", true, false) as MeshInstance3D
				if cluster:
					var carrier: int = cluster.mesh.surface_find_by_name("black")
					assert(carrier >= 0)
					var plate := cluster.get_active_material(carrier) as ShaderMaterial
					assert(plate.shader == preload("res://scripts/tourer_plate.gdshader"))
					assert(plate.get_shader_parameter("registration_plate") == preload("res://art/grand_tourer_plate.svg"))
					assert(plate not in game.local_bodies.lens_finishes)
			var panels := finish.get_shader_parameter("service_panel") as Texture2D
			if (finish.get_shader_parameter("roadside") == true) != roadside or (panels != null) != (roadside or pumper or medical_van):
				printerr("Incorrect service panels on ", tile.text)
				quit(1)
				return
			if (finish.get_shader_parameter("medical_van") == true) != medical_van or (medical_van and
					(panels.get_size() != Vector2(1200,240) or not panels.get_image().has_mipmaps())):
				printerr("Incorrect ambulance side markings on ", tile.text)
				quit(1)
				return
			if (finish.get_shader_parameter("pumper") == true) != pumper or (pumper and (panels.get_size() != Vector2(1536,448) or not panels.get_image().has_mipmaps())):
				printerr("Incorrect pumper panels on ", tile.text)
				quit(1)
				return
			var sedan := local_keys[run_index] == "silverm"
			if (finish.get_shader_parameter("sedan_lamps") == true) != sedan:
				printerr("Incorrect six-cell tail lamp assignment on ", tile.text)
				quit(1)
				return
			if sedan:
				var stop_zone: Vector4 = finish.get_shader_parameter("rear_glass")
				var clear_zone: Vector4 = finish.get_shader_parameter("rear_reverse")
				var turn_zone: Vector4 = finish.get_shader_parameter("rear_indicator")
				if clear_zone.x + clear_zone.z >= turn_zone.x - turn_zone.z or clear_zone.y != turn_zone.y \
						or clear_zone.y - clear_zone.w <= stop_zone.y + stop_zone.w:
					printerr("Reversing lens must sit above the brake row and inward of the indicator")
					quit(1)
					return
			var rally := local_keys[run_index] == "rallyec"
			var panel := finish.get_shader_parameter("rally_panel") as Texture2D
			if (finish.get_shader_parameter("rally_livery") == true) != rally or (panel != null) != rally:
				printerr("Competition panel assigned to the wrong exterior on ", tile.text)
				quit(1)
				return
			if rally:
				if panel.get_size() != Vector2(800, 512) or not panel.get_image().has_mipmaps():
					printerr("Rally side and tail markings require the full mipmapped atlas")
					quit(1)
					return
			if rally or sedan:
				var frame: Vector4 = finish.get_shader_parameter("rear_frame")
				var housing := Rect2(frame.x-frame.z, frame.y-frame.w, frame.z*2, frame.w*2)
				for lamp in ["rear_glass", "rear_reverse", "rear_indicator"]:
					var zone: Vector4 = finish.get_shader_parameter(lamp)
					if not housing.encloses(Rect2(zone.x-zone.z, zone.y-zone.w, zone.z*2, zone.w*2)):
						printerr("Tail lamp outside its housing, ", lamp)
						quit(1)
						return
			if (finish.get_shader_parameter("conversion_van") == true) != conversion_van or (conversion_van and
					finish.get_shader_parameter("skyline") != preload("res://environment/portland_landing_pad.exr")):
				printerr("Incorrect conversion van reflection setup")
				quit(1)
				return
			var pickup := local_keys[run_index] == "monsterst"
			if finish.get_shader_parameter("pickup_lamps") != pickup:
				printerr("Vertical pickup lamps must only apply to the blue monster truck")
				quit(1)
				return
			if pickup:
				if not finish.get_shader_parameter("pickup_trim") or \
						finish.get_shader_parameter("registration_plate") != preload("res://art/pickup_plate.svg"):
					printerr("Missing blue pickup grille or registration")
					quit(1)
					return
				# Check the measured painted strips on both sides, including the offset tailgate.
				var lens: Vector4 = finish.get_shader_parameter("rear_glass")
				var offset: float = finish.get_shader_parameter("rear_offset")
				for center: float in [-.767,.719]:
					if absf(absf(center-offset)-lens.x)+lens.z > .029 \
							or lens.y+lens.w > .620 or lens.y-lens.w < .501 \
							or absf(lens.y-.90*lens.w-.510) > .005:
						printerr("Pickup lamp mask misses the glass or the lower reversing strip")
						quit(1)
						return
			else:
				var zones: Array[Rect2] = []
				var shift: float = finish.get_shader_parameter("rear_offset")
				for uniform_name in ["rear_glass","rear_reverse","rear_indicator"]:
					var area: Vector4 = finish.get_shader_parameter(uniform_name)
					var bounds := Rect2(area.x-area.z,area.y-area.w,area.z*2,area.w*2)
					if not bounds.has_area() or bounds.position.x <= absf(shift) or bounds.end.x+absf(shift) > 1.0 \
							or bounds.position.y < 0.0 or bounds.end.y > 1.0:
						printerr("Rear lamp outside body on ", local_keys[run_index])
						quit(1)
						return
					for prior in zones:
						if bounds.intersects(prior):
							printerr("Overlapping rear lights on ", local_keys[run_index])
							quit(1)
							return
					if local_keys[run_index] == "refusev" and bounds.position.y < .8:
						printerr("Refuse truck lamps must clear the loading arms")
						quit(1)
						return
					zones.append(bounds)
			print("Driving local body ",local_keys[run_index])
			var van := local_keys[run_index] == "vang" and game.local_bodies.shell.find_child("Medium panel van",true,false) != null
			for driver_view in [false, true, false]:
				var cockpit: bool = driver_view and not cart
				game.cockpit_view = driver_view
				game.local_bodies.update(game)
				if yellow:
					check_coupe_controls(game)
				var suv_controls: bool = index == game.SCHOOL_CAR and local_keys[run_index] in ["x5", "touring"] and (
						game.local_bodies.shell.find_child("Fitted luxury SUV", true, false) != null or
						game.local_bodies.shell.find_child("Touring SUV", true, false) != null)
				if suv_controls or electric or (saloon and local_coupe_panel(game, "turboj").mesh.get_surface_count() > 2):
					if not check_wheel_trim(game.cabin_wheel, cockpit, true):
						printerr("Steering trim changed geometry, finish or cockpit visibility")
						quit(1)
						return
				if rally and game.local_bodies.shell.find_child("Glazed rally coupe", true, false):
					for pivot: Node3D in game.player_wheels:
						if not check_wheel_trim(pivot, cockpit, false):
							printerr("Rally wheel trim changed geometry, finish or cockpit visibility")
							quit(1)
							return
				if electric:
					for pivot: Node3D in game.player_wheels:
						var hub: Vector3 = game.ambulance.to_local(pivot.global_position)
						assert(absf(hub.y - pivot.get_meta("radius")) < .001)
						if not cockpit:
							assert(absf(hub.y - (.33435 if pearl else .354)) < .001)
				if local_keys[run_index] == "touring":
					for wheel: MeshInstance3D in game.local_bodies.fitted_wheel_parts:
						assert(wheel.visible != cockpit)
						var expected: float = wheel.get_meta("stock_radius") if cockpit else .32 * wheel.scale.y
						assert(is_equal_approx(wheel.get_parent().get_meta("radius"), expected))
				if sports_sedan:
					for pivot: Node3D in game.player_wheels:
						var hub: Vector3 = game.ambulance.to_local(pivot.global_position)
						var axle := 1.564 if cockpit else 1.503
						if executive and not cockpit:
							axle = 1.825 if hub.z < 0 else 1.571
						assert(absf(absf(hub.z) - axle) < .001)
						assert(absf(hub.y - pivot.get_meta("radius")) < .001)
				if hatch:
					for pivot: Node3D in game.player_wheels:
						var hub: Vector3 = game.ambulance.to_local(pivot.global_position)
						assert(absf(absf(hub.z) - (1.39 if cockpit else 1.2375)) < .001)
						assert(absf(hub.y - (.388 if cockpit else .29)) < .001)
						assert(absf(hub.y - pivot.get_meta("radius")) < .001)
				if winged or striped or citrine:
					assert(game.player_wheels.size() == 4)
					for wheel: Node3D in game.player_wheels:
						var hub: Vector3 = game.ambulance.to_local(wheel.global_position)
						var front := hub.z < 0
						var track := (.805 if front else .835) if cockpit else (.815 if front else .791)
						var axle := (1.18 if front else 1.27) if cockpit else 1.2285
						if citrine and not cockpit:
							track = .8085 if front else .8025
							axle = 1.4285
						if striped and not cockpit:
							track = .740 if front else .745
							axle = 1.3325
						assert(absf(absf(hub.x) - track) < .0005 and absf(absf(hub.z) - axle) < .0005)
						assert(absf(hub.y - wheel.get_meta("radius")) < .001)
				if van or fitted_car or conversion_van or fitted_ambulance:
					if game.local_bodies.fitted_wheel_parts.size() != 4:
						printerr("Missing wheel parts on ", local_keys[run_index])
						quit(1)
						return
					for rim in game.local_bodies.fitted_wheel_parts:
						if fitted_axles or electric or citrine or striped or hatch or sports_sedan or fastback:
							var relative: Transform3D = game.ambulance.global_transform.affine_inverse() * rim.global_transform
							assert(relative.basis.x.x * relative.origin.x > 0.0)
						var rear: bool = (citrine or yellow or stainless) and game.ambulance.to_local(rim.global_position).z > 0
						var rear_width := .255 if yellow else .285
						var rear_diameter := .6612 if yellow else .679
						if stainless:
							var side := signf(game.ambulance.to_local(rim.global_position).x)
							assert(rim.mesh == preload("res://scripts/cross_spoke_wheel.gd").radial())
							assert(game.ambulance.to_local(rim.to_global(Vector3.RIGHT)).x * side > 1.0)
							rear_width = .235
							rear_diameter = .663
						if not van and not check_fitted_wheel(game, rim, rear_width if rear else tyre_width, rear_diameter if rear else tyre_diameter):
							printerr("Incorrect tyre size or pivot on ", local_keys[run_index])
							quit(1)
							return
						if rim.visible == cockpit or rim.mesh.get_surface_count() != (2 if split_finish else 1):
							printerr("Check wheel visibility and surface count on ", local_keys[run_index])
							quit(1)
							return
						if split_finish:
							var rubber := rim.mesh.surface_get_material(0) as StandardMaterial3D
							var steel := rim.mesh.surface_get_material(1) as StandardMaterial3D
							if not rubber or not steel or rubber.metallic >= steel.metallic or rubber.roughness <= steel.roughness:
								printerr("Wheel rim needs a separate polished finish")
								quit(1)
								return
				if long_coupe or striped_fastback or local_keys[run_index] in ["muscleb", "muscleh"]:
					assert(game.local_bodies.coupe_wheels.size() == 4)
					for wheel in game.local_bodies.coupe_wheels:
						var rims := preload("res://scripts/coupe_wheel.gd")
						var fitted := rims.snowflake() if local_keys[run_index] == "muscleh" else rims.mesh()
						var expected_mesh: Mesh = wheel.original if cockpit else fitted
						assert(wheel.node.mesh == expected_mesh)
						assert(cockpit or is_equal_approx(expected_mesh.get_aabb().size.y, .704))
				for entry in game.local_bodies.stock:
					if entry.piece.is_transform_notification_enabled() != (cockpit and entry.notify) \
							or entry.piece.layers != (entry.layers if cockpit else 0):
						printerr("Incorrect host mesh state on ", local_keys[run_index], " / ", entry.piece.name)
						quit(1)
						return
			var optics: Vector4 = finish.get_shader_parameter("headlamps")
			assert(finish.get_shader_parameter("striped_fastback") == striped_fastback)
			var extra: float = finish.get_shader_parameter("second_pair")
			if optics.z <= 0.0 or optics.w <= 0.0 or (extra > 0) != (local_keys[run_index] in ["e30","muscleh","blower","closedhood","hatch","steel"]):
				printerr("Incorrect headlight layout on ", local_keys[run_index])
				quit(1)
				return
			if finish.get_shader_parameter("blue_coupe") != (local_keys[run_index] == "muscleb") \
					or finish.get_shader_parameter("black_coupe") != (local_keys[run_index] == "muscleh"):
				printerr("Incorrect coupe paint on ", local_keys[run_index])
				quit(1)
				return
			if finish.get_shader_parameter("classic_enamel") != (local_keys[run_index] == "classs"):
				printerr("Classic enamel assigned to the wrong exterior on ", tile.text)
				quit(1)
				return
			var truck := local_keys[run_index] in ["fire", "redg9", "redx9", "fireiq"]
			if van:
				for pivot: Node3D in game.player_wheels:
					var centre: Vector3 = game.ambulance.to_local(pivot.global_position)
					var front := centre.z < 0
					var target := Vector3(signf(centre.x) * (.87 if front else .8625), .367, -1.8375 if front else 1.7405)
					var rim := pivot.get_node_or_null("Pressed steel van rim") as MeshInstance3D
					if not rim or not rim.is_visible_in_tree() or centre.distance_to(target) > .0005:
						printerr("Incorrect panel van track, wheelbase or steel face")
						quit(1)
						return
			if van or rally or truck or long_coupe or striped_fastback or local_keys[run_index] in ["classs", "muscleb", "muscleh"]:
				if not local_wheels_clear(game, local_keys[run_index] != "classs", rally or van or long_coupe or striped_fastback):
					printerr("Insufficient wheel clearance on ", local_keys[run_index])
					quit(1)
					return
			if local_keys[run_index] == "classs":
				var classic_panel := game.local_bodies.shell.find_child("Glazed classic coupe", true, false) as MeshInstance3D
				if not classic_panel or not check_classic_tail(classic_panel, finish):
					printerr("Classic rear light circuits miss their domed lenses")
					quit(1)
					return
				# The round lamps occupy the upper wings, above the rectangular parking lamps.
				var indicator_position: Vector2 = finish.get_shader_parameter("front_glass")
				if absf(optics.y-.475)+optics.w > .084 or absf(indicator_position.y-.247) > .025:
					printerr("Classic sedan confused parking lamps and headlights")
					quit(1)
					return
			assert(finish.get_shader_parameter("stainless") == stainless)
			assert(finish.get_shader_parameter("golf_cart") == cart)
			if cart:
				assert(game.headlights.size() == 2)
				for lamp: SpotLight3D in game.headlights:
					var centre: Vector3 = game.ambulance.to_local(lamp.global_position)
					assert(centre.distance_to(Vector3(signf(centre.x)*.32,.64,-1.08)) < .001)
				var marker: Vector4 = finish.get_shader_parameter("rear_reverse")
				assert(marker.y - marker.w > .19, "The lower reflectors must stay passive")
			if stainless:
				var marker: Vector2 = finish.get_shader_parameter("front_glass")
				assert(optics.distance_to(Vector4(.6425,.54167,.080,.04667)) < .005)
				assert(absf(extra - .4575) < .005 and marker.distance_to(Vector2(.5225,.40667)) < .004)
				# Reverse cells sit inboard of the red lenses, with amber at the ends.
				var stop_lens: Vector4 = finish.get_shader_parameter("rear_glass")
				var reverse_lens: Vector4 = finish.get_shader_parameter("rear_reverse")
				var signal_lens: Vector4 = finish.get_shader_parameter("rear_indicator")
				assert(reverse_lens.x + reverse_lens.z < stop_lens.x - stop_lens.z)
				assert(stop_lens.x + stop_lens.z < signal_lens.x - signal_lens.z)
			if local_keys[run_index] == "muscleb":
				var marker: Vector2 = finish.get_shader_parameter("front_glass")
				# The chrome rings span the scanned openings above the bumper.
				if Vector2(optics.x, optics.y).distance_to(Vector2(.708,.385)) > .004 \
						or absf(optics.z-.093) > .003 or absf(optics.w-.071) > .003 \
						or marker.distance_to(Vector2(.718,.214)) > .004:
					printerr("Blue coupe lights miss the sealed beams or bumper apertures")
					quit(1)
					return
			var has_beacon := local_keys[run_index] in ["gtpy", "fire", "fireiq", "redg9", "patrol", "response"]
			if has_beacon:
				var window: Vector2 = finish.get_shader_parameter("beacon_depth")
				assert(window.x > 0 and window.y > window.x and window.y - window.x < .1)
				assert(finish.get_shader_parameter("amber_beacon") == (local_keys[run_index] == "gtpy"))
			if (roadside or has_beacon or local_keys[run_index] == "medkl") and not check_warning_flash(game, finish):
				quit(1)
				return
			var prior_night: float = game.last_night
			var prior_flash: bool = game.player_high_beams.visible
			for state: Vector3 in [Vector3.ZERO, Vector3(.5,0,1.5), Vector3(1,0,3), Vector3(0,1,5), Vector3.ZERO]:
				game.last_night = state.x
				game.player_high_beams.visible = state.y > 0
				game.local_bodies.update(game)
				if finish.get_shader_parameter("front_beam") != state.z:
					printerr("Incorrect front illumination on ", local_keys[run_index])
					quit(1)
					return
			game.last_night = prior_night
			game.player_high_beams.visible = prior_flash
			game.local_bodies.update(game)
			if index == game.FARM_TRACTOR:
				var modern := local_keys[run_index] == "gtpy"
				var saved_season: int = game.weather.season
				for season in [4, 2, saved_season]:
					game.weather.season = season
					game.local_bodies.update(game)
					if game.local_bodies.shell.visible != (modern or season != 4) or (modern and finish.get_shader_parameter("retract_hitch") != (season == 4)):
						printerr("Incorrect tractor body or hitch in season ", season)
						quit(1)
						return
					if modern and season == 4:
						var rail := game.local_bodies.plough_mount as MeshInstance3D
						var pins: Array[Node] = game.vehicle_model.find_children("Piston pivot pin*", "MeshInstance3D", true, false)
						if not rail or not rail.is_visible_in_tree() or pins.size() != 2:
							printerr("Missing blade mount or hydraulic pins")
							quit(1)
							return
						for pin: MeshInstance3D in pins:
							var point := rail.to_local(pin.to_global(pin.get_aabb().get_center()))
							if not rail.get_aabb().has_point(point):
								printerr("Blade pivot misses crossmember at ", point)
								quit(1)
								return
					if season == 4:
						for part in ["Rubber cutting edge*", "Spreader disc"]:
							var tool_mesh := game.vehicle_model.find_child(part, true, false) as MeshInstance3D
							if not tool_mesh or not tool_mesh.layers:
								printerr("Hidden winter equipment on ", tile.text, " ", part)
								quit(1)
								return
			if local_keys[run_index] == "rtea":
				var fitted: Array = game.local_bodies.rolling
				if fitted.size() != 4 or not game.cabin_wheel.get_child(0).layers:
					printerr("Vintage tractor needs four rotating wheels and a working rim")
					quit(1)
					return
				for wheel in fitted:
					if wheel.mesh.mesh.get_surface_count() > 1:
						assert(wheel.mesh.material_override == null)
						var bounds: AABB = wheel.mesh.get_aabb()
						assert(absf(bounds.size.y * .5 - wheel.radius) < .002)
						assert(absf(bounds.size.z * .5 - wheel.radius) < .002)
						assert(wheel.mesh.get_active_material(0).roughness > wheel.mesh.get_active_material(1).roughness)
					if not wheel.mesh.visible or wheel.mesh.get_parent() != wheel.pivot \
							or not is_equal_approx(wheel.pivot.get_meta("radius"),wheel.radius):
						printerr("Vintage wheel detached from its rolling pivot")
						quit(1)
						return
				game.cockpit_view = true
				game.local_bodies.update(game)
				for wheel in fitted:
					if wheel.mesh.visible or not is_equal_approx(wheel.pivot.get_meta("radius"),wheel.original):
						printerr("Cockpit failed to restore tractor running gear")
						quit(1)
						return
				game.cockpit_view = false
				game.local_bodies.update(game)
			if index == game.CHEVRAY_G20 and (not game.player_brake_lens or not game.reverse_lens):
				printerr("Local van needs both brake and reversing signals")
				quit(1)
				return
		if not local_keys.is_empty() and local_keys[run_index] in ["x5", "touring"]:
			game.traffic_occupant_random.seed = 77
		game.start_button.pressed.emit()
		if not local_keys.is_empty():
			check_local_headlights(game)
			check_local_parking(game)
			if local_keys[run_index] in ["patrol", "x5", "touring"]:
				var body_name: String = {"patrol": "Patrol SUV", "x5": "Fitted luxury SUV", "touring": "Touring SUV"}[local_keys[run_index]]
				var fitted := game.local_bodies.shell.find_child(body_name, true, false) as MeshInstance3D
				var rim_name := "Patrol steering rim" if index == game.XC60_POLICE else "Steering wheel rim"
				if fitted and not check_driver_glazing(game, fitted, rim_name):
					printerr("Check SUV seat height, passenger headroom and steering grip")
					quit(1)
					return
			if local_keys[run_index] == "cart":
				var cabin := game.local_bodies.shell.find_child("Electric golf cart", true, false) as MeshInstance3D
				assert(check_driver_glazing(game, cabin, "Steering rim"))
			if local_keys[run_index] in ["yellow", "steel"]:
				assert(check_driver_glazing(game, local_coupe_panel(game, local_keys[run_index]), "Steering rim"))
			if local_keys[run_index] == "farmcab":
				assert(check_driver_glazing(game, local_coupe_panel(game, "farmcab"), "Cab steering rim"))
			if local_keys[run_index] == "roadster":
				assert(check_driver_glazing(game, local_coupe_panel(game, "roadster"), "Three spoke steering wheel"))
			if local_keys[run_index] == "executive":
				assert(check_driver_glazing(game, local_coupe_panel(game, "executive"), "Steering rim"))
			if local_keys[run_index] == "response":
				var cabin := game.local_bodies.shell.find_child("Medical response SUV", true, false) as MeshInstance3D
				assert(check_driver_glazing(game, cabin, "Static_Anthracite_seat_textile"))
			if local_keys[run_index] == "medkl":
				var cabin := game.local_bodies.shell.find_child("Ambulance van", true, false) as MeshInstance3D
				if cabin and cabin.mesh.get_surface_count() > 2 and not check_driver_glazing(game, cabin, "Ambulance steering rim"):
					printerr("Check ambulance glazing, headroom and steering grip")
					quit(1)
					return
			if local_keys[run_index] == "rallyec":
				var rally_cab := game.local_bodies.shell.find_child("Glazed rally coupe", true, false) as MeshInstance3D
				if rally_cab and not check_driver_glazing(game, rally_cab, "Steering wheel rim"):
					printerr("Check rally coupe glazing, wing edge, headroom and steering grip")
					quit(1)
					return
			if local_keys[run_index] == "turboj":
				var turbo := game.local_bodies.shell.find_child("Turbo saloon", true, false) as MeshInstance3D
				if turbo and turbo.mesh.get_surface_count() > 2 and not check_driver_glazing(game, turbo, "Saav steering rim"):
					printerr("Check turbo saloon glass, seat height and steering grip")
					quit(1)
					return
			if local_keys[run_index] == "e30":
				var red_cab := game.local_bodies.shell.find_child("Red cross-spoke coupe", true, false) as MeshInstance3D
				if red_cab and red_cab.mesh.get_surface_count() > 2 and not check_driver_glazing(game, red_cab, "Steering rim"):
					printerr("Check red coupe glazing, headroom and steering grip")
					quit(1)
					return
			if local_keys[run_index] == "citrine":
				var coupe := local_coupe_panel(game, "citrine")
				if coupe.mesh.get_surface_count() > 2 and not check_driver_glazing(game, coupe, "Steering wheel rim"):
					printerr("Check track coupe glazing, headroom and steering grip")
					quit(1)
					return
			if local_keys[run_index] in ["graphite", "pearl"]:
				var electric_cab := game.local_bodies.shell.find_child(local_keys[run_index].capitalize() + " electric sedan", true, false) as MeshInstance3D
				if electric_cab.mesh.get_surface_count() > 2 and not check_driver_glazing(game, electric_cab, "Teslo steering rim"):
					printerr("Check electric sedan glazing, headroom and steering grip")
					quit(1)
					return
			if local_keys[run_index] == "vang":
				var panel_van := game.local_bodies.shell.find_child("Medium panel van", true, false) as MeshInstance3D
				if panel_van and panel_van.mesh.get_surface_count() > 1 and not check_driver_glazing(game, panel_van, "Steering wheel rim"):
					printerr("Check van glazing, steering grip and cargo recesses")
					quit(1)
					return
			if local_keys[run_index] == "fire":
				check_pumper_locker(game)
		if index == game.FARM_TRACTOR and not local_keys.is_empty() and local_keys[run_index] == "gtpy":
			var cab := game.local_bodies.shell.find_child("Panorama tractor", true, false) as MeshInstance3D
			if cab and not check_driver_glazing(game, cab, "Steering wheel"):
				printerr("Check tractor roof clearance, glass and steering grip")
				quit(1)
				return
		if not local_keys.is_empty() and local_keys[run_index] == "trail":
			var panel := game.local_bodies.shell.get_node("Classic crossover") as MeshInstance3D
			assert(check_driver_glazing(game, panel, "Steering pivot"))
		if not local_keys.is_empty() and local_keys[run_index] == "truck2":
			var pickup_cab := game.vehicle_model.find_child("Stepside pickup", true, false) as MeshInstance3D
			if pickup_cab:
				assert(check_driver_glazing(game, pickup_cab, "Steering rim"))
		if not local_keys.is_empty() and local_keys[run_index] == "silverm":
			var sedan := game.vehicle_model.find_child("Glazed silver sedan", true, false) as MeshInstance3D
			if sedan:
				var bounds: AABB = (game.ambulance.global_transform.affine_inverse() * sedan.global_transform) * sedan.get_aabb()
				assert(absf(bounds.size.z - 4.785) < .001 and absf(bounds.end.y - 1.410) < .001)
				assert(local_wheels_clear(game, true, true, .16, .433))
			if sedan and not check_driver_glazing(game, sedan, "Steering rim"):
				printerr("Silver sedan glazing, driver sightline or grip failed")
				quit(1)
				return
		if index == game.CLASSIC_CRUISER and not local_keys.is_empty():
			var coupe := game.vehicle_model.find_child("Glazed classic coupe", true, false) as MeshInstance3D
			if coupe and not check_driver_glazing(game, coupe, "Cruiser steering rim"):
				printerr("Classic coupe glazing, driver sightline or grip failed")
				quit(1)
				return
		if not local_keys.is_empty() and local_keys[run_index] in ["graphite", "pearl", "crew", "midsize"]:
			if index == game.DAM_PICKUP:
				var midsize := local_keys[run_index] == "midsize"
				var pickup := game.vehicle_model.find_child("Midsize pickup" if midsize else "Crew cab pickup", true, false) as MeshInstance3D
				assert(check_driver_glazing(game, pickup, "Pickup steering rim", 1 if midsize else 3))
				var rear_riders: Array[Node] = []
				var rng: RandomNumberGenerator = game.traffic_occupant_random
				var previous_state := rng.state
				rng.seed = 426
				for attempt in 32:
					var old: Node = game.vehicle_model.get_node_or_null("FreeDrivePassengers")
					if old:
						old.free()
					game._sync_player_passengers()
					var group: Node = game.vehicle_model.get_node("FreeDrivePassengers")
					rear_riders = group.find_children("Pickup rear legs", "Node3D", true, false)
					if rear_riders.size() >= 2:
						break
				rng.state = previous_state
				assert(rear_riders.size() >= 2)
				if midsize:
					var riders := game.vehicle_model.get_node("FreeDrivePassengers") as Node3D
					assert(riders.position.is_equal_approx(Vector3(0, -.185, .161)))
					assert(game.dash_speed.layers and game.dash_speed.is_visible_in_tree())
					var roof := TriangleMesh.new()
					assert(roof.create_from_faces(pickup.mesh.get_faces()))
					for rider: Node3D in riders.get_children():
						var hair := rider.get_node("Hair") as MeshInstance3D
						var bounds := pickup.global_transform.affine_inverse() * hair.global_transform * hair.get_aabb()
						var top := Vector3(bounds.get_center().x, bounds.end.y, bounds.get_center().z)
						var contact := roof.intersect_ray(top, Vector3.UP)
						assert(not contact.is_empty() and contact.position.y > top.y + .01, "Passenger above headliner at %s" % top)
				for cockpit in [false, true, false]:
					game.cockpit_view = cockpit
					game.local_bodies.update(game)
					for legs in rear_riders:
						var rider := legs.get_parent() as Node3D
						assert(is_equal_approx(rider.position.z, -.675 if midsize else (-.753 if cockpit else -.488)))
			var roofs := {"graphite": "Graphite electric sedan", "pearl": "Pearl electric sedan", "crew": "Crew cab pickup", "midsize": "Midsize pickup"}
			var panel := game.local_bodies.shell.find_child(roofs[local_keys[run_index]], true, false) as MeshInstance3D
			var ceiling := TriangleMesh.new()
			assert(ceiling.create_from_faces(panel.mesh.get_faces()))
			var original: bool = game.play_as_alma
			for alma in [false, true]:
				game.play_as_alma = alma
				game._apply_player_appearance()
				game._refresh_ui()
				var legs := "Teslo driver legs"
				if index == game.DAM_PICKUP:
					legs = "Alma pickup legs" if alma else "Pickup driver legs"
					var floor_y := .722 if local_keys[run_index] == "midsize" else .907
					for shoe in ["Left boot", "Right boot"]:
						var boot := game.road_driver.get_node(legs + "/" + shoe) as MeshInstance3D
						var bounds := panel.global_transform.affine_inverse() * boot.global_transform * boot.get_aabb()
						assert(absf(bounds.position.y - floor_y) < .005, "Pickup sole height %s" % bounds.position.y)
				assert(game.road_driver.get_node(legs).visible)
				var hair := game.road_driver.get_node("Hair") as MeshInstance3D
				var head := panel.global_transform.affine_inverse() * hair.global_transform * hair.get_aabb()
				for x in [head.position.x, head.get_center().x, head.end.x]:
					var crown := Vector3(x, head.end.y, head.get_center().z)
					var hit := ceiling.intersect_ray(crown, Vector3.UP)
					assert(not hit.is_empty() and hit.position.y > crown.y + .015)
			game.play_as_alma = original
			game._apply_player_appearance()
			game._refresh_ui()
		if not local_keys.is_empty() and (index == game.MUSCLE_COUPE or local_keys[run_index] in ["hatch", "slate", "executive", "bluewing", "citrine"]):
			check_low_coupe_driver(game, local_keys[run_index])
		if index == game.CLASSIC_FASTBACK and not check_fastback_dials(game.vehicle_model):
			printerr("Each fastback dial needs a centred pointer and 17 printed marks")
			quit(1)
			return
		if index == game.ELECTRIC_SEDAN and not (check_teslo_roof(game) and check_driver_clearance(game, tile.text)):
			quit(1)
			return
		if index in [game.CLASSIC_FASTBACK, game.VOVLO_434, game.CLASSIC_CRUISER] and not check_driver_clearance(game, tile.text):
			quit(1)
			return
		if index in game.MARKED_WORK_JOBS:
			if not game.mission_marker.visible or game.phone.current_job.is_empty() or game.phone.take_job.visible:
				printerr("The work vehicle must show its own job in the phone: ", tile.text)
				quit(1)
				return
			game.phone.take_job.pressed.emit()
			if not game.free_drive:
				printerr("An unrelated parcel job replaced the marked work job: ", tile.text)
				quit(1)
				return
		if not game.speedometer_face.is_visible_in_tree() or game.speedometer_kmh != 0 or not is_equal_approx(game.speedometer_needle.rotation_degrees, 150.0):
			printerr("A newly selected vehicle must start with a visible, zeroed speedometer: ", tile.text)
			quit(1)
			return
		if index in [game.CHEVRAY_G20, game.SYBERTRAK]:
			var driver: Vector3 = game.ambulance.to_local(
				game.road_driver.to_global(Vector3(0, 1.635, -.003)))
			var steering_column: Vector3 = game.ambulance.to_local(game.cabin_wheel.global_position)
			if absf(driver.x - steering_column.x) > .035 or driver.z - steering_column.z < .15 or driver.z - steering_column.z > .7:
				printerr("The driver must sit behind the steering wheel. Driver ", driver, " wheel ", steering_column)
				quit(1)
				return
		if index == game.SYBERTRAK:
			for pattern in ["Bed pan", "Continuous folded arch cladding*"]:
				var panels: Array[Node] = game.vehicle_model.find_children(pattern, "MeshInstance3D", true, false)
				assert(panels.size() == (1 if pattern == "Bed pan" else 4))
				for panel: MeshInstance3D in panels:
					var polymer := panel.get_active_material(0) as StandardMaterial3D
					assert(polymer.cull_mode == BaseMaterial3D.CULL_BACK and polymer.metallic == 0.0)
					assert(polymer.detail_enabled and polymer.detail_normal and polymer.roughness_texture)
			var steel_side := game.vehicle_model.find_child("Cut stainless side panel*", true, false) as MeshInstance3D
			assert(steel_side.get_active_material(0) == steel_side.mesh.surface_get_material(0))
		if index == game.SYBERTRAK and game.ambulance.to_local(game.cabin_wheel.global_position).x >= 0.0:
			printerr("The pickup steering wheel must be on the vehicle's left side")
			quit(1)
			return
		if index == game.CHEVRAY_G20:
			var privacy := 0
			var alloys := 0
			for part: MeshInstance3D in game.vehicle_model.find_children("*", "MeshInstance3D", true, false):
				if part.name.begins_with("Rear door privacy glass"):
					assert(part.material_override == game.camper_glazing and game.camper_glazing != null)
					privacy += 1
				if part.mesh and part.mesh.get_surface_count() == 1:
					var imported := part.mesh.surface_get_material(0)
					if imported and imported.resource_name == "Brushed equipment metal":
						var rim_finish := part.get_active_material(0) as StandardMaterial3D
						assert(rim_finish != imported and rim_finish.cull_mode == BaseMaterial3D.CULL_BACK)
						assert(rim_finish.detail_enabled and rim_finish.detail_normal and rim_finish.roughness_texture)
						alloys += 1
			assert(privacy == 2 and alloys == 28)
			var speed_pointer := game.vehicle_model.find_child("G20 speedometer needle", true, false) as Node3D
			var speed_face := game.vehicle_model.find_child("G20 speedometer face", true, false) as Node3D
			if not speed_pointer or not speed_face or speed_pointer.global_position.distance_to(speed_face.global_position) > .05:
				printerr("Chevray speedometer needle is detached from its dial")
				quit(1)
				return
			var glass_parts: Array[Node] = game.vehicle_model.find_children("Headlamp lens*", "MeshInstance3D", true, false)
			var filaments: Array[Node] = game.vehicle_model.find_children("Sealed beam filament*", "MeshInstance3D", true, false).filter(func(part: Node): return not String(part.name).begins_with("Sealed beam filament support"))
			if glass_parts.size() != 2 or filaments.size() != 2:
				printerr("Van must have two separate glass covers and filaments")
				quit(1)
				return
			for night in [true, false]:
				game.time_mode = int(night)
				game._update_daylight(0)
				if not glass_parts.all(func(part: MeshInstance3D):
					var finish := part.get_active_material(0) as StandardMaterial3D
					return finish != game.projector_finish and finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and not finish.emission_enabled) or not filaments.all(func(part: MeshInstance3D):
					var finish := part.get_active_material(0) as StandardMaterial3D
					return finish == game.projector_finish and (finish.emission_energy_multiplier > 0) == night):
					printerr("Van glass must stay transparent while only the filaments switch with day/night")
					quit(1)
					return
			var lamps: Array = game.driven_turn_signals.left + game.driven_turn_signals.right
			if game.driven_turn_signals.left.size() != 2 or game.driven_turn_signals.right.size() != 2 or not lamps.all(func(part: MeshInstance3D):
				return String(part.get_parent().name).begins_with("Front indicator lens") or String(part.get_parent().name).begins_with("Tail lamp lens")):
				printerr("Van indicators must use the four authored lenses")
				quit(1)
				return
			for lamp: MeshInstance3D in lamps:
				if String(lamp.get_parent().name).begins_with("Tail lamp lens"):
					var flash := lamp.material_override as StandardMaterial3D
					var base := (lamp.get_parent() as MeshInstance3D).get_active_material(0) as StandardMaterial3D
					if flash.emission.r <= flash.emission.g * 3 or base.albedo_color.r <= base.albedo_color.g * 3:
						printerr("Van rear signals must flash red and retain their red unlit lenses")
						quit(1)
						return
			for direction in [-1, 1]:
				game.driven_turn_signals.advance(direction, 0.0, true)
				if not game.driven_turn_signals.left.all(func(lamp: MeshInstance3D): return lamp.visible == (direction < 0)) or not game.driven_turn_signals.right.all(func(lamp: MeshInstance3D): return lamp.visible == (direction > 0)):
					printerr("Van indicators must follow the selected side")
					quit(1)
					return
			game.driven_turn_signals.advance(0.0, 0.0, false)
		if index == game.HUNTSMAN:
			var signals = game.driven_turn_signals
			for direction in [-1, 1]:
				signals.advance(direction, 0.0, true)
				var active: Array = signals.left if direction < 0 else signals.right
				var inactive: Array = signals.right if direction < 0 else signals.left
				assert(active.size() == 2 and inactive.all(func(light): return not light.visible))
				for lamp in active:
					assert(lamp.visible and game.ambulance.to_local(lamp.global_position).x * direction > 0)
				var mount := active[0].get_parent() as MeshInstance3D
				var bar := mount.get_parent() as MeshInstance3D
				assert(str(bar.name).begins_with("Rack crossbar") and bar.position.z > .85)
				assert(bar.get_aabb().intersects(AABB(mount.position + mount.get_aabb().position, mount.get_aabb().size)))
				var lens := active[1].get_parent() as MeshInstance3D
				assert(str(lens.name).begins_with("Rear indicator amber lens") and lens.mesh == active[1].mesh)
			signals.advance(0.0, 0.0, false)
		if index in [game.MATREX, game.AIRSTRIM] and not check_camper_lamps(game):
			printerr("Check camper glazing and independent cab and caravan lamps")
			quit(1)
			return
		if index == game.PORSCHE and not check_coupe_lights(game):
			printerr("Track coupe turn signals must meet both fascias on the selected side")
			quit(1)
			return
		if index == game.SYBERTRAK:
			var indicators: Array = game.driven_turn_signals.left + game.driven_turn_signals.right
			if game.driven_turn_signals.left.size() != 2 or game.driven_turn_signals.right.size() != 2 or not indicators.all(func(part: MeshInstance3D):
				return String(part.get_parent().name).begins_with("Front side amber marker") or String(part.get_parent().name).begins_with("Rear indicator lens")):
				printerr("Pickup indicators must use the four authored lenses")
				quit(1)
				return
			for direction in [-1, 1]:
				game.driven_turn_signals.advance(direction, 0.0, true)
				if not game.driven_turn_signals.left.all(func(lamp: MeshInstance3D): return lamp.visible == (direction < 0)) or not game.driven_turn_signals.right.all(func(lamp: MeshInstance3D): return lamp.visible == (direction > 0)):
					printerr("Pickup front and rear indicators must follow the selected side")
					quit(1)
					return
			game.driven_turn_signals.advance(0.0, 0.0, false)
			var shields: Array[Node] = game.vehicle_model.find_children("Headlamp protective cover*", "MeshInstance3D", true, false)
			if shields.size() != 2 or not shields.all(func(part: MeshInstance3D):
				var finish := part.get_active_material(0) as StandardMaterial3D
				return finish != game.projector_finish and not finish.emission_enabled):
				printerr("Pickup clear shields must stay separate from the light emitters")
				quit(1)
				return
		if index == game.MAYBAR:
			var grille := game.vehicle_model.find_child("Saloon radiator blades", true, false) as MultiMeshInstance3D
			var parked_grille := game.parked_cars[index].find_child("Saloon radiator blades", true, false) as MultiMeshInstance3D
			var backing := game.vehicle_model.find_child("Grille dark recessed face", true, false) as MeshInstance3D
			if not grille or not backing or not parked_grille or parked_grille.multimesh != grille.multimesh or grille.multimesh.instance_count != 21:
				printerr("Missing saloon radiator assembly")
				quit(1)
				return
			var panel := backing.transform * backing.get_aabb()
			# The headless dummy renderer returns identity for all instance transforms.
			for i in (0 if DisplayServer.get_name() == "headless" else 21):
				var bounds := grille.multimesh.get_instance_transform(i) * grille.multimesh.mesh.get_aabb()
				if bounds.end.z <= panel.end.z or bounds.position.z >= panel.end.z or absf(bounds.get_center().y - panel.get_center().y) > .001 or absf(bounds.size.y - panel.size.y) > .01:
					printerr("Saloon radiator blade must meet the backing along its full height ", bounds, panel)
					quit(1)
					return
		if index == game.SYBERTRAK and not check_pickup_reverse_camera(game):
			quit(1)
			return
		var start: Transform3D = game.ambulance.transform
		if index == game.GULLWING:
			var parked: Node3D = game.parked_cars[index]
			for label: String in ["Left", "Right"]:
				var hinge := label + "GullwingHinge"
				var open_door := parked.find_child(hinge, true, false) as Node3D
				var closed_door := game.vehicle_model.find_child(hinge, true, false) as Node3D
				var expected_angle := -67.0 if label == "Left" else 67.0
				if open_door == null or closed_door == null or not is_equal_approx(open_door.rotation_degrees.z, expected_angle) or not is_zero_approx(closed_door.rotation.z):
					printerr("Gullwing doors must be raised when parked and closed when driving")
					quit(1)
					return
			if game.player_wheels.size() != 4 or game.front_knuckles.size() != 2:
				printerr("Gullwing coupe must have four rotating wheels and two steering joints")
				quit(1)
				return
			for wheel: Node3D in game.player_wheels:
				for pattern: String in ["Alloy wheel forked spokes*", "Alloy wheel barrel*", "Brake disc*", "Wheel hub*"]:
					if wheel.find_children(pattern, "MeshInstance3D", false, false).size() != 1:
						printerr("Gullwing wheel must rotate with exactly one ", pattern)
						quit(1)
						return
				if wheel.get_parent().find_children("Red brake caliper*", "MeshInstance3D", false, false).size() != 1:
					printerr("Gullwing caliper must follow the knuckle without spinning")
					quit(1)
					return
		if index == game.BULLDOZER:
			Input.action_press("ui_right")
			for frame in 25:
				game._drive(1.0 / 60.0)
			Input.action_release("ui_right")
			var tracks = game.bulldozer_tracks
			if start.origin.distance_to(game.ambulance.position) > .05 or start.basis.z.angle_to(game.ambulance.basis.z) < .1 or tracks.belts.size() != 2 or is_equal_approx(tracks.offsets.x, tracks.offsets.y):
				printerr("Bulldozer did not turn in place on its tracks")
				quit(1)
				return
			var left: Node3D = tracks.sprockets[0]
			var right: Node3D = tracks.sprockets[1]
			assert(left.rotation.x * right.rotation.x < 0.0)
			var before_rotation := Vector2(left.rotation.x, right.rotation.x)
			var pitch: float = tracks.circuit.get_baked_length() / tracks.SHOE_COUNT
			tracks.advance(pitch, 0.0)
			var after_rotation := Vector2(left.rotation.x, right.rotation.x)
			for side in 2:
				assert(is_equal_approx(angle_difference(before_rotation[side], after_rotation[side]), TAU / tracks.SPROCKET_TEETH))
			tracks.advance(-pitch, 0.0)
			assert(Vector2(left.rotation.x, right.rotation.x).is_equal_approx(before_rotation))
			game.ambulance.transform = start
			game.steering = 0.0
		var expected_wheels: int = {
			game.PUCH_DAKOTA: 2, game.POLICE_MOTORCYCLE: 2, game.HARLY: 2, game.SHOPPER: 3, game.TUK_TUK: 3, game.MOTOCROSS: 2, game.SNOWMOBILE: 8, game.MOWER: 6,
			game.DUMPER: 6, game.REFUSE: 6, game.TIPPER: 6, game.MIXER_TRUCK: 6, game.LADDER_TRUCK: 6,
			game.HEAVY_RECOVERY: 8, game.HOOKLIFT_TRUCK: 6, game.CONTAINER_TRUCK: 6,
			game.BULLDOZER: 0, game.PAVER: 0, game.ROAD_MILL: 0, game.ROAD_MARKER: 7, game.VACUUM_TRUCK: 8 if game.local_bodies.tag_axle else 6, game.TIMBER_TRUCK: 6, game.PUMP_TRUCK: 8, game.PETERBILD: 10,
		}.get(index,4)
		# The articulated rig owns its six independent wheel paths.
		var rig_wheels: Array[Node3D] = []
		if index == game.DUMPER:
			var rig = game.dumper_vehicle.rig
			for role in rig.WHEEL_ROLES:
				rig_wheels.append(rig.roles[role])
			assert(game.player_wheels.is_empty())
		if game.player_wheels.size() + rig_wheels.size() != expected_wheels:
			printerr("Incorrect rolling wheel count for ",tile.text,": ",game.player_wheels.size())
			quit(1)
			return
		if index == game.AVENTARO:
			var wing := game.vehicle_model.find_child("Swept carbon airfoil", true, false) as MeshInstance3D
			var outlets: Array = game.vehicle_model.find_children("High titanium outlet*", "MeshInstance3D", true, false)
			if not wing or wing.get_aabb().size.x < 1.85 or outlets.size() != 2:
				printerr("Supercar wing or twin outlets missing")
				quit(1)
				return
			var left: Vector3 = outlets[0].get_aabb().get_center()
			var right: Vector3 = outlets[1].get_aabb().get_center()
			if absf(left.x - right.x) < .6 or minf(left.y, right.y) < .44:
				printerr("Supercar exhausts must sit apart above the diffuser")
				quit(1)
				return
		if index == game.CONTINENTALE and not check_tourer_front(game.vehicle_model):
			printerr("Grand tourer grille or headlamp fit failed")
			quit(1)
			return
		if index in [game.AVENTARO, game.TURBO_86, game.CONTINENTALE, game.MATREX]:
			for wheel in game.player_wheels:
				var axle: float = game.ambulance.to_local(wheel.global_position).z
				var radius: float = {game.CONTINENTALE: .355, game.MATREX: .36}.get(index, .309)
				if index == game.AVENTARO:
					radius = .335 if axle < 0.0 else .353
				if absf(float(wheel.get_meta("radius")) - radius) > .002:
					printerr("Rolling radius does not match the tire on ", tile.text)
					quit(1)
					return
		var forward_roll := wheel_bases(game.player_wheels)
		var track_group: RefCounted = game.bulldozer_tracks
		var forward_belt: Vector2 = track_group.offsets if track_group else Vector2.ZERO
		game._drive(1.0/60.0)
		if wheels_rolled(game.player_wheels, forward_roll) \
				or (track_group and track_group.offsets != forward_belt):
			printerr("Rolling gear moved while stationary on ", tile.text)
			quit(1)
			return
		if index in [1, game.ELECTRIC_SEDAN, game.CONTINENTALE, game.TIPPER, game.MIXER_TRUCK, game.LADDER_TRUCK] and not check_driver_display(game, Vector3.ZERO, "Stopped"):
			quit(1)
			return
		Input.action_press("ui_up")
		Input.action_press("ui_right", .35)
		var rig_before := wheel_bases(rig_wheels)
		var before_last_frame: Vector3
		for frame in 60:
			before_last_frame = game.ambulance.global_position
			if frame == 59:
				forward_roll = wheel_bases(game.player_wheels)
				rig_before = wheel_bases(rig_wheels)
				forward_belt = track_group.offsets if track_group else Vector2.ZERO
			if index == game.BULLDOZER or (index in [1, game.SNOWMOBILE, game.VOVLO_434, game.ELECTRIC_SEDAN, game.CONTINENTALE, game.TIPPER, game.MIXER_TRUCK, game.LADDER_TRUCK] and frame == 59):
				game._process(1.0 / 60.0)
			else:
				game._drive(1.0/60.0)
		Input.action_release("ui_up")
		Input.action_release("ui_right")
		for i in rig_wheels.size():
			assert(not rig_before[i].is_equal_approx(rig_wheels[i].basis), "Dumper wheel did not roll forward")
		var forward_step: Vector3 = game.ambulance.global_position - before_last_frame
		if index in [1, game.ELECTRIC_SEDAN, game.CONTINENTALE, game.TIPPER, game.MIXER_TRUCK, game.LADDER_TRUCK] and not check_driver_display(game, forward_step, "Forward"):
			quit(1)
			return
		if index == game.SNOWMOBILE:
			var shared_roller: Mesh
			for sled: Node3D in [game.vehicle_model, game.parked_cars[index]]:
				var rollers := sled.find_children("Bogie tyre*", "MeshInstance3D", true, false)
				assert(rollers.size() == 8 and not sled.find_child("Wheel face*", true, false))
				for roller: MeshInstance3D in rollers:
					if shared_roller == null:
						shared_roller = roller.mesh
					assert(roller.mesh == shared_roller)
					if sled == game.vehicle_model:
						assert(roller.get_parent() in game.player_wheels)
						assert(absf(roller.get_parent().get_meta("radius") - .169) < .0001)
			if not check_snowmobile_track(track_group, game.parked_cars[index]):
				printerr("Snowmobile tread must fit the belt and clear the ground through a full turn")
				quit(1)
				return
			for model: Node3D in [game.vehicle_model, game.parked_cars[index]]:
				var fairing := model.find_child("Tunnel and fairing", true, false) as MeshInstance3D
				var finish := fairing.get_active_material(0) as ShaderMaterial if fairing else null
				if not finish or finish.shader != preload("res://environment/snowmobile_fairing.gdshader"):
					printerr("Missing snowmobile fairing finish on ", model.name)
					quit(1)
					return
			game._refresh_status()
			if game.dash_speed.get_parent().name != "Instrument display" or game.speedometer_kmh <= 0 \
					or game.dash_speed.text != game.tr("%d km/h") % game.speedometer_kmh:
				printerr("Snowmobile display must show the measured road speed")
				quit(1)
				return
		if index == game.VOVLO_434 and not check_vovlo_speed_needle(game, Vector2(forward_step.x, forward_step.z).length() * 60.0):
			quit(1)
			return
		if not local_keys.is_empty():
			check_local_steering(game, 1)
			if game.player_wheels.size() < 4 or not game.player_wheels.all(visible_wheel):
				printerr("Missing visible rolling tyre on ", local_keys[run_index])
				quit(1)
				return
		var forward_distance: float = forward_step.dot(-game.ambulance.global_basis.z)
		if not check_roll(game.player_wheels,forward_roll,forward_distance,-game.ambulance.global_basis.z,tile.text) \
				or not check_belt_roll(track_group,forward_belt,1.0,tile.text):
			quit(1)
			return
		if index == game.XC60_POLICE:
			check_patrol_suv_glass(game.vehicle_model)
			check_patrol_suv_glass(game.parked_cars[index])
			check_patrol_suv_glass(game.find_child("VolvaPatrolSUV", true, false))
			var patrols := 0
			for item in game.traffic_data:
				if item.model.scene_file_path == game.VEHICLE_SCENES_ALL[index]:
					check_patrol_suv_glass(item.model)
					patrols += 1
			assert(patrols > 0)
			var wheel: Node3D = game.cabin_wheel
			assert(wheel and not wheel.basis.is_equal_approx(game.cabin_wheel_rest_basis))
			assert(wheel.has_node("Patrol steering rim") and wheel.has_node("Patrol steering controls"))
		if index == game.WHEEL_LOADER:
			var signals = game.driven_turn_signals
			for side in [-1, 1]:
				signals.advance(side, 0, true)
				var lights: Array = signals.left if side < 0 else signals.right
				var mounts := {}
				for light: MeshInstance3D in lights:
					var lens := light.get_parent() as MeshInstance3D
					var mount := lens.get_parent() as MeshInstance3D
					var front := mount != null and mount.get_parent().name == "Articulation"
					var prefix := "Curved wheel guard" if front else "Rear combination lamp"
					if not mount or not mount.name.begins_with(prefix) or not light.is_visible_in_tree() \
							or game.ambulance.to_local(light.global_position).x * side <= 0:
						printerr("Loader indicator must follow its mounting panel and selected side")
						quit(1)
						return
					var faces := mount.mesh.get_faces()
					var closest := INF
					for i in range(0, faces.size(), 3):
						var span := Vector3.BACK * .1
						var point = Geometry3D.segment_intersects_triangle(lens.position-span, lens.position+span, faces[i], faces[i+1], faces[i+2])
						if point != null:
							closest = minf(closest, point.distance_to(lens.position))
					if closest > .002:
						printerr("Detached loader indicator ", mount.name, closest)
						quit(1)
						return
					mounts[front] = true
				if lights.size() != 2 or mounts.size() != 2:
					quit(1)
					return
			signals.advance(0, 0, false)
			var wheel: Node3D = game.cabin_wheel
			assert(not wheel.basis.is_equal_approx(game.cabin_wheel_rest_basis))
			var cushion := game.vehicle_model.find_child("Operator seat cushion", true, false) as MeshInstance3D
			var hips := game.road_driver.get_node("TrouserSeat") as MeshInstance3D
			var seat_top := cushion.to_global(Vector3(0, cushion.get_aabb().end.y, 0))
			var wheel_axis: Vector3 = wheel.global_basis * game.cabin_wheel_axis
			var toward_seat := seat_top - wheel.global_position
			toward_seat.y = 0.0
			assert(absf(wheel.global_position.y - seat_top.y - .38) < .02)
			assert(wheel_axis.dot(toward_seat.normalized()) > .3 and wheel_axis.y > .7)
			var original_avatar: bool = game.play_as_alma
			for alma in [false, true]:
				game.play_as_alma = alma
				game._apply_player_appearance()
				game._refresh_ui()
				var hip_bottom := hips.to_global(Vector3(0, hips.get_aabb().position.y, 0))
				assert(absf(hip_bottom.y - seat_top.y + .02) < .006)
				assert(game.road_driver.get_node("CarLegs").visible)
				var arms: Array = game.road_driver.get_meta("arms")
				for hand_index in arms.size():
					var palm: Node3D = arms[hand_index].get_node("Hand")
					var grip := wheel.to_global(Vector3.RIGHT * game.grip_radius * (-1 if hand_index == 0 else 1))
					assert(palm.to_global(game.PALM_GRIP).distance_to(grip) < .005)
			game.play_as_alma = original_avatar
			game._apply_player_appearance()
			game._refresh_ui()
		var travel: float = start.origin.distance_to(game.ambulance.position)
		var turn: float = start.basis.z.angle_to(game.ambulance.basis.z)
		if game.vehicle_index != index or travel < .3 or turn < .005:
			printerr("Menu driving failed for ",tile.text," distance=",travel," turn=",turn)
			quit(1)
			return
		if index == game.BULLDOZER:
			var step: Vector3 = game.ambulance.global_position - before_last_frame
			var kmh := Vector2(step.x, step.z).length() * 216.0
			var needle: float = game.speedometer_needle.rotation_degrees
			if kmh < 1.0 or game.speedometer_kmh != roundi(kmh) or absf(needle - (150.0 + 8.0 * kmh)) > .01:
				printerr("Bulldozer speedometer did not match its actual movement")
				quit(1)
				return
		if index == game.SWEEPER:
			var wheel: Node3D = game.cabin_wheel
			if wheel == null or wheel.basis.is_equal_approx(game.cabin_wheel_rest_basis) \
					or not wheel.has_node("Steering wheel rim") \
					or wheel.find_children("Steering wheel spoke*", "MeshInstance3D", false, false).size() != 3 \
					or not game.vehicle_model.has_node("Steering column"):
				printerr("The sweeper rim and spokes must turn around a fixed column")
				quit(1)
				return
		if index == game.GULLWING:
			var wheel: Node3D = game.cabin_wheel
			if wheel == null or wheel.basis.is_equal_approx(game.cabin_wheel_rest_basis) \
					or not wheel.find_child("Steering wheel rim*", false, false) \
					or not wheel.find_child("Steering hub", false, false):
				printerr("Gullwing steering must turn the rim and hub together")
				quit(1)
				return
		if index in [game.FOORD_T, game.WILLIS_JIP]:
			if index == game.WILLIS_JIP:
				var lugs: Array = game.vehicle_model.find_children("Block tread lug*", "MeshInstance3D", true, false)
				if lugs.size() != 4 or game.vehicle_model.find_children("Spare tire tread*", "MeshInstance3D", true, false).size() != 1:
					printerr("Off-road vehicle needs four tread meshes and a spare")
					quit(1)
					return
				for lug in lugs:
					var pivot: Node3D = lug.get_parent()
					if not pivot.name.begins_with("Rolling wheel") or pivot.find_children("Wheel rim*", "MeshInstance3D", false, false).size() != 1 or lug.mesh != lugs[0].mesh or not lug.transform.is_equal_approx(Transform3D.IDENTITY):
						printerr("Off-road tread detached from the rolling rim")
						quit(1)
						return
			var wheel: Node3D = game.cabin_wheel
			var has_rotating_detail := false
			if wheel != null:
				if index == game.WILLIS_JIP:
					has_rotating_detail = wheel.find_children("Steering wheel spoke*", "MeshInstance3D", false, false).size() == 3 \
						and wheel.has_node("Steering wheel horn cap")
				else:
					has_rotating_detail = wheel.has_node("Steering wheel crossbar")
			if wheel == null or wheel.basis.is_equal_approx(game.cabin_wheel_rest_basis) \
					or not wheel.has_node("Steering wheel rim") or not has_rotating_detail:
				printerr("Classic steering rim and wheel details must turn together on ", tile.text)
				quit(1)
				return
			var seat_offset: Vector3 = game.road_driver_mount.to_local(wheel.global_position) - game.road_driver.position
			if absf(seat_offset.x) > .09:
				printerr("Classic driver is not aligned with the wheel on ", tile.text)
				quit(1)
				return
		if index == game.HUNTSMAN:
			var hardware := {"Block tread lug*": 72, "Radial spoke*": 20, "Raised footboard traction rib*": 14}
			for pattern in hardware:
				var copies: Array = game.vehicle_model.find_children(pattern, "MeshInstance3D", true, false)
				assert(copies.size() == hardware[pattern])
				for part: MeshInstance3D in copies:
					assert(part.mesh == copies[0].mesh)
					assert(part.is_visible_in_tree())
					if pattern != "Raised footboard traction rib*":
						assert(part.get_parent() in game.player_wheels)
			for label in ["Padded two-up seat", "Passenger backrest cushion"]:
				var cushion := game.vehicle_model.find_child(label, true, false) as MeshInstance3D
				assert(cushion)
				var vinyl := cushion.get_active_material(0) as ShaderMaterial
				assert(vinyl and vinyl.shader == preload("res://vehicles/quad_vinyl.gdshader"))
				assert(vinyl.get_shader_parameter("grain") == preload("res://art/surfaces/rubber.png"))
				assert(vinyl.get_shader_parameter("backrest") == (label == "Passenger backrest cushion"))
			var backing := game.vehicle_model.find_child("Passenger backrest molded backing", true, false) as MeshInstance3D
			assert(backing and backing.get_active_material(0) is StandardMaterial3D)
			var bar: Node3D = game.cabin_wheel
			if not bar or bar.basis.is_equal_approx(game.cabin_wheel_rest_basis) \
					or bar.find_children("ATV control grip*", "MeshInstance3D", false, false).size() != 2:
				printerr("ATV grips must turn with the handlebar")
				quit(1)
				return
		if not game.road_driver.is_visible_in_tree():
			printerr("Missing driver in exterior driving view for ", tile.text)
			quit(1)
			return
		if index in [game.REFUSE, game.TIPPER, game.MIXER_TRUCK, game.HOOKLIFT_TRUCK, game.HEAVY_RECOVERY] and not check_truck_fasteners(game, index):
			printerr("Truck fasteners must rotate with and meet every rim on ", tile.text)
			quit(1)
			return
		if index == game.FOOD_TRUCK:
			for truck: Node3D in [game.vehicle_model, game.parked_cars[index]]:
				if not check_food_truck_closure(truck):
					printerr("The road kitchen needs a sealed shutter and clear rear door edges")
					quit(1)
					return
				if not check_food_truck_hinges(truck):
					printerr("Food truck hinge brackets must meet the body and door skins")
					quit(1)
					return
		if index in [game.REFUSE, game.ICE_CREAM]:
			var pane_pattern := "Panoramic windshield*" if index == game.REFUSE else "Swept windscreen*"
			for model: Node3D in [game.vehicle_model, game.parked_cars[index]]:
				if index == game.ICE_CREAM and not check_van_front(model):
					printerr("Van front trim and optics must follow the bonnet on ", model.name)
					quit(1)
					return
				var panes: Array[Node] = model.find_children(pane_pattern, "MeshInstance3D", true, false)
				var expected_panes := 1 if index == game.REFUSE else 2
				if panes.size() != expected_panes:
					printerr("Missing front windscreen panes for ", model.name)
					quit(1)
					return
				for pane: MeshInstance3D in panes:
					var glass := pane.get_active_material(0) as BaseMaterial3D
					if glass == null or glass.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED or not is_equal_approx(glass.albedo_color.a, .33):
						printerr("Incorrect front windscreen transparency for ", model.name, ": ", pane.get_active_material(0), " mode=", glass.transparency if glass else -1, " alpha=", glass.albedo_color.a if glass else -1.0)
						quit(1)
						return
		if index == game.STAINLESS_COUPE and not check_stainless_grille():
			printerr("The stainless coupe needs three exposed lower grille bars and a recessed backing")
			quit(1)
			return
		if index == game.A_TRACTOR:
			if not _check_pickup_bodywork():
				quit(1)
				return
			if game.player_wheels.size() != 4:
				printerr("The A-tractor needs four rolling wheels")
				quit(1)
				return
			for wheel: Node3D in game.player_wheels:
				var valves := wheel.find_children("Tire valve*", "MeshInstance3D", false, false)
				var spokes := wheel.find_children("Alloy wheel spoke*", "MeshInstance3D", false, false)
				if valves.size() != 3 or spokes.size() != 10 or is_zero_approx(wheel.rotation.x):
					printerr("Each A-tractor wheel must roll with ten spokes and all three valve parts")
					quit(1)
					return
				if not wheel.find_child("Brake disc*", false, false) or not wheel.get_parent().find_child("A-tractor brake caliper*", false, false):
					printerr("A-tractor discs must roll while calipers stay on the knuckles")
					quit(1)
					return
		if index == game.FAMILY_ESTATE:
			if tile.get_meta("vehicle_name") != "Family estate" or not check_family_estate_identity(game.vehicle_model) or not check_family_estate_identity(game.parked_cars[index]):
				printerr("Passaro must retain its white enamel and centered ARASH plates in both game models")
				quit(1)
				return
		if index == game.MINI_CABRIO:
			for car in [game.vehicle_model, game.parked_cars[index]]:
				if not check_convertible_reflectors(car):
					printerr("Check convertible rear reflector profile and triangle count")
					quit(1)
					return
				var canvas := car.find_child("Woven hood textile", true, false) as MeshInstance3D
				if not canvas:
					printerr("Missing stowed roof on the small convertible")
					quit(1)
					return
				var cloth := canvas.get_active_material(0) as StandardMaterial3D
				if not cloth or not cloth.detail_enabled or cloth.detail_uv_layer != BaseMaterial3D.DETAIL_UV_2 \
						or not cloth.detail_albedo or not canvas.mesh.shadow_mesh \
						or not (canvas.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_TEX_UV2) \
						or not (canvas.mesh.surface_get_format(0) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES):
					printerr("Check convertible roof binding and shadow mesh encoding")
					quit(1)
					return
				var bounds := canvas.transform * canvas.get_aabb()
				if not cloth.normal_texture or not cloth.normal_enabled or not cloth.roughness_texture or cloth.metallic > .01 \
						or bounds.size.x < 1.48 or bounds.position.z > -1.53 or bounds.end.z > -1.12 \
						or bounds.end.y < 1.13 or bounds.end.y > 1.22:
					printerr("Check the folded canvas material and rear deck fit ", bounds)
					quit(1)
					return
		if index in [0, 3, game.ELECTRIC_SEDAN, game.MINI_CABRIO, game.QUATTRO, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE, game.A_TRACTOR, game.LADDER_TRUCK, game.XC60_POLICE]:
			var spindle_pattern: String = {
				0: "Windscreen wiper spindle*",
				3: "Windscreen wiper spindle cap*",
				game.ELECTRIC_SEDAN: "Windscreen wiper spindle*",
				game.MINI_CABRIO: "Windscreen wiper spindle*",
				game.QUATTRO: "Wiper spindle shroud*",
				game.MULTUM: "Windscreen wiper spindle*",
				game.VOVLO_434: "Wiper pivot*",
				game.FAMILY_ESTATE: "Windscreen wiper spindle*",
				game.A_TRACTOR: "Windscreen wiper spindle*",
				game.LADDER_TRUCK: "Wiper pivot boot*",
				game.XC60_POLICE: "Front wiper pivot*",
			}[index]
			if not check_wipers(game, spindle_pattern):
				printerr("Wipers must swing around their modeled spindles and park after rain on ", tile.text)
				quit(1)
				return
		game._update_traffic(0.0)
		var signals = game.driven_turn_signals
		if index in [44, 45]:
			for side in [-1, 1]:
				var ends := {}
				for light: MeshInstance3D in (signals.left if side < 0 else signals.right):
					var lens := light.get_parent() as MeshInstance3D
					var center := lens.to_global(lens.get_aabb().get_center())
					var local: Vector3 = game.ambulance.to_local(center)
					var front := local.z < 0
					if local.x * side <= 0 or ends.has(front):
						printerr("Incorrect signal corner on ", tile.text)
						quit(1)
						return
					ends[front] = true
					if index == 45 and front:
						if not lens.name.begins_with("Continuous headlamp Y light guide") or light.mesh != lens.mesh:
							printerr("Supercar must flash its original guide")
							quit(1)
							return
						continue
					var pattern := "Rear lamp housing*" if index == 45 else ("Front bumper" if front else "Ladder chassis")
					var seated := false
					for panel: MeshInstance3D in game.vehicle_model.find_children(pattern, "MeshInstance3D", true, false):
						var point := panel.to_local(center)
						var span := panel.global_basis.inverse() * lens.global_basis.z * lens.get_aabb().size.z * .5
						var faces := panel.mesh.get_faces()
						for i in range(0, faces.size(), 3):
							if Geometry3D.segment_intersects_triangle(point-span, point+span, faces[i], faces[i+1], faces[i+2]) != null:
								seated = true
								break
					if not seated:
						printerr("Indicator misses ", pattern, " at ", local)
						quit(1)
						return
		if signals.left.size() < 2 or signals.right.size() < 2 or signals.direction != 1:
			printerr("Missing paired turn indicators or right turn intent on ", tile.text)
			quit(1)
			return
		if not signals.right.all(func(lamp: MeshInstance3D): return lamp.visible) or signals.left.any(func(lamp: MeshInstance3D): return lamp.visible):
			printerr("Turning right did not light only the right side of ", tile.text)
			quit(1)
			return
		if not local_keys.is_empty():
			check_local_lamps(game, false, false, 1)
		if not check_left_indicator_cycle(game):
			printerr("Left indicator failed to flash or cancel on ", tile.text)
			quit(1)
			return
		if index in [game.CLASSIC_FASTBACK, game.SPORT_SEDAN] or index in [0, game.ELECTRIC_SEDAN, game.MINI_CABRIO, game.MONSTER_TRUCK, game.SHOPPER, game.A_TRACTOR, game.ICE_CREAM, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE, game.XC60_POLICE, game.LADDER_TRUCK, game.SNOWMOBILE]:
			var prefixes := ["Front amber indicator", "Rear indicator lens"]
			if index == game.LADDER_TRUCK:
				prefixes[0] = "Headlamp indicator lens"
			if index == game.SNOWMOBILE:
				prefixes = ["Snowmobile front indicator lens", "Snowmobile rear indicator lens"]
			if index in [game.A_TRACTOR, game.VOVLO_434, game.FAMILY_ESTATE]:
				prefixes.append("Side indicator lens")
			if index == game.XC60_POLICE:
				prefixes.append("Mirror indicator optic")
			for lamps in [signals.left, signals.right]:
				var names: Array = lamps.map(func(lamp: MeshInstance3D): return String(lamp.get_parent().name))
				for prefix in prefixes:
					if not names.any(func(lens_name: String): return lens_name.begins_with(prefix)):
						printerr("An indicator is missing its modeled lens on ", tile.text)
						quit(1)
						return
		if index == game.A_TRACTOR:
			var parking_lenses: Array[Node] = game.vehicle_model.find_children("Front parking light lens*", "MeshInstance3D", true, false)
			if parking_lenses.size() != 2 or parking_lenses.any(func(lens: MeshInstance3D):
					return lens.has_node("Amber flash")):
				printerr("A-tractor front indicators must leave both clear upper lenses separate")
				quit(1)
				return
		if index == 0:
			for wheel: Node3D in game.player_wheels:
				if not wheel.find_child("Brake disc*", false, false) or wheel.get_parent().find_children("Ambulance brake caliper*", "MeshInstance3D", false, false).size() != 2:
					printerr("Ambulance brake discs must roll while their calipers stay on the knuckles")
					quit(1)
					return
		if index == game.FAMILY_ESTATE:
			if game.player_wheels.size() != 4 or game.front_knuckles.size() != 2 or game.rear_tire_contacts.size() != 2:
				printerr("Passaro must have four rolling wheels, two steering knuckles and two rear contacts")
				quit(1)
				return
			for knuckle: Node3D in game.front_knuckles:
				if is_zero_approx(knuckle.rotation.y):
					printerr("Both Passaro front wheels must respond to steering")
					quit(1)
					return
			for wheel: Node3D in game.player_wheels:
				var cap := wheel.find_child("Wheel hub centre cap*", false, false) as MeshInstance3D
				var badge := wheel.find_child("Wheel hub monogram*", false, false) as MeshInstance3D
				if not cap or badge != null or is_zero_approx(wheel.rotation.x):
					printerr("Each plain hub cap must turn with its estate wheel")
					quit(1)
					return
				if wheel.find_children("Tire valve*", "MeshInstance3D", false, false).size() != 3 or not wheel.find_child("Brake disc*", false, false) or not wheel.get_parent().find_child("Estate brake caliper*", false, false):
					printerr("Passaro valves and discs must roll with the wheel while calipers stay on the knuckles")
					quit(1)
					return
		if index == game.ELECTRIC_SEDAN:
			if game.player_wheels.size() != 4 or game.front_knuckles.size() != 2:
				printerr("Teslo must have four rolling wheels and two steering knuckles")
				quit(1)
				return
			for wheel: Node3D in game.player_wheels:
				var fasteners := wheel.find_children("Wheel bolt*", "MeshInstance3D", false, false)
				if fasteners.size() != 1 or fasteners[0].mesh.get_surface_count() != 1:
					printerr("Each electric sedan wheel must carry one rotating bolt group")
					quit(1)
					return
				if is_zero_approx(wheel.rotation.x) or wheel.find_children("Alloy wheel swept spoke*", "MeshInstance3D", false, false).size() != 5 or wheel.find_children("Tire valve*", "MeshInstance3D", false, false).size() != 1:
					printerr("Teslo spokes and valves must roll with each wheel")
					quit(1)
					return
				if not wheel.get_parent().find_child("Red brake caliper*", false, false):
					printerr("Teslo brake calipers must stay on the steering knuckles")
					quit(1)
					return
		if index == game.MULTUM:
			var optics := game.projector_finish as StandardMaterial3D
			if not optics or not optics.albedo_texture or not optics.emission_texture \
					or optics.emission_operator != BaseMaterial3D.EMISSION_OP_MULTIPLY \
					or game.vehicle_model.find_child("Lower headlamp optical flute*", true, false):
				printerr("Compact MPV must shade its lower lamp flutes on the curved lens")
				quit(1)
				return
			for lens: MeshInstance3D in game.vehicle_model.find_children("Lower headlight lens*", "MeshInstance3D", true, false):
				if lens.get_active_material(0) != optics or preload("res://scripts/native_mesh_lods.gd").decode(lens.mesh, 0).size() != 5:
					printerr("Compact MPV lower lamp lost its light or distance levels")
					quit(1)
					return
			if game.player_wheels.size() != 4 or game.front_knuckles.size() != 2:
				printerr("Multum must have four wheel pivots and two steering knuckles")
				quit(1)
				return
			for wheel: Node3D in game.player_wheels:
				if is_zero_approx(wheel.rotation.x) or wheel.find_children("Alloy wheel rim lip*", "MeshInstance3D", true, false).size() != 1 or wheel.find_children("Alloy wheel swept spoke*", "MeshInstance3D", true, false).size() != 7:
					printerr("Each Multum wheel must roll with its rim lip and seven spokes")
					quit(1)
					return
		if index == game.VOVLO_434:
			var trim := game.vehicle_model.find_child("Fixed hatchback trim", true, false) as MeshInstance3D
			if not trim or not trim.is_visible_in_tree() or trim.mesh.get_surface_count() != 4:
				printerr("Classic saloon trim must render all four finishes")
				quit(1)
				return
			var counts := {}
			for pattern in ["Cowl air slot*", "Quarter pillar vent lip*", "Quarter pillar vent opening*",
					"Grille horizontal blade*", "Grille vertical support*", "Side rubbing strip*", "Bright side molding*"]:
				for part: MeshInstance3D in trim.get_parent().find_children(pattern, "MeshInstance3D", false, false):
					if part.layers != 0:
						printerr("Duplicate saloon trim ", part.name)
						quit(1)
						return
					var finish := part.get_active_material(0)
					counts[finish] = counts.get(finish, 0) + part.mesh.get_faces().size()
			for surface in trim.mesh.get_surface_count():
				var finish := trim.get_active_material(surface)
				if counts.get(finish, 0) != trim.mesh.surface_get_array_index_len(surface):
					printerr("Classic saloon lost trim triangles or changed finish")
					quit(1)
					return
			var glass := game.projector_finish as StandardMaterial3D
			if not glass or not glass.albedo_texture or not glass.emission_texture \
					or glass.emission_operator != BaseMaterial3D.EMISSION_OP_MULTIPLY:
				printerr("Classic saloon glass must modulate both daylight and headlamp emission")
				quit(1)
				return
			if game.vehicle_model.find_child("Vertical headlamp flute*", true, false):
				printerr("Classic saloon headlamp ribs must share the emitting lens")
				quit(1)
				return
			for lens: MeshInstance3D in game.vehicle_model.find_children("Headlight lens*", "MeshInstance3D", true, false):
				var ridges := {}
				var lens_bounds := lens.get_aabb()
				var vertices: PackedVector3Array = lens.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				for point: Vector3 in vertices:
					if point.z > lens_bounds.end.z - .0001:
						ridges[roundi(point.x * 10000)] = true
				var levels := preload("res://scripts/native_mesh_lods.gd").decode(lens.mesh, 0)
				if levels.size() != 4 or lens.mesh.surface_get_array_index_len(0) > 302 * 3:
					printerr("Classic saloon glass lost its distance levels or exceeded the lens triangle budget")
					quit(1)
					return
				for indices: PackedInt32Array in levels.values():
					for vertex in indices:
						if vertices[vertex].z > lens_bounds.end.z - .0001:
							printerr("Distant saloon lens still references a raised flute")
							quit(1)
							return
				if ridges.size() != 19 or lens.mesh.get_surface_count() != 1 or lens.get_active_material(0) != game.projector_finish:
					printerr("Expected nineteen raised flutes per illuminated saloon lens")
					quit(1)
					return
			if game.cabin_wheel == null or game.cabin_wheel.basis.is_equal_approx(game.cabin_wheel_rest_basis):
				printerr("The Vovlo 434 cabin wheel must turn while steering")
				quit(1)
				return
			var shell := game.vehicle_model.find_child("Pressed steel body", true, false) as MeshInstance3D
			var cabin := game.vehicle_model.find_child("Painted hatchback cabin", true, false) as MeshInstance3D
			var paint := shell.get_active_material(0) as BaseMaterial3D if shell != null else null
			if paint == null or cabin == null or cabin.get_active_material(0) != paint \
					or paint.albedo_color.r <= paint.albedo_color.g or paint.albedo_color.g <= paint.albedo_color.b:
				printerr("Vovlo 434 must share its orange paint across the body and cabin")
				quit(1)
				return
			if game.player_wheels.size() != 4 or game.front_knuckles.size() != 2:
				printerr("Vovlo 434 must have four rolling wheels and two steering knuckles")
				quit(1)
				return
			for wheel: Node3D in game.player_wheels:
				if is_zero_approx(wheel.rotation.x):
					printerr("A Vovlo 434 wheel did not roll")
					quit(1)
					return
				for pattern in ["Pressed steel wheel rim*", "Wheel hub cap*", "Tire valve stem*", "Tire valve cap*"]:
					if wheel.find_children(pattern, "MeshInstance3D", true, false).size() != 1:
						printerr("A Vovlo 434 wheel did not carry its ", pattern)
						quit(1)
						return
		if index == game.DAM_PICKUP:
			if game.player_wheels.size() != 4 or game.front_knuckles.size() != 2 or game.rear_tire_contacts.size() != 2:
				printerr("DAM pickup axle layout is incomplete")
				quit(1)
				return
			for wheel in game.player_wheels:
				if is_zero_approx(wheel.rotation.x):
					printerr("DAM pickup wheel did not roll")
					quit(1)
					return
				for pattern in ["Staggered tire tread*", "Wheel spoke*", "Wheel lug fastener*"]:
					var count: int = wheel.find_children(pattern, "MeshInstance3D", true, false).size()
					var required: int = {"Staggered tire tread*": 1, "Wheel spoke*": 8, "Wheel lug fastener*": 6}[pattern]
					if count != required:
						printerr("DAM pickup wheel did not carry its ", pattern)
						quit(1)
						return
		if index == game.QUATTRO:
			for coupe: Node3D in [game.vehicle_model, game.parked_cars[index]]:
				if not check_rally_intakes(coupe):
					printerr("Rally coupe bumper intakes require grouped, untextured trim")
					quit(1)
					return
				if not check_rally_wells(coupe):
					printerr("Rally coupe wheel wells must cover the gaps above all four tires")
					quit(1)
					return
				if not check_rally_spoiler(coupe):
					printerr("Rally coupe spoiler must sit on both supports above the hatch")
					quit(1)
					return
			for wheel: Node3D in game.player_wheels:
				for pattern in ["Tyre valve stem*", "Tyre valve cap*"]:
					if wheel.find_children(pattern, "MeshInstance3D", true, false).size() != 1:
						printerr("Sport Kvattro wheel did not carry its ", pattern)
						quit(1)
						return
			if tile.text != "Rally coupe" or not game.vehicle_model.find_children("Kvattro badge*", "MeshInstance3D", true, false).is_empty():
				printerr("The rally coupe needs a generic gallery label and a clean tailgate")
				quit(1)
				return
			var rings: Array = game.vehicle_model.find_children("Polished grille ring*","MeshInstance3D",true,false)
			if not rings.is_empty() or game.vehicle_model.find_children("Horizontal grille slat*", "MeshInstance3D", true, false).size() != 8 or game.cabin_wheel == null or not game.road_driver.visible:
				printerr("The plain rally grille or driver layout is incomplete")
				quit(1)
				return
			var rails: Array = game.vehicle_model.find_children("Grille upright*", "MeshInstance3D", true, false)
			var windshield := game.vehicle_model.find_child("Raked windshield glass", true, false) as MeshInstance3D
			if rails.size() != 1 or rails[0].get_aabb().size.x < 1.11 or windshield == null or not windshield.material_override is ShaderMaterial:
				printerr("Rally grille supports or angle-dependent glazing missing")
				quit(1)
				return
			if game.ambulance.to_local(game.cabin_wheel.global_position).x >= 0.0 or game.road_driver.position.x >= 0.0:
				printerr("Quattro driver or wheel moved off the left seat")
				quit(1)
				return
			for lamps in [signals.left, signals.right]:
				if not lamps.any(func(lamp: MeshInstance3D): return String(lamp.get_parent().name).begins_with("Rear indicator lens")):
					printerr("Quattro rear turn signal is detached from the taillight")
					quit(1)
					return
			var wheel_axis: Vector3 = game.cabin_wheel_axis
			var expected_axis := Vector3(0.0, sin(deg_to_rad(17.0)), cos(deg_to_rad(17.0)))
			var rest_basis: Basis = game.cabin_wheel_rest_basis
			var turned_basis: Basis = rest_basis.inverse() * game.cabin_wheel.basis
			if not wheel_axis.is_equal_approx(expected_axis) or turned_basis.is_equal_approx(Basis.IDENTITY) or not (turned_basis * wheel_axis).is_equal_approx(wheel_axis):
				printerr("Quattro steering wheel must lean toward the dash and turn around its tilted axis")
				quit(1)
				return
		if index in [2, game.TAXI, game.PUCH_DAKOTA, game.QUATTRO, game.GULLWING, game.FAMILY_ESTATE, game.CLASSIC_FASTBACK, game.CLASSIC_ESTATE, game.SPORT_SEDAN, game.CHEVRAY_G20]:
			var displacement: Vector3 = game.ambulance.global_position - before_last_frame
			var actual_kmh := Vector2(displacement.x, displacement.z).length() * 216.0
			var actual_angle: float
			var expected_angle: float
			match index:
				2:
					actual_angle = game.driven_fire_locker.speed_needle.rotation.z
					expected_angle = deg_to_rad(-135.0 + 270.0 * clampf(actual_kmh / 120.0, 0.0, 1.0))
				game.TAXI:
					actual_angle = game.taxi_speed_needle.rotation.z
					expected_angle = deg_to_rad(270.0) * clampf(actual_kmh / 240.0, 0.0, 1.0)
				game.PUCH_DAKOTA:
					actual_angle = game.moped_speed_needle.rotation.y
					expected_angle = deg_to_rad(-252.0) * clampf(actual_kmh / 40.0, 0.0, 1.0)
				game.QUATTRO:
					actual_angle = game.quattro_speed_needle.rotation.z
					expected_angle = deg_to_rad(-252.0) * clampf(actual_kmh / 240.0, 0.0, 1.0)
				game.GULLWING, game.FAMILY_ESTATE, game.CLASSIC_FASTBACK, game.CLASSIC_ESTATE, game.SPORT_SEDAN, game.CHEVRAY_G20:
					actual_angle = game.analog_speed_needle.rotation.z
					var full_scale: float = {game.FAMILY_ESTATE: 260.0, game.CLASSIC_FASTBACK: 200.0, game.CLASSIC_ESTATE: 200.0, game.SPORT_SEDAN: 280.0, game.CHEVRAY_G20: 160.0}.get(index, 250.0)
					expected_angle = deg_to_rad({game.CLASSIC_ESTATE: -240.0, game.SPORT_SEDAN: -256.0, game.CHEVRAY_G20: 270.0}.get(index, 240.0)) * clampf(actual_kmh / full_scale, 0.0, 1.0)
			if not is_equal_approx(actual_angle, expected_angle):
				printerr("The speedometer did not follow actual motion on ", tile.text)
				quit(1)
				return
		if index in [2, game.ICE_CREAM, game.ELECTRIC_SEDAN, game.SHOPPER, game.REFUSE, game.QUATTRO, game.A_TRACTOR, game.MINI_CABRIO, game.MONSTER_TRUCK, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE, game.LADDER_TRUCK, game.CONTINENTALE, game.MATREX, game.HUNTSMAN, game.CHEVRAY_G20, game.SYBERTRAK]:
			var lens_pattern: String = {2: "Swept transparent headlamp cover*", game.MINI_CABRIO: "Projector lens*", game.MULTUM: "Lower headlight lens*", game.LADDER_TRUCK: "Headlamp projector lens*", game.CONTINENTALE: "Headlamp lens*", game.MATREX: "Swept headlamp lens*", game.HUNTSMAN: "Convex lamp lens*", game.CHEVRAY_G20: "Headlamp lens*", game.SYBERTRAK: "Headlamp lens*"}.get(index, "Headlight lens*")
			var lenses: Array = game.vehicle_model.find_children(lens_pattern, "MeshInstance3D", true, false)
			var expected_lenses: int = {game.SHOPPER: 1, game.CONTINENTALE: 4}.get(index, 2)
			if lenses.size() != expected_lenses or lenses.size() != game.headlights.size():
				printerr("Headlight count differs from vehicle body")
				quit(1)
				return
			for i in lenses.size():
				var center: Vector3 = lenses[i].to_global(lenses[i].get_aabb().get_center())
				if center.distance_to(game.headlights[i].global_position) > .05:
					printerr("Headlight beam offset from lens")
					quit(1)
					return
		if index in [game.ICE_CREAM, game.ELECTRIC_SEDAN, game.SHOPPER, game.MINI_CABRIO, game.MONSTER_TRUCK, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE, game.LADDER_TRUCK, game.CONTINENTALE, game.MATREX, game.HUNTSMAN, game.CHEVRAY_G20, game.SYBERTRAK]:
			for night in [true,false]:
				game.time_mode = 1 if night else 0
				game._update_daylight(0)
				if not game.headlights.all(func(beam: SpotLight3D): return beam.visible == night and (beam.light_energy > 0) == night) or (game.projector_finish.emission_energy_multiplier > 0) != night:
					printerr("Beams and lenses did not follow the day/night setting on ", tile.text)
					quit(1)
					return
		if index == game.A_TRACTOR:
			var bulbs: Array[Node] = game.vehicle_model.find_children("Headlamp halogen capsule*", "MeshInstance3D", true, false)
			var covers: Array[Node] = game.vehicle_model.find_children("Headlight lens*", "MeshInstance3D", true, false)
			if bulbs.size() != 2 or covers.size() != 2 or game.headlights.size() != 2:
				printerr("A-tractor must have two complete headlamp assemblies")
				quit(1)
				return
			for night in [true, false]:
				game.time_mode = int(night)
				game._update_daylight(0)
				var beams_match: bool = game.headlights.all(func(lamp: SpotLight3D): return lamp.visible == night)
				var bulbs_match := bulbs.all(func(bulb: MeshInstance3D):
					var light := bulb.get_active_material(0) as StandardMaterial3D
					return light == game.projector_finish and (light.emission_energy_multiplier > 0) == night)
				var covers_match := covers.all(func(cover: MeshInstance3D):
					var glass := cover.get_active_material(0) as StandardMaterial3D
					return glass.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and not glass.emission_enabled)
				if not beams_match or not bulbs_match or not covers_match:
					printerr("A-tractor bulbs and beams must switch together behind clear glass")
					quit(1)
					return
		if index == game.LADDER_TRUCK:
			var strips: Array[Node] = game.vehicle_model.find_children("Headlamp running strip*", "MeshInstance3D", true, false)
			if strips.size() != 2 or not strips.all(func(strip: MeshInstance3D): return strip.get_active_material(0).emission_energy_multiplier > 0):
				printerr("The ladder truck needs two illuminated daytime running strips")
				quit(1)
				return
		if index == game.FAMILY_ESTATE:
			var inner: Array[Node] = game.vehicle_model.find_children("Inner projector lens*", "MeshInstance3D", true, false)
			if inner.size() != 2 or not inner.all(func(part: MeshInstance3D): return part.get_active_material(0) == game.projector_finish):
				printerr("Both inner Passaro projectors must follow the headlight setting")
				quit(1)
				return
		if index in [game.ELECTRIC_SEDAN, game.MINI_CABRIO, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE, game.CLASSIC_FASTBACK]:
			var cars: Array[Node3D] = [game.vehicle_model]
			if index in [game.FAMILY_ESTATE, game.CLASSIC_FASTBACK]:
				cars.append(game.parked_cars[index])
			var lamp_count := 1 if index == game.CLASSIC_FASTBACK else 2
			for car in cars:
				var plate := car.find_child("Rear registration plate", true, false) as MeshInstance3D
				var diffusers := car.find_children("Rear plate lamp diffuser*", "MeshInstance3D", true, false)
				for night in [true,false]:
					game.time_mode = 1 if night else 0
					game._update_daylight(0)
					if not plate or not plate.material_override or (plate.material_override.emission_energy_multiplier > 0) != night or plate.material_override.albedo_color != plate.mesh.surface_get_material(0).albedo_color:
						printerr("Registration plate must retain its colour and follow the day/night setting on ", tile.text)
						quit(1)
						return
					if index in [game.FAMILY_ESTATE, game.CLASSIC_FASTBACK]:
						var spotlights := car.find_children("Rear plate spotlight*", "SpotLight3D", true, false)
						if spotlights.size() != lamp_count or not spotlights.all(func(light: SpotLight3D): return (light.light_energy > 0.0) == night):
							printerr("Plate spotlights must follow the day/night setting on ", tile.text)
							quit(1)
							return
					if diffusers.size() != lamp_count or not diffusers.all(func(lens: MeshInstance3D): return lens.material_override and (lens.material_override.emission_energy_multiplier > 0) == night):
						printerr("Registration lamps must follow the day/night setting on ", tile.text)
						quit(1)
						return
				if index in [game.MINI_CABRIO, game.FAMILY_ESTATE, game.CLASSIC_FASTBACK] and diffusers.any(func(lens: MeshInstance3D): return lens.get_surface_override_material(0) == game.reverse_lens):
					printerr("A plate lamp was also registered as a reversing lamp on ", tile.text)
					quit(1)
					return
		if index == game.SHOPPER:
			for trike: Node3D in [game.vehicle_model, game.parked_cars[index]]:
				if not check_shopper_body(trike):
					printerr("Check shopping trike arch clearance and moving windscreen seal")
					quit(1)
					return
			if tile.text != "Shopping trike" or not game.vehicle_model.find_children("Norrsjö Shoppa rear badge*", "MeshInstance3D", true, false).is_empty():
				printerr("The shopping trike needs a generic gallery label and a clean rear panel")
				quit(1)
				return
			var mat := game.vehicle_model.find_child("Rubber foot mat*",true,false) as MeshInstance3D
			if mat == null:
				printerr("Shopping trike has no foot mat")
				quit(1)
				return
			var vehicle_frame: Transform3D = game.ambulance.global_transform.affine_inverse()
			var floor_bounds: AABB = (vehicle_frame*mat.global_transform)*mat.get_aabb()
			var mat_outline := Rect2(floor_bounds.position.x,floor_bounds.position.z,floor_bounds.size.x,floor_bounds.size.z)
			for alma in [false,true]:
				game.play_as_alma = alma
				game._refresh_ui()
				var pose = game.road_driver.get_node("AlmaShopperLegs" if alma else "AxelShopperLegs")
				for boot_name in ["Left boot", "Right boot"]:
					var boot: MeshInstance3D = pose.get_node(boot_name)
					var bounds: AABB = (vehicle_frame*boot.global_transform)*boot.get_aabb()
					var sole := Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)
					if not pose.visible or absf(bounds.position.y-floor_bounds.end.y) > .025 or not mat_outline.encloses(sole):
						printerr("Shopping trike boot outside footwell: ",bounds)
						quit(1)
						return
			if game.player_wheels.size() != 3 or game.front_knuckles.size() != 2 or game.rear_tire_contacts.size() != 1:
				printerr("Shopping trike axle layout changed")
				quit(1)
				return
			for joint in game.front_knuckles:
				var inside: bool = game.ambulance.to_local(joint.global_position).x > 0
				if (absf(joint.rotation.y) > game.steering * deg_to_rad(33.0)) != inside:
					printerr("Shopping trike inner and outer steering angles disagree")
					quit(1)
					return
			for wheel in game.player_wheels:
				if is_zero_approx(wheel.rotation.x):
					printerr("Stationary shopping trike wheel while driving")
					quit(1)
					return
		Input.action_press("ui_down")
		for frame in 90:
			if index == game.BULLDOZER:
				game._process(1.0 / 60.0)
			else:
				game._drive(1.0/60.0)
		Input.action_release("ui_down")
		if index == game.BULLDOZER and (game.speedometer_kmh != 0 or not is_equal_approx(game.speedometer_needle.rotation_degrees, 150.0)):
			printerr("Bulldozer speedometer did not return to zero")
			quit(1)
			return
		if not is_zero_approx(game.speed):
			printerr("Holding the brake did not stop ", tile.text, " speed=", game.speed)
			quit(1)
			return
		if not local_keys.is_empty():
			check_local_lamps(game, true, false, 0)
		if index == game.TAXI and not is_zero_approx(game.taxi_speed_needle.rotation.z):
			printerr("Taxi dashboard speedometer did not return to zero")
			quit(1)
			return
		if index in [game.FAMILY_ESTATE, game.CLASSIC_ESTATE, game.SPORT_SEDAN, game.CHEVRAY_G20] and not is_zero_approx(game.analog_speed_needle.rotation.z):
			printerr("Dashboard speed needle did not return to zero on ", tile.text)
			quit(1)
			return
		if index == game.SPORT_SEDAN:
			var grille_parts: Array[Node] = game.vehicle_model.find_children("Twin grille*", "MeshInstance3D", true, false)
			if grille_parts.size() != 3 or game.vehicle_model.find_child("Grille slat*", true, false):
				printerr("Sports sedan grille should have three fixed material groups")
				quit(1)
				return
			for part: MeshInstance3D in grille_parts:
				var minimum_width := .71 if part.name == "Twin grille surround" else .26
				if part.mesh.get_surface_count() != 1 or part.get_aabb().size.x < minimum_width:
					printerr("Missing or split sports sedan grille geometry on ", part.name)
					quit(1)
					return
			var idle_angle: float = game.e33_tachometer_needle.rotation_degrees.z
			game._update_road_speed_needles(54.0 / 3.6)
			var before_shift: float = game.e33_tachometer_needle.rotation_degrees.z
			game._update_road_speed_needles(56.0 / 3.6)
			var after_shift: float = game.e33_tachometer_needle.rotation_degrees.z
			game._update_road_speed_needles(0.0)
			if not is_equal_approx(idle_angle, -25.6) or before_shift >= after_shift \
					or after_shift >= idle_angle or not is_equal_approx(game.e33_tachometer_needle.rotation_degrees.z, idle_angle):
				printerr("E33 tachometer did not rise from idle, drop on upshift and return to idle")
				quit(1)
				return
		if index == game.CLASSIC_ESTATE:
			var grille := game.vehicle_model.find_child("Grille", true, false) as MeshInstance3D
			if not grille or grille.mesh.get_surface_count() != 2 or grille.get_aabb().size.z < .085 \
					or game.vehicle_model.find_child("Grille slat*", true, false) \
					or game.vehicle_model.find_child("Volva grille badge", true, false):
				printerr("Classic estate needs one recessed grille with separate trim and backing")
				quit(1)
				return
			check_estate_mirrors(game.vehicle_model)
			check_estate_mirrors(game.parked_cars[index])
			var grille_mesh := grille.mesh as ArrayMesh
			assert(grille_mesh.get_faces().size() == 510 * 3)
			var surfaces := grille_mesh._get_surfaces()
			for i in 2:
				var lods: Array = surfaces[i].lods
				assert(lods.size() == 2 and is_equal_approx(lods[0], .013))
				var packed: PackedByteArray = lods[1]
				assert(packed.size() == [24, 108][i] * 3 * 2)
			var previous_time_mode: int = game.time_mode
			var previous_day_phase: float = game.day_phase
			game.time_mode = 2
			game.day_phase = 6.5 / 24.0
			game._update_daylight(0.0)
			if not is_equal_approx(game.estate_clock_hour.rotation.z, -18.5 * TAU / 12.0) \
					or not is_equal_approx(game.estate_clock_minute.rotation.z, -PI):
				printerr("Volva 241 dashboard clock did not show 18:30")
				quit(1)
				return
			game.time_mode = previous_time_mode
			game.day_phase = previous_day_phase
			game._update_daylight(0.0)
		if index in [game.DAM_PICKUP, game.ELECTRIC_SEDAN, game.MULTUM, game.FAMILY_ESTATE, game.GULLWING]:
			var brake: StandardMaterial3D = game.player_brake_lens
			var reverse: StandardMaterial3D = game.reverse_lens
			if brake == null or reverse == null or not brake.has_meta("centre_lamp") or not brake.get_meta("centre_lamp").emission_enabled or brake.emission_energy_multiplier < 2.39 or reverse.emission_energy_multiplier > 0:
				printerr("Braking did not light the red lenses only on ", tile.text)
				quit(1)
				return
		if index == game.QUATTRO:
			if game.player_brake_lens == null or game.reverse_lens == null or game.player_brake_lens.emission_energy_multiplier < 2.39 or game.reverse_lens.emission_energy_multiplier > 0:
				printerr("Quattro brake lights did not work independently of the reverse lights")
				quit(1)
				return
		if index == game.SHOPPER:
			var lens := game.vehicle_model.find_child("Tail lamp fluted lens", true, false) as MeshInstance3D
			if not lens or not game.player_brake_lens or lens.get_active_material(0) != game.player_brake_lens or game.player_brake_lens.emission_energy_multiplier < 2.39:
				printerr("The Shoppa's molded rear lens must light when braking")
				quit(1)
				return
		if index == game.MOWER:
			var gauge_wheels: Array = game.player_wheels.filter(func(wheel: Node3D): return wheel.has_meta("equipment_wheel"))
			if gauge_wheels.size() != 2:
				printerr("The mower requires four road wheels and two deck gauge wheels")
				quit(1)
				return
			var tail_lenses: Array = game.vehicle_model.find_children("Mower rear lamp lens*", "MeshInstance3D", true, false)
			if tail_lenses.size() != 2 or not game.player_brake_lens or game.player_brake_lens.emission_energy_multiplier < 2.39 or not tail_lenses.all(func(lens: MeshInstance3D): return lens.get_active_material(0) == game.player_brake_lens):
				printerr("Both mower rear lenses must light when braking")
				quit(1)
				return
		if index == 3:
			var guides: Array[Node] = game.vehicle_model.find_children("*ruby light guide*", "MeshInstance3D", true, false)
			var brake: StandardMaterial3D = game.player_brake_lens
			if guides.size() != 4 or not brake or brake.emission_energy_multiplier < 2.39:
				printerr("The SUV requires four illuminated rear light guides when braking")
				quit(1)
				return
			for guide: MeshInstance3D in guides:
				var low := INF
				var high := -INF
				for point: Vector3 in guide.transform * guide.mesh.get_faces():
					if absf(point.x) < .31:
						low = minf(low, point.y)
						high = maxf(high, point.y)
				if high - low < .010 or guide.get_active_material(0) != brake:
					printerr("The SUV brake guide must stay at least 10 mm tall at its inner tip")
					quit(1)
					return
		if index == game.CLASSIC_CRUISER:
			var bullet_lenses: Array[Node] = game.vehicle_model.find_children("Ruby tail lens*", "MeshInstance3D", true, false)
			var brake: StandardMaterial3D = game.player_brake_lens
			if bullet_lenses.size() != 4 or not brake or brake.emission_energy_multiplier < 2.39 \
					or not bullet_lenses.all(func(lens: MeshInstance3D): return lens.get_active_material(0) == brake):
				printerr("All four cruiser bullet lamps must light when braking")
				quit(1)
				return
		if index in [game.VOVLO_434, game.FAMILY_ESTATE, game.LADDER_TRUCK, game.TAXI]:
			var brake: StandardMaterial3D = game.player_brake_lens
			var prefix := "Rear" if index == game.LADDER_TRUCK else "Tail lamp"
			var positions: Array[Node] = game.vehicle_model.find_children(prefix + " position lens*", "MeshInstance3D", true, false)
			var stops: Array[Node] = game.vehicle_model.find_children(prefix + " brake lens*", "MeshInstance3D", true, false)
			var expected_lenses: int = 4 if index == game.FAMILY_ESTATE else 2
			var expected_stops := expected_lenses
			if index == game.TAXI:
				positions = game.vehicle_model.find_children("Taxi lower red tail lens*", "MeshInstance3D", true, false)
				positions.append_array(game.vehicle_model.find_children("Taxi upper pillar red lens*", "MeshInstance3D", true, false))
				stops = game.vehicle_model.find_children("Taxi upper red carrier*", "MeshInstance3D", true, false)
				expected_lenses = 4
			if index == game.LADDER_TRUCK:
				positions = positions.filter(func(lens: Node): return not "optic" in lens.name)
				stops = stops.filter(func(lens: Node): return not "optic" in lens.name)
			if not brake or not brake.has_meta("position_lamp") or positions.size() != expected_lenses or stops.size() != expected_stops:
				printerr("Missing separate position and brake lenses on ", tile.text)
				quit(1)
				return
			var running: StandardMaterial3D = brake.get_meta("position_lamp")
			if brake.emission_energy_multiplier < 2.39 or running.emission_energy_multiplier >= 1.0 or not positions.all(func(lens: MeshInstance3D): return lens.get_active_material(0) == running) or not stops.all(func(lens: MeshInstance3D): return lens.get_active_material(0) == brake):
				printerr("Only the brake lenses should brighten while braking on ", tile.text)
				quit(1)
				return
		if index in [game.FAMILY_ESTATE, game.TAXI]:
			var strip := game.vehicle_model.find_child("Centre brake lamp", true, false) as MeshInstance3D
			var glow: StandardMaterial3D = game.player_brake_lens.get_meta("centre_lamp")
			if not strip or strip.get_active_material(0) != glow or glow.emission_energy_multiplier < 2.39:
				printerr("The spoiler strip must use the active centre brake material")
				quit(1)
				return
		var has_paired_reverse_lenses: bool = index in [game.ELECTRIC_SEDAN, game.MINI_CABRIO, game.MONSTER_TRUCK, game.REFUSE, game.MOWER, game.A_TRACTOR, game.FOOD_TRUCK, game.ICE_CREAM, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE, game.GULLWING, game.LADDER_TRUCK, game.TAXI] or index == game.CLASSIC_FASTBACK
		if has_paired_reverse_lenses:
			var pattern: String = {game.LADDER_TRUCK: "Rear reversing lens*", game.TAXI: "Taxi lower reversing lens*"}.get(index, "Reversing lens*")
			var lenses: Array = game.vehicle_model.find_children(pattern, "MeshInstance3D", true, false).filter(func(lens: Node): return not "flute" in lens.name)
			if lenses.size() != 2 or not game.reverse_lens or game.reverse_lens.emission_energy_multiplier > 0.0 or not lenses.all(func(lens: MeshInstance3D): return lens.get_active_material(0) == game.reverse_lens):
				printerr("Expected two inactive reverse lenses when braking ", tile.text)
				quit(1)
				return
		game._drive(1.0/60.0)
		var stopped: Transform3D = game.ambulance.transform
		var reverse_roll := wheel_bases(game.player_wheels)
		var reverse_belt: Vector2 = track_group.offsets if track_group else Vector2.ZERO
		Input.action_press("ui_down")
		var before_reverse_frame: Vector3 = game.ambulance.global_position
		for frame in 60:
			before_reverse_frame = game.ambulance.global_position
			if frame == 59:
				reverse_roll = wheel_bases(game.player_wheels)
				rig_before = wheel_bases(rig_wheels)
				reverse_belt = track_group.offsets if track_group else Vector2.ZERO
			if index in [1, game.VOVLO_434, game.ELECTRIC_SEDAN, game.CONTINENTALE, game.TIPPER, game.MIXER_TRUCK, game.LADDER_TRUCK] and frame == 59:
				game._process(1.0/60.0)
			else:
				game._drive(1.0/60.0)
		Input.action_release("ui_down")
		for i in rig_wheels.size():
			assert(not rig_before[i].is_equal_approx(rig_wheels[i].basis), "Dumper wheel did not roll reverse")
		var reverse_step: Vector3 = game.ambulance.global_position - before_reverse_frame
		if index in [1, game.ELECTRIC_SEDAN, game.CONTINENTALE, game.TIPPER, game.MIXER_TRUCK, game.LADDER_TRUCK] and not check_driver_display(game, reverse_step, "Reversing"):
			quit(1)
			return
		if index == game.VOVLO_434 and not check_vovlo_speed_needle(game, Vector2(reverse_step.x, reverse_step.z).length() * 60.0):
			quit(1)
			return
		var reverse_distance: float = reverse_step.dot(-game.ambulance.global_basis.z)
		if not check_roll(game.player_wheels,reverse_roll,reverse_distance,-game.ambulance.global_basis.z,tile.text) \
				or not check_belt_roll(track_group,reverse_belt,-1.0,tile.text):
			quit(1)
			return
		if not local_keys.is_empty():
			check_local_lamps(game, false, true, 0)
		var reverse_travel: float = (game.ambulance.position - stopped.origin).dot(stopped.basis.z)
		if reverse_travel < .3 or game.speed >= 0:
			printerr("Reverse failed for ", tile.text, " distance=", reverse_travel)
			quit(1)
			return
		if index == game.TAXI:
			var reverse_kmh := Vector2(reverse_step.x, reverse_step.z).length() * 216.0
			var expected_reverse_angle := deg_to_rad(270.0) * clampf(reverse_kmh / 240.0, 0.0, 1.0)
			if not is_equal_approx(game.taxi_speed_needle.rotation.z, expected_reverse_angle):
				printerr("Taxi dashboard speedometer did not follow reversing speed")
				quit(1)
				return
		if index in [game.FAMILY_ESTATE, game.CLASSIC_FASTBACK, game.CLASSIC_ESTATE, game.SPORT_SEDAN, game.CHEVRAY_G20]:
			var reverse_kmh := Vector2(reverse_step.x, reverse_step.z).length() * 216.0
			var full_scale: float = {game.FAMILY_ESTATE: 260.0, game.SPORT_SEDAN: 280.0, game.CHEVRAY_G20: 160.0}.get(index, 200.0)
			var expected_reverse_angle := deg_to_rad({game.CLASSIC_ESTATE: -240.0, game.SPORT_SEDAN: -256.0, game.CHEVRAY_G20: 270.0}.get(index, 240.0)) * (reverse_kmh / full_scale)
			if reverse_kmh <= 0.0 or not is_equal_approx(game.analog_speed_needle.rotation.z, expected_reverse_angle):
				printerr("Dashboard needle did not show reversing speed on ", tile.text)
				quit(1)
				return
		if has_paired_reverse_lenses and game.reverse_lens.emission_energy_multiplier < 1.99:
			printerr("Reverse lenses did not light on ", tile.text)
			quit(1)
			return
		if index in [game.DAM_PICKUP, game.ELECTRIC_SEDAN, game.MULTUM, game.FAMILY_ESTATE, game.GULLWING, game.TAXI]:
			if game.reverse_lens.emission_energy_multiplier < 1.99 or game.player_brake_lens.get_meta("centre_lamp").emission_enabled:
				printerr("Reversing did not light the white lenses independently on ", tile.text)
				quit(1)
				return
		if index == game.QUATTRO:
			if game.reverse_lens.emission_energy_multiplier < 1.99 or game.player_brake_lens.emission_energy_multiplier >= 2.39:
				printerr("Quattro reverse lights did not activate independently")
				quit(1)
				return
		if index == game.LADDER_TRUCK and game.player_brake_lens.emission_energy_multiplier > 0.0:
			printerr("The ladder truck brake lenses must go dark while reversing")
			quit(1)
			return
		Input.action_press("ui_left")
		for frame in 20:
			game._drive(1.0 / 60.0)
		Input.action_release("ui_left")
		game._update_traffic(0.0)
		if not local_keys.is_empty():
			check_local_steering(game, -1)
			check_local_lamps(game, false, game.speed < -.01, -1)
		if signals.direction != -1 or not signals.left.all(func(lamp: MeshInstance3D): return lamp.visible) or signals.right.any(func(lamp: MeshInstance3D): return lamp.visible):
			printerr("Turning left did not light only the left side of ", tile.text)
			quit(1)
			return
		for frame in 45:
			game._drive(1.0 / 60.0)
		game._update_traffic(0.0)
		if not local_keys.is_empty():
			check_local_steering(game, 0)
			check_local_lamps(game, false, game.speed < -.01, 0)
			if not game._has_driver_view():
				local_failure(game, "driver camera unavailable")
		if signals.direction != 0:
			printerr("Indicators did not cancel after straightening ", tile.text)
			quit(1)
			return
		if index == game.GULLWING:
			Input.action_press("ui_up")
			for frame in 40:
				game._process(1.0 / 60.0)
			Input.action_release("ui_up")
			if is_zero_approx(game.analog_speed_needle.rotation.z) or game.speedometer_kmh <= 0:
				printerr("Gullwing recovery test needs both speedometers to show motion")
				quit(1)
				return
			game._recover_position()
			if not is_zero_approx(game.analog_speed_needle.rotation.z) or game.speedometer_kmh != 0:
				printerr("Recovering the Gullwing must immediately reset both speedometers")
				quit(1)
				return
		if game._has_driver_view():
			game.speed = 0.0
			var previous_alma: bool = game.play_as_alma
			for alma in [false, true]:
				game.play_as_alma = alma
				game._refresh_ui()
				if index == game.SYBERTRAK:
					game._apply_player_appearance()
					game._refresh_ui()
					check_electric_pickup_seat(game, alma)
				var driver_scale: float = game.road_driver.scale.y
				var character := "Alma" if alma else "Axel"
				game.camera_button.pressed.emit()
				if index == 73:
					var local = game.local_bodies
					var eye: Vector3 = game.road_driver.get_node("Face").to_global(Vector3(0, .0139, -.1073))
					assert(game.camera.global_position.distance_to(eye) < .005)
					assert(local.trail_cluster.is_visible_in_tree() and local.shell.visible)
					var controls := TriangleMesh.new()
					var rim := game.cabin_wheel.get_node("Steering pivot") as MeshInstance3D
					assert(controls.create_from_faces(rim.mesh.get_faces()))
					for needle: MeshInstance3D in [local.trail_speed, local.trail_revs]:
						assert(game.camera.is_position_in_frustum(needle.global_position))
						assert(controls.intersect_segment(rim.to_local(eye), rim.to_local(needle.global_position)).is_empty())
					var saved_actor: Node3D = game.speedometer_actor
					var saved_speed: float = game.measured_speed
					game.speedometer_actor = game.ambulance
					game.measured_speed = 0.
					local.update(game)
					assert(is_equal_approx(local.trail_speed.rotation_degrees.z, -120.))
					var idle: float = local.trail_revs.rotation_degrees.z
					game.measured_speed = 60. / 3.6
					local.update(game)
					assert(is_equal_approx(local.trail_speed.rotation_degrees.z, -30.))
					assert(local.trail_revs.rotation_degrees.z > idle)
					game.speedometer_actor = saved_actor
					game.measured_speed = saved_speed
					local.update(game)
				if index == game.DOCTOR_CAR:
					var eye: Vector3 = game.road_driver.get_node("Face").to_global(Vector3(0, .0139, -.1073))
					assert(game.camera.global_position.distance_to(eye) < .005)
				if index == game.SYBERTRAK:
					var eyes: Vector3 = game.road_driver.get_node("Face").to_global(Vector3(0,.0139,-.1073))
					assert(game.camera.global_position.distance_to(eyes) < .005)
					var display: Label3D = game.dash_speed
					for edge in [-.0975, .0975]:
						var point: Vector3 = game.camera.to_local(display.to_global(Vector3(edge, 0, 0)))
						# Test the 960 × 760 cockpit even on a square headless viewport.
						var half_height := -point.z * tan(deg_to_rad(game.camera.fov * .5))
						assert(absf(point.x) < half_height * 960.0 / 760.0 and absf(point.y) < half_height)
				if not local_keys.is_empty():
					check_local_cabin(game, character)
				if not game.cockpit_view or game.road_driver.is_visible_in_tree():
					printerr("Driver camera must hide the seated player on ", tile.text, " for ", character)
					quit(1)
					return
				if index in [game.FOORD_T, game.TIPPER, game.MIXER_TRUCK, game.LADDER_TRUCK]:
					var model := "Foord" if index == game.FOORD_T else "Ladder" if index == game.LADDER_TRUCK else "Tipper" if index == game.TIPPER else "Mixer"
					var eye: Vector3 = game.ambulance.to_local(game.camera.global_position)
					var wheel: Vector3 = game.ambulance.to_local(game.cabin_wheel.global_position)
					if absf(eye.x - wheel.x) > .02 or eye.y <= wheel.y or eye.z <= wheel.z:
						printerr(model, " driver view is not behind the wheel for ", character)
						quit(1)
						return
					var car: Node3D = game.ambulance
					var inverse := car.global_transform.affine_inverse()
					if index == game.LADDER_TRUCK:
						var roof := game.vehicle_model.find_child("Cab roof", true, false) as MeshInstance3D
						var roof_bounds := (inverse * roof.global_transform) * roof.get_aabb()
						for part_name in ["Face", "Hair", "SummerCap", "LocalPortrait"]:
							var part := game.road_driver.find_child(part_name, true, false) as MeshInstance3D
							if not part or not part.visible:
								continue
							var head_bounds := (inverse * part.global_transform) * part.get_aabb()
							if head_bounds.end.y >= roof_bounds.position.y:
								printerr("Ladder driver touches the roof for ", character, " at ", part_name)
								quit(1)
								return
					var floor_mesh := game.vehicle_model.find_child("Floor pan" if index == game.FOORD_T else "Construction truck footwell mat", true, false) as MeshInstance3D
					var floor_bounds := (inverse * floor_mesh.global_transform) * floor_mesh.get_aabb()
					var legs: Node3D = game.road_driver.get_node(model + " " + character + " legs")
					assert(legs.visible, "Check the active vehicle-specific driving legs")
					for boot_name in ["Left boot", "Right boot"]:
						var boot := legs.get_node(boot_name) as MeshInstance3D
						var bounds := (inverse * boot.global_transform) * boot.get_aabb()
						if absf(bounds.position.y - floor_bounds.end.y) > .005 or bounds.position.z < floor_bounds.position.z:
							printerr(model, " driver boots are off the floor for ", character, " boot=", bounds, " floor=", floor_bounds)
							quit(1)
							return
				game.camera_button.pressed.emit()
				if not local_keys.is_empty():
					if not game.local_bodies.shell.is_visible_in_tree() or not game.player_wheels.all(visible_wheel):
						local_failure(game, "exterior or tyres missing after leaving the cockpit")
				if game.cockpit_view or not game.road_driver.is_visible_in_tree() \
						or not is_equal_approx(game.road_driver.scale.y, driver_scale):
					printerr("Exterior camera must restore the seated player on ", tile.text, " for ", character)
					quit(1)
					return
				if index == game.SNOWMOBILE:
					var car: Node3D = game.ambulance
					var inverse := car.global_transform.affine_inverse()
					var helmet := game.road_driver.get_node("Snowmobile helmet") as MeshInstance3D
					var hair := game.road_driver.get_node("Hair") as MeshInstance3D
					var hair_box := (helmet.global_transform.affine_inverse() * hair.global_transform) * hair.get_aabb()
					var clearance := helmet.get_aabb().end.y - hair_box.end.y
					var layers := game.road_driver.get_node("Jacket/WeatherClothing") as Node3D
					if not helmet.get_node("Curved visor").is_visible_in_tree() or clearance < .005 or clearance > .06 \
							or layers.get_node("Knit cap").visible or layers.get_node("Rain hat").visible:
						printerr("Snowmobile helmet fit failed for ", character)
						quit(1)
						return
					var legs := game.road_driver.get_node("AlmaSledLegs" if alma else "AxelSledLegs") as Node3D
					var boots := legs.find_children("* boot", "MeshInstance3D", true, false)
					var bars: Array = game.vehicle_model.find_children("Running board traction bar*", "MeshInstance3D", true, false)
					if boots.size() != 2 or not legs.is_visible_in_tree():
						printerr("Missing snowmobile boots for ", character)
						quit(1)
						return
					for boot: MeshInstance3D in boots:
						var sole := (inverse * boot.global_transform) * boot.get_aabb()
						var supported := false
						for bar: MeshInstance3D in bars:
							var tread := (inverse * bar.global_transform) * bar.get_aabb()
							var center := sole.get_center()
							if absf(sole.position.y - tread.end.y) <= .005 \
									and absf(center.x - tread.get_center().x) < tread.size.x * .5 \
									and absf(center.z - tread.get_center().z) < sole.size.z * .5:
								supported = true
								break
						if not supported:
							printerr("Snowmobile boot misses tread for ", character, sole)
							quit(1)
							return
					var arms: Array = game.road_driver.get_meta("arms")
					for arm_index in arms.size():
						var shoulder := arms[arm_index] as Node3D
						var hand := shoulder.get_node("Hand") as Node3D
						var grip: Vector3 = game.cabin_wheel.to_global(game.driver_control_grip_points[arm_index])
						if hand.to_global(game.PALM_GRIP).distance_to(grip) > .005 \
								or shoulder.global_position.distance_to(hand.global_position) > .74 * driver_scale + .015:
							printerr("Snowmobile handlebar is outside a comfortable reach for ", character)
							quit(1)
							return
			game.play_as_alma = previous_alma
			if index == game.SYBERTRAK:
				game._apply_player_appearance()
			game._refresh_ui()
		if index == game.GULLWING:
			var parked: Node3D = game.parked_cars[index]
			game.speed = 0.0
			var parked_at: Vector3 = game.ambulance.global_position
			game.seat_button.pressed.emit()
			if not game.walker.visible or not parked.visible or game.ambulance.visible or not parked.global_position.is_equal_approx(parked_at):
				printerr("Could not exit and park the gullwing coupe")
				quit(1)
				return
			game.seat_button.pressed.emit()
			if game.walker.visible or parked.visible or not game.ambulance.visible or game.vehicle_index != index:
				printerr("Could not re-enter the parked gullwing coupe")
				quit(1)
				return
	if local_failures:
		printerr(local_failures, " local vehicle checks failed")
		quit(1)
		return
	print("Checked ",road_indices.size()," road vehicles that started, moved, steered, braked and reversed from the picture menu.")
	if filtered:
		game._finish_quit(false)
		return
	for extra in game.EXTRA_GALLERY_NAMES.size():
		game.mode = "menu"
		var tile: Button = game.vehicle_selector.get_child(game.LEGACY_ROAD_COUNT + extra)
		Input.action_press("ui_up")
		tile.pressed.emit()
		game.start_button.pressed.emit()
		var pedal_armed: bool = game._keyboard_pedals_available()
		Input.action_release("ui_up")
		game._keyboard_pedals_available()
		if pedal_armed:
			printerr("The special vehicle accepted a pedal already held on entry")
			quit(1)
			return
		if not tile.button_pressed or game.mode != "playing" or game.operating_excavator != (extra == 0) or (game.tram_mode == 2) != (extra == 1) or game.boating != (extra == 2):
			printerr("Wrong activity after selecting ", tile.text)
			quit(1)
			return
		var operator: Node3D
		match extra:
			0: operator = game.excavator_operator.get_node_or_null("Driver")
			1:
				var cab: Node = game.tram.sections[0].find_child("TramDriver", true, false)
				if cab != null:
					operator = cab.get_node_or_null("Driver")
			2: operator = game.skipper
		if operator == null or not operator.is_visible_in_tree():
			printerr("Missing operator in exterior view for ", tile.text)
			quit(1)
			return
		if extra == 0:
			game._toggle_pause()
			if game.vehicle_selector.is_visible_in_tree():
				printerr("Road vehicle shortcuts must be hidden while the excavator is paused")
				quit(1)
				return
			game._toggle_pause()
			var look_setting := game.find_child("LookAroundF12", true, false) as CheckButton
			if look_setting == null:
				printerr("The driving settings are missing the alternate look key")
				quit(1)
				return
			var original_look_setting := look_setting.button_pressed
			for look_key in [KEY_F12, KEY_V]:
				look_setting.button_pressed = look_key == KEY_F12
				if game.look_key != look_key:
					printerr("The look key did not follow its setting")
					quit(1)
					return
				var saved_settings := ConfigFile.new()
				if saved_settings.load(game.SETTINGS_PATH) != OK or saved_settings.get_value("keyboard", "look_f12", null) != (look_key == KEY_F12):
					printerr("The look key was not saved by the driving settings")
					quit(1)
					return
				var expected_hint: String = game.tr("Hold %s and move the mouse to look around") % OS.get_keycode_string(look_key)
				if not game.driving_hints.text.contains(expected_hint):
					printerr("The excavator did not display its configured camera control")
					quit(1)
					return
			look_setting.button_pressed = original_look_setting
			var parked_pose: Transform3D = game.excavator.transform
			game.phone.toggle()
			Input.action_press("ui_up")
			Input.action_press("ui_left")
			game._drive_excavator(.1)
			Input.action_release("ui_left")
			game.phone.toggle()
			game._drive_excavator(.1)
			Input.action_release("ui_up")
			if not game.excavator.transform.is_equal_approx(parked_pose):
				printerr("Excavator moved behind the phone or before the accelerator was released")
				quit(1)
				return
			game._drive_excavator(.01)
			var origin: Vector3 = game.excavator.position
			Input.action_press("ui_up")
			for frame in 240:
				game._drive_excavator(1.0 / 240.0)
			Input.action_release("ui_up")
			var released: Vector3 = game.excavator.position
			for frame in 240:
				game._drive_excavator(1.0 / 240.0)
			if origin.distance_to(released) < 1.5 or released.distance_to(game.excavator.position) < .45 or game.crawler_speed != 0:
				printerr("Excavator did not accelerate and coast to rest")
				quit(1)
				return
			Input.action_press("ui_left")
			game._drive_excavator(.1)
			Input.action_release("ui_left")
			if game.excavator_turn_signals.direction != -1 or not game.excavator_turn_signals.left[0].visible:
				printerr("The tracked excavator did not signal left while turning")
				quit(1)
				return
	print("All three special vehicle pictures launched their driving activities.")
	game.mode = "menu"
	game.time_mode = 1
	game._update_daylight(0.0)
	game._on_vehicle_selected(game.FAMILY_ESTATE)
	game.start_button.pressed.emit()
	if game.estate_instrument_lights.size() != 3 \
			or not game.estate_instrument_lights.all(func(finish: StandardMaterial3D): return finish.emission_energy_multiplier > 0.0):
		printerr("Entering the Passaro at night must immediately light the dashboard")
		quit(1)
		return
	game.time_mode = 0
	game._update_daylight(0.0)
	if game.estate_instrument_lights.any(func(finish: StandardMaterial3D): return finish.emission_energy_multiplier > 0.0):
		printerr("Passaro instrument lights must switch off in daylight")
		quit(1)
		return
	game.mode = "menu"
	game._on_vehicle_selected(game.GULLWING)
	if not game.estate_instrument_lights.is_empty():
		printerr("Leaving the Passaro must release its dashboard light materials")
		quit(1)
		return
	game._finish_quit(false)


func check_driver_display(game: Node, displacement: Vector3, direction: String) -> bool:
	game._refresh_status()
	var kmh := roundi(Vector2(displacement.x, displacement.z).length() * 216.0)
	var direction_matches: bool = game.vehicle_index in [game.TIPPER, game.MIXER_TRUCK, game.LADDER_TRUCK] \
		or (game.dash_direction and game.dash_direction.text == direction)
	if not game.dash_speed or game.dash_speed.text != game.tr("%d km/h") % kmh or not direction_matches:
		printerr("Dashboard on ", game.VEHICLE_NAMES_ALL[game.vehicle_index], " did not show ", kmh, " km/h in state ", direction)
		return false
	if game.vehicle_index == game.CONTINENTALE:
		if not game.continentale_cluster_speed or game.continentale_cluster_speed.text != game.dash_speed.text:
			printerr("Bentli instrument cluster did not show ", kmh, " km/h")
			return false
	if game.vehicle_index == 1:
		var fill: float = minf(Vector2(displacement.x, displacement.z).length() * 216.0 / 240.0, 1.0)
		if game.patrol_speed_fill.visible != (fill > .001) \
				or not is_equal_approx(game.patrol_speed_fill.scale.x, maxf(fill, .001)):
			printerr("Patrol instrument scale did not follow measured speed")
			return false
	return true


func check_shopper_body(model: Node3D) -> bool:
	var piping := model.find_child("Continuous seat piping", true, false) as MeshInstance3D
	var back := model.find_child("Upright seat back", true, false) as MeshInstance3D
	var cushion := model.find_child("Seat cushion", true, false) as MeshInstance3D
	if not piping or not back or not cushion or piping.mesh.get_faces().size() != 448 * 3:
		return false
	var vinyl := back.get_active_material(0) as StandardMaterial3D
	if not vinyl or not vinyl.normal_enabled or not vinyl.roughness_texture or cushion.get_active_material(0) != vinyl:
		return false
	if cushion.get_active_material(1) != piping.get_active_material(0):
		return false
	# A shortcut across the seat can still produce a closed mesh. Check the seam length too.
	var points: PackedVector3Array = piping.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var length := 0.0
	for i in range(0, points.size(), 8):
		var current := (points[i]+points[i+4])*.5
		var previous := (points[i-8]+points[i-4])*.5
		length += current.distance_to(previous)
	if absf(length - 2.05745) > .001:
		return false
	var lattice := model.find_child("Basket lattice", true, false) as MeshInstance3D
	var rails := model.find_children("Basket rim*", "MeshInstance3D", true, false)
	if not lattice or rails.size() != 2 or lattice.mesh.get_surface_count() != 1:
		return false
	if lattice.mesh.get_faces().size() != 28 * 40 * 3:
		return false
	var bounds := lattice.get_aabb()
	if bounds.size.distance_to(Vector3(.684, .174, .640)) > .002 or bounds.position.distance_to(Vector3(-.342, .548, -1.125)) > .002:
		return false
	for rail in rails:
		if not rail.get_active_material(0) or rail.get_active_material(0) != lattice.get_active_material(0):
			return false
	var seal := model.find_child("Continuous windscreen seal", true, false) as MeshInstance3D
	var screen := model.find_child("Wraparound windscreen", true, false) as MeshInstance3D
	var bonnet := model.find_child("Tilting wedge front", true, false) as MeshInstance3D
	if not seal or not screen or not bonnet or seal.get_parent() != screen.get_parent():
		return false
	var rubber := seal.mesh.get_faces()
	if rubber.size() > 1400 * 3 or seal.get_parent().name != &"EntryHinge":
		return false
	# All 41 lower cross sections must straddle the actual bonnet.
	var rim: PackedVector3Array = seal.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var skin := bonnet.mesh.get_faces()
	for i in 41:
		var low := rim[i*8]
		var high := rim[i*8+4]
		var seated := false
		for j in range(0,skin.size(),3):
			var hit: Variant = Geometry3D.ray_intersects_triangle(low, low.direction_to(high), skin[j], skin[j+1], skin[j+2])
			if hit != null and low.distance_to(hit) < low.distance_to(high):
				seated = true
				break
		if not seated:
			return false
	var arches := model.find_children("Front mudguard*", "MeshInstance3D", true, false)
	if arches.size() != 2:
		return false
	for arch: MeshInstance3D in arches:
		var arrays := arch.mesh.surface_get_arrays(0)
		if not arrays[Mesh.ARRAY_TEX_UV] or not arrays[Mesh.ARRAY_TANGENT]:
			return false
		if arch.mesh.get_faces().size() > 1500 * 3 or arch.get_active_material(0) != bonnet.get_active_material(0):
			return false
		var tires := model.find_children("Performance tire*", "MeshInstance3D", true, false)
		var matched := false
		for tire: MeshInstance3D in tires:
			var center := arch.to_local(tire.to_global(tire.get_aabb().get_center()))
			if center.distance_to(arch.get_aabb().get_center()) > .3:
				continue
			matched = true
			# Bound the tyre at every steering angle by its circumscribed sphere.
			var radius := 0.0
			for v in tire.mesh.get_faces():
				radius = maxf(radius, v.distance_to(tire.get_aabb().get_center()))
			var faces := arch.mesh.get_faces()
			for i in faces.size():
				var j := i-2 if i%3 == 2 else i+1
				var closest := Geometry3D.get_closest_point_to_segment(center, faces[i], faces[j])
				if center.distance_to(closest) < radius + .005:
					return false
		if not matched:
			return false
	return true


func check_food_truck_closure(model: Node3D) -> bool:
	var frame := model.find_child("Recessed shutter frame", true, false) as MeshInstance3D
	var panel := model.find_child("Latched service shutter", true, false) as MeshInstance3D
	var plinth := model.find_child("Kitchen plinth", true, false) as MeshInstance3D
	if not frame or not panel or not plinth or model.find_child("Gooseneck faucet", true, false):
		return false
	var bounds := frame.transform * frame.get_aabb()
	if not bounds.intersects(panel.transform * panel.get_aabb()) or not bounds.intersects(plinth.transform * plinth.get_aabb()):
		return false
	for skin: MeshInstance3D in [panel] + model.find_children("Rear access door*", "MeshInstance3D", true, false):
		var finish := skin.get_active_material(0) as StandardMaterial3D
		if not finish or not finish.normal_enabled or not finish.roughness_texture or finish.metallic > .01:
			return false
	return true

func check_food_truck_hinges(model: Node3D) -> bool:
	var hinges := model.find_children("Rear strap hinge*", "MeshInstance3D", true, false)
	var doors := model.find_children("Rear access door*", "MeshInstance3D", true, false)
	var body := model.find_child("Kitchen rear", true, false) as MeshInstance3D
	if hinges.size() != 4 or doors.size() != 2 or not body or model.find_child("Door hinge leaf*", true, false):
		return false
	var seats := {}
	for hinge: MeshInstance3D in hinges:
		if hinge.mesh != hinges[0].mesh or hinge.mesh.get_faces().size() > 392 * 3:
			return false
		var side := signf(hinge.position.x)
		seats[Vector2(side, hinge.position.y)] = true
		var door := doors[0] as MeshInstance3D
		if signf((door.transform * door.get_aabb()).get_center().x) != side:
			door = doors[1]
		for panel: MeshInstance3D in [body, door]:
			var contact := {}
			var faces := panel.transform * panel.mesh.get_faces()
			var mount_z := .071 if panel == body else .025
			for v in hinge.mesh.get_faces():
				if absf(v.z - mount_z) > .0001 or contact.has(v):
					continue
				var point := hinge.transform * v
				for i in range(0, faces.size(), 3):
					var hit: Variant = Geometry3D.ray_intersects_triangle(point, Vector3.FORWARD,
						faces[i], faces[i+1], faces[i+2])
					if hit != null and point.distance_to(hit) < .003:
						contact[v] = true
						break
			if contact.size() != 4:
				return false
	return seats.size() == 4


func check_van_front(model: Node3D) -> bool:
	var tyres := model.find_children("Däck*", "MeshInstance3D", true, false)
	var hatches := model.find_children("Freezer hatch*", "MeshInstance3D", true, false)
	if tyres.size() != 4 or hatches.size() != 6:
		return false
	for part: MeshInstance3D in tyres + hatches:
		var finish := part.mesh.surface_get_material(0) as StandardMaterial3D
		if not finish or finish.cull_mode != BaseMaterial3D.CULL_BACK or not finish.roughness_texture:
			return false
		if part in hatches and (finish.metallic > .01 or finish.roughness < .39):
			return false
		if part in hatches:
			if finish.detail_enabled or not finish.normal_enabled or not finish.normal_texture:
				return false
			if not (part.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_TEX_UV):
				return false
			# Both door faces need separate normals from the rounded rim.
			var sides := [false, false]
			for normal: Vector3 in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]:
				if absf(normal.x) > .999:
					sides[int(normal.x > 0)] = true
				elif absf(normal.x) > .01:
					return false
			if false in sides:
				return false
	var cab := model.find_child("Pressed steel bonnet*", true, false) as MeshInstance3D
	var bumper := model.find_child("Front bumper", true, false) as MeshInstance3D
	if not cab or not bumper or model.find_child("Grille louvre*", true, false):
		return false
	var limit := (bumper.transform * bumper.get_aabb()).end.z
	var faces := cab.mesh.get_faces()
	var front := PackedVector3Array()
	for i in range(0, faces.size(), 3):
		var triangle: PackedVector3Array = cab.transform * faces.slice(i, i + 3)
		if maxf(triangle[0].z, maxf(triangle[1].z, triangle[2].z)) > 2.7:
			front.append_array(triangle)
	var pieces := 0
	var roots := {}
	for pattern in ["Freezer graphite surround", "Recessed radiator core", "Headlight reflector rims",
			"Front amber indicator*", "Headlight lens*"]:
		for part: MeshInstance3D in cab.get_parent().find_children(pattern, "MeshInstance3D", false, false):
			pieces += 1
			for vertex in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				var point: Vector3 = part.transform * vertex
				if point.z >= limit:
					return false
				if roots.has(point):
					continue
				var start := Vector3(point.x, point.y, 3.2)
				var surface_z := 0.0
				for i in range(0, front.size(), 3):
					var hit: Variant = Geometry3D.ray_intersects_triangle(start, Vector3.FORWARD,
						front[i], front[i+1], front[i+2])
					if hit != null:
						surface_z = maxf(surface_z, hit.z)
				if point.z - surface_z > .047 or point.z - surface_z < -.015:
					return false
				roots[point] = point.z < surface_z
	return pieces == 7 and roots.values().count(true) >= 43


func check_wheel_materials(model: Node3D, count: int, copies: Dictionary[Material, Material]) -> bool:
	var compatibility := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var faces := 0
	for pattern in ["Pressed steel wheel*", "Raised hub cap*", "Däck*", "Road tire*", "Inner twin tire*"]:
		for part: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
			var source := part.mesh.surface_get_material(0) as StandardMaterial3D
			var active := part.get_active_material(0) as StandardMaterial3D
			if not source or not active or source.render_priority != 0:
				return false
			var inner: bool = pattern == "Inner twin tire*"
			if not inner:
				faces += 1
			if active.render_priority != (-1 if compatibility and not inner else 0):
				return false
			if compatibility and not inner:
				if copies.get(source, active) != active or source.albedo_color != active.albedo_color:
					return false
				copies[source] = active
	return faces == count * 3


func check_truck_fasteners(game: Node, index: int) -> bool:
	var refuse: bool = index == game.REFUSE
	var pattern := "Wheel bolt circle*" if refuse else "Wheel lug nut assembly"
	var rim := "Alloy wheel dish*" if refuse else "Pressed steel wheel*"
	var root_x := .165 if refuse else -.001
	var depth := .043 if refuse else .005
	var wheel_copies: Dictionary[Material, Material] = {}
	var shared: Mesh
	for model: Node3D in [game.vehicle_model, game.parked_cars[index]]:
		if not refuse and not check_wheel_materials(model, game.player_wheels.size(), wheel_copies):
			return false
		var groups := model.find_children(pattern, "MeshInstance3D", true, false)
		if groups.size() != game.player_wheels.size():
			return false
		for group: MeshInstance3D in groups:
			if not shared:
				shared = group.mesh
			if group.mesh != shared or group.mesh.get_surface_count() != 2:
				return false
	for wheel: Node3D in game.player_wheels:
		var group := wheel.find_child(pattern, false, false) as MeshInstance3D
		var dish := wheel.find_child(rim, false, false) as MeshInstance3D
		if not group or not dish or (refuse and not group.position.is_equal_approx(dish.position)):
			return false
		var local := dish.transform.affine_inverse() * group.transform
		var surface := dish.mesh.get_faces()
		var outward := local.basis.x
		var facing := outward.dot(dish.get_aabb().get_center()) if refuse else group.transform.basis.x.dot(group.position)
		if facing <= 0:
			return false
		# Each washer or vent lip must straddle the pressed rim even at its outer edge.
		var roots := {}
		for point in group.mesh.get_faces():
			if absf(point.x - root_x) > .0001 or roots.has(point):
				continue
			roots[point] = true
			var start := local * point
			var seated := false
			for i in range(0,surface.size(),3):
				var hit: Variant = Geometry3D.ray_intersects_triangle(start, outward,
						surface[i], surface[i+1], surface[i+2])
				if hit != null and start.distance_to(hit) < depth:
					seated = true
					break
			if not seated:
				return false
		if roots.size() != (8 * 12 if refuse else 10 * (10 + 12)):
			return false
	return true


func check_fastback_dials(model: Node3D) -> bool:
	var marks := model.find_child("Saav dial graduations", true, false) as MeshInstance3D
	var faces := model.find_children("Saav analog dial*", "MeshInstance3D", true, false)
	var pointers := model.find_children("Saav dial pointer*", "MeshInstance3D", true, false)
	var needle := model.find_child("Saav speedometer pointer", true, false) as MeshInstance3D
	if not marks or not needle or faces.size() != 4 or pointers.size() != 3:
		return false
	pointers.append(needle)
	var triangles := marks.mesh.get_faces()
	if triangles.size() != 4 * 17 * 6:
		return false
	for face: MeshInstance3D in faces:
		var centered := 0
		for pointer: MeshInstance3D in pointers:
			var offset := face.to_local(pointer.global_position)
			if Vector2(offset.x, offset.z).length() < .0005 and offset.y > .008:
				centered += 1
		if centered != 1:
			return false
		var radius := face.get_aabb().size.x * .5
		var count := 0
		var local := face.global_transform.affine_inverse() * marks.global_transform
		for vertex in triangles:
			var point := local * vertex
			if Vector2(point.x, point.z).length() < radius and point.y > .0075:
				count += 1
		if count != 17 * 6:
			return false
	return true


func check_sedan_intake(model: Node3D) -> bool:
	var insert := model.find_child("Teslo lower intake insert", true, false) as MeshInstance3D
	var ribs := model.find_children("Lower intake horizontal rib*", "MeshInstance3D", true, false)
	if not insert or ribs.size() != 2:
		return false
	var panel := insert.mesh.get_faces()
	for rib: MeshInstance3D in ribs:
		var vertices := rib.mesh.get_faces()
		var relative := insert.global_transform.affine_inverse() * rib.global_transform
		var samples := {}
		for vertex in vertices:
			var p := relative * vertex
			var station := roundi(p.x * 1000)
			if not samples.has(station):
				samples[station] = AABB(p, Vector3.ZERO)
			samples[station] = samples[station].expand(p)
		if samples.size() < 12 or rib.get_aabb().size.x < 1.1:
			return false
		for section: AABB in samples.values():
			var origin := section.get_center() + Vector3.BACK * .05
			var depth := -INF
			for i in range(0, panel.size(), 3):
				var hit: Variant = Geometry3D.ray_intersects_triangle(origin, Vector3.FORWARD,
						panel[i], panel[i+1], panel[i+2])
				if hit != null:
					depth = maxf(depth, hit.z)
			if depth <= section.position.z or depth >= section.end.z:
				return false
	return true


func check_teslo_roof(game: Node) -> bool:
	var cabin := game.vehicle_model.find_child("Cabin", true, false) as MeshInstance3D
	if not cabin:
		printerr("Teslo Model Z is missing its cabin")
		return false
	if not check_sedan_intake(game.vehicle_model):
		printerr("The electric sedan must have two continuous ribs seated in the intake")
		return false
	var glazing := 0
	for surface in cabin.mesh.get_surface_count():
		if cabin.mesh.surface_get_material(surface).resource_name in ["Smoked blue glazing", "Teslo blue-grey safety glass"]:
			var window := cabin.get_active_material(surface) as ShaderMaterial
			if not window or window.shader != preload("res://vehicles/teslo_glazing.gdshader"):
				printerr("Electric sedan glazing must use the runtime glass shader")
				return false
			glazing += 1
	if glazing != 2:
		return false
	var bounds := cabin.get_aabb()
	var origin := Vector3(bounds.get_center().x, bounds.end.y + .1, bounds.get_center().z)
	var roof: Material
	var highest := -INF
	for surface in cabin.mesh.get_surface_count():
		var arrays := cabin.mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for i in range(0, indices.size(), 3):
			var hit: Variant = Geometry3D.ray_intersects_triangle(origin, Vector3.DOWN,
				vertices[indices[i]], vertices[indices[i + 1]], vertices[indices[i + 2]])
			if hit != null and hit.y > highest:
				highest = hit.y
				roof = cabin.get_active_material(surface)
	var paint := roof as StandardMaterial3D
	if not paint or paint.resource_name != "electric_sedan enamel" or paint.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		printerr("Teslo Model Z must have opaque body paint on top of its cabin")
		return false
	return true


func check_driver_clearance(game: Node, vehicle_name: String) -> bool:
	var cabin_name: String = {game.VOVLO_434: "Painted hatchback cabin",
		game.CLASSIC_CRUISER: "Ivory hardtop"}.get(game.vehicle_index, "Cabin")
	var cabin := game.vehicle_model.find_child(cabin_name, true, false) as MeshInstance3D
	var hair := game.road_driver.get_node_or_null("Hair") as MeshInstance3D
	if not cabin or not hair or not hair.is_visible_in_tree():
		printerr(vehicle_name, " must have a visible driver inside the cabin")
		return false
	var wheel := game.cabin_wheel as Node3D
	if not wheel:
		printerr(vehicle_name, " must have a functional steering pivot")
		return false
	var driver_hips: Vector3 = game.ambulance.to_local(game.road_driver.to_global(Vector3(0, .66, 0)))
	var hub: Vector3 = game.ambulance.to_local(wheel.global_position)
	if absf(hub.x - driver_hips.x) > .035 or hub.x >= 0.0 \
			or driver_hips.z - hub.z < .25 or driver_hips.z - hub.z > .46:
		printerr(vehicle_name, " steering must be ahead of the left-hand driver")
		return false
	if game.vehicle_index == game.VOVLO_434:
		var previous_pedal_x := -INF
		for label in ["Clutch", "Brake", "Accelerator"]:
			var pedal := game.vehicle_model.find_child(label + " pedal pad", true, false) as MeshInstance3D
			if not pedal:
				printerr("Vovlo 434 driver pedal missing: ", label)
				return false
			var x: float = game.ambulance.to_local(pedal.global_position).x
			if x <= previous_pedal_x or x >= 0.0:
				printerr("Vovlo 434 pedals must run clutch, brake, accelerator on the driver's side")
				return false
			previous_pedal_x = x
	var head := (cabin.global_transform.affine_inverse() * hair.global_transform) * hair.get_aabb()
	var crown := Vector3(head.get_center().x, head.end.y, head.get_center().z)
	var faces := cabin.mesh.get_faces()
	for i in range(0, faces.size(), 3):
		if Geometry3D.ray_intersects_triangle(crown, Vector3.UP, faces[i], faces[i + 1], faces[i + 2]) != null:
			return true
	printerr(vehicle_name, " driver's head must sit below the roof surface")
	return false


func check_pickup_reverse_camera(game: Node) -> bool:
	var lens := game.vehicle_model.find_child("Tailgate camera lens", true, false) as MeshInstance3D
	var screen := game.vehicle_model.find_child("Central display", true, false) as MeshInstance3D
	if not lens or not screen or not game.reverse_monitor or not game.reverse_feed or not game.dash_speed:
		printerr("The pickup must have a rear lens and an in-cab display")
		return false
	game._toggle_camera_view()
	if not game.cockpit_view:
		printerr("The pickup must enter cockpit view through the normal camera control")
		return false
	if game.ambulance.to_local(game.camera.global_position).x >= 0.0:
		printerr("The pickup cockpit camera must sit at the left driving position")
		return false
	game.speed = -1.0
	game._refresh_status()
	var position: Vector3 = game.reverse_camera.global_position
	var lens_center := lens.to_global(lens.get_aabb().get_center())
	var aligned: bool = position.distance_to(lens_center) < .04 \
		and (-game.reverse_camera.global_basis.z).dot(game.ambulance.global_basis.z) > .95
	var active: bool = game.reverse_monitor.visible and not game.dash_speed.visible and game.reverse_monitor.flip_h \
		and game.reverse_monitor.global_position.distance_to(screen.global_position) < .05 \
		and game.reverse_feed.render_target_update_mode == SubViewport.UPDATE_ALWAYS
	game.speed = 1.0
	game.speedometer_actor = game.ambulance
	game.measured_speed = 10.0
	game._refresh_status()
	var stopped: bool = not game.reverse_monitor.visible and game.dash_speed.visible \
		and game.dash_speed.text == game.tr("%d km/h") % 36 \
		and game.reverse_feed.render_target_update_mode == SubViewport.UPDATE_DISABLED
	game.measured_speed = 0.0
	game.speed = 0.0
	game._toggle_camera_view()
	if not aligned or not active or not stopped:
		printerr("The pickup display did not switch correctly between the rear camera and measured speed")
	return aligned and active and stopped


func wheel_bases(wheels: Array[Node3D]) -> Array[Basis]:
	var bases: Array[Basis] = []
	for wheel in wheels:
		bases.append(wheel.basis)
	return bases

func check_vovlo_speed_needle(game: Node, metres_per_second: float) -> bool:
	var needle: Node3D = game.vovlo_speed_needle
	var angle := 4.482 * clampf(metres_per_second * 3.6 / 180.0, 0.0, 1.0)
	if not needle or absf(angle_difference(needle.rotation.z,angle)) > .002:
		printerr("Vovlo speed needle did not indicate measured travel")
		return false
	return true

func wheel_roll(before: Basis, after: Basis) -> float:
	# Measure the relative orientation so a change of Euler representation
	# cannot flip the apparent rolling direction.
	var step := after.orthonormalized() * before.orthonormalized().transposed()
	return atan2(step.y.z, step.y.y)

func wheels_rolled(wheels: Array[Node3D], before: Array[Basis]) -> bool:
	for i in wheels.size():
		if absf(wheel_roll(before[i], wheels[i].basis)) > .0001:
			return true
	return false

func check_roll(wheels: Array[Node3D], before: Array[Basis], travel: float, forward: Vector3, vehicle: String) -> bool:
	if not wheels.is_empty() and absf(travel) < .0001:
		printerr("No chassis movement in the measured wheel frame for ", vehicle)
		return false
	for index in wheels.size():
		var wheel := wheels[index]
		var rotation := wheel_roll(before[index], wheel.basis)
		var contact_motion := wheel.global_basis.x.normalized().cross(Vector3.DOWN)
		var rearward := -contact_motion.dot(forward.normalized())
		if rotation * rearward * signf(travel) <= .0001:
			printerr("Incorrect wheel direction on ", vehicle, " at ", wheel.name)
			return false
		var wheel_travel := rotation * signf(rearward) * float(wheel.get_meta("radius"))
		if absf(wheel_travel - travel) > .001:
			printerr("%s wheel %s rolled %.5f m for %.5f m of travel" % [vehicle, wheel.name, wheel_travel, travel])
			return false
	return true

func check_snowmobile_track(tracks: RefCounted, parked: Node3D) -> bool:
	var static_belt := parked.find_child("Snowmobile cleats", true, false) as MultiMeshInstance3D
	if not static_belt or not tracks or tracks.belts.size() != 1:
		return false
	var belt: MultiMesh = tracks.belts[0].multimesh
	if static_belt.multimesh == belt or static_belt.multimesh.mesh != belt.mesh:
		return false
	if static_belt.multimesh.instance_count != belt.instance_count or belt.instance_count < 50:
		return false
	var vertices := belt.mesh.get_faces()
	if vertices.size() > 120 or belt.mesh.surface_get_material(0).roughness < .7:
		return false
	return true


func check_belt_roll(tracks: RefCounted, before: Vector2, direction: float, vehicle: String) -> bool:
	if not tracks:
		return true
	var length: float = tracks.circuit.get_baked_length()
	for side in tracks.belts.size():
		var shift := wrapf(tracks.offsets[side]-before[side],-length*.5,length*.5)
		if shift*direction <= .0001:
			printerr("Incorrect belt direction on ",vehicle," at belt ",side)
			return false
	return true


func check_stainless_grille() -> bool:
	var coupe := preload("res://vehicles/stainless_coupe.glb").instantiate()
	var trim := coupe.find_child("Body and fittings", true, false) as MeshInstance3D
	var panel := TriangleMesh.new()
	var ready := trim != null and panel.create_from_faces(trim.get_parent().transform * trim.transform * trim.mesh.get_faces())
	coupe.free()
	if not ready:
		return false
	# All three bars must project beyond a continuous recessed backing.
	for x in [-.46, 0.0, .46]:
		for y in [.402, .446, .49]:
			var bar := panel.intersect_ray(Vector3(x, y, 2.5), Vector3.FORWARD)
			var gap := panel.intersect_ray(Vector3(x, y + .018, 2.5), Vector3.FORWARD)
			if bar.is_empty() or gap.is_empty() or absf(bar.position.z - 2.272) > .001:
				return false
			if absf(gap.position.z - 2.257) > .001:
				return false
	return true

func _check_pickup_bodywork() -> bool:
	# Inspect the imported mesh before runtime batching and player paint overrides.
	var pickup := (load("res://vehicles/a_traktor.glb") as PackedScene).instantiate()
	var shell := pickup.find_child("Pressed steel body", true, false) as MeshInstance3D
	var bonnet := pickup.find_child("Bonnet shut line", true, false) as MeshInstance3D
	var seams := pickup.find_children("Door upper seam*", "MeshInstance3D", true, false)
	var finish := shell.get_active_material(0) as StandardMaterial3D if shell else null
	var satin := finish != null and is_zero_approx(finish.metallic) and is_equal_approx(finish.roughness, .42) \
			and finish.albedo_color == Color("#9d9f9c") and is_equal_approx(finish.metallic_specular, .32)
	var fitted := seams.size() == 4
	for seam: MeshInstance3D in seams:
		fitted = fitted and seam.get_aabb().size.y > .18
	var triangles := bonnet.mesh.get_faces().size() / 3 if bonnet else 0
	pickup.free()
	if not satin or not fitted or triangles < 1 or triangles > 900:
		printerr("A-tractor bodywork regression. Satin ", satin, ", fitted seams ", fitted, ", bonnet triangles ", triangles)
		return false
	return true

func check_electric_pickup_seat(game, alma: bool) -> void:
	var driver: Node3D = game.road_driver
	var inverse: Transform3D = game.ambulance.global_transform.affine_inverse()
	var eye := driver.get_node("Face").to_global(Vector3(0,.0139,-.1073)) as Vector3
	assert((inverse * eye).y > 1.55)
	var legs := driver.get_node("Alma Sybertrak legs" if alma else "Sybertrak driver legs")
	assert(legs.visible)
	for label in ["Left boot", "Right boot"]:
		var boot := legs.get_node(label) as MeshInstance3D
		var bounds := inverse * boot.global_transform * boot.get_aabb()
		assert(absf(bounds.position.y - .65) < .001 and absf(bounds.position.z + 1.38) < .001)
	var hip := driver.get_node("TrouserSeat") as MeshInstance3D
	assert(absf((inverse * hip.global_transform * hip.get_aabb()).position.y - .8501) < .001)
	var glass := game.vehicle_model.find_child("Large raked windshield", true, false) as MeshInstance3D
	var faces := glass.mesh.get_faces()
	var local := inverse * glass.global_transform
	for label in ["Face", "Hair", "SummerCap"]:
		var part := driver.find_child(label, true, false) as MeshInstance3D
		if not part or not part.visible:
			continue
		var bounds := inverse * part.global_transform * part.get_aabb()
		assert(bounds.end.z < -.65)
		var hits := 0
		for i in range(0, faces.size(), 3):
			var hit = Geometry3D.ray_intersects_triangle(bounds.position, Vector3.UP,
				local * faces[i], local * faces[i+1], local * faces[i+2])
			if hit != null:
				assert(hit.y > bounds.end.y + .025)
				hits += 1
		assert(hits > 0)
	var arms: Array = driver.get_meta("arms")
	for i in 2:
		var hand: Node3D = arms[i].get_node("Hand")
		var grip: Vector3 = game.cabin_wheel.to_global(Vector3.RIGHT * game.grip_radius * (-1 if i == 0 else 1))
		assert(hand.to_global(game.PALM_GRIP).distance_to(grip) < .005)

func local_coupe_panel(game, key: String) -> MeshInstance3D:
	var names := {"turboj": "Turbo saloon", "citrine": "Citrus coupe", "bluewing": "Striped coupe", "slate": "Sports sedan", "executive": "Executive saloon", "roadster": "White roadster", "yellow": "Yellow sports coupe", "steel": "Stainless coupe", "farmcab": "White farm pickup", "blower": "Supercharged coupe", "closedhood": "Closed hood coupe", "stripes": "Striped fastback"}
	return game.local_bodies.shell.find_child(names[key], true, false) as MeshInstance3D


func check_low_coupe_driver(game, key: String) -> void:
	var original: bool = game.play_as_alma
	var driver: Node3D = game.road_driver
	var floor_y := .30 if key in ["muscleb", "blower", "closedhood", "stripes"] else .27
	var roof_y := 1.29 if key in ["muscleb", "blower", "closedhood", "stripes"] else 1.20
	if key == "stripes":
		roof_y = 1.22
	if key in ["bluewing", "citrine"]:
		floor_y = .25
		roof_y = 1.285
	if key == "hatch":
		roof_y = 1.34
	elif key in ["slate", "executive"]:
		floor_y = .31
		roof_y = 1.445
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		var pose := "Low coupe legs"
		if key in ["bluewing", "citrine"]:
			pose = "Track coupe Alma legs" if alma else "Track coupe Axel legs"
		var legs := driver.get_node(pose)
		assert(legs.is_visible_in_tree())
		assert(not driver.get_node("Everyday driver legs").visible and not driver.get_node("Alma everyday legs").visible)
		var inverse: Transform3D = game.ambulance.global_transform.affine_inverse()
		for name in ["Left boot", "Right boot"]:
			var boot := legs.get_node(name) as MeshInstance3D
			var bounds: AABB = inverse * boot.global_transform * boot.get_aabb()
			assert(bounds.position.y >= floor_y and bounds.position.y < floor_y + .04)
		var hair := driver.get_node("Hair") as MeshInstance3D
		var head: AABB = inverse * hair.global_transform * hair.get_aabb()
		assert(head.end.y < roof_y and head.end.y > roof_y - .15)
		if key in ["bluewing", "citrine", "slate", "executive", "blower", "closedhood", "stripes"]:
			var panel := local_coupe_panel(game, key)
			var shell := TriangleMesh.new()
			assert(shell.create_from_faces(inverse * panel.global_transform * panel.mesh.get_faces()))
			for x in [head.position.x, head.get_center().x, head.end.x]:
				var crown := Vector3(x, head.end.y, head.get_center().z)
				var ceiling := shell.intersect_ray(crown, Vector3.UP)
				assert(not ceiling.is_empty() and ceiling.position.y > crown.y + .015)
		var arms: Array = driver.get_meta("arms")
		for i in 2:
			var hand: Node3D = arms[i].get_node("Hand")
			var grip: Vector3
			if key in ["bluewing", "citrine"]:
				grip = game.cabin_wheel.to_global(Vector3.RIGHT * game.grip_radius * (-1 if i == 0 else 1))
			else:
				grip = game.cabin_wheel.get_node("Left grip" if i == 0 else "Right grip").global_position
			assert(hand.to_global(game.PALM_GRIP).distance_to(grip) < .005)
	game.play_as_alma = original
	game._apply_player_appearance()
	game._refresh_ui()

func check_driver_glazing(game, cab: MeshInstance3D, rim_name: String, glass_surface := 1) -> bool:
	var rim := game.cabin_wheel.find_child(rim_name, true, false) as MeshInstance3D
	if not rim or not rim.layers or not rim.is_visible_in_tree() or cab.mesh.get_surface_count() <= glass_surface:
		return false
	var pane := cab.get_active_material(glass_surface) as StandardMaterial3D
	if not pane or pane.transparency not in [BaseMaterial3D.TRANSPARENCY_ALPHA, BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS] or pane.albedo_color.a >= .6:
		return false
	var shell := TriangleMesh.new()
	var glass_start := 0
	for surface in glass_surface:
		glass_start += cab.mesh.surface_get_arrays(surface)[Mesh.ARRAY_INDEX].size()
	var glass_end: int = glass_start + cab.mesh.surface_get_arrays(glass_surface)[Mesh.ARRAY_INDEX].size()
	if not shell.create_from_faces(cab.mesh.get_faces()):
		return false
	if cab.name in [&"Fitted luxury SUV", &"Touring SUV"] and game.vehicle_index == game.SCHOOL_CAR:
		var group := game.vehicle_model.get_node_or_null("FreeDrivePassengers") as Node3D
		if not group or group.get_child_count() == 0:
			return false
		for passenger in group.get_children():
			var crown := passenger.get_node("Hair") as MeshInstance3D
			var box := (cab.global_transform.affine_inverse() * crown.global_transform) * crown.get_aabb()
			var ceiling := shell.intersect_ray(box.get_center(), Vector3.UP)
			if ceiling.is_empty() or ceiling.position.y < box.end.y + .025:
				return false
	if cab.name == &"Glazed rally coupe":
		# Sample the fitted trailing edge across both supports and the centre.
		for station in range(-7, 8):
			var edge := shell.intersect_ray(Vector3(station * .1, 1.29, 2.2), Vector3.FORWARD)
			if edge.is_empty() or absf(edge.position.z - 2.111) > .001:
				return false
	if cab.name == &"Turbo saloon":
		# Check the lower corners where the first windscreen and side panes missed the pillars.
		for angles in [Vector2(-59.5, -7.5), Vector2(35, -18.5), Vector2(35.5, -18.5), Vector2(36, -18.5)]:
			var ray := Vector3.FORWARD.rotated(Vector3.RIGHT, deg_to_rad(angles.y))
			ray = ray.rotated(Vector3.UP, deg_to_rad(angles.x))
			if shell.intersect_ray(Vector3(-.369, 1.198, .03), ray).is_empty():
				return false
	if cab.name in [&"Turbo saloon", &"Glazed rally coupe"]:
		# The front headrests hide the rear panes from the driver.
		var origin := Vector3(0, 1.15, .66) if cab.name == &"Glazed rally coupe" else Vector3(0, 1.22, .73)
		for direction: Vector3 in [Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]:
			var rear_hit := shell.intersect_ray(origin, direction)
			if rear_hit.is_empty() or rear_hit.face_index * 3 < glass_start or rear_hit.face_index * 3 >= glass_end:
				return false
	if cab.name == &"Medium panel van":
		# Compare the two pressed sections with the upright between them on each flank.
		for side in [-1.0, 1.0]:
			var inward: Vector3 = Vector3.LEFT * side
			var post := shell.intersect_ray(Vector3(1.2 * side, 1.68, .63), inward)
			if post.is_empty():
				return false
			for z in [0.0, 1.44]:
				var recess := shell.intersect_ray(Vector3(1.2 * side, 1.68, z), inward)
				if recess.is_empty() or (post.position.x - recess.position.x) * side < .008:
					return false
	var original: bool = game.play_as_alma
	var valid := true
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		var driver: Node3D = game.road_driver
		var eye := cab.to_local(driver.get_node("Face").to_global(Vector3(0, .0139, -.1073)))
		var hair := driver.get_node("Hair") as MeshInstance3D
		var head := (cab.global_transform.affine_inverse() * hair.global_transform) * hair.get_aabb()
		var roof := shell.intersect_ray(head.get_center(), Vector3.UP)
		valid = valid and not roof.is_empty() and roof.position.y > head.end.y + .025
		if cab.name == &"Classic crossover":
			var pose := "Alma trail legs" if alma else "Trail legs"
			for side in ["Left boot", "Right boot"]:
				var boot := driver.get_node(pose + "/" + side) as MeshInstance3D
				var bounds := (cab.global_transform.affine_inverse() * boot.global_transform) * boot.get_aabb()
				assert(boot.is_visible_in_tree() and absf(bounds.position.y - .421) < .005)
		var directions := [Vector3.FORWARD, Vector3.BACK]
		if game.vehicle_index in [73, game.DAM_PICKUP, game.DOCTOR_CAR, game.GOLF_CART] or cab.name in [&"Stainless coupe", &"Yellow sports coupe", &"White farm pickup", &"White roadster", &"Executive saloon", &"Ambulance van", &"Glazed silver sedan", &"Medium panel van", &"Patrol SUV", &"Glazed rally coupe", &"Red cross-spoke coupe", &"Turbo saloon", &"Citrus coupe", &"Graphite electric sedan", &"Pearl electric sedan", &"Fitted luxury SUV", &"Touring SUV"]:
			# The headrest or cargo partition blocks a straight rearward ray.
			directions = [Vector3.FORWARD, Vector3.LEFT, Vector3.RIGHT]
		elif game.vehicle_index == game.CLASSIC_PICKUP:
			directions.append_array([Vector3.LEFT, Vector3.RIGHT])
			var legs := driver.get_node("Alma everyday legs" if alma else "Everyday driver legs")
			for side in ["Left boot", "Right boot"]:
				var boot := legs.get_node(side) as MeshInstance3D
				var bounds := (cab.global_transform.affine_inverse() * boot.global_transform) * boot.get_aabb()
				valid = valid and boot.is_visible_in_tree() and bounds.position.y >= .511 and bounds.position.y < .55
		elif game.vehicle_index == game.FARM_TRACTOR:
			directions.append_array([Vector3.LEFT, Vector3.RIGHT])
		for direction: Vector3 in directions:
			var hit := shell.intersect_ray(eye, direction)
			if cab.name in [&"White roadster", &"Electric golf cart"] and direction.x != 0:
				# Open sides must leave an unobstructed sightline.
				valid = valid and hit.is_empty()
				continue
			valid = valid and not hit.is_empty() and hit.face_index * 3 >= glass_start and hit.face_index * 3 < glass_end
		var arms: Array = driver.get_meta("arms")
		for i in 2:
			var hand: Node3D = arms[i].get_node("Hand")
			var side := -1.0 if i == 0 else 1.0
			var radial := Vector3.RIGHT * side
			if game.vehicle_index in [0, 73]:
				radial = radial.rotated(game.cabin_wheel_axis, side * deg_to_rad(18.0))
			elif game.vehicle_index == game.FARM_TRACTOR:
				radial = radial.rotated(game.cabin_wheel_axis, -side * deg_to_rad(18.0))
			var grip: Vector3 = game.cabin_wheel.to_global(radial * game.grip_radius)
			if game.vehicle_index == game.DOCTOR_CAR:
				grip = game.cabin_wheel.to_global(game.driver_control_grip_points[i])
			if game.vehicle_index in [game.CLASSIC_PICKUP, game.GOLF_CART] or cab.name in [&"Executive saloon", &"Stainless coupe"]:
				grip = game.cabin_wheel.get_node("Left grip" if i == 0 else "Right grip").global_position
			valid = valid and hand.to_global(game.PALM_GRIP).distance_to(grip) < .005
	game.play_as_alma = original
	game._apply_player_appearance()
	game._refresh_ui()
	return valid
