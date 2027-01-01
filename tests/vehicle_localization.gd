extends SceneTree

const EXPECTED := {
	"sv": ["AMBULANS", "POLIS"],
	"en": ["AMBULANCE", "POLICE"],
	"de": ["KRANKENWAGEN", "POLIZEI"],
	"es": ["AMBULANCIA", "POLICÍA"],
	"fr": ["AMBULANCE", "POLICE"],
	"fi": ["AMBULANSSI", "POLIISI"],
	"nb": ["AMBULANSE", "POLITI"],
}

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	var controllers: Array[Node] = game.find_children("Localized vehicle markings*", "Node", true, false)
	var kiosk := game.find_child("Parked food kiosk", true, false) as Node3D
	var kiosk_markings := kiosk.get_node("Localized vehicle markings") as LocalizedVehicleMarkings
	assert(kiosk_markings.markings.size() == 3)
	var totals := {}
	for group: Node in controllers:
		for marking in group.markings:
			totals[marking.key] = int(totals.get(marking.key, 0)) + 1
	assert(totals.get("Ambulance", 0) >= 11 and totals.get("Police", 0) >= 23)
	for key: String in ["Emergency doctor", "Fire and rescue", "Street food", "Quayside burgers",
			"Quayside", "Burgers", "Harbor Town", "Taxi", "Monster"]:
		assert(totals.get(key, 0) > 0, "Expected lettering for " + key)
	for locale: String in EXPECTED:
		TranslationServer.set_locale(locale)
		await process_frame
		check_taxi_doors(game.parked_cars[game.TAXI])
		check_minibus_doors(game.get_node("Polisstationen/PoliceVehicleYard/PoliceMinibus"))
		for group: Node in controllers:
			var rear_word := ""
			for marking in group.markings:
				var translated: String = group.tr(marking.key).to_upper()
				if marking.key in ["Ambulance", "Police"]:
					assert(translated == EXPECTED[locale][int(marking.key == "Police")])
				var native: bool = translated == marking.source
				assert(marking.original.visible == native and marking.overlay.visible != native)
				if not native:
					if marking.original.name == &"Bakre ambulansmärkning":
						rear_word += marking.mesh.text
						var bounds: AABB = marking.overlay.transform * marking.mesh.get_aabb()
						assert(bounds.position.y > 1.50 and bounds.end.y < 1.71 and bounds.size.y > .16)
						assert(bounds.position.z < -3.112 and bounds.end.z > -3.115)
						assert(marking.overlay.basis.z.dot(Vector3.FORWARD) > .99)
						if marking.door < 0:
							assert(bounds.position.x > .045 and bounds.end.x < .76)
						else:
							assert(bounds.end.x < -.045 and bounds.position.x > -.76)
					else:
						assert(marking.mesh.text == translated)
					assert(marking.mesh.depth == 0.0 and marking.mesh.get_aabb().size.z == 0.0)
					assert(marking.mesh.get_surface_count() == 1)
					assert(marking.mesh.get_aabb().size.x * marking.overlay.scale.x <= marking.width + .001)
			if group.markings.any(func(m): return m.original.name == &"Bakre ambulansmärkning"):
				assert(rear_word == ("" if locale == "sv" else EXPECTED[locale][0]))
		if DisplayServer.get_name() != "headless" and locale == "de":
			for side in [-1, 1]:
				var focus := kiosk.to_global(Vector3(0, 1.65, 0))
				game.camera.global_position = kiosk.to_global(Vector3(side * 7.0, 2.45, 0))
				game.camera.look_at(focus)
				game.camera.fov = 52
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg("res://.cache/kiosk-%d.jpg" % side, .94)
			for index in [0, 1, game.XC60_POLICE]:
				var actor: Node3D = game.ambulance if index == 0 else game.parked_cars[index]
				if index == 0:
					actor.position = Vector3(12, -.02, 2.35)
					actor.rotation.y = -PI * .5
				var focus := actor.to_global(Vector3(0, 1.24, .12))
				game.camera.global_position = focus + actor.global_basis * Vector3(5, 2.4, -4.4)
				game.camera.look_at(focus)
				game.camera.fov = 42
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg("res://.cache/livery-%d.jpg" % index, .94)
	for index in [0, 1, game.XC60_POLICE]:
		var expected := 4
		var parked: Node3D = game.parked_cars[index]
		assert(parked.find_child("Localized vehicle markings", true, false).markings.size() == expected)
		var present := false
		for item in game.traffic_data:
			if item.get("emergency", false) and item.model.scene_file_path == game.VEHICLE_SCENES_ALL[index]:
				assert(item.model.get_node("Localized vehicle markings").markings.size() == expected)
				present = true
		assert(present, "Emergency traffic must use the localized model.")
	if not await check_dashboard_language(game):
		quit(1)
		return
	if not await check_dial_units(game):
		quit(1)
		return
	if not await check_police_boat_language(game):
		quit(1)
		return
	print("Live vehicle lettering verified across seven languages: ", totals)
	game._finish_quit(false)

