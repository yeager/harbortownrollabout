extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var museum: Node3D = game.get_node("AviationMuseum")
	check_siding(museum, game.building_occluder_cores)
	check_jet_fittings(museum)
	var windows: Array[MeshInstance3D] = []
	for child in museum.get_children():
		if child is MeshInstance3D and child.material_override is ShaderMaterial \
				and child.material_override.shader == preload("res://environment/aviation_windows.gdshader"):
			windows.append(child)
	assert(windows.size() == 8)
	for bay in windows:
		assert(bay.material_override == windows[0].material_override)
		assert(bay.mesh.get_aabb().size.is_equal_approx(Vector3(3.46, 2.15, .40)))
		assert(bay.position.z < -8.7 and absf(bay.position.x) > 4.53)
	for lane_x in [7.0, 10.5, 13.0, 14.0]:
		for step in range(16):
			var sample := museum.to_global(Vector3(lane_x, 0, -17.7 + step * .50))
			if absf(game._surface_height(sample.x, sample.z) + .013) > .008 \
					or not game._on_foot_clear(sample):
				printerr("Gap, raised curb or obstacle on the museum parking approach: ", sample)
				quit(1)
				return
	# Sample the parking edge and both sides of the DC-3 apron corner.
	for seam: Vector3 in [Vector3(10.5, 0, -14.8), Vector3(10.5, 0, -9.55), Vector3(-26, 0, -12.1), Vector3(-20.65, 0, -10.5)]:
		var across := Vector3.RIGHT if is_equal_approx(seam.x, -20.65) else Vector3.BACK
		for offset in [-.10, .10]:
			var sample := museum.to_global(seam + across * offset)
			var layers := 0
			for floor: AABB in game.driving_surfaces:
				if absf(floor.end.y + .013) < .003 and Rect2(floor.position.x, floor.position.z, floor.size.x, floor.size.z).has_point(Vector2(sample.x, sample.z)):
					layers += 1
			if layers != 1 or absf(game._foot_height(sample.x, sample.z) + .013) > .003:
				printerr("Gap, height difference or overlap at a museum paving seam: ", sample, ", layers: ", layers)
				quit(1)
				return
	var names := [
		"Douglas DC-3", "Viggen", "Draken",
		"P-51 Mustang", "Mosquito", "P-47 Thunderbolt", "Hawker Hurricane",
		"Spitfire", "Hawker Tempest", "SK 60",
	]
	var local_path: String = game.local_bodies.folder
	var triplane := not local_path.is_empty() and FileAccess.file_exists(local_path.path_join("museum_triplane.glb"))
	if triplane:
		names.append("Triplane")
		assert(museum.get_node("Triplane").get_meta("aircraft_kind") == museum.Aircraft.TRIPLANE)
	var gallery := []
	for entry in museum.SCALE_GALLERY:
		var present := not local_path.is_empty() and FileAccess.file_exists(local_path.path_join(entry[2] + ".glb"))
		assert(museum.has_node(entry[1]) == present)
		if present:
			gallery.append(entry[1])
			assert(museum.get_node(entry[1]).get_meta("aircraft_kind") == entry[0])
	var exhibits := names + gallery
	# Every fixed-wing model belongs to one museum display, including new types.
	var kinds := {}
	for exhibit in museum.get_children():
		if exhibit.has_meta("aircraft_kind"):
			var kind: int = exhibit.get_meta("aircraft_kind")
			assert(kind in museum.Aircraft.values() and not kinds.has(kind))
			assert(String(exhibit.name) in exhibits and exhibit.is_visible_in_tree())
			kinds[kind] = exhibit.name
	var absent: int = museum.SCALE_GALLERY.size() - gallery.size() + int(not triplane)
	assert(kinds.size() == museum.Aircraft.size() - absent and kinds.size() == exhibits.size())
	var services := []
	for entry in museum.SERVICE_GALLERY:
		var available := not local_path.is_empty() and FileAccess.file_exists(local_path.path_join(entry[1] + ".glb"))
		assert(museum.has_node(entry[0]) == available)
		if available:
			assert(museum.get_node(entry[0]).get_meta("service_model") == entry[1])
			services.append(entry[0])
	assert(not museum.has_node("display_longnose"))
	exhibits.append_array(services)
	check_hangar_shadows(game, museum, exhibits)
	check_radial_display(museum.get_node("P-47 Thunderbolt"))
	check_tempest(museum.get_node("Hawker Tempest"))
	for title: String in ["Douglas DC-3","Mosquito","P-51 Mustang","Spitfire"]:
		var exhibit := museum.get_node(title) as Node3D
		if exhibit.has_node("Measured airframe"):
			continue
		var twin_engine := title in ["Douglas DC-3","Mosquito"]
		if title != "Spitfire":
			check_gear_and_fin(exhibit, 1.88 if twin_engine else 1.54)
		var blades := 4 if title == "P-51 Mustang" else 3
		var props := 0
		for child in exhibit.get_children():
			if child is MeshInstance3D and child.name.ends_with("propeller"):
				check_stock_propeller(child,blades,-2.565 if title == "Douglas DC-3" else -2.65 if twin_engine else -4.33)
				props += 1
		assert(props == (2 if twin_engine else 1))
	var hurricane := museum.get_node("Hawker Hurricane") as Node3D
	check_gear_and_fin(hurricane, 1.54)
	check_hurricane_display(hurricane)
	var hurricane_prop := hurricane.get_node("Three-blade propeller") as MeshInstance3D
	check_stock_propeller(hurricane_prop, 3, -4.33)
	var hurricane_tips := {}
	for vertex in hurricane_prop.mesh.get_faces():
		var radius := Vector2(vertex.x, vertex.y).length()
		if radius > 1.21:
			hurricane_tips[posmod(roundi(atan2(vertex.y, vertex.x) * 3 / TAU), 3)] = true
		assert((hurricane_prop.transform * vertex).y > .10)
	assert(hurricane_tips.size() == 3 and hurricane_prop.mesh.get_surface_count() == 1)
	var beam_bounds: Array[AABB] = []
	for beam: MeshInstance3D in museum.find_children("Roof beam *", "MeshInstance3D", false, false):
		beam_bounds.append(beam.global_transform * beam.get_aabb())
	var lamp_bounds: Array[AABB] = []
	var strip := museum.get_node("Hangar light strip") as MeshInstance3D
	for piece: MeshInstance3D in museum.find_children("*", "MeshInstance3D", false, false):
		if piece.mesh == strip.mesh:
			lamp_bounds.append((piece.global_transform * piece.get_aabb()).grow(.025))
	assert(lamp_bounds.size() == museum.ROOF_BEAM_Z.size() * 3)
	var labels: Array[String] = []
	var signs := museum.find_children("*", "Label3D", false, false)
	for label: Label3D in signs:
		labels.append(label.text)
	if labels.count("Aviation museum") != 1:
		printerr("The museum is missing its entrance sign")
		quit(1)
		return
	var previous_locale := TranslationServer.get_locale()
	for locale in ["en", "sv", "de", "es", "fi", "fr", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		for label: Label3D in signs:
			var expected: String = TranslationServer.translate(label.text)
			var caption := label.atr(label.text)
			var font := label.font if label.font else ThemeDB.fallback_font
			var width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, label.font_size).x
			if caption != expected or (locale != "en" and label.text == "Aviation museum" and caption == label.text) \
					or width * label.pixel_size > float(label.get_meta("available_width")) + .005:
				printerr("A museum sign did not fit or display its expected title in ", locale, ": ", label.text)
				quit(1)
				return
	TranslationServer.set_locale(previous_locale)
	var west: MeshInstance3D = museum.get_node("Hangar west wall")
	var rear: MeshInstance3D = museum.get_node("Hangar back wall")
	var side_limit := -(west.transform * west.get_aabb()).end.x
	var rear_limit := (rear.transform * rear.get_aabb()).position.z
	var front_limit := (west.transform * west.get_aabb()).position.z
	var minimum_suspended_clearance := INF
	for index in names.size():
		var title: String = names[index]
		var public_title: String = museum.HISTORICAL_TITLES[title]
		var plane := museum.get_node_or_null(title) as Node3D
		if not plane or labels.count(public_title) != 1:
			printerr("Exhibit missing or label missing or repeated: ", title)
			quit(1)
			return
		var plaque: Label3D = signs[labels.find(public_title)]
		if not plaque.is_visible_in_tree() or absf(plaque.position.x - plane.position.x) > .65 \
				or (index < 7 and plaque.position.z >= plane.position.z) \
				or (index >= 7 and plaque.position.z <= plane.position.z):
			printerr("The exhibit plaque is not at its matching aircraft: ", title)
			quit(1)
			return
		if (absf(plane.position.x) > 20.5) != (index < 3) or (plane.position.y > 5) != (index >= 7):
			printerr("Wrong exhibit placement: ", title)
			quit(1)
			return
		var nose: Vector3 = plane.to_global(Vector3(0, 0, -3.55))
		nose.y = game._foot_height(nose.x, nose.z)
		if game._on_foot_clear(nose) != (index >= 7):
			printerr("Wrong fuselage clearance under the nose of ", title)
			quit(1)
			return
		if index < 3 and not plane.has_node("Measured airframe"):
			var tire_count := 0
			for part: MeshInstance3D in plane.find_children("*", "MeshInstance3D", false, false):
				var tire := part.mesh as CylinderMesh
				if tire == null or not is_equal_approx(tire.height, .23):
					continue
				tire_count += 1
				if plane.has_node("Landing gear metalwork"):
					var hubs := plane.get_node("Landing gear metalwork") as MeshInstance3D
					check_wheel_caps(part.position, hubs.mesh.get_faces())
				var bounds := part.global_transform * part.get_aabb()
				var center := bounds.get_center()
				var gap: float = bounds.position.y - game._surface_height(center.x, center.z)
				if absf(gap) > .04:
					printerr("An outdoor aircraft tire is off the pavement: ", title, " gap ", gap)
					quit(1)
					return
			if tire_count != 3:
				printerr("Expected three ground contacts for ", title)
				quit(1)
				return
		# Use actual vertices for the banked wings and tails, not the pivot.
		if index >= 3:
			for part: MeshInstance3D in plane.find_children("*", "MeshInstance3D", true, false):
				for surface in part.mesh.get_surface_count():
					var vertices: PackedVector3Array = part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
					for vertex in vertices:
						var point := part.to_global(vertex)
						var local := museum.to_local(point)
						if absf(local.x) > side_limit - .3 or local.z < front_limit + .3 \
								or local.z > rear_limit - .3 or local.y > museum.ROOF_BEAM_HEIGHT - .6:
							printerr(title, " reaches the hangar wall or roof fittings at ", local)
							quit(1)
							return
						if index < 7:
							continue
						var headroom: float = point.y - game._foot_height(point.x, point.z)
						minimum_suspended_clearance = minf(minimum_suspended_clearance, headroom)
						if headroom < 2.1:
							printerr("Walking clearance under a suspended exhibit is too low: ", title, " at ", point)
							quit(1)
							return
		var expected_cables := 3 if index >= 7 else 0
		var cables := museum.find_children("Suspension cable %s *" % title, "MeshInstance3D", false, false)
		if cables.size() != expected_cables:
			printerr("Wrong cable count: ", title)
			quit(1)
			return
		for cable: MeshInstance3D in cables:
			var top := cable.to_global(Vector3(0, 0, cable.get_aabb().position.z))
			if title == "Triplane":
				var bottom := cable.to_global(Vector3(0, 0, cable.get_aabb().end.z))
				for lamp in lamp_bounds:
					assert(lamp.intersects_segment(bottom, top) == null, String(cable.name))
			if not beam_bounds.any(func(bounds: AABB): return bounds.has_point(top)):
				printerr("Suspension cable does not terminate inside a roof beam: ", cable.name)
				quit(1)
				return
	for title: String in gallery:
		assert(labels.count(title) == 1)
		check_scale_model(game, museum, museum.get_node(title), signs[labels.find(title)])
	for title: String in services:
		assert(labels.count(title) == 1)
		check_service_model(game, museum, museum.get_node(title), signs[labels.find(title)])
	# Whole-aircraft bounding boxes can overlap between tapered wings.
	# Compare the individual model parts wherever those larger boxes meet.
	for index in exhibits.size():
		var first := museum.get_node(exhibits[index]) as Node3D
		var first_bounds: AABB = first.global_transform * game._model_bounds(first, first)
		for next in range(index + 1, exhibits.size()):
			var second := museum.get_node(exhibits[next]) as Node3D
			var second_bounds: AABB = second.global_transform * game._model_bounds(second, second)
			if not first_bounds.intersects(second_bounds):
				continue
			for a: MeshInstance3D in first.find_children("*", "MeshInstance3D", true, false):
				var a_bounds := a.global_transform * a.get_aabb()
				for b: MeshInstance3D in second.find_children("*", "MeshInstance3D", true, false):
					var overlap := a_bounds.intersection(b.global_transform * b.get_aabb())
					if minf(overlap.size.x, minf(overlap.size.y, overlap.size.z)) > .02:
						printerr("Aircraft parts overlap: ", first.name, "/", a.name, " and ", second.name, "/", b.name)
						quit(1)
						return
	var twin: Node3D = museum.get_node("Mosquito")
	var fitted := twin.has_node("Measured airframe")
	assert(fitted == (not local_path.is_empty() and FileAccess.file_exists(local_path.path_join("museum_twin.glb"))))
	var dimensions := [["Douglas DC-3","museum_transport",Vector3(28.96,5.16,19.66)],
			["P-51 Mustang","museum_mustang",Vector3(11.28,4.08,9.83)],["Spitfire","museum_spitfire",Vector3(11.23,3.02,9.12)]]
	if triplane:
		dimensions.append(["Triplane","museum_triplane",Vector3(7.190,2.933,5.717)])
	for spec in dimensions:
		var exhibit := museum.get_node(spec[0]) as Node3D
		var mounted := exhibit.get_node_or_null("Measured airframe") as Node3D
		assert((mounted != null) == (not local_path.is_empty() and FileAccess.file_exists(local_path.path_join(spec[1]+".glb"))))
		if not mounted:
			continue
		assert(not exhibit.has_node("Fuselage"))
		var shell := mounted.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
		assert(shell.get_aabb().size.distance_to(spec[2]) < .005)
		var contacts := {}
		var tips: Array[Vector3] = []
		for cable: MeshInstance3D in museum.find_children("Suspension cable %s *" % spec[0],"MeshInstance3D",false,false):
			tips.append(exhibit.to_local(cable.to_global(Vector3.BACK * cable.get_aabb().end.z)))
		for vertex: Vector3 in shell.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var point := exhibit.to_local(shell.to_global(vertex))
			if point.y < .005:
				contacts[0 if point.z > 1 else signi(roundi(point.x))] = true
			for i in range(tips.size()-1,-1,-1):
				if point.distance_to(tips[i]) < .001:
					tips.remove_at(i)
		assert(tips.is_empty())
		if spec[0] != "Spitfire":
			assert(contacts.has_all([-1,0,1]))
	var rotors := [twin.get_node("Port propeller"), twin.get_node("Starboard propeller")]
	assert(rotors[0].mesh == rotors[1].mesh)
	for rotor: MeshInstance3D in rotors:
		assert(rotor.mesh.surface_get_material(0).vertex_color_use_as_albedo)
	assert(rotors[0].position.x < 0 and rotors[1].position.x > 0)
	if fitted:
		assert(not twin.has_node("Fuselage"))
		var airframe := twin.get_node("Measured airframe") as Node3D
		var bounds: AABB = game._model_bounds(twin, airframe)
		assert(bounds.size.distance_to(Vector3(16.51, 3.81, 12.55)) < .005)
		var contacts := {}
		for part: MeshInstance3D in airframe.find_children("*", "MeshInstance3D", true, false):
			for surface in part.mesh.get_surface_count():
				for vertex: Vector3 in part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
					var point := twin.to_local(part.to_global(vertex))
					if point.y < .004:
						contacts[0 if point.z > 3.0 else signi(roundi(point.x))] = point
		assert(contacts.has_all([-1, 0, 1]))
		var patches := twin.get_node("Tyre shadows") as MeshInstance3D
		assert(patches.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		var corners := patches.mesh.get_faces()
		assert(corners.size() == 18)
		for i in 3:
			var center := twin.to_local(patches.to_global((corners[i * 6] + corners[i * 6 + 2]) * .5))
			assert(center.y > 0 and center.y < .01)
			assert(center.distance_to(contacts[[-1, 1, 0][i]]) < .18)
		print("Measured twin-engine exhibit, tyre contacts and shadows passed.")
	else:
		assert(not twin.has_node("Tyre shadows"))
	var dc3: Node3D = museum.get_node("Douglas DC-3")
	if not dc3.has_node("Measured airframe"):
		var cabin: MeshInstance3D = dc3.get_node("Passenger windows")
		var hull: MeshInstance3D = dc3.get_node("Fuselage")
		assert(cabin.mesh.get_surface_count() == 2)
		var skin := hull.mesh.get_faces()
		var panes := {}
		for vertex: Vector3 in cabin.mesh.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]:
			var point := hull.to_local(cabin.to_global(vertex))
			var direction := Vector3.RIGHT * signf(point.x)
			var origin := Vector3(0, point.y, point.z)
			var hit := false
			for i in range(0, skin.size(), 3):
				var contact = Geometry3D.ray_intersects_triangle(origin, direction, skin[i], skin[i+1], skin[i+2])
				if contact != null:
					var offset := direction.dot(point - contact)
					assert(offset > 0.0 and offset < .008, "Glazing must sit against the skin")
					hit = true
					break
			assert(hit)
			var slot := roundi((point.z + 2.21) / .49)
			assert(slot in range(8))
			panes[Vector2i(signi(int(direction.x)), slot)] = true
		assert(panes.size() == 16)
	var mustang: Node3D = museum.get_node("P-51 Mustang")
	for side in [-1, 1]:
		var leading_edge := -2.35 if mustang.has_node("Measured airframe") else -1.4
		var beside := mustang.to_global(Vector3(side * 4.5, 0, leading_edge))
		beside.y = game._foot_height(beside.x, beside.z)
		var under := mustang.to_global(Vector3(side * 4.5, 0, 0))
		under.y = game._foot_height(under.x, under.z)
		if not game._on_foot_clear(beside) or game._on_foot_clear(under):
			printerr("The Mustang's tapered wing should block its outline and leave the empty corner walkable")
			quit(1)
			return
	var apron: MeshInstance3D = museum.get_node("Side display pad west")
	var wall: MeshInstance3D = museum.get_node("Hangar west wall")
	var footprint: AABB = dc3.global_transform * game._model_bounds(dc3, dc3)
	var pad: AABB = apron.global_transform * apron.get_aabb()
	var wall_bounds: AABB = wall.global_transform * wall.get_aabb()
	var clearance := wall_bounds.position.x - footprint.end.x
	var pad_ground := Rect2(Vector2(pad.position.x, pad.position.z), Vector2(pad.size.x, pad.size.z))
	var aircraft_ground := Rect2(Vector2(footprint.position.x, footprint.position.z), Vector2(footprint.size.x, footprint.size.z))
	if clearance < 2.0 or not pad_ground.encloses(aircraft_ground):
		printerr("DC-3 does not fit its west apron: ", clearance, " ", footprint, " ", pad)
		quit(1)
		return
	print("DC-3 west wall clearance: %.2f m" % clearance)
	var east_apron: MeshInstance3D = museum.get_node("Side display pad east")
	var east_pad: AABB = east_apron.global_transform * east_apron.get_aabb()
	var east_ground := Rect2(Vector2(east_pad.position.x, east_pad.position.z), Vector2(east_pad.size.x, east_pad.size.z))
	var first_tail := -INF
	for title in ["Viggen", "Draken"]:
		var plane: Node3D = museum.get_node(title)
		var local: AABB = game._model_bounds(plane, plane)
		var reference := Vector2(10.60,16.40) if title == "Viggen" else Vector2(9.42,15.34)
		var measured := Vector2(local.size.x, local.size.z)
		assert(measured.distance_to(reference * .72) < .002, "Unexpected jet proportions")
		check_delta_metalwork(plane, reference.y * .36)
		print(title, " displayed span and length ", measured)
		var bounds: AABB = plane.global_transform * local
		if title == "Viggen":
			first_tail = bounds.end.z
		else:
			assert(bounds.position.z - first_tail > .8, "Missing gap between the delta jets")
		var ground := Rect2(Vector2(bounds.position.x, bounds.position.z), Vector2(bounds.size.x, bounds.size.z))
		if not east_ground.encloses(ground):
			printerr(title, " overhangs the east apron: ", ground, " outside ", east_ground)
			quit(1)
			return
	for i in 97:
		var aisle := museum.to_global(Vector3(33.0, 0, -9.0 + i * .25))
		aisle.y = game._foot_height(aisle.x, aisle.z)
		assert(game._on_foot_clear(aisle), "East exhibit aisle blocked at %s" % aisle)
	game.walker.show()
	game.walker.rotation.y = PI
	var map_stop: Vector3 = museum.MAP_STOP
	map_stop.y = game._foot_height(map_stop.x, map_stop.z)
	game.walker.position = map_stop
	Input.action_press("ui_up")
	for frame in 1680:
		game._walk(1.0 / 60.0)
		if game.walker.position.z >= museum.global_position.z + 15.0:
			break
	Input.action_release("ui_up")
	if game.walker.position.z < museum.global_position.z + 15.0:
		printerr("Visitor blocked between the map stop and the rear of the hangar at ", game.walker.position)
		quit(1)
		return
	var town_map := game.get_node_or_null("TownMap") as Window
	if town_map != null:
		town_map.hide()
	game.walker.rotation.y = 0.0
	game.walking_velocity = Vector3.ZERO
	Input.action_press("ui_up")
	for frame in 1680:
		game._walk(1.0 / 60.0)
		if game.walker.position.z <= map_stop.z:
			break
	Input.action_release("ui_up")
	if game.walker.position.z > map_stop.z:
		printerr("Visitor blocked returning to the map stop at ", game.walker.position)
		quit(1)
		return
	for edge in [-2.4, 2.4]:
		var threshold := museum.to_global(Vector3(edge, 0, -9.65))
		threshold.y = game._foot_height(threshold.x, threshold.z)
		game.walker.position = threshold
		game.walker.rotation.y = PI
		game.walking_velocity = Vector3.ZERO
		Input.action_press("ui_up")
		for frame in 130:
			game._walk(1.0 / 60.0)
			if museum.to_local(game.walker.position).z >= -7.5:
				break
		Input.action_release("ui_up")
		if museum.to_local(game.walker.position).z < -7.5 or not game._on_foot_clear(game.walker.position):
			printerr("Walking past the inside of the museum jamb was blocked on side ", edge)
			quit(1)
			return
	var jamb := museum.to_global(Vector3(2.95, 0, -8.7))
	jamb.y = game._foot_height(jamb.x, jamb.z)
	if game._on_foot_clear(jamb):
		printerr("The wall beside the museum opening must remain solid")
		quit(1)
		return
	print("Visitors can pass along both sides of the museum doorway with the jamb still solid.")
	var parking: MeshInstance3D = museum.get_node("Museum visitor parking")
	var visitor_start := parking.position + Vector3(-4.8, 0, 1.8)
	for side in [-1, 1]:
		game.walker.position = museum.to_global(visitor_start)
		game.walker.position.y = game._foot_height(game.walker.position.x, game.walker.position.z)
		var display_stop := -11.8 if side < 0 else -8.4
		for waypoint in [Vector3(visitor_start.x, 0, -12.5), Vector3(side * 30.0, 0, -12.5), Vector3(side * 30.0, 0, display_stop)]:
			game.walking_velocity = Vector3.ZERO
			var target := museum.to_global(waypoint)
			var offset: Vector3 = target - game.walker.position
			game.walker.rotation.y = atan2(-offset.x, -offset.z)
			Input.action_press("ui_up")
			for frame in 1440:
				game._walk(1.0 / 60.0)
				var remaining: Vector3 = target - game.walker.position
				if Vector2(remaining.x, remaining.z).length() < .24:
					break
			Input.action_release("ui_up")
			var remaining: Vector3 = target - game.walker.position
			if Vector2(remaining.x, remaining.z).length() >= .24:
				printerr("Visitor blocked on the outdoor route towards ", waypoint, " at ", game.walker.position)
				quit(1)
				return
	for title in ["Douglas DC-3", "Viggen", "Draken"]:
		var public_title: String = museum.HISTORICAL_TITLES[title]
		var plaque: Label3D = signs[labels.find(public_title)]
		var route_x := -30.0 if title == "Douglas DC-3" else 34.3 if title == "Draken" else 30.0
		var point := museum.to_global(Vector3(route_x, 0, plaque.position.z - 2.8))
		point.y = game._foot_height(point.x, point.z)
		var eye := point + Vector3.UP * 1.65
		if not game._on_foot_clear(point) or plaque.global_basis.z.dot(eye - plaque.global_position) <= 0.0:
			printerr("Visitors cannot approach the front of the outside plaque for ", title)
			quit(1)
			return
	print("The three outdoor labels face clear visitor positions on their approach side.")
	print("Visitors can walk from the marked visitor parking to both outdoor display pads.")
	print("Minimum walking clearance under a suspended exhibit: %.2f m" % minimum_suspended_clearance)
	print("%d exhibits, separation between aircraft parts, suspension cables and the walking route through the main hangar passed." % exhibits.size())
	game._finish_quit(false)

