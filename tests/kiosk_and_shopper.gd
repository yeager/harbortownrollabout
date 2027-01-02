extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var sign_shop = game.shops
	_check_cafe_tray(sign_shop)
	_check_kiosk_awning(sign_shop)
	_check_grill_display(sign_shop)
	for shop in [0, 1, 4]:
		var display: MultiMeshInstance3D = sign_shop.get_node("Display tins %d" % shop)
		var tins := display.multimesh
		var finish := display.material_override as ShaderMaterial
		assert(finish.shader == preload("res://environment/shop_tin.gdshader"))
		assert(finish.get_shader_parameter("print_wrap") == preload("res://art/surfaces/tin_print.svg"))
		var offset: float = finish.get_shader_parameter("motif_offset")
		assert(is_equal_approx(offset * 3.0, {0: -1.0, 1: 0.0, 4: 1.0}[shop]))
		assert(tins.instance_count == 16 and tins.mesh == sign_shop.tin_mesh)
		assert(tins.mesh.get_surface_count() == 1 and tins.use_colors)
		var surface := tins.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = surface[Mesh.ARRAY_TEX_UV]
		# The label meets both metal edges without a gap or shared texture coordinates.
		for j in 17:
			for ring in [4, 6]:
				var k: int = ring * 17 + j
				assert(vertices[k] == vertices[k - 17])
				assert((uv[k].y < 0.) != (uv[k - 17].y < 0.))
			var lip := vertices[8 * 17 + j]
			assert(is_equal_approx(Vector2(lip.x, lip.z).length(), .127))
			assert(is_equal_approx(vertices[12 * 17 + j].y - vertices[15 * 17 + j].y, .005))
		# The dummy renderer returns identity for every MultiMesh transform.
		if DisplayServer.get_name() == "headless":
			continue
		for i in tins.instance_count:
			var body := tins.get_instance_transform(i) * tins.mesh.get_aabb()
			assert(is_equal_approx(body.position.y, 1.595 if i < 8 else 2.225))
			assert(is_equal_approx(body.size.y, .30))
			if i < 8:
				assert(tins.get_instance_color(i) != tins.get_instance_color(i + 8))
	for interval in [2.9,.8]:
		sign_shop.advance_grill_sign(interval)
		if sign_shop.grill_neon_light.visible != (interval < 1):
			printerr("Roof sign light out of sync with tubes")
			quit(1)
			return
		if sign_shop.grill_neon_finishes.size() != 3:
			quit(1)
			return
		for finish in sign_shop.grill_neon_finishes:
			if finish.emission_enabled != (interval < 1):
				printerr("Neon korv failed its blink cycle")
				quit(1)
				return
	sign_shop.advance_grill_sign(2.8)
	sign_shop.advance_grill_sign(0.0, true)
	if not sign_shop.grill_neon_light.visible or not is_zero_approx(sign_shop.grill_neon_phase):
		printerr("Calm mode did not relight and reset the neon sign")
		quit(1)
		return
	sign_shop.advance_grill_sign(12.0, true)
	for finish in sign_shop.grill_neon_finishes:
		if not finish.emission_enabled:
			printerr("The grill sign blinked during calm mode")
			quit(1)
			return
	sign_shop.advance_grill_sign(2.9)
	if sign_shop.grill_neon_light.visible:
		printerr("The grill sign did not resume blinking after calm mode")
		quit(1)
		return
	game.vehicle_selector.get_child(game.SHOPPER).pressed.emit()
	game.start_button.pressed.emit()
	var hinge = game.vehicle_model.find_child("EntryHinge",true,false)
	# Inspect both ends of each imported rod throughout a complete wet sweep.
	var parked_arm: Transform3D = game.shopper_wiper_parts[0].transform
	game.weather.intensity = Vector2(1,0)
	for frame in 120:
		game._advance_wipers(TAU/5.4/120)
		for part: MeshInstance3D in game.shopper_wiper_parts:
			var bounds := part.get_aabb()
			for y: float in [bounds.position.y,bounds.end.y]:
				var point: Vector3 = hinge.transform * part.transform * Vector3(0,y,0)
				var t := (point.y-.916)/.603
				var u := point.x/(.418-.026*t)
				t += .018*u*u/.603
				if absf(u)>1.001 or t < -.001 or t > 1.001 or absf(point.z-(.448-.33*t-.09*u*u))>.003:
					printerr("Wiper leaves the windscreen: ",point)
					quit(1)
					return
		if frame == 59 and parked_arm.origin.distance_to(game.shopper_wiper_parts[0].position)<.08:
			printerr("Wiper failed to sweep")
			quit(1)
			return
	game.weather.intensity = Vector2.ZERO
	game._advance_wipers(4)
	if not parked_arm.is_equal_approx(game.shopper_wiper_parts[0].transform):
		printerr("Wiper failed to park")
		quit(1)
		return
	game._change_seat()
	await create_timer(.28).timeout
	if not game.shopper_boarding or absf(hinge.rotation.x)<.01 or absf(hinge.rotation.z)<.01:
		printerr("Entry shell did not swing diagonally")
		quit(1)
		return
	var recover := InputEventKey.new()
	recover.keycode = KEY_R
	recover.pressed = true
	var parked = game.parked_cars[game.SHOPPER]
	var original_pose: Transform3D = parked.transform
	game._unhandled_key_input(recover)
	while game.shopper_boarding: await process_frame
	if not game.walker.visible or parked.transform != original_pose or game.message != "Back in a safe place." or not game._on_foot_clear(game.walker.position):
		printerr("Recovery during exit must place the walker safely and leave the trike parked")
		quit(1)
		return
	game.walker.position = parked.to_global(game.parked_door_offset)
	game.message = ""
	game._change_seat()
	game._unhandled_key_input(recover)
	while game.shopper_boarding: await process_frame
	if game.walker.visible or game.message != "Back in a safe place." or not is_zero_approx(game.speed):
		printerr("Shopping trike entry failed")
		quit(1)
		return
	await game._change_seat()
	game.find_child("LargeText", true, false).button_pressed = true
	var shops = game.shops
	game.walker.position = Vector3(shops.storefront_x(6),0,41.7)
	shops.update_customer(true,game.walker.position,true)
	if shops.first_product.get_theme_font_size("font_size") != 22 or shops.balance.get_theme_font_size("font_size") != 22:
		printerr("Large text did not reach the shop balance and purchase buttons")
		quit(1)
		return
	const CURRENCIES := {"sv":"mynt","de":"Münzen","es":"monedas","fi":"kolikkoa","fr":"pièces","nb":"mynter","en":"coins"}
	for locale: String in CURRENCIES.keys():
		TranslationServer.set_locale(locale)
		await process_frame
		for i in 4:
			var coins: int = shops.PRICES[6][i]
			var expected := "%d %s" % [coins,CURRENCIES[locale]]
			var dish: String = shops.MENUS[6][i]
			var recipe: String = shops.GRILL_TOPPINGS[i]
			var button: Button = shops.panel.get_child(shops.first_product.get_index()+i)
			if button.icon == null or shops.snack_buttons[dish].icon != button.icon:
				printerr("Dish picture differs between buying and eating ", dish)
				quit(1)
				return
			if not button.text.contains(game.tr(dish)) or not button.text.ends_with(game.tr(recipe)) or not button.text.contains(expected):
				printerr("Menu did not update for ",locale," / ",dish,": ",button.text)
				quit(1)
				return
			if locale != "en" and game.tr(recipe) == recipe:
				printerr("Untranslated recipe for ",locale," / ",dish)
				quit(1)
				return
			if shops.grill_price_signs[i].text != expected:
				printerr("Incorrect hot dog board price: ",shops.grill_price_signs[i].text)
				quit(1)
				return
	game.wallet = 26
	game.purchases.clear()
	for i in 4:
		shops.purchase(6,i)
		assert(shops.till_sound.playing and shops.till_sound.stream == shops.TILL)
		if not shops.serving_dish.is_visible_in_tree() or shops.serving_dish.region_rect.position.x != i*64:
			printerr("Cook is holding the wrong dish")
			quit(1)
			return
		if game.purchases.get(shops.MENUS[6][i]) != 1:
			printerr("Kitchen order failed")
			quit(1)
			return
	if game.wallet != 0:
		quit(1)
		return
	await create_timer(1.85).timeout
	shops.till_sound.stop()
	game.paused = true
	shops.purchase(6,0)
	assert(not shops.till_sound.playing)
	game.paused = false
	shops.purchase(6,0)
	assert(shops.till_sound.playing and shops.till_sound.stream == shops.SHORTFALL)
	if shops.serving_dish.visible or not is_zero_approx(shops.serving_arm.rotation.x):
		printerr("Failed purchase triggered a handover")
		quit(1)
		return
	if game.purchases["Hot dog"] != 1:
		quit(1)
		return
	for product in shops.MENUS[6]:
		var eat: Button = shops.snack_buttons[product]
		if product == shops.MENUS[6][0]:
			eat.grab_focus()
		if not eat.has_focus():
			printerr("Keyboard focus skipped ", product)
			quit(1)
			return
		for pressed in [true, false]:
			var enter := InputEventKey.new()
			enter.keycode = KEY_ENTER
			enter.pressed = pressed
			root.push_input(enter)
		if game.purchases[product] != 0 or eat.visible or game.wallet != 0 or game.happy_seconds <= 0:
			printerr("Failed to eat one serving of ",product)
			quit(1)
			return
	if not shops.first_product.has_focus():
		printerr("Keyboard focus lost after the final serving")
		quit(1)
		return
	print("Enter consumed all four meals and focus returned to the menu.")
	print("Diagonal shopper exit and re-entry, kiosk hatch, four purchases and insufficient funds passed.")
	for shop in [2, 3]:
		game.walker.position = Vector3(shops.storefront_x(shop), 0, 44)
		shops.update_customer(true, game.walker.position, true)
		for i in shops.MENUS[shop].size():
			var product: String = shops.MENUS[shop][i]
			game.wallet = shops.PRICES[shop][i]
			var buy: Button = shops.panel.get_child(shops.first_product.get_index()+i)
			buy.pressed.emit()
			var price: int = shops.PRICES[shop][i]
			var expected_receipt: String = shops.tr_n("%s · Paid %d coin. Thank you!", "%s · Paid %d coins. Thank you!", price) % [shops.tr(product), price]
			if not shops.receipt.is_visible_in_tree() or not shops.receipt.text.begins_with(expected_receipt):
				printerr("Receipt did not show the purchased item and price for ", product)
				quit(1)
				return
			var eat: Button = shops.snack_buttons[product]
			if not eat.is_visible_in_tree() or buy.icon == null or eat.icon != buy.icon:
				printerr("Missing matching snack button for ", product)
				quit(1)
				return
			eat.pressed.emit()
			assert(shops.till_sound.playing)
			if product in ["Cloud cone", "Penguin pop", "Lunar sundae"]:
				assert(shops.till_sound.stream == shops.SCOOP)
			elif product in ["Dill disco popcorn", "Dragon curls", "Chocolate puddles", "Popcorn Party"]:
				assert(shops.till_sound.stream == shops.CRUNCH)
			else:
				assert(shops.till_sound.stream == shops.BITE)
			shops.till_sound.stop()
			shops.eat_snack(product)
			assert(not shops.till_sound.playing)
			if eat.visible or game.purchases[product] != 0 or game.wallet != 0:
				printerr("Failed to consume purchased ", product)
				quit(1)
				return
		if shop == 2:
			game.wallet = shops.PRICES[2][0]
			shops.first_product.pressed.emit()
	print("Bought and ate every pizza and sweet through the shop buttons.")
	game._process(0)
	var saved_position: Vector3 = game.walker.position
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	game._process(0)
	shops = game.shops
	if shops.order_recipe != 1 or shops.order_slip.texture.region.position.x != 64:
		printerr("The next pizza order and its picture must survive a restart")
		quit(1)
		return
	if shops.inside != 3 or not shops.first_product.has_focus() or not game.walker.position.is_equal_approx(saved_position):
		printerr("Sweet shop resume: ", shops.inside, " focus ", shops.first_product.has_focus(), " position ",game.walker.position," expected ",saved_position," checkpoint ",game.road_checkpoint)
		quit(1)
		return
	game.walker.position = Vector3(shops.storefront_x(3), 0, shops.FRONT_Z - 1)
	game._process(0)
	game.walker.position = game.parked_cars[game.SHOPPER].to_global(game.parked_door_offset)
	await game._change_seat()
	if shops.shop_card.visible or game.walker.visible or game.vehicle_index != game.SHOPPER:
		printerr("Could not return to the parked trike after reopening the shop")
		quit(1)
		return
	print("Resumed at the sweet counter and re-entered the parked trike.")
	game._finish_quit()

