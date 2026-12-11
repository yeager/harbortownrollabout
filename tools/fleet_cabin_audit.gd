extends SceneTree
## Records measurements in metres from the production player and vehicle scenes.
## Usage: godot --headless --script res://tools/fleet_cabin_audit.gd -- /path/report.json

const SEAT_WORDS := ["cushion", "seat", "bench", "saddle", "backrest"]
const NON_SEAT_WORDS := ["fastener", "gasket", "spring", "rail saddle"]
const CAB_WORDS := ["roof", "hardtop", "glazing", "cab", "hull", "windscreen", "body", "shell"]

func _initialize() -> void:
	create_timer(180).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 1:
		printerr("Provide the output path for the cabin audit JSON.")
		quit(1)
		return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.free_drive = true
	var rows: Array[Dictionary] = []
	for index in game.VEHICLE_NAMES_ALL.size():
		game.traffic_occupant_random.seed = 1101
		game._change_mission_vehicle(index)
		game._load_vehicle_model()
		await process_frame
		game._sync_player_passengers()
		sample_passengers(game, index)
		for alma in [false, true]:
			game.play_as_alma = alma
			game._apply_player_appearance()
			game._refresh_ui()
			rows.append(measure(game, index, alma))
	var report := FileAccess.open(arguments[0], FileAccess.WRITE)
	if not report:
		printerr("Could not write cabin audit.")
		quit(1)
		return
	report.store_string(JSON.stringify(rows, "\t") + "\n")
	report.close()
	print("PASS: %d road vehicle/driver combinations recorded" % rows.size())
	game._finish_quit(false)

func sample_passengers(game: Node3D, index: int) -> void:
	var model: Node3D = game.vehicle_model
	var best := model.get_node_or_null("FreeDrivePassengers")
	if not best or index == game.BUS:
		return
	model.remove_child(best)
	for seed_value in [7, 11, 23, 41, 67, 83, 109, 127]:
		game.traffic_occupant_random.seed = seed_value
		game._sync_player_passengers()
		var candidate := model.get_node("FreeDrivePassengers")
		model.remove_child(candidate)
		if candidate.get_child_count() > best.get_child_count():
			best.free()
			best = candidate
		else:
			candidate.free()
	model.add_child(best)

func measure(game: Node3D, index: int, alma: bool) -> Dictionary:
	var actor: Node3D = game.ambulance
	var model: Node3D = game.vehicle_model
	var driver: Node3D = game.road_driver
	var driver_space: Transform3D = actor.global_transform.affine_inverse() * driver.global_transform
	var face := bounds_in(actor, driver.get_node("Face"))
	var head := face.merge(bounds_in(actor, driver.get_node("Hair")))
	var pelvis := driver_space * Vector3(0, .66, 0)
	var result := {
		"index": index,
		"name": game.VEHICLE_NAMES_ALL[index],
		"model": game.VEHICLE_SCENES_ALL[index],
		"driver": "Alma" if alma else "Axel",
		"visible_driver": driver.is_visible_in_tree(),
		"head_top_m": head.end.y,
	}
	var wheel_node := game.cabin_wheel as Node3D
	var wheel := Vector3.ZERO
	if is_instance_valid(wheel_node):
		wheel = actor.to_local(wheel_node.global_position)
		result["steering_source"] = "runtime pivot"
	else:
		for pattern in ["*steering wheel rim*", "*steering rim*", "*steering wheel*", "*handlebar*"]:
			var matches := model.find_children(pattern, "MeshInstance3D", true, false)
			if not matches.is_empty():
				var part := matches[0] as MeshInstance3D
				wheel = bounds_in(actor, part).get_center()
				result["steering_source"] = String(part.name)
				break
	if result.has("steering_source"):
		result["steering_lateral_m"] = wheel.x - pelvis.x
		result["steering_forward_m"] = pelvis.z - wheel.z
		result["steering_x_m"] = wheel.x
		var reaches: Array[float] = []
		for shoulder: Node3D in driver.get_meta("arms"):
			var hand := shoulder.get_node_or_null("Hand") as Node3D
			if shoulder.is_visible_in_tree() and hand and hand.is_visible_in_tree():
				reaches.append(shoulder.global_position.distance_to(hand.global_position))
		result["shoulder_to_hand_m"] = reaches
	var occupants: Array[Node3D] = []
	var passenger_group := model.get_node_or_null("FreeDrivePassengers")
	if passenger_group:
		for person in passenger_group.get_children():
			if person is Node3D and person.is_visible_in_tree():
				occupants.append(person)
	var seats: Dictionary = {}
	var cabin: Array[MeshInstance3D] = []
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree() or not part.mesh:
			continue
		if passenger_group and passenger_group.is_ancestor_of(part):
			continue
		var label := String(part.name).to_lower()
		if contains_word(label, SEAT_WORDS) and not contains_word(label, NON_SEAT_WORDS):
			seats[part.name] = bounds_in(actor, part)
		if contains_word(label, CAB_WORDS):
			cabin.append(part)
	result["seat_parts"] = seats.size()
	result["driver_cushion"] = closest_cushion(pelvis, seats)
	result["head_shell_candidates"] = shell_near_head(actor, head, cabin)
	var riders: Array[Dictionary] = []
	for passenger in occupants:
		var hip := actor.to_local(passenger.to_global(Vector3(0, .66, 0)))
		var head_bounds := bounds_in(actor, passenger.get_node("Face"))
		var hair := passenger.get_node_or_null("Hair") as MeshInstance3D
		if hair and hair.is_visible_in_tree():
			head_bounds = head_bounds.merge(bounds_in(actor, hair))
		riders.append({
			"name": String(passenger.name),
			"cushion": closest_cushion(hip, seats),
			"head_shell_candidates": shell_near_head(actor, head_bounds, cabin),
			"legs_forward_clearance_aabb_m": forward_seat_gap(actor, passenger, hip, seats, ["Bent trouser leg*"]),
			"boots_forward_clearance_aabb_m": forward_seat_gap(actor, passenger, hip, seats, ["Left boot*", "Right boot*"]),
		})
	result["passengers"] = riders
	return result

