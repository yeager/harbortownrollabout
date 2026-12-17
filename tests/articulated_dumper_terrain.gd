extends SceneTree

class Kerb extends Node3D:
	func _surface_height(_x: float, z: float) -> float:
		return .16 if z < 0 else 0.0

	func _bridge_rise(_x: float, _z: float) -> float:
		return 0.0

class Pad extends Node3D:
	var centre := Vector2.ZERO

	func _surface_height(x: float, z: float) -> float:
		return .16 if Vector2(x, z).distance_to(centre) < .35 else 0.0

	func _bridge_rise(_x: float, _z: float) -> float:
		return 0.0

	func _dumper_near_grade(_point: Vector3, _reach: float) -> bool:
		return false

class Ramp extends Node3D:
	func _surface_height(x: float, _z: float) -> float:
		return 4.0 + x * .4

	func _bridge_rise(x: float, z: float) -> float:
		return _surface_height(x, z)

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var road := Kerb.new()
	root.add_child(road)
	var actor := Node3D.new()
	road.add_child(actor)
	var model: Node3D = load("res://vehicles/articulated_dumper.glb").instantiate()
	actor.add_child(model)
	model.rotation.y = PI
	var vehicle := preload("res://scripts/articulated_dumper_vehicle.gd").new()
	vehicle.bind(actor, model, "res://vehicles/articulated_dumper_collision.json", FileAccess.get_sha256("res://vehicles/articulated_dumper.glb"))
	var rig = vehicle.rig
	var radius: float = rig.tire_radius
	var worst := 0.0
	for angle in [0.0, PI, PI * .25, PI * .75]:
		actor.rotation.y = angle
		rig.pose(25.0 if angle == PI * .25 else (-25.0 if angle == PI * .75 else 0.0), 0.0)
		for i in range(-300,301):
			actor.position.z = i * .02
			vehicle.follow_road(road)
			for role in rig.WHEEL_ROLES:
				var hub: Vector3 = rig.roles[role].global_position
				var heading: Vector3 = rig.roles[role].get_parent().global_basis.z.slide(Vector3.UP).normalized()
				var distance := clampf(hub.z / absf(heading.z), 0, radius)
				var target := maxf(radius, .16 + sqrt(radius*radius - distance*distance))
				worst = maxf(worst, absf(hub.y - target))
	print("AX40 kerb max error ", worst)
	var pad := Pad.new()
	root.add_child(pad)
	actor.transform = Transform3D.IDENTITY
	rig.pose(0, 0)
	vehicle.synchronize_from_actor()
	vehicle.follow_road(pad)
	var failures := 0
	for index in 6:
		var wheel: Node3D = rig.roles[rig.WHEEL_ROLES[index]]
		pad.centre = Vector2(wheel.global_position.x, wheel.global_position.z)
		vehicle.follow_road(pad)
		for other in 6:
			var hub: Vector3 = rig.roles[rig.WHEEL_ROLES[other]].global_position
			var base := .16 if index == other else 0.0
			if absf(hub.y - radius - base) > .001: failures += 1
			var blocks: Array[AABB] = [AABB(Vector3(hub.x-.02,.02,hub.z-.02),Vector3(.04,.03,.04))]
			var probe := vehicle.advance(0,0,.05,blocks,pad)
			vehicle.follow_road(pad)
			if probe.initial_overlap != (index != other):
				print(index, " ",other," ",probe)
				failures += 1
	print("Single wheel pad failures ", failures)
	if failures:
		quit(1)
		return
	# Both endpoints are flat. Only the leading left wheel crosses the pad.
	for direction in [1, -1]:
		var lead: int = 0 if direction == 1 else 4
		for steps in [1, 3, 10]:
			for clearance in [.12, .04]:
				actor.transform = Transform3D.IDENTITY
				vehicle.synchronize_from_actor()
				var rest: Vector3 = rig.wheel_rest[lead].origin
				pad.centre = Vector2(-rest.x, -rest.z - direction * 1.45)
				vehicle.follow_road(pad)
				var top := -INF
				for part in vehicle.collider.compound:
					top = maxf(top, part.center.y + part.half.y)
				var beam: Array[AABB] = [AABB(Vector3(-5,top+clearance,-12), Vector3(10,.1,24))]
				var elapsed := 0.0
				for tick in steps:
					var run := vehicle.advance(direction * 15.0, 0, .16 / steps, beam, pad)
					vehicle.follow_road(pad)
					if run.initial_overlap:
						quit(1)
						return
					elapsed += run.accepted_seconds
					if run.blocked: break
				print("Pad direction ", direction, " steps ", steps, " clearance ", clearance, " accepted ", elapsed)
				var expected := .0471 if clearance < .08 else .16
				if absf(elapsed - expected) > .001:
					quit(1)
					return
	var ramp := Ramp.new()
	root.add_child(ramp)
	rig.pose(0, 0)
	actor.transform = Transform3D(Basis(Vector3.UP, -PI/2), Vector3.ZERO)
	vehicle.synchronize_from_actor()
	vehicle.follow_road(ramp)
	var roof := -INF
	for volume in vehicle.collider.compound:
		var mount: Node3D = rig.roles.front if volume.frame == "front" else model
		var box := AABB(volume.center-volume.half, volume.half*2)
		roof = maxf(roof, (mount.global_transform * box).end.y)
	var barriers: Array[AABB] = [AABB(Vector3(-10,roof+1,-5),Vector3(20,.1,10))]
	var clear := vehicle.advance(5.0,0,.2,barriers,ramp)
	vehicle.follow_road(ramp)
	barriers[0].position.y = roof + .6
	var contact := vehicle.advance(5.0,0,.2,barriers,ramp)
	print("Ramp clear ",clear.accepted_seconds," overhead stop ",contact.accepted_seconds)
	if clear.blocked or not contact.blocked or absf(contact.accepted_seconds - .1) > .002:
		quit(1)
		return
	vehicle.follow_road(ramp)
	var retreat := vehicle.advance(-5.0,0,.2,barriers,ramp)
	print("Ramp retreat ", retreat.accepted_seconds)
	if retreat.blocked:
		quit(1)
		return
	quit(1 if worst > .02 else 0)
