extends Node3D

# Only the museum plaques use historical aircraft names. Keep the stable
# node names and the public vehicle selector independent of these inscriptions.
const HISTORICAL_TITLES := {
	"Douglas DC-3": "Douglas DC-3",
	"Viggen": "Saab 37 Viggen",
	"Draken": "Saab 35 Draken",
	"P-51 Mustang": "North American P-51 Mustang",
	"Mosquito": "de Havilland Mosquito",
	"P-47 Thunderbolt": "Republic P-47 Thunderbolt",
	"Hawker Hurricane": "Hawker Hurricane",
	"Spitfire": "Supermarine Spitfire",
	"Hawker Tempest": "Hawker Tempest",
	"SK 60": "Saab 105 (SK 60)",
	"Triplane": "Fokker Dr.I",
}

# Rear wall. Each model gets its own length and width at 1:10, in metres.
const SERVICE_GALLERY := [
	["Military tanker", "display_tanker", -6.0, .701, .276, PI*.5],
	["Patrol launch", "display_launch", -2.35, 1.590, .380, PI*.5],
	["Tracked carrier", "display_tracks", 2.35, .690, .210, 0.0],
	["Infantry fighting vehicle", "display_armour", 6.0, .655, .317, -PI*.5],
]

const SITE := Vector3(-376, 0, 61)
const PARKING_X := Vector2(5.4, 15.6)
const PARKING_FRONT := -14.8
const PARKING_DEPTH := 5.25
const MAP_STOP := Vector3(-376, 0, 41.0)
const ROOF_CENTER_Y := 10.25
const ROOF_THICKNESS := .44
const ROOF_BEAM_Z := [-6.0,-.15,5.7,11.55,16.5]
const ROOF_BEAM_HEIGHT := 9.7
enum Aircraft { MUSTANG, SPITFIRE, MOSQUITO, VIGGEN, DRAKEN, SK60, DC3, THUNDERBOLT, HURRICANE, TEMPEST, TRIPLANE,
	CHIN_FIGHTER, CAMO_JET, SILVER_JET, TWIN_TAIL, TALL_TAIL }

# Full-size source shells are reduced together so visitors can compare spans.
const SCALE_GALLERY := [
	[Aircraft.CHIN_FIGHTER, "Propeller fighter", "museum_chin_fighter", -5.45],
	[Aircraft.CAMO_JET, "Camouflaged jet", "museum_camo_jet", -1.85],
	[Aircraft.SILVER_JET, "Silver jet", "museum_silver_jet", 1.65],
	[Aircraft.TWIN_TAIL, "Twin-tail bomber", "museum_twin_tail", 6.7],
	[Aircraft.TALL_TAIL, "High-fin bomber", "museum_tall_tail", 13.45],
]

# Keep indoor exhibits visible to cameras and local lamps on layer 16.
const SHELTER_LAYER := 16
const SHELTER_MASK := 1 << (SHELTER_LAYER - 1)
var indoor_groups: Dictionary[Node3D, Array] = {}
var sheltered_nearby := false

var city: Node3D
var sheltered_casters: Array[MeshInstance3D] = []
var shaded_by_hangar := false

var exhibit_bounds_owners: Dictionary[int, StringName] = {}

func build(town: Node3D) -> void:
	set_process(false)
	city = town
	name = "AviationMuseum"
	position = SITE
	city.add_child(self)
	var zinc := Color("#45525a")
	var cream := Color("#d0c4ae")
	var navy := Color("#172c41")
	var copper := Color("#a64a34")
	var concrete := Color("#8c9395")
	var forecourt := Rect2(-34.5,PARKING_FRONT,69,6.1)
	var west_pad := Rect2(-42.65,-12.1,22.0,31.0)
	var parking_rear := PARKING_FRONT + PARKING_DEPTH
	for section: Rect2 in [
		Rect2(forecourt.position, Vector2(PARKING_X.x-forecourt.position.x, west_pad.position.y-PARKING_FRONT)),
		Rect2(west_pad.end.x,west_pad.position.y,PARKING_X.x-west_pad.end.x,forecourt.end.y-west_pad.position.y),
		Rect2(PARKING_X.y,PARKING_FRONT,forecourt.end.x-PARKING_X.y,forecourt.size.y),
		Rect2(PARKING_X.x,parking_rear,PARKING_X.y-PARKING_X.x,forecourt.end.y-parking_rear),
	]:
		var center := section.get_center()
		_floor("Museum forecourt", Vector3(section.size.x,.14,section.size.y), Vector3(center.x,-.083,center.y), concrete)
	var parking_width := PARKING_X.y - PARKING_X.x
	var parking_x := (PARKING_X.x + PARKING_X.y) * .5
	var parking_center := PARKING_FRONT + PARKING_DEPTH * .5
	var driveway_depth := 2.8
	var parking_tint := Color("#535b60")
	_floor("Museum driveway", Vector3(parking_width,.14,driveway_depth),
		Vector3(parking_x,-.083,PARKING_FRONT-driveway_depth*.5), parking_tint)
	_floor("Museum visitor parking", Vector3(parking_width,.14,PARKING_DEPTH),
		Vector3(parking_x,-.083,parking_center), parking_tint)
	for x in [6.0, 9.0, 12.0, 15.0]:
		_box("Visitor parking stripe", Vector3(.10,.012,5.1), Vector3(x,-.004,parking_center), Color.WHITE)
	_box("Visitor parking end line", Vector3(9.1,.012,.10), Vector3(10.5,-.004,parking_rear), Color.WHITE)
	var sign_z := parking_rear - .9
	_box("Visitor parking sign post", Vector3(.08,2.3,.08), Vector3(16.1,1.15,sign_z), zinc)
	_box("Visitor parking sign face", Vector3(.65,.75,.09), Vector3(16.1,2.0,sign_z-.04), Color("#215997"))
	_sign("P", Vector3(16.1,2.0,sign_z-.10), .009, .55)
	city._register_sheltered_floor(_floor("Museum concrete floor", Vector3(41,.14,25.8), Vector3(0,-.081,4.20), Color("#a2a6a1")))
	const WALL_THICKNESS := .34
	const SIDE_WALL_X := 20.5
	const FASCIA_Z := -8.66
	const FASCIA_DEPTH := .40
	const SIDE_FRONT_Z := FASCIA_Z + FASCIA_DEPTH * .5
	const BACK_WALL_Z := 17.15
	const ENTRANCE_HALF_WIDTH := 2.8
	const WING_FRONT_Z := -8.89
	var outside_x := SIDE_WALL_X + WALL_THICKNESS * .5
	var wing_width := outside_x - ENTRANCE_HALF_WIDTH
	var wing_center_x := (outside_x + ENTRANCE_HALF_WIDTH) * .5
	var back_edge := BACK_WALL_Z + WALL_THICKNESS * .5
	var side_wall_size := Vector3(WALL_THICKNESS, 10.1, back_edge - SIDE_FRONT_Z)
	var side_wall_z := (SIDE_FRONT_Z + back_edge) * .5
	_wall("Hangar west wall", side_wall_size, Vector3(-SIDE_WALL_X, 5.05, side_wall_z), zinc)
	_wall("Hangar east wall", side_wall_size, Vector3(SIDE_WALL_X, 5.05, side_wall_z), zinc)
	_wall("Hangar back wall", Vector3(2.0 * SIDE_WALL_X - WALL_THICKNESS, 10.1, WALL_THICKNESS),
		Vector3(0, 5.05, BACK_WALL_Z), cream)
	var wing_finish := _siding(Color("#416789"), wing_width)
	var window_material := ShaderMaterial.new()
	window_material.shader = preload("res://environment/aviation_windows.gdshader")
	for side in [-1,1]:
		_wall("Entrance wing", Vector3(wing_width, 4.4, SIDE_FRONT_Z - WING_FRONT_Z),
			Vector3(side * wing_center_x, 2.2, (SIDE_FRONT_Z + WING_FRONT_Z) * .5), navy, wing_finish)
		_opaque_panel("Clerestory backing", Vector3(wing_width, 2.82, .26),
			Vector3(side * wing_center_x, 5.78, SIDE_FRONT_Z - .13), zinc)
		for x in [5.8, 9.55, 13.3, 17.05]:
			var bay := _box("Clerestory bay", Vector3(3.46, 2.15, .40), Vector3(side*x, 6.1, -8.74), zinc)
			bay.material_override = window_material
	_wall("Hangar fascia", Vector3(outside_x * 2.0, 2.95, FASCIA_DEPTH),
		Vector3(0, 8.67, FASCIA_Z), zinc, _siding(Color("#adbcc5"), outside_x * 2.0))
	_wall("Entrance header", Vector3(5.6,3.15,.38), Vector3(0,5.58,-8.7), navy)
	_box("Entrance marquee", Vector3(10.6,.27,2.55), Vector3(0,4.07,-9.65), copper)
	_box("Marquee lettering panel", Vector3(10.35,1.05,.15), Vector3(0,4.62,-10.87), navy)
	_sign("Aviation museum", Vector3(0,4.61,-10.98), .018, 9.6)
	_opaque_panel("Roof", Vector3(42,ROOF_THICKNESS,26.75), Vector3(0,ROOF_CENTER_Y,4.18), zinc)
	var strip: StandardMaterial3D = city._material(Color("#fff0d1"), .55, true)
	for z in ROOF_BEAM_Z:
		_box("Roof beam %.2f" % z, Vector3(40.5,.38,.30), Vector3(0,ROOF_BEAM_HEIGHT,z), navy)
		_rod("Truss brace", Vector3(-20.2,8.1,z), Vector3(-15.1,9.63,z), .20, zinc, self)
		_rod("Truss brace", Vector3(20.2,8.1,z), Vector3(15.1,9.63,z), .20, zinc, self)
		for x in [-13.5,0,13.5]:
			_box("Hangar light strip", Vector3(3.6,.07,.21), Vector3(x,9.46,z), cream).material_override = strip
	for points in [Vector3(-11.8,7,4.5), Vector3(11.8,7,5.5), Vector3(0,7,-3)]:
		var lamp := OmniLight3D.new()
		lamp.position = points
		lamp.omni_range = 17
		lamp.light_energy = 1.42
		lamp.light_color = Color("#fff1da")
		add_child(lamp)
	for x in [-2.35,2.35]:
		_box("Visitor aisle marking", Vector3(.09,.006,22), Vector3(x,-.005,3.2), Color("#f4c763"))
	var west_pad_center := west_pad.get_center()
	_floor("Side display pad west", Vector3(west_pad.size.x,.14,west_pad.size.y), Vector3(west_pad_center.x,-.083,west_pad_center.y), concrete)
	_floor("Side display pad east", Vector3(14.0,.14,27.2), Vector3(28,-.083,4.9), concrete)

	_display("Douglas DC-3", Vector3(-32.4,0,3.4), PI*.5, Aircraft.DC3, Color("#c3c6c2"), Color("#284e73"))
	_display("Viggen", Vector3(27.5,0,-2.15), -.09, Aircraft.VIGGEN, Color("#617055"), Color("#d6b952"))
	_display("Draken", Vector3(27.5,0,11.0), .09, Aircraft.DRAKEN, Color("#285990"), Color("#f2cc5c"))
	_display("P-51 Mustang", Vector3(-11.4,0,-2.1), -.15, Aircraft.MUSTANG, Color("#c3c9c9"), Color("#3879b3"))
	_display("Mosquito", Vector3(11.1,0,-1.8), .83, Aircraft.MOSQUITO, Color("#6f8d9d"), Color("#b94131"))
	_display("P-47 Thunderbolt", Vector3(-11.2,0,10.1), -.06, Aircraft.THUNDERBOLT, Color("#9da7a7"), Color("#d7503b"))
	_display("Hawker Hurricane", Vector3(11.2,0,10.1), .13, Aircraft.HURRICANE, Color("#645e40"), Color("#c4a867"))
	_display("Spitfire", Vector3(-7.0,5.7,1.4), -.74, Aircraft.SPITFIRE, Color("#607657"), Color("#d6bd68"))
	_display("Hawker Tempest", Vector3(0,5.75,10.6), 1.22, Aircraft.TEMPEST, Color("#54645a"), Color("#d8cda9"))
	_display("SK 60", Vector3(8.8,5.6,3.1), .84, Aircraft.SK60, Color("#dcddd2"), Color("#b34438"))
	_display_triplane()
	for entry in SCALE_GALLERY:
		_display_scale_model(entry[0], entry[1], entry[2], entry[3])
	for entry in SERVICE_GALLERY:
		_display_service_model(entry[0], entry[1], entry[2], entry[3], entry[4], entry[5])
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		for exhibit in get_children():
			if not exhibit.has_meta(&"service_model") and exhibit.get_meta(&"aircraft_kind", -1) in [
					-1, Aircraft.DC3, Aircraft.VIGGEN, Aircraft.DRAKEN]:
				continue
			var group: Array[MeshInstance3D] = []
			for mesh: MeshInstance3D in exhibit.find_children("*", "MeshInstance3D", true, false):
				if mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
					sheltered_casters.append(mesh)
					if mesh.layers == 1:
						group.append(mesh)
			if not group.is_empty():
				indoor_groups[exhibit as Node3D] = group
		if city.city_sun:
			city.city_sun.light_cull_mask &= ~SHELTER_MASK


