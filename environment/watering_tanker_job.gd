extends Node3D
## Water the municipal nursery lawn with rear fans or the rotating water gun.

const Model := preload("res://environment/watering_tanker_model.gd")
const SITE := Vector3(-510,.12,90)
const HOME := Vector3(0,0,4.2)
const HULL := AABB(Vector3(-1.35,0,-3.65),Vector3(2.7,3.5,7.45))
const WIDTH := 48
const HEIGHT := 24
const CELL := .5
const HALF := Vector2(12,6)
const TITLE := "Water all three nursery lawns."
const RECEIPT := "The nursery lawns are watered!"

var city: Node3D
var machine: Node3D
var boarding: Node3D
var operator: Node3D
var wheel: Node3D
var wheel_rest := Basis.IDENTITY
var turret: Node3D
var nozzle: Node3D
var left: Node3D
var right: Node3D
var tip: Node3D
var knuckles: Array[Node3D] = []
var wheels: Array[Node3D] = []
var moisture := PackedByteArray()
var counts := PackedInt32Array([0,0,0])
var mask: ImageTexture
var spray_mesh: MultiMeshInstance3D
var pump_audio: AudioStreamPlayer3D
var driving := false
var cab_view := false
var spraying := false
var gun_mode := false
var completed := false
var drive_speed := 0.0
var steering := 0.0
var posed_steering := INF
var q_down := false
var e_down := false
var spray_time := 0.0
const DEFAULT_REACH := 8.0
var gun_reach := DEFAULT_REACH
var stamp_timer := 0.0
var machine_bound := -1
var nearby_bounds: Array[int] = []

func build(town: Node3D, at: Vector3 = SITE) -> void:
	city = town
	name = "WateringTankerJob"
	position = at
	city.add_child(self)
	var ground: MeshInstance3D = city._make_driving_surface("Nursery service yard",Vector3(28,.25,18),Vector3(0,-.125,0),Color("#8c8269"),true,self)
	ground.material_override = city._noise_material(Color("#74694f"),Color("#a59a7a"),4,.24)
	city.ground_finishes.append(ground.material_override)
	moisture.resize(WIDTH*HEIGHT)
	var lawn := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = HALF*2
	lawn.mesh = plane
	lawn.position.y = .012
	lawn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lawn)
	var shader := Shader.new()
	shader.code = "shader_type spatial; uniform sampler2D wet : filter_linear; uniform sampler2D grain : repeat_enable, filter_linear_mipmap; void fragment(){float w=texture(wet,UV).r; float g=texture(grain,UV*36.0).r; float m=texture(grain,UV*4.0).r; vec3 dry=vec3(.31,.29,.12); vec3 damp=vec3(.12,.25,.065); ALBEDO=mix(dry,damp,w)*mix(.72,1.20,g)*mix(.85,1.10,m); ROUGHNESS=mix(.96,.81,w);}"
	var finish := ShaderMaterial.new()
	finish.shader = shader
	lawn.material_override = finish
	mask = ImageTexture.create_from_image(Image.create_from_data(WIDTH,HEIGHT,false,Image.FORMAT_R8,moisture))
	finish.set_shader_parameter("wet",mask)
	finish.set_shader_parameter("grain",preload("res://art/surfaces/leaf.png"))
	machine = Node3D.new()
	add_child(machine)
	machine.position = HOME
	var parts: Dictionary = Model.new().build(machine,city.work_vehicle_yard)
	boarding = parts.boarding
	wheel = parts.wheel
	wheel_rest = wheel.basis
	knuckles.assign(parts.knuckles)
	wheels.assign(parts.wheels)
	turret = parts.turret
	nozzle = parts.nozzle
	left = parts.spray_left
	right = parts.spray_right
	tip = parts.gun_tip
	nozzle.rotation.x = -.3
	var seat: Node3D = parts.seat
	operator = city._add_workplace_driver(machine, "Watering tanker truck", seat)
	operator.hide()
	machine_bound = city.building_bounds.size()
	city.building_bounds.append(machine.global_transform * HULL)
	var envelope := AABB(global_position+Vector3(-15,-2,-10),Vector3(30,8,20))
	for index in machine_bound:
		if envelope.intersects(city.building_bounds[index]): nearby_bounds.append(index)
	var drop := SphereMesh.new()
	drop.radius = .037
	drop.height = .074
	drop.radial_segments = 5
	drop.rings = 2
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(.52,.83,.94,.65)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.roughness = .18
	drop.material = water
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = drop
	batch.instance_count = 60
	spray_mesh = MultiMeshInstance3D.new()
	spray_mesh.multimesh = batch
	spray_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(spray_mesh)
	spray_mesh.hide()
	pump_audio = AudioStreamPlayer3D.new()
	var stream := preload("res://audio/stripe_spray.wav").duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	pump_audio.stream = stream
	pump_audio.volume_db = -22
	machine.add_child(pump_audio)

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
	for offset in [Vector3(-2.3,0,-2.4),Vector3(2.3,0,-2.4),Vector3(-3,0,0)]:
		var point := machine.to_global(offset)
		point.y = city._foot_height(point.x,point.z)
		if city._on_foot_clear(point): landing = point; break
	if not landing.is_finite() and recovery:
		var point := to_global(Vector3(0,0,-8))
		point.y = city._foot_height(point.x,point.z)
		if city._on_foot_clear(point): landing = point
	if not landing.is_finite(): return false
	driving = false
	cab_view = false
	drive_speed = 0
	set_spray(false)
	operator.hide()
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
	if footprint.position.x < -13.6 or footprint.end.x > 13.6 or footprint.position.z < -8.6 or footprint.end.z > 8.6: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	return true

