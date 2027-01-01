extends Node3D
## Deliberate, surveyed infill. Dimensions in metres; local +Z is the entrance.
## Source references and placement evidence: docs/model-reviews/city-infill-20261216/.
const Winter := preload("res://environment/winter_facade_lights.gd")
const FINISH := preload("res://art/surfaces/model_finish.gd")
const SITES := [
	{"id": "western_courtyard_homes", "at": Vector3(-320, -.2, -76), "kind": "courtyard", "front": -59.2},
	{"id": "western_reading_garden", "at": Vector3(-389, -.2, -24), "kind": "gap_garden", "front": -7.6, "approach_x": 2.5},
	{"id": "western_herb_garden", "at": Vector3(-479, -.2, -24), "kind": "gap_garden", "front": -7.6, "approach_x": 2.5},
	{"id": "north_cream", "at": Vector3(-140, -.2, -72), "kind": "home", "floors": 3, "paint": "#d8d6bd", "shop": "Bean There", "front": -55.6},
	{"id": "north_clay", "at": Vector3(-105, -.2, -72), "kind": "home", "floors": 4, "paint": "#c78c72", "shop": "Petal Power", "front": -55.6},
	{"id": "west_workshop", "at": Vector3(-200, -.2, -24), "kind": "home", "floors": 3, "paint": "#aebdb6", "shop": "Spoke & Joke", "front": -7.6},
	{"id": "west_rain", "at": Vector3(-290, -.2, -24), "kind": "rain", "front": -7.6},
	{"id": "north_pavilion", "at": Vector3(-75, -.2, -72), "kind": "pavilion", "front": -55.6},
	{"id": "Venue", "at": Vector3(-117.5, -.2, -64.8), "kind": "salon", "paint": "#b56140", "front": -55.6, "approach_x": 3.24},
]
var lots: Array[Node3D] = []
var courtyard_walls: Array[AABB] = []
var plaster_cores: Dictionary[Node3D, Array] = {}
var signs: Array[Label3D] = []
var glass: StandardMaterial3D
var screen := ShaderMaterial.new()
var apartment_glass := ShaderMaterial.new()
var arcade_glass := ShaderMaterial.new()
var salon_paving := ShaderMaterial.new()
var salon_steps := ShaderMaterial.new()
var salon_lamps: StandardMaterial3D
var salon_lamp_energy: float
var panes: Array[ArrayMesh] = []
var bike_tube := CylinderMesh.new()
var rendered_night := -1.0

class Lot extends Node3D:
	var surfaces := {}
	var prepared_shapes: Dictionary = {}
	var unit_box := BoxMesh.new()
	var buildings: Array[AABB] = []
	var props: Array[AABB] = []
	var paths: Array[Rect2] = []
	var decks: Array[Rect2] = []
	var semantic_parts := {}

	func add(finish: Material, shape: Mesh, at: Transform3D, semantic: String) -> void:
		if not surfaces.has(finish):
			var builder := SurfaceTool.new()
			builder.begin(Mesh.PRIMITIVE_TRIANGLES)
			builder.set_material(finish)
			surfaces[finish] = builder
		surfaces[finish].append_from(_indexed_shape(shape), 0, at)
		semantic_parts[semantic] = int(semantic_parts.get(semantic, 0)) + 1

	func _indexed_shape(shape: Mesh) -> Mesh:
		# Mixing indexed primitives with unindexed triangles omits the latter from
		# SurfaceTool's final index array. Prepare each immutable input once per lot.
		if prepared_shapes.has(shape): return prepared_shapes[shape]
		var arrays: Array = shape.surface_get_arrays(0)
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var prepared: Mesh = shape
		if indices.is_empty():
			assert(arrays[Mesh.ARRAY_VERTEX].size() % 3 == 0, "Infill inputs must contain complete triangles")
			arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(range(arrays[Mesh.ARRAY_VERTEX].size()))
			var indexed := ArrayMesh.new()
			indexed.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			indexed.surface_set_material(0, shape.surface_get_material(0))
			prepared = indexed
		prepared_shapes[shape] = prepared
		return prepared

	func box(finish: Material, at: Vector3, size: Vector3, semantic: String, angle := 0.0) -> void:
		add(finish, unit_box, Transform3D(Basis(Vector3.UP, angle).scaled_local(size), at), semantic)

	func obstacle(at: Vector3, size: Vector3, structure := false) -> void:
		var bounds := AABB(at - size * .5, size)
		bounds = bounds.expand(Vector3(bounds.position.x, -2, bounds.position.z))
		if structure: buildings.append(bounds)
		else: props.append(bounds)

	func finish() -> void:
		for material: Material in surfaces:
			var visual := MeshInstance3D.new()
			visual.name = "Infill " + material.resource_name
			visual.mesh = surfaces[material].commit()
			add_child(visual)
		surfaces.clear()
		prepared_shapes.clear()
		set_meta("semantic_parts", semantic_parts)

func material(label: String, color: String, roughness := .85, texture := "mineral") -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.resource_name = label
	result.albedo_color = Color(color)
	result.roughness = roughness
	if not texture.is_empty(): FINISH.apply(result, texture)
	return result

func _prepare_panes() -> void:
	if not panes.is_empty(): return
	apartment_glass.resource_name = "apartment panes"
	apartment_glass.shader = preload("res://environment/infill_pane.gdshader")
	for state in [Vector2(0, 1), Vector2(.27, 0), Vector2(.12, .85), Vector2(.05, 0), Vector2(.48, .55), Vector2(-1, 1)]:
		var arrays := QuadMesh.new().surface_get_arrays(0)
		arrays[Mesh.ARRAY_TEX_UV2] = PackedVector2Array([state, state, state, state])
		var pane := ArrayMesh.new()
		pane.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		panes.append(pane)

func build_quay_glazing(restaurant: Node3D) -> void:
	_prepare_panes()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# The opaque surrounds back the panes. Keep the third bay unlit.
	var states := [2, 0, 1, 4, 0, 2, 4]
	var west := Basis(Vector3.UP, -PI * .5).scaled_local(Vector3(1.60, 2.36, 1))
	for bay in states.size():
		var center := Vector3(-5.245, 4.84, (bay - 3) * 2.02)
		surface.append_from(panes[states[bay]], 0, Transform3D(west, center))
	_quay_windows(restaurant, surface, "Upper restaurant glazing")

func build_service_glazing(rear: Node3D, glass: Array) -> void:
	_prepare_panes()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in glass.size():
		surface.append_from(panes[i % 5], 0, glass[i])
	_quay_windows(rear, surface, "Service glazing")

func _quay_windows(restaurant: Node3D, surface: SurfaceTool, title: String) -> void:
	var windows := MeshInstance3D.new()
	windows.name = title
	windows.mesh = surface.commit()
	windows.material_override = apartment_glass
	windows.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	restaurant.add_child(windows)

func build_arcade_windows(arcade: Node3D, frame: Material) -> void:
	_prepare_panes()
	arcade_glass.resource_name = "arcade glass"
	arcade_glass.shader = preload("res://environment/arcade_glass.gdshader")
	arcade_glass.set_shader_parameter("display_art", preload("res://environment/arcade_display.svg"))
	var strip := QuadMesh.new()
	strip.size = Vector2.ONE
	var facade := Lot.new()
	facade.name = "Arcade windows"
	arcade.add_child(facade)
	frame.resource_name = "arcade frames"
	for i in 5:
		var x := (i - 2) * 4.5
		# Stop below the parapet and leave the centre entrance free.
		_arcade_bay(facade, strip, frame, Vector3(x, 5.19, 5.55), Vector2(4.05, 2.10), 1 + i % 4)
		_arcade_bay(facade, strip, frame, Vector3(x, 5.28, -8.95), Vector2(3.35, 1.48), 1 + (i + 2) % 4, Basis(Vector3.UP, PI))
		if i != 2:
			_arcade_bay(facade, strip, frame, Vector3(x, 1.53, 5.59), Vector2(4.2, 2.52), 0)
	# Keep the lower lights above the display shelves and clear of the corner pipes.
	for side in [-1, 1]:
		var outward := Basis(Vector3.UP, side * PI * .5)
		for i in 3:
			var z := -6.2 + i * 4.5
			_arcade_bay(facade, strip, frame, Vector3(side * 12.05, 5.19, z),
					Vector2(3.35, 2.10), 1 + (i + side + 1) % 4, outward)
			_arcade_bay(facade, strip, frame, Vector3(side * 12.055, 2.45, z),
					Vector2(3.35, .92), 1 + (i + side + 3) % 4, outward)
	facade.finish()
	# The continuous brick shell behind the shallow windows casts the building shadow.
	for part: MeshInstance3D in facade.get_children():
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _arcade_bay(facade: Lot, strip: QuadMesh, frame: Material, center: Vector3, size: Vector2, state: int, facing := Basis.IDENTITY) -> void:
	var opening := size - Vector2(.16, .16)
	# Keep the opaque wall behind the glass. Only draw the exposed frame strips.
	var front := center + facing.z * .06
	for end in [-1, 1]:
		var jamb := facing * Basis(Vector3.UP, end * PI * .5)
		var rail := facing * Basis(Vector3.RIGHT, -end * PI * .5)
		var middle := front - facing.z * .055
		facade.add(frame, strip, Transform3D(jamb.scaled_local(Vector3(.11, size.y, 1)),
				middle + facing.x * end * size.x * .5), "jamb return")
		facade.add(frame, strip, Transform3D(rail.scaled_local(Vector3(size.x, .11, 1)),
				middle + Vector3.UP * end * size.y * .5), "rail return")
		facade.add(frame, strip, Transform3D(facing.scaled_local(Vector3(size.x, .08, 1)),
				front + Vector3.UP * end * (size.y - .08) * .5), "bay rail")
		facade.add(frame, strip, Transform3D(facing.scaled_local(Vector3(.08, opening.y, 1)),
				front + facing.x * end * (size.x - .08) * .5), "bay jamb")
	facade.add(arcade_glass, panes[state], Transform3D(facing.scaled_local(Vector3(opening.x, opening.y, 1)),
			front), "bay glass")
	for bar in [-1, 0, 1]:
		facade.add(frame, strip, Transform3D(facing.scaled_local(Vector3(.066, opening.y, 1)),
				front + facing * Vector3(bar * opening.x * .25, 0, .01)), "bay mullion")

# One six-by-four tile repeat. Preserve the box tangents on the upper face
# and sample a flat patch on the cut edges, soffits and ridge.
func _row_roof_part(size: Vector3, tiled: bool) -> ArrayMesh:
	var box := BoxMesh.new()
	box.size = size
	if not tiled:
		box.subdivide_depth = 2
	var arrays := box.surface_get_arrays(0)
	# Bend the two outer strips of the ridge over the slopes. The central
	# strip stays level. Keep the end faces vertical and the X tangents intact.
	if not tiled:
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for index in points.size():
			var z := points[index].z
			points[index].y -= maxf(absf(z) - size.z / 6.0, 0.0) * tan(.42)
			if absf(normals[index].y) > .99:
				normals[index] = normals[index].rotated(Vector3.RIGHT, signf(z) * (.42 if absf(z) > size.z / 4.0 else .12))
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_NORMAL] = normals
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	for index in uv.size():
		var vertex: Vector3 = arrays[Mesh.ARRAY_VERTEX][index]
		if tiled and arrays[Mesh.ARRAY_NORMAL][index].y > .99:
			uv[index] = Vector2(.5 - vertex.x / size.x, .5 - vertex.z / size.z) * Vector2(15, 3)
		else:
			uv[index] = Vector2(1.0 / 24.0, .125)
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result

