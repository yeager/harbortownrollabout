extends Node3D
## Collect hay windrows and eject round bales at a dedicated farm plot.

const Model := preload("res://environment/round_baler_model.gd")
const SITE := Vector3(-620, .12, 38)
const HOME := Vector3(0, 0, 9)
const HULL := AABB(Vector3(-1.35, 0, -3.1), Vector3(2.7, 3.5, 9.0))
const ROW_X := [-7.0, 0.0, 7.0]
const SEGMENTS := 16
const TITLE := "Collect the hay and eject the round bales."
const RECEIPT := "Hay baling completed!"

var city: Node3D
var machine: Node3D
var boarding: Node3D
var operator: Node3D
var wheel: Node3D
var wheel_rest := Basis.IDENTITY
var knuckles: Array[Node3D] = []
var wheels: Array[Node3D] = []
var pickup: Node3D
var gate: Node3D
var windrows: Array[MeshInstance3D] = []
var bales: Array[Node3D] = []
var collected := PackedByteArray()
var driving := false
var cab_view := false
var completed := false
var enabled := true
var drive_speed := 0.0
var steering := 0.0
var posed_steering := INF
var pickup_angle := 0.0
var e_was_down := false
var q_was_down := false
var made := 0
var ejected := 0
var machine_bound := -1
var nearby_bounds: Array[int] = []
var engine_audio: AudioStreamPlayer3D

func build(town: Node3D, at: Vector3 = SITE) -> void:
	city = town
	name = "RoundBalerJob"
	position = at
	city.add_child(self)
	var ground: MeshInstance3D = city._make_driving_surface("Hay plot", Vector3(28,.25,38), Vector3(0,-.125,-2), Color("#887b50"), true, self)
	ground.material_override = city._noise_material(Color("#716345"), Color("#a49362"), 4.0, .24)
	city.ground_finishes.append(ground.material_override)
	collected.resize(ROW_X.size() * SEGMENTS)
	var yard: Node3D = city.work_vehicle_yard
	var hay_mesh := SphereMesh.new()
	hay_mesh.radius = .5
	hay_mesh.height = 1.0
	hay_mesh.radial_segments = 8
	hay_mesh.rings = 4
	var hay_finish: Material = city._material(Color("#b39a51"), .96)
	for row in ROW_X.size():
		for segment in SEGMENTS:
			var patch := MeshInstance3D.new()
			patch.mesh = hay_mesh
			patch.material_override = hay_finish
			patch.position = Vector3(ROW_X[row], .11, -9.0 + segment)
			patch.scale = Vector3(.72, .29, 1.08)
			patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(patch)
			windrows.append(patch)
	for index in 3:
		var bale := Node3D.new()
		add_child(bale)
		yard._cylinder(bale, "Round hay bale", .74, 1.25, Vector3(0,.74,0), Color("#b69b50"), Vector3.RIGHT)
		for side in [-1, 1]:
			yard._cylinder(bale, "Bale end", .68, .018, Vector3(side*.635,.74,0), Color("#a68a43"), Vector3.RIGHT)
		bale.hide()
		bales.append(bale)
	machine = Node3D.new()
	add_child(machine)
	machine.position = HOME
	var parts: Dictionary = Model.new().build(machine, yard)
	boarding = parts.boarding
	wheel = parts.wheel
	wheel_rest = wheel.basis
	knuckles.assign(parts.knuckles)
	wheels.assign(parts.wheels)
	pickup = parts.pickup
	gate = parts.gate
	var seat: Node3D = parts.seat
	operator = city._add_seated_occupant(machine, "Tractor with round baler", machine.to_local(seat.global_position) + Vector3.UP * .68, true)
	city._add_gripping_hands(operator)
	operator.hide()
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
	for offset in [Vector3(-2.3,0,0), Vector3(2.3,0,0), Vector3(-3,0,2)]:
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
	driving = false
	cab_view = false
	drive_speed = 0
	operator.hide()
	engine_audio.stop()
	city.walker.global_position = landing
	city.walker.show()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	return true

func driver_eye() -> Vector3:
	return machine.to_local(operator.global_position) + Vector3(0,.55,-.10)

func pose_allowed(pose: Transform3D) -> bool:
	var footprint := pose * HULL
	if footprint.position.x < -13.6 or footprint.end.x > 13.6 or footprint.position.z < -20.6 or footprint.end.z > 16.6: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	return true

func _pose_steering() -> void:
	if steering == posed_steering: return
	posed_steering = steering
	for pivot in knuckles: pivot.rotation.y = -steering
	wheel.basis = wheel_rest * Basis(Vector3.BACK, -steering * 2.4)
	for arm: Node3D in operator.get_meta("arms"):
		var side := signf(arm.position.x)
		var radial := Vector3.RIGHT * side
		var shoulder := arm.global_basis.orthonormalized()
		var wb := wheel.global_basis.orthonormalized()
		var across := shoulder.inverse() * (wb * radial)
		var toward := shoulder.inverse() * (wb * Vector3.UP)
		var hand := arm.get_node("Hand") as Node3D
		hand.basis = Basis(across, toward, across.cross(toward) * side)
		city._fit_driver_arm(arm, wheel.to_global(radial * .16), Vector3.UP * .060)

func toggle_pickup() -> void:
	enabled = not enabled

