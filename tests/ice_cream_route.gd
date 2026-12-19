extends SceneTree
## Use -- --continuous to run all three stops without reloading the town.
## Run -- --one-stop three times with the same fresh test profile to restart between stops.

func _initialize() -> void:
	call_deferred("check_route")

func check_route() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var one_stop := "--one-stop" in OS.get_cmdline_user_args()
	var first_leg := 0
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	if one_stop and resume:
		resume.pressed.emit()
		first_leg = game.mission_index
		if game.vehicle_index != game.ICE_CREAM or first_leg not in [1, 2] \
				or not check_restored_order(game, first_leg, 0, 0):
			printerr("The saved profile did not resume the next ice cream order")
			quit(1)
			return
	else:
		game._on_vehicle_selected(game.ICE_CREAM)
		game.start_button.pressed.emit()
		game.phone.open_button.pressed.emit()
		if not game.free_drive or not game.phone.take_job.is_visible_in_tree():
			printerr("The vehicle must start in free exploration and offer a job in the phone")
			quit(1)
			return
		game.phone.take_job.pressed.emit()
	var starting_balance: int = game.wallet - 10 * first_leg
	var starting_points: int = game.delivery_points - 10 * first_leg
	var continuous := "--continuous" in OS.get_cmdline_user_args()
	for leg in range(first_leg, game.ICE_STOPS.size()):
		if leg > 0 and not continuous and not one_stop:
			game._save_checkpoint()
			game.queue_free()
			await process_frame
			game = load("res://main.tscn").instantiate()
			root.add_child(game)
			resume = game.find_child("ResumeCheckpoint", true, false) as Button
			if not resume:
				printerr("Missing saved ice cream route")
				quit(1)
				return
			resume.pressed.emit()
			if not check_restored_order(game, leg, starting_balance, starting_points):
				quit(1)
				return
		if not serve_order(game, leg, starting_balance):
			quit(1)
			return
		if one_stop and leg < game.ICE_STOPS.size() - 1:
			print("Ice cream order ", leg + 1, " served and saved.")
			game._finish_quit(false)
			return
	var receipt: String = game.tr("Ice cream served! You earned 10 points and 10 coins.")
	if game.mode != "complete" or game.passenger.visible or not game.subtitle_label.text.ends_with(receipt):
		printerr("Ice cream route did not finish")
		quit(1)
		return
	print("Three ice cream customers served, three payouts and the van chime verified.")
	game._request_quit()
	game.quit_dialog.confirmed.emit()