func check_dashboard_language(game: Node3D) -> bool:
	for index in [3, game.BUS, game.ELECTRIC_SEDAN, 1, game.XC60_POLICE, game.CONTINENTALE]:
		game.paused = true
		game._on_vehicle_selected(index)
		var direction: Label3D = game.dash_direction
		var reading: Label3D = game.dash_speed
		if direction == null or reading == null:
			printerr("Missing dashboard labels for vehicle ", index)
			return false
		for locale: String in EXPECTED:
			TranslationServer.set_locale(locale)
			await process_frame
			for road_speed: float in [0.0, 32.0, -5.0]:
				var key := "Stopped" if road_speed == 0.0 else "Reversing" if road_speed < 0.0 else "Forward"
				game.speedometer_actor = game.ambulance
				game.measured_speed = absf(road_speed)
				game.speed = road_speed
				game._refresh_ui()
				var translated := game.tr(key)
				var speed_text := game.tr("%d km/h") % roundi(absf(road_speed) * 3.6)
				if direction.atr(direction.text) != translated or reading.atr(reading.text) != speed_text:
					printerr("Wrong dashboard language for vehicle ", index, " in ", locale)
					return false
				for sign: Label3D in [direction, reading]:
					var text := sign.atr(sign.text)
					var font := sign.font if sign.font else ThemeDB.fallback_font
					var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sign.font_size).x * sign.pixel_size
					if not sign.has_meta("available_width") or width > float(sign.get_meta("available_width")) + .001:
						printerr("Dashboard text exceeds its display for vehicle ", index, " in ", locale)
						return false
	print("Six dashboards fit the localized speed and driving direction in seven languages.")
	return true

func check_dial_units(game: Node3D) -> bool:
	for vehicle: int in [game.CLASSIC_ESTATE, 6, game.PORSJE_917]:
		game._on_vehicle_selected(vehicle)
		var key := "QUARTZ" if vehicle == game.CLASSIC_ESTATE else "×1000 r/min"
		var label: Label3D
		for candidate: Label3D in game.vehicle_model.find_children("*", "Label3D", true, false):
			if candidate.text == key:
				label = candidate
				break
		if label == null:
			printerr("Missing gauge caption for ", vehicle)
			return false
		for locale: String in EXPECTED:
			TranslationServer.set_locale(locale)
			await process_frame
			game.launch_engine_rpm = 2800.0
			game._update_launch_instruments(0.0)
			var rpm: Label3D = game.launch_rpm_reading
			if label.atr(label.text) != game.tr(key) or rpm.text != game.tr("%d RPM") % 2800:
				printerr("Wrong dial language for ", vehicle, " in ", locale)
				return false
			if locale == "sv" and (rpm.text != "2800 varv/min" or label.atr(label.text) != ("KVARTS" if vehicle == game.CLASSIC_ESTATE else "×1000 varv/min")):
				printerr("Missing Swedish instrument translation")
				return false
			for caption: Label3D in [label, rpm]:
				var font := caption.font if caption.font else ThemeDB.fallback_font
				var width := font.get_string_size(caption.atr(caption.text), HORIZONTAL_ALIGNMENT_LEFT, -1, caption.font_size).x * caption.pixel_size
				if width > float(caption.get_meta("available_width", 0.0)) + .001:
					printerr("Localized gauge caption exceeds the dial in ", locale)
					return false
	print("Localized motorboat RPM, two tachometer scales and quartz clock fit all seven languages.")
	return true


