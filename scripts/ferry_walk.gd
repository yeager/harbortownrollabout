extends RefCounted
## Private triangle collision for walking on Lotten without changing avatar scale.
const Gait := preload("res://characters/walking_gait.gd")
const RADIUS := .18
const STEP_HEIGHT := .24
const TOE_CLEARANCE := .24
const MAX_SUBSTEP := .08
const DYNAMIC_ROOTS := ["Bow gate pivot", "Stern gate pivot", "FerryHelm"]
const DECKS := {"lower":"Lower deck reference", "promenade":"Promenade deck reference", "wheelhouse":"Wheelhouse deck reference"}
# Ten 193 mm treads on Lotten. Limit the cadence to about 3.4 steps/s
# while keeping the open-deck walk and run speeds.
const TREAD_RUN := .193
const STAIR_SPEED := .66
var stair_bottom := Vector3.INF
var stair_top := Vector3.INF
var active := false
var local_position := Vector3.ZERO
var local_heading := 0.0
var deck := "lower"
var velocity := Vector3.ZERO
var avatar_scale := Vector3.ONE
var body_height := 1.8
var foot_offset := 0.0
var build_usec := 0
var triangle_count := 0
var query_count := 0
var space := RID()
var bodies: Array[RID] = []
var shapes: Array[ConcavePolygonShape3D] = []
var moving: Array[Dictionary] = []
var capsule := CapsuleShape3D.new()
var owner_ferry: Node3D
var deck_heights: Dictionary = {}
var boat_velocity := Vector3.ZERO
var previous_boat_pose := Transform3D.IDENTITY
var step_delta := 0.0
var has_boat_pose := false
var recovery_count := 0
var geometry_dirty := false
var box_faces: PackedVector3Array = BoxMesh.new().get_faces()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for body in bodies:
			if body.is_valid(): PhysicsServer3D.free_rid(body)
		if space.is_valid(): PhysicsServer3D.free_rid(space)

func build(game) -> bool:
	if space.is_valid() and owner_ferry == game.ferry: return true
	_release_space()
	var started := Time.get_ticks_usec()
	owner_ferry = game.ferry
	space = PhysicsServer3D.space_create()
	# This space is queried directly; it has no autonomous simulation.
	PhysicsServer3D.space_set_active(space,false)
	var fixed: PackedVector3Array = []
	var dynamic: Dictionary = {}
	for part: MeshInstance3D in owner_ferry.find_children("*","MeshInstance3D",true,false):
		if part.is_in_group(&"ferry_crew_lod"): continue
		if part.mesh == null or part.layers == 0 or not _visible_below(part,owner_ferry): continue
		var group: Node3D = owner_ferry
		var parent := part.get_parent()
		while parent != owner_ferry and parent != null:
			if parent.name in DYNAMIC_ROOTS:
				group = parent
				break
			parent = parent.get_parent()
		var in_boat := owner_ferry.global_transform.affine_inverse()*part.global_transform
		var boat_bounds: AABB = in_boat*part.get_aabb()
		if boat_bounds.end.y<.65 or boat_bounds.position.y>4.8: continue
		var triangles: PackedVector3Array
		if _person_part(part):
			# Avatar limbs keep their actual individual poses, with inexpensive
			# conservative boxes instead of high-detail eye/hair/skin triangles.
			var bounds := part.get_aabb()
			triangles = box_faces.duplicate()
			for n in triangles.size(): triangles[n]=triangles[n]*bounds.size+bounds.get_center()
		else: triangles=part.mesh.get_faces()
		var transform := group.global_transform.affine_inverse()*part.global_transform
		triangles = transform * triangles
		triangle_count += triangles.size()/3
		if group == owner_ferry: fixed.append_array(triangles)
		else:
			if not dynamic.has(group): dynamic[group] = PackedVector3Array()
			var points: PackedVector3Array = dynamic[group]
			points.append_array(triangles)
			dynamic[group] = points
	if fixed.is_empty():
		_release_space()
		return false
	_add_body(fixed,Transform3D.IDENTITY)
	for group: Node3D in dynamic:
		var transform := _boat_transform(group)
		var body := _add_body(dynamic[group],transform)
		moving.append({"node":group,"body":body,"transform":transform})
	deck_heights.clear()
	var lower := owner_ferry.find_child("Stair bottom reference",true,false) as Node3D
	var upper := owner_ferry.find_child("Stair top reference",true,false) as Node3D
	stair_bottom = _boat_transform(lower).origin if lower else Vector3.INF
	stair_top = _boat_transform(upper).origin if upper else Vector3.INF
	for key in DECKS:
		var marker := owner_ferry.find_child(DECKS[key],true,false) as Node3D
		if marker != null: deck_heights[key]=snappedf(owner_ferry.to_local(marker.global_position).y,.001)
	_measure_avatar(game.walker)
	build_usec = Time.get_ticks_usec()-started
	return true

