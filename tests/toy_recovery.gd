extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.RECOVERY)
	game._start_game()
	game.set_process(false)
	var job = game.toy_recovery
	assert(game.phone.town_activity.visible)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.WAITING and game.phone.current_job == job.DRIVE)
	game.ambulance.position = job.STOP - Vector3.RIGHT * 10
	game.ambulance.rotation.y = -PI * .5
	game._update_route_arrows()
	assert(game.route_arrows[0].visible)
	game._use_toy_recovery()
	assert(job.stage == job.Stage.WAITING)
	game.ambulance.position = job.STOP
	game.speed = 1.0
	game._use_toy_recovery()
	assert(job.stage == job.Stage.WAITING)
	game.speed = 0.0
	game._refresh_status()
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.PULLING)
	var deck: Node3D = game._recovery_deck()
	var ramp: Node3D = game.ambulance.get_node("LoadingRamp")
	_check_rear_clearance(game, deck, ramp)
	var start: Vector3 = job.toy.global_position
	game._advance_recovery_pull(.2)
	var hook := deck.get_node("HookAssembly") as Node3D
	var tail := deck.get_node("Short stowed winch cable") as MeshInstance3D
	var stored := hook.transform
	_check_keeper(deck, hook)
	_check_deck(deck, game.parked_cars[game.RECOVERY])
	assert(tail.visible and not game.recovery_cable.visible)
	assert(deck.has_node("Cable guide saddle") and hook.has_node("Recovery hook safety latch"))
	assert(hook.position.distance_to(Vector3(0, .068, 1.699)) < .001)
	assert(deck.rotation.x < -.10 and start.is_equal_approx(job.toy.global_position))
	game._advance_recovery_pull(.25)
	assert(ramp.visible and game.recovery_cable.visible and job.lights.emission_enabled)
	assert(job.horn.playing)
	var across := game.recovery_cable.get_node("OverDeck") as MeshInstance3D
	var lead := game.recovery_cable.get_node("ToHook") as MeshInstance3D
	var bent_frames := 0
	for frame in 138:
		game._advance_recovery_pull(.01)
		assert(not tail.visible and game.recovery_cable.visible)
		assert(hook.global_position.distance_to(job.toy.to_global(Vector3(0, .26, .83))) < .001)
		var anchor: Vector3 = game.recovery_cable.to_global(Vector3.BACK * .5)
		assert(deck.to_local(anchor).distance_to(Vector3(.102, .132, 2.045)) < .001)
		var joint: Vector3 = game.recovery_cable.to_global(Vector3.FORWARD * .5)
		if across.visible:
			bent_frames += 1
			assert(joint.distance_to(across.to_global(Vector3.BACK * .5)) < .001)
			joint = across.to_global(Vector3.FORWARD * .5)
			var edge := deck.to_local(joint)
			assert(edge.y >= .031 and (absf(edge.x) >= 1.259 or edge.z <= -2.629))
		assert(joint.distance_to(lead.to_global(Vector3.BACK * .5)) < .001)
		var sleeve := hook.get_node("Winch cable swage") as MeshInstance3D
		var end: Vector3 = lead.to_global(Vector3.FORWARD * .5)
		assert(sleeve.get_aabb().has_point(sleeve.to_local(end)))
	assert(bent_frames > 0 and bent_frames < 138)
	assert(job.toy.global_position.y > start.y + .1 and absf(job.wheels[0].rotation.x) > .1)
	game._save_checkpoint()
	assert(not game.road_checkpoint.has("recovery_pull_elapsed"))
	game._advance_recovery_pull(2.0)
	assert(tail.visible and hook.transform.is_equal_approx(stored))
	assert(job.stage == job.Stage.LOADED and job.toy.get_parent() == game.ambulance)
	assert(not ramp.visible and is_zero_approx(deck.rotation.x) and not game.recovery_cable.visible)
	assert(game.phone.messages.front() == job.DONE and job.melody.playing)
	assert(game.free_drive and game.recovery_leg == 0)
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		var target: Vector3 = job.toy.global_position
		game.camera.position = target + Vector3(3.2, 2.4, 4)
		game.camera.look_at(target + Vector3.UP * .3)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(".cache/toy-recovery.jpg")
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.WAITING and job.toy.get_parent() == job)
	print("Toy recovery: approach, ramp, flashing lamps, horn, winch, melody and replay verified.")
	game._finish_quit(false)


func _check_keeper(deck: Node3D, hook: Node3D) -> void:
	# Measure the crossbar in the hook plane and cast through the closed gate.
	var loop := deck.get_node("Winch hook keeper loop") as MeshInstance3D
	var bar := TriangleMesh.new()
	assert(bar.create_from_faces((hook.global_transform.affine_inverse() * loop.global_transform) * loop.mesh.get_faces()))
	var outline := TriangleMesh.new()
	var faces := PackedVector3Array()
	for label in ["Stowed recovery hook", "Recovery hook safety latch"]:
		var part := hook.get_node(label) as MeshInstance3D
		faces.append_array(part.transform * part.mesh.get_faces())
	assert(outline.create_from_faces(faces))
	for degree in 360:
		var ray := Vector3.UP.rotated(Vector3.RIGHT, deg_to_rad(degree))
		var inside := bar.intersect_ray(Vector3.ZERO, ray)
		var outside := outline.intersect_ray(Vector3.ZERO, ray)
		assert(not inside.is_empty() and not outside.is_empty())
		assert(outside.position.length() > inside.position.length() + .002)