func check_police_boat_language(game: Node3D) -> bool:
	game._select_gallery_activity(4)
	game._select_police_boat(true)
	var signs: Array[Node] = game.police_boat.find_children("Patrol side lettering *", "Label3D", false, false)
	assert(signs.size() == 2)
	signs.append(game.get_node("Police landing sign"))
	var reading: Label3D = game.police_boat_speed_reading
	for locale: String in EXPECTED:
		TranslationServer.set_locale(locale)
		await process_frame
		game.speedometer_actor = game.launch
		game.measured_speed = 15.0 / game.METRES_PER_SECOND_TO_KNOTS
		game._update_police_boat_display()
		assert(reading.text == ("15 nd" if locale == "fr" else "15 kn"))
		for sign: Label3D in signs:
			var text := sign.atr(sign.text).to_upper()
			var font := sign.font if sign.font else ThemeDB.fallback_font
			var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sign.font_size).x * sign.pixel_size
			if text != EXPECTED[locale][1] or width > float(sign.get_meta("available_width")) + .001:
				printerr("Police boat lettering or landing sign did not fit in ", locale)
				return false
	print("Police boat lettering, landing sign and speed display verified in seven languages.")
	return true


# Sample the entire text plane, including spaces between translated glyphs.
func check_taxi_doors(taxi: Node3D) -> void:
	var signs := taxi.find_child("Localized vehicle markings", true, false) as LocalizedVehicleMarkings
	var body := taxi.find_child("SUV continuous sculpted body", true, false) as MeshInstance3D
	var panel := TriangleMesh.new()
	assert(panel.create_from_faces(body.transform * body.mesh.get_faces()))
	var count := 0
	for marking in signs.markings:
		if not marking.original.name.begins_with("Taxi door lettering"):
			continue
		var native: bool = marking.original.visible
		var label: MeshInstance3D = marking.original if native else marking.overlay
		if marking.key == "Harbor Town" and not native:
			assert(is_equal_approx(label.scale.x, label.scale.y), "City name must retain its proportions")
		var box := label.get_aabb()
		var placement := body.get_parent_node_3d().global_transform.affine_inverse() * label.global_transform
		var normal := Vector3.RIGHT * signf(placement.origin.x)
		for i in 9:
			for j in 9:
				var uv := Vector3(i / 8.0, 1, j / 8.0) if native else Vector3(i / 8.0, j / 8.0, 1)
				var point := placement * (box.position + box.size * uv)
				var hit := panel.intersect_ray(point + normal * .1, -normal)
				assert(not hit.is_empty())
				var gap := normal.dot(point - hit.position)
				assert(gap > .001 and gap < .006, "Taxi lettering must sit just above the door")
		count += 1
	assert(count == 4)

func check_minibus_doors(van: Node3D) -> void:
	var signs := van.find_child("Localized vehicle markings", true, false) as LocalizedVehicleMarkings
	var sides := {}
	for marking in signs.markings:
		if not marking.original.name.begins_with("Sliding door police lettering"):
			continue
		var label: MeshInstance3D = marking.original if marking.original.visible else marking.overlay
		var placement := van.global_transform.affine_inverse() * label.global_transform
		var bounds := placement * label.get_aabb()
		# Keep 10 cm clear of the rear seam and the handle pocket on each door.
		assert(bounds.position.z > -.931 + .1 and bounds.end.z < .0025 - .1)
		sides[signf(bounds.get_center().x)] = true
	assert(sides.has(-1.0) and sides.has(1.0))
