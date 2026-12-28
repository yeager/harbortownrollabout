extends Node3D
## Move three root balls to marked planting sites using the rear-mounted spade.

const Model := preload("res://environment/tree_spade_model.gd")
const Urban := preload("res://environment/city_infill.gd")
const SITE := Vector3(-655,.12,-67)
const HOME := Vector3(0,0,-12.2)
const HULL := AABB(Vector3(-1.3,0,-3.65),Vector3(2.6,3.5,8.95))
const SOURCES := [Vector3(-8,0,-8),Vector3(0,0,-8),Vector3(8,0,-8)]
const TARGETS := [Vector3(-8,0,9),Vector3(0,0,9),Vector3(8,0,9)]
const PLANT_DEPTH := .35
const TITLE := "Move the trees to the marked planting sites."
const RECEIPT := "All trees planted!"

var city: Node3D
var machine: Node3D
var boarding: Node3D
var operator: Node3D
var wheel: Node3D
var wheel_rest := Basis.IDENTITY
var carrier: Node3D
var knuckles: Array[Node3D] = []
var wheels: Array[Node3D] = []
var blade_groups: Array[Model.BladeGroup] = []
var blades: Array[Node3D] = []
var stabilizers: Array[Node3D] = []
var trees: Array[Node3D] = []
var holes: Array[Node3D] = []
var planted: Array[bool] = [false,false,false]
var driving := false
var cab_view := false
var completed := false
var drive_speed := 0.0
var steering := 0.0
var posed_steering := INF
var carry_index := -1
var operation := 0
var operation_index := -1
var progress := 0.0
var mechanism := 0.0
var slide: Node3D
var initial_shift := 0.0
var shift := 0.0
var alignment_start := Vector3.ZERO
var alignment_travel := Vector3.ZERO
var posed_closure := -1.0
var posed_mechanism := -1.0
var e_was_down := false
var machine_bound := -1
var nearby_bounds: Array[int] = []
var engine_audio: AudioStreamPlayer3D

