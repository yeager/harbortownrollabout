extends Node3D

const LOCATION := Vector3(-468, 0, 55)
const MAP_STOP := Vector3(-479.75, 0, 38)
const LANE_OFFSET := 11.75
const LANE_WIDTH := 7.0
const REAR_LANE_Z := 11.75
const REAR_LANE_WIDTH := 8.0
const ORDER := Vector3(-LANE_OFFSET, 0, -.40)
const PICKUP := Vector3(-1, 0, 10.6)
const PRICE := 8
const DARK := Color("#263739")
const WOOD := Color("#a46943")
const TEAL := Color("#13635f")
const CREAM := Color("#fff0cb")
const PAINT := Color("#f0eee4")
const SIGN_LIGHT := Color("#ffad64")
const ORDER_READY := Color("#a9e9bd")
const ORDER_SENT := Color("#ffc067")
var city: Node3D
var opaque_shell: Array[MeshInstance3D] = []
var order_pending := false:
	set(value):
		var changed := order_pending != value
		order_pending = value
		if changed and pickup_sash:
			if sash_motion and sash_motion.is_valid():
				sash_motion.kill()
			sash_motion = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			var target := sash_open_x if value else sash_closed_x
			sash_motion.tween_property(pickup_sash, "position:x", target, .42)
		if pickup_bag:
			pickup_bag.visible = value
		_update_order_indicator()
var order_indicator: StandardMaterial3D
var pickup_bag: Node3D
var pickup_sash: Node3D
var sash_closed_x: float
var sash_open_x: float
var sash_motion: Tween
var pickup_light: OmniLight3D
var menu_light: SpotLight3D
var rendered_night := INF
var sign_glow: StandardMaterial3D
var ad_glow: StandardMaterial3D
var burger_neon: Array[StandardMaterial3D] = []
var burger_light: OmniLight3D

