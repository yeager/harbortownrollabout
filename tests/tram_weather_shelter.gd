extends SceneTree

const Weather := preload("res://scripts/city_weather.gd")

func _initialize() -> void:
	verify.call_deferred()

func contains(shelter: GPUParticlesCollisionBox3D, point: Vector3) -> bool:
	return AABB(-shelter.size * .5, shelter.size).has_point(shelter.to_local(point))

func diagnostic_pixels(picture: Image, region: Rect2) -> int:
	var size := Vector2(picture.get_size())
	var area := Rect2i(region.position * size, region.size * size)
	var count := 0
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var color := picture.get_pixel(x, y)
			if color.r > .85 and color.b > .85 and color.g < .2:
				count += 1
	return count

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var train = game.tram
	for service: Array in [train.sections, train.return_sections]:
		for car: Node3D in service:
			var shelter := car.get_node_or_null("Cabin precipitation shelter") as GPUParticlesCollisionBox3D
			assert(shelter != null and shelter.cull_mask == Weather.PRECIPITATION_LAYER,
				"Each carriage needs a weather-only shelter")
			for x in [-1.08, 0.0, 1.08]:
				assert(contains(shelter, car.to_global(Vector3(x, 1.75, 0))),
					"Passengers near the side windows must remain sheltered")
			for x in [-1.5, 1.5]:
				assert(not contains(shelter, car.to_global(Vector3(x, 1.75, 0))),
					"The shelter must preserve precipitation outside the side windows")
	for joint: Node3D in train.long_main_joints + train.long_return_joints:
		var shelter := joint.get_node("Cabin precipitation shelter") as GPUParticlesCollisionBox3D
		assert(contains(shelter, joint.to_global(Vector3(0, 1.75, 0))),
			"The passage through each articulation must remain sheltered")
	for emitter: GPUParticles3D in [game.weather.rain_particles, game.weather.snow_particles]:
		assert(emitter.layers == Weather.PRECIPITATION_LAYER)
		assert((emitter.process_material as ParticleProcessMaterial).collision_mode == ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT)
	game.weather.season_setting = 4
	game.weather.weather_setting = 4
	game.weather.intensity = Vector2(1, 1)
	game.weather._update_emitters()
	game.tram_mode = 1
	game._process(0.0)
	assert(game.weather.visible and game.weather.rain_particles.emitting and game.weather.snow_particles.emitting,
		"The passenger view must retain outdoor rain and snow")
	var leading: Node3D = train.sections.front()
	game.tram_mode = 2
	game.tram_cab_view = false
	game._process(0.0)
	assert(not is_instance_valid(game.weather.roof_audio) or not game.weather.roof_audio.playing)
	game.tram_cab_view = true
	game._process(0.0)
	assert(is_instance_valid(game.weather.roof_audio) and game.weather.roof_audio.playing)
	if not contains(leading.get_node("Driver cab precipitation shelter"), game.camera.global_position):
		printerr("Driver eye outside shelter: eye=", leading.to_local(game.camera.global_position),
			" shelter=", leading.get_node("Cabin precipitation shelter").position,
			" size=", leading.get_node("Cabin precipitation shelter").size)
		game._finish_quit(false, 1)
		return
	assert(game.weather.visible, "The driver's view must retain outdoor precipitation")
	game.tram_mode = 1
	game._process(0.0)
	if DisplayServer.get_name() != "headless":
		var image_path := ""
		for argument in OS.get_cmdline_user_args():
			if argument.begins_with("--image="):
				image_path = argument.trim_prefix("--image=")
		var diagnostic := "--diagnostic-particles" in OS.get_cmdline_user_args()
		if diagnostic:
			# Stress the real emitters at five times their normal density. The
			# diagnostic tint lets the image check separate weather from furnishings.
			for emitter: GPUParticles3D in [game.weather.rain_particles, game.weather.snow_particles]:
				emitter.amount = 6000
				var finish := (emitter.draw_pass_1 as PrimitiveMesh).material as StandardMaterial3D
				finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				finish.albedo_color = Color(1, 0, 1)
		var shelters: Array[Node] = train.find_children("*", "GPUParticlesCollisionBox3D", true, false)
		var stages := [true] if not "--compare-unprotected" in OS.get_cmdline_user_args() else [false, true]
		for protected: bool in stages:
			for shelter: GPUParticlesCollisionBox3D in shelters:
				shelter.visible = protected
			for emitter: GPUParticles3D in [game.weather.rain_particles, game.weather.snow_particles]:
				emitter.use_fixed_seed = true
				emitter.seed = 12345
				emitter.restart()
			for frame in 360:
				# Keep this controlled render probe running after a window-focus notification.
				# The game's normal focus-loss behavior is unchanged.
				if game.paused:
					game._toggle_pause()
				await process_frame
				await RenderingServer.frame_post_draw
			assert(not game.paused and game.weather.rain_particles.speed_scale > 0.0,
				"Visual verification needs active precipitation rather than a paused frame")
			var picture := root.get_texture().get_image()
			if not image_path.is_empty():
				var destination := image_path if protected else image_path.get_basename() + "-unprotected.png"
				assert(picture.save_png(destination) == OK)
			if diagnostic:
				var interior := diagnostic_pixels(picture, Rect2(.47, .60, .07, .21))
				var exterior := diagnostic_pixels(picture, Rect2(.19, .36, .16, .35))
				print("Diagnostic pixels: sheltered=", protected, " interior=", interior, " exterior=", exterior)
				if exterior == 0 or (interior != 0 if protected else interior == 0):
					printerr("Rendered precipitation must disappear from the aisle and remain outside the windows.")
					game._finish_quit(false, 1)
					return
			print("Rendered active precipitation: sheltered=", protected, " collision volumes=", shelters.size())

	if "--pause-resume-check" in OS.get_cmdline_user_args():
		assert(DisplayServer.get_name()!="headless")
		var path:=""
		for argument in OS.get_cmdline_user_args():
			if argument.begins_with("--image="):path=argument.trim_prefix("--image=")
		assert(path.is_absolute_path())
		game._toggle_pause();assert(game.paused)
		await drain_weather_frames(16)
		var paused_a:=precipitation_bounds(game)
		await drain_weather_frames(16)
		var paused_b:=precipitation_bounds(game)
		assert(paused_a==paused_b,"Paused GPU weather must hold its bounds after readback settling")
		Engine.time_scale=0
		await drain_weather_frames(16)
		assert(precipitation_bounds(game)==paused_b)
		game._toggle_pause();assert(not game.paused)
		for emitter:GPUParticles3D in [game.weather.rain_particles,game.weather.snow_particles]:
			assert(emitter.speed_scale==1)
			emitter.request_particles_process(.5)
		await drain_weather_frames(16)
		var explicit_frozen:=precipitation_bounds(game)
		assert(explicit_frozen!=paused_b,"Explicit GPU steps under zero world delta must actually advance precipitation")
		Engine.time_scale=1
		await drain_weather_frames(32)
		var resumed:=precipitation_bounds(game)
		assert(resumed!=explicit_frozen)
		assert(root.get_texture().get_image().save_png(path.get_basename()+"-resumed.png")==OK)
		var records:={"paused_a":str(paused_a),"paused_b":str(paused_b),"explicit_zero_delta":str(explicit_frozen),"resumed":str(resumed),"world_time_scale":Engine.time_scale,"scope":"Actual game emitters and pause setter; readback held after16frames, explicit.5s GPU processing under global zero delta, then normal resume; no FPS evidence"}
		FileAccess.open(path.get_basename()+"-pause.json",FileAccess.WRITE).store_string(JSON.stringify(records,"  "))
		print("PASS: actual game rain/snow hold on pause, remain finite under explicit zero-delta processing, and resume")
	print("PASS: both full-length trains protect their saloons, articulated passages and driver's eye while retaining outdoor rain and snow.")
	game._finish_quit(false)

func drain_weather_frames(count:int) -> void:
	for frame in count:
		await process_frame
		await RenderingServer.frame_post_draw

func precipitation_bounds(game:Node3D) -> Array[AABB]:
	var result:Array[AABB]=[]
	for emitter:GPUParticles3D in [game.weather.rain_particles,game.weather.snow_particles]:
		var bounds:=emitter.capture_aabb()
		assert(bounds.position.is_finite() and bounds.size.is_finite(),"Reject non-finite actual weather GPU bounds")
		assert(bounds.size.x>10 and bounds.size.z>10 and bounds.size.y>.5,"Precipitation must have actual populated spatial bounds")
		result.append(bounds)
	return result
