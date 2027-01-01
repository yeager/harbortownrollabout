extends Node3D
## Rescue carrier. Both units use the coupling pin as their origin, nose toward -Z.
const Fixed = preload("res://scripts/fixed_vehicle_assembly.gd")
const RoundedPanel = preload("res://vehicles/rounded_vehicle_panel.gd")
const Belt = preload("res://vehicles/rescue_belt.gd")
const PAINT := Color("#697343")
const RUBBER := Color("#191e22")
const STEEL := Color("#69747a")
const GLASS := Color("#243e4d")
const WHITE := Color("#d5d9d3")
const AMBER := Color("#fb9414")
var finishes := {}
var parts: Array[MeshInstance3D] = []
var unit: Node3D
var turn: Tween
var rams: Array[MeshInstance3D] = []
var last_steering_angle := INF

func _ready() -> void:
	for front in [true, false]:
		unit = Node3D.new()
		unit.name = "Tractor" if front else "PassengerCabinPivot"
		add_child(unit)
		var key := "rescue/v5/" + str(front)
		var belt := Belt.new()
		belt.name = "Belts"
		belt.position.z = -1.84 if front else 1.84
		unit.add_child(belt)
		_contact(belt.position.z)
		if Fixed.restore_lod_cached(unit, "Shell", key):
			continue
		var z := -1.84 if front else 1.84
		_cabin(z, front)
		for side in [-1, 1]:
			_track(side * .625, z)
		_box(Vector3(0,.71 if front else .86,z*.14), Vector3(.34,.14,.56), STEEL, .035)
		if front:
			_pin(Vector3(0,.78,0), .117,.43, RUBBER, Vector3.UP)
			_pin(Vector3(0,1.005,0), .09,.03, STEEL, Vector3.UP)
		Fixed.build_lod_cached(unit, parts, "Shell", key)
		parts.clear()
		# The batcher collects opaque surfaces. Enable glass once the shared mesh exists.
		var glass: StandardMaterial3D = finishes[GLASS]
		glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glass.albedo_color = Color(.105,.205,.26,.56)
		glass.cull_mode = BaseMaterial3D.CULL_DISABLED
		finishes.erase(GLASS)

	unit = self
	for side in [-1,1]:
		for barrel in [true,false]:
			var tube := CylinderMesh.new()
			tube.top_radius = .047 if barrel else .029
			tube.bottom_radius = tube.top_radius
			tube.height = 1
			tube.rings = 0
			tube.radial_segments = 12
			rams.append(_piece(tube,Vector3.ZERO,RUBBER if barrel else STEEL))
	parts.clear()
	# Project in object space after batching. Pressed rims and roofs have no UVs.
	for color in [PAINT, STEEL, RUBBER]:
		if not finishes.has(color): continue
		var mat: StandardMaterial3D = finishes[color]
		var finish := "paint" if color == PAINT else ("brushed" if color == STEEL else "rubber")
		preload("res://art/surfaces/model_finish.gd").apply_microfinish(mat, finish)
		mat.normal_texture = mat.detail_normal
		mat.normal_enabled = true
		mat.normal_scale = .24 if color == PAINT else .36
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3.ONE * 4.0
	_steer(0)

func _steer(angle: float) -> void:
	# The pivot and hydraulic anchors are local to the carrier. Driving moves their parent.
	if angle == last_steering_angle:
		return
	last_steering_angle = angle
	$PassengerCabinPivot.rotation.y = angle
	for i in 2:
		var x := -.39 if i == 0 else .39
		var anchor := Vector3(x,.995,-.425)
		var end: Vector3 = $PassengerCabinPivot.transform * Vector3(x,.995,.425)
		var direction := (end-anchor).normalized()
		var sleeve := anchor+direction*.41
		for j in 2:
			var a := anchor if j == 0 else sleeve
			var b := sleeve if j == 0 else end
			var basis := Basis(Quaternion(Vector3.UP,direction))
			basis.y *= a.distance_to(b)
			rams[i*2+j].transform = Transform3D(basis,(a+b)*.5)

func _contact(z: float) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		var center := Vector3(side*.625,.008,z)
		for i in 24:
			surface.set_color(Color(0,0,0,.8))
			surface.add_vertex(center)
			surface.set_color(Color(0,0,0,0))
			for j in [i,i+1]:
				var angle: float = TAU*j/24.0
				surface.add_vertex(center + Vector3(.66*cos(angle),0,1.56*sin(angle)))
	var shade := MeshInstance3D.new()
	shade.mesh = surface.commit()
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	shade.material_override = finish
	unit.add_child(shade)

func articulate() -> void:
	if turn: turn.kill()
	turn = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var start: float = $PassengerCabinPivot.rotation.y
	for angle in [18, -18, 0]:
		turn.tween_method(_steer, start, deg_to_rad(angle), 1.7)
		start = deg_to_rad(angle)

