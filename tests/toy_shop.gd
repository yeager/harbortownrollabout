extends SceneTree

func _initialize() -> void:
	call_deferred("verify_shop")

func check_railway(display: Node3D, table: MeshInstance3D) -> Mesh:
	var railway := display.find_child("Wooden display railway", true, false) as MeshInstance3D
	var bounds := railway.global_transform * railway.get_aabb()
	var top := table.global_transform * table.get_aabb()
	assert(absf(bounds.position.y - top.end.y) < .001, "Sleepers must rest on the tabletop")
	assert(bounds.position.x > top.position.x and bounds.end.x < top.end.x)
	assert(bounds.position.z > top.position.z and bounds.end.z < top.end.z)
	return railway.mesh

func check_bear(display: Node3D, table_height: float) -> Mesh:
	var bear := display.find_child("Cinnamon bear", true, false) as MeshInstance3D
	var bounds := bear.global_transform * bear.get_aabb()
	assert(absf(bounds.position.y - table_height) < .001, "Bear must rest on the tabletop")
	for block: MeshInstance3D in display.find_children("Painted wooden block*", "MeshInstance3D", false, false):
		assert(not bounds.intersects(block.global_transform * block.get_aabb()))
	return bear.mesh

func check_entrance(store: Node3D) -> void:
	var awning := store.find_child("Striped shop awning", true, false) as MeshInstance3D
	var canopy := awning.global_transform * awning.get_aabb()
	var roof := store.get_node("Toy shop roof") as MeshInstance3D
	var door := store.get_node("Open door glazing") as MeshInstance3D
	var glass := door.global_transform * door.get_aabb()
	assert(canopy.intersects(roof.global_transform * roof.get_aabb()))
	assert(canopy.position.y > 2.4 and canopy.position.z < glass.position.z - 1.2)
	var pull := store.get_node("Door handle") as MeshInstance3D
	var handle := pull.global_transform * pull.get_aabb()
	assert(glass.position.x - handle.end.x > .04, "Leave room to grip the handle")
	for side in [-1, 1]:
		var pin := store.get_node("Door handle mount %d" % side) as MeshInstance3D
		var mount := pin.global_transform * pin.get_aabb()
		assert(mount.intersects(glass) and mount.intersects(handle), "Attach both ends of the pull to the door")

