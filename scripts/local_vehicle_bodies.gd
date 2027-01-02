extends RefCounted

const Sleeper := preload("res://scripts/local_sleeper.gd")
const Tridem := preload("res://scripts/local_tridem.gd")
var tag_axle: Array[Node3D] = []

const FITTED_AXLES := {
	"trail": [Vector4(.705,.302,-1.26,.168), Vector4(.675,.302,1.26,.168)],
	"midsize": [Vector4(.81026,.39435,-1.8085,.255), Vector4(.81026,.39435,1.4605,.255)],
	"cart": [Vector4(.45,.226,-.822,.205), Vector4(.505,.226,.842,.205)],
	"steel": [Vector4(.795,.2948,-1.205,.195), Vector4(.797,.3315,1.205,.235)],
	"response": [Vector4(.834,.379,-1.492,.235), Vector4(.8355,.379,1.492,.235)],
	# Front and rear half track, rolling radius, signed axle Z and tyre width in metres.
	"roadster": [Vector4(.7365,.317,-1.2475,.225), Vector4(.7615,.317,1.2475,.225)],
	"farmcab": [Vector4(.730,.313,-1.385,.195), Vector4(.730,.313,1.385,.195)],
	"yellow": [Vector4(.754,.32985,-1.3655,.225), Vector4(.7625,.3306,1.3655,.255)],
}
const FITS := {
	"silverm": Vector3(1750.0/1759.0, 1.0, 4785.0/4781.0),
	"car1w": Vector3(1710.0/1873.0, 1120.0/1210.0, 1.0),
	"turboj": Vector3(1690.0/1780.0, 1120.0/1216.0, 2473.0/2460.0),
	"classs": Vector3(1872.0/2130.0, 1192.0/1350.0, 2921.0/3290.0),
	"muscleb": Vector3(1839.0/2129.0, 982.0/1206.0, 2819.0/2920.0),
	"muscleh": Vector3(1854.0/2130.0, 908.0/1164.0, 2746.0/2920.0),
	"truck2": Vector3(1930.0/2187.0, 1545.0/1650.0, 2794.0/2980.0),
}
# Use the first installed pair on each card. Without a local pair, keep the host.
const Catalog := preload("res://scripts/vehicle_body_catalog.gd")
const BODIES := Catalog.BODIES
var folder := Catalog.directory()
# Rear elevations mapped to an 800 x 600 frame around the mesh bounds.
# Centreline shift in pixels, then brake, indicator and reverse rectangles.
# Each rectangle gives distance from the centreline, Y from top and half extents.
const REAR_LAMPS := {
	"cart": [10, Vector4(257,466,26,12), Vector4(295,466,12,10), Vector4(218,466,11,9)],
	"steel": [-1, Vector4(190,231,44,40), Vector4(249,233,12,35), Vector4(131,231,10,39)],
	"response": [0, Vector4(283,317,22,14), Vector4(283,279,15,8), Vector4(275,296,15,6)],
	"farmcab": [0, Vector4(289,383,16,14), Vector4(289,348,14,9), Vector4(289,318,14,9)],
	"yellow": [0, Vector4(252,284,42,18), Vector4(260,235,26,8), Vector4(186,277,14,7)],
	"roadster": [0, Vector4(240,284,33,16), Vector4(293,284,17,12), Vector4(183,286,13,12)],
	"citrine": [0, Vector4(223,276,66,8), Vector4(301,247,11,13), Vector4(189,253,17,6)],
	"bluewing": [0, Vector4(262,251,35,42), Vector4(180,259,26,30), Vector4(126,401,21,12)],
	"stripes": [0, Vector4(257,284,31,30), Vector4(317,284,11,30), Vector4(282,449,17,20)],
	"closedhood": [0, Vector4(190,338,69,12), Vector4(284,338,19,10), Vector4(225,487,15,12)],
	"blower": [0, Vector4(181,315,75,12), Vector4(283,315,23,11), Vector4(229,469,14,12)],
	"crew": [0, Vector4(267,306,17,25), Vector4(267,266,16,10), Vector4(267,344,17,8)],
	"pearl": [0, Vector4(232,241,41,9), Vector4(288,253,13,9), Vector4(172,252,14,8)],
	"graphite": [0, Vector4(230,235,42,8), Vector4(289,239,14,7), Vector4(175,238,10,7)],
	"executive": [0, Vector4(251,257,55,9), Vector4(283,239,24,6), Vector4(176,251,15,6)],
	"slate": [0, Vector4(226,242,49,10), Vector4(300,236,16,8), Vector4(159,246,12,7)],
	"hatch": [0, Vector4(281,354,32,12), Vector4(298,328,16,8), Vector4(233,328,11,8)],
	"sun": [0, Vector4(251,204,33,11), Vector4(296,214,9,7), Vector4(177,190,10,7)],
	"wing": [0, Vector4(247,271,37,5), Vector4(298,275,11,5), Vector4(228,287,19,4)],
	"redx9": [0, Vector4(202,496,7,6), Vector4(219,496,9,6), Vector4(171,496,9,6)],
	"fire": [-2, Vector4(256,531,12,6), Vector4(283,531,11,6), Vector4(236,531,6,6)],
	"redg9": [-20, Vector4(259,487,20,8), Vector4(259,410,19,8), Vector4(259,455,18,7)],
	"fireiq": [9, Vector4(307,472,17,13), Vector4(307,522,15,9), Vector4(307,501,16,6)],
	"medkl": [-52, Vector4(300,383,14,8), Vector4(300,355,12,6), Vector4(300,404,14,4)],
	"patrol": [0, Vector4(272,291,29,10), Vector4(292,267,12,5), Vector4(253,267,12,5)],
	"touring": [0, Vector4(238,254,68,8), Vector4(288,238,24,6), Vector4(180,271,22,6)],
	"x5": [0, Vector4(218,247,70,7), Vector4(267,234,22,5), Vector4(169,234,22,5)],
	"e30": [0, Vector4(231,342,53,24), Vector4(309,341,13,22), Vector4(155,342,13,23)],
	"wagon": [0, Vector4(229,259,59,7), Vector4(272,244,17,6), Vector4(190,244,17,6)],
	"red": [0, Vector4(234,324,85,29), Vector4(297,277,22,13), Vector4(171,277,22,13)],
	"vanp": [0, Vector4(274,349,19,19), Vector4(241,359,7,8), Vector4(241,338,7,8)],
	"vang": [0, Vector4(302,411,17,9), Vector4(302,355,16,7), Vector4(306,389,15,9)],
	"silverm": [0, Vector4(216,343,96,18), Vector4(271,303,39,17), Vector4(204,303,24,17)],
	"car1w": [0, Vector4(244,352,60,13), Vector4(275,320,31,11), Vector4(205,320,25,11)],
	"classs": [0, Vector4(330,345,26,29), Vector4(330,395,21,9), Vector4(330,419,15,9)],
	"orange": [0, Vector4(256,376,75,13), Vector4(296,340,33,11), Vector4(215,340,32,11)],
	"turboj": [0, Vector4(239,350,26,31), Vector4(291,332,16,14), Vector4(183,332,21,14)],
	"rallyec": [0, Vector4(288,298,26,17), Vector4(288,273,26,6), Vector4(288,321,26,4)],
	"muscleb": [-2, Vector4(277,341,67,4), Vector4(327,318,14,14), Vector4(277,320,14,12)],
	"muscleh": [0, Vector4(216,332,88,8), Vector4(284,313,20,7), Vector4(143,313,18,7)],
	"truck2": [0, Vector4(297,387,18,7), Vector4(308,374,7,5), Vector4(286,374,7,5)],
	"gtpy": [-17, Vector4(242,328,38,8), Vector4(261,305,16,8), Vector4(221,305,16,8)],
	"rtea": [0, Vector4(155,457,20,9), Vector4(166,435,9,8), Vector4(144,435,9,8)],
	"refusev": [15, Vector4(175,92,22,10), Vector4(214,92,12,10), Vector4(136,92,12,10)],
}

static func _rear_zone(rect: Vector4) -> Vector4:
	return Vector4(rect.x/400.0, 1.0-rect.y/600.0, rect.z/400.0, rect.w/600.0)


# Lens centre and radii on the front elevation. X spans -1 to 1, Y spans 0 to 1.
const HEADLAMPS := {
	"cart": Vector4(.505,.293,.105,.021),
	"steel": Vector4(.6425,.54167,.080,.04667),
	"response": Vector4(.658,.42,.134,.036),
	"farmcab": Vector4(.49,.39,.128,.048),
	"yellow": Vector4(.573,.421,.139,.032),
	"roadster": Vector4(.618,.495,.112,.045),
	"citrine": Vector4(.592,.418,.139,.035),
	"bluewing": Vector4(.595,.434,.132,.043),
	"stripes": Vector4(.805,.455,.079,.062),
	"closedhood": Vector4(.69,.352,.055,.048),
	"blower": Vector4(.65,.426,.057,.046),
	"crew": Vector4(.575,.51,.099,.039),
	"pearl": Vector4(.632,.432,.154,.035),
	"graphite": Vector4(.637,.458,.133,.043),
	"executive": Vector4(.667,.445,.11,.029),
	"slate": Vector4(.627,.461,.104,.025),
	"hatch": Vector4(.637,.402,.080,.056),
	"sun": Vector4(.595,.484,.079,.047),
	"wing": Vector4(.705,.493,.105,.087),
	"redx9": Vector4(.65,.207,.088,.019),
	"fire": Vector4(.65,.227,.077,.021),
	"redg9": Vector4(.527,.338,.058,.019),
	"fireiq": Vector4(.66,.19,.085,.017),
	"medkl": Vector4(.64,.298,.048,.014),
	"patrol": Vector4(.57,.403,.097,.019),
	"touring": Vector4(.674,.461,.104,.030),
	"x5": Vector4(.59,.447,.090,.021),
	"e30": Vector4(.46,.374,.063,.037),
	"wagon": Vector4(.58,.415,.098,.026),
	"red": Vector4(.485,.331,.040,.016),
	"vanp": Vector4(.65,.396,.054,.027),
	"vang": Vector4(.645,.348,.082,.027),
	"silverm": Vector4(.47,.435,.119,.037),
	"car1w": Vector4(.575,.422,.086,.053),
	"classs": Vector4(.77,.475,.087,.071),
	"orange": Vector4(.59,.38,.069,.035),
	"turboj": Vector4(.54,.38,.112,.037),
	"rallyec": Vector4(.664,.449,.064,.038),
	"muscleb": Vector4(.708,.385,.093,.071),
	"muscleh": Vector4(.65,.434,.078,.039),
	"truck2": Vector4(.60,.29,.062,.044),
	"gtpy": Vector4(.141,.389,.017,.012),
	"rtea": Vector4(.50,.704,.06,.021),
	"refusev": Vector4(.665,.233,.080,.024),
	"monsterst": Vector4(.721,.551,.055,.043),
}
const FRONT := {
	"cart": Vector2(.631,.305),
	"steel": Vector2(.5225,.40667),
	"response": Vector2(.777,.448),
	"farmcab": Vector2(.716,.35),
	"yellow": Vector2(.758,.42),
	"roadster": Vector2(.649,.355),
	"citrine": Vector2(.759,.446),
	"bluewing": Vector2(.642,.27),
	"stripes": Vector2(.48,.272),
	"closedhood": Vector2(.677,.123),
	"blower": Vector2(.62,.178),
	"crew": Vector2(.69,.49),
	"pearl": Vector2(.76,.446),
	"graphite": Vector2(.752,.496),
	"executive": Vector2(.779,.48),
	"slate": Vector2(.718,.49),
	"hatch": Vector2(.69,.281),
	"sun": Vector2(.645,.49),
	"wing": Vector2(.59,.245),
	"redx9": Vector2(.59,.13),
	"fire": Vector2(.57,.14),
	"redg9": Vector2(.562,.471),
	"fireiq": Vector2(.59,.122),
	"medkl": Vector2(.715,.33),
	"patrol": Vector2(.765,.427),
	"touring": Vector2(.767,.473),
	"x5": Vector2(.753,.461),
	"e30": Vector2(.64,.22),
	"wagon": Vector2(.735,.443),
	"red": Vector2(.778,.332),
	"vanp": Vector2(.65,.31),
	"vang": Vector2(.64,.282),
	"silverm": Vector2(.72,.373),
	"car1w": Vector2(.775,.40),
	"classs": Vector2(.77,.247),
	"orange": Vector2(.80,.409),
	"turboj": Vector2(.78,.413),
	"rallyec": Vector2(.73,.358),
	"muscleb": Vector2(.718,.214),
	"muscleh": Vector2(.902,.351),
	"truck2": Vector2(.60,.19),
	"gtpy": Vector2(.676,.57),
	"rtea": Vector2(.50,.704),
	"refusev": Vector2(.662,.188),
	"monsterst": Vector2(.721,.491),
}
var plough_mount: MeshInstance3D
var fixed_ladder := false
var rolling_shutter: ShaderMaterial
var seat_adjustment := 0.0
var seat_back := 0.0
var coupe_wheels: Array[Dictionary] = []
var steering_trim: MeshInstance3D
var fitted_wheel_parts: Array[MeshInstance3D] = []
var monster_wheels: Array[Dictionary] = []
var rolling: Array[Dictionary] = []
var controls: Array[Dictionary] = []
var patrol_wheels: Array[Dictionary] = []
var selected := {}
var alternatives := {}
var shell: Node3D
var sleeper_dials: ShaderMaterial
var sleeper_input := Vector2.ZERO
var trail_cluster: Node3D
var trail_speed: MeshInstance3D
var trail_revs: MeshInstance3D
var trail_input := Vector2.INF
var stock: Array[Dictionary] = []
var finish: ShaderMaterial
var lens_finishes: Array[ShaderMaterial] = []
var last_front_beam := -1.0
var last_lamps := Vector4(-1,-1,-1,-1)