func update_sun(toward_sun: Vector3) -> void:
	# The high rear sun is blocked by the solid roof and walls. At grazing
	# angles shadow coverage can change inside the hall, especially at the door.
	var covered := toward_sun.y >= sin(deg_to_rad(35.0)) and toward_sun.z > 0.0
	if covered == shaded_by_hangar:
		return
	shaded_by_hangar = covered
	set_process(covered and not indoor_groups.is_empty())
	if not covered and sheltered_nearby:
		_update_receivers(null, null)
	for mesh in sheltered_casters:
		mesh.cast_shadow = (GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if covered
				else GeometryInstance3D.SHADOW_CASTING_SETTING_ON)


func _process(_delta: float) -> void:
	_update_receivers(get_viewport().get_camera_3d(), city.city_sun)


func _update_receivers(view: Camera3D, sun: DirectionalLight3D) -> void:
	# Leave room for the whole airframe before shadows start fading at 36 m.
	# Short ranges and translucent shadows still need direct sunlight.
	var nearby := shaded_by_hangar and view != null and sun != null and (
			view.global_position.distance_squared_to(global_position) < 40.0 * 40.0
			and view.get_cull_mask_value(1) and view.get_cull_mask_value(SHELTER_LAYER)
			and sun.shadow_enabled and sun.shadow_opacity == 1.0
			and sun.directional_shadow_max_distance >= 45.0 and sun.directional_shadow_fade_start >= .8)
	if not nearby and not sheltered_nearby:
		return
	sheltered_nearby = nearby
	for exhibit in indoor_groups:
		var close := nearby and view.global_position.distance_squared_to(exhibit.global_position) < 21.0 * 21.0
		var mask := SHELTER_MASK if close else 1
		var group := indoor_groups[exhibit]
		if group[0].layers != mask:
			for mesh in group:
				mesh.layers = mask