# Every rear face lies inside the wall or the underlying frame. Reuse the
# other five faces for all four facade directions, with local +Z outward.
func _row_trim_shape() -> ArrayMesh:
	var arrays := BoxMesh.new().surface_get_arrays(0)
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var exposed := PackedInt32Array()
	for index in arrays[Mesh.ARRAY_INDEX]:
		if normals[index].z > -.99:
			exposed.append(index)
	arrays[Mesh.ARRAY_INDEX] = exposed
	# Drop unreferenced rear vertices once, before copying this profile to every facade.
	var profile := SurfaceTool.new()
	profile.create_from_arrays(arrays)
	profile.deindex()
	profile.index()
	return profile.commit()

func _downpipe(path: Array[Vector2]) -> ArrayMesh:
	# Each point gives height and offset from the wall. Both ends are buried.
	var tube := CylinderMesh.new()
	tube.radial_segments = 8
	tube.rings = path.size() - 2
	tube.top_radius = .045
	tube.bottom_radius = .045
	tube.height = path.size() - 1
	tube.cap_top = false
	tube.cap_bottom = false
	var arrays := tube.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in vertices.size():
		var point: Vector2 = path[roundi(vertices[i].y + tube.height * .5)]
		vertices[i].y = point.x
		vertices[i].z += point.y
	arrays[Mesh.ARRAY_VERTEX] = vertices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

func build_townhouse_details(centers: PackedVector3Array) -> void:
	_prepare_panes()
	var row := Lot.new()
	row.name = "Townhouse details"
	add_child(row)
	var profile := _row_trim_shape()
	var trim := material("ivory trim", "#e5e1d7", .72, "")
	var metal := material("painted metal", "#334b48", .46, "")
	var clay := material("clay roofs", "#ffffff", .82, "")
	clay.albedo_texture = preload("res://art/surfaces/townhouse_clay.png")
	clay.normal_enabled = true
	clay.normal_texture = preload("res://art/surfaces/townhouse_clay_normal.png")
	clay.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var masonry := ShaderMaterial.new()
	masonry.resource_name = "chimney brick"
	masonry.shader = preload("res://environment/library_brick.gdshader")
	masonry.set_shader_parameter("clay", Color("#824939"))
	masonry.set_shader_parameter("mortar", Color("#a08b77"))
	masonry.set_shader_parameter("mortar_recess", .0012)
	var pipe := _downpipe([Vector2(-.17, 0), Vector2(4.29, 0), Vector2(4.51, .12), Vector2(4.81, .12)])
	var collar := CylinderMesh.new()
	collar.radial_segments = 8
	collar.rings = 0
	collar.top_radius = .049
	collar.bottom_radius = .049
	collar.height = .055
	var middle := (centers[0] + centers[-1]) * .5
	var width := centers[-1].x - centers[0].x + 5.55
	var roof := _row_roof_part(Vector3(width, .24, 4), true)
	for side in [-1, 1]:
		var slope := Basis(Vector3.UP, PI if side > 0 else 0.0) * Basis(Vector3.RIGHT, -.42)
		row.add(clay, roof, Transform3D(slope, middle+Vector3(0, 5.65, side*1.83)), "roof slope")
		row.box(metal, middle+Vector3(0, 4.81, side*3.71), Vector3(width, .11, .13), "gutter")
	# Cover the gap under the cut slope ends. Project beyond both fascia faces
	# to avoid coplanar clay end caps at the ridge.
	var ridge := _row_roof_part(Vector3(width + .012, .18, .30), false)
	row.add(clay, ridge, Transform3D(Basis.IDENTITY, middle + Vector3.UP * 6.525), "ridge")
	# The continuous plinth sits behind the projecting door casings on both sides.
	row.box(masonry, middle + Vector3.UP * .15, Vector3(width - .18, .54, 7.07), "brick plinth")
	for i in centers.size():
		var p := centers[i]
		# Street canopies fall away from the wall. Keep the yard address plates clear.
		var pitch := Basis(Vector3.RIGHT, -.08)
		row.add(metal, row.unit_box, Transform3D(pitch.scaled_local(Vector3(1.54, .075, .92)),
				p + Vector3(0, 2.45, -3.94)), "entrance canopy")
		row.box(metal, p + Vector3(0, 2.39, -4.40), Vector3(1.56, .13, .035), "canopy drip edge")
		for side in [-1, 1]:
			var foot := p + Vector3(.61 * side, 2.08, -3.49)
			var tip := p + Vector3(.61 * side, 2.41, -4.19)
			var brace := Basis(Quaternion(Vector3.UP, foot.direction_to(tip)))
			row.add(metal, row.unit_box, Transform3D(brace.scaled_local(Vector3(.045, foot.distance_to(tip), .045)),
					(foot + tip) * .5), "canopy bracket")
		var stack := p + Vector3(1.6, 6.1, -.9)
		row.box(masonry, stack, Vector3(.64, 1.7, .68), "chimney")
		row.box(metal, stack+Vector3.UP*.86, Vector3(.74, .10, .78), "chimney cap")
		for face in [-1, 1]:
			var yaw := 0.0 if face > 0 else PI
			var door := p + Vector3(0, .91, face*3.55)
			var facing := Basis(Vector3.UP, yaw)
			row.add(trim, profile, Transform3D(facing.scaled_local(Vector3(1.10, 2.26, .12)), door), "door casing")
			row.add(metal, profile, Transform3D(facing.scaled_local(Vector3(.94, 2.1, .10)),
					door + facing.z * .06), "entrance")
			var spindle := door + facing * Vector3(.37, .09, .13)
			row.add(trim, profile, Transform3D(facing.scaled_local(Vector3(.05, .16, .055)), spindle), "lever plate")
			row.box(trim, spindle + facing * Vector3(-.052, .045, .04), Vector3(.14, .027, .035), "door lever", yaw)
			row.add(trim, profile, Transform3D(facing.scaled_local(Vector3(.29, .062, .018)),
					door + facing * Vector3(0, -.09, .115)), "letter plate")
			if i % 2 == 0:
				row.add(trim, profile, Transform3D(facing.scaled_local(Vector3(.032, .48, .023)),
						door + facing * Vector3(0, .61, .12)), "door glazing bar")
			row.add(apartment_glass, panes[0], Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(.68, .47, 1)),
					door+Vector3(0, .61, face*.115)), "door pane")
			if i > 0:
				var drain := p + Vector3(-2.70, 0, face*3.59)
				row.add(metal, pipe, Transform3D(facing, drain), "downpipe")
				for height: float in [.74, 3.92]:
					var anchor := drain + Vector3.UP*height
					row.add(metal, collar, Transform3D(Basis.IDENTITY, anchor), "pipe collar")
					row.box(metal, anchor - Vector3.BACK*face*.065, Vector3(.038, .038, .07), "pipe support")
			for x in [-1.5, 1.4]:
				for y in [1.3, 3.65]:
					_row_window(row, profile, trim, p+Vector3(x, y, face*3.54), yaw, 1.45, i)
		if i == 0 or i == centers.size()-1:
			var end := -1.0 if i == 0 else 1.0
			for y in [1.3, 3.65]:
				for z in [-1.75, 1.75]:
					_row_window(row, profile, trim, p+Vector3(end*2.69, y, z), end*PI*.5, 1.22, i)
	row.finish()

func _row_window(row: Lot, profile: Mesh, trim: Material, center: Vector3, yaw: float, width: float, house: int) -> void:
	var rotation := Basis(Vector3.UP, yaw)
	var outward := rotation.z
	row.add(trim, profile, Transform3D(rotation.scaled_local(Vector3(width, 1.46, .10)), center), "frame")
	var state := 1 + posmod(house + roundi(center.x + center.y + center.z), 4)
	row.add(apartment_glass, panes[state], Transform3D(rotation.scaled_local(Vector3(width-.24, 1.22, 1)),
			center + outward*.054), "window pane")
	row.add(trim, profile, Transform3D(rotation.scaled_local(Vector3(.045, 1.23, .046)), center + outward*.07), "mullion")
	row.add(trim, profile, Transform3D(rotation.scaled_local(Vector3(width+.10, .09, .24)),
			center + outward*.03 - Vector3.UP*.72), "sill")

# Opaque, unmasked finishes already have complete UVs on these meshes.
# Use the grain directly instead of sampling another layer and a white mask.
func _use_mesh_maps(finish: StandardMaterial3D) -> void:
	finish.uv2_triplanar = false
	finish.albedo_texture = finish.detail_albedo
	finish.normal_texture = finish.detail_normal
	finish.normal_enabled = true
	finish.detail_enabled = false

