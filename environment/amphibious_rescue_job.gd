extends Node3D
## Recover a floating rescue marker from the training basin and return it to land.

const Model := preload("res://environment/amphibious_rescue_model.gd")
const SITE := Vector3(-340,.80,90)
const HOME := Vector3(-9,0,0)
const HOME_YAW := -PI/2
const HULL := AABB(Vector3(-1.45,0,-2.35),Vector3(2.9,3.0,4.6))
const TARGET := Vector3(8,-.45,0)
const TITLE := "Recover the floating marker and return to land."
const RECEIPT := "The rescue marker is safe!"
const VEHICLE := "Amphibious rescue vehicle"

var city: Node3D
var machine: Node3D
var boarding: Node3D
var operator: Node3D
var steering: Node3D
var grips: Array[Node3D] = []
var wheels: Array[Node3D] = []
var marker: Node3D
var carried_marker: Node3D
var wake: MultiMeshInstance3D
var engine_audio: AudioStreamPlayer3D
var driving := false
var cab_view := false
var carrying := false
var completed := false
var speed := 0.0
var steering_angle := 0.0
var yaw := HOME_YAW
var posed_steering := INF
var action_down := false
var machine_bound := -1
var nearby_bounds: Array[int] = []

func build(town: Node3D) -> void:
	city = town
	name = "AmphibiousRescueJob"
	position = SITE
	city.add_child(self)
	var yard: Node3D = city.work_vehicle_yard
	# A raised training basin keeps the ramp clear of the city quay and its traffic.
	yard._box(self,"Basin foundation",Vector3(30,1.15,20),Vector3(0,-1.525,0),Color("#737e80"))
	var land: MeshInstance3D = city._make_driving_surface("Rescue training apron",Vector3(12,.25,19),Vector3(-9,-.125,0),Color("#858b85"),true,self)
	land.material_override = city._noise_material(Color("#747d77"),Color("#a1a8a0"),4,.65)
	city.ground_finishes.append(land.material_override)
	var ramp: MeshInstance3D = yard._box(self,"Launch ramp",Vector3(6.08,.16,18.9),Vector3(0,-.31,0),Color("#8b9490"))
	ramp.rotation.z = -atan2(.48,6.0)
	for side in [-1,1]:
		yard._box(self,"Basin curb",Vector3(30,.27,.25),Vector3(0,-.32,side*9.55),Color("#899493"))
	yard._box(self,"Basin end curb",Vector3(.25,.27,19),Vector3(14.85,-.32,0),Color("#899493"))
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(11.8,18.9)
	water.mesh = plane
	water.position = Vector3(8.9,-.47,0)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