func _pose_steering() -> void:
	if steering == posed_steering: return
	posed_steering = steering
	for pivot in knuckles: pivot.rotation.y = -steering
	wheel.basis = wheel_rest * Basis(Vector3.BACK,-steering*2.4)
	for arm: Node3D in operator.get_meta("arms"):
		var side := signf(arm.position.x)
		var radial := Vector3.RIGHT * side
		var shoulder := arm.global_basis.orthonormalized()
		var wb := wheel.global_basis.orthonormalized()
		var across := shoulder.inverse() * (wb * radial)
		var toward := shoulder.inverse() * (wb * Vector3.UP)
		var hand := arm.get_node("Hand") as Node3D
		hand.basis = Basis(across,toward,across.cross(toward)*side)
		city._fit_workplace_arm(arm, wheel.to_global(radial*.16))

func set_spray(value: bool) -> void:
	spraying = value
	if not is_instance_valid(spray_mesh): return
	spray_mesh.visible = value
	if value:
		_draw_spray()
		if not pump_audio.playing: pump_audio.play()
	else: pump_audio.stop()

func toggle_spray() -> void: set_spray(not spraying)
func toggle_mode() -> void:
	gun_mode = not gun_mode
	gun_reach = DEFAULT_REACH
	if spraying: _draw_spray()

func _water_at(point: Vector3, radius: float) -> void:
	var p := Vector2(point.x,point.z)
	var first := Vector2i(((p-Vector2.ONE*radius+HALF)/CELL).floor())
	var last := Vector2i(((p+Vector2.ONE*radius+HALF)/CELL).floor())
	for z in range(maxi(0,first.y),mini(HEIGHT-1,last.y)+1):
		for x in range(maxi(0,first.x),mini(WIDTH-1,last.x)+1):
			var center := Vector2((x+.5)*CELL,(z+.5)*CELL)-HALF
			var index := z*WIDTH+x
			if moisture[index] != 0 or center.distance_squared_to(p) > radius*radius: continue
			moisture[index] = 255
			counts[mini(2,x*3/WIDTH)] += 1

func _upload() -> void:
	mask.update(Image.create_from_data(WIDTH,HEIGHT,false,Image.FORMAT_R8,moisture))

