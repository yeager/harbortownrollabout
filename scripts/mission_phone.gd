extends VBoxContainer

const VehicleLabels := preload("res://scripts/vehicle_labels.gd")

signal instruction_started

var toggle_key := KEY_T
var hide_keyboard_shortcut := false
var open_button := Button.new()
var title := Label.new()
var large_text := false
var recovery_hint := Label.new()
var recovery_button := Button.new()
var handset := PanelContainer.new()
var messages: Array[String] = []
var delivery_receipts := PackedStringArray()
var delivery_receipt_vehicles: Dictionary[int, String] = {}
var gravel_receipt_kg: Dictionary[int, int] = {}
var receipt_menu := MenuButton.new()
var receipt_dialog := AcceptDialog.new()
var job_heading := Label.new()
const FOOT_PICTURES := {
	"Bring the umbrella to the passenger in the yellow jacket at Lotten’s landing.": 6,
	"I lost my green flask after the boule match. Could you check by the bench?": 7,
	"Bring the flask back to the boule player in the green jacket.": 7,
	"Find the red shoe on the pavement.": 0,
	"Bring the red shoe back to the neighbour.": 1,
	"Find the cat with white paws.": 2,
	"Walk back to the neighbour with the cat.": 3,
}
enum Action { COLLECT, DELIVER, BOARD, ALIGHT, INSPECT, AID, ICE_CREAM, SOUP, BIN, TOW }
var vehicle_action := Action.COLLECT
var action_rows := VBoxContainer.new()
var pictured_jobs := PackedStringArray()
var star_progress := Label.new()
var memory_scroll := ScrollContainer.new()
var memory_strip := HBoxContainer.new()
var star_album := HBoxContainer.new()
var inbox := Label.new()
var history_scroll := ScrollContainer.new()
var message_tone := AudioStreamPlayer.new()
var job_ringtone := AudioStreamPlayer.new()
var unread := 0
var current_job := ""
var foot_jobs := PackedStringArray()
var repeat_job := Button.new()
var job_voice := AudioStreamPlayer.new()
var call_voice := AudioStreamPlayer.new()
var spoken_locale := ""
var spoken_jobs := PackedStringArray()
var take_job := Button.new()
var errand_offer := Label.new()
var accept_errand := Button.new()
var decline_errand := Button.new()

var town_activity := Button.new()
var town_activity_alternative := Button.new()
var parade_primary := Button.new()
var parade_alternative := Button.new()