func build(city: Node3D) -> void:
	name = "Surveyed city infill"
	bike_tube.top_radius = 1
	bike_tube.bottom_radius = 1
	bike_tube.height = 1
	bike_tube.radial_segments = 6
	bike_tube.rings = 0
	bike_tube.cap_top = false
	bike_tube.cap_bottom = false
	glass = material("blue grey glazing", "#527580", .24, "")
	glass.metallic = .25
	glass.emission_enabled = true
	glass.emission = Color("#e9b880")
	glass.emission_energy_multiplier = 0
	var young_leaves := ShaderMaterial.new()
	young_leaves.resource_name = "young oak leaves"
	young_leaves.shader = preload("res://environment/foliage.gdshader")
	young_leaves.set_shader_parameter("leaf_color", Color("#658440"))
	young_leaves.set_shader_parameter("leaf_grain", preload("res://art/surfaces/leaf.png"))
	young_leaves.set_shader_parameter("use_leaf_silhouette", true)
	young_leaves.set_shader_parameter("pin_leaf_base", true)
	young_leaves.set_shader_parameter("leaf_silhouette", preload("res://environment/young_oak_spray.svg"))
	var young_bark := ShaderMaterial.new()
	young_bark.shader = preload("res://environment/young_oak_bark.gdshader")
	young_bark.resource_name = "young oak bark"
	var palette := {
		"stone": material("sandstone", "#c1baa7"),
		"frame": material("window trim", "#e5e3d3", .65),
		"steel": material("graphite steel", "#3f5054", .45, "brushed"),
		"wood": material("warm timber", "#927452", .81, "wood"),
		"roof": material("standing seam roof", "#455855", .68),
		"soil": material("garden soil", "#594b3b"),
		"leaf": material("garden leaves", "#55784b", .91, "leaf"),
		"flower": material("warm flower heads", "#d5b261", .85, ""),
		"gravel": material("drainage gravel", "#9b988a"),
		"young_leaves": young_leaves,
		"young_bark": young_bark,
	}
	_prepare_panes()
	# Reuse authored surface UVs across the homes without changing other lots.
	var home_palette := palette.duplicate()
	for key in ["roof", "steel", "frame", "stone", "wood"]:
		var finish: StandardMaterial3D = palette[key].duplicate()
		_use_mesh_maps(finish)
		home_palette[key] = finish
	for site: Dictionary in SITES:
		var lot := Lot.new()
		lot.name = site.id
		lot.position = site.at
		add_child(lot)
		lots.append(lot)
		if site.kind in ["home", "salon"]:
			var plaster := material("plaster " + site.id, site.paint)
			_use_mesh_maps(plaster)
			plaster.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			plaster.normal_scale = .48
			if site.kind == "salon":
				_venue_apartments(lot, plaster, home_palette)
			else:
				_home(lot, site.floors, plaster, home_palette)
		if site.kind == "home":
			_sign(lot, site.shop, Vector3(0, 2.98, 5.86))
			_forecourt(lot, home_palette)
			_shop_display(lot, site.shop, home_palette)
		elif site.kind == "salon":
			var salon := preload("res://environment/venue.glb").instantiate()
			lot.add_child(salon)
			var shell := salon.find_child("Venue facade", true, false) as MeshInstance3D
			for index in shell.mesh.get_surface_count():
				var finish := shell.mesh.surface_get_material(index)
				match finish.resource_name:
					"Terrace concrete":
						var terrace := ShaderMaterial.new()
						terrace.shader = preload("res://environment/venue_terrace.gdshader")
						terrace.set_shader_parameter("mineral", preload("res://art/surfaces/mineral.png"))
						shell.set_surface_override_material(index, terrace)
					"Nickel":
						salon_steps.shader = preload("res://environment/venue_steps.gdshader")
						shell.set_surface_override_material(index, salon_steps)
					"Opal":
						# Leave the stylist's pendant lights on their original material.
						salon_lamps = finish.duplicate() as StandardMaterial3D
						salon_lamp_energy = salon_lamps.emission_energy_multiplier
						shell.set_surface_override_material(index, salon_lamps)
			lot.obstacle(Vector3(0, 2.93, 0), Vector3(8.08, 5.86, 5.12), true)
			lot.obstacle(Vector3(-4.89, 2.0, .07), Vector3(1.78, 4.0, 4.84), true)
			lot.obstacle(Vector3(-7.42, 2.075, .07), Vector3(3.32, 4.15, 4.84), true)
			lot.paths.append(Rect2(-9.16, 2.5, 13.36, 6.7))
		elif site.kind == "courtyard":
			_courtyard_homes(lot, home_palette)
		elif site.kind == "gap_garden":
			_gap_garden(lot, palette, site.id == "western_reading_garden")
		elif site.kind == "rain":
			_rain_garden(lot, palette)
		else:
			_pavilion_garden(lot, home_palette)
		if site.kind in ["rain", "pavilion"]:
			for x in [-5.7, 5.7]: _young_tree(lot, Vector3(x, 0, -5.7), palette, city)
		lot.finish()
		if site.kind == "salon":
			var windows := lot.get_node("Infill apartment panes") as MeshInstance3D
			windows.set_instance_shader_parameter("residential_interior", true)
			var panels := lot.get_node("Infill balcony glass") as MeshInstance3D
			panels.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for bounds: AABB in lot.buildings: city.building_bounds.append(lot.global_transform * bounds)
		for bounds: AABB in lot.props: city.roadside_solids.append(lot.global_transform * bounds)
		# Every entrance connects to the EXISTING outer sidewalk edge, never the road.
		var start := 5.85 if site.kind == "home" else 8.0
		if site.kind == "salon": start = 4.3
		var end: float = site.front - lot.position.z
		var approach_x: float = site.get("approach_x", 0.0)
		var approach_width := 1.6 if site.kind == "gap_garden" else 1.8
		if site.kind != "salon":
			lot.paths.append(Rect2(approach_x - approach_width*.5, start, approach_width, end - start))
		var sections := []
		for area: Rect2 in lot.paths: sections.append({"area": area, "finish": city.sidewalk_finish})
		for area: Rect2 in lot.decks: sections.append({"area": area, "finish": palette.wood})
		for section: Dictionary in sections:
			var path: Rect2 = section.area
			var at := lot.position + Vector3(path.get_center().x, .195, path.get_center().y)
			var paving: MeshInstance3D = city._make_driving_surface("Infill pedestrian path " + site.id,
				Vector3(path.size.x, .14, path.size.y), at, Color.WHITE)
			paving.material_override = section.finish
			if site.kind == "salon":
				salon_paving.shader = preload("res://environment/venue_court.gdshader")
				salon_paving.set_shader_parameter("window_center", Vector2(lot.position.x, lot.position.z + path.position.y))
				city.ground_finishes.append(salon_paving)
				paving.material_override = salon_paving
				# Keep the apron in the walkway index after replacing the sidewalk finish.
				paving.add_to_group("pedestrian_only_pavement")
			paving.add_to_group("infill_pedestrian_paths")
			paving.set_meta("infill_lot", site.id)
	update_lights(0)

func _venue_apartments(lot: Lot, plaster: Material, p: Dictionary) -> void:
	# The salon stair ends at y = 3.10, just in front of the residential wall.
	_plaster_shell(lot, plaster, Vector3(-.95, 6.35, -7.02), Vector3(9.6, 12.2, 9.2), "residential wing")
	lot.box(p.stone, Vector3(-.95, .15, -7.02), Vector3(9.68, .30, 9.26), "foundation")
	lot.box(p.frame, Vector3(-.95, 3.00, -7.02), Vector3(9.73, .18, 9.33), "floor band")
	lot.box(p.roof, Vector3(-.95, 12.53, -7.02), Vector3(9.88, .16, 9.48), "roof coping")
	lot.obstacle(Vector3(-.95, 6.305, -7.02), Vector3(9.68, 12.61, 9.26), true)
	lot.box(p.stone, Vector3(-4.87, 3.05, -2.31), Vector3(1.51, .10, .27), "landing threshold")
	lot.box(p.frame, Vector3(-4.87, 4.26, -2.39), Vector3(1.43, 2.32, .12), "landing surround")
	lot.box(p.steel, Vector3(-4.87, 4.22, -2.32), Vector3(1.26, 2.24, .08), "landing door")
	lot.add(apartment_glass, panes[2], Transform3D(Basis.from_scale(Vector3(.94, 1.49, 1)),
			Vector3(-4.87, 4.48, -2.277)), "landing glass")
	lot.box(p.frame, Vector3(-4.32, 4.16, -2.24), Vector3(.04, .40, .09), "landing pull")
	var guard := material("balcony glass", "#678995", .16, "")
	guard.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	guard.albedo_color.a = .32
	guard.cull_mode = BaseMaterial3D.CULL_DISABLED
	for level in 4:
		var y := 1.67 + 3.06 * level
		for bay in 3:
			_window(lot, Vector3(-4.05 + 3.10 * bay, y, -11.62), PI, p, bay != 1)
			for side in [-1, 1]:
				_window(lot, Vector3(-.95 + 4.8 * side, y, -4.1 - 2.92 * bay), side * PI * .5, p, bay == 1)
		if level >= 2:
			_window(lot, Vector3(-4.63, y, -2.42), 0, p)
			_window(lot, Vector3(-2.10, y, -2.42), 0, p, true)
			var base := Vector3(1.51, y - 1.39, -2.42)
			_balcony(lot, base, p, guard)
			_balcony_door(lot, base + Vector3.UP * .08, p)

func _window(lot: Lot, at: Vector3, angle: float, p: Dictionary, wide := false) -> void:
	var rotation := Basis(Vector3.UP, angle)
	var width := 2.45 if wide else 1.35
	var courtyard := lot.name == &"western_courtyard_homes"
	lot.box(p.frame if courtyard else p.stone, at, Vector3(width + .25, 1.94, .16), "window surround", angle)
	var display := at.y < 3 and at.z > 4
	var workshop := display and lot.name == &"west_workshop"
	var cafe := display and lot.name == &"north_cream"
	var finish: Material = p.steel if workshop else (p.wood if cafe else p.frame)
	lot.box(finish, at + rotation * Vector3(0, 0, .10), Vector3(width, 1.72, .08), "window frame", angle)
	var bay := roundi(at.x * 2 + at.z * 3 + at.y + lot.position.x)
	var state := 0 if display else 1 + posmod(bay, 4)
	if cafe: state = 2 if at.x < 0 else 4
	if workshop: state = 2
	lot.add(apartment_glass, panes[state], Transform3D(rotation.scaled_local(Vector3(width - .15, 1.55, 1)),
			at + rotation * Vector3(0, 0, .143)), "window glass")
	if workshop:
		for side in [-1, 1]:
			lot.box(finish, at + Vector3(side * (width-.15)/6, 0, .16), Vector3(.045, 1.57, .04), "steel glazing bar")
		lot.box(finish, at + Vector3(0, .36, .16), Vector3(width-.13, .045, .045), "steel transom")
	elif wide and at.y > 3 and lot.name == &"west_workshop":
		lot.box(finish, at + Vector3(0, .44, .16), Vector3(width-.13, .055, .045), "apartment transom")
	elif cafe:
		lot.box(finish, at + Vector3(0, .48, .16), Vector3(width-.13, .075, .045), "timber transom")
	else:
		lot.box(finish, at + rotation * Vector3(0, 0, .16), Vector3(.055, 1.57, .04), "window mullion", angle)
	if courtyard:
		var fall := rotation * Basis(Vector3.RIGHT, deg_to_rad(10))
		lot.add(p.frame, lot.unit_box, Transform3D(fall.scaled_local(Vector3(width + .35, .038, .28)),
				at + rotation * Vector3(0, -.97, .13)), "window sill")
	else:
		lot.box(p.stone, at + rotation * Vector3(0, -.99, .05), Vector3(width + .35, .10, .29), "window sill", angle)

func _balcony_door(lot: Lot, base: Vector3, p: Dictionary) -> void:
	# Two sliding leaves share the room lighting and meet at the centre stile.
	var center := base + Vector3(0, 1.16, 0)
	lot.box(p.stone, center, Vector3(2.7, 2.32, .16), "balcony door surround")
	lot.box(p.frame, center + Vector3(0, 0, .10), Vector3(2.45, 2.28, .08), "balcony door")
	var state := 1 + posmod(roundi(base.x * 2 + base.y + lot.position.x), 4)
	lot.add(apartment_glass, panes[state], Transform3D(Basis.from_scale(Vector3(2.27, 2.08, 1)),
			center + Vector3(0, 0, .143)), "balcony glazing")
	lot.box(p.frame, center + Vector3(0, 0, .16), Vector3(.085, 2.10, .05), "sliding stile")
	lot.box(p.steel, center + Vector3(.078, -.08, .177), Vector3(.035, .29, .08), "balcony pull")

