extends SceneTree

const STATE := ["standing_legs", "phase", "walking_backwards", "travel_direction", "pose_pace", "weight", "lateral_shift", "wave_weight", "lateral_speed", "forward_lean", "wrist_angles", "upright_bases"]

func _check_shared_portrait(game) -> void:
	var pair: Array[Node3D] = []
	var landmarks := [[], []]
	for variant in 2:
		game._make_walker("Portrait test", 12, 6.42, 1, Color.BLUE, Color.BLACK, variant == 1)
		var person: Node3D = game.walker_data.pop_back().actor
		pair.append(person)
		game._animate_steps(person, 0, 1.0 / 60, false, .17)
		for label in ["Face", "Hair", "EyelidRims", "Facial features"]:
			landmarks[variant].append(person.find_child(label, true, false))
	assert(pair[1].get_meta("gait").upper_body.size() == pair[0].get_meta("gait").upper_body.size() - 5)
	var face := pair[1].get_node("Face") as Node3D
	var anchors := {}
	for ear in pair[0].get_children():
		if ear is MeshInstance3D and ear.mesh == preload("res://characters/Pinna.obj"):
			anchors[signf(ear.position.x)] = face.transform.affine_inverse() * ear.transform
	var ears: Array[Node3D] = []
	for ear in face.get_children():
		if ear is MeshInstance3D and ear.mesh == preload("res://characters/Pinna.obj"):
			ears.append(ear)
	assert(ears.size() == 2 and ears[0].position.x * ears[1].position.x < 0)
	for distance in [.02, .06, 0.0, -.02]:
		for frame in 60:
			for actor in pair:
				game._animate_steps(actor, distance, 1.0 / 60, false, .17, frame % 17 > 4)
			for ear in ears:
				var fitted: Transform3D = anchors[signf(ear.position.x)]
				assert(ear.global_transform.is_equal_approx(face.global_transform * fitted))
			for i in landmarks[0].size():
				assert(landmarks[0][i].global_transform == landmarks[1][i].global_transform)
	for actor in pair:
		actor.free()
	print("Shared portrait matched independent face, hair, eyelids and features in 240 poses")

func snapshot(person: Node3D, gait) -> Dictionary:
	var result := {"state": {}, "poses": {}, "bones": {}, "meshes": {}}
	for key in STATE:
		var value = gait.get(key)
		result.state[key] = value.duplicate() if value is Array or value is PackedFloat32Array else value
	for part: Node3D in person.find_children("*", "Node3D", true, false):
		result.poses[part] = part.transform
		if part is Skeleton3D:
			var poses: Array[Transform3D] = []
			for bone in part.get_bone_count():
				poses.append(part.get_bone_pose(bone))
			result.bones[part] = poses
	for palm in gait.palms:
		result.meshes[palm] = palm.mesh
	return result

func restore(saved: Dictionary, gait) -> void:
	for key in STATE:
		var value = saved.state[key]
		gait.set(key, value.duplicate() if value is Array or value is PackedFloat32Array else value)
	for part in saved.poses:
		part.transform = saved.poses[part]
	for rig: Skeleton3D in saved.bones:
		for bone in rig.get_bone_count():
			rig.set_bone_pose(bone, saved.bones[rig][bone])
	for palm in saved.meshes:
		palm.mesh = saved.meshes[palm]

func check_cuff_alignment(gait) -> void:
	for i in 2:
		var rig: Skeleton3D = gait.knees[i]
		var cuff := rig.get_bone_global_pose(rig.find_bone("Cuff"))
		assert(cuff.basis.is_equal_approx(gait.shoes[i].basis))

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var medic: Node3D = game.waiting_medic
	game._animate_steps(medic, 0, 1.0/60)
	var resting = medic.get_meta("gait")
	assert(resting.standing_legs)
	var standing := snapshot(medic, resting)
	resting.wave(.25, true, .25)
	assert(resting.palms[1].transform != standing.poses[resting.palms[1]])
	resting.advance(0, 1.0/60, false)
	assert(resting.standing_legs)
	resting.sit()
	check_cuff_alignment(resting)
	assert(not resting.standing_legs)
	resting.advance(0, 1.0/60, false)
	for part in resting.legs + resting.shoes:
		assert(part.transform == standing.poses[part])
	for rig in resting.knees:
		for bone in rig.get_bone_count():
			assert(rig.get_bone_pose(bone) == standing.bones[rig][bone])
	for step in [0.0, .35, 1.0]:
		for i in 2:
			resting.trike_step(i, step, 1.0)
		check_cuff_alignment(resting)
	resting.advance(.025, 1.0/60, false)
	check_cuff_alignment(resting)
	assert(not resting.standing_legs)
	print("Medic waves, sits, restores standing joints and starts walking")
	# A second lean must still restore the original head orientation.
	var head: Node3D = medic.get_node("Face")
	var upright: Basis = standing.poses[head].basis
	for pause in [false, true]:
		for step in 12:
			resting.advance(.025, 1.0/60, false)
		assert(not head.basis.is_equal_approx(upright))
		resting.advance(.025, 0.0 if pause else 1.0/60, false, 0.0, 0.0, false)
		assert(head.basis == upright and resting.upright_bases.is_empty())
	# A portrait may be fitted after the first leaning frame.
	resting.advance(.025, 1.0 / 60, false)
	var portrait := Node3D.new()
	medic.add_child(portrait)
	portrait.position = Vector3(0, 1.5, 0)
	portrait.rotation.y = .27
	var original := portrait.basis
	resting.register_body_part(portrait)
	resting.hip_hinge(.24)
	assert(not portrait.basis.is_equal_approx(original))
	resting.advance(.025, 1.0 / 60, false)
	resting.advance(0.0, 0.0, false)
	assert(portrait.basis == original and head.basis == upright)
	var people: Array[Node3D] = [game.walker]
	for item in game.walker_data:
		if item.get("pushing", false):
			people.append(item.actor)
	assert(people.size() == 3)
	var checked := 0
	for person in people:
		game._animate_steps(person, 0, 1.0 / 60.0, person != game.walker)
		var gait = person.get_meta("gait")
		# Begin from a running hand transition, then fit a two-handed grip.
		for frame in 20:
			gait.advance(.1, 1.0 / 60.0, false)
		for frame in 90:
			var before := snapshot(person, gait)
			var distance: float = [.0, .025, -.025][(frame / 15) % 3]
			var tuck := .4 if frame >= 60 else 0.0
			var reference: Dictionary
			for deferred in [false, true]:
				if deferred:
					restore(before, gait)
				gait.advance(distance, 1.0 / 60.0, true, tuck, 0.0, true, deferred)
				for hand in 2:
					var grip := Vector3(-.24 if hand == 0 else .24, 1.13, -.42)
					gait.reach_with_hand(hand, person.to_global(grip))
				var after := snapshot(person, gait)
				if not deferred:
					reference = after
					continue
				for part in reference.poses:
					assert(after.poses[part].is_equal_approx(reference.poses[part]), "Changed grip/body pose: " + str(part.name))
				for rig in reference.bones:
					for bone in reference.bones[rig].size():
						assert(after.bones[rig][bone].is_equal_approx(reference.bones[rig][bone]))
				for palm in reference.meshes:
					assert(after.meshes[palm] == reference.meshes[palm])
				for key in STATE:
					assert(after.state[key] == reference.state[key], "Changed walking state: " + key)
			checked += 1
	print("Deferred two-hand fitting matches full intermediate poses for ", checked, " player/stroller/rollator states, including running-hand transitions, stops, reversal and tuck.")
	_check_shared_portrait(game)
	game._finish_quit(false)
