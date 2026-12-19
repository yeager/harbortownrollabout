extends RefCounted

const Yard := preload("res://environment/work_vehicle_yard.gd")
const BLOCKED := preload("res://environment/hooklift_jobs.gd").BLOCKED
const TITLE := "Take a container job"
const COLLECT := "Drive to the container pickup bay"
const DELIVER := "Drive to the container delivery bay"
const LOAD := "Load container"
const UNLOAD := "Unload container"
const RECEIPT := preload("res://scripts/mission_phone.gd").CONTAINER_RECEIPT
const ALIGN_RADIUS := 3.2
const MOUNT := Vector3(0, 1.21, 1.17)
const GROUND := Vector3(0, 0, 9.38)
const PICKUP_BAR := Vector3(0, .83, -2.95)
const REAR_CONTACT := Vector3(0, 0, 2.60)
const ALIGN_TIME := .85
const ENGAGE_TIME := .95
const TRANSFER_TIME := 3.60
const LOCK_TIME := .35
const TOTAL_TIME := ALIGN_TIME + ENGAGE_TIME + TRANSFER_TIME

enum Stage { OFF, PICKUP, LOADING, DELIVERY, UNLOADING, DONE }

var stage := Stage.OFF
var cargo: Node3D
var locked_model: Node3D
var elapsed := 0.0
var waiting_for_clearance := false
var truck_start := Transform3D.IDENTITY
var roller_contact := INF

func target() -> Vector3:
	return Yard.CONTAINER_PICKUP if stage in [Stage.PICKUP, Stage.LOADING] else Yard.CONTAINER_DROPOFF

func active() -> bool:
	return stage in [Stage.PICKUP, Stage.LOADING, Stage.DELIVERY, Stage.UNLOADING]

func moving() -> bool:
	return stage in [Stage.LOADING, Stage.UNLOADING]

func ready(game) -> bool:
	return stage in [Stage.PICKUP, Stage.DELIVERY] and absf(game.speed) < .15 \
		and game.ambulance.position.distance_to(target()) <= ALIGN_RADIUS

func action_label() -> String:
	return LOAD if stage == Stage.PICKUP else UNLOAD

func instruction() -> String:
	if waiting_for_clearance:
		return BLOCKED
	match stage:
		Stage.PICKUP: return COLLECT
		Stage.LOADING: return LOAD
		Stage.DELIVERY: return DELIVER
		Stage.UNLOADING: return UNLOAD
		Stage.DONE: return RECEIPT
	return TITLE

func on_ground() -> bool:
	return is_instance_valid(cargo) and stage in [Stage.PICKUP, Stage.DONE]

func ground_bounds() -> AABB:
	return AABB(cargo.global_position + Vector3(-1.22, -1.0, -2.96), Vector3(2.44, 2.96, 5.79))

func sync_carrier(game) -> void:
	var parked: Node3D = game.parked_cars[game.CONTAINER_TRUCK]
	var carrier: Node3D = parked if game.walker.visible else game.ambulance
	mount_on(game, carrier)

func mount_on(game, truck: Node3D) -> void:
	if not is_instance_valid(cargo):
		return
	# UI refreshes revisit the same carrier. The player truck node can
	# outlive its model, so validate the lock owner before reusing it.
	if cargo.get_parent() == truck:
		if is_instance_valid(locked_model) and truck.is_ancestor_of(locked_model):
			return
	else:
		game._transfer_cargo(cargo, truck)
		cargo.position = MOUNT
		cargo.rotation = Vector3.ZERO
	var lock := truck.find_child("Transport lock pivot 1", true, false)
	if lock == null or lock.get_parent() == locked_model:
		return
	_release_carrier()
	locked_model = lock.get_parent() as Node3D
	Yard.pose_container_locks(locked_model, 1.0)

func _release_carrier() -> void:
	if is_instance_valid(locked_model):
		Yard.pose_container_locks(locked_model, 0.0)
	locked_model = null

func reset() -> void:
	_release_carrier()
	if is_instance_valid(cargo):
		cargo.queue_free()
	cargo = null
	stage = Stage.OFF
	waiting_for_clearance = false
	elapsed = 0
	roller_contact = INF

func checkpoint_stage() -> String:
	match stage:
		Stage.PICKUP, Stage.LOADING: return "pickup"
		Stage.DELIVERY, Stage.UNLOADING: return "delivery"
		Stage.DONE: return "done"
	return ""


