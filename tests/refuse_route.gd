extends SceneTree

const TOWN_NAMES := {
	"en": "Harbor Town", "sv": "Sjöstaden", "de": "Hafenstadt", "es": "Ciudad portuaria",
	"fi": "Satamakaupunki", "fr": "Ville portuaire", "nb": "Havnebyen",
}

func _initialize() -> void:
	call_deferred("check_route")

func check_route() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var tile := game.vehicle_selector.get_child(game.REFUSE) as Button
	if tile.text != "Garbage truck" or tile.accessibility_name.to_upper().contains("ECO 24"):
		printerr("The refuse truck gallery card has outdated fleet lettering")
		quit(1)
		return
	tile.pressed.emit()
	game.start_button.pressed.emit()
	var parked_truck: Node3D = game.parked_cars[game.REFUSE].get_child(0)
	var shell := game.vehicle_model.find_child("Compactor body", true, false) as MeshInstance3D
	var clean := shell.get_active_material(0)
	game._show_mud(true)
	assert(shell.get_active_material(0).next_pass == game.mud_finish)
	game._show_mud(false)
	assert(shell.get_active_material(0) == clean)
	if not check_livery(game.vehicle_model, parked_truck):
		quit(1)
		return
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	game._update_route_arrows()
	if not game.navigator.cached_wide_turns:
		printerr("Refuse collection requires the long-vehicle route")
		quit(1)
		return
	if not check_tram_junctions(game.navigator):
		quit(1)
		return
	var first_bin: Node3D = game.villa_refuse_bins.front()
	var curb_position := first_bin.global_position
	game.ambulance.basis = Basis.looking_at(Vector3.RIGHT)
	game.ambulance.position.z = -53.7
	game.ambulance.position.x += curb_position.x - game.vehicle_model.to_global(Vector3(0, .315, -3.985)).x
	game.ambulance.position.y = game._surface_height(game.ambulance.position.x, game.ambulance.position.z)
	game._help_at_target()
	await create_timer(1.0).timeout
	if not game.refuse_lift or not game.refuse_lift.is_running() or first_bin.global_position.distance_to(curb_position) < .2:
		printerr("The game must be saved with a villa bin partway through the lift")
		quit(1)
		return
	game._save_checkpoint()
	print("The villa bin was saved midway through the lift.")
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	var restored_bin: Node3D = game.villa_refuse_bins.front()
	if not restored_bin.global_position.is_equal_approx(curb_position) or game._nearby_villa_bin() != restored_bin:
		printerr("An interrupted villa pickup must be available to retry at the curb")
		quit(1)
		return
	print("The interrupted lift restored the bin to the curb.")
	if not await check_villa_collection(game):
		quit(1)
		return
	print("The villa route collected every recycling bin.")
	var initial_points: int = game.delivery_points
	var initial_wallet: int = game.wallet
	var launch_speeds: Array[float] = []
	for stop in 3:
		if stop == 1:
			var completed_stop_pose: Transform3D = game.ambulance.global_transform
			game.queue_free()
			await process_frame
			game = load("res://main.tscn").instantiate()
			root.add_child(game)
			game._resume_road_checkpoint()
			if game.emptied_villa_bins.size() != game.villa_refuse_bins.size():
				printerr("Completed villa pickups must survive resuming the route")
				quit(1)
				return
			if game.mission_index != 1 or game._vehicle_payload() != 400:
				printerr("The first collection must survive the automatic checkpoint")
				quit(1)
				return
			# Revisit the previous stop even if the saved vehicle pose required recovery.
			var restored_receipts: PackedStringArray = game.phone.delivery_receipts.duplicate()
			game.ambulance.global_transform = completed_stop_pose
			game._help_at_target()
			if game.mission_index != 1 or game._vehicle_payload() != 400 \
					or game.wallet != initial_wallet + 10 or restored_receipts.size() != 1 \
					or game.phone.delivery_receipts != restored_receipts \
					or (game.refuse_lift and game.refuse_lift.is_running()):
				printerr("Revisiting the completed stop changed route state. Step: ", game.mission_index,
					", load: ", game._vehicle_payload(), ", coins: ", game.wallet, " expected ", initial_wallet + 10,
					", receipts: ", game.phone.delivery_receipts, " restored ", restored_receipts,
					", lift active: ", game.refuse_lift != null and game.refuse_lift.is_running())
				quit(1)
				return
		game.ambulance.position = game._mission_destination()
		if game._vehicle_payload() != stop * 400 or (stop < 2 and not game.refuse_bins[stop].visible):
			printerr("Unexpected bin or payload at stop ", stop)
			quit(1)
			return
		game.mouse_gas = true
		game._drive(1.0 / 60.0)
		launch_speeds.append(game.speed)
		game.mouse_gas = false
		game.speed = 0.0
		var truck: Node3D = game.vehicle_model
		var compactor: Node3D = truck.find_child("Compactor body", true, false)
		var livery_poses: Dictionary[Node3D, Transform3D] = {}
		for side in [-1, 1]:
			for prefix in ["RefuseBadge", "RefuseWordmark", "RefuseSlogan"]:
				var part := truck.get_node("%s%d" % [prefix, side]) as Node3D
				livery_poses[part] = compactor.global_transform.affine_inverse() * part.global_transform
		var curb: Vector3 = game.refuse_bins[stop].global_position if stop < 2 else Vector3.ZERO
		var parked_car: Node3D = game.parked_cars[3]
		var parked_pose := parked_car.global_transform
		var parked_visible := parked_car.visible
		var nearby_car_bounds := AABB()
		if stop == 0:
			parked_car.global_basis = game.ambulance.global_basis
			parked_car.global_position = curb + game.ambulance.global_basis.x * 3.5
			parked_car.show()
			nearby_car_bounds = parked_car.global_transform * game._model_bounds(parked_car, parked_car)
		if stop == 1:
			game.ambulance.rotation.y = -PI*.5
			game.message_timer = 0
			game._help_at_target()
			if game.refuse_lift != null or game.mission_index != stop \
					or game.status_label.text != tr(game.REFUSE_BIN_ALIGNMENT_HINT):
				printerr("Facing the bin must show the alignment hint and leave the lift stopped")
				quit(1)
				return
			var previous_gentle: bool = game.gentle_driving
			game.gentle_driving = true
			game.parked_at_target = game.HELP_DURATION*.5
			game._update_arrival(game.HELP_DURATION)
			if game.refuse_lift != null or not is_zero_approx(game.parked_at_target):
				printerr("Automatic collection must reset its wait while the truck faces the bin")
				quit(1)
				return
			game.ambulance.rotation.y = PI*.5
			game._update_arrival(game.HELP_DURATION*.75)
			if game.refuse_lift != null:
				printerr("Automatic collection must allow a full wait after turning")
				quit(1)
				return
			game._update_arrival(game.HELP_DURATION*.30)
			game.gentle_driving = previous_gentle
		else:
			game._help_at_target()
		if stop < 2:
			var loading_pose: Transform3D = game.ambulance.transform
			game.mouse_gas = true
			game._drive(1.0 / 60.0)
			game.mouse_gas = false
			game.mouse_brake = true
			game._drive(1.0 / 60.0)
			game.mouse_brake = false
			if game.speed != 0 or not game.ambulance.transform.is_equal_approx(loading_pose):
				printerr("Truck moved during bin lift")
				quit(1)
				return
			var bin: Node3D = game.refuse_bins[stop]
			var comb := game.vehicle_model.find_child("LoadingCombPivot", true, false) as Node3D
			var teeth := comb.find_children("Loading comb tooth*", "MeshInstance3D", false, false)
			var lid := bin.get_node("LidHinge") as Node3D
			var cover := lid.get_node("Hinged lid") as MeshInstance3D
			var tub := bin.get_node("Bin tub") as MeshInstance3D
			var envelope := tub.transform * tub.get_aabb()
			if teeth.size() != 16 or not envelope.size.is_equal_approx(Vector3(.67, .799, .58)):
				printerr("The clearance check needs all sixteen teeth and the full bin envelope")
				quit(1)
				return
			var midpoint := create_timer(1.25)
			while midpoint.time_left > 0.0:
				await process_frame
				if not bin_has_lift_clearance(bin, cover, teeth, envelope):
					quit(1)
					return
				if not livery_follows_body(compactor, livery_poses):
					printerr("Side livery shifted relative to the compactor body during the lift")
					quit(1)
					return
				if stop == 0 and (bin.global_transform * game._model_bounds(bin, bin)).intersects(nearby_car_bounds):
					printerr("The bin clipped the parked car during lifting")
					quit(1)
					return
			if comb.rotation.x < deg_to_rad(140.0) or not bin.global_basis.y.is_equal_approx(comb.global_basis.y):
				printerr("The loaded bin did not tip with the comb and its teeth")
				quit(1)
				return
			if lid.rotation.x < deg_to_rad(85.0):
				printerr("The bin lid did not open during tipping")
				quit(1)
				return
			if bin.global_position.y <= curb.y + .8:
				printerr("Bin did not lift above the loading edge")
				quit(1)
				return
			var settling := create_timer(1.45)
			while settling.time_left > 0.0:
				await process_frame
				if not bin_has_lift_clearance(bin, cover, teeth, envelope):
					quit(1)
					return
				if not livery_follows_body(compactor, livery_poses):
					printerr("Side livery shifted relative to the compactor body during the lift")
					quit(1)
					return
				if stop == 0 and (bin.global_transform * game._model_bounds(bin, bin)).intersects(nearby_car_bounds):
					printerr("The bin clipped the parked car during lowering")
					quit(1)
					return
			parked_car.global_transform = parked_pose
			parked_car.visible = parked_visible
			if not is_zero_approx(comb.rotation.x) or not is_zero_approx(lid.rotation.x) or not bin.visible or bin.global_position.distance_to(curb) > .01 or absf(bin.rotation.x) > .01:
				printerr("Bin did not return upright to the curb")
				quit(1)
				return
		if game.mission_index != stop + 1:
			printerr("Garbage truck stop failed: ", stop)
			quit(1)
			return
		if stop < 2 and not check_next_stop(game):
			printerr("The marker and phone must direct the driver to the next stop after pickup ", stop + 1)
			quit(1)
			return
	if not (launch_speeds[0] > launch_speeds[1] and launch_speeds[1] > launch_speeds[2] and launch_speeds[2] > 0):
		printerr("Payload did not affect acceleration: ", launch_speeds)
		quit(1)
		return
	if game.mode != "complete" or game._vehicle_payload() != 0 or game.delivery_points != initial_points + 30 or game.wallet != initial_wallet + 30:
		printerr("Unloading or payment failed")
		quit(1)
		return
	var discharge: AudioStreamPlayer3D = game.refuse_contents
	assert(discharge.playing and discharge.stream == preload("res://audio/refuse_unload.wav"))
	assert(game.vehicle_model.to_local(discharge.global_position).z < -3.9)
	discharge.stop()
	game._help_at_target()
	assert(not discharge.playing)
	print("Refuse collection, unloading and payment passed.")
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if not game.road_checkpoint.is_empty() or game.wallet != initial_wallet + 30:
		printerr("Completed collection left a replayable paid delivery")
		quit(1)
		return
	game._finish_quit()

