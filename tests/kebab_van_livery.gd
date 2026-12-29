extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	game.ui.hide()
	var van = game.find_child("KebabVan",true,false)
	assert(van != null and van.titles.size() == 2 and van.slogans.size() == 2)
	var translations := {
		"en":["The Kebab Factory","Eat more kebab"],
		"sv":["Kebabfabriken","Ät mer kebab"],
		"de":["Die Kebabfabrik","Iss mehr Kebab"],
		"es":["La Fábrica del Kebab","Come más kebab"],
		"fi":["Kebabtehdas","Syö enemmän kebabia"],
		"fr":["La Fabrique du Kebab","Mange plus de kebab"],
		"nb":["Kebabfabrikken","Spis mer kebab"],
	}
	var fields: Array[Node] = van.find_children("Delivery livery field*", "MeshInstance3D", true, false)
	assert(fields.size() == 2)
	for field: MeshInstance3D in fields:
		assert(is_zero_approx(field.visibility_range_end))
	var limited := 0
	var emblems := 0
	for part: GeometryInstance3D in van.find_children("*", "GeometryInstance3D", true, false):
		if part is Sprite3D:
			emblems += 1
		if part is Sprite3D or part is Label3D or part.visibility_range_end > 0.0:
			assert(part.visibility_range_end == 116.0 and part.visibility_range_end_margin == 6.0)
			limited += 1
	assert(emblems == 2 and limited == 36)
	for lettering: Label3D in van.titles + van.slogans:
		var matching := fields.filter(func(field: MeshInstance3D) -> bool:
			var bounds: AABB = (van.global_transform.affine_inverse() * field.global_transform) * field.get_aabb()
			return signf(lettering.position.x) == signf(bounds.get_center().x) \
				and lettering.position.z > bounds.position.z and lettering.position.z < bounds.end.z
		)
		assert(matching.size() == 1)
	for language in translations:
		TranslationServer.set_locale(language)
		await process_frame
		for side in 2:
			assert(van.titles[side].text == translations[language][0])
			assert(van.slogans[side].text == translations[language][1])
	print("Both vehicle sides show the correct lettering in all seven locales.")
	quit()
