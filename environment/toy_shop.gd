extends Node3D

const INK := Color("#253450")
const PAPER := Color("#fff2cf")
const PALETTE := [Color("#ed5c59"), Color("#f6bf44"), Color("#58bea8"), Color("#3697d1")]
var world: Node3D

func build(shop: Node3D, x: float, front_z: float) -> Node3D:
	name = "Toy Harbour shop"
	world = shop.get_parent()
	position = Vector3(x, 0, front_z)
	world._make_driving_surface("Toy shop floor", Vector3(8.36, .18, 6.9), Vector3(0, -.11, 3.45), PAPER, false, self)
	for side in [-1, 1]:
		_box("Insulated party wall", Vector3(side * 4.12, 1.72, 3.42), Vector3(.18, 3.44, 6.84), INK, true)
		_window(side)
	_box("Back wall", Vector3(0, 1.72, 6.86), Vector3(8.28, 3.44, .18), Color("#e6cdaa"), true)
	var roof := _box("Toy shop roof", Vector3(0, 3.53, 3.38), Vector3(8.48, .24, 7.13), INK)
	# The awning stays on the jambs when the overhead view hides the shop roof.
	var canopy := preload("res://environment/toy_canopy.glb").instantiate() as Node3D
	canopy.position.y = 2.414
	add_child(canopy)
	var sign: Label3D = world._station_sign("Toy Harbour", Vector3(.32, 3.19, -.501), .0079, PAPER, PI, self)
	sign.double_sided = false
	world._size_world_sign(sign, 6.34)

	_box("Entrance threshold", Vector3(0, -.028, .12), Vector3(1.58, .049, .59), Color("#c17250"))
	_box("Welcome mat", Vector3(0, -.014, .64), Vector3(1.50, .020, .62), Color("#637e86"))
	var door := _glass("Open door glazing", Vector3(.86, 1.24, .57), Vector3(.04, 2.35, 1.14))
	for edge in [-1, 1]:
		_box("Door stile", door.position + Vector3(0, 0, edge * .55), Vector3(.075, 2.44, .07), INK)
		_box("Door rail", door.position + Vector3(0, edge * 1.18, 0), Vector3(.075, .075, 1.17), INK)
	var brass: StandardMaterial3D = world._material(Color("#e8ba66"), .39)
	var grip := door.position + Vector3(-.085, -.14, .43)
	var pull: MeshInstance3D = world._tube_between(self, grip + Vector3.DOWN * .15, grip + Vector3.UP * .15, .018, brass)
	pull.name = "Door handle"
	for side in [-1, 1]:
		var pin: Vector3 = grip + Vector3.UP * side * .118
		var mount: MeshInstance3D = world._tube_between(self, pin, pin + Vector3.RIGHT * .07, .014, brass)
		mount.name = "Door handle mount %d" % side

	_box("Checkout counter", Vector3(1.88, .50, 4.97), Vector3(2.53, 1.02, .68), Color("#58bea8"), true)
	_box("Checkout worktop", Vector3(1.88, 1.03, 4.97), Vector3(2.66, .10, .77), PAPER)
	_box("Checkout register", Vector3(2.78, 1.16, 4.83), Vector3(.42, .19, .36), INK)
	_box("Checkout display", Vector3(2.78, 1.22, 4.643), Vector3(.25, .07, .026), Color("#b8e4b1"))
	_box("Play mat", Vector3(-1.73, -.017, 3.34), Vector3(2.67, .01, 2.27), Color("#2d6c89"))
	for side in [-1, 1]:
		_box("Play mat border", Vector3(-1.73 + side * 1.23, -.009, 3.34), Vector3(.065, .007, 2.09), PAPER)
		_box("Play mat border", Vector3(-1.73, -.009, 3.34 + side * 1.01), Vector3(2.46, .007, .065), PAPER)
	for shelf in [0.64, 1.39, 2.14]:
		_box("Back wall shelf", Vector3(0, shelf, 6.45), Vector3(7.52, .08, .62), PAPER, true)
		for item in 7:
			var tint: Color = PALETTE[(item + roundi(shelf * 3.0)) % PALETTE.size()]
			var height := [.32, .43, .36][item % 3] as float
			var width := [.73, .54, .65][item % 3] as float
			var at := Vector3((item - 3) * 1.04, shelf + .04 + height * .5, 6.43)
			_box("Boxed toy", at, Vector3(width, height, .39), tint)
			_box("Box illustration panel", at - Vector3(0, 0, .202), Vector3(width * .74, height * .60, .02), PAPER)
			if item % 2 == 0:
				for i in 3:
					_box("Box stacking blocks", at + Vector3((i - 1) * .105, .025 * (i % 2), -.214), Vector3(.086, .080, .009), tint)
			else:
				_box("Box racing car", at + Vector3(0, .017, -.214), Vector3(.24, .071, .01), tint)
				for side in [-1, 1]:
					_round("Box racing car wheel", at + Vector3(side * .071, -.028, -.221), .029, .008, INK, true)
	for i in 4:
		_box("Aisle ceiling strip", Vector3((i - 1.5) * 1.85, 3.28, 3.70), Vector3(.86, .056, .15), PAPER)
	var diffuser_finish := StandardMaterial3D.new()
	diffuser_finish.albedo_color = PAPER
	diffuser_finish.emission_enabled = true
	diffuser_finish.emission = Color("#ffe8bc")
	diffuser_finish.emission_energy_multiplier = .65
	for side in [-1, 1]:
		var position_local := Vector3(side * 2.45, 2.54, .54)
		_box("Display light housing", position_local, Vector3(1.74, .083, .14), INK)
		var diffuser := _box("Display light diffuser", position_local + Vector3.DOWN * .045, Vector3(1.64, .027, .098), PAPER)
		diffuser.material_override = diffuser_finish
		shop._shop_light(position + position_local + Vector3.DOWN * .083, Color("#ffe8bc"), 1.30)
	shop._shop_light(Vector3(x, 2.63, front_z + 4.76), Color("#fff4db"), .75)
	_train(Vector3(-2.66, .7535, .82))
	make_bear(self, Vector3(2.74, .7535, .80))
	_blocks(Vector3(1.69, .74, .72))
	return roof

