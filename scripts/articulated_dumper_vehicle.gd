extends RefCounted
## Adapter for the game's -Z-forward actor and the +Z-forward articulated model.
## No input/frame callbacks. The owner supplies speed, right-positive steering and
## current static obstacle snapshots. Closed-bed sweeps with road fitting after each accepted step.
const Rig = preload("res://scripts/articulated_dumper_rig.gd")
const Motion = preload("res://scripts/articulated_dumper_motion.gd")
const Collision = preload("res://scripts/articulated_dumper_collision.gd")
const Driver = preload("res://scripts/articulated_dumper_driver.gd")
var actor: Node3D
var model: Node3D
var rig: RefCounted
var collider: RefCounted
var traffic_bounds: Array[Dictionary] = []
var driver: RefCounted
var committed := {}
var last_actor_pose := Transform3D.IDENTITY
var height := 0.0
var model_rest := Transform3D.IDENTITY
var fitted_driver_pose := Transform3D.IDENTITY
var driver_is_alma := false
var original_driver_parent: Node
var original_driver_pose := Transform3D.IDENTITY
var original_leg_visibility: Array[Dictionary] = []


var alignment_panel: ShaderMaterial
var alignment_reading: Label3D
var displayed_angle := INF


func install_alignment_display() -> void:
	var anchor: Node3D = rig.roles.copilot_display
	var panel := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(.28, .50)
	panel.mesh = quad
	panel.rotation.y = PI
	panel.position.z = -.002
	panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	alignment_panel = ShaderMaterial.new()
	alignment_panel.shader = preload("res://vehicles/ax40_alignment.gdshader")
	panel.material_override = alignment_panel
	anchor.add_child(panel)
	alignment_reading = Label3D.new()
	alignment_reading.position = Vector3(0, .185, .002)
	alignment_reading.font_size = 64
	alignment_reading.outline_size = 0
	alignment_reading.pixel_size = .001
	panel.add_child(alignment_reading)
	update_alignment_display()


func update_alignment_display() -> void:
	var angle: float = rig.steering_degrees
	if angle == displayed_angle: return
	displayed_angle = angle
	alignment_panel.set_shader_parameter("joint", deg_to_rad(angle))
	var reading := "%d°" % roundi(absf(angle))
	if reading != alignment_reading.text:
		alignment_reading.text = reading


func bind(owner: Node3D, imported: Node3D, proxy_path: String, model_sha256: String) -> void:
	assert(actor == null and owner.is_inside_tree() and imported.get_parent() == owner)
	assert(imported.transform.is_equal_approx(Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)), "Import must face the normal actor's -Z nose")
	actor = owner; model = imported
	model_rest = model.transform
	rig = Rig.new(); rig.bind(model)
	collider = Collision.new(); collider.configure_compound(proxy_path,model_sha256)
	# Match by hub location, independent of the proxy export order.
	var matched := {}
	for volume in collider.compound:
		if volume.kind != "wheel_roll_envelope": continue
		for i in rig.wheel_rest.size():
			if volume.center.distance_to(rig.wheel_rest[i].origin) < .001:
				volume.wheel_index = i
				matched[i] = true
				break
	assert(matched.size() == rig.WHEEL_ROLES.size())
	synchronize_from_actor()
	traffic_bounds = collider.compound_bounds


func synchronize_from_actor() -> void:
	## Required after a checkpoint/teleport/recovery. Does not reset wheel roll.
	assert(actor.global_basis.is_equal_approx(actor.global_basis.orthonormalized()))
	assert(actor.global_basis.y.is_equal_approx(Vector3.UP), "Terrain pitch needs its own collision/axle integration")
	var nose := model.global_basis.z
	var yaw := atan2(nose.x,nose.z)
	var hinge := Vector2(actor.global_position.x,actor.global_position.z)
	committed = {"rear":hinge-Motion.forward(yaw)*Motion.REAR_OFFSET,
		"yaw":yaw,"articulation":deg_to_rad(rig.steering_degrees)}
	height = actor.global_position.y
	last_actor_pose = actor.global_transform


func follow_road(road: Node3D) -> void:
	height = road._surface_height(actor.position.x, actor.position.z)
	actor.position.y = height
	rig.fit_road(road)
	_project_traffic_bounds()
	model_rest = model.transform
	last_actor_pose = actor.global_transform


func steering_target(steering_right: float) -> float:
	return -clampf(steering_right, -1.0, 1.0) * Motion.LIMIT