func check_next_stop(game: Node3D) -> bool:
	var next_stop: Vector3 = game._mission_destination() + Vector3.UP * .05
	var next_job: String = game._vehicle_tasks()[game._mission_stop()]
	return game.mission_marker.visible and game.mission_marker.global_position.is_equal_approx(next_stop) \
		and game.phone.current_job == next_job

func bin_has_lift_clearance(bin: Node3D, cover: MeshInstance3D, teeth: Array[Node], envelope: AABB) -> bool:
	var to_bin := bin.global_transform.affine_inverse()
	var cover_bounds := (to_bin * cover.global_transform) * cover.get_aabb()
	# Conservatively include the whole cavity. Allow hinge contact at the top.
	var contact := envelope.intersection(cover_bounds).size
	if minf(contact.y, contact.z) > .001:
		printerr("The lid clipped the bin")
		return false
	for tooth: MeshInstance3D in teeth:
		var tooth_bounds := (to_bin * tooth.global_transform) * tooth.get_aabb()
		if envelope.intersects(tooth_bounds):
			printerr("A comb tooth clipped the bin")
			return false
	return true

func livery_follows_body(body: Node3D, expected: Dictionary[Node3D, Transform3D]) -> bool:
	var inverse := body.global_transform.affine_inverse()
	for part in expected:
		if not part.is_visible_in_tree() or not (inverse * part.global_transform).is_equal_approx(expected[part]):
			return false
	return true