func build(town: Node3D, at: Vector3 = SITE) -> void:
	city = town
	name = "TreeSpadeJob"
	position = at
	city.add_child(self)
	var ground: MeshInstance3D = city._make_driving_surface("Tree transplant plot",Vector3(36,.25,44),Vector3(0,-.125,-2),Color("#817454"),true,self)
	ground.material_override = city._noise_material(Color("#685b43"),Color("#a3946b"),4,.25)
	city.ground_finishes.append(ground.material_override)
	var yard: Node3D = city.work_vehicle_yard
	var leaves := ShaderMaterial.new()
	leaves.shader = preload("res://environment/foliage.gdshader")
	leaves.set_shader_parameter("leaf_color",Color("#658440"))
	leaves.set_shader_parameter("leaf_grain",preload("res://art/surfaces/leaf.png"))
	leaves.set_shader_parameter("use_leaf_silhouette",true)
	leaves.set_shader_parameter("leaf_silhouette",preload("res://environment/oak_leaf_mask.svg"))
	var blade := SurfaceTool.new()
	blade.begin(Mesh.PRIMITIVE_TRIANGLES)
	for pair in [[Vector2(0,0),Vector3(-.16,-.29,0)],[Vector2(1,0),Vector3(.16,-.29,0)],
		[Vector2(1,1),Vector3(.16,.29,0)],[Vector2(0,0),Vector3(-.16,-.29,0)],
		[Vector2(1,1),Vector3(.16,.29,0)],[Vector2(0,1),Vector3(-.16,.29,0)]]:
		blade.set_normal(Vector3.BACK)
		blade.set_uv(pair[0])
		blade.set_uv2(pair[0])
		blade.add_vertex(pair[1])
	var leaf_mesh := blade.commit()
	for index in 3:
		var tree := Node3D.new()
		add_child(tree)
		tree.position = SOURCES[index] + Vector3.DOWN * PLANT_DEPTH
		trees.append(tree)
		var ball: MeshInstance3D = yard._cylinder(tree,"Root ball",.65,.38,Vector3(0,.19,0),Color("#67503a"),Vector3.UP)
		ball.mesh = ball.mesh.duplicate()
		(ball.mesh as CylinderMesh).bottom_radius = .39
		var lot := Urban.Lot.new()
		tree.add_child(lot)
		var bark: Material = preload("res://environment/bark.tres")
		var trunk := CylinderMesh.new()
		trunk.bottom_radius = .16
		trunk.top_radius = .065
		trunk.height = 2.75
		trunk.radial_segments = 8
		trunk.rings = 0
		lot.add(bark,trunk,Transform3D(Basis.IDENTITY,Vector3.UP*1.375),"Trunk")
		for branch in 8:
			var angle := branch*2.399963 + index*.7
			var start := Vector3(0,1.65+branch*.09,0)
			var tip := Vector3(cos(angle)*1.12,3.05+.32*sin(branch*1.7),sin(angle)*1.12)
			city.city_infill._tube(lot,start,tip,.033,bark,"Branch")
			for shoot in 4:
				var azimuth := angle+(shoot-1.5)*.64
				var end := tip+Vector3(cos(azimuth)*.48,.54+.14*shoot,sin(azimuth)*.48)
				city.city_infill._tube(lot,tip,end,.012,bark,"Twig")
				for leaf in 12:
					var fraction := .16+leaf/11.0*.84
					var side := -1.0 if leaf%2 == 0 else 1.0
					var at_leaf := tip.lerp(end,fraction)+Vector3(cos(azimuth+PI*.5)*side*.16,.06,sin(azimuth+PI*.5)*side*.16)
					var orientation := Basis(Vector3.UP,azimuth+leaf*.7)*Basis(Vector3.RIGHT,-.65+leaf*.13)
					lot.add(leaves,leaf_mesh,Transform3D(orientation,at_leaf),"Leaf")
		lot.finish()
		var hole := Node3D.new()
		add_child(hole)
		hole.position = TARGETS[index]
		yard._cylinder(hole,"Planting hole",.76,.018,Vector3(0,.012,0),Color("#493b2c"),Vector3.UP)
		for i in 12:
			var a := TAU*i/12
			yard._cylinder(hole,"Hole rim",.075,.07,Vector3(cos(a)*.82,.025,sin(a)*.82),Color("#766149"),Vector3.UP)
		Model.new()._batch_fixed(hole)
		holes.append(hole)
	machine = Node3D.new()
	add_child(machine)
	machine.position = HOME
	var parts: Dictionary = Model.new().build(machine,yard)
	boarding = parts.boarding
	wheel = parts.wheel
	wheel_rest = wheel.basis
	knuckles.assign(parts.knuckles)
	wheels.assign(parts.wheels)
	carrier = parts.carrier
	slide = parts.slide
	blades.assign(parts.blades)
	blade_groups.assign(parts.blade_groups)
	stabilizers.assign(parts.stabilizers)
	var seat: Node3D = parts.seat
	operator = city._add_workplace_driver(machine, "Tree spade truck", seat)
	operator.hide()
	machine_bound = city.building_bounds.size()
	city.building_bounds.append(machine.global_transform * HULL)
	var envelope := AABB(global_position+Vector3(-19,-2,-25),Vector3(38,9,47))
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
	if not driving or (absf(drive_speed) > .2 and not recovery) or operation != 0: return false
	var landing := Vector3.INF
	for offset in [Vector3(-2.3,0,-2.4),Vector3(2.3,0,-2.4),Vector3(-3,0,0)]:
		var point := machine.to_global(offset)
		point.y = city._foot_height(point.x,point.z)
		if city._on_foot_clear(point):
			landing = point
			break
	if not landing.is_finite() and recovery:
		var point := to_global(Vector3(0,0,20))
		point.y = city._foot_height(point.x,point.z)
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
	return city._workplace_driver_eye(operator)

func _socket() -> Vector3:
	return to_local(machine.to_global(Vector3(0,0,4.2)))

func pose_allowed(pose: Transform3D, planted_state: Variant = null, carried := -2) -> bool:
	var footprint := pose * HULL
	if footprint.position.x < -17.5 or footprint.end.x > 17.5 or footprint.position.z < -23.5 or footprint.end.z > 19.5: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	var planted_now: Array = planted if planted_state == null else planted_state
	var carry_now := carry_index if carried == -2 else carried
	for index in 3:
		if index == carry_now: continue
		var point: Vector3 = TARGETS[index] if planted_now[index] else SOURCES[index]
		if not footprint.grow(.15).has_point(point+Vector3.UP): continue
		# Permit the open rear spade to surround a root ball while approaching
		# or pulling away. The truck chassis must remain clear of the trunk.
		var local := pose.affine_inverse() * point
		if local.z > 3.1 and absf(local.x) < 1.3: continue
		return false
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

