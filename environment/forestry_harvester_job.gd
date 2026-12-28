extends Node3D
## A small managed forestry plot. Coordinates and progress are local to the plot.

const Batch := preload("res://environment/telehandler_model.gd")
const CUT_SECONDS := 1.4
const Model := preload("res://environment/forestry_harvester_model.gd")
const SITE := Vector3(-664, .12, 86)
const HOME := Vector3(0, 0, 7)
const HULL := AABB(Vector3(-1.55, -.05, -4.1), Vector3(3.1, 3.9, 7.9))
const TREE_POINTS := [Vector3(-3,0,-1), Vector3(3,0,-4), Vector3(-3,0,-10)]
const TITLE := "Harvest the three marked trees."
const RECEIPT := "Forestry plot completed!"

var city: Node3D
var machine: Node3D
var operator: Node3D
var boarding: Node3D
var wheel: Node3D
var wheel_rest := Basis.IDENTITY
var boom_yaw := 0.0
var front: Node3D
var boom: Node3D
var stick: Node3D
var head: Node3D
var rollers: Model.FeedRollers
var wheels: Array[Node3D] = []
var trees: Array[Node3D] = []
var logs: Array[Node3D] = []
var cut: Array[bool] = [false, false, false]
var fall: Array[float] = [0.0, 0.0, 0.0]
var driving := false
var cab_view := false
var completed := false
var drive_speed := 0.0
var steering := 0.0
var posed_steering := INF
var machine_bound := -1
var nearby_bounds: Array[int] = []
var engine_audio: AudioStreamPlayer3D
var saw_audio: AudioStreamPlayer3D
var saw_time := 0.0

func build(town: Node3D, at: Vector3 = SITE) -> void:
	city = town
	name = "ForestryHarvesterJob"
	position = at
	city.add_child(self)
	var ground: MeshInstance3D = city._make_driving_surface("Forestry plot", Vector3(24,.25,32), Vector3(0,-.125,-2), Color("#796d4d"), true, self)
	ground.material_override = city._noise_material(Color("#5d5038"), Color("#96805a"), 4.0, .28)
	city.ground_finishes.append(ground.material_override)
	var sign_root := Node3D.new()
	add_child(sign_root)
	sign_root.position = Vector3(9, 0, 12)
	var yard: Node3D = city.work_vehicle_yard
	for x in [-.85, .85]:
		yard._box(sign_root, "Sign post", Vector3(.10, 2.0, .10), Vector3(x, 1, 0), Color("#5d5142"))
	yard._box(sign_root, "Forestry sign", Vector3(2.4, .58, .12), Vector3(0, 1.8, 0), Color("#31483b"))
	var label := Label3D.new()
	label.text = tr("Forestry harvester")
	label.font_size = 34
	label.pixel_size = .008
	label.position = Vector3(0, 1.8, .075)
	label.modulate = Color("#f0e5c4")
	sign_root.add_child(label)
	machine = Node3D.new()
	add_child(machine)
	machine.position = HOME
	var parts: Dictionary = Model.new().build(machine, city.work_vehicle_yard)
	front = parts.front
	boom = parts.boom
	stick = parts.stick
	head = parts.head
	rollers = parts.rollers
	wheel = parts.wheel
	wheel_rest = wheel.basis
	wheels.assign(parts.wheels)
	boarding = Node3D.new()
	machine.add_child(boarding)
	boarding.position = Vector3(-1.65, 0, -.8)
	var seat: Node3D = parts.seat
	operator = city._add_workplace_driver(front, "Forestry harvester", seat)
	operator.hide()
	for index in TREE_POINTS.size():
		var tree := Node3D.new()
		tree.name = "Marked tree"
		add_child(tree)
		tree.position = TREE_POINTS[index]
		trees.append(tree)
		yard._cylinder(tree, "Trunk", .23, 6.5, Vector3(0,3.25,0), Color("#715138"))
		yard._cylinder(tree, "Harvest mark", .24, .12, Vector3(0,1.15,0), Color("#e5b347"))
		for tier in 4:
			var crown := MeshInstance3D.new()
			var cone := CylinderMesh.new()
			cone.top_radius = .06
			cone.bottom_radius = 1.65 - tier * .25
			cone.height = 2.25
			cone.radial_segments = 9
			crown.mesh = cone
			crown.material_override = city._material(Color("#36543a").lightened(tier * .025))
			crown.position.y = 3.4 + tier * 1.05
			tree.add_child(crown)
		var stack := Node3D.new()
		add_child(stack)
		stack.position = TREE_POINTS[index]
		for piece in 3:
			yard._cylinder(stack, "Processed log", .20, 1.8, Vector3(0,.22+int(piece/2.0)*.37,(piece%2)*.42), Color("#77563b"), Vector3.BACK)
		stack.hide()
		logs.append(stack)
		Batch.new()._batch_fixed(tree)
	machine_bound = city.building_bounds.size()
	city.building_bounds.append(machine.global_transform * HULL)
	var envelope := AABB(global_position + Vector3(-15,-2,-23), Vector3(30,8,42))
	for index in machine_bound:
		if envelope.intersects(city.building_bounds[index]): nearby_bounds.append(index)
	engine_audio = AudioStreamPlayer3D.new()
	var diesel := preload("res://audio/wheel_loader_recorded_engine.wav").duplicate() as AudioStreamWAV
	diesel.loop_mode = AudioStreamWAV.LOOP_FORWARD
	engine_audio.stream = diesel
	engine_audio.volume_db = -18
	machine.add_child(engine_audio)
	saw_audio = AudioStreamPlayer3D.new()
	saw_audio.stream = preload("res://audio/plough.wav")
	saw_audio.volume_db = -16
	head.add_child(saw_audio)

