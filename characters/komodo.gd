extends "res://characters/walking_pet.gd"

var legs: Array[Node3D] = []
var feet: Array[Node3D] = []
var tail_skin: ShaderMaterial
var tongue := Node3D.new()
var trailing_heading := 0.0
var phase := 0.0

const BODY_BOUNDS := AABB(Vector3(-.38,0,-1.08), Vector3(.76,.65,2.70))

func _ready() -> void:
	name = "KomodoDragon"
	trailing_heading = global_rotation.y
	position = Vector3(.83,0,-.34)
	var scales := ShaderMaterial.new()
	scales.shader = preload("res://characters/komodo_scales.gdshader")
	var throat := coat("#837557")
	var claw := coat("#ffffff")
	claw.vertex_color_use_as_albedo = true
	var pupil := coat("#201d18")
	var iris := coat("#b69d5a")
	var strap := coat("#ae6440")
	oval(self,Vector3(0,.34,.03),Vector3(.46,.42,1.04),scales)
	oval(self,Vector3(0,.414,-.48),Vector3(.31,.30,.55),scales).rotation.x = .27
	_build_jaws(scales, throat)
	oval(self,Vector3(0,.506,-.848),Vector3(.2,.03,.222),pupil)
	for side: float in [-1,1]:
		oval(self,Vector3(side*.129,.568,-.759),Vector3(.029,.029,.037),iris)
		oval(self,Vector3(side*.14,.570,-.767),Vector3(.014,.018,.018),pupil)
		oval(self,Vector3(side*.077,.562,-.924),Vector3(.014,.009,.02),pupil)
	for rear in [false,true]:
		for side: float in [-1,1]:
			var hip := Node3D.new()
			add_child(hip)
			hip.position = Vector3(side*.14,.325,.315 if rear else -.292)
			var elbow := Vector3(side*.13,-.11,.086)
			var wrist := Vector3(side*.152,-.273,-.034)
			rod(hip,Vector3.ZERO,elbow,.08,.058,scales)
			oval(hip,elbow,Vector3(.117,.115,.116),scales)
			rod(hip,elbow,wrist,.058,.034,scales)
			var foot := Node3D.new()
			hip.add_child(foot)
			foot.position = wrist
			feet.append(foot)
			oval(foot, Vector3.ZERO, Vector3(.098,.065,.13), scales)
			_build_toes(foot, side, claw)
			legs.append(hip)
	_build_tail(scales)
	add_child(tongue)
	tongue.position = Vector3(0,.512,-.938)
	var pink := coat("#b98782")
	rod(tongue,Vector3.ZERO,Vector3(0,0,-.085),.008,.005,pink)
	for side: float in [-1,1]:
		rod(tongue,Vector3(0,0,-.085),Vector3(.024*side,-.006,-.135),.005,.001,pink)
	# A chest harness carries the lead above the shoulders.
	var band := MeshInstance3D.new()
	var loop := TorusMesh.new()
	band.name = "ChestBand"
	loop.rings = 40
	loop.ring_segments = 8
	loop.inner_radius = .211
	loop.outer_radius = .223
	band.mesh = loop
	band.material_override = strap
	add_child(band)
	band.position = Vector3(0,.34,-.15)
	band.rotation.x = PI*.5
	band.scale = Vector3(1,3,.42/.46)
	add_child(collar_ring)
	collar_ring.position = Vector3(-.055,.565,-.15)
	var buckle := MeshInstance3D.new()
	var eye := TorusMesh.new()
	eye.rings = 16
	eye.ring_segments = 8
	eye.inner_radius = .013
	eye.outer_radius = .021
	buckle.name = "LeadEye"
	buckle.mesh = eye
	buckle.material_override = coat("#897750")
	buckle.rotation.x = PI*.5
	buckle.position = collar_ring.position - Vector3.UP*.016
	add_child(buckle)
	for i in 8:
		lead.append(rod(self,Vector3.ZERO,Vector3.UP,.007,.007,strap))
	# Bake fixed dimensions once. Lead segments still resize as the hand moves.
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if part.mesh is PrimitiveMesh and part not in lead:
			_fit_primitive(part)