func _plaster_shell(lot: Lot, plaster: Material, center: Vector3, size: Vector3, label: String) -> void:
	# Tile each face in metres, keeping adjacent floors on the same vertical grid.
	var box := BoxMesh.new()
	box.size = size
	var arrays := box.surface_get_arrays(0)
	var uv := PackedVector2Array()
	for i in arrays[Mesh.ARRAY_VERTEX].size():
		var normal: Vector3 = arrays[Mesh.ARRAY_NORMAL][i]
		var point: Vector3 = center + arrays[Mesh.ARRAY_VERTEX][i]
		var tangent: Vector4 = Vector4(arrays[Mesh.ARRAY_TANGENT][4*i], arrays[Mesh.ARRAY_TANGENT][4*i+1],
				arrays[Mesh.ARRAY_TANGENT][4*i+2], arrays[Mesh.ARRAY_TANGENT][4*i+3])
		var u := Vector3(tangent.x, tangent.y, tangent.z)
		var v := normal.cross(u) * tangent.w
		uv.append(Vector2(point.dot(u), point.dot(v)) * 1.5)
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var shell := ArrayMesh.new()
	shell.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	lot.add(plaster, shell, Transform3D(Basis.IDENTITY, center), label)
	# Store each solid separately so the recessed terrace remains visible.
	if not plaster_cores.has(lot):
		plaster_cores[lot] = []
	plaster_cores[lot].append(AABB(center - size*.5, size).grow(-.18))

func add_plaster_occluders() -> int:
	var count := 0
	for lot in plaster_cores:
		for bounds: AABB in plaster_cores[lot]:
			var shape := BoxOccluder3D.new()
			shape.size = bounds.size
			var core := OccluderInstance3D.new()
			core.name = "Plaster shell occluder"
			core.occluder = shape
			core.position = bounds.get_center()
			lot.add_child(core, true)
			count += 1
	return count

func _home(lot: Lot, floors: int, plaster: Material, p: Dictionary) -> void:
	var height := 3.4 + (floors - 1) * 3.0
	var setback_base := height - 3.0
	# Full closed lower floors; a recessed top floor creates a sunny terrace.
	lot.box(p.stone, Vector3(0, .14, 0), Vector3(12.1, .28, 9.1), "foundation")
	_plaster_shell(lot, plaster, Vector3(0, .25 + setback_base * .5, 0), Vector3(11.6, setback_base, 8.8), "lower shell")
	_plaster_shell(lot, plaster, Vector3(0, .25 + setback_base + 1.5, -.8), Vector3(10.5, 3.0, 7.2), "recessed top shell")
	lot.obstacle(Vector3(0, .25 + height * .5, 0), Vector3(12.1, height, 9.1), true)
	lot.box(p.roof, Vector3(0, .27 + height, -.8), Vector3(10.8, .16, 7.5), "roof edge")
	lot.box(p.stone, Vector3(0, .27 + setback_base, 0), Vector3(12.0, .12, 9.1), "terrace cornice")
	for x in [-3.8, 0.0, 3.8]:
		if x != 0: _window(lot, Vector3(x, 1.70, 4.42), 0, p, true)
		_window(lot, Vector3(x, 1.70, -4.42), PI, p)
	# Continue each storefront's joinery onto the residential floors.
	var upper := p.duplicate()
	if lot.name == &"north_cream":
		upper.frame = p.wood
	elif lot.name == &"west_workshop":
		upper.frame = p.steel
	for level in range(1, floors):
		var y := 1.70 + 3.4 + (level - 1) * 3.0
		var front := 2.82 if level == floors - 1 else 4.42
		for x in [-3.5, 0.0, 3.5]:
			if level == floors - 1 and x == 0:
				_balcony_door(lot, Vector3(x, setback_base + .33, front), upper)
			elif level < floors - 1 and x != 0:
				_balcony_door(lot, Vector3(x, y - 1.45, front), upper)
			else:
				_window(lot, Vector3(x, y, front), 0, upper, true)
			_window(lot, Vector3(x, y, -4.42), PI, upper)
		if level != floors - 1:
			for x in [-3.5, 3.5]: _balcony(lot, Vector3(x, y - 1.53, 4.45), upper)
	for side in [-1, 1]:
		for level in floors:
			var x: float = side * (5.27 if level == floors - 1 else 5.82)
			var y := 1.70 if level == 0 else 5.10 + (level - 1) * 3.0
			for z in [-2.5, .8]:
				_window(lot, Vector3(x, y, z), side * PI * .5, upper if level > 0 else p)
	# Recess the entrance and carry the shop glazing down to the threshold.
	lot.box(p.stone, Vector3(0, 1.47, 4.44), Vector3(2.7, 2.45, .16), "entrance surround")
	for side in [-1, 1]:
		var center := Vector3(side * .91, 1.49, 4.54)
		lot.box(p.frame, center, Vector3(.77, 2.32, .08), "sidelight frame")
		lot.add(apartment_glass, panes[5], Transform3D(Basis.from_scale(Vector3(.63, 2.17, 1)),
				center + Vector3(0, 0, .043)), "sidelight")
	lot.box(p.steel, Vector3(0, 1.45, 4.57), Vector3(1.05, 2.4, .11), "shop door")
	lot.add(apartment_glass, panes[5], Transform3D(Basis.from_scale(Vector3(.83, 1.86, 1)),
			Vector3(0, 1.57, 4.628)), "door glass")
	# Anchor the pull in the 110 mm stile, clear of the pane and surround.
	_tube(lot, Vector3(.47, 1.025, 4.704), Vector3(.47, 1.615, 4.704), .017, p.frame, "door pull")
	for y in [1.08, 1.56]:
		lot.box(p.frame, Vector3(.47, y, 4.664), Vector3(.028, .038, .080), "pull bracket")
	lot.add(p.roof, QuadMesh.new(), Transform3D(Basis.from_scale(Vector3(.975, .255, 1)),
			Vector3(0, .456, 4.628)), "door kick plate")
	lot.box(p.roof, Vector3(0, 2.83, 5.02), Vector3(7.7, .12, 1.5), "shop canopy")
	lot.box(p.roof, Vector3(0, 2.98, 5.80), Vector3(7.7, .62, .08), "sign fascia")
	# Low parapet, with open metal rails around the top-floor terrace.
	_rail(lot, Vector3(0, setback_base + .32, 4.45), 10.4, p)
	for side in [-1, 1]:
		for lift in [.18, .62, 1.04]:
			lot.box(p.steel, Vector3(side * 5.2, setback_base + .32 + lift, 3.62),
					Vector3(.045, .045, 1.70), "terrace return")
	Winter.string(lot,PackedVector3Array([Vector3(-5.24,setback_base+1.36,4.49),Vector3(5.24,setback_base+1.36,4.49)]),floors)
	for x in [-3.5, 3.5]:
		_planter(lot, Vector3(x, setback_base + .38, 3.7), Vector2(1.8, .7), p)
	lot.box(p.steel, Vector3(-3.2, height + .6, -2.0), Vector3(1.1, .6, 1.1), "roof ventilation")
	lot.box(p.roof, Vector3(2.0, height + .40, -1.5), Vector3(2.5, .15, 2.0), "rooflight curb")
	lot.add(apartment_glass, panes[0], Transform3D(Basis(Vector3.RIGHT, -PI * .5).scaled_local(Vector3(2.35, 1.85, 1)),
			Vector3(2.0, height + .485, -1.5)), "rooflight")

func _rail(lot: Lot, at: Vector3, width: float, p: Dictionary) -> void:
	for y in [.18, .62, 1.04]:
		lot.box(p.steel, at + Vector3(0, y, 0), Vector3(width, .045, .045), "balcony horizontal rail")
	var count := ceili(width / 1.2)
	for i in count + 1:
		lot.box(p.steel, at + Vector3(-width * .5 + i * width / count, .53, 0), Vector3(.045, 1.08, .045), "balcony post")

func _glazed_guard(lot: Lot, at: Vector3, steel: Material, glass_panel: Material) -> void:
	# Sink each pane 5 mm into the 45 mm channels on all four edges.
	var pane := QuadMesh.new()
	const INSET := .0175
	const SPAN := .90
	for i in 4:
		var x := -1.35 + SPAN * i
		lot.box(steel, at + Vector3(x, .59, 1.30), Vector3(.045, 1.03, .045), "balcony post")
		if i < 3:
			var size := Vector3(SPAN - 2 * INSET, .94 - 2 * INSET, 1)
			lot.add(glass_panel, pane, Transform3D(Basis.from_scale(size),
				at + Vector3(x + SPAN * .5, .65, 1.30)), "front guard pane")
	for side in [-1, 1]:
		lot.box(steel, at + Vector3(side * 1.35, .59, .015), Vector3(.045, 1.03, .045), "wall channel")
		var size := Vector3(1.285 - 2 * INSET, .94 - 2 * INSET, 1)
		lot.add(glass_panel, pane, Transform3D(Basis(Vector3.UP, side * PI * .5).scaled_local(size),
			at + Vector3(side * 1.35, .65, .6575)), "side guard pane")
	for y in [.18, 1.12]:
		lot.box(steel, at + Vector3(0, y, 1.30), Vector3(2.756, .045, .056), "balcony horizontal rail")
		for side in [-1, 1]:
			lot.box(steel, at + Vector3(side * 1.35, y, .63), Vector3(.056, .045, 1.284), "balcony end rail")

func _balcony(lot: Lot, at: Vector3, p: Dictionary, glass_panel: Material = null) -> void:
	var x := 1.38 if glass_panel else 1.445
	var z := 1.33 if glass_panel else 1.365
	Winter.string(lot, PackedVector3Array([at + Vector3(-x,1.10,.10), at + Vector3(-x,1.10,z),
		at + Vector3(x,1.10,z), at + Vector3(x,1.10,.10)]), roundi(at.x + at.y))
	if at.x<0:Winter.wreath(lot,Transform3D(Basis.IDENTITY,at+Vector3(0,.65,1.38)))
	lot.box(p.stone, at + Vector3(0, 0, .64), Vector3(2.8, .16, 1.45), "balcony slab")
	if glass_panel:
		_glazed_guard(lot, at, p.steel, glass_panel)
		return
	_rail(lot, at + Vector3(0, .08, 1.32), 2.8, p)
	for side in [-1, 1]:
		for y in [.26, .70, 1.12]:
			lot.box(p.steel, at + Vector3(side * 1.4, y, .64), Vector3(.045, .045, 1.40), "balcony end rail")

func _planter(lot: Lot, at: Vector3, size: Vector2, p: Dictionary, collide := false) -> void:
	lot.box(p.wood, at + Vector3(0, .16, 0), Vector3(size.x, .48, size.y), "timber planter")
	lot.box(p.soil, at + Vector3(0, .414, 0), Vector3(size.x - .14, .035, size.y - .14), "recessed soil")
	var leaves := SphereMesh.new()
	leaves.radius = .5
	leaves.height = 1.0
	leaves.radial_segments = 8
	leaves.rings = 3
	var bloom: Mesh = p.get("small_bloom", leaves)
	var count := maxi(2, floori(size.x / .36))
	for i in count:
		var center := at + Vector3(lerpf(-size.x * .38, size.x * .38, i / float(count - 1)), .53, 0)
		lot.add(p.leaf, leaves, Transform3D(Basis.IDENTITY.scaled(Vector3(.38, .32, size.y * .64)), center), "planter leaves")
		lot.add(p.flower, bloom, Transform3D(Basis.IDENTITY.scaled(Vector3(.12, .09, .12)), center + Vector3.UP * .17), "flower")
	if collide: lot.obstacle(at + Vector3.UP * .28, Vector3(size.x, .8, size.y))