func build(world: Node3D, road_edge_z: float) -> void:
	city = world
	name = "Dax restaurant"
	position = LOCATION
	var lane_front := road_edge_z - LOCATION.z
	var lane_back := REAR_LANE_Z + REAR_LANE_WIDTH * .5
	for x in [-LANE_OFFSET, LANE_OFFSET]:
		_asphalt(Vector2(LANE_WIDTH, lane_back - lane_front), Vector2(x, (lane_back + lane_front) * .5))
	_asphalt(Vector2(2 * LANE_OFFSET - LANE_WIDTH, REAR_LANE_WIDTH), Vector2(0, REAR_LANE_Z))
	_asphalt(Vector2(14.5, 11), Vector2(0, 21.25))
	for x in [-5.6, -2.8, 0.0, 2.8, 5.6]:
		_box("Parking division", Vector3(.09, .012, 4.8), Vector3(x, .019, 24.15), PAINT)
	for x in [-LANE_OFFSET, LANE_OFFSET]:
		for z in [-11.4, 4.0]:
			_arrow(Vector3(x, .024, z), PI if x < 0 else 0.0)
	_arrow(Vector3(5, .024, REAR_LANE_Z), -PI / 2)
	for stop in [ORDER, PICKUP]:
		var stripe := _box("Drive-through stop line", Vector3(4.5, .014, .22), stop + Vector3(0, .023, 0), PAINT)
		stripe.rotation.y = PI / 2 if stop == PICKUP else 0.0

	var terrace_front := lane_front + 2.8
	var terrace_back := -6.6
	var terrace: MeshInstance3D = city._make_driving_surface("Dax terrace", Vector3(16, .13, terrace_back - terrace_front),
		Vector3(0, -.018, (terrace_back + terrace_front) * .5), Color.WHITE, false, self)
	terrace.material_override = city.sidewalk_finish
	_box("Dining floor", Vector3(15.94, .22, 12.92), Vector3(0, .10, 0), CREAM)
	_box("Flat roof", Vector3(16.8, .38, 13.85), Vector3(0, 3.92, 0), DARK)
	opaque_shell.append(_box("Timber fascia", Vector3(16.05, .82, 13.05), Vector3(0, 3.47, 0), WOOD))
	_box("Roof parapet", Vector3(11.2, .52, 8), Vector3(1, 4.16, 1.2), DARK)
	sign_glow = city._material(SIGN_LIGHT, .5, true)
	ad_glow = city._material(Color("#963f2b"), .55, true)
	_fit_timber_fascia()
	_roof_signs()
	_roof_burger()
	for x in [-2.0, 4.0]:
		_box("Roof ventilation", Vector3(1.6, .45, 1.13), Vector3(x, 4.62, 2), Color("#6b7471"))
	for wall_x in [-7.92, 7.92]:
		opaque_shell.append(_box("Side wall", Vector3(.16, 3.18, 13), Vector3(wall_x, 1.68, 0), TEAL))
	for x in [-5.02, 4.03]:
		opaque_shell.append(_box("Kitchen rear wall", Vector3(6.0 if x < 0 else 7.95, 3.18, .16), Vector3(x, 1.68, 6.42), TEAL))
	opaque_shell.append(_box("Kitchen partition", Vector3(15.8, 3.12, .14), Vector3(0, 1.68, 2.2), Color("#d4b99b")))
	_box("Pickup counter", Vector3(2.17, .91, .67), Vector3(-1, .63, 6.35), WOOD)
	_box("Pickup header", Vector3(2.2, .76, .16), Vector3(-1, 2.88, 6.42), DARK)
	_box("Pickup canopy", Vector3(3.65, .19, 1.40), Vector3(-1, 2.56, 6.80), TEAL)
	_sign("2 · Pick up here", Vector3(-1, 2.83, 6.53), 2.0)
	_fit_pickup_window()
	for x in [-8, -6, -4, -2, 0, 2, 4, 6, 8]:
		_box("Window mullion", Vector3(.10, 3.20, .15), Vector3(x, 1.72, -6.48), DARK)
	for x in [-7, -5, -3, -1, 3, 5, 7]:
		_glass(Vector3(x, 1.78, -6.48), Vector3(1.90, 2.56, .055))
		_box("Timber window base", Vector3(1.9, .37, .13), Vector3(x, .32, -6.48), WOOD)
	_fit_entrance()
	_box("Dax sign panel", Vector3(3.8, .77, .20), Vector3(1, 3.49, -7.71), TEAL)
	_sign("Dax", Vector3(1, 3.50, -7.83), 3.45, PI)
	_sign("Dax", Vector3(-1, 3.48, 6.58), 2.4)
	var terrace_top := terrace.position.y + terrace.get_aabb().end.y
	for x in [-5.4, -2.7, 5.0]:
		_table(Vector3(x, terrace_top, -9.6), true)
	for x in [-5.4, -1.9, 3.65, 6.1]:
		_table(Vector3(x, .21, -4.5), false)
	_fit_terrace_edges()
	_fit_tray_return()
	_burger_ad()
	_order_station()
	_obstacle(Vector3(16, 4.1, 13), Vector3(0, 2.0, 0))
	for x in [-5.4, -2.7, 5.0]:
		_obstacle(Vector3(1.6, 1.0, 1.65), Vector3(x, .5, -9.6))

func _fit_tray_return() -> void:
	# A compact sorting cabinet sits beside the terrace wall, clear of the door.
	var at := Vector3(6.72, .21, -7.43)
	_box("Terrace tray return cabinet", Vector3(1.12, 1.08, .55),
		at + Vector3(0, .54, 0), DARK)
	for index in 3:
		var x := at.x + (index - 1) * .35
		_box("Tray return opening", Vector3(.29, .20, .018),
			Vector3(x, at.y + .72, at.z - .285), Color("#172626"))
		_box("Tray return sorting marker", Vector3(.20, .035, .022),
			Vector3(x, at.y + .89, at.z - .296),
			[Color("#e8c85b"), Color("#64b3a5"), Color("#df9472")][index])
	_box("Tray return ledge", Vector3(1.18, .056, .66),
		at + Vector3(0, 1.10, 0), WOOD)
	for index in 3:
		_box("Returned tray", Vector3(.42, .018, .29),
			at + Vector3(.31, 1.14 + index * .018, .06), TEAL)
	_obstacle(Vector3(1.14, 1.12, .58), at + Vector3(0, .55, 0))

