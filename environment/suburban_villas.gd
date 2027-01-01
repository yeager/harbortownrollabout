extends Node3D
const Winter := preload("res://environment/winter_facade_lights.gd")

const LOTS := [-405.0, -386.0, -367.0, -348.0]
const FRONT_Z := -67.4
const CURB_Z := -56.3
const DRIVEWAY_OFFSET := 5.35
const DRIVEWAY_WIDTH := 3.65
const MAP_STOP := Vector3(LOTS[1] + DRIVEWAY_OFFSET, .09, -62.0)
const SIDING := [Color("#a44738"), Color("#d9b26c"), Color("#647e78"), Color("#c1c2b1")]
const ROOFING := [Color("#4a4140"), Color("#9c5746"), Color("#484e55"), Color("#815448")]
const TRIM := Color("#eee6d6")
const TIMBER := Color("#957b60")
const BULBS := [Color("#ffde9e"), Color("#ffbc58"), Color("#ed4836"), Color("#57b993")]
const HOUSE_LIGHTS := [[0], [1, 0, 1], [3, 0], [0, 2, 1, 3]]
const PARKED_CARS := [preload("res://vehicles/classic_estate.glb"), preload("res://vehicles/classic_fastback.glb")]

var world: Node3D
var winter_trim := Node3D.new()
var flower_heads := Node3D.new()
var window_glass := StandardMaterial3D.new()
var porch_glass := StandardMaterial3D.new()
var bulb_finishes: Array[StandardMaterial3D] = []
var ridge_finishes: Array[ShaderMaterial] = []
var roof_finishes: Array[ShaderMaterial] = []
var bulb_positions: Array[PackedVector3Array] = [[], [], [], []]
var entry_lights: Array[OmniLight3D] = []
var spruce_finish := ShaderMaterial.new()
var rendered_snow := INF
var rendered_dusk := INF
var rendered_decoration := INF
var plant_mesh := SphereMesh.new()
var flower_parts: Array[Transform3D] = []
var flower_colors := PackedColorArray()

func build(city: Node3D) -> void:
	name = "SuburbanVillas"
	world = city
	spruce_finish.shader = preload("res://environment/garden_spruce.gdshader")
	winter_trim.name = "Winter decorations"
	flower_heads.name = "Flower heads"
	add_child(winter_trim)
	add_child(flower_heads)
	plant_mesh.radial_segments = 10
	plant_mesh.rings = 6
	window_glass.albedo_color = Color("#647c87")
	window_glass.roughness = .26
	window_glass.emission_enabled = true
	window_glass.emission = Color("#ffbf79")
	porch_glass.albedo_color = Color("#bfc1ad")
	porch_glass.roughness = .33
	porch_glass.emission_enabled = true
	porch_glass.emission = Color("#ffd394")
	for index in LOTS.size():
		_build_lot(index)
	_batch_blossoms()
	_build_residents()
	_batch_lights()
	update_lights(false, 0.0)

func _build_residents() -> void:
	for index in 2:
		var pavement := Vector3(LOTS[1 + index * 2] - 1.7, 0, -58.4)
		var coat: Color = [Color("#886761"), Color("#527787")][index]
		world._make_walker("Villa resident", pavement.x, pavement.z, 1 if index == 0 else -1, coat, Color("#3f424c"))
		var resident: Dictionary = world.walker_data.back()
		var actor: Node3D = resident.actor
		actor.add_to_group("villa_residents")
		actor.position.y = world._foot_height(pavement.x, pavement.z)
		resident.stretch = Vector2(pavement.x - 6.0, pavement.x + 6.0)
		resident.speed = 1.05 + .12 * index

func update_lights(winter: bool, night: float, snow_cover := 0.0) -> void:
	if winter_trim.visible != winter:
		winter_trim.visible = winter
		flower_heads.visible = not winter
	if snow_cover != rendered_snow:
		rendered_snow = snow_cover
		spruce_finish.set_shader_parameter("snow_cover", snow_cover)
		for finish in ridge_finishes:
			finish.set_shader_parameter("snow_cover", snow_cover)
		for finish in roof_finishes:
			finish.set_shader_parameter("snow_cover", snow_cover)
	# A season switch can happen without any change in daylight.
	var strength := Winter.decoration_strength(winter, night)
	if strength != rendered_decoration:
		rendered_decoration = strength
		for finish in bulb_finishes:
			finish.emission_energy_multiplier = 1.93 * strength
	var dusk := smoothstep(.05, .82, night)
	if dusk == rendered_dusk:
		return
	rendered_dusk = dusk
	window_glass.emission_energy_multiplier = dusk * .92
	porch_glass.emission_energy_multiplier = dusk * 1.65
	for lamp in entry_lights:
		lamp.visible = dusk > .015
		lamp.light_energy = .80 * dusk

