extends RefCounted

const Yard := preload("res://environment/work_vehicle_yard.gd")
const TITLE := "Take a container job"
const COLLECT := "Drive to the container pickup bay"
const DELIVER := "Drive to the container delivery bay"
const LOAD := "Load container"
const UNLOAD := "Unload container"
const RECEIPT := "Container delivered!"
const ALIGN_RADIUS := 3.2
const MOUNT := Vector3(0, 1.21, 1.17)
const GROUND := Vector3(0, 0, 7.08)
const ROLL_ON := Vector3(0, 1.13, 4.83)

enum Stage { OFF, PICKUP, LOADING, DELIVERY, UNLOADING, DONE }

var stage := Stage.OFF
var cargo: Node3D
var elapsed := 0.0
var truck_start := Transform3D.IDENTITY

func target() -> Vector3:
	return Yard.CONTAINER_PICKUP if stage in [Stage.PICKUP, Stage.LOADING] else Yard.CONTAINER_DROPOFF

func active() -> bool:
	return stage in [Stage.PICKUP, Stage.LOADING, Stage.DELIVERY, Stage.UNLOADING]

func moving() -> bool:
	return stage in [Stage.LOADING, Stage.UNLOADING]

func ready(game) -> bool:
	return stage in [Stage.PICKUP, Stage.DELIVERY] and absf(game.speed) < .15 \
		and game.ambulance.position.distance_to(target()) <= ALIGN_RADIUS

func instruction() -> String:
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

func mount_on(truck: Node3D) -> void:
	if is_instance_valid(cargo) and cargo.get_parent() != truck:
		cargo.reparent(truck, false)
		cargo.position = MOUNT
		cargo.rotation = Vector3.ZERO

func reset() -> void:
	if is_instance_valid(cargo):
		cargo.queue_free()
	cargo = null
	stage = Stage.OFF
	elapsed = 0

func use(game) -> void:
	if not active():
		reset()
		stage = Stage.PICKUP
		cargo = game.work_vehicle_yard.build_rolloff_container(game, Color("#b54e35"))
		cargo.position = target() + GROUND
	elif ready(game):
		truck_start = game.ambulance.transform
		elapsed = 0
		stage = Stage.LOADING if stage == Stage.PICKUP else Stage.UNLOADING
		game._release_mouse_pedals()

func advance(game, delta: float) -> void:
	elapsed += delta
	var loading := stage == Stage.LOADING
	var truck: Node3D = game.ambulance
	var aligned := Transform3D(Basis.IDENTITY, target())
	truck.transform = truck_start.interpolate_with(aligned, smoothstep(0.0, .85, elapsed))
	game.speed = 0.0
	# Line up in the marked bay, then roll the container over the rear guide rollers.
	if elapsed < .85:
		return
	if cargo.get_parent() != truck:
		cargo.reparent(truck)
	var motion := smoothstep(.85, 4.45, elapsed)
	var load_progress := motion if loading else 1.0 - motion
	var rise := smoothstep(0.0, .58, load_progress)
	var slide := smoothstep(.36, 1.0, load_progress)
	var tilt := sin(load_progress * PI) * .32
	cargo.position = GROUND.lerp(ROLL_ON, rise).lerp(MOUNT, slide)
	cargo.position.y = maxf(cargo.position.y, sin(tilt) * 2.60)
	cargo.rotation = Vector3(tilt, 0, 0)
	_pose_hook(game.vehicle_model, cargo)
	Yard.pose_container_hydraulics(game.vehicle_model)
	if elapsed < 4.45:
		return
	var arm: Node3D = game.vehicle_model.get_node("Hooklift rear hinge")
	arm.rotation.x = 0.0
	arm.get_node("Hooklift arm hinge").rotation.x = 0.0
	Yard.pose_container_hydraulics(game.vehicle_model)
	if loading:
		cargo.position = MOUNT
		stage = Stage.DELIVERY
	else:
		cargo.reparent(game)
		stage = Stage.DONE
		game.phone.record_delivery(RECEIPT, "Container truck")
		game._reward_delivery(15)
		game._save_checkpoint()
	game._update_mission_marker()
	game._refresh_ui()

func _pose_hook(model: Node3D, container: Node3D) -> void:
	var frame := model.get_node("Hooklift rear hinge") as Node3D
	var arm := frame.get_node("Hooklift arm hinge") as Node3D
	var grip := frame.to_local(container.to_global(Vector3(0, .83, -2.95)))
	# Solve the linkage in the longitudinal plane. The second link includes the upright.
	var reach := Vector2(-grip.z, grip.y)
	var first := arm.position.length()
	var second := Vector2(2.44, .85).length()
	var distance := clampf(reach.length(), absf(first - second) + .001, first + second - .001)
	var elbow_angle := acos(clampf((first * first + distance * distance - second * second) /
		(2.0 * first * distance), -1.0, 1.0))
	var shoulder := atan2(reach.y, reach.x) - elbow_angle
	frame.rotation.x += shoulder - atan2(arm.position.y, -arm.position.z)
	var local_grip := arm.to_local(container.to_global(Vector3(0, .83, -2.95)))
	arm.rotation.x += atan2(local_grip.y, -local_grip.z) - atan2(.85, 2.44)
