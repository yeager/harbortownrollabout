extends SceneTree
## Exercise the same live cargo nodes across the parked view and shadow bands.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.limit_parked_vehicle_view = true
	game.limit_parked_vehicle_shadows = true
	game.long_view_distance = false
	game.city_sun.shadow_enabled = true
	for pair in [[game.casualty, game.RECOVERY], [game.flour_sacks, game.RECOVERY],
			[game.grocery_bags[0], game.SHOPPER], [game.delivery_parcels[0], game.PARCEL_VEHICLES[0]],
			[game.blanket_rolls[0], game.SNOWMOBILE]]:
		var parked: Node3D = game.parked_cars[pair[1]]
		parked.show()
		check_transfer(game, pair[0], parked)
	game._finish_quit(false)

func check_transfer(game, cargo: Node3D, parked: Node3D) -> void:
	var holder := cargo.get_parent()
	var parts := cargo.find_children("*", "GeometryInstance3D", true, false)
	if cargo is GeometryInstance3D:
		parts.append(cargo)
	assert(not parts.is_empty())
	var original := {}
	for part in parts:
		original[part] = Vector2i(part.layers, part.cast_shadow)
	for distance in [10, 40, 90]:
		game.camera.global_position = parked.global_position + Vector3.RIGHT * distance
		game._update_parked_render_distance()
		game._update_parked_shadow_distance()
		assert(game.culled_parked_layers.has(parked) == (distance == 90))
		assert(game.suppressed_parked_shadows.has(parked) == (distance >= 40))
		var saved: Array = game.suppressed_parked_shadows.get(parked, []).duplicate()
		game._transfer_cargo(cargo, parked)
		for part in parts:
			var before: Vector2i = original[part]
			assert(part.layers == (0 if distance == 90 else before.x))
			var suppressed: bool = distance >= 40 and before.x != 0 and before.y == 1
			assert(part.cast_shadow == (0 if suppressed else before.y))
		game._transfer_cargo(cargo, holder)
		assert(saved == game.suppressed_parked_shadows.get(parked, []))
		for part in parts:
			assert(Vector2i(part.layers, part.cast_shadow) == original[part])
			assert(not game.culled_parked_layers.get(parked, {}).has(part))
			assert(not game.suppressed_parked_shadows.get(parked, []).has(part))
	var samples: Array[int] = []
	for i in 31:
		game._transfer_cargo(cargo, parked)
		var start := Time.get_ticks_usec()
		game._transfer_cargo(cargo, holder)
		samples.append(Time.get_ticks_usec() - start)
	samples.sort()
	print(cargo.name, " parts=", parts.size(), " parked casters=", game.suppressed_parked_shadows[parked].size(), " median return us=", samples[15])
