extends Node3D

const Lot := preload("res://environment/city_infill.gd").Lot
const FLOOR_HALF_WIDTH := 17.0
const FLOOR_HALF_DEPTH := 9.15
const FRONT_TERRACE_EDGE := 11.65
const SITE := Vector3(-185,0,-78.2)
const MAP_STOP := SITE + Vector3(15,0,18)
const WALL_Z := 9.0
const CANOPY_EDGE := WALL_Z + 2.35
const SIGN_Z := CANOPY_EDGE - .06
const SIGN_Y := 3.65 + .42
const END_WALL_X := 16.85
const END_WALL_THICKNESS := .32
const FACADE_HALF_WIDTH := END_WALL_X - END_WALL_THICKNESS * .5
const FASCIA_DEPTH := .35
const PARKING_HALF_WIDTH := 17.5
const INK := Color("#26383c")
const BRICK := Color("#a65d44")
const STONE := Color("#d6c6aa")
const WOOD := Color("#b98458")
const TEAL := Color("#38776e")
const WHITE := Color("#f4ecdb")

class Entrance:
	var drive: AudioStreamPlayer3D
	var frame: Node3D
	var leaves: Array[Node3D] = []
	var obstacles: Array[int] = []
	var open := 0.0
	var hold := 0.0

var cafe_setting: ArrayMesh
var share_box_finishes := "--experimental-shopping-materials" in OS.get_cmdline_user_args()
var static_box_finishes: Dictionary[Color, StandardMaterial3D] = {}
var city: Node3D
var store_partitions: Array[MeshInstance3D] = []
var opaque_panels: Array[AABB] = []
var entrances: Array[Entrance] = []
var glass: StandardMaterial3D
var terrace_paving: ShaderMaterial
var entry_glass := ShaderMaterial.new()
var opal: StandardMaterial3D
var exterior_opal: StandardMaterial3D
var canopy_lights: Array[SpotLight3D] = []
var parking_lights: Array[OmniLight3D] = []
var masonry: ShaderMaterial
var timber: StandardMaterial3D
var sign_wash_lights: Array[SpotLight3D] = []
var sign_wash_diffuser: StandardMaterial3D
var rendered_sign_glow := -1.0

func build(town: Node3D) -> void:
	city = town
	name = "ShoppingCenter"
	position = SITE
	city.add_child(self)
	glass = city._material(Color(.58,.78,.79,.27),.18)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	entry_glass.shader = preload("res://environment/mall_entry.gdshader")
	opal = city._material(Color("#fff0d4"),.42,true)
	exterior_opal = opal.duplicate() as StandardMaterial3D
	sign_wash_diffuser = city._material(Color("#e1ccae"),.46,true).duplicate() as StandardMaterial3D
	sign_wash_diffuser.emission_energy_multiplier = 0.0
	masonry = ShaderMaterial.new()
	masonry.shader = preload("res://environment/library_brick.gdshader")
	masonry.set_shader_parameter("clay", BRICK)
	masonry.set_shader_parameter("mortar", Color("#aa8f7e"))
	timber = city._material(WOOD,.62,false,"wood")
	terrace_paving = city._noise_material(Color("#747471"), Color("#98978e"), 3.0, .08)
	terrace_paving.set_shader_parameter("paving_size", Vector2(.6, .4))
	terrace_paving.set_shader_parameter("paving_stagger", .5)
	terrace_paving.set_shader_parameter("snow_retention", .5)
	city.ground_finishes.append(terrace_paving)
	_parking()
	var floor := _floor("Shopping centre stone floor",Vector3(FLOOR_HALF_WIDTH*2,.16,FLOOR_HALF_DEPTH*2),Vector3(0,-.074,0),STONE)
	city._register_sheltered_floor(floor)
	for side in [-1,1]:
		_end_wall(float(side))
		_facade(float(side))
		_entrance(float(side))
	_build_promenade_shopfront_surrounds()
	var quiet_terrace_edge := -12.8
	_floor("Quiet entrance terrace",Vector3(FLOOR_HALF_WIDTH*2,.14,-FLOOR_HALF_DEPTH-quiet_terrace_edge),
		Vector3(0,-.065,(quiet_terrace_edge-FLOOR_HALF_DEPTH)*.5),STONE).material_override = terrace_paving
	var walk_outer_edge := 19.45
	for side in [-1,1]:
		_floor("Side walk to second entrance",Vector3(walk_outer_edge-FLOOR_HALF_WIDTH,.14,FRONT_TERRACE_EDGE+11.9),
			Vector3(side*(walk_outer_edge+FLOOR_HALF_WIDTH)*.5,-.065,(FRONT_TERRACE_EDGE-11.9)*.5),STONE).material_override = terrace_paving
	var roof := _box("Standing seam roof",Vector3(34.5,.29,18.7),Vector3(0,5.30,0),INK)
	opaque_panels.append(roof.transform * roof.get_aabb())
	var seams := Lot.new()
	seams.name = "Roof folds"
	add_child(seams)
	var zinc: StandardMaterial3D = city._material(Color("#495958"))
	for x in range(-16,17):
		seams.box(zinc, Vector3(x,5.46,0), Vector3(.035,.058,18.55), "Folded roof seam")
	seams.finish()
	for z in [-5.8,0.0,5.8]:
		_box("Glued timber ceiling beam %d" % roundi(z*10),Vector3(2*FACADE_HALF_WIDTH,.35,.29),Vector3(0,4.985,z),WOOD)
		for x in [-10.0,0.0,10.0]:
			_luminaire(Vector3(x,4.74,z))
		_light(Vector3(0,4.4,z),9.6,1.15)
	_floor("Terrazzo arcade inset",Vector3(5.2,.018,17.4),Vector3(0,.01,0),Color("#a1a99a"))
	for x in [-2.56,2.56]:
		_box("Terrazzo border",Vector3(.052,.009,17.4),Vector3(x,.025,0),WOOD)
	_storefront(-1.0,4.55,"Cup & Cookie",TEAL,true)
	_storefront(1.0,4.55,"Crumb & Foam",Color("#925a45"),true)
	_storefront(-1.0,-4.55,"The Bookworm",Color("#556781"),false)
	_storefront(1.0,-4.55,"The Toy Box",Color("#86557e"),false)

