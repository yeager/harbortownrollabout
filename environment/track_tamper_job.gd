extends Node3D
## Compact the ballast at each sleeper on the dedicated test track.

const Model := preload("res://environment/track_tamper_model.gd")
const SITE := Vector3(-420,.12,-80)
const HOME := Vector3(-7.2,.12,0)
const YAW := -PI/2
const HULL := AABB(Vector3(-1.45,-.27,-4.58),Vector3(2.90,3.83,9.16))
const FIRST := -5.6
const SPACING := .8
const COUNT := 15
const FULL := (1 << COUNT)-1
const TITLE := "Lower the tamping bank and compact every sleeper."
const RECEIPT := "The track is fully tamped!"
const VEHICLE := "Track tamping machine"

var city: Node3D
var machine: Node3D
var boarding: Node3D
var operator: Node3D
var steering: Node3D
var wheel_rest := Basis.IDENTITY
var tamp_unit: Node3D
var wheels: Array[Node3D] = []
var tines: Array[Node3D] = []
var grips: Array[Node3D] = []
var patches: MultiMeshInstance3D
var engine_audio: AudioStreamPlayer3D
var tamp_audio: AudioStreamPlayer3D
var driving := false
var cab_view := false
var lowered := false
var slide := 0.0
var speed := 0.0
var cycle := 0.0
var active := -1
var mask := 0
var q_down := false
var machine_bound := -1
var nearby_bounds: Array[int] = []

func build(town: Node3D) -> void:
	city = town
	name = "TrackTamperJob"
	position = SITE
	city.add_child(self)
	var yard: Node3D = city.work_vehicle_yard
	var bed: MeshInstance3D = city._make_driving_surface("Ballast training track",Vector3(26,.25,10),Vector3(0,-.195,0),Color("#81776b"),true,self)
	bed.material_override = city._noise_material(Color("#62594d"),Color("#a59a89"),6,.9)
	city.ground_finishes.append(bed.material_override)
	for index in 29:
		yard._box(self,"Sleeper",Vector3(.22,.065,2.5),Vector3(-11.2+index*.8,-.036,0),Color("#625344"))
	for side in [-1,1]:
		yard._box(self,"Rail foot",Vector3(23,.045,.18),Vector3(0,.02,side*.7175),Color("#645a50"))
		yard._box(self,"Rail web",Vector3(23,.030,.028),Vector3(0,.054,side*.7175),Color("#645a50"))
		yard._box(self,"Rail head",Vector3(23,.055,.075),Vector3(0,HOME.y-.0275,side*.7175),Color("#a3a9a7"))
	Model.new()._batch_fixed(self)
	patches = MultiMeshInstance3D.new()
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	var patch := BoxMesh.new()
	patch.size = Vector3(.50,.018,2.75)
	patch.material = city._material(Color("#8d8474"),.97)
	batch.mesh = patch
	batch.instance_count = COUNT
	patches.multimesh = batch
	patches.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(patches)
	_update_patches()
	machine = Node3D.new()
	add_child(machine)
	machine.position = HOME
	machine.rotation.y = YAW
	var parts: Dictionary = Model.new().build(machine,yard)
	boarding = parts.boarding
	steering = parts.steering
	wheel_rest = steering.basis
	wheels.assign(parts.wheels)
	tamp_unit = parts.tamp_unit
	tines.assign(parts.tines)
	grips.assign([parts.grip_left,parts.grip_right])
	var seat: Node3D = parts.seat
	operator = city._add_seated_occupant(machine,VEHICLE,machine.to_local(seat.global_position)+Vector3.UP*.68,true)
	city._add_gripping_hands(operator)
	for arm: Node3D in operator.get_meta("arms"):
		arm.rotation = Vector3.ZERO
		var side := signf(arm.position.x)
		var hand := arm.get_node("Hand") as Node3D
		hand.basis = arm.global_basis.orthonormalized().inverse() * steering.global_basis.orthonormalized() * Basis.from_scale(Vector3(side,1,1))
		city._fit_driver_arm(arm,grips[0 if side > 0 else 1].global_position,Vector3.UP*.06)
	operator.hide()
	machine_bound = city.building_bounds.size()
	city.building_bounds.append(machine.global_transform * HULL)
	var envelope := AABB(SITE+Vector3(-14,-2,-7),Vector3(28,8,14))
	for index in machine_bound:
		if envelope.intersects(city.building_bounds[index]): nearby_bounds.append(index)
	engine_audio = AudioStreamPlayer3D.new()
	var diesel := preload("res://audio/wheel_loader_recorded_engine.wav").duplicate() as AudioStreamWAV
	diesel.loop_mode = AudioStreamWAV.LOOP_FORWARD
	engine_audio.stream = diesel
	engine_audio.volume_db = -18
	machine.add_child(engine_audio)
	tamp_audio = AudioStreamPlayer3D.new()
	var vibration := preload("res://audio/crawler_track_roll.wav").duplicate() as AudioStreamWAV
	vibration.loop_mode = AudioStreamWAV.LOOP_FORWARD
	tamp_audio.stream = vibration
	tamp_audio.pitch_scale = 1.4
	tamp_audio.volume_db = -17
	machine.add_child(tamp_audio)

func _update_patches() -> void:
	for index in COUNT:
		var y := -.058 if mask & (1 << index) else -5.0
		patches.multimesh.set_instance_transform(index,Transform3D(Basis.IDENTITY,Vector3(FIRST+index*SPACING,y,0)))

