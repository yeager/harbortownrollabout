extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	if not game.allow_red_lights or not game.allow_crashes:
		fail("Fresh driving defaults must permit red-light warnings and collisions")
		return
	game.sound_on = false
	game.lights_on = false
	var lights = game.street_signals
	var train = game.tram
	if not check_platform_lanes(train):
		return
	if not check_recorded_rolling_sound(game, train):
		return
	if not check_approach_warning(lights, train):
		return
	if not check_road_rail_separation(lights):
		return
	var eastern_zebra := Vector3(lights.CENTRAL_BOULEVARD_CROSSINGS[1], 0, 0)
	var eastern_lamp: SpotLight3D
	for lamp: SpotLight3D in lights.find_children("*", "SpotLight3D", true, false):
		var aim := -lamp.global_basis.z.normalized()
		if aim.dot(lamp.global_position.direction_to(eastern_zebra)) > .999:
			eastern_lamp = lamp
			break
	if eastern_lamp == null or eastern_lamp.global_position.distance_to(eastern_zebra) >= eastern_lamp.spot_range:
		fail("The eastern zebra needs a lamp aimed at the crossing")
		return
	for night in [false, true, false]:
		game.time_mode = 1 if night else 0
		game._update_daylight(0)
		if eastern_lamp.visible != night or (eastern_lamp.light_energy > 0) != night:
			fail("Eastern zebra lighting did not follow the day cycle")
			return
	var street_zebras: Array[Vector3] = [lights.SHOP_CROSSING]
	for center: Vector3 in lights.EAST_CROSSINGS:
		street_zebras.append(center)
	for center: Vector3 in street_zebras:
		for heading: Vector3 in [Vector3.RIGHT, Vector3.LEFT]:
			var stop_line := center - heading * 3.0 + heading.cross(Vector3.UP) * 1.85
			var from := stop_line - heading * 5.0
			for stage in 6:
				lights.phase = stage
				var expected_gap := INF if stage == 0 else 3.0
				if lights._central_clearance(from, heading, 2.0) != expected_gap:
					fail("Street zebra stop line at %s disagreed with vehicle phase %d" % [center, stage])
					return
				var expected_red_gap := INF if stage <= 1 else 3.0
				if lights._central_clearance(from, heading, 2.0, true) != expected_red_gap:
					fail("Street zebra at %s mistook amber for red in phase %d" % [center, stage])
					return
		for side in [-1.0, 1.0]:
			var curb: Vector3 = center + Vector3.BACK * side * 4.1
			for stage in 6:
				lights.phase = stage
				if lights.pedestrian_may_enter(curb, curb - Vector3.BACK * side * .2) != (stage == 3):
					fail("Street zebra at %s disagreed with pedestrian phase %d" % [center, stage])
					return
				var inside: Vector3 = center + Vector3.BACK * side * 3.8
				if not lights.pedestrian_may_enter(inside, center - Vector3.BACK * side * 4.2):
					fail("A pedestrian already on the street zebra at %s could not finish in phase %d" % [center, stage])
					return
	print("Four street zebras checked in both directions through all six street phases.")
	var approach := Vector3(.8660254,0,.5)
	var stop_point := Vector3(-lights.BOULEVARD_STOP_DISTANCE,0,1.85)
	lights.phase = 3
	if not is_equal_approx(lights.red_clearance(stop_point-approach*5,approach,2,true),3.0):
		fail("Angled approach missed the red stop line")
		return
	if lights.red_clearance(stop_point+Vector3.BACK*8-approach*5,approach,2,true) < INF:
		fail("Stop line extended beyond the crossing")
		return
	var east_stop := Vector3(lights.BOULEVARD_STOP_DISTANCE,0,-1.85)
	if not is_equal_approx(lights.red_clearance(east_stop + Vector3.RIGHT * 5, Vector3.LEFT, 2, true), 3.0):
		fail("Approach from the east did not stop before the new crosswalk")
		return
	# Amber requests braking, but crossing the line is only a red-light
	# violation once the red lens is lit.
	var transition_times := [0.0, 6.0, 7.0, 8.0, 14.0, 15.0, 16.0]
	var east_west_lens := [2, 1, 0, 0, 0, 0, 2]
	var north_south_lens := [0, 0, 0, 2, 1, 0, 0]
	for stage in transition_times.size():
		lights.elapsed = transition_times[stage]
		lights.advance(0)
		for head in lights.heads:
			if not head.has("lamps"): continue
			var expected: int = east_west_lens[stage] if head.east_west else north_south_lens[stage]
			for lens in 3:
				if head.lamps[lens].visible != (lens == expected):
					fail("Wrong vehicle lens at %.1f seconds, east-west: %s" % [transition_times[stage], head.east_west])
					return
	lights.elapsed = 6.5
	lights.advance(0)
	var before_line := stop_point - approach*5
	if not is_equal_approx(lights.red_clearance(before_line,approach,2),3.0):
		fail("Amber did not request braking at the stop line")
		return
	if lights._central_clearance(before_line,approach,2,true) < INF:
		fail("Amber was counted as a red-light violation")
		return
	lights.elapsed = 0
	var saved_traffic: Array = game.traffic_data.duplicate()
	game.traffic_data.clear()
	var player_position: Vector3 = game.ambulance.position
	game.ambulance.hide()
	for zebra in lights.street_crosswalks:
		for side in [-1,1]:
			var axis: Vector3 = zebra.axis * side
			var curb: Vector3 = zebra.center + axis*(zebra.curb_distance+.1)
			lights.phase = (zebra.walk_phase+1)%6
			if lights.pedestrian_may_enter(curb,curb-axis*.2) or not lights.pedestrian_may_enter(curb-axis*.2,curb):
				fail("Pedestrian red must block entry and allow exit")
				return
			if not lights.pedestrian_may_enter(curb-axis*.2,curb-axis*.6):
				fail("Pedestrian already crossing stopped on red")
				return
			var lateral := axis.cross(Vector3.UP)
			var end := curb-axis*.4
			if lights.pedestrian_may_enter(curb+lateral*1.3,end+lateral*1.6):
				fail("Diagonal step crossed the marked curb on red")
				return
			if not lights.pedestrian_may_enter(curb+lateral*1.6,end+lateral*1.3):
				fail("Diagonal step outside the marked curb was blocked")
				return
			lights.phase = zebra.walk_phase
			if not lights.pedestrian_may_enter(curb,curb-axis*.2):
				fail("Pedestrian green must allow entry")
				return
	# Move a parked vehicle onto and off each crossing without advancing time.
	var crossing_car: Node3D = game.parked_cars[game.BUS]
	var saved_pose := crossing_car.transform
	var saved_visible := crossing_car.visible
	for zebra in lights.street_crosswalks:
		lights.elapsed = 1.0 if zebra.walk_phase == 0 else 9.0
		crossing_car.show()
		crossing_car.position = zebra.center
		lights.advance(0)
		if zebra.displayed_walk or lights._street_walk_green(zebra):
			fail("Parked vehicle on the crossing did not block the walk signal")
			return
		crossing_car.hide()
		lights.advance(0)
		if not zebra.displayed_walk:
			fail("Hidden parked vehicle kept the walk signal red")
			return
		crossing_car.transform = saved_pose
		crossing_car.visible = saved_visible
		lights.advance(0)
		if not zebra.displayed_walk or not lights._street_walk_green(zebra):
			fail("Parking bounds persisted after the vehicle returned home")
			return
	# Exercise the independent query at both ends of the parking list.
	var zone: AABB = lights.street_crosswalks[0].occupancy_zone
	for slot in [0, game.parked_cars.size() - 1]:
		var blocker: Node3D = game.parked_cars[slot]
		var home := blocker.transform
		var shown := blocker.visible
		blocker.transform = Transform3D(Basis(Vector3.UP, PI / 4), zone.get_center())
		blocker.show()
		if not lights._road_vehicle_in(zone):
			fail("Independent crossing check missed a rotated parked vehicle")
			return
		blocker.hide()
		if lights._road_vehicle_in(zone):
			fail("Independent crossing check kept a hidden parked vehicle")
			return
		blocker.transform = home
		blocker.visible = shown
	# The light update shares traffic bounds, but pedestrian entry must see
	# a vehicle that moved after the lights were updated.
	var moving_car := Node3D.new()
	game.add_child(moving_car)
	game.traffic_data.append({"actor": moving_car, "width": .9, "length": 2.2})
	for zebra in lights.street_crosswalks:
		lights.elapsed = 1.0 if zebra.walk_phase == 0 else 9.0
		moving_car.show()
		moving_car.rotation.y = PI / 4
		moving_car.position = zebra.center
		lights.advance(0)
		if zebra.displayed_walk:
			fail("Moving traffic on a crossing did not block the walk signal")
			return
		moving_car.hide()
		if not lights._street_walk_green(zebra):
			fail("Independent crossing check reused a hidden traffic vehicle")
			return
		lights.advance(0)
		if not zebra.displayed_walk:
			fail("Hidden traffic vehicle kept the walk signal red")
			return
		moving_car.show()
		if lights._street_walk_green(zebra):
			fail("Independent crossing check missed newly visible traffic")
			return
		moving_car.position += Vector3(20, 0, 20)
		lights.advance(0)
		if not zebra.displayed_walk:
			fail("Traffic bounds persisted after the vehicle moved away")
			return
	game.traffic_data.clear()
	moving_car.free()
	var street_zebra: Dictionary = lights.street_crosswalks[0]
	var across: Vector3 = street_zebra.axis
	var waiting_point: Vector3 = street_zebra.center + across * (street_zebra.curb_distance + .1)
	lights.elapsed = 9.0
	game.ambulance.position = street_zebra.center
	game.ambulance.show()
	lights.advance(0)
	if street_zebra.signals[0].figures[1].visible or lights.pedestrian_may_enter(waiting_point, waiting_point - across * .2):
		fail("Occupied street zebra released pedestrians")
		return
	game.ambulance.hide()
	lights.advance(0)
	if not street_zebra.signals[0].figures[1].visible or not lights.pedestrian_may_enter(waiting_point, waiting_point - across * .2):
		fail("Street zebra did not release pedestrians when the road cleared")
		return
	var neighbour: Node3D = game.crossing_pedestrian
	var neighbour_position := neighbour.position
	var neighbour_direction: float = game.crossing_direction
	var neighbour_wait: float = game.crossing_wait
	game.crossing_direction = 1.0
	game.crossing_wait = 0.0
	game.ambulance.position = Vector3(neighbour.position.x, 0, 0)
	game.ambulance.show()
	game._advance_crossing(.2)
	if not is_equal_approx(neighbour.position.z, neighbour_position.z):
		fail("Neighbour entered the zebra while a car was on it")
		return
	game.ambulance.hide()
	game._advance_crossing(.2)
	if neighbour.position.z <= neighbour_position.z + .1:
		fail("Neighbour stayed on the curb after the zebra cleared")
		return
	neighbour.position = neighbour_position
	game.crossing_direction = neighbour_direction
	game.crossing_wait = neighbour_wait
	print("The central crossing neighbour waited for a car and resumed once it left.")
	game.ambulance.position = player_position
	game.ambulance.show()
	game.traffic_data.assign(saved_traffic)
	lights.elapsed = 0
	lights.advance(0)
	# Sample two cycles so a red interval crossing the timer wrap is measured too.
	var red_seconds := [0.0, 0.0]
	var longest_red := [0.0, 0.0]
	for tick in 320:
		lights.advance(.1)
		for direction in 2:
			if lights.heads[direction].lamps[0].visible:
				red_seconds[direction] += .1
				longest_red[direction] = maxf(longest_red[direction], red_seconds[direction])
			else:
				red_seconds[direction] = 0.0
	for seconds: float in longest_red:
		if seconds <= 0.0 or seconds > 10.001:
			fail("Unexpected red-light duration: %f seconds" % seconds)
			return
	print("Longest central red per direction: ", longest_red)
	if lights.tram_crossings.size()!=6:
		fail("Missing crossing signals")
		return
	if not check_wide_signs(game) or not check_sign_verges(game) or not check_tram_asphalt(game, train):
		return
	for c in lights.tram_crossings:
		if c.rail.size() != 2:
			fail("Each crossing must have a separate head for each track")
			return
		if c.warning_signs.size() != c.side.size():
			fail("A road approach across the tracks is missing its tram warning sign")
			return
		for i in c.side.size():
			var sign: Node3D = c.warning_signs[i]
			var signal_mast: Node3D = c.side[i].mast
			if sign.get_parent() == signal_mast or absf((sign.global_position-c.center).dot(signal_mast.global_basis.x)) < 7.9:
				fail("The tram warning sign must stand beyond the road and pavement")
				return
		for stage in lights.STAGE_SECONDS.size():
			c.stage = stage
			lights._show_crossing(c)
			for group in ["boulevard","side"]:
				var green_stage: int = lights.Stage.BOULEVARD if group=="boulevard" else lights.Stage.SIDE_STREET
				var expected := 2 if stage==green_stage else 1 if stage==green_stage+1 else 0
				for head in c[group]:
					for i in 3:
						if head.lamps[i].visible!=(i==expected):
							fail("Signal lamp disagrees with phase")
							return
			for head: Dictionary in c.rail:
				var stop: bool = stage not in [lights.Stage.BOULEVARD, lights.Stage.BOULEVARD_AMBER]
				var bar: bool = stage in [lights.Stage.BOULEVARD_AMBER, lights.Stage.CLEAR_WALK]
				if head.lamps[0].visible != stop or head.lamps[1].visible != bar or head.lamps[2].visible != (stage == lights.Stage.BOULEVARD):
					fail("The rail-only signal disagreed with the crossing phase")
					return
			for head in c.pedestrians:
				var walk_stage: int = lights.Stage.SIDE_STREET if c.center.is_equal_approx(Vector3(train.EAST,0,0)) else lights.Stage.WALK
				if head.figures[1].visible!=(stage==walk_stage) or head.figures[0].visible==head.figures[1].visible:
					fail("Pedestrian phases conflict")
					return
	# Isolate a stop line away from the town traffic. A long rear overhang
	# must not count as an equally long nose while the driver waits at red.
	var isolated := {"center": Vector3(400, 0, 400), "tangent": Vector3.FORWARD}
	var original_pose: Transform3D = game.ambulance.transform
	var original_front: float = game.front_reach
	var original_rear: float = game.rear_reach
	var original_size: Vector2 = game.player_half_size
	game.front_reach = 1.5
	game.rear_reach = 5.5
	game.player_half_size = Vector2(1.2, 5.5)
	game.ambulance.transform = Transform3D(Basis.IDENTITY, isolated.center + Vector3.BACK * (lights.BOULEVARD_LINE + game.front_reach))
	if lights._junction_occupied(isolated):
		fail("A vehicle behind the stop line held the crossing at red")
		return
	game.ambulance.position.z -= 4
	if not lights._junction_occupied(isolated):
		fail("A vehicle entering the crossing was missed")
		return
	game.ambulance.transform = original_pose
	game.front_reach = original_front
	game.rear_reach = original_rear
	game.player_half_size = original_size
	var parked: Node3D = game.parked_cars[game.vehicle_index]
	var original_parking := parked.transform
	parked.position = isolated.center
	parked.show()
	if not lights._junction_occupied(isolated):
		fail("A parked vehicle in the crossing was missed")
		return
	parked.hide()
	if lights._junction_occupied(isolated):
		fail("Hidden parking model held the crossing at red")
		return
	parked.transform = original_parking
	var crossing: Dictionary = lights.tram_crossings.back()
	for manual in [false,true]:
		crossing.stage=lights.Stage.SIDE_STREET
		crossing.timer=-20
		train.distance=crossing.offset-35
		train.velocity=7
		train.dwell=0
		train.place_sections()
		for i in 120:
			train.advance(.1, manual, 1.0, 0.0)
			if not tram_closed_for_signal(train):
				fail("The tram opened a door or extended a step while approaching or waiting at red")
				return
		var gap: float = crossing.offset-train.distance-lights.BOULEVARD_LINE-train.signal_extents().x
		if absf(gap)>.08 or train.velocity>.01:
			fail("Tram failed to stop at red, gap %f" % gap)
			return
		crossing.stage=lights.Stage.BOULEVARD
		crossing.timer=0
		for i in 30: train.advance(.1, manual, 1.0, 0.0)
		if train.velocity<1:
			fail("Tram failed to restart at green")
			return
	var car: Dictionary = train.road_cars[0]
	var unobstructed: Array[AABB] = []
	for travel in [-1,1]:
		car.direction=travel
		car.offset=float(crossing.offset)-travel*30
		car.actor.transform=train._carriageway_pose(car.offset,travel)
		car.speed=car.cruise
		crossing.stage = lights.Stage.WALK
		crossing.timer = -20.0
		train.distance = crossing.offset - 35.0
		train.velocity = 7.0
		train.dwell = 0.0
		train.place_sections()
		# Advance both users on the same clock during the pedestrians' protected phase.
		for i in 100:
			train.advance(.1, false, 0.0, 0.0)
		var tram_gap: float = crossing.offset - train.distance - lights.BOULEVARD_LINE - train.signal_extents().x
		if absf(tram_gap) > .08 or train.velocity > .01:
			fail("The tram did not stop at its signal while a boulevard car waited")
			return
		var remaining: float = (float(crossing.offset)-float(car.offset))*travel-lights.BOULEVARD_LINE-float(car.length)
		if absf(remaining)>.15 or car.speed>.15:
			fail("Boulevard traffic crossed a red signal: %f" % remaining)
			return
		crossing.stage=lights.Stage.BOULEVARD
		var initial: float = car.offset
		for i in 20: train._advance_road_cars(.1,unobstructed, game._visible_parked_bounds())
		if (float(car.offset)-initial)*travel<=1:
			fail("Boulevard traffic did not restart on green")
			return
	var axis: Vector3 = crossing.across
	game.ambulance.position = crossing.center-axis*25+axis.cross(Vector3.UP)*2.3
	game.ambulance.basis=Basis.looking_at(axis)
	game.allow_red_lights=false
	game.mouse_gas=true
	game.speed=7
	var red_stage: int = crossing.stage
	crossing.stage = lights.Stage.SIDE_AMBER
	var saw_amber_hint := false
	for tick in 100:
		game._drive(.1)
		game._refresh_status()
		if game.status_label.text == game.tr("Orange light. Slow down."):
			saw_amber_hint = true
			break
	if not saw_amber_hint:
		fail("Driver missed the orange light braking hint")
		return
	crossing.stage = red_stage
	for i in 120: game._drive(.1)
	var car_gap: float = (Vector3(crossing.center)-game.ambulance.position).dot(axis)-lights.SIDE_LINE-game.front_reach
	if absf(car_gap)>.25 or absf(game.speed)>.05:
		fail("Player car failed to stop at red, gap %f" % car_gap)
		return
	var saved_stage: int = crossing.stage
	crossing.stage = lights.Stage.SIDE_STREET
	crossing.blocked_entry = true
	game._drive(.1)
	game._refresh_status()
	if not game.waiting_for_clear_crossing or game.status_label.text != game.tr("Wait until the crossing is clear."):
		fail("Stopped driver was told to wait for a light that was already green")
		return
	crossing.stage = saved_stage
	crossing.blocked_entry = false
	game.allow_red_lights = true
	for i in 20: game._drive(.1)
	if (Vector3(crossing.center)-game.ambulance.position).dot(axis) >= lights.SIDE_LINE+game.front_reach or game.message != "Red light! Stop at the line and wait for green.":
		fail("Crossing red with permission must show the traffic rule")
		return
	var original_locale := TranslationServer.get_locale()
	var warning_key := "Red light! Stop at the line and wait for green."
	for locale in ["en", "sv", "de", "es", "fi", "fr", "nb"]:
		TranslationServer.set_locale(locale)
		game._refresh_status()
		var expected := String(TranslationServer.translate(warning_key))
		if (locale != "en" and expected == warning_key) or game.status_label.tr(game.status_label.text) != expected:
			fail("Active red-light warning did not follow locale "+locale)
			return
	TranslationServer.set_locale(original_locale)
	for index in game.shops.SHOPS.size():
		var x: float = game.shops.storefront_x(index)
		for crashes in [true,false]:
			game.allow_crashes = crashes
			game.ambulance.position = Vector3(x,0,38)
			game.ambulance.basis = Basis.looking_at(Vector3.BACK)
			game.speed = 5
			for tick in 35: game._drive(.1)
			if game.ambulance.position.z+game.front_reach > game.shops.FRONT_Z+.05:
				fail("Vehicle entered a shop")
				return
		if index == 2:
			for z in [42.0,43.0]:
				if not game._on_foot_clear(Vector3(x,0,z)):
					fail("Pizzeria doorway blocked on foot")
					return
	var user: Vector3 = Vector3(crossing.center) + Vector3(crossing.tangent)*lights.ZEBRA_OFFSET
	if lights.pedestrian_may_enter(user+axis*8.75,user+axis*8.65):
		fail("Red figure let pedestrian enter")
		return
	crossing.stage=lights.Stage.WALK
	if not lights.pedestrian_may_enter(user+axis*8.75,user+axis*8.65):
		fail("Green figure blocked pedestrian")
		return
	train.distance=crossing.offset
	train.place_sections()
	crossing.stage=lights.Stage.CLEAR_BOULEVARD
	crossing.timer=20
	lights.advance_tram_crossings(.1)
	if crossing.stage!=lights.Stage.CLEAR_BOULEVARD:
		fail("Granted crossing traffic green underneath tram")
		return
	train.distance = crossing.offset + 50
	train.place_sections()
	var traffic_actor: Node3D = game.traffic_data[0].actor
	traffic_actor.position = crossing.center
	crossing.stage = lights.Stage.CLEAR_SIDE
	crossing.timer = 20
	lights.advance_tram_crossings(.1)
	if crossing.stage != lights.Stage.CLEAR_SIDE:
		fail("Granted pedestrians green while street traffic occupied the crossing")
		return
	# Keep a pedestrian waiting outside the roadway so a walk phase is requested.
	var saved_center: Vector3 = crossing.center
	var saved_actor := traffic_actor.transform
	var saved_walker: Transform3D = game.walker.transform
	var walker_visible: bool = game.walker.visible
	crossing.center += Vector3(900,0,0)
	user += Vector3(900,0,0)
	traffic_actor.position = crossing.center
	game.walker.show()
	game.walker.position = user + axis*10
	for tick in 10:
		lights.advance_tram_crossings(.1)
	if crossing.stage != lights.Stage.WALK or crossing.pedestrians[0].figures[1].visible or lights.pedestrian_may_enter(user+axis*8.75,user+axis*8.65):
		fail("Occupied zebra displayed green or allowed entry during the walk phase")
		return
	traffic_actor.position += axis*40
	lights.advance_tram_crossings(.1)
	if not crossing.pedestrians[0].figures[1].visible or not lights.pedestrian_may_enter(user+axis*8.75,user+axis*8.65):
		fail("Cleared zebra did not show green and release the waiting pedestrian")
		return
	game.walker.hide()
	var santa: Node3D = game.santa
	var santa_position := santa.position
	var santa_visible := santa.visible
	santa.position = user
	for present in [true, false]:
		santa.visible = present
		var pedestrian_bounds := AABB(user-Vector3(.28,1,.28),Vector3(.56,3,.56))
		if game._road_obstacles(game._visible_parked_bounds()).has(pedestrian_bounds) != present:
			fail("Road obstacle list must follow seasonal pedestrian visibility")
			return
		if lights._pedestrian_near_crosswalk(crossing) != present or lights._junction_occupied(crossing) != present:
			fail("Crossing occupancy and walk requests must follow seasonal pedestrian visibility")
			return
	santa.position = santa_position
	santa.visible = santa_visible
	crossing.center = saved_center
	traffic_actor.transform = saved_actor
	game.walker.transform = saved_walker
	game.walker.visible = walker_visible
	# A pedestrian on the station crossing stops its lane. Moving to the far
	# pavement must release the queue even while the person remains nearby.
	var station: Node3D = train.stations[1]
	var cars: Array = train.road_cars.filter(func(item): return item.direction > 0)
	var station_crossing: float = train.street_axis.get_closest_offset(station.to_global(Vector3(0,0,train.PLATFORM_CROSSING_CENTER)))
	for index in cars.size():
		var queued_car: Dictionary = cars[index]
		queued_car.offset = station_crossing - 16.0 - index*17.0
		queued_car.actor.transform = train._carriageway_pose(queued_car.offset,1)
		queued_car.speed = 5.0
	var pedestrian := AABB(train._carriageway_pose(station_crossing,1).origin-Vector3(.3,0,.3),Vector3(.6,1.8,.6))
	var users: Array[AABB] = [pedestrian]
	for tick in 240:
		train._advance_road_cars(.05,users, game._visible_parked_bounds())
	var lead: Dictionary = cars[0]
	var following: Dictionary = cars[1]
	if lead.speed > .01 or following.speed > .01 or lead.offset-following.offset < lead.length+following.length+.99:
		fail("Queue failed to stop with clearance at Lindparken")
		return
	var stopped_at := float(lead.offset)
	if stopped_at < station_crossing - 8.0 or stopped_at + lead.length > station_crossing - .7:
		fail("Leading car did not stop at the platform crossing")
		return
	users[0].position = station.to_global(Vector3(-10,0,-8))-Vector3(.3,0,.3)
	for tick in 80:
		train._advance_road_cars(.05,users, game._visible_parked_bounds())
	if following.speed < 1 or lead.offset < stopped_at+5:
		fail("Pedestrian on opposite pavement held the station queue")
		return
	var red_intervals := {}
	var longest_tram_red := 0.0
	for tick in 320:
		lights.advance_tram_crossings(.1)
		for c in lights.tram_crossings:
			for group in ["boulevard", "side"]:
				var lamp: Node3D = c[group][0].lamps[0]
				var duration := float(red_intervals.get(lamp, 0.0)) + .1 if lamp.visible else 0.0
				red_intervals[lamp] = duration
				longest_tram_red = maxf(longest_tram_red, duration)
	if longest_tram_red <= 0.0 or longest_tram_red > 10.001:
		fail("Unexpected red-light duration at tram junction: %f" % longest_tram_red)
		return
	print("Longest tram junction red: ", longest_tram_red)
	# Use a real traffic vehicle and its normal movement update on a clear approach.
	var traffic_car: Dictionary = game.traffic_data[0]
	game.traffic_data.assign([traffic_car])
	var route := Curve3D.new()
	route.add_point(stop_point - Vector3.RIGHT * (float(traffic_car.length) + 4.0))
	route.add_point(stop_point + Vector3.RIGHT * 25.0)
	traffic_car.route = route
	traffic_car.distance = 0.0
	traffic_car.speed = 6.0
	traffic_car.cruise = 8.0
	game._place_traffic(traffic_car)
	lights.elapsed = 6.5
	lights.advance(0)
	game._update_traffic(.1)
	if traffic_car.speed <= 0.0 or traffic_car.speed >= 6.0:
		fail("Traffic should brake progressively on amber")
		return
	lights.elapsed = 8.0
	lights.advance(0)
	for tick in 100:
		game._update_traffic(.1)
	var front_x := float(traffic_car.actor.position.x) + float(traffic_car.length)
	if traffic_car.speed > .01 or absf(front_x - stop_point.x) > .15:
		fail("Traffic should stop at the red line")
		return
	lights.elapsed = 0
	lights.advance(0)
	game._update_traffic(.1)
	if traffic_car.speed <= 0.0:
		fail("Traffic should move off on green")
		return
	var crossing_jogger := game.find_child("Tram crossing jogger", true, false) as Node3D
	var jogger_position := crossing_jogger.position
	var jogger_visible := crossing_jogger.visible
	crossing_jogger.position = Vector3(-12, 0, stop_point.z)
	crossing_jogger.show()
	for tick in 120:
		game._update_traffic(.05)
	var jogger_gap := crossing_jogger.position.x - float(traffic_car.actor.position.x) - float(traffic_car.length)
	if traffic_car.speed > .02 or jogger_gap < 1.3 or jogger_gap > 1.7:
		fail("Traffic failed to stop before a jogger still in the crossing: %f" % jogger_gap)
		return
	crossing_jogger.position.z += 6.0
	for tick in 80:
		game._update_traffic(.05)
	if float(traffic_car.actor.position.x) <= crossing_jogger.position.x:
		fail("Traffic failed to resume after the jogger crossed")
		return
	crossing_jogger.position = jogger_position
	crossing_jogger.visible = jogger_visible
	print("Traffic stopped for the jogger on green and resumed once the lane cleared.")
	game.traffic_data.clear()
	game.ambulance.position = east_stop + Vector3.RIGHT * 9
	game.ambulance.basis = Basis.looking_at(Vector3.LEFT)
	game.allow_red_lights = false
	game.mouse_gas = true
	game.speed = 5
	lights.phase = 3
	for tick in 70:
		game._drive(.05)
	var stopped_gap: float = game.ambulance.position.x - east_stop.x - game.front_reach
	if absf(stopped_gap) > .2 or absf(game.speed) > .05:
		fail("The player car did not stop before the eastern zebra: %f" % stopped_gap)
		return
	lights.phase = 0
	for tick in 80:
		game._drive(.05)
	if game.ambulance.position.x >= east_stop.x - 2.5:
		fail("The player car did not continue across the eastern zebra on green")
		return
	if not check_police_at_occupied_tracks(game):
		return
	finish.call_deferred(game)