void fragment() {
	vec2 p = UV * vec2(11.8,18.9);
	float wave = sin(p.x*3.1 + p.y*1.7 + TIME*1.2) * sin(p.y*4.2 - TIME*.9);
	ALBEDO = vec3(.085,.29,.34) + wave*.015;
	ROUGHNESS = .18 + wave*.035;
	METALLIC = .12;
}
"""
	var finish := ShaderMaterial.new()
	finish.shader = shader
	water.material_override = finish
	marker = Node3D.new()
	add_child(marker)
	marker.position = TARGET
	_make_marker(marker,yard)
	carried_marker = marker.duplicate() as Node3D
	machine = Node3D.new()
	add_child(machine)
	machine.position = HOME
	var parts: Dictionary = Model.new().build(machine,yard)
	boarding = parts.boarding
	steering = parts.steering
	wheels.assign(parts.wheels)
	grips.assign([parts.grip_left,parts.grip_right])
	var seat: Node3D = parts.seat
	operator = city._add_workplace_driver(machine, VEHICLE, seat)
	_pose_controls()
	operator.hide()
	machine.add_child(carried_marker)
	# Lay the recovered ring on the sling between the two straps.
	var stretcher := parts.machine.get_node("Rescue stretcher") as Node3D
	var ring := carried_marker.get_node("Life ring") as MeshInstance3D
	carried_marker.position = stretcher.position + Vector3.UP * (.0325 - ring.get_aabb().position.y)
	carried_marker.hide()
	machine.rotation.y = HOME_YAW
	yaw = HOME_YAW
	machine_bound = city.building_bounds.size()
	city.building_bounds.append(machine.global_transform * HULL)
	var envelope := AABB(SITE+Vector3(-17,-2,-12),Vector3(34,8,24))
	for index in machine_bound:
		if envelope.intersects(city.building_bounds[index]): nearby_bounds.append(index)
	engine_audio = AudioStreamPlayer3D.new()
	var diesel := preload("res://audio/wheel_loader_recorded_engine.wav").duplicate() as AudioStreamWAV
	diesel.loop_mode = AudioStreamWAV.LOOP_FORWARD
	engine_audio.stream = diesel
	engine_audio.volume_db = -20
	machine.add_child(engine_audio)
	_make_wake()
	_update_pose()

func _make_marker(parent: Node3D, yard: Node3D) -> void:
	# Reuse the marina ring and grab line without the shore post and cradle.
	var stand := preload("res://environment/marina_lifebuoy.tscn").instantiate()
	var ring := stand.get_node("Life ring") as MeshInstance3D
	stand.remove_child(ring)
	stand.free()
	ring.transform = Transform3D.IDENTITY
	parent.add_child(ring)
	# Seat the training light on the tube, leaving the center open.
	yard._cylinder(parent, "Marker light", .045, .11, Vector3(.295,.125,0), Color("#f9ba35"), Vector3.UP)

func _make_wake() -> void:
	wake = MultiMeshInstance3D.new()
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	var mesh := BoxMesh.new()
	mesh.size = Vector3(.09,.012,1.1)
	var foam := StandardMaterial3D.new()
	foam.albedo_color = Color(.63,.85,.85,.55)
	foam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = foam
	batch.mesh = mesh
	batch.instance_count = 2
	wake.multimesh = batch
	wake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wake)
	wake.hide()

func _surface(x: float) -> float:
	return -.48 * clampf((x+3)/6,0,1) - .24*smoothstep(-1,5,x)

func _update_pose() -> void:
	var x := machine.position.x
	var forward := -Basis(Vector3.UP,yaw).z
	var slope := (_surface(x+forward.x*.5)-_surface(x-forward.x*.5))
	var pitch := clampf(atan(slope),-.14,.14)
	machine.position.y = _surface(x)
	machine.basis = Basis(Vector3.UP,yaw) * Basis(Vector3.RIGHT,pitch)

func can_board() -> bool:
	return not driving and is_instance_valid(machine) and city.walker.visible and not city.scooter.visible \
		and city.walker.global_position.distance_to(boarding.global_position) < 1.8

func board() -> bool:
	if not can_board(): return false
	driving = true
	speed = 0
	steering_angle = 0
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
	# Return to the dry apron before stepping ashore.
	if machine.position.x > -3.2 and not recovery: return false
	var landing := Vector3.INF
	if machine.position.x <= -3.2:
		for offset in [Vector3(-2,0,0),Vector3(2,0,0),Vector3(-2,0,1)]:
			var point := machine.to_global(offset)
			point.y = city._foot_height(point.x,point.z)
			if city._on_foot_clear(point): landing = point; break
	if not landing.is_finite() and recovery:
		var point := to_global(Vector3(-12,0,5))
		point.y = city._foot_height(point.x,point.z)
		if city._on_foot_clear(point): landing = point
	if not landing.is_finite(): return false
	driving = false
	cab_view = false
	speed = 0
	operator.hide()
	engine_audio.stop()
	wake.hide()
	city.walker.global_position = landing
	city.walker.show()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	return true

func driver_eye() -> Vector3:
	return city._workplace_driver_eye(operator)

func pose_allowed(pose: Transform3D) -> bool:
	var footprint := pose * HULL
	if footprint.position.x < -14.5 or footprint.end.x > 14.5 or footprint.position.z < -9.1 or footprint.end.z > 9.1: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	return true

func rescue() -> void:
	if not driving or completed or absf(speed) > .5: return
	if not carrying:
		var distance := Vector2(machine.position.x-TARGET.x,machine.position.z-TARGET.z).length()
		if machine.position.x < 3 or distance > 2.8: return
		carrying = true
		marker.hide()
		carried_marker.show()
		city.phone.receive("Marker on board. Return to the apron.")
	elif machine.position.x < -7:
		carrying = false
		completed = true
		carried_marker.hide()
		city._reward_delivery(30)
		city.phone.record_delivery(RECEIPT,VEHICLE)
		city.phone.receive(RECEIPT)
		city._refresh_ui()
	else: return
	city._save_checkpoint()

func _pose_controls() -> void:
	if steering_angle == posed_steering: return
	posed_steering = steering_angle
	steering.rotation.y = -steering_angle
	for arm: Node3D in operator.get_meta("arms"):
		var side := machine.to_local(arm.global_position).x
		var grip: Node3D = grips[0] if side < -.48 else grips[1]
		city._fit_workplace_arm(arm, grip.global_position)

func advance(keys: Vector2, delta: float) -> void:
	if not driving or not is_finite(delta) or delta <= 0: return
	var available: bool = city._forklift_controls_available()
	var action := available and Input.is_key_pressed(KEY_E)
	if action and not action_down: rescue()
	action_down = action
	var input := keys.clamp(Vector2(-1,-1),Vector2.ONE) if available else Vector2.ZERO
	var afloat := machine.position.x >= 3
	var limit := 1.9 if afloat else 3.8
	speed = move_toward(speed,-input.y*limit,delta*2.5)
	steering_angle = move_toward(steering_angle,input.x*.62,delta*1.2)
	var distance := speed*delta
	var steps := maxi(1,ceili(absf(distance)/.10))
	var initial_yaw := yaw
	var actual := 0.0
	for step in steps:
		var travel := distance/steps
		var next_yaw := yaw - travel*tan(steering_angle)/3.2
		var pose := machine.transform
		pose.basis = Basis(Vector3.UP,next_yaw)
		pose.origin += -pose.basis.z*travel
		if not pose_allowed(pose): speed = 0; break
		yaw = next_yaw
		machine.position = pose.origin
		_update_pose()
		actual += travel
	if actual != 0:
		for wheel: Node3D in wheels:
			# The fixed axles steer by driving the outside paddles farther.
			var path := actual + wheel.position.x * (yaw - initial_yaw)
			wheel.rotate_object_local(Vector3.RIGHT,-path/float(wheel.get_meta("radius",.48)))
		city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	_pose_controls()
	var moving_water := machine.position.x > 3 and absf(actual) > .001
	wake.visible = moving_water
	if moving_water:
		var back := machine.to_global(Vector3(0,0,2.4 if speed > 0 else -2.4))
		wake.global_position = Vector3(back.x,SITE.y-.46,back.z)
		wake.rotation.y = yaw
		for i in 2:
			var side := -1.0 if i == 0 else 1.0
			wake.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,side*.35),Vector3(side*.65,0,signf(speed)*.55)))

func hint() -> String:
	if completed: return tr(RECEIPT)
	if carrying: return tr("Marker on board. Return to the apron.")
	var controls := tr("A Rescue · X Exit") if city._shows_controller_hints() else tr("E Rescue · F Exit")
	return tr(TITLE)+" · "+controls

func checkpoint() -> Dictionary:
	return {"version":1,"position":machine.position,"yaw":yaw,"carrying":carrying,
		"completed":completed,"driving":driving,"cab_view":cab_view}

func reset() -> void:
	if driving and not leave(true): return
	machine.position = HOME
	yaw = HOME_YAW
	speed = 0
	steering_angle = 0
	posed_steering = INF
	action_down = false
	carrying = false
	completed = false
	marker.show()
	carried_marker.hide()
	wake.hide()
	_update_pose()
	_pose_controls()
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null: reset(); return false
	if not saved is Dictionary or saved.get("version") != 1: return false
	if not saved.get("position") is Vector3 or not saved.position.is_finite(): return false
	if not saved.get("yaw") is float or not is_finite(saved.yaw): return false
	for flag in ["carrying","completed","driving","cab_view"]:
		if not saved.get(flag) is bool: return false
	if saved.carrying and saved.completed: return false
	var pose := Transform3D(Basis(Vector3.UP,saved.yaw),saved.position)
	if not pose_allowed(pose): return false
	reset()
	machine.position = saved.position
	yaw = saved.yaw
	_update_pose()
	carrying = saved.carrying
	completed = saved.completed
	marker.visible = not carrying and not completed
	carried_marker.visible = carrying
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		engine_audio.play()
		city.walker.hide()
	return true
