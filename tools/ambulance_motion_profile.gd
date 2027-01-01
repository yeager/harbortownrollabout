extends SceneTree
## Headless transform and frame dispatch cost for two moving ambulance bodies.
## Run with --headless --fixed-fps 60. Repeat with -- --flip to reverse order.
const Trim = preload("res://scripts/ambulance_trim_batch.gd")
const FRAMES := 300

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var pairs: Array[Node3D] = []
	for retain in [true, false]:
		var pair := Node3D.new()
		for n in 2:
			var model := preload("res://vehicles/ambulance.glb").instantiate()
			pair.add_child(model)
			var grouped := Trim.build(model, retain)
			assert(grouped == 182)
		pairs.append(pair)
	var timings := [[], []]
	var flip := int("--flip" in OS.get_cmdline_user_args())
	for block in 40:
		var variant := int(block % 4 in [1, 2]) ^ flip
		var pair := pairs[variant]
		root.add_child(pair)
		for warmup in 20:
			await process_frame
		var start := Time.get_ticks_usec()
		for frame in FRAMES:
			for n in 2:
				pair.get_child(n).transform = Transform3D(Basis(Vector3.UP, frame * .003), Vector3(n * 10, 0, frame * .10))
			await process_frame
		timings[variant].append(float(Time.get_ticks_usec() - start) / FRAMES)
		root.remove_child(pair)
	for variant in 2:
		var samples: Array = timings[variant]
		samples.sort()
		print("retained=", variant == 0, " median_us=", (samples[9] + samples[10]) / 2.0,
			" mean_us=", samples.reduce(func(a, b): return a + b) / samples.size(), " blocks=", samples)
		pairs[variant].free()
	quit()