func finish(game: Node) -> void:
	game.queue_free()
	await process_frame
	# Give the audio mixer time to release the stopped siren and radio streams.
	await create_timer(.4).timeout
	print("All six crossings, all eight phases, manual and automatic tram stopping, driver stopping, pedestrian permission and junction clearance verified.")
	quit()


func tram_closed_for_signal(train: Node) -> bool:
	for car: Node3D in train.sections:
		for leaf: Node3D in car.find_children("Sliding door leaf*", "MeshInstance3D", true, false):
			if not car.to_local(leaf.global_position).is_equal_approx(leaf.get_meta("closed_position_in_car")):
				return false
		for step: Node3D in car.find_children("Boarding step*", "MeshInstance3D", false, false):
			if step.visible:
				return false
	return is_zero_approx(train.dwell)


func check_recorded_rolling_sound(game: Node, train: Node) -> bool:
	var original := Vector4(train.velocity, train.return_velocity, train.dwell, float(train.return_waiting))
	train.dwell = 0.0
	train.return_waiting = false
	train.velocity = 7.0
	train.return_velocity = 3.0
	var outbound: AudioStreamPlayer3D = train.rolling_sound
	var inbound: AudioStreamPlayer3D = train.return_rolling_sound
	var outbound_position := outbound.position
	var inbound_position := inbound.position
	var original_cars: Array[Transform3D] = []
	var cars: Array[Node3D] = train.sections + train.return_sections
	var car_count: int = train.sections.size()
	for i in cars.size():
		var car := cars[i]
		original_cars.append(car.global_transform)
		var x := 18.0 if i >= car_count else 0.0
		car.global_transform = Transform3D(Basis.IDENTITY, Vector3(x, 0, (i % car_count) * train.CAR_SPACING))
	var listener_position := Vector3(0, .3, 4)
	train.update_rolling_sounds(listener_position + Vector3.UP * 100.0)
	if outbound.playing or inbound.playing:
		fail("Rolling audio must stay silent out of range")
		return false
	train.update_rolling_sounds(listener_position)
	var sample := outbound.stream as AudioStreamWAV
	if not outbound.playing or not inbound.playing or outbound.volume_db <= inbound.volume_db \
			or outbound.pitch_scale <= inbound.pitch_scale or sample.loop_mode != AudioStreamWAV.LOOP_FORWARD \
			or absf(float(sample.loop_end) / sample.mix_rate - sample.get_length()) > .001:
		fail("Both trams must play the complete recorded loop, adjusted to their individual speed")
		return false
	var outdoor_level := outbound.volume_db
	var playback := outbound.get_stream_playback()
	var return_level := inbound.volume_db
	game.vehicle_audio.street_loss_db = 12.0
	train.update_rolling_sounds(listener_position)
	if not is_equal_approx(outbound.volume_db, outdoor_level - 12.0) or not is_equal_approx(inbound.volume_db, return_level - 12.0):
		fail("Both tram loops must follow indoor street attenuation")
		return false
	game.vehicle_audio.street_loss_db = 0.0
	train.update_rolling_sounds(listener_position, true)
	if not is_equal_approx(outbound.volume_db, outdoor_level - 5.0) \
			or outbound.bus != &"Tram cabin" or inbound.bus != &"Traffic and radio":
		fail("Only the ridden tram should use the quieter, filtered cabin mix")
		return false
	var cabin_bus := AudioServer.get_bus_index(outbound.bus)
	if cabin_bus < 0 or not AudioServer.get_bus_effect(cabin_bus, 0) is AudioEffectLowPassFilter:
		fail("The cabin mix needs a working low-pass filter")
		return false
	train.update_rolling_sounds(listener_position)
	if outbound.bus != &"Traffic and radio" or outbound.get_stream_playback() != playback:
		fail("Leaving the cabin mix should restore the outdoor mix without restarting the loop")
		return false
	train.update_rolling_sounds(listener_position - Vector3.RIGHT * 22.0)
	if not outbound.playing or inbound.playing:
		fail("Only the moving tram within earshot should play the recording")
		return false
	var tail_end := cars[car_count - 1].global_position + Vector3(0, .3, train.FULL_LENGTH_SECTION_HALF_LENGTHS[-1])
	var near_tail: Vector3 = tail_end + Vector3.BACK * (train.ROLLING_SOUND_RANGE - 1.0)
	train.update_rolling_sounds(near_tail)
	if not outbound.playing or inbound.playing or not outbound.global_position.is_equal_approx(tail_end):
		fail("Rolling audio must reach a listener near the tail and follow the nearest part of the train")
		return false
	train.update_rolling_sounds(near_tail + Vector3.BACK * 2.0)
	if outbound.playing:
		fail("Rolling audio must stop outside the range of the tail")
		return false
	train.update_rolling_sounds(listener_position)
	train.velocity = 1.2
	train.update_rolling_sounds(listener_position, true)
	assert(train.brake_sound.playing and not train.return_brake_sound.playing)
	assert(train.brake_sound.bus == &"Tram cabin")
	train.brake_sound.stop()
	train.velocity = .7
	train.return_velocity = 1.1
	train.update_rolling_sounds(listener_position, true)
	if not train.return_brake_sound.playing or not is_equal_approx(train.return_brake_sound.volume_db, -18.0):
		fail("The other train must retain exterior braking audio while riding")
		return false
	train.return_brake_sound.stop()
	train.return_velocity = 3.0
	train.update_rolling_sounds(listener_position)
	train.return_velocity = 1.1
	game.vehicle_audio.street_loss_db = 12.0
	train.update_rolling_sounds(listener_position)
	game.vehicle_audio.street_loss_db = 0.0
	if not is_equal_approx(train.return_brake_sound.volume_db, -30.0):
		fail("Return tram braking should be muffled indoors")
		return false
	assert(not train.brake_sound.playing and train.return_brake_sound.playing)
	assert(train.return_brake_sound.bus == &"Traffic and radio")
	train.dwell = 2.0
	train.update_rolling_sounds(listener_position)
	if outbound.playing or not inbound.playing:
		fail("Rolling audio must stop for the stopped tram only")
		return false
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED if game.tablet_controls != null
		else Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	if not game.paused or inbound.playing or train.return_brake_sound.playing:
		fail("Rolling audio must stop immediately when the application pauses")
		return false
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	if not game.paused or inbound.playing or train.return_brake_sound.playing:
		fail("Rolling audio must wait for the player to continue")
		return false
	game._toggle_pause()
	train.update_rolling_sounds(listener_position)
	if game.paused or outbound.playing or not inbound.playing:
		fail("Only the moving tram must be audible when the player continues")
		return false
	game._request_quit()
	if not paused or inbound.playing:
		fail("Opening the quit dialog must immediately silence rolling audio")
		return false
	game._cancel_quit()
	train.update_rolling_sounds(listener_position)
	if paused or outbound.playing or not inbound.playing:
		fail("Cancelling the quit dialog must restore audio for the moving tram only")
		return false
	for i in cars.size():
		cars[i].global_transform = original_cars[i]
	outbound.position = outbound_position
	inbound.position = inbound_position
	train.velocity = original.x
	train.return_velocity = original.y
	train.dwell = original.z
	train.return_waiting = bool(original.w)
	return true