func configure(tile: Button, id: int) -> void:
	if folder.is_empty() or not BODIES.has(id):
		return
	var choices: Array[String] = []
	var pictures: Array[Texture2D] = []
	for key: String in BODIES[id]:
		var picture := tile.icon
		if not key.is_empty():
			var base := folder.path_join(key)
			var preview := folder.path_join(Catalog.preview(id, key))
			if not FileAccess.file_exists(base + ".glb") or not FileAccess.file_exists(preview):
				continue
			var image := Image.load_from_file(preview)
			if not image or image.is_empty():
				continue
			picture = ImageTexture.create_from_image(image)
		choices.append(key)
		pictures.append(picture)
	if choices.is_empty():
		return
	selected[id] = choices[0]
	tile.icon = pictures[0]
	if choices.size() == 1:
		return
	var cycle := Button.new()
	cycle.name = "Body"
	cycle.size = Vector2(49,32)
	cycle.add_theme_font_size_override("font_size",12)
	tile.add_child(cycle)
	alternatives[id] = {"tile": tile, "choices": choices, "pictures": pictures}
	_show_choice(id, 0)
	cycle.pressed.connect(func():
		if tile.disabled:
			return
		_show_choice(id, (choices.find(selected[id]) + 1) % choices.size())
		tile.pressed.emit()
	)


func _show_choice(id: int, index: int) -> void:
	var entry: Dictionary = alternatives[id]
	var tile: Button = entry.tile
	selected[id] = entry.choices[index]
	tile.icon = entry.pictures[index]
	tile.get_node("Body").text = "%d/%d ↻" % [index + 1, entry.choices.size()]


# Save stable names. Card positions and the set of installed files can change.
func checkpoint(keys: PackedStringArray) -> Dictionary:
	var result := {}
	# A card may have only one installed body today and more on the next run.
	for id: int in selected:
		if BODIES[id].size() > 1:
			result[keys[id]] = selected[id]
	return result


func restore(saved: Variant, keys: PackedStringArray) -> void:
	for id: int in alternatives:
		var key: Variant = saved.get(keys[id]) if saved is Dictionary else null
		var choices: Array = alternatives[id].choices
		# Only an installed choice for this specific card may reach the loader.
		var index := choices.find(key) if key is String else -1
		_show_choice(id, maxi(0, index))


# Group only rigid parts sharing a pivot. Each group keeps its own material.
func _fit_trim(pivot: Node3D, groups: Array, label: String, permanent := false) -> MeshInstance3D:
	var combined := ImporterMesh.new()
	var inverse := pivot.global_transform.affine_inverse()
	var originals: Array[MeshInstance3D] = []
	for pieces in groups:
		if pieces.is_empty():
			return null
		var surface := SurfaceTool.new()
		var material: Material = pieces[0].get_active_material(0)
		for part: MeshInstance3D in pieces:
			if part.mesh.get_surface_count() != 1 or part.get_active_material(0) != material:
				return null
			surface.append_from(part.mesh, 0, inverse * part.global_transform)
			originals.append(part)
		combined.add_surface(Mesh.PRIMITIVE_TRIANGLES, surface.commit_to_arrays(), [], {}, material)
	if not permanent:
		for part in originals:
			stock.append({"piece":part,"layers":part.layers,"shadow":part.cast_shadow,
					"notify":part.is_transform_notification_enabled()})
		combined.generate_lods(60.0, 0.0, [])
	var trim := MeshInstance3D.new()
	trim.name = label
	trim.mesh = combined.get_mesh()
	trim.cast_shadow = originals[0].cast_shadow
	trim.layers = originals[0].layers
	pivot.add_child(trim)
	if permanent:
		for part in originals:
			_retire_geometry(part)
	else:
		trim.hide()
	return trim


func _ensure_signals(game) -> void:
	# Some hosts have painted tail lights without separate lamp materials.
	# Use the same brake and reverse signals as the native lens controllers.
	if not game.player_brake_lens:
		game.player_brake_lens = StandardMaterial3D.new()
		game._set_rear_lights(game.player_brake_lens, false)
	if not game.reverse_lens:
		game.reverse_lens = StandardMaterial3D.new()
		game.reverse_lens.emission_energy_multiplier = 0.0