func can_board() -> bool:
	return not driving and is_instance_valid(machine) and city.walker.visible and not city.scooter.visible \
		and city.walker.global_position.distance_to(boarding.global_position) < 1.8

func board() -> bool:
	if not can_board(): return false
	driving = true
	speed = 0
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
	if not driving or (absf(speed) > .2 and not recovery) or (lowered and not recovery): return false
	var landing := Vector3.INF
	for offset in [Vector3(-2.2,0,-2.8),Vector3(2.2,0,-2.8),Vector3(-2.4,0,1)]:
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
	speed = 0
	cycle = 0
	active = -1
	operator.hide()
	engine_audio.stop()
	tamp_audio.stop()
	city.walker.global_position = landing
	city.walker.show()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	return true

func driver_eye() -> Vector3:
	return machine.to_local(operator.global_position)+Vector3(0,.55,-.10)

func toggle_tamp() -> void:
	if not driving or absf(speed) > 1.3: return
	lowered = not lowered
	if not lowered:
		cycle = 0
		active = -1
		for tine: Node3D in tines: tine.rotation.x = 0
		tamp_audio.stop()

func pose_allowed(pose: Transform3D) -> bool:
	var box := pose * HULL
	if box.position.x < -12.7 or box.end.x > 12.7 or absf(pose.origin.z) > .025: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	return true

func advance(keys: Vector2, delta: float) -> void:
	if not driving or not is_finite(delta) or delta <= 0: return
	var available: bool = city._forklift_controls_available()
	var q := available and Input.is_key_pressed(KEY_Q)
	if q and not q_down: toggle_tamp()
	q_down = q
	if not available:
		speed = 0
		tamp_audio.stop()
		return
	slide = move_toward(slide,1.0 if lowered else 0.0,delta*1.5)
	tamp_unit.position.y = lerpf(1.12,.58,slide)
	if active >= 0:
		speed = 0
		cycle += delta
		var squeeze := sin(minf(cycle/.55,1)*PI)*Model.MAX_SQUEEZE
		for tine: Node3D in tines: tine.rotation.x = float(tine.get_meta("squeeze_sign")) * squeeze
		if not tamp_audio.playing: tamp_audio.play()
		if cycle >= .55:
			mask |= 1 << active
			active = -1
			cycle = 0
			for tine: Node3D in tines: tine.rotation.x = 0
			tamp_audio.stop()
			_update_patches()
			if mask == FULL:
				city._reward_delivery(30)
				city.phone.record_delivery(RECEIPT,VEHICLE)
				city.phone.receive(RECEIPT)
				city._refresh_ui()
			city._save_checkpoint()
		return
	var input := clampf(-keys.y,-1,1)
	var limit := 1.0 if lowered else 3.2
	speed = move_toward(speed,input*limit,delta*2.5)
	var travel := speed*delta
	var count := maxi(1,ceili(absf(travel)/.08))
	var actual := 0.0
	for step in count:
		var pose := machine.transform
		pose.origin.x += travel/count
		if not pose_allowed(pose): speed = 0; break
		machine.transform = pose
		actual += travel/count
		if lowered and slide >= .99:
			var index := roundi((machine.position.x-FIRST)/SPACING)
			if index >= 0 and index < COUNT and not (mask & (1 << index)) \
					and absf(machine.position.x-(FIRST+index*SPACING)) < .12:
				active = index
				cycle = 0
				speed = 0
				break
	if actual != 0:
		for wheel: Node3D in wheels: wheel.rotate_object_local(Vector3.RIGHT,-actual/.43)
		city.replace_building_bound(machine_bound,machine.global_transform * HULL)

func hint() -> String:
	if mask == FULL: return tr(RECEIPT)
	var action := tr("LB Tamping bank") if city._shows_controller_hints() else tr("Q Tamping bank")
	return tr(TITLE)+" %d/%d · " % [count_tamped(),COUNT]+action

func count_tamped() -> int:
	var count := 0
	for index in COUNT:
		if mask & (1 << index): count += 1
	return count

func checkpoint() -> Dictionary:
	return {"version":1,"position":machine.position,"mask":mask,"lowered":lowered,"driving":driving,"cab_view":cab_view}

func reset() -> void:
	if driving and not leave(true): return
	machine.transform = Transform3D(Basis(Vector3.UP,YAW),HOME)
	mask = 0
	lowered = false
	slide = 0
	speed = 0
	cycle = 0
	active = -1
	q_down = false
	tamp_unit.position.y = 1.12
	for tine: Node3D in tines: tine.rotation.x = 0
	_update_patches()
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null: reset(); return false
	if not saved is Dictionary or saved.get("version") != 1: return false
	if not saved.get("position") is Vector3 or not saved.position.is_finite(): return false
	if not saved.get("mask") is int or saved.mask < 0 or saved.mask > FULL: return false
	for flag in ["lowered","driving","cab_view"]:
		if not saved.get(flag) is bool: return false
	var pose := Transform3D(Basis(Vector3.UP,YAW),saved.position)
	if not pose_allowed(pose) or absf(saved.position.y-HOME.y) > .01: return false
	reset()
	machine.transform = pose
	mask = saved.mask
	lowered = saved.lowered
	slide = 1.0 if lowered else 0.0
	tamp_unit.position.y = lerpf(1.12,.58,slide)
	_update_patches()
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		engine_audio.play()
		city.walker.hide()
	return true