func verify_shop() -> void:
	var scene := preload("res://main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game._start_game()
	var shop: Node3D = game.shops
	check_entrance(shop.toy_store)
	var window_mesh := check_railway(shop.toy_store, shop.toy_store.get_node("Window display top"))
	var mall: Node3D = game.shopping_center
	var mall_mesh := check_railway(mall.get_node("Wooden toy display"), mall.get_node("Toy display tabletop"))
	assert(window_mesh == mall_mesh, "Both shops must share the train mesh")
	var shop_train := shop.toy_store.find_child("Wooden display railway", true, false) as MeshInstance3D
	var mall_train := mall.find_child("Wooden display railway", true, false) as MeshInstance3D
	var bear_mesh := check_bear(shop.toy_store, shop_train.global_position.y)
	assert(check_bear(mall.get_node("Wooden toy display"), mall_train.global_position.y) == bear_mesh)
	var doorway: Vector3 = shop.storefront_entrance("Toy Harbour")
	TranslationServer.set_locale("sv")
	await process_frame
	game.map_button.pressed.emit()
	var stop: Button
	for button: Button in game.get_node("TownMap").find_children("*", "Button", true, false):
		if button.text.ends_with("Lekhamnen"):
			stop = button
			break
	if not stop:
		printerr("Lekhamnen was missing from the town map")
		quit(1)
		return
	stop.pressed.emit()
	if not game.map_goal.is_equal_approx(doorway):
		printerr("The toy shop map destination did not point to the doorway")
		quit(1)
		return
	game._change_seat()
	game.traffic_data.clear()
	var start := Vector3(doorway.x, 0, shop.FRONT_Z - 1.5)
	start.y = game._foot_height(start.x, start.z)
	game.walker.position = start
	game.walker.rotation.y = PI
	Input.action_press("ui_up")
	for frame in 100:
		game._walk(1.0 / 60.0)
	Input.action_release("ui_up")
	shop.update_customer(true, game.walker.position, true)
	var index: int = shop.TOY_SHOP
	if shop.inside != index or not shop.shop_card.visible or shop.awnings[index].visible:
		printerr("The player did not walk into the toy shop: ", game.walker.position)
		quit(1)
		return
	var nameplate: Label3D
	for label: Label3D in get_nodes_in_group("fitted_world_signs"):
		if label.text == "Toy Harbour":
			nameplate = label
			break
	if not nameplate or nameplate.atr(nameplate.text) != "Lekhamnen":
		printerr("The toy shop name did not localize to Swedish")
		quit(1)
		return
	game.wallet = 30
	for item in shop.MENUS[index].size():
		shop.purchase(index, item)
	if game.wallet != 11:
		printerr("Toy purchases did not charge the listed prices")
		quit(1)
		return
	if not carries_teddy(game):
		printerr("Buying a teddy bear did not place it in the player's hand")
		quit(1)
		return
	var teddy: Node3D = shop.toy_in_hand
	var carried := teddy.find_child("Cinnamon bear", true, false) as MeshInstance3D
	assert(carried.mesh == bear_mesh)
	var hand_bounds := teddy.transform * carried.transform * carried.get_aabb()
	assert(hand_bounds.size.y > .32 and hand_bounds.size.y < .34)
	# A palm vertex must lie inside the padded arm, even if the player rotates.
	var hand := teddy.get_parent() as MeshInstance3D
	var arm_centre := teddy.transform * Vector3(.275, .331, -.045)
	var touching := false
	for vertex in hand.mesh.get_faces():
		if vertex.distance_to(arm_centre) < .032:
			touching = true
			break
	assert(touching, "The bear must meet the hand")
	var grip_offset := teddy.transform
	var previous := teddy.global_position
	for frame in 30:
		game._animate_steps(game.walker, 6.4 / 60.0, 1.0 / 60.0)
	if teddy.global_position.distance_to(previous) < .05 or not teddy.transform.is_equal_approx(grip_offset):
		printerr("The teddy bear did not move with the animated hand")
		quit(1)
		return
	game.wallet = 100
	var palm: Node3D = teddy.get_parent()
	game.walker.position = shop.storefront_entrance("Momo & Bori")
	shop.update_customer(true, game.walker.position, true)
	for item in [2, 3, 3]:
		var old_toy: Node3D = shop.toy_in_hand
		shop.purchase(5, item)
		var current: Node3D = shop.toy_in_hand
		var expected := "MoonRabbit" if item == 3 else "RedPanda"
		if current.get_parent() != palm or current.name != expected or old_toy.get_parent() != null:
			printerr("Buying a boutique toy did not replace the previous prop on the same hand")
			quit(1)
			return
	game.walker.position = doorway
	shop.update_customer(true, game.walker.position, true)
	var products: Array = shop.MENUS[index]
	var teddy_product: String = shop.TEDDY_BEAR
	var teddy_index := products.find(teddy_product)
	var teddy_button := shop.panel.get_child(shop.first_product.get_index() + teddy_index) as Button
	var teddy_cost: int = shop.PRICES[index][teddy_index]
	game.wallet = teddy_cost
	teddy_button.pressed.emit()
	if game.wallet != 0 or game.purchases.get(teddy_product) != 2 or shop.receipt_kind != shop.ReceiptKind.PURCHASE:
		printerr("Buying the last toy with exactly enough coins failed")
		quit(1)
		return
	var paid_teddy: Node3D = shop.toy_in_hand
	for extra_press in 3:
		teddy_button.pressed.emit()
	if game.wallet != 0 or game.purchases.get(teddy_product) != 2 or shop.toy_in_hand != paid_teddy \
			or shop.receipt_kind != shop.ReceiptKind.SHORTFALL or shop.receipt_amount != teddy_cost:
		printerr("Repeated presses overspent or replaced the purchased toy")
		quit(1)
		return
	game.large_text = true
	shop.set_large_text(true)
	for locale in ["en", "sv", "de", "es", "fi", "fr", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		for missing in [1, teddy_cost]:
			game.wallet = teddy_cost - missing
			shop.purchase(index, teddy_index)
			await process_frame
			var expected := shop.tr_n("You need %d more coin.", "You need %d more coins.", missing) % missing
			var receipt: Label = shop.receipt
			if not receipt.is_visible_in_tree() or receipt.text != expected + " " + shop.tr("Complete a mission to earn coins.") \
					or receipt.get_visible_line_count() != receipt.get_line_count() \
					or (DisplayServer.get_name() != "headless" and not root.get_visible_rect().encloses(receipt.get_global_rect())):
				printerr("The large-text shortfall receipt did not fit or translate in ", locale)
				quit(1)
				return
	TranslationServer.set_locale("sv")
	game.queue_free()
	await process_frame
	game = scene.instantiate()
	root.add_child(game)
	if game.wallet != 0:
		printerr("The exact-balance purchase did not save the zero balance")
		quit(1)
		return
	for product: String in products:
		if game.purchases.get(product, 0) != (2 if product == teddy_product else 1):
			printerr("Toy purchase did not persist: ", product)
			quit(1)
			return
	if not carries_teddy(game):
		printerr("The carried teddy bear was not restored")
		quit(1)
		return
	print("Verified the toy shop, localized sign, purchases, same-frame toy replacement and carried teddy bear after reload.")
	game._finish_quit(false)

func carries_teddy(game: Node3D) -> bool:
	var toy: Node3D = game.shops.toy_in_hand
	var arm: Node3D = game.walker.get_meta("arms")[0]
	return is_instance_valid(toy) and toy.name == "TeddyBear" and toy.get_parent() == arm.get_child(1)