func _fit_terrace_edges() -> void:
	for x in [-6.1, 5.7]:
		_box("Terrace planter", Vector3(2.65, .56, .64), Vector3(x, .33, -11.68), DARK)
		_box("Planter soil", Vector3(2.51, .045, .53), Vector3(x, .62, -11.68), Color("#513a2c"))
		for i in 6:
			var shrub_at := Vector3(x - 1.0 + .4 * i, .76 + .04 * (i % 2), -11.68)
			_ball("Terrace shrub", shrub_at, Vector3(.56, .47, .48), Color("#59814c").lightened(.045 * (i % 3)))
		_obstacle(Vector3(2.65, .62, .64), Vector3(x, .31, -11.68))

	for x in [-7.88, 7.88]:
		_glass(Vector3(x, .80, -9.25), Vector3(.045, 1.37, 3.82))
		for z in [-11.20, -9.25, -7.30]:
			_box("Windbreak post", Vector3(.086, 1.52, .086), Vector3(x, .81, z), DARK)
		_box("Windbreak rail", Vector3(.086, .064, 3.93), Vector3(x, 1.52, -9.25), DARK)
		_obstacle(Vector3(.13, 1.53, 3.93), Vector3(x, .79, -9.25))

func _fit_timber_fascia() -> void:
	var slat := BoxMesh.new()
	slat.size = Vector3(.16, .61, .045)
	slat.material = city._material(Color("#bc8258"), .88)
	slat.material.vertex_color_use_as_albedo = true
	var panels := MultiMesh.new()
	panels.mesh = slat
	panels.transform_format = MultiMesh.TRANSFORM_3D
	panels.use_colors = true
	panels.instance_count = 288
	var index := 0
	for side in [-1, 1]:
		for board in 80:
			panels.set_instance_transform(index, Transform3D(Basis.IDENTITY,
				Vector3(-7.90 + .20 * board, 3.41, side * 6.531)))
			panels.set_instance_color(index, Color.WHITE.lerp(Color("#d2b7a0"), (board * 7 % 11) / 16.0))
			index += 1
		for board in 64:
			panels.set_instance_transform(index, Transform3D(Basis(Vector3.UP, PI / 2),
				Vector3(side * 8.031, 3.41, -6.30 + .20 * board)))
			panels.set_instance_color(index, Color.WHITE.lerp(Color("#d2b7a0"), (board * 7 % 11) / 16.0))
			index += 1
	var cladding := MultiMeshInstance3D.new()
	cladding.name = "Vertical timber fascia boards"
	cladding.multimesh = panels
	add_child(cladding)

func _fit_entrance() -> void:
	var canopy := preload("res://environment/dax_entrance.glb").instantiate() as Node3D
	canopy.position = Vector3(1, 2.453, -6.5)
	add_child(canopy)
	var strip := _box("Entrance strip", Vector3(1.62, .016, .052), Vector3(1, 2.87, -7.574), CREAM)
	strip.material_override = sign_glow
	_glass(Vector3(1.0, 2.77, -6.48), Vector3(1.89, .44, .055))
	_box("Entrance transom", Vector3(1.9, .11, .14), Vector3(1, 2.49, -6.49), DARK)
	_box("Entrance threshold", Vector3(1.91, .08, .32), Vector3(1, .20, -6.56), Color("#747b7a"))
	for side in [-1, 1]:
		var leaf_x: float = 1.0 + side * .47
		_box("Door frame rail", Vector3(.91, .16, .12), Vector3(leaf_x, .33, -6.51), DARK)
		_box("Door frame rail", Vector3(.91, .09, .12), Vector3(leaf_x, 2.40, -6.51), DARK)
		for edge in [-1, 1]:
			_box("Door frame stile", Vector3(.052, 2.10, .12), Vector3(leaf_x + edge * .428, 1.38, -6.51), DARK)
		var pane := _glass(Vector3(leaf_x, 1.40, -6.50), Vector3(.82, 1.98, .045))
		pane.name = "Door glass %d" % side
		var handle_x: float = 1.0 + side * .12
		var steel := Color("#b9c0ba")
		for y in [103, 145]:
			_box("Door mount %d %d" % [side, y], Vector3(.042, .046, .15), Vector3(handle_x, y * .01, -6.585), steel)
		_box("Door pull %d" % side, Vector3(.047, .46, .055), Vector3(handle_x, 1.24, -6.68), steel)
	_box("Entrance mat", Vector3(1.56, .02, .86), Vector3(1, .062, -7.12), DARK)

