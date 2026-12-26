extends Node3D
## Deploy the rail wheels, inspect the test track and return to road mode.

const Model := preload("res://environment/road_rail_model.gd")
const SITE := Vector3(-405,.12,90)
const HOME := Vector3(-7,0,0)
const HOME_YAW := -PI/2
const HULL := AABB(Vector3(-1.45,-.06,-3.67),Vector3(2.90,3.55,7.34))
const TITLE := "Deploy the rail wheels and inspect the track."
const RECEIPT := "The rail inspection is complete!"
const VEHICLE := "Road-rail maintenance truck"

var city: Node3D
var machine: Node3D
var boarding: Node3D
var operator: Node3D
var steering: Node3D
var wheel_rest := Basis.IDENTITY
var front_gear: Node3D
var rear_gear: Node3D
var wheels: Array[Node3D] = []
var knuckles: Array[Node3D] = []
var rail_wheels: Array[Node3D] = []
var grips: Array[Node3D] = []
var driving := false
var cab_view := false
var rail_requested := false
var deployment := 0.0
var speed := 0.0
var steering_angle := 0.0
var yaw := HOME_YAW
var posed_steering := INF
var q_down := false
var stage := 0
var machine_bound := -1
var nearby_bounds: Array[int] = []
var engine_audio: AudioStreamPlayer3D
var gear_audio: AudioStreamPlayer3D
var rail_audio: AudioStreamPlayer3D

func build(town: Node3D) -> void:
	city = town
	name = "RoadRailJob"
	position = SITE
	city.add_child(self)
	var yard: Node3D = city.work_vehicle_yard
	var ground: MeshInstance3D = city._make_driving_surface("Road-rail training apron",Vector3(24,.25,16),Vector3(0,-.125,0),Color("#858b85"),true,self)
	ground.material_override = city._noise_material(Color("#686c67"),Color("#90938b"),4,.52)
	city.ground_finishes.append(ground.material_override)
	for index in 27:
		yard._box(self,"Track sleeper",Vector3(.22,.055,2.4),Vector3(-10.4+index*.8,.012,0),Color("#625344"))
	for side in [-1,1]:
		yard._box(self,"Rail foot",Vector3(22.0,.045,.18),Vector3(0,.045,side*.7175),Color("#645a50"))
		yard._box(self,"Rail head",Vector3(22.0,.055,.075),Vector3(0,.09,side*.7175),Color("#a3a9a7"))
	# Fixed rails and sleepers share a small number of surfaces.
	Model.new()._batch_fixed(self)
	machine = Node3D.new()
	add_child(machine)
	machine.position = HOME
	machine.rotation.y = HOME_YAW
	var parts: Dictionary = Model.new().build(machine,yard)
	boarding = parts.boarding
	steering = parts.steering
	wheel_rest = steering.basis
	wheels.assign(parts.wheels)
	knuckles.assign(parts.knuckles)
	rail_wheels.assign(parts.rail_wheels)
	front_gear = parts.front_gear
	rear_gear = parts.rear_gear
	grips.assign([parts.grip_left,parts.grip_right])
	var seat: Node3D = parts.seat
	operator = city._add_seated_occupant(machine,VEHICLE,machine.to_local(seat.global_position)+Vector3.UP*.68,true)
	city._add_gripping_hands(operator)
	for arm: Node3D in operator.get_meta("arms"): arm.rotation = Vector3.ZERO
	_pose_controls()
	operator.hide()
	machine_bound = city.building_bounds.size()
	city.building_bounds.append(machine.global_transform * HULL)
	var envelope := AABB(SITE+Vector3(-14,-2,-10),Vector3(28,8,20))
	for index in machine_bound:
		if envelope.intersects(city.building_bounds[index]): nearby_bounds.append(index)
	engine_audio = AudioStreamPlayer3D.new()
	var diesel := preload("res://audio/wheel_loader_recorded_engine.wav").duplicate() as AudioStreamWAV
	diesel.loop_mode = AudioStreamWAV.LOOP_FORWARD
	engine_audio.stream = diesel
	engine_audio.volume_db = -18
	machine.add_child(engine_audio)
	gear_audio = AudioStreamPlayer3D.new()
	gear_audio.stream = preload("res://audio/fork_raise.wav")
	gear_audio.volume_db = -17
	machine.add_child(gear_audio)
	rail_audio = AudioStreamPlayer3D.new()
	var rolling := preload("res://audio/crawler_track_roll.wav").duplicate() as AudioStreamWAV
	rolling.loop_mode = AudioStreamWAV.LOOP_FORWARD
	rail_audio.stream = rolling
	rail_audio.volume_db = -22
	machine.add_child(rail_audio)

