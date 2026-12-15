extends SceneTree

const EXPECTED := {
	"sv": "TUNGBÄRGARE", "en": "HEAVY RECOVERY TRUCK", "de": "SCHWERLAST-ABSCHLEPPWAGEN",
	"es": "GRÚA DE GRAN TONELAJE", "fr": "DÉPANNEUSE POIDS LOURDS",
	"fi": "RASKAS HINAUSAUTO", "nb": "TUNGBERGINGSBIL",
}

func _initialize() -> void:
	create_timer(150).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.HEAVY_RECOVERY)
	await game._start_game()
	game.set_process(false)
	game.ui.hide()
	game.time_mode = 0
	game._update_daylight(0)
	var output := ""
	for option in OS.get_cmdline_user_args():
		if option.begins_with("--output-dir="): output = option.trim_prefix("--output-dir=")
	if not output.is_empty(): assert(DirAccess.make_dir_recursive_absolute(output) == OK)
	var groups: Array[Node] = [game.vehicle_model.find_child("Localized vehicle markings", true, false),
		game.parked_cars[game.HEAVY_RECOVERY].find_child("Localized vehicle markings", true, false)]
	for group in groups:
		assert(group != null and group.markings.size() == 4)
	for locale: String in EXPECTED:
		TranslationServer.set_locale(locale)
		await process_frame
		for group in groups:
			var normals := []
			for marking in group.markings:
				assert(marking.key == LocalizedVehicleMarkings.HEAVY_RECOVERY_KEY)
				assert(marking.mesh.text == EXPECTED[locale])
				assert(marking.mesh.depth == 0.0)
				assert(not marking.original.visible and marking.overlay.visible)
				var bounds: AABB = marking.overlay.transform * marking.mesh.get_aabb()
				assert(bounds.size.y <= .401 and bounds.size.z <= 3.321)
				assert(absf(bounds.get_center().z + .215) < .001)
				assert(absf(bounds.get_center().y - 2.38) < .001)
				# Above reflectors (top 1.975), below top hinges (bottom 2.61).
				assert(bounds.position.y > 2.17 and bounds.end.y < 2.59)
				assert(not marking.mesh.text.contains("\n"))
				var ink: ShaderMaterial = marking.overlay.material_override
				assert(ink.shader == LocalizedVehicleMarkings.PANEL_CLIP)
				assert(is_equal_approx(float(ink.get_shader_parameter("glyph_scale")), marking.overlay.basis.x.length()))
				var ranges: Array = marking.original.get_meta("panel_ranges")
				assert(ranges.size() in [3, 4])
				for index in ranges.size():
					assert(ink.get_shader_parameter("panel_%d" % index) == ranges[index])
					var span: Vector2 = ranges[index]
					assert(span.y > span.x)
				var normal: Vector3 = marking.overlay.basis.z.normalized()
				assert(normal.x * bounds.get_center().x > 1.24)
				assert(absf(absf(bounds.get_center().x) - (1.273 if ranges.size() == 4 else 1.2415)) < .001)

				normals.append(signf(normal.x))
			assert(normals.has(-1.0) and normals.has(1.0))
		if not output.is_empty() and DisplayServer.get_name() != "headless" and locale in ["sv", "en"]:
			for side in [-1, 1]:
				game.camera.global_position = game.ambulance.to_global(Vector3(side * 5.2, 2.6, -.23))
				game.camera.look_at(game.ambulance.to_global(Vector3(0, 2.15, -.23)))
				game.camera.fov = 42
				for frame in 4:
					await process_frame
					await RenderingServer.frame_post_draw
				assert(root.get_texture().get_image().save_png(output.path_join("%s-%d.png" % [locale, side])) == OK)
	print("PASS: heavy recovery captions update in seven languages on both sides, active and parked; fit the large single-line area, outward normals and leaf/frame clip ranges")
	game._finish_quit(false)
