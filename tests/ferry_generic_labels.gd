extends SceneTree
## Generic vehicle presentation must not rename saved quests, stories or audio keys.
const WALK_HINT := "Walk around the ferry. Use the open gate to board or step ashore."
const LEGACY_RETURN := "Bring the umbrella to the passenger in the yellow jacket at Lotten’s landing."
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	seed(74)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false);game.set_physics_process(false)
	assert(game.UMBRELLA_RETURN==LEGACY_RETURN)
	assert(game.phone.FOOT_RECEIPTS[6]==LEGACY_RETURN)
	assert(game.phone.restore_receipt_key(LEGACY_RETURN)==LEGACY_RETURN)
	for locale in ["en","sv","de","es","fi","fr","nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		for key in ["Board ferry · F","Ferry in %d s","On board the ferry",WALK_HINT]:
			assert(locale=="en" or TranslationServer.translate(key)!=key,"Missing ferry translation: "+locale+" / "+key)
		game.ferry_walk.reset(game);game.ferry_passenger=false
		game.walker.show();game.ambulance.hide();game.mode="playing";game.paused=false
		game.wave_time=1.0;game.ferry_delay=0.0;game._update_moorings(0.0);game._update_moorings(.6)
		var south:float=game.FERRY_LANDINGS[0]
		game.walker.position=Vector3(64.9,game._foot_height(64.9,south),south)
		game._update_entry_button()
		assert(not game.seat_button.disabled)
		assert(game.seat_button.atr(game.seat_button.text).begins_with(game.tr("Board ferry · F")),"Boarding still uses the vessel name")
		game.ferry_display_second=-999;game._update_ferry_displays()
		var expected:String=game.tr("Ferry in %d s")%game._ferry_wait_seconds(1)
		assert(game.ferry_displays[2].text==expected and game.ferry_displays[3].text==expected)
		var north:float=game.FERRY_LANDINGS[1]
		game.walker.position=Vector3(64.9,game._foot_height(64.9,north),north)
		game._update_entry_button()
		assert(game.seat_button.atr(game.seat_button.text)==expected,"Waiting caption still uses the vessel name")
		game.walker.position=Vector3(64.9,game._foot_height(64.9,south),south)
		game._change_seat()
		assert(game.ferry_passenger,"Fixture did not actually board through the normal ferry action")
		game._refresh_ui()
		assert(game.mission_label.atr(game.mission_label.text)==game.tr("On board the ferry"))
		assert(game.driving_hints.text.contains(game.tr(WALK_HINT)))
		print("FERRY_GENERIC_LOCALE ",locale)
	game._finish_quit(false)
