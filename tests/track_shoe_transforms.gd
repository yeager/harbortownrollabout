extends SceneTree
## Run with a graphical renderer. The dummy backend returns identity transforms.

const Tracks := preload("res://vehicles/bulldozer_tracks.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Track shoe transforms require a graphical renderer")
		quit(1)
		return
	for vehicle in ["bulldozer", "asphalt_paver", "snowmobile"]:
		var model := (load("res://vehicles/" + vehicle + ".glb") as PackedScene).instantiate() as Node3D
		root.add_child(model)
		var tracks := Tracks.new()
		match vehicle:
			"bulldozer": tracks.fit(model)
			"asphalt_paver": tracks.fit_paver(model)
			"snowmobile": tracks.fit_snowmobile(model)
		for motion: Vector2 in [Vector2(.65, 0), Vector2(-.84, 0), Vector2(.093, .274), Vector2(.5, 0)]:
			tracks.advance(motion.x, motion.y)
			if not check_shoes(tracks):
				printerr("Incorrect shoe transform on ", vehicle, " after ", motion)
				quit(1)
				return
		# Put shoe zero on both sides of each transition and across the loop seam.
		for run: Vector2 in [tracks.lower_run, tracks.upper_run]:
			if run == Vector2.ZERO:
				continue
			for boundary: float in [0.0, run.x, run.y]:
				for delta: float in [-.002, -.0001, 0.0, .0001, .002]:
					tracks.advance(boundary + delta - tracks.offsets.x, 0.0)
					if not check_shoes(tracks):
						printerr("Incorrect shoe transition on ", vehicle, " at ", boundary + delta)
						quit(1)
						return
		model.free()
	print("Track shoe transforms verified through reversal, turn and straight exit")
	quit()

func check_shoes(tracks: Tracks) -> bool:
	var path := tracks.circuit
	var length := path.get_baked_length()
	for side in tracks.belts.size():
		var belt := tracks.belts[side].multimesh
		var shift := Vector3.RIGHT * tracks.track_center * (-1 if side == 0 else 1)
		for i in belt.instance_count:
			var along := fposmod(i * length / belt.instance_count + tracks.offsets[side], length)
			var before := path.sample_baked(fposmod(along - .045, length))
			var after := path.sample_baked(fposmod(along + .045, length))
			var back := after.direction_to(before)
			var expected := Transform3D(Basis(Vector3.RIGHT, back.cross(Vector3.RIGHT), back),
					path.sample_baked(along) + shift)
			if not expected.is_equal_approx(belt.get_instance_transform(i)):
				return false
	return true