func check_approach_warning(lights: Node3D, train: Node3D) -> bool:
	var original: float = train.distance
	var original_return: float = train.return_distance
	for crossing: Dictionary in lights.tram_crossings:
		var bell: AudioStreamPlayer3D = crossing.warning_bell
		if bell.bus != &"Traffic and radio" or AudioServer.get_bus_index(bell.bus) < 0:
			fail("The crossing bell must use the shared traffic audio bus")
			return false
		var tone := bell.stream as AudioStreamWAV
		var recording := load("res://audio/tram_crossing_warning.wav") as AudioStreamWAV
		if tone == null or tone.data.slice(0, tone.loop_end * 2) != recording.data or tone.mix_rate != 48000 or tone.stereo \
				or tone.loop_mode != AudioStreamWAV.LOOP_FORWARD or tone.loop_begin != 0 \
				or absf(float(tone.loop_end)/tone.mix_rate-tone.get_length()) > .001:
			fail("Expected the local recorded crossing warning with a full-length mono loop")
			return false
		for head: Dictionary in crossing.pedestrians:
			var heads: Array[Node] = head.mast.find_children("Tram warning round head*", "Node3D", false, false)
			if heads.size() != 2 or not is_equal_approx(heads[0].position.y, heads[1].position.y):
				fail("The pedestrian mast must have two side-by-side round amber lights")
				return false
			if bell.global_position.distance_to(head.mast.global_position) >= bell.max_distance:
				fail("A pedestrian approach lies outside the crossing bell's audible range")
				return false
		var forward_length: float = train.track.get_baked_length()
		var return_length: float = train.return_track.get_baked_length()
		for returning in [false, true]:
			train.distance = fposmod(crossing.offset + 50.0, forward_length)
			train.return_distance = fposmod(crossing.return_offset + 50.0, return_length)
			lights.advance_tram_crossings(.01)
			if crossing.warning_active or bell.playing:
				fail("The tram crossing bell played with both trains clear")
				return false
			if returning:
				train.return_distance = fposmod(crossing.return_offset - 30.0, return_length)
			else:
				train.distance = fposmod(crossing.offset - 30.0, forward_length)
			lights.advance_tram_crossings(.01)
			if crossing.warning_lamps.size() < 4 or not crossing.warning_active or not bell.playing \
					or not crossing.warning_lamps.all(func(lamp: Node3D): return lamp.visible != bool(lamp.get_meta(&"alternate_phase", false))):
				fail("An approaching tram must light road and pedestrian warnings and play the local bell")
				return false
			var playback := bell.get_stream_playback()
			var mix = lights.get_parent().vehicle_audio
			var previous_loss: float = mix.street_loss_db
			mix.street_loss_db = 12.0
			lights._update_tram_warning(crossing, 0.0, true)
			var indoor_db := bell.volume_db
			mix.street_loss_db = previous_loss
			lights._update_tram_warning(crossing, 0.0, true)
			if not is_equal_approx(indoor_db, -24.0) or not is_equal_approx(bell.volume_db, -12.0 - previous_loss):
				fail("Crossing bells must follow street attenuation indoors and recover outside")
				return false
			lights._update_tram_warning(crossing, lights.TRAM_WARNING_PERIOD * 2.0, true)
			if bell.get_stream_playback() != playback:
				fail("Lamp phase updates must not restart the recorded warning loop")
				return false
			lights._update_tram_warning(crossing, lights.TRAM_WARNING_PERIOD * .51, true)
			for lamp: Node3D in crossing.warning_lamps:
				var prisms := lamp.find_children("Tram warning lens prism*", "MeshInstance3D", false, false)
				var backing := lamp.get_parent().find_child("Tram warning unlit lens*", false, false) as Node3D
				var alternate: bool = lamp.get_meta(&"alternate_phase", false)
				if lamp.visible != alternate or prisms.size() != 5 or backing == null or not backing.is_visible_in_tree() \
						or not prisms.all(func(prism: Node3D): return prism.is_visible_in_tree() == alternate):
					fail("The tram warning blink must alternate the twin lamps and leave the unlit lenses visible")
					return false
			lights._update_tram_warning(crossing, lights.TRAM_WARNING_PERIOD * .51, true)
			for lamp: Node3D in crossing.warning_lamps:
				for prism: Node3D in lamp.find_children("Tram warning lens prism*", "MeshInstance3D", false, false):
					if prism.is_visible_in_tree() == bool(lamp.get_meta(&"alternate_phase", false)):
						fail("The tram warning did not switch back to the first phase")
						return false
			if returning:
				train.return_distance = fposmod(crossing.return_offset + 12.0, return_length)
			else:
				train.distance = fposmod(crossing.offset + 12.0, forward_length)
			lights.advance_tram_crossings(.01)
			if not crossing.warning_active:
				fail("The warning stopped before the rear of the tram could clear")
				return false
		for returning in [false, true]:
			var distance_property := &"return_distance" if returning else &"distance"
			var other_property := &"distance" if returning else &"return_distance"
			var track_length := return_length if returning else forward_length
			var other_length := forward_length if returning else return_length
			var other_offset: float = crossing.offset if returning else crossing.return_offset
			var zebra_offset: float = crossing.return_pedestrian_warning_offset if returning else crossing.pedestrian_warning_offset
			var road_offset: float = crossing.return_offset if returning else crossing.offset
			train.set(other_property, fposmod(other_offset + 50.0, other_length))
			train.set(distance_property, fposmod(zebra_offset + 13.2, track_length))
			lights.advance_tram_crossings(.01)
			bell.stop()
			crossing.warning_time = lights.TRAM_WARNING_PERIOD - .005
			lights.advance_tram_crossings(.01)
			if not crossing.warning_active or not bell.playing:
				fail("The bell must ring again while the final cab is still at the zebra")
				return false
			var road_after_zebra := fposmod(road_offset - zebra_offset + track_length * .5, track_length) - track_length * .5
			var rear_reach: float = train.signal_extents(returning).y
			var road_clear: float = road_after_zebra + rear_reach + train.CROSSING_ROAD_WIDTH * .5
			var last_edge := zebra_offset + maxf(rear_reach + 1.2, road_clear)
			train.set(distance_property, fposmod(last_edge - .05, track_length))
			crossing.warning_time = lights.TRAM_WARNING_PERIOD - .005
			lights.advance_tram_crossings(.01)
			if not crossing.warning_active or not bell.playing \
					or not crossing.warning_lamps.all(func(lamp: Node3D): return lamp.visible != bool(lamp.get_meta(&"alternate_phase", false))):
				fail("The warning must still operate five centimetres before the last crossing edge")
				return false
			train.set(distance_property, fposmod(last_edge + .05, track_length))
			lights.advance_tram_crossings(.01)
			if crossing.warning_active or bell.playing \
					or crossing.warning_lamps.any(func(lamp: Node3D): return lamp.visible):
				fail("The warning kept playing after the final cab cleared both crossings")
				return false
		train.distance = fposmod(crossing.offset - 20.0, forward_length)
		lights.advance_tram_crossings(.01)
		var game := lights.get_parent()
		var phase: float = crossing.warning_time
		game._toggle_pause()
		if bell.playing or not crossing.warning_active or crossing.warning_time != phase:
			fail("Pausing must quiet the crossing bell and preserve the warning phase")
			return false
		game._toggle_pause()
		if crossing.warning_time != phase:
			fail("Resuming must preserve the crossing warning phase")
			return false
		lights._update_tram_warning(crossing, lights.TRAM_WARNING_PERIOD, true)
		if not bell.playing:
			fail("The crossing bell did not ring on the next beat after resuming")
			return false
		var dialog_phase: float = crossing.warning_time
		game._request_quit()
		if not paused or bell.playing or crossing.warning_time != dialog_phase:
			fail("Opening the quit dialog must quiet the bell and preserve the warning phase")
			return false
		game._cancel_quit()
		if paused or crossing.warning_time != dialog_phase:
			fail("Cancelling the quit dialog must restore play without resetting the warning")
			return false
		lights._update_tram_warning(crossing, lights.TRAM_WARNING_PERIOD, true)
		if not bell.playing:
			fail("The bell did not ring on the next beat after cancelling the quit dialog")
			return false
		game.mode = "complete"
		if bell.playing or crossing.warning_active or crossing.warning_time != 0.0 \
				or crossing.warning_lamps.any(func(lamp: Node3D): return lamp.visible):
			fail("A crossing warning remained active on the results screen")
			return false
		game.mode = "playing"
		var original_calm: bool = game.calm_mode
		game.calm_mode = true
		for step in range(8):
			lights._update_tram_warning(crossing, .25, true)
			if not crossing.warning_lamps.all(func(lamp: Node3D): return lamp.is_visible_in_tree()):
				fail("An active crossing warning blinked in calm mode")
				return false
		lights._update_tram_warning(crossing, 0.0, false)
		game.calm_mode = original_calm
		if crossing.warning_lamps.any(func(lamp: Node3D): return lamp.is_visible_in_tree()) or bell.playing:
			fail("A cleared crossing kept its warning active in calm mode")
			return false
		train.distance = fposmod(crossing.offset - 20.0, forward_length)
		train.return_distance = fposmod(crossing.return_offset - 30.0, return_length)
		lights.advance_tram_crossings(.01)
		train.distance = fposmod(crossing.offset + 50.0, forward_length)
		lights.advance_tram_crossings(.01)
		if not crossing.warning_active or not bell.playing:
			fail("The crossing warning dropped while the second tram was still approaching")
			return false
		train.return_distance = fposmod(crossing.return_offset + 50.0, return_length)
		lights.advance_tram_crossings(.01)
		if crossing.warning_active or bell.playing:
			fail("The crossing warning continued after the second tram cleared")
			return false
	train.distance = original
	train.return_distance = original_return
	for crossing: Dictionary in lights.tram_crossings:
		lights._update_tram_warning(crossing, 0.0, false)
	return true