func fit(city, parked_rig: Dictionary = {}, prepared: Node3D = null) -> void:
	var game = city if parked_rig.is_empty() else parked_rig
	plough_mount = null
	fixed_ladder = false
	rolling_shutter = null
	stock.clear()
	coupe_wheels.clear()
	fitted_wheel_parts.clear()
	steering_trim = null
	monster_wheels.clear()
	rolling.clear()
	controls.clear()
	tag_axle.clear()
	patrol_wheels.clear()
	seat_back = 0.0
	lens_finishes.clear()
	shell = null
	sleeper_dials = null
	sleeper_input = Vector2.ZERO
	trail_cluster = null
	trail_speed = null
	trail_revs = null
	finish = null
	var key: String = selected.get(game.vehicle_index,"")
	if key.is_empty():
		return
	var body := prepared if prepared else _load_shell(key)
	if not body:
		return
	if key == "trail":
		# A standalone preview may omit the driving assemblies.
		for node in ["Classic crossover", "Steering pivot", "FrontLeft", "FrontRight", "RearLeft", "RearRight"]:
			if not body.get_node_or_null(node) is MeshInstance3D:
				body.free()
				return
	if key == Sleeper.KEY:
		_ensure_signals(game)
		Sleeper.fit(game, self, body)
		return
	if key == Tridem.KEY:
		_ensure_signals(game)
		Tridem.fit(game, self, body)
		return
	var parts := body.find_children("*","MeshInstance3D",true,false)
	if parts.is_empty():
		body.free()
		return
	var mesh := parts[0] as MeshInstance3D
	var mat := mesh.get_active_material(0) as StandardMaterial3D
	if not mat or not mat.albedo_texture:
		body.free()
		return
	var model: Node3D = game.vehicle_model
	# The background importer builds LODs for the main shell only.
	# Keep the driving mesh, wheel hardware and other coupe variants unchanged.
	if prepared and key == "wing":
		mesh.lod_bias = .5
	var patrol := key == "patrol" and mesh.name == &"Patrol SUV"
	var touring := key == "touring" and mesh.name == &"Touring SUV"
	var fitted_suv := touring or (key == "x5" and mesh.name == &"Fitted luxury SUV")
	var patrol_variant: bool = key == "x5" and game.vehicle_index == city.XC60_POLICE
	var bar: Node3D
	if patrol_variant:
		bar = model.get_node("Roof warning bar")
		controls.append({"node":bar, "rest":bar.position, "offset":Vector3(0, 1.758 if fitted_suv else 1.64, -.20) - bar.position})
		if not fitted_suv:
			# Match the civilian shell's wheel centres without moving the cockpit rig.
			for pivot: Node3D in game.player_wheels:
				var carrier := pivot.get_parent_node_3d()
				var hub: Vector3 = game.ambulance.to_local(pivot.global_position)
				var radius: float = pivot.get_meta("radius")
				var offset := Vector3(signf(hub.x) * .812, .3655, signf(hub.z) * 1.4875) - hub
				var shift: Vector3 = game.ambulance.global_basis * offset
				controls.append({"node":carrier, "rest":carrier.position,
						"offset":carrier.get_parent_node_3d().global_basis.inverse() * shift})
				patrol_wheels.append({"node":pivot, "scale":pivot.scale, "radius":radius})
		for side in [-1, 1]:
			var label: Label3D = city._station_sign("Police", Vector3((.985 if fitted_suv else .957) * side, .807, -.338),
					.0034, Color("#133f84"), side * PI * .5, body)
			label.uppercase = true
			label.double_sided = false
			city._size_world_sign(label, .83)
	# Fitted exteriors share the host's tyre radius and steering mechanics.
	# Scale the shell about hub height and move the steering carriers with the arches.
	# Earlier panel van shells still have the camper's short wheelbase.
	var medium_van := key == "vang" and mesh.name == &"Medium panel van"
	var fastback := key == "orange" and mesh.name == &"Orange fastback"
	var turbo_saloon := key == "turboj" and mesh.name == &"Turbo saloon"
	var two_door := key == "car1w" and mesh.name == &"Classic two-door"
	var track_coupe := key in ["bluewing", "citrine"]
	var electric := key in ["graphite", "pearl"]
	var executive := key == "executive"
	var sports_sedan := executive or key == "slate"
	var long_coupe := key in ["blower", "closedhood", "stripes"]
	var period_coupe := long_coupe or key in ["muscleb", "muscleh"]
	var axles: Array = FITTED_AXLES.get(key, [])
	var matched := not axles.is_empty()
	var hatch := key == "hatch"
	var red_coupe := key == "e30" and mesh.name == &"Red cross-spoke coupe"
	var conversion_van := key == "vanp"
	var medical_van := key == "medkl" and mesh.name == &"Ambulance van"
	var stepside := key == "truck2" and mesh.name == &"Stepside pickup"
	var replace_wheels := patrol or fitted_suv or stepside or electric or track_coupe or sports_sedan or matched or hatch or turbo_saloon or fastback or two_door or red_coupe or conversion_van or medical_van
	if patrol or fitted_suv or electric or track_coupe or long_coupe or sports_sedan or matched or hatch or medium_van or red_coupe or fastback or key in ["wing", "crew"] or FITS.has(key):
		var fit: Vector3 = FITS.get(key, Vector3.ONE)
		var radius: float = game.ambulance.to_local(game.player_wheels[0].global_position).y
		body.scale = fit
		body.position.y = radius * (1.0 - fit.y)
		for pivot: Node3D in game.player_wheels:
			var carrier := pivot.get_parent_node_3d()
			var hub: Vector3 = game.ambulance.to_local(pivot.global_position)
			var shift := Vector3(hub.x * (fit.x - 1.0), 0, hub.z * (fit.z - 1.0))
			if patrol:
				shift = _patrol_hub(hub) - hub
			elif touring:
				var front := hub.z < 0
				shift = Vector3(signf(hub.x) * (.842 if front else .829),
						.39045 if front else .3927, -1.5578 if front else 1.4373) - hub
			elif fitted_suv:
				var front := hub.z < 0
				shift = Vector3(signf(hub.x) * (.8495 if front else .844),
						.36995 if front else .37695, signf(hub.z) * 1.486) - hub
			elif matched:
				var axle: Vector4 = axles[0 if hub.z < 0 else 1]
				shift = Vector3(signf(hub.x) * axle.x, axle.y, axle.z) - hub
			elif hatch:
				shift = Vector3(signf(hub.x) * (.715 if hub.z < 0 else .711), .29, signf(hub.z) * 1.2375) - hub
			elif key == "crew":
				shift = Vector3(signf(hub.x) * .866, .433, signf(hub.z) * 1.89865) - hub
			elif key == "pearl":
				shift = Vector3(signf(hub.x) * .792, .33435, signf(hub.z) * 1.4375) - hub
			elif electric:
				shift = Vector3(signf(hub.x) * .845, .354, signf(hub.z) * 1.480) - hub
			elif executive:
				var front := hub.z < 0
				shift = Vector3(signf(hub.x) * (.818 if front else .812), .356, -1.825 if front else 1.571) - hub
			elif sports_sedan:
				shift = Vector3(signf(hub.x) * .835, .36, signf(hub.z) * 1.503) - hub
			elif medium_van:
				var front := hub.z < 0.0
				shift.x = signf(hub.x) * (.87 if front else .8625) - hub.x
				shift.z = (-1.8375 if front else 1.7405) - hub.z
			elif key == "citrine":
				var front := hub.z < 0
				shift = Vector3(signf(hub.x) * (.8085 if front else .8025),
						.33755 if front else .3395, signf(hub.z) * 1.4285) - hub
			elif track_coupe:
				shift = Vector3(signf(hub.x) * (.740 if hub.z < 0.0 else .745), .3266, signf(hub.z) * 1.3325) - hub
			elif key == "wing":
				# Centre the host steering pivots in the staggered wheel openings.
				shift.x = signf(hub.x) * (.815 if hub.z < 0.0 else .791) - hub.x
				shift.z = signf(hub.z) * 1.2285 - hub.z
			elif fastback:
				shift.x = signf(hub.x) * (.7185 if hub.z < 0.0 else .720) - hub.x
				shift.z = signf(hub.z) * 1.2585 - hub.z
			elif turbo_saloon:
				shift.x = signf(hub.x) * (.705 if hub.z < 0.0 else .715) - hub.x
			elif red_coupe:
				shift.x = signf(hub.x) * (.706 if hub.z < 0.0 else .7165) - hub.x
				shift.z = signf(hub.z) * 1.281 - hub.z
			elif two_door:
				shift.x = signf(hub.x) * (.710 if hub.z < 0.0 else .675) - hub.x
			elif key == "silverm":
				# Both tracks measure 57.5 inches on the 1988 sedan.
				shift.x = signf(hub.x) * (57.5 * 0.0254 / 2.0) - hub.x
				shift.z = signf(hub.z) * 1.385 - hub.z
			elif period_coupe:
				# Optional 14 x 6 steel wheels have different front and rear tracks.
				var inches := 59.3 if hub.z < 0.0 else 59.0
				var rims := preload("res://scripts/coupe_wheel.gd")
				if key == "muscleh":
					inches = 61.2 if hub.z < 0.0 else 60.3
				elif key == "stripes":
					inches = 58.0
					shift.z = signf(hub.z) * 1.3715 - hub.z
				elif long_coupe:
					inches = 59.5 if hub.z < 0.0 else 59.2
					shift.z = signf(hub.z) * 1.486 - hub.z
				shift.x = signf(hub.x) * (inches * 0.0254 / 2.0) - hub.x
				var wheel := pivot.find_child("Tire and alloy*", true, false) as MeshInstance3D
				if wheel:
					var fitted := rims.snowflake() if key == "muscleh" else rims.mesh()
					coupe_wheels.append({"node":wheel, "original":wheel.mesh, "fitted":fitted})
			elif key == "classs":
				# Factory front and rear tread in inches, measured between tyre centres.
				var track_inches := 58.0 if hub.z < 0.0 else 58.9
				shift.x = signf(hub.x) * (track_inches * 0.0254 / 2.0) - hub.x
			var delta: Vector3 = game.ambulance.global_basis * shift
			controls.append({"node":carrier, "rest":carrier.position,
					"offset":carrier.get_parent_node_3d().global_basis.inverse() * delta})
	if key == "monsterst":
		_fit_monster_truck(game, body, mesh)
	var vintage := key == "rtea" and _fit_vintage_wheels(game, body)
	seat_back = .19 if period_coupe else {"trail": .013, "midsize": -.161, "cart": .242, "steel": .177, "farmcab": -.423, "yellow": .15, "roadster": .82, "hatch": .09, "classs": .25}.get(key,0.0)
	seat_adjustment = {
		"trail": .002, "midsize": -.185, "cart": -.122, "steel": -.172, "yellow": .059, "farmcab": -.21, "roadster": -.11, "slate": -.015, "executive": -.015, "hatch": -.064, "classs": -.20, "stripes": -.025, "closedhood": -.012, "blower": -.012, "muscleb": -.012, "muscleh": -.046, "truck2": -.235,
		"car1w": -.09, "silverm": -.06,
		"monsterst": -.085, "vanp": -.10, "wagon": -.13, "rallyec": -.14, "red": -.255,
		"x5": -.13, "touring": -.13, "e30": -.065, "turboj": -.166, "orange": -.058, "patrol": -.055,
	}.get(key,0.0)
	var glazed_pickup := key == "crew" and mesh.mesh.get_surface_count() >= 4 and mesh.get_active_material(2) != null \
			and mesh.get_active_material(2).resource_name == "Crew upholstery"
	# Extra surfaces such as mirror glass follow the cabin trim at index 2.
	var glazed_car := (electric or executive or matched or key in ["citrine", "rallyec", "medkl"] or red_coupe or turbo_saloon) and mesh.mesh.get_surface_count() >= 3 and mesh.get_active_material(2) != null \
			and mesh.get_active_material(2).resource_name in ["Trail trim", "Midsize trim", "Cart trim", "Stainless upholstery", "Pearl upholstery", "Graphite upholstery", "Citrus upholstery", "Red coupe upholstery", "Turbo column", "Rally trim", "Ambulance cabin", "Saloon upholstery", "Roadster upholstery", "Yellow coupe upholstery", "Farm pickup upholstery", "Response upholstery"]
	var glazed_van := medium_van and mesh.mesh.get_surface_count() == 3 and mesh.get_active_material(2) != null \
			and mesh.get_active_material(2).resource_name == "Pressed cargo panels"
	var glazed_tractor := key == "gtpy" and mesh.name == &"Panorama tractor"
	var glazed_classic := key == "classs" and mesh.name == &"Glazed classic coupe"
	var glazed_sedan := key == "silverm" and mesh.name == &"Glazed silver sedan"
	if stepside:
		seat_adjustment = .08
		if not prepared:
			var movement: Vector3 = game.ambulance.global_basis * Vector3(0, .044, .178)
			var wheel: Node3D = game.cabin_wheel
			controls.append({"node":wheel, "rest":wheel.position,
					"offset":wheel.get_parent_node_3d().global_basis.inverse() * movement})
	if patrol:
		seat_adjustment = PATROL_SEAT.y
		seat_back = PATROL_SEAT.z
	if fitted_suv and patrol_variant:
		seat_adjustment = -.074
		seat_back = .087
	if glazed_car and key == "medkl":
		seat_adjustment = -.065
	if glazed_car and key == "rallyec":
		seat_adjustment = -.085
	if glazed_car and turbo_saloon:
		# The original seat put the eyes below the dashboard and door frames.
		seat_adjustment = .055
		seat_back = .065
	# The original open-window shell uses its own static steering wheel.
	if glazed_car and red_coupe:
		seat_adjustment = .006
		seat_back = .085
	if glazed_sedan:
		# Place the eyes above the wipers and the hips forward of the seat back.
		seat_back = .115
		seat_adjustment = .055
	if glazed_classic and not prepared:
		# Align the driver with the passenger bench and the controls with the new cowl.
		seat_adjustment = 0.0
		for control: Node3D in [game.cabin_wheel, model.find_child("Steering column", true, false)]:
			var movement: Vector3 = game.ambulance.global_basis * Vector3(0, -.035, .21)
			controls.append({"node":control, "rest":control.position,
					"offset":control.get_parent_node_3d().global_basis.inverse() * movement})
	elif vintage:
		seat_back = .30
		for control: Node3D in [game.cabin_wheel, model.find_child("Steering column", true, false)]:
			controls.append({"node":control, "rest":control.position, "offset":Vector3(0, -.17, -.28)})
	elif key != "trail" and (seat_back > 0.0 or matched) and game.cabin_wheel:
		var wheel: Node3D = game.cabin_wheel
		var shift := Vector3(0, seat_adjustment, seat_back)
		if key == "farmcab":
			shift.y = -.255
		elif key == "cart":
			shift = Vector3(.069, -.14, .331)
		elif key == "steel":
			# The lower dash puts the column closer to the seat than in the host.
			shift = Vector3(0, -.225, .339)
		elif key == "yellow":
			shift.y = -.155
		elif fitted_suv:
			shift.y = .036
		elif glazed_sedan:
			shift.y = -.055
		elif glazed_car and red_coupe:
			shift.y = -.153
		elif glazed_car and turbo_saloon:
			shift.y = .024
		if period_coupe:
			shift += Vector3(0, -.065, .21)
		var to_mount: Basis = wheel.get_parent_node_3d().global_basis.inverse() * game.ambulance.global_basis
		# In the host cockpit the center pad must clear both main dials.
		var drop := Vector3.DOWN * .080 if key == "yellow" and glazed_car else Vector3.ZERO
		controls.append({"node":wheel, "rest":wheel.position + to_mount * drop,
				"offset":to_mount * (shift - drop)})
		if key == "midsize":
			game.dash_speed.global_position = game.ambulance.to_global(Vector3(-.432, 1.337, -.98))
			game._size_world_sign(game.dash_speed, .109)
			for control: Node3D in [model.get_node("Pickup pedal assembly"), model.find_child("Pickup steering column", true, false)]:
				var basis: Basis = control.get_parent_node_3d().global_basis.inverse() * game.ambulance.global_basis
				controls.append({"node":control, "rest":control.position, "offset":basis * shift})
	var glazed_loader := key == "refusev" and mesh.name == &"Glazed rear loader"
	var pumper := key == "fire" and mesh.name == &"Rescue pumper" and mesh.mesh.get_surface_count() == 2
	if pumper and not prepared:
		var locker = game.driven_fire_locker
		rolling_shutter = ShaderMaterial.new()
		rolling_shutter.shader = preload("res://scripts/locker_shutter.gdshader")
		mesh.set_surface_override_material(1, rolling_shutter)
		controls.append({"node":locker, "rest":locker.position, "offset":Vector3(.080, -.54, -.38)})
		controls.append({"node":locker.couplings, "rest":locker.couplings.position, "offset":Vector3(0, .12, 0)})
	var aerial := key == "fireiq" and mesh.name == &"Aerial chassis"
	fixed_ladder = key == "fireiq" and not aerial
	# Keep both implements under the season controller, including the spinner and particles.
	var implements: Array[Node3D] = []
	if key == "gtpy":
		for attachment: Node3D in game.ploughs:
			if attachment.get_parent() == model:
				implements.append(attachment)
		if implements.size() == 2:
			# Bridge the two hydraulic eyes at the blade's fixed 13 degree angle.
			var rail := BoxMesh.new()
			rail.size = Vector3(.90, .235, .18)
			var steel := StandardMaterial3D.new()
			steel.albedo_color = Color("#40494e")
			steel.metallic = .65
			steel.roughness = .52
			rail.material = steel
			plough_mount = MeshInstance3D.new()
			plough_mount.name = "Blade crossmember"
			plough_mount.mesh = rail
			plough_mount.rotation.y = deg_to_rad(13)
			plough_mount.position = Vector3(.163, .535, -2.175)
			plough_mount.hide()
			body.add_child(plough_mount)
	for part: GeometryInstance3D in model.find_children("*","GeometryInstance3D",true,false):
		if bar and bar.is_ancestor_of(part):
			continue
		if plough_mount and (implements[0].is_ancestor_of(part) or implements[1].is_ancestor_of(part)):
			continue
		if aerial and preload("res://environment/pancake_rescue.gd").is_aerial_part(part.name):
			continue
		if key == "monsterst":
			if part.name.begins_with("Solid axle") or part.name.begins_with("Shock absorber") \
					or part.name.begins_with("Suspension ") or part.name.begins_with("Drive shaft") \
					or part.name.begins_with("Cast differential") or part.name.begins_with("Differential inspection"):
				continue
		if pumper and not prepared and game.driven_fire_locker.is_ancestor_of(part):
			continue
		if glazed_loader:
			if part.name in [&"Cab dashboard", &"Driver seat back"] or (game.cabin_wheel and game.cabin_wheel.is_ancestor_of(part)):
				continue
		if key == "refusev" and part.find_parent("LoadingCombPivot"):
			continue
		if key == "midsize" and not prepared and (part == game.dash_speed or part.find_parent("Pickup pedal assembly")):
			continue
		if not prepared and (patrol or fitted_suv or vintage or glazed_classic or glazed_sedan or stepside or glazed_tractor or glazed_pickup or glazed_van or glazed_car or key == "stripes"):
			if key != "trail" and (game.cabin_wheel.is_ancestor_of(part) or part.name in [&"Steering column", &"Pickup steering column"]):
				continue
		if not vintage and game.player_wheels.any(func(w): return w.is_ancestor_of(part)):
			var trim := part.name.begins_with("Wheel hub") or part.name.begins_with("Wheel bolt")
			if medium_van:
				if part.name.begins_with("Road tire"):
					continue
			elif not replace_wheels and (key != "monsterst" or not trim):
				continue
		stock.append({"piece":part,"layers":part.layers,"shadow":part.cast_shadow,
				"notify":part.is_transform_notification_enabled()})
	if glazed_car and key == "rallyec" and not prepared:
		for pivot: Node3D in game.player_wheels:
			var trim := _fit_trim(pivot, [pivot.find_children("Wheel spoke*", "MeshInstance3D", true, false),
					pivot.find_children("Wheel bolt*", "MeshInstance3D", true, false)], "Rally wheel trim")
			if trim:
				fitted_wheel_parts.append(trim)
	if glazed_car and key == "yellow" and not prepared and game.cabin_wheel:
		# The cockpit uses the host pillars and mirrors. Keep saved workshop paint.
		for surface in game.paint_surfaces:
			surface.original = Color("#e5c661")
		game._apply_workshop_paint()
		var wheel: Node3D = game.cabin_wheel
		var rim := wheel.get_node_or_null("Steering rim") as MeshInstance3D
		var hub := wheel.get_node_or_null("Steering wheel hub") as MeshInstance3D
		if rim and hub:
			# Keep the measured pivot and hand targets in both camera modes.
			rim.mesh = preload("res://scripts/coupe_controls.gd").mesh()
			rim.set_surface_override_material(0, null)
			rim.transform = Transform3D(Basis(Quaternion(Vector3.BACK, game.cabin_wheel_axis)), Vector3.ZERO)
			# Retain the full buttons at arm's length and simplify through the glass.
			rim.lod_bias = .15
			_retire_geometry(hub)
	if fitted_suv and not patrol_variant and not prepared and game.cabin_wheel:
		# Keep the rim independent for hand placement and its own detail levels.
		var wheel: Node3D = game.cabin_wheel
		var keys := wheel.find_children("Steering wheel thumb key*", "MeshInstance3D", true, false)
		var pods := wheel.find_children("Steering wheel thumb control pod*", "MeshInstance3D", true, false)
		var forks := wheel.find_children("Steering wheel lower fork*", "MeshInstance3D", true, false)
		var pad := wheel.get_node_or_null("Steering wheel airbag pad") as MeshInstance3D
		if pad and keys.size() == 8 and pods.size() == 2 and forks.size() == 2:
			keys.append(pad)
			steering_trim = _fit_trim(wheel, [keys, pods, forks], "SUV steering controls")
			if steering_trim:
				steering_trim.lod_bias = .5
	if glazed_car and (turbo_saloon or electric) and not prepared and game.cabin_wheel:
		var wheel: Node3D = game.cabin_wheel
		var spokes := wheel.find_children("Teslo steering spoke*" if electric else "Saav steering spoke*", "MeshInstance3D", true, false)
		var hub := wheel.get_node_or_null("Saav steering hub") as MeshInstance3D
		if (electric or hub) and spokes.size() == 3:
			if not electric:
				spokes.append(hub)
			steering_trim = _fit_trim(wheel, [spokes], "Grouped steering spokes" if electric else "Steering hub and spokes")
			if steering_trim:
				# Match the separate parts' detail budget through the windscreen.
				steering_trim.lod_bias = .5
	if key != "trail" and (medium_van or replace_wheels):
		var rim_finish: StandardMaterial3D
		for pivot: Node3D in game.player_wheels:
			var rim := MeshInstance3D.new()
			if patrol:
				rim.name = "Patrol alloy"
				_fit_patrol_rim(rim)
				rim.set_meta("stock_radius", pivot.get_meta("radius"))
			elif medical_van:
				rim.name = "Eight-lug ambulance wheel"
				rim.mesh = preload("res://scripts/conversion_van_wheel.gd").ambulance()
				rim.scale = Vector3(.307 / .232, .47 / .365, .47 / .365)
			elif conversion_van:
				rim.name = "Dished van wheel"
				rim.mesh = preload("res://scripts/conversion_van_wheel.gd").mesh()
			elif fitted_suv or red_coupe or hatch or electric or sports_sedan or matched or track_coupe:
				rim.name = "Cross-spoke wheel"
				var alloys = preload("res://scripts/cross_spoke_wheel.gd")
				if executive:
					rim.name = "Five-slot wheel"
					rim.mesh = alloys.aero()
				elif key == "steel":
					rim.mesh = alloys.radial()
				else:
					rim.mesh = alloys.split_spoke() if fitted_suv or matched else alloys.mesh()
				if fitted_suv:
					var front: bool = game.ambulance.to_local(pivot.global_position).z < 0
					var radius := .36995 if front else .37695
					var width := .295 if front else .315
					if touring:
						radius = .39045 if front else .3927
						width = .275 if front else .315
					rim.scale = Vector3(width / .205, radius / .32, radius / .32)
				elif matched:
					var axle: Vector4 = axles[0 if game.ambulance.to_local(pivot.global_position).z < 0 else 1]
					rim.scale = Vector3(axle.w / .205, axle.y / .32, axle.y / .32)
				elif hatch:
					rim.scale = Vector3(.185 / .205, .29 / .32, .29 / .32)
				elif key == "pearl":
					rim.scale = Vector3(.235 / .205, .33435 / .32, .33435 / .32)
				elif electric:
					rim.scale = Vector3(.265 / .205, .354 / .32, .354 / .32)
				elif executive:
					rim.scale = Vector3(.255 / .205, .356 / .32, .356 / .32)
				elif sports_sedan:
					rim.scale = Vector3(.275 / .205, .36 / .32, .36 / .32)
				elif key == "citrine":
					var front: bool = game.ambulance.to_local(pivot.global_position).z < 0
					var radius := .33755 if front else .3395
					rim.scale = Vector3((.275 if front else .285) / .205, radius / .32, radius / .32)
				elif track_coupe:
					rim.scale = Vector3(.245 / .205, .3266 / .32, .3266 / .32)
				if key in ["graphite", "citrine"]:
					if not rim_finish:
						rim_finish = rim.mesh.surface_get_material(1).duplicate() as StandardMaterial3D
						rim_finish.albedo_color = Color("61656e") if key == "citrine" else Color("efbd75")
					rim.set_surface_override_material(1, rim_finish)
				if fitted_suv or hatch or electric or sports_sedan or matched or track_coupe:
					rim.set_meta("stock_radius", pivot.get_meta("radius"))
			elif stepside:
				rim.name = "Domed steel wheel"
				rim.mesh = preload("res://scripts/classic_steel_wheel.gd").stepside()
			elif two_door:
				rim.name = "Classic steel wheel"
				rim.mesh = preload("res://scripts/classic_steel_wheel.gd").mesh()
			elif turbo_saloon or fastback:
				rim.name = "Turbo alloy and tyre"
				rim.mesh = preload("res://scripts/turbo_saloon_wheel.gd").mesh()
			else:
				rim.name = "Pressed steel van rim"
				rim.mesh = preload("res://scripts/panel_van_rim.gd").mesh()
			if (game.ambulance.to_local(pivot.global_position).x > 0.0) != (hatch or sports_sedan or stepside or key in ["cart", "steel"]):
				rim.rotation.y = PI
			pivot.add_child(rim)
			fitted_wheel_parts.append(rim)
	if not prepared:
		_ensure_signals(game)
	shell = body
	shell.set_meta("body_key", key)
	if patrol_variant:
		shell.set_meta("patrol_bar", true)
	if fitted_suv and not patrol_variant:
		shell.set_meta("suv_seats", true)
	if stepside:
		shell.set_meta("stepside_bench", true)
	if glazed_pickup or key == "midsize":
		shell.set_meta("crew_bench", true)
	model.add_child(shell)
	shell.rotation.y = PI
	shell.name = "Local coachwork"
	if key == "trail":
		# The four dished wheels are handed. Keep their local offsets and the original steering axis.
		for hub: Node3D in game.player_wheels:
			var at: Vector3 = game.ambulance.to_local(hub.global_position)
			var corner := ("Front" if at.z < 0 else "Rear") + ("Left" if at.x < 0 else "Right")
			var tyre := shell.get_node(corner) as MeshInstance3D
			tyre.reparent(hub)
			tyre.position = Vector3.ZERO
			hub.set_meta("radius", .302)
		if not prepared:
			var wheel := shell.get_node("Steering pivot") as MeshInstance3D
			game.cabin_wheel = Node3D.new()
			shell.add_child(game.cabin_wheel)
			game.cabin_wheel.position = wheel.position
			wheel.reparent(game.cabin_wheel, false)
			wheel.position = Vector3.ZERO
			game.cabin_wheel_rest_basis = game.cabin_wheel.basis
			game.cabin_wheel_axis = Vector3(.003721,.603406,.797425).normalized()
			game.grip_radius = .174
			game.driver_control_grip_points.clear()
			for side in [-1.0, 1.0]:
				var grip := Vector3.RIGHT.rotated(game.cabin_wheel_axis, side * deg_to_rad(18.0))
				game.driver_control_grip_points.append(grip * side * .174)
			_fit_trail_cluster(body)
	shell.hide()
	if not rolling.is_empty():
		var rubber := mat.duplicate() as StandardMaterial3D
		rubber.metallic = 0.0
		rubber.roughness_texture = null
		rubber.roughness = .71
		rubber.normal_enabled = false
		for wheel in rolling:
			# Legacy one-surface wheels use the body atlas. Preserve split rim materials.
			if wheel.mesh.mesh.get_surface_count() == 1:
				wheel.mesh.material_override = rubber
			wheel.mesh.reparent(wheel.pivot, false)
			wheel.mesh.rotation.y = PI
	finish = _body_finish(key, mesh, mat, aerial, medium_van, conversion_van, glazed_loader)
	if key == "x5":
		finish.set_shader_parameter("patrol_wrap", patrol_variant)
		finish.set_shader_parameter("fitted_suv", fitted_suv)
	if patrol_variant and not fitted_suv:
		seat_adjustment = -.25
	if key == "redx9" and mesh.name == &"Roadside carrier" and mesh.mesh.get_surface_count() == 2:
		var board := ShaderMaterial.new()
		board.shader = preload("res://scripts/roadside_board.gdshader")
		mesh.set_surface_override_material(1, board)
		lens_finishes.append(board)
	mesh.set_surface_override_material(0,finish)
	# The corrected coupe and fastback have raised, separately coloured lenses.
	# Share the body coordinates so the same lamp mask reaches the outer glass.
	for panel: MeshInstance3D in parts:
		if panel.name != &"Rear light clusters":
			continue
		if prepared and key in ["orange", "red"]:
			# Preserve the fine lens ribs when walking up to a parked car.
			panel.lod_bias = 128.0
		for surface in panel.mesh.get_surface_count():
			var glass := panel.get_active_material(surface) as StandardMaterial3D
			if key == "red" and panel.mesh.surface_get_name(surface) == "black":
				# This is the centre plate carrier, separate from the live lamps.
				var plate := ShaderMaterial.new()
				plate.shader = preload("res://scripts/tourer_plate.gdshader")
				plate.set_shader_parameter("registration_plate", preload("res://art/grand_tourer_plate.svg"))
				panel.set_surface_override_material(surface, plate)
				continue
			if not glass or glass.albedo_color.r < .10:
				continue
			var lens := finish.duplicate() as ShaderMaterial
			lens.set_shader_parameter("tint",glass.albedo_color)
			panel.set_surface_override_material(surface,lens)
			lens_finishes.append(lens)
	last_front_beam = -1.0
	last_lamps = Vector4(-1,-1,-1,-1)
	if prepared:
		_set_exterior(game, true)
	else:
		update(game)


