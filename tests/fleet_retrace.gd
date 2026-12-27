extends SceneTree
## A player takes the free bay after the estate has started its turn.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var options := OS.get_cmdline_user_args()
	if "--resume" in options:
		game._resume_road_checkpoint()
	else:
		game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.ui.hide()
	var id: int = game.CLASSIC_ESTATE
	var car: Node3D = game.parked_cars[id]
	var lot = game.fleet_apron
	var home: Transform3D = game.fleet_home_registry[id].pose
	var spare := home
	spare.origin.x -= game.WESTERN_PITCH
	if "--resume" in options:
		assert(lot.active == id and game.fleet_apron_route.retracing)
		await retreat(game, car, home)
		print("Recovered retreat reached its origin")
		game._finish_quit(false)
		return
	for inbound in [false, true]:
		var origin := spare if inbound else home
		var destination := home if inbound else spare
		game._set_parked_pose(id, origin)
		game.ambulance.position = Vector3(-298, -.1, -85)
		lot.delay = 0
		lot.returning = inbound
		lot.tick(game, .05)
		assert(lot.active == id)
		var route = game.fleet_apron_route
		for i in 60:
			lot.tick(game, .05)
		assert(route.cursor > 40 and route.cursor < 61)
		game.ambulance.transform = destination
		var held := 0
		for i in 700:
			var old: int = route.cursor
			lot.tick(game, .05)
			if old == route.cursor:
				held += 1
			else:
				held = 0
			if held == 60:
				# The original space becomes occupied during the wait.
				var person: Node3D = game.shoe_owner
				var previous := person.transform
				var shown := person.visible
				person.show()
				person.position = origin.origin + Vector3.BACK * 1.8
				var stopped := car.transform
				for tick in 160:
					lot.tick(game, .05)
					assert(not route.retracing and car.transform == stopped)
				person.transform = previous
				person.visible = shown
				held += 160
			if route.retracing:
				break
		assert(route.retracing and held >= 100, str("No safe retreat at ", route.cursor, " held ", held))
		print("Blocked at step ", route.cursor, " for ", held, " ticks")
		if "--save" in options:
			game._finish_quit(true)
			return
		await retreat(game, car, origin)
	print("Both blocked trips retraced safely")
	game._finish_quit(false)

func retreat(game, car: Node3D, origin: Transform3D) -> void:
	var lot = game.fleet_apron
	var route = game.fleet_apron_route
	var stopped := car.transform
	var label := "in" if route.returning else "out"
	await capture(game, origin, label + "-stop")
	var person: Node3D = game.shoe_owner
	var saved := person.transform
	var shown := person.visible
	person.show()
	person.position = route.sample(route.cursor - 1).origin
	for i in 40:
		lot.tick(game, .05)
		assert(car.transform == stopped)
	person.transform = saved
	person.visible = shown
	for frame in 800:
		var old: int = route.cursor
		var from := car.position
		lot.tick(game, .05)
		assert(route.cursor == old or route.cursor == old - 1)
		assert(from.distance_to(car.position) < .07)
		if frame == 52:
			await capture(game, origin, label + "-moving")
		if lot.active < 0:
			break
	assert(route.cursor == 0 and lot.active < 0)
	assert(car.transform == origin)
	await capture(game, origin, label + "-parked")
	assert(car.get_node_or_null("Driver") == null)

func capture(game, origin: Transform3D, label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var center := Vector3(-302, origin.origin.y, -66)
	game.camera.look_at_from_position(center + Vector3(1, 8, 10), center)
	game._update_parked_render_distance()
	for i in 6:
		await process_frame
		await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("user://retreat-" + label + ".png") == OK)