func check_tram_asphalt(game: Node3D, train: Node3D) -> bool:
	for crossing: Dictionary in game.street_signals.tram_crossings:
		if crossing.stop_lines.size() != crossing.boulevard.size() + crossing.side.size():
			fail("A tram road signal is missing its stop line")
			return false
		for line: MeshInstance3D in crossing.stop_lines:
			var at := line.global_position
			var height: float = at.y + line.get_aabb().end.y - game._surface_height(at.x, at.z)
			if absf(height - .005) > .001:
				fail("A tram stop line is not flush with the road surface")
				return false
			var direction := -line.global_basis.z
			var along: bool = absf(direction.dot(crossing.tangent)) > .9
			var axis: Vector3 = crossing.tangent if along else crossing.across
			var setback: float = game.street_signals.BOULEVARD_LINE if along else game.street_signals.SIDE_LINE
			var gap: float = game.street_signals._line_clearance(at - direction * 2.0, direction, 2.0,
				crossing.center, axis, setback, 8.45 if along else 4.85)
			if not is_zero_approx(gap):
				fail("A painted stop line is offset from the signal's stopping point")
				return false
		var walkway: MeshInstance3D = crossing.walkway
		var pavement := walkway.global_transform * walkway.get_aabb()
		if pavement.end.y < .02 or pavement.end.y >= .055 or walkway.material_override == game.road_finish:
			fail("A pedestrian crossing needs separate paving below the rail heads")
			return false
		if crossing.markings.size() != 8:
			fail("A tram crossing is missing zebra markings")
			return false
		for stripe: MeshInstance3D in crossing.markings:
			var at := stripe.global_position
			var offset := absf((at - walkway.global_position).dot(crossing.across))
			var half_width := stripe.get_aabb().size.z * .5
			if offset - half_width < 5.1 or offset + half_width > game.TRAM_AVENUE_HALF:
				fail("A tram crossing stripe extends outside its carriageway")
				return false
			var top := at.y + stripe.get_aabb().end.y
			if top < game._surface_height(at.x, at.z) + .008:
				fail("A tram crossing stripe is buried under the paved surface")
				return false
	var grass := PackedVector3Array()
	for strip: MeshInstance3D in train.find_children("Grass reservation*", "MeshInstance3D", false, false):
		for vertex in strip.mesh.get_faces():
			grass.append(strip.to_global(vertex))
	var slabs := train.find_children("Tram crossing asphalt*", "MeshInstance3D", false, false)
	if slabs.size() != train.crossing_centers().size():
		fail("Each road crossing needs an asphalt surface across the tracks")
		return false
	for i in slabs.size():
		var slab: MeshInstance3D = slabs[i]
		var center: Vector3 = train.crossing_centers()[i]
		var crossing_axis := Vector3.RIGHT if is_zero_approx(center.z) else Vector3.BACK
		var along_track := crossing_axis.cross(Vector3.UP)
		if slab.material_override != game.road_finish:
			fail("A tram road crossing does not use road asphalt")
			return false
		var bounds := slab.global_transform * slab.get_aabb()
		var road_span: float = bounds.size.x if is_zero_approx(center.z) else bounds.size.z
		var road_width: float = bounds.size.z if is_zero_approx(center.z) else bounds.size.x
		if not is_equal_approx(road_span, train.CROSSING_SPAN) \
				or not is_equal_approx(road_width, train.CROSSING_ROAD_WIDTH) \
				or not is_equal_approx(bounds.end.y, train.CROSSING_ASPHALT_TOP) \
				or not is_equal_approx(bounds.get_center().distance_to(Vector3(center.x, bounds.get_center().y, center.z)), 0.0):
			fail("The rendered crossing asphalt is offset or extends outside its roadway")
			return false
		var faces := slab.mesh.get_faces()
		for side in [-1, 1]:
			var trackside: Vector3 = center + along_track * side * 9.0
			for from_median in [-4.25, 0.0, 4.25]:
				var at: Vector3 = trackside + crossing_axis * from_median
				if not grass_covers(grass, at):
					fail("The reserved track bed exposes the asphalt underneath at %s" % at)
					return false
			for lane in [-1, 1]:
				var at: Vector3 = trackside + crossing_axis * lane * train.LANE_OFFSET
				if grass_covers(grass, at):
					fail("The grass reservation overlaps a traffic lane")
					return false
			var edge: float = train.CROSSING_SPAN * .5
			var approach: float = train.CROSSING_RAMP_LENGTH
			for fraction in [.05, .5, .95]:
				var at: Vector3 = center + crossing_axis * side * (edge - approach * fraction)
				var expected := lerpf(train.CROSSING_ROAD_TOP, train.CROSSING_ASPHALT_TOP, fraction)
				if absf(game._surface_height(at.x, at.z) - expected) > .001:
					fail("The paved crossing approach did not blend into the carriageway")
					return false
				var ray_start := slab.to_local(at + Vector3.UP)
				var visible_surface := false
				for triangle in range(0, faces.size(), 3):
					var hit: Variant = Geometry3D.ray_intersects_triangle(ray_start, Vector3.DOWN,
						faces[triangle], faces[triangle + 1], faces[triangle + 2])
					if hit != null and absf(slab.to_global(hit).y - expected) <= .001:
						visible_surface = true
						break
				if not visible_surface:
					fail("The crossing mesh and wheel surface disagree on an approach")
					return false
			for across in [-6.0, 0.0, 6.0]:
				var at: Vector3 = center + along_track * side * 4.65 + crossing_axis * across
				if not train._cross_street(at) or not is_equal_approx(game._surface_height(at.x, at.z), train.CROSSING_ASPHALT_TOP):
					fail("Asphalt did not cover the full drivable crossing width")
					return false
			if train._cross_street(center + along_track * side * 5.1):
				fail("The drivable asphalt extended beyond the road crossing")
				return false
	return true

