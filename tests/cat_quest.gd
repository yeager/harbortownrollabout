extends SceneTree

func _initialize() -> void:
	call_deferred("check_quest")

func check_grip(game) -> void:
	var hand := game.lost_shoe.get_parent() as MeshInstance3D
	assert(hand.mesh == preload("res://characters/GrippingHand.obj"))
	var shoe := game.lost_shoe.get_child(0) as MeshInstance3D
	var pose: Transform3D = game.lost_shoe.transform * shoe.transform
	assert(pose.basis.get_scale().is_equal_approx(Vector3.ONE))
	var loop := game.lost_shoe.get_node("Heel loop") as MeshInstance3D
	var ring := loop.mesh as TorusMesh
	var radius := (ring.inner_radius + ring.outer_radius) * .5
	var strap: Transform3D = game.lost_shoe.transform * loop.transform
	assert((strap * (Vector3.RIGHT * radius)).is_equal_approx(game.PALM_GRIP))
	var anchor := pose.affine_inverse() * (strap * (Vector3.LEFT * radius))
	assert(shoe.get_aabb().has_point(anchor))


func check_quest() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.walker.show()
	var standard_size: float = game.greeting.pixel_size
	game.find_child("LargeText", true, false).button_pressed = true
	if game.greeting.pixel_size <= standard_size or game.bubble_back.pixel_size != game.greeting.pixel_size:
		printerr("Speech bubble and lettering must enlarge together")
		quit(1)
		return
	var initial_wallet: int = game.wallet
	var initial_points: int = game.foot_quest_points
	# Linger just ahead of the neighbour until she reaches the pavement's end.
	for frame in 900:
		game.walker.position = game.cat_owner.position + Vector3.RIGHT * 3
		game._update_cat_quest(1.0 / 60)
	game.walker.position = game.cat_owner.position
	game._update_cat_quest(1.0 / 60)
	if not await check_dialogue(game, "Can you find my cat? Look for white paws along this pavement.", "lost_cat"):
		quit(1)
		return
	game._update_search_hints()
	assert(game.cat_hint.is_visible_in_tree())
	game.cat_hint.pressed.emit()
	assert(game.cat_meow.playing and game.greeting.get_parent() == game.lost_cat)
	game.walker.position = game.lost_cat.position
	game._update_cat_quest(1.0 / 60)
	for locale in ["fi", "sv", "de", "es", "nb", "fr", "en"]:
		TranslationServer.set_locale(locale)
		await process_frame
		if game.greeting.get_parent() != game.lost_cat or game.greeting.text != game.tr("Meow!") or not game.greeting.visible:
			printerr("Missing cat caption in ", locale)
			quit(1)
			return
	assert(not game.cat_purr.playing)
	var waiting_position: Vector3 = game.lost_cat.position
	var walk_position: Vector3 = game.walker.position
	var car_position: Vector3 = game.ambulance.position
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if not game.large_text or game.greeting.pixel_size <= standard_size:
		printerr("Lost reading size after restart")
		quit(1)
		return
	if not game.walker.visible or not game.walker.position.is_equal_approx(walk_position) or not game.parked_cars[game.vehicle_index].position.is_equal_approx(car_position):
		printerr("Walk or parked car was not restored")
		quit(1)
		return
	game.walker.position = game.cat_owner.position + Vector3.BACK * 12
	for frame in 120:
		game._update_cat_quest(1.0 / 60)
	if game.cat_quest != game.FootQuest.RETURNING or game.lost_cat.position != waiting_position:
		printerr("The cat must wait on the pavement while the player crosses the street.")
		quit(1)
		return
	game.walker.position = game.cat_owner.position
	for frame in 1200:
		game._update_cat_quest(1.0 / 60)
	if game.cat_quest != game.FootQuest.FINISHED or game.wallet != initial_wallet + 10:
		printerr("Expected a reunion and one ten-coin reward.")
		quit(1)
		return
	assert(game.cat_purr.playing and game.cat_purr.get_parent() == game.lost_cat)
	assert(not game.cat_meow.playing and game.cat_purr.max_distance == 8)
	game.cat_purr.stop()
	game._update_cat_quest(.1)
	assert(not game.cat_purr.playing)
	var saved := ConfigFile.new()
	if saved.load(game.SETTINGS_PATH) != OK or saved.get_value("player","coins",-1) != initial_wallet + 10 or saved.get_value("player","foot_quest_points",-1) != initial_points + 10 or game.foot_quest_points != initial_points + 10:
		printerr("Expected the ten coins and ten points to be awarded once and saved.")
		quit(1)
		return
	if not await check_dialogue(game, "There you are, Socks! Thank you for bringing her home.", "cat_returned"):
		quit(1)
		return
	game.walker.position = game.shoe_owner.position
	game._update_shoe_quest(0)
	game._update_search_hints()
	assert(game.shoe_hint.is_visible_in_tree() and not game.shoe_trail.visible)
	game.shoe_hint.button_pressed = true
	assert(game.shoe_trail.is_visible_in_tree())
	var marks: Array[Node] = game.shoe_trail.get_children()
	assert(marks.size() == 13)
	var sole: Mesh = marks[0].mesh
	var faces := sole.get_faces()
	assert(faces.size() <= 220 * 3)
	var area := 0.0
	for i in range(0, faces.size(), 3):
		var normal := (faces[i+2] - faces[i]).cross(faces[i+1] - faces[i])
		assert(normal.length_squared() > 0)
		area += maxf(normal.y, 0) * .5
	assert(area > .02 and area < .03)
	for mark: MeshInstance3D in marks:
		assert(mark.mesh == sole)
		assert(mark.transform.basis.z.z * (mark.position.z - game.lost_shoe.position.z) < 0)
		var bounds := mark.transform * sole.get_aabb()
		assert(is_equal_approx(bounds.size.y, .018))
		assert(bounds.position.y > game._foot_height(mark.position.x, mark.position.z))
	game.shoe_hint.button_pressed = false
	assert(not game.shoe_trail.visible)
	game.shoe_hint.button_pressed = true
	game.walker.position = game.lost_shoe.position
	game._update_shoe_quest(0)
	check_grip(game)
	assert(game.trainer_sound.playing and game.trainer_sound.stream == preload("res://audio/trainer_pickup.wav"))
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.find_child("ResumeCheckpoint", true, false).pressed.emit()
	var completed_cat: String = game.phone.FOOT_RECEIPTS[3]
	assert(game.phone.delivery_receipts == PackedStringArray([completed_cat]))
	assert(game.phone.delivery_receipt_vehicles.is_empty())
	game.phone.receipt_menu.get_popup().id_pressed.emit(0)
	assert(game.phone.receipt_dialog.dialog_text == game.tr(completed_cat) + "\n" + game.tr(game.phone.HELP_RECEIPT))
	game.phone.receipt_dialog.hide()
	if not game.walker.is_ancestor_of(game.lost_shoe) or not game.lost_shoe.is_visible_in_tree():
		printerr("Lost the shoe from the player's hand during restart")
		quit(1)
		return
	check_grip(game)
	game.walker.position = game.shoe_owner.position
	assert(not game.trainer_sound.playing)
	game._update_shoe_quest(0)
	assert(game.trainer_sound.playing and game.trainer_sound.stream == preload("res://audio/trainer_return.wav"))
	assert(not game.socked_foot.visible and not game.lost_shoe.visible)
	assert(game.lost_shoe.get_parent().mesh == preload("res://characters/RelaxedHand.obj"))
	game.trainer_sound.stop()
	game._update_shoe_quest(0)
	assert(not game.trainer_sound.playing)
	if game.shoe_quest != game.FootQuest.FINISHED or not game.returned_trainer.visible or game.wallet != initial_wallet + 20:
		printerr("Could not return the saved shoe for one reward")
		quit(1)
		return
	game.queue_free()
	await process_frame
	await create_timer(.4).timeout
	print("Cat waited during the detour, reunited with the neighbour and paid once.")
	quit()

func check_dialogue(game: Node, phrase: String, clip_name: String) -> bool:
	for locale in ["de", "es", "fi", "fr", "nb", "sv", "en"]:
		TranslationServer.set_locale(locale)
		await process_frame
		var clip = game.greeting_voice.stream
		var expected_path := "res://audio/voices/%s_%s.wav" % [locale, clip_name]
		if clip == null or clip.resource_path != expected_path or not game.greeting_voice.playing:
			printerr("Missing spoken quest dialogue in ", locale)
			return false
		if game.greeting.text.replace("\n", " ") != game.tr(phrase) or not game.greeting.visible:
			printerr("Quest speech bubble did not follow the voice in ", locale)
			return false
	return true