func _build_promenade_shopfront_surrounds() -> void:
	var surrounds := Node3D.new()
	surrounds.name = "Promenade storefront surrounds"
	add_child(surrounds)
	var cast_stone: StandardMaterial3D = city._material(Color("#c8bda8"), .83, false, "mineral")
	cast_stone.uv2_scale = Vector3.ONE * 4.6
	var joint := Color("#6a6054")
	for x in [-14.45, -9.60, -4.75, 4.75, 9.60, 14.45]:
		var lintel: MeshInstance3D = city._make_box("Precast shopfront lintel",
			Vector3(4.62, .225, .182), Vector3(x, 3.407, -WALL_Z - .134), WHITE, false, surrounds)
		lintel.material_override = cast_stone
		city._make_box("Recess below storefront lintel", Vector3(4.50, .020, .034),
			Vector3(x, 3.292, -WALL_Z - .169), joint, false, surrounds)
		for edge in [-1, 1]:
			var stile_x: float = x + edge * 2.238
			var base: MeshInstance3D = city._make_box("Shopfront stone base",
				Vector3(.151, .532, .175), Vector3(stile_x, .276, -WALL_Z - .149), WHITE, false, surrounds)
			base.material_override = cast_stone
			var jamb: MeshInstance3D = city._make_box("Precast shopfront jamb",
				Vector3(.130, 2.739, .154), Vector3(stile_x, 1.923, -WALL_Z - .144), WHITE, false, surrounds)
			jamb.material_override = cast_stone


func add_panel_occluders() -> int:
	for panel in opaque_panels:
		var shape := BoxOccluder3D.new()
		shape.size = panel.size - (Vector3.ONE * .36).min(panel.size * .5)
		var core := OccluderInstance3D.new()
		core.name = "Shopping panel occluder"
		core.position = panel.get_center()
		core.occluder = shape
		add_child(core, true)
	return opaque_panels.size()