func _bench(lot: Lot, at: Vector3, p: Dictionary, angle := 0.0) -> void:
	var rotation := Basis(Vector3.UP, angle)
	for z in [-.16, 0.0, .16]:
		lot.box(p.wood, at + rotation * Vector3(0, .64, z), Vector3(1.8, .065, .13), "bench seat slat", angle)
	for y in [.88, 1.04]:
		lot.box(p.wood, at + rotation * Vector3(0, y, -.21), Vector3(1.8, .12, .065), "bench back slat", angle)
	for x in [-.65, .65]:
		lot.box(p.steel, at + rotation * Vector3(x, .38, 0), Vector3(.08, .52, .4), "bench foot", angle)
		lot.box(p.steel, at + rotation * Vector3(x, .80, -.22), Vector3(.06, .60, .06), "bench upright", angle)
	lot.obstacle(at + Vector3.UP * .65, Vector3(1.85, 1.0, .65))

func _forecourt(lot: Lot, p: Dictionary) -> void:
	lot.paths.append(Rect2(-4.3, 4.65, 8.6, 1.2))
	for side in [-1, 1]:
		_planter(lot, Vector3(side * 6.9, 0, 2.6), Vector2(1.3, 2.6), p, true)
		_bench(lot, Vector3(side * 3.0, -.12, 7.2), p)
	# Back gardens stay open around the sides; no enclosing fence across entries.
	for side in [-1, 1]:
		_planter(lot, Vector3(side * 3.0, 0, -6.6), Vector2(3.2, 1.2), p, true)

func _garden_palette(p: Dictionary) -> Dictionary:
	var garden := p.duplicate()
	# The flower heads are only 12 cm wide. Keep the larger leaf clusters round.
	var bloom := SphereMesh.new()
	bloom.radial_segments = 6
	bloom.rings = 1
	garden.small_bloom = bloom
	return garden

func _sedge_spike() -> ArrayMesh:
	# Two tapered ends share a broad lower ring. Use the existing two-sided batch.
	var spike := SurfaceTool.new()
	spike.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		spike.set_color(Color("#b37b32"))
		spike.add_vertex(Vector3(cos(i*PI*.5), -.32, sin(i*PI*.5)))
	spike.set_color(Color("#644321"))
	spike.add_vertex(Vector3.DOWN)
	spike.set_color(Color("#eac477"))
	spike.add_vertex(Vector3.UP)
	for i in 4:
		var next := (i+1)%4
		for index in [4, next, i, 5, i, next]:
			spike.add_index(index)
	spike.generate_normals()
	return spike.commit()

func _sedge_clump(profile: int) -> ArrayMesh:
	# Two triangles to the bend and one to the tip. Shade the roots in the mesh.
	var blades := SurfaceTool.new()
	blades.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		var angle := i * 2.399963
		var out := Vector3(cos(angle), 0, sin(angle))
		var across := out.cross(Vector3.UP)
		var rank := i % 5
		if profile == 1: rank = (i*3) % 5
		if profile == 2: rank = (i*2) % 5
		var reach := .14 + .23 * rank / 4.0
		var base := out * .055
		var bend := out * reach * (.40 + profile*.08) + Vector3.UP * (.52 - reach * .57)
		var tip := out * reach + Vector3.UP * (.82 - reach * 1.53)
		var tint := Color("#486b49").lerp(Color("#8a9d48"), (i % 4) / 3.0)
		var width := across * (.011 + .003 * ((i + profile) % 4))
		var vertices := [base - width, base + width,
				bend - width*.81, bend + width*.81, tip]
		for index in [0, 2, 1, 1, 2, 3, 2, 4, 3]:
			blades.set_color(tint.darkened(.58) if index < 2 else tint)
			blades.add_vertex(vertices[index])
	blades.generate_normals()
	blades.index()
	return blades.commit()

func _rain_garden(lot: Lot, p: Dictionary) -> void:
	# A planted dry rain garden, with stone rills rather than an unsafe deep pool.
	# The top face occupies one third by one half of the box UV atlas.
	var gravel: StandardMaterial3D = p.gravel.duplicate()
	gravel.detail_uv_layer = BaseMaterial3D.DETAIL_UV_1
	gravel.uv2_triplanar = false
	gravel.uv1_scale = Vector3(4.2 * 3, 6.7 * 2, 1) * 1.5
	var sedge := material("rain sedge", "#ffffff", .87, "")
	sedge.vertex_color_use_as_albedo = true
	sedge.cull_mode = BaseMaterial3D.CULL_DISABLED
	var clumps := [_sedge_clump(0), _sedge_clump(1), _sedge_clump(2)]
	var head := _sedge_spike()
	var rng := RandomNumberGenerator.new()
	rng.seed = 3187
	lot.paths.append(Rect2(-.9, -7, 1.8, 12.8))
	lot.paths.append(Rect2(-7.3, 5.8, 14.6, 2.2))
	for side in [-1, 1]:
		var at := Vector3(side * 4.4, 0, -1.0)
		lot.box(p.stone, at + Vector3(0, .04, 0), Vector3(4.5, .32, 7.0), "rain garden stone bank")
		lot.box(gravel, at + Vector3(0, .22, 0), Vector3(4.2, .07, 6.7), "drainage gravel bed")
		lot.obstacle(at + Vector3.UP * .15, Vector3(4.5, .5, 7.0))
		# Plant directly in the gravel, leaving both paths and their sightlines open.
		var roots: Array[Vector2] = []
		for attempt in 400:
			if roots.size() == 36: break
			var root := Vector2(rng.randf_range(-1.6, 1.6), rng.randf_range(-2.85, 2.85))
			if roots.any(func(other): return root.distance_squared_to(other) < .22): continue
			roots.append(root)
			var height := rng.randf_range(.60, 1.52)
			var spread := rng.randf_range(.84, 1.30)
			var basis := Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled_local(Vector3(spread, height, spread))
			var pose := Transform3D(basis, at + Vector3(root.x, .25, root.y))
			lot.add(sedge, clumps[(attempt + roots.size()) % 3], pose, "rain sedge clump")
			if roots.size() % 3 == 0:
				# The three tallest blades carry golden seed heads at their tips.
				for blade in [0, 5, 10]:
					var angle: float = blade * 2.399963
					var radial := Vector3(cos(angle), 0, sin(angle))
					var tip := pose * (radial*.14 + Vector3.UP*(.82 - .14*1.53))
					var lean := Basis((basis * radial).normalized().cross(Vector3.UP), -.32)
					var scale := Vector3(.024, .061 + blade*.001, .024)
					lot.add(sedge, head, Transform3D(lean.scaled_local(scale), tip), "sedge seed head")
		_bench(lot, Vector3(side * 4.4, -.12, 4.6), p)
	# Four low stepping stones flank the open accessible central path.
	for row in 4:
		for side in [-1, 1]:
			lot.box(p.stone, Vector3(side * 1.4, .06, -4 + row * 2.0), Vector3(.55, .12, .65), "rill stepping stone")

func _pavilion_garden(lot: Lot, p: Dictionary) -> void:
	# An open-sided timber park shelter. Glazing is on the rear wall, not across access.
	# Share the residential UV finishes for box-shaped framing and hardware.
	lot.paths.append(Rect2(-4.6, -3.4, 9.2, 6.8))
	lot.paths.append(Rect2(-.9, 3.4, 1.8, 4.6))
	# The shoes stand on the 265 mm deck. Keep the existing walking clearance.
	for x in [-3.9, 3.9]:
		for z in [-2.5, 2.5]:
			lot.box(p.steel, Vector3(x, .28, z), Vector3(.26, .03, .26), "post base plate")
			lot.box(p.steel, Vector3(x, .40, z), Vector3(.18, .21, .18), "post shoe")
			lot.box(p.wood, Vector3(x, 1.645, z), Vector3(.16, 2.33, .16), "pavilion post")
			lot.box(p.steel, Vector3(x, 2.74, z), Vector3(.18, .14, .18), "beam socket")
			lot.box(p.steel, Vector3(x, 2.81, z), Vector3(.32, .03, .24), "beam saddle")
			lot.obstacle(Vector3(x, 1.72, z), Vector3(.18, 3.1, .18))
	# Project the folded edge beyond the soffit without enlarging the footprint.
	lot.box(p.wood, Vector3(0, 3.22, 0), Vector3(8.60, .14, 6.00), "pavilion roof")
	lot.box(p.roof, Vector3(0, 3.31, 0), Vector3(8.70, .04, 6.10), "roof edge cap")
	for x in [-3.1, -1.55, 0.0, 1.55, 3.1]:
		lot.box(p.wood, Vector3(x, 3.08, 0), Vector3(.10, .14, 5.7), "pavilion roof joist")
	for z in [-2.5, 2.5]:
		lot.box(p.wood, Vector3(0, 2.91, z), Vector3(8.16, .20, .22), "pavilion beam")
	screen.resource_name = "pavilion glass"
	screen.shader = preload("res://environment/pavilion_glass.gdshader")
	var panel := QuadMesh.new()
	panel.size = Vector2(2.6, 2.5)
	for x in [-2.6, 0.0, 2.6]:
		lot.add(screen, panel, Transform3D(Basis.IDENTITY, Vector3(x, 1.60, -2.58)), "pavilion windscreen")
	lot.box(p.steel, Vector3(0, .35, -2.58), Vector3(7.8, .10, .12), "windscreen sill")
	lot.obstacle(Vector3(0, 1.60, -2.58), Vector3(7.8, 2.5, .09))
	for x in [-3.9, -1.3, 1.3, 3.9]:
		lot.box(p.steel, Vector3(x, 1.675, -2.58), Vector3(.065, 2.65, .13), "windscreen mullion")
	_bench(lot, Vector3(-2.2, .145, -.8), p)
	_bench(lot, Vector3(2.2, .145, -.8), p)
	for side in [-1, 1]:
		_planter(lot, Vector3(side * 5.6, 0, 4.7), Vector2(3.0, 1.3), p, true)

func _sign(lot: Lot, source: String, at: Vector3) -> void:
	var label := Label3D.new()
	label.name = "Localized infill shop sign"
	label.text = tr(source)
	label.set_meta("source", source)
	label.position = at
	label.pixel_size = .008
	label.font_size = 56
	label.modulate = Color("#f4ebd0")
	label.outline_modulate = Color("#344647")
	label.outline_size = 6
	label.no_depth_test = false
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lot.add_child(label)
	signs.append(label)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		for label in signs:
			if is_instance_valid(label): label.text = tr(str(label.get_meta("source")))

