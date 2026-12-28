extends Node3D
## Feed three log bundles into the mobile chipper at the timber yard.

const Model := preload("res://environment/wood_chipper_model.gd")
const SITE := Vector3(-435,.12,90)
const HOME := Vector3(0,0,-4.55)
const HULL := AABB(Vector3(-1.35,0,-3.65),Vector3(2.7,3.8,8.95))
const LOGS := [Vector3(-7,0,0),Vector3(0,0,0),Vector3(7,0,0)]
const LOAD_END := .24
const FEED_END := .74
const FIRST_CHIP := .55
const FEED_SECONDS := 2.5
const TITLE := "Chip the three log bundles."
const RECEIPT := "All timber chipped!"

var city: Node3D
var machine: Node3D
var boarding: Node3D
var operator: Node3D
var wheel: Node3D
var wheel_rest := Basis.IDENTITY
var hopper: Node3D
var chute: Node3D
var deflector: Node3D
var feed: Node3D
var discharge: Node3D
var knuckles: Array[Node3D] = []
var wheels: Array[Node3D] = []
var rollers: Array[Node3D] = []
var bundles: Array[Node3D] = []
var piles: Array[Node3D] = []
var processed: Array[bool] = [false,false,false]
var driving := false
var cab_view := false
var completed := false
var feeding := -1
var feed_progress := 0.0
var chute_heading := 0.0
var launch_point := Vector3.ZERO
var drive_speed := 0.0
var steering := 0.0
var posed_steering := INF
var e_down := false
var machine_bound := -1
var nearby_bounds: Array[int] = []
var engine_audio: AudioStreamPlayer3D
var chip_audio: AudioStreamPlayer3D
var chip_stream: MultiMeshInstance3D