func _end_wall(side: float) -> void:
	var x := side * END_WALL_X
	var depth := WALL_Z * 2.0 + FASCIA_DEPTH
	# Keep one continuous collision envelope across the glazed openings.
	var size := Vector3(END_WALL_THICKNESS, 5.25, depth)
	city.building_bounds.append(global_transform * AABB(Vector3(x, 2.625, 0) - size * .5, size))
	var wall := Lot.new()
	wall.name = "West clerestory" if side < 0 else "East clerestory"
	add_child(wall)
	var steel: StandardMaterial3D = city._material(INK, .42)
	wall.box(masonry, Vector3(x, 1.54, 0), Vector3(size.x, 3.08, depth), "Brick base")
	# The collision envelope includes transparent clerestory glass. Stop below its sill.
	opaque_panels.append(AABB(Vector3(x - size.x * .5, 0, -depth * .5), Vector3(size.x, 3.08, depth)))
	wall.box(masonry, Vector3(x, 4.86, 0), Vector3(size.x, .78, depth), "Brick header")
	for z in [-5.8, 0.0, 5.8]:
		wall.box(masonry, Vector3(x, 3.775, z), Vector3(size.x, 1.39, .60), "Beam pier")
	for direction: float in [-1.0, 1.0]:
		var corner := depth * .5 - 8.6
		wall.box(masonry, Vector3(x, 3.775, direction*(8.6 + corner*.5)),
			Vector3(size.x, 1.39, corner), "Corner pier")
		for outer: bool in [false, true]:
			var center := direction * (7.35 if outer else 2.9)
			var width := 2.5 if outer else 5.2
			var lights := 3 if outer else 6
			wall.box(glass, Vector3(x, 3.775, center), Vector3(.045, 1.39, width), "High glass")
			for y in [3.125, 4.425]:
				wall.box(steel, Vector3(x, y, center), Vector3(.16, .09, width), "Window rail")
			for i in range(lights + 1):
				var z := center + (float(i)/lights - .5)*(width - .07)
				wall.box(steel, Vector3(x, 3.775, z), Vector3(.12, 1.21, .07), "Window bar")
			wall.box(steel, Vector3(x + side*.05, 3.08, center), Vector3(.36, .05, width), "Sill")
	wall.finish()
	for panel: MeshInstance3D in wall.get_children():
		if panel.mesh.surface_get_material(0) == glass:
			panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _facade(side: float) -> void:
	const FASCIA_HEIGHT := 1.85
	const FASCIA_CENTER_Y := 4.26
	const PIER_HEIGHT := FASCIA_CENTER_Y - FASCIA_HEIGHT * .5
	const PIER_OFFSET := -2.24
	const PIER_WIDTH := .34
	const PLINTH_LEFT := PIER_OFFSET + PIER_WIDTH * .5
	const PLINTH_RIGHT := 2.22

	var trim := Lot.new()
	trim.name = "North window trim" if side < 0 else "South window trim"
	add_child(trim)
	var frame: StandardMaterial3D = city._material(Color("#405252"))
	var gasket: StandardMaterial3D = city._material(Color("#192827"))
	var stone: StandardMaterial3D = city._material(STONE)
	for x in [-14.45,-9.6,-4.75,4.75,9.6,14.45]:
		var at := Vector3(x,0,side*WALL_Z)
		var pier_right: float = x + PIER_OFFSET + PIER_WIDTH * .5
		var pier_left := maxf(-FACADE_HALF_WIDTH, pier_right - PIER_WIDTH)
		_wall("Brick facade pier", Vector3(pier_right - pier_left, PIER_HEIGHT, .34),
			Vector3((pier_left + pier_right) * .5, PIER_HEIGHT * .5, at.z), BRICK)
		_wall("Facade window plinth", Vector3(PLINTH_RIGHT - PLINTH_LEFT, .58, .31),
			at + Vector3((PLINTH_LEFT + PLINTH_RIGHT) * .5, .29, 0), BRICK)
		var pane := _wall("Facade display window",Vector3(4.40,2.68,.045),at+Vector3.UP*1.94,WHITE)
		pane.material_override = glass
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for bar in [-2.18,-1.46,0.0,1.46,2.18]:
			trim.box(gasket, at+Vector3(bar,1.94,side*.039), Vector3(.095,2.68,.041), "Display window glazing gasket")
			trim.box(frame, at+Vector3(bar,1.94,side*.067), Vector3(.054,2.68,.065), "Display window mullion cap")
		for y in [.629,2.63,3.257]:
			trim.box(gasket, at+Vector3(0,y,side*.04), Vector3(4.44,.083,.045), "Display window transom gasket")
			trim.box(frame, at+Vector3(0,y,side*.063), Vector3(4.44,.045,.086), "Display window transom cap")
		var slope := Basis(Vector3.RIGHT, side*deg_to_rad(5.0)).scaled_local(Vector3(4.46,.079,.40))
		trim.add(stone, trim.unit_box, Transform3D(slope, at+Vector3(0,.587,side*.018)), "Sloped stone windowsill")
		trim.box(frame, at+Vector3(0,.557,side*.216), Vector3(4.44,.023,.024), "Windowsill drip edge")
		for vent in [-1.74,-.73,.73,1.74]:
			trim.box(gasket, at+Vector3(vent,.624,side*.108), Vector3(.063,.014,.012), "Display window drain outlet")
	var fascia := _wall("Entrance lintel and facade fascia", Vector3(FACADE_HALF_WIDTH * 2.0, FASCIA_HEIGHT, FASCIA_DEPTH),
		Vector3(0, FASCIA_CENTER_Y, side * WALL_Z), BRICK)
	opaque_panels.append(fascia.transform * fascia.get_aabb())
	for x in range(-16,17):
		trim.box(timber, Vector3(x,4.68,side*(WALL_Z+.19)), Vector3(.055,.72,.084), "Vertical fascia fin")
	trim.finish()
	_wall("Facade structural jamb", Vector3(.24, PIER_HEIGHT, .32),
		Vector3(-2.36, PIER_HEIGHT * .5, side * WALL_Z), INK)
	# Fit each dark jamb up to the brick pier beside the next window.
	for jamb: Vector2 in [Vector2(-11.98,-9.6), Vector2(-7.16,-4.75), Vector2(2.36,4.75),
			Vector2(7.16,9.6), Vector2(11.98,14.45)]:
		var left := jamb.x - .12
		var right := jamb.y + PIER_OFFSET - PIER_WIDTH * .5
		_wall("Facade structural jamb", Vector3(right - left, PIER_HEIGHT, .32),
			Vector3((left + right) * .5, PIER_HEIGHT * .5, side * WALL_Z), INK)
	var outer_jamb_left := 14.45 + PLINTH_RIGHT
	_wall("Facade structural jamb", Vector3(FACADE_HALF_WIDTH - outer_jamb_left, PIER_HEIGHT, .32),
		Vector3((FACADE_HALF_WIDTH + outer_jamb_left) * .5, PIER_HEIGHT * .5, side * WALL_Z), INK)
	_box("Entrance canopy",Vector3(6.6,.24,2.6),Vector3(0,3.53,side*(WALL_Z+1.05)),TEAL)
	_box("Canopy timber soffit",Vector3(6.48,.06,2.47),Vector3(0,3.385,side*(WALL_Z+1.05)),WOOD)
	_box("Entrance signboard",Vector3(6.15,.84,.12),Vector3(0,SIGN_Y,side*SIGN_Z),TEAL)
	_sign("Shopping centre",Vector3(0,SIGN_Y,side*(SIGN_Z+.07)),side,5.60,.013)
	_canopy_hardware(side)

