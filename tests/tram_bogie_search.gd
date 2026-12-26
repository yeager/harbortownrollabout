extends SceneTree

const Art := preload("res://scripts/tram_articulation.gd")

func _initialize() -> void:
	verify.call_deferred()

func original_search(route: Curve3D, at: float, length: float, hinge: Vector3, side: int) -> float:
	var low := 7.0
	var high := 16.0
	for _iteration in 15:
		var along := (low + high) * .5
		var trial := Art._bogie_center(route, at - side * along, length)
		if trial.distance_to(hinge) < Art.OUTER_HINGE_TO_BOGIE:
			low = along
		else:
			high = along
	return at - side * (low + high) * .5

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	var tram = game.tram
	var cases := 0
	for route: Curve3D in [tram.track, tram.return_track]:
		var length := route.get_baked_length()
		for i in ceili(length / .37):
			var at := i * .37
			var front := Art._bogie_center(route, at + Art.MIDDLE_BOGIE_OFFSET, length)
			var rear := Art._bogie_center(route, at - Art.MIDDLE_BOGIE_OFFSET, length)
			var middle := Art._middle_pose(front, rear)
			for side in [-1, 1]:
				var hinge := middle * Vector3(0, 0, side * Art.MIDDLE_HALF_HINGE_SPAN)
				var expected := original_search(route, at, length, hinge, side)
				var actual := Art._outer_bogie_offset(route, at, length, hinge, side)
				if absf(expected - actual) > .00000001:
					printerr("Bogie offset mismatch at ", at, " side ", side)
					quit(1)
					return
				cases += 1
	print("Bogie offsets match the original search across ", cases, " route cases")
	game.queue_free()
	await process_frame
	quit()
