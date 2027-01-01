extends Node3D

var work_lights: Array[SpotLight3D] = []
var reflector_finish := StandardMaterial3D.new()
var panel: MeshInstance3D
var couplings := Node3D.new()
var equipment_case: Node3D
var hose_pack: Node3D
var fittings: Array[MeshInstance3D] = []
var closed_height := 0.0
var dispatch := Label3D.new()
var speed_needle: Node3D
var rev_needle: Node3D
var gauge_marks: StandardMaterial3D
var gauge_needles: StandardMaterial3D
var dispatch_screen: StandardMaterial3D
var lift := 0.0
var fitted_shutter: ShaderMaterial

func fit(model: Node3D) -> void:
	# The service steps sit below the fog lamps on both bumper corners.
	for pattern in ["Cab bumper foothold recess*", "Cab bumper step lip*", "Step tread ridge*"]:
		for part: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
			part.position += Vector3(0, -.66, -.055)
	var mirror_housing := StandardMaterial3D.new()
	mirror_housing.albedo_color = Color("#242628")
	mirror_housing.roughness = .76
	for pattern in ["Main mirror shell*", "Wide angle mirror shell*"]:
		for shell: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
			shell.material_override = mirror_housing
	var display: MeshInstance3D = model.find_child("Dispatch terminal display", true, false)
	var screen := display.get_aabb()
	display.add_child(dispatch)
	dispatch.position = screen.get_center()
	dispatch.position.z = screen.position.z - .002
	dispatch.rotation.y = PI
	dispatch.font_size = 48
	dispatch.pixel_size = .0007
	dispatch.modulate = Color("#122f37")
	dispatch.outline_size = 0
	dispatch.text = "711"
	speed_needle = model.find_child("Fire speed needle", true, false)
	panel = model.find_child("Roller shutter",true,false)
	var carrier := panel.get_parent()
	carrier.add_child(self)
	reflector_finish.albedo_color = Color("#e9edf0")
	reflector_finish.roughness = .23
	reflector_finish.emission = Color("#ffefd2")
	for reflector in model.find_children("Floodlight reflector*","MeshInstance3D",true,false):
		reflector.material_override = reflector_finish
	for lens: MeshInstance3D in model.find_children("Rear floodlight glazing*","MeshInstance3D",true,false):
		var lamp := SpotLight3D.new()
		carrier.add_child(lamp)
		lamp.position = lens.transform * lens.get_aabb().get_center() + Vector3.FORWARD*.04
		lamp.rotation_degrees.x = -35
		lamp.spot_angle = 40
		lamp.spot_range = 9
		lamp.light_energy = 3
		lamp.light_color = reflector_finish.emission
		lamp.hide()
		work_lights.append(lamp)
	var ribbed_glass := ShaderMaterial.new()
	ribbed_glass.shader = preload("res://environment/fire_lens_ribs.gdshader")
	for pattern in ["Rear indicator lens*", "Tail lamp*", "Reversing lens*"]:
		for lens: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
			lens.material_overlay = ribbed_glass
			lens.tree_entered.connect(func(): lens.material_overlay = ribbed_glass)
			lens.tree_exiting.connect(func(): lens.material_overlay = null)
	for blind: MeshInstance3D in model.find_children("Rear roller blind*", "MeshInstance3D", true, false):
		_fit_rear_reflector(blind)
		_fit_rear_pull_bar(blind)
	closed_height = -2.0*panel.get_aabb().position.y # The mesh origin is halfway up the closed blind.
	for part in carrier.get_children():
		if not part is MeshInstance3D: continue
		if absf(part.position.z-panel.position.z) > .56 or part.position.x > -1.14: continue
		if not (part.name.begins_with("Locker reflective") or part.name.begins_with("Shutter seam") or part.name.begins_with("Shutter lift") or part.name.begins_with("Shutter lock") or part.name.begins_with("Shutter keyway") or part.name.begins_with("Lift handle bracket")): continue
		part.set_meta("closed_y",part.position.y)
		fittings.append(part)
	panel.set_meta("closed_y",panel.position.y)
	_shape_side_lockers(carrier)
	_batch_shutter_seams(carrier)
	_fit_supply_hose()
	_fit_coupling_panel()
	equipment_case = make_equipment_case(self,Vector3(-1.106,1.66,panel.position.z-.65),.74)
	equipment_case.rotation.y = -PI*.5
	equipment_case.hide()

