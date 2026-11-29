extends SceneTree

func _initialize() -> void:
	call_deferred("check_route")

func check_route() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.ICE_CREAM)
	game.start_button.pressed.emit()
	game.phone.open_button.pressed.emit()
	if not game.free_drive or not game.phone.take_job.is_visible_in_tree():
		printerr("The vehicle must start in free exploration and offer a job in the phone")
		quit(1)
		return
	game.phone.take_job.pressed.emit()
	var starting_balance: int = game.wallet
	var starting_points: int = game.delivery_points
	for leg in game.ICE_STOPS.size():
		if leg > 0:
			game._save_checkpoint()
			game.queue_free()
			await process_frame
			game = load("res://main.tscn").instantiate()
			root.add_child(game)
			var resume = game.find_child("ResumeCheckpoint", true, false)
			if not resume:
				printerr("Missing saved ice cream route")
				quit(1)
				return
			resume.pressed.emit()
			if game.mission_index != leg or game.delivery_points != starting_points + 10 * leg or game.wallet != starting_balance + 10 * leg:
				printerr("Incorrect reward or next customer after reopening")
				quit(1)
				return
		var curb: Vector3 = game._stop_curb(game.ICE_STOPS[leg])
		if not game.passenger.visible or not game._mission_destination().is_equal_approx(Vector3(curb.x, game._surface_height(curb.x,curb.z), curb.z)):
			printerr("Missing ice cream customer or incorrect stop ", leg)
			quit(1)
			return
		game.ambulance.position = game._mission_destination()
		game.speed = 2
		game._help_at_target()
		if game.mission_index != leg:
			printerr("Served ice cream while moving")
			quit(1)
			return
		game.speed = 0
		if game.tablet_controls:
			game.gentle_driving = false
			game._refresh_status()
			var pad: TouchScreenButton = game.tablet_controls.help_pad
			if not pad.is_visible_in_tree():
				printerr("Missing touch action for the stopped ice cream van")
				quit(1)
				return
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
				quit(1)
				return
		elif leg == 1:
			game.gentle_driving = false
			game._help_at_target()
		else:
			game.gentle_driving = true
			game._update_arrival(game.HELP_DURATION)
		if not game.ice_order.is_visible_in_tree():
			printerr("Missing picture order")
			quit(1)
			return
		var wanted: int = game.ice_flavours.find(game.requested_ice.texture)
		game.flavour_choices.get_child((wanted+1)%6).pressed.emit()
		if game.mission_index != leg or game.wallet != starting_balance + 10*leg:
			printerr("Wrong flavour accepted")
			quit(1)
			return
		game.flavour_choices.get_child(wanted).pressed.emit()
		if game.wallet != starting_balance + 10 * (leg+1) or game.horn.stream.resource_path != "res://audio/horn_icecream.wav":
			printerr("Missing payout or van chime")
			quit(1)
			return
	var receipt: String = game.tr("Ice cream served! You earned 10 points and 10 coins.")
	if game.mode != "complete" or game.passenger.visible or not game.subtitle_label.text.ends_with(receipt):
		printerr("Ice cream route did not finish")
		quit(1)
		return
	print("Three ice cream customers served, three payouts and the van chime verified.")
	game._request_quit()
	game.quit_dialog.confirmed.emit()