func can_board() -> bool:
	return not driving and is_instance_valid(machine) and city.walker.visible and not city.scooter.visible \
		and city.walker.global_position.distance_to(boarding.global_position) < 1.8

func board() -> bool:
	if not can_board(): return false
	driving = true
	drive_speed = 0
	steering = 0
	posed_steering = INF
	_pose_steering()
	operator.show()
	engine_audio.play()
	city.walker.hide()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	city.release_pedal_keys = city._keyboard_pedal_pressed()
	city.phone.receive(TITLE)
	return true

func leave(recovery := false) -> bool:
	if not driving or (absf(drive_speed) > .2 and not recovery): return false
	var landing := Vector3.INF
	for offset in [Vector3(-2.2,0,0), Vector3(2.2,0,0), Vector3(-3,0,2)]:
		var point := machine.to_global(offset)
		point.y = city._foot_height(point.x, point.z)
		if city._on_foot_clear(point):
			landing = point
			break
	if not landing.is_finite() and recovery:
		var point := to_global(Vector3(0,0,17))
		point.y = city._foot_height(point.x, point.z)
		if city._on_foot_clear(point): landing = point
	if not landing.is_finite(): return false
	for index in trees.size():
		if cut[index]:
			fall[index] = 1
			trees[index].hide()
			logs[index].show()
	driving = false
	cab_view = false
	drive_speed = 0
	operator.hide()
	engine_audio.stop()
	_stop_feed()
	city.walker.global_position = landing
	city.walker.show()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	return true

func driver_eye() -> Vector3:
	return front.transform * city._workplace_driver_eye(operator)

func pose_allowed(pose: Transform3D, cut_state: Variant = null) -> bool:
	var footprint := pose * HULL
	if footprint.position.x < -11.6 or footprint.end.x > 11.6 or footprint.position.z < -17.6 or footprint.end.z > 13.6: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	# Keep standing trees outside the chassis, while allowing the head to reach them.
	for index in trees.size():
		if not (cut[index] if cut_state == null else cut_state[index]) and footprint.grow(.24).has_point(trees[index].position + Vector3.UP): return false
	return true

func _pose_steering() -> void:
	if steering == posed_steering: return
	posed_steering = steering
	front.rotation.y = -steering * .5
	wheel.basis = wheel_rest * Basis(Vector3(0,cos(.95),sin(.95)), -steering * 2.4)
	for arm: Node3D in operator.get_meta("arms"):
		var side := signf(arm.position.x)
		var radial := Vector3.RIGHT * side
		var shoulder := arm.global_basis.orthonormalized()
		var wb := wheel.global_basis.orthonormalized()
		var across := shoulder.inverse() * (wb * radial)
		var toward := shoulder.inverse() * (wb * Vector3(0,cos(.95),sin(.95)))
		var hand := arm.get_node("Hand") as Node3D
		hand.basis = Basis(across, toward, across.cross(toward) * side)
		city._fit_workplace_arm(arm, wheel.to_global(radial * .185))

func nearest_tree() -> int:
	var best := -1
	var distance := 3.5
	for index in trees.size():
		if cut[index]: continue
		var local := front.to_local(trees[index].global_position) - boom.position
		var horizontal := Vector2(local.x, local.z).length()
		if local.z < .4 and horizontal > 1.0 and horizontal < distance:
			distance = horizontal
			best = index
	return best

func harvest() -> void:
	if not driving or absf(drive_speed) > .2 or saw_time > 0: return
	var index := nearest_tree()
	if index < 0: return
	cut[index] = true
	fall[index] = .001
	saw_time = CUT_SECONDS
	saw_audio.play()
	if cut.count(true) == cut.size() and not completed:
		completed = true
		city._reward_delivery(30)
		city.phone.record_delivery(RECEIPT, "Forestry harvester")
		city.phone.receive(RECEIPT)
		city._refresh_ui()
	city._save_checkpoint()