func can_board() -> bool:
	return not driving and is_instance_valid(machine) and city.walker.visible and not city.scooter.visible \
		and city.walker.global_position.distance_to(boarding.global_position) < 1.8

func board() -> bool:
	if not can_board(): return false
	driving = true
	speed = 0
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
	if not driving or (absf(speed) > .2 and not recovery): return false
	if deployment > .01 and not recovery: return false
	var landing := Vector3.INF
	for offset in [Vector3(-2.2,0,-1),Vector3(2.2,0,-1),Vector3(-2.4,0,1)]:
		var point := machine.to_global(offset)
		point.y = city._foot_height(point.x,point.z)
		if city._on_foot_clear(point): landing = point; break
	if not landing.is_finite() and recovery:
		var point := to_global(Vector3(-9,0,6))
		point.y = city._foot_height(point.x,point.z)
		if city._on_foot_clear(point): landing = point
	if not landing.is_finite(): return false
	driving = false
	cab_view = false
	speed = 0
	operator.hide()
	engine_audio.stop()
	rail_audio.stop()
	gear_audio.stop()
	city.walker.global_position = landing
	city.walker.show()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	return true

func driver_eye() -> Vector3:
	return machine.to_local(operator.global_position)+Vector3(0,.55,-.10)

func pose_allowed(pose: Transform3D) -> bool:
	var footprint := pose * HULL
	if footprint.position.x < -11.5 or footprint.end.x > 11.5 or footprint.position.z < -7.5 or footprint.end.z > 7.5: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	return true

func toggle_rail() -> void:
	if not driving or absf(speed) > .2: return
	if not rail_requested:
		if absf(machine.position.z) > .30 or absf(angle_difference(yaw,HOME_YAW)) > .12: return
		yaw = HOME_YAW
		machine.position.z = 0
		machine.rotation.y = yaw
		rail_requested = true
	else:
		rail_requested = false
	gear_audio.play()

func _pose_gear() -> void:
	front_gear.rotation.x = float(front_gear.get_meta("deploy_angle"))*deployment
	rear_gear.rotation.x = float(rear_gear.get_meta("deploy_angle"))*deployment
	machine.position.y = .12*deployment

func _pose_controls() -> void:
	if steering_angle == posed_steering: return
	posed_steering = steering_angle
	for pivot in knuckles: pivot.rotation.y = -steering_angle
	steering.basis = wheel_rest * Basis(Vector3.BACK,-steering_angle*2.4)
	for arm: Node3D in operator.get_meta("arms"):
		var side := signf(arm.position.x)
		var grip: Node3D = grips[0] if side > 0 else grips[1]
		var hand := arm.get_node("Hand") as Node3D
		hand.basis = arm.global_basis.orthonormalized().inverse() * steering.global_basis.orthonormalized() * Basis.from_scale(Vector3(side,1,1))
		city._fit_driver_arm(arm,grip.global_position,Vector3.UP*.06)

