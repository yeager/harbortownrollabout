extends SceneTree

const Game = preload("res://scripts/main.gd")
const Cargo = preload("res://environment/container_jobs.gd")
const Basket = preload("res://environment/bucket_truck_jobs.gd")
const Hook = preload("res://environment/hooklift_jobs.gd")

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var phone = preload("res://scripts/mission_phone.gd").new()
	root.add_child(phone)
	var jobs := PackedStringArray()
	for group in [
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
		phone._repeat_instruction()
		assert(phone.job_voice.playing)
		assert(phone.job_voice.stream.get_list_stream(0).resource_path.get_file().begins_with(locale.left(2) + "_"))
		phone.job_voice.stop()
	print("Dispatch audio OK, ", jobs.size(), " prompts in seven languages")
	quit()