func build(town: Node3D, at: Vector3 = SITE) -> void:
	city = town
	name = "WoodChipperJob"
	position = at
	city.add_child(self)
	var ground: MeshInstance3D = city._make_driving_surface("Timber chipping yard",Vector3(30,.25,20),Vector3(0,-.125,0),Color("#817454"),true,self)
	ground.material_override = city._noise_material(Color("#685b43"),Color("#a3946b"),4,.25)
	city.ground_finishes.append(ground.material_override)
	var yard: Node3D = city.work_vehicle_yard
	var bark: StandardMaterial3D = city._material(Color("#765739"),.91)
	bark.albedo_texture = preload("res://art/surfaces/wood.png")
	bark.uv1_scale = Vector3(3,1,1)
	bark.normal_enabled = true
	bark.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	bark.normal_scale = .65
	var cut_end := CylinderMesh.new()
	cut_end.top_radius = .145
	cut_end.bottom_radius = .145
	cut_end.height = .012
	cut_end.radial_segments = 16
	cut_end.rings = 0
	cut_end.cap_bottom = false
	for index in 3:
		var bundle := Node3D.new()
		add_child(bundle)
		bundle.position = LOGS[index]
		bundles.append(bundle)
		for log_index in 3:
			var offset := Vector3((log_index-1)*.34,.19,0)
			yard._cylinder(bundle,"Log bark",.17,1.65,offset,Color("#72543a"),Vector3.BACK).material_override = bark
			for side in [-1,1]:
				yard._cylinder(bundle,"Cut log end",.145,.012,offset+Vector3.BACK*side*.831,Color("#c79b61"),Vector3.BACK*side).mesh = cut_end
		Model.new()._batch_fixed(bundle)
		var pile := Node3D.new()
		add_child(pile)
		pile.position = LOGS[index] + Vector3(2.3,0,0)
		var mound := MeshInstance3D.new()
		var shape := SphereMesh.new()
		shape.radius = .8
		shape.height = .7
		shape.radial_segments = 10
		shape.rings = 4
		mound.mesh = shape
		mound.material_override = city._material(Color("#a9824c"),.98)
		mound.position.y = .10
		pile.add_child(mound)
		pile.hide()
		piles.append(pile)
	machine = Node3D.new()
	add_child(machine)
	machine.position = HOME
	var parts: Dictionary = Model.new().build(machine,yard)
	boarding = parts.boarding
	wheel = parts.wheel
	wheel_rest = wheel.basis
	knuckles.assign(parts.knuckles)
	wheels.assign(parts.wheels)
	rollers.assign(parts.rollers)
	hopper = parts.hopper
	chute = parts.chute
	deflector = parts.deflector
	feed = parts.feed
	discharge = parts.discharge
	var seat: Node3D = parts.seat
	operator = city._add_workplace_driver(machine, "Mobile wood chipper", seat)
	operator.hide()
	machine_bound = city.building_bounds.size()
	city.building_bounds.append(machine.global_transform * HULL)
	var envelope := AABB(global_position+Vector3(-16,-2,-11),Vector3(32,8,22))
	for index in machine_bound:
		if envelope.intersects(city.building_bounds[index]): nearby_bounds.append(index)
	engine_audio = AudioStreamPlayer3D.new()
	var diesel := preload("res://audio/wheel_loader_recorded_engine.wav").duplicate() as AudioStreamWAV
	diesel.loop_mode = AudioStreamWAV.LOOP_FORWARD
	engine_audio.stream = diesel
	engine_audio.volume_db = -18
	machine.add_child(engine_audio)
	chip_audio = AudioStreamPlayer3D.new()
	var cutting := preload("res://audio/wood_chipper_cutting.wav").duplicate() as AudioStreamWAV
	cutting.loop_mode = AudioStreamWAV.LOOP_FORWARD
	chip_audio.stream = cutting
	chip_audio.volume_db = -14
	machine.add_child(chip_audio)
	# A single draw call for chips travelling from the chute to the pile.
	chip_stream = MultiMeshInstance3D.new()
	var chips := MultiMesh.new()
	chips.transform_format = MultiMesh.TRANSFORM_3D
	var chip_mesh := BoxMesh.new()
	chip_mesh.size = Vector3(.055,.025,.085)
	chip_mesh.material = city._material(Color("#c49b58"),.95)
	chips.mesh = chip_mesh
	chips.instance_count = 28
	chip_stream.multimesh = chips
	chip_stream.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(chip_stream)
	chip_stream.hide()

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
	if not driving or (absf(drive_speed) > .2 and not recovery) or (feeding >= 0 and not recovery): return false
	var landing := Vector3.INF
	for offset in [Vector3(-2.3,0,-2.4),Vector3(2.3,0,-2.4),Vector3(-3,0,0)]:
		var point := machine.to_global(offset)
		point.y = city._foot_height(point.x,point.z)
		if city._on_foot_clear(point): landing = point; break
	if not landing.is_finite() and recovery:
		var point := to_global(Vector3(0,0,-9))
		point.y = city._foot_height(point.x,point.z)
		if city._on_foot_clear(point): landing = point
	if not landing.is_finite(): return false
	if feeding >= 0:
		bundles[feeding].transform = Transform3D(Basis.IDENTITY, LOGS[feeding])
		bundles[feeding].show()
		piles[feeding].hide()
		piles[feeding].scale = Vector3.ONE
		chute.rotation.y = 0
		deflector.rotation.x = 0
		feeding = -1
		feed_progress = 0
		chip_stream.hide()
	driving = false
	cab_view = false
	drive_speed = 0
	operator.hide()
	engine_audio.stop()
	chip_audio.stop()
	city.walker.global_position = landing
	city.walker.show()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	return true

func driver_eye() -> Vector3:
	return city._workplace_driver_eye(operator)