func harvest() -> void:
	# E ejects one finished bale. The pickup must stop before the gate opens.
	if not driving or absf(drive_speed) > .2 or ejected >= made: return
	var bale := bales[ejected]
	var point := machine.to_global(Vector3(0,0,7.3))
	bale.global_position = point
	bale.global_basis = machine.global_basis
	bale.show()
	ejected += 1
	if ejected == 3 and not completed:
		completed = true
		city._reward_delivery(30)
		city.phone.record_delivery(RECEIPT, "Tractor with round baler")
		city.phone.receive(RECEIPT)
		city._refresh_ui()
	city._save_checkpoint()

func _collect() -> void:
	if not enabled: return
	var point := to_local(machine.to_global(Vector3(0,0,3.88)))
	var changed := false
	for row in ROW_X.size():
		if absf(point.x - ROW_X[row]) > .70: continue
		var segment := roundi(point.z + 9.0)
		if segment < 0 or segment >= SEGMENTS: continue
		var index := row * SEGMENTS + segment
		if collected[index] == 0:
			collected[index] = 1
			windrows[index].hide()
			changed = true
	if changed:
		var count := 0
		for value in collected: count += value
		made = mini(3, count / 16)
		city._save_checkpoint()

func advance(keys: Vector2, delta: float) -> void:
	if not driving or not is_finite(delta) or delta <= 0: return
	var available: bool = city._forklift_controls_available()
	var q := available and Input.is_key_pressed(KEY_Q)
	var e := available and Input.is_key_pressed(KEY_E)
	if q and not q_was_down: toggle_pickup()
	if e and not e_was_down: harvest()
	q_was_down = q
	e_was_down = e
	var input := keys.clamp(Vector2(-1,-1), Vector2.ONE) if available else Vector2.ZERO
	steering = move_toward(steering, input.x * .50, delta * .9)
	drive_speed = move_toward(drive_speed, -input.y * (2.5 if input.y < 0 else 1.4), delta * 3)
	var distance := drive_speed * delta
	var pieces := maxi(1, ceili(absf(distance) / .12))
	for part in pieces:
		var step := distance / pieces
		var pose := machine.transform
		pose.basis = Basis(Vector3.UP, machine.rotation.y - step * tan(steering) / 2.7)
		pose.origin += -pose.basis.z * step
		if not pose_allowed(pose):
			drive_speed = 0
			break
		machine.transform = pose
		_collect()
		if enabled:
			pickup.rotate_object_local(Vector3.RIGHT, -step * 3.0)
		for rolling in wheels:
			rolling.rotate_object_local(Vector3.RIGHT, -step / float(rolling.get_meta("radius")))
	if distance != 0: city.replace_building_bound(machine_bound, machine.global_transform * HULL)
	gate.rotation.x = move_toward(gate.rotation.x, -.6 if made > ejected else 0.0, delta * 2)
	_pose_steering()

func hint() -> String:
	if completed: return tr(RECEIPT)
	var controls := tr("Left stick Steer · RT Gas · LT Brake · LB Pickup · A Eject · X Exit") if city._shows_controller_hints() else tr("Q Pickup · E Eject")
	return tr(TITLE) + "\n" + controls

func checkpoint() -> Dictionary:
	return {"version":1,"position":machine.position,"heading":machine.rotation.y,"collected":collected.duplicate(),
		"bales":bales.map(func(bale: Node3D): return bale.transform), "ejected":ejected,
		"enabled":enabled,"driving":driving,"cab_view":cab_view}

func reset() -> void:
	if not is_instance_valid(machine): return
	if driving and not leave(true): return
	machine.transform = Transform3D(Basis.IDENTITY, HOME)
	collected.fill(0)
	for patch in windrows: patch.show()
	for bale in bales: bale.hide()
	made = 0
	ejected = 0
	completed = false
	enabled = true
	steering = 0
	posed_steering = INF
	_pose_steering()
	city.replace_building_bound(machine_bound, machine.global_transform * HULL)

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null:
		reset()
		return false
	if not saved is Dictionary or saved.get("version") != 1: return false
	if not saved.get("position") is Vector3 or not saved.position.is_finite(): return false
	if not saved.get("heading") is float or not is_finite(saved.heading): return false
	if not saved.get("collected") is PackedByteArray or saved.collected.size() != collected.size(): return false
	for value in saved.collected:
		if value > 1: return false
	if not saved.get("bales") is Array or saved.bales.size() != 3: return false
	for pose: Variant in saved.bales:
		if not pose is Transform3D or not pose.is_finite(): return false
	if not saved.get("ejected") is int or saved.ejected < 0 or saved.ejected > 3: return false
	for key in ["enabled","driving","cab_view"]:
		if not saved.get(key) is bool: return false
	var pose := Transform3D(Basis(Vector3.UP, saved.heading), saved.position)
	if not pose_allowed(pose): return false
	var count := 0
	for value in saved.collected: count += value
	if saved.ejected > mini(3, count / 16): return false
	reset()
	machine.transform = pose
	collected = saved.collected.duplicate()
	for index in windrows.size(): windrows[index].visible = collected[index] == 0
	made = mini(3, count / 16)
	ejected = saved.ejected
	completed = ejected == 3
	enabled = saved.enabled
	for index in bales.size():
		bales[index].transform = saved.bales[index]
		bales[index].visible = index < ejected
	city.replace_building_bound(machine_bound, machine.global_transform * HULL)
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		engine_audio.play()
		city.walker.hide()
	return true