# Keep the selected car when the driver walks away or changes vehicles.
# The original parked model still owns the gameplay footprint and door.
const PARKABLE := [3, 6, 7, 8, 9, 12, 13, 15, 18, 19, 26, 27, 30, 39, 45, 51, 53, 61, 69, 72, 73, 76, 81, 82, 84, 85]

# Decode one nearby car at a time. Only the main thread touches the live city.
var decoder: Thread
var pending_id := -1
var pending_key := ""
var scan_left := 0.0
var failed := {}


# Decode directly into the importer's image before it uploads a texture.
# GLTFDocument registers extensions globally, so opt in per parking job.
class ParkingImages extends GLTFDocumentExtension:
	func _import_preflight(state: GLTFState, _extensions: PackedStringArray) -> Error:
		return OK if state.has_meta(&"parking_textures") else ERR_SKIP

	func _parse_image_data(_state: GLTFState, bytes: PackedByteArray, mime: String, image: Image) -> Error:
		if mime not in ["image/jpeg", "image/png"]:
			return OK
		var result := image.load_jpg_from_buffer(bytes) if mime == "image/jpeg" else image.load_png_from_buffer(bytes)
		if result != OK:
			return result
		while maxi(image.get_width(), image.get_height()) > 1024:
			image.shrink_x2()
		return image.generate_mipmaps()


