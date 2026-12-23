extends Node3D
## A saved ice-laying mission, confined to its rink and service apron.
const Coverage := preload("res://environment/rink_ice_coverage.gd")
const Navigation := preload("res://environment/rink_navigation.gd")
const Visuals := preload("res://environment/rink_visuals.gd")
const Operator := preload("res://environment/rink_operator.gd")
const SITE := Vector3(-602, -.0096, -69)
const HOME := Vector3(36, 0, 4)
const HOME_HEADING := PI * .5
const MAP_STOP := Vector3(-556, -.0096, -46.5)
const TITLE := "Lay ice across the whole rink."
const RECEIPT := "The whole hockey rink is ready!"
const VEHICLE_NAME := "Ice resurfacer"
var city: Node3D
var machine: Node3D
var operator: Node3D
var driving := false
var cab_view := false
var drive_speed := 0.0
var curvature := 0.0
var completed := false
var coverage := Coverage.new()
var visuals := Visuals.new()
var seat := Operator.new()
var lift: Node3D
var cross_shaft_z: float
var water: Node3D
var wet_left: Node3D
var wet_right: Node3D
var brush: Node3D
var steering_pivots: Array[Node3D] = []
var wheels: Array[Node3D] = []
var machine_bound := -1

func build(town: Node3D) -> void:
	city = town
	name = "HockeyRink"
	position = SITE
	city.add_child(self)
	visuals.build(self)
	machine = preload("res://vehicles/ice_resurfacer.glb").instantiate()
	machine.name = "RinkResurfacer"
	add_child(machine)
	machine.position = HOME
	machine.rotation.y = HOME_HEADING
	lift = machine.find_child("Conditioner lift", true, false)
	water = machine.find_child("Water centre", true, false)
	wet_left = machine.find_child("Edge left", true, false)
	wet_right = machine.find_child("Edge right", true, false)
	brush = machine.find_child("Board brush", true, false)
	cross_shaft_z = lift.position.z
	_set_lift(-.16)
	for axle: String in ["Front", "Rear"]:
		for side: String in ["left", "right"]:
			steering_pivots.append(machine.find_child(axle + " " + side + " steering", true, false))
			wheels.append(machine.find_child(axle + " " + side + " wheel", true, false))
	machine_bound = visuals.add_bound(machine.transform * Navigation.HULL)
	seat.build(self)
	operator = seat.actor

func driver_eye() -> Vector3:
	return seat.eye()

func seat_operator() -> void:
	seat.seat()

func can_board() -> bool:
	return not driving and is_instance_valid(machine) and machine.is_visible_in_tree() \
		and city.walker.is_visible_in_tree() and not city.scooter.visible \
		and city.walker.global_position.distance_to(machine.find_child("Boarding point", true, false).global_position) < 1.6

func board() -> bool:
	if not can_board():
		return false
	driving = true
	drive_speed = 0.0
	curvature = 0.0
	seat.seat()
	city.walker.hide()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	city.release_pedal_keys = city._keyboard_pedal_pressed()
	city.phone.receive(RECEIPT if completed else TITLE)
	return true

func leave(recovery := false) -> bool:
	if not driving or (absf(drive_speed) > .2 and not recovery):
		return false
	var marker := machine.find_child("Boarding point", true, false) as Node3D
	var left := machine.to_local(marker.global_position)
	var landing := Vector3.INF
	for offset: Vector3 in [left, left + Vector3.LEFT * .5, Vector3(1.65, 0, 1.4), Vector3(-1.7, 0, -.8)]:
		var point := machine.to_global(offset)
		point.y = city._foot_height(point.x, point.z)
		if city._on_foot_clear(point):
			landing = point
			break
	if not landing.is_finite() and recovery:
		var point := to_global(Vector3(38, 0, 10))
		point.y = city._foot_height(point.x, point.z)
		if city._on_foot_clear(point):
			landing = point
	if not landing.is_finite():
		return false
	driving = false
	cab_view = false
	drive_speed = 0.0
	curvature = 0.0
	operator.hide()
	city.walker.global_position = landing
	city.walker.show()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	visuals.upload(true)
	return true

func surface_at(x: float, z: float) -> float:
	return SITE.y if Coverage.contains_point(Vector2(x - SITE.x, z - SITE.z)) else -INF

func pose_allowed(pose: Transform3D, steering := 0.0, gate_open := false) -> bool:
	if not Navigation.pose_allowed(pose, steering, gate_open):
		return false
	var inverse := global_transform.affine_inverse()
	for index in visuals.obstacle_bounds:
		# Restore validates fully open leaves through Navigation; normal movement
		# must also check their actual intermediate animation poses.
		if (index == visuals.gate_bounds[0] or index == visuals.gate_bounds[1]) and gate_open != visuals.service_open():
			continue
		var bounds: AABB = inverse * city.building_bounds[index]
		if Navigation.overlaps(pose, Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z)):
			return false
	return true