func _build_lot(index: int) -> void:
	var lot := Node3D.new()
	var number := str(12 + index * 2)
	lot.name = "Villa " + number
	var setback: float = [0.0, -.8, .55, -1.15][index]
	lot.position = Vector3(LOTS[index], -.19, FRONT_Z + setback)
	add_child(lot)
	var width: float = [9.0, 8.5, 10.0, 8.8][index]
	var depth: float = [7.6, 8.8, 6.6, 8.0][index]
	var two_storeys := index % 2 == 1
	var wall_height := 5.55 if two_storeys else 3.17
	var pitch: float = [.49, .34, .19, .61][index]
	var siding: Color = SIDING[index]
	var roof: Color = ROOFING[index]
	var wall_center := Vector3(-1.65, wall_height * .5 + .25, -depth * .5)
	_box(lot, "Stone foundation", Vector3(width + .10, .33, depth + .10), wall_center * Vector3(1, 0, 1) + Vector3.UP * .165, Color("#90908b"))
	# Keep horizontal seams in the filtered board shader. Raised strips flicker
	# as the underside of each course becomes narrower than one screen pixel.
	var first_lap: float = [100.0, 100.0, .49, 3.31][index]
	var course := .19 if index == 2 else .23
	var boards := ShaderMaterial.new()
	boards.shader = preload("res://environment/villa_boards.gdshader")
	boards.set_shader_parameter("paint", siding)
	boards.set_shader_parameter("origin", lot.to_global(Vector3(-1.65 - width * .5, 0, 0)))
	boards.set_shader_parameter("first_lap", first_lap)
	boards.set_shader_parameter("course", course)
	var walls := _box(lot, "Painted timber walls", Vector3(width, wall_height, depth), wall_center, siding)
	walls.material_override = boards
	var house_bounds := AABB(lot.to_global(Vector3(-1.65 - width * .5, 0, -depth)), Vector3(width, wall_height + 2.2, depth))
	world.building_bounds.append(house_bounds)
	var eave := wall_height + .25
	var roof_finish := _roof(lot, index, width, depth, eave, pitch, siding, roof, boards)
	if index != 3:
		for side in [-1, 1]:
			_box(lot, "Painted corner board", Vector3(.14, wall_height, .12), Vector3(-1.65 + side * (width * .5 - .05), wall_height * .5 + .25, .058), TRIM)
	if index != 2:
		_fit_chimney(lot, index, width, depth, eave, pitch)
	var windows := WindowBatch.new()
	for side in [-1, 1]:
		var cladding_x: float = -1.65 + side * width * .5
		if index == 0:
			_batch_villa12_battens(lot, side, width, depth, wall_height, pitch, siding)
		var window_at := Vector3(cladding_x, 2.07, -depth * .73)
		_side_window(lot, windows, window_at, side, Vector2(1.38, 1.16), index == 3)
		if two_storeys:
			_side_window(lot, windows, Vector3(cladding_x, 4.34, -depth * .38), side,
				Vector2(1.25, 1.44) if index == 1 else Vector2(.96, 1.24), index == 3)
	if index == 0:
		_batch_villa12_battens(lot, 0, width, depth, wall_height, pitch, siding)
		_villa12_rear_gable_window(lot, depth, eave)
	var front_windows := [
		[Vector4(-4.45, 1.94, 1.68, 1.52), Vector4(1.1, 1.94, 1.68, 1.52)],
		[Vector4(-4.30, 1.90, 1.36, 1.65), Vector4(.83, 1.90, 1.36, 1.65)],
		[Vector4(-4.56, 1.69, 2.64, 1.39), Vector4(.87, 2.04, 2.21, .99)],
		[Vector4(-4.35, 1.86, 2.08, 1.42), Vector4(.53, 2.07, .77, 1.36), Vector4(1.62, 2.07, .77, 1.36)]
	]
	for window: Vector4 in front_windows[index]:
		var window_z := .06
		if index == 2 and window.x < 0:
			_box(lot, "Projecting bay", Vector3(2.90, 2.10, .48), Vector3(window.x, 1.47, .22), siding.darkened(.08)).material_override = boards
			var cap := _box(lot, "Bay roof", Vector3(3.02, .12, .62), Vector3(window.x, 2.55, .21), roof)
			cap.material_override = roof_finish
			window_z = .47
		windows.add(Vector3(window.x, window.y, window_z), Vector2(window.z, window.w))
		if index == 0:
			for side in [-1, 1]:
				_box(lot, "Painted shutter", Vector3(.28, 1.30, .08), Vector3(window.x + side * .98, window.y, .091), Color("#77909a"))
	if two_storeys:
		if index == 1:
			_box(lot, "Storey band", Vector3(width, .085, .116), Vector3(-1.65, 3.13, .055), siding.darkened(.12))
		for window_x in ([-1.65, 1.0] if index == 1 else [-4.18, .96]):
			var size := Vector2(1.32, 1.24) if index == 1 else Vector2(1.91, 1.38)
			windows.add(Vector3(window_x, 4.34, .06), size)
	elif index == 0:
		windows.add(Vector3(-1.65, eave + .55, .066), Vector2(.74, .67))
	# Face the rear glazing away from the lot, clear of the vertical battens.
	var rear_z := -depth - .06
	if index == 2:
		# The taller end of the single-pitch roof leaves space for a clerestory.
		for x in [-3.96, .66]:
			windows.add_picture_window(Vector3(x, 1.63, rear_z), 2.16)
		windows.add_picture_window(Vector3(-3.96, 3.58, rear_z), 1.06)
	else:
		var lower := Vector2(1.48, 1.26)
		if two_storeys:
			lower = Vector2(1.36, 1.65) if index == 1 else Vector2(1.70, 1.42)
		for x in [-3.96, .66]:
			windows.add(Vector3(x, 1.86, rear_z), lower, -1)
			if two_storeys:
				windows.add(Vector3(x, 4.34, rear_z), Vector2(1.32, 1.24), -1)
	if index in [1, 2]:
		windows.add_rear_casings()
	elif index == 3:
		windows.add_garden_doors(Vector3(-1.65, 1.53, rear_z))
		_villa18_trim(lot, width, depth, wall_height, first_lap, windows)
	var pane := QuadMesh.new()
	pane.size = Vector2.ONE
	pane.material = window_glass
	WindowBatch.install_mesh(lot, "Side glazing", windows.side_panes, pane)
	windows.install(lot, world._material(TRIM), world.ward_glass, world._material(Color("#b2aaa0")), index)
	if index == 1:
		_box(lot, "Balcony door frame", Vector3(1.18, 1.82, .13), Vector3(-4.06, 4.47, .06), TRIM)
		_box(lot, "Balcony door glazing", Vector3(.94, 1.53, .035), Vector3(-4.06, 4.53, .132), Color.WHITE).material_override = window_glass
		_box(lot, "Balcony slab", Vector3(3.16, .18, 1.02), Vector3(-4.06, 3.48, .50), Color("#827463"))
		_balcony_rail(lot, index)
	var door_x := -1.65
	_box(lot, "Front door frame", Vector3(1.31, 2.26, .16), Vector3(door_x, 1.39, .06), TRIM)
	var entrance := preload("res://environment/villa_door.glb").instantiate()
	var door := entrance.find_child("Front door", true, false) as MeshInstance3D
	door.owner = null
	door.reparent(lot, false)
	entrance.free()
	door.position = Vector3(door_x, .34, .17)
	var paint: Color = [Color("#314d58"), Color("#6c352b"), Color("#343c3e"), Color("#4d6153")][index]
	for surface in door.mesh.get_surface_count():
		match door.mesh.surface_get_material(surface).resource_name:
			"Paint": door.set_surface_override_material(surface, world._material(paint, .51))
			"Glazing": door.set_surface_override_material(surface, window_glass)
	var plate := _box(lot, "House number plate", Vector3(.31, .22, .047), Vector3(door_x - .88, 1.91, .067), Color("#303e4b"))
	var address: Label3D = world._station_sign(number, Vector3(0, 0, .026), .0030, Color("#fff4df"), 0, plate)
	address.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var porch_width: float = [2.56, 8.82, 1.94, 3.16][index]
	var porch_depth: float = [1.82, 1.54, 1.12, 2.05][index]
	if index == 0 or index == 3:
		var slope := .40 if index == 0 else .24
		for side in [-1, 1]:
			var panel := _box(lot, "Gabled porch roof", Vector3(porch_width * .5 / cos(slope), .16, porch_depth), Vector3(door_x + side * porch_width * .25, 2.78 + tan(slope) * porch_width * .25, porch_depth * .44), roof)
			panel.rotation.z = -side * slope
			panel.material_override = roof_finish
	else:
		var canopy := _box(lot, "Entrance canopy", Vector3(porch_width, .16, porch_depth), Vector3(door_x, 2.78, porch_depth * .44), roof)
		canopy.rotation.x = .13 if index == 1 else .035
		canopy.material_override = roof_finish
	if index == 1:
		_veranda(lot, door_x)
	elif index != 2:
		for side in [-1, 1]:
			var post_width := .23 if index == 3 else .13
			_box(lot, "Porch post", Vector3(post_width, 2.52, post_width), Vector3(door_x + side * (porch_width * .5 - .19), 1.47, porch_depth * .79), TRIM)
	for step in 3:
		_box(lot, "Entrance step", Vector3(2.18, .12, 1.66 - .26 * step), Vector3(door_x, .06 + .11 * step, .92 - .14 * step), Color("#a49d8f"))
	var garland_at := Vector3(-4.06, 4.32, 1.035) if index == 1 \
		else Vector3(door_x, 2.69, porch_depth * .93)
	_winter_garland(lot, garland_at, 3.0 if index == 1 else porch_width - .27, index)
	var lantern_at := Vector3(door_x + .83, 2.12, .19)
	var lantern_size: Vector2 = [Vector2(.17,.29), Vector2(.20,.22), Vector2(.13,.34), Vector2(.19,.25)][index]
	var lantern_metal: Color = [Color("#343735"), Color("#705b43"), Color("#364847"), Color("#454b50")][index]
	_box(lot, "Porch lamp wall plate", Vector3(lantern_size.x + .032, lantern_size.y + .044, .048),
		lantern_at - Vector3.BACK * .065, lantern_metal)
	var sconce := _box(lot, "Porch lamp diffuser", Vector3(lantern_size.x, lantern_size.y, .128),
		lantern_at, Color.WHITE)
	sconce.material_override = porch_glass
	for end in [-1, 1]:
		var cap_height := .035 if end < 0 or index % 2 == 0 else .058
		_box(lot, "Porch lamp cap", Vector3(lantern_size.x + .052, cap_height, .177),
			lantern_at + Vector3.UP * end * lantern_size.y * .5, lantern_metal)
	for side in [-1, 1]:
		_box(lot, "Porch lamp frame", Vector3(.016, lantern_size.y, .020),
			lantern_at + Vector3(side * lantern_size.x * .46, 0, .069), lantern_metal)
	var light := OmniLight3D.new()
	light.position = Vector3(door_x + .77, 2.04, .42)
	light.light_color = Color("#ffd8a2")
	light.omni_range = 4.0
	light.distance_fade_enabled = true
	light.distance_fade_begin = 30.0
	light.distance_fade_length = 8.0
	lot.add_child(light)
	entry_lights.append(light)
	_grounds(lot, index)

func _winter_garland(lot: Node3D, center: Vector3, width: float, index: int) -> void:
	var count := ceili(width / .115)
	var sag: float = [.21, .28, .12, .18][index]
	for piece in count + 1:
		var t := float(piece) / count
		var curve := 4.0 * t * (1.0 - t)
		var at := lot.to_global(center + Vector3(width * (t - .5), -sag * curve, 0))
		var green := Color("#2b5034").lightened(.04 * (piece % 3))
		_plant(winter_trim, at, Vector3(.19, .10, .115), green)
		if piece % 3 == 0:
			_bulb(at + Vector3(0, -.018, .062), _house_light(index, piece))

func _fit_chimney(lot: Node3D, index: int, width: float, depth: float, eave: float, pitch: float) -> void:
	var offset: float = {0: 1.05, 1: -1.15, 3: 1.22}[index]
	var roof_run := width * .5 + (.40 if index == 1 else 0.0)
	var peak := tan(pitch) * width * .5
	var slope := atan(peak / roof_run)
	var roof_y := eave + peak - absf(offset) * tan(slope)
	if index != 1:
		roof_y += .085 / cos(pitch)
	var base := Vector3(-1.65 + offset, roof_y, -depth * .58)
	var brick: Color = {0: Color("#995a47"), 1: Color("#b27957"), 3: Color("#82524a")}[index]
	var flashing := _box(lot, "Chimney flashing", Vector3(.99, .055, .88), base + Vector3.UP * .018, Color("#586164"))
	flashing.rotation.z = -signf(offset) * slope
	_box(lot, "Brick chimney", Vector3(.69, 1.41, .61), base + Vector3.UP * .31, brick)
	var joints: Array[Transform3D] = []
	for joint in 6:
		joints.append(Transform3D(Basis.from_scale(Vector3(.697, .018, .617)),
			base + Vector3.UP * (.19 + .138 * joint)))
	WindowBatch.install_boxes(lot, "Chimney mortar joints", joints, world._material(brick.lightened(.28)))
	_box(lot, "Chimney cap", Vector3(.84, .094, .75), base + Vector3.UP * 1.04, Color("#625c55"))
	for flue_x in ([-.17, .17] if index == 3 else [0.0]):
		_box(lot, "Chimney flue", Vector3(.24, .15, .25), base + Vector3(flue_x, 1.14, 0), Color("#383532"))