func _check_cafe_tray(shops: Node3D) -> void:
	var tray := shops.get_node("Bakery tray") as Node3D
	var pan := tray.find_child("Tray", true, false) as MeshInstance3D
	var counter := shops.get_node("Worktop") as MeshInstance3D
	var top := counter.position.y + counter.get_aabb().end.y
	assert(is_equal_approx(tray.position.y + pan.get_aabb().position.y, top))
	assert(pan.get_aabb().size.is_equal_approx(Vector3(.332, .020, .234)))
	var floor_vertices := 0
	for vertex in pan.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if absf(vertex.y - .002) < .00001:
			floor_vertices += 1
	assert(floor_vertices >= 4)
	var close := shops.get_node("Cinnamon rolls") as MultiMeshInstance3D
	var far := shops.get_node("Distant cinnamon rolls") as MultiMeshInstance3D
	assert(close.get_node(close.visibility_parent) == far)
	assert(far.visibility_range_begin == 4.0 and far.visibility_range_begin_margin == .5)
	for batch in [close, far]:
		var rolls: MultiMesh = batch.multimesh
		assert(rolls.instance_count == 6 and rolls.mesh.get_surface_count() == 1)
		var data := rolls.mesh.surface_get_arrays(0)
		var triangles: int = data[Mesh.ARRAY_INDEX].size() / 3
		assert(triangles <= (1700 if batch == close else 120))
		var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var colors: PackedColorArray = data[Mesh.ARRAY_COLOR]
		assert(colors.size() == vertices.size())
		for i in 6:
			var pose: Transform3D = shops.bun_transform(i)
			# The dummy renderer does not store individual MultiMesh transforms.
			if DisplayServer.get_name() != "headless":
				assert(pose.is_equal_approx(rolls.get_instance_transform(i)))
			for j in i:
				assert(pose.origin.distance_to(shops.bun_transform(j).origin) > .094)
			var bottom := INF
			for vertex in vertices:
				var p: Vector3 = batch.position - tray.position + pose * vertex
				assert(absf(p.x) < .161 and absf(p.z) < .112)
				bottom = minf(bottom, p.y)
			assert(is_equal_approx(bottom, .002))