func advance(keys: Vector2, delta: float) -> void:
	if not driving or not is_finite(delta) or delta <= 0.0:
		return
	if not city._forklift_controls_available():
		keys = Vector2.ZERO
		drive_speed = 0.0
	var input := keys.clamp(Vector2(-1, -1), Vector2.ONE)
	curvature = move_toward(curvature, input.x * Navigation.MAX_CURVATURE, delta * .9)
	var target := -input.y * (2.8 if input.y < 0 else 1.4)
	drive_speed = move_toward(drive_speed, target, delta * 4.0)
	var distance := drive_speed * delta
	var pieces := ceili(absf(distance) / .08)
	var travelled := 0.0
	for piece in pieces:
		var next := Navigation.moved_pose(machine.transform, distance / pieces, curvature)
		if not pose_allowed(next, curvature, visuals.service_open()):
			drive_speed = 0.0
			break
		var previous_left := to_local(wet_left.global_position)
		var previous_right := to_local(wet_right.global_position)
		machine.transform = next
		travelled += distance / pieces
		if distance > 0.0 and is_zero_approx(lift.rotation.x):
			var current_left := to_local(wet_left.global_position)
			var current_right := to_local(wet_right.global_position)
			coverage.sweep(Vector2(previous_left.x, previous_left.z), Vector2(previous_right.x, previous_right.z),
				Vector2(current_left.x, current_left.z), Vector2(current_right.x, current_right.z))
	city.replace_building_bound(machine_bound, machine.global_transform * Navigation.HULL)
	for index in steering_pivots.size():
		var pivot := steering_pivots[index]
		var angle := Navigation.wheel_angle(machine.to_local(pivot.global_position), curvature)
		if pivot.rotation.y != angle:
			pivot.rotation.y = angle
		if travelled != 0.0:
			wheels[index].rotate_x(-travelled / .32)
	seat.pose(curvature / Navigation.MAX_CURVATURE)
	if travelled > 0 and is_zero_approx(lift.rotation.x):
		brush.rotate_y(travelled * 8.0)
	_check_completion()

func _check_completion() -> void:
	if completed or coverage.covered_count != coverage.eligible_count:
		return
	completed = true
	city._reward_delivery(25)
	city.phone.record_delivery(RECEIPT, VEHICLE_NAME)
	city.phone.receive(RECEIPT)
	visuals.upload(true)
	city._save_checkpoint()
	city._refresh_ui()

func hint() -> String:
	return tr(RECEIPT) if completed else tr(TITLE) + "  %d%%" % floori(coverage.fraction() * 100.0)

func _process(delta: float) -> void:
	if city == null or city.paused or city.mode != "playing":
		return
	visuals.upload_elapsed += delta
	visuals.upload()
	# Static distant equipment does not need gate or operator updates.
	if not driving and city._player_actor().global_position.distance_squared_to(global_position) > 65.0 * 65.0:
		return
	var public_near: bool = city.walker.global_position.distance_to(to_global(Vector3(30, 0, -1.75))) < 3.0
	var threshold_occupied := Navigation.overlaps(machine.transform, Rect2(29, 1.3, 3.8, 5.4))
	var service_near: bool = city.walker.visible and city.walker.global_position.distance_to(to_global(Vector3(30, 0, 4))) < 3.0
	visuals.pose_gates(driving or threshold_occupied or service_near, public_near, delta)
	var point := to_local(water.global_position)
	var engaged: bool = driving and drive_speed > .02 and Coverage.contains_point(Vector2(point.x, point.z)) \
		and city._forklift_controls_available()
	var target := 0.0 if engaged else -.16
	if not is_equal_approx(lift.rotation.x, target):
		_set_lift(move_toward(lift.rotation.x, target, delta * .5))

func _set_lift(angle: float) -> void:
	# The sliding drawbar retracts as the tool lifts. Keep the low trailing
	# corners over their deployed footprint, including during reverse turns.
	lift.rotation.x = angle
	lift.position.z = cross_shaft_z + water.position.y * -sin(angle) + water.position.z * (1.0 - cos(angle))

func checkpoint() -> Dictionary:
	return {"version": 1, "coverage": coverage.checkpoint(), "completed": completed,
		"position": machine.position, "heading": machine.rotation.y, "driving": driving, "cab_view": cab_view}

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null or saved is Dictionary and saved.is_empty():
		saved = {"version": 1, "coverage": Coverage.new().checkpoint(), "position": HOME, "heading": HOME_HEADING}
	if not saved is Dictionary or not saved.get("version") is int or saved.version != 1:
		return false
	var point: Variant = saved.get("position")
	var heading: Variant = saved.get("heading")
	if not point is Vector3 or not point.is_finite() or absf(point.y) > .001 \
			or not heading is float or not is_finite(heading):
		return false
	for flag: String in ["completed", "driving", "cab_view"]:
		if not saved.get(flag, false) is bool:
			return false
	var restored := Coverage.new()
	if not restored.restore(saved.get("coverage")) \
			or saved.get("completed", false) != (restored.covered_count == restored.eligible_count):
		return false
	var pose := Transform3D(Basis(Vector3.UP, heading), point)
	if not pose_allowed(pose, 0.0, true) or driving and not leave(true):
		return false
	coverage = restored
	completed = saved.get("completed", false)
	machine.transform = pose
	drive_speed = 0.0
	curvature = 0.0
	city.replace_building_bound(machine_bound, machine.global_transform * Navigation.HULL)
	if Navigation.overlaps(machine.transform, Rect2(29, 1.3, 3.8, 5.4)):
		visuals.pose_gates(true, false, 1.0)
	if resume_driver and saved.get("driving", false) and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.get("cab_view", false)
		seat.seat()
		city.walker.hide()
		visuals.pose_gates(true, false, 1.0)
	visuals.uploaded_revision = -1
	visuals.upload(true)
	return true