func serve_order(game: Node3D, leg: int, starting_balance: int) -> bool:
	assert(not game.hatch_sound.playing)
	var curb: Vector3 = game._stop_curb(game.ICE_STOPS[leg])
	if not game.passenger.visible or not game._mission_destination().is_equal_approx(Vector3(curb.x, game._surface_height(curb.x,curb.z), curb.z)):
		printerr("Missing ice cream customer or incorrect stop ", leg)
		return false
	game.ambulance.position = game._mission_destination()
	game.speed = 2
	game._help_at_target()
	if game.mission_index != leg:
		printerr("Served ice cream while moving")
		return false
	game.speed = 0
	if game.tablet_controls:
		game.gentle_driving = false
		game._refresh_status()
		var pad: TouchScreenButton = game.tablet_controls.help_pad
		if not pad.is_visible_in_tree():
			printerr("Missing touch action for the stopped ice cream van")
			return false
		var tap := InputEventScreenTouch.new()
		tap.position = pad.get_global_transform_with_canvas().origin
		tap.pressed = true
		root.push_input(tap, true)
		Input.flush_buffered_events()
		tap.pressed = false
		root.push_input(tap, true)
		Input.flush_buffered_events()
		game._refresh_status()
		if pad.is_visible_in_tree() or not game.status_label.text.is_empty():
			printerr("The order panel still asks the player to open the order at stop ", leg, ": ", game.status_label.text)
			return false
	elif leg == 1:
		game.gentle_driving = false
		game._help_at_target()
	else:
		game.gentle_driving = true
		game._update_arrival(game.HELP_DURATION)
	if not game.ice_order.is_visible_in_tree():
		printerr("Missing picture order")
		return false
	var sound: AudioStreamPlayer3D = game.hatch_sound
	var hinge: Node3D = game.vehicle_model.find_child("IceServingHatch", true, false)
	assert(sound.playing and sound.stream == preload("res://audio/hatch_open.wav"))
	assert(sound.global_position.is_equal_approx(hinge.global_position))
	sound.stop()
	game.ice_order.visibility_changed.emit()
	assert(not sound.playing)
	if not check_serving_hatch(game.vehicle_model,true):
		return false
	var wanted: Array[int] = []
	for picture: TextureRect in game.ice_request_pictures:
		if picture.visible:
			wanted.append(game.ice_flavours.find(picture.texture))
	if wanted.size() != (2 if leg == 2 else 1):
		return false
	var cue: AudioStreamPlayer = game.shops.till_sound
	cue.stop()
	var wrong := (wanted[0] + 1) % 6
	game.flavour_choices.get_child(wrong).pressed.emit()
	if cue.playing or game.mission_index != leg or game.wallet != starting_balance + 10*leg or not game.ice_order.visible:
		printerr("Wrong flavour accepted")
		return false
	if "--reverse-flavours" in OS.get_cmdline_user_args():
		wanted.reverse()
	var first: Button = game.flavour_choices.get_child(wanted[0])
	first.pressed.emit()
	if not cue.playing or cue.stream != game.shops.SCOOP or cue.pitch_scale != 1.0:
		return false
	if wanted.size() == 2:
		cue.stop()
		first.pressed.emit()
		if cue.playing or game.mission_index != leg or game.wallet != starting_balance + 10*leg or not game.ice_order.visible:
			printerr("A single or repeated flavour completed a two-flavour order")
			return false
		game.flavour_choices.get_child(wanted[1]).pressed.emit()
		if not cue.playing or cue.stream != game.shops.SCOOP or cue.pitch_scale <= 1.0:
			return false
	assert(sound.playing and sound.stream == preload("res://audio/hatch_close.wav"))
	assert(sound.global_position.is_equal_approx(hinge.global_position))
	sound.stop()
	if not check_serving_hatch(game.vehicle_model,false):
		return false
	if game.wallet != starting_balance + 10 * (leg+1) or game.horn.stream.resource_path != "res://audio/horn_icecream.wav":
		printerr("Missing payout or van chime")
		return false
	first.pressed.emit()
	if game.mission_index != leg + 1 or game.wallet != starting_balance + 10 * (leg + 1) \
			or game.phone.delivery_receipts.count(game.phone.ICE_CREAM_RECEIPT) != leg + 1:
		printerr("A duplicate flavour press changed payment or receipt count at stop ", leg + 1)
		return false
	return true

func check_restored_order(game: Node3D, leg: int, starting_balance: int, starting_points: int) -> bool:
	if game.mission_index != leg or game.delivery_points != starting_points + 10 * leg \
			or game.wallet != starting_balance + 10 * leg \
			or game.phone.delivery_receipts.count(game.phone.ICE_CREAM_RECEIPT) != leg:
		printerr("Incorrect reward or next customer after reopening")
		return false
	var vehicle_name: String = game.VEHICLE_NAMES_ALL[game.ICE_CREAM]
	game.phone.receipt_menu.get_popup().id_pressed.emit(leg - 1)
	var expected: String = game.tr(vehicle_name) + "\n" + game.tr(game.phone.ICE_CREAM_RECEIPT)
	var correct: bool = game.phone.receipt_dialog.dialog_text == expected
	if not correct:
		printerr("Incorrect vehicle or reward in the restored receipt")
	game.phone.receipt_dialog.hide()
	return correct

func check_serving_hatch(model: Node3D, open: bool) -> bool:
	var hatch := model.find_child("IceServingHatch",true,false) as Node3D
	if not hatch or not is_equal_approx(hatch.rotation.z,1.64 if open else 0.0):
		printerr("The serving hatch did not follow the order panel")
		return false
	var light := model.get_node_or_null("Serving counter light") as SpotLight3D
	if not light or light.visible != open:
		printerr("The serving counter light did not follow the hatch")
		return false
	for index in 2:
		var body := model.find_child("Hatch support body bracket %d" % index,true,false) as Node3D
		var lid := hatch.find_child("Hatch support lid bracket %d" % index,true,false) as Node3D
		var barrel := model.find_child("Hatch support barrel %d" % index,true,false) as Node3D
		var rod := model.find_child("Hatch support rod %d" % index,true,false) as Node3D
		if not body or not lid or not barrel or not rod:
			printerr("Missing serving hatch support ",index)
			return false
		if barrel.to_global(Vector3.DOWN*.215).distance_to(body.global_position) > .003 \
				or rod.to_global(Vector3.UP*.225).distance_to(lid.global_position) > .003 \
				or model.to_local(body.global_position).distance_to(model.to_local(lid.global_position)) > .88:
			printerr("Serving hatch support disconnected from its mounts ",index)
			return false
	return true
