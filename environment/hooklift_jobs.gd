extends Node3D
## A container stays at its last settled location when an interrupted job is restored.
const Motion := preload("res://vehicles/hooklift_motion.gd")
const TASKS := ["Back up to the marker and stop to load.", "Drive straight to the next marker and stop.", "Container delivered."]
const WORKING := "Moving the container. Stay stopped."
const BLOCKED := "Clear the loading area first."
const UNEVEN := "The loading area needs level ground."
const PICKUP := Vector2(-311, 82)
const DELIVERY := Vector2(-311, 70)
# Keep the entire parked truck inside the logistics lane, clear of the
# construction site's open rear walking edge at z=75.8.
const PARKING := Vector2(-311, 70)
const YARD := Rect2(-316, 67, 20, 33)
const DURATION := 5.0
const ENGAGE := .20
const RELEASE := .80
const PAYOUT := 20
const PAYLOAD := 1800.0

var city: Node3D
var container: Node3D
var bar: Node3D
var rig: Motion
var obstacle_index := -1
var ground_pose := Transform3D.IDENTITY
var ground_bounds := AABB()
var stage := 0
var elapsed := 0.0
var working := false
var waiting_for_clearance := false

func build(world: Node3D) -> void:
	city = world
	name = "Container yard"
	world.add_child(self)
	var center := YARD.get_center()
	city._make_driving_surface("Container yard asphalt", Vector3(YARD.size.x, .12, YARD.size.y),
		Vector3(center.x, -.078, center.y), Color.WHITE, false, self).material_override = city.road_finish
	city._make_driving_surface("Hooklift yard access", Vector3(8, .12, 23.6),
		Vector3(PARKING.x, -.078, 55.2), Color.WHITE, false, self).material_override = city.road_finish
	container = preload("res://vehicles/hooklift_container.glb").instantiate()
	add_child(container)
	bar = container.find_child("Hook pickup bar", true, false)
	obstacle_index = city.roadside_solids.size()
	city.roadside_solids.append(AABB())
	sync()


func destination() -> Vector3:
	var bay := PICKUP if stage == 0 else DELIVERY
	return Vector3(bay.x, city._surface_height(bay.x, bay.y), bay.y)


func sync() -> void:
	if working or not is_instance_valid(container):
		return
	if stage == 1 and city.parked_cars.size() > city.HOOKLIFT_TRUCK:
		var driving: bool = city.vehicle_index == city.HOOKLIFT_TRUCK and not city.walker.visible
		var actor: Node3D = city.vehicle_model if driving else city.parked_cars[city.HOOKLIFT_TRUCK]
		var seat := actor.find_child("Container transport seat", true, false) as Node3D
		if seat != null:
			if container.get_parent() != seat:
				city._transfer_cargo(container, seat)
			container.transform = Transform3D.IDENTITY
			city.replace_roadside_solid(obstacle_index, AABB())
			return
	var bay := destination()
	var facing := Basis(Vector3.UP, PI)
	if container.get_parent() != self:
		city._transfer_cargo(container, self)
	var target := Transform3D(facing, bay + facing * Motion.GROUND_OFFSET)
	if container.global_transform != target:
		container.global_transform = target
	# The rigid container has no moving child meshes. Recompute the world
	# bounds only when its bay or ground height changes, including on resume.
	if ground_pose != target or not ground_bounds.has_volume():
		ground_pose = target
		ground_bounds = container.global_transform * city._model_bounds(container, container)
	city.replace_roadside_solid(obstacle_index, ground_bounds)


func restore(saved_stage: int) -> void:
	stage = clampi(saved_stage, 0, 2)
	working = false
	waiting_for_clearance = false
	elapsed = 0.0
	sync()


func can_act() -> bool:
	return city.mode == "playing" and not city.paused and city.vehicle_index == city.HOOKLIFT_TRUCK \
		and stage < 2 and not working and not city.free_drive and not city.walker.visible \
		and city.tram_mode == 0 and not city.boating and absf(city.speed) < .12 \
		and city.ambulance.global_position.distance_to(destination()) < 1.5 \
		and city.ambulance.global_basis.z.z > .82