var parking_images: ParkingImages


static func _decode(path: String) -> PackedScene:
	var state := GLTFState.new()
	state.set_meta(&"parking_textures", true)
	var document := GLTFDocument.new()
	if document.append_from_file(path, state) != OK:
		return null
	# Keep wheel hardware and plates intact. The renderer selects detail by projected error.
	var meshes := state.get_meshes()
	if not meshes.is_empty():
		var shell_mesh: ImporterMesh = meshes[0].mesh
		if shell_mesh and shell_mesh.get_surface_count() and not shell_mesh.get_surface_lod_count(0):
			shell_mesh.generate_lods(60.0, 25.0, [])
	# The two dense lamp assemblies have thousands of subpixel prism faces.
	# Identify them by node rather than assuming a fixed mesh order.
	if path.get_file() in ["red.glb", "orange.glb"]:
		for node: GLTFNode in state.get_nodes():
			if node.original_name != "Rear light clusters" or node.mesh <= 0:
				continue
			var lenses: ImporterMesh = meshes[node.mesh].mesh
			if lenses and lenses.get_surface_count() and not lenses.get_surface_lod_count(0):
				lenses.generate_lods(60.0, 25.0, [])
	# Keep the importer alive for both stages. Pass only a resource between
	# threads, with no detached nodes to clean up on cancellation or quit.
	var body := document.generate_scene(state)
	if not body:
		return null
	var packed := PackedScene.new()
	var packed_result := packed.pack(body)
	body.free()
	return packed if packed_result == OK else null


func stop_loading() -> void:
	if decoder:
		# The importer can be waiting on a render command. During shutdown
		# there may be no next frame to service that command.
		while decoder.is_alive():
			RenderingServer.force_sync()
			OS.delay_msec(2)
		decoder.wait_to_finish()
		decoder = null
	if parking_images:
		GLTFDocument.unregister_gltf_document_extension(parking_images)
		parking_images = null


func _needs_body(game, id: int, key: String) -> bool:
	var parked: Node3D = game.parked_cars[id]
	if not parked.visible or game.culled_parked_layers.has(parked) or failed.has(key):
		return false
	var exterior := parked.get_node_or_null("Parked exterior")
	return not exterior or exterior.get_meta("body_key", "") != key


func prepare_bays(game, delta: float) -> void:
	if decoder:
		if decoder.is_alive():
			return
		var packed := decoder.wait_to_finish() as PackedScene
		decoder = null
		if selected.get(pending_id) == pending_key and _needs_body(game, pending_id, pending_key):
			if not packed or not _build_bay(game, pending_id, packed):
				failed[pending_key] = true
		return
	scan_left -= delta
	if scan_left > 0.0:
		return
	scan_left = .2
	var nearest := INF
	pending_id = -1
	for id: int in PARKABLE:
		if not selected.has(id) or not _needs_body(game, id, selected[id]):
			continue
		var distance: float = game.camera.global_position.distance_squared_to(game.parked_cars[id].global_position)
		if distance < nearest:
			nearest = distance
			pending_id = id
	if pending_id >= 0:
		pending_key = selected[pending_id]
		if not parking_images:
			parking_images = ParkingImages.new()
			GLTFDocument.register_gltf_document_extension(parking_images)
		decoder = Thread.new()
		if decoder.start(_decode.bind(folder.path_join(pending_key + ".glb")), Thread.PRIORITY_LOW) != OK:
			decoder = null
			failed[pending_key] = true


func _build_bay(game, id: int, packed: PackedScene) -> bool:
	var body := packed.instantiate() as Node3D
	if not body:
		return false
	# Reuse the parked host's wheel geometry. Rebuilding the whole host here
	# also built its interior, glazing and trim during a driving frame.
	var parked: Node3D = game.parked_cars[id]
	if id == game.PETERBILD:
		return Sleeper.park(game, parked, body)
	if id == game.VACUUM_TRUCK:
		return Tridem.park(game, parked, body)
	var host := parked.get_child(0) as Node3D
	if not host.has_meta("bay_pivots"):
		host.set_meta("bay_pivots", game._rig_wheels(host))
	var source: Array = host.get_meta("bay_pivots")
	if source.size() != 4:
		body.free()
		return false
	var fixture := Node3D.new()
	fixture.hide()
	game.add_child(fixture)
	var model := Node3D.new()
	model.rotation.y = PI
	fixture.add_child(model)
	# Copy the intrinsic shadow flags, even when the distant bay is suppressed.
	var suppressed: Array = game.suppressed_parked_shadows.get(parked, [])
	for part in suppressed:
		if is_instance_valid(part):
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if id == game.XC60_POLICE and selected[id] == "x5":
		model.add_child(host.get_node("Roof warning bar").duplicate(0))
	var wheels: Array[Node3D] = []
	for pivot: Node3D in source:
		var carrier := Node3D.new()
		model.add_child(carrier)
		carrier.transform = host.global_transform.affine_inverse() * pivot.get_parent_node_3d().global_transform
		var copy := pivot.duplicate(0) as Node3D
		carrier.add_child(copy)
		wheels.append(copy)
	for part in suppressed:
		if is_instance_valid(part):
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rig := {"vehicle_index":id, "vehicle_model":model, "ambulance":fixture,
		"player_wheels":wheels, "cabin_wheel":null, "cockpit_view":false}
	var fitter = get_script().new()
	fitter.selected[id] = selected[id]
	fitter.fit(game, rig, body)
	var ready := is_instance_valid(fitter.shell)
	if ready:
		fitter.park(game, parked, rig)
	fixture.free()
	return ready


