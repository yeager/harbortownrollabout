extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func door_positions(cars: Array[Node3D]) -> Dictionary:
	var positions := {}
	for car in cars:
		for leaf: Node3D in car.find_children("Sliding door leaf*", "MeshInstance3D", true, false):
			positions[leaf] = car.to_local(leaf.global_position)
	return positions


func doors_match(cars: Array[Node3D], closed: Dictionary, open_side: float) -> bool:
	var positions := door_positions(cars)
	if positions.size() != 12 or closed.size() != 12:
		return false
	for leaf in closed:
		var rest: Vector3 = closed[leaf]
		var moved: Vector3 = positions[leaf] - rest
		if signf(rest.x) == open_side:
			if moved.x * open_side < .05 or absf(moved.z) < .20:
				return false
		elif moved.length() > .001:
			return false
	return true


func display_matches_stop(display: Label3D, destination: String) -> bool:
	var expected := display.tr("Next stop: %s") % display.tr(destination) \
		if display.get_meta("next_stop_caption", false) else destination
	var font := display.font if display.font else ThemeDB.fallback_font
	var width := font.get_string_size(expected, HORIZONTAL_ALIGNMENT_LEFT, -1, display.font_size).x * display.pixel_size
	return display.is_visible_in_tree() and display.text == expected and width <= float(display.get_meta("available_width")) + .001


func check_resting_hands(rider: Node3D) -> void:
	assert(rider.get_meta("legs").is_empty())
	var jacket: StandardMaterial3D = rider.get_node("Jacket").material_override
	assert(jacket.detail_albedo == [preload("res://art/surfaces/jacket_windowpane.png"),
		preload("res://art/surfaces/jacket_ripstop.png"),
		preload("res://art/surfaces/cotton_jersey_Diffuse.jpg")][rider.get_index() % 3])
	var arms: Array = rider.get_meta("arms")
	assert(arms.size() == 2)
	var legs := rider.get_node("Tram passenger legs") as Node3D
	for arm: Node3D in arms:
		var sleeve := arm.get_child(0) as MeshInstance3D
		var hand := arm.get_child(1) as MeshInstance3D
		assert(sleeve.mesh == preload("res://characters/TramSleeve.obj"))
		assert(sleeve.material_override == jacket)
		var side := signf(arm.position.x)
		var pose := arm.transform * hand.transform
		var cuff := (arm.transform * sleeve.transform) * Vector3(.163, .857, -.250)
		assert(cuff.distance_to(pose * Vector3(0, .060, 0)) < .025)
		assert(pose.origin.x * side > .1 and pose.basis.x.y > .85 and pose.basis.z.x * side > .9)
		# Both knees use the same height, but wheel housings change the shins.
		var trousers := legs.get_child(0 if side < 0 else 2) as MeshInstance3D
		var faces := trousers.mesh.get_faces()
		var closest := INF
		var vertices: PackedVector3Array = hand.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in vertices:
			var point := pose * v
			if point.y > .803:
				continue
			for i in range(0, faces.size(), 3):
				var hit = Geometry3D.ray_intersects_triangle(point + Vector3.UP * .04,
						Vector3.DOWN, faces[i], faces[i + 1], faces[i + 2])
				if hit != null:
					closest = minf(closest, point.y - hit.y)
		assert(closest > -.005 and closest < .002, "Hand misses or penetrates the thigh")