func check_service_model(game, museum, display: Node3D, caption: Label3D) -> void:
	var dimensions := {
		"Military tanker": Vector2(.701,.276),
		"Patrol launch": Vector2(1.59,.38),
		"Tracked carrier": Vector2(.69,.21),
		"Infantry fighting vehicle": Vector2(.655,.317),
	}
	var title := String(display.name)
	var model := display.get_node("Service model") as Node3D
	var part := model.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var local := display.global_transform.affine_inverse() * part.global_transform
	var bounds := local * part.get_aabb()
	assert(Vector2(bounds.size.x, bounds.size.z).distance_to(dimensions[title]) < .001)
	var stand := display.get_node("Gallery plinth") as MeshInstance3D
	var base := stand.get_aabb()
	assert(bounds.position.x > base.position.x + .1 and bounds.end.x < base.end.x - .1)
	assert(bounds.position.z > base.position.z + .1 and bounds.end.z < base.end.z - .1)
	assert(display.position.z + base.end.z < 16.98)
	var visitor: Vector3 = museum.to_global(Vector3(display.position.x,-.011,14.4))
	assert(game._on_foot_clear(visitor))
	assert(not game._on_foot_clear(museum.to_global(Vector3(display.position.x,-.011,display.position.z))))
	var scale_mark := display.find_children("*","Label3D",false,false)[0] as Label3D
	assert(scale_mark.text == "1:10" and scale_mark.is_visible_in_tree())
	for label: Label3D in [caption,scale_mark]:
		assert(label.global_basis.z.dot(visitor - label.global_position) > 0)
		assert(absf(label.global_position.x - display.global_position.x) < .001)
		assert(absf(label.global_position.z - display.global_position.z + .37) < .001)
	if title == "Tracked carrier":
		var olive := part.material_override as ShaderMaterial
		for parameter in ["paint", "normal_map", "orm"]:
			assert(olive.get_shader_parameter(parameter) is Texture2D)
	var mounts := display.get_node_or_null("Display mounts") as MeshInstance3D
	var tips: Array[Vector3] = []
	if title == "Patrol launch":
		assert(mounts and absf(bounds.position.y - .08) < .001)
		tips.assign([Vector3(-.273491,.083091,-.000231), Vector3(.233774,.081607,.000528)])
		for tip in tips:
			var anchored := false
			for vertex in mounts.mesh.get_faces():
				if vertex.distance_to(tip) < .0001:
					anchored = true
			assert(anchored)
	else:
		assert(not mounts and absf(bounds.position.y + .002) < .001)
	var contacts := {}
	for vertex: Vector3 in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var point := local * vertex
		for i in range(tips.size()-1,-1,-1):
			if tips[i].distance_to(point) < .0001:
				tips.remove_at(i)
		if point.y < .0001:
			var axle := (1 if point.x > 0 else -1)
			if title == "Military tanker" and absf(point.x) < .155:
				axle = 0
			contacts[Vector2i(axle, signi(roundi(point.z*100)))] = true
	assert(tips.is_empty())
	if not mounts:
		assert(contacts.size() == (6 if title == "Military tanker" else 4), title)
	print(title, " scale, support and visitor clearance passed.")