func _canopy_hardware(side: float) -> void:
	var hardware := Lot.new()
	hardware.name = "North canopy hardware" if side < 0 else "South canopy hardware"
	add_child(hardware)
	var metal: StandardMaterial3D = city._material(INK, .42)
	_light_entrance_sign(side, hardware, metal)
	_canopy_details(side, hardware, metal)
	# Keep both stays outside the signboard and the clear entrance below.
	var rod := CylinderMesh.new()
	rod.radial_segments = 8
	rod.rings = 0
	rod.top_radius = .032
	rod.bottom_radius = .032
	rod.height = 1.0
	# The rod ends lie inside the clevises. Only the wider sleeve needs caps.
	var sleeve := rod.duplicate() as CylinderMesh
	rod.cap_bottom = false
	rod.cap_top = false
	for x: float in [-3.17, 3.17]:
		var upper := Vector3(x, 4.9, side * (WALL_Z + .26))
		var lower := Vector3(x, 3.73, side * (CANOPY_EDGE - .29))
		hardware.box(metal, upper - Vector3.BACK * side * .064, Vector3(.204,.355,.05), "Wall anchor plate")
		hardware.box(metal, lower - Vector3.UP * .065, Vector3(.18,.04,.32), "Canopy shoe")
		for end: Vector3 in [upper, lower]:
			hardware.box(metal, end, Vector3(.08,.14,.13), "Clevis")
		var axis := Basis(Quaternion(Vector3.UP, (upper - lower).normalized()))
		var center := (upper + lower) * .5
		var length := upper.distance_to(lower)
		hardware.add(metal, rod, Transform3D(axis.scaled_local(Vector3(1,length,1)), center), "Canopy tie rod")
		hardware.add(metal, sleeve, Transform3D(axis.scaled_local(Vector3(1.6,.32,1.6)), center), "Turnbuckle sleeve")
	hardware.finish()

func _light_entrance_sign(side: float, hardware: Lot, metal: Material) -> void:
	for x in [-1.47, 1.47]:
		var at := Vector3(x, SIGN_Y + .44, side * (SIGN_Z + .43))
		hardware.box(metal, at - Vector3.BACK * side * .24, Vector3(.075,.054,.48), "Sign light mounting arm")
		hardware.box(metal, at, Vector3(.38,.09,.13), "Sign wash light housing")
		_box("Sign wash light lens", Vector3(.32,.014,.095), at + Vector3.DOWN * .046, WHITE).material_override = sign_wash_diffuser
		var light := SpotLight3D.new()
		light.name = "Entrance sign wash"
		light.position = at + Vector3.DOWN * .065
		light.basis = Basis.looking_at(Vector3(0, -.67, -side * .66))
		light.light_color = Color("#ffd7a3")
		light.light_energy = 0.0
		light.spot_range = 2.12
		light.spot_angle = 65.0
		light.distance_fade_enabled = true
		light.distance_fade_begin = 32.0
		add_child(light, true)
		sign_wash_lights.append(light)

func update_lights(night: float) -> void:
	var glow := smoothstep(.10, .78, night)
	if glow == rendered_sign_glow:
		return
	rendered_sign_glow = glow
	sign_wash_diffuser.emission_energy_multiplier = glow * .85
	exterior_opal.emission_energy_multiplier = glow * opal.emission_energy_multiplier
	for light in canopy_lights:
		light.light_energy = glow * 1.15
		light.visible = glow > 0.0
	for light in parking_lights:
		light.light_energy = glow
		light.visible = glow > 0.0
	for light in sign_wash_lights:
		light.light_energy = glow * 1.35
		light.visible = glow > 0.0

func _canopy_details(side: float, hardware: Lot, metal: Material) -> void:
	var soffit_z := side*(WALL_Z+1.05)
	hardware.box(metal, Vector3(0,3.405,side*CANOPY_EDGE), Vector3(6.6,.067,.048), "Folded canopy drip edge")
	for x in [-3.27,3.27]:
		hardware.box(metal, Vector3(x,3.405,soffit_z), Vector3(.048,.067,2.56), "Canopy side trim")
	for x in [-2.4,-1.2,0.0,1.2,2.4]:
		hardware.box(metal, Vector3(x,3.353,soffit_z), Vector3(.016,.006,2.41), "Timber soffit panel joint")
	for x in [-1.76,0.0,1.76]:
		var at := Vector3(x,3.347,soffit_z)
		hardware.box(metal, at, Vector3(.76,.022,.28), "Flush canopy luminaire trim")
		var diffuser := _box("Canopy opal diffuser",Vector3(.66,.016,.19),at-Vector3.UP*.009,WHITE)
		diffuser.material_override = exterior_opal
		var light := SpotLight3D.new()
		light.position = at-Vector3.UP*.04
		light.rotation.x = -PI*.5
		light.light_color = Color("#ffdfb6")
		light.light_energy = 1.15
		light.spot_range = 5.2
		light.spot_angle = 40.0
		canopy_lights.append(light)
		light.distance_fade_enabled = true
		light.distance_fade_begin = 28.0
		add_child(light)