func _batch_shutter_seams(carrier: Node3D) -> void:
	var fixed: Array[MeshInstance3D] = []
	for child in carrier.get_children():
		var part := child as MeshInstance3D
		if part == null or not part.name.begins_with("Shutter seam") or not part.mesh is ArrayMesh:
			continue
		if part.mesh.get_surface_count() != 1 or part.mesh.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES \
				or part.get_child_count() != 0 or part.material_overlay != null:
			continue
		if not part in fittings and (fixed.is_empty() or part.get_active_material(0) == fixed[0].get_active_material(0)):
			fixed.append(part)
	if fixed.size() < 2:
		return
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(fixed[0].get_active_material(0))
	for part: MeshInstance3D in fixed:
		surface.append_from(part.mesh, 0, part.transform)
	var batch := MeshInstance3D.new()
	batch.name = "Fixed shutter seams"
	batch.mesh = surface.commit()
	carrier.add_child(batch)
	# A zero layer mask still sends transform changes for each hidden seam.
	# Only the fixed batch and the opening shutter need to follow the truck.
	for part: MeshInstance3D in fixed:
		part.layers = 0
		part.set_notify_transform(false)

func _fit_supply_hose() -> void:
	hose_pack = Node3D.new()
	hose_pack.name = "Secured supply hose"
	hose_pack.position = Vector3(-1.135, 1.76, panel.position.z)
	add_child(hose_pack)
	hose_pack.hide()
	var canvas := StandardMaterial3D.new()
	canvas.albedo_color = Color("#cba852")
	canvas.roughness = .91
	preload("res://art/surfaces/model_finish.gd").apply(canvas, "weave")
	canvas.uv2_scale = Vector3.ONE * 13.0
	var strap := StandardMaterial3D.new()
	strap.albedo_color = Color("#932f30")
	strap.roughness = .88
	preload("res://art/surfaces/model_finish.gd").apply(strap, "weave")
	var fastener := StandardMaterial3D.new()
	fastener.albedo_color = Color("#a2aab0")
	fastener.metallic = .72
	fastener.roughness = .38
	var coil := MeshInstance3D.new()
	coil.name = "Continuous wound hose"
	coil.mesh = _supply_hose_mesh()
	coil.material_override = canvas
	hose_pack.add_child(coil)
	_locker_trim(hose_pack, "Hose webbing restraint", Vector3(.012,.708,.040), Vector3(-.026,0,-.076), strap)
	for y in [-.355,.355]:
		_locker_trim(hose_pack, "Hose restraint anchor", Vector3(.035,.035,.065), Vector3(-.008,y,-.076), fastener)
	_locker_trim(hose_pack, "Hose restraint buckle", Vector3(.017,.039,.061), Vector3(-.035,.10,-.076), fastener)
	_locker_trim(hose_pack, "Folded webbing tail", Vector3(.008,.066,.029), Vector3(-.047,.07,-.076), strap)


func _supply_hose_mesh() -> ArrayMesh:
	const STEPS := 180
	const PROFILE_SIDES := 8
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for step in range(STEPS + 1):
		var fraction := float(step) / STEPS
		var angle := TAU * 4.65 * fraction + PI * .58
		var radial := Vector3(0, cos(angle), sin(angle))
		var center := radial * lerpf(.091, .329, fraction)
		for corner in PROFILE_SIDES:
			var profile_angle := TAU * corner / PROFILE_SIDES
			var x := cos(profile_angle)
			var r := sin(profile_angle)
			mesh.set_normal((Vector3.RIGHT * x / .017 + radial * r / .022).normalized())
			mesh.add_vertex(center + Vector3.RIGHT * x * .017 + radial * r * .022)
	for step in STEPS:
		for corner in PROFILE_SIDES:
			var a := step * PROFILE_SIDES + corner
			var b := a + PROFILE_SIDES
			var d := step * PROFILE_SIDES + (corner + 1) % PROFILE_SIDES
			var c := d + PROFILE_SIDES
			for index in [a,b,c,a,c,d]:
				mesh.add_index(index)
	return mesh.commit()