func _display(title: String, at: Vector3, yaw: float, kind: Aircraft, paint: Color, accent: Color) -> void:
	var plane := Node3D.new()
	plane.name = title
	plane.set_meta("aircraft_kind", kind)
	plane.position = at
	plane.rotation.y = yaw
	add_child(plane)
	if kind in [Aircraft.MUSTANG, Aircraft.SPITFIRE, Aircraft.DC3] and _fit_aircraft(plane, kind):
		return
	if kind == Aircraft.MOSQUITO and _fit_twin_exhibit(plane):
		_ground_plaque(title, plane.position + Vector3(-.55, .78, -6.46), deg_to_rad(43.0))
		return
	var elevated := at.y > 1
	var delta_jet := kind in [Aircraft.VIGGEN, Aircraft.DRAKEN]
	var hurricane := kind == Aircraft.HURRICANE
	var merlin := kind in [Aircraft.MUSTANG, Aircraft.SPITFIRE]
	var tempest := kind == Aircraft.TEMPEST
	var radial_engine := kind == Aircraft.THUNDERBOLT
	var transport := kind == Aircraft.DC3
	var twin_prop := transport or kind == Aircraft.MOSQUITO
	var body_y := 1.88 if twin_prop else 1.59 if radial_engine else 1.54
	if delta_jet:
		body_y = 1.49 if kind == Aircraft.VIGGEN else 1.25
	if transport:
		plane.scale = Vector3(2.22, 1.65, 2.1)
	var body: StandardMaterial3D = city._material(paint, .54 if delta_jet or tempest else .37)
	body.metallic = .08 if tempest else .23
	if hurricane:
		body.albedo_color = Color.WHITE
		body.albedo_texture = preload("res://environment/hurricane_paint.svg")
		body.roughness = .68
		body.metallic = 0.0
	if kind == Aircraft.MUSTANG or transport:
		body.metallic = .57
		body.roughness = .42
	elif kind in [Aircraft.SPITFIRE, Aircraft.MOSQUITO]:
		body.metallic = .07
		body.roughness = .55
	var bright: StandardMaterial3D = city._material(accent, .36)
	var dark: StandardMaterial3D = city._material(Color("#222c32"), .52)
	var glass: StandardMaterial3D = city._material(Color("#314955") if hurricane else Color("#496b7b"), .18)
	var steel := Color("#839198")
	var stations := [
		Vector3(-4.45,.16,.17), Vector3(-4.12,.54,.48), Vector3(-3.48,.80,.60),
		Vector3(-2.0,.85,.73), Vector3(-.42,.78,.74), Vector3(1.55,.65,.60),
		Vector3(3.22,.32,.35), Vector3(4.25,.16,.19), Vector3(4.45,.075,.09)
	]
	# Both jets share a 72 percent museum scale. Keep the rear barrel
	# wide enough for a single exhaust instead of tapering to a prop tail.
	if kind == Aircraft.VIGGEN:
		stations = [
			Vector3(-5.904,.018,.018), Vector3(-5.22,.22,.21), Vector3(-4.42,.39,.39),
			Vector3(-3.29,.49,.51), Vector3(-2.11,.61,.65), Vector3(-1,.73,.77),
			Vector3(.88,.77,.78), Vector3(3.54,.67,.68), Vector3(5.15,.59,.56),
			Vector3(5.79,.52,.52)]
	elif kind == Aircraft.DRAKEN:
		stations = [
			Vector3(-5.5224,.014,.014), Vector3(-4.97,.14,.15), Vector3(-4.02,.34,.33),
			Vector3(-3.13,.42,.43), Vector3(-1.83,.56,.58), Vector3(.35,.68,.62),
			Vector3(2.45,.62,.56), Vector3(4.22,.47,.46), Vector3(5.41,.4,.4)]
	elif kind == Aircraft.SK60:
		# Short rounded trainer nose and a broad shoulder for side-by-side seating.
		stations = [Vector3(-4.65,.069,.073), Vector3(-4.61,.156,.159),
				Vector3(-4.51,.236,.234), Vector3(-4.31,.304,.286),
				Vector3(-3.81,.438,.392), Vector3(-3.18,.595,.524),
				Vector3(-2.51,.697,.616), Vector3(-1.56,.731,.679),
				Vector3(-.25,.693,.68), Vector3(1.48,.516,.52),
				Vector3(3.21,.272,.31), Vector3(4.26,.136,.164), Vector3(4.45,.063,.078)]
	if merlin or hurricane:
		stations[0] = Vector3(-4.33,.327,.326)
		stations[1] = Vector3(-4.07,.445,.437)
		stations[2] = Vector3(-3.48,.526,.523)
		stations[3] = Vector3(-2.0,.633,.642)
		stations[4] = Vector3(-.42,.695,.697)
	if tempest:
		stations[0] = Vector3(-4.33,.344,.345)
		stations[1] = Vector3(-4.01,.50,.475)
		stations[2] = Vector3(-3.48,.61,.596)
		stations[3] = Vector3(-2.0,.69,.70)
		stations[4] = Vector3(-.42,.68,.71)
	if radial_engine:
		# The front cap sits inside the cowling, behind the radial cylinders.
		stations[0] = Vector3(-3.78,.846,.846)
		stations[1] = Vector3(-3.35,.90,.93)
		stations[2] = Vector3(-2.70,.92,.94)
		stations[3] = Vector3(-1.95,.92,.91)
	elif transport:
		stations[0] = Vector3(-4.38,.43,.47)
		stations[1] = Vector3(-4.09,.75,.76)
		stations[2] = Vector3(-3.35,.91,.94)
		stations[3] = Vector3(-1.95,.92,.91)
	if transport:
		stations[4] = Vector3(-.42,.91,.90)
		stations[5] = Vector3(1.78,.89,.86)
		stations[6] = Vector3(3.36,.58,.53)
	var shell := SurfaceTool.new() if not transport else null
	if shell:
		shell.begin(Mesh.PRIMITIVE_TRIANGLES)
		shell.set_material(body)
	if delta_jet:
		_loft("Radome", plane, Vector3.UP * body_y, stations.slice(0,3), dark)
		_loft("Fuselage", plane, Vector3.UP * body_y, stations.slice(2), body, shell, true)
	else:
		_loft("Fuselage", plane, Vector3.UP * body_y, stations, body, shell)
	if not elevated:
		for index in range(stations.size() - 1):
			var front: Vector3 = stations[index]
			var rear: Vector3 = stations[index + 1]
			var half_width := maxf(front.y, rear.y)
			var height := body_y + maxf(front.z, rear.z)
			var section := AABB(Vector3(-half_width, -.15, front.x),
				Vector3(half_width * 2, height + .15, rear.x - front.x))
			_add_exhibit_bounds(plane, plane.global_transform * section)

	var canopy := Vector3(0, body_y+.55, -.99)
	if transport:
		canopy = Vector3(0,body_y+.60,-3.3)
	elif hurricane:
		canopy.z += .70
	var canopy_profile := [
		Vector3(-1.55,.09,.04), Vector3(-1.07,.43,.32), Vector3(-.48,.54,.53),
		Vector3(.20,.52,.48), Vector3(.82,.37,.23), Vector3(1.17,.10,.055)
	]
	if transport:
		canopy_profile = [Vector3(-.66,.12,.04),Vector3(-.39,.53,.20),Vector3(.13,.62,.24),Vector3(.65,.20,.06)]
	elif kind == Aircraft.SK60:
		canopy = Vector3(0,body_y+.305,-2.36)
		canopy_profile = [Vector3(-1.02,.29,.185),Vector3(-.83,.513,.342),
				Vector3(-.51,.638,.563),Vector3(-.33,.68,.622),
				Vector3(.04,.721,.669),Vector3(.34,.73,.664),
				Vector3(.63,.703,.604),Vector3(.84,.631,.48),Vector3(1.04,.47,.338)]
		_loft("Trainer windshield frame", plane, canopy,
				[Vector3(-.534,.65,.572),Vector3(-.475,.667,.598)],body,shell)
		_loft("Trainer rear arch", plane, canopy,
				[Vector3(.588,.726,.635),Vector3(.668,.713,.611)],body,shell)
		_loft("Trainer dorsal fairing", plane, Vector3(0,body_y+.368,0),
				[Vector3(-1.71,.567,.443),Vector3(-1.49,.613,.482),
				Vector3(-.72,.561,.374),Vector3(.45,.395,.224),Vector3(1.41,.14,.12)],body,shell)
	elif radial_engine:
		canopy = Vector3(0,body_y+.78,-.52)
		canopy_profile = [Vector3(-1.06,.16,.085), Vector3(-.69,.39,.45),
				Vector3(-.34,.42,.49), Vector3(.39,.41,.47), Vector3(.79,.34,.34)]
		_loft("Razorback", plane, Vector3(0,body_y+.43,0),
				[Vector3(-.16,.41,.82),Vector3(.32,.44,.74),Vector3(1.46,.36,.53),
				Vector3(2.41,.24,.31),Vector3(3.21,.13,.19)], body, shell)
		_loft("Windshield hoop", plane, canopy,
				[Vector3(-.70,.397,.457),Vector3(-.65,.403,.466)], body, shell)
		_loft("Sliding hood frame", plane, canopy,
				[Vector3(.33,.42,.482),Vector3(.39,.42,.48)], body, shell)
	elif kind == Aircraft.MOSQUITO:
		canopy = Vector3(0,body_y+.54,-1.87)
		canopy_profile = [Vector3(-1.06,.231,.14),Vector3(-.69,.548,.49),
				Vector3(-.55,.567,.54),Vector3(.32,.566,.524),
				Vector3(.63,.517,.416),Vector3(.97,.264,.173)]
		for z: float in [-.56,-.11,.29]:
			var height := .557 - (z+.56)*.019
			_loft("Cabin frame",plane,canopy,[Vector3(z,.582,height),
					Vector3(z+.052,.582,height)],body,shell)
	elif kind == Aircraft.SPITFIRE:
		canopy.z = -.26
		canopy_profile = [Vector3(-1.04,.16,.06),Vector3(-.73,.362,.377),
				Vector3(-.52,.411,.50),Vector3(-.06,.429,.552),Vector3(.34,.405,.498),
				Vector3(.63,.351,.378),Vector3(.96,.27,.25)]
		_loft("Rear spine",plane,Vector3(0,body_y+.44,0),
				[Vector3(.23,.377,.516),Vector3(.76,.352,.387),Vector3(2.18,.215,.171)],body,shell)
		_loft("Windshield hoop",plane,canopy,
				[Vector3(-.544,.423,.513),Vector3(-.496,.431,.524)],body,shell)
	elif tempest:
		canopy = Vector3(0,body_y+.64,-.20)
		canopy_profile = [Vector3(-1.01,.19,.09),Vector3(-.62,.39,.45),
				Vector3(-.31,.43,.53),Vector3(.06,.434,.54),Vector3(.49,.39,.46),
				Vector3(.84,.28,.29),Vector3(1.16,.06,.045)]
		_loft("Windshield hoop", plane, canopy,
				[Vector3(-.63,.40,.46),Vector3(-.575,.41,.475)], body, shell)
	if delta_jet:
		canopy = Vector3(0, body_y + .42, -3.08 if kind == Aircraft.VIGGEN else -2.63)
		canopy_profile = [Vector3(-1.06,.08,.04), Vector3(-.65,.32,.27),
			Vector3(-.31,.38,.45), Vector3(.26,.39,.47), Vector3(.79,.34,.34), Vector3(1.25,.25,.16)]
		_loft("Dorsal spine", plane, canopy + Vector3.UP * .09,
			[Vector3(.45,.32,.24), Vector3(1.2,.30,.32), Vector3(3.18,.23,.29), Vector3(6.5,.12,.12)], body, shell)
		_loft("Windshield hoop", plane, canopy,
			[Vector3(-.34,.392,.46),Vector3(-.29,.395,.47)], body, shell)
	if kind == Aircraft.MUSTANG:
		_mustang_canopy(plane, Vector3(0,body_y+.48,-.48), glass, shell)
	elif hurricane:
		_hurricane_canopy(plane, canopy, glass, shell)
	else:
		_loft("Canopy", plane, canopy, canopy_profile, glass)
	var wing := _wing_profile(kind)
	var wing_height := body_y - (.58 if transport else .22)
	if kind == Aircraft.DRAKEN:
		wing_height = body_y - .04
	if kind == Aircraft.SK60:
		wing_height = body_y + .40
	for side in [-1,1]:
		var wing_outline := PackedVector2Array()
		for point: Vector2 in wing:
			wing_outline.append(Vector2(side*point.x, point.y))
		var wing_panel := _plate("Tapered wing", wing_outline, .22, Vector3(0,wing_height,0), body, plane)
		if not elevated:
			var bounds := wing_panel.global_transform * wing_panel.get_aabb()
			bounds = bounds.expand(Vector3(bounds.position.x, global_position.y-.15, bounds.position.z))
			_add_exhibit_bounds(plane, bounds)
			var walking_outline := PackedVector2Array()
			for vertex in wing_outline:
				var point := wing_panel.to_global(Vector3(vertex.x, 0, vertex.y))
				walking_outline.append(Vector2(point.x, point.z))
			city.walking_obstacle_outlines[bounds] = walking_outline
		if kind == Aircraft.VIGGEN:
			var foreplane := PackedVector2Array([Vector2(side*.49,-2.56),Vector2(side*1.98,-1.39),Vector2(side*1.87,-.91),Vector2(side*.46,-1.05)])
			_plate("Canard foreplane", foreplane, .10, Vector3(0,body_y+.28,0), body, plane)
			_add_exhibit_bounds(plane, plane.global_transform * AABB(Vector3(minf(0,side*1.98),-.15,-2.56), Vector3(1.98,2.1,1.65)))
	if not delta_jet and kind != Aircraft.SK60:
		var stab := PackedVector2Array([Vector2(0,-.56),Vector2(1.92,.18),Vector2(2.11,.54),Vector2(0,.76)])
		_plate("Tailplane", stab, .14, Vector3(0,body_y+.06,3.28), body, plane, true)
	var mark_z := 2.26 if kind == Aircraft.DRAKEN else .14
	if kind == Aircraft.VIGGEN:
		mark_z = 2.96
	if not hurricane:
		_wing_markings(plane, wing_height + .114, mark_z, accent, dark.albedo_color, 2.36 if delta_jet else 3.56)
	if transport:
		_passenger_windows(plane, body_y, stations, city._material(steel, .36), glass)
	var fin_mount := Node3D.new()
	fin_mount.position = Vector3(0,body_y+.13,2.56)
	fin_mount.rotation.z = PI*.5
	plane.add_child(fin_mount)
	if delta_jet:
		var tip := 2.56 if kind == Aircraft.VIGGEN else 1.43
		var fin := PackedVector2Array([Vector2(.16,-1.28), Vector2(.64,-.40),
			Vector2(tip,1.12), Vector2(tip,1.81), Vector2(.38,2.38), Vector2(.12,2.25)])
		_plate("Swept fin", fin, .105, Vector3.ZERO, body, fin_mount)
		_plate("Fin cap", PackedVector2Array([Vector2(tip-.17,.986),Vector2(tip,1.12),
			Vector2(tip,1.81),Vector2(tip-.17,1.85)]), .111, Vector3.ZERO, bright, fin_mount)
	elif radial_engine:
		_plate("Vertical tail", PackedVector2Array([Vector2(-.14,-.60),Vector2(.44,-.42),
				Vector2(1.46,.62),Vector2(1.59,.88),Vector2(1.60,1.31),
				Vector2(1.49,1.57),Vector2(1.25,1.68),Vector2(-.18,1.74)]),
				.14, Vector3.ZERO, bright, fin_mount)
	elif tempest:
		_plate("Vertical tail", PackedVector2Array([Vector2(-.17,-1.30),Vector2(.23,-.88),
				Vector2(.39,-.23),Vector2(.62,.21),Vector2(1.35,.86),Vector2(1.51,1.14),
				Vector2(1.54,1.38),Vector2(1.43,1.57),Vector2(1.13,1.70),
				Vector2(.35,1.83),Vector2(-.17,1.81)]), .14, Vector3.ZERO, body, fin_mount)
	elif merlin or twin_prop:
		_plate("Vertical tail", PackedVector2Array([Vector2(-.18,-.54),Vector2(.32,-.17),
				Vector2(1.32,.68),Vector2(1.53,.97),Vector2(1.59,1.25),Vector2(1.52,1.48),
				Vector2(1.31,1.65),Vector2(.50,1.78),Vector2(-.20,1.77)]),
				.14, Vector3.ZERO, body if kind == Aircraft.SPITFIRE else bright, fin_mount)
	elif hurricane:
		_plate("Vertical tail", PackedVector2Array([Vector2(-.18,-.42),Vector2(.44,-.15),
				Vector2(1.31,.88),Vector2(1.44,1.10),Vector2(1.46,1.36),Vector2(1.36,1.56),
				Vector2(1.17,1.68),Vector2(.73,1.76),Vector2(-.13,1.75),Vector2(-.30,1.59)]),
				.14, Vector3.ZERO, body, fin_mount)
	else:
		_plate("Vertical tail", PackedVector2Array([Vector2(0,-.43),Vector2(1.58,.82),Vector2(1.62,1.55),Vector2(.12,1.60)]),
			.14, Vector3.ZERO, bright, fin_mount)
	if kind == Aircraft.SK60:
		_plate("T-tail stabilizer", PackedVector2Array([Vector2(-2.0,3.62),Vector2(-1.73,4.13),Vector2(1.73,4.13),Vector2(2.0,3.62)]), .11, Vector3(0,body_y+1.67,0), body, plane)
	if delta_jet:
		_delta_engine(plane, kind, body_y, body, dark, shell)
	elif radial_engine:
		_radial_nose(plane, body_y, accent)
	elif kind == Aircraft.SK60:
		_trainer_engines(plane, body_y, paint)
	elif tempest:
		_tempest_nose(plane, body_y, paint)
	else:
		if kind == Aircraft.MUSTANG:
			var scoop := Vector3(0, body_y - .68, 1.15)
			_loft("Mustang belly scoop", plane, scoop,
				[Vector3(-1.04,.24,.18),Vector3(-.83,.48,.34),Vector3(.12,.47,.34),Vector3(1.29,.13,.11)], body, shell)
			var mouth := _disc("Belly scoop intake", scoop + Vector3.FORWARD * 1.05, .25, .055, dark, plane)
			mouth.rotation.x = PI * .5
			mouth.scale.z = .7
		elif hurricane:
			var scoop := Vector3(0, body_y - .81, .50)
			_loft("Belly radiator fairing", plane, scoop,
				[Vector3(-.68,.20,.14),Vector3(-.47,.40,.26),Vector3(.16,.39,.25),Vector3(.63,.17,.10)], body, shell)
			var mouth := _disc("Belly radiator grille", scoop + Vector3(0,-.02,-.70), .18, .06, dark, plane)
			mouth.rotation.x = PI * .5
		var engine_x := [-2.22,2.22] if twin_prop else [0.0]
		var blade_count := 4 if kind == Aircraft.MUSTANG else 3
		var tint := Color("#c1c6c5") if twin_prop else Color("#232b34") if hurricane else accent
		var blades := _display_propeller(blade_count, tint, 1.0, 12 if hurricane else 8)
		if merlin:
			_inline_exhausts(plane,body_y)
		for x: float in engine_x:
			if transport:
				var nacelle := Vector3(x, wing_height + .18, -.65)
				_loft("Radial engine cowling", plane, nacelle,
					[Vector3(-1.87,.62,.60),Vector3(-1.65,.71,.68),Vector3(-.56,.70,.65),Vector3(.73,.39,.29),Vector3(1.40,.12,.14)], body)
				var engine_face := _disc("Radial engine face", nacelle + Vector3.FORWARD * 1.88, .52, .07, dark, plane)
				engine_face.rotation.x = PI * .5
			elif twin_prop:
				_loft("Inline engine nacelle", plane, Vector3(x,body_y-.13,-.65),
					[Vector3(-2.0,.29,.31),Vector3(-1.66,.43,.56),Vector3(-.54,.49,.57),Vector3(.72,.35,.32),Vector3(1.40,.12,.14)], body, shell)
			var prop := MeshInstance3D.new()
			if twin_prop:
				prop.name = "Port propeller" if x < 0 else "Starboard propeller"
			else:
				prop.name = "Four-blade propeller" if blade_count == 4 else "Three-blade propeller"
			prop.mesh = blades
			prop.position = Vector3(x,body_y,-4.47 if merlin or hurricane else -4.45)
			var clocking := .34 if x <= 0 else .83
			prop.rotation.z = clocking
			if transport:
				prop.position = Vector3(x,wing_height+.18,-2.71)
				# Cancel the exhibit's unequal width and height scales before rotation.
				prop.basis = Basis(Vector3.BACK,clocking).scaled(Vector3(.69,.69*plane.scale.x/plane.scale.y,1))
			elif twin_prop:
				prop.position = Vector3(x,body_y-.13,-2.80)
			elif merlin:
				prop.scale = Vector3(1.15,1.15,1)
			plane.add_child(prop)
	if shell:
		var hull := MeshInstance3D.new()
		hull.name = "Fuselage"
		hull.mesh = _hurricane_paint(shell, body, "Fuselage") if hurricane else shell.commit()
		plane.add_child(hull)
	if elevated:
		plane.rotation.z = .10 if yaw > 0 else -.13
		var wing_top := wing_height + .11
		var anchors := [Vector3(-2,wing_top,-.30), Vector3(2,wing_top,-.30), Vector3(0,body_y+.24,2.3)]
		_suspend(plane, anchors, steel)
	else:
		var track := 2.22 if twin_prop else 1.53
		var main_z := 1.42 if kind == Aircraft.VIGGEN else .92 if delta_jet else -.95
		var third_z := -3.56 if delta_jet else 3.70
		var gear := _alloy_tool()
		if hurricane:
			# Three paired exhaust outlets on each side of the Merlin cowling.
			for side in [-1, 1]:
				for i in 3:
					var root := Vector3(side * (.455 + .018*i), body_y + .105, -3.47 + .245*i)
					var stub := Transform3D(Basis(Vector3.UP, side*.83), root)
					_band(gear, stub, Vector2(.088,0), Vector2(.069,.27), Color("#844937"), 6)
					_band(gear, stub, Vector2(.069,.27), Vector2(0,.27), Color("#211b1a"), 6)
		var rim_segments := 16 if twin_prop or merlin or hurricane else LOFT_SIDES
		for wheel in [Vector3(-track,.36,main_z),Vector3(track,.36,main_z),Vector3(0,.29,third_z)]:
			var mount := Vector3(wheel.x*.77,body_y,wheel.z+.25)
			if not delta_jet and wheel.x != 0:
				mount.y = wing_height
				if twin_prop:
					mount.x = wheel.x
					mount.y = wing_height+.18 if transport else body_y-.13
			var tire := _disc("Landing tire", wheel, wheel.y,.23,dark,plane)
			tire.rotation.z = PI*.5
			if transport:
				tire.scale.z = plane.scale.y / plane.scale.z
			var axis := mount - Vector3(wheel)
			var leg := Transform3D(Basis.looking_at(-axis, Vector3.FORWARD), wheel)
			var enamel := Color("#457569") if kind == Aircraft.DRAKEN else Color("#81888a")
			_band(gear, leg, Vector2(.046,0), Vector2(.046,.45), Color("#bfc8ca"), 10)
			_band(gear, leg, Vector2(.046,.45), Vector2(.084,.45), Color("#454d50"), 10)
			_band(gear, leg, Vector2(.084,.45), Vector2(.084,.51), Color("#9ea4a0"), 10)
			_band(gear, leg, Vector2(.084,.51), Vector2(.069,.53), Color("#8b9490"), 10)
			_band(gear, leg, Vector2(.069,.53), Vector2(.069,axis.length()), enamel, 10)
			for side in [-1,1]:
				var frame := Transform3D(Basis(Vector3.UP, side*PI*.5), wheel)
				if transport:
					frame.basis = frame.basis.scaled(Vector3(1,1,tire.scale.z))
				var r: float = wheel.y * .60
				_band(gear, frame, Vector2(r,.114), Vector2(r*.90,.136), Color("#b6b9b6"), rim_segments)
				_band(gear, frame, Vector2(r*.90,.136), Vector2(r*.50,.121), Color("#586268"), rim_segments)
				_band(gear, frame, Vector2(r*.50,.121), Vector2(r*.37,.148), Color("#afb6b4"), rim_segments)
				_band(gear, frame, Vector2(r*.37,.148), Vector2(0,.148), Color("#626966"), rim_segments)
		_add_metalwork(plane, gear, "Landing gear metalwork")
		_add_exhibit_bounds(plane, plane.global_transform * AABB(Vector3(-.85,0,-4.5),Vector3(1.7,3.45,9.0)))
		var plaque := at + Vector3(0,.78,-12.0 if transport else -5.56)
		var plaque_yaw := 0.0
		if delta_jet:
			plaque = at + Vector3(.54,.78,-6.29 if kind == Aircraft.VIGGEN else -6.14)
			plaque_yaw = -.38 if kind == Aircraft.VIGGEN else -.80
		elif kind in [Aircraft.MUSTANG, Aircraft.MOSQUITO]:
			plaque.z += .55
			plaque.x -= signf(at.x) * .55
			plaque_yaw = signf(at.x) * deg_to_rad(60.0)
		_ground_plaque(title, plaque, plaque_yaw)


