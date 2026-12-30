extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func has_task(game, source: String) -> bool:
	# The phone stores the translation key so switching languages updates its rows.
	if game.phone.current_job != source or not game.mission_marker.visible:
		return false
	game.phone._show_action_rows(game.phone._active_jobs())
	var row := game.phone.action_rows.get_child(0).get_child(1) as Label
	assert(game.mission_marker.get_node("Mission beacon").is_visible_in_tree())
	var caption := game.mission_marker.get_node("MissionLabel") as Label3D
	return row.can_auto_translate() and row.tr(row.text) == tr(source) \
		and caption.text == tr(source) and game.mission_label.text == tr(source)

func paint(game, start: Vector3, direction: Vector3, tool: Vector3, finished: Callable) -> bool:
	var basis := Basis.looking_at(direction)
	var center := start - basis * tool - direction * 1.0 + Vector3.BACK * .40
	center.y = game._surface_height(center.x, center.z)
	game.ambulance.transform = Transform3D(basis, center)
	game.speed = 0.0
	var initial: float = game.work_vehicle_yard.road_painting_fraction()
	var progress_seen := false
	Input.action_press("ui_up", .45)
	for frame in 340:
		game._drive(1.0 / 60.0)
		if finished.call():
			break
		var progress: float = game.work_vehicle_yard.road_painting_fraction()
		if progress > initial + .02 and not progress_seen:
			game.sound_on = true
			game.vehicle_audio.update(game, .016)
			assert(game.vehicle_audio.stripe_spray != null and game.vehicle_audio.stripe_spray.playing)
			var active: Node3D = game.crosswalk_bar if game.crosswalk_bar.visible else game.road_marker_spray
			assert(game.vehicle_audio.stripe_spray.global_position.is_equal_approx(active.global_position))
			game.sound_on = false
			game.vehicle_audio.update(game, .016)
			assert(not game.vehicle_audio.stripe_spray.playing)
			game._refresh_status()
			progress_seen = game.status_label.text == tr("%d%% painted") % roundi(100.0 * progress)
	Input.action_release("ui_up")
	return finished.call() and progress_seen

func check_lead(arm: Node3D) -> void:
	var hose := arm.get_node("Flexible paint hose") as MeshInstance3D
	var vertices: PackedVector3Array = hose.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var inlet := Vector3.ZERO
	var outlet := Vector3.ZERO
	for i in 6:
		inlet += arm.transform * (hose.transform * vertices[i])
		outlet += hose.transform * vertices[vertices.size() - 6 + i]
	assert((inlet / 6).distance_to(Vector3(.89, .70, 3.30)) < .001)
	assert((outlet / 6).distance_to(Vector3(.74, 0, -.18)) < .001)
	for vertex in vertices:
		var point := hose.transform * vertex
		# Stay above the shield near the spray head and behind the rear mudguard.
		assert(point.x < .53 or point.y > -.1925)
		assert(point.x > .36 or point.z + arm.position.z > 3.212)