# A background fixture is discarded immediately after parking. Transfer its
# branches once. The live driving rig must retain its own independent nodes.
static func _park_branch(source: Node3D, parent: Node3D, inverse: Transform3D, transfer: bool) -> Node3D:
	var pose := inverse * source.global_transform
	var branch := source if transfer else source.duplicate(0) as Node3D
	if transfer:
		source.get_parent().remove_child(source)
	branch.transform = pose
	parent.add_child(branch)
	return branch


# Each branch includes descendants such as the pickup tread and rally spokes.
# Walk through mounting nodes, stopping at the first drawable mesh per branch.
static func _park_wheel_parts(parent: Node3D, wheel: Node3D, inverse: Transform3D, transfer: bool) -> void:
	for child in parent.get_children():
		if not child is Node3D or not child.visible:
			continue
		if child is MeshInstance3D and child.layers and child.mesh:
			_park_branch(child, wheel, inverse, transfer)
		else:
			_park_wheel_parts(child, wheel, inverse, transfer)


# The two stock hosts use untextured spokes and fasteners. The gallery test
# compares all triangles within a group, including the two rally spoke variants.
static func _instance_parked_trim(exterior: Node3D) -> void:
	var key: String = exterior.get_meta("body_key")
	if key not in ["crew", "rallyec"] or not exterior.is_visible_in_tree():
		return
	var parts: Array[MeshInstance3D] = []
	var groups := {}
	for wheel in exterior.find_children("Parked wheel*", "Node3D", false, false):
		for pattern in ["Wheel spoke*", "Wheel bolt*" if key == "rallyec" else "Wheel lug fastener*"]:
			for part: MeshInstance3D in wheel.find_children(pattern, "MeshInstance3D", true, false):
				if part.layers and part.visible and part.mesh is ArrayMesh:
					groups[part.mesh] = [pattern, part.mesh.surface_get_array_len(0)]
					parts.append(part)
	if not parts.is_empty():
		preload("res://scripts/static_mesh_instances.gd").build(exterior, [], parts, 2, groups)


func park(city, parked: Node3D, parked_rig: Dictionary = {}) -> void:
	var game = city if parked_rig.is_empty() else parked_rig
	if game.vehicle_index not in PARKABLE:
		return
	# The articulated rigs retain their own axles. Each independent bay copy stays
	# level and unlit even when the driver exits on a ramp or mid-turn.
	if game.vehicle_index == city.PETERBILD:
		# Starting in the tractor skips its hidden bay during background loading.
		if not parked.has_node("Parked exterior") and is_instance_valid(shell) and shell.get_parent() == game.vehicle_model:
			var cab := shell.duplicate(0) as Node3D
			cab.rotation = Vector3.ZERO
			Sleeper.park(city, parked, cab)
		return
	if game.vehicle_index == city.VACUUM_TRUCK:
		return
	var previous := parked.get_node_or_null("Parked exterior")
	if previous:
		city._move_parked_render_state(previous, parked, null)
		previous.free()
		parked.get_child(0).show()
	if not is_instance_valid(shell) or shell.get_parent() != game.vehicle_model:
		return
	# A cockpit hides the shell and restores the original wheel offsets.
	var interior: bool = game.cockpit_view
	if interior:
		game.cockpit_view = false
		update(game)
	var exterior := Node3D.new()
	exterior.name = "Parked exterior"
	exterior.set_meta("body_key", shell.get_meta("body_key"))
	var inverse: Transform3D = game.ambulance.global_transform.affine_inverse()
	var transfer := not parked_rig.is_empty()
	var panels := _park_branch(shell, exterior, inverse, transfer)
	# Share textures and meshes, but never leave the brakes or reverse lamps on.
	for panel: MeshInstance3D in panels.find_children("*", "MeshInstance3D", true, false):
		for surface in panel.mesh.get_surface_count():
			var material := panel.get_surface_override_material(surface)
			if material == finish or material in lens_finishes:
				var idle := material.duplicate() as ShaderMaterial
				idle.set_shader_parameter("lamps", Vector4.ZERO)
				idle.set_shader_parameter("front_beam", 0.0)
				panel.set_surface_override_material(surface, idle)
	for pivot: Node3D in game.player_wheels:
		var wheel := Node3D.new()
		wheel.name = "Parked wheel"
		wheel.transform = inverse * pivot.global_transform
		exterior.add_child(wheel, true)
		_park_wheel_parts(pivot, wheel, pivot.global_transform.affine_inverse(), transfer)
	if shell.has_meta("patrol_bar"):
		var bar: Node3D = game.vehicle_model.get_node("Roof warning bar")
		_park_branch(bar, exterior, inverse, transfer)
	if interior:
		game.cockpit_view = true
		update(game)
	parked.get_child(0).hide()
	parked.add_child(exterior)
	_instance_parked_trim(exterior)
	city._move_parked_render_state(exterior, null, parked)


static func _body_finish(key: String, mesh: MeshInstance3D, mat: StandardMaterial3D,
		aerial := false, medium_van := false, conversion_van := false, glazed_loader := false) -> ShaderMaterial:
	var coating := ShaderMaterial.new()
	if key in ["midsize", "trail"]:
		coating.shader = preload("res://scripts/trail_finish.gdshader") if key == "trail" else preload("res://scripts/midsize_finish.gdshader")
		coating.set_shader_parameter("paint", mat.albedo_texture)
		coating.set_shader_parameter("surface", mat.roughness_texture)
		coating.set_shader_parameter("detail", mat.normal_texture)
		coating.set_shader_parameter("plate", preload("res://art/trail_plate.svg") if key == "trail" else preload("res://art/pickup_plate.svg"))
		return coating
	coating.shader = preload("res://scripts/local_vehicle_lamps.gdshader")
	coating.set_shader_parameter("paint",mat.albedo_texture)
	coating.set_shader_parameter("executive_paint", key == "executive")
	coating.set_shader_parameter("stainless", key == "steel")
	coating.set_shader_parameter("golf_cart", key == "cart")
	coating.set_shader_parameter("patrol_decals", key == "patrol" and mesh.name == &"Patrol SUV")
	coating.set_shader_parameter("surface",mat.roughness_texture)
	coating.set_shader_parameter("detail",mat.normal_texture)
	var bounds := mesh.get_aabb()
	if aerial:
		# Lens coordinates were measured before removing the baked ladder and basket.
		bounds = AABB(Vector3(-1.488723,.152119,-4.259216),Vector3(2.98,3.167583,8.51912))
	if key == "monsterst":
		coating.set_shader_parameter("rear_glass",Vector4(.743,.561,.024,.056))
		coating.set_shader_parameter("rear_offset",-.024)
	else:
		var zones: Array = REAR_LAMPS[key]
		if medium_van:
			# The revised roof height changes normalized lens positions.
			zones = [0, Vector4(302,396,17,9), Vector4(302,342,16,7), Vector4(306,375,15,9)]
		coating.set_shader_parameter("rear_offset",zones[0]/400.0)
		coating.set_shader_parameter("rear_glass",_rear_zone(zones[1]))
		coating.set_shader_parameter("rear_indicator",_rear_zone(zones[2]))
		coating.set_shader_parameter("rear_reverse",_rear_zone(zones[3]))
		# The ladder side lacks a matching lens housing. The vintage tractor
		# has a bare rear axle casting on both sides.
		# Keep the refuse truck lights on the header above the moving lifter.
		if key == "silverm":
			coating.set_shader_parameter("rear_frame",_rear_zone(Vector4(216,323,101,43)))
			coating.set_shader_parameter("sedan_lamps",true)
		elif key == "refusev":
			coating.set_shader_parameter("rear_frame",_rear_zone(Vector4(175,92,55,14)))
		elif key == "rallyec":
			coating.set_shader_parameter("rear_frame",_rear_zone(Vector4(288,293,31,37)))
			coating.set_shader_parameter("rally_panel",preload("res://art/rally_tail.svg"))
			coating.set_shader_parameter("rally_livery",true)
		elif key == "fireiq":
			coating.set_shader_parameter("rear_frame",_rear_zone(Vector4(307,493,21,43)))
		elif key == "rtea":
			coating.set_shader_parameter("rear_frame",_rear_zone(Vector4(155,447,23,22)))
	coating.set_shader_parameter("classic_enamel",key=="classs")
	coating.set_shader_parameter("response_suv",key=="response")
	coating.set_shader_parameter("supercar_lamps",key=="sun")
	if key == "medkl":
		# The patient transport van has a dedicated roof and side panel atlas.
		coating.set_shader_parameter("medical_van", true)
		coating.set_shader_parameter("service_panel", preload("res://art/ambulance_checks.svg"))
	elif key == "redg9":
		coating.set_shader_parameter("pumper", true)
		coating.set_shader_parameter("service_panel", preload("res://art/pumper_sides.svg"))
	elif key == "redx9":
		coating.set_shader_parameter("roadside", true)
		coating.set_shader_parameter("service_panel", preload("res://art/roadside_panels.svg"))
	var orange_fastback := key == "orange" and mesh.name == &"Orange fastback"
	if orange_fastback:
		coating.set_shader_parameter("orange_registration", true)
		coating.set_shader_parameter("registration_plate", preload("res://art/fastback_plate.svg"))
	if key == "red":
		coating.set_shader_parameter("tourer", true)
	if conversion_van:
		coating.set_shader_parameter("conversion_van", true)
	if conversion_van or key == "red" or orange_fastback:
		coating.set_shader_parameter("skyline", load("res://environment/portland_landing_pad.exr"))
	coating.set_shader_parameter("white_roadster", key == "roadster" and mesh.name == &"White roadster")
	coating.set_shader_parameter("glazed_loader", glazed_loader)
	coating.set_shader_parameter("two_door", key == "car1w" and mesh.name == &"Classic two-door")
	coating.set_shader_parameter("blue_coupe",key=="muscleb")
	coating.set_shader_parameter("black_coupe",key=="muscleh")
	coating.set_shader_parameter("striped_fastback",key=="stripes")
	coating.set_shader_parameter("round_tail_pair",key=="bluewing")
	coating.set_shader_parameter("pickup_lamps",key=="monsterst")
	var pickup_trim := key == "monsterst" and mesh.name == &"Tapered pickup chassis"
	coating.set_shader_parameter("pickup_trim", pickup_trim)
	if pickup_trim:
		coating.set_shader_parameter("registration_plate", preload("res://art/pickup_plate.svg"))
	coating.set_shader_parameter("rear_depth",{"cart":.947,"steel":.94,"refusev":.854 if glazed_loader else .91,"gtpy":.78,"rtea":.66,"medkl":.83}.get(key,.895))
	coating.set_shader_parameter("span",bounds.size)
	coating.set_shader_parameter("origin",bounds.position)
	coating.set_shader_parameter("headlamps",Vector4(.645,.371,.082,.026) if medium_van else HEADLAMPS[key])
	coating.set_shader_parameter("front_glass",Vector2(.64,.308) if medium_van else FRONT[key])
	coating.set_shader_parameter("front_offset", {
		"monsterst":.039, "medkl":-.043, "redg9":.012, "gtpy":-.039, "rtea":-.054, "refusev":.010,
	}.get(key,0.0))
	coating.set_shader_parameter("second_pair", {"steel":.4575, "hatch":.412, "e30":.662, "muscleh":.394, "blower":.494, "closedhood":.531}.get(key,0.0))
	# Keep the rearward tractor pods separate from the bonnet and tyres.
	coating.set_shader_parameter("beam_depth", {
		"steel":Vector2(-.01,.060), "rtea":Vector2(.32,.40), "refusev":Vector2(-.01,.035),
	}.get(key,Vector2(-.01,.145)))
	coating.set_shader_parameter("signal_depth", {
		"cart":Vector2(.05,.17), "steel":Vector2(-.01,.05), "gtpy":Vector2(.29,.375), "rtea":Vector2(.32,.40),
		"refusev":Vector2(-.01,.035),
	}.get(key,Vector2(-.01,.15)))
	# Lens centre and half-size in mirrored shell coordinates. Restrict
	# depth so the front optics cannot illuminate equipment behind them.
	coating.set_shader_parameter("beacon",{
		"response": Vector4(.375,.949,.163,.023),
		"fire": Vector4(.585,.797,.052,.012),
		"fireiq": Vector4(.53,.69,.085,.014),
		"patrol": Vector4(.45,.982,.103,.015),
		"redg9": Vector4(.38,.855,.211,.015),
		"gtpy": Vector4(.62,.984,.043,.014),
	}.get(key,Vector4.ZERO))
	coating.set_shader_parameter("beacon_depth",{
		"response": Vector2(.571,.664),
		"fire": Vector2(.025,.083),
		"fireiq": Vector2(.08,.14),
		"patrol": Vector2(.57,.655),
		"redg9": Vector2(.049,.084),
		"gtpy": Vector2(.67,.71),
	}.get(key,Vector2.ZERO))
	coating.set_shader_parameter("amber_beacon",key=="gtpy")
	return coating


