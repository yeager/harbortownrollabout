extends SceneTree
## Protect existing map/quest destinations and account for external path/tree meshes.
func _initialize() -> void:
	create_timer(240, true, false, true).timeout.connect(func(): quit(1))
	run.call_deferred()

func mesh_cost(mesh: MeshInstance3D) -> Dictionary:
	var triangles := 0
	for surface in mesh.mesh.get_surface_count():
		var arrays: Array = mesh.mesh.surface_get_arrays(surface)
		var count: int = arrays[Mesh.ARRAY_INDEX].size() if arrays[Mesh.ARRAY_INDEX] != null else 0
		if count == 0: count = arrays[Mesh.ARRAY_VERTEX].size()
		triangles += count / 3
	return {"surfaces": mesh.mesh.get_surface_count(), "triangles": triangles}

func check_gable_finish(gable: MeshInstance3D, wall: MeshInstance3D, direction: int) -> void:
	assert(gable.material_override == wall.material_override)
	var top := gable.mesh.surface_get_arrays(0)
	var base := wall.mesh.surface_get_arrays(0)
	var matched := 0
	for i in 3:
		assert(absf(top[Mesh.ARRAY_TANGENT][4 * i + 2] + direction) < .001)
		var point: Vector3 = gable.position + top[Mesh.ARRAY_VERTEX][i]
		for j in base[Mesh.ARRAY_VERTEX].size():
			if base[Mesh.ARRAY_NORMAL][j].x * direction < .99:
				continue
			if point.distance_to(wall.position + base[Mesh.ARRAY_VERTEX][j]) < .001:
				assert(top[Mesh.ARRAY_TEX_UV][i].distance_to(base[Mesh.ARRAY_TEX_UV][j]) < .001)
				matched += 1
	assert(matched == 2, "Both eaves must meet the side wall without a plaster seam")

func check_pipe_clearance(game: Node) -> void:
	var yard := game.find_child("PoliceVehicleYard", true, false) as Node3D
	assert(yard)
	var checked := 0
	for part: MeshInstance3D in yard.find_children("*", "MeshInstance3D", true, false):
		var bounds := part.global_transform * part.get_aabb()
		if absf(bounds.get_center().z + 34.3) > .01:
			continue
		checked += 1
		for joint in 4:
			var base := Vector3(-39.3 + joint*5.4, 0, -34.41)
			var envelope := AABB(base - Vector3(.049, 0, .049), Vector3(.098, 3, .098))
			assert(not bounds.intersects(envelope), "Police yard fence intersects a pipe collar")
	assert(checked >= 3, "Missing rear fence geometry")

func check_row_shelter(row: Node3D) -> void:
	var metal := row.get_node("Infill painted metal") as MeshInstance3D
	var faces := metal.mesh.get_faces()
	for house in 5:
		var x := -42.0 + house * 5.4
		for offset in [-.45, 0.0, .45]:
			var heights := PackedFloat32Array()
			for depth in [3.7, 4.3]:
				var origin := Vector3(x + offset, 0, -38 - depth)
				var height := INF
				for i in range(0, faces.size(), 3):
					var hit = Geometry3D.ray_intersects_triangle(origin, Vector3.UP, faces[i], faces[i+1], faces[i+2])
					if hit != null:
						height = minf(height, hit.y)
				assert(height > 2.3 and height < 2.5, "Maintain headroom across the door")
				heights.append(height)
			assert(heights[0] > heights[1] + .04, "Drain toward the street")
	var brick := row.get_node("Infill chimney brick") as MeshInstance3D
	var plinth := brick.mesh.get_faces()
	var finish := brick.mesh.surface_get_material(0) as ShaderMaterial
	assert(finish and finish.shader == preload("res://environment/library_brick.gdshader"))
	assert(finish.get_shader_parameter("mortar_recess") > 0.0)
	# Probe the outside of each round pipe and both wider retaining collars.
	for joint in 4:
		for face in [-1, 1]:
			var outward: Vector3 = Vector3.BACK * face
			for height: float in [.74, 2.3, 3.92, 4.7]:
				var center := Vector3(-39.3 + joint*5.4, 0, -38 + face*(3.71 if height > 4 else 3.59))
				for offset: float in [0, .04]:
					var origin := center + Vector3(offset, height, 0) + outward*.2
					var radius := 0.0
					for i in range(0, faces.size(), 3):
						var hit = Geometry3D.ray_intersects_triangle(origin, -outward, faces[i], faces[i+1], faces[i+2])
						if hit != null:
							radius = maxf(radius, outward.dot(hit-center))
					var expected := .049 if height in [.74, 3.92] else .045
					assert(absf(Vector2(offset,radius).length()-expected) < .006, "Downpipe or collar profile changed")
	for end in [-1, 1]:
		var corner := Vector3(-31.2 + end * 13.485, .42, -41.535)
		assert(Array(plinth).any(func(v): return v.distance_to(corner) < .001))

