extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var district = load("res://environment/sickla_udde.tscn").instantiate()
	root.add_child(district)
	district.show_cart()
	await physics_frame
	await physics_frame
	var cart = district.cart
	assert(cart.tyres.size() == 4 and cart.grips.size() == 2)
	var dt := 1.0 / Engine.physics_ticks_per_second
	var initial: Vector2 = cart.body.position
	var front: Vector2 = cart.FORWARD.normalized()
	# Looking around and turning the wheel must still work while parked.
	var view: Basis = district.camera.basis
	district._rotate_camera(Vector2(50, -20), false)
	await physics_frame
	await physics_frame
	assert(district.camera.basis != view and cart.body.position == initial)
	for i in 24:
		cart.drive(0, 1, dt)
	assert(cart.body.position == initial and cart.wheel.basis.x.y < 0)
	for i in 24:
		cart.drive(0, 0, dt)
	assert(is_zero_approx(cart.wheel.basis.x.y) and not cart.motor.playing)
	for i in 60:
		cart.drive(1, 0, dt)
	assert((cart.body.position - initial).dot(front) > 1)
	assert(cart.motor.playing)
	district.show_cart()
	assert(cart.body.velocity == Vector2.ZERO and not cart.motor.playing)
	for i in 60:
		cart.drive(1, 0, dt)
	for i in 140:
		cart.drive(-1, 0, dt)
	assert(cart.speed < 0 and cart.speed >= -1.65)
	assert((cart.body.position - initial).dot(front) < 0)
	for turn in [-1, 1]:
		cart.reset()
		for i in 25:
			cart.drive(1, turn, dt)
		assert(signf(cart.heading - cart.FORWARD.angle() - PI * .5) == turn)
		assert(signf(cart.wheel.basis.x.y) == -turn)
		for tyre in cart.tyres:
			if tyre.position.z < 0:
				assert(signf(tyre.basis.x.z) == turn)
			else:
				assert(is_zero_approx(tyre.basis.x.z))
		for i in 2:
			var grip: Vector3 = cart.grips[i].global_position
			assert(cart.hands[i].to_global(Vector3(-.024, -.027, 0)).distance_to(grip) < .001)
	cart.reset()
	var west := false
	var north := false
	var touches := 0
	var peak := 0.0
	for i in 72 * Engine.physics_ticks_per_second:
		cart.drive(1, 0, dt)
		assert(cart.speed >= 0 and cart.speed <= 5.5)
		if cart.body.get_slide_collision_count():
			touches += 1
			peak = maxf(peak, absf(cart.wheel.basis.x.y))
			for tyre in cart.tyres:
				if tyre.position.z < 0:
					assert(signf(tyre.basis.x.z) == -signf(cart.wheel.basis.x.y))
				else:
					assert(is_zero_approx(tyre.basis.x.z))
			for hand in 2:
				var grip: Vector3 = cart.grips[hand].global_position
				assert(cart.hands[hand].to_global(Vector3(-.024, -.027, 0)).distance_to(grip) < .001)
		west = west or cart.body.position.x < -40
		north = north or cart.body.position.y < -122
	print("Kanalgata bend ", cart.body.position, " contacts ", touches)
	assert(west and north and touches > 0 and cart.body.position.x > 165)
	assert(peak > .1 and cart.steer == 0)
	for i in 60:
		cart.drive(0, 0, dt)
	assert(is_zero_approx(cart.wheel.basis.x.y))
	district.show_on_foot()
	assert(not cart.visible and not cart.motor.playing)
	district.show_cart()
	assert(cart.visible and cart.body.position == initial and cart.speed == 0)
	district.show_overview()
	assert(not cart.visible and not district.is_physics_processing())
	await create_timer(.45, true, false, true).timeout
	print("Sickla Udde cart checks passed.")
	quit()