func _batch_villa12_battens(lot: Node3D, side: int, width: float, depth: float, wall_height: float, pitch: float, siding: Color) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(siding.lightened(.10)))
	var unit := BoxMesh.new()
	unit.size = Vector3.ONE
	var height := wall_height - .06
	var middle_y := wall_height * .50 + .25
	if side != 0:
		var wall_x := -1.65 + side * width * .50
		for board in range(1, floori(depth / .36)):
			var size := Vector3(.034, height, .045)
			var at := Vector3(wall_x, middle_y, -.36 * board)
			surface.append_from(unit, 0, Transform3D(Basis.from_scale(size), at))
	else:
		for board in range(1, floori(width / .36)):
			var x := -1.65 - width * .50 + .36 * board
			var top := wall_height + .25 + tan(pitch) * (width * .50 - absf(x + 1.65)) - .06
			var spans: Array[Vector2] = [Vector2(.28, top)]
			if absf(x + 1.65) < .57:
				spans = [Vector2(.28, wall_height + .25 + .08), Vector2(wall_height + .25 + .89, top)]
			for span in spans:
				if span.y <= span.x: continue
				var size := Vector3(.045, span.y - span.x, .034)
				var at := Vector3(x, (span.x + span.y) * .5, -depth - .017)
				surface.append_from(unit, 0, Transform3D(Basis.from_scale(size), at))
	var battens := MeshInstance3D.new()
	battens.name = "Rear siding battens" if side == 0 else "Side siding battens %d" % side
	battens.mesh = surface.commit()
	lot.add_child(battens)

func _villa12_rear_gable_window(lot: Node3D, depth: float, eave: float) -> void:
	var center := Vector3(-1.65, eave + .485, -depth - .074)
	var width := .94
	var height := .69
	var frame := SurfaceTool.new()
	frame.begin(Mesh.PRIMITIVE_TRIANGLES)
	frame.set_material(world._material(TRIM, .62))
	var unit := BoxMesh.new()
	unit.size = Vector3.ONE
	for side in [-1, 1]:
		frame.append_from(unit, 0, Transform3D(Basis.from_scale(Vector3(.105, height, .09)), center + Vector3(side * (width - .105) * .5, 0, 0)))
		frame.append_from(unit, 0, Transform3D(Basis.from_scale(Vector3(width - .20, .105, .09)), center + Vector3(0, side * (height - .105) * .5, 0)))
	frame.append_from(unit, 0, Transform3D(Basis.from_scale(Vector3(width + .14, .065, .20)), center + Vector3(0, -height * .5 - .045, -.025)))
	var surround := MeshInstance3D.new()
	surround.name = "Rear gable window frame and sill"
	surround.mesh = frame.commit()
	lot.add_child(surround)
	_box(lot, "Rear gable glazing", Vector3(width - .21, height - .21, .018), center + Vector3(0, 0, -.052), Color.WHITE).material_override = window_glass

func _side_window(lot: Node3D, windows: WindowBatch, at: Vector3, side: int, size: Vector2, divided: bool) -> void:
	# A real opening has four frame rails and recessed glazing. Keep the rails
	# and folded sill in one surface so the extra shape costs no extra draws.
	var frame := SurfaceTool.new()
	frame.begin(Mesh.PRIMITIVE_TRIANGLES)
	frame.set_material(world._material(TRIM, .62))
	var unit := BoxMesh.new()
	unit.size = Vector3.ONE
	var bar := .105
	for edge in [-1, 1]:
		var jamb := Vector3(.12, size.y, bar)
		var jamb_at := at + Vector3(side * .023, 0, edge * (size.x-bar)*.5)
		frame.append_from(unit, 0, Transform3D(Basis.from_scale(jamb), jamb_at))
		var rail := Vector3(.12, bar, size.x-2*bar-.008)
		var rail_at := at + Vector3(side * .023, edge * (size.y-bar)*.5, 0)
		frame.append_from(unit, 0, Transform3D(Basis.from_scale(rail), rail_at))
	if divided:
		# Match the offset crossbars on the front and rear sashes.
		frame.append_from(unit, 0, Transform3D(Basis.from_scale(Vector3(.046, size.y - .20, .062)),
			at + Vector3(side * .056, 0, 0)))
		frame.append_from(unit, 0, Transform3D(Basis.from_scale(Vector3(.046, .062, size.x - .20)),
			at + Vector3(side * .059, .20, 0)))
	var sill_size := Vector3(.25, .035, size.x+.12)
	var sill_at := at + Vector3(side * .077, -size.y*.5-.035, 0)
	var sill_basis := Basis(Vector3.BACK, -side * deg_to_rad(12)).scaled_local(sill_size)
	frame.append_from(unit, 0, Transform3D(sill_basis, sill_at))
	# The downturned nose gives rainwater a drip edge beyond the cladding.
	frame.append_from(unit, 0, Transform3D(Basis.from_scale(Vector3(.026,.054,size.x+.112)),
		at + Vector3(side * .199, -size.y*.5-.071, 0)))
	var casing := MeshInstance3D.new()
	casing.name = "Side window frame and sill"
	casing.mesh = frame.commit()
	lot.add_child(casing, true)
	# Only the exterior face is visible in the recessed opening.
	var facing := Basis(Vector3.UP, side * PI * .5)
	var scale_pane := Vector3(size.x - .19, size.y - .18, 1)
	windows.side_panes.append(Transform3D(facing.scaled_local(scale_pane), at + facing.z * .047))

func _downspout(lot: Node3D, inlet: Vector3, wall: Vector3, color: Color) -> void:
	var finish: StandardMaterial3D = world._material(color, .55)
	var offset := Vector3(wall.x, inlet.y - .38, wall.z)
	var outlet := Vector3(wall.x, .29, wall.z)
	world._tube_between(lot, inlet, offset, .043, finish)
	world._tube_between(lot, offset, outlet, .043, finish)
	world._tube_between(lot, outlet, outlet + Vector3(0, -.09, .17), .043, finish)
	for fraction in [.25, .65]:
		var at := outlet.lerp(offset, fraction)
		_box(lot, "Downspout wall bracket", Vector3(.125, .044, .15), at - Vector3.BACK * .026, color.darkened(.13))