func advance(keys: Vector2, delta: float) -> void:
	if not driving or not is_finite(delta) or delta <= 0: return
	var available: bool = city._forklift_controls_available()
	var q := available and Input.is_key_pressed(KEY_Q)
	if q and not q_down: toggle_rail()
	q_down = q
	if not available: speed = 0; rail_audio.stop(); return
	var input := keys.clamp(Vector2(-1,-1),Vector2.ONE)
	var goal := 1.0 if rail_requested else 0.0
	if deployment != goal:
		deployment = move_toward(deployment,goal,delta*.7)
		_pose_gear()
		speed = 0
		city.replace_building_bound(machine_bound,machine.global_transform * HULL)
		if deployment == 0 and stage == 2 and machine.position.x < -5:
			stage = 3
			city._reward_delivery(30)
			city.phone.record_delivery(RECEIPT,VEHICLE)
			city.phone.receive(RECEIPT)
			city._save_checkpoint()
			city._refresh_ui()
		return
	steering_angle = move_toward(steering_angle,input.x*.48 if deployment == 0 else 0,delta*.9)
	speed = move_toward(speed,-input.y*(4 if deployment == 1 else 2.8),delta*3)
	var distance := speed*delta
	var count := maxi(1,ceili(absf(distance)/.10))
	var actual := 0.0
	for step in count:
		var travel := distance/count
		var next_yaw := yaw if deployment > 0 else yaw-travel*tan(steering_angle)/4.2
		var pose := machine.transform
		pose.basis = Basis(Vector3.UP,next_yaw)
		pose.origin += -pose.basis.z*travel
		pose.origin.y = .12*deployment
		if not pose_allowed(pose): speed = 0; break
		yaw = next_yaw
		machine.transform = pose
		actual += travel
	if actual != 0:
		for wheel: Node3D in (rail_wheels if deployment == 1 else wheels):
			wheel.rotate_object_local(Vector3.RIGHT,-actual/float(wheel.get_meta("radius",.48)))
		city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	_pose_controls()
	if deployment == 1 and absf(actual) > .001:
		if not rail_audio.playing: rail_audio.play()
	else: rail_audio.stop()
	if deployment == 1 and stage == 0 and machine.position.x > 6:
		stage = 1
		city.phone.receive("Track end reached. Return to the apron.")
		city._save_checkpoint()
	elif deployment == 1 and stage == 1 and machine.position.x < -6:
		stage = 2
		city.phone.receive("Retract the rail wheels.")
		city._save_checkpoint()

func hint() -> String:
	if stage == 3: return tr(RECEIPT)
	var action := tr("LB Rail wheels") if city._shows_controller_hints() else tr("Q Rail wheels")
	if stage == 2: return tr("Retract the rail wheels.")+" · "+action
	if stage == 1: return tr("Track end reached. Return to the apron.")
	return tr(TITLE)+" · "+action

func checkpoint() -> Dictionary:
	return {"version":1,"position":machine.position,"yaw":yaw,"stage":stage,"deployment":deployment,
		"rail_requested":rail_requested,"driving":driving,"cab_view":cab_view}

func reset() -> void:
	if driving and not leave(true): return
	machine.position = HOME
	yaw = HOME_YAW
	machine.rotation.y = yaw
	stage = 0
	deployment = 0
	rail_requested = false
	speed = 0
	steering_angle = 0
	posed_steering = INF
	q_down = false
	_pose_gear()
	_pose_controls()
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null: reset(); return false
	if not saved is Dictionary or saved.get("version") != 1: return false
	if not saved.get("position") is Vector3 or not saved.position.is_finite(): return false
	if not saved.get("yaw") is float or not is_finite(saved.yaw): return false
	if not saved.get("stage") is int or saved.stage < 0 or saved.stage > 3: return false
	if not saved.get("deployment") is float or not is_finite(saved.deployment) or saved.deployment < 0 or saved.deployment > 1: return false
	for flag in ["rail_requested","driving","cab_view"]:
		if not saved.get(flag) is bool: return false
	var pose := Transform3D(Basis(Vector3.UP,saved.yaw),saved.position)
	if not pose_allowed(pose): return false
	if saved.deployment > 0 and (absf(saved.position.z) > .31 or absf(angle_difference(saved.yaw,HOME_YAW)) > .13): return false
	reset()
	machine.transform = pose
	yaw = saved.yaw
	stage = saved.stage
	deployment = saved.deployment
	rail_requested = saved.rail_requested
	_pose_gear()
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		engine_audio.play()
		city.walker.hide()
	return true