func _piece(mesh: Mesh, point: Vector3, color: Color) -> MeshInstance3D:
	if not finishes.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = .37
		if color == PAINT: mat.roughness = .76
		if color == GLASS: mat.roughness = .14
		if color == RUBBER: mat.roughness = .86
		if color == STEEL: mat.metallic = .62
		finishes[color] = mat
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = point
	part.material_override = finishes[color]
	unit.add_child(part)
	parts.append(part)
	return part

func _box(p: Vector3, size: Vector3, color: Color, radius := 0.0) -> MeshInstance3D:
	if radius > 0: return _piece(RoundedPanel.build(size,radius), p,color)
	var mesh := BoxMesh.new()
	mesh.size = size
	return _piece(mesh,p,color)

func _pin(p: Vector3, radius: float, length: float, color: Color, axis := Vector3.RIGHT) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.radial_segments = 20 if radius > .1 else 12
	mesh.rings = 0
	mesh.height = length
	_piece(mesh,p,color).quaternion = Quaternion(Vector3.UP,axis)

func _track(x: float, z: float) -> void:
	var side := signf(x)
	_box(Vector3(x,.41,z), Vector3(.35,.25,2.52), STEEL)
	var cap := CylinderMesh.new()
	cap.top_radius = .034
	cap.bottom_radius = .034
	cap.height = .018
	cap.radial_segments = 8
	cap.rings = 0
	cap.cap_bottom = false
	for i in 6:
		var end := i == 0 or i == 5
		var hub := Vector3(x,.413 if end else .266,z+(i-2.5)*.49)
		_pin(hub,.194,.48,RUBBER)
		_piece(preload("res://vehicles/tracked_rim.obj"),hub,PAINT).rotation.y = side * PI * .5
		_piece(cap,hub+Vector3.RIGHT*side*.293,STEEL).rotation.z = -side * PI * .5
	# Tangent runs and curved returns share one belt profile. Local +Y points out.
	var path := Belt.profile()
	for i in path.size():
		var a := path[i]
		var b := path[(i+1)%path.size()]
		var mid := (a+b)*.5
		var angle := -(b-a).angle()
		var p := Vector3(x,mid.y,z+mid.x)
		_box(p,Vector3(.60,.058,a.distance_to(b)+.014),RUBBER).rotation.x = angle

func _cabin(z: float, front: bool) -> void:
	_box(Vector3(0,.69,z),Vector3(1.13,.53,2.77),RUBBER,.11)
	_box(Vector3(0,.794,z),Vector3(1.86,.13,2.99),RUBBER,.05)
	_box(Vector3(0,1.10,z),Vector3(1.81,.56,2.98),PAINT,.10)
	_open_cabin(z,front)
	# Bob exports Z up.
	_piece(preload("res://vehicles/tracked_roof.obj"),Vector3(0,2.29,z),PAINT).rotation.x = -PI*.5
	_box(Vector3(0,2.215,z),Vector3(1.82,.044,2.91),RUBBER,.018)
	for side in [-1,1]:
		_box(Vector3(.919*side,.89,z),Vector3(.035,.058,2.95),STEEL)
		for i in 3:
			var at := z+(i-1)*.91
			_window(Vector3(side*.889,1.78,at),Vector2(.703,.605),Vector3(0,side*PI*.5,0))
			_box(Vector3(.913*side,1.995,at),Vector3(.009,.029,.70),STEEL)
			if not front or i == 0:
				_box(Vector3(.914*side,1.30,at+.28),Vector3(.045,.054,.17),RUBBER,.019)
				for edge: int in [-1,1]:
					_box(Vector3(.908*side,1.135,at+edge*.43),Vector3(.02,.48,.012),RUBBER)
		for i in 3:
			_box(Vector3(side*.82,1.08,z+1.50),Vector3(.12,.065,.045),AMBER if i == 0 else Color("#861519")).position.y -= i*.078
		_window(Vector3(side*.41,1.77,z+1.452),Vector2(.59,.55),Vector3.ZERO)
		if not front:
			_window(Vector3(side*.41,1.77,z-1.452),Vector2(.59,.55),Vector3(0,PI,0))
		if front:
			for i in 8:
				_box(Vector3(.91*side,1.025,z+.65+i*.075),Vector3(.019,.15,.043),RUBBER)
			_box(Vector3(side*.995,1.68,z-1.21),Vector3(.25,.032,.037),STEEL)
			_box(Vector3(side*1.105,1.77,z-1.21),Vector3(.15,.26,.075),RUBBER,.035)
			_box(Vector3(side*1.105,1.77,z-1.169),Vector3(.12,.225,.02),STEEL)
	_box(Vector3(0,1.48,z+1.47),Vector3(.037,1.31,.04),STEEL)
	_box(Vector3(0,.775,z+1.51),Vector3(1.73,.125,.17),RUBBER,.045)
	if not front:
		_box(Vector3(0,1.30,z+1.51),Vector3(.20,.045,.06),RUBBER)
		_box(Vector3(0,2.382,z),Vector3(.74,.054,.83),PAINT,.024)
		return

	for side in [-1,1]:
		var p := Vector3(side*.404,1.774,z-1.426)
		_window(p+Vector3.FORWARD*.02,Vector2(.732,.731),Vector3(-.18,PI,0))
		_box(p+Vector3(0,-.191,-.085),Vector3(.57,.027,.02),RUBBER)
		_box(p+Vector3(.106,-.315,-.107),Vector3(.021,.30,.02),RUBBER).rotation = Vector3(.18,0,.68)
		var lamp := Vector3(.657*side,1.132,z-1.494)
		_pin(lamp,.141,.085,RUBBER,Vector3.FORWARD)
		_pin(lamp+Vector3.FORWARD*.05,.107,.026,WHITE,Vector3.FORWARD)
		_box(lamp+Vector3(side*.161,.085,0),Vector3(.077,.095,.044),AMBER)
	_box(Vector3(0,1.095,z-1.493),Vector3(.94,.38,.048),RUBBER,.02)
	for i in 6:
		_box(Vector3(0,.96+i*.053,z-1.52),Vector3(.90,.018,.02),STEEL)
	_box(Vector3(0,.816,z-1.51),Vector3(1.86,.145,.20),RUBBER,.055)
	_box(Vector3(0,2.385,z-.91),Vector3(.98,.044,.20),RUBBER)
	for side in [-1,1]:
		_box(Vector3(side*.27,2.459,z-.91),Vector3(.42,.114,.18),AMBER,.045)

