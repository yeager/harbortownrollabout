extends SceneTree

func _initialize() -> void:
	call_deferred("check_perimeter")

func check_rider_fit(game) -> bool:
	var rim := game.vehicle_model.find_child("Steering wheel", true, false) as MeshInstance3D
	var column := game.vehicle_model.find_child("Column", true, false) as MeshInstance3D
	var original: bool = game.play_as_alma
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		var driver: Node3D = game.road_driver
		var initial := rim.global_basis
		for steer in [null, -1.0, 1.0, 0.0]:
			# Check entry before the first driving tick as well as both steering limits.
			if steer != null:
				game.steering = steer
				game.mouse_steering = steer
				game._drive(1.0 / 60.0)
				if steer != 0.0:
					assert(not initial.is_equal_approx(rim.global_basis))
			var hub := column.to_global(Vector3.UP * column.get_aabb().end.y)
			assert(hub.distance_to(rim.global_position) < .002)
			assert(column.global_basis.y.normalized().dot(rim.global_basis.y.normalized()) > .999)
			for i in 2:
				var shoulder: Node3D = driver.get_meta("arms")[i]
				var palm := (shoulder.get_node("Hand") as Node3D).to_global(game.PALM_GRIP)
				# The imported mower faces local +Z, reversing the lateral axis.
				var grip := rim.to_global(Vector3.RIGHT * (-.156 if i else .156))
				assert(palm.distance_to(grip) < .005, "Mower palm left the steering rim")
				assert(shoulder.global_position.distance_to(palm) < .74 * driver.scale.y)
	game.play_as_alma = original
	game._apply_player_appearance()
	game._refresh_ui()

	return true

func check_wheel_clearance() -> void:
	var model := preload("res://vehicles/ride_on_mower.glb").instantiate()
	var tyres := model.find_children("All terrain tire*", "MeshInstance3D", true, false)
	var guards := model.find_children("Wheel arch*", "MeshInstance3D", true, false)
	assert(tyres.size() == 4 and guards.size() == 2)
	var volumes := PackedFloat64Array()
	for guard: MeshInstance3D in guards:
		var triangles := guard.mesh.get_faces()
		var volume := 0.0
		for i in range(0, triangles.size(), 3):
			volume += triangles[i].dot(triangles[i + 1].cross(triangles[i + 2])) / 6.0
		volumes.append(volume)
	# Mirroring the guard must preserve winding for backface culling.
	assert(absf(volumes[0]) > .009 and absf(volumes[0] - volumes[1]) < .0001)
	for tyre: MeshInstance3D in tyres:
		var wheel := tyre.transform * tyre.get_aabb()
		var centre := Vector2(wheel.get_center().y, wheel.get_center().z)
		var radius := maxf(wheel.size.y, wheel.size.z) * .5
		for board: MeshInstance3D in model.find_children("Footboard*", "MeshInstance3D", true, false):
			assert(not wheel.grow(.01).intersects(board.transform * board.get_aabb()))
		# Check the full swept tread circle even between the guard stations.
		for guard: MeshInstance3D in guards:
			var faces: PackedVector3Array = guard.transform * guard.mesh.get_faces()
			for i in faces.size():
				var a := faces[i]
				var b := faces[i - 2 if i % 3 == 2 else i + 1]
				var closest := Geometry2D.get_closest_point_to_segment(centre, Vector2(a.y, a.z), Vector2(b.y, b.z))
				assert(centre.distance_to(closest) > radius + .01)
	model.free()

