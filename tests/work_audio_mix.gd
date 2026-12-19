extends SceneTree
## Capture the actual Master effects chain with only the equipment under test.
## Pass -- --save-preview to write a listening sample to user://work-audio.wav.

class Mixer extends Node3D:
	var drum := Node3D.new()
	var falling_concrete := Node3D.new()

class Fixture extends Node3D:
	const Game = preload("res://scripts/main.gd")
	const PETERBILD = Game.PETERBILD
	const AIRSTRIM = Game.AIRSTRIM
	var semitrailer := {"hitch": Node3D.new()}
	var vehicle_audio := preload("res://scripts/vehicle_audio.gd").new()
	const DUMPER = Game.DUMPER
	const TIPPER_CYCLE = Game.TIPPER_CYCLE
	const SWEEPER = Game.SWEEPER
	const PUMP_TRUCK = Game.PUMP_TRUCK
	const MIXER_TRUCK = Game.MIXER_TRUCK
	var pump_boom
	var timber_crane
	var concrete_plant := {"concrete_stream": Node3D.new()}
	var concrete_unload_elapsed := 0.0
	var mission_index := 0
	const PAVER = Game.PAVER
	var paver_feed_rate := 1.5
	const ROAD_MILL = Game.ROAD_MILL
	const ROAD_MARKER = Game.ROAD_MARKER
	const BUS = Game.BUS
	const BUS_DOOR_CYCLE = Game.BUS_DOOR_CYCLE
	const BUS_DOOR_SWING_TIME = Game.BUS_DOOR_SWING_TIME
	const LADDER_TRUCK = Game.LADDER_TRUCK
	var pancake_rescue := preload("res://environment/pancake_rescue.gd").new()
	const RECOVERY = Game.RECOVERY
	const HEAVY_RECOVERY = Game.HEAVY_RECOVERY
	const HOOKLIFT_TRUCK = Game.HOOKLIFT_TRUCK
	var wiper_phase := 0.0
	var wiper_pivots := []
	var shopper_wiper_parts := []
	func _road_driver_view() -> bool:
		return true
	var weather := {"intensity": Vector2.ZERO, "snow": 0.0}
	const BULLDOZER = Game.BULLDOZER
	var ambulance := Node3D.new()
	var blade_left := Vector3(-1, 0, 0)
	var blade_right := Vector3(1, 0, 0)
	var speed := 0.0
	var mode := "playing"
	var paused := false
	var sound_on := true
	var vehicle_index := BUS
	var vehicle_model := Node3D.new()
	var bus_door_hinges: Array[Node3D] = []
	var bus_leg := 1
	var bus_door_time := 0.0
	var recovery_cable := Node3D.new()
	var recovery_pull_elapsed := 0.0
	var mill_drum := Node3D.new()
	var crosswalk_bar := Node3D.new()
	var paver_augers := [Node3D.new(), Node3D.new()]
	var mill_discharge := Timer.new()
	var road_marker_spray := MeshInstance3D.new()
	var player_sweeper_brushes := [Node3D.new()]
	var practice_hose := Node3D.new()
	var practice_spray := CPUParticles3D.new()
	var hose_seconds := 0.0
	var vacuum_hose := Node3D.new()
	var vacuum_elapsed := 0.0
	var tipper_ram := Node3D.new()
	var tipper_ram_stages := [Node3D.new()]
	var tipper_falling_gravel := CPUParticles3D.new()
	var tipper_tip_elapsed := 0.0
	var tipper_discharged := 0.0
	var blower_discharge := CPUParticles3D.new()

var capture := AudioEffectCapture.new()
var samples := PackedVector2Array()
var valid := true

func _initialize() -> void:
	run.call_deferred()

func measure(label: String, seconds: float, silent := false, side := 0) -> float:
	await create_timer(seconds).timeout
	var frames := capture.get_buffer(capture.get_frames_available())
	var channels := Vector2.ZERO
	var peak := 0.0
	for frame in frames:
		channels += frame * frame
		peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
	var rms := sqrt((channels.x + channels.y) * .5 / maxi(1, frames.size()))
	if side != 0 and (channels.y - channels.x) * side <= 0:
		printerr("Incorrect stereo direction for ", label)
		valid = false
	print("%s  %d frames  RMS %.1f dBFS  peak %.1f dBFS" % [label, frames.size(), linear_to_db(rms), linear_to_db(peak)])
	if frames.is_empty() or peak >= 1.0 or (peak > .0001 if silent else rms < .001):
		printerr("Unexpected output for ", label)
		valid = false
	samples.append_array(frames)
	return rms

