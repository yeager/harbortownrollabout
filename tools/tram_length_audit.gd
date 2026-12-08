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
	for route: Curve3D in [tram.track,tram.return_track]:
		var max_angle := 0.0
		var tightest_position := Vector3.ZERO
		var overlapping_stations: Dictionary[String, bool] = {}
		var span := route.get_baked_length()
		var platforms: Array[AABB] = []
		for station: Node3D in tram.stations:
			var deck: MeshInstance3D = station.get_node("Island platform")
			platforms.append(deck.global_transform*deck.get_aabb())
		for sample in ceili(span*4):
			var offset := sample*.25
			var first: Transform3D = tram._tram_car_pose(route,offset,half_wheelbase)
			var second: Transform3D = tram._tram_car_pose(route,offset-spacing,half_wheelbase)
			var angle := first.basis.z.angle_to(second.basis.z)
			if angle > max_angle:
				max_angle = angle
				tightest_position = first.origin.lerp(second.origin,.5)
			var reach: float = tram.CAB_REACH*ratio
			# Sample the sides of the end-car envelope at platform height.
			for longitudinal in [-reach, -reach*.5,0.0,reach*.5,reach]:
				for side in [-1,1]:
					var point := first * Vector3(side*1.25,.12,longitudinal)
					for i in platforms.size():
						if platforms[i].has_point(point):
							overlapping_stations[tram.STATION_NAMES[i]] = true
		print("%s, %.1f m: largest sampled joint angle %.1f degrees near %s; platform intersections: %s" % [
			"Main route" if route == tram.track else "Return route",
			span,rad_to_deg(max_angle),tightest_position,overlapping_stations.keys()])
	game._finish_quit(false)
