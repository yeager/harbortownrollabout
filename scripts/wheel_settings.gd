extends VBoxContainer
## Device setup is separate from gamepad controls and player progress.
const Wheel=preload("res://scripts/wheel_controls.gd")
const TITLES={"steering":"Steering wheel", "throttle":"Accelerator pedal", "brake":"Brake pedal"}
var controls: Wheel
var labels: Dictionary={}
var rows: Dictionary={}
var status: Label
var enable: CheckButton
var combined: CheckButton
var rebuilding:=false
var elapsed:=0.0
func caption(key: String) -> Label:
	var label:=Label.new()
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	labels[label]=key
	add_child(label)
	return label
func setup(source: Wheel) -> void:
	controls=source
	name="WheelSettings"
	caption("Steering wheel and pedals")
	caption("Road vehicles only. Other activities still use their usual controls.")
	caption("Use the mouse or keyboard for setup. Choose each device and axis, then capture its positions.")
	enable=CheckButton.new()
	enable.name="WheelEnabled"
	labels[enable]="Use steering wheel and pedals"
	enable.toggled.connect(func(value: bool):
		if not rebuilding: controls.set_enabled(value)
	)
	add_child(enable)
	combined=CheckButton.new()
	combined.name="WheelCombinedPedals"
	labels[combined]="Combined pedals (one shared axis)"
	combined.toggled.connect(func(value: bool):
		if rebuilding:return
		controls.combined=value
		controls.binding_changed()
	)
	add_child(combined)
	caption("For combined pedals, choose the same device and axis for both pedals. Release both, then capture each pedal fully pressed.")
	for role: String in controls.ROLES:
		caption(TITLES[role])
		var device:=OptionButton.new()
		device.name="Wheel"+role.capitalize()+"Device"
		device.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		device.fit_to_longest_item=false
		device.clip_text=true
		device.item_selected.connect(_device_selected.bind(role))
		add_child(device)
		var axis:=OptionButton.new()
		axis.name="Wheel"+role.capitalize()+"Axis"
		axis.item_selected.connect(_axis_selected.bind(role))
		add_child(axis)
		var meter:=ProgressBar.new()
		meter.min_value=-1
		meter.max_value=1
		meter.show_percentage=false
		meter.custom_minimum_size.y=12
		add_child(meter)
		var reading:=Label.new()
		reading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		add_child(reading)
		var buttons:=HFlowContainer.new()
		add_child(buttons)
		var fields: Dictionary={"rest":"Capture centre","left":"Capture full left","end":"Capture full right"} if role=="steering" else {"rest":"Capture released","end":"Capture fully pressed"}
		for field: String in fields:
			var button:=Button.new()
			button.name="Wheel"+role.capitalize()+field.capitalize()
			labels[button]=fields[field]
			button.set_meta("wheel_role",role)
			button.set_meta("wheel_field",field)
			button.pressed.connect(_capture.bind(role,field))
			buttons.add_child(button)
		caption("Axis dead zone")
		var deadzone:=HSlider.new()
		deadzone.name="Wheel"+role.capitalize()+"Deadzone"
		deadzone.min_value=0
		deadzone.max_value=45
		deadzone.step=1
		deadzone.value_changed.connect(_deadzone_changed.bind(role))
		add_child(deadzone)
		rows[role]={"device":device,"axis":axis,"meter":meter,"reading":reading,"deadzone":deadzone,"buttons":buttons}
	var reset:=Button.new()
	reset.name="WheelReset"
	labels[reset]="Forget wheel and pedal setup"
	reset.pressed.connect(controls.clear_settings)
	add_child(reset)
	status=Label.new()
	status.name="WheelStatus"
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(status)
	controls.changed.connect(refresh)
	refresh()
func binding(role: String) -> Dictionary:
	return controls.bindings.get(role,{"guid":"","name":"","axis":0,"rest":0.0,"left":0.0,"end":0.0,"deadzone":.05}).duplicate(true)
func _device_selected(index: int,role: String) -> void:
	if rebuilding:return
	var cfg:=binding(role)
	if index==0:controls.bindings.erase(role)
	else:
		var device: Dictionary=controls.devices[index-1]
		cfg.guid=device.guid
		cfg.name=device.name
		cfg.rest=0.0
		cfg.end=0.0
		cfg.left=0.0
		controls.bindings[role]=cfg
	controls.binding_changed()
