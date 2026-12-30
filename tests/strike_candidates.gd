extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	check_cell_boundaries(game)
	var signals = game.street_signals
	var areas: Array[AABB] = []
	for mast: Dictionary in signals.breakable_masts.slice(0, 40):
		var center: Vector3 = mast.bounds.get_center()
		for step in range(10):
			areas.append(AABB(center + Vector3(step * .12 - 3, -4, -10), Vector3(6, 8, 20)))
	assert(not areas.is_empty())
	var scratch: Array[AABB] = [AABB(Vector3.ZERO, Vector3.ONE)]
	for area in areas:
		var expected: Array[AABB] = []
		for item: Dictionary in signals.breakable_masts + signals.breakable_furniture:
			if not item.get("broken", false):
				for support: AABB in item.get("supports", [item.bounds]):
					if area.intersects(support):
						expected.append(support)
		assert(signals.standing_supports_near(area) == expected)
		var result: Array[AABB] = signals.standing_supports_near(area, scratch)
		assert(is_same(result, scratch) and scratch == expected)
	var area := areas[0]
	var before: Array = signals.standing_supports_near(area)
	var extra := {"bounds": area}
	signals.breakable_masts.append(extra)
	assert(signals.standing_supports_near(area).size() == before.size() + 1)
	extra.broken = true
	assert(signals.standing_supports_near(area, scratch) == before)
	assert(not is_same(before, scratch))
	assert(signals.standing_supports_near(area) == before)
	signals.breakable_masts.pop_back()
	assert(signals.standing_supports_near(area) == before)
	for cached in [false, true, true, false]:
		var start := Time.get_ticks_usec()
		var total := 0
		for repeat in range(10):
			for query in areas:
				if cached:
					total += signals._strike_slots(query).size()
				else:
					var rect := Rect2(query.position.x, query.position.z, query.size.x, query.size.z)
					var count: int = signals.strike_fixtures.size()
					total += game._obstacle_slots_in_area(rect, signals.strike_grid, count, count).size()
		print("cached=", cached, " us=", Time.get_ticks_usec() - start, " candidates=", total)
	for indexed in [false, true, true, false]:
		var start := Time.get_ticks_usec()
		var total := 0
		for repeat in range(10):
			for query in areas:
				if indexed:
					total += signals.standing_supports_near(query).size()
				else:
					total += original_supports(signals, query).size()
		print("indexed=", indexed, " us=", Time.get_ticks_usec() - start, " supports=", total)
	quit()

func original_supports(signals: Node3D, area: AABB) -> Array[AABB]:
	var supports: Array[AABB] = []
	for index: int in signals._strike_slots(area):
		var fixture: Dictionary = signals.strike_fixtures[index]
		if fixture.get("broken", false):
			continue
		for support: AABB in fixture.get("supports", [fixture.bounds]):
			if area.intersects(support):
				supports.append(support)
	return supports

func check_cell_boundaries(game) -> void:
	var size: float = game.SURFACE_GRID_SIZE
	for cell in range(-32,33):
		for epsilon in [-.0001, 0.0, .0001]:
			var corner := Vector3(cell*size + epsilon, 1, -cell*size - epsilon)
			for extent in [Vector3.ZERO, Vector3(size,2,size), Vector3(6,8,20)]:
				var bounds := AABB(corner,extent)
				for margin in [0.0, .2, 1.5]:
					var expanded := bounds.grow(margin)
					var low: Vector2i = game._walking_obstacle_cell(expanded.position)
					var high: Vector2i = game._walking_obstacle_cell(expanded.end)
					var expected := Rect2i(low, high - low + Vector2i.ONE)
					assert(game.SurfaceGrid.cells(bounds, margin) == expected)