func pose_allowed(pose: Transform3D, saved_processed: Array = []) -> bool:
	var footprint := pose * HULL
	if footprint.position.x < -14.6 or footprint.end.x > 14.6 or footprint.position.z < -9.6 or footprint.end.z > 9.6: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	for index in 3:
		if (saved_processed[index] if saved_processed.size() == 3 else processed[index]) or index == feeding: continue
		var point := LOGS[index] as Vector3
		var local := pose.affine_inverse() * point
		if footprint.grow(.15).has_point(point+Vector3.UP*.2) and not (local.z > 3.2 and absf(local.x) < 1.1): return false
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

func nearest_bundle() -> int:
	var point := to_local(feed.global_position)
	var best := -1
	var distance := 1.05
	for index in 3:
		if processed[index]: continue
		var d := Vector2(point.x-LOGS[index].x,point.z-LOGS[index].z).length()
		if d < distance: distance = d; best = index
	return best

func feed_bundle() -> void:
	if not driving or feeding >= 0 or absf(drive_speed) > .2: return
	var target := nearest_bundle()
	if target < 0: return
	feeding = target
	feed_progress = 0
	chip_audio.play()
	var target_local := machine.to_local(piles[target].global_position)
	chute_heading = atan2(target_local.x,target_local.z-chute.position.z)
	var bend := Transform3D(Basis(Vector3.RIGHT,.42),deflector.position)
	var swivel := Transform3D(Basis(Vector3.UP,chute_heading),chute.position)
	launch_point = machine.transform * swivel * bend * discharge.position
	chip_stream.hide()

func _finish_feed() -> void:
	if feeding < 0: return
	processed[feeding] = true
	bundles[feeding].hide()
	piles[feeding].scale = Vector3.ONE
	piles[feeding].show()
	feeding = -1
	feed_progress = 0
	chip_audio.stop()
	chip_stream.hide()
	chute.rotation.y = 0
	deflector.rotation.x = 0
	if processed.count(true) == 3 and not completed:
		completed = true
		city._reward_delivery(30)
		city.phone.record_delivery(RECEIPT,"Mobile wood chipper")
		city.phone.receive(RECEIPT)
		city._refresh_ui()
	city._save_checkpoint()

func _pose_bundle(delta: float) -> void:
	var bundle := bundles[feeding]
	var loading := smoothstep(0,LOAD_END,feed_progress)
	var aim := smoothstep(0,.35,feed_progress) * (1.0-smoothstep(FEED_END,1,feed_progress))
	chute.rotation.y = chute_heading * aim
	deflector.rotation.x = .42 * aim
	var travel := clampf(inverse_lerp(LOAD_END,FEED_END,feed_progress),0,1)
	var lower := rollers[0].position
	var throat := lower.lerp(rollers[1].position,.5)
	# Tilt the logs along the rising tray. The trailing ends disappear inside the housing.
	var axis := Basis(Vector3.RIGHT,.16)
	var centre := throat + axis.z * lerpf(1.70,-1.45,travel)
	var pose := machine.transform * Transform3D(axis,centre-axis.y*.19)
	if feed_progress < LOAD_END:
		# Clear the lip before lifting the aligned bundle onto the sloping tray.
		var staged := pose
		staged.origin += machine.basis * axis.z * 1.0
		staged.origin.y = 0.0
		staged.basis = machine.basis
		var raised := staged
		raised.origin.y = pose.origin.y
		raised.basis = pose.basis
		var start := Transform3D(Basis.IDENTITY,LOGS[feeding])
		var aligned := start.interpolate_with(staged,smoothstep(0,.35,loading))
		var lifted := aligned.interpolate_with(raised,smoothstep(.35,.76,loading))
		bundle.transform = lifted.interpolate_with(pose,smoothstep(.76,1,loading))
	else:
		bundle.transform = pose
	bundle.visible = feed_progress < FEED_END
	var spin := delta * 8.0
	rollers[0].rotate_x(-spin)
	rollers[1].rotate_x(spin)

