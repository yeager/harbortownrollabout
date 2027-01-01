extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	game._change_seat()
	var mall = game.shopping_center
	assert(mall.terrace_paving in game.ground_finishes and mall.terrace_paving != game.sidewalk_finish)
	var paved_sections := 0
	for surface: MeshInstance3D in mall.find_children("*", "MeshInstance3D", false, false):
		if surface.material_override == mall.terrace_paving:
			var area := surface.transform * surface.get_aabb()
			assert(absf(area.get_center().z) > mall.FLOOR_HALF_DEPTH or absf(area.get_center().x) > mall.FLOOR_HALF_WIDTH)
			assert(surface.global_transform * surface.get_aabb() in game.driving_surfaces)
			paved_sections += 1
	assert(paved_sections == 4)
	assert(mall.canopy_lights.size() == 6 and mall.parking_lights.size() == 2)
	assert(mall.exterior_opal != mall.opal)
	var indoor_energy: float = mall.opal.emission_energy_multiplier
	var outdoor_diffusers := 0
	for part: MeshInstance3D in mall.find_children("*", "MeshInstance3D", true, false):
		if part.material_override == mall.exterior_opal:
			assert(absf(part.position.z) > mall.WALL_Z)
			outdoor_diffusers += 1
	assert(outdoor_diffusers == 8)
	for night in [0.0, .44, 1.0, 0.0]:
		mall.update_lights(night)
		var factor := smoothstep(.10, .78, night)
		assert(is_equal_approx(mall.exterior_opal.emission_energy_multiplier, indoor_energy * factor))
		assert(is_equal_approx(mall.opal.emission_energy_multiplier, indoor_energy))
		for lamp in mall.canopy_lights + mall.parking_lights:
			assert(lamp.visible == (factor > 0.0))
			assert(is_equal_approx(lamp.light_energy, factor * (1.15 if lamp is SpotLight3D else 1.0)))
	var fixed_glass := 0
	var moving_glass := 0
	for prefix in ["Threshold", "Operator"]:
		var groups: Array[Node] = mall.find_children(prefix + " trim *", "Node3D", false, false)
		assert(groups.size() == 2)
		for group in groups:
			var counts: Dictionary = group.get_meta("semantic_parts")
			var triangles := 0
			for mesh: MeshInstance3D in group.get_children():
				triangles += mesh.mesh.get_faces().size() / 3
			if prefix == "Threshold":
				assert(group.get_child_count() == 1 and triangles == 12 * 12)
				assert(counts["Threshold traction rib"] == 9 and counts["Bevelled threshold shoulder"] == 2)
			else:
				assert(group.get_child_count() == 3 and triangles == 21 * 12)
				assert(counts["Aluminium door suspension track"] == 2 and counts["Cover captive screw"] == 4)
	for pane: MeshInstance3D in mall.find_children("*", "MeshInstance3D", true, false):
		if pane.material_override != mall.entry_glass:
			continue
		assert(pane.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		assert(is_equal_approx(pane.position.y, 1.40))
		if pane.get_parent() == mall:
			fixed_glass += 1
		else:
			assert(pane.get_parent() in mall.entrances[0].leaves or pane.get_parent() in mall.entrances[1].leaves)
			moving_glass += 1
	assert(fixed_glass == 4 and moving_glass == 4)
	assert(mall.find_children("Glass safety band*", "MeshInstance3D", true, false).is_empty())
	var rack_contacts := [0, 0, 0, 0]
	for part in mall.get_children():
		if not (part is MeshInstance3D and part.mesh is BoxMesh):
			continue
		var size: Vector3 = part.mesh.size
		var carton := is_equal_approx(size.x, .28) and is_equal_approx(size.z, .31)
		var spine := is_equal_approx(size.x, .029) and size.y >= .17
		if not (carton or spine):
			continue
		var base: float = part.position.y - size.y * .5
		var tier := roundi((base - .352) / .40)
		assert(is_equal_approx(base, .352 + tier * .40))
		rack_contacts[tier] += 1
	for count in rack_contacts:
		assert(count == 2 * (18 + 9))
	# Both entrance boards rest on the canopy lip. The lettering must face
	# outward beyond the lip to stay visible from the pedestrian approach.
	var boards := {}
	var lettering := {}
	for part in mall.get_children():
		if part is MeshInstance3D and part.mesh is BoxMesh and part.mesh.size.is_equal_approx(Vector3(6.15, .84, .12)):
			var bounds: AABB = part.transform * part.get_aabb()
			assert(is_equal_approx(bounds.position.y, 3.65))
			assert(is_equal_approx(absf(part.position.z) + bounds.size.z * .5, 11.35))
			boards[signf(part.position.z)] = part.position.y
		if part is Label3D and part.text == "Shopping centre":
			assert(absf(part.position.z) > 11.35 and absf(part.position.z) < 11.37)
			assert(part.basis.z.z * signf(part.position.z) > .99)
			lettering[signf(part.position.z)] = part.position.y
	assert(boards.size() == 2 and lettering == boards)
	for lamp: SpotLight3D in mall.sign_wash_lights:
		var ray := -lamp.basis.z
		var distance := (signf(lamp.position.z) * 11.35 - lamp.position.z) / ray.z
		assert(distance > 0 and distance < lamp.spot_range)
		assert(absf((lamp.position + ray * distance).y - 4.07) < .1)
	var folds: Node = mall.get_node("Roof folds")
	assert(folds.get_child_count() == 1 and folds.get_meta("semantic_parts")["Folded roof seam"] == 33)
	for side: float in [-1, 1]:
		var hardware: Node = mall.get_node("North canopy hardware" if side < 0 else "South canopy hardware")
		var fittings: Dictionary = hardware.get_meta("semantic_parts")
		assert(hardware.get_child_count() == 1 and fittings["Canopy tie rod"] == 2)
		assert(fittings["Wall anchor plate"] == 2 and fittings["Canopy shoe"] == 2)
		assert(fittings["Flush canopy luminaire trim"] == 3 and fittings["Sign wash light housing"] == 2)
		var mesh: Mesh = hardware.get_child(0).mesh
		assert(mesh.get_surface_count() == 1 and mesh.get_aabb().position.y > 3.3)
		var vertices: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for x: float in [-3.17, 3.17]:
			for anchor: Vector3 in [Vector3(x,4.9,side*9.26), Vector3(x,3.73,side*11.06)]:
				var rim := 0
				for point in vertices:
					if absf(point.distance_to(anchor) - .032) < .001:
						rim += 1
				assert(rim >= 8)
		var wall: Node = mall.get_node("West clerestory" if side < 0 else "East clerestory")
		var elements: Dictionary = wall.get_meta("semantic_parts")
		assert(wall.get_child_count() == 3 and elements["High glass"] == 4)
		assert(elements["Beam pier"] == 3 and elements["Window bar"] == 22)
		var center: Vector3 = mall.to_global(Vector3(side * mall.END_WALL_X, 2.625, 0))
		var expected := AABB(center - Vector3(.16, 2.625, 9.175), Vector3(.32, 5.25, 18.35))
		var matches := 0
		for box: AABB in game.building_bounds:
			if box.is_equal_approx(expected):
				matches += 1
		assert(matches == 1)
	for face in ["North window trim", "South window trim"]:
		var group: Node = mall.get_node(face)
		var counts: Dictionary = group.get_meta("semantic_parts")
		assert(group.get_child_count() == 4)
		assert(counts["Display window mullion cap"] == 30 and counts["Display window transom cap"] == 18)
		assert(counts["Sloped stone windowsill"] == 6 and counts["Display window drain outlet"] == 24)
		assert(counts["Vertical fascia fin"] == 33)
	for z in [-5.8, 0.0, 5.8]:
		var beam := mall.get_node("Glued timber ceiling beam %d" % roundi(z*10)) as MeshInstance3D
		var bounds := beam.transform * beam.get_aabb()
		assert(is_equal_approx(bounds.end.x, mall.FACADE_HALF_WIDTH))
		assert(bounds.end.y >= 5.155 and is_equal_approx(bounds.position.y, 4.81))
	var arcade := game.get_node("Glasgarden") as Node3D
	var benches := arcade.find_children("Arcade timber and steel*", "MeshInstance3D", true, false)
	var waiting := game.find_child("School courtyard waiting benches", true, false) as MultiMeshInstance3D
	assert(benches.size() == 2 and waiting.multimesh.instance_count == 2)
	var shared_seat := waiting.multimesh.mesh
	assert(shared_seat.get_surface_count() == 2)
	for bench: MeshInstance3D in benches:
		assert(bench.mesh == shared_seat)
	var oak := preload("res://environment/bench_oak.tres")
	assert(oak.get_shader_parameter("grain") == preload("res://art/surfaces/wood.png"))
	var oak_surfaces := 0
	for surface in shared_seat.get_surface_count():
		var finish := shared_seat.surface_get_material(surface)
		if finish == oak:
			var oak_arrays := shared_seat.surface_get_arrays(surface)
			var tones: PackedColorArray = oak_arrays[Mesh.ARRAY_COLOR]
			# The oak shader distinguishes three seat boards and two back boards by local position.
			var points: PackedVector3Array = oak_arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = oak_arrays[Mesh.ARRAY_NORMAL]
			var ends := {}
			for i in points.size():
				if absf(normals[i].x) < .9:
					continue
				var point := points[i]
				assert(absf(point.x - signf(normals[i].x) * .93) < .001)
				var plank := roundi((point.z - .064) / .158)
				if point.y > .5:
					plank = 3 if point.y > .68 else 2
				else:
					assert(abs(plank) <= 1)
				ends[Vector2i(roundi(point.x), plank)] = true
			assert(ends.size() == 10)
			assert(not tones.is_empty() and tones.count(tones[0]) < tones.size())
			oak_surfaces += 1
		else:
			assert(finish is StandardMaterial3D and finish.resource_name == "Petrol")
	assert(oak_surfaces == 1)
	var windows := arcade.get_node("Arcade windows")
	var parts: Dictionary = windows.get_meta("semantic_parts")
	assert(parts["bay rail"] == 52 and parts["bay jamb"] == 52 and parts["bay mullion"] == 78)
	assert(parts["jamb return"] == 52 and parts["rail return"] == 52)
	var trim := windows.get_node("Infill arcade frames") as MeshInstance3D
	assert(trim.mesh.get_faces().size() == 26 * 11 * 6)
	var glass := windows.get_node("Infill arcade glass") as MeshInstance3D
	assert(glass.mesh.surface_get_material(0) == game.city_infill.arcade_glass)
	var display := game.city_infill.arcade_glass.get_shader_parameter("display_art") as Texture2D
	assert(display and display.get_size() == Vector2(768, 448))
	assert(display.get_image().has_mipmaps(), "Street views need filtered display textures")
	var data := glass.mesh.surface_get_arrays(0)
	assert(windows.get_child_count() == 2 and parts["bay glass"] == 26)
	assert(trim.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	assert(glass.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	var side_corners := Vector2i.ZERO
	var rear_corners := 0
	var shop_corners := 0
	for i in data[Mesh.ARRAY_VERTEX].size():
		var vertex: Vector3 = data[Mesh.ARRAY_VERTEX][i]
		var normal: Vector3 = data[Mesh.ARRAY_NORMAL][i]
		var pane: Vector2 = data[Mesh.ARRAY_TEX_UV2][i]
		if absf(vertex.x) > 12.0:
			assert(normal.x * signf(vertex.x) > .99 and pane.x > .01)
			assert(vertex.z > -8.0 and vertex.z < 4.5 and vertex.y > 2.0 and vertex.y < 6.26)
			assert(absf(absf(vertex.x) - (12.115 if vertex.y < 3.25 else 12.11)) < .001)
			side_corners[0 if vertex.x < 0 else 1] += 1
			continue
		assert((pane.x < .01) == (vertex.y < 3.25 and vertex.z > 0), "Only street displays use the artwork")
		if vertex.z < 0:
			assert(normal.z < -.99 and vertex.z < -8.90)
			rear_corners += 1
		else:
			assert(normal.z > .99 and vertex.y < 6.26)
			if vertex.y < 3.25:
				assert(absf(vertex.x) > 2.26, "Display crosses the sliding entrance")
				shop_corners += 1
	assert(rear_corners == 20 and shop_corners == 16 and data[Mesh.ARRAY_VERTEX].size() == 104)
	assert(side_corners == Vector2i(24, 24))
	var upper := arcade.get_node("Arcade upper storey") as MeshInstance3D
	var rear := arcade.get_node("Arcade rear wall") as MeshInstance3D
	assert(upper.material_override is ShaderMaterial and upper.material_override == rear.material_override)
	var portal := arcade.get_node("Arcade entrance") as Node3D
	var portal_parts: Dictionary = portal.get_meta("semantic_parts")
	assert(portal.get_child_count() == 3)
	assert(portal_parts["Jamb"] == 4 and portal_parts["Sill"] == 2 and portal_parts["Decal"] == 28)
	var panels := portal.get_node("Infill sidelights") as MeshInstance3D
	var tint := panels.mesh.surface_get_material(0) as StandardMaterial3D
	assert(tint.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and tint.albedo_color.a < .5)
	assert(tint.cull_mode == BaseMaterial3D.CULL_DISABLED)
	assert(panels.mesh.get_faces().size() == 12)
	for point in panels.mesh.get_faces():
		assert(absf(point.x) >= 1.219 and absf(point.x) <= 2.261)
		assert(point.y > .14 and point.y < 2.95)
	var surround := portal.get_node("Infill entrance trim") as MeshInstance3D
	assert(surround.get_aabb().end.y >= (upper.transform * upper.get_aabb()).position.y)
	assert(surround.get_aabb().position.z < 5.54)
	for point in surround.mesh.get_faces():
		assert(point.y >= 2.944 or absf(point.x) > 1.13)
	var hall := arcade.get_node("Arcade hall finishes") as Node3D
	var details: Dictionary = hall.get_meta("semantic_parts")
	assert(hall.get_child_count() == 2 and details["Timber slat"] == 27)
	assert(details["Longitudinal joint"] == 5 and details["Transverse joint"] == 12)
	var metal := arcade.get_node("Arcade metalwork")
	var fittings: Dictionary = metal.get_meta("semantic_parts")
	assert(metal.get_child_count() == 1 and fittings["Bearing plate"] == 6)
	assert(fittings["Light cap"] == 10 and fittings["Downpipe strap"] == 8)
	var column := arcade.get_node("Arcade canopy column") as MeshInstance3D
	var canopy := arcade.get_node("Recessed arcade ceiling") as MeshInstance3D
	var bottom := (column.transform * column.get_aabb()).end.y
	var top := (canopy.transform * canopy.get_aabb()).position.y
	var corners := (metal.get_child(0) as MeshInstance3D).mesh.get_faces()
	for x in [-11.6, -7.0, -3.3, 3.3, 7.0, 11.6]:
		var contacts := 0
		for point in corners:
			if is_equal_approx(point.x, x + .17) and is_equal_approx(point.z, 8.85 + .185):
				if is_equal_approx(point.y, bottom):
					contacts |= 1
				if is_equal_approx(point.y, top):
					contacts |= 2
		assert(contacts == 3)
	assert(is_equal_approx((upper.transform * upper.get_aabb()).position.y,
			(rear.transform * rear.get_aabb()).end.y))
	for threshold in [
		[mall, Vector3(0,0,-9.15), Vector3.BACK],
		[mall, Vector3(0,0,9.15), Vector3.BACK],
		[mall, Vector3(0,0,11.65), Vector3.BACK],
		[mall, Vector3(17,0,0), Vector3.RIGHT],
		[mall, Vector3(-17,0,0), Vector3.RIGHT],
		[arcade, Vector3(0,0,5.5), Vector3.BACK],
		[arcade, Vector3(0,0,8.66), Vector3.BACK],
	]:
		for offset in [-.10, .10]:
			var sample: Vector3 = threshold[0].to_global(threshold[1] + threshold[2] * offset)
			var layers := 0
			for floor: AABB in game.driving_surfaces:
				if absf(floor.end.y) < .02 and Rect2(floor.position.x,floor.position.z,floor.size.x,floor.size.z).has_point(Vector2(sample.x,sample.z)):
					layers += 1
			if layers != 1 or absf(game._foot_height(sample.x,sample.z)) > .008:
				printerr("Gap, step or overlap at a shopping entrance: ", sample, ", layers: ", layers)
				quit(1)
				return
	assert(game.walker.visible and mall.entrances.size() == 2)
	var asphalt := mall.get_node("Shopping centre car park and driveway") as MeshInstance3D
	assert(asphalt.material_override in game.ground_finishes and asphalt.material_override != game.road_finish)
	var asphalt_bounds := asphalt.transform * asphalt.get_aabb()
	var crossing := mall.get_node("Pedestrian crossing paint") as Node3D
	assert(crossing.get_child_count() == 1)
	var stripes := crossing.get_child(0) as MeshInstance3D
	assert(stripes.mesh.surface_get_material(0) == game.marking_finish)
	assert(stripes.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	var faces := stripes.mesh.get_faces()
	assert(faces.size() == 13 * 6)
	for i in 13:
		var bounds := AABB(faces[i * 6], Vector3.ZERO)
		for point in faces.slice(i * 6, i * 6 + 6):
			bounds = bounds.expand(point)
		assert(bounds.size.is_equal_approx(Vector3(2.5, 0, .25)))
		assert(bounds.get_center().is_equal_approx(Vector3(0, asphalt_bounds.end.y + .007, 11.85 + .8 * i)))
		assert(bounds.position.z > asphalt_bounds.position.z and bounds.end.z < asphalt_bounds.end.z)
		assert(bounds.position.x > asphalt_bounds.position.x and bounds.end.x < asphalt_bounds.end.x)
	var banks: Array[Node] = mall.find_children("Parking bay markings*", "Node3D", false, false)
	assert(banks.size() == 2)
	for bank in banks:
		assert(bank.get_child_count() == 1)
		var paint := bank.get_child(0) as MeshInstance3D
		assert(paint.mesh.surface_get_material(0) == game.marking_finish)
		assert(paint.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		var points := paint.mesh.get_faces()
		assert(points.size() == 8 * 6)
		var end_line := AABB(points[42], Vector3.ZERO)
		for point in points.slice(42):
			end_line = end_line.expand(point)
		for i in 7:
			var divider := AABB(points[i * 6], Vector3.ZERO)
			for point in points.slice(i * 6, i * 6 + 6):
				divider = divider.expand(point)
			assert(is_equal_approx(divider.position.z, end_line.end.z))
			assert(is_equal_approx(absf(divider.get_center().x), 2.5 + 2.45 * i))
			assert(is_equal_approx(divider.position.y, asphalt_bounds.end.y + .007))
			assert(is_zero_approx(divider.size.y))
	assert(mall.find_children("Café service counter*", "MeshInstance3D", false, false).size() == 2)
	_check_cafe_furniture(game, mall)
	assert(mall.find_children("Shop checkout counter*", "MeshInstance3D", false, false).size() == 2)
	assert(game.MAP_NAMES.has("Shopping centre"))
	for entrance in mall.entrances:
		var side := signf(entrance.frame.position.z)
		var threshold: Vector3 = entrance.frame.global_position
		var just_inside := threshold - Vector3.BACK * side * .2
		assert(mall.street_attenuation_db(just_inside) == 12.0)
		assert(mall.street_attenuation_db(threshold + Vector3.BACK * side) == 0.0)
		var other = mall.entrances[1] if side < 0 else mall.entrances[0]
		assert(not game._on_foot_clear(threshold))
		game.walker.global_position = threshold+Vector3.BACK*side*1.9
		mall.advance(.14)
		assert(entrance.drive.playing and entrance.drive.get_parent() == entrance.frame)
		assert(not other.drive or not other.drive.playing)
		var opening_pitch: float = entrance.drive.pitch_scale
		game.paused = true
		assert(not entrance.drive.playing)
		game.paused = false
		mall.advance(.1)
		assert(entrance.drive.playing)
		mall.advance(.75)
		assert(not entrance.drive.playing)
		assert(entrance.open == 1.0 and other.open == 0.0)
		assert(mall.street_attenuation_db(just_inside) < .1)
		assert(mall.street_attenuation_db(mall.global_position) == 12.0)
		var original_rain: Vector2 = game.weather.intensity
		var original_season: int = game.weather.season
		var original_wind: float = game.weather.wind_load
		game.weather.season = 4
		game.weather.wind_load = 1.0
		game.weather.intensity = Vector2.RIGHT
		for distance in [.2, 2.5, 5.0]:
			game.walker.global_position = threshold - Vector3.BACK * side * distance
			game.vehicle_audio.update(game, .3)
			game._update_weather_audio(2.0, true, false)
			var loss: float = mall.street_attenuation_db(game.walker.global_position)
			assert(is_equal_approx(game.weather.rain_audio.volume_db, game.weather.RAIN_OUTDOOR_DB - loss))
			assert(is_equal_approx(game.weather.winter_wind.volume_db, -22.0 - 15.0 * loss / 12.0))
		game.weather.intensity = original_rain
		game.weather.wind_load = original_wind
		game.weather.season = original_season
		var jambs: Array[Node] = mall.find_children("Aluminium entrance jamb*", "MeshInstance3D", false, false)
		assert(jambs.size() == 8)
		for leaf: Node3D in entrance.leaves:
			var stiles := leaf.find_children("Moving door stile*", "MeshInstance3D", false, false)
			assert(stiles.size() == 2)
			for stile: MeshInstance3D in stiles:
				var half := stile.get_aabb().size * .5
				assert(is_equal_approx(absf(stile.position.x) + half.x, .72))
				for jamb: MeshInstance3D in jambs:
					assert(absf(mall.to_local(jamb.global_position).z - entrance.frame.position.z - leaf.position.z) > half.z + jamb.get_aabb().size.z * .5)
			var hangers := leaf.find_children("Sliding leaf hanger bracket*", "MeshInstance3D", false, false)
			assert(hangers.size() == 2)
			for hanger: MeshInstance3D in hangers:
				var at: Vector3 = mall.to_local(hanger.global_position)
				assert(at.y + hanger.get_aabb().size.y * .5 >= 2.789)
				assert(absf(at.x) + hanger.get_aabb().size.x * .5 < 2.70)
				assert(is_equal_approx(at.z, entrance.frame.position.z - side * .09))
		game.walker.global_position = threshold+Vector3.BACK*side*2.15
		game.walker.rotation.y = 0.0 if side > 0 else PI
		game.walking_velocity = Vector3.ZERO
		Input.action_press("ui_up")
		for frame in 140:
			mall.advance(1.0/60)
			game._walk(1.0/60)
		Input.action_release("ui_up")
		assert(side*(game.walker.global_position.z-threshold.z) < -1.0)
		game.walker.global_position = threshold-Vector3.BACK*side*5.0
		mall.advance(2.0)
		assert(entrance.open == 0.0 and not game._on_foot_clear(threshold))
		game.walker.global_position = threshold-Vector3.BACK*side*1.5
		mall.advance(.75)
		assert(entrance.open == 1.0)
		game.walker.global_position = threshold - Vector3.BACK * side * 5.0
		for frame in 78:
			mall.advance(1.0 / 60)
		assert(entrance.open > 0.0 and entrance.open < 1.0)
		assert(entrance.drive.playing and entrance.drive.pitch_scale < opening_pitch)
		game.walker.global_position = threshold - Vector3.BACK * side * 2.15
		game.walker.rotation.y = PI if side > 0 else 0.0
		game.walking_velocity = Vector3.ZERO
		Input.action_press("ui_up")
		for frame in 140:
			mall.advance(1.0 / 60)
			game._walk(1.0 / 60)
		Input.action_release("ui_up")
		assert(side * (game.walker.global_position.z - threshold.z) > 1.0,
			"An approaching visitor must reopen a closing entrance and walk out.")
		game.walker.global_position = threshold + Vector3.BACK * side * 5.0
		mall.advance(2.0)
		assert(entrance.open == 0.0 and not entrance.drive.playing)
	for x in [-11.9,11.9]:
		for z in [-4.55,4.55]:
			assert(game._on_foot_clear(mall.to_global(Vector3(x*.42,0,z))))
	for z in [18.0,20.0,21.5,22.0,23.0]:
		var aisle: Vector3 = mall.to_global(Vector3(15.7,0,z))
		assert(game._surface_height(aisle.x,aisle.z) >= -.03 and game._on_foot_clear(aisle))
	var locale := TranslationServer.get_locale()
	TranslationServer.set_locale("sv")
	var expected := {"Cup & Cookie": "Kopp & Kaka", "Crumb & Foam": "Smul & Skum",
		"The Bookworm": "Bokslukaren", "The Toy Box": "Leklådan"}
	for label: Label3D in mall.find_children("*","Label3D",true,false):
		if expected.has(label.text):
			assert(label.atr(label.text) == expected[label.text])
			expected.erase(label.text)
	assert(expected.is_empty())
	TranslationServer.set_locale(locale)
	assert(mall.find_child("Wooden toy display",false,false) != null)
	print("Twelve parking spaces, both cafés and shops with Swedish names, and both walk-through automatic entrances verified.")
	game.weather.snow = 0.0
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game.walker.position = mall.global_position
		var contacts := 0
		for frame in 150:
			var before: AudioStream = game.footstep.stream
			game._animate_steps(game.walker, 1.5 / 60.0, 1.0 / 60.0)
			if game.footstep.stream != before:
				contacts += 1
				assert(game.footstep.stream in game.INDOOR_STEPS)
		assert(contacts >= 3)
		print("Indoor contacts ", contacts, " Alma ", alma)
	game._play_footstep(false, 1.0, true, mall.global_position)
	assert(game.footstep.stream in game.INDOOR_STEPS)
	for point in [mall.global_position + Vector3.UP, mall.global_position + Vector3.BACK * 10]:
		game._play_footstep(false, .7, false, point)
		assert(game.footstep.stream not in game.INDOOR_STEPS)
	for index in game.shops.SHOPS.size():
		game.shops.inside = index
		game._play_footstep(false, .7, false, Vector3.ZERO)
		assert((game.footstep.stream in game.INDOOR_STEPS) == (index != 6))
	game.shops.inside = -1
	game._finish_quit(false)

func _check_cafe_furniture(game: Node, mall: Node3D) -> void:
	var mesh := mall.cafe_setting as ArrayMesh
	assert(mesh.get_surface_count() == 3)
	assert(mesh.get_aabb().position.y == 0.0)
	assert(is_equal_approx(mesh.get_aabb().end.y, .883))
	var feet := {}
	var fabric := 0
	for i in mesh.get_surface_count():
		var material := mesh.surface_get_material(i) as StandardMaterial3D
		if material.vertex_color_use_as_albedo:
			assert(material.detail_enabled and material.roughness > .8)
			fabric += 1
		var vertices: PackedVector3Array = mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
		for v in vertices:
			if v.y > .0001 or absf(v.x) < .6: continue
			assert(absf(absf(v.z) - .177) < .020)
			var chair := signf(v.x)
			var leg := signf(absf(v.x) - .88)
			assert(absf(absf(v.x) - (.88 + leg * .176)) < .020)
			feet[Vector3(chair, leg, signf(v.z))] = true
	assert(feet.size() == 8 and fabric == 1)
	for side in [-1, 1]:
		var label := "West café seating" if side < 0 else "East café seating"
		var batch := mall.get_node(label) as MultiMeshInstance3D
		var tables := batch.multimesh
		assert(tables.mesh == mesh and tables.instance_count == 3 and tables.use_colors)
		for row in 3:
			var center := Vector3(side * 7.9, 0, 4.55 + (row - 1) * 2.2)
			if DisplayServer.get_name() != "headless":
				assert(tables.get_instance_transform(row).origin.is_equal_approx(center + Vector3.UP * .006))
				var color := tables.get_instance_color(row)
				var expected := Color("#38776e") if side < 0 else Color("#925a45")
				assert(Vector3(color.r, color.g, color.b).distance_to(Vector3(expected.r, expected.g, expected.b)) < .01)
			for offset in [-1, 0, 1]:
				var at := center + Vector3(offset * .88, .75 if offset == 0 else .44, 0)
				var size := Vector3(1.18,.08,.82) if offset == 0 else Vector3(.43,.076,.42)
				var obstacle := mall.global_transform.translated_local(at) * AABB(-size * .5, size)
				assert(game.building_bounds.any(func(b: AABB): return b.is_equal_approx(obstacle)))