func check_scale_model(game, museum, plane: Node3D, caption: Label3D) -> void:
	var expected := {
		"Propeller fighter": Vector3(11.54,4.396,9.783),
		"Camouflaged jet": Vector3(10.645,5.477,14.935),
		"Silver jet": Vector3(9.570,4.559,14.935),
		"Twin-tail bomber": Vector3(31.090,4.896,20.238),
		"High-fin bomber": Vector3(23.216,6.249,22.657),
	}
	var title := String(plane.name)
	var model := plane.get_node("Measured airframe") as Node3D
	var part := model.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var cabinet := plane.get_node("Gallery plinth") as MeshInstance3D
	var base := cabinet.get_aabb()
	var bounds := (plane.global_transform.affine_inverse() * part.global_transform) * part.get_aabb()
	assert(bounds.size.distance_to(expected[title] * .1) < .001)
	assert(bounds.position.x > base.position.x + .1 and bounds.end.x < base.end.x - .1)
	assert(bounds.position.z > base.position.z + .1 and bounds.end.z < base.end.z - .1)
	assert(absf(cabinet.to_global(base.position).y + .011) < .001)
	assert(cabinet.mesh.get_surface_count() == 1 and absf(base.end.y) < .001)
	var scale_label := plane.find_children("*","Label3D",false,false)[0] as Label3D
	assert(scale_label.text == "1:10" and scale_label.is_visible_in_tree())
	var visitor: Vector3 = museum.to_global(Vector3(-1.5,-.011,plane.position.z))
	assert(game._on_foot_clear(visitor))
	assert(not game._on_foot_clear(museum.to_global(Vector3(plane.position.x,-.011,plane.position.z))))
	for label: Label3D in [caption,scale_label]:
		assert(label.global_basis.z.dot(visitor - label.global_position) > 0)
		assert(absf(label.global_position.z - plane.global_position.z) < .001)
		assert(absf(label.global_position.x - museum.global_position.x + 2.73) < .001)
	# Count contacts on either side of the centreline and at the tail or nose.
	var contacts := {}
	var mounts := plane.get_node_or_null("Display mounts") as MeshInstance3D
	var tips: Array[Vector3] = []
	if title == "Twin-tail bomber":
		assert(mounts and absf(bounds.position.y - .08) < .001)
		for point in [Vector3(.5528,.20267,-2.93045),Vector3(.49333,.8924,2.03738)]:
			var tip: Vector3 = model.transform * point
			var anchored := false
			for vertex in mounts.mesh.get_faces():
				if vertex.distance_to(tip) < .0001:
					anchored = true
			assert(anchored)
			tips.append(tip)
	else:
		assert(not mounts and absf(bounds.position.y) < .001)
	var local := plane.global_transform.affine_inverse() * part.global_transform
	for vertex: Vector3 in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var point := local * vertex
		if point.y < .0005:
			contacts[0 if absf(point.x) < .05 else signf(point.x)] = true
		for i in range(tips.size()-1,-1,-1):
			if tips[i].distance_to(point) < .0001:
				tips.remove_at(i)
	assert(tips.is_empty())
	if not mounts:
		assert(contacts.size() == 3, title)
	print(title, " scale, support and visitor clearance passed.")