func _pose_feed() -> void:
	# Opposite rotations move both inner tooth rows toward the back plate (+Z).
	var angle := TAU * smoothstep(0.0, CUT_SECONDS, CUT_SECONDS - saw_time)
	rollers.set_angle(angle)

func _stop_feed() -> void:
	saw_time = 0.0
	saw_audio.stop()
	_pose_feed()

func advance(keys: Vector2, delta: float) -> void:
	if not is_finite(delta) or delta <= 0: return
	for index in trees.size():
		if not cut[index] or fall[index] >= 1: continue
		fall[index] = minf(1, fall[index] + delta / 2.0)
		trees[index].rotation.z = -smoothstep(0, 1, fall[index]) * PI * .48
		if fall[index] >= 1:
			trees[index].hide()
			logs[index].show()
	if saw_time > 0:
		saw_time = maxf(0, saw_time - delta)
		if saw_time == 0.0: saw_audio.stop()
		_pose_feed()
	if not driving: return
	var available: bool = city._forklift_controls_available()
	var e := available and Input.is_key_pressed(KEY_E)
	if e and not e_was_down: harvest()
	e_was_down = e
	var target := nearest_tree()
	var desired_yaw := 0.0
	if target >= 0:
		var direction := front.to_local(trees[target].global_position) - boom.position
		desired_yaw = -atan2(direction.x, -direction.z)
	boom_yaw = move_toward(boom_yaw, desired_yaw, delta * .9)
	boom.rotation = Vector3(-.35, boom_yaw, 0)
	head.basis = stick.global_basis.inverse() * front.global_basis * Basis(Vector3.UP, boom_yaw)
	var input := keys.clamp(Vector2(-1,-1), Vector2.ONE) if available else Vector2.ZERO
	steering = move_toward(steering, input.x * .38, delta * .8)
	drive_speed = move_toward(drive_speed, -input.y * (2.1 if input.y < 0 else 1.2), delta * 2.5)
	var distance := drive_speed * delta
	var pieces := maxi(1, ceili(absf(distance) / .12))
	for part in pieces:
		var step := distance / pieces
		var pose := machine.transform
		pose.basis = Basis(Vector3.UP, machine.rotation.y - step * tan(steering) / 4.0)
		pose.origin += -pose.basis.z * step
		if not pose_allowed(pose):
			drive_speed = 0
			break
		machine.transform = pose
		for rolling in wheels: rolling.rotate_object_local(Vector3.RIGHT, -step / .61)
	if distance != 0:
		city.replace_building_bound(machine_bound, machine.global_transform * HULL)
	_pose_steering()

var e_was_down := false

func hint() -> String:
	if completed: return tr(RECEIPT)
	var controls := tr("Left stick Steer · RT Gas · LT Brake · A Harvest · X Exit") if city._shows_controller_hints() else tr("E Harvest · F Exit")
	return tr(TITLE) + "\n" + controls

func checkpoint() -> Dictionary:
	return {"version":1, "position":machine.position, "heading":machine.rotation.y, "cut":cut.duplicate(), "driving":driving, "cab_view":cab_view}

func reset() -> void:
	if not is_instance_valid(machine): return
	if driving and not leave(true): return
	machine.transform = Transform3D(Basis.IDENTITY, HOME)
	cut = [false, false, false]
	fall = [0.0, 0.0, 0.0]
	completed = false
	drive_speed = 0
	steering = 0
	boom_yaw = 0
	boom.rotation.y = 0
	posed_steering = INF
	e_was_down = false
	_stop_feed()
	for index in trees.size():
		trees[index].rotation = Vector3.ZERO
		trees[index].show()
		logs[index].hide()
	city.replace_building_bound(machine_bound, machine.global_transform * HULL)
	_pose_steering()

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null:
		reset()
		return false
	if not saved is Dictionary or saved.get("version") != 1: return false
	if not saved.get("position") is Vector3 or not saved.position.is_finite(): return false
	if not saved.get("heading") is float or not is_finite(saved.heading): return false
	if not saved.get("cut") is Array or saved.cut.size() != 3: return false
	for value in saved.cut:
		if not value is bool: return false
	if not saved.get("driving") is bool or not saved.get("cab_view") is bool: return false
	var pose := Transform3D(Basis(Vector3.UP, saved.heading), saved.position)
	if not pose_allowed(pose, saved.cut): return false
	reset()
	machine.transform = pose
	for index in trees.size():
		cut[index] = saved.cut[index]
		if cut[index]:
			fall[index] = 1
			trees[index].hide()
			logs[index].show()
	completed = cut.count(true) == cut.size()
	city.replace_building_bound(machine_bound, machine.global_transform * HULL)
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		engine_audio.play()
		city.walker.hide()
	return true