func _person_part(part: Node3D) -> bool:
	if part.is_in_group(&"ferry_crew_body"): return true
	var current: Node = part.get_parent()
	while current != owner_ferry and current != null:
		if current.has_meta("arms") and current.has_meta("legs"): return true
		current=current.get_parent()
	return false

func _visible_below(part: Node3D, root: Node3D) -> bool:
	var current: Node = part
	while current != root and current != null:
		if current is Node3D and not current.visible: return false
		current = current.get_parent()
	return current == root

func _add_body(points: PackedVector3Array, transform: Transform3D) -> RID:
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(points)
	shapes.append(shape)
	var body := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body,PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_set_space(body,space)
	PhysicsServer3D.body_set_collision_layer(body,1)
	PhysicsServer3D.body_add_shape(body,shape.get_rid())
	PhysicsServer3D.body_set_state(body,PhysicsServer3D.BODY_STATE_TRANSFORM,transform)
	bodies.append(body)
	return body

func _measure_avatar(walker: Node3D) -> void:
	avatar_scale = walker.global_basis.get_scale()
	var bounds := AABB()
	var found := false
	var inverse := walker.global_transform.affine_inverse()
	for part: MeshInstance3D in walker.find_children("*","MeshInstance3D",true,false):
		if part.mesh == null or part.layers == 0 or not _visible_below(part,walker): continue
		var box := (inverse*part.global_transform)*part.get_aabb()
		bounds = bounds.merge(box) if found else box
		found = true
	if found:
		foot_offset = bounds.position.y*avatar_scale.y
		body_height = maxf(RADIUS*2+TOE_CLEARANCE,bounds.size.y*avatar_scale.y+.015)
	capsule.radius = RADIUS
	capsule.height = maxf(RADIUS*2,body_height-TOE_CLEARANCE)

func _boat_transform(node: Node3D) -> Transform3D:
	# Compose local poses so wave motion cannot jitter stationary deck colliders.
	var transform := node.transform
	var parent := node.get_parent_node_3d()
	while parent != null and parent != owner_ferry:
		transform = parent.transform * transform
		parent = parent.get_parent_node_3d()
	if parent == owner_ferry:
		return transform
	# Preserve the previous behavior if a future attachment breaks inheritance.
	return owner_ferry.global_transform.affine_inverse() * node.global_transform

func _sync_geometry() -> bool:
	var changed := false
	for item in moving:
		if not is_instance_valid(item.node): continue
		var transform: Transform3D = _boat_transform(item.node)
		if not transform.is_equal_approx(item.transform):
			PhysicsServer3D.body_set_state(item.body,PhysicsServer3D.BODY_STATE_TRANSFORM,transform)
			item.transform = transform
			changed = true
			geometry_dirty = true
	return changed