func can_request_next() -> bool:
	return stage == 2 and city.mode == "playing" and not city.paused \
		and not city.walker.visible and not city.boating and city.tram_mode == 0 \
		and city.vehicle_index == city.HOOKLIFT_TRUCK


func request_next() -> bool:
	if not can_request_next():
		return false
	var pickup := Vector3(PICKUP.x, city._surface_height(PICKUP.x, PICKUP.y), PICKUP.y)
	var placement := Transform3D(Basis(Vector3.UP, PI), pickup - Motion.GROUND_OFFSET)
	var cargo_bounds: AABB = placement * city._model_bounds(container, container)
	var truck_bounds: AABB = city.ambulance.global_transform * city._model_bounds(city.ambulance, city.vehicle_model)
	if cargo_bounds.intersects(truck_bounds) or not _clear_bay(pickup):
		city.message = BLOCKED
		city.message_timer = 3.0
		city._refresh_status()
		return false
	stage = 0
	city.mission_index = 0
	city.free_drive = false
	city.message_timer = 0.0
	city._update_mission_marker()
	city._refresh_ui()
	city._save_checkpoint()
	return true


func _clear_bay(stop: Vector3) -> bool:
	# The rectangular clearance reserve includes the alignment and the container sweep.
	var sweep := _work_envelope(stop)
	return city._loading_site_clear(sweep, obstacle_index) and city._loading_area_clear(sweep)


func _work_envelope(stop: Vector3) -> AABB:
	return AABB(stop + Vector3(-1.48, -.01, -4.7), Vector3(2.96, 4.65, 16.0))


func _level_ground(stop: Vector3) -> bool:
	# Check both wheel tracks and the ground beneath the container rollers.
	for side in [-1.0, -.58, 0.0, .58, 1.0]:
		for step in range(-6, 23):
			var height: float = city._surface_height(stop.x + side, stop.z + step * .5)
			if absf(height - stop.y) > .05:
				return false
	return true


func action() -> void:
	if not can_act():
		return
	var stop := destination()
	var level := _level_ground(stop)
	if not level or not _clear_bay(stop):
		city.message = BLOCKED if level else UNEVEN
		city.message_timer = 3.0
		return
	city.ambulance.global_transform = Transform3D(Basis.IDENTITY, stop)
	city.speed = 0.0
	rig = Motion.new(city.vehicle_model)
	city._transfer_cargo(container, self, true)
	elapsed = 0.0
	working = true
	city._update_mission_marker()
	city._refresh_ui()


func hook_engaged() -> bool:
	return elapsed >= DURATION * ENGAGE if stage == 0 else elapsed < DURATION * RELEASE


func advance(delta: float) -> void:
	if not working:
		return
	waiting_for_clearance = not city._loading_area_clear(_work_envelope(destination()))
	if waiting_for_clearance:
		return
	var was_engaged := hook_engaged()
	elapsed = minf(elapsed + delta, DURATION)
	var progress := elapsed / DURATION
	var movement := smoothstep(ENGAGE, 1.0, progress) if stage == 0 else 1.0 - smoothstep(0.0, RELEASE, progress)
	rig.pose(container, bar, movement)
	if was_engaged != hook_engaged():
		city.vehicle_audio.play_hook_contact(city, stage == 0, bar.global_position)
	# Deploy before lifting and stow after releasing the container.
	var deployed := smoothstep(0.0, ENGAGE, progress) if stage == 0 else 1.0 - smoothstep(RELEASE, 1.0, progress)
	if deployed < 1.0:
		rig.reach_arm.rotation.x *= deployed
		rig.joint.rotation.x *= deployed
		rig.slide.position.z = lerpf(rig.slide_home.z, rig.slide.position.z, deployed)
	if elapsed < DURATION:
		return
	working = false
	stage += 1
	city.mission_index = stage
	if stage == 2:
		city._reward_delivery(PAYOUT)
		city.message = TASKS[2]
		city.message_timer = 5.0
		city.phone.record_delivery(TASKS[2], city.VEHICLE_NAMES_ALL[city.HOOKLIFT_TRUCK])
		city.phone.receive(TASKS[2])
	sync()
	city._update_mission_marker()
	city._refresh_ui()
	city._save_checkpoint()