func _roof(lot: Node3D, index: int, width: float, depth: float, eave: float, pitch: float, siding: Color, roof: Color, boards: ShaderMaterial) -> ShaderMaterial:
	var finish := ShaderMaterial.new()
	# Only 16 and 18 have closed panels. Forward+ changes pixels at
	# their eaves when back faces are culled.
	finish.shader = preload("res://environment/villa_roof.gdshader")
	if index >= 2 and RenderingServer.get_current_rendering_method() == "gl_compatibility":
		finish.shader = preload("res://environment/villa_closed_roof.gdshader")
	finish.set_shader_parameter("roof_color", roof)
	finish.set_shader_parameter("tiled", index == 1 or index == 3)
	roof_finishes.append(finish)
	var left := -1.65 - width * .5
	var right := -1.65 + width * .5
	var peak := tan(pitch) * width * .5
	if index == 1:
		# Hipped roof with a ridge running from the street toward the garden.
		var a := Vector3(left - .40, eave, .45)
		var b := Vector3(right + .40, eave, .45)
		var c := Vector3(right + .40, eave, -depth - .45)
		var d := Vector3(left - .40, eave, -depth - .45)
		var front_peak := Vector3(-1.65, eave + peak, -depth * .25)
		var rear_peak := Vector3(-1.65, eave + peak, -depth * .75)
		_triangles(lot, "Hipped tile roof", [a,front_peak,b, b,rear_peak,c, b,front_peak,rear_peak, c,rear_peak,d, d,front_peak,a, d,rear_peak,front_peak], finish)
		_ridge_caps(lot, (front_peak + rear_peak)*.5 - Vector3.UP*.058, depth*.5, finish, b-front_peak)
		for z in [.45, -depth - .45]:
			_box(lot, "Hip roof gutter", Vector3(width + .83, .13, .15), Vector3(-1.65, eave - .06, z), TRIM)
		for x in [left - .40, right + .40]:
			_box(lot, "Hip roof gutter", Vector3(.15, .13, depth + .90), Vector3(x, eave - .06, -depth * .5), TRIM)
		_downspout(lot, Vector3(right + .40, eave - .12, .37), Vector3(right - .17, 0, .13), TRIM)
	elif index == 2:
		var step := tan(pitch) * width
		var panel := _box(lot, "Single-slope metal roof", Vector3((width + .86) / cos(pitch), .22, depth + 1.0), Vector3(-1.65, eave + step * .5 + .07, -depth * .5), roof)
		panel.material_override = finish
		panel.rotation.z = -pitch
		var gutter_y := eave - .43 * tan(pitch) - .08
		_box(lot, "Metal roof gutter", Vector3(.15, .14, depth + .92), Vector3(right + .44, gutter_y, -depth * .5), roof)
		_downspout(lot, Vector3(right + .44, gutter_y - .06, .38), Vector3(right - .20, 0, .12), roof)
		_box(lot, "Tall side wall", Vector3(.13, step, depth), Vector3(left, eave + step * .5, -depth * .5), siding).material_override = boards
		for z in [0.0, -depth]:
			_triangles(lot, "Sloping wall head", [Vector3(left,eave,z), Vector3(right,eave,z), Vector3(left,eave + step,z)], boards, z == 0.0)
		# Fold along the fall of the sheet so runoff reaches the low gutter.
		var sheet := panel.mesh as BoxMesh
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.append_from(sheet, 0, Transform3D.IDENTITY)
		var rib := BoxMesh.new()
		rib.size = Vector3(sheet.size.x, .032, .022)
		var courses := roundi(sheet.size.z / .475)
		for seam in range(1, courses):
			var z := sheet.size.z * (float(seam) / courses - .5)
			surface.append_from(rib, 0, Transform3D(Basis.IDENTITY, Vector3(0, (sheet.size.y + rib.size.y) * .5, z)))
		panel.mesh = surface.commit()
		finish.set_shader_parameter("coated_steel", true)
	else:
		for z in [0.0, -depth]:
			_triangles(lot, "Timber gable", [Vector3(left,eave,z), Vector3(right,eave,z), Vector3(-1.65,eave+peak,z)], boards, z == 0.0)
		for side in [-1, 1]:
			var run := width * .50 + .40
			var roof_at := Vector3(-1.65 + side * run * .50, eave + peak - tan(pitch) * run * .50, -depth * .50)
			var panel_size := Vector3(run / cos(pitch), .17, depth + .90)
			var panel := _box(lot, "Roof tiles", panel_size, roof_at, roof)
			if index == 0:
				panel.mesh = _villa12_roof_courses(panel_size)
			panel.material_override = finish
			panel.rotation.z = -side * pitch
			var fascia := _box(lot, "Painted verge", Vector3(run / cos(pitch), .15, .11), roof_at + Vector3.BACK * (depth * .50 + .42), TRIM)
			fascia.rotation.z = panel.rotation.z
			var gutter_y := eave - .40 * tan(pitch) - .09
			var gutter_x: float = -1.65 + side * run
			_box(lot, "Eave gutter", Vector3(.14, .13, depth + .8), Vector3(gutter_x, gutter_y, -depth * .5), Color("#575754"))
			var wall_x: float = -1.65 + side * (width * .50 - .19)
			_downspout(lot, Vector3(gutter_x, gutter_y - .06, .32), Vector3(wall_x, 0, .12), Color("#575754"))
	if index == 3:
		_ridge_caps(lot, Vector3(-1.65,eave+peak-.018,-depth*.5), depth+.96, finish)
	for i in 29:
		var x := lerpf(left - .34, right + .34, i / 28.0)
		var y := eave + tan(pitch) * (width * .5 - absf(x + 1.65))
		if index == 1:
			y = eave
		elif index == 2:
			y = eave + tan(pitch) * (right - x)
		_bulb(lot.to_global(Vector3(x, y - .10, .53)), _house_light(index, i))
	return finish

func _ridge_caps(lot: Node3D, at: Vector3, span: float, roof: ShaderMaterial, hip := Vector3.ZERO) -> void:
	var count := roundi(span / .34)
	var step := span / count
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://environment/villa_roof.gdshader")
	finish.set_shader_parameter("roof_color", roof.get_shader_parameter("roof_color"))
	# A curved cap has no double-roll pattern. Keep the roof paint and snow.
	finish.set_shader_parameter("tiled", false)
	ridge_finishes.append(finish)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SEGMENTS := 10
	for i in SEGMENTS + 1:
		var angle := PI * i / SEGMENTS
		var radial := Vector3(cos(angle),sin(angle),0)
		surface.set_normal((radial - Vector3.BACK * (.017 / (step + .04))).normalized())
		surface.add_vertex(radial * .15 + Vector3.FORWARD * (step + .04) * .5)
		surface.add_vertex(radial * .167 + Vector3.BACK * (step + .04) * .5)
		if i < SEGMENTS:
			for corner in [0,1,2,2,1,3]:
				surface.add_index(i * 2 + corner)
	# On a hipped roof every narrow end sits under a lip or junction cap.
	for side: int in [-1,1]:
		if side < 0 and hip != Vector3.ZERO:
			continue
		var start := (SEGMENTS + 1) * (2 if side < 0 or hip != Vector3.ZERO else 3)
		surface.set_normal(Vector3.BACK * side)
		for i in SEGMENTS + 1:
			var angle := PI * i / SEGMENTS
			var radius := .15 if side < 0 else .167
			surface.add_vertex(Vector3(radius*cos(angle),radius*sin(angle),side*(step+.04)*.5))
		for i in range(1,SEGMENTS):
			surface.add_index(start)
			surface.add_index(start+i+int(side > 0))
			surface.add_index(start+i+int(side < 0))
	var tiles := MultiMesh.new()
	tiles.transform_format = MultiMesh.TRANSFORM_3D
	tiles.mesh = surface.commit()
	var hip_count := roundi(hip.length() / step)
	tiles.instance_count = count + 4 * hip_count
	for i in count:
		tiles.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3.BACK*((i+.5)*step-span*.5)))
	if hip_count:
		# The wider lip points downhill over the next tile on each hip.
		var slot := count
		for end: int in [-1,1]:
			var apex := Vector3.BACK * (end * span * .5)
			for side: int in [-1,1]:
				var course := hip * Vector3(side,1,end)
				# Stop at the inner gutter lip so the gutter cannot pierce the end face.
				course = course.limit_length(course.length() - .22)
				var axis := course.normalized()
				var across := Vector3.UP.cross(axis).normalized()
				var orientation := Basis(across, axis.cross(across), axis)
				var scale_z := course.length() / (hip_count * step)
				for i in hip_count:
					var center := apex + course * ((i+.5) / hip_count)
					tiles.set_instance_transform(slot, Transform3D(orientation.scaled_local(Vector3(1,1,scale_z)), center))
					slot += 1
	var ridge := MultiMeshInstance3D.new()
	ridge.name = "Ridge caps"
	ridge.multimesh = tiles
	ridge.material_override = finish
	ridge.position = at
	ridge.visibility_range_end = 48.0
	ridge.visibility_range_end_margin = 5.0
	lot.add_child(ridge)
	if hip_count:
		_hip_junctions(ridge, span, hip)

func _hip_junctions(ridge: MultiMeshInstance3D, span: float, hip: Vector3) -> void:
	# Round crown with a rolled skirt following the three roof planes.
	const SIDES := 20
	const PROFILE := [Vector2(.095,.206), Vector2(.175,.176), Vector2(.239,.114),
		Vector2(.262,.055), Vector2(.274,.031), Vector2(.268,-.006)]
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	shell.add_vertex(Vector3.UP*.214)
	for row in PROFILE.size():
		var ring: Vector2 = PROFILE[row]
		for i in SIDES:
			var angle := TAU*i/SIDES
			var x := ring.x*cos(angle)
			var z := ring.x*sin(angle)
			var drop := -hip.y * maxf(absf(x)/hip.x, z/hip.z)
			var height := ring.y - maxf(0,drop-.058)*smoothstep(.17,.26,ring.x)
			shell.add_vertex(Vector3(x,height,z))
			var a := 1 + row*SIDES + i
			var b := 1 + row*SIDES + (i+1)%SIDES
			if row == 0:
				for vertex in [0,a,b]:
					shell.add_index(vertex)
			else:
				for vertex in [a-SIDES,a,b, a-SIDES,b,b-SIDES]:
					shell.add_index(vertex)
	shell.generate_normals()
	var pair := MultiMesh.new()
	pair.transform_format = MultiMesh.TRANSFORM_3D
	pair.mesh = shell.commit()
	pair.instance_count = 2
	pair.set_instance_transform(0, Transform3D(Basis.IDENTITY, Vector3.BACK*span*.5))
	pair.set_instance_transform(1, Transform3D(Basis(Vector3.UP,PI), Vector3.FORWARD*span*.5))
	var caps := MultiMeshInstance3D.new()
	caps.name = "Three-way hip caps"
	caps.multimesh = pair
	caps.material_override = ridge.material_override
	caps.visibility_range_end = ridge.visibility_range_end
	caps.visibility_range_end_margin = ridge.visibility_range_end_margin
	ridge.add_child(caps)