const PARCEL_PICKUP_RECEIPT := "Two parcels collected at the square. You earned 10 points and 10 coins."
const CLINIC_RECEIPT := "The clinic received its parcel. You earned 10 points and 10 coins."
const FLOUR_RECEIPT := "The bakery received three sacks of flour."
const HOSPITAL_RECEIPT := "Patient dropped off at the hospital. You earned 10 points and 10 coins."
const GRAVEL_RECEIPT := "Gravel delivered. You earned 15 points and 15 coins."
const TAXI_RECEIPT := "Fare complete. You earned 15 points and 15 coins."
const BUS_RECEIPT := "Bus journey complete. You earned 15 points and 15 coins."
const RECOVERY_RECEIPT := "Recovery complete. You earned 20 points and 20 coins."
const CONTAINER_RECEIPT := "Container delivered."
const HEAVY_RECOVERY_RECEIPT := "Heavy vehicle delivered. Thank you!"
const POLICE_PATROL_RECEIPT := "Canal patrol complete. You earned 15 coins."
const FIRST_AID_RECEIPT := "First-aid supplies delivered to the marina. You earned 10 points and 10 coins."
const MARINA_RECEIPT := "The marina received the last parcel. You earned 10 points and 10 coins."
const ICE_CREAM_RECEIPT := "Ice cream served! You earned 10 points and 10 coins."
const DOCTOR_RESPONSE_RECEIPTS := [
	"Medical team arrived at the square.",
	"Assessment reported to the clinic.",
	"Marina first-aid station checked.",
]
const HELP_RECEIPT := "Thank you for helping! You earned 10 points and 10 coins."
const EXCAVATOR_RECEIPT := "Gravel loaded onto the deck. You earned 10 points and 10 coins."
const WAREHOUSE_LOAD_RECEIPT := "You loaded three pallets. You earned 15 points and 15 coins."
const WAREHOUSE_UNLOAD_RECEIPT := "You unloaded three pallets. You earned 15 points and 15 coins."
const TRAILER_FREIGHT_RECEIPTS := [
	"Trailer freight loaded.",
	"Medical supplies delivered.",
	"Marine equipment delivered.",
]
const ELECTRIC_CHARGE_RECEIPT := "Charging complete at Harbor Fuel."
const PORSJE_TRIAL_RECEIPT := "Acceleration and braking test complete."
const LIMOUSINE_RECEIPT := "The limousine guest arrived at the marina."
const CAMP_PARKING_RECEIPT := "The motorhome and caravan are parked at the campsite."
const FOOT_RECEIPTS := {
	1: "Bring the red shoe back to the neighbour.",
	3: "Walk back to the neighbour with the cat.",
	4: "Bring the ball back to the dog.",
	5: "Lay the lizard’s picnic mat by the square bench.",
	6: "Bring the umbrella to the passenger in the yellow jacket at Lotten’s landing.",
	7: "Bring the flask back to the boule player in the green jacket.",
}
const TRANSLATED_WORK_RECEIPTS := [
	"Concrete pour complete.", "Snow clearing complete.", "Timber delivered to the sawmill.",
]
const RECEIPT_DESTINATIONS := {
	CAMP_PARKING_RECEIPT: "Campsite",
	LIMOUSINE_RECEIPT: "MARINA",
	PORSJE_TRIAL_RECEIPT: "",
	ELECTRIC_CHARGE_RECEIPT: "Fuel and tyre service",
	TRAILER_FREIGHT_RECEIPTS[0]: "",
	TRAILER_FREIGHT_RECEIPTS[1]: "HEALTH CENTRE",
	TRAILER_FREIGHT_RECEIPTS[2]: "MARINA",
	"Wheel loader gravel delivered.": "Equipment yard",
	"Concrete pour complete.": "",
	"Snow clearing complete.": "",
	"Construction exit cleared.": "Construction site",
	"Timber delivered to the sawmill.": "Sawmill",
	"The drain is clear.": "",
	"Milling complete.": "",
	"Crosswalk painted.": "",
	"Centerline painted.": "",
	"Parking bays painted.": "",
	"Leaves cleared.": "",
	"The new road is ready.": "Roadworks",
	"Concrete loaded.": "Concrete plant",
	"Concrete delivered.": "Construction site",
	CONTAINER_RECEIPT: "",
	"Beam delivered · 15 coins": "Mobile crane",
	"Barley delivered to Kornvik.": "Kornvik",
	"Race won · 35 coins": "Monster truck track",
	WAREHOUSE_LOAD_RECEIPT: "Warehouse loading",
	WAREHOUSE_UNLOAD_RECEIPT: "Warehouse unloading",
	PARCEL_PICKUP_RECEIPT: "Town square",
	CLINIC_RECEIPT: "HEALTH CENTRE",
	FLOUR_RECEIPT: "Bakery",
	HOSPITAL_RECEIPT: "Hospital",
	GRAVEL_RECEIPT: "Equipment yard",
	EXCAVATOR_RECEIPT: "",
	TAXI_RECEIPT: "",
	BUS_RECEIPT: "",
	RECOVERY_RECEIPT: "",
	HEAVY_RECOVERY_RECEIPT: "",
	POLICE_PATROL_RECEIPT: "",
	FIRST_AID_RECEIPT: "MARINA",
	MARINA_RECEIPT: "MARINA",
	ICE_CREAM_RECEIPT: "",
	DOCTOR_RESPONSE_RECEIPTS[0]: "Town square",
	DOCTOR_RESPONSE_RECEIPTS[1]: "HEALTH CENTRE",
	DOCTOR_RESPONSE_RECEIPTS[2]: "MARINA",
	HELP_RECEIPT: "",
}
const HISTORY_LIMIT := 32