func _entrance(side: float) -> void:
	var door := Entrance.new()
	door.frame = Node3D.new()
	door.frame.name = "North automatic entrance" if side < 0 else "Parking automatic entrance"
	add_child(door.frame)
	door.frame.position.z = side*WALL_Z
	entrances.append(door)
	for x in [-1.88,1.88]:
		var pane := _wall("Fixed entrance sidelight",Vector3(.91,2.74,.048),Vector3(x,1.40,side*WALL_Z),STONE)
		pane.material_override = entry_glass
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [-2.34,-1.43,1.43,2.34]:
		_box("Aluminium entrance jamb %s %s" % [side, x],Vector3(.072,2.81,.082),Vector3(x,1.43,side*WALL_Z),INK)
	_door_operator(side)
	_entrance_threshold(side)
	for i in 2:
		var leaf := Node3D.new()
		leaf.name = "Sliding entrance leaf"
		door.frame.add_child(leaf)
		door.leaves.append(leaf)
		var pane: MeshInstance3D = city._make_box("Clear moving door glass",Vector3(1.33,2.49,.044),Vector3(0,1.40,0),WHITE,false,leaf)
		pane.material_override = entry_glass
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for x in [-.69,.69]:
			city._make_box("Moving door stile %s" % x,Vector3(.06,2.68,.085),Vector3(x,1.40,0),INK,false,leaf)
		for y in [.123,2.676]:
			city._make_box("Moving door rail",Vector3(1.40,.11,.08),Vector3(0,y,0),INK,false,leaf)
		for x in [-.48,.48]:
			city._make_box("Sliding leaf hanger bracket %s" % x,Vector3(.12,.072,.048),
				Vector3(x,2.757,0),Color("#8b9a98"),false,leaf)
		door.obstacles.append(city.building_bounds.size())
		city.building_bounds.append(AABB())
	_pose_entrance(door)

func _entrance_threshold(side: float) -> void:
	var centre_z := side * WALL_Z
	var threshold := Lot.new()
	threshold.name = "Threshold trim %s" % side
	add_child(threshold)
	var aluminium: StandardMaterial3D = city._material(Color("#82908e"))
	_box("Recessed threshold gasket",Vector3(4.72,.016,.344),Vector3(0,.006,centre_z),INK)
	threshold.box(aluminium, Vector3(0,.011,centre_z), Vector3(4.68,.016,.318), "Aluminium door threshold")
	for edge in [-1,1]:
		var basis := Basis(Vector3.RIGHT, edge * deg_to_rad(13.0)).scaled_local(Vector3(4.68,.012,.042))
		threshold.add(aluminium, threshold.unit_box, Transform3D(basis, Vector3(0,.012,centre_z+edge*.163)),
			"Bevelled threshold shoulder")
	for rib in range(-4,5):
		threshold.box(aluminium, Vector3(0,.020,centre_z+rib*.029), Vector3(4.64,.006,.009), "Threshold traction rib")
	threshold.finish()

func _door_operator(side: float) -> void:
	var head_z := side*WALL_Z
	var operator := Lot.new()
	operator.name = "Operator trim %s" % side
	add_child(operator)
	var aluminium: StandardMaterial3D = city._material(Color("#899a98"))
	var dark: StandardMaterial3D = city._material(INK)
	var cover: StandardMaterial3D = city._material(Color("#526664"))
	var transom := _box("Glazed entrance overlight",Vector3(4.62,.290,.046),
		Vector3(0,3.187,head_z),WHITE)
	transom.material_override = glass
	transom.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	operator.box(dark, Vector3(0,3.323,head_z), Vector3(4.73,.037,.092), "Overlight top channel")
	for x in [-2.32,0.0,2.32]:
		operator.box(dark, Vector3(x,3.178,head_z), Vector3(.048,.287,.086), "Overlight mullion")
	operator.box(dark, Vector3(0,2.913,head_z), Vector3(5.42,.248,.322), "Automatic door motor housing")
	for face in [-1.0,1.0]:
		var surface: float = head_z+face*.162
		operator.box(cover, Vector3(0,2.925,surface), Vector3(5.33,.174,.022), "Removable door operator cover")
		for y in [2.83,3.019]:
			operator.box(aluminium, Vector3(0,y,surface), Vector3(5.38,.022,.03), "Folded operator cover lip")
		for x in [-2.57,2.57]:
			operator.box(aluminium, Vector3(x,2.924,surface+face*.013), Vector3(.034,.034,.009), "Cover captive screw")
		operator.box(dark, Vector3(0,2.815,head_z+face*.188), Vector3(.288,.098,.085), "Motion sensor housing")
		var lens := _box("Smoked sensor window",Vector3(.218,.045,.009),
			Vector3(0,2.808,head_z+face*.233),Color("#102b2e"))
		lens.material_override = city._material(Color("#102b2e"),.24)
	for x in [-2.704,2.704]:
		operator.box(cover, Vector3(x,2.912,head_z), Vector3(.036,.246,.321), "Door operator end cap")
	for flange in [-.041,.041]:
		operator.box(aluminium, Vector3(0,2.776,head_z-side*.09+flange), Vector3(5.40,.032,.021), "Aluminium door suspension track")
	operator.finish()

func advance(delta: float) -> void:
	if not city.walker.visible:
		for door in entrances:
			_advance_entrance(door, delta, false)
		return
	var walker_position: Vector3 = city.walker.global_position
	for door in entrances:
		var visitor := door.frame.to_local(walker_position)
		_advance_entrance(door, delta, absf(visitor.x) < 2.06 and absf(visitor.z) < 2.8 and absf(visitor.y) < 1.5)

func _within_walls(local: Vector3) -> bool:
	return absf(local.x) < FLOOR_HALF_WIDTH and absf(local.z) < WALL_Z

func on_indoor_floor(point: Vector3) -> bool:
	var local := to_local(point)
	return _within_walls(local) and absf(local.y) < .24