func _villa12_roof_courses(panel_size: Vector3) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var unit := BoxMesh.new()
	unit.size = Vector3.ONE
	surface.append_from(unit, 0, Transform3D(Basis.from_scale(panel_size), Vector3.ZERO))
	surface.deindex()
	for course in range(1, 16):
		var x := -panel_size.x * .50 + panel_size.x * course / 16.0
		var y := panel_size.y * .50 + .002
		var left_front := Vector3(x - .034, y, -panel_size.z * .50 + .05)
		var left_back := Vector3(x - .034, y, panel_size.z * .50 - .05)
		var crest_front := Vector3(x, y + .015, left_front.z)
		var crest_back := Vector3(x, y + .015, left_back.z)
		var right_front := Vector3(x + .034, y, left_front.z)
		var right_back := Vector3(x + .034, y, left_back.z)
		surface.set_normal(Vector3(-.015, .034, 0).normalized())
		for vertex: Vector3 in [left_front, crest_front, left_back, crest_front, crest_back, left_back]:
			surface.add_vertex(vertex)
		surface.set_normal(Vector3(.015, .034, 0).normalized())
		for vertex: Vector3 in [crest_front, right_front, crest_back, right_front, right_back, crest_back]:
			surface.add_vertex(vertex)
	return surface.commit()

func _triangles(lot: Node3D, label: String, vertices: Array[Vector3], finish: Material, reverse := false) -> void:
	var faces := SurfaceTool.new()
	faces.begin(Mesh.PRIMITIVE_TRIANGLES)
	faces.set_smooth_group(-1)
	# Godot uses clockwise front faces. The street-facing wall looks toward +Z.
	if reverse:
		vertices.reverse()
	for vertex in vertices:
		faces.add_vertex(vertex)
	faces.generate_normals()
	var panel := MeshInstance3D.new()
	panel.name = label
	panel.mesh = faces.commit()
	panel.material_override = finish
	lot.add_child(panel)

class WindowBatch:
	static func _set_parts(group: MultiMesh, parts: Array[Transform3D]) -> void:
		for i in parts.size():
			group.set_instance_transform(i, parts[i])
		# The dummy renderer returns identity for every MultiMesh transform.
		if DisplayServer.get_name() == "headless":
			group.set_meta("source_transforms", parts)

	var side_panes: Array[Transform3D] = []
	var frames: Array[Transform3D] = []
	var panes: Array[Transform3D] = []
	var sills: Array[Transform3D] = []

	func add(at: Vector3, size: Vector2, facing := 1) -> void:
		var out := Vector3.BACK * facing
		frames.append(Transform3D(Basis.from_scale(Vector3(size.x, size.y, .12)), at))
		# Only the exterior face is visible against the solid painted backing.
		var face := Basis(Vector3.RIGHT * facing, Vector3.UP, out)
		panes.append(Transform3D(face.scaled(Vector3(size.x - .19, size.y - .18, 1)), at + out * .078))
		frames.append(Transform3D(Basis.from_scale(Vector3(.062, size.y, .046)), at + out * .085))
		frames.append(Transform3D(Basis.from_scale(Vector3(size.x, .062, .046)), at + out * .088 + Vector3.UP * .20))
		sills.append(Transform3D(Basis.from_scale(Vector3(size.x + .19, .088, .22)),
			at + Vector3.DOWN * size.y * .50 + out * .07))

	func add_picture_window(at: Vector3, height: float) -> void:
		add(at, Vector2(3.38, height), -1)
		# Two slim sidelights frame an uninterrupted central view.
		for side in 2:
			var mullion := at + Vector3(-1.04 if side == 0 else 1.04, 0, -.085)
			frames[-2 + side] = Transform3D(Basis.from_scale(Vector3(.074, height - .04, .056)), mullion)

	func add_garden_doors(at: Vector3) -> void:
		# A single pane keeps the light and blind continuous across both leaves.
		add(at, Vector2(1.80, 2.30), -1)
		frames[-2] = Transform3D(Basis.from_scale(Vector3(.124, 2.30, .055)), at + Vector3(0, 0, -.1))
		var lower := at + Vector3(0, -.855, -.096)
		for side in [-1, 1]:
			frames.append(Transform3D(Basis.from_scale(Vector3(.87, .55, .058)),
				lower + Vector3.RIGHT * side * .45))
			frames.append(Transform3D(Basis.from_scale(Vector3(.57, .25, .026)),
				lower + Vector3(side * .45, 0, -.037)))
		frames.append(Transform3D(Basis.from_scale(Vector3(1.76, .07, .054)), at + Vector3(0, -.56, -.093)))
		# Carry the threshold down to the lawn with two stone treads.
		sills.append(Transform3D(Basis.from_scale(Vector3(2.12, .336, .92)), at + Vector3(0, -1.362, -.45)))
		sills.append(Transform3D(Basis.from_scale(Vector3(2.28, .168, .32)), at + Vector3(0, -1.446, -1.07)))

	func add_rear_casings() -> void:
		# Append after the sash triples so pane indices stay stable.
		for i in panes.size():
			if panes[i].basis.z.z > 0:
				continue
			var sash := frames[i * 3]
			var width := sash.basis.x.length()
			var height := sash.basis.y.length()
			var head := sash.origin + Vector3.UP * (height * .5)
			for side in [-1, 1]:
				var jamb := sash.origin + Vector3(side * (width * .5 + .042), .022, -.012)
				frames.append(Transform3D(Basis.from_scale(Vector3(.084, height - .044, .136)), jamb))
			frames.append(Transform3D(Basis.from_scale(Vector3(width + .21, .14, .15)),
				head + Vector3(0, .07, -.014)))
			# Shed rain toward the garden beyond the face of the head board.
			var slope := Basis(Vector3.RIGHT, -deg_to_rad(10)).scaled_local(Vector3(width + .29, .042, .235))
			frames.append(Transform3D(slope, head + Vector3(0, .151, -.055)))

	func install(lot: Node3D, trim: Material, glass: Material, stone: Material, house: int) -> void:
		# Cover the procedural siding before shading the wall behind each sash.
		if RenderingServer.get_current_rendering_method() == "gl_compatibility":
			trim.render_priority = -1
		install_boxes(lot, "Window frames", frames, trim)
		var pane := QuadMesh.new()
		pane.size = Vector2.ONE
		pane.material = glass
		var rooms := MultiMesh.new()
		rooms.transform_format = MultiMesh.TRANSFORM_3D
		rooms.use_custom_data = true
		rooms.mesh = pane
		rooms.instance_count = panes.size()
		_set_parts(rooms, panes)
		for i in panes.size():
			# The neighbouring narrow lights in the fourth house share one room.
			var room := i - 1 if house == 3 and i >= 2 else i
			if house == 3 and i == panes.size() - 1:
				room -= 2 # Garden doors share the adjacent ground floor room.
			var picture := house == 2 and i >= 2
			if picture:
				# Match the clerestory light and blind to the window below.
				room = 4 if i != 3 else 3
			var light := [1.0, 0.0, 0.42, 0.82, 0.0][(house * 2 + room) % 5] as float
			var blind := float((room + house) % 3 == 0)
			rooms.set_instance_custom_data(i, Color(light, blind, float(picture)))
		var glazing := MultiMeshInstance3D.new()
		glazing.name = "Window panes"
		glazing.multimesh = rooms
		lot.add_child(glazing)
		install_boxes(lot, "Window sills", sills, stone)

	static func install_boxes(lot: Node3D, title: String, parts: Array[Transform3D], finish: Material) -> void:
		var unit := BoxMesh.new()
		unit.size = Vector3.ONE
		unit.material = finish
		install_mesh(lot, title, parts, unit)

	static func install_mesh(lot: Node3D, title: String, parts: Array[Transform3D], unit: Mesh) -> void:
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.mesh = unit
		group.instance_count = parts.size()
		_set_parts(group, parts)
		var panel := MultiMeshInstance3D.new()
		panel.name = title
		panel.multimesh = group
		lot.add_child(panel)