# Permanent replacements only. The original nodes still drive lights and
# translations, but their hidden geometry never needs another render pose.
static func _retire_geometry(part: GeometryInstance3D) -> void:
	part.layers = 0
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.set_notify_transform(false)


# Use the same axle centres in the gallery, yard and emergency fleet.
const PATROL_RADIUS := .37055
const PATROL_SEAT := Vector3(0, -.168, .082)


static func _patrol_hub(point: Vector3) -> Vector3:
	return Vector3(signf(point.x) * (.8265 if point.z < 0 else .8285),
			PATROL_RADIUS, signf(point.z) * 1.4325)


static func _fit_patrol_rim(rim: MeshInstance3D) -> void:
	rim.mesh = preload("res://scripts/cross_spoke_wheel.gd").split_spoke()
	rim.scale = Vector3(.235 / .205, PATROL_RADIUS / .32, PATROL_RADIUS / .32)


static func _fit_fleet_rim(model: Node3D, rim: MeshInstance3D) -> void:
	# Fleet models face +Z. Only moving units have a steering carrier and roll pivot.
	var centre := model.to_local(rim.to_global(rim.get_aabb().get_center()))
	var hub := _patrol_hub(Vector3(centre.x, 0, -centre.z))
	hub.z = -hub.z
	var pivot := rim.get_parent_node_3d()
	if pivot.has_meta("radius"):
		pivot.get_parent_node_3d().global_position = model.to_global(hub)
		pivot.set_meta("radius", PATROL_RADIUS)
	rim.global_transform = model.global_transform * Transform3D(Basis(Vector3.UP, PI if hub.x < 0 else 0.0), hub)
	_fit_patrol_rim(rim)


# The yard and response SUV share the same exterior as the default police card.
# Keep the original rig, lights and collision dimensions under the shell.
func fit_patrol(model: Node3D) -> ShaderMaterial:
	if folder.is_empty() or not FileAccess.file_exists(folder.path_join("patrol.png")):
		return null
	var body := _load_shell("patrol")
	if not body:
		return null
	var parts := body.find_children("*", "MeshInstance3D", true, false)
	if parts.is_empty():
		body.free()
		return null
	var mesh := parts[0] as MeshInstance3D
	var mat := mesh.get_active_material(0) as StandardMaterial3D
	if not mat or not mat.albedo_texture:
		body.free()
		return null
	# Move the response crew and their controls together to keep the hands on the rim.
	var crew := model.get_node_or_null("TrafficOccupants") as Node3D
	var fitted := mesh.name == &"Patrol SUV"
	var seat_offset := PATROL_SEAT * Vector3(1, 1, -1)
	if fitted and crew:
		crew.position += seat_offset
	for part: GeometryInstance3D in model.find_children("*", "GeometryInstance3D", true, false):
		if part.name.begins_with("Performance tire"):
			if fitted and part is MeshInstance3D:
				_fit_fleet_rim(model, part)
			continue
		if fitted and crew:
			if crew.is_ancestor_of(part):
				continue
			if part.name in [&"Patrol steering rim", &"Patrol steering controls"]:
				part.global_position += model.global_basis * seat_offset
				continue
		_retire_geometry(part)
	var coating := _body_finish("patrol", mesh, mat)
	mesh.set_surface_override_material(0, coating)
	body.name = "Local patrol exterior"
	body.rotation.y = PI
	model.add_child(body)
	return coating


# Passengers can spawn before or after the first exterior update.
func align_cabin_passengers(group: Node3D) -> void:
	if not group or not is_instance_valid(shell) or not FITTED_AXLES.has(shell.get_meta("body_key", "")):
		return
	# Passenger coordinates face +Z in the host, opposite the driver rig.
	group.position = Vector3(0, seat_adjustment, -seat_back) if shell.visible else Vector3.ZERO


func fit_suv_passengers(group: Node3D) -> void:
	if group and is_instance_valid(shell) and shell.has_meta("suv_seats"):
		group.position.y = seat_adjustment if shell.visible else 0.0


func fit_pickup_passengers(group: Node3D) -> void:
	if not group or not is_instance_valid(shell) or not shell.has_meta("crew_bench"):
		return
	align_cabin_passengers(group)
	for passenger: Node3D in group.get_children():
		if passenger.has_node("Pickup rear legs"):
			# The pickup model faces +Z. Move the hips clear of the new seat back.
			var seat := -.675 if shell.get_meta("body_key") == "midsize" else -.488
			passenger.position.z = seat if shell.visible else -.753


func _set_exterior(game, exterior: bool) -> void:
	if shell.visible != exterior:
		shell.visible = exterior
		if rolling_shutter:
			game.driven_fire_locker.set_fitted_shutter(rolling_shutter if exterior else null)
		if FITTED_AXLES.has(shell.get_meta("body_key", "")):
			align_cabin_passengers(game.vehicle_model.get_node_or_null("FreeDrivePassengers"))
		if shell.has_meta("suv_seats"):
			fit_suv_passengers(game.vehicle_model.get_node_or_null("FreeDrivePassengers"))
		if shell.has_meta("crew_bench"):
			fit_pickup_passengers(game.vehicle_model.get_node_or_null("FreeDrivePassengers"))
		for control in controls:
			control.node.position = control.rest + (control.offset if exterior else Vector3.ZERO)
		for wheel in patrol_wheels:
			wheel.node.scale = wheel.scale * (.3655 / wheel.radius) if exterior else wheel.scale
			wheel.node.set_meta("radius", .3655 if exterior else wheel.radius)
		if steering_trim:
			steering_trim.visible = exterior
		for rim in fitted_wheel_parts:
			rim.visible = exterior
			if rim.has_meta("stock_radius"):
				rim.get_parent().set_meta("radius", .32 * rim.scale.y if exterior else rim.get_meta("stock_radius"))
		for wheel in coupe_wheels:
			wheel.node.mesh = wheel.fitted if exterior else wheel.original
		if not monster_wheels.is_empty():
			for wheel in monster_wheels:
				wheel.face.visible = exterior
				wheel.tyre.mesh = wheel.open if exterior else wheel.closed
				wheel.pivot.scale = wheel.scale if exterior else Vector3.ONE
				wheel.pivot.set_meta("radius", MONSTER_RADIUS if exterior else wheel.radius)
			if not game.vehicle_model.has_meta("monster_axles"):
				game._pose_monster_axles(game.vehicle_model, game.player_wheels)
			for axle: Dictionary in game.vehicle_model.get_meta("monster_axles"):
				if not axle.has("wide"):
					axle.wide = axle.groups
					axle.narrow = _inboard_suspension(axle.groups)
				axle.groups = axle.narrow if exterior else axle.wide
			game._pose_monster_axles(game.vehicle_model, game.player_wheels)
		for wheel in rolling:
			wheel.mesh.visible = exterior
			wheel.pivot.position.y = wheel.rest + (wheel.radius - wheel.original if exterior else 0.0)
			wheel.pivot.set_meta("radius", wheel.radius if exterior else wheel.original)
		for entry in stock:
			# A zero layer mask still sends every movement to the renderer.
			# Synchronise the parked render transform before revealing the cab,
			# even when the vehicle stopped before the camera changed.
			if entry.notify:
				entry.piece.set_notify_transform(not exterior)
				if not exterior:
					entry.piece.notification(Node3D.NOTIFICATION_TRANSFORM_CHANGED)
			entry.piece.layers = 0 if exterior else entry.layers
			entry.piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if exterior else entry.shadow


func _fit_trail_cluster(body: Node3D) -> void:
	# Two recessed 88 mm dials share one printed surface. The print helper faces -Z.
	trail_cluster = Node3D.new()
	trail_input = Vector2.INF
	trail_cluster.name = "Crossover instruments"
	trail_cluster.position = Vector3(-.301, .930, -.520)
	trail_cluster.basis = Basis(Vector3.RIGHT, deg_to_rad(-26)) * Basis(Vector3.UP, PI)
	body.add_child(trail_cluster)
	var printing := preload("res://vehicles/printed_instruments.gd").new()
	var pins := printing.fit_circles(trail_cluster, [Vector4(.095,0,0,.044), Vector4(-.095,0,0,.044)],
			preload("res://art/trail_dials.svg"), "Crossover")
	trail_speed = printing.add_pointer(trail_cluster, "Speed", Vector3(pins[0].x, 0, pins[0].z), .037)
	trail_revs = printing.add_pointer(trail_cluster, "Revs", Vector3(pins[1].x, 0, pins[1].z), .037)
	trail_cluster.hide()


func _update_trail_cluster(game) -> void:
	if trail_cluster.visible != game.cockpit_view:
		trail_cluster.visible = game.cockpit_view
	if not game.cockpit_view:
		return
	var kmh: float = absf(game._current_measured_speed(game.ambulance)) * 3.6
	var current := Vector2(kmh, game.road_engine_load)
	if current == trail_input:
		return
	trail_input = current
	trail_speed.rotation_degrees.z = lerpf(-120, 120, minf(kmh / 160., 1.))
	# Estimate engine revs from simulated gear changes and throttle load.
	var lower := 0.
	var rpm := 6100.
	for upper: float in [32., 62., 102., 160.]:
		if kmh < upper:
			rpm = lerpf(850. if lower == 0 else 3100., 5850., inverse_lerp(lower, upper, kmh))
			break
		lower = upper
	trail_revs.rotation_degrees.z = lerpf(-120, 120, (rpm + 500. * game.road_engine_load) / 8000.)