func check_wide_signs(game: Node3D) -> bool:
	for label in ["Station direction board", "Recovery bay sign", "Tyre service sign", "Depot sign border", "Parking rule", "Shop direction sign"]:
		var boards := game.find_children(label + "*", "MeshInstance3D", true, false)
		if boards.is_empty():
			fail("A wide board is missing: " + label)
			return false
		for board: MeshInstance3D in boards:
			var supports := board.get_parent().find_children("Signpost*", "MeshInstance3D", false, false)
			var posts := supports.filter(func(part: MeshInstance3D): return part.mesh is BoxMesh and part.mesh.size.y >= 1.8)
			if posts.size() != 2 or posts[0].position.x * posts[1].position.x >= 0.0:
				fail("A wide board requires two end posts: " + label)
				return false
			for post: MeshInstance3D in posts:
				if absf(post.position.x) < board.mesh.size.x * .35:
					fail("A wide board support is too far from the end: " + label)
					return false
	return true


func grass_covers(faces: PackedVector3Array, point: Vector3) -> bool:
	for i in range(0, faces.size(), 3):
		if Geometry3D.ray_intersects_triangle(point + Vector3.UP, Vector3.DOWN, faces[i], faces[i + 1], faces[i + 2]) != null:
			return true
	return false


func check_sign_verges(game: Node3D) -> bool:
	var fleet := game.find_child("Western fleet parking",true,false)
	var pavement: Array[Rect2] = []
	for mesh: MeshInstance3D in game.find_children("*", "MeshInstance3D", true, false):
		if mesh.material_override != game.road_finish and mesh.material_override != game.sidewalk_finish \
				and (fleet == null or mesh.material_override != fleet.footpath_finish) \
				and mesh.name not in ["Depot footpath", "Shop pavement", "Neighbourhood parking", "Visitor parking", "Motor pool", "Recovery apron", "Bus bay extension"]:
			continue
		if String(mesh.name).begins_with("Curved "):
			continue # Sample the actual curved paving beneath each footing below.
		if mesh.is_in_group("practice_yard_asphalt"):
			continue # Its two signs stand on raised grass islands outside the marked lanes.
		var bounds := mesh.global_transform * mesh.get_aabb()
		pavement.append(Rect2(Vector2(bounds.position.x, bounds.position.z), Vector2(bounds.size.x, bounds.size.z)))
	for post: MeshInstance3D in game.find_children("Signpost*", "MeshInstance3D", true, false):
		if not post.mesh is BoxMesh or post.mesh.size.y < 1.8:
			continue
		var point := Vector2(post.global_position.x, post.global_position.z)
		var footing := Rect2(point - Vector2.ONE * .14, Vector2.ONE * .28)
		for dx in [-.14, 0.0, .14]:
			for dz in [-.14, 0.0, .14]:
				var at := point + Vector2(dx, dz)
				if game.tram.curved_street_height(at, -.2) > -.10:
					fail("A sign footing overlaps curved paving at %s" % point)
					return false
		for surface in pavement:
			if footing.intersects(surface):
				fail("A sign footing overlaps the road or pavement at %s" % point)
				return false
	return true