func check() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.ROAD_MARKER)
	game.start_button.pressed.emit()
	var yard = game.work_vehicle_yard
	var balance: int = game.wallet
	var points: int = game.delivery_points
	var nozzle: Vector3 = game.vehicle_model.to_local(game.road_marker_nozzle.global_position)
	var spray: MeshInstance3D = game.road_marker_spray
	var tip := spray.position.y + spray.get_aabb().end.y
	assert(spray.get_parent() == game.road_marker_nozzle and is_equal_approx(tip, -.085))
	# The chassis stays level here while the outboard gauge wheel crosses a curb.
	var axle := game.road_marker_slide.get_node("Spray head carriage/Gauge wheel axle") as Node3D
	var gauge := axle.get_node("Gauge wheel pivot") as Node3D
	assert(gauge in game.player_wheels)
	var rest := gauge.basis
	game._roll_wheels(game.player_wheels, .11, -game.ambulance.global_basis.z)
	assert(is_equal_approx(rest.get_rotation_quaternion().angle_to(gauge.basis.get_rotation_quaternion()), 1.0))
	game._roll_wheels(game.player_wheels, -.11, -game.ambulance.global_basis.z)
	assert(gauge.basis.is_equal_approx(rest))
	for mm in range(181):
		game.road_marker_slide.position.y = yard.MARKING_SLIDE.y + mm * .001
		yard._fit_paint_lead(game.road_marker_slide)
		check_lead(game.road_marker_slide)
	for z in [0.0, 2.35, 2.35, 0.0]:
		game.ambulance.transform = Transform3D(Basis.IDENTITY, Vector3(-218, game._surface_height(-218, z), z))
		game._drive(1.0 / 60.0)
		var hub := axle.global_position
		check_lead(game.road_marker_slide)
		var ground: float = game._surface_height(hub.x, hub.z)
		assert(absf(hub.y - .11 - ground) < .001)
		var current: Vector3 = game.vehicle_model.to_local(game.road_marker_nozzle.global_position)
		assert(absf(current.x - nozzle.x) < .0001 and absf(current.z - nozzle.z) < .0001)
		assert(absf(current.y - nozzle.y - (.085 if z > 0 else 0.0)) < .001)
	# Switching between the driven and parked copies must preserve tyre contact.
	for z in [2.35, 0.0]:
		game.ambulance.transform = Transform3D(Basis.IDENTITY, Vector3(-218, game._surface_height(-218, z), z))
		game._drive(1.0 / 60.0)
		var axle_path := "Spray head carriage/Gauge wheel axle"
		var expected: Vector3 = game.road_marker_slide.get_node(axle_path).global_position
		await game._change_seat()
		assert(game.walker.visible and game.parked_marker_slide.is_visible_in_tree())
		check_lead(game.parked_marker_slide)
		assert(expected.distance_to(game.parked_marker_slide.get_node(axle_path).global_position) < .001)
		await game._change_seat()
		assert(not game.walker.visible and game.vehicle_index == game.ROAD_MARKER)
		assert(expected.distance_to(game.road_marker_slide.get_node(axle_path).global_position) < .001)
	if not paint(game, yard.CROSSWALK_START, Vector3.RIGHT, game.crosswalk_bar.position,
			func() -> bool: return yard.crosswalk_length >= yard.CROSSWALK_LENGTH):
		printerr("Could not finish the crosswalk with a small offset from the guide: ", game.ambulance.position)
		quit(1)
		return
	var lane := yard.get_node("Road marking practice lane") as MeshInstance3D
	var asphalt := lane.global_transform * lane.get_aabb()
	for stripe: MeshInstance3D in yard.crosswalk_stripes:
		var paint_bounds := stripe.global_transform * stripe.get_aabb()
		for x in [paint_bounds.position.x, paint_bounds.get_center().x, paint_bounds.end.x]:
			for z in [paint_bounds.position.z, paint_bounds.get_center().z, paint_bounds.end.z]:
				if x < asphalt.position.x or x > asphalt.end.x or z < asphalt.position.z or z > asphalt.end.z \
						or absf(game._surface_height(x, z) - asphalt.end.y) > .001 \
						or absf(paint_bounds.position.y - asphalt.end.y) > .01:
					printerr("A painted crosswalk stripe left the asphalt at ", Vector2(x, z))
					quit(1)
					return
	if not has_task(game, "Paint the centerline"):
		printerr("The next marking task did not appear after the crosswalk")
		quit(1)
		return
	if not paint(game, yard.CENTERLINE_START, Vector3.RIGHT, nozzle,
			func() -> bool: return yard.centerline_length >= yard.CENTERLINE_LENGTH):
		printerr("Could not finish the centerline with a small offset from the guide: ", game.ambulance.position)
		quit(1)
		return
	if not has_task(game, "Paint the parking bays"):
		printerr("The parking task did not appear after the centerline")
		quit(1)
		return
	for index in yard.parking_progress.size():
		var start: Vector3 = yard.PARKING_STRIPE_START + Vector3.BACK * index * yard.PARKING_STRIPE_SPACING
		var marker_position := start + Vector3(-nozzle.z, .04, nozzle.x)
		if not game.mission_marker.visible or not game.mission_marker.global_position.is_equal_approx(marker_position):
			printerr("Marker did not point to the next parking divider: ", index)
			quit(1)
			return
		if not paint(game, start, Vector3.LEFT, nozzle,
				func() -> bool: return yard.parking_progress[index] >= yard.PARKING_STRIPE_LENGTH):
			printerr("Could not finish parking divider ", index, ": ", game.ambulance.position)
			quit(1)
			return
		if game.road_checkpoint.get("parking_marking") != yard.parking_progress:
			printerr("The parking divider did not save at the checkpoint: ", index)
			quit(1)
			return
	if game.wallet != balance + 45 or game.delivery_points != points + 45 \
			or game.mission_marker.visible or not game.phone.current_job.is_empty():
		printerr("Road marking must pay once per task and clear the final destination")
		quit(1)
		return
	for receipt in ["Crosswalk painted.", "Centerline painted.", "Parking bays painted."]:
		if game.phone.delivery_receipts.count(receipt) != 1:
			printerr("Expected one receipt for: ", receipt)
			quit(1)
			return
	print("The marking truck completed the crosswalk, centerline and all parking dividers 40 cm off the guide, with progress and immediate task changes. All crosswalk stripes stayed on asphalt.")
	game._finish_quit(false)
