extends Node3D

const Model := preload("res://environment/telehandler_model.gd")
const SITE := Vector3(-275, .02, 91)
const PRE_RELOCATION_SITE := Vector3(-533, .02, 64)
const HOME := Vector3(-9, 0, 3)
const PICKUP := Vector3(-9, 0, -4.5)
const BAY := Vector3(8, 0, -3.5)
const PALLET_SOCKET := Vector3(0, -.475, -.40)
const HULL := AABB(Vector3(-1.25, 0, -3.6), Vector3(2.5, 2.8, 6.2))
const TITLE := "Move the pallet to the marked bay."
const RECEIPT := "Pallet delivered!"

var city: Node3D
var machine: Node3D
var operator: Node3D
var boarding: Node3D
var boom: Node3D
var extension: Node3D
var forks: Node3D
var wheel: Node3D
var wheel_rest := Basis.IDENTITY
var knuckles: Array[Node3D] = []
var rams: Array[Dictionary] = []
var posed_lift := INF
var posed_reach := INF
var pallet: Node3D
var driving := false
var cab_view := false
var attached := false
var delivered := false
var drive_speed := 0.0
var steering := 0.0
var posed_steering := INF
var lift := -.10
var reach := 0.0
var lift_up := false
var extended := false
var lift_key := false
var reach_key := false
var transfer_key := false
var machine_bound := -1
var nearby_bounds: Array[int] = []
var engine_audio: AudioStreamPlayer3D

func build(town: Node3D, at: Vector3 = SITE) -> void:
	city = town
	name = "TelehandlerJob"
	position = at
	city.add_child(self)
	var ground: MeshInstance3D = city._make_driving_surface("Pallet yard", Vector3(34, .25, 22), Vector3(0, -.125, 0), Color("#888276"), true, self)
	ground.material_override = city._noise_material(Color("#736e63"), Color("#a49b88"), 4.0, .20)
	city.ground_finishes.append(ground.material_override)
	var approach: MeshInstance3D = city._make_driving_surface("Pallet yard walking approach", Vector3(4, .25, 4), Vector3(0, -.125, -13), Color("#888276"), true, self)
	approach.material_override = ground.material_override
	var marking := StandardMaterial3D.new()
	marking.albedo_color = Color("#e6bc42")
	marking.roughness = .88
	for offset in [Vector3(-1.5, .012, 0), Vector3(1.5, .012, 0), Vector3(0, .012, -1.5), Vector3(0, .012, 1.5)]:
		var stripe := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(.10, .012, 3.1) if offset.x != 0 else Vector3(3.1, .012, .10)
		stripe.mesh = box
		stripe.position = BAY + offset
		stripe.material_override = marking
		stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(stripe)
	machine = Node3D.new()
	add_child(machine)
	machine.position = HOME
	var parts: Dictionary = Model.new().build(machine, city.work_vehicle_yard)
	boom = parts.boom
	extension = parts.extension
	forks = parts.forks
	wheel = parts.steering_wheel
	wheel_rest = wheel.basis
	knuckles.assign(parts.steering_knuckles)
	rams.assign(parts.rams)
	boarding = parts.boarding
	var seat: Node3D = parts.seat
	operator = city._add_seated_occupant(machine, "Telescopic handler", machine.to_local(seat.global_position) + Vector3.UP * .68, true)
	operator.rotation.y = 0
	city._add_gripping_hands(operator)
	_pose_steering()
	operator.hide()
	pallet = Node3D.new()
	pallet.name = "Transport pallet"
	add_child(pallet)
	pallet.position = PICKUP
	var wood := Color("#a78553")
	for x in [-.49, 0.0, .49]:
		city.work_vehicle_yard._box(pallet, "Pallet bottom board", Vector3(.145, .022, .8), Vector3(x, .011, 0), wood)
		city.work_vehicle_yard._box(pallet, "Pallet cross board", Vector3(.145, .022, .8), Vector3(x, .111, 0), wood)
		for z in [-.32, 0.0, .32]:
			city.work_vehicle_yard._box(pallet, "Pallet block", Vector3(.145, .078, .145), Vector3(x, .061, z), wood)
	for z in [-.3275, -.1775, 0.0, .1775, .3275]:
		var width := .145 if absf(z) > .3 else .100
		city.work_vehicle_yard._box(pallet, "Pallet deck board", Vector3(1.2, .022, width), Vector3(0, .133, z), wood)
	Model.new()._batch_fixed(pallet)
	_pose_forks()
	machine_bound = city.building_bounds.size()
	city.building_bounds.append(machine.global_transform * HULL)
	var envelope := AABB(global_position + Vector3(-25, -1, -18), Vector3(50, 6, 36))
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
	for offset in [Vector3(-2.2, 0, 0), Vector3(-2.8, 0, 1.4), Vector3(2.6, 0, 0)]:
		var point := machine.to_global(offset)
		point.y = city._foot_height(point.x, point.z)
		if city._on_foot_clear(point):
			landing = point
			break
	if not landing.is_finite() and recovery:
		var point := to_global(Vector3(-19, 0, 0))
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
	return machine.to_local(operator.global_position) + Vector3(0, .55, -.10)

