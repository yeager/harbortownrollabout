extends Node3D
## One simplified stand-in per parked vehicle for views from beyond FAR_DISTANCE.
##
## The engine switches representation. Each stand-in starts at FAR_DISTANCE, and the
## original parts use it as their visibility parent. Nothing on the vehicle itself changes,
## and the stand-ins live under this node so code that searches a vehicle never finds them.
##
## Plain opaque materials share one palette. Textured parts merge per material. Glass,
## shader materials, labels, lamps and other special parts keep drawing as before.
##
## The render thread reads the meshes a little per frame and a thread of its own merges them.
## Nothing waits for the renderer, and the worker pool stays free. Vehicles are
## checked in turn for changes such as a fitted body, new paint, cargo or snow.

const FAR_DISTANCE := 50.0
## Recheck a vehicle the player has been near before its stand-in can appear.
const NEAR_DISTANCE := 44.0
## Geometric error in metres accepted for the stand-in, then for coarser levels.
const ERRORS: Array[float] = [.03, .05, .08, .12, .2]
const PALETTE_SIDE := 64
const MINIMUM_PARTS := 8
## After this many builds the vehicle keeps its own parts. Something on it never settles.
const MAXIMUM_BUILDS := 30
const STEP_USEC := 1000
## New and approached vehicles go first. Others are rechecked in turn at a slower pace.
const CHECK_INTERVAL := 1.0
const CHECK_USEC := 300

# Keep this opt-in until live driving confirms the isolated read savings.
static var _combined_read := ("--combined-fleet-reads" in OS.get_cmdline_user_args()
		and RenderingServer.has_method(&"mesh_surface_get_arrays_with_lods"))

## The game's own lists, which may still grow.
var fleets: Array = []
var vehicles: Array[Node3D] = []
## Vehicles whose parts are hidden by the shorter parked view distance.
var culled := {}
var records := {}
var job := {}
var turn := 0
var wait := 0.0
var palette_index := {}
var palette_dirty := false
var colours := Image.create_empty(PALETTE_SIDE, PALETTE_SIDE, false, Image.FORMAT_RGBA8)
var finishes := Image.create_empty(PALETTE_SIDE, PALETTE_SIDE, false, Image.FORMAT_RGBA8)
var colour_texture := ImageTexture.create_from_image(colours)
var finish_texture := ImageTexture.create_from_image(finishes)
var palette_materials := {}


func track(lists: Array, hidden_by_distance: Dictionary) -> void:
	fleets = lists
	culled = hidden_by_distance
	_refresh_vehicles()


func _refresh_vehicles() -> void:
	var total := 0
	for list: Array in fleets:
		total += list.size()
	if total == vehicles.size():
		return
	vehicles.clear()
	for list: Array in fleets:
		vehicles.append_array(list)
	for car in vehicles:
		if not records.has(car):
			records[car] = {"stand_in": null, "signature": 0, "parts": [], "builds": 0, "recheck": true}


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return
	_follow(camera.global_position)
	if not job.is_empty():
		_advance()
		return
	_refresh_vehicles()
	wait -= delta
	_choose(camera.global_position, wait <= 0.0)
	if wait <= 0.0:
		wait = CHECK_INTERVAL


func _exit_tree() -> void:
	if job.get("waiting", false):
		# Let the queued read finish while its data is alive.
		RenderingServer.force_sync()
	if job.has("task"):
		job.task.wait_to_finish()
	job = {}


## Close vehicles keep their original parts and defer their recheck until they recede.
func settled() -> bool:
	var camera := get_viewport().get_camera_3d()
	if not camera or not job.is_empty():
		return false
	_refresh_vehicles()
	return _nearest_pending(camera.global_position) == null


func _usable(car: Node3D) -> bool:
	return is_instance_valid(car) and car.is_visible_in_tree() and not culled.has(car) \
			and records[car].builds <= MAXIMUM_BUILDS


func _follow(eye: Vector3) -> void:
	for car in vehicles:
		if not is_instance_valid(car):
			continue
		var record: Dictionary = records[car]
		if eye.distance_squared_to(car.global_position) < NEAR_DISTANCE * NEAR_DISTANCE:
			record.recheck = true
		var stand_in: MeshInstance3D = record.stand_in
		if not stand_in:
			continue
		var shown := car.is_visible_in_tree() and not culled.has(car)
		if stand_in.visible != shown:
			stand_in.visible = shown
		if stand_in.global_transform != car.global_transform:
			stand_in.global_transform = car.global_transform