func check_road_rail_separation(lights) -> bool:
	var clear_track: Array[AABB] = []
	for crossing: Dictionary in lights.tram_crossings:
		var center: Vector3 = crossing.center
		var across: Vector3 = crossing.across
		var tangent: Vector3 = crossing.tangent
		var occupied_track: Array[AABB] = [AABB(center - Vector3(1,0,1), Vector3(2,3,2))]
		var previous_stage: int = crossing.stage
		crossing.stage = lights.Stage.SIDE_STREET
		lights._show_crossing(crossing)
		lights._update_tram_warning(crossing, 0.0, true)
		for direction in [-1.0, 1.0]:
			var road_heading := across * float(direction)
			var rail_heading := tangent * float(direction)
			var road_approach: Vector3 = center - road_heading * (lights.SIDE_LINE + 5.0)
			if lights.red_clearance(road_approach, road_heading, 2.0, false, true) < 4.0:
				fail("A rail stop signal or flashing tram warning held road traffic on its own green at %s" % center)
				return false
			if lights.road_rail_clearance(road_approach, road_heading, 2.0, clear_track) != INF \
					or not is_equal_approx(lights.road_rail_clearance(road_approach, road_heading, 2.0, occupied_track), 3.0) \
					or lights.road_rail_clearance(center - rail_heading * 12.0, rail_heading, 2.0, occupied_track) != INF:
				fail("Road/rail separation failed at %s from direction %s" % [center, direction])
				return false
		lights._update_tram_warning(crossing, 0.0, false)
		crossing.stage = previous_stage
		lights._show_crossing(crossing)
	return true