func restore_checkpoint(game, saved_stage: String) -> void:
	reset()
	match saved_stage:
		"pickup": stage = Stage.PICKUP
		"delivery": stage = Stage.DELIVERY
		"done": stage = Stage.DONE
		_: return
	cargo = game.work_vehicle_yard.build_rolloff_container(game, Color("#b54e35"))
	if stage == Stage.DELIVERY:
		sync_carrier(game)
	else:
		cargo.position = target() + GROUND


func _area_clear(game) -> bool:
	# Both bays face -Z. Include the cab and the rear of the grounded box.
	var rear := GROUND.z + 2.83 + .25
	var bay := AABB(target() + Vector3(-1.5, -.1, -4.7), Vector3(3.0, 5.0, rear + 4.7))
	# Exclude this job's own grounded cargo from both clearance checks.
	if not moving() and not game._loading_site_clear(bay):
		return false
	if not game._loading_area_clear(bay, false):
		return false
	var start: Transform3D = game.ambulance.transform
	var aligned := Transform3D(Basis.IDENTITY, target())
	if start.is_equal_approx(aligned):
		return true
	# Cover the remaining automatic turn separately. Extending the entire
	# bay sideways would block traffic alongside the rear rollers.
	var body := AABB(Vector3(-1.5, -.1, -4.7), Vector3(3, 5, 9.4))
	var sweep := aligned * body
	var angle := start.basis.get_rotation_quaternion().get_angle()
	var steps := maxi(1, ceili(angle / deg_to_rad(15)))
	for i in steps:
		sweep = sweep.merge(start.interpolate_with(aligned, float(i) / steps) * body)
	# At a 5 m corner radius a 15 degree arc deviates < 4.3 cm from its chord.
	sweep = sweep.grow(.05)
	if not moving() and not game._loading_site_clear(sweep):
		return false
	return game._loading_area_clear(sweep, false)

func use(game) -> void:
	if not active():
		restore_checkpoint(game, "pickup")
		game._save_checkpoint()
	elif ready(game):
		if not _area_clear(game):
			game.message = BLOCKED
			game.message_timer = 3.0
			return
		if game.message == BLOCKED:
			game.message_timer = 0.0
		truck_start = game.ambulance.transform
		elapsed = 0
		roller_contact = INF
		stage = Stage.LOADING if stage == Stage.PICKUP else Stage.UNLOADING
		game._release_mouse_pedals()

func transfer_begins() -> float:
	return ALIGN_TIME + (ENGAGE_TIME if stage == Stage.LOADING else LOCK_TIME)

func transfer_ends() -> float:
	return transfer_begins() + TRANSFER_TIME - LOCK_TIME

func advance(game, delta: float) -> void:
	if not moving():
		return
	game.speed = 0.0
	waiting_for_clearance = not _area_clear(game)
	if waiting_for_clearance:
		return
	var previous := elapsed
	elapsed += delta
	var loading := stage == Stage.LOADING
	var truck: Node3D = game.ambulance
	var aligned := Transform3D(Basis.IDENTITY, target())
	truck.transform = truck_start.interpolate_with(aligned, smoothstep(0.0, ALIGN_TIME, elapsed))
	if elapsed < ALIGN_TIME:
		return
	if cargo.get_parent() != truck:
		cargo.reparent(truck)
	var transfer_start := transfer_begins()
	var transfer_end := transfer_ends()
	# Trigger each contact only when the mechanism crosses its event time.
	var contact_time := transfer_start if loading else transfer_end
	var lock_time := TOTAL_TIME if loading else transfer_start
	var progress := smoothstep(transfer_start, transfer_end, elapsed)
	if not loading:
		progress = 1.0 - progress
	var frame := game.vehicle_model.get_node("Hooklift rear hinge") as Node3D
	var arm := frame.get_node("Hooklift arm hinge") as Node3D
	var throat := arm.get_node("Hook throat") as Node3D
	var receiver_position := _pose_container(game.vehicle_model, frame.position, arm.position, throat.position, progress)
	var joint_angles := _hook_angles(receiver_position - frame.position, arm.position, throat.position)
	var engagement := smoothstep(ALIGN_TIME, transfer_start, elapsed) if loading else (
		1.0 - smoothstep(transfer_end, TOTAL_TIME, elapsed))
	frame.rotation.x = lerp_angle(0.0, joint_angles.x, engagement)
	arm.rotation.x = lerp_angle(0.0, joint_angles.y, engagement)
	var closure := smoothstep(transfer_end, TOTAL_TIME, elapsed) if loading else (
		1.0 - smoothstep(ALIGN_TIME, transfer_start, elapsed))
	Yard.pose_container_locks(game.vehicle_model, closure)
	Yard.pose_container_hydraulics(game.vehicle_model)
	if previous < contact_time and elapsed >= contact_time:
		game.vehicle_audio.play_hook_contact(game, loading, cargo.to_global(PICKUP_BAR))
	if previous < lock_time and elapsed >= lock_time:
		var left := game.vehicle_model.get_node("Transport lock pivot -1") as Node3D
		var right := game.vehicle_model.get_node("Transport lock pivot 1") as Node3D
		game.vehicle_audio.play_hook_contact(game, not loading, left.global_position.lerp(right.global_position, .5), true)
	if elapsed < TOTAL_TIME:
		return
	if loading:
		stage = Stage.DELIVERY
	else:
		_release_carrier()
		cargo.reparent(game)
		stage = Stage.DONE
		game.phone.record_delivery(RECEIPT, game.VEHICLE_NAMES_ALL[game.CONTAINER_TRUCK])
		game._reward_delivery(15)
	game._save_checkpoint()
	game._update_mission_marker()
	game._refresh_ui()