func _fit_pickup_window() -> void:
	var metal := Color("#6b7978")
	var hatch := preload("res://environment/dax_window.glb").instantiate() as Node3D
	hatch.position = Vector3(-1, 1.175, 6.45)
	add_child(hatch)
	pickup_sash = hatch.find_child("Sliding pane", true, false) as Node3D
	sash_closed_x = pickup_sash.position.x
	var fixed := hatch.find_child("Fixed pane", true, false) as Node3D
	sash_open_x = fixed.position.x
	for leaf: Node3D in [pickup_sash, fixed]:
		var pane := _glass(Vector3(0, .612, 0), Vector3(.912, 1.05, .012))
		pane.reparent(leaf, false)
	if order_pending:
		pickup_sash.position.x = sash_open_x
	_box("Kitchen worktop", Vector3(2.81, .10, .78), Vector3(-1, 1.08, 5.85), metal)
	var fixture := _box("Pickup canopy lamp", Vector3(.98, .042, .13), Vector3(-1, 2.445, 6.91), CREAM)
	fixture.material_override = sign_glow
	pickup_light = OmniLight3D.new()
	pickup_light.position = Vector3(-1, 2.30, 6.92)
	pickup_light.omni_range = 3.6
	pickup_light.light_color = Color("#ffe2ba")
	pickup_light.distance_fade_enabled = true
	pickup_light.distance_fade_begin = 25.0
	add_child(pickup_light)
	pickup_bag = _box("Takeaway bag", Vector3(.30, .36, .23), Vector3(-1.46, 1.355, 6.715), Color("#dbb682"))
	pickup_bag.visible = order_pending
	var handle := TorusMesh.new()
	handle.inner_radius = .058
	handle.outer_radius = .077
	handle.rings = 12
	handle.ring_segments = 8
	var grip := _mesh("Paper bag handle", handle, Vector3.ZERO, Color("#b98b59"))
	grip.reparent(pickup_bag, false)
	grip.position.y = .188
	grip.rotation.x = PI * .5

func update_lights(night: float) -> void:
	if night == rendered_night:
		return
	rendered_night = night
	sign_glow.emission_energy_multiplier = lerpf(.22, 2.1, night)
	ad_glow.emission_energy_multiplier = lerpf(.12, .72, night)
	pickup_light.light_energy = 1.25 * night
	pickup_light.visible = night > .01
	menu_light.light_energy = .60 * night
	menu_light.visible = night > .01
	for tube in burger_neon:
		tube.emission_energy_multiplier = lerpf(.55, 3.2, night)
	burger_light.light_energy = 2.4 * night
	burger_light.visible = night > .01

func _roof_signs() -> void:
	for side in [-1.0, 1.0]:
		var z: float = side * 3.8
		var roof_height := 4.11 if side < 0.0 else 4.42
		for x in [-1.95, 1.95]:
			_box("Sealed roof sign foot", Vector3(.42, .042, .43),
				Vector3(x, roof_height + .021, z), DARK)
			_box("Roof sign anchor plate", Vector3(.32, .045, .34),
				Vector3(x, roof_height + .060, z), Color("#657473"))
			var support_height := 4.68 - roof_height
			_box("Roof sign support", Vector3(.16, support_height, .22),
				Vector3(x, roof_height + support_height * .5, z), DARK)
			for dx in [-.12, .12]:
				_box("Roof sign anchor bolt", Vector3(.041, .020, .044),
					Vector3(x + dx, roof_height + .090, z), Color("#a1abaa"))
		_box("Roof lightbox housing", Vector3(5.40, 1.34, .32), Vector3(0, 5.25, z), DARK)
		var frame := _box("Illuminated roof sign trim", Vector3(5.26, 1.22, .055), Vector3(0, 5.25, z + side * .174), SIGN_LIGHT)
		frame.material_override = sign_glow
		_box("Roof sign face", Vector3(5.12, 1.08, .068), Vector3(0, 5.25, z + side * .207), TEAL)
		_sign("Dax", Vector3(0, 5.32, z + side * .25), 4.8, PI if side < 0 else 0.0, CREAM, .020)