static func make_equipment_case(parent: Node3D, at: Vector3, size_factor := 1.0) -> Node3D:
	var case_root := Node3D.new()
	case_root.name = "Protected rescue equipment case"
	case_root.position = at
	case_root.scale = Vector3.ONE*size_factor
	parent.add_child(case_root)
	var shell := StandardMaterial3D.new()
	shell.albedo_color = Color("#a83b30")
	shell.roughness = .68
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color("#272a29")
	rubber.roughness = .94
	_locker_trim(case_root,"Equipment case shell",Vector3(.58,.24,.33),Vector3.ZERO,shell)
	_locker_trim(case_root,"Equipment case lid seal",Vector3(.584,.018,.334),
		Vector3(0,.039,0),rubber)
	var bumper := SphereMesh.new()
	bumper.radius = .043
	bumper.height = .086
	bumper.radial_segments = 12
	bumper.rings = 6
	bumper.material = rubber
	for x in [-.268,.268]:
		for z in [-.144,.144]:
			for y in [-.092,.092]:
				var cap := MeshInstance3D.new()
				cap.name = "Rounded rubber case corner"
				cap.mesh = bumper
				cap.position = Vector3(x,y,z)
				case_root.add_child(cap)
	for x in [-.19,.19]:
		_locker_trim(case_root,"Equipment case latch",Vector3(.047,.065,.028),
			Vector3(x,.033,.171),rubber)
	_locker_trim(case_root,"Equipment case handle",Vector3(.166,.031,.037),
		Vector3(0,-.023,.18),rubber)
	return case_root


func _fit_coupling_panel() -> void:
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color("#aeb6ba")
	steel.metallic = .73
	steel.roughness = .39
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("#282f33")
	add_child(couplings)
	couplings.hide()
	var center := Vector3(-1.139,2.24,panel.position.z)
	_locker_trim(couplings,"Hose coupling panel",Vector3(.028,.26,.61),center,dark)
	for outlet in [Vector2(-.19,.079),Vector2(.016,.052),Vector2(.192,.036)]:
		var at := center+Vector3(-.023,0,outlet.x)
		var rim := TorusMesh.new()
		rim.inner_radius = outlet.y*.62
		rim.outer_radius = outlet.y
		rim.rings = 20
		rim.ring_segments = 8
		rim.material = steel
		var collar := MeshInstance3D.new()
		collar.name = "Hose coupling collar"
		collar.mesh = rim
		collar.rotation.z = PI*.5
		collar.position = at
		couplings.add_child(collar)
		for edge in [-1,1]:
			_locker_trim(couplings,"Hose coupling lug",Vector3(.037,.038,.03),
				at+Vector3(0,0,edge*outlet.y*.91),steel)


