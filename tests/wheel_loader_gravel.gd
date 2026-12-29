extends SceneTree

const SCENE := preload("res://main.tscn")

func _initialize() -> void:
	create_timer(120).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var game = SCENE.instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.WHEEL_LOADER)
	game._start_game()
	game.set_process(false)
	check_loader_finishes(game.vehicle_model)
	var sand: Node3D = game.excavation_sand
	var initial: int = sand.remaining
	var coins: int = game.wallet
	assert(game.phone.current_job == game.LOADER_GRAVEL_LOAD)
	assert(not game.phone.take_job.visible and game.mission_marker.visible)
	game.phone.town_activity_alternative.pressed.emit()
	assert(sand.remaining == initial and not game.loader_contact.playing)
	approach(game, game.LOADER_GRAVEL_PICKUP)
	game.phone.town_activity_alternative.pressed.emit()
	assert(sand.remaining == initial - 1 and sand.loader_carrying)
	assert(game.loader_gravel.visible and not sand.cargo.visible)
	assert(game.loader_contact.playing and game.loader_contact.stream.resource_path.ends_with("gravel_scoop.wav"))
	game._advance_loader_bucket(.1)
	assert(game.loader_contact.global_position.is_equal_approx(game.loader_gravel.global_position))
	assert(game.phone.current_job == game.LOADER_GRAVEL_UNLOAD)
	game.queue_free()
	await process_frame
	game = SCENE.instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	game.set_process(false)
	check_loader_finishes(game.vehicle_model)
	sand = game.excavation_sand
	assert(sand.loader_carrying and sand.remaining == initial - 1 and game.loader_gravel.visible)
	assert(not sand.cargo.visible and game.wallet == coins and not game.loader_contact.playing)
	game._advance_loader_bucket(.05)
	assert(game.loader_hydraulics.playing)
	var lift_pitch: float = game.loader_hydraulics.pitch_scale
	var lift_gain: float = game.loader_hydraulics.volume_db
	var low: Vector3 = game.loader_hydraulics.global_position
	assert(game.vehicle_model.to_local(low).z > 0)
	game._toggle_pause()
	assert(not game.loader_hydraulics.playing)
	game._toggle_pause()
	assert(not game.loader_hydraulics.playing)
	game._advance_loader_bucket(.05)
	assert(game.loader_hydraulics.playing)
	for i in 80:
		game._advance_loader_bucket(1.0 / 60.0)
		if i == 29:
			assert(game.loader_hydraulics.global_position.y > low.y + .1)
			assert(game.loader_hydraulics.volume_db > lift_gain and game.loader_hydraulics.pitch_scale > lift_pitch)
	assert(game.loader_bucket_progress == 1.0)
	assert(not game.loader_hydraulics.playing)
	carry_to_deck(game)
	game.phone.town_activity_alternative.pressed.emit()
	game.phone.town_activity_alternative.pressed.emit()
	assert(not sand.loader_carrying and not game.loader_gravel.visible)
	assert(sand.delivered == 1 and sand.remaining + sand.delivered == initial)
	assert(game.loader_contact.playing and game.loader_contact.stream.resource_path.ends_with("gravel_drop.wav"))
	game._advance_loader_bucket(.05)
	assert(game.loader_hydraulics.playing and game.loader_hydraulics.pitch_scale < lift_pitch)
	for i in 80:
		game._advance_loader_bucket(1.0 / 60.0)
	assert(game.loader_bucket_progress == 0.0 and not game.loader_hydraulics.playing)
	assert(game.wallet == coins + 10 and game.phone.delivery_receipts.count(game.LOADER_GRAVEL_RECEIPT) == 1)
	game.queue_free()
	await process_frame
	game = SCENE.instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	assert(game.wallet == coins + 10 and game.phone.delivery_receipts.count(game.LOADER_GRAVEL_RECEIPT) == 1)
	assert(not game.excavation_sand.loader_carrying and game.excavation_sand.delivered == 1)
	print("Loader pickup, shared gravel accounting, reload, unloading and one receipt passed")
	game._finish_quit(false)

func approach(game: Node, stop: Vector3) -> void:
	game.traffic_data.clear()
	var car: Node3D = game.ambulance
	car.rotation.y = PI * .5
	car.position = stop + Vector3.RIGHT * 2.25
	game.speed = 0.0
	game.steering = 0.0
	game.release_pedal_keys = false
	game.mouse_gas = true
	for i in 210:
		game._drive(1.0 / 60.0)
		if car.global_position.distance_squared_to(stop) < .35 * .35:
			break
	game.mouse_gas = false
	game.speed = 0.0
	game._refresh_status()
	assert(game._loader_gravel_ready())

func carry_to_deck(game: Node) -> void:
	var car: Node3D = game.ambulance
	game.traffic_data.clear()
	game.speed = 0.0
	game._change_seat()
	assert(game.walker.visible and game.parked_loader_gravel.is_visible_in_tree())
	game._change_seat()
	assert(not game.walker.visible and game.loader_gravel.is_visible_in_tree())
	for i in 80:
		game._advance_loader_bucket(1.0 / 60.0)
	game.mouse_brake = true
	game.mouse_steering = -1.0
	for i in 260:
		game._drive(1.0 / 60.0)
		if car.rotation.y <= .55:
			break
	game.mouse_steering = 1.0
	for i in 260:
		game._drive(1.0 / 60.0)
		if car.rotation.y > 1.46:
			break
	game.mouse_brake = false
	game.mouse_gas = true
	for i in 420:
		var offset: Vector3 = game.LOADER_GRAVEL_DROP - car.position
		var goal := atan2(-offset.x, -offset.z)
		game.mouse_steering = clampf(-angle_difference(car.rotation.y, goal) * 2.6, -1.0, 1.0)
		game._drive(1.0 / 60.0)
		if car.global_position.distance_squared_to(game.LOADER_GRAVEL_DROP) < .42 * .42:
			break
	game.mouse_gas = false
	game.speed = 0.0
	game._refresh_status()
	assert(game._loader_gravel_ready())

func check_loader_finishes(model: Node3D) -> void:
	var finishes := {}
	for label in ["Sloped engine bonnet", "Rolled bucket shell", "Bolt-on cutting edge segment", "Tilt piston"]:
		var part := model.find_child(label, true, false) as MeshInstance3D
		assert(part != null, label)
		var mat := part.get_active_material(0) as StandardMaterial3D
		finishes[label] = mat
		if label == "Tilt piston":
			assert(mat.metallic > .9 and mat.roughness < .2)
			continue
		var format: int = (part.mesh as ArrayMesh).surface_get_format(0)
		assert(format & Mesh.ARRAY_FORMAT_TEX_UV and format & Mesh.ARRAY_FORMAT_TANGENT)
		assert(mat.normal_enabled and mat.normal_texture and mat.roughness_texture)
		assert(mat.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN)
		if label == "Sloped engine bonnet":
			assert(mat.metallic == 0.0 and not mat.metallic_texture)
		else:
			assert(mat.metallic_texture == mat.roughness_texture)
			assert(mat.metallic_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_BLUE)
	assert(finishes["Rolled bucket shell"].roughness > finishes["Bolt-on cutting edge segment"].roughness)
