extends Node3D

const TITLE := "Crane truck jobs"
const RAISE := "Raise the work basket"
const DRIVE := [
	"Drive to the street lamp to change its bulb.",
	"Drive to the tree to get the kite.",
	"Drive to the café to get the ball off the roof.",
]
const WORK := ["Change the bulb", "Pick up the kite", "Pick up the ball"]
const DONE := "All three crane truck jobs are done!"
const STOPS := [Vector3(-43, 0, 35.8), Vector3(-46, 0, 37.5), Vector3(-39, 0, 37.5)]
const ITEMS := [Vector3(-43, 4.25, 39.52), Vector3(-46, 3.65, 41.7), Vector3(-39, 3.92, 42.55)]
const RADIUS := 1.35
const JACK_REACH := 1.94
const STANDOFF := [1.32, 1.10, 1.10]

enum Stage { OFF, DRIVE, RAISING, WORK, LOWERING }
const CONTACTS := [
	preload("res://audio/basket_latch.wav"),
	preload("res://audio/basket_kite.wav"),
	preload("res://audio/basket_ball.wav"),
]
var contact := AudioStreamPlayer3D.new()
var stage := Stage.OFF
var job := 0
var elapsed := 0.0
var turret: Node3D
var boom: Node3D
var extension: Node3D
var basket: Node3D
var helper: Node3D
var prop: Node3D
var lamp: Light3D
var target := Vector3.ZERO
var supports: Array[Node] = []
var support_clearances: Array[AABB] = []

func _ready() -> void:
	contact.bus = &"Traffic and radio"
	contact.unit_size = 5.0
	contact.max_distance = 18.0
	contact.volume_db = -9.0
	add_child(contact)

func ready_to_raise(city: Node3D) -> bool:
	var point: Vector3 = city.ambulance.position
	return point.distance_to(STOPS[job]) <= RADIUS and absf(city.speed) < .12

func item_position(index: int) -> Vector3:
	if index == 0 and is_instance_valid(lamp):
		var diffuser: MeshInstance3D = lamp.get_meta("street_diffuser")
		return diffuser.global_position
	return ITEMS[index]

func instruction(city: Node3D) -> String:
	match stage:
		Stage.DRIVE: return RAISE if ready_to_raise(city) else DRIVE[job]
		Stage.WORK: return WORK[job]
	return TITLE

func deployed() -> bool:
	return stage in [Stage.RAISING, Stage.WORK, Stage.LOWERING]

func start(city: Node3D) -> void:
	job = 0
	_prepare(city)
	city._update_mission_marker()
	city._save_checkpoint()

func checkpoint_job() -> int:
	if stage == Stage.OFF:
		return -1
	# Work has already been done when the basket starts to lower.
	var saved_job := job + 1 if stage == Stage.LOWERING else job
	return saved_job if saved_job < STOPS.size() else -1

func restore_checkpoint(city: Node3D, saved_job: int) -> void:
	reset(city)
	if saved_job < 0 or saved_job >= STOPS.size():
		return
	job = saved_job
	_prepare(city, false)

func _prepare(city: Node3D, notify := true) -> void:
	stage = Stage.DRIVE
	if job == 0:
		lamp = city.street_signals.lamp_at_upright_position(ITEMS[0])
		if is_instance_valid(lamp):
			lamp.set_meta("service_outage", true)
			city._refresh_street_lamp_fault(lamp)
	else:
		prop = Node3D.new()
		add_child(prop)
		prop.global_position = ITEMS[job]
		if job == 1:
			var sail: MeshInstance3D = city._make_box("Kite sail", Vector3(.38, .52, .035),
				Vector3.ZERO, Color("#f3643c"), false, prop)
			sail.rotation.z = PI / 4.0
			for i in 4:
				var tail: MeshInstance3D = city._make_box("Kite tail", Vector3(.12, .105, .02),
					Vector3(sin(i * 1.3) * .075, -.29 - i * .095, 0), Color("#ffc44d"), false, prop)
				tail.rotation.z = .45 * cos(i * 1.3)
		else:
			var ball := MeshInstance3D.new()
			var shape := SphereMesh.new()
			shape.radius = .17
			shape.height = .34
			var finish := StandardMaterial3D.new()
			finish.albedo_color = Color("#fc6834")
			ball.mesh = shape
			ball.material_override = finish
			prop.add_child(ball)
	if notify:
		city.phone.receive(DRIVE[job])