func check_perimeter() -> void:
	check_wheel_clearance()
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.MOWER)
	game._start_game()
	for part_name in ["Wheel arch", "Engine bonnet", "Bonnet lid", "Seat cushion", "Seat back", "Cutting deck"]:
		var part := game.vehicle_model.find_child(part_name, true, false) as MeshInstance3D
		assert(part != null)
		var finish := part.mesh.surface_get_material(0) as StandardMaterial3D
		assert(finish and finish.metallic == 0.0 and finish.cull_mode == BaseMaterial3D.CULL_BACK)
		assert(finish.normal_enabled and finish.normal_texture and finish.roughness_texture)
		assert(not finish.detail_enabled and part.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_TEX_UV)
	if not check_rider_fit(game):
		quit(1)
		return
	game.weather.season_setting = 2
	game.weather.weather_setting = 1
	game.weather.tick(160)
	game.traffic_data.clear()
	game.ambulance.position = Vector3(-26, 0, 55)
	game.ambulance.rotation.y = -PI * .5
	game.mouse_gas = true
	var meadow_start: Transform3D = game.ambulance.transform
	for frame in 95:
		game._drive(1.0 / 60.0)
		game.vehicle_audio.update(game, 1.0 / 60.0)
	var cut: AudioStreamPlayer3D = game.vehicle_audio.mower_cut
	assert(is_instance_valid(cut) and cut.playing)
	assert(cut.global_position.is_equal_approx(game.ambulance.to_global(Vector3(0, 0, -1.04))))
	game.vehicle_audio._update_mower(game, false, 0)
	game.vehicle_audio.mower_contact(game)
	game.vehicle_audio._update_mower(game, true, .5)
	assert(cut.playing)
	game.vehicle_audio._update_mower(game, true, .5)
	assert(not cut.playing)
	game.vehicle_audio.mower_contact(game)
	game.vehicle_audio._update_mower(game, true, .016)
	assert(cut.playing)
	game.paused = true
	game.vehicle_audio.update(game, 0)
	assert(not cut.playing)
	game.paused = false
	game.ambulance.transform = meadow_start
	game.speed = 0
	for frame in 60:
		game._drive(1.0 / 60.0)
		game.vehicle_audio.update(game, 1.0 / 60.0)
		assert(not cut.playing)
	game.mouse_gas = false
	game.ground_work.update(.1, game.weather.snow)
	game._update_meadow_sign()
	if game.ground_work.meadow_pixels < 20 or game.meadow_sign.text == game.tr("Picnic meadow · %d%%") % 0:
		printerr("Driving across the picnic meadow did not cut grass or update its sign")
		quit(1)
		return
	var mown_meadow: PackedByteArray = game.ground_work.save_meadow()
	var mown_pixels: int = game.ground_work.meadow_pixels
	var previous_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	game._update_meadow_sign()
	var english: String = game.meadow_sign.text
	TranslationServer.set_locale("sv")
	game._update_meadow_sign()
	if game.meadow_sign.text == english or not game.meadow_sign.text.begins_with(game.tr("Picnic meadow · %d%%").get_slice("%", 0)):
		printerr("The meadow sign must change language without another cut")
		quit(1)
		return
	TranslationServer.set_locale(previous_locale)
	for practice in [false, true]:
		game.practice_active = practice
		var bounds: Rect2 = game.PRACTICE_YARD if practice else game.CITY_INTERIOR
		for outward: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN, Vector2(-1,-1), Vector2(-1,1), Vector2(1,-1), Vector2(1,1)]:
			for reverse in [false, true]:
				var facing := -outward if reverse else outward
				game.ambulance.rotation = Vector3(0, atan2(-facing.x, -facing.y), 0)
				var extent: Vector2 = game._player_extent()
				var limit := bounds.get_center() + outward * (bounds.size * .5 - extent)
				var start := limit - outward * .18
				game.ambulance.position = Vector3(start.x, game._surface_height(start.x, start.y), start.y)
				game.speed = -2.0 if reverse else 2.0
				game.mouse_gas = not reverse
				game.mouse_brake = reverse
				for frame in 20:
					game._drive(.025)
					var pos: Vector3 = game.ambulance.position
					var gap := (limit - Vector2(pos.x,pos.z)) * outward
					if minf(gap.x, gap.y) < -.001:
						printerr("Mower crossed perimeter: ", bounds, outward, reverse, gap)
						quit(1)
						return
				var end: Vector3 = game.ambulance.position
				if Vector2(end.x,end.z).distance_to(limit) > .02 or absf(game.speed) > .05:
					printerr("Mower did not reach and stop at perimeter: ",outward,reverse,end,limit,game.speed)
					quit(1)
					return
			# Face the first-choice exit toward the nearest edge or corner.
			game.ambulance.rotation.y = atan2(-outward.y, outward.x)
			var side_extent: Vector2 = game._player_extent()
			var parking_spot := bounds.get_center() + outward * (bounds.size * .5 - side_extent)
			game.ambulance.position = Vector3(parking_spot.x, game._surface_height(parking_spot.x, parking_spot.y), parking_spot.y)
			game.speed = 0
			game._change_seat()
			var foot: Vector3 = game.walker.position
			var straight_edge := outward.x == 0 or outward.y == 0
			var stepped_outward := outward.dot(Vector2(foot.x,foot.z)-parking_spot) >= 0
			if (straight_edge and stepped_outward) or not game.walker.visible or not bounds.grow(-.25).has_point(Vector2(foot.x,foot.z)) or not game._on_foot_clear(foot):
				printerr("No safe exit from mower: ",bounds,outward,foot)
				quit(1)
				return
			game._change_seat()
			if game.walker.visible or game.vehicle_index != game.MOWER:
				printerr("Could not get back onto the mower")
				quit(1)
				return
	# A misplaced mower must return to the area selected for that saved game.
	for practice in [false, true]:
		game.practice_active = practice
		game.ambulance.position = Vector3.ZERO if practice else game.PRACTICE_START
		game._recover_position()
		var safe_bounds: Rect2 = game.PRACTICE_YARD if practice else game.CITY_INTERIOR
		var recovered: Vector3 = game.ambulance.position
		if not safe_bounds.has_point(Vector2(recovered.x, recovered.z)):
			printerr("Recovery sent the mower to the wrong area: ", recovered)
			quit(1)
			return
		game.ambulance.position = Vector3.ZERO if practice else game.PRACTICE_START
		game._save_checkpoint()
		game.free()
		game = load("res://main.tscn").instantiate()
		root.add_child(game)
		game._resume_road_checkpoint()
		var bounds: Rect2 = game.PRACTICE_YARD if practice else game.CITY_INTERIOR
		if not practice and (game.ground_work.save_meadow() != mown_meadow or game.ground_work.meadow_pixels != mown_pixels):
			printerr("The city checkpoint did not restore the mown area and progress")
			quit(1)
			return
		if not practice:
			var density: int = game.ground_work.DENSITY
			var meadow: Rect2 = game.ground_work.PICNIC_MEADOW
			var width := int(meadow.size.x) * density
			for value in [1, 0]:
				var pixel := mown_meadow.find(value)
				if pixel < 0:
					printerr("The mowing checkpoint needs both cut and uncut grass")
					quit(1)
					return
				var offset := Vector2(pixel % width + .5, floori(float(pixel) / width) + .5) / density
				var point := meadow.position + offset
				var pose := Transform3D(Basis.IDENTITY, Vector3(point.x, 0, point.y))
				game.ground_work.sweep(pose, pose, Vector3.ZERO, Vector3.ZERO, true)
				if game.ground_work.meadow_pixels != mown_pixels + (1 - value):
					printerr("Restored grass was counted twice or new grass was not counted")
					quit(1)
					return
		var restored: Vector3 = game.ambulance.position
		if game.practice_active != practice or game.vehicle_index != game.MOWER or not bounds.has_point(Vector2(restored.x, restored.z)):
			printerr("Misplaced mower resumed in the wrong play area: ", restored)
			quit(1)
			return
		game._change_seat()
		var edge := Vector3(bounds.position.x + .05, 0, bounds.get_center().y)
		game.walker.position = edge
		game._save_checkpoint()
		game.free()
		game = load("res://main.tscn").instantiate()
		root.add_child(game)
		game._resume_road_checkpoint()
		var feet: Vector3 = game.walker.position
		if not game.walker.visible or not bounds.grow(-.25).has_point(Vector2(feet.x, feet.z)) or not game._on_foot_clear(feet):
			printerr("Walking checkpoint left the player against the perimeter: ", feet)
			quit(1)
			return
		if not practice:
			game.free()
			game = load("res://main.tscn").instantiate()
			root.add_child(game)
			game._on_vehicle_selected(game.MOWER)
			game._start_game()
	game.ground_work.restore_meadow(mown_meadow)
	game._start_game()
	if game.ground_work.meadow_pixels != 0 or game.meadow_sign.text != game.tr("Picnic meadow · %d%%") % 0:
		printerr("Starting a new trip inherited mowing progress from a previous trip")
		quit(1)
		return
	var nearly_mown := mown_meadow.duplicate()
	nearly_mown.fill(1)
	nearly_mown[0] = 0
	game.ground_work.restore_meadow(nearly_mown)
	game._update_meadow_sign()
	if game.meadow_sign.text != game.tr("Picnic meadow · %d%%") % 99:
		printerr("The meadow announced completion before the final patch was cut")
		quit(1)
		return
	var first_patch: Vector2 = game.ground_work.PICNIC_MEADOW.position + Vector2.ONE / (2.0 * game.ground_work.DENSITY)
	var final_cut := Transform3D(Basis.IDENTITY, Vector3(first_patch.x, 0, first_patch.y))
	game.ground_work.sweep(final_cut, final_cut, Vector3.ZERO, Vector3.ZERO, true)
	game._update_meadow_sign()
	if game.ground_work.meadow_pixels != nearly_mown.size() or game.meadow_sign.text != game.tr("Ready for a picnic!"):
		printerr("Cutting the final patch did not complete the picnic meadow")
		quit(1)
		return
	game._start_game()
	game.weather.season_setting = 2
	game.weather.weather_setting = 1
	game.weather.tick(160)
	game.traffic_data.clear()
	game._refresh_ui()
	assert(game.phone.current_job == game.MOWING_JOB and not game.phone.take_job.visible)
	assert(game.route_arrows[0].visible)
	var previous_snow: float = game.weather.snow
	game.weather.snow = .12
	game._refresh_status()
	assert(game.phone.current_job.is_empty() and not game.route_arrows[0].visible)
	game.weather.snow = previous_snow
	game._refresh_status()
	assert(game.phone.current_job == game.MOWING_JOB and game.route_arrows[0].visible)

	var starting_coins: int = game.wallet
	var starting_receipts: int = game.phone.delivery_receipts.count("Ready for a picnic!")
	var meadow: Rect2 = game.ground_work.PICNIC_MEADOW
	for strip in 7:
		var along_edge := strip == 6
		game.ambulance.rotation.y = PI if along_edge else -PI * .5
		game.ambulance.position = Vector3(meadow.end.x - .5, 0, meadow.position.y - 1.5) if along_edge \
			else Vector3(meadow.position.x - 1.5, 0, meadow.position.y + strip + .5)
		game.speed = 0.0
		Input.action_press("ui_up", .5)
		for frame in 360:
			game._drive(1.0 / 60.0)
			if (game.ambulance.position.z >= meadow.end.y if along_edge else game.ambulance.position.x >= meadow.end.x):
				break
		Input.action_release("ui_up")
	game._update_meadow_sign()
	if game.ground_work.meadow_pixels != nearly_mown.size() or game.meadow_sign.text != game.tr("Ready for a picnic!"):
		printerr("The passes across the meadow and along its eastern edge did not finish: ", game.meadow_sign.text)
		quit(1)
		return
	assert(game.wallet == starting_coins + 15)
	assert(game.phone.delivery_receipts.count("Ready for a picnic!") == starting_receipts + 1)
	assert(game.phone.current_job.is_empty())
	assert(game.road_checkpoint.get("mown_meadow", PackedByteArray()).count(1) >= nearly_mown.size() * game.MOWING_GOAL)
	print("The mower completed the meadow in seven driving passes and stayed inside both play areas.")
	game._finish_quit(false)