func _check_kiosk_awning(shops: Node3D) -> void:
	var canvas := shops.get_node("Kiosk striped canvas") as MeshInstance3D
	var frame := shops.get_node("Kiosk awning frame/Frame") as MeshInstance3D
	var distant := shops.get_node("Distant kiosk canvas") as MeshInstance3D
	assert(canvas.get_node(canvas.visibility_parent) == distant and frame.get_node(frame.visibility_parent) == distant)
	assert(distant.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() == 75 * 3)
	assert(distant.get_aabb().is_equal_approx(canvas.get_aabb()))
	assert(distant.global_transform.is_equal_approx(canvas.global_transform))
	assert(canvas.global_transform.is_equal_approx(frame.global_transform))
	assert(canvas.mesh.get_surface_count() == 1 and frame.mesh.get_surface_count() == 1)
	var fabric := canvas.mesh.surface_get_material(0) as StandardMaterial3D
	assert(fabric.albedo_texture == preload("res://art/surfaces/weave.png"))
	assert(fabric.cull_mode == BaseMaterial3D.CULL_DISABLED)
	assert(canvas.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED)
	var data := canvas.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var colors: PackedColorArray = data[Mesh.ARRAY_COLOR]
	var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	assert(indices.size() <= 450 * 3 and points.size() == colors.size())
	var stripes := {}
	var scallops := {}
	for i in points.size():
		var p := points[i]
		if is_equal_approx(p.z, -.36):
			# Rear edge lies just inside the fascia. Both ends of each stripe meet it.
			var seam := roundi((p.x + 3.9) / .52)
			assert(absf(p.x - (seam * .52 - 3.9)) < .0001)
			var key := Vector2i(seam, int(colors[i].g > .7))
			stripes[key] = true
		if p.y < 2.29:
			scallops[roundi((p.x + 3.64) / .52)] = true
	for stripe in 15:
		assert(stripes.has(Vector2i(stripe, stripe % 2)))
		assert(stripes.has(Vector2i(stripe + 1, stripe % 2)))
		assert(scallops.has(stripe))
	for i in range(0, indices.size(), 3):
		var a := points[indices[i]]
		var b := points[indices[i + 1]]
		var c := points[indices[i + 2]]
		assert((b - a).cross(c - a).length() > .00001)
	var mounts := frame.get_aabb()
	assert(mounts.end.z > 0 and mounts.size.x > 8.3)
	assert(absf(mounts.end.y - 2.497) < .001)
	assert(absf(mounts.position.z - canvas.get_aabb().position.z) < .002)
	assert(canvas.get_aabb().position.y > 2.28)
	var found := false
	for plate: Node3D in get_nodes_in_group("town_addresses"):
		if plate.get_meta("frontage") == Vector2(canvas.position.x, 35):
			assert(plate.get_meta("street") == "Station Avenue")
			assert(plate.position.is_equal_approx(canvas.position + Vector3(-1.75, 1.86, -.096)))
			found = true
	assert(found)

