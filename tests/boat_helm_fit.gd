extends SceneTree

func _initialize() -> void:
	create_timer(150).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	assert(game.launch.find_children("Gauge tick*", "MeshInstance3D", true, false).size() == 14)
	for part: MeshInstance3D in game.launch.find_children("Gauge tick*", "MeshInstance3D", true, false):
		assert(part.visibility_range_end >= 12.0)
	assert(game.outboard.find_child("Outboard cowling", true, false).get_active_material(0) is ShaderMaterial)
	for label in ["Launch speed gauge", "Launch tachometer"]:
		var gauge := game.launch.find_child(label, true, false) as Node3D
		var details := gauge.find_children("*", "GeometryInstance3D", true, false)
		assert(details.size() == 6)
		for detail: GeometryInstance3D in details:
			assert(detail.visibility_range_end == 12.0 and detail.visibility_range_end_margin == 1.0)
	game.launch_engine_rpm = 3000.0
	game._update_launch_instruments(0.0)
	assert(is_zero_approx(game.launch_rpm_pointer.rotation.z))
	game._update_launch_instruments(9.0 / game.METRES_PER_SECOND_TO_KNOTS)
	assert(is_zero_approx(game.launch_speed_pointer.rotation.z))
	assert(game.launch_speed_reading.text == "9 kn")
	game.launch_engine_rpm = 0.0
	game._update_launch_instruments(0.0)
	game._update_launch_instruments(0.0)
	assert(is_equal_approx(game.launch_rpm_pointer.rotation.z, -2.10))
	assert(is_equal_approx(game.launch_speed_pointer.rotation.z, -2.10))
	var hull := game.launch.find_child("Open V hull", true, false) as MeshInstance3D
	var ivory_found := false
	for surface in hull.mesh.get_surface_count():
		var base := hull.mesh.surface_get_material(surface) as StandardMaterial3D
		var finish := hull.get_active_material(surface) as StandardMaterial3D
		if base.resource_name == "Ivory gelcoat":
			assert(finish != base and finish.clearcoat_enabled)
			assert(finish.albedo_color.is_equal_approx(Color("#c6cbc9")))
			var benches := game.launch.find_children("Bench locker*", "MeshInstance3D", true, false) as Array[Node]
			assert(benches.size() == 2)
			for bench: MeshInstance3D in benches:
				assert(bench.get_active_material(0) == finish)
			ivory_found = true
		else:
			assert(finish.albedo_color == base.albedo_color)
	assert(ivory_found)
	for label in ["Centre console", "Outboard cowling", "Forward casting deck", "Bow locker lid"]:
		var piece := game.launch.find_child(label, true, false) as MeshInstance3D
		var paint := piece.get_active_material(0) as ShaderMaterial
		assert(paint.get_shader_parameter("gelcoat").is_equal_approx(game.LAUNCH_GELCOAT))
	for label in ["Forward casting deck", "Bow locker lid"]:
		var panel := game.launch.find_child(label, true, false) as MeshInstance3D
		var grip := panel.material_override as ShaderMaterial
		assert(grip and grip.shader == preload("res://environment/motorboat_deck.gdshader"))
		assert(grip.get_shader_parameter("half_size").is_equal_approx(panel.get_aabb().size * .5))
		assert(panel.get_aabb().get_center().is_zero_approx())
	var shells := 0
	var shared_panel: ShaderMaterial
	for part: MeshInstance3D in game.launch.find_children("Backrest*", "MeshInstance3D", true, false):
		var source := part.mesh.surface_get_material(0)
		if source.resource_name == "Ivory gelcoat":
			var panel := part.get_surface_override_material(0) as ShaderMaterial
			assert(panel and panel.shader == preload("res://environment/motorboat_backrest.gdshader"))
			assert(panel.get_shader_parameter("upholstery") == preload("res://environment/motorboat_backrest.svg"))
			assert(not shared_panel or panel == shared_panel)
			shared_panel = panel
			shells += 1
		else:
			assert(part.get_active_material(0) == source, "Preserve the imported upholstery seams")
	assert(shells == 2)
	for alma in [false, true]:
		game._select_player_profile(alma, false)
		for police in [false, true, false]:
			game._select_police_boat(police)
			if not check_seat(game, alma, police):
				push_error("Skipper pose failed to match the active seat, deck or roof.")
				quit(1)
				return
			var helm: MeshInstance3D = game.police_helm if police else game.launch_helm
			var longest := 0.0
			var grip_error := 0.0
			for turn in [0.0, -.85, .85]:
				game._pose_launch_helm(turn)
				for arm: Node3D in game.skipper.get_meta("arms"):
					var hand: Node3D = arm.get_node("Hand")
					longest = maxf(longest, hand.position.length())
					var target := helm.to_global(Vector3(-signf(arm.position.x) * .145, 0, 0))
					grip_error = maxf(grip_error, target.distance_to(hand.to_global(game.PALM_GRIP)))
			if longest <= 0.0 or longest >= .74 or grip_error > .001:
				push_error("Skipper pose exceeded arm reach or missed the helm.")
				quit(1)
				return
			print("CABIN alma=", alma, " police=", police, " arm_local=", longest, " palm_error_m=", grip_error)
		game._select_police_boat(false)
	game._finish_quit(false)


