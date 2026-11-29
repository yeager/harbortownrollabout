extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func check_lights(game) -> bool:
	game.time_mode = 0
	game._update_daylight(0.0)
	var day_sign: float = game.dax.sign_glow.emission_energy_multiplier
	var day_ad: float = game.dax.ad_glow.emission_energy_multiplier
	if game.dax.menu_light.visible or not is_zero_approx(game.dax.menu_light.light_energy):
		return false
	game.time_mode = 1
	game._update_daylight(0.0)
	return game.dax.menu_light.visible and game.dax.menu_light.light_energy > 0.0 \
		and game.dax.sign_glow.emission_energy_multiplier > day_sign \
		and game.dax.ad_glow.emission_energy_multiplier > day_ad

func press_gamepad_accept() -> void:
	for pressed in [true, false]:
		var event := InputEventJoypadButton.new()
		event.device = 1
		event.button_index = JOY_BUTTON_A
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func check_order(game) -> bool:
	var dax = game.dax
	root.gui_release_focus()
	game.speed = 0.0
	game.wallet = 0
	game.ambulance.global_position = dax.to_global(dax.PICKUP)
	if game._serve_dax() or dax.order_pending:
		return false
	game.ambulance.global_position = dax.to_global(dax.ORDER)
	game.speed = 1.0
	press_gamepad_accept()
	if dax.order_pending:
		return false
	game.speed = 0.0
	press_gamepad_accept()
	if not dax.order_pending or game.wallet != 0:
		return false
	if game._serve_dax() or not dax.pickup_bag.visible or dax.order_indicator.emission != dax.ORDER_SENT:
		return false
	game.ambulance.global_position = dax.to_global(dax.PICKUP)
	press_gamepad_accept()
	if not dax.order_pending or not dax.pickup_bag.visible or game.wallet != 0 or game.purchases.has("Dax burger"):
		return false
	var price_hint := tr("Dax burger costs %d coins") % dax.PRICE
	if game.status_label.text != price_hint or game.message_timer <= 0.0:
		return false
	game.wallet = dax.PRICE
	press_gamepad_accept()
	if dax.order_pending or game.wallet != 0 or game.purchases.get("Dax burger", 0) != 1:
		return false
	if game._serve_dax() or dax.pickup_bag.visible or dax.order_indicator.emission != dax.ORDER_READY:
		return false
	game.ambulance.global_position = dax.to_global(dax.ORDER)
	press_gamepad_accept()
	if not dax.order_pending or not dax.pickup_bag.visible:
		return false
	game._start_game()
	game.ambulance.global_position = dax.to_global(dax.PICKUP)
	return not dax.order_pending and not dax.pickup_bag.visible \
		and dax.order_indicator.emission == dax.ORDER_READY and not game._serve_dax()

func check_touch_order(game) -> bool:
	var dax = game.dax
	var button: Button = game.dax_button
	game.wallet = 0
	game.ambulance.global_position = dax.to_global(dax.ORDER)
	game.speed = 1.0
	game._refresh_status()
	if button.is_visible_in_tree():
		return false
	game.speed = 0.0
	game._refresh_status()
	if not button.is_visible_in_tree() or button.disabled:
		return false
	button.pressed.emit()
	if not dax.order_pending or game.wallet != 0 or button.is_visible_in_tree():
		return false
	game.ambulance.global_position = dax.to_global(dax.PICKUP)
	game._refresh_status()
	var price_hint: String = game.tr("Dax burger costs %d coins") % dax.PRICE
	if not button.is_visible_in_tree() or not button.disabled or button.text != price_hint:
		return false
	game.wallet = dax.PRICE
	game._refresh_status()
	if button.disabled:
		return false
	button.pressed.emit()
	return not dax.order_pending and not button.is_visible_in_tree() and game.wallet == 0 \
		and not dax.pickup_bag.visible and game.purchases.get("Dax burger", 0) == 1

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var lights_ok := check_lights(game)
	var order_ok := check_touch_order(game) if game.tablet_controls else check_order(game)
	if not lights_ok:
		printerr("Dax menu, roof signs and advertisement did not follow the day/night setting")
	if not order_ok:
		printerr("Dax ordering, payment or pickup state was incorrect")
	for player in game.find_children("*", "AudioStreamPlayer", true, false) + game.find_children("*", "AudioStreamPlayer3D", true, false):
		player.stop()
	await create_timer(.10).timeout
	game.queue_free()
	await process_frame
	if lights_ok and order_ok:
		print("Dax lighting, ordering and single-charge pickup passed.")
		quit()
	else:
		quit(1)
