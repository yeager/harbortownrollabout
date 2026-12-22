extends SceneTree
const SONG_TITLES = {"fi": "Kaksi lauttaa, yksi tervehdys", "en": "One More Shining Lap", "de": "Eine Schaufel Sonnenschein", "fr": "Le cœur de l’hiver", "nb": "En blank runde til", "sv": "Lotten och Lisen", "es": "La caravana de burbujas"}

var game
var failures: Array[String] = []
var observations: Array[Dictionary] = []

func _initialize() -> void:
	probe.call_deferred()

func check(value: bool, message: String) -> void:
	if not value:
		failures.append(message)

func settle() -> void:
	for frame in 8:
		await process_frame

func label_fits(label: Label) -> bool:
	var paragraph := TextParagraph.new()
	paragraph.width = label.size.x
	paragraph.break_flags = TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE | TextServer.BREAK_MANDATORY
	paragraph.add_string(label.atr(label.text),label.get_theme_font("font"),label.get_theme_font_size("font_size"),TranslationServer.get_locale())
	if paragraph.get_size().y > label.size.y + 1:
		return false
	for line in paragraph.get_line_count():
		if paragraph.get_line_size(line).x > label.size.x + 1:
			return false
	return true

func verify(tag: String) -> void:
	var header: Control = game.ui.get_node("DrivingHeader")
	var left: Rect2 = header.left_panel.get_global_rect()
	var right: Rect2 = header.right_panel.get_global_rect()
	var middle := root.get_visible_rect().get_center().x
	check(header is not PanelContainer,tag+": full-width backdrop remains")
	check(header.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+": center intercepts world input")
	check(left.end.x < middle-30 and right.position.x > middle+30,tag+": center is not clear")
	check(left.position.x >= 0 and right.end.x <= root.get_visible_rect().end.x+.1,tag+": horizontal overflow")
	check(left.encloses(game.driving_logo.get_global_rect()),tag+": logo outside side panel")
	check(left.encloses(game.mission_label.get_global_rect()),tag+": mission outside side panel")
	check(right.encloses(game.wallet_label.get_global_rect()),tag+": wallet outside side panel")
	check(right.encloses(game.pause_button.get_global_rect()),tag+": pause outside side panel")
	check(label_fits(game.mission_label),tag+": mission text clipped")
	check(label_fits(game.wallet_label),tag+": wallet text clipped")
	if game.song_card.visible:
		check(label_fits(game.song_title),tag+": localized song title clipped")
		check(game.song_card.get_global_rect().position.y >= right.end.y+11,tag+": song card overlaps right header")
	for action: Button in [game.light_button,game.camera_button,game.siren_button]:
		if action.visible:
			check(right.encloses(action.get_global_rect()),tag+": action outside side panel")
	check(game.phone_viewport.position.y >= left.end.y+11,tag+": phone overlaps left header")
	check(game.phone_viewport.get_global_rect().end.y <= root.get_visible_rect().end.y-11,tag+": phone scrolling area leaves viewport")
	var occupied := right.end.y + 12
	if game.song_card.visible:occupied = game.song_card.get_global_rect().end.y + 12
	for control:Button in [game.flash_button,game.horn_button,game.seat_button]:
		if control.visible:check(control.get_global_rect().position.y >= occupied-.1,tag+": action overlaps header/radio")
	observations.append({"case":tag,"viewport":str(root.get_visible_rect().size),"left":str(left),"right":str(right),"center_gap":right.position.x-left.end.x,"mission_lines":game.mission_label.get_line_count(),"wallet_lines":game.wallet_label.get_line_count()})

func probe() -> void:
	root.mode=Window.MODE_WINDOWED
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(1)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	for locale in ["sv","en","de","es","fr","fi","nb"]:
		TranslationServer.set_locale(locale)
		for size in [Vector2i(1280,800),Vector2i(1200,900),Vector2i(889,500)]:
			root.size=size
			for large in [false,true]:
				game.large_text=large
				game._apply_reading_size()
				game.free_drive=true
				game.delivery_points=999999
				game.wallet=999999
				game.happy_seconds=120
				game._refresh_ui()
				game.song_title.text=SONG_TITLES[locale]
				game.song_card.show()
				await settle()
				verify(locale+" "+str(size)+" large="+str(large))
				game.mission_label.text=game.tr(game.EXCAVATOR_GRAVEL_TASK)
				await settle()
				verify(locale+" long mission "+str(size)+" large="+str(large))
	game.phone.toggle_with_focus()
	await settle()
	check(game.phone.handset.is_visible_in_tree(),"phone did not open inside scrolling area")
	game.map_button.grab_focus()
	await settle()
	check(game.phone_viewport.get_v_scroll_bar().value>0,"large phone cannot scroll to its lower actions")
	game.phone.toggle_with_focus()
	game.happy_seconds=0
	game.large_text=false
	game._apply_reading_size()
	game._refresh_ui()
	await settle()
	var header:Control=game.ui.get_node("DrivingHeader")
	for resized in [Vector2i(1280,800),Vector2i(1280,1000),Vector2i(1280,800)]:
		root.size=resized
		await settle()
		verify("resize only "+str(resized))
	var count:int=header.layout_passes
	await settle()
	check(header.layout_passes==count,"unchanged UI keeps scheduling layout")
	var light_before:bool=game.lights_on
	game.light_button.pressed.emit()
	check(game.lights_on != light_before,"relocated lights button lost action")
	var sound_before:bool=game.sound_on
	game.siren_button.pressed.emit()
	check(game.sound_on != sound_before,"relocated sound button lost action")
	var view_before:bool=game.cockpit_view
	game.camera_button.pressed.emit()
	check(game.cockpit_view != view_before,"relocated camera button lost action")
	var center_motion:=InputEventMouseMotion.new()
	center_motion.position=Vector2(root.get_visible_rect().get_center().x,40)
	root.push_input(center_motion,true)
	await settle()
	var hovered:=root.gui_get_hovered_control()
	check(hovered==null or (hovered!=header and not header.is_ancestor_of(hovered)),"header intercepts mouse in clear center")
	for pressed in [true,false]:
		var click:=InputEventMouseButton.new()
		click.position=game.pause_button.get_global_rect().get_center()
		click.button_index=MOUSE_BUTTON_LEFT
		click.pressed=pressed
		root.push_input(click,true)
	await settle()
	check(game.paused,"relocated pause button did not pause")
	game.start_button.pressed.emit()
	check(not game.paused,"resume did not restore gameplay")
	game.mode="menu"
	game._refresh_ui()
	check(not header.visible,"header remains over main menu")
	game.mode="playing"
	game._refresh_ui()
	check(header.visible,"header did not return to gameplay")
	await settle()
	var file:=FileAccess.open("user://driving-header-layout.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"observations":observations,"failures":failures},"  "))
	file.close()
	for failure in failures:printerr(failure)
	print("DRIVING_HEADER_LAYOUT observations=",observations.size()," failures=",failures.size())
	game._finish_quit(false,int(not failures.is_empty()))
