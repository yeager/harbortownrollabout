extends Node3D
## Road names come from the same network that supplies the navigation arrows.

const INK := Color("#172d42")
const ENAMEL := Color("#eef3ee")
const METAL := Color("#677781")

var entries: Array[Dictionary] = []
var city: Node3D
var street_panel: BoxMesh
var street_post: ArrayMesh
const MAIN_HEIGHT := 2.76
const CROSS_HEIGHT := 2.45
const DEFAULT_PLAQUE_WIDTH := 1.43

var address_labels: Dictionary[Label3D, Dictionary] = {}

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		for label in address_labels:
			_update_address_label(label, address_labels[label])

func address_caption(street: String, number: int) -> String:
	return tr("{number} {street}").format({"street": tr(street), "number": number})

func register(at: Vector3, frontage: Vector2, horizontal: bool, post := false, fixed_number := 0, plaque_width := DEFAULT_PLAQUE_WIDTH) -> void:
	var side := signf(at.z - frontage.y if horizontal else at.x - frontage.x)
	var parity := int(side > 0) if horizontal else int(side < 0)
	entries.append({
		"at": at, "frontage": frontage, "horizontal": horizontal,
		"side": side, "parity": parity, "post": post, "number": fixed_number,
		"plaque_width": plaque_width,
	})

func build(town: Node3D) -> void:
	city = town
	name = "StreetAddresses"
	city.add_child(self)
	_build_corners()
	var streets := {}
	for lot in entries:
		var street: String = city.navigator.street_name(lot.frontage, lot.horizontal)
		lot.street = street
		if not streets.has(street):
			streets[street] = []
		streets[street].append(lot)
	for street in streets:
		var lots: Array = streets[street]
		lots.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return a.frontage.x < b.frontage.x if a.horizontal else a.frontage.y < b.frontage.y)
		var reserved := {}
		for lot in lots:
			if lot.number > 0:
				reserved[lot.number] = true
		var next := [2, 1]
		for lot in lots:
			var number: int = lot.number
			var parity: int = lot.parity
			if number == 0:
				number = next[parity]
				while reserved.has(number):
					number += 2
				lot.number = number
			next[parity] = maxi(next[parity], number + 2)
			_address_plate(lot)

func _build_corners() -> void:
	var routes = city.navigator
	for id: int in routes.graph.get_point_ids():
		var center: Vector2 = routes.graph.get_point_position(id)
		var directions := {}
		for connected: int in routes.graph.get_point_connections(id):
			var destination: Vector2 = routes.graph.get_point_position(connected)
			if routes.is_private_access_edge(center, destination):
				continue
			var along := destination - center
			var direction := along.sign()
			var nearby := center + direction
			directions[direction] = routes.street_name(nearby, direction.x != 0)
		for dx in [-1, 1]:
			for dz in [-1, 1]:
				var east_west := Vector2(dx, 0)
				var north_south := Vector2(0, dz)
				if directions.has(east_west) and directions.has(north_south):
					_corner(center, Vector2(dx, dz), directions[east_west], directions[north_south])

