extends Node3D
## Child-friendly heavy underlift jobs. Target roots face -Z like the player.
const Tow := preload("res://vehicles/heavy_tow.gd")
const HOME := Vector2(-260,-63)
const SITE := Rect2(HOME.x-22,-90,44,35)
const ENTRY := Rect2(HOME.x-6,-57,12,10)
const APRON := Rect2(SITE.position, Vector2(SITE.size.x,30.8))
const TASKS := ["Collect the broken-down bus.", "Bring the bus to the recovery yard.", "Collect the broken-down truck.", "Bring the truck to the recovery yard.", "Both heavy vehicles are safely home!"]
const WORKING := "The underlift is working. Please wait."
const SITES := [Vector3(HOME.x-17,0,-83),Vector3(HOME.x+16,0,-83)]
var axles: Array[Vector3] = []
var leg := 0
var elapsed := 0.0
var started := false
var targets: Array[Node3D] = []
var wheels: Array = []
var bounds: Array[AABB] = []
var city: Node3D
var lift: Node3D
var last_actor: Node3D
var animation_start := Transform3D.IDENTITY
var amber: StandardMaterial3D
var clock := 0.0

func build(world: Node3D) -> void:
	city = world
	name = "Heavy recovery yard"
	var pavement: MeshInstance3D = city._make_driving_surface("Heavy recovery apron",Vector3(APRON.size.x,.18,APRON.size.y),Vector3(APRON.get_center().x,-.105,APRON.get_center().y),Color.WHITE,true,self)
	pavement.material_override = city.road_finish
	for x in [HOME.x-17,HOME.x,HOME.x+16]:
		for side in [-1,1]:
			var line: MeshInstance3D = city._make_box("Heavy recovery stall",Vector3(.13,.01,26),Vector3(x+side*3.1,-.005,-75),Color.WHITE,false,self)
			line.material_override = city.marking_finish
	for index in [city.BUS,city.TIPPER]:
		var target := Node3D.new()
		target.name = "Disabled heavy vehicle " + str(index)
		add_child(target)
		var model: Node3D = city._instantiate_road_model(index)
		model.rotation.y = PI
		target.add_child(model)
		var pivots: Array[Node3D] = city._rig_wheels(model)
		wheels.append(pivots)
		var front_z := 0.0
		var rear_z := 0.0
		var rear_count := 0
		var radius := 0.0
		for wheel in pivots:
			var centre: Vector3 = target.to_local(wheel.global_position)
			front_z = minf(front_z,centre.z)
			if centre.z>0:
				rear_z += centre.z
				rear_count += 1
			radius += float(wheel.get_meta("radius"))
			wheel.get_parent().set_meta("heavy_axle_rest",wheel.get_parent().transform)
		assert(front_z<0 and rear_count>0)
		axles.append(Vector3(-front_z,rear_z/rear_count,radius/pivots.size()))
		bounds.append(city._model_bounds(target,model))
		targets.append(target)
	reset()

func reset() -> void:
	leg = 0
	elapsed = 0.0
	started = false
	for i in targets.size():
		targets[i].transform = Transform3D(Basis(Vector3.UP,PI),SITES[i])
		targets[i].position.y = city._surface_height(SITES[i].x,SITES[i].z)
		targets[i].hide()
	_pose_lift(78.0,0.0)

func instruction() -> String:
	return WORKING if elapsed > 0 else TASKS[mini(leg,4)]

func loaded() -> bool:
	return leg < 4 and leg%2 == 1

func payload() -> float:
	return (13200.0 if leg == 1 else 12400.0) if loaded() else 0.0

func destination() -> Vector3:
	if leg%2 or leg>=4: return Vector3(HOME.x,0,HOME.y)
	return _pickup_point(leg / 2)

func _pickup_point(index: int) -> Vector3:
	# South-facing target front axle meets the unfolded forks behind the wrecker.
	return SITES[index] + Vector3(0, 0, axles[index].x + 8.12)