func update(game) -> void:
	if not is_instance_valid(shell):
		return
	if trail_cluster:
		_update_trail_cluster(game)
	if sleeper_dials:
		Sleeper.update_dials(game, self)
	# These cabs keep the same glazing and controls in both views.
	var exterior: bool = not game.cockpit_view or shell.get_meta("body_key") in ["cart", "trail", "midsize", Sleeper.KEY]
	# Older local downloads still include a fixed ladder.
	if fixed_ladder and game.pancake_rescue.deployed():
		exterior = false
	if game.driven_fire_locker and not rolling_shutter and game.driven_fire_locker.lift > .001:
		exterior = false
	if game.vehicle_index == game.FARM_TRACTOR:
		var winter: bool = game.weather.season == 4
		if plough_mount and winter != plough_mount.visible:
			plough_mount.visible = winter
			finish.set_shader_parameter("retract_hitch", winter)
		if winter and not plough_mount:
			exterior = false
	_set_exterior(game, exterior)
	if not exterior:
		return
	var beam := 3.0 * maxf(game.last_night, 0.0)
	if is_instance_valid(game.player_high_beams) and game.player_high_beams.visible:
		beam = 5.0
	if beam != last_front_beam:
		finish.set_shader_parameter("front_beam", beam)
		last_front_beam = beam
	var beacon := 0.0
	if game.lights_on:
		beacon = 2.0 if game.calm_mode or game.steady_player_lights else (1.0 if int(game.light_phase*2.0)%2 else -1.0)
	# A fitted tail lens combines both circuits even on hosts with separate optics.
	var stop: StandardMaterial3D = game.player_brake_lens
	var tail := stop.emission_energy_multiplier if stop else 0.0
	if stop and tail == 0.0 and stop.has_meta(&"position_lamp"):
		var position: StandardMaterial3D = stop.get_meta("position_lamp")
		tail = position.emission_energy_multiplier
	var lamps := Vector4(tail,
			game.reverse_lens.emission_energy_multiplier if game.reverse_lens else 0.0,
			game.driven_turn_signals.visible_direction,beacon)
	if lamps != last_lamps:
		finish.set_shader_parameter("lamps",lamps)
		for lens in lens_finishes:
			lens.set_shader_parameter("lamps",lamps)
		last_lamps = lamps


# 66 by 43 inch tyres. Keep the steering and suspension pivots, including
# their live spring travel, when switching back to the original cockpit.
const MONSTER_RADIUS := .8382

# Translate both mounts and all rest poses together. The smaller truck has
# wider tyres on a narrower track. Slim the dampers radially without shortening them.
static func _inboard_suspension(groups: Array) -> Array:
	var fitted := groups.duplicate(true)
	for group: Dictionary in fitted:
		var joint: Vector3 = group.joint
		if joint.x == 0.0: continue
		var strut: bool = group.parts[0].part.name.begins_with("Suspension link")
		var mount := .26 if strut else .34
		var axis: Vector3 = (group.fixed - joint).normalized()
		var radial := Basis.IDENTITY
		if not strut:
			for i in 3:
				radial[i] = radial[i]*.56 + axis*axis[i]*.44
		var shift := Vector3.RIGHT * (signf(joint.x)*mount - joint.x)
		group.joint += shift
		group.fixed += shift
		for link: Dictionary in group.parts:
			var rest: Transform3D = link.pose
			link.pose = Transform3D(radial * rest.basis, group.joint + radial * (rest.origin - joint))
	return fitted


func _fit_monster_truck(game, body: Node3D, mesh: MeshInstance3D) -> void:
	body.position.y = -.085
	for control: Node3D in [game.cabin_wheel, game.vehicle_model.find_child("Seat cushion", true, false),
			game.vehicle_model.find_child("Monster footboard", true, false)]:
		controls.append({"node":control, "rest":control.position, "offset":body.position})
	body.scale.x = .94
	for pivot: Node3D in game.player_wheels:
		var carrier := pivot.get_parent_node_3d()
		var rest := carrier.position
		var radius: float = pivot.get_meta("radius")
		var radial := MONSTER_RADIUS/radius
		var stretch := Vector3(1.0922/.96, radial, radial)
		var tyre := pivot.find_child("All terrain tire*", true, false) as MeshInstance3D
		var opened := preload("res://scripts/monster_wheel_face.gd").open_tyre(tyre, pivot, signf(rest.x))
		var face := MeshInstance3D.new()
		face.name = "Recessed wheel face"
		face.mesh = preload("res://scripts/monster_wheel_face.gd").mesh()
		face.rotation.y = PI if rest.x < 0 else 0.0
		face.scale = stretch.inverse()
		pivot.add_child(face)
		monster_wheels.append({"pivot":pivot, "radius":radius, "scale":stretch, "face":face,
				"tyre":tyre, "open":opened, "closed":tyre.mesh})
		controls.append({"node":carrier, "rest":rest,
				"offset":Vector3(signf(rest.x)*1.2446-rest.x, MONSTER_RADIUS-rest.y, 0)})

	# The bundled mesh already clears the steering arc. Older external GLBs still need the fit.
	if mesh.name == &"Tapered pickup chassis":
		return

	# Taper the lower frame inside the turning circle, leaving the painted
	# upper body and its lamp coordinates intact. Transform normals by the
	# inverse transpose of the local deformation.
	var arrays := mesh.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
	for i in points.size():
		var v := points[i]
		if v.y >= 2.13:
			continue
		var t := clampf((v.y-1.87)/.26,0,1)
		var width := .50 + .50*t*t*(3.0-2.0*t)
		var slope := v.x*3.0*t*(1.0-t)/.26
		points[i].x *= width
		var n := normals[i]
		n.x /= width
		n.y -= slope*n.x
		normals[i] = n.normalized()
		if not tangents.is_empty():
			var j := i*4
			var tangent := Vector3(tangents[j]*width+slope*tangents[j+1], tangents[j+1], tangents[j+2]).normalized()
			tangents[j] = tangent.x
			tangents[j+1] = tangent.y
			tangents[j+2] = tangent.z
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
	var fitted := ArrayMesh.new()
	fitted.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.mesh = fitted


# Keep the host steering knuckles. Only the roll radius and axle height
# change, so the narrow fronts keep ground contact as they turn.
func _fit_vintage_wheels(game, body: Node3D) -> bool:
	if game.player_wheels.size() != 4:
		return false
	for pivot: Node3D in game.player_wheels:
		var hub: Vector3 = game.ambulance.to_local(pivot.global_position)
		var axle := "front" if hub.z < 0 else "rear"
		var side := "right" if hub.x > 0 else "left"
		var mesh := body.find_child("Rolling %s %s" % [axle,side],true,false) as MeshInstance3D
		if not mesh:
			rolling.clear()
			return false
		rolling.append({"mesh":mesh, "pivot":pivot, "original":pivot.get_meta("radius"),
				"rest":pivot.position.y, "radius":.604 if hub.z < 0 else .969})
	return true


const PATROL_BEAM := Vector3(0, -.88, .47)


# Keep the original lens nodes as beam anchors. The paired surfaces use the
# shared day/night material and stay independent of vehicle selection.
func group_patrol_lamps(aircraft: Node3D) -> void:
	if not aircraft.has_node("Local patrol fuselage"):
		return
	var groups := []
	for component in ["housing", "reflector", "lens"]:
		groups.append(aircraft.find_children("Landing lamp " + component + "*", "MeshInstance3D", true, false))
	_fit_trim(aircraft, groups, "Paired landing lamps", true)


func fit_aircraft(aircraft: Node3D, main: Node3D, tail: Node3D, medical: bool) -> void:
	var body := _load_shell("medical" if medical else "helicopter")
	if not body:
		return
	for part: GeometryInstance3D in aircraft.find_children("*", "GeometryInstance3D", true, false):
		if part == main or part == tail or main.is_ancestor_of(part) or tail.is_ancestor_of(part):
			continue
		if medical and part.name in ["Rotor mast", "Fan hub", "Fenestron gearbox support", "Fenestron gearbox cover"]:
			continue
		if medical and part.name.begins_with("Skid ") and part is MeshInstance3D:
			# Move the rear clamps and braces under the shorter cabin together.
			if (part.name.begins_with("Skid clamp") or part.name.begins_with("Skid saddle") or part.name.begins_with("Skid cross")) \
					and (part.transform * part.get_aabb()).get_center().z < -.85:
				part.position.z += .91
		if medical and (part.name.begins_with("Skid ") or part.name.begins_with("Black tubular skid") \
				or part.name.begins_with("Chamfered polymer skid pad") or part.name.begins_with("Landing lamp ") \
				or part.name.begins_with("Belly beacon ") or part.name.contains("fenestron shroud")):
			continue
		if not medical and part.name.begins_with("Landing lamp "):
			# The original lens centres sit inside the deeper replacement nose.
			# Seat both cylinders through the skin and aim their Y axes along the beams.
			var axis := PATROL_BEAM.normalized()
			var seat := Vector3(signf(part.position.x) * .31, .90, 3.30)
			var offset := 0.0
			if part.name.begins_with("Landing lamp reflector"):
				offset = .071
			elif part.name.begins_with("Landing lamp lens"):
				offset = .094
			part.basis = Basis(Vector3.RIGHT, axis, Vector3.RIGHT.cross(axis))
			part.position = seat + axis * offset
			continue
		# Locale changes toggle the original lettering and its translation.
		# Keep both off the replacement fuselage regardless of visibility.
		_retire_geometry(part)
	aircraft.add_child(body)
	body.name = "Local medical fuselage" if medical else "Local patrol fuselage"


func fit_combine(model: Node3D) -> void:
	var body := _load_shell("combine")
	if not body:
		return
	# The rebuilt skin replaces only the green pressing. Keep the articulated
	# machine's service hatch and reuse its height-dependent enamel.
	var covers := body.find_child("Swept leaf covers", true, false) as MeshInstance3D
	var panel := model.find_child("Leaf panel", true, false) as MeshInstance3D
	panel.hide()
	if covers:
		covers.set_surface_override_material(0, panel.get_active_material(0))
	else:
		# Older local exports include the white service cover.
		for label in ["Upper side cover", "Service door seams", "Service latches"]:
			model.find_child(label, true, false).hide()
	model.add_child(body)
	body.name = "Local combine panels"


var patrol_scene: PackedScene


func _load_shell(key: String) -> Node3D:
	if key == "patrol" and patrol_scene:
		return patrol_scene.instantiate()
	if folder.is_empty() or not FileAccess.file_exists(folder.path_join("%s.glb" % key)):
		return null
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(folder.path_join("%s.glb" % key), state) != OK:
		return null
	var body := doc.generate_scene(state) as Node3D
	if not body:
		return null
	if body.find_children("*", "MeshInstance3D", true, false).is_empty():
		body.free()
		return null
	if key == "patrol":
		# Share textures and meshes. Each instance gets independent lamp uniforms.
		var packed := PackedScene.new()
		if packed.pack(body) == OK:
			patrol_scene = packed
	return body