func begin(game, point: Vector3) -> bool:
	if not point.is_finite() or not build(game): return false
	_measure_avatar(game.walker)
	_sync_geometry()
	var floor := surface(game,point)
	if is_nan(floor): return false
	var candidate := Vector3(point.x,floor,point.z)
	if not clear(game,candidate): return false
	var basis: Basis = game.ferry.global_basis.orthonormalized().inverse()*game.walker.global_basis.orthonormalized()
	local_heading = atan2(basis.z.x,basis.z.z)
	local_position = candidate
	deck = _deck_at(candidate)
	velocity = Vector3.ZERO
	active = true
	has_boat_pose=false
	step_delta=0.0
	boat_velocity=Vector3.ZERO
	sync(game)
	return true

func sync(game, delta := 0.0) -> void:
	if not active: return
	if is_finite(delta) and delta>0: step_delta=delta
	var avatar_changed: bool = not game.walker.global_basis.get_scale().is_equal_approx(avatar_scale)
	if avatar_changed:
		# Profile selection changes the live figure while its deck attachment stays.
		_measure_avatar(game.walker)
		velocity=Vector3.ZERO
		boat_velocity=Vector3.ZERO
		has_boat_pose=false
		step_delta=0.0
		geometry_dirty=true
	_sync_geometry()
	if geometry_dirty and not clear(game,local_position):
		var recovered := _recover_position(game,STEP_HEIGHT if avatar_changed else .08)
		if recovered.is_finite():
			local_position=recovered
			velocity=Vector3.ZERO
			deck=_deck_at(local_position)
			recovery_count+=1
	geometry_dirty=false
	var pose: Transform3D=game.ferry.global_transform
	if game.get("paused")==true:
		boat_velocity=Vector3.ZERO
		step_delta=0.0
	elif has_boat_pose and step_delta>0 and not pose.is_equal_approx(previous_boat_pose):
		boat_velocity=((pose*local_position)-(previous_boat_pose*local_position))/step_delta
	elif delta>0:
		boat_velocity=Vector3.ZERO
	previous_boat_pose=pose
	has_boat_pose=true
	var basis: Basis = game.ferry.global_basis.orthonormalized()*Basis(Vector3.UP,local_heading)
	game.walker.global_transform = Transform3D(basis*Basis.from_scale(avatar_scale),game.ferry.to_global(local_position)-basis.y*foot_offset)

func surface(game, point: Vector3, step_height := STEP_HEIGHT) -> float:
	if not space.is_valid() or not point.is_finite(): return NAN
	query_count += 1
	var query := PhysicsRayQueryParameters3D.create(point+Vector3.UP*(step_height+.005),point-Vector3.UP*(step_height+.005),1)
	query.hit_back_faces = true
	var hit := PhysicsServer3D.space_get_direct_state(space).intersect_ray(query)
	var floor := NAN
	if not hit.is_empty() and hit.normal.y > .55 and absf(hit.position.y-point.y)<=step_height+.005:
		floor = hit.position.y
	var access = game.get("ferry_access")
	if access != null:
		var world: Vector3 = game.ferry.to_global(point)
		var height: float = access.height(game,world.x,world.z)
		if not is_nan(height):
			var ramp: Vector3 = game.ferry.to_local(Vector3(world.x,height,world.z))
			if absf(ramp.y-point.y)<=step_height+.005 and (is_nan(floor) or ramp.y>floor): floor=ramp.y
	return floor

func clear(game, point: Vector3) -> bool:
	if not space.is_valid() or not point.is_finite(): return false
	_sync_geometry()
	var floor := surface(game,point)
	if is_nan(floor) or absf(floor-point.y)>.01: return false
	for offset in [Vector2(-1,0),Vector2(1,0),Vector2(0,-1),Vector2(0,1),Vector2(-.707,-.707),Vector2(.707,-.707),Vector2(-.707,.707),Vector2(.707,.707)]:
		if is_nan(surface(game,point+Vector3(offset.x,0,offset.y)*(RADIUS-.015))): return false
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.collision_mask = 1
	query.margin = .005
	query.transform = Transform3D(Basis.IDENTITY,point+Vector3.UP*(TOE_CLEARANCE+capsule.height*.5))
	query_count += 1
	return PhysicsServer3D.space_get_direct_state(space).intersect_shape(query,1).is_empty()

