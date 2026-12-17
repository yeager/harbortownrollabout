extends SceneTree
## Offline proxy bake from the actual imported GLB; does not alter model/Blender.
const Rig = preload("res://scripts/articulated_dumper_rig.gd")
const Driver = preload("res://scripts/articulated_dumper_driver.gd")
var model_path := ""
var output := ""

func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--model="): model_path = argument.trim_prefix("--model=")
		if argument.begins_with("--output="): output = argument.trim_prefix("--output=")
	assert(model_path.is_absolute_path() and output.is_absolute_path())
	build.call_deferred()

func parent_id(parents: PackedInt32Array, index: int) -> int:
	while parents[index] != index: index = parents[index]
	return index

func component_bounds(vertices: PackedVector3Array, transform: Transform3D) -> Array[AABB]:
	var parents := PackedInt32Array()
	parents.resize(vertices.size()/3)
	for index in parents.size(): parents[index] = index
	var owners := {}
	for index in vertices.size():
		var p := vertices[index]
		var key := Vector3i(roundi(p.x*100000), roundi(p.y*100000), roundi(p.z*100000))
		var triangle := index/3
		if owners.has(key):
			var a := parent_id(parents,triangle)
			var b := parent_id(parents,owners[key])
			if a != b: parents[maxi(a,b)] = mini(a,b)
		else: owners[key] = triangle
	var boxes := {}
	for index in vertices.size():
		var key := parent_id(parents,index/3)
		var point := transform*vertices[index]
		boxes[key] = boxes[key].expand(point) if boxes.has(key) else AABB(point,Vector3.ZERO)
	var result: Array[AABB] = []
	for box: AABB in boxes.values(): result.append(box.grow(.002))
	return result

func numbers(v: Vector3) -> Array: return [v.x,v.y,v.z]

func build() -> void:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	assert(document.append_from_file(model_path,state) == OK)
	var model := document.generate_scene(state) as Node3D
	var rig := Rig.new(); rig.bind(model)
	var front: Node3D = rig.roles.front
	var special := {}
	for role: String in rig.WHEEL_ROLES: special[rig.roles[role]] = role
	for role in ["steering_-1","steering_1"]: special[rig.roles[role]] = role
	var buckets := {}
	var boxes: Array[Dictionary] = []
	var raw_components := 0
	for part: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var cursor: Node = part
		var owner: Node3D
		while cursor != model:
			if special.has(cursor): owner = cursor; break
			cursor = cursor.get_parent()
		if owner != null:
			var role: String = special[owner]
			if not buckets.has(role): buckets[role] = PackedVector3Array()
			var transform: Transform3D = rig.relative_transform(part,owner)
			var vertices: PackedVector3Array = part.mesh.get_faces()
			var points: PackedVector3Array = buckets[role]
			for vertex in vertices: points.append(transform*vertex)
			buckets[role] = points
			continue
		var branch := "front" if front.is_ancestor_of(part) else "rear"
		var reference: Node3D = front if branch == "front" else model
		var profile_shift := Vector3.ZERO
		if rig.roles.driver_seat.is_ancestor_of(part): profile_shift = Driver.ALMA_SEAT_OFFSET
		elif rig.roles.driver_footrest.is_ancestor_of(part): profile_shift = Driver.ALMA_FOOTREST_OFFSET
		else:
			for support in 4:
				if rig.roles["driver_footrest_support_%d" % support].is_ancestor_of(part): profile_shift = Driver.ALMA_FOOTREST_OFFSET
		for box in component_bounds(part.mesh.get_faces(),rig.relative_transform(part,reference)):
			if not profile_shift.is_zero_approx(): box = box.merge(AABB(box.position+profile_shift,box.size))
			raw_components += 1
			boxes.append({"frame":branch,"box":box,"kind":"component"})
	# Rotating tyre/wheel parts get complete axial envelopes, independent of roll.
	for role: String in rig.WHEEL_ROLES:
		var points: PackedVector3Array = buckets[role]
		var min_x := INF; var max_x := -INF; var radius := 0.0
		for point in points:
			min_x = minf(min_x,point.x); max_x = maxf(max_x,point.x)
			radius = maxf(radius,Vector2(point.y,point.z).length())
		var local := AABB(Vector3(min_x,-radius,-radius),Vector3(max_x-min_x,2*radius,2*radius)).grow(.002)
		var branch := "front" if role.begins_with("wheel_0_") else "rear"
		var reference: Node3D = front if branch == "front" else model
		var box: AABB = rig.relative_transform(rig.roles[role],reference)*local
		boxes.append({"frame":branch,"box":box,"kind":"wheel_roll_envelope"})
	# Each steering cylinder is bounded by the base/end segment plus a sphere.
	# Bound the front pin's entire allowed arc analytically, not just endpoints.
	var ram_radius := {}
	for role in ["steering_-1","steering_1"]:
		var ram: Node3D = rig.roles[role]
		var base: Vector3 = rig.relative_transform(ram,model).origin
		var target: Vector3 = rig.relative_transform(rig.roles[role.replace("steering_","steering_target_")],front).origin
		var distance: float = ram.get_meta("extras").rest_distance
		var radius := 0.0
		for point: Vector3 in buckets[role]:
			var nearest := Vector3(0,clampf(point.y,0.0,distance),0)
			radius = maxf(radius,point.distance_to(nearest))
		radius += .002
		ram_radius[role] = radius
		var bound := AABB(base,Vector3.ZERO)
		var angles: Array[float] = [-PI/4,PI/4]
		for critical in [atan2(target.z,target.x), atan2(-target.x,target.z)]:
			for period in range(-2,3):
				var angle: float = critical + PI*period
				if angle >= -PI/4 and angle <= PI/4: angles.append(angle)
		for angle in angles: bound = bound.expand(Basis(Vector3.UP,angle)*target)
		boxes.append({"frame":"rear","box":bound.grow(radius),"kind":"full_steering_ram_envelope"})
	# Remove boxes contained in another of the same rigid frame, preserving union.
	var compact: Array[Dictionary] = []
	for index in boxes.size():
		var enclosed := false
		var box: AABB = boxes[index].box
		for other in boxes.size():
			if other == index or boxes[other].frame != boxes[index].frame: continue
			var container: AABB = boxes[other].box
			if container.encloses(box) and (container != box or other < index): enclosed = true; break
		if not enclosed: compact.append(boxes[index])
	var result: Array[Dictionary] = []
	for entry in compact:
		var box: AABB = entry.box
		result.append({"frame":entry.frame,"center":numbers(box.get_center()),"half":numbers(box.size*.5),"kind":entry.kind})
	var report := {"schema":2,"model_sha256":FileAccess.get_sha256(model_path),"bed_tip_degrees":0,
		"profile_envelopes":["Axel","Alma"],"alma_seat_offset":numbers(Driver.ALMA_SEAT_OFFSET),"alma_footrest_offset":numbers(Driver.ALMA_FOOTREST_OFFSET),"source_components":raw_components,"before_containment_pruning":boxes.size(),"proxies":result,
		"steering_ram_capsule_radius_m":ram_radius,
		"scope":"closed-bed compound boxes; 10-micrometre position weld, 2mm margin, full wheel roll and front-pin steering arc envelopes; validate against actual imported poses before use"}
	DirAccess.make_dir_recursive_absolute(output.get_base_dir())
	FileAccess.open(output,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("AX40_COMPOUND_BUILD ",JSON.stringify({"pass":true,"components":raw_components,"before_pruning":boxes.size(),"proxies":result.size(),"ram_radius_m":ram_radius}))
	model.free(); quit()