func _shape_side_lockers(carrier: Node3D) -> void:
	# Longitudinal bay boundaries, measured in the model's local coordinates.
	var slat_edge := StandardMaterial3D.new()
	slat_edge.albedo_color = Color("#838a8c")
	slat_edge.metallic = .52
	slat_edge.roughness = .46
	var old_edges := PackedFloat32Array([.78, -.88, -2.09, -3.27])
	var new_edges := PackedFloat32Array([.78, -1.41, -2.66, -3.27])
	var seal := StandardMaterial3D.new()
	seal.albedo_color = Color("#282b2a")
	seal.roughness = .93
	for part in carrier.get_children():
		if not part is MeshInstance3D: continue
		var label := String(part.name)
		if not (label.begins_with("Locker ") or label.begins_with("Roller shutter") or label.begins_with("Shutter ") or label.begins_with("Lift handle bracket")): continue
		if label.begins_with("Shutter seam"):
			part.material_override = slat_edge
		var bounds: AABB = part.transform * part.get_aabb()
		var centre := bounds.get_center()
		var bay := 0 if centre.z > old_edges[1] else 1 if centre.z > old_edges[2] else 2
		var stretch := (new_edges[bay+1]-new_edges[bay]) / (old_edges[bay+1]-old_edges[bay])
		var moved: Transform3D = part.transform
		moved = moved.scaled(Vector3(1,1,stretch))
		moved.origin.z += new_edges[bay]-old_edges[bay]*stretch
		if bay == 2 and not label.begins_with("Locker reflective"):
			# Extend the rear shutter down to the sill, keeping its roof line fixed.
			moved = moved.scaled(Vector3(1,1.16,1))
			moved.origin.y -= 2.88*.16
		part.transform = moved
		if label.begins_with("Locker reflective"):
			fittings.erase(part)
			part.hide()
			part.set_notify_transform(false)
		elif label.begins_with("Roller shutter"):
			var shutter_bounds: AABB = moved * part.get_aabb()
			_fit_checker_band(carrier, shutter_bounds, part == panel)
			for edge in [shutter_bounds.position.z,shutter_bounds.end.z]:
				_locker_trim(carrier,"Fixed shutter rubber seal",
					Vector3(.020,shutter_bounds.size.y,.028),
					Vector3(signf(centre.x)*1.194,shutter_bounds.get_center().y,edge),seal)
		elif label.begins_with("Shutter lift handle") and absf(centre.x) > 1.14:
			var grip_bounds: AABB = moved * part.get_aabb()
			_locker_trim(part,"Shutter handle rubber grip",
				Vector3(.025,.036,grip_bounds.size.z*.70/absf(moved.basis.z.z)),
				Vector3(signf(centre.x)*.014,0,0),seal)