func _fit_primitive(part: MeshInstance3D) -> void:
	var arrays := part.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var size := part.scale
	for i in vertices.size():
		vertices[i] *= size
		normals[i] = (normals[i] / size).normalized()
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	# These finishes use geometric normals only.
	arrays[Mesh.ARRAY_TANGENT] = null
	if part.mesh is SphereMesh:
		# The UV seam duplicates each pole. One triangle of each polar
		# quad collapses along that edge and contributes no visible area.
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var kept := PackedInt32Array()
		for i in range(0, indices.size(), 3):
			var a := vertices[indices[i]]
			var b := vertices[indices[i+1]]
			var c := vertices[indices[i+2]]
			if minf(a.distance_squared_to(b), minf(b.distance_squared_to(c), c.distance_squared_to(a))) > 1e-14:
				kept.append(indices[i])
				kept.append(indices[i+1])
				kept.append(indices[i+2])
		arrays[Mesh.ARRAY_INDEX] = kept
	var fitted := ArrayMesh.new()
	fitted.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	part.mesh = fitted
	part.scale = Vector3.ONE

# Sections run from the snout or claw tip towards the body (+Z).
# Each pair of radii describes a closed oval in the local XY plane.
func _loft(surface: SurfaceTool, centres: Array[Vector3], radii: Array[Vector2], sides: int, colours: Array[Color] = [], digit := -1) -> void:
	var start := maxi(0, digit) * (centres.size() * (sides + 1) + 2)
	var tile := .2 if digit >= 0 else 1.0
	var left := tile * maxi(0, digit)
	var depth: float = centres.back().z - centres.front().z
	for ring in centres.size():
		var v: float = .05 + .9 * (centres[ring].z - centres.front().z) / depth
		if not colours.is_empty():
			surface.set_color(colours[ring])
		for side in range(sides + 1):
			var u := float(side) / sides
			var offset := radii[ring] * Vector2.from_angle(TAU * u)
			surface.set_uv(Vector2(left + tile * u, v))
			surface.add_vertex(centres[ring] + Vector3(offset.x, offset.y, 0))
			if side < sides and ring > 0:
				var b := start + ring * (sides + 1) + side
				var a := b - sides - 1
				for index in [a, b, a+1, a+1, b, b+1]:
					surface.add_index(index)
	var cap := start + centres.size() * (sides + 1)
	for end in 2:
		var ring := end * (centres.size() - 1)
		if not colours.is_empty():
			surface.set_color(colours[ring])
		surface.set_uv(Vector2(left + tile * .5, end))
		surface.add_vertex(centres[ring])
	for side in sides:
		var a := start + side
		var b := a + (centres.size() - 1) * (sides + 1)
		for index in [a, a+1, cap, b, cap+1, b+1]:
			surface.add_index(index)

func _part(parent: Node3D, label: String, surface: SurfaceTool, finish: Material) -> void:
	surface.generate_normals()
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = surface.commit()
	part.material_override = finish
	parent.add_child(part)

func _build_jaws(scales: Material, throat: Material) -> void:
	var upper := SurfaceTool.new()
	upper.begin(Mesh.PRIMITIVE_TRIANGLES)
	_loft(upper, [
		Vector3(0,.528,-.965), Vector3(0,.537,-.952), Vector3(0,.544,-.918),
		Vector3(0,.548,-.846), Vector3(0,.551,-.76), Vector3(0,.536,-.685), Vector3(0,.508,-.61)
	], [
		Vector2(.043,.011), Vector2(.078,.024), Vector2(.097,.034),
		Vector2(.109,.041), Vector2(.134,.066), Vector2(.144,.085), Vector2(.098,.071)
	], 20)
	_part(self, "UpperJaw", upper, scales)
	var lower := SurfaceTool.new()
	lower.begin(Mesh.PRIMITIVE_TRIANGLES)
	_loft(lower, [
		Vector3(0,.499,-.959), Vector3(0,.492,-.944), Vector3(0,.484,-.904),
		Vector3(0,.476,-.835), Vector3(0,.463,-.756), Vector3(0,.441,-.68),
		Vector3(0,.428,-.614), Vector3(0,.425,-.55)
	], [
		Vector2(.042,.009), Vector2(.073,.017), Vector2(.095,.024),
		Vector2(.106,.03), Vector2(.12,.037), Vector2(.124,.064),
		Vector2(.109,.065), Vector2(.085,.04)
	], 20)
	_part(self, "LowerJaw", lower, throat)