func _villa18_trim(lot: Node3D, width: float, depth: float, height: float, joint: float, windows: WindowBatch) -> void:
	var parts: Array[Transform3D] = []
	# Wrap the change of board direction, stopping the belt at each corner.
	for side in [-1, 1]:
		var x: float = -1.65 + side * width * .5
		var z: float = (side - 1) * depth * .5
		var front := Vector3(-1.65, joint, z + side * .023)
		var flank := Vector3(x + side * .023, joint, -depth * .5)
		parts.append(Transform3D(Basis.from_scale(Vector3(width - .24, .16, .055)), front))
		parts.append(Transform3D(Basis.from_scale(Vector3(.055, .16, depth - .24)), flank))
		for end in [0.0, -depth]:
			var corner := Vector3(x - side * .025, .25 + height * .5, end + (.025 if end < 0 else -.025))
			parts.append(Transform3D(Basis.from_scale(Vector3(.19, height, .19)), corner))
	# Project a painted surround behind each white sash without covering the sill.
	for pane in windows.panes:
		var size := Vector3(pane.basis.x.length() + .33, pane.basis.y.length() + .30, .036)
		var at := pane.origin - pane.basis.z * .096 + Vector3.UP * .06
		parts.append(Transform3D(Basis.from_scale(size), at))
	for pane in windows.side_panes:
		var size := Vector3(pane.basis.x.length() + .39, pane.basis.y.length() + .32, .036)
		var at := pane.origin - pane.basis.z * .024 + Vector3.UP * .04
		parts.append(Transform3D(pane.basis.orthonormalized().scaled_local(size), at))
	# Raised panel surrounds and a lever on the active garden door leaf.
	var door := Vector3(-1.65, .675, -depth - .19)
	for side in [-1, 1]:
		parts.append(Transform3D(Basis.from_scale(Vector3(.68, .36, .018)), door + Vector3.RIGHT * side * .45))
	var latch := Vector3(-1.68, 1.38, -depth - .198)
	parts.append(Transform3D(Basis.from_scale(Vector3(.05, .17, .024)), latch))
	parts.append(Transform3D(Basis.from_scale(Vector3(.034, .034, .068)), latch + Vector3(0, .04, -.04)))
	parts.append(Transform3D(Basis.from_scale(Vector3(.15, .034, .033)), latch + Vector3(-.055, .04, -.075)))
	WindowBatch.install_boxes(lot, "Sage timber trim", parts, world._material(Color("#75877c"), .67))

func _veranda(lot: Node3D, door_x: float) -> void:
	# Two bays flank the existing steps. Keep the centre open to the garden path.
	var paint: Array[Transform3D] = []
	var plinth: Array[Transform3D] = []
	paint.append(Transform3D(Basis.from_scale(Vector3(8.68, .18, .19)), Vector3(door_x, 2.57, 1.19)))
	paint.append(Transform3D(Basis.from_scale(Vector3(8.84, .19, .06)), Vector3(door_x, 2.681, 1.45)))
	for side in [-1, 1]:
		var centre: float = door_x + side * 2.61
		plinth.append(Transform3D(Basis.from_scale(Vector3(3.04, .34, 1.36)), Vector3(centre, .17, .68)))
		for offset in [-1.36, 1.36]:
			var foot := Vector3(centre + offset, .34, 1.19)
			paint.append(Transform3D(Basis.from_scale(Vector3(.18, 2.14, .18)), foot + Vector3.UP * 1.07))
			paint.append(Transform3D(Basis.from_scale(Vector3(.27, .23, .27)), foot + Vector3.UP * .115))
			paint.append(Transform3D(Basis.from_scale(Vector3(.29, .13, .29)), foot + Vector3.UP * 2.075))
		var at := Vector3(centre, .34, 1.19)
		_rail_panel(paint, at, 2.54, 15, false)
		paint.append(Transform3D(Basis.from_scale(Vector3(2.54, .08, .11)), at + Vector3.UP * 1.02))
		var end := Vector3(centre + side * 1.36, .34, .55)
		_rail_panel(paint, end, 1.10, 6, true)
		paint.append(Transform3D(Basis.from_scale(Vector3(.11, .08, 1.1)), end + Vector3.UP * 1.02))
		world.roadside_solids.append(AABB(lot.to_global(Vector3(centre - 1.52, -.2, 0)), Vector3(3.04, 1.60, 1.36)))
	WindowBatch.install_boxes(lot, "Veranda joinery", paint, world._material(TRIM))
	WindowBatch.install_boxes(lot, "Veranda plinths", plinth, world._material(Color("#a49d8f")))

func _balcony_rail(lot: Node3D, index: int) -> void:
	var parts: Array[Transform3D] = []
	# Centre the posts on the slab rim. The cap projects 10 mm on either side.
	const CENTRE := -4.06
	const HALF := 1.52
	const FRONT := .95
	const WALL := .09
	const DECK := 3.57
	const TOP := 4.55
	var post := Basis.from_scale(Vector3(.10, TOP - DECK, .10))
	for offset in [-HALF, 0.0, HALF]:
		parts.append(Transform3D(post, Vector3(CENTRE + offset, (TOP + DECK) * .5, FRONT)))
	parts.append(Transform3D(Basis.from_scale(Vector3(3.16, .07, .12)), Vector3(CENTRE, TOP + .035, FRONT)))
	for side in [-1, 1]:
		var x: float = CENTRE + side * HALF
		parts.append(Transform3D(post, Vector3(x, (TOP + DECK) * .5, WALL)))
		parts.append(Transform3D(Basis.from_scale(Vector3(.12, .07, FRONT - .06)), Vector3(x, TOP + .035, (FRONT - .06) * .5)))
		_rail_panel(parts, Vector3(CENTRE + side * HALF * .5, DECK, FRONT), HALF - .10, 10, false)
		_rail_panel(parts, Vector3(x, DECK, (FRONT + WALL) * .5), FRONT - WALL - .10, 5, true)
	WindowBatch.install_boxes(lot, "Balcony railing", parts, world._material(TRIM))
	Winter.string(lot, PackedVector3Array([
		Vector3(CENTRE - 1.59, TOP + .03, .15), Vector3(CENTRE - 1.59, TOP + .03, FRONT + .07),
		Vector3(CENTRE + 1.59, TOP + .03, FRONT + .07), Vector3(CENTRE + 1.59, TOP + .03, .15)
	]), index)

func _rail_panel(parts: Array[Transform3D], at: Vector3, span: float, count: int, side: bool) -> void:
	var axis := Vector3.BACK if side else Vector3.RIGHT
	var rail := Vector3(.06, .07, span) if side else Vector3(span, .07, .06)
	parts.append(Transform3D(Basis.from_scale(rail), at + Vector3.UP * .115))
	var board := Basis.from_scale(Vector3(.036, .83, .064) if side else Vector3(.064, .83, .036))
	var gap := (span - count * .064) / (count + 1)
	for i in count:
		var offset := (i - (count - 1) * .5) * (.064 + gap)
		parts.append(Transform3D(board, at + axis * offset + Vector3.UP * .565))