func advance(speed: float, steering_right: float, delta: float, obstacles: Array[AABB], road: Node3D = null) -> Dictionary:
	assert(is_finite(speed) and is_finite(steering_right) and is_finite(delta) and delta >= 0 and delta <= .25)
	assert(model.transform.is_equal_approx(model_rest), "Model pose changed outside the road fitter")
	assert(actor.global_transform.is_equal_approx(last_actor_pose), "Resynchronize external pose changes before driving")
	assert(absf(float(committed.articulation)-deg_to_rad(rig.steering_degrees)) < .000001)
	if not is_zero_approx(rig.tip_degrees):
		return {"blocked":true,"reason":"bed_raised","accepted_seconds":0.0,"suggested_speed":0.0}
	var target := steering_target(steering_right)
	if road != null and not obstacles.is_empty():
		var reach: float = collider.hinge_radius + absf(speed)*delta
		var point := actor.global_position
		if rig.suspension_active or not model.basis.y.is_equal_approx(Vector3.UP) or road._dumper_near_grade(point, reach) \
				or _uneven_wheel_path(road, speed, target, delta):
			collider.road_pose = _predict_frames.bind(road)
	var result: Dictionary = collider.clip_compound(committed,speed,target,delta,obstacles,height)
	collider.road_pose = Callable()
	result["reason"] = "initial_overlap" if result.initial_overlap else "obstacle" if result.blocked else "clear"
	result["suggested_speed"] = 0.0 if result.blocked else speed
	if result.accepted_seconds <= 0.0: return result
	var next: Dictionary = result.state
	# All transforms are committed synchronously, with no await or frame in between.
	actor.global_transform = Transform3D(Basis(Vector3.UP,float(next.yaw)-PI),Vector3(next.hinge.x,height,next.hinge.y))
	rig.pose(rad_to_deg(next.articulation),0.0)
	rig.roll_wheels(next.wheel_paths)
	committed = {"rear":next.rear,"yaw":next.yaw,"articulation":next.articulation}
	last_actor_pose = actor.global_transform
	if driver != null:
		driver.pose_hands(rig.steering_degrees/Rig.STEERING_LIMIT*70.0)
	return result


# A short raised surface may lie entirely between two level poses.
# Probe the six tyre tracks before selecting the cheaper planar sweep.
func _uneven_wheel_path(road: Node3D, speed: float, target: float, delta: float) -> bool:
	var turn := minf(absf(target - committed.articulation), Motion.MAX_STEER_RATE * delta)
	var distance: float = absf(speed) * delta + turn * collider.hinge_radius
	if distance < .001: return false
	var count := ceili(distance / .3)
	for sample in range(1, count + 1):
		var pose := Motion.predict(committed.rear, committed.yaw, committed.articulation, speed, target, delta * sample / count, true)
		var rear := Basis(Vector3.UP, pose.yaw)
		var front := rear * Basis(Vector3.UP, pose.articulation)
		for index in rig.wheel_rest.size():
			var axle := front if index < 2 else rear
			var offset: Vector3 = axle * rig.wheel_rest[index].origin
			var ground: float = road._surface_height(pose.hinge.x + offset.x, pose.hinge.y + offset.z)
			if absf(ground - height) > .001: return true
			# A tyre can contact the lip before its centre crosses it.
			if sample == count:
				offset += axle.z * signf(speed) * .52
				ground = road._surface_height(pose.hinge.x + offset.x, pose.hinge.y + offset.z)
				if absf(ground - height) > .001: return true
	return false


func _predict_frames(pose: Dictionary, road: Node3D) -> Dictionary:
	var forward := Motion.forward(pose.yaw)
	var hinge: Vector2 = pose.rear + forward * Motion.REAR_OFFSET
	var origin := Vector3(hinge.x, road._surface_height(hinge.x, hinge.y), hinge.y)
	var joint := Transform3D(Basis(Vector3.UP, pose.articulation) * rig.front_rest.basis, rig.front_rest.origin)
	var offsets: Array[float] = []
	var rear: Transform3D = rig.road_frame(road, origin, Vector3(forward.x, 0, forward.y), joint, offsets)
	return {"rear":rear, "front":rear * joint, "travel":offsets}