func _corner(center: Vector2, quadrant: Vector2, avenue: String, side_street: String) -> void:
	var position_2d := center + quadrant * Vector2(7.9, 7.9)
	if center.x <= city.tram.EAST:
		# Tram corridors have a wider carriageway and pavement than residential streets.
		var tram_side_street: bool = center.x in [city.tram.WEST, city.tram.EAST]
		var block_x := center.x + quadrant.x
		var tram_avenue: bool = center.y != 0.0 and block_x > city.tram.WEST and block_x < city.tram.EAST
		position_2d = center + quadrant * Vector2(11.5 if tram_side_street else 7.9, 11.5 if tram_avenue else 7.9)
	# Keep the Lindgatan blades clear of the pedestrian signal when approaching the tram crossing.
	if center == Vector2(city.tram.WEST, 0):
		if quadrant == Vector2(-1, -1):
			position_2d = center + Vector2(-12.7, -7.8)
		elif quadrant == Vector2(-1, 1):
			position_2d = center + Vector2(-11.5, 7.8)
		elif quadrant == Vector2(1, -1):
			position_2d = center + Vector2(11.5, -9.0)
		else:
			# Keep both blades on the verge west of the bakery approach.
			position_2d = center + Vector2(11.6, 9.35)
	elif center.is_zero_approx():
		# Use gaps between the signals, tree crowns and nearby facades.
		if quadrant == Vector2(-1, 1):
			# The narrow grass strip sits between the fire station apron and the sidewalk.
			position_2d = Vector2(-7.48, 9.3)
		elif quadrant == Vector2(1, -1):
			position_2d = Vector2(8.4, -8.1)
		elif quadrant == Vector2(1, 1):
			position_2d = Vector2(8.0, 9.3)
	elif center == Vector2(48, -48) and quadrant == Vector2(-1, 1):
		# Grass between the east workshop driveway and the Parkgatan sidewalk.
		position_2d = Vector2(42.15, -40.05)
	elif center == Vector2(102, -48) and quadrant == Vector2(1, 1):
		position_2d = Vector2(109.9, -41.90)
	elif center == Vector2(102, 60) and quadrant == Vector2(1, -1):
		position_2d = Vector2(123.0, city.SOUTH_QUAY_WALK_EDGE - .35)
	var base: float = city._surface_height(position_2d.x, position_2d.y)
	var inside_x: bool = (center.x == city.tram.WEST and quadrant.x > 0) or (center.x == city.tram.EAST and quadrant.x < 0)
	var inside_z: bool = (center.y == city.tram.NORTH and quadrant.y > 0) or (center.y == city.tram.SOUTH and quadrant.y < 0)
	if inside_x and inside_z:
		var radius: float = city.tram.RADIUS - city.TRAM_AVENUE_HALF - .40
		var arc_center: Vector2 = center + quadrant * city.tram.RADIUS
		var radial := Vector2(quadrant.x * .35, quadrant.y * .936).normalized()
		position_2d = arc_center - radial * radius
		base = city.tram.CURVED_WALK_TOP
	var at := Vector3(position_2d.x, base, position_2d.y)
	var post := Node3D.new()
	post.name = "StreetCorner"
	post.add_to_group("town_street_corners")
	post.set_meta("junction", center)
	post.set_meta("quadrant", quadrant)
	add_child(post, true)
	post.position = at
	if not street_post:
		street_post = _post_mesh()
	var shaft := MeshInstance3D.new()
	shaft.name = "Galvanized post"
	shaft.mesh = street_post
	shaft.visibility_range_end = 60
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	post.add_child(shaft)
	var bounds := AABB(at - Vector3(.036, 2.0, .036), Vector3(.072, 4.87, .072))
	city.roadside_solids.append(bounds)
	city.street_signals.breakable_furniture.append({"mast": post, "bounds": bounds})
	_blade(post, avenue, Vector3(quadrant.x*.94,MAIN_HEIGHT,0), 0.0)
	_blade(post, side_street, Vector3(0,CROSS_HEIGHT,quadrant.y*.94), PI*.5)

func _post_mesh() -> ArrayMesh:
	# Height and radius in metres. Both sleeves reach into the blank blade margins.
	var profile := PackedVector2Array([Vector2(0, .036)])
	var distant := PackedInt32Array([0])
	for height in [CROSS_HEIGHT, MAIN_HEIGHT]:
		var start := profile.size()
		for section in [Vector2(-.076, .036), Vector2(-.070, .067),
				Vector2(-.064, .071), Vector2(-.052, .071), Vector2(-.048, .065),
				Vector2(.048, .065), Vector2(.052, .071), Vector2(.064, .071),
				Vector2(.070, .067), Vector2(.076, .036)]:
			profile.append(section + Vector2(height, 0))
		distant.append_array([start, start + 1, start + 8, start + 9])
	profile.append_array([Vector2(2.846, .036), Vector2(2.848, .043),
			Vector2(2.860, .043), Vector2(2.867, .033), Vector2(2.870, .018)])
	distant.append_array([profile.size() - 3, profile.size() - 1])

	const SIDES := 16
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uv := PackedVector2Array()
	for i in profile.size():
		var slope := (profile[mini(i + 1, profile.size() - 1)] - profile[maxi(0, i - 1)]).normalized()
		if is_equal_approx(profile[i].y, .036):
			slope = Vector2.RIGHT
		for j in SIDES + 1:
			var u := float(j) / SIDES
			var radial := Vector3.RIGHT.rotated(Vector3.DOWN, TAU * u)
			vertices.append(radial * profile[i].y + Vector3.UP * profile[i].x)
			normals.append(radial * slope.x - Vector3.UP * slope.y)
			uv.append(Vector2(u, profile[i].x * 4))
	for end in [0, profile.size() - 1]:
		vertices.append(Vector3.UP * profile[end].x)
		normals.append(Vector3.DOWN if end == 0 else Vector3.UP)
		uv.append(Vector2(.5, profile[end].x * 4))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = _post_indices(range(profile.size()), SIDES, 1)
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {
		.018: _post_indices(distant, SIDES, 2)
	})
	var zinc := StandardMaterial3D.new()
	zinc.albedo_texture = preload("res://art/surfaces/mooring_zinc_albedo.png")
	zinc.roughness_texture = preload("res://art/surfaces/mooring_zinc_roughness.png")
	zinc.metallic = .67
	mesh.surface_set_material(0, zinc)
	return mesh