func check_tiled_roof(roof: MeshInstance3D) -> void:
	assert(mesh_cost(roof).surfaces == 1 and mesh_cost(roof).triangles == 52)
	var finish := roof.mesh.surface_get_material(0) as StandardMaterial3D
	assert(finish.albedo_texture.get_image().has_mipmaps())
	assert(finish.normal_enabled and finish.normal_texture.get_image().has_mipmaps())
	var arrays := roof.mesh.surface_get_arrays(0)
	var corners := [{}, {}]
	for i in arrays[Mesh.ARRAY_VERTEX].size():
		var normal: Vector3 = arrays[Mesh.ARRAY_NORMAL][i]
		var point: Vector3 = arrays[Mesh.ARRAY_VERTEX][i]
		# Exclude the two short folded edges of the ridge cap.
		if normal.y < .8 or absf(normal.z) < .3 or absf(absf(point.z + 38.0) - .15) < .001:
			continue
		var uv: Vector2 = arrays[Mesh.ARRAY_TEX_UV][i]
		# Four courses per vertical repeat. Both eaves must end at course twelve.
		assert(is_equal_approx(uv.y, 3.0 if point.y < 5.65 else 0.0))
		assert(is_equal_approx(uv.x, 15.0) or is_zero_approx(uv.x))
		corners[int(normal.z > 0)][uv] = true
	assert(corners[0].size() == 4 and corners[1].size() == 4)
	# The cap must close the former notch at each exposed slope end.
	var faces := roof.mesh.get_faces()
	for end in [-1, 1]:
		var start := Vector3(-31.2 + end * 14, 6.48, -38)
		var sealed := false
		for i in range(0, faces.size(), 3):
			var hit = Geometry3D.ray_intersects_triangle(start, Vector3.LEFT * end, faces[i], faces[i+1], faces[i+2])
			if hit != null and (hit.x + 31.2) * end > 13.58:
				sealed = true
		assert(sealed)

func check_oak_bark(mesh: MeshInstance3D) -> void:
	var arrays := mesh.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
	assert(tangents.size() == points.size() * 4)
	assert(mesh.mesh.surface_get_material(0).shader == preload("res://environment/young_oak_bark.gdshader"))
	# Both trunk bases need independent, complete wraps after lot batching.
	for x in [-5.7, 5.7]:
		var ring := {}
		for i in points.size():
			if absf(points[i].x - x) < .15 and is_zero_approx(points[i].y) and is_equal_approx(uv[i].y, .5):
				ring[uv[i].x] = points[i]
		for segment in 9: assert(ring.has(segment / 8.0))
		assert(ring[0.0].is_equal_approx(ring[1.0]))

func check_oak_leaves(mesh: MeshInstance3D) -> void:
	var arrays := mesh.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bark := mesh.get_parent().get_node("Infill young oak bark") as MeshInstance3D
	var wood: PackedVector3Array = bark.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	assert(points.size() == 2 * 32 * 12 * 4)
	assert(mesh.mesh.surface_get_material(0).get_shader_parameter("pin_leaf_base"))
	var mask: Texture2D = mesh.mesh.surface_get_material(0).get_shader_parameter("leaf_silhouette")
	assert(mask == preload("res://environment/young_oak_spray.svg"))
	var image := mask.get_image()
	assert(image.has_mipmaps(), "Retain the oak spray at distance")
	assert(image.get_pixel(18, 128).a > .42, "The common stem must reach the twig")
	var bounds := image.get_used_rect()
	assert(Rect2i(16, 47, 227, 160).encloses(bounds), "Keep every lobe within the cropped card")
	for twig in 64:
		var stems := PackedVector3Array()
		for leaf in 12:
			var i := (twig * 12 + leaf) * 4
			var length := points[i].distance_to(points[i+1])
			assert(length <= .277, "Keep oak cards below one sixth of a 1.8 m bench")
			if leaf == 11: assert(length <= .200, "Tip sprays should be smaller")
			# Recover the mask stem at UV2 (0.07, 0.50) on the transformed quad.
			var uv: Vector2 = arrays[Mesh.ARRAY_TEX_UV2][i]
			var span: Vector2 = arrays[Mesh.ARRAY_TEX_UV2][i+2] - uv
			var weight := (Vector2(.07,.5) - uv) / span
			stems.append(points[i] + (points[i+1]-points[i])*weight.x + (points[i+3]-points[i])*weight.y)
		for index in 12:
			assert(stems[index].distance_to(stems[0].lerp(stems[11], index/11.0)) < .001)
		var nearest := INF
		for point in wood: nearest = minf(nearest, point.distance_squared_to(stems[11]))
		assert(nearest < .008*.008, "Terminal leaf must meet the twig cap")

