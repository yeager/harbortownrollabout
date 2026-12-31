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
	var beds := entrance_walk.get_parent().find_children("Hospital planting bed", "MeshInstance3D", true, false)
	assert(beds.size() == 2)
	var shared_mesh: Mesh = beds[0].mesh
	assert(game._on_foot_clear(entrance_walk.global_position), "Entrance walk must remain open")
	for bed: MeshInstance3D in beds:
		var bounds := bed.global_transform * bed.get_aabb()
		assert(bed.mesh == shared_mesh and absf(bounds.position.y) < .001)
		assert(bounds.end.x < walk_bounds.position.x or bounds.position.x > walk_bounds.end.x)
		assert(not game._on_foot_clear(bed.global_position), "Planter must block walking")
		var aggregate := false
		for surface in bed.mesh.get_surface_count():
			var finish := bed.get_surface_override_material(surface) as ShaderMaterial
			if finish and finish.get_shader_parameter("triplanar_grain"):
				aggregate = game.ground_finishes.has(finish)
		assert(aggregate, "Planter sides must keep their weather-aware stone finish")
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
	assert(not game.passenger_door.playing)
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
	assert(game.passenger_door.playing and game.passenger_door.stream == preload("res://audio/patient_pickup.wav"))
	assert(game.vehicle_model.to_local(game.passenger_door.global_position).z < -2.0)
	game.passenger_door.stop()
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
	assert(not game.passenger_door.playing)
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
	assert(game.passenger_door.playing and game.passenger_door.stream == preload("res://audio/patient_handoff.wav"))
	game.passenger_door.stop()
	game._help_at_target()
	assert(not game.passenger_door.playing)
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
	_check_service_entry(game, hospital)
	var ward := hospital.get_node("Ward glazing") as MultiMeshInstance3D
	var windows := ward.multimesh
	assert(windows.instance_count == 202 and windows.mesh is QuadMesh)
	assert(windows.mesh.material == game.ward_glass and windows.use_custom_data)
	var surrounds := (hospital.get_node("Ward window panels") as MultiMeshInstance3D).multimesh
	assert(surrounds.instance_count == 101 and surrounds.use_custom_data)
	assert(surrounds.mesh.surface_get_material(0).shader == preload("res://environment/ward_panels.gdshader"))
	var faces := surrounds.mesh.get_faces()
	assert(faces.size() == 30)
	for index in range(0, faces.size(), 3):
		assert(maxf(faces[index].z, maxf(faces[index + 1].z, faces[index + 2].z)) > 0)
	if DisplayServer.get_name() != "headless":
		_check_ward_frames(hospital, windows)
		var lit := 0
		var blinds := 0
		var elevations := [0, 0, 0, 0]
		for index in windows.instance_count:
			var pose := windows.get_instance_transform(index)
			var flags := windows.get_instance_custom_data(index)
			assert(is_zero_approx(flags.b)) # Ward panes do not use the garden reflection.
			lit += int(flags.r)
			blinds += int(flags.g)
			var normal := pose.basis.z
			var outward := pose.origin - Vector3(0, 0, -9.15)
			var axis := 0 if normal.z > .99 else 1 if normal.z < -.99 else 2 if normal.x > .99 else 3
			assert(absf(outward.dot(normal) - (9.15 if axis < 2 else 13.5) - .1805) < .001)
			elevations[axis] += 1
		assert(elevations == [54, 66, 40, 42])
		assert(lit == 34 and blinds == 30)
	var shutter := hospital.find_child("Raised ambulance shutter", true, false) as MeshInstance3D
	var roof := hospital.find_child("Ambulance intake roof", true, false) as MeshInstance3D
	var shutter_box := shutter.global_transform * shutter.get_aabb()
	var roof_box := roof.global_transform * roof.get_aabb()
	assert(absf(shutter_box.position.y - apron_bounds.end.y) < .001)
	assert(shutter_box.end.y >= roof_box.position.y and shutter_box.end.y < roof_box.end.y)
	var rails := hospital.get_node("Wall bumper rails") as MultiMeshInstance3D
	var pads := rails.multimesh
	assert(pads.instance_count == 10 and pads.mesh.get_surface_count() == 1)
	assert(pads.mesh.get_aabb().size.is_equal_approx(Vector3(.055, .15, 1.10)))
	var finish := hospital.intake_shell[0].material_override as ShaderMaterial
	assert(finish == hospital.intake_shell[1].material_override)
	assert(finish.shader == preload("res://environment/library_brick.gdshader"))
	assert(finish.get_shader_parameter("mortar_recess") > 0.0)
	for side in [-1.0, 1.0]:
		assert(game._on_foot_clear(hospital.to_global(Vector3(side * 3.50, 0, 2.92))))
		assert(not game._on_foot_clear(hospital.to_global(Vector3(side * 3.97, 0, 2.92))))
	# Only a graphical renderer reports MultiMesh transforms.
	if DisplayServer.get_name() != "headless":
		var wall := hospital.get_node("Ambulance bay side wall") as MeshInstance3D
		var guard := hospital.get_node("Intake column guard") as MeshInstance3D
		var wall_face := absf((wall.transform * wall.get_aabb()).end.x)
		var guard_start := (guard.transform * guard.get_aabb()).position.z
		for i in pads.instance_count:
			var pad := rails.transform * pads.get_instance_transform(i) * pads.mesh.get_aabb()
			var back := -pad.position.x if i < 5 else pad.end.x
			assert(absf(back - wall_face) < .001, "Seat both rows on the bay walls")
			assert(pad.position.z > 0 and pad.end.z < guard_start - .15, "Clear the column guards")
			if i % 5 != 0:
				var previous := rails.transform * pads.get_instance_transform(i - 1) * pads.mesh.get_aabb()
				assert(absf(pad.position.z - previous.end.z - .01) < .001)
	var lights := hospital.find_children("Intake luminaire housing*", "MeshInstance3D", false, false)
	assert(lights.size() == 4)
	for light: MeshInstance3D in lights:
		assert((light.global_transform * light.get_aabb()).end.z < shutter_box.position.z)
	for vertex in shutter.mesh.get_faces():
		var local := hospital.to_local(shutter.to_global(vertex))
		assert(absf(local.x) > 3.8 or local.y > 3.89, "Keep the ambulance opening clear")
	var doors := hospital.find_child("Closed inner transfer doors", true, false) as MeshInstance3D
	var signboard := hospital.get_node("Patient handover signboard") as MeshInstance3D
	var stop_mark := hospital.get_node("Ambulance stop marking") as MeshInstance3D
	var door_bounds := doors.global_transform * doors.get_aabb()
	var sign_bounds := signboard.global_transform * signboard.get_aabb()
	var stop_bounds := stop_mark.global_transform * stop_mark.get_aabb()
	assert(absf(door_bounds.position.y - apron_bounds.end.y) < .001)
	assert(absf(door_bounds.get_center().x - sign_bounds.get_center().x) < .001)
	assert(door_bounds.end.y < sign_bounds.position.y and door_bounds.end.z < stop_bounds.position.z)
	assert(not game._on_foot_clear(doors.global_position), "Handover doors must keep the ward closed")
	var lining := hospital.get_node("Public canopy lining and flashing") as Node3D
	var panels := lining.get_node("Soffit cassettes") as MultiMeshInstance3D
	var channels := lining.get_node("Soffit channels and flashing") as MultiMeshInstance3D
	assert(panels.multimesh.instance_count == 8 and channels.multimesh.instance_count == 7)
	var fascia := lining.get_node("Public entrance fascia") as MeshInstance3D
	var fascia_bounds := fascia.global_transform * fascia.get_aabb()
	var canopy := hospital.get_node("Public entrance canopy") as MeshInstance3D
	assert(absf(fascia_bounds.position.z - (canopy.global_transform * canopy.get_aabb()).end.z) < .001)
	var sign_found := false
	for label: Label3D in hospital.find_children("*", "Label3D", false, false):
		if label.text == "Harbor Town Hospital" and label.position.y < 4.0:
			assert(label.global_position.z > fascia_bounds.end.z)
			assert(absf(label.global_position.y - fascia_bounds.get_center().y) < .001)
			assert(float(label.get_meta("available_width")) < fascia_bounds.size.x)
			sign_found = true
	assert(sign_found)
	var entry := hospital.find_child("Public entrance doors", true, false) as MeshInstance3D
	var sill := hospital.get_node("Entrance threshold") as MeshInstance3D
	var transom := hospital.get_node("Entrance transom") as MeshInstance3D
	var entry_bounds := entry.global_transform * entry.get_aabb()
	assert(absf(entry_bounds.position.y - (sill.global_transform * sill.get_aabb()).end.y) < .001)
	assert(entry_bounds.end.y <= (transom.global_transform * transom.get_aabb()).position.y)
	for column in [1, 2]:
		var glass := hospital.get_node("Locked entrance glazing %d" % column) as MeshInstance3D
		assert(entry_bounds.has_point(glass.global_position))
		assert(absf(entry.global_position.z - glass.global_position.z) < .001)
	var film := hospital.get_node("Hospital glass markings") as MultiMeshInstance3D
	assert(film.multimesh.instance_count == 4 and film.multimesh.mesh.get_surface_count() == 1)
	assert(film.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	var film_bounds := film.multimesh.mesh.get_aabb()
	assert(film_bounds.size.x < 1.12 and film_bounds.size.x > 1.07, "Keep dots inside the door seals")
	# The dummy rendering server returns identity for every instance transform.
	if DisplayServer.get_name() != "headless":
		for column in 4:
			var pane := hospital.get_node("Locked entrance glazing %d" % column) as MeshInstance3D
			var face := pane.global_transform * pane.get_aabb()
			var pose := film.global_transform * film.multimesh.get_instance_transform(column)
			var pattern := pose * film_bounds
			assert(absf(pattern.get_center().x - face.get_center().x) < .001)
			assert(absf(pattern.position.z - face.end.z - .001) < .0002, "Seat film on street side")
			assert(pattern.position.y > .84 and pattern.end.y < 1.71, "Clear the lower handle mounts")
	var vestibule := hospital.get_node("Vestibule entrance mat") as Node3D
	var bench := hospital.find_child("Vestibule waiting bench", true, false) as MeshInstance3D
	var floor_mesh := hospital.get_node("Vestibule floor") as MeshInstance3D
	var trim := hospital.get_node("Vestibule timber trim") as MeshInstance3D
	var mat := vestibule as MeshInstance3D
	var seat_bounds := bench.global_transform * bench.get_aabb()
	var floor_bounds := floor_mesh.global_transform * floor_mesh.get_aabb()
	var trim_bounds := trim.global_transform * trim.get_aabb()
	var mat_bounds := mat.global_transform * mat.get_aabb()
	assert(absf(seat_bounds.position.y - floor_bounds.end.y) < .001, "Bench must rest on the floor")
	assert(seat_bounds.position.z > trim_bounds.end.z and seat_bounds.end.z < mat_bounds.position.z)
	assert(seat_bounds.position.x > floor_bounds.position.x and seat_bounds.end.x < vestibule.global_position.x)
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
	assert(not game.passenger_door.playing)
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
	game._on_vehicle_selected(game.TAXI)
	game.start_button.pressed.emit()
	game._change_seat()
	if not game.walker.visible:
		fail("Could not switch to walking before collecting the doctor car")
		return
	var doctor: Node3D = game.parked_cars[game.DOCTOR_CAR]
	var doctor_size: Vector2 = game.parked_sizes[game.DOCTOR_CAR]
	var doorway := doctor.to_global(Vector3(doctor_size.x + .65, 0, -doctor_size.y * .27))
	doorway.y = game._foot_height(doorway.x, doorway.z)
	game.walker.global_position = doorway
	game._change_seat()
	if game.walker.visible or game.vehicle_index != game.DOCTOR_CAR:
		fail("Could not board the doctor car from its hospital parking bay")
		return
	game.mouse_gas = true
	for tick in 180:
		game._drive(1.0 / 60.0)
		if game.ambulance.position.z > street_bounds.position.z + 1.0:
			break
	game.mouse_gas = false
	if game.ambulance.position.z <= street_bounds.position.z + 1.0:
		fail("The doctor's car could not reach the road from its parking bay")
		return
	game.vehicle_audio.update(game, 1.0 / 60.0)
	var doctor_motor: AudioStreamPlayer3D = game.ambulance.get_meta("motor_player")
	if not doctor_motor.playing or doctor_motor.stream != game.vehicle_audio.loop("res://audio/volvo_police_recorded_engine.wav"):
		fail("The moving doctor car should play its recorded SUV engine fallback")
		return
	game._honk()
	if not game.horn.playing or game.horn.stream.resource_path != "res://audio/horn_doctor_suv.wav":
		fail("The doctor car should play its own horn")
		return
	game.horn.stop()
	game.speed = 0.0
	game._change_seat()
	if not game.walker.visible:
		fail("Could not exit the doctor car on the street")
		return
	game._change_seat()
	if game.walker.visible or game.vehicle_index != game.DOCTOR_CAR:
		fail("Could not re-enter the doctor car on the street")
		return
	print("Doctor car boarded in its hospital bay, driven onto the street, exited and boarded again.")
	game.phone.open_button.pressed.emit()
	if not game.phone.take_job.visible:
		fail("The doctor car should offer a medical response job")
		return
	game.phone.take_job.pressed.emit()
	var response_wallet: int = game.wallet
	for stop in game.DOCTOR_RESPONSE_TASKS.size():
		var destination: Vector3 = game._mission_destination()
		var target: Vector3 = game.TARGETS[stop]
		if game.phone.current_job != game.DOCTOR_RESPONSE_TASKS[stop] \
				or game.phone.vehicle_action != game.phone.Action.INSPECT \
				or not Vector2(destination.x, destination.z).is_equal_approx(Vector2(target.x, target.z)):
			fail("Doctor stop %d mismatch: job %s, action %s, destination %s" % [stop, game.phone.current_job, game.phone.vehicle_action, game._mission_destination()])
			return
		game.ambulance.position = game._mission_destination()
		if stop == 0:
			game.ambulance.rotation.y = -PI * .5
			game.ambulance.position.z = 2.35
		game.speed = 2.0
		game._help_at_target()
		if game.mission_index != stop:
			fail("Driving past a medical stop must not complete it")
			return
		game.speed = 0.0
		if stop == 0:
			confirm_response(game)
			if game.mission_index != 0 or game.phone.current_job != game.DOCTOR_WAIT_FOR_AMBULANCE:
				fail("The doctor's first stop must request the ambulance before paying out")
				return
			game._refresh_status()
			if game.status_label.text != game.tr(game.DOCTOR_WAIT_FOR_AMBULANCE) \
					or (game.tablet_controls and game.tablet_controls.help_pad.is_visible_in_tree()):
				fail("The handover control must wait for the ambulance instead of prompting for another tap")
				return
			var waiting_position: Vector3 = game.ambulance.position
			game.queue_free()
			await process_frame
			game = preload("res://main.tscn").instantiate()
			root.add_child(game)
			resume = game.find_child("ResumeCheckpoint", true, false) as Button
			if not resume or not resume.visible:
				fail("The doctor's ambulance request was not saved")
				return
			resume.pressed.emit()
			if game.vehicle_index != game.DOCTOR_CAR or game.mission_index != 0 \
					or game.ambulance.position.distance_to(waiting_position) > 12.0 \
					or not game.doctor_ambulance_requested or game.wallet != response_wallet \
					or game.phone.current_job != game.DOCTOR_WAIT_FOR_AMBULANCE:
				fail("Doctor resume mismatch: position %s (saved %s), job %s, requested %s" % [game.ambulance.position, waiting_position, game.phone.current_job, game.doctor_ambulance_requested])
				return
			for tick in 1200:
				game._process(1.0 / 60.0)
				if game._doctor_ambulance_arrived():
					break
			if not game._doctor_ambulance_arrived() or game.phone.current_job != game.DOCTOR_AMBULANCE_ARRIVED:
				fail("Ambulance arrival mismatch: step %d, job %s, traffic %s" % [game.mission_index, game.phone.current_job, [game.doctor_ambulance_traffic.get("distance"), game.doctor_ambulance_traffic.get("speed"), game.doctor_ambulance_traffic.get("arrival_distance")]])
				return
			assert(not game.passenger_door.playing)
			# Checkpoint recovery may select the nearest safe spot if traffic occupies the saved lane.
			game.ambulance.position = game._mission_destination()
			game._refresh_status()
			if game.status_label.text != game.tr(game.DOCTOR_AMBULANCE_ARRIVED) \
					or (game.tablet_controls and not game.tablet_controls.help_pad.is_visible_in_tree()):
				fail("The handover control must be available once the ambulance arrives")
				return
		confirm_response(game)
		if game.mission_index != stop + 1 \
				or game.phone.delivery_receipts.count(game.phone.DOCTOR_RESPONSE_RECEIPTS[stop]) != 1:
			fail("Each medical stop must be recorded once")
			return
		if stop == 0:
			var response_vehicle: Node3D = game.doctor_ambulance_traffic.actor
			assert(game.passenger_door.playing and game.passenger_door.stream == preload("res://audio/patient_pickup.wav"))
			assert(game.passenger_door.get_parent() == response_vehicle)
			assert(game.doctor_ambulance_traffic.model.to_local(game.passenger_door.global_position).z < -2.0)
			var response_stop := response_vehicle.position
			for tick in 240:
				game._process(1.0 / 60.0)
				if response_vehicle.position.distance_to(response_stop) > 8.0:
					break
			var response_unit: Dictionary = game.emergency_traffic.back()
			var visible_warning: bool = (response_unit.first_lamps + response_unit.second_lamps).any(
				func(lamp: MeshInstance3D) -> bool: return lamp.visible)
			if response_vehicle.position.distance_to(response_stop) <= 8.0 or game.doctor_ambulance_traffic.emergency \
					or response_unit.traffic.actor != response_vehicle or visible_warning or response_unit.siren.playing:
				fail("The ambulance must switch off its warning lights and clear the square after handover")
				return
			var response_beam := game.doctor_ambulance_traffic.model.get_node("Traffic headlights/Dipped beam") as SpotLight3D
			game.ambulance.position = Vector3(-40.0, -.02, 2.35)
			game._update_doctor_response()
			assert(game.passenger_door.get_parent() == game.ambulance and not game.passenger_door.playing)
			if game.traffic_headlights.has(response_beam) or not game.doctor_ambulance_traffic.is_empty():
				fail("Removing the response ambulance must unregister its headlight")
				return
			await process_frame
			if is_instance_valid(response_beam):
				fail("The removed ambulance's headlight should be freed")
				return
			game.time_mode = 1
			game._update_daylight(0.0)
			if not game.traffic_headlights.all(func(beam: SpotLight3D) -> bool: return beam.visible and is_equal_approx(beam.light_energy, 2.8)):
				fail("The city's remaining traffic must still light up at night")
				return
			game.queue_free()
			await process_frame
			game = preload("res://main.tscn").instantiate()
			root.add_child(game)
			resume = game.find_child("ResumeCheckpoint", true, false) as Button
			if not resume or not resume.visible:
				fail("The doctor's first medical stop was not saved")
				return
			resume.pressed.emit()
			if game.vehicle_index != game.DOCTOR_CAR or game.mission_index != 1 \
					or game.wallet != response_wallet + 10 \
					or game.phone.current_job != game.DOCTOR_RESPONSE_TASKS[1]:
				fail("The resumed doctor car must continue with the clinic assessment")
				return
			game._help_at_target()
			if game.mission_index != 1 or game.wallet != response_wallet + 10:
				fail("The doctor's first stop must not be rewarded again after resuming")
				return
	if game.mode != "complete" or game.wallet != response_wallet + 30:
		fail("The completed medical response should pay ten coins per stop")
		return
	print("Doctor car completed its three medical stops and recorded each response.")
	game._finish_quit(false)

func confirm_response(game: Node3D) -> void:
	if not game.tablet_controls:
		game._help_at_target()
		return
	game._refresh_status()
	var pad: TouchScreenButton = game.tablet_controls.help_pad
	for pressed in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = pad.get_global_transform_with_canvas().origin
		event.pressed = pressed
		root.push_input(event, true)
		Input.flush_buffered_events()

func _check_ward_frames(hospital: Node, windows: MultiMesh) -> void:
	var frames := (hospital.get_node("Ward twin frames") as MultiMeshInstance3D).multimesh
	var trim := (hospital.get_node("Ward precast courses and fins") as MultiMeshInstance3D).multimesh
	var sills := (hospital.get_node("Cast window sills") as MultiMeshInstance3D).multimesh
	assert(frames.instance_count == 101 and frames.mesh.get_faces().size() == 52 * 3)
	var panels := (hospital.get_node("Ward window panels") as MultiMeshInstance3D).multimesh
	var west_count := Vector3i.ZERO
	var finishes := {}
	for i in panels.instance_count:
		var frame := frames.get_instance_transform(i)
		var surround := panels.get_instance_transform(i)
		var bounds := frame.affine_inverse() * surround * panels.mesh.get_aabb()
		var tint := panels.get_instance_custom_data(i)
		assert(absf(bounds.end.z + .049) < .001 and absf(bounds.position.z + .159) < .001)
		assert(bounds.position.y < -.774 and bounds.end.y > .774)
		if frame.origin.x < -6.5:
			assert(absf(bounds.size.x - 2.32) < .001 and absf(bounds.size.y - 2.43) < .001)
			assert(tint.g > tint.r and absf(tint.a - .23) < .001)
			finishes[tint] = true
			west_count[0 if frame.origin.x < -13 else (1 if frame.origin.z > 0 else 2)] += 1
		else:
			assert(absf(bounds.size.x - 1.93) < .001 and absf(tint.a - .82) < .001)
			assert(Vector3(tint.r, tint.g, tint.b).distance_to(Vector3(181, 163, 137) / 255.0) < .001)
	assert(west_count == Vector3i(21, 6, 9) and finishes.size() == 3)
	assert(trim.instance_count == 58 and sills.instance_count == 101)
	assert((hospital.get_node("Roof drain brackets") as MultiMeshInstance3D).multimesh.instance_count == 8)
	# Each opening overlaps the glass by 5 mm on all four edges.
	for point in frames.mesh.get_faces():
		if absf(point.x) < .80:
			assert(absf(absf(absf(point.x) - .385) - .35) < .0001)
			assert(absf(absf(point.y) - .68) < .0001)
	for i in frames.instance_count:
		var pose := frames.get_instance_transform(i)
		for side in [-1, 1]:
			var expected := pose * Vector3(side * .385, 0, .0265)
			var matches := 0
			for j in windows.instance_count:
				if windows.get_instance_transform(j).origin.distance_to(expected) < .001:
					matches += 1
			assert(matches == 1)
		var sill := sills.get_instance_transform(i) * sills.mesh.get_aabb()
		var opening := AABB(Vector3(13.49, 0, -5.30), Vector3(.4, 3.38, 2.12))
		assert(not sill.intersects(opening))
		assert(not (pose * frames.mesh.get_aabb()).intersects(opening))
		for j in range(12, trim.instance_count):
			assert(not sill.intersects(trim.get_instance_transform(j) * trim.mesh.get_aabb()))

func _check_service_entry(game: Node, hospital: Node3D) -> void:
	var walk := hospital.get_node("Service entrance walk") as MeshInstance3D
	var bay := hospital.get_node("Doctor car bay pavement") as MeshInstance3D
	assert(walk.is_in_group("pedestrian_only_pavement") and walk.material_override == game.quay_finish)
	var path := walk.transform * walk.get_aabb()
	var parking := bay.transform * bay.get_aabb()
	assert(path.end.is_equal_approx(Vector3(parking.position.x, parking.end.y, parking.end.z)))
	for i in 24:
		# Pass the traffic signal on the building side.
		var point := Vector3(14.55, 0, lerpf(6.1, -4.24, i / 23.0))
		assert(game._on_foot_clear(hospital.to_global(point)))
	assert(not game._on_foot_clear(hospital.to_global(Vector3(13.45, 0, -4.24))))
	var entry := hospital.get_node("Closed service entrance") as Node3D
	var bounds := {}
	for part in entry.find_children("*", "MeshInstance3D", true, false):
		bounds[str(part.name)] = hospital.global_transform.affine_inverse() * part.global_transform * part.get_aabb()
	assert(bounds.Frame.position.x <= path.position.x and bounds.Hardware.end.x > bounds.Leaves.end.x)
	assert(bounds.Hood.position.y > bounds.Frame.end.y and bounds.Hood.end.x > 14.5)
	assert(bounds.Leaves.encloses(bounds.Glass))