func _inline_exhausts(plane: Node3D, height: float) -> void:
	var tool := _alloy_tool()
	for side in [-1,1]:
		for i in 6:
			var pipe := Transform3D(Basis(Vector3.UP,side*.92),
					Vector3(side*(.425+i*.017),height+.072,-3.69+i*.178))
			_band(tool,pipe,Vector2(.073,0),Vector2(.069,.215),Color("#614c41"),8)
			_band(tool,pipe,Vector2(.069,.215),Vector2(0,.215),Color("#191c20"),8)
	_add_metalwork(plane,tool,"Inline exhaust stacks")


func _trainer_engines(plane: Node3D, height: float, paint: Color) -> void:
	# Follow the inside of the intake forward, then the housing aft and
	# back into the nozzle. Shared ring edges keep the ducts watertight.
	var profile := [Vector2(0,-1.23),Vector2(.259,-1.23),Vector2(.269,-1.56),
			Vector2(.29,-1.614),Vector2(.322,-1.606),Vector2(.347,-1.55),
			Vector2(.384,-1.22),Vector2(.397,-.62),Vector2(.38,.71),
			Vector2(.31,1.54),Vector2(.29,1.71),Vector2(.269,1.724),
			Vector2(.255,1.89),Vector2(.225,1.89),Vector2(.217,1.58),Vector2(0,1.58)]
	var shades := [Color("#111b22"),Color("#374853"),Color("#89959b"),
			Color("#c2cacc"),paint,paint,paint,paint,paint,paint,
			Color("#727d83"),Color("#48525a"),Color("#aeb6ba"),Color("#2b3439"),Color("#11181e")]
	var tool := _alloy_tool()
	for x: float in [-1.04,1.04]:
		var frame := Transform3D(Basis.IDENTITY, Vector3(x,height,0))
		for i in shades.size():
			_band(tool,frame,profile[i],profile[i+1],shades[i])
	_add_metalwork(plane,tool,"Trainer engine pods")


func _tempest_nose(plane: Node3D, height: float, paint: Color) -> void:
	var tool := _alloy_tool()
	var forward := Basis(Vector3.UP, PI)
	var chin := Transform3D(forward, Vector3(0,height-.675,0))
	# Curve the lip into the duct and recess the circular cooler behind it.
	var profile := [Vector2(0,2.38), Vector2(.27,2.80), Vector2(.44,3.54),
			Vector2(.45,4.14), Vector2(.426,4.23), Vector2(.382,4.26),
			Vector2(.351,4.22), Vector2(.332,4.07), Vector2(0,4.07)]
	var colors := [paint, paint, paint, paint, paint, paint.darkened(.24),
			Color("#323c3e"), Color("#141c20")]
	for i in colors.size():
		_band(tool, chin, profile[i], profile[i+1], colors[i])
	_band(tool, chin, Vector2(.16,4.07), Vector2(.155,4.17), Color("#697376"))
	_band(tool, chin, Vector2(.155,4.17), Vector2(.125,4.17), Color("#9caaa8"))
	_band(tool, chin, Vector2(.125,4.17), Vector2(.12,4.07), Color("#373d42"))
	for side in [-1,1]:
		for i in 6:
			var pipe := Transform3D(Basis(Vector3.UP,side*1.1),
					Vector3(side*(.524+i*.014),height+.05,-3.62+i*.163))
			_band(tool, pipe, Vector2(.068,0), Vector2(.062,.178), Color("#58443b"), 8)
			_band(tool, pipe, Vector2(.062,.178), Vector2(0,.178), Color("#191b1d"), 8)
	_add_metalwork(plane, tool, "Chin radiator and exhaust stacks")

	var prop := MeshInstance3D.new()
	prop.name = "Four-blade propeller"
	prop.mesh = _display_propeller(4, Color("#646967"), .70)
	prop.position = Vector3(0,height,-4.47)
	prop.rotation.z = PI * .25
	prop.scale = Vector3(1.64,1.64,1)
	plane.add_child(prop)


