extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func ring(game: Node3D) -> void:
	game.measured_speed = 5.0
	game._update_job_call(game.JOB_CALL_DELAY - .1)
	assert(not game.phone.errand_offer.visible)
	game._update_job_call(.2)
	assert(game.phone.job_ringtone.playing and game.phone.errand_offer.visible)
	assert(game.map_goal == Vector3.INF)
	game.phone.open_button.pressed.emit()
	assert(game.phone.accept_errand.is_visible_in_tree() and not game.phone.job_ringtone.playing)

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.vehicle_selector.get_child(game.FAMILY_ESTATE).pressed.emit()
	game.start_button.pressed.emit()
	game.set_process(false)
	var initial: int = game.wallet
	var points: int = game.delivery_points
	ring(game)
	game.phone.decline_errand.pressed.emit()
	assert(game.free_drive and not game.phone.handset.visible and game.errand_step == -1)
	assert(game.wallet == initial and game.map_goal == Vector3.INF)
	for request in [1, 2, 0]:
		ring(game)
		assert(game.phone.errand_offer.text == game.CITY_REQUESTS[request])
		assert(game.phone.take_job.text == "Other job")
		game.phone.accept_errand.pressed.emit()
		assert(not game.phone.handset.visible and not game.phone.take_job.visible)
		for stage in [request * 2, request * 2 + 1]:
			assert(game.errand_step == stage and game.map_goal == game.CITY_STOPS[stage])
			assert(game.phone.current_job == game.CITY_TASKS[stage])
			assert(game.road_checkpoint.get("errand_step") == stage)
			if stage == 3:
				game.mode = "menu"
				game._resume_road_checkpoint()
				assert(game.errand_step == stage and game.map_goal == game.CITY_STOPS[stage])
			game.ambulance.position = game.map_goal
			game.speed = 3.0
			game._update_route_arrows()
			game._update_job_call(2.0)
			assert(game.errand_step == stage and game.map_goal.is_finite())
			game.speed = 0.0
			game.measured_speed = 0.0
			game._update_job_call(.5)
			game._refresh_status()
			assert(game.arrival_progress.visible and game.arrival_progress.value > 0.0)
			assert(game.wallet == initial)
			game._update_job_call(.4)
		initial += 10
		points += 10
		game._update_job_call(2.0)
		assert(game.wallet == initial and game.delivery_points == points)
		assert(game.errand_step == -1 and not game.road_checkpoint.has("errand_step"))
	game._change_mission_vehicle(game.EVERYDAY[0])
	game._refresh_ui()
	ring(game)
	game.phone.accept_errand.pressed.emit()
	game.map_button.pressed.emit()
	game.get_node("TownMap").find_child("CancelRoute", true, false).pressed.emit()
	assert(game.errand_step == -1 and game.map_goal == Vector3.INF)
	assert(game.phone.current_job.is_empty() and game.wallet == initial)
	print("Three city errands, decline, rotation, moving stops, resume, rewards and map cancellation passed.")
	game._finish_quit(false)
