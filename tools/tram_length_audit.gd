extends SceneTree
## Sample a stretched three-section tram envelope on the current routes.
## This is an exploratory geometry check, not a dynamic collision test.

const TARGET_LENGTH := 30.8

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var tram = game.tram
	var ratio: float = TARGET_LENGTH/(2.0*(tram.CAR_SPACING+tram.CAB_REACH))
	var spacing: float = tram.CAR_SPACING*ratio
	var half_wheelbase: float = tram.HALF_WHEELBASE*ratio
	var end_reach: float = tram.CAB_REACH*ratio
	var middle_reach := spacing*.5
	var car_size := Vector2(2.5,end_reach+middle_reach)
	var car_center := Vector3(0,0,(middle_reach-end_reach)*.5)
	var platform_poses: Array[Transform3D] = []
	var platform_sizes: Array[Vector2] = []
	for station: Node3D in tram.stations:
		var deck: MeshInstance3D = station.get_node("Island platform")
		var bounds := deck.get_aabb()
		var pose := deck.global_transform
		pose.origin = pose * bounds.get_center()
		platform_poses.append(pose)
		platform_sizes.append(Vector2(bounds.size.x,bounds.size.z))
	for route: Curve3D in [tram.track,tram.return_track]:
		var max_angle := 0.0
		var full_joint_angle := 0.0
		var full_joint_location := Vector3.ZERO
		var tightest_position := Vector3.ZERO
		var overlapping_stations: Dictionary[String, bool] = {}
		var span := route.get_baked_length()
		var minimum_platform_gap := INF
		for sample in ceili(span*4):
			var offset := sample*.25
			var first: Transform3D = tram._tram_car_pose(route,offset,half_wheelbase)
			var second: Transform3D = tram._tram_car_pose(route,offset-spacing,half_wheelbase)
			var angle := first.basis.z.angle_to(second.basis.z)
			var middle: Transform3D = tram._tram_car_pose(route,offset,2.85)
			for side: float in [-1.0,1.0]:
				var middle_axis := -middle.basis.z * side
				var hinge := middle.origin + middle_axis * 5.35
				var bogie := sample_at_distance(route,offset,hinge,side,4.25)
				var end_axis := (bogie-hinge).normalized()
				var full_angle := middle_axis.angle_to(end_axis)
				if full_angle > full_joint_angle:
					full_joint_angle = full_angle
					full_joint_location = hinge
			if angle > max_angle:
				max_angle = angle
				tightest_position = first.origin.lerp(second.origin,.5)
			for end in [-1,1]:
				var footprint := first
				footprint.origin = first * (car_center*end)
				for i in platform_poses.size():
					var gap := projected_gap(footprint,car_size,platform_poses[i],platform_sizes[i])
					minimum_platform_gap = minf(minimum_platform_gap,gap)
					if gap <= 0.0:
						overlapping_stations[tram.STATION_NAMES[i]] = true
		print("%s, %.1f m: joint %.1f degrees near %s; platform clearance %.3f m; overlaps %s" % [
			"Main route" if route == tram.track else "Return route",
			span,rad_to_deg(max_angle),tightest_position,minimum_platform_gap,overlapping_stations.keys()])

		print("Four-bogie layout: joint %.1f degrees near %s" % [
			rad_to_deg(full_joint_angle),full_joint_location])

	var main_route: Curve3D = tram.track
	var return_route: Curve3D = tram.return_track
	var return_span := return_route.get_baked_length()
	var meeting_gap := INF
	var meeting_location := Vector3.ZERO
	# Both directions can reach a given segment at different times. Compare nearby
	# end-car poses independently instead of assuming they meet only at stations.
	for sample in ceili(main_route.get_baked_length()*4):
		var main_car: Transform3D = tram._tram_car_pose(main_route,sample*.25,half_wheelbase)
		var nearby := return_route.get_closest_offset(main_car.origin)
		for step in range(-64,65):
			var return_offset := fposmod(nearby+step*.25,return_span)
			var return_car: Transform3D = tram._tram_car_pose(return_route,return_offset,half_wheelbase)
			for main_end in [-1,1]:
				for return_end in [-1,1]:
					var main_footprint := main_car
					var return_footprint := return_car
					main_footprint.origin = main_car * (car_center*main_end)
					return_footprint.origin = return_car * (car_center*return_end)
					var gap := projected_gap(main_footprint,car_size,return_footprint,car_size)
					if gap < meeting_gap:
						meeting_gap = gap
						meeting_location = main_footprint.origin.lerp(return_footprint.origin,.5)
	print("Opposing end-car footprints: smallest separating projection %.3f m near %s" % [meeting_gap,meeting_location])
	game._finish_quit(false)

# The end body shares the hinge with the middle body. Place its bogie
# on the rail at the model's fixed hinge-to-bogie distance.
func sample_at_distance(route: Curve3D, offset: float, hinge: Vector3,
		direction: float, distance: float) -> Vector3:
	var lower := 5.35
	var upper := 15.0
	for iteration in 16:
		var step := (lower+upper)*.5
		var point := route.sample_baked(fposmod(offset+direction*step,route.get_baked_length()))
		if point.distance_to(hinge) < distance:
			lower = step
		else:
			upper = step
	return route.sample_baked(fposmod(offset+direction*(lower+upper)*.5,route.get_baked_length()))

func projected_gap(first: Transform3D, first_size: Vector2, second: Transform3D, second_size: Vector2) -> float:
	var offset := second.origin-first.origin
	var gap := -INF
	for axis in [first.basis.x,first.basis.z,second.basis.x,second.basis.z]:
		var first_reach := absf(axis.dot(first.basis.x))*first_size.x + absf(axis.dot(first.basis.z))*first_size.y
		var second_reach := absf(axis.dot(second.basis.x))*second_size.x + absf(axis.dot(second.basis.z))*second_size.y
		gap = maxf(gap,absf(axis.dot(offset))-(first_reach+second_reach)*.5)
	return gap
