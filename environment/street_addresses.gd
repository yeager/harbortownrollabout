extends Node3D
## Road names come from the same network that supplies the navigation arrows.

const INK := Color("#172d42")
const ENAMEL := Color("#eef3ee")
const METAL := Color("#677781")

var entries: Array[Dictionary] = []
var city: Node3D
var street_panel: BoxMesh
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
	_box(post, Vector3(.072,2.87,.072), Vector3.UP*1.435, METAL, 60)
	var bounds := AABB(at - Vector3(.036, 2.0, .036), Vector3(.072, 4.87, .072))
	city.roadside_solids.append(bounds)
	city.street_signals.breakable_furniture.append({"mast": post, "bounds": bounds})
	_blade(post, avenue, Vector3(quadrant.x*.94,2.76,0), 0.0)
	_blade(post, side_street, Vector3(0,2.45,quadrant.y*.94), PI*.5)

func _blade(post: Node3D, street: String, at: Vector3, yaw: float) -> void:
	# The end clamp bridges the post and the blank margin of each blade.
	_box(post, Vector3(.15,.145,.15), Vector3(0,at.y,0), METAL, 60)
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
