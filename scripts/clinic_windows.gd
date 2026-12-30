extends RefCounted

const TRIM := ["Clinic window sill",
		"Rear window reveal", "Rear window mullion", "Rear window drip cap", "Clinic side window surround"]

const Roofs := preload("res://environment/civic_roofs.gd")
# The western blocks share profiles in pairs, with different render finishes
# on the two plots. Keep the original cream finish in the town centre.
const RENDERS := [Vector3(.58,.68,.67), Vector3(.80,.64,.48), Vector3(.74,.53,.42)]
var fronts: Dictionary[int, ArrayMesh] = {}
var renders: Dictionary[int, ShaderMaterial] = {}

var deck: ArrayMesh
var plaster := ShaderMaterial.new()
var glass := ShaderMaterial.new()
var clinic_glass := ShaderMaterial.new()
var pane_shapes := {}
var exterior_finishes := {}
var screen := StandardMaterial3D.new()
var recess := BoxMesh.new()
var slat := BoxMesh.new()
var hood: Mesh
var coatings := {}
var pipe := CylinderMesh.new()
var handle := CylinderMesh.new()

func _init() -> void:
	plaster.shader = preload("res://environment/clinic_plaster.gdshader")
	glass.shader = preload("res://environment/clinic_windows.gdshader")
	clinic_glass.shader = glass.shader
	clinic_glass.set_shader_parameter("sealed_pane", true)
	screen.albedo_color = Color("#19262b")
	screen.roughness = .86
	recess.size = Vector3(1.13, .50, .012)
	recess.material = screen
	slat.size = Vector3(1.12, .016, .104)
	pipe.height = 9.10
	pipe.top_radius = .047
	pipe.bottom_radius = .047
	pipe.radial_segments = 12
	pipe.rings = 0
	handle.radial_segments = 12
	handle.rings = 0
	handle.height = .264
	handle.top_radius = .018
	handle.bottom_radius = .018

func set_night(value: float) -> void:
	glass.set_shader_parameter("night", value)
	clinic_glass.set_shader_parameter("night", value)

func install(home: Node3D) -> void:
	var sheet := home.find_child("Roof membrane", true, false) as MeshInstance3D
	if not deck:
		deck = Roofs.clinic_deck(home)
	sheet.mesh = deck
	sheet.transform = Transform3D.IDENTITY
	for part in Roofs.clinic_parts(home):
		part.free()
	_front(home)
	_group(home.find_children("Tactile paving rib*", "MeshInstance3D", true, false), "Clinic tactile paving")
	_group(home.find_children("Glazing safety marker*", "MeshInstance3D", true, false), "Clinic safety markers")
	# The four elevations have different pane dimensions and visibility bounds.
	var groups := {"Front": [], "Rear": [], "Left": [], "Right": []}
	groups.Front = home.find_children("Clinic window pane*", "MeshInstance3D", true, false)
	groups.Rear = home.find_children("Rear courtyard glazing*", "MeshInstance3D", true, false)
	for pane: MeshInstance3D in home.find_children("Clinic side window pane*", "MeshInstance3D", true, false):
		groups["Left" if pane.position.x < 0 else "Right"].append(pane)
	for side in groups:
		_group(groups[side], "Clinic windows " + side, clinic_glass)
	for title in TRIM:
		var pieces := home.find_children(title + "*", "MeshInstance3D", true, false)
		if title == "Rear window drip cap":
			_rear_hoods(home, pieces)
		elif title == "Clinic side window surround":
			var left := pieces.filter(func(p): return p.position.x < 0)
			var right := pieces.filter(func(p): return p.position.x > 0)
			_group(left, "Clinic trim left")
			_group(right, "Clinic trim right")
		else:
			_group(pieces, "Clinic trim " + title)
	_drainage(home)
	_service_entrance(home)