func _build_toes(foot: Node3D, side: float, finish: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var skin := Color("#645844")
	var horn := Color("#342e25")
	for digit in 5:
		var spread := side * (digit - 2)
		var length: float = [.057, .078, .094, .087, .062][digit]
		var root := Vector3(spread * .015, -.014, -.027)
		var reach := Vector3(spread * .018, 0, -length)
		_loft(surface, [
			root + reach + Vector3.DOWN * .034, root + reach * .91 + Vector3.DOWN * .024,
			root + reach * .75 + Vector3.DOWN * .015, root + reach * .62 + Vector3.DOWN * .014,
			root + reach * .36 + Vector3.DOWN * .018, root
		], [
			Vector2(.0015,.0015), Vector2(.004,.005), Vector2(.006,.006),
			Vector2(.009,.009), Vector2(.009,.009), Vector2(.007,.012)
		], 8, [horn, horn, horn, skin, skin, skin], digit)
	_part(foot, "ClawedToes", surface, finish)

func _build_tail(scales: ShaderMaterial) -> void:
	const RINGS := 22
	const SIDES := 16
	const TIP_RADIUS := .013
	const DROP := .285
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Roll the last ring into a hemispherical end. Keep the same sway
	# weight across the cap so turning never pulls the tip apart.
	for ring in range(RINGS + 2):
		var t := minf(1.0, float(ring) / RINGS)
		var cap_angle := PI * .25 if ring > RINGS else 0.0
		var radius := .145 * pow(1.0 - t, 1.2) + TIP_RADIUS * cos(cap_angle)
		var centre := Vector3(0, -DROP * sin(t * PI * .5), 1.23 * t + TIP_RADIUS * sin(cap_angle))
		var slope := -DROP * PI * .5 * cos(t * PI * .5) / 1.23
		var up := Vector3(0, 1, -slope).normalized()
		var tangent := Vector3(0, slope, 1).normalized()
		var taper := .174 * pow(1.0 - t, .2) / 1.23
		for side in range(SIDES + 1):
			var u := float(side) / SIDES
			var radial := Vector3.RIGHT * cos(TAU * u) + up * sin(TAU * u)
			surface.set_normal((radial + tangent * (taper + tan(cap_angle))).normalized())
			surface.set_uv(Vector2(u, .985 if ring > RINGS else .01 + .96 * t))
			surface.add_vertex(centre + radial * radius)
			if ring <= RINGS and side < SIDES:
				var a := ring * (SIDES + 1) + side
				var b := a + SIDES + 1
				for index in [a, b, a+1, a+1, b, b+1]:
					surface.add_index(index)
	var tip := (RINGS + 2) * (SIDES + 1)
	surface.set_normal(Vector3.BACK)
	surface.set_uv(Vector2(.5, 1))
	surface.add_vertex(Vector3(0, -DROP, 1.23 + TIP_RADIUS))
	surface.set_normal(Vector3.FORWARD)
	surface.set_uv(Vector2(.5, 0))
	surface.add_vertex(Vector3.ZERO)
	for side in SIDES:
		var end := (RINGS + 1) * (SIDES + 1) + side
		for index in [end, tip, end+1, side, side+1, tip+1]:
			surface.add_index(index)
	var tail := MeshInstance3D.new()
	tail.name = "TaperedTail"
	tail.mesh = surface.commit()
	tail.custom_aabb = tail.mesh.get_aabb().grow(.75)
	tail_skin = scales.duplicate() as ShaderMaterial
	tail_skin.set_shader_parameter("tail_sway",true)
	tail.material_override = tail_skin
	add_child(tail)
	tail.position = Vector3(0,.31,.37)

func _process(delta: float) -> void:
	var heading := global_rotation.y
	if not is_visible_in_tree():
		trailing_heading = heading
		return
	trailing_heading = lerp_angle(trailing_heading,heading,1.0-exp(-4.5*delta))
	var bend := clampf(angle_difference(heading,trailing_heading),-.95,.95)
	tail_skin.set_shader_parameter("turn_bend",bend)

func advance(distance: float) -> void:
	phase = fmod(phase + distance*7.4,TAU*4)
	for i in legs.size():
		var step := sin(phase+(PI if i in [1,2] else 0.0)) if distance > 0 else 0.0
		var lift := maxf(0.0,cos(phase+(PI if i in [1,2] else 0.0))) if distance > 0 else 0.0
		legs[i].rotation.x = step*.23
		legs[i].rotation.y = step*.16
		# Counter the hip pitch so all five toes land in the same plane.
		feet[i].rotation.x = -step*.23
		var ankle := legs[i].basis * feet[i].position
		legs[i].position.y = .05 - ankle.y + .045*lift
	tail_skin.set_shader_parameter("phase",phase*.5)
	tongue.visible = fmod(phase,TAU*2) < 1.7 and distance > 0
	update_lead(true)