const SOCIAL := [
	"Have you done your homework? — Mum",
	"A duck just beat me to the ferry. — Grandpa",
	"I saved you a bun. It only has one tiny bite missing! — Mum",
	"I said hello to someone on the tram. It was my reflection. — Grandpa",
	"Your missing sock turned up. The teddy bear was wearing it as a hat. — Mum",
	"I tried to wave at you from Lotten. I waved my sandwich. The gulls waved back! — Grandpa",
	"Could you pick up a cinnamon bun? Your dad bought cinnamon and a bun separately. — Mum",
]
var social_index := 0
var social_wait := 75.0

func reset_social() -> void:
	social_index = 0
	social_wait = 75.0

func advance(delta: float) -> void:
	if social_index >= SOCIAL.size(): return
	social_wait -= delta
	if social_wait <= 0:
		receive(SOCIAL[social_index])
		social_index += 1
		social_wait = 150.0

func _ready() -> void:
	message_tone.stream = preload("res://audio/sms.wav")
	message_tone.volume_db = -9
	add_child(message_tone)
	job_ringtone.stream = preload("res://audio/job_call.wav")
	job_ringtone.volume_db = -12
	add_child(job_ringtone)
	set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	position=Vector2(22,106)
	custom_minimum_size.x=200
	open_button.custom_minimum_size.y=44
	open_button.pressed.connect(toggle)
	add_child(open_button)
	handset.custom_minimum_size = Vector2(248, 350)
	handset.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("#162029")
	frame.border_color = Color("#82939d")
	frame.set_border_width_all(2)
	frame.set_corner_radius_all(24)
	for side in [SIDE_TOP, SIDE_BOTTOM, SIDE_LEFT, SIDE_RIGHT]:
		frame.set_content_margin(side, 9)
	handset.add_theme_stylebox_override("panel", frame)
	add_child(handset)
	var body := VBoxContainer.new()
	handset.add_child(body)
	_add_phone_detail(body, Vector2(38, 4))
	var screen := PanelContainer.new()
	screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var glass := StyleBoxFlat.new()
	glass.bg_color = Color("#e6f3ef")
	glass.set_corner_radius_all(15)
	for side in [SIDE_TOP, SIDE_BOTTOM, SIDE_LEFT, SIDE_RIGHT]:
		glass.set_content_margin(side, 12)
	screen.add_theme_stylebox_override("panel", glass)
	body.add_child(screen)
	_add_phone_detail(body, Vector2(62, 3))
	var content := VBoxContainer.new()
	screen.add_child(content)
	title.text = "Messages"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#12594f"))
	content.add_child(title)
	recovery_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recovery_hint.add_theme_color_override("font_color", Color("#183a38"))
	content.add_child(recovery_hint)
	recovery_button.text = "Return to a safe place"
	recovery_button.hide()
	content.add_child(recovery_button)
	for label in [job_heading, inbox, star_progress]:
		label.add_theme_color_override("font_color", Color("#183a38"))
	inbox.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inbox.add_theme_font_size_override("font_size", 16)
	history_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	history_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	history_scroll.follow_focus = true
	job_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	job_heading.add_theme_font_size_override("font_size",18)
	content.add_child(star_progress)
	content.add_child(star_album)
	memory_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	memory_scroll.custom_minimum_size.y = 55
	content.add_child(memory_scroll)
	memory_scroll.add_child(memory_strip)
	errand_offer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	errand_offer.add_theme_color_override("font_color", Color("#12594f"))
	content.add_child(errand_offer)
	accept_errand.text = "I'll help!"
	decline_errand.text = "Not this time"
	for button in [accept_errand, decline_errand]:
		button.custom_minimum_size.y = 44
		content.add_child(button)
	show_errand("")
	content.add_child(take_job)
	for button in [town_activity, town_activity_alternative, parade_primary, parade_alternative]:
		button.hide()
		button.custom_minimum_size.y = 44
		content.add_child(button)
	content.add_child(job_heading)
	content.add_child(action_rows)
	repeat_job.text = "Say again"
	repeat_job.icon = preload("res://branding/repeat-job.svg")
	repeat_job.custom_minimum_size.y = 44
	repeat_job.pressed.connect(_repeat_instruction)
	content.add_child(repeat_job)
	job_voice.bus = &"Speech"
	job_voice.volume_db = -2.0
	add_child(job_voice)
	call_voice.bus = &"Speech"
	call_voice.volume_db = -2.0
	add_child(call_voice)
	receipt_menu.text = "Completed missions"
	content.add_child(receipt_menu)
	add_child(receipt_dialog)
	receipt_dialog.title = "Completed missions"
	receipt_menu.about_to_popup.connect(func():
		var menu := receipt_menu.get_popup()
		menu.clear()
		for i in range(delivery_receipts.size()-1,-1,-1):
			var receipt := delivery_receipts[i]
			var destination: String = RECEIPT_DESTINATIONS.get(receipt, "")
			if destination.is_empty():
				destination = delivery_receipt_vehicles.get(i, receipt)
			menu.add_item("%d · %s" % [i+1,tr(destination)],i)
	)
	receipt_menu.get_popup().id_pressed.connect(func(id: int):
		var receipt := tr(delivery_receipts[id])
		if delivery_receipts[id] in FOOT_RECEIPTS.values():
			receipt += "\n" + tr(HELP_RECEIPT)
		if delivery_receipt_vehicles.has(id):
			receipt = tr(delivery_receipt_vehicles[id]) + "\n" + receipt
		if delivery_receipts[id] == GRAVEL_RECEIPT and gravel_receipt_kg.has(id):
			receipt += "\n" + (tr("Delivered gravel: %d kg") % gravel_receipt_kg[id])
		if delivery_receipts[id] in [CLINIC_RECEIPT, MARINA_RECEIPT]:
			receipt += "\n" + tr("Delivered: one parcel")
		if delivery_receipts[id] == HOSPITAL_RECEIPT:
			receipt += "\n" + tr("Handed over: one patient")
		if delivery_receipts[id] == FIRST_AID_RECEIPT:
			receipt += "\n" + tr("Delivered: one first-aid kit")
		receipt_dialog.dialog_text = receipt
		receipt_dialog.get_label().add_theme_font_size_override("font_size",22 if large_text else 16)
		receipt_dialog.popup_centered()
	)
	content.add_child(history_scroll)
	inbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	history_scroll.add_child(inbox)
	set_large_text(large_text)
	handset.hide()
	handset.visibility_changed.connect(_on_visibility_changed)
	refresh()