func _front(home: Node3D) -> void:
	var x := roundi(home.position.x)
	var profile := 1 if x < -400 else (2 if x < -250 else 0)
	var finish := plaster
	if x < 0:
		# Western streets start at -510 m, with plots 20 and 62 m into each block.
		var tint := (profile + (1 if posmod(x + 510, 90) == 62 else 0)) % RENDERS.size()
		if not renders.has(tint):
			var painted := plaster.duplicate() as ShaderMaterial
			painted.set_shader_parameter("render_tint", RENDERS[tint])
			renders[tint] = painted
		finish = renders[tint]
	home.find_child("Clinic facade", true, false).material_override = finish
	var frames := home.find_children("Clinic window surround*", "MeshInstance3D", true, false)
	if not fronts.has(profile):
		fronts[profile] = _solar_frames(frames, profile)
	var front := MeshInstance3D.new()
	front.name = "Clinic solar frames"
	front.mesh = fronts[profile]
	frames[0].get_parent().add_child(front)
	for part in frames + home.find_children("Clinic window mullion*", "MeshInstance3D", true, false):
		part.free()

func _solar_frames(frames: Array, profile: int) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.metallic = .28
	finish.roughness = .42
	surface.set_material(finish)
	var cube := BoxMesh.new().surface_get_arrays(0)
	var frame := Color("#365754")
	var blade: Color = [Color("#78a49e"), Color("#c1ab89"), Color("#7d92a1")][profile]
	for part: MeshInstance3D in frames:
		var at := part.position
		_profile_box(surface, cube, at, part.get_aabb().size, frame)
		var offset := signf(at.x) * (.36 if profile == 1 else (-.36 if profile == 2 else 0.0))
		_profile_box(surface, cube, at + Vector3(offset,0,.098), Vector3(.051,1.18,.043), frame)
		if at.y < 2.0:
			continue
		# Two cheek plates support the projecting shade above the glazing.
		var count := 1 + profile
		var depth := .34 + .07 * profile
		for side in [-1, 1]:
			_profile_box(surface, cube, at + Vector3(side*.925,.51,.04+depth*.5),
					Vector3(.04,.31,depth), frame)
		for index in count:
			var pitch := depth / count
			var center := Vector3(0,.605-index*.045,.04+pitch*(index+.5))
			_profile_box(surface, cube, at + center, Vector3(1.84,.038,pitch+.01), blade, .24)
	surface.index()
	return surface.commit()

func _profile_box(surface: SurfaceTool, cube: Array, at: Vector3, size: Vector3, color: Color, tilt := 0.0) -> void:
	var rotation := Basis(Vector3.RIGHT, tilt)
	surface.set_color(color)
	for index: int in cube[Mesh.ARRAY_INDEX]:
		surface.set_normal(rotation * cube[Mesh.ARRAY_NORMAL][index])
		surface.add_vertex(at + rotation * (cube[Mesh.ARRAY_VERTEX][index] * size))

func _rear_hoods(home: Node3D, caps: Array) -> void:
	if not hood:
		var source := preload("res://environment/clinic_hood.glb").instantiate()
		hood = source.find_children("*", "MeshInstance3D", true, false)[0].mesh
		source.free()
	# Keep the rear flashing against the wall at every projection depth.
	var bay := posmod(roundi(home.position.x), 5)
	for cap: MeshInstance3D in caps:
		cap.mesh = hood
		var deep := (absf(cap.position.x) < 3.0) == (bay % 2 == 0)
		cap.scale.z = 1.0 + (.38 if deep else .0) + .05 * bay
		cap.position.z = -6.35 - .085 * cap.scale.z
	var shelter := MeshInstance3D.new()
	shelter.mesh = hood
	caps[0].get_parent().add_child(shelter)
	shelter.scale = Vector3(1.28, 1.4, 2.4)
	shelter.position = Vector3(0, 2.64, -6.35 - .085 * shelter.scale.z)
	caps.append(shelter)
	# Powder-coated hoods follow the local clinic trim palette.
	var tone: Color = [Color("#486063"), Color("#576675"), Color("#497476"), Color("#6a645c"), Color("#3d6268")][bay]
	if not coatings.has(tone):
		var paint := StandardMaterial3D.new()
		paint.albedo_color = tone
		paint.metallic = .28
		paint.roughness = .42
		coatings[tone] = paint
	_group(caps, "Clinic trim Rear window drip cap", coatings[tone])