func _nearest_pending(eye: Vector3) -> Node3D:
	var chosen: Node3D
	var nearest := INF
	for car in vehicles:
		if not is_instance_valid(car) or not records[car].recheck or not _usable(car):
			continue
		var distance := eye.distance_squared_to(car.global_position)
		if distance >= NEAR_DISTANCE * NEAR_DISTANCE and distance < nearest:
			nearest = distance
			chosen = car
	return chosen


func _choose(eye: Vector3, routine: bool) -> void:
	var chosen := _nearest_pending(eye)
	var waiting := chosen != null
	if not chosen and routine and not vehicles.is_empty():
		turn = (turn + 1) % vehicles.size()
		if _usable(vehicles[turn]):
			chosen = vehicles[turn]
	if chosen:
		job = {"stage": "scan", "car": chosen, "nodes": [chosen], "budget": STEP_USEC if waiting else CHECK_USEC,
			"cursor": 0, "parts": [], "items": [], "signature": 0, "inverse": chosen.global_transform.affine_inverse()}


func _advance() -> void:
	if not is_instance_valid(job.car):
		if not job.has("task"):
			job = {}
			return
	match job.stage:
		"scan": _scan()
		"read": _read()
		"fetch": _request_meshes()
		"merge":
			if not job.task.is_alive():
				job.task.wait_to_finish()
				job.erase("task")
				if is_instance_valid(job.car):
					_show_stand_in()
				else:
					job = {}


## List the parts to merge and compare them with the last build.
func _scan() -> void:
	var started := Time.get_ticks_usec()
	while job.cursor < job.nodes.size():
		var node: Variant = job.nodes[job.cursor]
		job.cursor += 1
		if not is_instance_valid(node):
			continue
		# Hidden branches cannot hold visible parts.
		if node is Node3D and not node.visible:
			continue
		job.nodes.append_array(node.get_children())
		if node is MeshInstance3D and _eligible(node):
			var part: MeshInstance3D = node
			var pose: Transform3D = job.inverse * part.global_transform
			job.parts.append(part)
			for surface in part.mesh.get_surface_count():
				var material := part.get_active_material(surface) as BaseMaterial3D
				job.items.append({"mesh": part.mesh, "surface": surface, "pose": pose, "material": material,
					"bias": part.lod_bias, "extent": (pose * part.mesh.get_aabb()).get_longest_axis_size()})
				job.signature = hash([job.signature, part.mesh.get_instance_id(), part.cast_shadow,
					(pose.origin * 500.0).round(), (pose.basis.x * 200.0).round(), (pose.basis.y * 200.0).round(),
					material.get_instance_id(), material.albedo_color.to_rgba32(), material.metallic, material.roughness])
		if Time.get_ticks_usec() - started > job.budget:
			return
	var record: Dictionary = records[job.car]
	record.recheck = false
	if job.signature == record.signature:
		job = {}
		return
	_drop(record)
	record.signature = job.signature
	if job.parts.size() < MINIMUM_PARTS:
		job = {}
		return
	record.builds += 1
	if record.builds > MAXIMUM_BUILDS:
		job = {}
		return
	job.stage = "read"
	job.cursor = 0
	job.data = {}
	job.groups = {}
	job.finishes = {}


## Group the materials on the main thread before queuing geometry reads.
func _read() -> void:
	var started := Time.get_ticks_usec()
	while job.cursor < job.items.size():
		var item: Dictionary = job.items[job.cursor]
		job.cursor += 1
		# Group each surface within the same frame budget as its mesh read.
		# Rechecks that found no changes never need to classify materials.
		var material: BaseMaterial3D = item.material
		if not job.finishes.has(material):
			var uv := _palette_uv(material) if _plain(material) else Vector2(-1, -1)
			var target := material
			if uv.x >= 0.0:
				target = _palette_material(material.cull_mode, material.metallic_specular)
			if not job.groups.has(target):
				job.groups[target] = {"material": target, "textured": uv.x < 0.0, "items": [],
						"tangents": uv.x < 0.0 and (target.normal_enabled or target.anisotropy_enabled),
						"colors": uv.x < 0.0 and target.vertex_color_use_as_albedo}
			job.finishes[material] = {"uv": uv, "items": job.groups[target].items}
		# Keep palette and surface order, but never read parts omitted at every level.
		if item.extent >= ERRORS[0]:
			var key := [item.mesh, item.surface]
			if not job.data.has(key):
				job.data[key] = {"mesh": item.mesh, "surface": item.surface, "picked": {}}
			item.source = job.data[key]
			var finish: Dictionary = job.finishes[material]
			item.uv = finish.uv
			finish.items.append(item)
		if Time.get_ticks_usec() - started > STEP_USEC:
			return
	job.groups = job.groups.values()
	job.stage = "fetch"
	job.sources = job.data.values()
	# Shared with the render thread, which alone writes it until it posts the gate.
	job.progress = [0]
	job.gate = Semaphore.new()
	job.waiting = false