# Traffic tests operate in level front/rear frames. Project the tilted
# boxes once after fitting the road, keeping the collision source immutable.
func _project_traffic_bounds() -> void:
	var tilt := Basis(Vector3.UP, -PI) * model.basis
	if tilt.is_equal_approx(Basis.IDENTITY):
		traffic_bounds = collider.compound_bounds
		return
	traffic_bounds = []
	for volume in collider.compound_bounds:
		var joint := Basis(Vector3.UP, deg_to_rad(rig.steering_degrees)) if volume.frame == "front" else Basis.IDENTITY
		var rotation := joint.transposed() * tilt * joint
		var half: Vector3 = volume.half
		var projected := rotation.x.abs() * half.x + rotation.y.abs() * half.y + rotation.z.abs() * half.z
		traffic_bounds.append({"frame":volume.frame, "center":rotation * Vector3(volume.center), "half":projected})


func traffic_frame(volume: Dictionary) -> Transform3D:
	# Traffic is in the actor parent's space. Imported +Z faces the nose.
	var yaw := deg_to_rad(rig.steering_degrees) if volume.frame == "front" else 0.0
	var frame := actor.transform * Transform3D(Basis(Vector3.UP, PI + yaw), Vector3.ZERO)
	return frame.translated_local(Vector3(volume.center.x, 0, volume.center.z))


func actor_footprint() -> Rect2:
	## Two cached broad frame envelopes projected into the actor's -Z nose frame.
	var result := Rect2()
	var first := true
	for volume in traffic_bounds:
		var yaw := deg_to_rad(rig.steering_degrees) if volume.frame == "front" else 0.0
		var along := Motion.forward(yaw)
		var across := Motion.left(yaw)
		var center: Vector2 = -(across*volume.center.x + along*volume.center.z)
		var half := Vector2(absf(across.x)*volume.half.x+absf(along.x)*volume.half.z,
			absf(across.y)*volume.half.x+absf(along.y)*volume.half.z)
		var box := Rect2(center-half,half*2)
		result = box if first else result.merge(box)
		first = false
	return result


func attach_driver(provider: Node3D, figure: Node3D, alma: bool) -> void:
	assert(driver == null and figure.is_inside_tree())
	original_driver_parent = figure.get_parent()
	original_driver_pose = figure.transform
	original_leg_visibility.clear()
	for child in figure.get_children():
		if child is Node3D and "legs" in String(child.name).to_lower():
			original_leg_visibility.append({"node":child,"visible":child.visible})
	for leg: Node3D in figure.get_meta("legs"):
		original_leg_visibility.append({"node":leg,"visible":leg.visible})
	driver = Driver.new(); driver.bind(provider,rig,figure,alma)
	fitted_driver_pose = figure.transform
	driver_is_alma = alma
	driver.pose_hands(rig.steering_degrees/Rig.STEERING_LIMIT*70.0)


func refresh_driver(provider: Node3D, figure: Node3D, alma: bool) -> void:
	if driver != null and driver_is_alma != alma: detach_driver()
	if driver == null: attach_driver(provider,figure,alma)
	figure.transform = fitted_driver_pose
	for leg: Node3D in figure.get_meta("legs"): leg.hide()
	for child in figure.get_children():
		if child is Node3D and "legs" in String(child.name).to_lower(): child.visible = child == driver.legs
	driver.pose_hands(rig.steering_degrees/Rig.STEERING_LIMIT*70.0)


func detach_driver() -> void:
	## Restore ownership before the model is freed/replaced by another vehicle.
	if driver == null: return
	var figure: Node3D = driver.figure
	figure.reparent(original_driver_parent,false)
	figure.transform = original_driver_pose
	if is_instance_valid(driver.legs): driver.legs.free()
	for entry in original_leg_visibility:
		if is_instance_valid(entry.node): entry.node.visible = entry.visible
	original_leg_visibility.clear()
	original_driver_parent = null
	driver = null

# One empty-bed cycle. A new adapter always starts in transport position.
var tipping := false
var tip_time := 0.0

func tip_angle_at(seconds: float) -> float:
	return smoothstep(0.0, 2.8, minf(seconds, 6.0 - seconds)) * Rig.TIP_LIMIT

func advance_tip(delta: float) -> void:
	if not tipping: return
	tip_time = minf(6.0, tip_time + delta)
	if is_equal_approx(tip_time, 6.0): tip_time = 6.0
	rig.pose(rig.steering_degrees, tip_angle_at(tip_time))
	if tip_time >= 6.0:
		tipping = false
		tip_time = 0.0
