extends RefCounted
## Generic tractor and round baler. The vehicle faces local -Z.
## All positions are in metres. Steering and working parts have separate pivots.

const GREEN := Color("#57853b")
const ORANGE := Color("#c65b25")
const FRAME := Color("#343c36")
const STEEL := Color("#919c9a")
const RUBBER := Color("#25292a")
const GLASS := Color(.32, .51, .55, .38)

var tractor_lug: Mesh
var tyres := {}
var tyre_finish: StandardMaterial3D
var hub_mesh: Mesh
var hub_finish: StandardMaterial3D

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Tractor and round baler"
	var tractor: Node3D = yard._pivot(root, "Tractor", Vector3.ZERO)
	var baler: Node3D = yard._pivot(root, "Round baler", Vector3.ZERO)
	var chassis: MeshInstance3D = yard._box(tractor, "Cast chassis", Vector3(1.02,.36,3.8), Vector3(0,.70,-.06), FRAME)
	yard._round_lift_panel(chassis, .10)
	_add_cover(tractor, yard, preload("res://vehicles/baler_tractor_hood.glb"), Vector3(0,1.35,-1.30), Vector3.ONE, GREEN)
	# Bridge the 90 mm gap between the chassis top and bonnet underside.
	yard._box(tractor, "Bonnet cradle", Vector3(.80,.15,1.66), Vector3(0,.925,-1.26), FRAME)
	var grille: MeshInstance3D = yard._box(tractor, "Grille surround",
		Vector3(.88,.43,.075), Vector3(0,1.30,-2.208), FRAME)
	yard._round_lift_panel(grille, .033)
	yard._box(tractor, "Radiator screen", Vector3(.35,.34,.018), Vector3(0,1.30,-2.247), RUBBER)
	for row in 6:
		var slat: MeshInstance3D = yard._box(tractor, "Grille slat",
			Vector3(.36,.009,.032), Vector3(0,1.16+.056*row,-2.259), FRAME)
		slat.rotation.x = deg_to_rad(-26.0)
	_add_headlamps(tractor)
	var fender_scene := preload("res://vehicles/baler_tractor_rear_fender.glb").instantiate()
	var fender_mesh := (fender_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	fender_scene.free()
	for side in [-1, 1]:
		for i in 6:
			yard._box(tractor, "Bonnet cooling vent", Vector3(.012,.035,.15), Vector3(side*.512,1.32,-1.93+i*.20), FRAME)
		var guard: MeshInstance3D = yard._box(tractor, "Rear mudguard", Vector3(.49,.12,1.48), Vector3(side*.91,1.63,.88), GREEN)
		guard.mesh = fender_mesh
		yard._box(tractor, "Rear lamp", Vector3(.18,.13,.07), Vector3(side*.91,1.70,1.60), Color("#b83b27"))
	yard._cylinder(tractor, "Exhaust", .055, .95, Vector3(.40,2.01,-1.09), FRAME, Vector3.UP)
	yard._cylinder(tractor, "Exhaust silencer", .085, .35, Vector3(.40,1.84,-1.09), FRAME, Vector3.UP)
	yard._box(tractor, "Cab floor", Vector3(1.48,.13,1.66), Vector3(0,1.06,.47), FRAME)
	var roof: MeshInstance3D = yard._box(tractor, "Cab roof", Vector3(1.66,.15,1.83), Vector3(0,2.83,.47), GREEN)
	yard._round_lift_panel(roof, .07)
	var glass: StandardMaterial3D = yard.city._material(GLASS, .16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_BACK
	for side in [-1, 1]:
		for z in [-.32, 1.25]:
			yard._shaft(tractor, "Cab pillar", Vector3(side*.70,1.13,z), Vector3(side*.73,2.76,z), .045, GREEN)
		var side_glass: MeshInstance3D = yard._box(tractor, "Door glazing", Vector3(.016,1.50,1.49), Vector3(side*.716,1.95,.47), GLASS)
		side_glass.material_override = glass
		yard._box(tractor, "Door handle", Vector3(.07,.045,.18), Vector3(side*.75,1.60,.91), FRAME)
		yard._box(tractor, "Entry step", Vector3(.33,.06,.65), Vector3(side*.77,.70,.38), FRAME)
		yard._shaft(tractor, "Mirror arm", Vector3(side*.71,2.46,-.30), Vector3(side*.98,2.46,-.48), .025, FRAME)
		yard._box(tractor, "Mirror", Vector3(.08,.23,.15), Vector3(side*.98,2.46,-.48), FRAME)
	for z in [-.32, 1.25]:
		var pane: MeshInstance3D = yard._box(tractor, "Cab glazing", Vector3(1.38,1.52,.016), Vector3(0,1.95,z), GLASS)
		pane.material_override = glass
	yard._box(tractor, "Seat cushion", Vector3(.53,.14,.49), Vector3(0,1.45,.69), RUBBER)
	yard._box(tractor, "Seat back", Vector3(.53,.54,.12), Vector3(0,1.72,.92), RUBBER)
	yard._box(tractor, "Dashboard", Vector3(.82,.22,.24), Vector3(0,1.58,-.18), FRAME)
	var seat := Marker3D.new()
	seat.name = "Seat position"
	seat.position = Vector3(0,1.52,.68)
	tractor.add_child(seat)
	var boarding := Marker3D.new()
	boarding.name = "Boarding position"
	boarding.position = Vector3(-1.48,0,.40)
	tractor.add_child(boarding)
	var wheel: Node3D = yard._pivot(tractor, "Steering wheel", Vector3(0,1.84,-.02))
	wheel.rotation.x = .85
	var rim := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = .14
	torus.outer_radius = .18
	torus.rings = 32
	torus.ring_segments = 8
	rim.mesh = torus
	rim.rotation.x = PI / 2
	rim.material_override = yard.city._material(RUBBER)
	wheel.add_child(rim)
	for i in 3:
		var angle := TAU * i / 3.0
		yard._shaft(wheel, "Steering spoke", Vector3.ZERO, Vector3(cos(angle)*.15,sin(angle)*.15,0), .015, FRAME)
	yard._shaft(tractor, "Steering column", Vector3(0,1.48,-.22), wheel.position, .035, FRAME)
	var tread_scene := preload("res://vehicles/baler_tractor_tread.glb").instantiate()
	tractor_lug = (tread_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	tread_scene.free()
	tyre_finish = yard.city._material(RUBBER, .82)
	var hub_scene := preload("res://vehicles/baler_tractor_hub.glb").instantiate()
	hub_mesh = (hub_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	hub_scene.free()
	hub_finish = StandardMaterial3D.new()
	hub_finish.albedo_color = Color("#898d83")
	hub_finish.metallic = .68
	hub_finish.roughness = .45
	var front := Vector3(0,.49,-1.65)
	var rear := Vector3(0,.88,.88)
	yard._cylinder(tractor, "Front axle", .082, 1.54, front, FRAME, Vector3.RIGHT)
	yard._cylinder(tractor, "Differential", .17, .32, front, FRAME, Vector3.RIGHT)
	yard._cylinder(tractor, "Rear axle", .15, 1.82, rear, FRAME, Vector3.RIGHT)
	var knuckles: Array[Node3D] = []
	var wheels: Array[Node3D] = []
	for side in [-1, 1]:
		var knuckle: Node3D = yard._pivot(tractor, "Steering knuckle", front + Vector3.RIGHT*side*.77)
		knuckles.append(knuckle)
		wheels.append(_wheel(knuckle, yard, Vector3.ZERO, .49, .24, GREEN, side))
		wheels.append(_wheel(tractor, yard, rear + Vector3.RIGHT*side*.91, .88, .43, GREEN, side))
	# A-frame drawbar and guarded power take-off connect the implement to the tractor.
	for side in [-1, 1]:
		yard._beam(baler, "Drawbar rail", Vector3(side*.15,.54,1.93), Vector3(side*.76,.78,3.98), .14,.16, FRAME)
	yard._shaft(baler, "PTO guard", Vector3(0,.79,2.05), Vector3(0,.91,4.14), .085, Color("#cf9d32"))
	yard._cylinder(baler, "Hitch pin", .10, .23, Vector3(0,.56,1.98), STEEL, Vector3.UP)
	yard._box(baler, "Chamber frame", Vector3(2.12,.19,2.13), Vector3(0,.78,5.08), FRAME)
	_add_cover(baler, yard, preload("res://vehicles/round_baler_cover.glb"), Vector3(0,1.52,4.72), Vector3(1,1,.80), ORANGE)
	for side in [-1, 1]:
		yard._cylinder(baler, "Baler axle", .17, .38, Vector3(side*.97,.64,5.14), STEEL, Vector3.RIGHT)
		wheels.append(_wheel(baler, yard, Vector3(side*1.17,.64,5.14), .64, .32, ORANGE))
		for i in 5:
			yard._box(baler, "Vent louvre", Vector3(.025,.055,.55), Vector3(side*1.062,1.38+i*.12,4.75), FRAME)
		yard._cylinder(baler, "Drive cover boss", .19, .07, Vector3(side*1.08,1.18,4.55), STEEL, Vector3.RIGHT)
		yard._shaft(baler, "Hydraulic line", Vector3(side*.28,.83,2.08), Vector3(side*.43,1.02,4.14), .028, RUBBER)
	# Pickup reel rotates independently beneath the front of the chamber.
	var pickup: Node3D = yard._pivot(baler, "Pickup reel", Vector3(0,.48,3.88))
	yard._cylinder(pickup, "Pickup drum", .21, 1.86, Vector3.ZERO, STEEL, Vector3.RIGHT)
	var press_scene := preload("res://vehicles/baler_press_roller.glb").instantiate()
	var press_mesh := (press_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	press_scene.free()
	var press: MeshInstance3D = yard._box(baler, "Crop press roller", Vector3(1.66,.27,.27), Vector3(0,1.05,3.62), STEEL)
	press.mesh = press_mesh
	press.material_override = (baler.find_child("Baler axle", false, false) as MeshInstance3D).material_override
	# A private mesh keeps the 90 narrow fingers light without changing yard cylinders.
	var tine := CylinderMesh.new()
	tine.top_radius = .014
	tine.bottom_radius = .014
	tine.height = .14
	tine.rings = 0
	tine.radial_segments = 8
	tine.cap_bottom = false
	for i in 10:
		var angle := TAU * i / 10.0
		var radial := Vector3(0, cos(angle), sin(angle))
		yard._shaft(pickup, "Reel tine bar", radial*.26 + Vector3.LEFT*.94, radial*.26 + Vector3.RIGHT*.94, .025, FRAME)
		for j in 9:
			var at := radial*.27 + Vector3(-.84+j*.21,0,0)
			var finger: MeshInstance3D = yard._cylinder(pickup, "Spring tine", .014, .14,
				at + radial*.07, STEEL, radial)
			finger.mesh = tine
	for side in [-1, 1]:
		yard._box(baler, "Pickup end plate", Vector3(.10,.51,.65), Vector3(side*1.00,.49,3.88), ORANGE)
	# The rear door pivots at the top of the bale chamber.
	var gate: Node3D = yard._pivot(baler, "Rear gate hinge", Vector3(0,2.18,5.45))
	_add_cover(gate, yard, preload("res://vehicles/round_baler_cover.glb"), Vector3(0,-.63,.20), Vector3(.98,.77,.14), ORANGE)
	# The flat rear face is at .20 + .825 * .14. Stay below its rounded shoulder.
	const FACE := .3155
	for i in 4:
		yard._box(gate, "Rear reinforcing rib", Vector3(1.22,.035,.035), Vector3(0,-.96+i*.21,FACE+.016), FRAME)
	var reflector := preload("res://vehicles/baler_reflector.glb").instantiate()
	var plate := reflector.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var lens_finish: StandardMaterial3D = yard.city._material(Color("#ce1422"), .22)
	for side in [-1, 1]:
		var mount := Vector3(side*.72,-.91,FACE-.001)
		var backing := MeshInstance3D.new()
		backing.mesh = plate.mesh
		backing.material_override = yard.box_finishes[FRAME]
		backing.position = mount
		gate.add_child(backing)
		var lens := MeshInstance3D.new()
		lens.mesh = plate.mesh
		lens.material_override = lens_finish
		lens.scale = Vector3(.84,.84,.65)
		lens.position = mount + Vector3.BACK*.013
		gate.add_child(lens)
		yard._cylinder(baler, "Gate hinge pin", .095, .14, Vector3(side*1.05,2.18,5.45), STEEL, Vector3.RIGHT)
	reflector.free()
	for part in [tractor, baler, pickup, gate]:
		_batch_fixed(part)
	return {"tractor":tractor, "baler":baler, "boarding":boarding, "seat":seat, "wheel":wheel,
		"knuckles":knuckles, "wheels":wheels, "pickup":pickup, "gate":gate}

static var lens_normals: ImageTexture

static func _fluted_glass() -> ImageTexture:
	if lens_normals == null:
		# Fade the vertical glass ribs before the bezel. Mips smooth distant highlights.
		const SIZE := 128
		var image := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGB8)
		for y in SIZE:
			for x in SIZE:
				var uv := (Vector2(x, y) + Vector2(.5, .5)) / SIZE - Vector2(.5, .5)
				var slope := .16 * sin(uv.x * TAU * 20.0) * (1.0 - smoothstep(.34, .385, uv.length()))
				image.set_pixel(x, y, Color(.5 + slope, .5, .5 + sqrt(.25 - slope * slope)))
		image.generate_mipmaps()
		lens_normals = ImageTexture.create_from_image(image)
	return lens_normals

func _add_headlamps(tractor: Node3D) -> void:
	# Two sealed beams share one surface. Seat the rubber boots inside the grille.
	const SEGMENTS := 32
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1, 1]:
		var center := Vector3(side * .30, 1.33, -2.245)
		var base: int = 0 if side < 0 else 1 + SEGMENTS * 3
		surface.set_uv(Vector2(.5, .5))
		surface.set_color(Color("#fff9df"))
		surface.set_normal(Vector3.FORWARD)
		surface.add_vertex(center + Vector3.FORWARD * .049)
		for ring in 3:
			var radius: float = [.077, .091, .099][ring]
			var depth: float = [.034, .039, -.004][ring]
			for i in SEGMENTS:
				var radial := Vector3.RIGHT.rotated(Vector3.BACK, TAU * i / SEGMENTS)
				surface.set_uv(Vector2(.5, .5) + Vector2(radial.x, radial.y) * (radius / .2))
				surface.set_color([Color("#b9c9cf"), FRAME, RUBBER][ring])
				surface.set_normal(Vector3.FORWARD.lerp(radial, [.36, .55, .98][ring]).normalized())
				surface.add_vertex(center + radial * radius + Vector3.FORWARD * depth)
				var a: int = base + 1 + ring * SEGMENTS + i
				var b: int = base + 1 + ring * SEGMENTS + (i + 1) % SEGMENTS
				if ring == 0:
					surface.add_index(base)
					surface.add_index(a)
					surface.add_index(b)
				else:
					for index in [a - SEGMENTS, a, b, a - SEGMENTS, b, b - SEGMENTS]:
						surface.add_index(index)
	surface.generate_tangents()
	var lamps := MeshInstance3D.new()
	lamps.name = "Sealed beam pair"
	# The solid grille behind the lenses already casts the nose shadow.
	lamps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamps.mesh = surface.commit()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.normal_enabled = true
	finish.normal_texture = _fluted_glass()
	finish.normal_scale = .65
	finish.roughness = .24
	lamps.material_override = finish
	tractor.add_child(lamps)

func _add_cover(parent: Node3D, yard: Node3D, scene: PackedScene, at: Vector3, scale_value: Vector3, tint: Color) -> void:
	var source := scene.instantiate()
	var original := source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var cover := MeshInstance3D.new()
	cover.name = "Bob rounded enclosure"
	cover.mesh = original.mesh
	cover.material_override = yard.city._material(tint, .43)
	cover.position = at
	cover.scale = scale_value
	parent.add_child(cover)
	source.free()

func _wheel(parent: Node3D, yard: Node3D, at: Vector3, radius: float, width: float, rim_tint: Color, hub_side := 0) -> Node3D:
	var pivot: Node3D = yard._pivot(parent, "Rolling wheel", at)
	pivot.set_meta("radius", radius)
	var tyre: MeshInstance3D = yard._cylinder(pivot, "Tyre", radius*.94, width, Vector3.ZERO, RUBBER, Vector3.RIGHT)
	var key := Vector3(radius, width, absf(hub_side))
	if not tyres.has(key):
		tyres[key] = _treaded_tyre(tyre, radius, width, hub_side != 0)
	tyre.transform = Transform3D.IDENTITY
	tyre.mesh = tyres[key]
	tyre.material_override = tyre_finish
	# Keep tread detail in the colour pass and cast a continuous rolling silhouette.
	tyre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shadow: MeshInstance3D = yard._cylinder(pivot, "Tyre shadow", radius*.985, width, Vector3.ZERO, RUBBER, Vector3.RIGHT)
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	yard._cylinder(pivot, "Wheel rim", radius*.57, width+.025, Vector3.ZERO, rim_tint, Vector3.RIGHT)
	if hub_side:
		var hub := MeshInstance3D.new()
		hub.name = "Tractor hub"
		hub.mesh = hub_mesh
		hub.material_override = hub_finish
		hub.position.x = hub_side * (width + .025) * .5
		hub.rotation.y = PI if hub_side < 0 else 0.0
		hub.scale = Vector3.ONE * (radius / .49)
		hub.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pivot.add_child(hub)
	else:
		yard._cylinder(pivot, "Hub", radius*.22, width+.065, Vector3.ZERO, STEEL, Vector3.RIGHT)
	return pivot

func _treaded_tyre(casing: MeshInstance3D, radius: float, width: float, driven: bool) -> ArrayMesh:
	# Bake the casing and tread in pivot space once per axle, keeping the rim independent.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.append_from(casing.mesh, 0, casing.transform)
	var lug := tractor_lug
	var pose := Transform3D(Basis.from_scale(Vector3.ONE * radius), Vector3.ZERO)
	if not driven:
		var block := BoxMesh.new()
		block.size = Vector3(width*.88, radius*.10, radius*.23)
		lug = block
		pose = Transform3D(Basis.IDENTITY, Vector3.UP*radius*.95)
	var count := 16 if driven else 18
	for i in count:
		surface.append_from(lug, 0, pose.rotated(Vector3.RIGHT, TAU * i / count))
	return surface.commit()

func _batch_fixed(parent: Node3D) -> void:
	# Merge opaque, stationary parts by finish within each moving assembly.
	var groups := {}
	for child in parent.get_children():
		if not child is MeshInstance3D or child.get_child_count() != 0:
			continue
		var part := child as MeshInstance3D
		var finish := part.material_override as StandardMaterial3D
		if finish == null or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			continue
		if not groups.has(finish):
			groups[finish] = []
		groups[finish].append(part)
	for finish in groups:
		var parts: Array = groups[finish]
		if parts.size() < 2:
			continue
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part: MeshInstance3D in parts:
			for index in part.mesh.get_surface_count():
				surface.append_from(part.mesh, index, part.transform)
		var batch := MeshInstance3D.new()
		batch.name = "Fixed finish batch"
		batch.mesh = surface.commit()
		batch.material_override = finish
		parent.add_child(batch)
		for part: MeshInstance3D in parts:
			part.free()