func _draw_chips() -> void:
	if feed_progress < FIRST_CHIP: return
	# Once the last chip leaves, the swivel can park without dragging the stream.
	var pile := piles[feeding]
	var fill := smoothstep(FIRST_CHIP+1.0-FEED_END,1.0,feed_progress)
	if fill > 0:
		pile.scale = Vector3.ONE * pow(fill,1.0/3.0)
		pile.show()
	var destination := pile.position + Vector3.UP*.35*fill
	var batch := chip_stream.multimesh
	var count := 0
	var flight := (1.0-FEED_END)*FEED_SECONDS
	for index in batch.instance_count:
		var launch := lerpf(FIRST_CHIP,FEED_END,float(index)/(batch.instance_count-1))
		var phase := (feed_progress-launch)/(1.0-FEED_END)
		if phase < 0: break
		if phase >= 1: continue
		var point := launch_point.lerp(destination,phase)
		point.y += 4.905 * flight * flight * phase * (1.0-phase)
		point += Vector3(sin(index*2.4),0,cos(index*1.7))*.24*phase
		batch.set_instance_transform(count,Transform3D(Basis.from_euler(Vector3(index,phase*9,index*.7)),point))
		count += 1
	batch.visible_instance_count = count
	chip_stream.visible = count > 0

func advance(keys: Vector2, delta: float) -> void:
	if not driving or not is_finite(delta) or delta <= 0: return
	var available: bool = city._forklift_controls_available()
	var e := available and Input.is_key_pressed(KEY_E)
	if e and not e_down: feed_bundle()
	e_down = e
	if feeding >= 0:
		drive_speed = 0
		feed_progress = minf(1,feed_progress+delta/FEED_SECONDS)
		_pose_bundle(delta)
		_draw_chips()
		if feed_progress >= 1: _finish_feed()
		return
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
		if not pose_allowed(pose): drive_speed = 0; break
		machine.transform = pose
		for rolling in wheels: rolling.rotate_object_local(Vector3.RIGHT,-step/float(rolling.get_meta("radius")))
	if distance != 0: city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	_pose_steering()

func hint() -> String:
	if completed: return tr(RECEIPT)
	var controls := tr("Left stick Steer · RT Gas · LT Brake · A Feed · X Exit") if city._shows_controller_hints() else tr("E Feed · F Exit")
	return tr(TITLE)+"\n"+controls

func checkpoint() -> Dictionary:
	return {"version":1,"position":machine.position,"heading":machine.rotation.y,"processed":processed.duplicate(),
		"driving":driving,"cab_view":cab_view}

func reset() -> void:
	if not is_instance_valid(machine): return
	feeding = -1
	if driving and not leave(true): return
	machine.transform = Transform3D(Basis.IDENTITY,HOME)
	processed = [false,false,false]
	completed = false
	feed_progress = 0
	chip_stream.hide()
	chute.rotation.y = 0
	deflector.rotation.x = 0
	drive_speed = 0
	steering = 0
	posed_steering = INF
	e_down = false
	for index in 3:
		bundles[index].transform = Transform3D(Basis.IDENTITY, LOGS[index])
		bundles[index].show()
		piles[index].scale = Vector3.ONE
		piles[index].hide()
	_pose_steering()
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null: reset(); return false
	if not saved is Dictionary or saved.get("version") != 1: return false
	if not saved.get("position") is Vector3 or not saved.position.is_finite(): return false
	if not saved.get("heading") is float or not is_finite(saved.heading): return false
	if not saved.get("processed") is Array or saved.processed.size() != 3: return false
	for value in saved.processed:
		if not value is bool: return false
	if not saved.get("driving") is bool or not saved.get("cab_view") is bool: return false
	var pose := Transform3D(Basis(Vector3.UP,saved.heading),saved.position)
	if not pose_allowed(pose,saved.processed): return false
	reset()
	machine.transform = pose
	processed.assign(saved.processed)
	completed = processed.count(true) == 3
	for index in 3:
		bundles[index].visible = not processed[index]
		piles[index].visible = processed[index]
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		engine_audio.play()
		city.walker.hide()
	return true