func check_police_at_occupied_tracks(game) -> bool:
	game.ambulance.hide()
	for model_index: int in [1, game.XC60_POLICE]:
		var actor: Node3D = game._spawn_emergency_traffic(model_index, 19.0, -2.35, -1.0)
		var police: Dictionary = game.traffic_data.back()
		for crossing: Dictionary in game.street_signals.tram_crossings:
			# Earlier scenarios can leave a junction latched for clearance.
			crossing.blocked_entry = false
			for road_direction in [-1.0, 1.0]:
				for rail_direction in [-1.0, 1.0]:
					if not check_police_approach(game, police, crossing, road_direction, rail_direction):
						printerr("Police model: ", game.VEHICLE_NAMES_ALL[model_index], ", tram direction: ", rail_direction)
						return false
		game.emergency_traffic.pop_back()
		game.traffic_data.pop_back()
		actor.queue_free()
	print("Both responding police models yielded at every crossing from both road and rail directions.")
	return true

func check_police_approach(game, police: Dictionary, crossing: Dictionary, direction: float, rail_direction: float) -> bool:
	var center: Vector3 = crossing.center
	var across: Vector3 = crossing.across * direction
	var tangent: Vector3 = crossing.tangent * rail_direction
	var actor: Node3D = police.actor
	var reach: float = police.length
	var stop_distance: float = game.street_signals.SIDE_LINE
	var route := Curve3D.new()
	route.add_point(center - across * (stop_distance + reach + 9.0))
	route.add_point(center + across * 50.0)
	police.route = route
	police.distance = 0.0
	police.speed = 9.0
	game._place_traffic(police)
	for sections in [game.tram.sections, game.tram.return_sections]:
		for section: Node3D in sections:
			section.position = center + tangent * 80.0
	var cab: Node3D = game.tram.sections[0]
	cab.transform = Transform3D(Basis.looking_at(tangent), center - tangent * 6.0)
	for tick in 160:
		game._update_traffic(.05)
		var front: float = (actor.position - center).dot(across) + reach
		if front > -stop_distance + .01:
			fail("A responding police vehicle crossed the occupied stop line at %s, direction %s" % [center, direction])
			return false
	if absf(float(police.speed)) > .05 or absf(float(police.distance) - 9.0) > .15:
		fail("The responding police vehicle failed to stop at %s, direction %s" % [center, direction])
		return false
	for tick in 200:
		cab.position += tangent * .35
		game._update_traffic(.05)
		var police_bounds: AABB = game._traffic_bounds(police)
		for tram_bounds: AABB in game.tram.rail_bounds():
			if tram_bounds.intersects(police_bounds):
				fail("The responding police vehicle touched the passing tram at %s, direction %s" % [center, direction])
				return false
		if (actor.position - center).dot(across) > stop_distance + reach:
			return true
	fail("The responding police vehicle failed to continue at %s, direction %s" % [center, direction])
	return false