func update_lights(night: float) -> void:
	if night == rendered_night: return
	rendered_night = night
	var light := smoothstep(.2, .85, night)
	salon_steps.set_shader_parameter("lamp_light", light)
	if salon_lamps: salon_lamps.emission_energy_multiplier = salon_lamp_energy * light
	salon_paving.set_shader_parameter("window_light", light)
	apartment_glass.set_shader_parameter("night", light)
	arcade_glass.set_shader_parameter("night", light)
	screen.set_shader_parameter("night", light)
	if glass: glass.emission_energy_multiplier = light * .55

func _tube(lot: Lot, a: Vector3, b: Vector3, radius: float, finish: Material, semantic: String) -> void:
	var tube := CylinderMesh.new()
	tube.top_radius = radius
	tube.bottom_radius = radius
	tube.height = a.distance_to(b)
	tube.radial_segments = 10
	tube.rings = 0
	lot.add(finish, tube, Transform3D(Basis(Quaternion(Vector3.UP, (b-a).normalized())), (a+b)*.5), semantic)

func _shop_display(lot: Lot, shop: String, p: Dictionary) -> void:
	lot.paths.append(Rect2(1.7, 8.5, 2.8, 3.8))
	if shop == "Bean There":
		var table := Vector3(3.1, 1.03, 10.3)
		var top := CylinderMesh.new()
		top.top_radius = .53
		top.bottom_radius = .53
		top.height = .07
		top.radial_segments = 16
		top.rings = 0
		lot.add(p.wood, top, Transform3D(Basis.IDENTITY, table), "cafe table top")
		_tube(lot, table - Vector3.UP*.04, table - Vector3.UP*.72, .07, p.steel, "table pedestal")
		lot.box(p.steel, Vector3(3.1, .30, 10.3), Vector3(.65, .07, .65), "table foot")
		lot.obstacle(Vector3(3.1, .65, 10.3), Vector3(1.06, .85, 1.06))
		for side in [-1, 1]:
			var chair := Vector3(3.1, 0, 10.3 + side*.94)
			lot.box(p.wood, chair + Vector3.UP*.72, Vector3(.46, .06, .45), "cafe chair seat")
			lot.box(p.wood, chair + Vector3(0, 1.02, side*.20), Vector3(.46, .42, .05), "cafe chair back")
			for x in [-.17, .17]:
				for z in [-.17, .17]:
					lot.box(p.steel, chair + Vector3(x, .48, z), Vector3(.035, .46, .035), "cafe chair leg")
			lot.obstacle(chair + Vector3.UP*.74, Vector3(.50, 1.0, .5))
	elif shop == "Petal Power":
		# Three stepped display trays make the florist legible without reading a sign.
		for step in 3:
			var at := Vector3(3.1, .25 + step*.22, 9.1 + step*.85)
			_planter(lot, at, Vector2(2.0, .65), p, true)
	else:
		p = p.duplicate()
		p.rubber = material("cycle rubber", "#222327", .87, "")
		p.rubber.normal_enabled = true
		p.rubber.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
		p.rubber.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
		p.rubber.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		p.rubber.uv1_scale = Vector3(12, 1, 1)
		p.rear_guard = _mudguard(deg_to_rad(43), deg_to_rad(173))
		p.front_guard = _mudguard(deg_to_rad(56), deg_to_rad(148))
		for z in [9.5, 10.5]: _bicycle(lot, Vector3(3.1, .265, z), p)
		for x in [2.4, 3.8]:
			_tube(lot, Vector3(x, .265, 10.0), Vector3(x, 1.2, 10.0), .038, p.steel, "cycle stand post")
		_tube(lot, Vector3(2.4, 1.2, 10.0), Vector3(3.8, 1.2, 10.0), .038, p.steel, "cycle stand crossbar")
		lot.obstacle(Vector3(3.1, .9, 10.0), Vector3(1.84, 1.4, 1.56))

# The display frames share one open tube. All ends meet another part.
func _bike_tube(lot: Lot, a: Vector3, b: Vector3, radius: float, finish: Material, label: String) -> void:
	var axis := b - a
	var basis := Basis(Quaternion(Vector3.UP, axis.normalized()))
	lot.add(finish, bike_tube, Transform3D(basis.scaled_local(Vector3(radius, axis.length(), radius)), (a+b)*.5), label)

# A shallow curved strip with a visible underside, shared by both display bikes.
func _mudguard(start: float, finish: float) -> ArrayMesh:
	var strip := SurfaceTool.new()
	strip.begin(Mesh.PRIMITIVE_TRIANGLES)
	const STEPS := 10
	for i in STEPS + 1:
		var angle := lerpf(start, finish, float(i) / STEPS)
		var radial := Vector3(cos(angle), sin(angle), 0)
		for face in [1, -1]:
			for side in [-1, 1]:
				strip.set_normal(radial * face)
				strip.set_uv(Vector2(float(i) / STEPS, .5 + side * .5))
				strip.add_vertex(radial * .35 + Vector3(0, 0, side * .035))
		if i > 0:
			var base := (i - 1) * 4
			for index in [0, 1, 4, 4, 1, 5, 2, 6, 3, 6, 7, 3]:
				strip.add_index(base + index)
	strip.generate_tangents()
	return strip.commit()

func _bicycle(lot: Lot, at: Vector3, p: Dictionary) -> void:
	var wheel := TorusMesh.new()
	wheel.inner_radius = .28
	wheel.outer_radius = .33
	wheel.rings = 20
	wheel.ring_segments = 6
	var hub := CylinderMesh.new()
	hub.radial_segments = 10
	hub.rings = 0
	hub.top_radius = .022
	hub.bottom_radius = .022
	hub.height = .135
	var axle := Basis(Vector3.RIGHT, PI*.5)
	var rear := at + Vector3(-.56, .33, 0)
	var front := at + Vector3(.56, .33, 0)
	for center: Vector3 in [rear, front]:
		lot.add(p.rubber, wheel, Transform3D(axle, center), "bicycle tyre")
		for spoke in 4:
			var angle := spoke * PI*.25
			var radius := Vector3(cos(angle), sin(angle), 0)*.29
			_bike_tube(lot, center-radius, center+radius, .005, p.frame, "wheel spokes")
		lot.add(p.steel, hub, Transform3D(axle, center), "bicycle hub")
		lot.add(p.steel, p.rear_guard if center == rear else p.front_guard, Transform3D(Basis.IDENTITY, center), "mudguard")
		for side in [-1, 1]:
			var anchor := center + Vector3(0, 0, side*.052)
			var angle := deg_to_rad(163 if center == rear else 137)
			var tip := center + Vector3(.35*cos(angle), .35*sin(angle), side*.032)
			_bike_tube(lot, anchor, tip, .006, p.steel, "mudguard stay")
	var crank := at + Vector3(-.12, .28, 0)
	var seat := at + Vector3(-.245, .82, 0)
	var head := at + Vector3(.345, .85, 0)
	var crown := at + Vector3(.40, .71, 0)
	var paint: Material = p.frame if at.z < 10 else p.roof
	for pair in [[seat, crank], [seat, head], [crown, crank], [head, crown]]:
		_bike_tube(lot, pair[0], pair[1], .021, paint, "bicycle frame tube")
	# Stay and fork pairs straddle the tyre and meet at the crank, seat and crown bridges.
	for joint in [seat, crank, crown]:
		lot.box(paint, joint, Vector3(.042, .042, .13), "frame bridge")
	for side in [-1, 1]:
		var offset := Vector3(0, 0, side*.052)
		for pair in [[rear, crank], [rear, seat], [front, crown]]:
			_bike_tube(lot, pair[0]+offset, pair[1]+offset, .013, paint, "bicycle stays")
		var arm := crank + Vector3(0, 0, side*.095)
		var pin := arm + Vector3(side*.118, side*.10, 0)
		_bike_tube(lot, arm, pin, .014, p.steel, "pedal crank")
		lot.box(p.rubber, pin + offset, Vector3(.09, .026, .12), "pedal")
	var saddle := seat + Vector3(-.023, .10, 0)
	_bike_tube(lot, seat, saddle, .017, p.steel, "seat post")
	lot.box(p.rubber, saddle, Vector3(.25, .055, .15), "bicycle saddle")
	var bar := head + Vector3(-.055, .14, 0)
	_bike_tube(lot, head, bar, .018, p.steel, "handlebar stem")
	_bike_tube(lot, bar - Vector3.BACK*.16, bar + Vector3.BACK*.16, .012, p.steel, "handlebar")
	for side in [-1, 1]:
		var grip := axle.scaled_local(Vector3(.85, .8, .85))
		lot.add(p.rubber, hub, Transform3D(grip, bar + Vector3.BACK*side*.206), "handlebar grip")
	lot.box(p.steel, crank, Vector3(.042, .042, .21), "pedal axle")
	# Common external tangents keep both chain runs seated on unequal gears.
	const REAR_RADIUS := .038
	const FRONT_RADIUS := .085
	var drive := Vector3.BACK*.076
	var axis := crank - rear
	var slope := (REAR_RADIUS - FRONT_RADIUS) / axis.length()
	var along := axis.normalized()
	for side in [-1, 1]:
		var radial: Vector3 = along*slope + Vector3.BACK.cross(along)*side*sqrt(1.0 - slope*slope)
		_bike_tube(lot, rear + drive + radial*REAR_RADIUS, crank + drive + radial*FRONT_RADIUS,
				.006, p.steel, "drive chain")
	for joint in [rear, crank]:
		var scale := (REAR_RADIUS if joint == rear else FRONT_RADIUS) / hub.top_radius
		var disc := axle.scaled_local(Vector3(scale, .14, scale))
		lot.add(p.steel, hub, Transform3D(disc, joint + drive), "drive hub")
	var foot := at + Vector3(-.32, .013, -.16)
	_bike_tube(lot, crank, foot, .012, p.steel, "kickstand")
	lot.box(p.steel, foot, Vector3(.052, .026, .033), "kickstand shoe")

func _branch(lot: Lot, shape: CylinderMesh, a: Vector3, b: Vector3, radius: float, bark: Material, label: String) -> void:
	var axis := b - a
	var basis := Basis(Quaternion(Vector3.UP, axis.normalized()))
	lot.add(bark, shape, Transform3D(basis.scaled_local(Vector3(radius, axis.length(), radius)), (a+b)*.5), label)

