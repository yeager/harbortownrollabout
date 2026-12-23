extends RefCounted
## Bounded, metre-based ice coverage independent of rendering and frame rate.

const HALF_SIZE := Vector2(30.0, 15.0)
const CORNER_RADIUS := 8.5
const CELL_SIZE := .25
const WIDTH := 240
const HEIGHT := 120
const CELL_COUNT := WIDTH * HEIGHT
const PACKED_SIZE := 3600
const ENCODED_SIZE := 4800
const FORMAT_VERSION := 1
const MAX_STAMP_LENGTH := 12.0

var pixels := PackedByteArray()
var inside := PackedByteArray()
var eligible_count := 0
var covered_count := 0
var revision := 0

func _init() -> void:
	pixels.resize(CELL_COUNT)
	pixels.fill(0)
	inside.resize(CELL_COUNT)
	inside.fill(0)
	for row in HEIGHT:
		for column in WIDTH:
			var index := row * WIDTH + column
			if contains_point(cell_centre(column, row)):
				inside[index] = 1
				eligible_count += 1

static func contains_point(point: Vector2, margin := 0.0) -> bool:
	if not point.is_finite() or not is_finite(margin):
		return false
	var outer := point.abs() - (HALF_SIZE - Vector2.ONE * CORNER_RADIUS)
	var distance := outer.max(Vector2.ZERO).length() + minf(maxf(outer.x, outer.y), 0.0)
	return distance <= CORNER_RADIUS - maxf(0.0, margin)

static func cell_centre(column: int, row: int) -> Vector2:
	return Vector2((column + .5) * CELL_SIZE, (row + .5) * CELL_SIZE) - HALF_SIZE

func fraction() -> float:
	return float(covered_count) / eligible_count if eligible_count > 0 else 0.0

func stamp(first: Vector2, last: Vector2, swath: float) -> int:
	if not first.is_finite() or not last.is_finite() or not is_finite(swath) \
			or swath <= 0.0 or swath > 4.0 or first == last:
		return 0
	var direction := (last - first).normalized()
	var wing := Vector2(-direction.y, direction.x) * swath * .5
	return sweep(first - wing, first + wing, last - wing, last + wing)

func sweep(first_left: Vector2, first_right: Vector2, last_left: Vector2, last_right: Vector2) -> int:
	var points := PackedVector2Array([first_left, first_right, last_right, last_left])
	for point in points:
		if not point.is_finite():
			return 0
	# Bound discontinuities without expanding the swath into an oversized disk.
	if first_left.distance_to(last_left) > MAX_STAMP_LENGTH \
			or first_right.distance_to(last_right) > MAX_STAMP_LENGTH \
			or first_left.distance_to(first_right) > 4.0 or last_left.distance_to(last_right) > 4.0:
		return 0
	var low := first_left
	var high := first_left
	for point in points:
		low = low.min(point)
		high = high.max(point)
	low = (low + HALF_SIZE) / CELL_SIZE
	high = (high + HALF_SIZE) / CELL_SIZE
	var min_column := clampi(floori(low.x), 0, WIDTH - 1)
	var max_column := clampi(floori(high.x), 0, WIDTH - 1)
	var min_row := clampi(floori(low.y), 0, HEIGHT - 1)
	var max_row := clampi(floori(high.y), 0, HEIGHT - 1)
	var changed := 0
	for row in range(min_row, max_row + 1):
		for column in range(min_column, max_column + 1):
			var index := row * WIDTH + column
			if inside[index] == 0 or pixels[index] != 0:
				continue
			var point := cell_centre(column, row)
			if Geometry2D.is_point_in_polygon(point, points):
				pixels[index] = 255
				changed += 1
	if changed > 0:
		covered_count += changed
		revision += 1
	return changed

func clear() -> void:
	if covered_count == 0:
		return
	pixels.fill(0)
	covered_count = 0
	revision += 1

func image() -> Image:
	return Image.create_from_data(WIDTH, HEIGHT, false, Image.FORMAT_R8, pixels)

func checkpoint() -> Dictionary:
	# One bit per cell is 3.6 KB before base64, independent of lap count.
	var bits := PackedByteArray()
	bits.resize(PACKED_SIZE)
	bits.fill(0)
	for index in CELL_COUNT:
		if pixels[index] != 0:
			bits[index / 8] |= 1 << (index % 8)
	return {"version": FORMAT_VERSION, "cells": Marshalls.raw_to_base64(bits)}

func restore(saved: Variant) -> bool:
	# Reject invalid state atomically rather than partially replacing existing work.
	if not saved is Dictionary or not saved.get("version") is int or saved.version != FORMAT_VERSION:
		return false
	var encoded: Variant = saved.get("cells")
	if not encoded is String or encoded.length() != ENCODED_SIZE:
		return false
	# Validate before decoding so corrupt profiles cannot emit engine errors.
	for index in encoded.length():
		var code: int = encoded.unicode_at(index)
		if not (code >= 65 and code <= 90 or code >= 97 and code <= 122 \
				or code >= 48 and code <= 57 or code == 43 or code == 47):
			return false
	var bits := Marshalls.base64_to_raw(encoded)
	if bits.size() != PACKED_SIZE or Marshalls.raw_to_base64(bits) != encoded:
		return false
	var restored := PackedByteArray()
	restored.resize(CELL_COUNT)
	restored.fill(0)
	var count := 0
	for index in CELL_COUNT:
		if bits[index / 8] & (1 << (index % 8)):
			if inside[index] == 0:
				return false
			restored[index] = 255
			count += 1
	if pixels != restored:
		pixels = restored
		covered_count = count
		revision += 1
	return true