func _roof_burger() -> void:
	var base := Vector3(5.0, 4.52, -4.35)
	_box("Burger roof mounting plinth", Vector3(3.12, .60, 2.85),
		base - Vector3.UP * .11, DARK)
	_burger_layer("Bottom bun", base, [
		Vector2(0, .195), Vector2(1.47, .195), Vector2(1.91, .26),
		Vector2(2.10, .45), Vector2(2.13, .57), Vector2(1.98, .64), Vector2(0, .64),
	], Color("#d78339"))
	_burger_layer("Grilled patty", base, [
		Vector2(0, .60), Vector2(1.96, .60), Vector2(2.16, .69),
		Vector2(2.20, .79), Vector2(2.16, .92), Vector2(1.96, .99), Vector2(0, .99),
	], Color("#683126"), .035)
	_burger_layer("Melted cheese", base, [
		Vector2(0, .92), Vector2(2.02, .92), Vector2(2.18, .98),
		Vector2(2.03, 1.07), Vector2(0, 1.07),
	], Color("#ffb521"), .10)
	_burger_layer("Tomato", base, [
		Vector2(0, 1.02), Vector2(1.99, 1.02), Vector2(2.06, 1.08),
		Vector2(2.06, 1.18), Vector2(1.96, 1.22), Vector2(0, 1.22),
	], Color("#d72f2d"))
	_burger_layer("Ruffled lettuce", base, [
		Vector2(0, 1.16), Vector2(1.97, 1.17), Vector2(2.24, 1.23),
		Vector2(2.12, 1.32), Vector2(1.95, 1.36), Vector2(0, 1.36),
	], Color("#61a93c"), .115)
	_burger_layer("Sesame crown", base, [
		Vector2(0, 1.29), Vector2(1.86, 1.29), Vector2(2.10, 1.38), Vector2(2.15, 1.54),
		Vector2(2.08, 1.82), Vector2(1.87, 2.12), Vector2(1.56, 2.35),
		Vector2(1.18, 2.52), Vector2(.66, 2.64), Vector2(0, 2.69),
	], Color("#e69445"))
	var seed_mesh := SphereMesh.new()
	seed_mesh.radial_segments = 10
	seed_mesh.rings = 5
	for index in 23:
		var angle := index * 2.399963
		var distance := sqrt((index + .5) / 23.0) * 1.54
		var height := 2.689 - .143 * distance * distance
		var seed := _mesh("Sesame seed", seed_mesh, base + Vector3(
			cos(angle) * distance, height, sin(angle) * distance), CREAM)
		seed.scale = Vector3(.22, .074, .089)
		seed.rotation = Vector3(.15, angle, .17)
	_burger_tube("Amber bun neon", base + Vector3.UP * .46, 2.11, Color("#ff971f"))
	_burger_tube("Red tomato neon", base + Vector3.UP * 1.12, 2.076, Color("#ff4542"))
	_burger_tube("Green lettuce neon", base + Vector3.UP * 1.267, 2.26, Color("#8dff48"))
	_burger_tube("Golden crown neon", base + Vector3.UP * 1.54, 2.17, Color("#ffb443"))
	burger_light = OmniLight3D.new()
	burger_light.name = "Burger neon roof spill"
	burger_light.position = base + Vector3(0, 1.47, -2.40)
	burger_light.light_color = Color("#ff9756")
	burger_light.omni_range = 8.0
	burger_light.distance_fade_enabled = true
	burger_light.distance_fade_begin = 80.0
	add_child(burger_light)

func _burger_tube(label: String, at: Vector3, radius: float, tint: Color) -> void:
	var tube := TorusMesh.new()
	tube.inner_radius = radius - .031
	tube.outer_radius = radius + .031
	tube.rings = 72
	tube.ring_segments = 10
	var finish: StandardMaterial3D = city._material(tint, .36, true)
	burger_neon.append(finish)
	_mesh(label, tube, at, tint).material_override = finish

func _burger_layer(label: String, at: Vector3, profile: Array[Vector2], tint: Color, ripple := 0.0) -> void:
	const SEGMENTS := 72
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in profile.size() - 1:
		for step in SEGMENTS:
			var a := _burger_ring_point(profile[row], step * TAU / SEGMENTS, ripple)
			var b := _burger_ring_point(profile[row], (step + 1) * TAU / SEGMENTS, ripple)
			var c := _burger_ring_point(profile[row + 1], step * TAU / SEGMENTS, ripple)
			var d := _burger_ring_point(profile[row + 1], (step + 1) * TAU / SEGMENTS, ripple)
			if profile[row].x > 0.0:
				for point in [a, b, c]:
					surface.add_vertex(point)
			if profile[row + 1].x > 0.0:
				for point in [b, d, c]:
					surface.add_vertex(point)
	surface.index()
	surface.generate_normals()
	_mesh(label, surface.commit(), at, tint)