func check_platform_lanes(train) -> bool:
	var bounds: Array[AABB] = train.platform_crossing_bounds
	if bounds.size() != train.stations.size() * 2 or bounds.is_empty():
		fail("Expected one crossing for each lane at each platform")
		return false
	# A long vehicle can touch the edge of a lane with its centre outside the area.
	for lane in bounds:
		for side in [-1, 1]:
			var edge := lane.position.x if side < 0 else lane.end.x
			var start := Vector3(edge - (12.0 if side < 0 else .01), lane.position.y, lane.get_center().z)
			var body := AABB(start, Vector3(12.01, 1, .1))
			var users: Array[AABB] = [body]
			var expected: Array[Vector2] = []
			for i in bounds.size():
				if bounds[i].intersects(body):
					expected.append(train.platform_crossing_lanes[i])
			if expected.is_empty() or train._occupied_platform_crossings(users) != expected:
				fail("Missed a vehicle overlapping the fringe of a platform crossing")
				return false
	# Reverse body order to check that the result still follows lane order.
	for mask in 1 << bounds.size():
		var users: Array[AABB] = []
		var expected: Array[Vector2] = []
		for i in bounds.size():
			if mask & (1 << i):
				users.push_front(bounds[i])
				expected.append(train.platform_crossing_lanes[i])
		if train._occupied_platform_crossings(users) != expected:
			fail("Wrong platform crossing lanes for mask %d" % mask)
			return false
	# One long obstacle can block both directions.
	for station in train.stations.size():
		var index: int = station * 2
		var users: Array[AABB] = [bounds[index].merge(bounds[index + 1])]
		if train._occupied_platform_crossings(users) != train.platform_crossing_lanes.slice(index, index + 2):
			fail("Spanning obstacle missed a crossing at station %d" % station)
			return false
	print("Verified all platform crossing lane combinations and spanning obstacles")
	return true