func set_large_text(enabled: bool) -> void:
	large_text = enabled
	var reading_theme := Theme.new()
	if enabled:
		for control in ["Label", "Button"]:
			reading_theme.set_font_size("font_size", control, 22)
	theme = reading_theme
	title.add_theme_font_size_override("font_size", 30 if enabled else 22)
	job_heading.add_theme_font_size_override("font_size", 25 if enabled else 18)
	inbox.add_theme_font_size_override("font_size", 22 if enabled else 16)
	handset.custom_minimum_size = Vector2(370, 550) if enabled else Vector2(248, 350)
	reset_size()

func _add_phone_detail(body: VBoxContainer, dimensions: Vector2) -> void:
	var detail := ColorRect.new()
	detail.custom_minimum_size = dimensions
	detail.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	detail.color = Color("#91a3ad")
	detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(detail)

func restore_receipt_key(receipt: String) -> String:
	if receipt.is_empty() or RECEIPT_DESTINATIONS.has(receipt):
		return receipt
	# Early work-vehicle saves stored these three receipts in the active language.
	for locale in TranslationServer.get_loaded_locales():
		var catalog := TranslationServer.get_translation_object(locale)
		if catalog:
			for key in TRANSLATED_WORK_RECEIPTS:
				if receipt == catalog.get_message(key):
					return key
	return receipt

func record_delivery(receipt: String, vehicle: String) -> void:
	if not vehicle.is_empty():
		delivery_receipt_vehicles[delivery_receipts.size()] = VehicleLabels.canonical_name(vehicle)
	delivery_receipts.append(receipt)

func _recorded_instructions(jobs: PackedStringArray, locale: String) -> PackedStringArray:
	var recordings := PackedStringArray()
	for job in jobs:
		var path := "res://audio/dispatch/%s_%s.ogg" % [locale.get_slice("_", 0), job.md5_text()]
		if ResourceLoader.exists(path):
			recordings.append(path)
	return recordings

