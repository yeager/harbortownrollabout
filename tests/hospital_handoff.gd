extends SceneTree

func _initialize() -> void:
	call_deferred("verify")

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	var apron := game.find_child("Ambulance bay and apron", true, false) as MeshInstance3D
	var apron_bounds := apron.global_transform * apron.get_aabb()
	var street_bounds := AABB()
	for bounds: AABB in game.driving_surfaces:
		if is_equal_approx(bounds.get_center().z, -48.0) and bounds.position.x <= apron_bounds.position.x \
				and bounds.end.x >= apron_bounds.end.x and is_equal_approx(bounds.end.y, -.02):
			street_bounds = bounds
			break
	if not is_equal_approx(apron_bounds.end.z, street_bounds.position.z) or not is_equal_approx(apron_bounds.end.y, street_bounds.end.y):
		fail("The ambulance apron must meet the street flush without overlapping it")
		return
	var entrance_walk := game.find_child("Hospital entrance walk", true, false) as MeshInstance3D
	var walk_bounds := entrance_walk.global_transform * entrance_walk.get_aabb()
	if not is_equal_approx(walk_bounds.end.z, street_bounds.position.z):
		fail("The hospital entrance paving must end at the carriageway edge")
		return
	var guides := apron.get_parent().find_children("Ambulance bay lane line*", "MeshInstance3D", false, false)
	if guides.size() != 2:
		fail("The ambulance bay must have two lane guides")
		return
	for guide: MeshInstance3D in guides:
		var guide_bounds := guide.global_transform * guide.get_aabb()
		if guide_bounds.end.z >= street_bounds.position.z or guide_bounds.position.y <= apron_bounds.end.y:
			fail("The ambulance bay lane guides must clear the apron surface and end before the street")
			return
	game._on_vehicle_selected(0)
	game.start_button.pressed.emit()
	var intake: Vector3 = game.HOSPITAL_INTAKE_STOP
	var hospital_address: Dictionary
	for address: Dictionary in game.address_signs.entries:
		if address.frontage == Vector2(intake.x, street_bounds.get_center().z):
			hospital_address = address
			break
	if hospital_address.is_empty():
		fail("The hospital is missing a registered address at its intake approach")
		return
	game.map_button.pressed.emit()
	var map: AcceptDialog = game.get_node("TownMap")
	var picker := map.find_child("MapAddressPicker", true, false)
	picker.chosen.emit(hospital_address)
	game.map_button.pressed.emit()
	var chart := map.find_child("TownMapChart", true, false)
	var curb_target: Vector3 = game.map_goal
	if chart.address_goal != Vector2(curb_target.x, curb_target.z) or not is_equal_approx(curb_target.x, intake.x) \
			or curb_target.z < apron_bounds.end.z or curb_target.z >= street_bounds.get_center().z \
			or not game._feet_supported(curb_target):
		fail("The hospital pin must mark the driveable curb lane aligned with the ambulance apron")
		return
	map.hide()
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	game.traffic_data.clear()
	var square: Vector3 = game._mission_destination()
	var wallet_before_pickup: int = game.wallet
	game.ambulance.position = intake
	game.speed = 0.0
	game._help_at_target()
	if game.mission_index != 0 or game.wallet != wallet_before_pickup or not game.phone.delivery_receipts.is_empty():
		fail("Stopping at the hospital before pickup must not advance or reward the mission")
		return
	game.ambulance.position = square
	game.ambulance.rotation.y = -PI * .5
	game.speed = 0.0
	game._update_mission_marker()
	var patient: Node3D = game.square_neighbour
	var curb_side := (patient.global_position - square).dot(game.ambulance.global_basis.x)
	if not patient.is_visible_in_tree() or curb_side < game.player_half_size.x \
			or not game._feet_supported(patient.global_position):
		fail("The patient must wait on the square beside the passenger side of an eastbound ambulance")
		return
	game._help_at_target()
	if game.mission_index != 1 or game._vehicle_payload() != 75.0 or game.square_neighbour.visible:
		fail("Picking up the patient did not put them aboard the ambulance")
		return
	var hospital_instruction := "Drive into the hospital ambulance bay and stop to drop off the patient."
	if game.phone.current_job != hospital_instruction or not game.ambulance.position.is_equal_approx(square):
		fail("The hospital instruction must arrive before departing the square")
		return
	var wallet_with_patient: int = game.wallet
	game.ambulance.position = game.TARGETS[2]
	game._help_at_target()
	if game.mission_index != 1 or game.wallet != wallet_with_patient or game._vehicle_payload() != 75.0 \
			or game.phone.delivery_receipts != PackedStringArray([game.phone.HELP_RECEIPT]):
		fail("Stopping at the marina before patient handoff must leave the patient and mission unchanged")
		return
	game.ambulance.position = square
	game._change_seat()
	if not game.walker.visible:
		fail("Could not leave the ambulance temporarily while carrying a patient")
		return
	var ambulance_door: Vector3 = game.walker.global_position
	var police: Node3D = game.parked_cars[1]
	var police_size: Vector2 = game.parked_sizes[1]
	var police_door := police.to_global(Vector3(police_size.x + .65, 0, -police_size.y * .27))
	police_door.y = game._foot_height(police_door.x, police_door.z)
	game.walker.global_position = police_door
	game._change_seat()
	if game.walker.visible or game.vehicle_index != 1 or game._vehicle_payload() != 0.0:
		fail("Moving to the police car must leave the patient in the ambulance")
		return
	game._change_seat()
	if not game.walker.visible:
		fail("Could not leave the police car")
		return
	game.walker.global_position = ambulance_door
	game._change_seat()
	if game.walker.visible or game.vehicle_index != 0 or game.mission_index != 1 \
			or game._vehicle_payload() != 75.0 or game.phone.current_job != hospital_instruction \
			or game.wallet != wallet_with_patient or game.phone.delivery_receipts != PackedStringArray([game.phone.HELP_RECEIPT]):
		fail("Returning to the ambulance must restore the same patient and hospital assignment")
		return
	game.ambulance.position = Vector3(game.HOSPITAL_INTAKE_STOP.x, 0, -48.0)
	game.ambulance.basis = Basis.looking_at(Vector3.FORWARD)
	var wallet_before_intake: int = game.wallet
	game._help_at_target()
	if game.mission_index != 1 or game.wallet != wallet_before_intake or game.phone.delivery_receipts != PackedStringArray([game.phone.HELP_RECEIPT]) \
			or game.status_label.text != hospital_instruction or game.phone.current_job != hospital_instruction:
		fail("The street stop must give the same intake instruction as the phone without dropping off the patient")
		return
	game.mouse_gas = true
	for step in 120:
		game._drive(.035)
		if game._at_target():
			break
	game.mouse_gas = false
	game.speed = 0.0
	if not game._at_target():
		fail("The ambulance could not drive into the intake: %s" % game.ambulance.position)
		return
	var intake_position: Vector3 = game.ambulance.position
	var coins: int = game.wallet
	game._help_at_target()
	game._help_at_target()
	if game.mission_index != 2 or game._vehicle_payload() != 0.0 or game.wallet != coins + 10:
		fail("Patient handoff did not complete exactly once")
		return
	var marina_instruction := "Please bring the first-aid supplies to the marina."
	if game.phone.current_job != marina_instruction or not game.ambulance.position.is_equal_approx(intake_position):
		fail("The marina instruction must arrive before departing the hospital")
		return
	var receipt_count: int = game.phone.delivery_receipts.count(game.phone.HOSPITAL_RECEIPT)
	if receipt_count != 1 or not game.square_neighbour.visible or not game.waiting_medic.visible:
		fail("The bay did not show the patient and medic or create the hospital receipt")
		return
	var bay_side := Vector3(125.7, 0, -54.3)
	if not game._on_foot_clear(bay_side) or game._on_foot_clear(Vector3(128, 0, -60)):
		fail("Walk access must reach the intake and stop at the hospital ward")
		return
	var hospital: Node3D = entrance_walk.get_parent()
	var vestibule := hospital.get_node("Vestibule entrance mat") as Node3D
	if game._on_foot_clear(vestibule.global_position):
		fail("The visible vestibule must stay behind the closed entrance")
		return
	var receipt: String = game.phone.HOSPITAL_RECEIPT
	game.queue_free()
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	if game.phone.delivery_receipts.count(receipt) != 1:
		fail("The hospital receipt was lost or duplicated on reload")
		return
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	if not resume:
		fail("Patient handoff did not save the next mission step")
		return
	resume.pressed.emit()
	if game.vehicle_index != 0 or game.mission_index != 2 or game.wallet != coins + 10 or game._vehicle_payload() != 0.0:
		fail("The saved ambulance did not resume with the patient handed off and reward paid")
		return
	game._help_at_target()
	if game.mission_index != 2 or game.wallet != coins + 10 or game.phone.delivery_receipts.count(receipt) != 1:
		fail("The previous patient could be handed off again after resuming")
		return
	game.ambulance.global_position = game._mission_destination()
	game.speed = 0.0
	game._help_at_target()
	var first_aid_receipt: String = game.phone.FIRST_AID_RECEIPT
	if game.wallet != coins + 20 or game.phone.delivery_receipts.count(first_aid_receipt) != 1:
		fail("The marina did not record a first-aid delivery")
		return
	game.queue_free()
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	if game.phone.delivery_receipts != PackedStringArray([game.phone.HELP_RECEIPT, receipt, first_aid_receipt]):
		fail("The patient and first-aid receipts did not survive reloading the profile")
		return
	game.phone.receipt_menu.about_to_popup.emit()
	var receipts: PopupMenu = game.phone.receipt_menu.get_popup()
	if receipts.item_count != 3 or not receipts.get_item_text(0).ends_with(game.tr("MARINA")):
		fail("The first-aid receipt was not filed under the marina")
		return
	var vehicle_heading: String = game.tr(game.VEHICLE_NAMES_ALL[0]) + "\n"
	receipts.id_pressed.emit(2)
	if game.phone.receipt_dialog.dialog_text != vehicle_heading + game.tr(first_aid_receipt) + "\n" + game.tr("Delivered: one first-aid kit"):
		fail("The marina receipt did not identify the first-aid supplies")
		return
	game.phone.receipt_dialog.hide()
	receipts.id_pressed.emit(1)
	if game.phone.receipt_dialog.dialog_text != vehicle_heading + game.tr(receipt) + "\n" + game.tr("Handed over: one patient"):
		fail("The hospital receipt did not record one patient")
		return
	game.phone.receipt_dialog.hide()
	print("Ambulance drove into the hospital, handed off its patient once, and left a receipt. The ward stays closed.")
	game._finish_quit(false)