func _grounds(lot: Node3D, index: int) -> void:
	var drive_x := DRIVEWAY_OFFSET
	var front: float = world.tram.NORTH - world.TRAM_AVENUE_HALF - 2.8 - lot.position.z
	var back := -5.6
	var slab := Vector3(DRIVEWAY_WIDTH, .09, front - back)
	var driveway: MeshInstance3D = world._make_driving_surface("Villa driveway", slab, Vector3(drive_x, .232, (front + back) * .5), Color.WHITE, false, lot)
	var finish := world.sidewalk_finish.duplicate() as ShaderMaterial
	var dark: Color = [Color("#767062"), Color("#4e5150"), Color("#848780"), Color("#805b4c")][index]
	var light: Color = [Color("#a89b85"), Color("#72746e"), Color("#b6b4a6"), Color("#aa8270")][index]
	var paver_size: Vector2 = [Vector2.ZERO, Vector2(.34,.21), Vector2(.91,1.08), Vector2(.26,.15)][index]
	finish.set_shader_parameter("dark_color", dark)
	finish.set_shader_parameter("light_color", light)
	finish.set_shader_parameter("paving_size", paver_size)
	finish.set_shader_parameter("paving_stagger", .5 if index % 2 == 1 else 0.0)
	if index == 0:
		finish.set_shader_parameter("frequency", 8.0)
		finish.set_shader_parameter("strength", .34)
	world.ground_finishes.append(finish)
	driveway.material_override = finish
	driveway.add_to_group("villa_driveways")
	for x in [drive_x - 1.88, drive_x + 1.88]:
		_box(lot, "Granite driveway edging", Vector3(.13, .09, slab.z - .7), Vector3(x, .24, (front + back) * .5 - .35), Color("#a0998c"))
	# Both garden surfaces end at the back edge of the public sidewalk.
	var path_front := front
	var path: MeshInstance3D = world._make_driving_surface("Garden path", Vector3(1.28,.07,path_front-1.42),
		Vector3(-1.65,.225,(path_front+1.42)*.5), Color.WHITE, false, lot)
	path.material_override = world.sidewalk_finish
	var joints := BoxMesh.new()
	joints.size = Vector3.ONE
	joints.material = world._material(Color("#74716a"), .93)
	var spacing: float = [.56, .82, .42, .67][index]
	var rows := floori((path_front - 1.52) / spacing)
	var paving := MultiMesh.new()
	paving.transform_format = MultiMesh.TRANSFORM_3D
	paving.mesh = joints
	paving.instance_count = rows
	for row in rows:
		var joint_z := 1.52 + spacing * (row + 1)
		var transform := Transform3D(Basis.from_scale(Vector3(1.245, .002, .012)),
			Vector3(-1.65, .261, joint_z))
		paving.set_instance_transform(row, transform)
	var paving_joints := MultiMeshInstance3D.new()
	paving_joints.name = "Garden paving joints"
	paving_joints.multimesh = paving
	paving_joints.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lot.add_child(paving_joints)
	var fence_paint: Color = [TRIM, Color("#b48d58"), Color("#66786a"), Color("#c4b5a6")][index]
	var picket_width: float = [.093, .115, .078, .135][index]
	var picket_height: float = [.73, .80, .87, .75][index]
	var fence: Array[Transform3D] = []
	# Keep every board inside the existing collision spans and leave both entrances open.
	const POST := .14
	for span in [Vector2(-8.1, -2.60), Vector2(-.70, 3.30), Vector2(7.32, 8.45)]:
		var bays := ceili((span.y - span.x - POST) / 2.0)
		var pitch: float = (span.y - span.x - POST) / bays
		var clear := pitch - POST
		var count := ceili(clear / .30)
		var step := clear / count
		var height := picket_height + .26
		for bay in bays + 1:
			var post_x: float = span.x + POST * .5 + bay * pitch
			fence.append(Transform3D(Basis.from_scale(Vector3(POST, height, POST)), Vector3(post_x, height * .5, 8.42)))
			if bay == bays:
				break
			var start := post_x + POST * .5
			for i in count:
				var at := Vector3(start + (i + .5) * step, .53, 8.43)
				fence.append(Transform3D(Basis.from_scale(Vector3(picket_width, picket_height, .06)), at))
			for y in [.36, .71]:
				var at := Vector3(start + clear * .5, y, 8.37)
				fence.append(Transform3D(Basis.from_scale(Vector3(clear, .067, .06)), at))
		for i in ceili((span.y - span.x) / .37):
			var x: float = span.x + .16 + .37 * i
			_bulb(lot.to_global(Vector3(x, .70 - .06 * sin(i * .63), 8.48)), _house_light(index, i))
		world.roadside_solids.append(AABB(lot.to_global(Vector3(span.x, -.45, 8.34)), Vector3(span.y - span.x, 1.55, .16)))
	WindowBatch.install_boxes(lot, "Garden fence", fence, world._material(fence_paint))
	_mailbox(lot, index)
	var bed_widths := [Vector2(2.60, 1.87), Vector2(2.17, 2.80), Vector2(2.98, 2.44), Vector2(2.28, 1.66)][index] as Vector2
	var flowers: Array = [
		[Color("#e4a0b9"), Color("#fff1da")],
		[Color("#ffd574"), Color("#e59a4b")],
		[Color("#9c8ad2"), Color("#d6b7e9")],
		[Color("#e89978"), Color("#f8edce")]
	][index]
	for side in 2:
		var bed_x := -4.6 if side == 0 else 1.0
		var width := bed_widths[side]
		var depth := .80 + .12 * ((index + side) % 3)
		var bed_z := (1.51 if index == 1 else .55) + depth * .5
		_box(lot, "Flower bed mulch", Vector3(width, .16, depth), Vector3(bed_x, .09, bed_z), Color("#503b2c"))
		_box(lot, "Bed edging", Vector3(width + .06, .13, .10), Vector3(bed_x, .115, bed_z + depth * .5), TIMBER)
		var count := roundi(width / .31)
		for plant_index in count:
			var x := bed_x + ((plant_index + .5) / count - .5) * width
			var z := bed_z + .16 * sin(plant_index * 2.46)
			var petal: Color = flowers[(plant_index / 2) % 2]
			_add_blossom(lot.to_global(Vector3(x, .55, z)), petal, plant_index * 1.72)
	for i in 5:
		_plant(lot, Vector3(-6.6 + i * .54, .40, 7.72), Vector3(1.0, .80 + .15 * sin(i), .83), Color("#50704b"))
	world._make_tree(lot.to_global(Vector3(-6.95, 0, (4.65 if index % 2 == 0 else -7.7))), .68 + .055 * index)
	var spruce_site: Vector3 = [Vector3(1.87, .04, 5.40), Vector3(-5.75, .04, 5.90),
		Vector3(1.85, .04, 7.15), Vector3(2.15, .04, 4.35)][index]
	_yard_spruce(lot.to_global(spruce_site), index)
	if index == 0:
		_box(lot, "Kitchen garden soil", Vector3(2.5, .11, 1.48), Vector3(-4.58, .09, 5.64), Color("#503b2c"))
		for row in 3:
			for plant in 7:
				_plant(flower_heads, lot.to_global(Vector3(-5.55 + plant * .32, .23, 5.20 + row * .42)), Vector3(.24, .23, .26), Color("#57823e").lightened(.08 * row))
	elif index == 1:
		_garden_bench(lot, Vector3(1.68, .03, 3.1))
	elif index == 2:
		_garden_birdbath(lot, Vector3(-4.75, .02, 3.38))
	elif index == 3:
		_box(lot, "Raised herb bed", Vector3(2.1, .36, .85), Vector3(-4.8, .18, 4.6), TIMBER)
		for i in 7:
			_plant(lot, Vector3(-5.65 + .27 * i, .44, 4.6), Vector3(.29, .25, .38), Color("#6d7850"))
	if index % 2 == 0:
		_park_car(lot, PARKED_CARS[index / 2], Vector3(drive_x, .278, -1.85))
	# Keep the wreath below the glazing and clear of the lever tip.
	const WREATH_RADIUS := .192
	var wreath_at := lot.to_global(Vector3(-1.65, 1.365, .297))
	for i in 18:
		var angle := i * TAU / 18.0
		var point := wreath_at + Vector3(cos(angle), sin(angle), 0) * WREATH_RADIUS
		_plant(winter_trim, point, Vector3(.19, .19, .113), Color("#315738"))
		if i % 3 == 0:
			_bulb(point + Vector3.BACK * .072, 0)
	_box(winter_trim, "Wreath ribbon", Vector3(.35, .13, .085), wreath_at + Vector3(0, -WREATH_RADIUS, .085), Color("#b64739")).rotation.z = .13

func _mailbox(lot: Node3D, index: int) -> void:
	var width: float = [.39, .48, .33, .42][index]
	var paint: Color = [Color("#718991"), Color("#35534c"), Color("#40484d"), Color("#694039")][index]
	var x: float = -2.96 if index in [0, 3] else -.34
	var at := Vector3(x, 1.04, 8.25)
	_box(lot, "Mailbox post", Vector3(.09, .99, .09), Vector3(x, .54, 8.22), TIMBER)
	_box(lot, "Mailbox body", Vector3(width, .37, .30), at, paint)
	var lid := _box(lot, "Mailbox lid", Vector3(width + .067, .047, .36), at + Vector3.UP * .195, paint.lightened(.15))
	lid.rotation.x = -.08 if index in [0, 2] else -.19
	_box(lot, "Mailbox slot", Vector3(width - .105, .045, .025), at + Vector3(0, .088, .155), Color("#20292a"))
	var address: Label3D = world._station_sign(str(12 + index * 2), at + Vector3(0, -.065, .168), .0025, TRIM, 0, lot)
	address.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

func _garden_bench(lot: Node3D, at: Vector3) -> void:
	var frame: Array[Transform3D] = []
	for end in [-1, 1]:
		var x: float = end * .65
		for foot in [-1, 1]:
			var leg := Basis(Vector3.RIGHT, foot * -.10).scaled_local(Vector3(.064, .44, .056))
			frame.append(Transform3D(leg, at + Vector3(x, .225, foot * .154)))
		frame.append(Transform3D(Basis.from_scale(Vector3(.072, .042, .42)), at + Vector3(x, .403, 0)))
		var upright := Basis(Vector3.RIGHT, -.13).scaled_local(Vector3(.056, .47, .054))
		frame.append(Transform3D(upright, at + Vector3(x, .625, -.245)))
		for slot in 4:
			frame.append(Transform3D(Basis.from_scale(Vector3(.015, .003, .015)),
					at + Vector3(x, .475, -.159 + .106 * slot)))
		for row in 3:
			frame.append(Transform3D(Basis.from_scale(Vector3(.014, .014, .003)),
					at + Vector3(x, .60 + .101 * row, -.197 - .012 * row)))
	WindowBatch.install_boxes(lot, "Garden bench metalwork", frame, world._material(Color("#4f5d58")))
	for slot in 4:
		_box(lot, "Garden bench seat slat", Vector3(1.60, .044, .094),
			at + Vector3(0, .452, -.159 + .106 * slot), TIMBER.lightened(.045 * (slot % 2)))
	for row in 3:
		_box(lot, "Garden bench back slat", Vector3(1.60, .083, .038),
			at + Vector3(0, .60 + .101 * row, -.218 - .012 * row), TIMBER.lightened(.04 * (row % 2)))