func _spray_target() -> Vector3:
	if not gun_mode: return Vector3.ZERO
	# Aim at the nearest dry cell within the gun's reach.
	var origin := to_local(turret.global_position)
	var best := Vector3.INF
	var distance := 11.0
	# Keep row-major tie order. Skip wet spans and cells outside the best reach.
	var next_dry := moisture.find(0)
	for z in HEIGHT:
		if next_dry < 0: break
		var row := z * WIDTH
		if next_dry >= row + WIDTH: continue
		var depth := (z+.5)*CELL-HALF.y
		var dz := depth - origin.z
		if absf(dz) > distance: continue
		var first := maxi(0, floori((origin.x-distance+HALF.x)/CELL))
		var limit := row + mini(WIDTH, ceili((origin.x+distance+HALF.x)/CELL))
		if next_dry < row + first:
			next_dry = moisture.find(0, row + first)
		while next_dry >= 0 and next_dry < limit:
			var x := (next_dry-row+.5)*CELL-HALF.x
			if x-origin.x > distance: break
			var d := Vector2(x-origin.x,dz).length()
			if d > 1.2 and d < distance:
				distance = d
				best = Vector3(x,0,depth)
			next_dry = moisture.find(0, next_dry+1)
	return best

func _draw_spray() -> void:
	var outlets := [tip] if gun_mode else [left,right]
	var count := 60 / outlets.size()
	for n in outlets.size():
		var origin := to_local(outlets[n].global_position)
		var right_axis: Vector3 = global_basis.inverse() * outlets[n].global_basis.x
		var forward: Vector3 = global_basis.inverse() * outlets[n].global_basis.z
		var end := origin + forward*1.14 + right_axis*(-.8 if n == 0 else .8) - Vector3.UP*.58
		var control := Vector3.ZERO
		if gun_mode:
			# Keep the stream on the current barrel heading while turning or resuming.
			end = to_local(turret.global_position) + Vector3(forward.x,0,forward.z).normalized()*gun_reach
			end.y = .025
			control = origin + forward * origin.distance_to(end) * .52
		for i in count:
			var t := fposmod(spray_time*1.7+fposmod(i*.618034,1.0),1.0)
			var spread := sin(i*17.3)*t
			var pos := origin.lerp(end,t)
			if gun_mode:
				# The initial tangent follows the barrel before gravity bends the stream.
				pos = origin*(1-t)*(1-t) + control*2*(1-t)*t + end*t*t
			else:
				pos.y += sin(t*PI)*.10
			pos += right_axis*spread*(1.4 if gun_mode else 1.3)
			spray_mesh.multimesh.set_instance_transform(n*count+i,Transform3D(Basis.IDENTITY,pos))