func _guide_open_carrier() -> void:
	if carry_index >= 0: return
	carrier.position.x = 0
	for index in 3:
		var point: Vector3 = TARGETS[index] if planted[index] else SOURCES[index]
		var offset := machine.transform.affine_inverse() * point - Vector3(0,0,4.2)
		if absf(offset.x) >= 1.3 or absf(offset.z) >= 2.8: continue
		var guide := (1.0-smoothstep(1.6,2.8,absf(offset.z))) * (1.0-smoothstep(.82,1.3,absf(offset.x)))
		carrier.position.x = clampf(offset.x,-.82,.82)*guide
		return

func nearest_target() -> int:
	var socket := _socket()
	var best := -1
	var distance := .82
	for index in 3:
		if planted[index] or (carry_index >= 0 and index != carry_index): continue
		var point: Vector3 = TARGETS[index] if carry_index >= 0 else SOURCES[index]
		var d := Vector2(point.x-socket.x,point.z-socket.z).length()
		if d < distance:
			distance = d
			best = index
	return best

func operate() -> void:
	if not driving or operation != 0 or absf(drive_speed) > .2: return
	var target := nearest_target()
	if target < 0: return
	# Roll along the truck axis and shift the spade across the mast.
	var point: Vector3 = TARGETS[target] if carry_index >= 0 else SOURCES[target]
	var offset := machine.basis.inverse() * (point - _socket())
	alignment_start = machine.position
	alignment_travel = machine.basis.z * offset.z
	var steps := maxi(1, ceili(absf(offset.z)/.1))
	for i in range(1,steps+1):
		var pose := machine.transform
		pose.origin += alignment_travel * (float(i)/steps)
		if not pose_allowed(pose): return
	initial_shift = carrier.position.x
	shift = offset.x
	operation = 1 if carry_index < 0 else 2
	operation_index = target
	progress = 0

func _pose_mechanism() -> void:
	var holding := carry_index >= 0
	if operation != 0:
		holding = (operation == 1 and progress >= .5) or (operation == 2 and progress < .5)
	var closure := 1.0 if holding else smoothstep(.5,1.0,mechanism)
	if mechanism == posed_mechanism and closure == posed_closure: return
	var moved := closure != posed_closure
	posed_closure = closure
	posed_mechanism = mechanism
	carrier.position.y = lerpf(1.05,.35,mechanism)
	slide.position.y = carrier.position.y
	if moved:
		for blade in blades:
			blade.position = Vector3(blade.get_meta("rest_position")) + Vector3(blade.get_meta("down_offset"))*closure
		for group in blade_groups:
			group.sync(blades)
	for jack in stabilizers:
		jack.position = Vector3(jack.get_meta("rest_position")) + Vector3(jack.get_meta("down_offset"))*mechanism