func _check_grill_display(shops: Node3D) -> void:
	var rolls := (shops.get_node("Grill rolls") as MultiMeshInstance3D).multimesh
	var rollers := (shops.get_node("Grill rollers") as MultiMeshInstance3D).multimesh
	var sausages := (shops.get_node("Grill sausages") as MultiMeshInstance3D).multimesh
	var tray := shops.get_node("Bread tray") as MeshInstance3D
	var paper := shops.get_node("Folded paper tray") as MeshInstance3D
	var bread := shops.get_node("Split roll") as MeshInstance3D
	var sauce := shops.get_node("Grill mustard/Mustard") as MeshInstance3D
	assert(rolls.instance_count == 3 and rollers.instance_count == 6 and sausages.instance_count == 6)
	var poses: Dictionary = shops.grill_poses(shops.grill_counter().x)
	# The dummy renderer returns identity for every MultiMesh transform.
	if DisplayServer.get_name() != "headless":
		for batch: MultiMesh in [rolls,rollers,sausages]:
			var expected: Array = poses.rolls if batch == rolls else (poses.rollers if batch == rollers else poses.sausages)
			for i in batch.instance_count:
				assert(batch.get_instance_transform(i).is_equal_approx(expected[i]))
	var tray_box := tray.transform * tray.get_aabb()
	for i in 3:
		var roll: AABB = poses.rolls[i] * rolls.mesh.get_aabb()
		assert(is_equal_approx(roll.position.y,tray_box.end.y))
		assert(roll.position.x > tray_box.position.x and roll.end.x < tray_box.end.x)
		assert(roll.position.z > tray_box.position.z and roll.end.z < tray_box.end.z)
	var frank := sausages.mesh as CapsuleMesh
	var roller := rollers.mesh as CylinderMesh
	for i in 5:
		var center: Vector3 = poses.sausages[i].origin
		for row in [i,i+1]:
			var offset: Vector3 = center - poses.rollers[row].origin
			assert(absf(Vector2(offset.y,offset.z).length() - frank.radius - roller.top_radius) < .0002)
	var filling: Transform3D = poses.sausages[5]
	assert(absf(filling.basis.y.x) > .9999)
	assert(is_equal_approx((bread.transform * bread.get_aabb()).position.y,(paper.transform * paper.get_aabb()).end.y))
	var triangles := bread.mesh.get_faces()
	assert(triangles.size() == 444 * 3 and rolls.mesh.get_faces().size() == 236 * 3)
	# Sample each bread face against the capsule axis, including the rounded ends.
	var closest := INF
	var half_axis := frank.height * .5 - frank.radius
	for i in range(0,triangles.size(),3):
		var a := triangles[i]
		var b := triangles[i+1]
		var c := triangles[i+2]
		assert((b-a).cross(c-a).length() > .000001)
		var center := filling.origin - bread.position
		for u in 13:
			for v in 13-u:
				var point := a + (b-a) * (u/12.) + (c-a) * (v/12.) - center
				var axis := Vector3(clampf(point.x,-half_axis,half_axis),0,0)
				closest = minf(closest,point.distance_to(axis))
	assert(closest >= frank.radius - .0001 and closest < frank.radius + .0015,str(closest))
	var sauce_box := bread.global_transform.affine_inverse() * sauce.global_transform * sauce.get_aabb()
	assert(sauce_box.size.x > .24 and sauce_box.size.z < .04)
	assert(sauce_box.end.y > .125 and sauce_box.end.y < .131)
	var cook := shops.get_node("Grill cook") as Node3D
	var worktop := shops.get_node("Kitchen prep counter") as MeshInstance3D
	var kitchen := worktop.transform * worktop.get_aabb()
	assert(cook.position.z > kitchen.end.z + .30 and cook.position.z < 45)
	assert(is_equal_approx(kitchen.end.y,tray_box.position.y))
