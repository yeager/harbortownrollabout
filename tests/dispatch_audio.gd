extends SceneTree

const Game = preload("res://scripts/main.gd")
const Cargo = preload("res://environment/container_jobs.gd")
const Basket = preload("res://environment/bucket_truck_jobs.gd")
const Hook = preload("res://environment/hooklift_jobs.gd")

const Heavy = preload("res://environment/heavy_recovery.gd")
const Mixer = preload("res://environment/concrete_plant.gd")
const Pancake = preload("res://environment/pancake_rescue.gd")
const Duck = preload("res://environment/runaway_duck.gd")
const Cushion = preload("res://environment/cushion_party.gd")
const Toy = preload("res://environment/toy_recovery.gd")
const Snow = preload("res://environment/snow_ice_cream.gd")

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var phone = preload("res://scripts/mission_phone.gd").new()
	root.add_child(phone)
	var capture := AudioEffectCapture.new()
	capture.buffer_length = 1.0
	AudioServer.add_bus_effect(0, capture)
	var jobs := PackedStringArray()
	for group in [
		Game.WORK_PROMPTS, Game.PATROL_PROMPTS, Heavy.TASKS, Mixer.TASKS,
		[Game.DOCTOR_WAIT_FOR_AMBULANCE, Game.DOCTOR_AMBULANCE_ARRIVED,
		Game.EXCAVATOR_GRAVEL_TASK, Game.EXCAVATOR_GRAVEL_WAIT, Game.TIPPER_PREPARE,
		Game.CRATE_PICKUP, Game.CRATE_RETURN, Game.FLOUR_PICKUP, Game.FLOUR_ROUTE,
		Heavy.WORKING, Pancake.DRIVE, Pancake.RAISE, Pancake.FLIP, Pancake.TITLE,
		Duck.SEARCH, Duck.TOW, Cushion.DRIVE, Cushion.JUMP, Toy.DRIVE, Toy.LOAD,
		Snow.ORDER, Snow.DIRECTIONS],
		Game.FIRE_TASKS, Game.MOTORCYCLE_PATROL_TASKS, Game.DOCTOR_RESPONSE_TASKS,
		Game.PETERBILD_FREIGHT_TASKS, Game.PORSJE_TRIAL_TASKS, Game.MAYBAR_CHAUFFEUR_TASKS,
		Game.TIPPER_TASKS.slice(0, 2), Basket.DRIVE, Basket.WORK, Hook.TASKS,
		[Game.ELECTRIC_CHARGE_TASK, Game.CITY_VACUUM_JOB, Game.VACUUM_JOB,
		Game.DOZER_SNOW_JOB, Game.LOADER_GRAVEL_LOAD, Game.LOADER_GRAVEL_UNLOAD,
		Game.MOWING_JOB, Game.MILLING_JOB, Game.SCHOOL_PLOUGH_JOB,
		Cargo.COLLECT, Cargo.DELIVER, Cargo.LOAD, Cargo.UNLOAD, Cargo.TITLE,
		Basket.RAISE, Basket.TITLE, Hook.BLOCKED]
	]:
		jobs.append_array(PackedStringArray(group))
	for locale in ["sv_SE", "en_GB", "de", "es", "fi", "fr", "nb_NO"]:
		TranslationServer.set_locale(locale)
		var paths := phone._recorded_instructions(jobs, locale)
		assert(paths.size() == jobs.size(), locale)
		for path in paths:
			var clip := load(path) as AudioStreamOggVorbis
			assert(clip != null and not clip.loop and clip.get_length() > 0.3, path)
		phone.current_job = Game.ELECTRIC_CHARGE_TASK
		phone.handset.show()
		phone.refresh()
		capture.clear_buffer()
		phone._repeat_instruction()
		assert(phone.job_voice.playing)
		assert(phone.job_voice.stream.get_list_stream(0).resource_path.get_file().begins_with(locale.left(2) + "_"))
		await create_timer(0.65).timeout
		var peak := 0.0
		for frame in capture.get_buffer(capture.get_frames_available()):
			peak = maxf(peak, absf(frame.x))
		print(locale, " peak ", peak)
		assert(peak > 0.01 and peak < 1.0, locale)
		phone.job_voice.stop()
		phone.job_voice.stream = null
		await create_timer(0.12).timeout
	AudioServer.remove_bus_effect(0, AudioServer.get_bus_effect_count(0) - 1)
	phone.queue_free()
	await process_frame
	await create_timer(0.15).timeout
	print("Dispatch audio OK, ", jobs.size(), " prompts in seven languages")
	quit()
