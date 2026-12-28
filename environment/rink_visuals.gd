extends RefCounted
## Imported rink, bounded texture uploads and moving gate collision bounds.
const Navigation := preload("res://environment/rink_navigation.gd")
const ICE_DETAIL := preload("res://environment/rink_ice_detail.png")
var owner: Node3D
var city: Node3D
var model: Node3D
var gates: Array[Node3D] = []
var gate_bounds: Array[int] = []
var obstacle_bounds: Array[int] = []
var texture: ImageTexture
var uploaded_revision := -1
var upload_elapsed := 0.0
var markings: MeshInstance3D
var ice_surface: ShaderMaterial
var ice_finishes: Array[ShaderMaterial] = []
var lenses: StandardMaterial3D

func _build_lights() -> void:
	var glass := model.find_child("Floodlight lenses", true, false) as MeshInstance3D
	lenses = glass.get_active_material(0).duplicate()
	lenses.emission_enabled = true
	lenses.emission = Color("#e8f4ff")
	glass.material_override = lenses
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for mount: Node3D in model.find_children("Floodlight aim*", "Node3D", true, false):
		add_bound(AABB(Vector3(mount.position.x - .26, 0, mount.position.z - .26),
			Vector3(.52, mount.position.y, .52)))
	update_lights(city.last_night)

func update_lights(night: float) -> void:
	if not lenses:
		return
	var level := smoothstep(.18, .86, night)
	lenses.emission_energy_multiplier = level * 4.0
	for surface in ice_finishes:
		surface.set_shader_parameter("floodlight", level)

func build(rink: Node3D) -> void:
	owner = rink
	city = owner.city
	model = preload("res://environment/hockey_rink.glb").instantiate()
	owner.add_child(model)
	for rectangle: Rect2 in [Navigation.APRON, Rect2(45, 11, 4, 10.2), Rect2(45, 21.2, 8, 2.6)]:
		var centre := rectangle.get_center()
		var surface: MeshInstance3D = city._make_driving_surface("Rink service paving",
			Vector3(rectangle.size.x, .18, rectangle.size.y), Vector3(centre.x, -.09, centre.y),
			Color("#a4a8a2"), true, owner)
		surface.material_override = city.sidewalk_finish
	for side: String in ["East", "West"]:
		var goal := model.find_child(side + " goal", true, false) as Node3D
		goal.position = (model.find_child(side + " goal storage", true, false) as Node3D).position
		obstacle_bounds.append(add_bound(_tight_bounds(goal)))
	_add_boards()
	for label: String in ["Service gate A", "Service gate B", "Skater gate"]:
		var gate := model.find_child(label, true, false) as Node3D
		gates.append(gate)
		gate_bounds.append(add_bound(_tight_bounds(gate)))
		obstacle_bounds.append(gate_bounds.back())
	texture = ImageTexture.create_from_image(owner.coverage.image())
	var ice := model.find_child("Rink ice", true, false) as MeshInstance3D
	ice_surface = ShaderMaterial.new()
	ice_surface.shader = preload("res://environment/rink_ice.gdshader")
	ice_surface.set_shader_parameter("coverage", texture)
	ice_surface.set_shader_parameter("ice_detail", ICE_DETAIL)
	ice_surface.set_shader_parameter("rink_origin", owner.global_position)
	ice_finishes.append(ice_surface)
	ice.material_override = ice_surface
	ice.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	markings = model.find_child("Hockey markings", true, false) as MeshInstance3D
	for index in markings.mesh.get_surface_count():
		var original := markings.get_active_material(index) as StandardMaterial3D
		var ink := ShaderMaterial.new()
		ink.shader = preload("res://environment/rink_markings.gdshader")
		ink.set_shader_parameter("coverage", texture)
		ink.set_shader_parameter("ice_detail", ICE_DETAIL)
		ink.set_shader_parameter("rink_origin", owner.global_position)
		ink.set_shader_parameter("line_color", original.albedo_color)
		ice_finishes.append(ink)
		markings.set_surface_override_material(index, ink)
	markings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_build_lights()
	upload(true)

func add_bound(local: AABB) -> int:
	var index: int = city.building_bounds.size()
	city.building_bounds.append(owner.global_transform * local)
	return index

func _tight_bounds(node: Node3D) -> AABB:
	# Global _model_bounds takes (actor, model) and includes the actor origin.
	# These obstacles need only their own meshes in rink-local coordinates.
	var bounds := AABB()
	var first := true
	var parts: Array[Node] = node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		parts.push_front(node)
	var inverse := owner.global_transform.affine_inverse()
	for part: MeshInstance3D in parts:
		if part.mesh == null:
			continue
		var current: AABB = (inverse * part.global_transform) * part.get_aabb()
		bounds = current if first else bounds.merge(current)
		first = false
	assert(not first, "Rink obstacle has no mesh geometry")
	return bounds

func _add_boards() -> void:
	# The combined boards also contain flat apron guides. Register upright
	# triangles only, keeping the real gate openings and rink interior clear.
	var boards := model.find_child("Dasher boards", true, false) as MeshInstance3D
	var points := boards.mesh.get_faces()
	var pose := owner.global_transform.affine_inverse() * boards.global_transform
	for index in range(0, points.size(), 3):
		var bounds := AABB(pose * points[index], Vector3.ZERO)
		bounds = bounds.expand(pose * points[index + 1]).expand(pose * points[index + 2])
		if bounds.size.y > .5 and bounds.position.y < 1.0:
			add_bound(bounds.grow(.004))

func service_open() -> bool:
	return gates[0].rotation.y >= PI * .499 and gates[1].rotation.y <= -PI * .499

func pose_gates(service: bool, public: bool, delta: float) -> void:
	for index in gates.size():
		var open := service if index < 2 else public
		var target := (PI * .5 * (-1 if index == 1 else 1)) if open else 0.0
		if not is_equal_approx(gates[index].rotation.y, target):
			gates[index].rotation.y = move_toward(gates[index].rotation.y, target, delta * PI)
			city.replace_building_bound(gate_bounds[index], owner.global_transform * _tight_bounds(gates[index]))

func upload(force := false) -> void:
	if texture != null and uploaded_revision != owner.coverage.revision and (force or upload_elapsed >= .1):
		texture.update(owner.coverage.image())
		# Keep both passes in step with the throttled coverage texture.
		var has_ice: bool = owner.coverage.covered_count > 0
		if uploaded_revision < 0 or markings.visible != has_ice:
			markings.visible = has_ice
			ice_surface.set_shader_parameter("has_ice", has_ice)
		uploaded_revision = owner.coverage.revision
		upload_elapsed = 0.0