func check_seat(game, alma: bool, police: bool) -> bool:
	var skipper: Node3D = game.skipper
	skipper.show()
	var pose := "Alma" if alma else "Axel"
	var active_legs := pose + ("PatrolLegs" if police else "BoatLegs")
	var visible_poses: Array[Node] = []
	for legs in skipper.find_children("*Legs", "Node3D", false, false):
		if legs.visible:
			visible_poses.append(legs)
	if visible_poses.size() != 1 or visible_poses[0].name != active_legs:
		return false
	var cushion_name := "Helm seat cushion" if police else "Bench cushion"
	var cushion := game.launch.find_child(cushion_name, true, false) as MeshInstance3D
	var seat_bounds := boat_bounds(game.launch, cushion)
	var hip: Vector3 = game.launch.to_local(skipper.get_meta("legs")[0].global_position)
	if absf(hip.y - seat_bounds.end.y - .05) > .005:
		return false
	var roof_name := "Wheelhouse roof" if police else "Three bow sunshade"
	var roof := game.launch.find_child(roof_name, true, false) as MeshInstance3D
	var roof_bottom := boat_bounds(game.launch, roof).position.y
	if not police:
		var frame := game.launch.find_child("Sunshade frame and hinges", true, false) as MeshInstance3D
		assert(frame and frame.mesh.get_surface_count() == 1)
		assert(boat_bounds(game.launch, frame).end.y >= roof_bottom)
	var head_top := -INF
	for part: MeshInstance3D in skipper.find_children("*", "MeshInstance3D", true, false):
		if part.is_visible_in_tree() and (part.name in ["Face", "Hair", "LocalPortrait"] or part.name.contains("Cap")):
			head_top = maxf(head_top, boat_bounds(game.launch, part).end.y)
	if not police:
		print("Sunshade clearance ", pose, " ", roof_bottom - head_top)
		return is_finite(head_top) and roof_bottom - head_top >= .10
	var floor_mesh := game.police_boat.find_child("Wheelhouse floor", true, false) as MeshInstance3D
	var floor_top := boat_bounds(game.launch, floor_mesh).end.y
	var legs := skipper.get_node(active_legs)
	for label in ["Left boot", "Right boot"]:
		var boot := legs.get_node(label) as MeshInstance3D
		if absf(boat_bounds(game.launch, boot).position.y - floor_top) > .005:
			return false
	return is_finite(head_top) and roof_bottom - head_top >= .045

func boat_bounds(boat: Node3D, part: MeshInstance3D) -> AABB:
	return (boat.global_transform.affine_inverse() * part.global_transform) * part.get_aabb()