## Let the render thread read the meshes, a little per frame. A read from any other thread
## waits for the renderer. From a pool task that froze the game when the renderer was itself
## waiting for a free worker, and from the main thread it stalls every frame.
func _request_meshes() -> void:
	if job.waiting:
		if not job.gate.try_wait():
			return
		job.waiting = false
	if job.progress[0] < job.sources.size():
		job.waiting = true
		RenderingServer.call_on_render_thread(_fetch_batch.bind(job.sources, job.progress, job.gate))
		return
	job.stage = "merge"
	job.mesh = ArrayMesh.new()
	# A thread of its own leaves the worker pool free for the renderer.
	job.task = Thread.new()
	if job.task.start(_merge.bind(job.groups, job.mesh), Thread.PRIORITY_LOW) != OK:
		job.erase("task")
		records[job.car].signature = 0
		job = {}


static func _fetch(source: Dictionary) -> void:
	var mesh: Mesh = source.mesh
	var data: Dictionary = {}
	if mesh is ArrayMesh and _combined_read:
		data = RenderingServer.call(&"mesh_surface_get_arrays_with_lods", mesh.get_rid(), source.surface)
		source.arrays = data.arrays
	else:
		if mesh is ArrayMesh:
			data = RenderingServer.mesh_get_surface(mesh.get_rid(), source.surface)
		source.arrays = mesh.surface_get_arrays(source.surface)
	source.lods = data.get("lods", [])
	source.wide = int(data.get("vertex_count", 0)) > 65536


static func _fetch_batch(sources: Array, progress: Array, gate: Semaphore) -> void:
	var started := Time.get_ticks_usec()
	var next: int = progress[0]
	while next < sources.size():
		_fetch(sources[next])
		next += 1
		if Time.get_ticks_usec() - started > STEP_USEC:
			break
	progress[0] = next
	gate.post()


## Runs on its own thread and reads nothing from the renderer.
static func _merge(groups: Array, mesh: ArrayMesh) -> void:
	for group: Dictionary in groups:
		_merge_group(group)
		if not group.arrays.is_empty():
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, group.arrays, [], group.lods, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			mesh.surface_set_material(mesh.get_surface_count() - 1, group.material)
		group.clear()


func _show_stand_in() -> void:
	if palette_dirty:
		palette_dirty = false
		colour_texture.update(colours)
		finish_texture.update(finishes)
	var record: Dictionary = records[job.car]
	if job.mesh.get_surface_count():
		var stand_in := MeshInstance3D.new()
		stand_in.name = "Distant vehicle"
		stand_in.mesh = job.mesh
		stand_in.visibility_range_begin = FAR_DISTANCE
		stand_in.visibility_range_begin_margin = 1.0
		add_child(stand_in)
		stand_in.global_transform = job.car.global_transform
		record.stand_in = stand_in
		record.parts = job.parts
		for part: Variant in job.parts:
			if is_instance_valid(part):
				RenderingServer.instance_set_visibility_parent(part.get_instance(), stand_in.get_instance())
	job = {}


func _drop(record: Dictionary) -> void:
	if not record.stand_in:
		return
	for part: Variant in record.parts:
		if is_instance_valid(part):
			RenderingServer.instance_set_visibility_parent(part.get_instance(), RID())
	record.parts = []
	record.stand_in.queue_free()
	record.stand_in = null


