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
		for group: Node in controllers:
			for marking in group.markings:
				var translated: String = group.tr(marking.key).to_upper()
				if marking.key in ["Ambulance", "Police"]:
					assert(translated == EXPECTED[locale][int(marking.key == "Police")])
				var native: bool = translated == marking.source
				assert(marking.original.visible == native and marking.overlay.visible != native)
				if not native:
					assert(marking.mesh.text == translated)
					assert(marking.mesh.get_aabb().size.x * marking.overlay.scale.x <= marking.width + .001)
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
		var expected := 3 if index == 0 else 4
		var parked: Node3D = game.parked_cars[index]
		assert(parked.find_child("Localized vehicle markings", true, false).markings.size() == expected)
		var present := false
		for item in game.traffic_data:
			if item.get("emergency", false) and item.model.scene_file_path == game.VEHICLE_SCENES_ALL[index]:
				assert(item.model.get_node("Localized vehicle markings").markings.size() == expected)
				present = true
		assert(present, "Emergency traffic must use the localized model.")
	print("Live vehicle lettering verified across seven languages: ", totals)
	game._finish_quit(false)