func _young_tree(lot: Lot, at: Vector3, p: Dictionary, city: Node3D) -> void:
	# Four young oaks replace the costly mature-tree exports on these new plots.
	# One shared bark and one alpha-scissored leaf batch per park; no update node.
	var leaf := SurfaceTool.new()
	leaf.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Crop transparent margins. The mask stem starts at (0.07, 0.50).
	for uv in [Vector2(.06,.18), Vector2(.95,.18), Vector2(.95,.81), Vector2(.06,.81)]:
		leaf.set_normal(Vector3.BACK)
		leaf.set_uv(uv)
		leaf.set_uv2(uv)
		leaf.add_vertex(Vector3(uv.x - .07, uv.y - .5, 0))
	for index in [0, 2, 1, 0, 3, 2]: leaf.add_index(index)
	var blade := leaf.commit()
	# Each branch base is buried in the trunk or its parent branch.
	var branch_mesh := CylinderMesh.new()
	branch_mesh.top_radius = .55
	branch_mesh.bottom_radius = 1
	branch_mesh.height = 1
	branch_mesh.radial_segments = 6
	branch_mesh.rings = 0
	branch_mesh.cap_bottom = false
	var trunk := CylinderMesh.new()
	trunk.bottom_radius = .14
	trunk.top_radius = .065
	trunk.height = 2.75
	trunk.radial_segments = 8
	trunk.rings = 0
	lot.add(p.young_bark, trunk, Transform3D(Basis.IDENTITY, at + Vector3.UP*1.375), "young oak trunk")
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(lot.name + str(at))
	var phase := rng.randf_range(0, TAU)
	# Uneven whorls taper to a leader rooted just below the trunk cap.
	var collars := [1.65, 1.74, 1.94, 2.01, 2.24, 2.35, 2.51, 2.71]
	for branch in 8:
		var angle := phase + branch * 2.399963 + rng.randf_range(-.32, .32)
		var origin := at + Vector3.UP * (float(collars[branch]) + rng.randf_range(-.025, .025))
		var reach := rng.randf_range(.85, 1.1) - .38 * maxi(0, branch - 5)
		var tip := at + Vector3(cos(angle)*reach, 2.85 + branch*.125 + rng.randf_range(-.1,.1), sin(angle)*reach)
		_branch(lot, branch_mesh, origin, tip, .033, p.young_bark, "young oak branch")
		# Continue the limb, then alternate lateral shoots farther down its axis.
		var side := 1.0 if branch % 2 == 0 else -1.0
		for shoot in 4:
			var azimuth := angle + rng.randf_range(-.16, .16)
			if shoot > 0:
				azimuth += side * rng.randf_range(.65, 1.35)
				side = -side
			var start := origin.lerp(tip, 1.0 - shoot * rng.randf_range(.09, .135))
			var span := rng.randf_range(.32, .55)
			if branch == 7 and shoot == 0: span = .05
			var lift := rng.randf_range(.72, .94) if shoot == 0 else rng.randf_range(.46, .78)
			var end := start + Vector3(cos(azimuth)*span, lift, sin(azimuth)*span)
			_branch(lot, branch_mesh, start, end, .012, p.young_bark, "young oak twig")
			for blade_index in 12:
				var fraction := .16 + blade_index / 11.0 * .84
				var leaf_at := start.lerp(end, fraction)
				var heading := azimuth + blade_index * 2.399963
				var size := rng.randf_range(.22, .31) * (1.0 - .28 * smoothstep(.7, 1.0, fraction))
				var orientation := Basis(Vector3.UP, heading) * Basis(Vector3.BACK, rng.randf_range(-.35,.8))
				orientation *= Basis(Vector3.RIGHT, rng.randf_range(.55,1.52))
				lot.add(p.young_leaves, blade, Transform3D(orientation.scaled(size * Vector3.ONE), leaf_at), "young oak leaf spray")
	var ground := lot.to_global(at)
	city.trunks.append(Vector3(ground.x, .14, ground.z))
	city.canopy_camera_bounds.append(AABB(ground + Vector3(-1.85, 2.65, -1.85), Vector3(3.7, 2.4, 3.7)))

func _courtyard_gutter() -> ArrayMesh:
	# Local X runs along the eave. Fold a narrow rim around the open channel.
	var section := PackedVector2Array()
	for i in 9:
		section.append(Vector2.from_angle(-PI * i / 8) * .0625)
	for i in range(8, -1, -1):
		section.append(Vector2.from_angle(-PI * i / 8) * .057)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for i in section.size():
		var a := section[i]
		var b := section[(i + 1) % section.size()]
		for corner in [0, 1, 2, 0, 2, 3]:
			var point := a if corner < 2 else b
			var x := 3.57 if corner in [1, 2] else -3.57
			surface.set_uv(Vector2(x, i if corner < 2 else i + 1))
			surface.add_vertex(Vector3(x, point.y, point.x))
	# Flat stop ends close the trough just inside both bargeboards.
	for side in [-1, 1]:
		for i in 8:
			for point: Vector2 in [Vector2.ZERO, section[i + 1], section[i]]:
				surface.set_uv(point)
				surface.add_vertex(Vector3(side * 3.57, point.y, side * point.x))
	surface.generate_normals()
	surface.generate_tangents()
	surface.index()
	return surface.commit()

func _courtyard_drains(lot: Lot, steel: Material) -> void:
	var trough := _courtyard_gutter()
	var pipe := _downpipe([Vector2(-.12, 0), Vector2(5.43, 0), Vector2(5.49, .015),
			Vector2(5.58, .065), Vector2(5.64, .08), Vector2(5.71, .08)])
	var outlet := CylinderMesh.new()
	outlet.radial_segments = 8
	outlet.rings = 0
	outlet.top_radius = .068
	outlet.bottom_radius = .045
	outlet.height = .10
	outlet.cap_top = false
	outlet.cap_bottom = false
	var collar := CylinderMesh.new()
	collar.radial_segments = 8
	collar.rings = 0
	collar.top_radius = .052
	collar.bottom_radius = .052
	collar.height = .065
	for house in [-4.15, 4.15]:
		for side in [-1, 1]:
			var facing := Basis(Vector3.UP, side * PI * .5)
			var base := Vector3(house + side * 2.49, 0, -4.48)
			lot.add(steel, pipe, Transform3D(facing, base), "courtyard downpipe")
			var drain := base + Vector3(side * .08, 5.75, 0)
			lot.add(steel, outlet, Transform3D(facing, drain), "courtyard funnel")
			lot.add(steel, trough, Transform3D(facing, Vector3(drain.x, 5.83, -1.6)), "courtyard gutter")
			lot.box(steel, Vector3(drain.x - side*.067, 5.834, -1.6), Vector3(.018, .10, 7.12), "courtyard flashing")
			for y in [.65, 2.90, 5.15]:
				lot.add(steel, collar, Transform3D(facing, base + Vector3.UP*y), "courtyard collar")
				lot.box(steel, base + Vector3(-side*.07, y, 0), Vector3(.06, .04, .055), "courtyard bracket")

func _courtyard_homes(lot: Lot, palette: Dictionary) -> void:
	var p := _garden_palette(palette)
	p.frame = material("window trim", "#e5e3d3", .65, "paint")
	_use_mesh_maps(p.frame)
	p.frame.uv1_scale = Vector3(6, 4, 1)
	var metal := ShaderMaterial.new()
	metal.resource_name = "standing seam roof"
	metal.shader = preload("res://environment/hangar_roof.gdshader")
	metal.set_shader_parameter("zinc", Color("#465c5a"))
	_courtyard_drains(lot, p.steel)
	metal.set_shader_parameter("lining", Color("#cec9b8"))
	for side in [-1, 1]:
		var center := Vector3(side*4.15, 0, -1.6)
		var siding := ShaderMaterial.new()
		siding.resource_name = "courtyard timber cladding" if side < 0 else "courtyard ochre timber"
		siding.shader = preload("res://environment/villa_boards.gdshader")
		siding.set_shader_parameter("paint", Color("#75867b") if side < 0 else Color("#a47742"))
		siding.set_shader_parameter("origin", lot.to_global(center))
		# Keep the vertical courses continuous into the attic.
		siding.set_shader_parameter("first_lap", 8.0)
		siding.set_shader_parameter("course", .18)
		lot.box(p.stone, center + Vector3.UP*.14, Vector3(5.0, .28, 6.9), "courtyard house foundation")
		var size := Vector3(4.8, 5.7, 6.6)
		var wall := center + Vector3.UP * 3.1
		lot.box(siding, wall, size, "courtyard house shell")
		# Save the actual wall before batching. The collision box also includes the attic.
		courtyard_walls.append(AABB(wall - size * .5, size))
		# Include the pitched attic in the building envelope.
		lot.obstacle(center + Vector3.UP*3.825, Vector3(4.8, 7.15, 6.6), true)
		for x in [-2.38, 2.38]:
			for z in [-3.28, 3.28]:
				lot.box(p.frame, center + Vector3(x, 3.10, z), Vector3(.105, 5.70, .105), "courtyard corner trim")
		var gable := PrismMesh.new()
		gable.size = Vector3(4.8, 1.3, 6.6)
		lot.add(siding, gable, Transform3D(Basis.IDENTITY, center + Vector3.UP*6.60), "timber roof gable")
		var pitch := atan2(1.3, 2.4)
		for roof_side in [-1, 1]:
			var pose := Transform3D(Basis(Vector3.BACK, -roof_side*pitch).scaled_local(Vector3(2.93, .13, 7.15)), center + Vector3(roof_side*1.25, 6.60, 0))
			lot.add(metal, lot.unit_box, pose, "pitched metal roof")
			for end in [-1, 1]:
				var trim := Transform3D(Basis(Vector3.BACK, -roof_side*pitch).scaled_local(Vector3(2.93, .185, .065)),
						center + Vector3(roof_side*1.25, 6.565, end*3.604))
				lot.add(p.frame, lot.unit_box, trim, "courtyard bargeboard")
		lot.box(p.steel, center + Vector3.UP*7.30, Vector3(.20, .09, 7.16), "courtyard ridge cap")
		for y in [1.70, 4.65]:
			for z in [-1.6, 1.6]:
				for face in [-1, 1]:
					_window(lot, center + Vector3(face*2.42, y, z), face*PI*.5, p)
			if side > 0 and y > 3:
				for x in [-1.10, 1.10]:
					_window(lot, center + Vector3(x, y, -3.32), PI, p)
			else:
				_window(lot, center + Vector3(0, y, -3.32), PI, p, true)
		_window(lot, center + Vector3(1.1, 1.70, 3.32), 0, p)
		for x in [-1.10, 1.10]: _window(lot, center + Vector3(x, 4.65, 3.32), 0, p)
		var door := center + Vector3(-.85, 1.45, 3.40)
		lot.box(p.steel, door, Vector3(1.0, 2.4, .10), "courtyard entrance door")
		lot.add(apartment_glass, panes[0], Transform3D(Basis.from_scale(Vector3(.78, 1.50, 1)),
				door + Vector3(0, .21, .055)), "courtyard door glazing")
		lot.box(p.frame, door + Vector3(.31, -.10, .08), Vector3(.04, .30, .08), "courtyard door handle")
		lot.box(p.steel, center + Vector3(-.85, 2.82, 3.70), Vector3(1.5, .10, 1.0), "courtyard entrance canopy")
		# Follow the outer edge of the pitched roof and the canopy lip.
		Winter.string(lot, PackedVector3Array([
			center + Vector3(-2.50, 5.92, 3.68),
			center + Vector3(0, 7.27, 3.68),
			center + Vector3(2.50, 5.92, 3.68),
		]), 1 if side < 0 else 0)
		Winter.string(lot, PackedVector3Array([
			center + Vector3(-1.59, 2.84, 4.22),
			center + Vector3(-.11, 2.84, 4.22),
		]), 0)
		# Hang each star in one pane, clear of the vertical mullion.
		Winter.star(lot, Transform3D(Basis.IDENTITY, center + Vector3(side * 1.41, 5.12, 3.51)), .22)
		Winter.star(lot, Transform3D(Basis(Vector3.UP, PI), center + Vector3(-side * .54, 2.10, -3.51)), .28)
		lot.decks.append(Rect2(side*4.15-2.5, 1.75, 5.0, 4.9))
		_bench(lot, Vector3(side*4.15, .145, 5.5), p)
		_planter(lot, Vector3(side*6.9, 0, 7.6), Vector2(2.0, 1.1), p, true)
		_planter(lot, Vector3(side*4.15, 0, -6.5), Vector2(3.2, 1.2), p, true)
	# Shared route branches onto both private terraces; its centre stays open.
	lot.paths.append(Rect2(-.9, 3.8, 1.8, 4.2))
	lot.paths.append(Rect2(-1.65, 3.8, .75, 1.4))
	lot.paths.append(Rect2(.9, 3.8, .75, 1.4))
	# A slatted pergola over the left terrace, without a solid roof or extra light.
	for x in [-6.25, -2.05]:
		for z in [2.4, 6.1]:
			lot.box(p.wood, Vector3(x, 1.64, z), Vector3(.12, 2.75, .12), "courtyard pergola post")
			lot.obstacle(Vector3(x, 1.64, z), Vector3(.14, 2.75, .14))
	for z in [2.4, 6.1]:
		lot.box(p.wood, Vector3(-4.15, 3.0, z), Vector3(4.55, .20, .12), "pergola crossbeam")
	for index in 9:
		lot.box(p.wood, Vector3(-6.3+index*.5375, 3.11, 4.25), Vector3(.075, .14, 4.15), "pergola roof slat")

