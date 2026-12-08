extends SceneTree
## Pass an exported TramFullLength GLB after -- to measure the approach to each door.

const BoardingStep := preload("res://scripts/full_tram_boarding_step.gd")
const FullTramModel := preload("res://scripts/full_tram_model.gd")
const CAR_NAMES := FullTramModel.CAR_NAMES
const Geometry := preload("res://scripts/full_tram_geometry.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var source: Node3D
	if not args.is_empty():
		var state := GLTFState.new()
		var document := GLTFDocument.new()
		if args.size() != 1 or document.append_from_file(args[0], state) != OK:
			push_error("Expected a readable TramFullLength GLB.")
			quit(1)
			return
		source = document.generate_scene(state) as Node3D
	var train := FullTramModel.new()
	if not train.configure(source):
		train.free()
		push_error("Full-length tram is missing cars, doors, bogies or axles.")
		quit(1)
		return
	var doors: Array[Array] = []
	for car in train.cars:
		var leaves := car.find_children("Passenger sliding door leaf*", "Node3D", false, false)
		if leaves.size() != 4:
			train.free()
			quit(1)
			return
		var entrances: Array[Vector3] = []
		for side in [-1, 1]:
			var panel_count := 0
			var sum := Vector3.ZERO
			for leaf: Node3D in leaves:
				if signf(leaf.position.x) != side:
					continue
				var panel := leaf.find_child("Lower door panel*", false, false) as MeshInstance3D
				if panel == null:
					train.free()
					quit(1)
					return
				var bottom := panel.position.y + panel.get_aabb().position.y
				sum += leaf.position + Vector3(0, bottom - .025, 0)
				panel_count += 1
			if panel_count != 2:
				train.free()
				quit(1)
				return
			var sill := sum * .5
			for threshold: MeshInstance3D in car.find_children("Centre entry threshold*", "MeshInstance3D", false, false):
				if signf(threshold.position.x) == side:
					var bounds := threshold.get_aabb()
					var edge := bounds.position.x if side < 0 else bounds.end.x
					sill = threshold.transform * Vector3(edge, bounds.end.y, bounds.get_center().z)
			entrances.append(sill)
		doors.append(entrances)

	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	var tram = game.tram
	tram.add_child(train)
	var closed: Dictionary[Node3D, Vector3] = {}
	for car in train.cars:
		for leaf: Node3D in car.find_children("Passenger sliding door leaf*", "Node3D", false, false):
			closed[leaf] = leaf.position
	var bridge := train.cars[0].get_node("Sliding boarding step")
	var bridge_checks := 0
	for returning in [false, true]:
		var route: Curve3D = tram.return_track if returning else tram.track
		var span := route.get_baked_length()
		var signals = game.street_signals
		var signal_crossing: Dictionary = signals.tram_crossings[0]
		var saved_stage: int = signal_crossing.stage
		signal_crossing.stage = signals.Stage.WALK
		var road_offset: float = signal_crossing.return_offset if returning else signal_crossing.offset
		var approach_offset := fposmod(road_offset - signals.BOULEVARD_LINE - Geometry.TARGET_LENGTH * .5 - 2.0, span)
		var front := Geometry.route_envelope(route, approach_offset, span).y
		var near_gap: float = signals.tram_clearance(approach_offset, span, returning, front)
		var short_gap: float = signals.tram_clearance(approach_offset, span, returning)
		signal_crossing.stage = saved_stage
		if near_gap < 0.0 or near_gap > 4.0 or short_gap - near_gap < 10.0:
			push_error("Red signal did not use the leading end of the full-length train.")
			quit(1)
			return
		print("Full-length nose reaches red stop line in %.3f m (%s track)" % [
			near_gap, "return" if returning else "main"])
		var station_indices: Array = tram.MEETING_STATIONS if returning else range(tram.stations.size())
		for station_index: int in station_indices:
			var deck: MeshInstance3D = tram.stations[station_index].get_node("Island platform")
			var bounds := deck.get_aabb()
			var platform_pose: Transform3D = tram.global_transform.affine_inverse() * deck.global_transform
			# The reference point is over the middle of the platform rather than at
			# the leading cab's stop marker used by the shorter tram.
			var center := platform_pose * bounds.get_center()
			var offset := route.get_closest_offset(center)
			var envelope := Geometry.route_envelope(route, offset, span)
			var road_clearance := INF
			var crossing_clearance := INF
			for crossing: Dictionary in game.street_signals.tram_crossings:
				var road: float = crossing.return_offset if returning else crossing.offset
				var zebra: float = crossing.return_pedestrian_warning_offset if returning else crossing.pedestrian_warning_offset
				var half_width: float = tram.CROSSING_ROAD_WIDTH * .5
				road_clearance = minf(road_clearance, clearance_to_crossing(road, offset, span, envelope, half_width))
				crossing_clearance = minf(crossing_clearance, clearance_to_crossing(zebra, offset, span, envelope, 1.2))
			print("  Full tram road clearance %+.3f m, zebra clearance %+.3f m" % [road_clearance, crossing_clearance])
			train.place(route, offset, span)
			for scenario in [Vector2.ZERO, Vector2(.5, 0), Vector2(0, .3)]:
				train.doors.pose(route, offset + scenario.x, offset, scenario.y, deck, 1.0)
				for leaf: Node3D in closed:
					var car := leaf.get_parent() as Node3D
					var deck_center := deck.to_global(bounds.get_center())
					var faces_deck := signf(closed[leaf].x) == signf(car.to_local(deck_center).x)
					var moved := not leaf.position.is_equal_approx(closed[leaf])
					if moved != (faces_deck and scenario == Vector2.ZERO):
						push_error("Incorrect full-length door state at " + tram.STATION_NAMES[station_index])
						quit(1)
						return
			# Model a shortened platform that still reaches the middle door, and
			# decks on the correct side but beyond the train or too far from the rail.
			var short_deck := MeshInstance3D.new()
			short_deck.mesh = deck.mesh
			deck.get_parent().add_child(short_deck)
			short_deck.transform = deck.transform
			short_deck.scale.z *= .42
			var away := signf((deck.global_position - train.cars[0].global_position).dot(deck.global_basis.x))
			for displacement in [Vector2.ZERO, Vector2(0, 60), Vector2(away * 2.0, 0)]:
				short_deck.global_position = deck.to_global(Vector3(displacement.x, 0, displacement.y))
				train.doors.pose(route, offset, offset, 0.0, short_deck, 1.0)
				var expected_open := 2 if displacement == Vector2.ZERO else 0
				var open_leaves := 0
				for leaf: Node3D in closed:
					if leaf.position.is_equal_approx(closed[leaf]):
						continue
					if leaf.get_parent() != train.cars[0]:
						push_error("A door opened beyond the shortened platform at " + tram.STATION_NAMES[station_index])
						quit(1)
						return
					open_leaves += 1
				if open_leaves != expected_open or bridge.visible != (expected_open > 0) \
						or train.doors.doorway_centers_at(short_deck).size() != (1 if expected_open > 0 else 0):
					push_error("Wrong doors or step at a shortened or displaced platform.")
					quit(1)
					return
			short_deck.free()
			var approach := platform_pose.affine_inverse()
			var values: Array[String] = []
			for body in CAR_NAMES.size():
				var shell := train.cars[body].transform
				var first: Vector3 = approach * (shell * doors[body][0])
				var second: Vector3 = approach * (shell * doors[body][1])
				var sill := first if absf(first.x - bounds.get_center().x) < absf(second.x - bounds.get_center().x) else second
				var lip := bounds.position.x if sill.x < bounds.get_center().x else bounds.end.x
				if body == 0:
					for progress in [0.0, .35, .50, .64, .80, 1.0, .8, .5, 0.0]:
						train.doors.pose(route, offset, offset, 0.0, deck, progress)
						var tread: MeshInstance3D = bridge.tread
						if progress == 0.0:
							assert(not bridge.visible)
							continue
						var tip: Vector3 = approach * tram.to_local(tread.to_global(Vector3(.5, BoardingStep.THICKNESS * .5, 0)))
						var overlap := (tip.x - lip) * signf(lip - sill.x)
						assert(overlap <= BoardingStep.OVERLAP + .001)
						if overlap >= 0.0:
							assert(tip.y >= bounds.end.y)
						if progress == 1.0:
							assert(overlap >= .020 and tip.y - bounds.end.y <= .006)
							bridge_checks += 1
				var distance_from_end := minf(sill.z - bounds.position.z, bounds.end.z - sill.z)
				values.append("%s gap %.3f m, step %+.3f m, deck end %+.3f m" % [
					CAR_NAMES[body], absf(sill.x - lip), sill.y - bounds.end.y, distance_from_end])
			print("%s %s at %.2f m: %s" % [
				"Return" if returning else "Main", tram.STATION_NAMES[station_index], offset, " | ".join(values)])
	print("Verified doors and step at shortened and displaced platforms on both tracks.")
	print("Verified full extension and retraction for %d central platform doors." % bridge_checks)
	game._finish_quit(false)


func clearance_to_crossing(crossing: float, offset: float, span: float, envelope: Vector2, half_width: float) -> float:
	var relative := wrapf(crossing - offset, -span * .5, span * .5)
	return maxf(relative - half_width - envelope.y, envelope.x - (relative + half_width))