func _repeat_instruction() -> void:
	var locale := TranslationServer.get_locale()
	var jobs := _active_jobs()
	var recordings := _recorded_instructions(jobs, locale)
	job_voice.stop()
	if recordings.is_empty(): return
	var playlist := AudioStreamPlaylist.new()
	playlist.loop = false
	playlist.stream_count = recordings.size()
	for i in recordings.size():
		playlist.set_list_stream(i, load(recordings[i]))
	spoken_locale = locale
	spoken_jobs = jobs
	call_voice.stop()
	job_voice.stream = playlist
	job_voice.play()
	instruction_started.emit()

func _on_visibility_changed() -> void:
	# Pausing hides the entire phone, while closing hides the handset itself.
	if not handset.visible or (not handset.is_visible_in_tree() and not job_voice.stream_paused):
		job_voice.stop()
	if handset.is_visible_in_tree():
		unread=0
		history_scroll.scroll_vertical = 0
		refresh()

func _unhandled_key_input(event: InputEvent) -> void:
	if not handset.is_visible_in_tree() or not event is InputEventKey or not event.pressed: return
	var bar := history_scroll.get_v_scroll_bar()
	match event.keycode:
		KEY_PAGEUP: history_scroll.scroll_vertical -= int(bar.page)
		KEY_PAGEDOWN: history_scroll.scroll_vertical += int(bar.page)
		KEY_HOME: history_scroll.scroll_vertical = 0
		KEY_END: history_scroll.scroll_vertical = int(bar.max_value)
		_: return
	get_viewport().set_input_as_handled()

func _active_jobs() -> PackedStringArray:
	if not foot_jobs.is_empty(): return foot_jobs
	if not current_job.is_empty(): return PackedStringArray([current_job])
	return PackedStringArray()

func show_errand(request: String) -> void:
	errand_offer.text = request
	for control in [errand_offer, accept_errand, decline_errand]:
		control.visible = not request.is_empty()

func receive(body: String, incoming_call := false) -> void:
	# Preserve the line being read when new SMS push older ones down the screen.
	var offset := history_scroll.scroll_vertical
	var added_height := 0
	if handset.is_visible_in_tree() and offset > 0 and body not in _active_jobs():
		var old_text := inbox.text
		var old_height := inbox.get_minimum_size().y
		inbox.text = tr(body) + "\n\n" + old_text
		added_height = roundi(inbox.get_minimum_size().y - old_height)
		history_scroll.get_v_scroll_bar().max_value += added_height
	messages.push_front(body)
	if is_visible_in_tree():
		if incoming_call:
			job_ringtone.play()
		else:
			message_tone.play()
	if messages.size() > HISTORY_LIMIT: messages.pop_back()
	if not handset.is_visible_in_tree(): unread=mini(unread+1,messages.size())
	refresh()
	if added_height > 0:
		history_scroll.scroll_vertical = offset + added_height

func pause_speech(suspended: bool) -> void:
	for voice: AudioStreamPlayer in [job_voice, call_voice]:
		if voice.playing or voice.stream_paused:
			voice.stream_paused = suspended

func speaking() -> bool:
	return (job_voice.playing and not job_voice.stream_paused) or (call_voice.playing and not call_voice.stream_paused)

func speak_call(body: String) -> void:
	var recordings := _recorded_instructions(PackedStringArray([body]), TranslationServer.get_locale())
	if recordings.is_empty():
		return
	job_voice.stop()
	call_voice.stream = load(recordings[0])
	call_voice.play()
	instruction_started.emit()

func toggle() -> void:
	job_ringtone.stop()
	handset.visible=not handset.visible
	if handset.visible: unread=0
	refresh()

func toggle_with_focus() -> void:
	var focused := get_viewport().gui_get_focus_owner()
	if focused and handset.is_ancestor_of(focused):
		focused.release_focus()
	toggle()
	if handset.is_visible_in_tree():
		for button in [accept_errand, decline_errand, take_job, town_activity, town_activity_alternative, parade_primary, parade_alternative, repeat_job, receipt_menu, recovery_button]:
			if button.is_visible_in_tree() and not button.disabled:
				button.grab_focus()
				break