func check_indoor_light(game, museum, compatibility: bool, indoor_count: int) -> void:
	var mask: int = museum.SHELTER_MASK
	assert(((game.city_sun.light_cull_mask & mask) == 0) == compatibility)
	if not compatibility:
		assert(museum.indoor_groups.is_empty())
		return
	assert(museum.indoor_groups.size() == indoor_count)
	var view := Camera3D.new()
	game.add_child(view)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	var plane := museum.get_node("Mosquito") as Node3D
	var group: Array = museum.indoor_groups[plane]
	museum.update_sun(Vector3(0, .8, .6))
	for sample in [[45, 1., 5., true], [24, 1., 5., false], [45, 1., 20., true],
			[45, 1., 21.5, false], [45, .8, 5., false], [12, 1., 5., false],
			[45, 1., 4., true], [45, 1., 80., false], [45, 1., 5., true]]:
		sun.directional_shadow_max_distance = sample[0]
		sun.shadow_opacity = sample[1]
		view.global_position = plane.global_position + Vector3.UP * sample[2]
		museum._update_receivers(view, sun)
		for mesh in group:
			assert(mesh.layers == (mask if sample[3] else 1))
	sun.shadow_enabled = false
	museum._update_receivers(view, sun)
	assert(group[0].layers == 1)
	sun.shadow_enabled = true
	museum._update_receivers(view, sun)
	assert(group[0].layers == mask)
	museum.update_sun(Vector3.DOWN)
	for mesh in museum.sheltered_casters:
		assert(mesh.layers == 1)
	sun.free()
	view.free()


