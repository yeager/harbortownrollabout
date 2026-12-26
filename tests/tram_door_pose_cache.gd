extends SceneTree
## Compare the live door pose cache with the uncached implementation.

const Model := preload("res://scripts/tram_full_length.gd")

func _initialize() -> void:
	verify.call_deferred()

func reference_doors(train: Dictionary, platform: MeshInstance3D, speed: float, opening: float) -> void:
	var can_open := platform != null and is_zero_approx(speed) and opening > 0.0
	var open_sides: Dictionary[Node3D, float] = {}
	for part: Dictionary in train.steps:
		var car: Node3D = part.car
		var step: MeshInstance3D = part.node
		var closed: Vector3 = part.closed
		var side := signf(closed.x)
		var extension := 0.0
		if can_open and Model.platform_allows_door(car, platform, side, part.doorway):
			open_sides[car] = side
			# Fit the tread to this platform lip rather than pushing a fixed
			# stroke deeply through the deck. Keep 25 mm of supported overlap.
			var lip := platform.to_local(car.to_global(Vector3(closed.x,0,part.doorway)))
			var slab := platform.get_aabb()
			lip.x = slab.position.x if lip.x < slab.get_center().x else slab.end.x
			var contact := car.to_local(platform.to_global(lip))
			var half_tread := step.get_aabb().size.x*.5
			var travel := clampf(absf(contact.x)+.025-half_tread-absf(closed.x),0.0,.34)
			extension = smoothstep(.25, .85, opening) * travel
		step.position = closed + Vector3.RIGHT * side * extension
		step.visible = extension > .001
	# One emitter per train, on the side where the middle doorway actually moves.
	if train.has("slide_sound"):
		var sound: AudioStreamPlayer3D = train.slide_sound
		var platform_side: float = open_sides.get(train.cars[1], 0.0)
		var previous: float = train.last_opening
		train.last_opening = opening if platform_side != 0.0 else 0.0
		if platform_side != 0.0 and (previous == 0.0 or (previous == 1.0 and opening < previous)):
			sound.position = Vector3(platform_side * 1.25, 1.65, 0)
			sound.stream = preload("res://audio/tram_slide_open.wav") if previous == 0.0 else preload("res://audio/tram_slide_close.wav")
			sound.play()
	# Each side's step and both door leaves share the same doorway.
	var slide := smoothstep(.25, 1.0, opening) * .644
	var unplug := smoothstep(0.0, .25, opening) * .132
	for part: Dictionary in train.door_parts:
		var car: Node3D = part.car
		var node: MeshInstance3D = part.node
		var closed: Vector3 = part.closed
		var side := signf(closed.x)
		var local_position := closed
		if open_sides.get(car, 0.0) == side:
			local_position += Vector3(side * unplug, 0, signf(closed.z - part.doorway) * slide)
		node.global_position = car.to_global(local_position)


func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button): await process_frame
	game.set_process(false)
	var tram = game.tram
	var asset := preload("res://vehicles/tram_full_length.glb")
	var control: Dictionary = Model.prepare_train(asset.instantiate(), tram)
	var candidate: Dictionary = Model.prepare_train(asset.instantiate(), tram)
	var span: float = tram.track.get_baked_length()
	Model.place_study(tram.track, tram.stops[0], span, control)
	Model.place_study(tram.track, tram.stops[0], span, candidate)
	var platform: MeshInstance3D = tram.stations[0].get_node("Island platform")
	for opening: float in [0.0, .25, .6, 1.0, 1.0, .8, 0.0, 1.0]:
		reference_doors(control, platform, 0, opening)
		Model.pose_study_doors(candidate, platform, 0, opening)
		if not compare(control, candidate): return
	# A moved car or platform must invalidate the held pose.
	for train in [control, candidate]:
		train.cars[1].position.x += .15
	reference_doors(control, platform, 0, 1.0)
	Model.pose_study_doors(candidate, platform, 0, 1.0)
	if not compare(control, candidate): return
	var original := platform.position
	platform.position.x += .1
	reference_doors(control, platform, 0, 1.0)
	Model.pose_study_doors(candidate, platform, 0, 1.0)
	if not compare(control, candidate): return
	platform.position = original
	reference_doors(control, platform, 1.0, 1.0)
	Model.pose_study_doors(candidate, platform, 1.0, 1.0)
	if not compare(control, candidate): return
	print("TRAM_DOOR_CACHE_PASS opening close platform car speed invalidation")
	game.queue_free()
	await process_frame
	quit()

func compare(control: Dictionary, candidate: Dictionary) -> bool:
	for group in ["steps", "door_parts"]:
		for index in control[group].size():
			var a: Node3D = control[group][index].node
			var b: Node3D = candidate[group][index].node
			if not a.transform.is_equal_approx(b.transform) or a.visible != b.visible:
				printerr("Door mismatch ", group, " ", index)
				quit(1)
				return false
	return true