func build_table_display(town: Node3D) -> void:
	name = "Wooden toy display"
	world = town
	_train(Vector3(-.18, -.0015, .20))
	_blocks(Vector3(.58,0,-.33))
	var bear := make_bear(self, Vector3(1.30, -.0015, -.27))
	bear.scale = Vector3.ONE*.66

func _window(side: int) -> void:
	var x := side * 2.47
	_glass("Display glazing", Vector3(x, 1.57, .0), Vector3(3.24, 2.36, .055), true)
	_box("Display riser", Vector3(x, .21, .015), Vector3(3.28, .44, .26), PALETTE[1 if side < 0 else 2])
	_box("Window top rail", Vector3(x, 2.73, -.07), Vector3(3.32, .095, .14), INK)
	_box("Display window sill", Vector3(x, .46, -.03), Vector3(3.32, .078, .21), PAPER)
	for edge in [-1, 1]:
		_box("Window jamb", Vector3(x + edge * 1.62, 1.59, -.057), Vector3(.095, 2.31, .14), INK)
	_box("Window display plinth", Vector3(x, .61, .90), Vector3(2.90, .24, 1.39), Color("#c17250"), true)
	_box("Window display top", Vector3(x, .726, .90), Vector3(2.96, .055, 1.42), PAPER)

func _train(at: Vector3) -> void:
	var train := preload("res://environment/toy_rail.glb").instantiate() as Node3D
	train.position = at
	add_child(train)

func make_bear(parent: Node3D, at: Vector3) -> Node3D:
	var bear := preload("res://environment/toy_plush.glb").instantiate() as Node3D
	bear.name = "TeddyBear"
	bear.position = at
	parent.add_child(bear)
	return bear

func _blocks(at: Vector3) -> void:
	for i in 6:
		var col := i % 3
		var tier := floori(i / 3.0)
		var block := _box("Painted wooden block", at + Vector3((col - 1) * .245, .112 + tier * .23, 0),
			Vector3(.219, .219, .22), PALETTE[i % 4])
		block.rotation.y = (col - 1) * .12
	_round("Wooden block tower top", at + Vector3(0, .55, 0), .106, .18, PALETTE[3])

func _box(label: String, at: Vector3, size: Vector3, color: Color, solid := false) -> MeshInstance3D:
	var part: MeshInstance3D = world._make_box(label, size, at, color, false, self)
	if label in ["Insulated party wall", "Back wall"]:
		world.building_occluder_cores.append(part)
	if solid:
		world.building_bounds.append(AABB(to_global(at) - size * .5, size))
	return part

func _glass(label: String, at: Vector3, size: Vector3, solid := false) -> MeshInstance3D:
	var pane := _box(label, at, size, Color.WHITE, solid)
	var glass := pane.material_override as StandardMaterial3D
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(.69, .87, .91, .13)
	glass.roughness = .16
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return pane

func _round(label: String, at: Vector3, radius: float, height: float, color: Color, axle := false) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	var item := _mesh(label, mesh, at, color, self)
	if axle:
		item.rotation.x = PI / 2

func _mesh(label: String, mesh: Mesh, at: Vector3, color: Color, parent: Node3D) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = label
	item.position = at
	item.mesh = mesh
	item.material_override = world._material(color)
	parent.add_child(item)
	return item
