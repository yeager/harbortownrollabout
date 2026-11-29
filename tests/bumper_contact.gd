extends SceneTree

func _initialize() -> void:
	call_deferred("check_contact")

func check_contact() -> void:
	var mass := preload("res://vehicles/mass.gd")
	var light := mass.contact_speeds(8,0,Vector3.RIGHT,Vector3.RIGHT,Vector3.RIGHT,1000,4000)
	var heavy := mass.contact_speeds(8,0,Vector3.RIGHT,Vector3.RIGHT,Vector3.RIGHT,4000,1000)
	var approaching := mass.contact_speeds(8,3,Vector3.RIGHT,Vector3.LEFT,Vector3.RIGHT,1000,4000)
	var separating := mass.contact_speeds(2,5,Vector3.RIGHT,Vector3.RIGHT,Vector3.RIGHT,1000,4000)
	if light.x >= heavy.x or light.y >= heavy.y or approaching.x >= light.x or separating != Vector2(2,5):
		printerr("Vehicle masses or direction ignored during contact")
		quit(1)
		return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for model: String in game.VEHICLE_SCENES_ALL:
		var kg: float = mass.KG.get(model.get_file().get_basename(), 0)
		if kg <= 0 or mass.road_response(kg, 75.0) >= mass.road_response(kg):
			printerr("Missing or ineffective mass for ", model)
			quit(1)
			return
	game._on_vehicle_selected(game.RECOVERY)
	game.ambulance.rotation.y = PI / 4
	var post_size := Vector3(.12, 2, .12)
	for side in [-1, 1]:
		for touches in [false, true]:
			var offset: float = game.player_half_size.x + (-.03 if touches else .30)
			var post_center: Vector3 = game.ambulance.to_global(Vector3(side * offset, 0, 0))
			var post := AABB(post_center - post_size * .5, post_size)
			var depth: float = game._vehicle_overlap_depth(post, game._player_extent(), game.ambulance.basis)
			if (depth > 0) != touches:
				printerr("Turned tow truck misclassified a post beside its body")
				quit(1)
				return
	game._on_vehicle_selected(0) # Ambulance for the driving and braking checks.
	game._start_game()
	game.allow_crashes = true
	var other: Dictionary = game.traffic_data.front()
	game.traffic_data.clear()
	game.traffic_data.append(other)
	game.ambulance.rotation.y = -PI / 2
	game.ambulance.position = Vector3(-200, game._surface_height(-200, 0), 0)
	var transferred := false
	var start: Vector3 = game.ambulance.position
	var clearance: float = game._player_extent().x + other.length
	other.actor.rotation.y = -PI/2
	other.speed = 0.0
	other.actor.position = start + Vector3.RIGHT * (clearance + 1.0)
	game.mouse_gas = true
	game.speed = 8.0
	for frame in 30:
		game._drive(1.0 / 60.0)
		if other.speed > 0:
			var gap: float = other.actor.position.x - game.ambulance.position.x - clearance
			if gap >= -.001 and gap <= .03:
				transferred = other.speed > game.speed and game.speed < 8.0
			break
	if not transferred:
		printerr("Expected a bumper impact at contact distance")
		quit(1)
		return

	game.allow_crashes = false
	game.mouse_gas = false
	for direction in [1,-1]:
		game.ambulance.position = start
		game.speed = 0
		other.actor.position = start + Vector3.RIGHT * direction * (clearance + 1.0)
		var action := "ui_up" if direction == 1 else "ui_down"
		Input.action_press(action)
		for frame in 180:
			game._drive(1.0 / 60.0)
			var gap: float = (other.actor.position.x-game.ambulance.position.x)*direction-clearance
			if gap < .30 or game.speed*direction < 0:
				printerr("Assisted driving crossed the safety margin or rebounded")
				quit(1)
				return
		Input.action_release(action)
		var final_gap: float = absf(other.actor.position.x-game.ambulance.position.x)-clearance
		if absf(game.speed) > .01 or final_gap > .45:
			printerr("Assisted driving failed to approach and stop")
			quit(1)
			return
	# Start slightly inside the contact margin and reverse away from each obstacle.
	game.allow_crashes = true
	other.actor.position = start + Vector3.RIGHT * (clearance - .05)
	if not drive_clear(game, start):
		printerr("Could not reverse away from another vehicle")
		quit(1)
		return
	game.traffic_data.clear()
	var parked_car: Node3D = game.parked_cars[game.TAXI]
	var saved_pose := parked_car.transform
	parked_car.rotation.y = -PI / 2.0
	parked_car.position = start
	var parked_bounds: AABB = game._parked_bounds(game.TAXI)
	parked_car.position.x += start.x + game.front_reach - .05 - parked_bounds.position.x
	if game.deck_short_parking_view:
		game.camera.global_position = parked_car.global_position + Vector3.BACK * 82.0
		game._update_parked_render_distance()
		if not game.culled_parked_layers.has(parked_car):
			printerr("The test needs the parked car beyond the Deck graphics range")
			quit(1)
			return
	if not drive_clear(game, start):
		printerr("Could not reverse away from a parked car")
		quit(1)
		return
	parked_car.transform = saved_pose
	for crashes in [true, false]:
		game.allow_crashes = crashes
		var front_barrier := AABB(start + Vector3(game.front_reach - .05, -.2, -1.2), Vector3(.3, .8, 2.4))
		game.roadside_solids.append(front_barrier)
		if not drive_clear(game, start):
			printerr("Could not reverse away from a low parking barrier with collisions enabled: ", crashes)
			quit(1)
			return
		game.roadside_solids.pop_back()
		var rear_barrier := AABB(start + Vector3(-game.rear_reach - .25, -.2, -1.2), Vector3(.3, .8, 2.4))
		game.roadside_solids.append(rear_barrier)
		if not drive_clear(game, start, false):
			printerr("Could not pull forward away from a low parking barrier with collisions enabled: ", crashes)
			quit(1)
			return
		game.roadside_solids.pop_back()
	for owner in [game.shoe_owner, game.cat_owner]:
		var original: Vector3 = owner.position
		owner.position = start + Vector3.RIGHT * 6
		for crashes in [true, false]:
			game.allow_crashes = crashes
			game.ambulance.position = start
			game.speed = 3
			game.mouse_gas = true
			for frame in 180:
				game._drive(1.0 / 60.0)
			var gap: float = owner.position.x - game.ambulance.position.x - game.front_reach
			if gap < .6 or gap > .8 or absf(game.speed) > .01:
				printerr("Vehicle failed to stop for ", owner.name, " with gap ", gap)
				quit(1)
				return
		owner.position = original
	game.mouse_gas = false
	game.ambulance.rotation.y = 0.0
	# The north kerb along Main street is centred at z = -4.95.
	var curb_z: float = -4.84 + game.front_reach - .05
	var curb_start := Vector3(31.0, game._surface_height(31.0, curb_z), curb_z)
	if not drive_clear(game, curb_start):
		printerr("Could not reverse from the Main street kerb")
		quit(1)
		return
	print("Bumper contact and assisted forward and reverse stops passed.")
	game._finish_quit()


func drive_clear(game, start: Vector3, reverse := true) -> bool:
	game.ambulance.position = start
	game.speed = 0.0
	var action := "ui_down" if reverse else "ui_up"
	var direction: Vector3 = game.ambulance.basis.z if reverse else -game.ambulance.basis.z
	Input.action_press(action)
	for frame in 90:
		game._drive(1.0 / 60.0)
	Input.action_release(action)
	return (game.ambulance.position - start).dot(direction) > 1.0