func verify() -> void:
	var trainer := preload("res://characters/PassengerTrainer.obj")
	var canvas := preload("res://characters/passenger_trainer.tres")
	assert(trainer.get_surface_count() == 1 and trainer.get_faces().size() <= 1400 * 3)
	assert(canvas.normal_enabled)
	for texture: Texture2D in [canvas.albedo_texture, canvas.normal_texture, canvas.roughness_texture]:
		assert(texture and texture.get_image().has_mipmaps())
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	var train = game.tram
	# Replaced vehicles must release their hidden cabins, passengers and lights.
	# Only the live exchanging passenger may wait in its original hidden frame.
	for child: Node in train.get_children():
		if child is Node3D and not child.visible:
			assert(child == train.onboard_rider.get_parent())
			assert(child.get_children() == [train.onboard_rider])
	for sound: AudioStreamPlayer3D in [train.rolling_sound, train.door_chime]:
		assert(sound.get_parent() == train.sections[1])
	for sound: AudioStreamPlayer3D in [train.return_rolling_sound, train.return_door_chime]:
		assert(sound.get_parent() == train.return_sections[1])
	for light in game.traffic_headlights: assert(is_instance_valid(light))
	for garment in game.wardrobe.garments: assert(is_instance_valid(garment))
	var instanced_seats := "--experimental-tram-seats" in OS.get_cmdline_user_args()
	for car: Node3D in train.sections + train.return_sections:
		var groups := car.find_children("Static seat instances*", "MultiMeshInstance3D", false, false)
		assert((not groups.is_empty()) == instanced_seats, "Seat instancing must follow its explicit flag")
		if not instanced_seats: continue
		var counted := 0
		for group: MultiMeshInstance3D in groups:
			var sources: Array = group.get_meta(preload("res://scripts/tram_seat_instances.gd").SOURCES_META)
			counted += sources.size()
			for part: MeshInstance3D in sources:
				assert(part.layers == 0 and part.is_visible_in_tree(), "Render layers must retain seat children")
				assert(group.material_override != part.get_active_material(0), "Original private finishes remain independent")
				assert(group.multimesh.custom_aabb.grow(.00001).encloses(preload("res://scripts/tram_seat_instances.gd").local_pose(car,part) * part.get_aabb()))
		assert(car.get_meta("tram_seat_instance_counts") == Vector2i(counted,groups.size()))
		assert(preload("res://scripts/tram_seat_instances.gd").build(car) == Vector2i.ZERO, "Preparing a car twice must be harmless")
	if train.long_main_bogies.size() != 4 or train.long_return_bogies.size() != 4:
		push_error("Missing full-length train at startup")
		quit(1)
		return
	if train.section_axles.size() != 8 or train.return_axles.size() != 8:
		push_error("A full-length consist is missing wheelsets")
		quit(1)
		return
	var track_length: float = train.track.get_baked_length()
	for next_stop in train.stops.size():
		var previous := posmod(next_stop - 1, train.stops.size())
		var old_from: float = train.short_model_stops[previous]
		var old_leg := fposmod(train.short_model_stops[next_stop] - old_from, track_length)
		var new_from: float = train.stops[previous]
		var new_leg := fposmod(train.stops[next_stop] - new_from, track_length)
		if not is_equal_approx(train.restore_trip_distance(fposmod(old_from + old_leg * .5, track_length),
				next_stop, 1), fposmod(new_from + new_leg * .5, track_length)):
			push_error("The old save resumed on the wrong part of the track")
			quit(1)
			return
	var stroller := preload("res://environment/barnvagn.glb").instantiate() as Node3D
	root.add_child(stroller)
	var stroller_bounds: AABB = game._model_bounds(stroller, stroller)
	stroller.free()
	for service: Array in [train.sections, train.return_sections]:
		var collector := service[1].get_node("Roof pantograph") as MeshInstance3D
		assert(collector.mesh == train.sections[1].get_node("Roof pantograph").mesh)
		assert(collector.mesh.get_surface_count() == 3)
		var bounds_roof := collector.get_aabb()
		assert(absf(bounds_roof.position.y - 3.34) < .005)
		assert(absf(bounds_roof.end.y - 4.19) < .001)
		var contacts := collector.mesh.surface_get_arrays(1)[Mesh.ARRAY_VERTEX] as PackedVector3Array
		for strip_z in [2.401, 2.499]:
			for x in [-.59, .59]:
				for offset in [-.0225, .0225]:
					var corner := Vector3(x, 4.19, strip_z + offset)
					var found := false
					for vertex in contacts:
						if vertex.is_equal_approx(corner):
							found = true
							break
					assert(found, "Both carbon strips must reach the contact wire")
		var bay := service[1].get_node("Stroller bay") as MeshInstance3D
		var bay_bounds := bay.transform * bay.get_aabb()
		if bay_bounds.size.x < stroller_bounds.size.x or bay_bounds.size.z < stroller_bounds.size.z \
				or bay_bounds.end.x >= -.50:
			push_error("The stroller bay does not fit the pram clear of the aisle")
			quit(1)
			return
		for i in service.size():
			var car: Node3D = service[i]
			var roof := car.find_child("Rounded roof*", false, false) as MeshInstance3D
			var liner := car.get_node_or_null("Saloon centre ceiling") as MeshInstance3D
			var poles := car.find_children("Vestibule grab pole*", "MeshInstance3D", false, false)
			if roof == null or liner == null or poles.size() != 4 \
					or absf((roof.transform * roof.get_aabb()).end.y - 3.34) > .005:
				push_error("A35 has the wrong roof profile or ceiling fixtures")
				quit(1)
				return
			if i != 1:
				var backing := car.find_child("Cab display backing*", false, false) as MeshInstance3D
				assert((backing.transform * backing.get_aabb()).position.y >= 2.67)
				var blades := car.find_children("Wiper blade*", "MeshInstance3D", true, false)
				assert(blades.size() == 2)
				for blade: MeshInstance3D in blades:
					var relative := car.global_transform.affine_inverse() * blade.global_transform
					assert((relative * blade.get_aabb()).end.y < 1.45, "Wipers must park below the driver")
				var roof_triangles := 0
				for pattern in ["Roof equipment*", "Roof grilles and mounts*"]:
					var pieces := car.find_children(pattern, "MeshInstance3D", false, false)
					assert(pieces.size() == 1, "Each end car needs two rigid roof batches")
					var part := pieces[0] as MeshInstance3D
					assert(part.mesh.get_surface_count() == 1)
					var bounds := part.transform * part.get_aabb()
					assert(bounds.position.y <= 3.34 and bounds.end.y > 3.52)
					roof_triangles += part.mesh.surface_get_array_index_len(0) / 3
				assert(roof_triangles > 0 and roof_triangles <= 2500)
			var liner_bottom := (liner.transform * liner.get_aabb()).position.y
			for pole: MeshInstance3D in poles:
				if absf((pole.transform * pole.get_aabb()).end.y - liner_bottom) > .02:
					push_error("Vestibule pole is detached from the ceiling liner")
					quit(1)
					return
			var seats := car.find_children("Moquette seat*", "MeshInstance3D", false, false)
			if seats.size() != (32 if i == 1 else 20):
				push_error("A35 seat count does not match the car layout")
				quit(1)
				return
			var grip_count := 0
			for chair: MeshInstance3D in seats:
				var grip := chair.get_node_or_null("Aisle seat grab loop") as MeshInstance3D
				if grip == null:
					continue
				grip_count += 1
				var bounds := chair.transform * grip.transform * grip.get_aabb()
				if (bounds.position.x < .252 and bounds.end.x > -.252) \
						or chair.find_children("*grab loop mount", "MeshInstance3D", false, false).size() != 2:
					push_error("Seat grip obstructs the aisle or is missing its mounts")
					quit(1)
					return
			if grip_count != (16 if i == 1 else 6):
				push_error("Missing seat grips along the aisle")
				quit(1)
				return
			var passengers := car.get_node("SeatedPassengers") as Node3D
			if passengers.get_child_count() != 3:
				push_error("Missing seated passengers")
				quit(1)
				return
			for rider: Node3D in passengers.get_children():
				check_resting_hands(rider)
				var hips := car.to_local(rider.to_global(Vector3(0, .64, 0)))
				if absf(hips.y - .978) > .005 or absf(hips.x) < .40:
					push_error("Passenger is out of the seat")
					quit(1)
					return
				for boot_name in ["Left boot", "Right boot"]:
					var boot := rider.get_node("Tram passenger legs").get_node(boot_name) as MeshInstance3D
					assert(boot.mesh == trainer and boot.material_override == canvas)
					var sole := boot.get_aabb().get_center()
					sole.y = boot.get_aabb().position.y
					var point := car.to_local(boot.to_global(sole))
					var floor_y := .525
					for housing: Node3D in car.get_children():
						if not housing.has_meta("wheel_housing"):
							continue
						var bounds: AABB = housing.transform * housing.get_aabb()
						if bounds.has_point(Vector3(point.x, .60, point.z)):
							floor_y = bounds.end.y
					if absf(point.y - floor_y) > .005:
						push_error("Passenger's shoe misses the floor")
						quit(1)
						return
		var beams: Array[Node] = service[0].find_children("Tram dipped beam*", "SpotLight3D", true, false)
		var rear_markers: Array[Node] = service[2].find_children("Marker light*", "MeshInstance3D", true, false)
		if beams.size() != 2 or rear_markers.size() != 2:
			push_error("Missing front or rear train lights")
			quit(1)
			return
		for beam: SpotLight3D in beams:
			if beam.global_basis.z.dot(service[0].global_basis.z) < .95:
				push_error("Train headlight points away from the track ahead")
				quit(1)
				return
		for marker: MeshInstance3D in rear_markers:
			var finish := marker.material_override as StandardMaterial3D
			if finish == null or not finish.emission_enabled or finish.emission != Color("#f52029"):
				push_error("Train rear marker is not red")
				quit(1)
				return
		for time in [1, 0]:
			game.time_mode = time
			game._update_daylight(0.0)
			if not beams.all(func(beam: SpotLight3D): return beam.visible == (time == 1) and (beam.light_energy > 0.0) == (time == 1)):
				push_error("Train headlights did not follow day and night")
				quit(1)
				return
	for indicators: Array in [train.cab_indicators, train.long_return_indicators]:
		if indicators.size() != 2:
			push_error("Missing indicators at one end")
			quit(1)
			return
		for pair in indicators:
			if pair.left.size() != 1 or pair.right.size() != 1:
				push_error("Missing indicator on one side")
				quit(1)
				return
			for flash: MeshInstance3D in [pair.left[0], pair.right[0]]:
				var lens := flash.get_parent() as MeshInstance3D
				assert(lens.name.begins_with("Tram amber lens") and flash.mesh == lens.mesh)
				assert((flash.transform * flash.get_aabb()).get_center().is_equal_approx(lens.get_aabb().get_center()))
			pair.advance(-1, .1, false)
			if not pair.left[0].visible or pair.right[0].visible:
				push_error("Incorrect indicator side")
				quit(1)
				return
	print("Verified day/night dipped beams, red rear markers and amber indicators on both full-length trains.")
	var main_displays: Array[Label3D] = [train.front_display, train.rear_display, train.next_stop_display]
	main_displays.append_array(train.interior_displays)
	if main_displays.size() != 6 or train.return_displays.size() != 6:
		push_error("Missing full-length train displays")
		quit(1)
		return
	var initial_locale := TranslationServer.get_locale()
	assert(train.find_children("Door notice*", "Node3D", true, false).is_empty(),
		"The removed vestibule sign must not remain on either train or the fallback model")
	for label: Label3D in train.find_children("*", "Label3D", true, false):
		assert(not label.text.contains("Ekerö"), "The removed Ekerö caption must not remain in the tram")
	for locale in ["sv", "en", "de", "es", "fr", "fi", "nb"]:
		TranslationServer.set_locale(locale)
		for displays: Array in [main_displays, train.return_displays]:
			var destination: String = train.STATION_NAMES[train.next_stop if displays == main_displays else train.MEETING_STATIONS[0]]
			if not displays.all(func(display: Label3D): return display_matches_stop(display, destination)):
				push_error("A tram display did not fit the active language " + locale)
				quit(1)
				return
	TranslationServer.set_locale(initial_locale)
	print("Passenger displays on both trains fit the next-stop text in seven languages.")
	var main_closed := door_positions(train.sections)
	var return_closed := door_positions(train.return_sections)
	for stop in train.stops.size():
		train.stop_at_station(stop)
		if not doors_match(train.sections, main_closed, 0.0):
			push_error("A station jump left a main door open")
			quit(1)
			return
		train.advance(1.0, false, 0.0, 0.0)
		var expected: String = train.STATION_NAMES[train.next_stop]
		if not main_displays.all(func(display: Label3D): return display_matches_stop(display, expected)):
			push_error("Main train displays show the wrong next stop")
			quit(1)
			return
		var station: Node3D = train.stations[stop]
		var marks := station.find_children("Boarding chevron*", "MeshInstance3D", false, false)
		if marks.size() != 6:
			push_error("Missing platform markings")
			quit(1)
			return
		var count := 0
		for car: Node3D in train.sections:
			var steps := car.find_children("Boarding step*", "MeshInstance3D", false, false)
			for step: MeshInstance3D in steps:
				if step.visible:
					if step.position.x <= 0.0:
						push_error("Step on track side")
						quit(1)
						return
					count += 1
					var z := station.to_local(step.global_position).z
					var aligned := marks.filter(func(mark: Node3D): return absf(absf(mark.position.z - z) - .13) < .02)
					if aligned.size() != 2:
						push_error("Platform markings do not match the door")
						quit(1)
						return
		if count != 3 or not doors_match(train.sections, main_closed, 1.0):
			push_error("Expected three open platform doors at stop %d" % stop)
			quit(1)
			return
		if train.open_station() != stop:
			push_error("The stopped train should allow boarding on the platform")
			quit(1)
			return
		var onboard: Node3D = train.onboard_rider
		var waiting: Node3D = train.platform_riders[stop]
		var onboard_pose := onboard.transform
		var waiting_pose := waiting.transform
		train.velocity = .1
		train.advance(.1, true, 0.0, 1.0)
		if train.open_station() != -1 or not doors_match(train.sections, main_closed, 0.0) \
				or not onboard.transform.is_equal_approx(onboard_pose) or not waiting.transform.is_equal_approx(waiting_pose):
			push_error("A moving manual train opened a door or started a passenger exchange")
			quit(1)
			return
		train.velocity = 0.0
		var length: float = train.track.get_baked_length()
		train.distance = fposmod(train.stops[stop] + 35.0, length)
		train.place_sections()
		train.advance(0.0, true, 0.0, 1.0)
		if train.open_station() != -1 or not doors_match(train.sections, main_closed, 0.0):
			push_error("A manual train stopped away from the platform offered boarding")
			quit(1)
			return
		train.dwell = 0.0
		train.velocity = 1.2
		for frame in 20:
			train.advance(.1, true, 0.0, 1.0)
			if is_zero_approx(train.velocity):
				break
		if train.open_station() != -1 or not is_zero_approx(train.velocity) \
				or not doors_match(train.sections, main_closed, 0.0):
			push_error("A manual brake stop away from the platform opened its doors")
			quit(1)
			return
		train.stop_at_station(stop)
		for frame in 51:
			train.advance(.1, true, 0.0, 1.0)
		if waiting.get_parent() != train.sections[0] or onboard.get_parent() != station:
			push_error("Passengers did not exchange places at a correctly aligned stop")
			quit(1)
			return
	var articulation := preload("res://scripts/tram_articulation.gd")
	var return_length: float = train.return_track.get_baked_length()
	var saved_return_distance: float = train.return_distance
	for index in train.return_stops.size():
		var station: Node3D = train.stations[train.MEETING_STATIONS[index]]
		var marks := station.find_children("Return door chevron*", "MeshInstance3D", false, false)
		train.return_distance = train.return_stops[index]
		articulation.place(train.return_track, train.return_stops[index], return_length,
			train.return_sections, train.long_return_joints, train.long_return_bogies)
		train.long_return_door_pose.call(station, 0.0, 1.0)
		var count := 0
		for car: Node3D in train.return_sections:
			for step: Node3D in car.find_children("Boarding step*", "MeshInstance3D", false, false):
				if not step.visible:
					continue
				count += 1
				var z := station.to_local(step.global_position).z
				if marks.filter(func(mark: Node3D): return absf(absf(mark.position.z - z) - .13) < .02).size() != 2:
					push_error("Return platform markings do not match the door")
					quit(1)
					return
		var middle: Node3D = train.return_sections[1]
		var platform_side := signf(middle.to_local(station.get_node("Island platform").global_position).x)
		if count != 3 or not doors_match(train.return_sections, return_closed, platform_side):
			push_error("Return door leaves or steps opened incorrectly")
			quit(1)
			return
		var other_station: Node3D = train.stations[train.MEETING_STATIONS[1 - index]]
		train.long_return_door_pose.call(other_station, 0.0, 1.0)
		if not doors_match(train.return_sections, return_closed, 0.0):
			push_error("A stopped train opened its doors away from the platform")
			quit(1)
			return
		train.long_return_door_pose.call(station, 0.0, 1.0)
		train.long_return_door_pose.call(station, .1, 1.0)
		if not doors_match(train.return_sections, return_closed, 0.0):
			push_error("A moving return train left a door open")
			quit(1)
			return
		for car: Node3D in train.return_sections:
			for step: Node3D in car.find_children("Boarding step*", "MeshInstance3D", false, false):
				if step.visible:
					push_error("A moving return train left a step extended")
					quit(1)
					return
	train.return_distance = saved_return_distance
	articulation.place(train.return_track, train.return_distance, return_length,
		train.return_sections, train.long_return_joints, train.long_return_bogies)
	train.return_wait_seconds = train.STOP_DURATION * 2.0
	var no_traffic: Array[AABB] = []
	train._advance_return_train(.1, no_traffic, true)
	var return_destination: String = train.STATION_NAMES[train.MEETING_STATIONS[train.return_stop]]
	if train.return_stop != 1 or not train.return_displays.all(func(display: Label3D): return display_matches_stop(display, return_destination)):
		push_error("Return displays did not update on departure")
		quit(1)
		return
	print("Two full-length trains on ordinary startup, three platform doors at each of four stops.")
	game._finish_quit(false)