func _axis_selected(index: int,role: String) -> void:
	if rebuilding:return
	var cfg:=binding(role)
	cfg.axis=index
	cfg.rest=0.0
	cfg.end=0.0
	cfg.left=0.0
	controls.bindings[role]=cfg
	controls.binding_changed()
func _deadzone_changed(value: float,role: String) -> void:
	if rebuilding:return
	var cfg:=binding(role)
	cfg.deadzone=value/100
	controls.bindings[role]=cfg
	controls.binding_changed()
func _capture(role: String,field: String) -> void:
	var cfg:=binding(role)
	var id:=controls.device_for(cfg)
	if id<0:return
	cfg[field]=float(controls.raw.get(Vector2i(id,cfg.axis),Input.get_joy_axis(id,cfg.axis)))
	controls.bindings[role]=cfg
	if controls.combined and role!="steering" and field=="rest":
		var other: String="brake" if role=="throttle" else "throttle"
		var peer:=binding(other)
		if [peer.guid,peer.name,peer.axis]==[cfg.guid,cfg.name,cfg.axis]:
			peer.rest=cfg.rest
			controls.bindings[other]=peer
	controls.binding_changed()
func refresh() -> void:
	if not controls:return
	rebuilding=true
	for label in labels:
		label.text=tr(labels[label])
		if label.has_meta("wheel_role"):label.accessibility_name=tr(TITLES[label.get_meta("wheel_role")])+" · "+label.text
	enable.set_pressed_no_signal(controls.enabled)
	combined.set_pressed_no_signal(controls.combined)
	for role in rows:
		var row: Dictionary=rows[role]
		var cfg:=binding(role)
		row.device.clear()
		row.device.add_item(tr("Select a device"))
		for device in controls.devices:
			row.device.add_item("%s · %d"%[device.name,device.id])
			if device.id==controls.device_for(cfg):row.device.select(row.device.item_count-1)
		row.axis.clear()
		for index in controls.AXES:row.axis.add_item(tr("Axis %d")%(index+1))
		row.axis.select(cfg.axis)
		var available: bool=controls.device_for(cfg)>=0
		row.axis.disabled=not available
		row.device.accessibility_name=tr(TITLES[role])+" · "+tr("Select a device")
		row.device.tooltip_text=cfg.name
		row.axis.accessibility_name=tr(TITLES[role])+" · "+tr("Axis %d")%(cfg.axis+1)
		row.deadzone.editable=available
		for button in row.buttons.get_children():
			button.disabled=not available
			button.tooltip_text="%.2f"%float(cfg[button.get_meta("wheel_field")])
		row.deadzone.set_value_no_signal(float(cfg.deadzone)*100)
		row.deadzone.accessibility_name=tr("Wheel axis dead zone")
	rebuilding=false
	update_live()
func _process(delta: float) -> void:
	elapsed+=delta
	if elapsed<.1:return
	elapsed=0
	if is_visible_in_tree():update_live()
func update_live() -> void:
	for role in rows:
		var row: Dictionary=rows[role]
		var cfg:=binding(role)
		var id:=controls.device_for(cfg)
		var value: float=controls.raw.get(Vector2i(id,cfg.axis),Input.get_joy_axis(id,cfg.axis) if id>=0 else 0.0)
		row.meter.value=value
		row.reading.text=tr("Raw %.2f · rest %.2f · end %.2f · dead zone %d%%")%[value,cfg.rest,cfg.end,roundi(cfg.deadzone*100)]
	if controls.save_failed:status.text=tr("Could not save wheel calibration.")
	elif not controls.enabled:status.text=tr("Wheel controls are off.")
	elif not controls.calibrated():status.text=tr("Complete calibration. Steering needs centre and both ends; pedals need released and pressed positions.")
	elif not controls.all_connected():status.text=tr("Calibrated device missing or ambiguous. Reconnect it or choose another device.")
	elif not controls.armed:status.text=tr("Centre the wheel and release both pedals to start.")
	else:status.text=tr("Wheel controls ready.")