func _clay_pot() -> ArrayMesh:
	# Follow the outer wall, lip and inner wall down to the soil.
	var profile := PackedVector2Array([Vector2(.07, 0), Vector2(.093, .135),
			Vector2(.103, .135), Vector2(.103, .17), Vector2(.088, .17), Vector2(.085, .14)])
	var pot := SurfaceTool.new()
	pot.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SIDES := 16
	for band in profile.size() - 1:
		var step := profile[band+1] - profile[band]
		for i in SIDES + 1:
			var angle := TAU * i / SIDES
			var radial := Vector3(cos(angle), 0, sin(angle))
			for j in 2:
				var point := profile[band+j]
				pot.set_normal((radial * step.y - Vector3.UP * step.x).normalized())
				pot.set_uv(Vector2(float(i)/SIDES, float(band+j)/5.0))
				pot.add_vertex(radial * point.x + Vector3.UP * point.y)
			if i > 0:
				var base := (band * (SIDES+1) + i - 1) * 2
				for corner in [0, 2, 1, 1, 2, 3]:
					pot.add_index(base + corner)
	pot.generate_tangents()
	return pot.commit()

func _basil_leaf() -> ArrayMesh:
	# The midrib arches above the margins and bends down toward the tip.
	var blade := SurfaceTool.new()
	blade.begin(Mesh.PRIMITIVE_TRIANGLES)
	blade.set_color(Color("#638431"))
	blade.add_vertex(Vector3.ZERO)
	for section in [Vector3(.23, .10, .19), Vector3(.51, .14, .28), Vector3(.78, .09, .20)]:
		for side in [-1, 0, 1]:
			var midrib: bool = side == 0
			blade.set_color(Color("#a3bc52") if midrib else Color("#437032"))
			blade.add_vertex(Vector3(section.x, section.y - absf(side)*.077, section.z*side))
	blade.set_color(Color("#719d39"))
	blade.add_vertex(Vector3(1, -.06, 0))
	for index in [0,1,2, 0,2,3, 1,4,2, 2,4,5, 2,5,3, 3,5,6,
			4,7,5, 5,7,8, 5,8,6, 6,8,9, 7,10,8, 8,10,9]:
		blade.add_index(index)
	blade.generate_normals()
	return blade.commit()

func _seedlings(lot: Lot, bench: Vector3, p: Dictionary) -> void:
	var clay := material("herb garden clay", "#ba6848", .86, "mineral")
	var shape := _clay_pot()
	var soil := CylinderMesh.new()
	soil.height = .014
	soil.bottom_radius = .085
	soil.top_radius = .086
	soil.radial_segments = 16
	soil.rings = 0
	soil.cap_bottom = false
	var blade := _basil_leaf()
	var basil := material("basil leaves", "#91a17d", .78, "")
	basil.vertex_color_use_as_albedo = true
	basil.vertex_color_is_srgb = true
	basil.cull_mode = BaseMaterial3D.CULL_DISABLED
	for pot in 5:
		var base := bench + Vector3(-.65+pot*.32, .05, 0)
		lot.add(clay, shape, Transform3D(Basis.IDENTITY, base), "seedling pot")
		lot.add(p.soil, soil, Transform3D(Basis.IDENTITY, base+Vector3.UP*.14), "pot soil")
		var stem := base + Vector3.UP*.145
		var height := .09 + .022 * ((pot*3)%5)
		lot.box(p.leaf, stem + Vector3.UP * height*.5, Vector3(.009, height, .009), "herb stem")
		var pairs := 2 + floori(((pot*3)%5) * .5)
		for level in pairs:
			var growth := float(level) / (pairs - 1)
			var joint := stem + Vector3.UP * height * lerpf(.38, .98, growth)
			for side in 2:
				var tilt := Basis(Vector3.UP, pot*1.3 + level*PI*.5 + side*PI) * Basis(Vector3.BACK, .24 + growth*.48)
				var length := lerpf(.095, .052, growth) * (.93 if side == 0 else 1.0)
				lot.add(basil, blade, Transform3D(tilt.scaled_local(Vector3.ONE*length), joint), "herb leaf")

func _gap_garden(lot: Lot, p: Dictionary, reading: bool) -> void:
	# Existing tree centre is (0,5). Route is offset beyond its trunk/low branches.
	p = _garden_palette(p)
	lot.paths.append(Rect2(1.7, -7.5, 1.6, 15.5))
	lot.paths.append(Rect2(-3.1, -7.5, 4.8, 4.5))
	# All these pieces have box UVs. Keep material overrides local to this lot.
	for key in (["wood", "frame", "roof", "steel"] if reading else ["wood"]):
		var finish: StandardMaterial3D = p[key].duplicate()
		_use_mesh_maps(finish)
		p[key] = finish
	for row in 3:
		_planter(lot, Vector3(-2.2, 0, -.5+row*3.6), Vector2(1.25, 2.0), p, true)
	_bench(lot, Vector3(-.6, .145, -4.5), p)
	for x in [-2.8, 1.15]:
		for z in [-7.3, -3.2]:
			lot.box(p.wood, Vector3(x, 1.60, z), Vector3(.10, 2.7, .10), "garden pergola post")
			lot.obstacle(Vector3(x, 1.60, z), Vector3(.12, 2.7, .12))
	for z in [-7.3, -3.2]:
		lot.box(p.wood, Vector3(-.825, 2.96, z), Vector3(4.2, .16, .12), "garden pergola beam")
	for slat in 8:
		lot.box(p.wood, Vector3(-2.85+slat*.58, 3.06, -5.25), Vector3(.07, .13, 4.4), "garden pergola slat")
	if reading:
		# Weatherproof book-swap cabinet; spines are colours rather than literal text.
		var accent := material("reading garden blue", "#467780", .8, "wood")
		accent.detail_uv_layer = BaseMaterial3D.DETAIL_UV_1
		accent.uv2_triplanar = false
		var label := QuadMesh.new()
		var cabinet := Vector3(-.65, 1.22, -2.20)
		lot.box(accent, cabinet + Vector3(0, 0, -.12), Vector3(1.10, 1.2, .08), "book cabinet back")
		for side in [-1, 1]:
			lot.box(p.frame, cabinet + Vector3(side*.54, 0, .16), Vector3(.07, 1.25, .48), "book cabinet side")
		for shelf in [-.58, 0.0, .58]:
			lot.box(p.wood, cabinet + Vector3(0, shelf, .16), Vector3(1.12, .06, .48), "book shelf")
		var covers := [p.flower, accent, p.roof, p.wood, accent]
		for row in 2:
			var shelf := -.55 + row*.58
			for book in 8:
				var height := .32 + .031 * ((book*3 + row*2) % 5)
				var width := .078 + .009 * ((book + row) % 4)
				var spine := .31 + .012 * ((book*3 + row) % 4)
				var x := (book - 3.5)*.123
				lot.box(covers[(book + row*2)%5], cabinet + Vector3(x, shelf+height*.5, spine-.13),
						Vector3(width, height, .26), "book spine")
				lot.add(p.frame, label, Transform3D(Basis.from_scale(Vector3(width*.79, .043, 1)),
						cabinet + Vector3(x, shelf+.078, spine+.002)), "book label")
		# The glazed door sits inside the rain cap and clears both shelves.
		for side in [-1, 1]:
			lot.box(accent, cabinet + Vector3(side*.512, 0, .422), Vector3(.076, 1.21, .04), "library stile")
			lot.box(accent, cabinet + Vector3(0, side*.57, .422), Vector3(.948, .07, .04), "library rail")
			lot.box(p.steel, cabinet + Vector3(-.535, side*.42, .445), Vector3(.046, .105, .014), "library hinge")
		lot.box(p.steel, cabinet + Vector3(.51, 0, .458), Vector3(.032, .15, .034), "library pull")
		var pane := StandardMaterial3D.new()
		pane.resource_name = "library glazing"
		pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pane.albedo_color = Color(.48, .72, .82, .15)
		pane.roughness = .17
		lot.add(pane, QuadMesh.new(), Transform3D(Basis.from_scale(Vector3(.96, 1.08, 1)),
				cabinet + Vector3(0, 0, .42)), "library pane")
		lot.box(p.roof, cabinet + Vector3(0, .67, .16), Vector3(1.32, .09, .64), "book cabinet rain cap")
		for x in [-.38, .38]:
			lot.box(p.steel, Vector3(cabinet.x+x, .32, cabinet.z), Vector3(.06, .64, .15), "book cabinet leg")
		lot.obstacle(Vector3(cabinet.x, 1.0, cabinet.z+.16), Vector3(1.32, 1.9, .64))
	else:
		# A shared potting bench with lower storage and small clay seedling pots.
		var bench := Vector3(-.35, .99, -2.20)
		lot.box(p.wood, bench, Vector3(2.0, .10, .7), "potting bench top")
		lot.box(p.wood, bench + Vector3(0, -.50, 0), Vector3(1.88, .07, .64), "potting bench lower shelf")
		for x in [-.86, .86]:
			for z in [-.23, .23]:
				lot.box(p.steel, bench + Vector3(x, -.52, z), Vector3(.05, .94, .05), "potting bench leg")
		_seedlings(lot, bench, p)
		lot.obstacle(bench - Vector3.UP*.10, Vector3(2.0, 1.2, .7))