func _radial_nose(plane: Node3D, height: float, accent: Color) -> void:
	var tool := _alloy_tool()
	var center := Vector3.UP * height
	var frame := Transform3D(Basis(Vector3.UP, PI), center)
	# Roll the painted lip back into a dark liner, leaving the engine visible.
	var profile := [Vector2(.848,3.77), Vector2(.852,3.89), Vector2(.846,4.04),
			Vector2(.816,4.15), Vector2(.76,4.20), Vector2(.709,4.19),
			Vector2(.68,4.14), Vector2(.676,3.80), Vector2(0,3.80)]
	var tints := [Color("#899595"), Color("#bcc2be"), accent, accent, accent,
			Color("#ad4134"), Color("#42484a"), Color("#12191d")]
	for i in tints.size():
		_band(tool, frame, profile[i], profile[i+1], tints[i])

	# Nine cylinder heads in the front row, with aluminium cooling fins.
	for i in 9:
		var direction := Vector3.UP.rotated(Vector3.BACK, TAU * i / 9)
		var head := Transform3D(Basis.looking_at(-direction, Vector3.BACK), center + Vector3.FORWARD * 3.94)
		_band(tool, head, Vector2(.089,.21), Vector2(.109,.684), Color("#373d40"), 8)
		for distance in [.41,.48,.55,.62]:
			_band(tool, head, Vector2(.094,distance), Vector2(.121,distance+.012), Color("#899190"), 8)
			_band(tool, head, Vector2(.121,distance+.012), Vector2(.094,distance+.024), Color("#656f71"), 8)
	_band(tool, frame, Vector2(.30,3.80), Vector2(.30,3.99), Color("#484e51"))
	_band(tool, frame, Vector2(.30,3.99), Vector2(.22,4.09), Color("#929e9f"))
	_band(tool, frame, Vector2(.22,4.09), Vector2(.17,4.20), Color("#515d62"))
	_add_metalwork(plane, tool, "Radial engine")

	var prop := MeshInstance3D.new()
	prop.name = "Four-blade propeller"
	prop.mesh = _display_propeller(4, Color("#646967"), .70)
	prop.position = center + Vector3.FORWARD * 4.33
	prop.rotation.z = .34
	prop.scale = Vector3(1.20,1.20,1)
	plane.add_child(prop)


func _delta_engine(plane: Node3D, kind: Aircraft, height: float, body: Material, dark: Material, shell: SurfaceTool) -> void:
	var large := kind == Aircraft.VIGGEN
	var intake_z := -2.40 if large else -2.72
	var width := .36 if large else .30
	var profile := [Vector3(0,width,width), Vector3(.22,width+.04,width+.05),
		Vector3(1.57,width+.02,width+.03), Vector3(2.84,.26,.23), Vector3(4.32,.07,.07)]
	var ports := SurfaceTool.new()
	ports.begin(Mesh.PRIMITIVE_TRIANGLES)
	ports.set_material(dark)
	for side in [-1,1]:
		var intake := Vector3(side * (.73 if large else .65),height,intake_z)
		_loft("Side intake fairing", plane, intake, profile, body, shell)
		_append_port(ports, intake + Vector3.FORWARD*.012, width-.04)
	var end_z := 5.904 if large else 5.5224
	var radius := .52 if large else .40
	var nozzle := _alloy_tool()
	var origin := Vector3(0, height, end_z)
	var frame := Transform3D(Basis.IDENTITY, origin)
	# Roll the lip back into the duct. Each pair is radius and axial offset.
	var profile_rings := [Vector2(radius+.035,-.34), Vector2(radius+.011,-.085),
		Vector2(radius+.013,-.064), Vector2(radius,-.012), Vector2(radius-.012,0),
		Vector2(radius-.042,0), Vector2(radius-.05,-.05), Vector2(radius-.06,-.22),
		Vector2(radius-.09,-.235), Vector2(radius-.10,-.27), Vector2(radius-.12,-.70)]
	var shades := ["#727b80","#41464a","#868278","#afb0ab","#585650",
		"#343436","#47433e","#78716b","#383636","#201f20"]
	for i in shades.size():
		_band(nozzle, frame, profile_rings[i], profile_rings[i+1], Color(shades[i]))
	if large:
		# Upper thrust reverser bucket in the parked position.
		for i in 10:
			var a := PI * (.20 + i * .06)
			var b := PI * (.26 + i * .06)
			nozzle.set_color(Color("#988b78"))
			nozzle.set_normal(Vector3(0,-.38,.925).normalized())
			nozzle.add_vertex(origin + Vector3(0,.04,-.30))
			nozzle.add_vertex(origin + Vector3(cos(b)*.469,sin(b)*.469,-.14))
			nozzle.add_vertex(origin + Vector3(cos(a)*.469,sin(a)*.469,-.14))
	_add_metalwork(plane, nozzle, "Exhaust sleeve")
	_append_port(ports, origin + Vector3.FORWARD*.70, radius-.12, LOFT_SIDES)
	ports.index()
	var openings := MeshInstance3D.new()
	openings.name = "Intakes and exhaust"
	openings.mesh = ports.commit()
	plane.add_child(openings)


func _alloy_tool() -> SurfaceTool:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var alloy: StandardMaterial3D = city._material(Color.WHITE, .48)
	alloy.metallic = .64
	alloy.vertex_color_use_as_albedo = true
	tool.set_material(alloy)
	return tool


func _add_metalwork(plane: Node3D, tool: SurfaceTool, title: String) -> void:
	tool.index()
	var part := MeshInstance3D.new()
	part.name = title
	part.mesh = tool.commit()
	plane.add_child(part)


# Revolve a radius/axial-distance profile about local Z. Each band has its
# own normals so that changes in slope keep a hard edge at the joint.
func _band(tool: SurfaceTool, frame: Transform3D, start: Vector2, end: Vector2,
		tint: Color, segments := LOFT_SIDES) -> void:
	var slope := (end - start).normalized()
	var normal_basis := frame.basis.inverse().transposed()
	var corners := [0,1,2] if end.x == 0 else [0,1,2,2,1,3]
	if start.x == 0:
		corners = [2,1,3]
	tool.set_color(tint)
	for step in segments:
		var angle := TAU * step / segments
		var next := TAU * ((step + 1) % segments) / segments
		var radial := Vector3(cos(angle), sin(angle), 0)
		var adjacent := Vector3(cos(next), sin(next), 0)
		for corner in corners:
			var direction := radial if corner < 2 else adjacent
			var point := start if corner % 2 == 0 else end
			tool.set_normal((normal_basis * (direction * slope.y - Vector3.BACK * slope.x)).normalized())
			tool.add_vertex(frame * (direction * point.x + Vector3.BACK * point.y))


func _append_port(tool: SurfaceTool, origin: Vector3, radius: float, segments := 24) -> void:
	var facing := signf(origin.z)
	tool.set_normal(Vector3.BACK * facing)
	for step in segments:
		tool.add_vertex(origin)
		for index in [step, step + 1]:
			var angle: float = -facing * TAU * index / segments
			tool.add_vertex(origin + Vector3(cos(angle),sin(angle),0)*radius)


func _suspend(plane: Node3D, anchors: Array, steel: Color, beam_offsets := Vector3.ZERO) -> void:
	var title := String(plane.name)
	var at := plane.position
	var label_position := Vector3(at.x, 5.55, 16.91)
	_box("Suspended exhibit sign", Vector3(5.12,.75,.10), label_position, Color("#203a50"))
	_sign(title,label_position-Vector3(0,0,.065),.010,4.8)
	for index in anchors.size():
		var anchor := to_local(plane.to_global(anchors[index]))
		var beam_z: float = ROOF_BEAM_Z[0]
		for z: float in ROOF_BEAM_Z:
			if absf(z - anchor.z) < absf(beam_z - anchor.z):
				beam_z = z
		_rod("Suspension cable %s %d" % [title, index], anchor, Vector3(anchor.x + beam_offsets[index],ROOF_BEAM_HEIGHT - .17,beam_z), .035, steel, self)


func _display_scale_model(kind: Aircraft, title: String, key: String, aisle_z: float) -> void:
	var model: Node3D = city.local_bodies._load_shell(key)
	if not model:
		return
	var body := model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var size := body.get_aabb().size * .1
	var half := Vector2(size.x, size.z) * .5 + Vector2(.16, .15)
	var plane := Node3D.new()
	plane.name = title
	plane.set_meta("aircraft_kind", kind)
	plane.position = Vector3(-2.70 - half.y, .88, aisle_z)
	plane.rotation.y = -PI * .5
	add_child(plane)
	model.name = "Measured airframe"
	model.scale = Vector3.ONE * .1
	plane.add_child(model)
	if kind == Aircraft.TWIN_TAIL:
		# The main wheels are retracted. Two turned metal posts meet the belly.
		model.position.y = .08
		_mounts(plane, [model.transform * Vector3(.55280,.20267,-2.93045),
				model.transform * Vector3(.49333,.89240,2.03738)])
	_finish_scale_display(plane, half)


func _display_service_model(title: String, key: String, x: float, length: float, width: float, yaw: float) -> void:
	var model: Node3D = city.local_bodies._load_shell(key)
	if not model:
		return
	var part := model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var display := Node3D.new()
	display.name = title
	display.position = Vector3(x, .88, 16.05)
	display.set_meta("service_model", key)
	add_child(display)
	display.add_child(model)
	model.name = "Service model"
	# The downloads use different forward axes. Correct their aspect ratios
	# across the tracks while keeping the tyre profiles round in side view.
	var basis := Basis(Vector3.UP, yaw)
	var bounds := Transform3D(basis, Vector3.ZERO) * (part.transform * part.get_aabb())
	var factor := length / bounds.size.x
	var resize := Vector3(factor, factor, width / bounds.size.z)
	var centre := bounds.get_center()
	# Seat the tyres in a 2 mm rubber pad. The launch sits on two keel posts.
	var lift := .08 if key == "display_launch" else -.002
	model.transform = Transform3D(basis.scaled(resize), Vector3.UP*lift - resize*Vector3(centre.x, bounds.position.y, centre.z))
	if key == "display_launch":
		_mounts(display, [Vector3(-.273491,.083091,-.000231), Vector3(.233774,.081607,.000528)])
	elif key == "display_tracks":
		_olive_carrier(part)
	_finish_scale_display(display, Vector2(maxf(.63, length*.5 + .16), .40), true)