func _check_rear_clearance(game, deck: Node3D, ramp: Node3D) -> void:
	var bed := deck.get_node("Flatbed") as MeshInstance3D
	var underside := (bed.transform * bed.get_aabb()).position.y
	var rails := deck.find_children("Flatbed lower side rail*", "MeshInstance3D", false, false)
	assert(rails.size() == 2)
	var rear: Array[AABB] = []
	for tyre: MeshInstance3D in game.vehicle_model.find_children("All terrain tire*", "MeshInstance3D", true, false):
		var local: Transform3D = game.ambulance.global_transform.affine_inverse() * tyre.global_transform
		var bounds := local * tyre.get_aabb()
		if bounds.get_center().z > 0.0:
			rear.append(bounds)
	assert(rear.size() == 2)
	var initial := -deck.rotation.x
	# A rotating tyre sweeps a cylinder. Measure normal to the tilted bed,
	# rather than projecting the corners of a box through its surface.
	for step in 56:
		game._pose_recovery_deck(deck, ramp, .005 * step)
		for tyre in rear:
			var axle := deck.to_local(game.ambulance.to_global(tyre.get_center()))
			var gap := underside - axle.y - tyre.size.y * .5
			assert(absf(gap - .04) < .001, "Rear tyre clearance %.4f m at step %d" % [gap, step])
			for rail: MeshInstance3D in rails:
				var bounds := rail.transform * rail.get_aabb()
				assert(absf(bounds.get_center().x - axle.x) > (bounds.size.x + tyre.size.x) * .5 + .02)
	game._pose_recovery_deck(deck, ramp, initial)


func _check_deck(deck: Node3D, parked: Node3D) -> void:
	var rails := deck.find_children("Lashing rail*", "MeshInstance3D", false, false)
	assert(rails.size() == 6)
	var locations := {}
	# Probe the floor, D-ring, hinge, fasteners and flange on every pocket.
	var heights := {.016: 1.225, .036: 1.2395, -.013: 1.244, .054: 1.231, -.054: 1.231, .076: 1.252}
	for rail: MeshInstance3D in rails:
		assert(rail.mesh == rails[0].mesh)
		var slot := Vector2i(roundi(rail.position.x * 1000), roundi(rail.position.z * 1000))
		assert(abs(slot.x) == 1197 and slot.y in [1670, 50, -1570])
		assert(not locations.has(slot))
		locations[slot] = true
		var steel := TriangleMesh.new()
		assert(steel.create_from_faces(rail.mesh.get_faces()))
		for pocket in [-1, 0, 1]:
			for offset: float in heights:
				var origin := Vector3(0, 1.3, -pocket * .54 - offset)
				var hit := steel.intersect_ray(origin, Vector3.DOWN)
				assert(not hit.is_empty() and absf(hit.position.y - heights[offset]) < .001)
	# Tilting the deck must preserve the same fit as the parked source.
	var stored := parked.find_child("Winch hook keeper loop", true, false) as Node3D
	var moving := deck.get_node("Winch hook keeper loop") as Node3D
	for label in ["Stowed recovery hook", "Recovery hook safety latch", "Winch cable swage"]:
		var original := parked.find_child(label, true, false) as MeshInstance3D
		var active := deck.find_child(label, true, false) as MeshInstance3D
		assert(original.mesh == active.mesh)
		for point in [Vector3.ZERO, Vector3.UP, Vector3.BACK, Vector3.RIGHT]:
			var a := stored.to_local(original.to_global(point))
			var b := moving.to_local(active.to_global(point))
			assert(a.distance_to(b) < .001)
	var lip := deck.get_node("Loading lip fasteners 0") as MultiMeshInstance3D
	var stored_lip := parked.find_child(lip.name, true, false) as MultiMeshInstance3D
	assert(lip.multimesh.instance_count == 11 and stored_lip.multimesh.instance_count == 11)
	assert(lip.multimesh.mesh == stored_lip.multimesh.mesh)
	for point in [Vector3.ZERO, Vector3.RIGHT, Vector3.BACK]:
		assert(stored.to_local(stored_lip.to_global(point)).distance_to(
				moving.to_local(lip.to_global(point))) < .001)
	for label in ["Deck grip", "Deck traction tracks", "Flatbed loading lip"]:
		var panel := deck.get_node(label) as MeshInstance3D
		var steel := panel.get_active_material(0) as StandardMaterial3D
		if label == "Flatbed loading lip":
			assert(steel.detail_enabled and steel.detail_normal and steel.uv2_triplanar)
		else:
			assert(steel.normal_enabled and steel.normal_texture and not steel.detail_enabled)
		assert(steel.roughness_texture and steel.metallic_texture)
		if label == "Deck grip":
			var paint := (deck.get_node("Flatbed") as MeshInstance3D).get_active_material(0)
			assert(steel.render_priority < paint.render_priority)
			var stored_grip := parked.find_child("Deck grip", true, false) as MeshInstance3D
			assert(stored_grip.get_active_material(0).render_priority == steel.render_priority)
			assert(steel.albedo_texture == steel.roughness_texture)
			assert(steel.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_ALPHA)
			assert(steel.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