func street_attenuation_db(visitor: Vector3) -> float:
	var local := to_local(visitor)
	if not _within_walls(local) or local.y > 4.0 or local.y < -.5:
		return 0.0
	var opening := 0.0
	for door in entrances:
		var distance := Vector2(local.x, local.z - door.frame.position.z).length()
		opening = maxf(opening, door.open * (1.0 - smoothstep(0.0, 5.0, distance)))
	return 12.0 * (1.0 - opening)

func stop_drives() -> void:
	for door in entrances:
		if door.drive:
			door.drive.stop()

func _slide_sound(door: Entrance, opening: bool) -> void:
	if door.open == 0.0 or door.open == 1.0 or city.paused or city.mode != "playing":
		if door.drive:
			door.drive.stop()
		return
	if not door.drive:
		door.drive = AudioStreamPlayer3D.new()
		door.drive.bus = &"Traffic and radio"
		door.drive.stream = city.vehicle_audio.loop("res://audio/door_slide.wav")
		door.drive.max_distance = 15.0
		door.drive.position.y = 2.91
		door.frame.add_child(door.drive)
	var speed := smoothstep(0.0, .22, minf(door.open, 1.0 - door.open))
	door.drive.pitch_scale = (.83 if opening else .73) + .25 * speed
	door.drive.volume_db = -34.0 + 17.0 * speed
	if not door.drive.playing:
		door.drive.play()

func _advance_entrance(door: Entrance, delta: float, visitor_near: bool) -> void:
	if not visitor_near and door.open == 0.0 and door.hold == 0.0:
		return
	door.hold = 1.15 if visitor_near else maxf(0.0, door.hold - delta)
	var next := move_toward(door.open, 1.0 if door.hold > 0 else 0.0, delta * 1.8)
	if next != door.open:
		door.open = next
		_pose_entrance(door)
		_slide_sound(door, door.hold > 0.0)

func _pose_entrance(door: Entrance) -> void:
	for i in 2:
		var leaf := door.leaves[i]
		var side := -1.0 if i == 0 else 1.0
		leaf.position = Vector3(side*(.72+1.23*door.open),0,-signf(door.frame.position.z)*.09)
		city.replace_building_bound(door.obstacles[i],
			leaf.global_transform * AABB(Vector3(-.72, .05, -.055), Vector3(1.44, 2.69, .11)))