static func _eligible(part: MeshInstance3D) -> bool:
	if not part.is_visible_in_tree() or part.layers != 1 or not part.mesh or part.skin:
		return false
	if part.material_overlay or part.transparency > 0.0 or not part.visibility_parent.is_empty():
		return false
	if part.visibility_range_begin != 0.0 or part.visibility_range_end != 0.0 \
			or (part.mesh is ArrayMesh and part.mesh.get_blend_shape_count()):
		return false
	if part.cast_shadow not in [GeometryInstance3D.SHADOW_CASTING_SETTING_ON, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF]:
		return false
	for surface in part.mesh.get_surface_count():
		if part.mesh is ArrayMesh and part.mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
			return false
		var material := part.get_active_material(surface) as BaseMaterial3D
		if not material or material.transparency or material.next_pass or material.render_priority:
			return false
		if material.grow or material.billboard_mode or material.heightmap_enabled:
			return false
		# A triplanar finish shifts slightly in the merged mesh. Its grain is below a pixel here.
		if material.detail_enabled and material.detail_uv_layer == BaseMaterial3D.DETAIL_UV_2 and not material.uv2_triplanar:
			return false
	return true


static func _plain(material: BaseMaterial3D) -> bool:
	if material.emission_enabled or material.vertex_color_use_as_albedo or material.clearcoat_enabled \
			or material.rim_enabled or material.anisotropy_enabled or material.backlight_enabled \
			or material.subsurf_scatter_enabled or material.refraction_enabled or material.normal_enabled \
			or material.uv1_triplanar or material.detail_enabled:
		return false
	if material.shading_mode != BaseMaterial3D.SHADING_MODE_PER_PIXEL or material.diffuse_mode or material.specular_mode:
		return false
	for slot in [BaseMaterial3D.TEXTURE_ALBEDO, BaseMaterial3D.TEXTURE_METALLIC, BaseMaterial3D.TEXTURE_ROUGHNESS,
			BaseMaterial3D.TEXTURE_AMBIENT_OCCLUSION]:
		if material.get_texture(slot):
			return false
	return true


func _palette_uv(material: BaseMaterial3D) -> Vector2:
	var finish := Color(0, material.roughness, material.metallic)
	var key := "%s %s" % [material.albedo_color.to_html(false), finish.to_html(false)]
	if not palette_index.has(key):
		var next := palette_index.size()
		if next >= PALETTE_SIDE * PALETTE_SIDE:
			return Vector2(-1, -1)
		palette_index[key] = next
		palette_dirty = true
		colours.set_pixel(next % PALETTE_SIDE, next / PALETTE_SIDE, Color(material.albedo_color, 1))
		finishes.set_pixel(next % PALETTE_SIDE, next / PALETTE_SIDE, finish)
	var index: int = palette_index[key]
	return (Vector2(index % PALETTE_SIDE, index / PALETTE_SIDE) + Vector2(.5, .5)) / PALETTE_SIDE


func _palette_material(cull: BaseMaterial3D.CullMode, specular: float) -> StandardMaterial3D:
	var key := "%d %.2f" % [cull, specular]
	if not palette_materials.has(key):
		var material := StandardMaterial3D.new()
		material.resource_name = "Distant fleet palette"
		material.cull_mode = cull
		material.metallic_specular = specular
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		material.albedo_texture = colour_texture
		material.metallic = 1.0
		material.metallic_texture = finish_texture
		material.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		material.roughness = 1.0
		material.roughness_texture = finish_texture
		material.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		palette_materials[key] = material
	return palette_materials[key]


## The coarsest native level within the error limit, or the full surface.
static func _pick(source: Dictionary, limit: float) -> PackedInt32Array:
	var chosen := -1
	for i in source.lods.size():
		if source.lods[i].edge_length <= limit:
			chosen = i
	if not source.picked.has(chosen):
		if chosen < 0:
			var indices: Variant = source.arrays[Mesh.ARRAY_INDEX]
			if indices == null or indices.is_empty():
				indices = PackedInt32Array(range(source.arrays[Mesh.ARRAY_VERTEX].size()))
			source.picked[chosen] = indices
		else:
			var bytes: PackedByteArray = source.lods[chosen].index_data
			if source.wide:
				source.picked[chosen] = bytes.to_int32_array()
			else:
				var indices := PackedInt32Array()
				indices.resize(bytes.size() / 2)
				for i in indices.size():
					indices[i] = bytes.decode_u16(i * 2)
				source.picked[chosen] = indices
	return source.picked[chosen]


