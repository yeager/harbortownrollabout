extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var completed := PackedStringArray()
	for vehicle in game.VEHICLE_NAMES_ALL.size():
		game.mode = "menu"
		game._on_vehicle_selected(vehicle)
		if vehicle in game.MARKED_WORK_JOBS + [game.TAXI, game.BUS, game.RECOVERY, game.VACUUM_TRUCK] \
				or (vehicle != game.PETERBILD and game._vehicle_tasks() != game.DELIVERY_TASKS):
			continue
		game.start_button.pressed.emit()
		var sports_car: bool = vehicle in [game.PORSCHE, game.GULLWING, game.AVENTARO, game.TURBO_86]
		if sports_car and not is_equal_approx(game._road_top_speed() * 3.6, 90.0):
			printerr("The sports car lost its free-exploration speed")
			quit(1)
			return
		if vehicle in game.ACTIVITY_ONLY_ROAD_JOBS:
			assert(not game.phone.take_job.visible)
			match vehicle:
				game.ROAD_MILL: assert(game.phone.current_job == game.MILLING_JOB)
				game.MOWER: assert(game.phone.current_job == game.MOWING_JOB or game.weather.snow >= .12)
				game.WHEEL_LOADER: assert(game.phone.current_job == game.LOADER_GRAVEL_LOAD)
				game.BULLDOZER: assert(game.phone.current_job == (game.DOZER_SNOW_JOB if game._dozer_snow_job_available() else ""))
				_: assert(game.phone.town_activity.visible)
			game.phone.take_job.pressed.emit()
			assert(game.free_drive, "A generic parcel job started for a vehicle with its own activity.")
			if vehicle == game.BUCKET_TRUCK:
				# The crane activity already owned this vehicle's dispatch.
				continue
			# Continue to cover the existing route for checkpoints made before the offer was removed.
			game.free_drive = false
			game._update_mission_marker()
			game._update_route_arrows()
			game._refresh_ui()
		else:
			if not game.phone.take_job.visible:
				printerr("No parcel job offered for ", game.VEHICLE_NAMES_ALL[vehicle])
				quit(1)
				return
			game.phone.open_button.pressed.emit()
			game.phone.take_job.pressed.emit()
		if sports_car and not is_equal_approx(game._road_top_speed() * 3.6, 30.0):
			printerr("The sports car did not slow for its parcel job in gentle driving mode")
			quit(1)
			return
		if vehicle in game.ARTICULATED_VEHICLES:
			var start: Vector3 = game.ambulance.position
			var first_arrow: Node3D = game.route_arrows[0]
			if not first_arrow.visible or first_arrow.position.x <= start.x \
					or not game.navigator.cached_wide_turns or not is_equal_approx(game.navigator.cached_left_turn_radius, 9.0):
				printerr("The first parcel arrow must lead the aligned trailer east along the avenue")
				quit(1)
				return
			var trailer: Node3D = game.semitrailer.hitch
			var trailer_bounds: AABB = trailer.global_transform * game.semitrailer.local_bounds
			var camera: Camera3D = game.camera
			var first_marker: Vector3 = first_arrow.global_position
			if camera.global_position.y <= trailer_bounds.end.y or camera.is_position_behind(first_marker) \
					or not root.get_visible_rect().has_point(camera.unproject_position(first_marker)):
				printerr("The cab camera hid the first arrow behind the trailer")
				quit(1)
				return

			Input.action_press("ui_up")
			for frame in 150:
				game._drive(1.0 / 60.0)
			Input.action_release("ui_up")
			if game.ambulance.position.x < start.x + 3.0:
				printerr("The coupled vehicle could not start its eastbound parcel run: ", game.VEHICLE_NAMES_ALL[vehicle], " from ", start, " to ", game.ambulance.position)
				quit(1)
				return
			game.speed = 0.0

		if vehicle == game.LADDER_TRUCK:
			var first_arrow: Node3D = game.route_arrows[0]
			if not first_arrow.visible or absf(first_arrow.position.x - game.STATION_LADDER_BAY.x) > .3 \
					or first_arrow.position.z >= game.ambulance.position.z:
				printerr("Ladder truck parcel guidance did not lead straight out of its bay")
				quit(1)
				return
			var approach := Vector2(30, 2.35)
			var clinic := Vector2(0, -25)
			var short_turn: PackedVector2Array = game.navigator.path(approach, clinic, Vector2.RIGHT)
			var long_turn: PackedVector2Array = game.navigator.path(approach, clinic, Vector2.RIGHT, true, Vector2.ZERO, 6.5)
			if long_turn.size() < 3 or short_turn.size() < 3 or long_turn[1].x >= short_turn[1].x - 2.5:
				printerr("Ladder truck guidance did not start its left turn before the short-car turn")
				quit(1)
				return
			game.ambulance.position = Vector3(game.STATION_LADDER_BAY.x, -.012, 10.57)
			var approaching: Dictionary = game.walker_data.filter(
				func(item: Dictionary) -> bool: return item.actor.name == &"ParkVisitor")[0]
			var resident: Node3D = approaching.actor
			resident.position = Vector3(game.ambulance.position.x - game.player_half_size.x - .4, -.02, 6.42)
			var resident_start: float = resident.position.x
			resident.rotation.y = -PI * .5
			approaching.direction = 1.0
			for frame in 75:
				game._update_pedestrians(1.0 / 30.0)
			if resident.position.x >= resident_start - .25:
				printerr("A pedestrian trapped at the ladder bay could not step away from the stopped truck")
				quit(1)
				return
		if vehicle == game.ROAD_MILL:
			var first_arrow: Node3D = game.route_arrows[0]
			var pickup: Vector3 = game._mission_destination()
			if not first_arrow.visible or first_arrow.position.z >= game.ambulance.position.z - 1.0 or pickup.z >= 0.0:
				printerr("Road mill guidance did not lead out of the yard to the westbound square stop")
				quit(1)
				return
		if vehicle == game.MONSTER_TRUCK:
			var first_arrow: Node3D = game.route_arrows[0]
			if not first_arrow.visible or first_arrow.position.x <= game.ambulance.position.x \
					or absf(first_arrow.position.z - game.ambulance.position.z) > .3:
				printerr("Monster truck guidance did not follow the course toward the exit")
				quit(1)
				return
		if vehicle == game.BULLDOZER:
			var first_arrow: Node3D = game.route_arrows[0]
			var toward_gate: Vector2 = game.BULLDOZER_BAY.direction_to(game.BULLDOZER_YARD_EXIT)
			var forward: Vector3 = -game.ambulance.basis.z
			var arrow_offset: Vector3 = first_arrow.position - game.ambulance.position
			if not first_arrow.visible or Vector2(forward.x, forward.z).dot(toward_gate) < .99 \
					or Vector2(arrow_offset.x, arrow_offset.z).normalized().dot(toward_gate) < .99:
				printerr("The bulldozer and its first arrow did not face the open gate")
				quit(1)
				return
			Input.action_press("ui_up")
			for frame in 220:
				game._drive(1.0 / 30.0)
				if game.ambulance.position.z < game.BULLDOZER_YARD_EXIT.y - 2.0:
					break
			Input.action_release("ui_up")
			if game.ambulance.position.z >= game.BULLDOZER_YARD_EXIT.y - 2.0:
				printerr("The bulldozer could not drive forward through the open gate")
				quit(1)
				return
			var approach := Vector2(-253, 41.54)
			var bypass: PackedVector2Array = game._bulldozer_departure_path(approach)
			game.ambulance.position = Vector3(approach.x, game._surface_height(approach.x, approach.y), approach.y)
			game.ambulance.rotation.y = -PI * .5
			game.speed = 0.0
			Input.action_press("ui_up")
			for frame in 340:
				game._drive(1.0 / 30.0)
				if game.ambulance.position.x >= bypass[1].x:
					break
			Input.action_release("ui_up")
			if game.ambulance.position.x < bypass[1].x:
				printerr("The bulldozer could not clear the tram platform beside the yard")
				quit(1)
				return
			game.ambulance.position = Vector3(-50, game._surface_height(-50, 36.75), 36.75)
			game.speed = 0.0
			game._update_route_arrows()
			if not first_arrow.visible or absf(first_arrow.position.z - 36.75) > .05:
				printerr("The bulldozer's arrival arrows did not keep clear of the Station Avenue signal")
				quit(1)
				return
			Input.action_press("ui_up")
			for frame in 520:
				game._update_traffic_signals(1.0 / 30.0)
				game._drive(1.0 / 30.0)
				if game.ambulance.position.x >= -36.0:
					break
			Input.action_release("ui_up")
			if game.ambulance.position.x < -36.0:
				printerr("The bulldozer did not clear the Station Avenue signal")
				quit(1)
				return
			game.ambulance.position = Vector3(-5, game._surface_height(-5, 37.35), 37.35)
			game._update_route_arrows()
			var square_stop: Vector3 = game._mission_destination()
			if not game.route_arrows[1].visible or absf(game.route_arrows[1].position.z - 37.35) > .05 \
					or square_stop.z >= 0.0:
				printerr("The bulldozer's square route did not stay on Station Avenue and use the westbound stop")
				quit(1)
				return
		var before: int = game.wallet
		var receipts: int = game.phone.delivery_receipts.size()
		for leg in game.TARGETS.size():
			if vehicle == game.PETERBILD:
				assert(game.phone.current_job == game.PETERBILD_FREIGHT_TASKS[leg])
				assert(is_equal_approx(game._vehicle_payload(), game.PETERBILD_FREIGHT_MASS[leg]))
			if vehicle == game.BULLDOZER and leg == 2:
				game.ambulance.position = Vector3(82, game._surface_height(82, -46.25), -46.25)
				game.ambulance.rotation.y = -PI * .5
				game._update_route_arrows()
				if not game.route_arrows[0].visible or absf(game.route_arrows[0].position.z + 46.25) > .05:
					printerr("The bulldozer's bridge arrows did not keep clear of the signal")
					quit(1)
					return
			if vehicle == game.MONSTER_TRUCK and leg == 1:
				game.ambulance.position = Vector3(42, game._surface_height(42, -49.45), -49.45)
				game.ambulance.rotation.y = PI * .5
				game._update_route_arrows()
				if not game.route_arrows[0].visible or absf(game.route_arrows[0].position.z + 49.45) > .05:
					printerr("Monster truck guidance did not leave space at the Workshop Street posts")
					quit(1)
					return
				game.speed = 0.0
				Input.action_press("ui_up")
				for frame in 300:
					game._drive(1.0 / 30.0)
					if game.ambulance.position.x < 9.0:
						break
				Input.action_release("ui_up")
				if game.ambulance.position.x >= 9.0:
					printerr("Monster truck could not drive past the Workshop Street posts")
					quit(1)
					return
			var destination: Vector3 = game._mission_destination()
			if not game.mission_marker.visible or game.phone.current_job != game._vehicle_tasks()[leg]:
				printerr("Missing delivery guidance for ", game.VEHICLE_NAMES_ALL[vehicle], " leg ", leg)
				quit(1)
				return
			if not game.route_arrows.any(func(arrow: Node3D) -> bool: return arrow.visible):
				printerr("No route arrows led to the next parcel stop for ", game.VEHICLE_NAMES_ALL[vehicle])
				quit(1)
				return
			game.ambulance.position = destination
			game.speed = 0.0
			game.parcel_audio.stop()
			game._update_arrival(game.HELP_DURATION + .05)
			if game._vehicle_tasks() == game.DELIVERY_TASKS:
				assert(game.parcel_audio.playing)
				assert(game.parcel_audio.stream.resource_path == ("res://audio/parcel_load.wav" if leg == 0 else "res://audio/parcel_drop.wav"))
			else:
				assert(not game.parcel_audio.playing)
			if game.mission_index != leg + 1 or game.wallet != before + 10 * (leg + 1):
				printerr("Parking at the marker did not complete the leg for ", game.VEHICLE_NAMES_ALL[vehicle])
				quit(1)
				return
		if game.mode != "complete" or game.phone.delivery_receipts.size() != receipts + game.TARGETS.size():
			printerr("The completed route lost its result or receipts for ", game.VEHICLE_NAMES_ALL[vehicle])
			quit(1)
			return
		if vehicle == game.PETERBILD:
			assert(is_zero_approx(game._vehicle_payload()))
			assert(Array(game.phone.delivery_receipts.slice(receipts)) == game.phone.TRAILER_FREIGHT_RECEIPTS)
		game._update_arrival(game.HELP_DURATION + .05)
		if game.wallet != before + 10 * game.TARGETS.size() \
				or game.phone.delivery_receipts.size() != receipts + game.TARGETS.size():
			printerr("Remaining at the final stop paid or recorded the parcel twice for ", game.VEHICLE_NAMES_ALL[vehicle])
			quit(1)
			return
		completed.append(game.VEHICLE_NAMES_ALL[vehicle])
	print("All delivery steps completed by parking in gentle driving mode for ", completed.size(), " vehicles: ", ", ".join(completed))
	quit()