func toggle_lift() -> void:
	lift_up = not lift_up

func toggle_reach() -> void:
	extended = not extended

func transfer() -> void:
	if not driving or absf(drive_speed) > .25: return
	if attached:
		if lift > -.065: return
		var point := to_local(pallet.global_position)
		if point.y > .18: return
		pallet.reparent(self, true)
		pallet.position.y = 0
		pallet.rotation = Vector3(0, machine.rotation.y, 0)
		attached = false
		if not delivered and Vector2(pallet.position.x, pallet.position.z).distance_to(Vector2(BAY.x, BAY.z)) < 1.45:
			delivered = true
			city._reward_delivery(25)
			city.phone.record_delivery(RECEIPT, "Telescopic handler")
			city.phone.receive(RECEIPT)
			city._refresh_ui()
		city._save_checkpoint()
	else:
		if delivered: return
		var socket := forks.to_global(PALLET_SOCKET)
		if socket.distance_to(pallet.global_position) > .48: return
		pallet.reparent(forks, false)
		pallet.transform = Transform3D(Basis.IDENTITY, PALLET_SOCKET)
		attached = true
		city._save_checkpoint()

func pose_allowed(pose: Transform3D) -> bool:
	var footprint := pose * HULL
	if footprint.position.x < -16.7 or footprint.end.x > 16.7 \
			or footprint.position.z < -10.7 or footprint.end.z > 10.7: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	return true

func _pose_forks() -> void:
	if posed_lift == lift and posed_reach == reach: return
	posed_lift = lift
	posed_reach = reach
	boom.rotation.x = lift
	extension.position = Vector3(0, -.42, -2.86 - reach)
	forks.rotation.x = -lift
	Model.pose_rams(boom, rams)

func _pose_steering() -> void:
	if posed_steering == steering: return
	posed_steering = steering
	for pivot in knuckles:
		pivot.rotation.y = -steering if pivot.position.z < 0 else steering
	var axis := Vector3(0, cos(.95), sin(.95))
	wheel.basis = wheel_rest * Basis(axis, -steering * 2.4)
	for arm: Node3D in operator.get_meta("arms"):
		var side := signf(arm.position.x)
		var radial := Vector3.RIGHT * side
		var shoulder_basis := arm.global_basis.orthonormalized()
		var wheel_basis := wheel.global_basis.orthonormalized()
		var across := shoulder_basis.inverse() * (wheel_basis * radial)
		var toward_driver := shoulder_basis.inverse() * (wheel_basis * axis)
		var hand := arm.get_node("Hand") as Node3D
		hand.basis = Basis(across, toward_driver, across.cross(toward_driver) * side)
		city._fit_driver_arm(arm, wheel.to_global(radial * .16), Vector3.UP * .060)