func delivery_course() -> PackedVector2Array:
	var pickup := _pickup_point(leg / 2)
	var start := Vector2(pickup.x, pickup.z)
	# Leave room between the turning convoy and the trams along the yard frontage.
	var straight_departure := 5.0
	var center := Vector2((start.x + HOME.x) * .5, start.y + straight_departure)
	var radius := absf(start.x - center.x)
	var side := signf(start.x - center.x)
	var course := PackedVector2Array([start])
	for i in range(33):
		var angle := PI * i / 32.0
		course.append(center + Vector2(side * cos(angle), sin(angle)) * radius)
	return course


func can_act() -> bool:
	return city.vehicle_index == city.HEAVY_RECOVERY and not city.walker.visible and not city.free_drive and leg < 4 and elapsed == 0.0 and absf(city.speed)<.2 and city.ambulance.position.distance_to(destination())<6.0

func action() -> void:
	if not can_act(): return
	_resolve_rig()
	if not is_instance_valid(lift): return
	if not loaded():
		var point := destination()
		point.y = city._surface_height(point.x,point.z)
		var aligned := Transform3D(Basis(Vector3.UP,PI),point)
		# Automatic pickup alignment is limited to the marked stop zone.
		if not _alignment_clear(aligned):
			city.message = "The recovery bay is blocked. Move a little and try again."
			city.message_timer = 4.0
			return
		city.ambulance.global_transform = aligned
	city.speed = 0.0
	city.steering = 0.0
	city.parked_at_target = 0.0
	animation_start = targets[leg/2].global_transform
	elapsed = .001
	city._refresh_ui()

func _alignment_clear(pose: Transform3D) -> bool:
	var half: Vector2 = city.player_half_size
	var body := AABB(Vector3(-half.x,0,-city.front_reach),Vector3(half.x*2,3.6,city.front_reach+city.rear_reach))
	for obstacle in _solid_obstacles():
		if Tow.intersects(pose,body,obstacle,0): return false
	for vehicle in city.traffic_data:
		if vehicle.actor.is_visible_in_tree() and Tow.intersects(pose, body, city._traffic_bounds(vehicle), 0):
			return false
	return true

func _resolve_rig() -> void:
	var actor: Node3D = city.ambulance if city.vehicle_index==city.HEAVY_RECOVERY and not city.walker.visible else city.parked_cars[city.HEAVY_RECOVERY]
	if actor == last_actor and is_instance_valid(lift): return
	last_actor = actor
	lift = actor.find_child("Heavy underlift pivot",true,false)
	amber = null
	for part: MeshInstance3D in actor.find_children("Heavy amber roof lightbar*","MeshInstance3D",true,false):
		var material := part.get_active_material(0)
		# Shader beacons are driven by the city's shared amber controller.
		# Preserve that binding; only the legacy solid material needs this fallback.
		if not material is StandardMaterial3D:
			continue
		amber = material.duplicate() as StandardMaterial3D
		amber.emission = Color("#ffab20")
		amber.emission_energy_multiplier = 3.0
		part.material_override = amber

func _pose_lift(degrees: float, leg_drop: float) -> void:
	if not is_instance_valid(lift): return
	lift.rotation.x = deg_to_rad(degrees)
	var model := lift.get_parent()
	var extended := degrees < 45.0
	for piece: Node3D in lift.get_children():
		if not piece.has_meta("heavy_rest_pose"): piece.set_meta("heavy_rest_pose",piece.transform)
		piece.transform = piece.get_meta("heavy_rest_pose")
		if not extended: continue
		if String(piece.name).begins_with("Underlift crosshead") and not String(piece.name).begins_with("Underlift crosshead hinge") or String(piece.name).begins_with("Underlift axle fork"):
			piece.position.z -= 1.5
		elif String(piece.name).begins_with("Underlift inner telescope"):
			piece.position.z -= .75
			piece.scale.z *= 2.6666667
	for side in [-1,1]:
		var support: Node3D = model.find_child("Heavy stabiliser "+str(side),true,false)
		if support:
			support.position.y = .72-leg_drop

func _attachment() -> Vector3:
	return lift.to_global(Vector3(0,.14,-3.62))

func _tow_pose(front: Vector3, yaw: float) -> Transform3D:
	var axle: Vector3 = axles[leg/2]
	var rear := front + Vector3.BACK.rotated(Vector3.UP,yaw)*(axle.x+axle.y)
	return Tow.supported_pose(front,yaw,axle.x,axle.y,axle.z,city._surface_height(rear.x,rear.z))

