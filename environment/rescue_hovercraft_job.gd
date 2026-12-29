extends Node3D
## Navigate two water markers and return the rescue hovercraft to its apron.

const Model := preload("res://environment/rescue_hovercraft_model.gd")
const SITE := Vector3(-475,.80,90)
const WATER_CENTER := Vector3(6.9, -.47, 0)
const WATER_SIZE := Vector2(9.8, 15.2)
const HOME := Vector3(-6.5,.12,0)
const HOME_YAW := -PI/2
const HULL := AABB(Vector3(-1.48,0,-2.6),Vector3(2.96,2.95,5.1))
const MARKERS := [Vector3(5.5,-.35,-3.1),Vector3(5.5,-.35,3.1)]
const TITLE := "Visit both water markers and return to the apron."
const RECEIPT := "The hovercraft rescue circuit is complete!"
const VEHICLE := "Rescue hovercraft"

var city: Node3D
var machine: Node3D
var boarding: Node3D
var operator: Node3D
var steering: Node3D
var wheel_rest := Basis.IDENTITY
var fan: Node3D
var rudders: Array[Node3D] = []
var grips: Array[Node3D] = []
var markers: Array[Node3D] = []
var wake: MeshInstance3D
var engine_audio: AudioStreamPlayer3D
var driving := false
var cab_view := false
var stage := 0
var yaw := HOME_YAW
var velocity := Vector2.ZERO
var throttle := 0.0
var turn := 0.0
var posed_turn := INF
var action_down := false
var machine_bound := -1
var nearby_bounds: Array[int] = []