func _post_indices(rings: PackedInt32Array, sides: int, step: int) -> PackedInt32Array:
	var indices := PackedInt32Array()
	var top := rings[-1] * (sides + 1)
	var base_center := top + sides + 1
	for j in range(0, sides, step):
		indices.append_array([base_center, j + step, j, base_center + 1, top + j, top + j + step])
		for i in rings.size() - 1:
			var a := rings[i] * (sides + 1) + j
			var b := rings[i + 1] * (sides + 1) + j
			indices.append_array([a, a + step, b, a + step, b + step, b])
	return indices

func _blade(post: Node3D, street: String, at: Vector3, yaw: float) -> void:
	var blade := Node3D.new()
	blade.set_meta("street", street)
	post.add_child(blade)
	blade.position = at
	blade.rotation.y = yaw
	if not street_panel:
		var finish := ShaderMaterial.new()
		finish.shader = preload("res://environment/street_blade.gdshader")
		finish.set_shader_parameter("ink", INK)
		finish.set_shader_parameter("enamel", ENAMEL)
		street_panel = BoxMesh.new()
		street_panel.size = Vector3(1.77,.24,.055)
		street_panel.material = finish
	var panel := MeshInstance3D.new()
	panel.name = "Street name panel"
	panel.mesh = street_panel
	panel.visibility_range_end = 60
	panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blade.add_child(panel)
	for side in [-1, 1]:
		_label(blade, street, Vector3(0,0,.032*side), 1.63, .0033, INK, PI if side < 0 else 0.0, 60)

func _address_plate(lot: Dictionary) -> void:
	var sign := Node3D.new()
	sign.name = "Address"
	sign.add_to_group("town_addresses")
	sign.set_meta("street", lot.street)
	sign.set_meta("number", lot.number)
	sign.set_meta("frontage", lot.frontage)
	add_child(sign, true)
	sign.position = lot.at
	sign.rotation.y = (PI if lot.side > 0 else 0.0) if lot.horizontal else -lot.side * PI * .5
	if lot.post:
		_box(sign, Vector3(.08,1.36,.08), Vector3(0, -.68, -.06), METAL, 42)
	_box(sign, Vector3(lot.plaque_width,.36,.042), Vector3.ZERO, INK, 42)
	var label := _label(sign, "", Vector3(0,0,.026), lot.plaque_width - .09, .003, ENAMEL, 0.0, 42)
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	address_labels[label] = lot
	_update_address_label(label, lot)

func _update_address_label(label: Label3D, lot: Dictionary) -> void:
	label.text = address_caption(lot.street, lot.number)
	city._fit_world_sign(label)

func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color, distance: float) -> void:
	var mesh: MeshInstance3D = city._make_box("Enamel fitting", size, at, color, false, parent)
	mesh.visibility_range_end = distance
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _label(parent: Node3D, words: String, at: Vector3, width: float, pixel: float, color: Color, yaw: float, distance: float) -> Label3D:
	var label: Label3D = city._station_sign(words, at, pixel, color, yaw, parent)
	label.double_sided = false
	label.visibility_range_end = distance
	city._size_world_sign(label, width)
	return label
