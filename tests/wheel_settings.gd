extends SceneTree
const L10n=preload("res://l10n/localization.gd")
var devices: Array[Dictionary]=[{"id":1,"guid":"wheel","name":"Synthetic wheel"},{"id":2,"guid":"pedals","name":"Synthetic pedals"}]
func axis(id: int,which: int,value: float) -> void:
	var input:=InputEventJoypadMotion.new()
	input.device=id
	input.axis=which
	input.axis_value=value
	Input.parse_input_event(input)
	Input.flush_buffered_events()
func _initialize() -> void:call_deferred("probe")
func probe() -> void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var wheel=game.wheel_controls
	wheel.inventory_provider=func():return devices
	wheel.refresh_devices()
	wheel.set_configuring(true)
	var panel=game.wheel_settings
	for role: String in ["steering","throttle","brake"]:
		var row: Dictionary=panel.rows[role]
		var device_index:=1 if role=="steering" else 2
		row.device.select(device_index)
		row.device.item_selected.emit(device_index)
		var which:=0 if role=="steering" else (1 if role=="throttle" else 2)
		row.axis.select(which)
		row.axis.item_selected.emit(which)
		var samples: Dictionary={"Rest":0.0,"Left":-1.0,"End":1.0} if role=="steering" else {"Rest":1.0 if role=="throttle" else -1.0,"End":-1.0 if role=="throttle" else 1.0}
		for field: String in samples:
			axis(device_index,which,samples[field])
			var button: Button=panel.find_child("Wheel"+role.capitalize()+field,true,false)
			assert(button!=null)
			button.pressed.emit()
	assert(wheel.calibrated(),"Actual settings callbacks did not produce valid calibration")
	panel.enable.button_pressed=true
	assert(wheel.enabled and not wheel.armed)
	var saved: Dictionary=wheel.bindings.duplicate(true)
	for locale in L10n.locales():
		TranslationServer.set_locale(locale)
		await process_frame
		assert(panel.enable.text==game.tr("Use steering wheel and pedals"))
		if locale!="en":assert(panel.enable.text!="Use steering wheel and pedals","New strings were not imported")
		assert(panel.rows.steering.axis.get_item_text(0)==game.tr("Axis %d")%1)
		assert(wheel.bindings==saved,"Translation altered calibration")
		for label in panel.find_children("*","Label",true,false):
			assert(label.autowrap_mode==TextServer.AUTOWRAP_WORD_SMART)
		assert(panel.rows.steering.device.clip_text and not panel.rows.steering.device.fit_to_longest_item)
	wheel.set_configuring(false)
	game.free()
	assert(InputMap.action_get_events("pad_left").any(func(input):return input.device==-1),"Scene teardown leaked device-specific action bindings")
	var resumed=load("res://main.tscn").instantiate()
	root.add_child(resumed)
	assert(resumed.wheel_controls.enabled and resumed.wheel_controls.bindings==saved)
	assert(not resumed.wheel_controls.armed and not resumed.wheel_controls.all_connected())
	print("WHEEL_SETTINGS_PASS device_axis_capture,calibration,persistence,all_locales,wrapping,scene_teardown,missing_hardware")
	resumed._finish_quit(false)