static func _locker_trim(parent: Node3D, label: String, size: Vector3, at: Vector3, finish: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = finish
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.position = at
	parent.add_child(part)


func _fit_checker_band(carrier: Node3D, bounds: AABB, retracts: bool) -> void:
	var band := MeshInstance3D.new()
	band.name = "Locker reflective checker band"
	var strip := BoxMesh.new()
	strip.size = Vector3(.006, .34, bounds.size.z - .015)
	band.mesh = strip
	band.position = bounds.get_center()
	band.position.x += signf(band.position.x) * (bounds.size.x * .5 + .004)
	band.position.y = 1.72
	var tape := ShaderMaterial.new()
	tape.shader = preload("res://environment/fire_checker.gdshader")
	tape.set_shader_parameter("offset_z", band.position.z)
	band.material_override = tape
	carrier.add_child(band, true)
	if retracts:
		band.set_meta("closed_y", band.position.y)
		fittings.append(band)

func _fit_rear_pull_bar(blind: MeshInstance3D) -> void:
	var bounds := blind.get_aabb()
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color("#c8ccce")
	steel.metallic = .82
	steel.roughness = .32
	var half_span := bounds.size.x * .39
	var base := Vector3(0, bounds.position.y + .09, bounds.position.z)
	var tube := CylinderMesh.new()
	tube.top_radius = .016
	tube.bottom_radius = .016
	tube.height = half_span * 2
	tube.rings = 0
	tube.material = steel
	var bar := MeshInstance3D.new()
	bar.name = "Rear shutter pull bar"
	bar.mesh = tube
	bar.rotation.z = PI / 2
	bar.position = base + Vector3.FORWARD * .06
	blind.add_child(bar)
	var bracket := BoxMesh.new()
	bracket.size = Vector3(.034,.055,.078)
	bracket.material = steel
	for side in [-1,1]:
		var foot := MeshInstance3D.new()
		foot.mesh = bracket
		foot.position = base + Vector3(side * half_span,0,-.03)
		blind.add_child(foot)

func _fit_rear_reflector(blind: MeshInstance3D) -> void:
	var bounds := blind.get_aabb()
	var reflector := MeshInstance3D.new()
	reflector.name = "Rear circular reflector"
	var lens := CylinderMesh.new()
	lens.top_radius = .042
	lens.bottom_radius = .045
	lens.height = .014
	lens.rings = 0
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color("#bb2024")
	finish.roughness = .25
	lens.material = finish
	reflector.mesh = lens
	reflector.rotation.x = -PI / 2
	var outside := signf(blind.position.x)
	reflector.position = Vector3(outside * (bounds.size.x * .5 + .045), bounds.position.y - .025, bounds.position.z - .008)
	blind.add_child(reflector)

func fit_instrument_lighting(model: Node3D, night: float) -> void:
	var graduation := model.find_child("Speed graduation", true, false) as MeshInstance3D
	var screen := model.find_child("Dispatch terminal display", true, false) as MeshInstance3D
	if not graduation or not screen or not speed_needle or not rev_needle:
		return
	gauge_marks = graduation.get_active_material(0).duplicate() as StandardMaterial3D
	gauge_marks.emission_enabled = true
	gauge_marks.emission = Color("#e7e9c9")
	for pattern in ["Speed graduation*", "Speed dial numeral*"]:
		for part: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
			part.material_override = gauge_marks
	gauge_needles = speed_needle.get_active_material(0).duplicate() as StandardMaterial3D
	gauge_needles.emission_enabled = true
	gauge_needles.emission = Color("#ff684b")
	speed_needle.material_override = gauge_needles
	var tach_pointer := rev_needle.get_node("Tachometer pointer blade") as MeshInstance3D
	tach_pointer.material_override = gauge_needles
	dispatch_screen = screen.get_active_material(0).duplicate() as StandardMaterial3D
	dispatch_screen.emission_enabled = true
	dispatch_screen.emission = Color("#8abdb8")
	screen.material_override = dispatch_screen
	update_instrument_lighting(night)

func update_instrument_lighting(night: float) -> void:
	if not dispatch_screen:
		return
	gauge_marks.emission_energy_multiplier = lerpf(.30,.62,night)
	gauge_needles.emission_energy_multiplier = lerpf(.02,.51,night)
	dispatch_screen.emission_energy_multiplier = lerpf(.06,.47,night)

func set_destination(destination: String) -> void:
	dispatch.text = "711" if destination.is_empty() else "711\n" + destination
	var width := ThemeDB.fallback_font.get_string_size(destination, HORIZONTAL_ALIGNMENT_LEFT, -1, dispatch.font_size).x
	dispatch.pixel_size = minf(.0007, .215 / maxf(1, width))

func set_road_speed(metres_per_second: float, engine_load: float) -> void:
	speed_needle.rotation.z = deg_to_rad(-135.0 + 270.0 * clampf(absf(metres_per_second) * 3.6 / 120.0, 0.0, 1.0))
	if is_instance_valid(rev_needle):
		var pace := absf(metres_per_second) * 3.6
		var lower := 0.0
		var rpm := 2200.0
		for upper: float in [18.0, 34.0, 52.0, 76.0, 110.0]:
			if pace <= upper:
				rpm = lerpf(650.0 if lower == 0.0 else 1100.0, 1950.0, inverse_lerp(lower, upper, pace))
				break
			lower = upper
		rev_needle.rotation.z = lerpf(-PI * .75, PI * .75, (rpm + 300.0 * engine_load) / 3000.0)


func advance(delta: float, opening: bool, reversing := false) -> void:
	var active := opening or reversing
	if reflector_finish.emission_enabled != active:
		reflector_finish.emission_enabled = active
		for lamp in work_lights: lamp.visible = active
	var next := move_toward(lift,closed_height-.055 if opening else 0.0,delta*1.6)
	if next == lift: return
	lift = next
	_sync_equipment()
	var centre := float(panel.get_meta("closed_y"))
	var top := centre + closed_height*.5
	panel.position.y = centre + lift*.5
	panel.scale.y = 1.0-lift/closed_height
	for part in fittings:
		part.position.y = float(part.get_meta("closed_y"))+lift
		part.visible = part.position.y < top


func set_fitted_shutter(material: ShaderMaterial) -> void:
	fitted_shutter = material
	_sync_equipment()


func _sync_equipment() -> void:
	if fitted_shutter:
		fitted_shutter.set_shader_parameter("lift", lift)
		# The recessed bay occludes the equipment as the blind rolls down.
		couplings.visible = lift > 0.0
		equipment_case.visible = lift > 0.0
		hose_pack.visible = lift > 0.0
	else:
		couplings.visible = lift > .45
		equipment_case.visible = lift > .65
		hose_pack.visible = lift > .38