func drain_tail() -> void:
	# Output latency varies. Keep the final buffer without requiring it to be audible.
	await create_timer(.25).timeout
	samples.append_array(capture.get_buffer(capture.get_frames_available()))

func run() -> void:
	var city := Fixture.new()
	root.add_child(city)
	city.add_child(city.blower_discharge)
	city.add_child(city.tipper_ram)
	city.tipper_ram.add_child(city.tipper_ram_stages[0])
	city.add_child(city.tipper_falling_gravel)
	var audio := city.vehicle_audio
	city.add_child(city.semitrailer.hitch)
	capture.buffer_length = 8.0
	var slot := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0, capture)
	await measure("Background", .25, true)
	var camera := Camera3D.new()
	city.add_child(camera)
	camera.position = Vector3(0, 2, 6)
	camera.make_current()
	for model in ["suv", "farm_tractor", "harly"]:
		audio._start_combustion(city, audio.profile(model))
		await measure("Starter " + model, 1.55)
		await measure("Starter stopped " + model, .25, true)
		audio._stop_combustion(city, audio.profile(model), city)
		await measure("Shutdown " + model, 1.0)
		await measure("Shutdown complete " + model, .25, true)
	for model in ["electric_sedan", "teslo_sybertrak"]:
		audio._play_ev_power(city, model, false)
		await measure("Electric ready " + model, 1.35)
		audio._play_ev_power(city, model, true)
		await measure("Electric off " + model, .7)
		await measure("Electric parked " + model, .25, true)
	audio.ring_bus_bell(city)
	await measure("Stop bell", 1.0)
	audio.play_timber_delivery(city, Vector3(-4, 1, 0))
	audio._update_timber(city, true, .016)
	await measure("Timber unloading", 1.5, false, -1)
	await measure("Timber unloaded", .25, true)
	audio.play_timber_delivery(city, Vector3(4, 1, 0))
	audio._update_timber(city, false, .016)
	await measure("Timber muted", .25, true)
	for z in [-4, 0, 4]:
		for side in [-1, 1]:
			var hinge := Node3D.new()
			city.add_child(hinge)
			hinge.position = Vector3(1, 0, z + side * .534)
			city.bus_door_hinges.append(hinge)
	city.add_child(city.vehicle_model)
	var mixer := Mixer.new()
	city.vehicle_model.add_child(mixer)
	mixer.add_child(mixer.drum)
	mixer.add_child(mixer.falling_concrete)
	city.add_child(city.concrete_plant.concrete_stream)
	city.concrete_plant.concrete_stream.position.x = -4
	mixer.falling_concrete.position.x = 4
	city.vehicle_index = city.MIXER_TRUCK
	audio._update_concrete(city, true, .1)
	await measure("Mixer charging", 1.2, false, -1)
	city.concrete_plant.concrete_stream.hide()
	city.mission_index = 1
	audio._update_concrete(city, true, .1)
	await drain_tail()
	await measure("Drum only", 1.2)
	city.concrete_unload_elapsed = 1.1
	audio._update_concrete(city, true, .1)
	await measure("Mixer pouring", 1.2, false, 1)
	city.concrete_unload_elapsed = 0.0
	audio._update_concrete(city, true, .1)
	assert(not audio.concrete_flow.playing and audio.mixer_drum.playing)
	audio._update_concrete(city, false, .1)
	await drain_tail()
	await measure("Mixer stopped", .25, true)
	city.vehicle_index = city.BUS
	var ramp := Node3D.new()
	ramp.name = "Bus boarding ramp"
	ramp.position = Vector3(1, .4, 0)
	ramp.hide()
	city.vehicle_model.add_child(ramp)
	city.bus_door_time = city.BUS_DOOR_CYCLE
	audio._update_bus_audio(city, true)
	await measure("Opening doors", .9)
	ramp.show()
	city.bus_door_time = 2.05
	audio._update_bus_audio(city, true)
	await measure("Ramp landing", .43)
	for step in 3:
		city.bus_door_time = 1.8 - step * .4
		audio._update_bus_audio(city, true)
		await measure("Passenger boarding %d" % step, .4)
		assert(audio.passenger_step.stream == audio.BUS_STEPS[step])
		assert(is_equal_approx(audio.passenger_step.position.x, 1.0 + [1.39, .66, -.12][step]))
	city.paused = true
	audio._update_bus_audio(city, false)
	city.paused = false
	audio._update_bus_audio(city, true)
	await measure("Doors open", .35, true)
	ramp.hide()
	city.bus_door_time = city.BUS_DOOR_SWING_TIME - .05
	audio._update_bus_audio(city, true)
	await measure("Closing doors and locking ramp", .95)
	audio._update_bus_audio(city, false)
	await measure("Ramp parked", .25, true)
	city.vehicle_index = city.HOOKLIFT_TRUCK
	audio.play_hook_contact(city, true, Vector3.ZERO)
	await measure("Steel hook", .9)
	await drain_tail()
	audio.play_hook_contact(city, false, Vector3.ZERO, true)
	await measure("Steel transport lock", .9)
	await drain_tail()
	await measure("Steel lock stopped", .25, true)
	city.add_child(city.recovery_cable)
	city.vehicle_index = city.RECOVERY
	city.recovery_pull_elapsed = .6
	audio._update_recovery_tool(city, true, city.vehicle_index, .016)
	audio.play_recovery_contact(city, Vector3(-4, 1, 0), false)
	await measure("Cable tension and winch", .7, false, -1)
	await measure("Winch", 1.5)
	audio._update_recovery_tool(city, false, city.vehicle_index, .016)
	await drain_tail()
	await measure("Winch stopped", .25, true)
	audio.play_recovery_contact(city, Vector3(4, 1, 0), true)
	await measure("Flatbed lock", .9, false, 1)
	await measure("Flatbed locked", .25, true)
	var rescue := city.pancake_rescue
	city.add_child(rescue)
	rescue.movable_ladder = Node3D.new()
	city.add_child(rescue.movable_ladder)
	rescue.stage = rescue.Stage.RAISING
	rescue.progress = .5
	city.vehicle_index = city.LADDER_TRUCK
	for side in [-1, 1]:
		rescue.movable_ladder.position = Vector3(side * 5, 2, 2)
		audio._update_aerial_lift(city, true, city.vehicle_index, .016)
		await drain_tail()
		await measure("Ladder left" if side < 0 else "Ladder right", .45, false, side)
	rescue.stage = rescue.Stage.READY
	audio._update_aerial_lift(city, true, city.vehicle_index, .016)
	await drain_tail()
	await measure("Ladder stopped", .25, true)
	city.vehicle_index = city.Game.SNOW_BLOWER
	city.blower_discharge.position.x = 3
	city.blower_discharge.emitting = true
	audio._update_snow_discharge(city, true, 4.0, .016)
	await measure("Snow discharge", 1.5, false, 1)
	audio._update_snow_discharge(city, false, 0.0, .016)
	await drain_tail()
	city.add_child(city.ambulance)
	var preview_start := samples.size()
	for model in [city.Game.MOWER, city.Game.FARM_TRACTOR, city.BULLDOZER]:
		city.vehicle_index = model
		var mowing: bool = model == city.Game.MOWER
		city.weather.snow = 0.0 if mowing else .8
		var label := "Mower" if mowing else ("Tractor blade" if model == city.Game.FARM_TRACTOR else "Dozer blade")
		var slow := 0.0
		for side in [-1, 1]:
			city.speed = .8 if side < 0 else (3.2 if mowing else 6.0)
			city.ambulance.position.x = side * 3
			city.vehicle_model.position.x = side * 3
			if mowing:
				audio.mowing_left = .4
				audio._update_mower(city, true, .016)
			else:
				audio.plough_contact(city)
				audio._update_plough(city, true, .016)
			await drain_tail()
			var level := await measure(label + (" slow" if side < 0 else " fast"), .8, false, side)
			if side < 0:
				slow = level
			elif level < slow * 1.4:
				printerr("Insufficient speed response for ", label)
				valid = false
			if mowing:
				audio._update_mower(city, true, .5)
			else:
				audio._update_plough(city, true, .5)
			await drain_tail()
			await measure(label + " stopped", .25, true)
	if "--save-preview" in OS.get_cmdline_user_args():
		if preload("res://tests/audio_preview.gd").save(samples.slice(preview_start), "user://blades.wav") != OK:
			valid = false
	city.vehicle_model.position.x = 0
	city.weather.snow = 0.0
	city.speed = 0.0
	city.vehicle_index = city.Game.VACUUM_TRUCK
	city.add_child(city.vacuum_hose)
	city.vacuum_hose.position.x = -3
	city.vacuum_elapsed = .001
	audio._update_vacuum_cycle(city, true)
	await measure("Drain pump", 5.95, false, -1)
	await measure("Pump stopped", .25, true)
	city.vehicle_index = city.Game.TIPPER
	city.tipper_tip_elapsed = .6
	city.tipper_ram.position = Vector3(0, 1, -3)
	city.tipper_ram_stages[0].position.y = 2
	audio._update_tipper(city, true, .016)
	await measure("Raising hydraulics", .5)
	camera.position.z = 45
	await drain_tail()
	await measure("Distant hydraulics", .25, true)
	camera.position.z = 6
	city.tipper_tip_elapsed = 1.6
	city.tipper_discharged = .5
	city.tipper_falling_gravel.emitting = true
	audio._update_tipper(city, true, .016)
	await measure("Hydraulics and gravel", .65)
	audio.tipper_lift.stop()
	await drain_tail()
	await measure("Falling gravel", .4)
	audio._update_tipper(city, false, .016)
	await drain_tail()
	var water := preload("res://scripts/street_puddles.gd").new()
	root.add_child(water)
	var road := MeshInstance3D.new()
	var asphalt := BoxMesh.new()
	asphalt.size = Vector3(30, .1, 8)
	road.mesh = asphalt
	root.add_child(road)
	water.add_road(road)
	water.build()
	water.update_weather(1, 0, 1)
	var wheel := Node3D.new()
	root.add_child(wheel)
	wheel.position = water.pools[0].get_center()
	var wheels: Array[Node3D] = [wheel]
	var end := wheel.global_transform
	var start := end.translated(Vector3.LEFT * 3)
	for speed in [4.0, 17.0]:
		if not water.drive(start, end, wheels, 3.0/speed):
			valid = false
		await measure("Puddle at %.0f m/s" % speed, 1.15)
		water.drive(end, end, wheels, 1.15)
	await drain_tail()
	city.add_child(city.mill_discharge)
	city.add_child(city.road_marker_spray)
	city.add_child(city.crosswalk_bar)
	city.crosswalk_bar.hide()
	city.add_child(city.mill_drum)
	for auger in city.paver_augers:
		city.add_child(auger)
	city.paver_augers[0].position.x = -4
	city.paver_augers[1].position.x = -2
	city.mill_drum.position.x = -3
	city.road_marker_spray.position.x = 3
	city.crosswalk_bar.position.x = -3
	city.player_sweeper_brushes.append(Node3D.new())
	for brush in city.player_sweeper_brushes:
		city.add_child(brush)
	city.player_sweeper_brushes[0].position.x = 2
	city.player_sweeper_brushes[1].position.x = 4
	city.mill_discharge.start(3.0)
	for id in [city.SWEEPER, city.ROAD_MILL, city.ROAD_MARKER, city.PAVER]:
		city.vehicle_index = id
		audio._update_roadwork(city, true, 2.0, .016)
		if id == city.SWEEPER:
			assert(audio.brush_audio.global_position.is_equal_approx(Vector3(3, 0, 0)))
		await measure(city.Game.VEHICLE_NAMES_ALL[id], 1.4, false, 1 if id in [city.SWEEPER, city.ROAD_MARKER] else -1)
		if id == city.ROAD_MARKER:
			city.road_marker_spray.hide()
			city.crosswalk_bar.show()
			audio._update_roadwork(city, true, 2.0, .016)
			await drain_tail()
			await measure("Crosswalk bar", .65, false, -1)
		audio._update_roadwork(city, false, 0.0, .016)
		await drain_tail()
		await measure("Tool off", .2, true)
	camera.position = Vector3.ZERO
	city.add_child(city.practice_hose)
	city.practice_hose.add_child(city.practice_spray)
	city.practice_spray.position = Vector3(2, 0, -6)
	city.practice_spray.emitting = true
	audio._update_fire_hose(city, true)
	await measure("Fire hose", 1.0)
	audio._update_fire_hose(city, false)
	await drain_tail()
	await measure("Hose paused", .25, true)
	city.hose_seconds = 1.0
	audio._update_fire_hose(city, true)
	await measure("Resumed jet", 1.5)
	await drain_tail()
	await measure("Valve closed", .25, true)
	var farm := preload("res://environment/harvest_landmark.gd").new()
	city.add_child(farm)
	farm.reel_pivot = Node3D.new()
	farm.add_child(farm.reel_pivot)
	farm.reel_pivot.position = Vector3(0, 0, -5)
	farm.driving = true
	farm.reaping = true
	farm.drive_speed = 3.4
	audio._update_harvest_audio(farm, true, .016)
	await measure("Cutting barley", 1.8)
	farm.reaping = false
	audio._update_harvest_audio(farm, true, .016)
	await drain_tail()
	await measure("Header stopped", .25, true)
	camera.position = farm.DELIVERY + Vector3(0, 2, 6)
	audio.play_grain_delivery(farm)
	await measure("Grain grate", 2.0)
	await drain_tail()
	await measure("Delivery complete", .25, true)
	# The forklift-only fixture must not leave unattached truck sound players.
	var orphans := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	var warehouse := preload("res://environment/warehouse.gd").new()
	city.add_child(warehouse)
	if Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) > orphans:
		printerr("Warehouse created orphan nodes before the truck was built")
		valid = false
	warehouse.set_process(false)
	warehouse.loader = Node3D.new()
	warehouse.add_child(warehouse.loader)
	warehouse.carriage = Node3D.new()
	warehouse.loader.add_child(warehouse.carriage)
	camera.position = Vector3(1, 1, 4)
	audio._update_forks(warehouse, true, .1)
	audio.play_pallet_contact(warehouse, true)
	await measure("Picking up pallet", .6)
	warehouse.carriage.position.y += .075
	audio._update_forks(warehouse, true, .1)
	await measure("Raising forks", 1.2)
	warehouse.carriage.position.y -= .075
	audio._update_forks(warehouse, true, .1)
	await measure("Lowering forks", 1.2)
	audio._update_forks(warehouse, true, .1)
	await drain_tail()
	await measure("Forks stopped", .25, true)
	audio.play_pallet_contact(warehouse, false)
	await measure("Placing pallet", .7)
	await drain_tail()
	await measure("Pallet at rest", .25, true)
	city.weather.intensity = Vector2.RIGHT
	audio._update_wipers(city, true)
	await measure("No wiper fitted", .25, true)
	city.shopper_wiper_parts.append(city)
	for rain in [.25, 1.0]:
		city.weather.intensity.x = rain
		var elapsed := 0.0
		var rate := lerpf(2.0, 5.4, rain)
		while elapsed < TAU / rate:
			city.wiper_phase = elapsed * rate
			audio._update_wipers(city, true)
			await process_frame
			elapsed += city.get_process_delta_time()
		await measure("Wipers at %.0f%% rain" % (rain * 100), .02)
	city.weather.intensity = Vector2.ZERO
	city.wiper_phase = 0.0
	audio._update_wipers(city, true)
	await drain_tail()
	await measure("Wipers parked", .25, true)
	for vehicle in [city.PETERBILD, city.AIRSTRIM]:
		city.vehicle_index = vehicle
		audio._update_hitch(city, true, .1)
		for frame in 60:
			city.semitrailer.hitch.rotation.y += .004
			audio._update_hitch(city, true, 1.0/60)
			await create_timer(1.0/60).timeout
		await measure("Fifth wheel" if vehicle == city.PETERBILD else "Caravan hitch", .02)
		audio._update_hitch(city, true, .1)
		await drain_tail()
		await measure("Steady hitch", .25, true)
	var mall := preload("res://environment/shopping_center.gd").new()
	city.add_child(mall)
	mall.city = city
	var entrance := mall.Entrance.new()
	entrance.frame = Node3D.new()
	mall.add_child(entrance.frame)
	mall.entrances.append(entrance)
	camera.position = Vector3(0, 1.5, 2)
	for opening in [true, false]:
		for frame in range(1, 35):
			entrance.open = minf(1.0, frame * .03)
			if not opening:
				entrance.open = 1.0 - entrance.open
			mall._slide_sound(entrance, opening)
			await create_timer(1.0/60).timeout
		await measure("Mall opening" if opening else "Mall closing", .15)
		await drain_tail()
		await measure("Mall stopped", .25, true)
	var shutter := Node3D.new()
	city.add_child(shutter)
	shutter.position.y = 3.55
	for raising in [true, false]:
		audio.shutter(shutter, true, raising)
		await measure("Workshop up" if raising else "Workshop down", .52)
		audio.shutter(shutter, false, raising)
		await drain_tail()
		await measure("Workshop stopped", .25, true)
	AudioServer.remove_bus_effect(0, slot)
	if capture.get_discarded_frames() > 0:
		valid = false
	if "--save-preview" in OS.get_cmdline_user_args():
		if preload("res://tests/audio_preview.gd").save(samples, "user://work-audio.wav") != OK:
			valid = false
	quit(0 if valid else 1)