func check_hangar_shadows(game, museum: Node3D, names: Array) -> void:
	var compatibility := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	check_indoor_light(game, museum, compatibility, names.size() - 3)
	var previous_mode: int = game.time_mode
	var previous_phase: float = game.day_phase
	var original := {}
	# Begin at twilight, then exercise the fixed and moving sun paths.
	for phase in [[2,.25,false], [0,0.,true], [1,0.,false], [2,0.,true], [2,.75,false]]:
		game.time_mode = phase[0]
		game.day_phase = phase[1]
		game._update_daylight(0.)
		var sheltered: bool = compatibility and phase[2]
		for index in names.size():
			var plane := museum.get_node(names[index])
			var casters := 0
			for mesh: MeshInstance3D in plane.find_children("*", "MeshInstance3D", true, false):
				if not original.has(mesh):
					original[mesh] = mesh.cast_shadow
				if original[mesh] == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
					casters += 1
				if sheltered and index >= 3 and original[mesh] == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
					assert(mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
				else:
					assert(mesh.cast_shadow == original[mesh], "Unexpected shadow change on " + names[index])
			assert(casters > 0)
	game.time_mode = previous_mode
	game.day_phase = previous_phase
	game._update_daylight(0.)
	print("Museum daylight, night and twilight shadow transitions passed. Compatibility: ", compatibility)


func check_siding(museum: Node3D, cores: Array[MeshInstance3D]) -> void:
	var texture := preload("res://environment/aviation_siding.svg")
	var profile := texture.get_image()
	assert(profile.has_mipmaps())
	var ribs := 0
	var y := profile.get_height() / 2
	for x in range(1, profile.get_width()):
		if profile.get_pixel(x - 1, y).r < .775 and profile.get_pixel(x, y).r >= .775:
			ribs += 1
	assert(ribs == 8)
	var panels: Array[MeshInstance3D] = []
	for wall in cores:
		if wall.get_parent() != museum:
			continue
		var finish := wall.get_active_material(0) as StandardMaterial3D
		if not finish or finish.albedo_texture != texture:
			continue
		panels.append(wall)
		# Measure the outward face in the actual mesh atlas.
		var arrays := wall.mesh.surface_get_arrays(0)
		var uv := Rect2()
		var first := true
		for i in arrays[Mesh.ARRAY_VERTEX].size():
			if arrays[Mesh.ARRAY_NORMAL][i].z < -.99:
				var point: Vector2 = arrays[Mesh.ARRAY_TEX_UV][i]
				uv = Rect2(point, Vector2.ZERO) if first else uv.expand(point)
				first = false
		assert(not first and uv.size.x > 0.0)
		var pitch := wall.get_aabb().size.x / (uv.size.x * finish.uv1_scale.x * ribs)
		assert(absf(pitch - .1375) < .0001)
		assert(is_equal_approx(uv.size.y * finish.uv1_scale.y, 1.0))
	assert(panels.size() == 3 and museum.get_node("Hangar fascia") in panels)
	var wings := panels.filter(func(panel): return is_equal_approx(panel.get_aabb().size.y, 4.4))
	assert(wings.size() == 2 and wings[0].material_override == wings[1].material_override)

func check_hurricane_paint(plane: Node3D, outline: PackedVector2Array) -> void:
	var texture := preload("res://environment/hurricane_paint.svg")
	var paint := texture.get_image()
	assert(paint.has_mipmaps() and paint.get_size() == Vector2i(1024, 1024))
	assert(not plane.has_node("Wing markings") and not plane.has_node("Belly radiator fairing"))
	var finish: StandardMaterial3D = plane.get_node("Fuselage").get_active_material(0)
	assert(finish.albedo_texture == texture and finish.roughness > .6)
	var sides := {}
	var painted := 0
	for part: MeshInstance3D in plane.find_children("*", "MeshInstance3D", true, false):
		if part.get_active_material(0) != finish:
			continue
		painted += 1
		var arrays := part.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		assert(uv.size() == points.size())
		for coord in uv:
			assert(coord.x > 0 and coord.y > 0 and coord.x < 1 and coord.y < 1)
		if not is_equal_approx(part.position.y, 1.32):
			continue
		var side := signf(part.get_aabb().get_center().x)
		sides[side] = true
		for i in points.size():
			if points[i].y > 0:
				var target := Vector2(512, 200) + Vector2(points[i].x, points[i].z) * 90
				assert((uv[i] * 1024).distance_to(target) < .01)
		var x := 512 + roundi(331 * side)
		var centre := paint.get_pixel(x, 197)
		var ring := paint.get_pixel(x, 231)
		assert(centre.r > centre.b and ring.b > ring.r)
		for i in 48:
			var edge := (Vector2(331, -3) + Vector2.from_angle(i * TAU / 48) * 52) / 90
			assert(Geometry2D.is_point_in_polygon(edge, outline))
	assert(painted == 5 and sides.has(-1.0) and sides.has(1.0))

func check_hurricane_display(plane: Node3D) -> void:
	var hull := plane.get_node("Fuselage") as MeshInstance3D
	var hood := plane.get_node("Canopy") as MeshInstance3D
	var gear := plane.get_node("Landing gear metalwork") as MeshInstance3D
	var metal := {}
	for vertex in hull.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		metal[vertex] = true
	# All three panes meet the painted bows on both sides. Only the
	# windscreen foot is submerged in the nose instead of sharing vertices.
	var skin := hull.mesh.get_faces()
	# Each outlet has a dark cap outside the skin and a base inside it.
	var fittings: PackedVector3Array = gear.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for side in [-1, 1]:
		for stub in 3:
			var base := Vector3(side * (.455 + .018*stub), 1.645, -3.47 + .245*stub)
			var cap := base + Vector3.BACK.rotated(Vector3.UP, side*.83) * .27
			var found := false
			for v in fittings:
				if v.distance_to(cap) < .001:
					found = true
					break
			assert(found, "Missing Hurricane exhaust outlet")
			var contact := false
			for i in range(0,skin.size(),3):
				if Geometry3D.segment_intersects_triangle(base,cap,skin[i],skin[i+1],skin[i+2]) != null:
					contact = true
					break
			assert(contact, "Exhaust does not meet the cowling")
	var boundaries := {}
	var glass: PackedVector3Array = hood.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for vertex in glass:
		if vertex.z < -1.0:
			var foot := hood.position + vertex
			var covered := false
			for i in range(0,skin.size(),3):
				if Geometry3D.segment_intersects_triangle(foot,foot + Vector3.UP*.15,
						skin[i],skin[i+1],skin[i+2]) != null:
					covered = true
					break
			assert(covered, "Gap at Hurricane windscreen foot")
			continue
		var point := hood.position + vertex
		assert(metal.has(point), "Glass separated from Hurricane frame")
		boundaries[point] = true
	assert(boundaries.size() == 45 and hood.mesh.get_faces().size() == 36 * 3)
	var triangles := 0
	for part: MeshInstance3D in plane.find_children("*", "MeshInstance3D", true, false):
		triangles += part.mesh.get_faces().size() / 3
	assert(triangles <= 3250)
	var hubs := gear.mesh.get_faces()
	for part: MeshInstance3D in plane.find_children("*", "MeshInstance3D", false, false):
		if part.mesh is CylinderMesh and is_equal_approx(part.mesh.height, .23):
			check_wheel_caps(part.position, hubs)

func check_wheel_caps(center: Vector3, hubs: PackedVector3Array) -> void:
	for side in [-1, 1]:
		var cap: Vector3 = center + Vector3.RIGHT * side * .148
		var found := false
		for vertex in hubs:
			if cap.distance_to(vertex) < .001:
				found = true
				break
		assert(found, "Uncentered wheel hub")

func check_mustang_canopy(plane: Node3D) -> void:
	var hood := plane.get_node("Canopy") as MeshInstance3D
	var hull := plane.get_node("Fuselage") as MeshInstance3D
	assert(hood.mesh.get_surface_count() == 1 and hull.mesh.get_surface_count() == 1)
	var metal := {}
	for vertex in hull.mesh.get_faces():
		metal[vertex.snappedf(.001)] = true
	# Both sides of the swept hoop must meet the glass at the crown and sills.
	var joins := [0, 0]
	for vertex: Vector3 in hood.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if vertex.z > -.54 and vertex.z < -.35:
			assert(metal.has((hood.position + vertex).snappedf(.001)))
			joins[int(vertex.x > 0)] += 1
	assert(joins[0] >= 8 and joins[1] >= 8)
	assert(hood.mesh.get_faces().size() < 196 * 3)

func check_jet_fittings(museum: Node3D) -> void:
	var mustang := museum.get_node("P-51 Mustang") as Node3D
	if not mustang.has_node("Measured airframe"):
		check_mustang_canopy(mustang)
	var trainer := museum.get_node("SK 60") as Node3D
	var exhausts := 0
	var count := 0
	for plane in museum.get_children():
		if not plane.has_meta("aircraft_kind") or plane.has_node("Measured airframe"):
			continue
		var outline := PackedVector2Array(museum._wing_profile(plane.get_meta("aircraft_kind")))
		var wing := plane.get_node("Tapered wing") as MeshInstance3D
		var kind: int = plane.get_meta("aircraft_kind")
		if kind not in [museum.Aircraft.VIGGEN, museum.Aircraft.DRAKEN, museum.Aircraft.SK60]:
			var tail := plane.get_node("Tailplane") as MeshInstance3D
			assert(tail.mesh.get_surface_count() == 1)
			var panels := tail.mesh.get_faces()
			assert(panels.size() == 24 * 3)
			for side in [-1, 1]:
				for y in [-.07, .07]:
					var tip := Vector3(side * 2.11, y, .54)
					var found := false
					for vertex in panels:
						if vertex.is_equal_approx(tip):
							found = true
							break
					assert(found, "Missing horizontal stabilizer tip")
		if kind == museum.Aircraft.HURRICANE:
			check_hurricane_paint(plane, outline)
			count += 1
			continue
		var top := wing.position.y + wing.get_aabb().end.y
		var marks := plane.get_node("Wing markings") as MeshInstance3D
		assert(marks.mesh.get_surface_count() == 1 and marks.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		assert(absf(marks.position.y - top - .004) < .00001)
		var faces := marks.mesh.get_faces()
		assert(faces.size() == 2 * 24 * 3 * 3)
		for i in range(0, faces.size(), 3):
			assert((faces[i+1] - faces[i]).cross(faces[i+2] - faces[i]).y < 0)
		for vertex in faces:
			var point := marks.transform * vertex
			assert(Geometry2D.is_point_in_polygon(Vector2(absf(point.x), point.z), outline))
		count += 1
		if plane != trainer:
			continue
		var pods := trainer.get_node("Trainer engine pods") as MeshInstance3D
		var hull := trainer.get_node("Fuselage") as MeshInstance3D
		var hood := trainer.get_node("Canopy") as MeshInstance3D
		assert(pods.mesh.get_surface_count() == 1)
		assert(hood.get_aabb().size.x > 1.4 and hood.position.z < -2.0)
		var skin := pods.mesh.get_faces()
		var rear := PackedVector3Array()
		for vertex in skin:
			rear.append(Vector3(vertex.x,vertex.y,-vertex.z))
		var body := hull.mesh.get_faces()
		# Rounded nose reaches near full tip width within the first 15 cm.
		assert(radial_depth(body,Vector3(.20,1.56,-5)) < -4.5)
		for side in [-1,1]:
			var center := Vector3(side*1.04,1.54,-3)
			# Keep the entire inner lip clear of the cabin, including both arches.
			var bore_edge := center + Vector3(-side*.28,0,0)
			assert(absf(bore_edge.x) > hull.get_aabb().end.x)
			assert(absf(bore_edge.x) > -hull.get_aabb().position.x)
			assert(absf(bore_edge.x) > hood.get_aabb().size.x*.5)
			assert(radial_depth(skin,bore_edge) < -1.57)
			var inlet := radial_depth(skin,center + Vector3.UP*.30)
			var outlet := radial_depth(rear,center + Vector3.UP*.24)
			assert(inlet < -1.60 and outlet < -1.88)
			for i in 12:
				var probe := center + Vector3.UP.rotated(Vector3.BACK,TAU*i/12+.05)*.20
				assert(radial_depth(skin,probe) > inlet+.35)
				assert(radial_depth(rear,probe) > outlet+.28)
			var mount := Vector3(side*.68,1.55,-3)
			assert(radial_depth(body,mount) < radial_depth(skin,mount))
			assert(radial_depth(skin,center + Vector3.UP*.36) < -.95)
			assert(wing.position.y + wing.get_aabb().position.y < center.y+.36)
			exhausts += 1
		for side in 2:
			var cable := museum.get_node("Suspension cable SK 60 %d" % side) as MeshInstance3D
			var anchor := trainer.to_local(cable.to_global(Vector3.BACK * cable.get_aabb().end.z))
			assert(absf(anchor.y - top) < .001)
			assert(Geometry2D.is_point_in_polygon(Vector2(absf(anchor.x), anchor.z), outline))
	var measured := 0
	for title in ["Mosquito", "P-51 Mustang", "Spitfire", "Douglas DC-3"]:
		if museum.get_node(title).has_node("Measured airframe"):
			measured += 1
	assert(count + measured == 10 and exhausts == 2)


func check_delta_metalwork(plane: Node3D, tail: float) -> void:
	var sleeve := plane.get_node("Exhaust sleeve") as MeshInstance3D
	var hubs := plane.get_node("Landing gear metalwork") as MeshInstance3D
	for part in [sleeve, hubs]:
		assert(part.mesh.get_surface_count() == 1)
		var finish := part.mesh.surface_get_material(0) as StandardMaterial3D
		assert(finish.metallic > .5 and finish.vertex_color_use_as_albedo)
		var arrays: Array = part.mesh.surface_get_arrays(0)
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i in range(0, indices.size(), 3):
			var a := vertices[indices[i]]
			var b := vertices[indices[i+1]]
			var c := vertices[indices[i+2]]
			assert((c-a).cross(b-a).dot(normals[indices[i]]) > 0, "Inverted metal face")
	var center := Vector3(0, sleeve.get_aabb().get_center().y, tail)
	assert(absf(sleeve.get_aabb().end.z - tail) < .001)
	# Probe the opening, including the barrel, to catch a cap across the duct.
	for y in [-.10, .16]:
		var probe: Vector3 = center + Vector3.UP * y
		var depth := INF
		for part in [plane.get_node("Fuselage"), plane.get_node("Intakes and exhaust"), sleeve]:
			var faces: PackedVector3Array = part.mesh.get_faces()
			for i in range(0, faces.size(), 3):
				var hit = Geometry3D.segment_intersects_triangle(probe + Vector3.BACK, probe + Vector3.FORWARD,
					faces[i], faces[i+1], faces[i+2])
				if hit != null:
					depth = minf(depth, tail - hit.z)
		if plane.name == &"Viggen" and y > 0:
			assert(depth > .12 and depth < .31, "Missing upper reverser")
		else:
			assert(absf(depth - .70) < .001, "Duct obstructed or open at the back")


func check_radial_display(plane: Node3D) -> void:
	var prop := plane.get_node("Four-blade propeller") as MeshInstance3D
	var engine := plane.get_node("Radial engine") as MeshInstance3D
	var gear := plane.get_node("Landing gear metalwork") as MeshInstance3D
	for part in [prop, engine, gear]:
		assert(part.mesh.get_surface_count() == 1)
	var tips := {}
	for vertex in prop.mesh.get_faces():
		var p: Vector3 = prop.transform * vertex
		assert(p.y > .10)
		if Vector2(vertex.x, vertex.y).length() > 1.21:
			tips[posmod(roundi(atan2(vertex.y, vertex.x) / (PI*.5)), 4)] = true
		if Vector2(p.x, p.y - prop.position.y).length() > .60:
			assert(p.z < engine.get_aabb().position.z, "Blade clips the cowling")
	assert(tips.size() == 4)
	# Probe the lip, each cylinder and the space between adjacent heads.
	var skin := engine.mesh.get_faces()
	for i in 9:
		var axis := Vector3.UP.rotated(Vector3.BACK, TAU * i / 9)
		var origin := Vector3(0,prop.position.y,-5)
		var head := radial_depth(skin,origin + axis*.53)
		var gap := radial_depth(skin,origin + axis.rotated(Vector3.BACK, PI/9)*.53)
		var lip := radial_depth(skin,origin + axis*.75)
		assert(lip < -4.17 and head > -4.08 and head < -4.0)
		assert(is_equal_approx(gap, -3.8))

	check_gear_and_fin(plane, 1.59)


func check_gear_and_fin(plane: Node3D, body_height: float) -> void:
	var gear := plane.get_node("Landing gear metalwork") as MeshInstance3D
	# Require both ends of each leg to enter real geometry.
	var wheels := 0
	for tire: MeshInstance3D in plane.find_children("*", "MeshInstance3D", false, false):
		if not tire.mesh is CylinderMesh or not is_equal_approx(tire.mesh.height, .23):
			continue
		wheels += 1
		var point := tire.position
		assert(absf(point.y - tire.get_aabb().size.x*.5) < .001)
		var anchor := Vector3(point.x*.77, body_height if point.x == 0 else body_height-.22, point.z+.25)
		if body_height == 1.88 and point.x != 0:
			anchor.x = point.x
			anchor.y = 1.48 if plane.name == &"Douglas DC-3" else 1.75
		assert(absf(tire.global_basis.x.length()-tire.global_basis.z.length()) < .001)
		var axis := (anchor-point).normalized()
		var ends := 0
		for v in gear.mesh.get_faces():
			if v.distance_to(point) < .05:
				ends |= 1
			if v.distance_to(anchor) < .07 and absf((v-anchor).dot(axis)) < .001:
				ends |= 2
		assert(ends == 3)
		var contact := false
		for piece: MeshInstance3D in plane.find_children("*", "MeshInstance3D", false, false):
			if piece == gear or piece.mesh is CylinderMesh:
				continue
			var faces := piece.mesh.get_faces()
			for i in range(0,faces.size(),3):
				if Geometry3D.segment_intersects_triangle(point,anchor,piece.transform*faces[i],
						piece.transform*faces[i+1],piece.transform*faces[i+2]) != null:
					contact = true
					break
		assert(contact, "Landing leg misses the airframe")
	assert(wheels == 3)

	# Compare the root of the rudder with the upper skin at the same station.
	var fin := plane.find_child("Vertical tail",true,false) as MeshInstance3D
	var hull := plane.get_node("Fuselage") as MeshInstance3D
	var heights: Array[float] = []
	for part in [fin,hull]:
		var local: Transform3D = plane.global_transform.affine_inverse() * part.global_transform
		var faces: PackedVector3Array = part.mesh.get_faces()
		var height := INF if part == fin else -INF
		for i in range(0,faces.size(),3):
			var hit = Geometry3D.ray_intersects_triangle(Vector3(.01,0,4.02), Vector3.UP,
					local*faces[i],local*faces[i+1],local*faces[i+2])
			if hit != null:
				height = minf(height,hit.y) if part == fin else maxf(height,hit.y)
		assert(is_finite(height))
		heights.append(height)
	assert(heights[0] < heights[1], "Rudder floats above the tail")


func radial_depth(skin: PackedVector3Array, origin: Vector3) -> float:
	var depth := INF
	for i in range(0,skin.size(),3):
		var hit = Geometry3D.ray_intersects_triangle(origin, Vector3.BACK, skin[i],skin[i+1],skin[i+2])
		if hit != null:
			depth = minf(depth, hit.z)
	assert(is_finite(depth))
	return depth


func check_tempest(plane: Node3D) -> void:
	var prop := plane.get_node("Four-blade propeller") as MeshInstance3D
	var radiator := plane.get_node("Chin radiator and exhaust stacks") as MeshInstance3D
	var hull := plane.get_node("Fuselage") as MeshInstance3D
	var skin := radiator.mesh.get_faces()
	var center := Vector3(0,prop.position.y-.675,-5)
	var lip := radial_depth(skin, center + Vector3(.38,.01,0))
	var cooler := radial_depth(skin, center + Vector3(.14,.01,0))
	var core := radial_depth(skin, center + Vector3(.22,.01,0))
	assert(lip + .07 < cooler and cooler + .08 < core)
	var tips := {}
	for vertex in prop.mesh.get_faces():
		var p: Vector3 = prop.transform * vertex
		var radius := Vector2(p.x,p.y-prop.position.y).length()
		if radius > .36:
			assert(p.z < minf(lip,hull.get_aabb().position.z))
		if radius > 1.98:
			tips[posmod(roundi(atan2(vertex.y,vertex.x)/(PI*.5)),4)] = true
	assert(tips.size() == 4)
	assert(prop.position.z + prop.get_aabb().end.z >= hull.get_aabb().position.z)
	var stacks := [0,0]
	for vertex in skin:
		if absf(vertex.x) > .6 and vertex.y > prop.position.y-.05:
			var side := 0 if vertex.x < 0 else 1
			var index := roundi((vertex.z+3.54)/.163)
			assert(index in range(6))
			stacks[side] |= 1 << index
	assert(stacks == [63,63])


func check_stock_propeller(prop: MeshInstance3D, blades: int, cowling_z: float) -> void:
	var tips := {}
	var basis := prop.global_basis
	assert(absf(basis.x.length()-basis.y.length()) < .001)
	assert(absf(basis.x.dot(basis.y)) < .001)
	for vertex in prop.mesh.get_faces():
		var radius := Vector2(vertex.x,vertex.y).length()
		if radius > .31:
			var point: Vector3 = prop.transform * vertex
			assert(point.z < cowling_z)
			assert(prop.to_global(vertex).y > .05)
		if radius > 1.21:
			tips[posmod(roundi(atan2(vertex.y,vertex.x)*blades/TAU),blades)] = true
	assert(tips.size() == blades)
	assert(prop.position.z + prop.get_aabb().end.z >= cowling_z)
