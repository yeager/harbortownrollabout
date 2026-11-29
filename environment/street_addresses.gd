extends Node3D
## Road names come from the same network that supplies the navigation arrows.

const INK := Color("#172d42")
const ENAMEL := Color("#eef3ee")
const METAL := Color("#677781")

var entries: Array[Dictionary] = []
var city: Node3D
var address_labels: Dictionary[Label3D, Dictionary] = {}

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		for label in address_labels:
			_update_address_label(label, address_labels[label])

func address_caption(street: String, number: int) -> String:
	return tr("{number} {street}").format({"street": tr(street), "number": number})

func register(at: Vector3, frontage: Vector2, horizontal: bool, post := false, fixed_number := 0) -> void:
	var side := signf(at.z - frontage.y if horizontal else at.x - frontage.x)
	var parity := int(side > 0) if horizontal else int(side < 0)
	entries.append({
		"at": at, "frontage": frontage, "horizontal": horizontal,
		"side": side, "parity": parity, "post": post, "number": fixed_number,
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
			var along: Vector2 = routes.graph.get_point_position(connected) - center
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
	# Put each post on the inside edge of its pavement, clear of tram traffic.
	var wide_avenue := center.y in [-48.0,35.0] and center.x >= -420 and center.x <= -150
	var wide_side := center.x in [-420.0,-150.0]
	var position_2d := center + quadrant * Vector2(9.3 if wide_side else 6.3, 9.3 if wide_avenue else 6.3)
	var at := Vector3(position_2d.x, city._surface_height(position_2d.x, position_2d.y), position_2d.y)
	var post := Node3D.new()
	post.name = "StreetCorner"
	post.add_to_group("town_street_corners")
	post.set_meta("junction", center)
	post.set_meta("quadrant", quadrant)
	add_child(post, true)
	post.position = at
	_box(post, Vector3(.072,2.87,.072), Vector3.UP*1.435, METAL, 60)
	_blade(post, avenue, Vector3(-quadrant.x*.80,2.76,0), 0.0)
	_blade(post, side_street, Vector3(0,2.45,-quadrant.y*.80), PI*.5)

func _blade(post: Node3D, street: String, at: Vector3, yaw: float) -> void:
	var blade := Node3D.new()
	blade.set_meta("street", street)
	post.add_child(blade)
	blade.position = at
	blade.rotation.y = yaw
	_box(blade, Vector3(1.77,.24,.05), Vector3.ZERO, INK, 60)
	_box(blade, Vector3(1.72,.20,.055), Vector3.ZERO, ENAMEL, 60)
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
		_box(sign, Vector3(.08,1.36,.08), Vector3.DOWN*.68, METAL, 42)
	_box(sign, Vector3(1.43,.36,.042), Vector3.ZERO, INK, 42)
	var label := _label(sign, "", Vector3(0,0,.026), 1.34, .003, ENAMEL, 0.0, 42)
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