func check_livery(driven: Node3D, parked: Node3D) -> bool:
	var slogans: Array[Label3D] = []
	for truck in [driven, parked]:
		var shell := truck.find_child("Compactor body", true, false) as MeshInstance3D
		var enamel := shell.get_active_material(0) as ShaderMaterial
		assert(enamel and enamel.shader == preload("res://environment/refuse_body_enamel.gdshader"))
		var cheeks: Array[Node] = truck.find_children("Hopper cheek*", "MeshInstance3D", true, false)
		assert(cheeks.size() == 2)
		for cheek: MeshInstance3D in cheeks:
			assert(cheek.get_active_material(0) == enamel)
		if truck.find_child("Fleet marking*", true, false):
			printerr("The old ECO 24 lettering returned on ", truck.name)
			return false
		for side in [-1, 1]:
			var badge := truck.get_node_or_null("RefuseBadge%d" % side) as Sprite3D
			var wordmark := truck.get_node_or_null("RefuseWordmark%d" % side) as Label3D
			var slogan := truck.get_node_or_null("RefuseSlogan%d" % side) as Label3D
			if not badge or not badge.texture or badge.texture.resource_path != "res://art/refuse_logo.svg" \
					or not wordmark or wordmark.text != "Harbor Town" or not wordmark.uppercase or not slogan:
				printerr("Missing side livery on ", truck.name)
				return false
			for part: Node3D in [badge, wordmark, slogan]:
				if part.position.x * side <= 1.24 or part.basis.z.x * side < .99:
					printerr("Refuse livery must face out from both panels")
					return false
			slogans.append(slogan)
		for label: Label3D in truck.find_children("*", "Label3D", true, false):
			if label.text.to_upper().contains("ECO 24"):
				printerr("The old fleet lettering returned in a refuse truck label")
				return false
	var original_locale := TranslationServer.get_locale()
	var valid := true
	for locale in ["en", "sv", "de", "es", "fi", "fr", "nb"]:
		TranslationServer.set_locale(locale)
		for slogan in slogans:
			var translated := slogan.atr(slogan.text)
			var width := ThemeDB.fallback_font.get_string_size(translated, HORIZONTAL_ALIGNMENT_LEFT, -1, slogan.font_size).x
			if width * slogan.pixel_size > 2.65 or (locale != "en" and translated == slogan.text):
				printerr("Refuse slogan is untranslated or extends off the panel in ", locale)
				valid = false
		for truck in [driven, parked]:
			for side in [-1, 1]:
				var badge := truck.get_node("RefuseBadge%d" % side) as Sprite3D
				var title := truck.get_node("RefuseWordmark%d" % side) as Label3D
				var slogan := truck.get_node("RefuseSlogan%d" % side) as Label3D
				if title.atr(title.text) != TOWN_NAMES[locale]:
					printerr("Wrong refuse town name in ", locale, " on ", truck.name)
					valid = false
				var title_font := title.font if title.font else ThemeDB.fallback_font
				var slogan_font := slogan.font if slogan.font else ThemeDB.fallback_font
				var title_height := (title_font.get_height(title.font_size) + title.outline_size*2) * title.pixel_size
				var slogan_height := (slogan_font.get_height(slogan.font_size) + slogan.outline_size*2) * slogan.pixel_size
				if title.position.y - slogan.position.y <= (title_height + slogan_height)*.5:
					printerr("The two lines of refuse livery overlap on ", truck.name)
					valid = false
				for prefix in ["RefuseWordmark", "RefuseSlogan"]:
					var label := truck.get_node("%s%d" % [prefix, side]) as Label3D
					var font := label.font if label.font else ThemeDB.fallback_font
					var rendered := label.atr(label.text)
					if label.uppercase: rendered = rendered.to_upper()
					var width := font.get_string_size(rendered, HORIZONTAL_ALIGNMENT_LEFT, -1, label.font_size).x
					var badge_width := badge.texture.get_width()*badge.pixel_size
					var label_width := (width + label.outline_size*2)*label.pixel_size
					if absf(badge.position.z-label.position.z) - (badge_width+label_width)*.5 <= .10:
						printerr("Refuse livery overlaps or crowds the logo in ", locale, " on ", truck.name)
						valid = false
	TranslationServer.set_locale(original_locale)
	return valid

