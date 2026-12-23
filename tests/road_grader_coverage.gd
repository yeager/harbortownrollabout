extends SceneTree
const Coverage := preload("res://environment/road_grader_coverage.gd")

func _initialize() -> void:
	var result := Coverage.new()
	assert(result.fraction(false) == 0.0 and result.fraction(true) == 0.0)
	assert(result.stamp(Vector2(-14, -5), Vector2(-14, -2.3), Vector2(4, -5), Vector2(4, -2.3), false) == 0)
	_fill_half(result, -15.0, 0.0, false)
	assert(result.fraction(false, 0) > .95 and result.fraction(false, 1) == 0.0)
	assert(not result.complete(false))
	_fill_half(result, 0.0, 15.0, false)
	assert(result.complete(false) and not result.complete(true))
	_fill_half(result, -15.0, 0.0, true)
	assert(not result.complete(true))
	_fill_half(result, 0.0, 15.0, true)
	assert(result.complete(true))
	var saved := result.checkpoint()
	var restored := Coverage.new()
	assert(restored.restore(saved))
	assert(restored.earth_count == result.earth_count and restored.snow_count == result.snow_count)
	assert(not restored.restore({"version": 1, "earth": "AA==", "snow": "AA=="}))
	print("Road grader coverage: PASS")
	quit()

func _fill_half(result, start: float, finish: float, winter: bool) -> void:
	for lane in 5:
		var z := -5.0 + lane * 2.5
		for step in int((finish - start) / .5):
			var x := start + step * .5
			result.stamp(Vector2(x, z - 1.35), Vector2(x, z + 1.35),
				Vector2(x + .5, z - 1.35), Vector2(x + .5, z + 1.35), winter)