func _show_action_rows(jobs: PackedStringArray) -> void:
	if jobs == pictured_jobs: return
	pictured_jobs = jobs.duplicate()
	for row in action_rows.get_children():
		action_rows.remove_child(row)
		row.queue_free()
	for job in jobs:
		var row := HBoxContainer.new()
		var atlas := AtlasTexture.new()
		var cell := int(vehicle_action)
		if FOOT_PICTURES.has(job):
			atlas.atlas = preload("res://branding/foot-job-actions.svg")
			cell = FOOT_PICTURES[job]
		else:
			atlas.atlas = preload("res://branding/vehicle-job-actions.svg")
		atlas.region = Rect2(cell * 48, 0, 48, 48)
		var picture := TextureRect.new()
		picture.texture = atlas
		picture.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		row.add_child(picture)
		var label := Label.new()
		label.text = job
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.add_theme_color_override("font_color", Color("#183a38"))
		row.add_child(label)
		action_rows.add_child(row)

func refresh_open_caption() -> void:
	var caption := tr("Close phone · %s" if handset.visible else "Phone · %s")
	open_button.text = caption.get_slice(" · ", 0) if hide_keyboard_shortcut else caption % OS.get_keycode_string(toggle_key)
	if unread>0: open_button.text+="  (%d)" % unread

func refresh() -> void:
	receipt_menu.visible = not delivery_receipts.is_empty()
	refresh_open_caption()
	var lines:=PackedStringArray()
	var active := _active_jobs()
	job_heading.visible = not active.is_empty()
	repeat_job.visible = not _recorded_instructions(active, TranslationServer.get_locale()).is_empty()
	if job_voice.playing and (active != spoken_jobs or spoken_locale != TranslationServer.get_locale()):
		job_voice.stop()
	job_heading.text = tr("Current jobs") if active.size() > 1 else tr("Current job")
	_show_action_rows(active)
	action_rows.visible = not active.is_empty()
	for body in messages:
		if body not in active:
			lines.append(tr(body))
	history_scroll.visible = not lines.is_empty() or active.is_empty()
	inbox.text="\n\n".join(lines) if not lines.is_empty() else tr("No messages yet.")

func update_star_album(sites: Dictionary, collected: PackedStringArray) -> void:
	if star_album.get_child_count() == 0:
		for site in sites:
			var stamp := Label.new()
			stamp.name = site
			# Keep pickup recoloring local to the stamp without a theme change.
			stamp.add_theme_color_override("font_color", Color.WHITE)
			stamp.add_theme_font_size_override("font_size", 21)
			star_album.add_child(stamp)
	for stamp: Label in star_album.get_children():
		var found := collected.has(str(stamp.name))
		var symbol := "★" if found else "☆"
		if stamp.text == symbol:
			continue
		stamp.text = symbol
		stamp.self_modulate = Color("#87520c") if found else Color("#516963")

func update_mission_album(sheets: Dictionary, memories: PackedStringArray, shops, purchases: Dictionary) -> void:
	for id in memories:
		var parts := id.split("/")
		if parts.size() != 2 or not sheets.has(parts[0]) or not parts[1].is_valid_int(): continue
		var cell := parts[1].to_int()
		var sheet: Texture2D = sheets[parts[0]]
		if cell < 0 or (cell+1)*48 > sheet.get_width(): continue
		var stamp_name := "%s_%d" % [parts[0],cell]
		if memory_strip.has_node(stamp_name): continue
		var picture := AtlasTexture.new()
		picture.atlas = sheet
		picture.region = Rect2(cell*48,0,48,48)
		var stamp := TextureRect.new()
		stamp.name = stamp_name
		stamp.texture = picture
		memory_strip.add_child(stamp)
	# Purchased snacks keep their entry after the last serving is eaten.
	for product: String in purchases:
		var stamp_name := "Purchase_" + product.validate_node_name()
		var stamp := memory_strip.get_node_or_null(stamp_name) as TextureRect
		if not stamp:
			for shop in shops.MENUS.size():
				var item: int = shops.MENUS[shop].find(product)
				if item < 0: continue
				stamp = TextureRect.new()
				stamp.name = stamp_name
				stamp.texture = shops._product_icon(shop,item)
				stamp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				stamp.custom_minimum_size = Vector2(48,48)
				memory_strip.add_child(stamp)
				break
		if stamp:
			stamp.tooltip_text = tr(product)
			stamp.accessibility_name = tr(product)
	memory_scroll.visible = memory_strip.get_child_count() > 0