func check_tram_junctions(navigator) -> bool:
	for heading: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		var junction := Vector2(-330, -48) if heading.y == 0 else Vector2(-420, 0)
		var lane_offset := Vector2(-heading.y, heading.x) * 6.0
		var pickup := junction - heading * 22 - lane_offset
		for distance: float in [-2.0, -1.5, -1.0, 0.0, 1.0]:
			var start := junction + heading * distance + lane_offset
			var route: PackedVector2Array = navigator.path(start, pickup, heading, true)
			if route.size() < 2 or not route[-1].is_equal_approx(pickup) or route[0].direction_to(route[1]).dot(heading) < .99:
				printerr("Incorrect route to pickup behind truck at ", start, " facing ", heading)
				return false
	return true

func tub_depth(faces: PackedVector3Array, start: Vector3, direction: Vector3) -> float:
	var depth := INF
	for i in range(0, faces.size(), 3):
		var hit = Geometry3D.ray_intersects_triangle(start, direction, faces[i], faces[i+1], faces[i+2])
		if hit != null:
			depth = minf(depth, start.distance_to(hit))
	return depth


func check_tub(bin: Node3D) -> void:
	var tub := bin.get_node("Bin tub") as MeshInstance3D
	assert(tub.mesh == preload("res://environment/refuse_tub.obj") and tub.transform == Transform3D.IDENTITY)
	assert(tub.mesh.get_surface_count() == 1)
	var finish := tub.get_active_material(0) as StandardMaterial3D
	assert(finish.normal_enabled and finish.normal_texture and finish.roughness_texture)
	var faces := tub.mesh.get_faces()
	# The open mouth reaches the floor. The front feet and collar overlap the shell.
	assert(absf(tub_depth(faces, Vector3.UP, Vector3.DOWN) - .844) < .001)
	assert(tub_depth(faces, Vector3(.18, 0, -.161), Vector3.UP) < .136)
	assert(tub.get_aabb().end.y > bin.get_node("Bin rim").position.y)
	var fittings := bin.get_node("Bin fittings") as MultiMeshInstance3D
	assert(fittings.multimesh.instance_count == 15 and fittings.multimesh.use_colors)
	# The headless dummy renderer returns identity for all instance transforms.
	if DisplayServer.get_name() != "headless":
		for foot in [1, 6]:
			var pad := fittings.multimesh.get_instance_transform(foot) * fittings.multimesh.mesh.get_aabb()
			assert(absf(pad.position.y) < .0001)
	var wheels := 0
	for part: MeshInstance3D in bin.find_children("*", "MeshInstance3D", false, false):
		if not part.mesh is CylinderMesh or not is_equal_approx(part.mesh.top_radius, .102):
			continue
		wheels += 1
		var bounds := part.transform * part.get_aabb()
		var inner_x := minf(absf(bounds.position.x), absf(bounds.end.x))
		assert(bounds.end.y <= .21 and absf(inner_x - .255) < .0001)
		var sign_x := signf(part.position.x)
		var inward: Vector3 = Vector3.LEFT * sign_x
		# The tube helper extends both ends by 3 mm. Include the tread height.
		for height in [.15, .18, .21]:
			var wheel := Vector3(inner_x * sign_x, height, .19)
			assert(absf(tub_depth(faces, wheel, inward) - .003) < .0005)
		assert(absf(tub_depth(faces, Vector3(.4 * sign_x, .31, 0), inward) - .10) < .0005)
		assert(absf(tub_depth(faces, Vector3(.4 * sign_x, .93 - .001, 0), inward) - .065) < .0005)
		var corner := tub_depth(faces, Vector3(.4 * sign_x, .31, .25), inward)
		assert(corner > .11 and corner < .14)
	assert(wheels == 2)