func _parking() -> void:
	var asphalt: ShaderMaterial = city._noise_material(Color("#303337"), Color("#505458"), 4.0, .18)
	city.ground_finishes.append(asphalt)
	const PARKING_EDGE := 21.8
	const ASPHALT_TOP := -.002
	_floor("Shopping centre car park and driveway", Vector3(2 * PARKING_HALF_WIDTH, .14, PARKING_EDGE - FRONT_TERRACE_EDGE),
		Vector3(0, ASPHALT_TOP - .07, (FRONT_TERRACE_EDGE + PARKING_EDGE) * .5), WHITE).material_override = asphalt
	_floor("Front pedestrian terrace",Vector3(FLOOR_HALF_WIDTH*2,.13,FRONT_TERRACE_EDGE-FLOOR_HALF_DEPTH),
		Vector3(0,-.060,(FLOOR_HALF_DEPTH+FRONT_TERRACE_EDGE)*.5),STONE).material_override = terrace_paving
	# Match the crossing paint height and butt the dividers against the end line.
	const PAINT_Y := ASPHALT_TOP + .007
	const DIVIDER_START := 11.765
	const DIVIDER_END := 16.555
	var divider := PlaneMesh.new()
	divider.size = Vector2(.09, DIVIDER_END - DIVIDER_START)
	var end_line := PlaneMesh.new()
	end_line.size = Vector2(14.79, .09)
	for bank in [-1,1]:
		var lines := Lot.new()
		lines.name = "Parking bay markings %s" % bank
		add_child(lines)
		for i in 7:
			var at := Vector3(bank * (2.5 + 2.45 * i), PAINT_Y, (DIVIDER_START + DIVIDER_END) * .5)
			lines.add(city.marking_finish, divider, Transform3D(Basis.IDENTITY, at), "Parking bay side stripe")
		var end_at := Vector3(bank * 9.85, PAINT_Y, DIVIDER_START - .045)
		lines.add(city.marking_finish, end_line, Transform3D(Basis.IDENTITY, end_at), "Parking bay end stripe")
		lines.finish()
		lines.get_child(0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	const STRIPE_SPACING := .80
	const STRIPE_END_MARGIN := .20
	var stripe_count := floori((PARKING_EDGE - FRONT_TERRACE_EDGE - 2.0 * STRIPE_END_MARGIN) / STRIPE_SPACING) + 1
	var crossing := Lot.new()
	crossing.name = "Pedestrian crossing paint"
	add_child(crossing)
	var stripe := PlaneMesh.new()
	stripe.size = Vector2(2.5, .25)
	for i in stripe_count:
		var z := FRONT_TERRACE_EDGE + STRIPE_END_MARGIN + STRIPE_SPACING * i
		var pose := Transform3D(Basis.IDENTITY, Vector3(0, PAINT_Y, z))
		crossing.add(city.marking_finish, stripe, pose, "Pedestrian crossing stripe")
	crossing.finish()
	crossing.get_child(0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [-8.4,8.4]:
		_wall("Curbside traffic island",Vector3(11.0,.13,.68),Vector3(x,.065,21.50),STONE)
		for offset in [-3.6,0.0,3.6]:
			_box("Island planting trough",Vector3(1.40,.33,.51),Vector3(x+offset,.26,21.50),TEAL)
	for x in [-2.04,2.04]:
		_wall("Protective entrance bollard",Vector3(.15,.83,.15),Vector3(x,.42,11.08),INK)
		_box("Bollard reflective band",Vector3(.157,.09,.157),Vector3(x,.69,11.08),WHITE)
	for x in [-10.2,10.2]:
		_wall("Parking light pole",Vector3(.14,4.60,.14),Vector3(x,2.38,21.5),INK)
		_box("Parking luminaire arm",Vector3(.15,.12,1.09),Vector3(x,4.67,21.09),INK)
		_luminaire(Vector3(x,4.56,20.71),.44, exterior_opal)
		parking_lights.append(_light(Vector3(x,4.38,20.71),12.0,1.0))
	_box("Parking signpost",Vector3(.075,1.85,.075),Vector3(13.45,1.055,21.52),INK)
	_box("Parking sign plate",Vector3(.59,.66,.07),Vector3(13.45,1.72,21.52),Color("#276da3"))
	_sign("P",Vector3(13.45,1.72,21.562),1.0,.48,.010)

func _storefront(side: float, z: float, title: String, accent: Color, cafe: bool) -> void:
	var x := side*9.55
	if z > 0.0:
		store_partitions.append(_wall("Partition between stores",Vector3(12.8,3.48,.16),Vector3(x,1.74,0),STONE))
	const POST_DEPTH := .18
	for end: float in [-1.0,1.0]:
		var post_offset := minf(4.29, WALL_Z - FASCIA_DEPTH * .5 - POST_DEPTH * .5 - z * end)
		var post_z := z + end * post_offset
		_wall("Storefront post", Vector3(.16,3.46,POST_DEPTH), Vector3(side*3.1,1.73,post_z), INK)
		var pane_start := 1.47
		var pane_end := minf(4.23, post_offset - POST_DEPTH * .5)
		var pane_width := pane_end - pane_start
		var pane_z := z + end * (pane_end + pane_start) * .5
		var pane := _wall("Storefront display glazing", Vector3(.045,2.56,pane_width), Vector3(side*3.1,1.56,pane_z), WHITE)
		pane.material_override = glass
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_box("Storefront window sill", Vector3(.17,.13,pane_width), Vector3(side*3.1,.27,pane_z), WOOD)
	_box("Shop fascia",Vector3(.24,.62,8.66),Vector3(side*3.1,3.15,z),accent)
	var label := _sign(title,Vector3(side*2.96,3.15,z),1.0,5.3,.011)
	label.rotation.y = -side*PI*.5
	_luminaire(Vector3(x,4.12,z),4.8)
	_light(Vector3(x,3.83,z),8.0,1.0)
	if cafe:
		_cafe(side,z,accent)
	else:
		_shelves(side,z,accent)

func _cafe(side: float,z: float,accent: Color) -> void:
	_wall("Café service counter %s" % side,Vector3(1.13,.91,4.75),Vector3(side*12.7,.46,z),accent)
	_box("Café stone worktop",Vector3(1.26,.105,4.93),Vector3(side*12.7,.954,z),STONE)
	_box("Espresso machine casing",Vector3(.50,.37,.57),Vector3(side*12.7,1.16,z-1.42),INK)
	_box("Espresso machine drip tray",Vector3(.22,.052,.44),Vector3(side*12.34,1.03,z-1.42),WHITE)
	_box("Café display case base",Vector3(.60,.17,1.34),Vector3(side*12.7,1.08,z+.87),INK)
	var case_glass := _box("Café display case glazing",Vector3(.63,.34,1.34),Vector3(side*12.7,1.32,z+.87),WHITE)
	case_glass.material_override = glass
	for i in 5:
		_box("Pastry on tray",Vector3(.21,.10,.15),Vector3(side*12.6,1.20,z+.45+.21*i),Color("#d9954e"))
	_seating(side, z, accent)

func _seating(side: float, z: float, accent: Color) -> void:
	if not cafe_setting:
		var source := preload("res://environment/cafe_setting.glb").instantiate()
		var part := source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		cafe_setting = part.mesh.duplicate() as ArrayMesh
		source.free()
		var cloth: StandardMaterial3D = city._material(Color.WHITE, .88, false, "weave")
		cloth.vertex_color_use_as_albedo = true
		var steel: StandardMaterial3D = city._material(INK, .39)
		steel.metallic = .36
		var finishes := {"Oak": timber, "Upholstery": cloth, "Enamel": steel}
		for index in cafe_setting.get_surface_count():
			var label := cafe_setting.surface_get_material(index).resource_name
			cafe_setting.surface_set_material(index, finishes[label])
	var tables := MultiMesh.new()
	tables.transform_format = MultiMesh.TRANSFORM_3D
	tables.use_colors = true
	tables.mesh = cafe_setting
	tables.instance_count = 3
	for row in tables.instance_count:
		var center := Vector3(side * 7.9, 0, z + (row - 1) * 2.2)
		tables.set_instance_transform(row, Transform3D(Basis.IDENTITY, center + Vector3.UP * .006))
		tables.set_instance_color(row, accent)
		# Keep the original three walking obstacles per setting, in the same order.
		for offset in [0, -1, 1]:
			var at := center + Vector3(offset * .88, .75 if offset == 0 else .44, 0)
			var size := Vector3(1.18,.08,.82) if offset == 0 else Vector3(.43,.076,.42)
			var pose := global_transform.translated_local(at)
			city.building_bounds.append(pose * AABB(-size * .5, size))
	var batch := MultiMeshInstance3D.new()
	batch.name = "West café seating" if side < 0 else "East café seating"
	batch.multimesh = tables
	add_child(batch)

func _shelves(side: float,z: float,accent: Color) -> void:
	var colors: Array[Color] = [Color("#cf814c"),TEAL,Color("#6f80a9"),Color("#cba44f"),Color("#a55661")]
	for x in [9.5,13.4]:
		var center := Vector3(side*x,0,z-.46)
		var backing := _wall("Shop shelving back",Vector3(.13,1.82,5.15),center+Vector3.UP*.92,accent)
		city.building_occluder_cores.append(backing)
		for tier in 4:
			var y := .32+tier*.40
			_box("Shop shelf",Vector3(.75,.064,5.15),center+Vector3(-side*.28,y,0),WOOD)
			for item in 9:
				var tint := colors[(item+2*tier)%colors.size()]
				var at := center+Vector3(-side*.37,y+.032,-2.22+item*.54)
				if side < 0:
					_book(at, tint, .18+.032*((item+tier*2)%4), .074+.020*((item+tier)%3))
					_book(at+Vector3.BACK*.13, colors[(item+1)%colors.size()], .22+.029*(item%4), .091)
				else:
					var height := .14+.040*((item+tier)%4)
					_box("Toy carton",Vector3(.28,height,.31),at+Vector3.UP*height*.5,tint)
					_box("Toy carton illustrated panel",Vector3(.009,height*.54,.19),
						at+Vector3(-side*.142,height*.52,0),tint.lightened(.42))
	if side > 0:
		_toy_display(z)
	_wall("Shop checkout counter %s" % side,Vector3(1.3,1.0,.65),Vector3(side*5.7,.51,z+2.70),accent)
	_box("Checkout worktop",Vector3(1.4,.08,.74),Vector3(side*5.7,1.03,z+2.70),WOOD)
	_box("Checkout display",Vector3(.28,.22,.11),Vector3(side*5.6,1.18,z+2.74),INK)

func _book(at: Vector3, color: Color, height: float, thickness: float) -> void:
	var center := at+Vector3.UP*(height*.5)
	_box("Book page block",Vector3(.222,height-.012,thickness-.012),
		center+Vector3(-.007,0,0),WHITE)
	_box("Book spine",Vector3(.029,height,thickness),center+Vector3.RIGHT*.110,color)
	for edge in [-1,1]:
		_box("Book cover",Vector3(.232,height,.008),
			center+Vector3(-.010,0,edge*(thickness*.5-.004)),color)
	_box("Spine title band",Vector3(.009,.025,thickness*.63),
		center+Vector3(.128,height*.23,0),color.lightened(.55))

func _toy_display(z: float) -> void:
	_wall("Toy display plinth",Vector3(3.35,.72,1.20),Vector3(7.0,.37,z-1.98),TEAL)
	_box("Toy display tabletop",Vector3(3.41,.065,1.25),Vector3(7.0,.757,z-1.98),WOOD)
	const ToyShop := preload("res://environment/toy_shop.gd")
	var display := ToyShop.new()
	add_child(display)
	display.position = Vector3(7.0,.791,z-1.98)
	display.build_table_display(city)

func _light(at: Vector3, reach: float, energy: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	add_child(light)
	light.position = at
	light.light_color = Color("#ffe4c1")
	light.light_energy = energy
	light.omni_range = reach
	light.distance_fade_enabled = true
	light.distance_fade_begin = 28.0
	return light

func _luminaire(at: Vector3, width := 1.80, diffuser: Material = null) -> void:
	_box("Luminaire housing",Vector3(width+.08,.11,.26),at+Vector3.UP*.055,INK)
	_box("Opal luminaire diffuser",Vector3(width,.042,.19),at,WHITE).material_override = diffuser if diffuser else opal

func _sign(title: String, at: Vector3, side: float, width: float, pixel: float) -> Label3D:
	var label: Label3D = city._road_sign_text(self,title,at,pixel,WHITE)
	label.rotation.y = PI if side < 0 else 0.0
	label.double_sided = false
	city._size_world_sign(label,width)
	return label

func _wall(title: String,size: Vector3,at: Vector3,color: Color) -> MeshInstance3D:
	var part := _box(title,size,at,color)
	city.building_bounds.append(part.global_transform * part.get_aabb())
	return part

func _floor(title: String,size: Vector3,at: Vector3,color: Color) -> MeshInstance3D:
	return city._make_driving_surface(title,size,at,color,false,self)

func _box(title: String,size: Vector3,at: Vector3,color: Color) -> MeshInstance3D:
	var finish: Material
	if color == BRICK:
		finish = masonry
	elif color == WOOD:
		finish = timber
	elif share_box_finishes:
		finish = static_box_finishes.get(color)
		if finish == null:
			finish = city._material(color)
			static_box_finishes[color] = finish
	else:
		finish = city._material(color)
	return city._make_box(title,size,at,color,false,self,finish)