func _pose_container(model: Node3D, hinge: Vector3, arm_offset: Vector3, throat: Vector3, progress: float) -> Vector3:
	var ground_bar := GROUND + PICKUP_BAR - hinge
	var mounted_bar := MOUNT + PICKUP_BAR - hinge
	var ground_angle := atan2(ground_bar.y, -ground_bar.z) + TAU
	var mounted_angle := atan2(mounted_bar.y, -mounted_bar.z)
	var angle := lerpf(ground_angle, mounted_angle, progress)
	var reach := lerpf(ground_bar.length(), mounted_bar.length(), pow(progress, 1.8))
	# Keep the tipping frame above its lower stop while the container approaches the rails.
	var limit := deg_to_rad(-5.0) + atan2(arm_offset.y, -arm_offset.z)
	var projection := arm_offset.length() * cos(angle - limit)
	var lateral := arm_offset.length() * sin(angle - limit)
	reach = maxf(reach, projection + sqrt(maxf(0.0, throat.length_squared() - lateral * lateral)))
	if progress >= 1.0:
		reach = mounted_bar.length()
	var receiver := hinge + Vector3(0, sin(angle), -cos(angle)) * reach
	var contact := REAR_CONTACT - PICKUP_BAR
	var ground_tilt := asin(clampf(receiver.y / contact.length(), -1.0, 1.0)) \
		+ atan2(contact.y, contact.z)
	var tilt := _roll_on_guides(model, receiver, ground_tilt)
	cargo.rotation = Vector3(tilt, 0, 0)
	cargo.position = receiver - cargo.basis * PICKUP_BAR
	return receiver


func _roll_on_guides(model: Node3D, receiver: Vector3, ground_tilt: float) -> float:
	var offset := receiver - Yard.CONTAINER_ROLLER_CENTER
	var center_distance := Vector2(offset.y, offset.z).length()
	var offset_to_runner := PICKUP_BAR.y - Yard.CONTAINER_RUNNER_BOTTOM
	# Find the low-angle tangent through the runner's underside in the longitudinal plane.
	var tangent_tilt := atan2(offset.z, offset.y) \
		+ acos(clampf((offset_to_runner + Yard.CONTAINER_ROLLER_RADIUS) / center_distance, -1.0, 1.0))
	var along_runner := PICKUP_BAR.z + offset.y * sin(tangent_tilt) - offset.z * cos(tangent_tilt)
	if tangent_tilt < -.001 or tangent_tilt > ground_tilt or absf(along_runner) > 2.76:
		roller_contact = INF
		return ground_tilt
	if is_finite(roller_contact):
		var angle := (roller_contact - along_runner) / Yard.CONTAINER_ROLLER_RADIUS
		for side in [-1, 1]:
			var roller := model.get_node("Rear guide roller pivot %s" % side) as Node3D
			roller.rotate_x(angle)
	roller_contact = along_runner
	return maxf(tangent_tilt, 0.0)


func _hook_angles(receiver: Vector3, arm_offset: Vector3, throat: Vector3) -> Vector2:
	var first := arm_offset.length()
	var second := throat.length()
	var distance := clampf(receiver.length(), absf(first - second), first + second)
	var elbow_angle := acos(clampf((first * first + distance * distance - second * second) /
		(2.0 * first * distance), -1.0, 1.0))
	var shoulder := atan2(receiver.y, -receiver.z) - elbow_angle - atan2(arm_offset.y, -arm_offset.z)
	var relative := Basis(Vector3.RIGHT, -shoulder) * receiver - arm_offset
	var wrist := atan2(relative.y, -relative.z) - atan2(throat.y, -throat.z)
	return Vector2(shoulder, wrist)