func advance(delta: float) -> void:
	if targets.is_empty() or city.parked_cars.size()<=city.HEAVY_RECOVERY: return
	_resolve_rig()
	clock += delta
	if amber: amber.emission_enabled = city.lights_on and city.vehicle_index==city.HEAVY_RECOVERY and fposmod(clock,.8)<.4
	if city.mode!="playing" or city.paused: return
	if city.vehicle_index==city.HEAVY_RECOVERY and not city.free_drive: started = true
	for i in targets.size(): targets[i].visible = started and leg<4 and i==leg/2
	if not is_instance_valid(lift): return
	if elapsed > 0:
		city.speed = 0.0
		var previous := elapsed
		elapsed += delta
		var unloading := loaded()
		var t := clampf(elapsed/3.6,0,1)
		var lift_angle := lerpf(3.0,0.0,smoothstep(.15,.55,t)) if unloading else lerpf(78.0,0.0,smoothstep(0,.40,t))+3.0*smoothstep(.65,.9,t)
		_pose_lift(lift_angle,.27*smoothstep(0,.15,t)*(1.0-smoothstep(.85,1.0,t)))
		var target: Node3D = targets[leg/2]
		var yaw := animation_start.basis.get_euler().y if unloading else PI
		var posed := _tow_pose(_attachment(),yaw)
		target.global_transform = posed if unloading else animation_start.interpolate_with(posed,smoothstep(.40,.65,t))
		_support_rear_wheels(target,leg/2)
		var contact_time := 3.6 * (.55 if unloading else .65)
		if previous < contact_time and elapsed >= contact_time:
			city.vehicle_audio.play_recovery_contact(city, _attachment(), not unloading, true)
		if t>=1:
			elapsed = 0.0
			leg += 1
			if leg%2==0:
				target.hide()
				city._reward_delivery(20)
				var receipt: String = city.phone.HEAVY_RECOVERY_RECEIPT
				city.phone.receive(receipt)
				city.phone.record_delivery(receipt, city.VEHICLE_NAMES_ALL[city.HEAVY_RECOVERY])
			_pose_lift(3.0 if loaded() else 78.0,0)
			city.message = TASKS[mini(leg,4)]
			city.message_timer = 5.0
			if leg>=4:
				city.mission_index = 3
				city.mode = "complete"
			city._update_mission_marker()
			city._refresh_ui()
			city._save_checkpoint()
	elif loaded():
		_pose_lift(3.0,0)
		var target: Node3D = targets[leg/2]
		var axle: Vector3 = axles[leg/2]
		var front := _attachment()
		var rear: Vector3 = target.to_global(Vector3(0,axle.z,axle.y))
		var yaw := Tow.following_yaw(front,rear,target.rotation.y)
		var old := target.global_position
		target.global_transform = _tow_pose(front,yaw)
		_support_rear_wheels(target,leg/2)
		var distance := (target.global_position-old).dot(-target.global_basis.z)
		for wheel: Node3D in wheels[leg/2]:
			if target.to_local(wheel.global_position).z > 0:
				var rolling: Array[Node3D] = [wheel]
				city._roll_wheels(rolling,distance,-target.global_basis.z)
	else:
		_pose_lift(78.0,0)

func _support_rear_wheels(target: Node3D, index: int) -> void:
	# Bogie suspension allows both rear axles to retain contact when the nose lifts.
	for wheel: Node3D in wheels[index]:
		var joint := wheel.get_parent() as Node3D
		joint.transform = joint.get_meta("heavy_axle_rest")
		if target.to_local(wheel.global_position).z<=0: continue
		var centre := wheel.global_position
		var road: float = city._surface_height(centre.x,centre.z)
		joint.global_position += Vector3.UP*(road+float(wheel.get_meta("radius"))-centre.y)