func advance(keys: Vector2, delta: float) -> void:
	if not driving or not is_finite(delta) or delta <= 0: return
	var available: bool = city._forklift_controls_available()
	var q := available and Input.is_key_pressed(KEY_Q)
	var r := available and Input.is_key_pressed(KEY_R)
	var e := available and Input.is_key_pressed(KEY_E)
	if q and not lift_key: toggle_lift()
	if r and not reach_key: toggle_reach()
	if e and not transfer_key: transfer()
	lift_key = q
	reach_key = r
	transfer_key = e
	lift = move_toward(lift, .40 if lift_up else -.10, delta * .35)
	reach = move_toward(reach, 1.5 if extended else 0.0, delta * .8)
	_pose_forks()
	var input := keys.clamp(Vector2(-1, -1), Vector2.ONE) if available else Vector2.ZERO
	steering = move_toward(steering, input.x * .50, delta * .9)
	drive_speed = move_toward(drive_speed, -input.y * (3.0 if input.y < 0 else 1.7), delta * 3.5)
	var distance := drive_speed * delta
	var pieces := maxi(1, ceili(absf(distance) / .12))
	for part in pieces:
		var step := distance / pieces
		var pose := machine.transform
		pose.basis = Basis(Vector3.UP, machine.rotation.y - step * tan(steering) / 2.9)
		pose.origin += -pose.basis.z * step
		if not pose_allowed(pose):
			drive_speed = 0
			break
		machine.transform = pose
		for pivot in knuckles:
			var rolling := pivot.get_node("Wheel") as Node3D
			rolling.rotate_object_local(Vector3.RIGHT, -step / .58)
	if distance != 0.0:
		city.replace_building_bound(machine_bound, machine.global_transform * HULL)
	_pose_steering()

func hint() -> String:
	if delivered: return tr(RECEIPT)
	var controls := tr("Left stick Steer · RT Gas · LT Brake · LB Lift · D-pad right Extend · A Load · X Exit") \
		if city._shows_controller_hints() else tr("Q Lift · R Extend · E Pick up or drop")
	return tr(TITLE) + "\n" + controls

func checkpoint() -> Dictionary:
	return {"version":2, "position":machine.position, "heading":machine.rotation.y,
		"pallet":pallet.global_transform, "attached":attached, "delivered":delivered,
		"lift":lift, "reach":reach, "lift_up":lift_up, "extended":extended, "driving":driving, "cab_view":cab_view}

func reset() -> void:
	if not is_instance_valid(machine): return
	if driving and not leave(true): return
	machine.transform = Transform3D(Basis.IDENTITY, HOME)
	pallet.reparent(self, true)
	pallet.transform = Transform3D(Basis.IDENTITY, PICKUP)
	attached = false
	delivered = false
	lift = -.10
	reach = 0
	lift_up = false
	extended = false
	lift_key = false
	reach_key = false
	transfer_key = false
	steering = 0
	posed_steering = INF
	_pose_forks()
	_pose_steering()
	city.replace_building_bound(machine_bound, machine.global_transform * HULL)

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null:
		reset()
		return false
	if not saved is Dictionary or saved.get("version") not in [1, 2]: return false
	if not saved.get("position") is Vector3 or not saved.position.is_finite(): return false
	if not saved.get("pallet") is Transform3D or not saved.pallet.is_finite(): return false
	for key in ["heading", "lift", "reach"]:
		if not saved.get(key) is float or not is_finite(saved[key]): return false
	for key in ["attached", "delivered", "lift_up", "extended", "driving", "cab_view"]:
		if not saved.get(key) is bool: return false
	if saved.lift < -.10 or saved.lift > .40 or saved.reach < 0 or saved.reach > 1.5: return false
	if saved.attached and saved.delivered: return false
	var pose := Transform3D(Basis(Vector3.UP, saved.heading), saved.position)
	if not pose_allowed(pose): return false
	if driving and not leave(true): return false
	machine.transform = pose
	lift = saved.lift
	reach = saved.reach
	lift_up = saved.lift_up
	extended = saved.extended
	_pose_forks()
	if saved.attached:
		pallet.reparent(forks, false)
		pallet.transform = Transform3D(Basis.IDENTITY, PALLET_SOCKET)
	else:
		pallet.reparent(self, true)
		var pallet_pose: Transform3D = saved.pallet
		if saved.version == 1:
			pallet_pose.origin += SITE - PRE_RELOCATION_SITE
		pallet.global_transform = pallet_pose
	attached = saved.attached
	delivered = saved.delivered
	city.replace_building_bound(machine_bound, machine.global_transform * HULL)
	drive_speed = 0
	steering = 0
	posed_steering = INF
	_pose_steering()
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		engine_audio.play()
		city.walker.hide()
	return true
