extends SceneTree
## Compare the accelerated searches with the original 16-step bisection.

const Geometry := preload("res://scripts/full_tram_geometry.gd")

func _initialize() -> void:
	verify.call_deferred()

func reference_half_arc(route: Curve3D, at: float, span: float) -> float:
	var low := Geometry.INNER_BOGIE_SPACING * .5
	var high := Geometry.HINGE_OFFSET
	for iteration in 16:
		var step := (low + high) * .5
		var forward := Geometry.sample_track(route, at + step, span)
		var rear := Geometry.sample_track(route, at - step, span)
		if forward.distance_to(rear) < Geometry.INNER_BOGIE_SPACING:
			low = step
		else:
			high = step
	return (low + high) * .5

func reference_outer(route: Curve3D, at: float, span: float, hinge: Vector3, side: float) -> Vector3:
	var low := Geometry.HINGE_OFFSET
	var high := 15.0
	for iteration in 16:
		var step := (low + high) * .5
		if Geometry.sample_track(route, at + side * step, span).distance_to(hinge) < Geometry.HINGE_TO_OUTER_BOGIE:
			low = step
		else:
			high = step
	return Geometry.sample_track(route, at + side * (low + high) * .5, span)

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button): await process_frame
	game.set_process(false)
	var routes: Array[Curve3D] = [game.tram.track, game.tram.return_track]
	var cases := 0
	for route in routes:
		var span := route.get_baked_length()
		for i in ceili(span / .37):
			var at := i * .37
			var expected := reference_half_arc(route, at, span)
			var actual := Geometry.inner_bogie_half_arc(route, at, span)
			if absf(expected - actual) > 1e-10:
				printerr("Inner search mismatch at ", at, ": ", expected, " / ", actual)
				quit(1)
				return
			var front := Geometry.sample_track(route, at + expected, span)
			var rear := Geometry.sample_track(route, at - expected, span)
			var center := (front + rear) * .5
			var forward := rear.direction_to(front)
			for side: float in [-1.0, 1.0]:
				var hinge := center + forward * side * Geometry.HINGE_OFFSET
				var old := reference_outer(route, at, span, hinge, side)
				var result := Geometry.outer_bogie_point(route, at, span, hinge, side)
				if old.distance_to(result) > .0002:
					printerr("Outer search mismatch at ", at, " side ", side)
					quit(1)
					return
			cases += 1
	print("FULL_TRAM_SEARCH_PASS route_offsets=", cases)
	game.queue_free()
	await process_frame
	quit()