func advance(keys: Vector2, delta: float) -> void:
	if not driving or not is_finite(delta) or delta <= 0: return
	var available: bool = city._forklift_controls_available()
	var q := available and Input.is_key_pressed(KEY_Q)
	var e := available and Input.is_key_pressed(KEY_E)
	if q and not q_down: toggle_mode()
	if e and not e_down: toggle_spray()
	q_down = q
	e_down = e
	var input := keys.clamp(Vector2(-1,-1),Vector2.ONE) if available else Vector2.ZERO
	steering = move_toward(steering,input.x*.48,delta*.9)
	drive_speed = move_toward(drive_speed,-input.y*(2.5 if input.y < 0 else 1.4),delta*3)
	var distance := drive_speed*delta
	for part in maxi(1,ceili(absf(distance)/.12)):
		var step := distance / maxi(1,ceili(absf(distance)/.12))
		var pose := machine.transform
		pose.basis = Basis(Vector3.UP,machine.rotation.y-step*tan(steering)/4.3)
		pose.origin += -pose.basis.z*step
		if not pose_allowed(pose): drive_speed = 0; break
		machine.transform = pose
		for rolling in wheels: rolling.rotate_object_local(Vector3.RIGHT,-step/float(rolling.get_meta("radius")))
	if distance != 0: city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	_pose_steering()
	if not spraying: return
	spray_time += delta
	stamp_timer += delta
	if stamp_timer >= .1:
		stamp_timer = 0
		var previous_count := counts[0]+counts[1]+counts[2]
		if gun_mode:
			var target := _spray_target()
			if target.is_finite():
				var local := machine.to_local(to_global(target)) - turret.position
				var heading := atan2(local.x,local.z)
				turret.rotation.y = rotate_toward(turret.rotation.y,heading,.35)
				if absf(angle_difference(turret.rotation.y,heading)) < .08:
					turret.rotation.y = heading
					var reach := Vector2(local.x,local.z).length()
					gun_reach = reach
					nozzle.rotation.x = -clampf(atan2(4.0,reach),.20,.95)
					_water_at(target,2.4)
		else:
			for side in [-1,1]:
				var p := to_local(machine.to_global(Vector3(side*1.7,0,4.9)))
				_water_at(p,2.4)
		if counts[0]+counts[1]+counts[2] != previous_count: _upload()
		if counts[0] >= int(WIDTH*HEIGHT/3*.90) and counts[1] >= int(WIDTH*HEIGHT/3*.90) and counts[2] >= int(WIDTH*HEIGHT/3*.90) and not completed:
			completed = true
			city._reward_delivery(30)
			city.phone.record_delivery(RECEIPT,"Watering tanker truck")
			city.phone.receive(RECEIPT)
			city._refresh_ui()
			city._save_checkpoint()
	_draw_spray()

func hint() -> String:
	if completed: return tr(RECEIPT)
	var controls := tr("Left stick Steer · RT Gas · LT Brake · LB Mode · A Spray · X Exit") if city._shows_controller_hints() else tr("Q Spray mode · E Spray · F Exit")
	return tr(TITLE)+"\n"+controls

func checkpoint() -> Dictionary:
	return {"version":1,"position":machine.position,"heading":machine.rotation.y,"moisture":moisture.duplicate(),
		"driving":driving,"cab_view":cab_view,"gun":gun_mode,"spraying":spraying}

func reset() -> void:
	if not is_instance_valid(machine): return
	if driving and not leave(true): return
	machine.transform = Transform3D(Basis.IDENTITY,HOME)
	moisture.fill(0)
	counts.fill(0)
	completed = false
	gun_mode = false
	turret.rotation.y = 0
	nozzle.rotation.x = -.3
	stamp_timer = 0
	gun_reach = DEFAULT_REACH
	drive_speed = 0
	steering = 0
	posed_steering = INF
	q_down = false
	e_down = false
	_pose_steering()
	_upload()
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null: reset(); return false
	if not saved is Dictionary or saved.get("version") != 1: return false
	if not saved.get("position") is Vector3 or not saved.position.is_finite(): return false
	if not saved.get("heading") is float or not is_finite(saved.heading): return false
	if not saved.get("moisture") is PackedByteArray or saved.moisture.size() != WIDTH*HEIGHT: return false
	for value in saved.moisture:
		if value != 0 and value != 255: return false
	for key in ["driving","cab_view","gun","spraying"]:
		if not saved.get(key) is bool: return false
	var pose := Transform3D(Basis(Vector3.UP,saved.heading),saved.position)
	if not pose_allowed(pose): return false
	reset()
	machine.transform = pose
	moisture = saved.moisture.duplicate()
	for index in moisture.size():
		if moisture[index] != 0: counts[mini(2,(index%WIDTH)*3/WIDTH)] += 1
	completed = counts[0] >= int(WIDTH*HEIGHT/3*.90) and counts[1] >= int(WIDTH*HEIGHT/3*.90) and counts[2] >= int(WIDTH*HEIGHT/3*.90)
	gun_mode = saved.gun
	_upload()
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		city.walker.hide()
		set_spray(saved.spraying)
	return true