func _olive_carrier(part: MeshInstance3D) -> void:
	# Leave the running gear, lamps and bright glass in the fitted material.
	var original := part.get_active_material(0) as StandardMaterial3D
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm : filter_linear_mipmap_anisotropic;
varying float height;
void vertex() {
	height = VERTEX.y;
}
void fragment() {
	vec3 base = texture(paint, UV).rgb;
	vec3 surface = texture(orm, UV).rgb;
	float tone = dot(base, vec3(0.2126, 0.7152, 0.0722));
	float metalwork = smoothstep(0.12, 0.138, height) * smoothstep(0.018, 0.062, tone);
	float glass = smoothstep(0.215, 0.235, height) * (1.0 - smoothstep(0.305, 0.33, height))
			* smoothstep(0.28, 0.46, tone);
	float mask = metalwork * (1.0 - glass) * (1.0 - smoothstep(0.08, 0.2, base.r - base.g));
	ALBEDO = mix(base, vec3(0.115, 0.145, 0.057) * (0.78 + 0.55 * tone), mask);
	NORMAL_MAP = texture(normal_map, UV).rgb;
	ROUGHNESS = mix(surface.g, 0.76, mask);
	METALLIC = surface.b;
}
"""
	var olive := ShaderMaterial.new()
	olive.shader = shader
	olive.set_shader_parameter("paint", original.albedo_texture)
	olive.set_shader_parameter("normal_map", original.normal_texture)
	olive.set_shader_parameter("orm", original.roughness_texture)
	part.material_override = olive


func _mounts(plane: Node3D, tips: Array[Vector3]) -> void:
	var mounts := _alloy_tool()
	for tip in tips:
		var base := Transform3D(Basis(Vector3.RIGHT, -PI * .5), Vector3(tip.x, 0, tip.z))
		var profile := [Vector2(.065,0), Vector2(.065,.012), Vector2(.023,.026),
				Vector2(.023,tip.y-.018), Vector2(.036,tip.y), Vector2(0,tip.y)]
		for i in profile.size() - 1:
			_band(mounts, base, profile[i], profile[i+1], Color("#afbec4"), 12)
	_add_metalwork(plane, mounts, "Display mounts")


func _finish_scale_display(plane: Node3D, half: Vector2, service := false) -> void:
	_gallery_plinth(plane, half, service)
	var box := AABB(Vector3(-half.x,-.891,-half.y), Vector3(half.x*2, 1.72, half.y*2))
	_add_exhibit_bounds(plane, plane.global_transform * box)
	var face := plane.transform * Vector3(0, -.26, .030-half.y)
	var caption := _sign(String(plane.name), face, .0028, half.x*2 - .24)
	caption.rotation.y = PI + plane.rotation.y
	caption.visibility_range_end = 36.0
	var scale_mark: Label3D = city._road_sign_text(plane, "1:10",
			Vector3(0,-.43,.030-half.y), .0024, Color("#ffce78"))
	scale_mark.rotation.y = PI
	for item: GeometryInstance3D in plane.find_children("*", "GeometryInstance3D", true, false):
		item.visibility_range_end = 36.0


# One surface per plinth. The inset foot, blue cabinet and copper rim share a
# clipped-corner profile. Its upper face is the wheel contact plane.
func _gallery_plinth(plane: Node3D, half: Vector2, service: bool) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var enamel: StandardMaterial3D = city._material(Color.WHITE, .58)
	enamel.vertex_color_use_as_albedo = true
	tool.set_material(enamel)
	var rings: Array[PackedVector3Array] = []
	for level: Vector2 in [Vector2(.11,-.891), Vector2(.11,-.80), Vector2(.034,-.77),
			Vector2(.034,-.095), Vector2(0,-.075), Vector2(0,-.022), Vector2(.022,0)]:
		var x := half.x - level.x
		var z := half.y - level.x
		var y := level.y
		var c := .065
		rings.append(PackedVector3Array([Vector3(x,y,z-c), Vector3(x-c,y,z), Vector3(c-x,y,z),
				Vector3(-x,y,z-c), Vector3(-x,y,c-z), Vector3(c-x,y,-z), Vector3(x-c,y,-z), Vector3(x,y,c-z)]))
	var finishes := ["172630","111f29","203d55","a85a37","d2804c","dae0d7"]
	if service:
		finishes = ["1b211a","141b12","39432a","825e29","cfa953","d8ccb4"]
	for i in finishes.size():
		tool.set_color(Color(finishes[i]))
		for j in 8:
			var next := (j+1)%8
			var a := rings[i][j]
			var b := rings[i][next]
			var c := rings[i+1][j]
			var d := rings[i+1][next]
			tool.set_normal((c-a).cross(b-a).normalized())
			for vertex in [a,b,c,c,b,d]:
				tool.add_vertex(vertex)
	tool.set_normal(Vector3.UP)
	tool.set_color(Color("#b8ac92") if service else Color("#a5b1b8"))
	for j in 8:
		tool.add_vertex(Vector3.ZERO)
		tool.add_vertex(rings[-1][j])
		tool.add_vertex(rings[-1][(j+1)%8])
	_add_metalwork(plane, tool, "Gallery plinth")


# The triplane has no procedural counterpart in the stock comparison scene.
func _display_triplane() -> void:
	var airframe: Node3D = city.local_bodies._load_shell("museum_triplane")
	if not airframe:
		return
	var body := airframe.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	if body.get_aabb().size.distance_to(Vector3(7.190, 2.933, 5.717)) > .005:
		airframe.free()
		return
	var plane := Node3D.new()
	plane.name = "Triplane"
	plane.set_meta("aircraft_kind", Aircraft.TRIPLANE)
	plane.position = Vector3(-15.3, 5.55, 11.3)
	add_child(plane)
	airframe.name = "Measured airframe"
	plane.add_child(airframe)
	# Two points on the upper wing and one on the rear fuselage.
	# Route the right and rear cables around the strip lamp on the beam.
	_suspend(plane, [Vector3(-2.051730, 2.906812, -1.503103), Vector3(1.948588, 2.786255, -1.241405),
			Vector3(.033931, 1.080221, 1.406942)], Color("#839198"), Vector3(0, 2.05, -.4))


func _fit_aircraft(plane: Node3D, kind: Aircraft) -> bool:
	var suspended := kind == Aircraft.SPITFIRE
	var key := "museum_spitfire" if suspended else "museum_mustang"
	var expected := Vector3(11.23,3.02,9.12) if suspended else Vector3(11.28,4.08,9.83)
	if kind == Aircraft.DC3:
		key = "museum_transport"
		expected = Vector3(28.96,5.16,19.66)
	var airframe: Node3D = city.local_bodies._load_shell(key)
	if not airframe:
		return false
	var body := airframe.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	if body.get_aabb().size.distance_to(expected) > .005:
		airframe.free()
		return false
	airframe.name = "Measured airframe"
	plane.add_child(airframe)
	if suspended:
		plane.position = Vector3(-8.9,5.7,-1.7)
		plane.rotation.y = -.22
		plane.rotation.z = -.13
		# Attachment points sampled on the two upper wing skins and rear fuselage.
		_suspend(plane, [Vector3(-2.03662,1.14858,-1.74074), Vector3(2.00762,1.15448,-1.77437),
				Vector3(.00612,1.85818,1.47339)], Color("#839198"))
		return true

	plane.position.y = -.013
	if kind == Aircraft.DC3:
		plane.position.x = -32.7
		_add_exhibit_bounds(plane, plane.global_transform * AABB(Vector3(-1.27,-.15,-9.83),Vector3(2.54,5.32,19.66)))
		_add_exhibit_bounds(plane, plane.global_transform * AABB(Vector3(-3.95,-.15,6.7),Vector3(7.9,3.5,2.9)))
		for side in [-1,1]:
			_add_exhibit_bounds(plane, plane.global_transform * AABB(Vector3(side*3.3-1.78,-.15,-7.16),Vector3(3.56,4.85,5.4)))
		_register_fitted_wings(plane, [Vector2(0,-4.88),Vector2(6,-4.47),Vector2(13.9,-3.22),
				Vector2(14.48,-2.62),Vector2(14.48,-1.89),Vector2(4,-.54),Vector2(0,-.52)])
		_ground_plaque(String(plane.name), plane.position + Vector3(0,.793,-12), 0)
		return true
	_add_exhibit_bounds(plane, plane.global_transform * AABB(Vector3(-.69,-.15,-4.92),Vector3(1.38,4.24,9.84)))
	_add_exhibit_bounds(plane, plane.global_transform * AABB(Vector3(-1.75,-.15,-4.75),Vector3(3.50,4.24,.59)))
	_add_exhibit_bounds(plane, plane.global_transform * AABB(Vector3(-2.08,-.15,3.33),Vector3(4.16,2.4,1.14)))
	_register_fitted_wings(plane, [Vector2(0,-2.62), Vector2(1.96,-2.62), Vector2(2.38,-1.97),
			Vector2(5.62,-1.32), Vector2(5.64,.08), Vector2(0,.29)])
	_ground_plaque(String(plane.name), plane.position + Vector3(.55,.793,-5.7), deg_to_rad(-60))
	return true


func _register_fitted_wings(plane: Node3D, outline: Array[Vector2]) -> void:
	for side in [-1,1]:
		var points := PackedVector2Array()
		var bounds := AABB(plane.global_position, Vector3.UP*2.7)
		for point in outline:
			var world := plane.to_global(Vector3(side * point.x, -.15, point.y))
			points.append(Vector2(world.x,world.z))
			bounds = bounds.expand(world)
		_add_exhibit_bounds(plane, bounds)
		city.walking_obstacle_outlines[bounds] = points



func _ground_plaque(title: String, plaque: Vector3, plaque_yaw: float) -> void:
	var panel := _box("Exhibit plaque", Vector3(2.03,.59,.12), plaque, Color("#203a50"))
	panel.rotation.y = plaque_yaw
	_box("Plaque stand", Vector3(.10,.74,.10), plaque-Vector3(0,.39,0), Color("#687477"))
	var face := Vector3.FORWARD.rotated(Vector3.UP, plaque_yaw)
	_sign(title, plaque + face * .075, .007, 1.91).rotation.y += plaque_yaw


# Static indoor occlusion under the measured tyre patches, batched in one surface.
func _twin_tyre_shadows(plane: Node3D) -> void:
	var fade := GradientTexture2D.new()
	fade.width = 64
	fade.height = 64
	fade.fill = GradientTexture2D.FILL_RADIAL
	fade.fill_from = Vector2(.5, .5)
	fade.fill_to = Vector2(1, .5)
	fade.gradient = Gradient.new()
	fade.gradient.colors = PackedColorArray([Color(0, 0, 0, .74), Color(0, 0, 0, 0)])
	fade.gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = fade
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(mat)
	for center in [Vector2(-2.45, -4.27), Vector2(2.53, -4.44), Vector2(.04, 4.62)]:
		var radius := Vector2(.32, .44) if center.y > 0 else Vector2(.67, .87)
		for uv in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.ZERO, Vector2.ONE, Vector2.DOWN]:
			var point: Vector2 = center + (uv * 2 - Vector2.ONE) * radius
			surface.set_uv(uv)
			surface.add_vertex(Vector3(point.x, .004, point.y))
	var patches := MeshInstance3D.new()
	patches.name = "Tyre shadows"
	patches.mesh = surface.commit()
	patches.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plane.add_child(patches)

# The full-span local airframe needs a straight bay. The stock exhibit keeps
# its diagonal pose when there is no measured local model.
func _fit_twin_exhibit(plane: Node3D) -> bool:
	var airframe: Node3D = city.local_bodies._load_shell("museum_twin")
	if not airframe:
		return false
	var body := airframe.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var size := body.get_aabb().size
	if not size.is_equal_approx(Vector3(16.51, 3.81, 12.55)):
		airframe.free()
		return false
	plane.rotation.y = 0.0
	plane.position = Vector3(11.1, -.011, -1.30)
	airframe.name = "Measured airframe"
	plane.add_child(airframe)
	_twin_tyre_shadows(plane)
	var shared := _display_propeller()
	for side in [-1, 1]:
		var prop := MeshInstance3D.new()
		prop.name = "Port propeller" if side < 0 else "Starboard propeller"
		prop.mesh = shared
		prop.scale = Vector3.ONE * 1.34
		prop.position = Vector3(side * 2.47, 2.49, -5.51 if side < 0 else -5.48)
		prop.rotation.z = .34 if side < 0 else .83
		plane.add_child(prop)
		_add_exhibit_bounds(plane, plane.global_transform * AABB(
			Vector3(side * 2.47 - 1.65, -.15, -5.98), Vector3(3.30, 4.4, .78)))
		_add_exhibit_bounds(plane, plane.global_transform * AABB(
			Vector3(side * 2.47 - .66, -.15, -5.32), Vector3(1.32, 3.4, 4.52)))
	# Keep the corners under the swept leading and trailing edges walkable.
	for outline in [
		PackedVector2Array([Vector2(-8.27,-4.40), Vector2(0,-4.48), Vector2(8.27,-5.22),
			Vector2(8.27,-2.62), Vector2(2.6,-.64), Vector2(-2.6,-.60), Vector2(-8.27,-2.22)]),
		PackedVector2Array([Vector2(-3.36,5.08), Vector2(0,3.55), Vector2(3.5,4.78),
			Vector2(3.5,5.98), Vector2(-3.36,6.17)]),
	]:
		var points := PackedVector2Array()
		var bounds: AABB
		for point: Vector2 in outline:
			var world := plane.to_global(Vector3(point.x, -.15, point.y))
			if points.is_empty():
				bounds = AABB(world, Vector3.UP * 3.25)
			points.append(Vector2(world.x, world.z))
			bounds = bounds.expand(world)
		_add_exhibit_bounds(plane, bounds)
		city.walking_obstacle_outlines[bounds] = points
	_add_exhibit_bounds(plane, plane.global_transform * AABB(Vector3(-.68,-.15,-6.28),Vector3(1.36,4,12.56)))
	return true


# Both painted insignia share one upward-facing surface, 4 mm above the wings.
func _wing_markings(plane: Node3D, height: float, z: float, rim: Color, centre: Color, radius_x: float) -> void:
	const SEGMENTS := 24
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = .42
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(paint)
	tool.set_normal(Vector3.UP)
	for x in [-radius_x, radius_x]:
		var origin := Vector3(x, 0, 0)
		for index in SEGMENTS:
			var a := Vector3.RIGHT.rotated(Vector3.DOWN, index * TAU / SEGMENTS)
			var b := Vector3.RIGHT.rotated(Vector3.DOWN, (index + 1) * TAU / SEGMENTS)
			tool.set_color(centre)
			tool.add_vertex(origin)
			tool.add_vertex(origin + a * .28)
			tool.add_vertex(origin + b * .28)
			tool.set_color(rim)
			for offset in [a * .28, a * .42, b * .42, a * .28, b * .42, b * .28]:
				tool.add_vertex(origin + offset)
	tool.index()
	var markings := MeshInstance3D.new()
	markings.name = "Wing markings"
	markings.mesh = tool.commit()
	markings.position = Vector3(0, height, z)
	markings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plane.add_child(markings)

func _wing_profile(kind: Aircraft) -> Array[Vector2]:
	match kind:
		Aircraft.DRAKEN:
			return [Vector2(0,-2.50),Vector2(.86,-2.22),Vector2(1.69,.67),Vector2(3.3912,1.89),Vector2(3.35,2.71),Vector2(1.44,3.04),Vector2(0,3.84)]
		Aircraft.VIGGEN:
			return [Vector2(0,-1.62),Vector2(.97,-.62),Vector2(2.36,1.93),Vector2(3.816,3.41),Vector2(3.8,3.87),Vector2(.82,4.01),Vector2(0,4.22)]
		Aircraft.SK60:
			return [Vector2(0,-1.39),Vector2(2.34,-.77),Vector2(4.96,-.45),Vector2(5.12,.39),Vector2(0,1.13)]
		Aircraft.SPITFIRE:
			return [Vector2(0,-1.65),Vector2(2.25,-1.46),Vector2(4.03,-1.06),Vector2(5.06,-.58),Vector2(5.48,-.05),Vector2(5.21,.45),Vector2(4.04,.98),Vector2(2.40,1.41),Vector2(0,1.61)]
		Aircraft.TEMPEST:
			return [Vector2(0,-1.78),Vector2(3.09,-1.28),Vector2(5.68,-.43),Vector2(5.77,.25),Vector2(2.67,1.52),Vector2(0,1.93)]
		Aircraft.HURRICANE:
			return [Vector2(0,-1.67),Vector2(2.25,-1.21),Vector2(4.86,-.78),Vector2(5.30,-.51),Vector2(5.18,.50),Vector2(0,1.40)]
		Aircraft.THUNDERBOLT:
			return [Vector2(0,-1.85),Vector2(2.8,-1.31),Vector2(5.20,-.59),Vector2(5.53,-.15),Vector2(5.33,.53),Vector2(2.25,1.52),Vector2(0,1.91)]
		Aircraft.DC3:
			return [Vector2(0,-1.46),Vector2(2.6,-1.30),Vector2(5.65,-.26),Vector2(6.58,.24),Vector2(6.42,.73),Vector2(3.04,1.93),Vector2(0,1.68)]
		Aircraft.MOSQUITO:
			return [Vector2(0,-1.68),Vector2(2.2,-1.55),Vector2(5.87,-.61),Vector2(6.06,-.10),Vector2(5.89,.38),Vector2(2.20,1.17),Vector2(0,1.54)]
		_:
			return [Vector2(0,-1.53),Vector2(2.15,-1.23),Vector2(5.38,-.68),Vector2(5.64,-.47),Vector2(5.57,.39),Vector2(2.31,1.17),Vector2(0,1.34)]

const LOFT_SIDES := 20

# The cabin spans the two facets adjoining the equator. Match the diagonal
# used by _loft, which runs the other way on the opposite side of the hull.
func _cabin_point(profile: Array, side: float, z: float, y: float, relief: float) -> Vector3:
	var ring := 0
	while ring < profile.size() - 2 and z > profile[ring + 1].x:
		ring += 1
	var front: Vector3 = profile[ring]
	var rear: Vector3 = profile[ring + 1]
	var t := inverse_lerp(front.x, rear.x, z)
	var angle := TAU / LOFT_SIDES
	var height := absf(y) / sin(angle)
	var front_weight := minf(1.0 - t, height / front.z) if side * y >= 0.0 else maxf(0.0, (height - t * rear.z) / front.z)
	var rear_weight := (height - front_weight * front.z) / rear.z
	var inset := (1.0 - cos(angle)) * (front_weight * front.y + rear_weight * rear.y)
	return Vector3(side * (lerpf(front.y, rear.y, t) - inset + relief), y, z)

func _passenger_windows(parent: Node3D, body_y: float, profile: Array, steel: Material, glass: Material) -> void:
	var frames := SurfaceTool.new()
	var panes := SurfaceTool.new()
	frames.begin(Mesh.PRIMITIVE_TRIANGLES)
	panes.begin(Mesh.PRIMITIVE_TRIANGLES)
	frames.set_material(steel)
	panes.set_material(glass)
	for side: float in [-1.0, 1.0]:
		for window in 8:
			var z := -2.21 + window * .49
			var center := _cabin_point(profile, side, z, .10, .004)
			var rim := PackedVector3Array()
			var lip := PackedVector3Array()
			var pane := PackedVector3Array()
			for corner in 4:
				var arc_center := Vector2(.10 if corner in [0, 3] else -.10, .075 if corner < 2 else -.075)
				for step in 4:
					var direction := Vector2.from_angle((corner + step / 3.0) * PI * .5)
					# Sink the outer edge into the skin and bevel up to the glazing.
					for band in 3:
						var point: Vector2 = arc_center + direction * [.04, .033, .02][band]
						var vertex := _cabin_point(profile, side, z + point.x, .10 + point.y, [-.002, .007, .004][band])
						match band:
							0: rim.append(vertex)
							1: lip.append(vertex)
							2: pane.append(vertex)
			for i in rim.size():
				var j := wrapi(i + int(side), 0, rim.size())
				for vertex in [rim[i], rim[j], lip[i], lip[i], rim[j], lip[j],
						lip[i], lip[j], pane[i], pane[i], lip[j], pane[j]]:
					frames.add_vertex(vertex)
				for vertex in [center, pane[i], pane[j]]:
					panes.add_vertex(vertex)
	frames.generate_normals()
	panes.generate_normals()
	var part := MeshInstance3D.new()
	part.name = "Passenger windows"
	part.mesh = panes.commit(frames.commit())
	part.position.y = body_y
	parent.add_child(part)

func _mustang_canopy(plane: Node3D, center: Vector3, glass: Material, shell: SurfaceTool) -> void:
	# Half sections run from the buried windscreen foot to the tapered hood.
	# Share the two hoop boundaries with the glazing so there is no overlay.
	const SECTIONS := [
		Vector3(-1.12,.24,.14), Vector3(-.53,.435,.683), Vector3(-.47,.443,.694),
		Vector3(-.22,.462,.736), Vector3(.06,.46,.726), Vector3(.43,.426,.633),
		Vector3(.78,.365,.475), Vector3(1.09,.258,.28), Vector3(1.29,.115,.09)]
	const STEPS := LOFT_SIDES / 2
	var rings: Array[PackedVector3Array] = []
	for i in SECTIONS.size():
		var section: Vector3 = SECTIONS[i]
		var arc := PackedVector3Array()
		for step in range(STEPS + 1):
			var angle := PI * step / STEPS
			var sweep := .105 * sin(angle) if i in [1,2] else 0.0
			arc.append(Vector3(cos(angle)*section.y, sin(angle)*section.z, section.x+sweep))
		rings.append(arc)
	_framed_canopy(plane, center, glass, shell, rings, [2], [0, STEPS-1])


func _hurricane_canopy(plane: Node3D, center: Vector3, glass: Material, shell: SurfaceTool) -> void:
	# Z, half width, height and sill offset. Continue the painted rear bow
	# down to the tail instead of overlapping the glazing with a second hull.
	const SECTIONS := [
		Vector4(-1.04,.26,.12,-.03), Vector4(-.69,.404,.53,0), Vector4(-.64,.408,.54,0),
		Vector4(-.24,.399,.53,0), Vector4(-.20,.398,.529,0),
		Vector4(.25,.39,.514,0), Vector4(.29,.388,.512,0),
		Vector4(.93,.365,.50,-.08), Vector4(2.07,.27,.39,-.19), Vector4(3.32,.13,.105,-.335)]
	const ARCH := [
		Vector2(1,0), Vector2(.99,.31), Vector2(.91,.78), Vector2(.86,.82),
		Vector2(.68,.95), Vector2(0,1), Vector2(-.68,.95), Vector2(-.86,.82),
		Vector2(-.91,.78), Vector2(-.99,.31), Vector2(-1,0)]
	var rings: Array[PackedVector3Array] = []
	for i in SECTIONS.size():
		var section: Vector4 = SECTIONS[i]
		var arc := PackedVector3Array()
		for point: Vector2 in ARCH:
			var sweep := .105 * point.y if i in [1,2] else 0.0
			arc.append(Vector3(point.x * section.y, point.y * section.z + section.w, section.x + sweep))
		rings.append(arc)
	_framed_canopy(plane, center, glass, shell, rings, [2,4,6,7,8,9], [0,2,7,9])


func _framed_canopy(plane: Node3D, center: Vector3, glass: Material, shell: SurfaceTool,
		rings: Array[PackedVector3Array], painted_sections: Array, rails: Array) -> void:
	var panes := SurfaceTool.new()
	panes.begin(Mesh.PRIMITIVE_TRIANGLES)
	panes.set_material(glass)
	var frame := SurfaceTool.new()
	frame.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1, rings.size()):
		var previous := rings[i-1]
		var arc := rings[i]
		for step in range(arc.size()-1):
			var surface := frame if i in painted_sections or step in rails else panes
			for point in [previous[step], arc[step], previous[step+1],
					previous[step+1], arc[step], arc[step+1]]:
				surface.add_vertex(point)
	for mesh: SurfaceTool in [panes, frame]:
		mesh.index()
		mesh.generate_normals()
	shell.append_from(frame.commit(), 0, Transform3D(Basis.IDENTITY, center))
	var hood := MeshInstance3D.new()
	hood.name = "Canopy"
	hood.mesh = panes.commit()
	hood.position = center
	plane.add_child(hood)

func _loft(title: String, parent: Node3D, center: Vector3, profile: Array, finish: Material, batch: SurfaceTool = null, open_tail := false) -> void:
	const SIDES := LOFT_SIDES
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	mesh.set_material(finish)
	for ring: Vector3 in profile:
		for step in SIDES:
			var angle := TAU*step/SIDES
			mesh.add_vertex(Vector3(cos(angle)*ring.y,sin(angle)*ring.z,ring.x))
	for ring in range(profile.size()-1):
		for step in SIDES:
			var a := ring*SIDES+step
			var b := ring*SIDES+(step+1)%SIDES
			for index in [a,a+SIDES,b,b,a+SIDES,b+SIDES]:
				mesh.add_index(index)
	for step in range(1,SIDES-1):
		var tail := (profile.size()-1)*SIDES
		for index in [0,step,step+1]:
			mesh.add_index(index)
		if not open_tail:
			for index in [tail,tail+step+1,tail+step]:
				mesh.add_index(index)
	mesh.generate_normals()
	if batch:
		batch.append_from(mesh.commit(), 0, Transform3D(Basis.IDENTITY, center))
		return
	var part := MeshInstance3D.new()
	part.name = title
	part.mesh = mesh.commit()
	part.position = center
	parent.add_child(part)

# Atlas coordinates in pixels. Project both sides of the hull and fin, and
# keep the wing markings on the upper faces of the unindexed plates only.
func _hurricane_paint(tool: SurfaceTool, finish: Material, title: String) -> ArrayMesh:
	var arrays := tool.commit_to_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv := PackedVector2Array()
	uv.resize(points.size())
	for i in points.size():
		var v := points[i]
		var pixel: Vector2
		match title:
			"Fuselage":
				pixel = Vector2(512, 790) + Vector2(v.z, 1.54 - v.y) * 108
			"Vertical tail":
				pixel = Vector2(735, 530) + Vector2(v.z, -v.x) * 90
			_:
				var origin := Vector2(512, 200) if title == "Tapered wing" else Vector2(230, 450)
				var first := i - i % 3
				var underside := points[first].y < 0 and points[first+1].y < 0 and points[first+2].y < 0
				pixel = Vector2(512, 960) if underside else origin + Vector2(v.x, v.z) * 90
		uv[i] = pixel / 1024.0
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, finish)
	return mesh


func _plate(title: String, outline: PackedVector2Array, depth: float, at: Vector3, finish: Material, parent: Node3D, paired := false) -> MeshInstance3D:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	mesh.set_material(finish)
	var flat: bool = parent.get_meta("aircraft_kind", -1) in [Aircraft.VIGGEN, Aircraft.DRAKEN]
	if paired:
		var mirrored := PackedVector2Array()
		for point in outline:
			mirrored.append(Vector2(-point.x, point.y))
		# Preserve the original separate normals where the halves meet.
		mesh.set_smooth_group(-1 if flat else 1)
		_plate_faces(mesh, mirrored, depth)
	mesh.set_smooth_group(-1 if flat else 0)
	_plate_faces(mesh, outline, depth)
	mesh.generate_normals()
	var part := MeshInstance3D.new()
	part.name = title
	if finish is StandardMaterial3D and finish.albedo_texture == preload("res://environment/hurricane_paint.svg"):
		part.mesh = _hurricane_paint(mesh, finish, title)
	else:
		part.mesh = mesh.commit()
	part.position = at
	parent.add_child(part)
	return part

func _plate_faces(mesh: SurfaceTool, outline: PackedVector2Array, depth: float) -> void:
	var triangles := Geometry2D.triangulate_polygon(outline)
	var area := 0.0
	for i in outline.size():
		area += outline[i].cross(outline[(i+1)%outline.size()])
	for i in range(0,triangles.size(),3):
		for face in [-1.0,1.0]:
			var order := [0,1,2] if face > 0 else [0,2,1]
			for j in order:
				var point := outline[triangles[i+j]]
				mesh.add_vertex(Vector3(point.x,face*depth*.5,point.y))
	for i in outline.size():
		var start := outline[i]
		var end := outline[(i+1)%outline.size()]
		if area < 0:
			var previous := start
			start = end
			end = previous
		var a := Vector3(start.x,-depth*.5,start.y)
		var b := Vector3(end.x,-depth*.5,end.y)
		var rise := Vector3.UP*depth
		for vertex in [a,b,a+rise,b,b+rise,a+rise]:
			mesh.add_vertex(vertex)

# Rings wind around the positive shaft or blade axis. Single points close
# the ends without collapsing a ring into a row of degenerate triangles.
func _propeller_strip(tool: SurfaceTool, a: PackedVector3Array, b: PackedVector3Array, tint: Color) -> void:
	tool.set_color(tint)
	var count := maxi(a.size(), b.size())
	for i in count:
		var j := (i + 1) % count
		if a.size() > 1:
			tool.add_vertex(a[i])
			tool.add_vertex(b[i % b.size()])
			tool.add_vertex(a[j])
		if b.size() > 1:
			tool.add_vertex(a[j % a.size()])
			tool.add_vertex(b[i])
			tool.add_vertex(b[j])

func _display_propeller(blades := 3, spinner_tint := Color("#c1c6c5"), hub_scale := 1.0, chord_segments := 12) -> ArrayMesh:
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.roughness = .41
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(finish)
	var last := PackedVector3Array([Vector3(0, 0, -.315)])
	# Axial position and radius of the spinner, ending just inside the cowling.
	for station in [Vector2(-.304, .058), Vector2(-.27, .112), Vector2(-.21, .17),
			Vector2(-.13, .221), Vector2(-.035, .26), Vector2(.065, .282), Vector2(.158, .286)]:
		var ring := PackedVector3Array()
		for i in chord_segments * 2:
			var point: Vector2 = Vector2.from_angle(TAU * i / (chord_segments * 2)) * station.y * hub_scale
			ring.append(Vector3(point.x, point.y, station.x))
		_propeller_strip(tool, last, ring, spinner_tint)
		last = ring
	_propeller_strip(tool, last, PackedVector3Array([Vector3(0, 0, .158)]), spinner_tint)

	# Radius, half chord, half thickness and pitch in degrees.
	var sections := [
		Vector4(.18, .046, .039, 46), Vector4(.30, .061, .031, 42),
		Vector4(.46, .089, .023, 33), Vector4(.66, .096, .018, 25),
		Vector4(.89, .086, .014, 19), Vector4(1.07, .067, .011, 15),
		Vector4(1.135, .058, .009, 14), Vector4(1.19, .044, .007, 13),
		Vector4(1.218, .026, .005, 12)]
	var yellow := Color("#f7c340")
	for blade in blades:
		var angle := TAU * blade / blades
		var radial := Vector3(cos(angle), sin(angle), 0)
		var tangent := Vector3(-radial.y, radial.x, 0)
		last = PackedVector3Array([radial * .18])
		for section: Vector4 in sections:
			var chord := tangent.rotated(radial, deg_to_rad(section.w))
			var normal := radial.cross(chord)
			var ring := PackedVector3Array()
			for i in chord_segments:
				var uv := Vector2.from_angle(TAU * i / chord_segments)
				# Full leading edge, thinner trailing edge and a cambered midline.
				var depth := uv.y * (1.0 + .42 * uv.x) + .21 * (1.0 - uv.x * uv.x)
				ring.append(radial * section.x + chord * section.y * uv.x + normal * section.z * depth)
			_propeller_strip(tool, last, ring, yellow if section.x > 1.14 else Color("#20262a"))
			last = ring
		_propeller_strip(tool, last, PackedVector3Array([radial * 1.23]), yellow)
	tool.generate_normals()
	tool.index()
	return tool.commit()

func _rod(title: String, from: Vector3, to: Vector3, thickness: float, tint: Color, parent: Node3D) -> void:
	var rod: MeshInstance3D = city._make_box(title, Vector3(thickness,thickness,from.distance_to(to)), (from+to)*.5,tint,false,parent)
	var direction := (to-from).normalized()
	var up := Vector3.FORWARD if absf(direction.y) > .99 else Vector3.UP
	rod.basis = Basis.looking_at(direction, up)

func _disc(title: String, at: Vector3, radius: float, depth: float, finish: Material, parent: Node3D) -> MeshInstance3D:
	var disc := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = depth
	shape.radial_segments = 24
	shape.rings = 0
	shape.material = finish
	disc.name = title
	disc.mesh = shape
	disc.position = at
	parent.add_child(disc)
	return disc

func _sign(title: String, at: Vector3, pixel_size: float, max_width: float) -> Label3D:
	var label: Label3D = city._road_sign_text(self, HISTORICAL_TITLES.get(title, title), at, pixel_size, Color("#fff4db"))
	label.rotation.y = PI
	city._size_world_sign(label, max_width)
	return label

func _add_exhibit_bounds(plane: Node3D, bounds: AABB) -> void:
	exhibit_bounds_owners[city.building_bounds.size()] = plane.name
	city.building_bounds.append(bounds)

func _opaque_panel(title: String, size: Vector3, at: Vector3, tint: Color) -> MeshInstance3D:
	var piece := _box(title,size,at,tint)
	city.building_occluder_cores.append(piece)
	return piece

func _siding(coating: Color, width: float) -> StandardMaterial3D:
	var finish := StandardMaterial3D.new()
	finish.albedo_texture = preload("res://environment/aviation_siding.svg")
	finish.albedo_color = coating
	# A BoxMesh face occupies one third of U and half of V.
	finish.uv1_scale = Vector3(3.0 * width / 1.1, 2.0, 1.0)
	finish.roughness = .46
	finish.metallic = .16
	return finish

func _wall(title: String, size: Vector3, at: Vector3, tint: Color, finish: Material = null) -> void:
	var piece := _opaque_panel(title,size,at,tint)
	if finish != null:
		piece.material_override = finish
	city.building_bounds.append(piece.global_transform * piece.get_aabb())

func _floor(title: String, size: Vector3, at: Vector3, tint: Color) -> MeshInstance3D:
	var piece := _box(title,size,at,tint)
	city.driving_surfaces.append(piece.global_transform * piece.get_aabb())
	return piece

func _box(title: String, size: Vector3, at: Vector3, tint: Color) -> MeshInstance3D:
	return city._make_box(title,size,at,tint,false,self)