func on_companionway() -> bool:
	# Include the landings but keep the lower saloon beneath the stairs clear.
	var pos := local_position
	return absf(pos.x-stair_bottom.x)<.505 and pos.z>=stair_top.z-.31 and pos.z<=stair_bottom.z+.23 \
		and (pos.y>stair_bottom.y+.16 or pos.z>stair_bottom.z-.30)

func advance(game, delta: float, input: Variant = null) -> float:
	if not active or not is_finite(delta) or delta<=0: return 0.0
	step_delta=delta
	sync(game)
	var keys: Vector2 = _input(game) if input == null else input
	if not keys.is_finite(): keys=Vector2.ZERO
	keys=keys.limit_length()
	local_heading=wrapf(local_heading-clampf(keys.x,-1,1)*2.5*delta,-PI,PI)
	var run_key := KEY_CTRL if game.get("ctrl_run")==true else KEY_SHIFT
	var running: bool = (Input.is_key_pressed(run_key) or Input.is_action_pressed("pad_left_shoulder")) and game.get("winded")!=true and keys.y<0
	var stairs := on_companionway()
	if stairs:
		running = false
	var desired := Basis(Vector3.UP,local_heading).z*clampf(keys.y,-1,1)*(Gait.RUN_SPEED if running else Gait.WALK_SPEED)
	if stairs:
		desired = desired.limit_length(STAIR_SPEED)
		velocity = velocity.limit_length(STAIR_SPEED)
	velocity=velocity.move_toward(desired,(14.0 if keys.is_zero_approx() else 9.0)*delta)
	var motion := velocity*minf(delta,.25)
	var before := local_position
	var pieces := maxi(1,ceili(motion.length()/MAX_SUBSTEP))
	var stride := motion/pieces
	for piece in pieces:
		var candidate := local_position+stride
		var from_world: Vector3 = game.ferry.to_global(local_position)
		var to_world: Vector3 = game.ferry.to_global(candidate)
		var access = game.get("ferry_access")
		if access != null:
			var height: float = access.height(game,to_world.x,to_world.z)
			if not is_nan(height): to_world.y=height
		if try_board_step(game,from_world,to_world):
			if not active: return before.distance_to(candidate)
		var floor := surface(game,candidate)
		if is_nan(floor):
			velocity=Vector3.ZERO
			break
		candidate.y=floor
		if not clear(game,candidate):
			velocity=Vector3.ZERO
			break
		local_position=candidate
	deck=_deck_at(local_position)
	var travel := Vector2(local_position.x-before.x,local_position.z-before.z).length()
	_update_stamina(game,delta,running and travel>0)
	sync(game)
	return travel

func _recover_position(game, maximum_step := .08) -> Vector3:
	# Rotating helm furniture can occupy the former standing position at a stop.
	# Keep the closest supported point on this deck instead of trapping the child.
	for ring in range(1,14):
		var radius := ring*.08
		for sample in 24:
			var angle := TAU*sample/24.0
			var point := local_position+Vector3(cos(angle),0,sin(angle))*radius
			var floor := surface(game,point)
			if is_nan(floor): continue
			point.y=floor
			if absf(point.y-local_position.y)<=maximum_step and clear(game,point): return point
	return Vector3(INF,INF,INF)

func _input(game) -> Vector2:
	var keys: Vector2 = game._gamepad_move() if game._left_stick_available() else Vector2.ZERO
	keys += Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	keys += Vector2(int(game._movement_pressed(KEY_D))-int(game._movement_pressed(KEY_A)),int(game._movement_pressed(KEY_S))-int(game._movement_pressed(KEY_W)))
	if game.phone.handset.is_visible_in_tree(): return Vector2.ZERO
	return keys

