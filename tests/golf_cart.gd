extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func check_finishes(model: Node3D) -> void:
	var body := model.find_child("Body and fittings", true, false) as MeshInstance3D
	var fittings := body.get_active_material(0) as StandardMaterial3D
	assert(fittings.roughness_texture and fittings.roughness_texture == fittings.metallic_texture)
	assert(fittings.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN)
	assert(fittings.metallic_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_BLUE)
	var atlas := fittings.roughness_texture.get_image()
	var rubber := false
	var alloy := false
	var vinyl := false
	for part: MeshInstance3D in [body, model.find_child("Tire and rim", true, false)]:
		assert(part.get_active_material(0) == fittings)
		var data := part.mesh.surface_get_arrays(0)
		for uv: Vector2 in data[Mesh.ARRAY_TEX_UV]:
			var sample := atlas.get_pixelv(Vector2i(uv * Vector2(atlas.get_size())))
			if part == body:
				vinyl = vinyl or (absf(sample.g - .54) < .02 and sample.b < .02)
			else:
				rubber = rubber or (sample.g > .8 and sample.b < .02)
				alloy = alloy or (sample.g < .35 and sample.b > .7)
	assert(rubber and alloy and vinyl)


func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var id: int = game.GOLF_CART
	var ok: bool = id==76 and game._road_card(id)>game._road_card(75)
	var profile: Dictionary = game.vehicle_audio.profile(game.VEHICLE_SCENES_ALL[id],id)
	ok = ok and profile.kind=="electric" and profile.engine.ends_with("golf_cart_drive.wav")
	for gentle in [true,false]:
		game.mode = "menu"
		game._on_vehicle_selected(id)
		game._start_game()
		check_finishes(game.vehicle_model)
		game.gentle_driving = gentle
		var limit := 3.6 if gentle else 5.5
		ok = ok and is_equal_approx(game._road_top_speed(),limit)
		var highest := 0.0
		var lowest := 0.0
		var ev_alert := false
		game.mouse_gas = true
		for i in 200:
			game._process(1.0/60)
			highest = maxf(highest,game.speed)
			if game.vehicle_audio.electric_alert and game.vehicle_audio.electric_alert.playing:
				ev_alert = true
		game.mouse_gas = false
		game.mouse_brake = true
		for i in 45: game._process(1.0/60)
		game.mouse_brake = false
		game._process(1.0/60)
		game.mouse_brake = true
		for i in 120:
			game._process(1.0/60)
			lowest = minf(lowest,game.speed)
		game.mouse_brake = false
		print("Golf cart gentle ",gentle," speed range ",lowest," to ",highest," electric alert ",ev_alert)
		ok = ok and ev_alert and highest > .5 and highest<=limit+.001 and lowest<-.1 and lowest>=-1.651
	game._finish_quit(false,int(not ok))