func check_sorting_labels(bin: Node3D, stream: int) -> void:
	var icons := [preload("res://art/sort_paper.svg"), preload("res://art/sort_plastic.svg"),
		preload("res://art/sort_glass.svg")]
	check_tub(bin)
	var faces: PackedVector3Array = bin.get_node("Bin tub").mesh.get_faces()
	var labels := bin.get_node("Sorting labels") as MeshInstance3D
	assert(labels.visible and labels.transform == Transform3D.IDENTITY)
	assert(bin.get_meta("waste_stream") == stream)
	var finish := labels.get_active_material(0) as StandardMaterial3D
	assert(finish.albedo_texture == icons[stream] and finish.albedo_texture.get_image().has_mipmaps())
	assert(labels.mesh.get_surface_count() == 1)
	var arrays := labels.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	assert(vertices.size() == 16 and indices.size() == 24)
	for side in 4:
		var normal := [Vector3.BACK, Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT][side] as Vector3
		var up := (Vector3.UP + normal * (.035 / .62)).normalized()
		var width := .44 if side % 2 == 0 else .43
		var area := 0.0
		for triangle in 2:
			var start := 6 * side + 3 * triangle
			for i in range(start, start + 3):
				var uv := uvs[indices[i]]
				var vertex := vertices[indices[i]]
				assert(absf(tub_depth(faces, vertex, -normal) - .003) < .0001)
				assert(absf(vertex.y - .58 - up.y * .45 * (.5 - uv.y)) < .0001)
				assert(absf(vertex.dot(Vector3.UP.cross(normal)) - width * (uv.x - .5)) < .0001)
			var origin := vertices[indices[start]]
			var first := vertices[indices[start + 1]] - origin
			var second := vertices[indices[start + 2]] - origin
			var facing := second.cross(first)
			assert(facing.normalized().dot(normal) > .998)
			area += facing.length() * .5
		assert(is_equal_approx(area, width * .45))