static func _merge_group(group: Dictionary) -> void:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var tangents := PackedFloat32Array()
	var levels: Array[PackedInt32Array] = []
	for limit in ERRORS:
		levels.append(PackedInt32Array())
	for item: Dictionary in group.items:
		var arrays: Array = item.source.arrays
		var pose: Transform3D = item.pose
		var stretch := pose.basis.get_scale().abs()
		var scale: float = maxf(stretch[stretch.max_axis_index()] * item.bias, .000001)
		var mirrored := pose.basis.determinant() < 0.0
		var source_vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var source_normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		# Keep only the vertices that an accepted level uses.
		var remap := PackedInt32Array()
		remap.resize(source_vertices.size())
		remap.fill(-1)
		var used := PackedInt32Array()
		var first := vertices.size()
		var previous := PackedInt32Array()
		var target := PackedInt32Array()
		for level in ERRORS.size():
			# Leaving out a part smaller than the limit is within the same error.
			if item.extent < ERRORS[level]:
				break
			var choice := _pick(item.source, ERRORS[level] / scale)
			# Consecutive limits often select the same native triangles. Their
			# vertex offsets and winding are fixed for the duration of this part.
			if choice == previous:
				levels[level].append_array(target)
				continue
			previous = choice
			target.resize(choice.size())
			for i in choice.size():
				var index := choice[i]
				if remap[index] < 0:
					remap[index] = first + used.size()
					used.append(index)
				target[i] = remap[index]
			if mirrored:
				for i in range(0, target.size(), 3):
					var swapped := target[i + 1]
					target[i + 1] = target[i + 2]
					target[i + 2] = swapped
			levels[level].append_array(target)
		var points := PackedVector3Array()
		var directions := PackedVector3Array()
		var coordinates := PackedVector2Array()
		points.resize(used.size())
		directions.resize(used.size())
		coordinates.resize(used.size())
		for i in used.size():
			points[i] = source_vertices[used[i]]
			directions[i] = source_normals[used[i]]
		vertices.append_array(pose * points)
		normals.append_array(Transform3D(pose.basis.inverse().transposed(), Vector3.ZERO) * directions)
		if not group.textured:
			coordinates.fill(item.uv)
		elif arrays[Mesh.ARRAY_TEX_UV] != null:
			var source_uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
			for i in used.size():
				coordinates[i] = source_uvs[used[i]]
		uvs.append_array(coordinates)
		if group.colors:
			var source_colors: Variant = arrays[Mesh.ARRAY_COLOR]
			for index in used:
				colors.append(source_colors[index] if source_colors != null else Color.WHITE)
		if group.tangents:
			var source_tangents: Variant = arrays[Mesh.ARRAY_TANGENT]
			for index in used:
				var tangent := Vector3.RIGHT
				var handed := 1.0
				if source_tangents != null:
					tangent = (pose.basis * Vector3(source_tangents[index * 4], source_tangents[index * 4 + 1],
						source_tangents[index * 4 + 2])).normalized()
					handed = source_tangents[index * 4 + 3]
				tangents.append_array([tangent.x, tangent.y, tangent.z, -handed if mirrored else handed])
	group.arrays = []
	group.lods = {}
	if levels[0].is_empty():
		return
	for i in normals.size():
		var normal := normals[i].normalized()
		normals[i] = normal
		if group.tangents:
			# The compressed format stores both directions together and needs a right angle.
			var tangent := Vector3(tangents[i * 4], tangents[i * 4 + 1], tangents[i * 4 + 2])
			tangent -= normal * normal.dot(tangent)
			if tangent.length_squared() < .0001:
				tangent = normal.cross(Vector3.UP if absf(normal.y) < .9 else Vector3.RIGHT)
			tangent = tangent.normalized()
			tangents[i * 4] = tangent.x
			tangents[i * 4 + 1] = tangent.y
			tangents[i * 4 + 2] = tangent.z
	var result := []
	result.resize(Mesh.ARRAY_MAX)
	result[Mesh.ARRAY_VERTEX] = vertices
	result[Mesh.ARRAY_NORMAL] = normals
	result[Mesh.ARRAY_TEX_UV] = uvs
	result[Mesh.ARRAY_INDEX] = levels[0]
	if group.colors:
		result[Mesh.ARRAY_COLOR] = colors
	if group.tangents:
		result[Mesh.ARRAY_TANGENT] = tangents
	var kept := levels[0].size()
	for level in range(1, ERRORS.size()):
		if levels[level].is_empty():
			# A level needs at least one triangle.
			levels[level] = levels[level - 1].slice(0, 3)
		if levels[level].size() < kept * .92:
			group.lods[ERRORS[level]] = levels[level]
			kept = levels[level].size()
	group.arrays = result