func _garden_birdbath(lot: Node3D, at: Vector3) -> void:
	var stone: StandardMaterial3D = world._material(Color("#a8a69e"), .92)
	_box(lot, "Birdbath base", Vector3(.38, .11, .38), at + Vector3.UP * .055, Color("#97958d"))
	for part in [
		["Birdbath pedestal", .12, .17, .57, .395],
		["Birdbath bowl", .46, .38, .11, .73],
	]:
		var shape := CylinderMesh.new()
		shape.top_radius = part[1]
		shape.bottom_radius = part[2]
		shape.height = part[3]
		shape.radial_segments = 12
		var piece := MeshInstance3D.new()
		piece.name = part[0]
		piece.mesh = shape
		piece.material_override = stone
		piece.position = at + Vector3.UP * part[4]
		lot.add_child(piece)
	var rim := TorusMesh.new()
	rim.inner_radius = .38
	rim.outer_radius = .47
	rim.ring_segments = 12
	rim.rings = 6
	var rim_piece := MeshInstance3D.new()
	rim_piece.name = "Birdbath rim"
	rim_piece.mesh = rim
	rim_piece.material_override = stone
	rim_piece.position = at + Vector3.UP * .80
	lot.add_child(rim_piece)
	var water := CylinderMesh.new()
	water.top_radius = .38
	water.bottom_radius = .38
	water.height = .008
	water.radial_segments = 12
	var surface := MeshInstance3D.new()
	surface.name = "Birdbath water"
	surface.mesh = water
	surface.material_override = world._material(Color("#596f70"), .24)
	surface.position = at + Vector3.UP * .79
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lot.add_child(surface)

func _yard_spruce(at: Vector3, index: int) -> void:
	var tree := Node3D.new()
	tree.name = "Garden spruce"
	tree.position = at
	add_child(tree)
	var height := 2.858 + .144 * index
	var crown := SurfaceTool.new()
	crown.begin(Mesh.PRIMITIVE_TRIANGLES)
	crown.set_smooth_group(-1)
	crown.set_material(spruce_finish)
	crown.set_uv(Vector2(-1, 0))
	# Taper the leader through the crown. The first branches start above grade.
	crown.set_color(Color("#79553c"))
	for i in 8:
		var a := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 8.0)
		var b := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 1) / 8.0)
		var tip := Vector3.UP * height
		for point: Vector3 in [a * .093, b * .093, tip]:
			crown.add_vertex(point)
	# Offset successive whorls without consuming simulation randomness.
	for row in 8:
		var rise := row / 7.0
		var reach := lerpf(1.02, .25, rise)
		var base := lerpf(.76, height, rise)
		for arm in 8:
			var phase := float(arm * 7 + row * 17 + index * 23)
			var angle := arm * TAU / 8.0 + row * .39 + index * .57 + .055 * sin(phase)
			var axis := Vector3(cos(angle), 0, sin(angle))
			var across := axis.cross(Vector3.UP)
			var length := reach * (.93 + .07 * cos(phase * 2.1))
			var root := Vector3.UP * base
			var ridge := root + axis * length * .53 - Vector3.UP * (.19 + .025 * sin(phase))
			var point := root + axis * length - Vector3.UP * (.28 + .11 * length + .05 * cos(phase))
			var shade := Color("#234935").lerp(Color("#558057"), .12 + .49 * rise + .09 * sin(phase))
			for side in [-1, 1]:
				var wing: Vector3 = across * side * length
				var inner := root + axis * length * .45 + wing * .27 - Vector3.UP * .32
				var fork := ridge + axis * length * .28 + wing * .29 - Vector3.UP * .22
				var notch := ridge + axis * length * .14 + wing * .17 - Vector3.UP * .13
				var outer := point - axis * length * .10 + wing * .12 - Vector3.UP * .06
				crown.set_color(shade.darkened(.13 if side < 0 else .04))
				for vertex: Vector3 in [root, ridge, inner, ridge, notch, inner, inner, notch, fork]:
					crown.set_uv(Vector2(vertex.dot(axis), vertex.dot(across)))
					crown.add_vertex(vertex)
				crown.set_color(shade.lightened(.045))
				for vertex: Vector3 in [ridge, point, outer, ridge, outer, notch]:
					crown.set_uv(Vector2(vertex.dot(axis), vertex.dot(across)))
					crown.add_vertex(vertex)
			if row % 2 == 0:
				_bulb(at + point, _house_light(index, (row >> 1) + arm))
	crown.generate_normals()
	var boughs := MeshInstance3D.new()
	boughs.name = "Spruce boughs"
	boughs.mesh = crown.commit()
	tree.add_child(boughs)

func _park_car(lot: Node3D, scene: PackedScene, at: Vector3) -> void:
	var car := scene.instantiate() as Node3D
	car.name = "Driveway resident car"
	car.position = at
	car.rotation.y = PI if lot.get_index() % 2 == 0 else 0.0
	lot.add_child(car)
	car.add_to_group("villa_resident_cars")
	var model_bounds: AABB = world._model_bounds(car, car)
	car.position.y -= model_bounds.position.y
	var bounds := car.global_transform * model_bounds
	world.roadside_solids.append(bounds.expand(Vector3(bounds.get_center().x, -.55, bounds.get_center().z)))

func _plant(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> void:
	var plant := MeshInstance3D.new()
	plant.mesh = plant_mesh
	plant.position = at
	plant.scale = size
	plant.material_override = world._material(color, .92)
	parent.add_child(plant)

func _add_blossom(at: Vector3, color: Color, twist: float) -> void:
	flower_parts.append(Transform3D(Basis.from_scale(Vector3(.025, .425, .025)), at - Vector3.UP * .205))
	flower_colors.append(Color("#457044"))
	for leaf in 4:
		var angle := twist + leaf * 2.40
		var radial := Vector3(cos(angle), 0, sin(angle))
		var leaf_basis := Basis.looking_at(radial + Vector3.UP * .46).scaled_local(Vector3(.070, .018, .172))
		var leaf_at := at - Vector3.UP * (.13 + .055 * leaf) + radial * .064
		flower_parts.append(Transform3D(leaf_basis, leaf_at))
		flower_colors.append(Color("#537e4e").lightened(.055 * (leaf % 2)))
	for petal in 5:
		var angle := TAU * petal / 5.0 + twist
		var radial := Vector3(cos(angle), 0, sin(angle))
		var petal_basis := Basis(Vector3.UP, -angle).scaled_local(Vector3(.094, .032, .063))
		flower_parts.append(Transform3D(petal_basis, at + radial * .056))
		flower_colors.append(color.lightened(.055 * (petal % 3)))
	flower_parts.append(Transform3D(Basis.from_scale(Vector3(.076, .039, .076)), at + Vector3.UP * .019))
	flower_colors.append(Color("#d5a54b"))

func _batch_blossoms() -> void:
	var mesh := plant_mesh.duplicate() as SphereMesh
	var finish := StandardMaterial3D.new()
	finish.roughness = .89
	finish.vertex_color_use_as_albedo = true
	mesh.material = finish
	var petals := MultiMesh.new()
	petals.transform_format = MultiMesh.TRANSFORM_3D
	petals.use_colors = true
	petals.mesh = mesh
	petals.instance_count = flower_parts.size()
	for index in flower_parts.size():
		petals.set_instance_transform(index, flower_parts[index])
		petals.set_instance_color(index, flower_colors[index])
	var blossoms := MultiMeshInstance3D.new()
	blossoms.name = "Garden blossoms"
	blossoms.multimesh = petals
	blossoms.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flower_heads.add_child(blossoms)
	flower_parts.clear()
	flower_colors.clear()

func _house_light(lot_index: int, bulb_index: int) -> int:
	var palette: Array = HOUSE_LIGHTS[lot_index]
	return palette[bulb_index % palette.size()]

func _bulb(at: Vector3, color: int) -> void:
	bulb_positions[color].append(at)

func _batch_lights() -> void:
	for index in BULBS.size():
		var finish: StandardMaterial3D = world._material(BULBS[index], .43, true)
		bulb_finishes.append(finish)
		var mesh := SphereMesh.new()
		mesh.radius = .050
		mesh.height = .100
		mesh.radial_segments = 8
		mesh.rings = 4
		mesh.material = finish
		var bulbs := MultiMeshInstance3D.new()
		bulbs.name = "Winter bulbs %d" % index
		bulbs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bulbs.multimesh = MultiMesh.new()
		bulbs.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		bulbs.multimesh.mesh = mesh
		bulbs.multimesh.instance_count = bulb_positions[index].size()
		for i in bulb_positions[index].size():
			bulbs.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, bulb_positions[index][i]))
		winter_trim.add_child(bulbs)

func _box(parent: Node3D, title: String, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	return world._make_box(title, size, at, color, false, parent)