func check_villa_collection(game) -> bool:
	if game.villa_refuse_bins.size() != game.suburban_villas.LOTS.size() * 3:
		printerr("Each villa needs three curbside bins")
		return false
	check_sorting_labels(game.refuse_bins[0], game.WasteStream.PAPER)
	check_sorting_labels(game.refuse_bins[1], game.WasteStream.GLASS)
	var collection_order: Array[int] = []
	for lot in game.suburban_villas.LOTS.size():
		# Start at the middle bin while all three are full.
		for stream in [1, 2, 0]:
			var index: int = lot * game.WasteStream.size() + stream
			var bin: Node3D = game.villa_refuse_bins[index]
			check_sorting_labels(bin, stream)
			assert(bin.get_node("Sorting labels").mesh == game.refuse_bins[0].get_node("Sorting labels").mesh)
			collection_order.append(index)
	game.traffic_data.clear()
	var last_lift_frame := -1
	for index in collection_order:
		var bin: Node3D = game.villa_refuse_bins[index]
		if not bin.is_visible_in_tree():
			printerr("Villa bins must be visible outside the collection animation")
			return false
		var curb := bin.global_position
		var z := -53.7
		game.ambulance.basis = Basis.looking_at(Vector3.RIGHT)
		var loader_x: float = game.vehicle_model.to_global(Vector3(0,.315,-3.985)).x
		var stop_x: float = game.ambulance.position.x + curb.x - loader_x
		# Drive along the street between villas, then align the loader at each stop.
		if index > 1 and index % game.WasteStream.size() == 1:
			game.mouse_gas = true
			for frame in 600:
				game._drive(1.0 / 60.0)
				if game.ambulance.position.x >= stop_x:
					break
			game.mouse_gas = false
			if game.ambulance.position.x < stop_x:
				printerr("The truck could not drive between villa stops to ", bin.name)
				return false
		game.ambulance.position = Vector3(stop_x, game._surface_height(stop_x, z), z)
		game.speed = 0
		if game._nearby_villa_bin() != bin:
			printerr("The truck could not reach a villa bin from the street: ", bin.name)
			return false
		game.message_timer = 0
		game.speed = 1
		game._refresh_status()
		if game.status_label.text != tr("Stop to empty the bin."):
			printerr("Villa collection must ask the driver to stop")
			return false
		game._help_at_target()
		if game.refuse_lift and game.refuse_lift.is_running():
			printerr("The loader engaged while the truck was moving")
			return false
		game.speed = 0
		game._refresh_status()
		if game.status_label.text != game._movement_hint(tr("Press {help} to empty the bin.")):
			printerr("Villa collection must show the active help control")
			return false
		# At each villa the middle and last bins are collected without yielding a frame.
		if index % game.WasteStream.size() == 2 and (last_lift_frame != Engine.get_process_frames() or game.refuse_lift != null):
			printerr("The next bin must be ready on the same frame the preceding lift finishes")
			return false
		game._help_at_target()
		if not game.refuse_lift or not game.refuse_lift.is_running():
			printerr("The villa bin did not engage the loader: ", bin.name)
			return false
		if bin == game.villa_refuse_bins.front():
			game._change_seat()
			if game.walker.visible:
				printerr("The driver can leave while the bin is on the lift")
				return false
			game._refresh_status()
			if game.status_label.text != tr("Emptying the bin. Please wait."):
				printerr("The driver did not get a waiting message during the lift")
				return false
			var truck_pose: Transform3D = game.ambulance.transform
			game.phone.toggle_with_focus()
			game.phone.recovery_button.pressed.emit()
			if not game.ambulance.transform.is_equal_approx(truck_pose):
				printerr("Recovery moved the truck while the bin was on the lift")
				return false
			game._toggle_pause()
			var paused_pose := bin.global_transform
			await create_timer(.15).timeout
			if not bin.global_transform.is_equal_approx(paused_pose):
				printerr("The villa bin moved while the game was paused")
				return false
			game._toggle_pause()
		var check_pedal_release: bool = index == collection_order.back()
		if check_pedal_release:
			Input.action_press("ui_up")
			game.mouse_gas = true
		await game.refuse_lift.finished
		last_lift_frame = Engine.get_process_frames()
		if bin == game.villa_refuse_bins.front():
			await process_frame
			if game.phone.handset.visible:
				game.phone.toggle()
			game._change_seat()
			if not game.walker.visible:
				printerr("The driver cannot leave even after the lift has finished: ", game.message, " paused ", game.paused, " speed ", game.speed)
				return false
			game._change_seat()
			if game.walker.visible or game.vehicle_index != game.REFUSE or game._nearby_villa_bin() == bin:
				printerr("Re-entering the refuse truck lost collection progress")
				return false
		if check_pedal_release:
			game._drive(1.0 / 60.0)
			if not is_zero_approx(game.speed):
				printerr("A held accelerator moved the truck as soon as the lift ended")
				return false
			Input.action_release("ui_up")
			game._drive(1.0 / 60.0)
			Input.action_press("ui_up")
			game._drive(1.0 / 60.0)
			Input.action_release("ui_up")
			if game.speed <= 0.0:
				printerr("The accelerator did not work after release and a fresh press")
				return false
			game.ambulance.position = Vector3(stop_x, game._surface_height(stop_x, z), z)
			game.speed = 0.0
		if not bin.global_position.is_equal_approx(curb) or game._nearby_villa_bin() == bin or game.mission_index != 0:
			printerr("The villa bin did not return to the curb or altered the existing route: ", bin.name)
			return false
	return true