func begin(city: Node3D) -> bool:
	var model: Node3D = city.vehicle_model
	turret = model.find_child("Lift turret", true, false)
	if turret == null:
		return false
	boom = turret.get_node("Lift boom")
	extension = boom.get_node("Lift extension")
	basket = extension.get_node("Work basket")
	# The sites share a direction parallel to the street. Centre the truck
	# before deploying so the boom follows the verified approach at each site.
	var stop: Vector3 = STOPS[job]
	stop.y = city._surface_height(stop.x, stop.z)
	var work_pose := Transform3D(Basis(Vector3.UP, -PI * .5), stop)
	supports = model.find_children("Outrigger *", "Node3D", true, false).filter(
		func(part: Node): return part.has_node("Jack pad"))
	var clearance: Array[AABB] = []
	for support: Node3D in supports:
		var pad := support.get_node("Jack pad") as MeshInstance3D
		var half := pad.get_aabb().size * .5
		var local := city.ambulance.to_local(support.global_position) as Vector3
		var edge := signf(local.x) * JACK_REACH
		var start := minf(local.x, edge) - half.x
		var end := maxf(local.x, edge) + half.x
		clearance.append(work_pose * AABB(Vector3(start, 0, local.z - half.z),
			Vector3(end - start, 1.03, half.z * 2.0)))
	# Repair the fallen mast before aiming at the current modelled diffuser.
	if job == 0 and is_instance_valid(lamp):
		city.street_signals.restore_furniture_mast(lamp.get_parent())
	var bounds: AABB = city._model_bounds(city.ambulance, model)
	var obstacles: Array[AABB] = city._road_obstacles(city._visible_parked_bounds())
	for vehicle in city.traffic_data:
		obstacles.append(city._traffic_bounds(vehicle))
	for footprint: AABB in clearance + [work_pose * bounds]:
		for obstacle in obstacles:
			if footprint.intersects(obstacle):
				city.phone.receive("No clear spot yet. Try again in a moment.")
				return false
	var original_pose: Transform3D = city.ambulance.global_transform
	var working_model := work_pose * original_pose.affine_inverse() * model.global_transform
	var pivot := model.to_local(boom.global_position)
	var aim: Vector3 = working_model.affine_inverse() * item_position(job)
	var horizontal := Vector3(aim.x - pivot.x, 0, aim.z - pivot.z)
	var endpoint: Vector3 = aim - pivot - horizontal.normalized() * STANDOFF[job] - Vector3.UP * .12
	target = Vector3(atan2(horizontal.x, horizontal.z),
		-atan2(endpoint.y, Vector2(endpoint.x, endpoint.z).length()), endpoint.length())
	if target.z > 6.8 or target.z < 1.75:
		return false
	city.ambulance.global_transform = work_pose
	support_clearances = clearance
	helper = city.walker.duplicate(0) as Node3D
	var folded_scooter := helper.get_node_or_null(NodePath(String(city.scooter.name)))
	if folded_scooter:
		folded_scooter.free()
	basket.add_child(helper)
	helper.position = Vector3(0, -.272, .55)
	helper.rotation.y = PI
	helper.hide()
	elapsed = 0.0
	stage = Stage.RAISING
	return true

func do_work(city: Node3D) -> void:
	if stage != Stage.WORK:
		return
	contact.global_position = item_position(job)
	contact.stream = CONTACTS[job]
	contact.play()
	_restore_lamp(city)
	if is_instance_valid(prop):
		prop.reparent(basket, false)
		prop.position = Vector3(.29, -.09, .66)
		prop.rotation.x = PI * .5
	elapsed = 0.0
	stage = Stage.LOWERING
	city._save_checkpoint()

func lift_cylinder_center() -> Vector3:
	const Yard = preload("res://environment/work_vehicle_yard.gd")
	return turret.to_global(Yard.LIFT_RAM_BASE).lerp(boom.to_global(Yard.LIFT_RAM_PIN), .5)

func advance(city: Node3D, delta: float) -> void:
	if stage == Stage.WORK:
		return
	elapsed = minf(elapsed + delta, 3.2)
	var fraction := elapsed / 3.2
	_pose(fraction if stage == Stage.RAISING else 1.0 - fraction)
	if fraction < 1.0:
		return
	if stage == Stage.RAISING:
		stage = Stage.WORK
	else:
		_clear_props()
		job += 1
		if job < STOPS.size():
			_prepare(city)
		else:
			stage = Stage.OFF
			city.phone.receive(DONE)
			city.message = tr(DONE)
			city.message_timer = 8.0
	city._update_mission_marker()
	city._refresh_ui()

func _pose(amount: float) -> void:
	for support: Node3D in supports:
		support.position.x = signf(support.position.x) * lerpf(1.10, JACK_REACH, smoothstep(0, .13, amount))
		var lift := lerpf(.26, 0.0, smoothstep(.10, .22, amount))
		support.get_node("Exposed jack rod").position.y = .245 + lift
		support.get_node("Swivel foot").position.y = .101 + lift
		support.get_node("Jack pad").position.y = .0375 + lift
	var raise_amount := smoothstep(.22, .45, amount)
	var retract_amount := smoothstep(.30, .45, amount)
	var slew_amount := smoothstep(.45, .73, amount)
	var settle := smoothstep(.73, 1, amount)
	turret.rotation.y = target.x * slew_amount
	# Raise and retract before swinging, then telescope towards the work.
	boom.rotation.x = lerpf(-1.0 * raise_amount, target.y, settle)
	extension.position.z = lerpf(lerpf(2.60, 1.85, retract_amount), target.z - 1.66, settle)
	basket.rotation.x = -boom.rotation.x
	helper.visible = amount > .25
	preload("res://environment/work_vehicle_yard.gd").pose_lift_hydraulics(turret, boom)

func reset(city: Node3D) -> void:
	contact.stop()
	if deployed() and is_instance_valid(basket) and is_instance_valid(helper):
		_pose(0.0)
	_clear_props()
	_restore_lamp(city)
	stage = Stage.OFF

func _clear_props() -> void:
	for node in [helper, prop]:
		if is_instance_valid(node):
			node.queue_free()
	helper = null
	prop = null
	supports.clear()
	support_clearances.clear()

func _restore_lamp(city: Node3D) -> void:
	if is_instance_valid(lamp):
		lamp.remove_meta("service_outage")
		city._refresh_street_lamp_fault(lamp)
	lamp = null