func check_mesh_maps(infill: Node3D) -> void:
	var all_trim := ["standing seam roof", "graphite steel", "window trim", "sandstone", "warm timber"]
	var batches := {
		"north_cream": all_trim, "north_clay": all_trim, "west_workshop": all_trim,
		"Venue": ["standing seam roof", "graphite steel", "window trim", "sandstone"],
		"western_courtyard_homes": ["warm timber", "graphite steel", "window trim", "sandstone"],
		"western_reading_garden": ["standing seam roof", "graphite steel", "window trim", "warm timber"],
		"western_herb_garden": ["warm timber"],
		"north_pavilion": ["standing seam roof", "graphite steel", "warm timber"],
	}
	for site in batches:
		for label in batches[site]:
			var section := infill.get_node(site + "/Infill " + label) as MeshInstance3D
			var finish := section.get_active_material(0) as StandardMaterial3D
			assert(not finish.detail_enabled and not finish.uv2_triplanar)
			assert(finish.albedo_texture and finish.normal_enabled and finish.normal_texture and finish.roughness_texture)
			assert(finish.albedo_texture == finish.detail_albedo and finish.normal_texture == finish.detail_normal)
			assert(finish.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN)

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var infill = game.city_infill
	var wall_edge := -44.65
	var wall_count := 0
	for core: MeshInstance3D in game.building_occluder_cores:
		if core.position.z != -38 or not is_equal_approx(core.position.y, 2.35): continue
		var shell := core.transform * core.get_aabb()
		assert(absf(shell.position.x - wall_edge) < .0001, "Party walls must meet")
		var plaster := core.get_active_material(0) as StandardMaterial3D
		assert(plaster.albedo_texture and plaster.normal_enabled and plaster.normal_texture and plaster.roughness_texture)
		assert(not plaster.detail_enabled and not plaster.uv2_triplanar)
		wall_edge = shell.end.x
		wall_count += 1
	assert(wall_count == 5 and absf(wall_edge + 17.75) < .0001)
	var gables := game.find_children("Townhouse gable walls*", "MeshInstance3D", false, false) as Array
	assert(gables.size() == 2)
	for gable: MeshInstance3D in gables:
		var points := gable.mesh.get_faces()
		assert(points.size() == 3)
		var direction := -1 if gable.position.x < -31.2 else 1
		check_gable_finish(gable, game.townhouse_shells[0 if direction < 0 else -1], direction)
		assert(absf(gable.position.x + 31.2 - direction*13.45) < .0001)
		assert((points[2]-points[0]).cross(points[1]-points[0]).x * direction > 0)
	var townhouses = infill.get_node("Townhouse details")
	check_tiled_roof(townhouses.get_node("Infill clay roofs"))
	check_row_shelter(townhouses)
	check_pipe_clearance(game)
	var trim: Dictionary = townhouses.get_meta("semantic_parts")
	assert(trim["roof slope"] == 2 and trim.ridge == 1 and trim.gutter == 2)
	assert(trim["brick plinth"] == 1 and trim["entrance canopy"] == 5)
	assert(trim["canopy bracket"] == 10 and trim["canopy drip edge"] == 5)
	assert(trim.chimney == 5 and trim["chimney cap"] == 5)
	assert(trim.downpipe == 8 and trim["pipe collar"] == 16 and trim["pipe support"] == 16)
	assert(trim.entrance == 10 and trim["door pane"] == 10)
	assert(trim["window pane"] == 48 and trim.mullion == 48 and trim.sill == 48)
	assert(trim["lever plate"] == 10 and trim["door lever"] == 10 and trim["letter plate"] == 10)
	assert(trim["door glazing bar"] == 6)
	var ivory := townhouses.get_node("Infill ivory trim") as MeshInstance3D
	assert(mesh_cost(ivory).surfaces == 1 and mesh_cost(ivory).triangles <= 1920)
	for batch: MeshInstance3D in [ivory, townhouses.get_node("Infill painted metal")]:
		var data := batch.mesh.surface_get_arrays(0)
		var used := {}
		for index in data[Mesh.ARRAY_INDEX]:
			used[index] = true
		assert(used.size() == data[Mesh.ARRAY_VERTEX].size(), "Unused townhouse profile vertices")
	var hardware := ivory.mesh.get_faces()
	var row_glass := townhouses.get_node("Infill apartment panes") as MeshInstance3D
	assert(row_glass.mesh.surface_get_material(0) == infill.apartment_glass)
	assert(mesh_cost(row_glass).triangles == 116)
	var glass_arrays := row_glass.mesh.surface_get_arrays(0)
	for house in 5:
		var x := -42.0 + house * 5.4
		for side in [-1, 1]:
			var door_corners := 0
			for i in glass_arrays[Mesh.ARRAY_VERTEX].size():
				var v: Vector3 = glass_arrays[Mesh.ARRAY_VERTEX][i]
				if absf(v.x - x) < .35 and absf(v.z + 38 - side * 3.665) < .001:
					assert(glass_arrays[Mesh.ARRAY_NORMAL][i].z * side > .99)
					door_corners += 1
			assert(door_corners == 4, "Expected outward-facing door glass on both sides")
			# Test actual submitted corners on each face, including mirrored handles.
			var lever_tip := Vector3(x + side * .248, 1.0585, -38 + side * 3.7375)
			var letter_corner := Vector3(x + .145, .851, -38 + side * 3.674)
			assert(Array(hardware).any(func(v): return v.distance_to(lever_tip) < .001))
			assert(Array(hardware).any(func(v): return v.distance_to(letter_corner) < .001))
		var plate := Vector3(x, 2.38, -34.46)
		assert(game.address_signs.entries.any(func(entry): return entry.at.distance_to(plate) < .001))
	check_mesh_maps(infill)
	var apartment_count := 0
	for site: Dictionary in infill.SITES:
		if site.kind != "home": continue
		var home = infill.get_node(site.id)
		var parts: Dictionary = home.get_meta("semantic_parts")
		assert(parts["sign fascia"] == 1)
		var wall := home.get_node("Infill plaster " + site.id) as MeshInstance3D
		var render := wall.mesh.surface_get_material(0) as StandardMaterial3D
		assert(render.normal_enabled and render.normal_texture and render.roughness_texture)
		var data := wall.mesh.surface_get_arrays(0)
		var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
		assert(indices.size() == 72)
		for index in range(0, indices.size(), 3):
			var a := indices[index]
			for b in [indices[index+1], indices[index+2]]:
				var metres: float = data[Mesh.ARRAY_VERTEX][a].distance_to(data[Mesh.ARRAY_VERTEX][b])
				var repeats: float = data[Mesh.ARRAY_TEX_UV][a].distance_to(data[Mesh.ARRAY_TEX_UV][b])
				assert(is_equal_approx(repeats, metres * 1.5))
		var shop_label := home.get_node("Localized infill shop sign") as Label3D
		assert(shop_label.position.z > 5.84 and is_equal_approx(shop_label.position.y, 2.98))
		assert(shop_label.text == infill.tr(site.shop))
		var steel_bays := 2 if site.id == "west_workshop" else 0
		assert(parts.get("steel glazing bar", 0) == 2 * steel_bays)
		assert(parts.get("steel transom", 0) == steel_bays)
		assert(parts.get("timber transom", 0) == (2 if site.id == "north_cream" else 0))
		assert(parts.get("apartment transom", 0) == (3 if site.id == "west_workshop" else 0))
		var joinery := "window trim"
		if site.id == "north_cream": joinery = "warm timber"
		if site.id == "west_workshop": joinery = "graphite steel"
		var frames := home.get_node("Infill " + joinery) as MeshInstance3D
		var frame_points: PackedVector3Array = frames.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		assert(Array(frame_points).any(func(v): return v.distance_to(Vector3(1.225, 5.96, 4.56)) < .001))
		assert(parts.sidelight == 2 and parts["shop door"] == 1)
		assert(parts["door pull"] == 1 and parts["pull bracket"] == 2 and parts["door kick plate"] == 1)
		var surround := home.get_node("Infill window trim") as MeshInstance3D
		var door_hardware: PackedVector3Array = surround.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var grip_points := 0
		for point in door_hardware:
			if point.z < 4.68 or point.z > 4.73 or point.y > 1.65 or point.y < 1.0: continue
			assert(point.x > .415 and point.x < .525, "Pull must clear glass and stay on stile")
			if point.z > 4.705:
				grip_points += 1
		assert(grip_points > 0)
		for y in [1.08, 1.56]:
			assert(Array(door_hardware).any(func(v): return v.distance_to(Vector3(.456, y-.019, 4.624)) < .001))
		assert(parts["balcony door"] == (site.floors - 2) * 2 + 1)
		assert(parts["terrace return"] == 6)
		assert(parts["window sill"] + parts["balcony door"] == site.floors * 10 - 1, "No sill through doors")
		var pane := home.get_node("Infill apartment panes") as MeshInstance3D
		assert(mesh_cost(pane).triangles == (parts["window sill"] + parts["balcony door"] + 4) * 2)
		var occupancy: PackedVector2Array = pane.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
		assert(Array(occupancy).any(func(state): return state.y == 0))
		assert(Array(occupancy).any(func(state): return state.y > .99))
		# Check actual pane corners at each slab and the single recessed terrace.
		var corners: PackedVector3Array = pane.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var marked := 0
		for i in corners.size():
			var v := corners[i]
			var entrance := absf(v.x) < 1.3 and v.z > 4.55 and v.y < 2.6
			assert((occupancy[i].x < 0) == entrance, "Mark only the door and its sidelights")
			if entrance: marked += 1
		assert(marked == 12)
		for level in range(1, site.floors):
			var terrace: bool = level == site.floors - 1
			var deck := 3.65 + 3.0 * (level - 1) + (.08 if terrace else 0.0)
			for center_x in ([0.0] if terrace else [-3.5, 3.5]):
				for edge in [-1, 1]:
					var expected := Vector3(center_x + edge * 1.135, deck + .12, 2.963 if terrace else 4.563)
					assert(Array(corners).any(func(v): return v.distance_to(expected) < .002),
							"Missing full-height glass above a balcony or terrace")
		apartment_count += 1
	assert(apartment_count == 3)
	var workshop = infill.get_node("west_workshop")
	var display: Dictionary = workshop.get_meta("semantic_parts")
	assert(display["bicycle tyre"] == 4 and display["bicycle stays"] == 12)
	assert(display["seat post"] == 2 and display["kickstand shoe"] == 2)
	assert(display.pedal == 4 and display["drive chain"] == 4)
	assert(display.mudguard == 4 and display["mudguard stay"] == 8)
	assert(display["bicycle hub"] == 4 and display["drive hub"] == 4)
	var tyres := workshop.get_node("Infill cycle rubber") as MeshInstance3D
	var rubber := tyres.mesh.surface_get_material(0) as StandardMaterial3D
	assert(rubber.metallic == 0 and rubber.roughness >= .8)
	assert(rubber.normal_enabled and rubber.normal_texture != null and rubber.roughness_texture != null)
	var vertices: PackedVector3Array = tyres.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	assert(display["handlebar grip"] == 4)
	var bike_metal := workshop.get_node("Infill graphite steel") as MeshInstance3D
	var drive_points: PackedVector3Array = bike_metal.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for z in [9.5, 10.5]:
		for gear in [Vector3(2.54, .595, .038), Vector3(2.98, .545, .085)]:
			var rim_points := 0
			for point in drive_points:
				if absf(point.z - (z + .076 + .135*.07)) > .0001: continue
				if absf(Vector2(point.x - gear.x, point.y - gear.y).length() - gear.z) < .0001:
					rim_points += 1
			assert(rim_points >= 10, "Check display sprocket radius and chain alignment")
		for x in [2.54, 3.66]:
			var contact := INF
			for v in vertices:
				if absf(v.x - x) < .02 and absf(v.z - z) < .03:
					contact = minf(contact, v.y)
			assert(absf(contact - .265) < .001, "Display tyre must meet the paving")
	var rack_bounds: AABB = workshop.props.back()
	assert(rack_bounds.has_point(Vector3(3.1, .7, 10.0)))
	assert(not rack_bounds.has_point(Vector3(3.1, .7, 11.6)), "Clear the former rack position")
	# Verify the merged geometry at each individual foot, including courtyard decks.
	for site: Dictionary in infill.SITES:
		if site.kind == "salon": continue
		var plot = infill.get_node(site.id)
		var steel := plot.get_node("Infill graphite steel") as MeshInstance3D
		var points: PackedVector3Array = steel.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var benches: Dictionary = {
			"home": [3.0, 7.2, 0.0], "courtyard": [4.15, 5.5, .265],
			"rain": [4.4, 4.6, 0.0], "pavilion": [2.2, -.8, .265],
			"gap_garden": [0.0, -4.5, .265],
		}
		var layout: Array = benches[site.kind]
		for seat_x in ([-.6] if site.kind == "gap_garden" else [-layout[0], layout[0]]):
			for offset in [-.65, .65]:
				var foot := Vector3(seat_x + offset + .04, layout[2], layout[1] + .2)
				assert(Array(points).any(func(v): return v.distance_to(foot) < .001), "Floating bench at " + site.id)
		if site.kind == "gap_garden":
			var fixture: AABB = plot.props.back()
			for planter in plot.props.slice(0, 3):
				assert(not fixture.intersects(planter), "Garden furniture overlaps planting")
			assert(is_zero_approx(steel.get_aabb().position.y))
		if site.id == "western_reading_garden":
			var cabinet := Vector3(-.65, 1.22, -2.20)
			var glass := plot.get_node("Infill library glazing") as MeshInstance3D
			var pane_z := glass.get_aabb().position.z - cabinet.z
			assert(is_equal_approx(pane_z, .42))
			var cabinet_trim := plot.get_node("Infill window trim") as MeshInstance3D
			var labels := 0
			for vertex: Vector3 in cabinet_trim.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				var local := vertex - cabinet
				if is_equal_approx(absf(local.x), .505) or is_equal_approx(absf(local.x), .575): continue
				assert(absf(local.x) < .474 and absf(local.y) < .535)
				assert(local.z > .26 and local.z < pane_z - .06, "Spine label must clear the pane")
				labels += 1
			assert(labels == 16 * 4)
			assert(plot.get_meta("semantic_parts")["book spine"] == 16)
		if site.id == "western_herb_garden":
			var pots := plot.get_node("Infill herb garden clay") as MeshInstance3D
			var herb_parts: Dictionary = plot.get_meta("semantic_parts")
			assert(herb_parts["pot soil"] == 5 and herb_parts["herb stem"] == 5 and herb_parts["herb leaf"] == 28)
			var basil := plot.get_node("Infill basil leaves") as MeshInstance3D
			assert(mesh_cost(basil).triangles == 28 * 12)
			var blades: PackedVector3Array = basil.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var soil := plot.get_node("Infill garden soil") as MeshInstance3D
			var foliage := plot.get_node("Infill garden leaves") as MeshInstance3D
			var dirt: PackedVector3Array = soil.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var sprouts: PackedVector3Array = foliage.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for i in 5:
				var pos := Vector3(-1.0 + i*.32, 0, -2.20)
				var surface := -INF
				var root_y := INF
				var top := -INF
				for v in dirt:
					if absf(v.x-pos.x) < .1 and absf(v.z-pos.z) < .1: surface = maxf(surface, v.y)
				for v in sprouts:
					if absf(v.x-pos.x) < .13 and absf(v.z-pos.z) < .13:
						root_y = minf(root_y, v.y)
						top = maxf(top, v.y)
				assert(is_equal_approx(surface, 1.187) and surface < pots.get_aabb().end.y)
				assert(root_y <= surface and top > pots.get_aabb().end.y)
				var joints := 0
				for point in blades:
					if absf(point.x - pos.x) < .001 and absf(point.z - pos.z) < .001:
						assert(point.y > surface and point.y <= top)
						joints += 1
				assert(joints == [4, 6, 4, 8, 6][i], "Each basil leaf must meet its stem")
			var rims: PackedVector3Array = pots.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for pot in 5:
				var bottom := INF
				for point in rims:
					if absf(point.x - (-1.0 + pot * .32)) < .105: bottom = minf(bottom, point.y)
				assert(is_equal_approx(bottom, 1.04), "Pot must touch the worktop")
		if site.kind == "rain":
			var plants := plot.get_node("Infill rain sedge") as MeshInstance3D
			assert(plot.get_meta("semantic_parts")["rain sedge clump"] == 72)
			assert(plot.get_meta("semantic_parts")["sedge seed head"] == 72)
			assert(mesh_cost(plants).triangles == 72 * (14 * 3 + 8))
			for vertex in plants.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				assert(absf(absf(vertex.x) - 4.4) <= 2.1 and absf(vertex.z + 1) <= 3.35)
				# Include the seed head above the highest blade.
				assert(vertex.y >= .249 and vertex.y <= .25 + .606 * 1.52 + .0675)
			var stone := plot.get_node("Infill sandstone") as MeshInstance3D
			var paving: PackedVector3Array = stone.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for row in 4:
				for side in [-1, 1]:
					var corner := Vector3(side * 1.4 + .275, 0, -4 + row * 2.0 + .325)
					assert(Array(paving).any(func(v): return v.distance_to(corner) < .001), "Floating stepping stone")
			assert(is_equal_approx(plot.paths[0].end.y, plot.paths[1].position.y))
			assert(is_equal_approx(plot.paths[1].end.y, plot.paths[2].position.y))
	var additions: Array[AABB] = []
	for lot in infill.lots:
		for bounds: AABB in lot.buildings + lot.props:
			additions.append(lot.global_transform * bounds)
	var roof_samples := 0
	for index in infill.lots.size():
		if infill.SITES[index].kind != "courtyard": continue
		var lot = infill.lots[index]
		var details: Dictionary = lot.get_meta("semantic_parts")
		assert(details["courtyard bargeboard"] == 8 and details["courtyard ridge cap"] == 2)
		for part in ["gutter", "downpipe", "flashing", "funnel", "bracket", "collar"]:
			assert(details["courtyard " + part] == (12 if part in ["bracket", "collar"] else 4))
		var roof_steel := lot.get_node("Infill graphite steel") as MeshInstance3D
		assert(mesh_cost(roof_steel).surfaces == 1)
		var drains := Array(roof_steel.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
		for house in [-4.15, 4.15]:
			for face in [-1, 1]:
				var wall_x := float(house + face * 2.49)
				var gutter_x := float(house + face * 2.57)
				for target: Vector3 in [
					Vector3(wall_x, -.12, -4.435), Vector3(wall_x, 5.43, -4.435),
					Vector3(gutter_x, 5.71, -4.435), Vector3(gutter_x, 5.80, -4.412),
					Vector3(gutter_x, 5.7675, -5.17), Vector3(gutter_x, 5.7675, 1.97),
				]:
					assert(drains.any(func(v): return v.distance_to(target) < .001), "Missing drain joint at %s" % target)
		var court_trim := lot.get_node("Infill window trim") as MeshInstance3D
		var court_paint := court_trim.mesh.surface_get_material(0) as StandardMaterial3D
		assert(court_paint.albedo_texture == preload("res://art/surfaces/paint.png"))
		assert(not court_paint.detail_enabled and not court_paint.uv2_triplanar)
		var sill_corners := 0
		for normal: Vector3 in court_trim.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]:
			if absf(normal.y - cos(deg_to_rad(10))) < .001:
				sill_corners += 1
		assert(sill_corners == 4 * details["window sill"], "Each courtyard sill needs a pitched top")
		var slopes := lot.get_node("Infill standing seam roof") as MeshInstance3D
		assert(slopes.mesh.surface_get_material(0).shader == preload("res://environment/hangar_roof.gdshader"))
		assert(mesh_cost(slopes).triangles == 48)
		var glazing := lot.get_node("Infill apartment panes") as MeshInstance3D
		var panes: Array = glazing.mesh.surface_get_arrays(0)
		var side_corners := 0
		var rear_upper := Vector2i.ZERO
		for i in panes[Mesh.ARRAY_VERTEX].size():
			var point: Vector3 = panes[Mesh.ARRAY_VERTEX][i]
			if panes[Mesh.ARRAY_NORMAL][i].z < -.99 and point.y > 3:
				rear_upper[int(point.x > 0)] += 1
			if absf(panes[Mesh.ARRAY_NORMAL][i].x) < .99: continue
			var corner: Vector3 = panes[Mesh.ARRAY_VERTEX][i]
			# Allow another 25 cm from glass edge to sill end on the 6.6 m wall.
			assert(absf(corner.z + 1.6) + .25 < 3.3, "Courtyard sill crosses the wall corner")
			side_corners += 1
		assert(side_corners == 16 * 4 and mesh_cost(glazing).triangles == 58)
		assert(rear_upper == Vector2i(4, 8), "One green and two ochre upper rear windows")
		# Include the overhanging eaves and gable ends in the height check.
		for vertex: Vector3 in slopes.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var matches := 0
			for bounds: AABB in lot.buildings:
				var footprint := Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z)
				if footprint.grow(.30).has_point(Vector2(vertex.x, vertex.z)):
					assert(vertex.y <= bounds.end.y + .001, "Courtyard roof extends above building collision envelope")
					matches += 1
			assert(matches == 1)
			roof_samples += 1
	assert(roof_samples == 96)
	var chart = game.find_child("TownMapChart", true, false)
	assert(chart != null and chart.stops.size() >= 29)
	var destinations: Array[Vector3] = []
	for point: Vector3 in chart.stops: destinations.append(point)
	for point: Vector2 in game.STAR_SITES.values(): destinations.append(Vector3(point.x, 0, point.y))
	for stop: Vector3 in destinations:
		var clearance := Rect2(stop.x - 2, stop.z - 2, 4, 4)
		for obstacle in additions:
			assert(not clearance.intersects(Rect2(obstacle.position.x, obstacle.position.z, obstacle.size.x, obstacle.size.z)), "Existing destination obstructed by new infill: " + str(stop))
	var mixed_surface_pairs := 0
	var paving_parts: Array[Node] = get_nodes_in_group("infill_pedestrian_paths")
	for index in paving_parts.size():
		var first := paving_parts[index] as MeshInstance3D
		var first_bounds := first.global_transform * first.get_aabb()
		assert(absf(first_bounds.end.y - .065) < .0001, "Infill paving is not aligned with the sidewalk")
		for second_index in range(index + 1, paving_parts.size()):
			var second := paving_parts[second_index] as MeshInstance3D
			if first.get_meta("infill_lot") != second.get_meta("infill_lot"): continue
			if first.material_override != second.material_override: mixed_surface_pairs += 1
			var second_bounds := second.global_transform * second.get_aabb()
			var shared := Rect2(first_bounds.position.x, first_bounds.position.z, first_bounds.size.x, first_bounds.size.z).intersection(Rect2(second_bounds.position.x, second_bounds.position.z, second_bounds.size.x, second_bounds.size.z))
			assert(shared.get_area() < .0001, "Infill paving overlaps and may flicker")
	assert(mixed_surface_pairs > 0)
	var costs := {"paths": [], "trees": [], "destinations_clear": destinations.size(), "clearance_metres": 2.0, "roof_samples": roof_samples, "mixed_surface_pairs": mixed_surface_pairs}
	for paving: MeshInstance3D in get_nodes_in_group("infill_pedestrian_paths"):
		costs.paths.append(mesh_cost(paving))
	for site: Dictionary in infill.SITES:
		if site.kind not in ["rain", "pavilion"]: continue
		for x in [-5.7, 5.7]:
			var expected: Vector3 = site.at + Vector3(x, 0, -5.7)
			var found := false
			for trunk: Vector3 in game.trunks:
				if Vector2(trunk.x-expected.x, trunk.z-expected.z).length() < .001:
					found = true
			assert(found, "Missing young-tree collision registration")
	var tree_count := 0
	var pavilion = infill.get_node("north_pavilion")
	var shelter: Dictionary = pavilion.get_meta("semantic_parts")
	var supports := pavilion.get_node("Infill graphite steel") as MeshInstance3D
	assert(is_equal_approx(supports.get_aabb().position.y, .265), "Pavilion steelwork must start at paving height")
	assert(shelter["pavilion beam"] == 2 and shelter["pavilion windscreen"] == 3)
	for fitting in ["post base plate", "post shoe", "beam socket", "beam saddle", "windscreen mullion"]:
		assert(shelter[fitting] == 4)
	var fittings: PackedVector3Array = supports.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for x in [-3.9, 3.9]:
		for z in [-2.5, 2.5]:
			var plate := Vector3(x + .13, .265, z + .13)
			var saddle := Vector3(x + .16, 2.825, z + .12)
			assert(Array(fittings).any(func(v): return v.distance_to(plate) < .001))
			assert(Array(fittings).any(func(v): return v.distance_to(saddle) < .001))
	var cap := pavilion.get_node("Infill standing seam roof") as MeshInstance3D
	assert(cap.get_aabb().size.is_equal_approx(Vector3(8.7, .04, 6.1)))
	assert(is_equal_approx(cap.get_aabb().position.y, 3.29))
	assert(mesh_cost(cap).triangles == 12 and mesh_cost(supports).surfaces == 1)
	var screen := pavilion.get_node("Infill pavilion glass") as MeshInstance3D
	assert(mesh_cost(screen).triangles == 6)
	var screen_finish := screen.mesh.surface_get_material(0) as ShaderMaterial
	assert(screen_finish.shader == preload("res://environment/pavilion_glass.gdshader"))
	for night in [0.0, 1.0, 0.0]:
		infill.update_lights(night)
		assert(is_equal_approx(screen_finish.get_shader_parameter("night"), night))
	assert(infill.glass != null and infill.glass.emission_enabled, "Keep service courtyard glazing")
	var screen_bounds := screen.get_aabb()
	assert(is_equal_approx(screen_bounds.size.x, 7.8) and is_equal_approx(screen_bounds.position.z, -2.58))
	assert(pavilion.props.any(func(box): return box.has_point(screen_bounds.get_center())))
	assert(not pavilion.props.any(func(box): return box.has_point(Vector3(0, 1, 2.5))))
	for lot in infill.lots:
		var semantics: Dictionary = lot.get_meta("semantic_parts")
		tree_count += int(semantics.get("young oak trunk", 0))
		for mesh: MeshInstance3D in lot.find_children("*", "MeshInstance3D", true, false):
			var finish: Material = mesh.mesh.surface_get_material(0)
			if finish.resource_name.begins_with("young oak"):
				var part := mesh_cost(mesh)
				if finish.resource_name == "young oak bark":
					check_oak_bark(mesh)
					assert(part.triangles <= 1520, "Keep each pair of young oaks within the bark budget")
				if finish.resource_name == "young oak leaves": check_oak_leaves(mesh)
				part["material"] = finish.resource_name
				costs.trees.append(part)
	assert(tree_count == 4 and costs.trees.size() == 4)

	var output := OS.get_cache_dir().path_join("harbortown-city-infill-access-20261216.json")
	assert(DirAccess.make_dir_recursive_absolute(output.get_base_dir()) == OK)
	var report := FileAccess.open(output, FileAccess.WRITE)
	assert(report != null, "Could not open infill verification report")
	report.store_string(JSON.stringify(costs, "  "))
	report.close()
	print("INFILL_ACCESS_OK: ", destinations.size(), " existing destinations retain 2m clearance; ", costs.paths.size(), " paths and four young trees accounted")
	game._finish_quit(false)