func _burger_ring_point(section: Vector2, angle: float, ripple: float) -> Vector3:
	var wave := sin(13.0 * angle) * .68 + cos(9.0 * angle) * .32
	var radius := section.x + ripple * wave * section.x / 2.2
	return Vector3(radius * cos(angle), section.y + ripple * wave * radius * .15, radius * sin(angle))

func _burger_ad() -> void:
	var at := Vector3(5.90, 1.68, -6.58)
	_box("Burger advertisement frame", Vector3(2.36, 2.66, .17), at, DARK)
	var panel := _box("Backlit burger advertisement", Vector3(2.24, 2.54, .05), at + Vector3.FORWARD * .10, Color("#d1734c"))
	panel.material_override = ad_glow
	_sign("Dax burger", at + Vector3(0, .92, -.14), 1.98, PI)
	_food_photo(0, at + Vector3(0, .01, -.15), PI, 1.47)
	var price: Label3D = city._station_sign(str(PRICE), at + Vector3(0, -.92, -.147), .009, CREAM, PI, self)
	city._size_world_sign(price, 1.0)

func _order_menu() -> void:
	var screen := city._material(Color("#fff1d4"), .64, true) as StandardMaterial3D
	screen.emission_energy_multiplier = .64
	var cabinet := preload("res://environment/dax_menu.glb").instantiate() as Node3D
	cabinet.position = Vector3(-8.0, .685, -3.49)
	add_child(cabinet)
	var strip := _box("Menu canopy diffuser", Vector3(.055, .014, 5.30),
		Vector3(-8.355, 2.494, -3.49), CREAM)
	strip.material_override = screen
	menu_light = SpotLight3D.new()
	menu_light.name = "Menu light spill"
	menu_light.position = Vector3(-8.40, 2.49, -3.49)
	menu_light.light_color = Color("#ffe9c7")
	menu_light.hide()
	menu_light.spot_range = 5.1
	menu_light.spot_angle = 57
	menu_light.distance_fade_enabled = true
	menu_light.distance_fade_begin = 25.0
	add_child(menu_light)
	menu_light.look_at(to_global(Vector3(-10.4, 1.05, -3.49)))

	var headings := ["BURGERS", "Milkshakes", "Snacks"]
	var listings := [
		["Dax burger", "Jam & Pickle Burger", "Popcorn Burger"],
		["Blueberry Cloud Shake", "Cinnamon Bun Shake"],
		["Curly Fries", "Crispy Pickles"]
	]
	for column in 3:
		var z := -5.25 + column * 1.76
		var face := _box("Backlit wall menu panel %d" % column, Vector3(.035, 1.71, 1.67), Vector3(-8.20, 1.62, z), CREAM)
		face.material_override = screen
		_box("Menu colour band", Vector3(.045, .39, 1.65), Vector3(-8.214, 2.275, z), [TEAL, Color("#72547c"), Color("#9c482f")][column])
		_sign(headings[column], Vector3(-8.258, 2.275, z), 1.51, -PI / 2, CREAM, .0055)
		for row in listings[column].size():
			var y: float = 1.85 - row * .41
			var specials_tile: int = [[-1, 0, 1], [-1, 2], [-1, 3]][column][row]
			_food_photo(column if specials_tile < 0 else specials_tile,
				Vector3(-8.25, y, z - .57), -PI / 2, .37, specials_tile >= 0)
			_sign(listings[column][row], Vector3(-8.252, y, z + .19), 1.12, -PI / 2, DARK, .0042)
			if row < listings[column].size() - 1:
				_box("Menu row separator", Vector3(.025, .012, 1.56),
					Vector3(-8.222, y - .206, z), Color("#baa88c"))

func _food_photo(index: int, at: Vector3, yaw: float, width: float, special := false) -> void:
	var crop := AtlasTexture.new()
	crop.atlas = preload("res://art/dax/menu-specials.jpg") if special else preload("res://art/dax/menu-food.jpg")
	var tile := crop.atlas.get_height() / 2.0 if special else float(crop.atlas.get_height())
	var column := index % 2 if special else index
	var row := floori(index / 2.0) if special else 0
	crop.region = Rect2(column * tile, row * tile, tile, tile)
	crop.filter_clip = true
	var food := Sprite3D.new()
	food.name = "Food photograph"
	food.texture = crop
	food.pixel_size = width / tile
	food.position = at
	food.rotation.y = yaw
	add_child(food)