func build(town: Node3D) -> void:
	city = town
	name = "RescueHovercraftJob"
	position = SITE
	city.add_child(self)
	var yard: Node3D = city.work_vehicle_yard
	yard._box(self,"Training basin foundation",Vector3(24,1.15,16),Vector3(0,-1.525,0),Color("#737e80"))
	var land: MeshInstance3D = city._make_driving_surface("Hovercraft apron",Vector3(10,.25,15.2),Vector3(-7,-.125,0),Color("#858b85"),true,self)
	land.material_override = city._noise_material(Color("#747d77"),Color("#a1a8a0"),4,.65)
	city.ground_finishes.append(land.material_override)
	var ramp: MeshInstance3D = yard._box(self,"Water approach",Vector3(4.05,.16,15.2),Vector3(0,-.31,0),Color("#8b9490"))
	ramp.rotation.z = -atan2(.48,4)
	for side in [-1,1]:
		yard._box(self,"Basin curb",Vector3(24,.27,.25),Vector3(0,-.32,side*7.7),Color("#899493"))
	yard._box(self,"Basin end curb",Vector3(.25,.27,15),Vector3(11.85,-.32,0),Color("#899493"))
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = WATER_SIZE
	water.mesh = plane
	water.position = WATER_CENTER
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
void fragment() {
	vec2 p = UV * vec2(9.8,15.2);
	float wave = sin(p.x*3.1+p.y*1.7+TIME*1.2)*sin(p.y*4.2-TIME*.9);
	ALBEDO = vec3(.085,.29,.34)+wave*.015;
	ROUGHNESS = .18+wave*.035;
	METALLIC = .12;
}
"""
	var finish := ShaderMaterial.new()
	finish.shader = shader
	water.material_override = finish
	for index in MARKERS.size():
		var marker := Node3D.new()
		add_child(marker)
		marker.position = MARKERS[index]
		yard._cylinder(marker,"Floating marker base",.32,.19,Vector3.ZERO,Color("#ed642d"),Vector3.UP)
		yard._cylinder(marker,"Marker pole",.035,.85,Vector3(0,.40,0),Color("#e9e3ce"),Vector3.UP)
		yard._cylinder(marker,"Marker light",.10,.17,Vector3(0,.87,0),Color("#f9ba35"),Vector3.UP)
		markers.append(marker)
	machine = Node3D.new()
	add_child(machine)
	machine.position = HOME
	var parts: Dictionary = Model.new().build(machine,yard)
	boarding = parts.boarding
	steering = parts.steering
	wheel_rest = steering.basis
	fan = parts.fan
	rudders.assign(parts.rudders)
	grips.assign([parts.grip_left,parts.grip_right])
	var seat: Node3D = parts.seat
	operator = city._add_workplace_driver(machine, VEHICLE, seat)
	_pose_controls()
	operator.hide()
	machine.rotation.y = HOME_YAW
	machine.position.y = HOME.y
	machine_bound = city.building_bounds.size()
	city.building_bounds.append(machine.global_transform * HULL)
	var envelope := AABB(SITE+Vector3(-14,-2,-10),Vector3(28,8,20))
	for index in machine_bound:
		if envelope.intersects(city.building_bounds[index]): nearby_bounds.append(index)
	engine_audio = AudioStreamPlayer3D.new()
	var motor := preload("res://audio/ferry_marine_diesel.wav").duplicate() as AudioStreamWAV
	motor.loop_mode = AudioStreamWAV.LOOP_FORWARD
	engine_audio.stream = motor
	engine_audio.volume_db = -20
	machine.add_child(engine_audio)
	_make_wake()

func _make_wake() -> void:
	# Two fading crests share a single surface. Local Z is normalized trail length.
	wake = MeshInstance3D.new()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		var base := 0 if side < 0 else 9 * 3
		for row in 9:
			var t := row / 8.0
			var center := .83 + t * (1.13 - .38 * t)
			var spread := .10 + .14 * t
			for lane in 3:
				var density := (1.0 - t) * (.48 if row % 3 == 1 else .72)
				surface.set_color(Color(.82, .96, .97, density if lane == 1 else 0.0))
				surface.set_normal(Vector3.UP)
				surface.add_vertex(Vector3(side * center + (lane - 1) * spread, 0, t))
			if row == 0:
				continue
			for lane in 2:
				var k := base + (row - 1) * 3 + lane
				for index in [k, k+1, k+3, k+1, k+4, k+3]:
					surface.add_index(index)
	var foam := StandardMaterial3D.new()
	foam.vertex_color_use_as_albedo = true
	foam.vertex_color_is_srgb = true
	foam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	foam.roughness = .92
	wake.mesh = surface.commit()
	wake.material_override = foam
	wake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wake)
	wake.hide()

func _update_wake() -> void:
	var speed := velocity.length()
	if machine.position.x <= WATER_CENTER.x - WATER_SIZE.x * .5 or speed <= .3:
		wake.hide()
		return
	var back := Vector3(-velocity.x, 0, -velocity.y) / speed
	var across := Vector3(back.z, 0, -back.x)
	var start := machine.position + back * 1.65
	start.y = WATER_CENTER.y + .02
	# Keep both crests inside the water plane, including during sideways drift.
	var margin := Vector3(WATER_SIZE.x, 0, WATER_SIZE.y) * .5 - across.abs() * 1.82
	var offset := start - WATER_CENTER
	if absf(offset.x) >= margin.x or absf(offset.z) >= margin.z:
		wake.hide()
		return
	var trail := minf(2.85, (speed - .3) * 1.1)
	if absf(back.x) > .00001:
		trail = minf(trail, (margin.x - signf(back.x) * offset.x) / absf(back.x))
	if absf(back.z) > .00001:
		trail = minf(trail, (margin.z - signf(back.z) * offset.z) / absf(back.z))
	wake.visible = trail > .05
	if wake.visible:
		wake.transform = Transform3D(Basis(across, Vector3.UP, back * trail), start)

func can_board() -> bool:
	return not driving and is_instance_valid(machine) and city.walker.visible and not city.scooter.visible \
		and city.walker.global_position.distance_to(boarding.global_position) < 1.8

func board() -> bool:
	if not can_board(): return false
	driving = true
	velocity = Vector2.ZERO
	throttle = 0
	turn = 0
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
	if not driving or (velocity.length() > .2 and not recovery): return false
	if machine.position.x > -2.2 and not recovery: return false
	var landing := Vector3.INF
	if machine.position.x <= -2.2:
		for offset in [Vector3(-2,0,0),Vector3(2,0,0),Vector3(-2,0,1)]:
			var point := machine.to_global(offset)
			point.y = city._foot_height(point.x,point.z)
			if city._on_foot_clear(point): landing = point; break
	if not landing.is_finite() and recovery:
		var point := to_global(Vector3(-9,0,4))
		point.y = city._foot_height(point.x,point.z)
		if city._on_foot_clear(point): landing = point
	if not landing.is_finite(): return false
	driving = false
	cab_view = false
	velocity = Vector2.ZERO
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
	if footprint.position.x < -11.5 or footprint.end.x > 11.5 or footprint.position.z < -7.3 or footprint.end.z > 7.3: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	return true

func rescue() -> void:
	if not driving or stage >= 3 or velocity.length() > .8: return
	if stage < 2:
		var target := MARKERS[stage] as Vector3
		if Vector2(machine.position.x-target.x,machine.position.z-target.z).length() > 2.4: return
		markers[stage].hide()
		stage += 1
		city.phone.receive("First marker reached." if stage == 1 else "Return to the apron.")
	elif machine.position.x < -5:
		stage = 3
		city._reward_delivery(30)
		city.phone.record_delivery(RECEIPT,VEHICLE)
		city.phone.receive(RECEIPT)
		city._refresh_ui()
	else: return
	city._save_checkpoint()

func _pose_controls() -> void:
	if turn == posed_turn: return
	posed_turn = turn
	steering.basis = wheel_rest * Basis(Vector3.BACK,-turn*1.8)
	for rudder: Node3D in rudders: rudder.rotation.y = -turn*.50
	for arm: Node3D in operator.get_meta("arms"):
		var side := signf(arm.position.x)
		var grip: Node3D = grips[0] if side < 0 else grips[1]
		var hand := arm.get_node("Hand") as Node3D
		var wheel_basis := steering.global_basis.orthonormalized()
		var shoulder_basis := arm.global_basis.orthonormalized()
		hand.basis = shoulder_basis.inverse() * wheel_basis * Basis.from_scale(Vector3(side,1,1))
		city._fit_workplace_arm(arm, grip.global_position)

func _surface(x: float) -> float:
	return .12-.48*clampf((x+2)/4,0,1)

func advance(keys: Vector2, delta: float) -> void:
	if not driving or not is_finite(delta) or delta <= 0: return
	var available: bool = city._forklift_controls_available()
	if not available:
		velocity = Vector2.ZERO
		throttle = 0
		turn = 0
		_pose_controls()
		wake.hide()
		return
	var action := available and Input.is_key_pressed(KEY_E)
	if action and not action_down: rescue()
	action_down = action
	var input := keys.clamp(Vector2(-1,-1),Vector2.ONE) if available else Vector2.ZERO
	throttle = move_toward(throttle,-input.y,delta*1.4)
	turn = move_toward(turn,input.x,delta*1.6)
	var forward := -Basis(Vector3.UP,yaw).z
	var speed := 4.0 if machine.position.x < 0 else 3.2
	var desired := Vector2(forward.x,forward.z)*throttle*speed
	velocity = velocity.lerp(desired,1.0-exp(-delta*1.8))
	yaw -= turn*delta*(.32+velocity.length()*.22)
	var pose := Transform3D(Basis(Vector3.UP,yaw),machine.position)
	pose.origin.x += velocity.x*delta
	pose.origin.z += velocity.y*delta
	pose.origin.y = _surface(pose.origin.x)
	var previous := machine.transform
	var moved := pose_allowed(pose)
	if moved:
		machine.transform = pose
	else:
		velocity *= -.15
		machine.basis = pose.basis if pose_allowed(Transform3D(pose.basis,machine.position)) else machine.basis
	fan.rotate_object_local(Vector3.BACK,delta*(12+absf(throttle)*36))
	if not machine.transform.is_equal_approx(previous): city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	_pose_controls()
	_update_wake()

func hint() -> String:
	if stage == 3: return tr(RECEIPT)
	var controls := tr("A Marker · X Exit") if city._shows_controller_hints() else tr("E Marker · F Exit")
	if stage == 2: return tr("Return to the apron.")+" · "+controls
	return tr(TITLE)+" %d/2 · " % stage+controls

func checkpoint() -> Dictionary:
	return {"version":1,"position":machine.position,"yaw":yaw,"stage":stage,"driving":driving,"cab_view":cab_view}

func reset() -> void:
	if driving and not leave(true): return
	machine.position = HOME
	wake.hide()
	yaw = HOME_YAW
	machine.rotation.y = yaw
	stage = 0
	velocity = Vector2.ZERO
	throttle = 0
	turn = 0
	posed_turn = INF
	action_down = false
	for marker in markers: marker.show()
	_pose_controls()
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null: reset(); return false
	if not saved is Dictionary or saved.get("version") != 1: return false
	if not saved.get("position") is Vector3 or not saved.position.is_finite(): return false
	if not saved.get("yaw") is float or not is_finite(saved.yaw): return false
	if not saved.get("stage") is int or saved.stage < 0 or saved.stage > 3: return false
	if not saved.get("driving") is bool or not saved.get("cab_view") is bool: return false
	var pose := Transform3D(Basis(Vector3.UP,saved.yaw),saved.position)
	if not pose_allowed(pose): return false
	reset()
	machine.transform = pose
	yaw = saved.yaw
	stage = saved.stage
	for index in markers.size(): markers[index].visible = stage <= index
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		engine_audio.play()
		city.walker.hide()
	return true