func try_board_step(game, from_world: Vector3, to_world: Vector3) -> bool:
	var access = game.get("ferry_access")
	if access == null: return false
	if not active:
		return access.can_board(game,from_world,to_world) and begin(game,game.ferry.to_local(to_world))
	if not access.can_disembark(game,from_world,to_world): return false
	var forward: Vector3 = -game.walker.global_basis.z
	var heading := atan2(-forward.x,-forward.z)
	game.walker.global_transform=Transform3D(Basis(Vector3.UP,heading)*Basis.from_scale(avatar_scale),to_world-Vector3.UP*foot_offset)
	active=false
	velocity=Vector3.ZERO
	return true

func _deck_at(point: Vector3) -> String:
	var result := "lower"
	var distance := INF
	for key in deck_heights:
		if absf(point.y-float(deck_heights[key]))<distance:
			distance=absf(point.y-float(deck_heights[key]))
			result=key
	return result

func checkpoint(_game = null) -> Dictionary:
	return {"version":1,"local_position":local_position,"heading":local_heading,"deck":deck} if active else {}

func restore(game, saved: Variant) -> bool:
	if not saved is Dictionary or not saved.get("version") is int or saved.version!=1 or not saved.get("local_position") is Vector3 or not saved.get("deck") is String: return false
	if not (saved.get("heading") is float or saved.get("heading") is int) or not is_finite(float(saved.heading)) or saved.deck not in DECKS: return false
	var point: Vector3=saved.local_position
	if not point.is_finite() or absf(point.x)>3 or absf(point.z)>7.1 or point.y<-.5 or point.y>5.5: return false
	if not build(game): return false
	_measure_avatar(game.walker)
	if _deck_at(point)!=saved.deck or not clear(game,point): return false
	local_position=point
	local_heading=wrapf(float(saved.heading),-PI,PI)
	deck=saved.deck
	velocity=Vector3.ZERO
	active=true
	has_boat_pose=false
	step_delta=0.0
	boat_velocity=Vector3.ZERO
	sync(game)
	return true

func reset(_game = null) -> void:
	active=false
	velocity=Vector3.ZERO
	local_position=Vector3.ZERO
	local_heading=0.0
	deck="lower"
	boat_velocity=Vector3.ZERO
	has_boat_pose=false
	step_delta=0.0
	geometry_dirty=false

func dispose() -> void:
	reset()
	_release_space()

func world_velocity(game) -> Vector3:
	if not active or game.get("paused") == true: return Vector3.ZERO
	var carrier := boat_velocity
	# A resumed trip has no prior pose sample; the route still provides its speed.
	if step_delta <= 0:
		var route_speed: Variant = game.get("ferry_velocity_z")
		carrier = Vector3.BACK * float(route_speed) if route_speed is float or route_speed is int else Vector3.ZERO
	return carrier + game.ferry.global_basis.orthonormalized() * velocity

func _update_stamina(game, delta: float, running: bool) -> void:
	var reserve: Variant=game.get("run_reserve")
	if not (reserve is float or reserve is int): return
	game.run_ready_hint_time=maxf(0,float(game.run_ready_hint_time)-delta)
	if running:
		game.run_reserve=maxf(0,float(reserve)-delta)
		if game.run_reserve<.000001:
			game.run_reserve=0.0
			game.winded=true
	else:
		game.run_reserve=minf(60,float(reserve)+3*delta)
		if 60-float(game.run_reserve)<.000001:
			game.run_reserve=60.0
			if game.winded: game.run_ready_hint_time=3.0
			game.winded=false

func _release_space() -> void:
	for body in bodies:
		if body.is_valid(): PhysicsServer3D.free_rid(body)
	bodies.clear()
	moving.clear()
	shapes.clear()
	if space.is_valid():
		PhysicsServer3D.space_set_active(space,false)
		PhysicsServer3D.free_rid(space)
	space=RID()
	owner_ferry=null
	triangle_count=0