func _order_station() -> void:
	_order_menu()
	var post := preload("res://environment/dax_intercom.glb").instantiate() as Node3D
	post.position = Vector3(-8.67, .007, -.40)
	add_child(post)
	var indicator := _box("Order status light", Vector3(.02, .034, .19), Vector3(-8.88, 1.249, -.40), ORDER_READY)
	order_indicator = city._material(ORDER_READY, .5, true).duplicate() as StandardMaterial3D
	indicator.material_override = order_indicator
	_update_order_indicator()
	_sign("1 · Order here", Vector3(-8.88, 1.66, -.11), 1.09, -PI / 2)
	_box("Ordering station header", Vector3(.35, .304, 2.92), Vector3(-8.165, 2.791, -3.49), TEAL)
	_sign("Drive-through", Vector3(-8.35, 2.81, -3.49), 2.55, -PI / 2, CREAM, .005)
	_box("Entrance sign post", Vector3(.20, 2.23, .20), Vector3(-7.65, 1.115, -14.8), DARK)
	_box("Entrance sign panel", Vector3(1.96, .89, .12), Vector3(-7.65, 2.46, -14.91), TEAL)
	_sign("Dax", Vector3(-7.65, 2.65, -14.99), 1.65, PI)
	_sign("Drive-through", Vector3(-7.65, 2.23, -14.99), 1.76, PI)
	_obstacle(Vector3(.40, 1.84, 1.35), Vector3(-8.67, .92, -.40))

func _update_order_indicator() -> void:
	if order_indicator:
		var tint := ORDER_SENT if order_pending else ORDER_READY
		order_indicator.albedo_color = tint
		order_indicator.emission = tint

func action_at(point: Vector3) -> String:
	var local := to_local(point)
	if Vector2(local.x - ORDER.x, local.z - ORDER.z).length() <= 1.8 and not order_pending:
		return "Order Dax burger"
	if Vector2(local.x - PICKUP.x, local.z - PICKUP.z).length() <= 1.8 and order_pending:
		return "Pick up Dax burger"
	return ""

func _table(at: Vector3, outside: bool) -> void:
	var table := preload("res://environment/dax_picnic.glb").instantiate() as Node3D
	if not outside:
		table.find_child("Dax striped parasol", true, false).free()
	table.position = at
	add_child(table)

func _arrow(at: Vector3, heading: float) -> void:
	var arrow := Node3D.new()
	add_child(arrow)
	arrow.position = at
	arrow.rotation.y = heading
	city._make_box("Arrow stem", Vector3(.17, .012, 1.02), Vector3.ZERO, PAINT, false, arrow)
	for side in [-1, 1]:
		var edge: MeshInstance3D = city._make_box("Arrow tip", Vector3(.13, .012, .61), Vector3(side * .19, 0, -.49), PAINT, false, arrow)
		edge.rotation.y = side * .72

func _asphalt(size: Vector2, at: Vector2) -> void:
	city._make_driving_surface("Dax drive-through asphalt", Vector3(size.x, .10, size.y), Vector3(at.x, -.043, at.y), Color.WHITE, false, self).material_override = city.road_finish

func _obstacle(size: Vector3, at: Vector3) -> void:
	city.building_bounds.append(AABB(to_global(at - size * .5) - Vector3.UP, size + Vector3.UP))

func _sign(caption: String, at: Vector3, width: float, yaw := 0.0, tint := CREAM, text_size := .011) -> void:
	var label: Label3D = city._station_sign(caption, at, text_size, tint, yaw, self)
	city._size_world_sign(label, width)

func _glass(at: Vector3, size: Vector3) -> MeshInstance3D:
	var pane := _box("Glazing", size, at, Color.WHITE)
	var finish := StandardMaterial3D.new()
	finish.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	finish.albedo_color = Color(.33, .60, .60, .28)
	finish.roughness = .25
	pane.material_override = finish
	return pane

func _ball(label: String, at: Vector3, size: Vector3, tint: Color) -> void:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 12
	sphere.rings = 6
	_mesh(label, sphere, at, tint).scale = size

func _mesh(label: String, mesh: Mesh, at: Vector3, tint: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.material_override = city._material(tint)
	part.position = at
	add_child(part)
	return part

func _box(label: String, size: Vector3, at: Vector3, tint: Color) -> MeshInstance3D:
	return city._make_box(label, size, at, tint, false, self)