func convoy_clear(next_truck: Transform3D, previous_truck := Transform3D.IDENTITY) -> bool:
	if not loaded(): return true
	_resolve_rig()
	if not is_instance_valid(lift): return false
	_pose_lift(3.0,0.0)
	var target: Node3D = targets[leg/2]
	var local_front: Vector3 = last_actor.to_local(_attachment())
	var axle: Vector3 = axles[leg/2]
	var previous_body := target.global_transform
	var start: Transform3D = last_actor.global_transform if previous_truck==Transform3D.IDENTITY else previous_truck
	var angle := start.basis.get_rotation_quaternion().angle_to(next_truck.basis.get_rotation_quaternion())
	var reach := local_front.length()+bounds[leg/2].size.z
	var samples := maxi(1,ceili((start.origin.distance_to(next_truck.origin)+angle*reach)/.2))
	var obstacles := _solid_obstacles()
	for item in city.traffic_data: obstacles.append(city._traffic_bounds(item))
	for trunk: Vector3 in city.trunks:
		obstacles.append(AABB(Vector3(trunk.x-trunk.y,-1,trunk.z-trunk.y),Vector3(trunk.y*2,5,trunk.y*2)))
	for step in range(1,samples+1):
		var truck := start.interpolate_with(next_truck,float(step)/samples)
		var front: Vector3 = truck*local_front
		var rear: Vector3 = previous_body*Vector3(0,axle.z,axle.y)
		var yaw := Tow.following_yaw(front,rear,previous_body.basis.get_euler().y)
		if absf(angle_difference(truck.basis.get_euler().y,yaw))>deg_to_rad(70): return false
		var pose := _tow_pose(front,yaw)
		for obstacle in obstacles:
			var depth := Tow.overlap_depth(pose,bounds[leg/2],obstacle)
			if depth>0.0 and depth>Tow.overlap_depth(previous_body,bounds[leg/2],obstacle)+.00001: return false
		previous_body = pose
	return true

func _solid_obstacles() -> Array[AABB]:
	var obstacles: Array[AABB] = city._road_obstacles(city._visible_parked_bounds())
	for box in traffic_bounds(): obstacles.erase(box)
	return obstacles

func traffic_bounds(exclude_loaded := false) -> Array[AABB]:
	var result: Array[AABB] = []
	for i in targets.size():
		if targets[i].visible and not (exclude_loaded and loaded() and i==leg/2): result.append(targets[i].global_transform*bounds[i])
	return result

func checkpoint() -> Dictionary:
	var actor: Node3D = city.ambulance if city.vehicle_index==city.HEAVY_RECOVERY and not city.walker.visible else city.parked_cars[city.HEAVY_RECOVERY]
	var angles: Array = []
	for group: Array in wheels:
		var values := PackedFloat64Array()
		for wheel: Node3D in group: values.append(wheel.rotation.x)
		angles.append(values)
	return {"leg":leg,"started":started,"elapsed":elapsed,"animation_start":animation_start,
		"truck_pose":actor.global_transform,"wheel_angles":angles,
		"poses":targets.map(func(target: Node3D):return target.global_transform)}

func restore(state: Dictionary) -> void:
	reset()
	var saved_leg: Variant = state.get("leg",0)
	if saved_leg is int: leg = clampi(saved_leg,0,4)
	started = state.get("started",false)==true
	var saved_elapsed: Variant = state.get("elapsed",0.0)
	if saved_elapsed is float and is_finite(saved_elapsed) and leg<4: elapsed=clampf(saved_elapsed,0.0,3.6)
	var start: Variant = state.get("animation_start",Transform3D.IDENTITY)
	if start is Transform3D and start.is_finite(): animation_start=start
	else: elapsed=0.0
	var poses: Variant = state.get("poses",[])
	if poses is Array:
		for i in mini(poses.size(),targets.size()):
			if poses[i] is Transform3D and poses[i].is_finite(): targets[i].global_transform=poses[i]
	var truck: Variant = state.get("truck_pose")
	if truck is Transform3D and truck.is_finite() and (city.vehicle_index!=city.HEAVY_RECOVERY or city.walker.visible):
		city._set_parked_pose(city.HEAVY_RECOVERY,truck)
	var angles: Variant = state.get("wheel_angles",[])
	if angles is Array:
		for group in mini(angles.size(),wheels.size()):
			if not angles[group] is PackedFloat64Array: continue
			for i in mini(angles[group].size(),wheels[group].size()):
				if is_finite(angles[group][i]): wheels[group][i].rotation.x=angles[group][i]
	last_actor=null
	lift=null