func _window(center: Vector3, size: Vector2, angles: Vector3) -> void:
	var basis := Basis.from_euler(angles)
	var pane := QuadMesh.new()
	pane.size = size
	_piece(pane,center,GLASS).basis = basis
	for edge: int in [-1,1]:
		var sill := center + basis.y * edge * (size.y*.5+.016)
		var post := center + basis.x * edge * (size.x*.5+.016)
		_box(sill,Vector3(size.x+.068,.035,.046),RUBBER).basis = basis
		_box(post,Vector3(.035,size.y,.046),RUBBER).basis = basis

func _open_cabin(z: float, front: bool) -> void:
	_box(Vector3(0,1.377,z),Vector3(1.68,.04,2.78),RUBBER)
	for side in [-1,1]:
		var x: float = side*.84
		for h in [1.385,2.139]:
			_box(Vector3(x,h,z),Vector3(.096,.128,2.88),PAINT)
		for j in [-1,1]:
			_box(Vector3(x,1.78,z+j*.455),Vector3(.092,.71,.154),PAINT)
		_box(Vector3(x,1.78,z+1.365),Vector3(.096,.71,.15),PAINT)
		_box(Vector3(x,1.78,z-1.365),Vector3(.096,.71,.15),PAINT)
		for row in 3:
			var seat := Vector3(side*.424,1.439,z+(row-1)*.84)
			_box(seat,Vector3(.55,.105,.51),Color("#36434a"),.045)
			_box(seat+Vector3(0,.188,.243),Vector3(.53,.43,.105),Color("#36434a"),.05).rotation.x = .12
			_box(seat+Vector3(0,.476,.274),Vector3(.31,.16,.12),RUBBER,.048)
	for end in [-1,1]:
		var at: float = z+end*1.41
		if front and end == -1:
			for j in [-1,0,1]:
				_box(Vector3(j*.824,1.77,at),Vector3(.105 if j else .045,.90,.115),PAINT).rotation.x = .18
			_box(Vector3(0,2.185,at+.07),Vector3(1.74,.083,.15),PAINT)
			_box(Vector3(0,1.381,at-.056),Vector3(1.75,.081,.13),PAINT)
			_box(Vector3(0,1.47,at+.145),Vector3(1.54,.18,.247),RUBBER,.05)
			var hub := Vector3(-.424,1.661,at+.39)
			var axis := Vector3(0,.60,.80)
			var rim := TorusMesh.new()
			rim.rings = 24
			rim.ring_segments = 6
			rim.inner_radius = .152
			rim.outer_radius = .184
			_piece(rim,hub,RUBBER).quaternion = Quaternion(Vector3.UP,axis)
			_box(hub,Vector3(.326,.031,.042),STEEL)
			_pin(hub-axis*.118,.033,.24,RUBBER,axis)
			_pin(hub,.056,.055,RUBBER,axis)
			continue
		for h in [1.398,2.124]:
			_box(Vector3(0,h,at),Vector3(1.78,.168,.083),PAINT)
		for j in [-1,0,1]:
			_box(Vector3(j*.803,1.77,at),Vector3(.17,.61,.082),PAINT)