func advance(keys: Vector2, delta: float) -> void:
	if not is_finite(delta) or delta <= 0 or not driving: return
	var available: bool = city._forklift_controls_available()
	var e := available and Input.is_key_pressed(KEY_E)
	if e and not e_was_down: operate()
	e_was_down = e
	if operation != 0:
		drive_speed = 0
		progress = minf(1,progress+delta/2.0)
		var approach := smoothstep(0,.25,progress)
		var aligned := alignment_start + alignment_travel*approach
		if machine.position != aligned:
			var travel := (aligned-machine.position).dot(machine.basis.z)
			machine.position = aligned
			_roll_wheels(travel)
			city.replace_building_bound(machine_bound,machine.global_transform * HULL)
		carrier.position.x = lerpf(initial_shift,shift,approach)
		if operation == 1:
			carrier.position.x *= 1.0-smoothstep(.75,1,progress)
		mechanism = smoothstep(.25,.5,minf(progress,1.0-progress))
		_pose_mechanism()
		if operation == 2:
			var placement := to_local(carrier.global_position) + Vector3.DOWN*.35
			placement.y -= PLANT_DEPTH * smoothstep(.36,.5,progress)
			trees[carry_index].position = placement if progress < .5 else _planted_position(operation_index)
		if operation == 1 and progress >= .5:
			var tree := trees[operation_index]
			tree.position = to_local(carrier.global_position) + Vector3.DOWN * .35
			tree.position.y -= PLANT_DEPTH * (1.0 - smoothstep(.5,.64,progress))
		if progress >= 1:
			if operation == 1:
				carry_index = operation_index
			else:
				planted[carry_index] = true
				trees[carry_index].position = _planted_position(operation_index)
				carry_index = -1
				if planted.count(true) == 3 and not completed:
					completed = true
					city._reward_delivery(30)
					city.phone.record_delivery(RECEIPT,"Tree spade truck")
					city.phone.receive(RECEIPT)
					city._refresh_ui()
			operation = 0
			operation_index = -1
			city._save_checkpoint()
		return
	mechanism = move_toward(mechanism,0,delta*2)
	_pose_mechanism()
	var input := keys.clamp(Vector2(-1,-1),Vector2.ONE) if available else Vector2.ZERO
	steering = move_toward(steering,input.x*.48,delta*.9)
	drive_speed = move_toward(drive_speed,-input.y*(2.5 if input.y < 0 else 1.4),delta*3)
	var distance := drive_speed*delta
	var pieces := maxi(1,ceili(absf(distance)/.12))
	for part in pieces:
		var step := distance/pieces
		var pose := machine.transform
		pose.basis = Basis(Vector3.UP,machine.rotation.y-step*tan(steering)/4.3)
		pose.origin += -pose.basis.z*step
		if not pose_allowed(pose):
			drive_speed = 0
			break
		machine.transform = pose
		_roll_wheels(-step)
	if carry_index >= 0: trees[carry_index].position = to_local(carrier.global_position) + Vector3.DOWN*.35
	if distance != 0:
		_guide_open_carrier()
		city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	_pose_steering()

func _planted_position(index: int) -> Vector3:
	# Leave the top of the 38 cm root ball just above the planting bed.
	return TARGETS[index] + Vector3.DOWN * PLANT_DEPTH

func _roll_wheels(travel: float) -> void:
	for rolling in wheels:
		rolling.rotate_object_local(Vector3.RIGHT,travel/float(rolling.get_meta("radius")))

func hint() -> String:
	if completed: return tr(RECEIPT)
	var controls := tr("Left stick Steer · RT Gas · LT Brake · A Dig or plant · X Exit") if city._shows_controller_hints() else tr("E Dig or plant · F Exit")
	return tr(TITLE)+"\n"+controls

func checkpoint() -> Dictionary:
	return {"version":1,"position":machine.position,"heading":machine.rotation.y,"planted":planted.duplicate(),
		"carry":carry_index,"driving":driving,"cab_view":cab_view}

func reset() -> void:
	if not is_instance_valid(machine): return
	operation = 0
	operation_index = -1
	if driving and not leave(true): return
	machine.transform = Transform3D(Basis.IDENTITY,HOME)
	carrier.position.x = 0
	planted = [false,false,false]
	carry_index = -1
	completed = false
	progress = 0
	mechanism = 0
	drive_speed = 0
	steering = 0
	posed_steering = INF
	e_was_down = false
	for index in 3: trees[index].position = SOURCES[index] + Vector3.DOWN * PLANT_DEPTH
	_pose_mechanism()
	_pose_steering()
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null:
		reset()
		return false
	if not saved is Dictionary or saved.get("version") != 1: return false
	if not saved.get("position") is Vector3 or not saved.position.is_finite(): return false
	if not saved.get("heading") is float or not is_finite(saved.heading): return false
	if not saved.get("planted") is Array or saved.planted.size() != 3: return false
	for value in saved.planted:
		if not value is bool: return false
	if not saved.get("carry") is int or saved.carry < -1 or saved.carry > 2: return false
	if saved.carry >= 0 and saved.planted[saved.carry]: return false
	if not saved.get("driving") is bool or not saved.get("cab_view") is bool: return false
	var pose := Transform3D(Basis(Vector3.UP,saved.heading),saved.position)
	if not pose_allowed(pose, saved.planted, saved.carry): return false
	reset()
	machine.transform = pose
	planted.assign(saved.planted)
	carry_index = saved.carry
	_guide_open_carrier()
	_pose_mechanism()
	completed = planted.count(true) == 3
	for index in 3:
		if planted[index]: trees[index].position = _planted_position(index)
		elif index == carry_index: trees[index].position = to_local(carrier.global_position)+Vector3.DOWN*.35
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		engine_audio.play()
		city.walker.hide()
	return true