func _drainage(home: Node3D) -> void:
	var brackets := []
	var pipes := []
	for piece: MeshInstance3D in home.find_children("Rear downpipe*", "MeshInstance3D", true, false):
		# The continuous sills end 6.26 m from the centreline.
		piece.position.x = signf(piece.position.x) * 6.43
		if "bracket" in piece.name:
			piece.position.z = -6.415
			brackets.append(piece)
		else:
			if not pipe.material: pipe.material = piece.get_active_material(0)
			piece.mesh = pipe
			pipes.append(piece)
	_group(pipes, "Clinic downpipes")
	_group(brackets, "Clinic pipe brackets")
	_group(home.find_children("Rear continuous stone sill*", "MeshInstance3D", true, false), "Clinic sill courses")

func _service_entrance(home: Node3D) -> void:
	var screens := []
	var frames := home.find_children("Service ventilation frame*", "MeshInstance3D", true, false)
	for frame: MeshInstance3D in frames:
		var inset := MeshInstance3D.new()
		inset.mesh = recess
		frame.get_parent().add_child(inset)
		inset.position = frame.position + Vector3(0, 0, -.061)
		screens.append(inset)
	_group(screens, "Clinic vent recesses")
	_group(frames, "Clinic vent surrounds")
	var blades := home.find_children("Service ventilation blade*", "MeshInstance3D", true, false)
	for blade: MeshInstance3D in blades:
		# Pitch the exposed edge down and overlap the backing at the upper edge.
		blade.rotation.x = deg_to_rad(-38)
		if not slat.material:
			slat.material = blade.get_active_material(0)
		blade.mesh = slat
		blade.position.z = -6.486
	_group(blades, "Clinic rain louvres")

	var pulls := home.find_children("Service door pull*", "MeshInstance3D", true, false)
	var hardware := []
	for grip: MeshInstance3D in pulls:
		grip.position.z = -6.647
		if not handle.material:
			handle.material = grip.get_active_material(0)
		grip.mesh = handle
		hardware.append(grip)
		for side in [-1, 1]:
			var foot := MeshInstance3D.new()
			foot.mesh = grip.mesh
			grip.get_parent().add_child(foot)
			foot.position = Vector3(grip.position.x, grip.position.y + side * .107, -6.604)
			foot.rotation.x = PI * .5
			foot.scale.y = .34
			hardware.append(foot)
	_group(hardware, "Clinic service handles")
	for part in ["Service door leaf", "Service door kick plate"]:
		_group(home.find_children(part + "*", "MeshInstance3D", true, false), "Clinic " + part.to_lower())


func _group(panes: Array, label: String, finish: Material = null) -> void:
	if panes.is_empty():
		return
	var first: MeshInstance3D = panes[0]
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	if finish == clinic_glass:
		# Thin individual bevels are replaced by the glazing seal in the shader.
		var bounds := first.get_aabb()
		if not pane_shapes.has(bounds):
			var shape := BoxMesh.new()
			shape.size = bounds.size
			pane_shapes[bounds] = shape
		batch.mesh = pane_shapes[bounds]
	else:
		batch.mesh = first.mesh
		# Preserve imported mesh LODs. These closed profiles show only the outside.
		if finish == null and (label.begins_with("Clinic trim ") or label == "Clinic sill courses"):
			var source := first.mesh.surface_get_material(0) as StandardMaterial3D
			if not exterior_finishes.has(source):
				var exterior := source.duplicate() as StandardMaterial3D
				exterior.cull_mode = BaseMaterial3D.CULL_BACK
				exterior_finishes[source] = exterior
			finish = exterior_finishes[source]
	batch.instance_count = panes.size()
	var windows := MultiMeshInstance3D.new()
	windows.name = label
	windows.multimesh = batch
	windows.material_override = finish
	first.get_parent().add_child(windows)
	for index in panes.size():
		var pane: MeshInstance3D = panes[index]
		batch.set_instance_transform(index, pane.transform)
		pane.free()
