extends Node3D
## Rescue carrier. Both units use the coupling pin as their origin, nose toward -Z.
const Fixed = preload("res://scripts/fixed_vehicle_assembly.gd")
const RoundedPanel = preload("res://vehicles/rounded_vehicle_panel.gd")
const PAINT := Color("#bc3022")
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

func _ready() -> void:
	for front in [true, false]:
		unit = Node3D.new()
		unit.name = "Tractor" if front else "PassengerCabinPivot"
		add_child(unit)
		var key := "rescue/v1/" + str(front)
		_contact(-1.84 if front else 1.84)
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
	_steer(0)

func _steer(angle: float) -> void:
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
	for i in 6:
		var end := i == 0 or i == 5
		var hub := Vector3(x,.413 if end else .266,z+(i-2.5)*.49)
		_pin(hub,.194,.48,RUBBER)
		_pin(hub+Vector3.RIGHT*side*.245,.148,.026,STEEL)
		_pin(hub+Vector3.RIGHT*side*.267,.094,.035,RUBBER)
		_pin(hub+Vector3.RIGHT*side*.289,.052,.025,STEEL)
	# Tangent runs and curved returns share one belt profile. Local +Y points out.
	var path: Array[Vector2] = []
	for i in 18:
		path.append(Vector2(-1.225+2.45*i/18,.64))
	for i in 9:
		var angle := PI*.5 - (PI-.29)*i/8
		path.append(Vector2(1.225,.413)+Vector2.from_angle(angle)*.227)
	for i in 12:
		path.append(Vector2(.735-1.47*i/11,.039))
	for i in 9:
		var angle := -PI*.5-.29-(PI-.29)*i/8
		path.append(Vector2(-1.225,.413)+Vector2.from_angle(angle)*.227)
	for i in path.size():
		var a := path[i]
		var b := path[(i+1)%path.size()]
		var mid := (a+b)*.5
		var angle := -(b-a).angle()
		var p := Vector3(x,mid.y,z+mid.x)
		_box(p,Vector3(.60,.058,a.distance_to(b)+.014),RUBBER).rotation.x = angle
		var count := ceili(a.distance_to(b)/.145)
		for j in count:
			var at := a.lerp(b,(j+.5)/count)
			var offset := Vector3.UP.rotated(Vector3.RIGHT,angle)*.033
			_box(Vector3(x,at.y,z+at.x)+offset,Vector3(.62,.012,.048),Color("#34393c")).rotation.x = angle

func _cabin(z: float, front: bool) -> void:
	_box(Vector3(0,.69,z),Vector3(1.13,.53,2.77),RUBBER,.11)
	_box(Vector3(0,.794,z),Vector3(1.86,.13,2.99),RUBBER,.05)
	_box(Vector3(0,1.10,z),Vector3(1.81,.56,2.98),PAINT,.10)
	_box(Vector3(0,1.79,z+(.085 if front else 0.0)),Vector3(1.77,.99,2.73 if front else 2.90),PAINT,.085)
	# Bob exports Z up.
	_piece(preload("res://vehicles/tracked_roof.obj"),Vector3(0,2.29,z),WHITE).rotation.x = -PI*.5
	_box(Vector3(0,2.215,z),Vector3(1.82,.044,2.91),RUBBER,.018)
	for side in [-1,1]:
		_box(Vector3(.909*side,1.18,z),Vector3(.013,.079,2.81),WHITE)
		_box(Vector3(.919*side,.89,z),Vector3(.035,.058,2.95),STEEL)
		for i in 3:
			var at := z+(i-1)*.91
			_box(Vector3(.887*side,1.78,at),Vector3(.025,.69,.79),RUBBER,.012)
			_box(Vector3(.903*side,1.78,at),Vector3(.015,.605,.703),GLASS)
			_box(Vector3(.913*side,1.995,at),Vector3(.009,.029,.70),STEEL)
			if not front or i == 0:
				_box(Vector3(.914*side,1.30,at+.28),Vector3(.045,.054,.17),RUBBER,.019)
				for edge in [-1,1]:
					_box(Vector3(.908*side,1.135,at+edge*.43),Vector3(.02,.48,.012),RUBBER)
		for i in 3:
			_box(Vector3(side*.82,1.08,z+1.50),Vector3(.12,.065,.045),AMBER if i == 0 else Color("#861519")).position.y -= i*.078
		_box(Vector3(side*.41,1.77,z+1.451),Vector3(.66,.62,.042),RUBBER,.02)
		_box(Vector3(side*.41,1.77,z+1.477),Vector3(.59,.55,.013),GLASS)
		if not front:
			_box(Vector3(side*.418,1.78,z-1.459),Vector3(.66,.62,.042),RUBBER,.02)
			_box(Vector3(side*.418,1.78,z-1.485),Vector3(.59,.55,.013),GLASS)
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
		_box(Vector3(0,2.382,z),Vector3(.74,.054,.83),STEEL,.024)
		return
	_box(Vector3(0,1.755,z-1.333),Vector3(1.76,.94,.17),PAINT,.064).rotation.x = .18
	for side in [-1,1]:
		var p := Vector3(side*.404,1.774,z-1.426)
		_box(p,Vector3(.792,.794,.043),RUBBER,.02).rotation.x = .18
		_box(p+Vector3.FORWARD*.026,Vector3(.732,.731,.019),GLASS).rotation.x = .18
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