func bounds_in(actor: Node3D, mesh: MeshInstance3D) -> AABB:
	return (actor.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()

func contains_word(label: String, words: Array) -> bool:
	return words.any(func(word: String) -> bool: return label.contains(word))

func closest_cushion(hip: Vector3, seats: Dictionary) -> Dictionary:
	var score := INF
	var nearest := {}
	for label: String in seats:
		if contains_word(label.to_lower(), ["back", "belt", "wiper", "pedestal", "mount", "frame", "support", "runner", "buckle"]):
			continue
		var seat: AABB = seats[label]
		var point := seat.get_center()
		point.y = seat.end.y
		var distance := point.distance_squared_to(hip)
		if distance < score:
			score = distance
			nearest = {"part": label, "pelvis_to_top_m": hip.y - point.y,
				"lateral_m": hip.x - point.x, "longitudinal_m": hip.z - point.z}
	return nearest

func forward_seat_gap(actor: Node3D, person: Node3D, hip: Vector3,
		seats: Dictionary, mesh_patterns: Array[String]) -> Variant:
	var gap := INF
	for pattern in mesh_patterns:
		for part: MeshInstance3D in person.find_children(pattern, "MeshInstance3D", true, false):
			if not part.is_visible_in_tree() or not part.mesh:
				continue
			var limb := bounds_in(actor, part)
			for seat: AABB in seats.values():
				if seat.get_center().z > hip.z - .28:
					continue
				if limb.position.x > seat.end.x or limb.end.x < seat.position.x:
					continue
				if limb.position.y > seat.end.y or limb.end.y < seat.position.y:
					continue
				gap = minf(gap, limb.position.z - seat.end.z)
	return null if is_inf(gap) else gap

func shell_near_head(actor: Node3D, head: AABB, parts: Array[MeshInstance3D]) -> Array[Dictionary]:
	var hits: Array[Dictionary] = []
	var search_bounds := head.expand(Vector3(head.end.x, head.end.y + .95, head.end.z))
	for part in parts:
		if not bounds_in(actor, part).intersects(search_bounds):
			continue
		var to_part := part.global_transform.affine_inverse() * actor.global_transform
		var to_actor := to_part.affine_inverse()
		var vertices := part.mesh.get_faces()
		var clearances: Array[float] = []
		for x in [.15, .5, .85]:
			for z in [.15, .5, .85]:
				var sample := head.position + head.size * Vector3(x, .5, z)
				var local_from := to_part * sample
				var local_to := to_part * Vector3(sample.x, search_bounds.end.y, sample.z)
				var clearance := INF
				for i in range(0, vertices.size(), 3):
					var point: Variant = Geometry3D.segment_intersects_triangle(local_from, local_to,
						vertices[i], vertices[i + 1], vertices[i + 2])
					if point != null:
						clearance = minf(clearance, (to_actor * point).y - head.end.y)
				clearances.append(clearance)
		var minimum: float = clearances.min()
		if not is_inf(minimum):
			hits.append({
				"part": String(part.name),
				"center_ray_clearance_m": null if is_inf(clearances[4]) else clearances[4],
				"minimum_ray_clearance_m": minimum,
				"rays_hit": clearances.size() - clearances.count(INF),
			})
	return hits
