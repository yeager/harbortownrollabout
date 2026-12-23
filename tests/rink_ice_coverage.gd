extends SceneTree

const Coverage := preload("res://environment/rink_ice_coverage.gd")
var failures := PackedStringArray()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _initialize() -> void:
	var ice := Coverage.new()
	check(ice.eligible_count > 27000 and ice.eligible_count < 28000, "Rounded corners bound the available ice")
	check(ice.contains_point(Vector2.ZERO), "Centre is inside")
	check(not ice.contains_point(Vector2(30, 15)), "Outside rounded corner is excluded")
	check(ice.contains_point(Vector2(29, 0), .8), "Side clearance is accepted")
	check(not ice.contains_point(Vector2(29, 0), 1.1), "Side clearance is enforced")
	check(not ice.contains_point(Vector2(INF, 0)), "Nonfinite positions are rejected")
	var empty := ice.checkpoint()
	check(ice.fraction() == 0.0, "New rink is unprepared")
	var changed := ice.stamp(Vector2(-5, 0), Vector2(5, 0), 1.956)
	check(changed > 300 and changed < 400, "One conditioner pass has a plausible area")
	check(ice.covered_count == changed, "Only new coverage is counted")
	var revision := ice.revision
	check(ice.stamp(Vector2(5, 0), Vector2(-5, 0), 1.956) == 0, "Reverse overlap never adds progress")
	check(ice.revision == revision, "Unchanged passes do not trigger uploads")
	check(ice.stamp(Vector2(-30, 0), Vector2(30, 0), 1.956) == 0, "Teleport leaves no trail")
	check(ice.stamp(Vector2(NAN, 0), Vector2.ZERO, 1.956) == 0, "Nonfinite brush is rejected")
	check(ice.stamp(Vector2.ZERO, Vector2.ONE, INF) == 0, "Nonfinite width is rejected")
	check(ice.stamp(Vector2.ZERO, Vector2.ONE, -1) == 0, "Negative width is rejected")
	var subdivided := Coverage.new()
	for index in 60:
		subdivided.stamp(Vector2(-5 + index / 6.0, 0), Vector2(-5 + (index + 1) / 6.0, 0), 1.956)
	check(subdivided.pixels == ice.pixels, "Coverage is independent of straight-path frame subdivision")
	var saved := ice.checkpoint()
	check(saved.cells.length() == 4800, "Save size is bounded")
	check(subdivided.restore(saved), "Saved ice restores")
	check(subdivided.pixels == ice.pixels, "Saved coverage restores exactly")
	check(subdivided.image().get_data() == ice.pixels, "Shader image contains the authoritative coverage")
	for malformed: Variant in [null, [], {}, {"version": 2, "cells": saved.cells}, {"version": 1.0, "cells": saved.cells},
		{"version": 1, "cells": "bad"}, {"version": 1, "cells": "!".repeat(4800)}]:
		check(not ice.restore(malformed), "Malformed save is rejected")
		check(ice.checkpoint() == saved, "Rejected restore preserves existing ice")
	var outside_bits := PackedByteArray()
	outside_bits.resize(3600)
	outside_bits.fill(0)
	outside_bits[0] = 1
	check(not ice.restore({"version": 1, "cells": Marshalls.raw_to_base64(outside_bits)}), "Off-rink saved cells are rejected")
	check(ice.checkpoint() == saved, "Off-rink restore remains atomic")
	for row in range(-15, 16):
		for column in range(-30, 30, 10):
			ice.stamp(Vector2(column, row), Vector2(column + 10, row), 1.956)
	check(ice.fraction() == 1.0, "Overlapping lanes can prepare every eligible cell")
	for index in Coverage.CELL_COUNT:
		check(ice.pixels[index] == 0 or ice.inside[index] == 1, "Ice never extends outside the boards")
	check(ice.restore(empty), "An unprepared rink restores")
	check(ice.covered_count == 0 and ice.fraction() == 0.0, "Empty restore clears progress")
	ice.clear()
	check(ice.fraction() == 0.0, "Clear is idempotent")
	if failures.is_empty():
		print("Rink ice coverage: all geometric, subdivision, completion and atomic restore checks passed")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
