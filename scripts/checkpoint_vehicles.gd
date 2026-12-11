extends RefCounted
## Keep published saves distinct from the expanded development fleet.
const LAYOUT := "expanded-20261211"
const SHARED_KEYS := {37: "road_mill", 38: "road_marker", 39: "vacuum_truck",
	40: "snow_blower", 41: "timber_truck", 42: "pump_truck", 52: "airstrim",
	58: "bucket_truck", 63: "container_truck"}
const PUBLISHED_IDS := {55: 58, 56: 61, 57: 63}
# These fields were written on every expanded-fleet checkpoint before layout tags.
const EXPANDED_MARKERS := ["heavy_recovery", "hooklift_stage", "maybar_chauffeur", "porsje_trial"]

static func keys(paths: Array) -> PackedStringArray:
	var result := PackedStringArray()
	for index in paths.size():
		result.append(SHARED_KEYS.get(index, String(paths[index]).get_file().get_basename()))
	return result

static func stamp(saved: Dictionary, paths: Array) -> void:
	var identifiers := keys(paths)
	saved["vehicle_layout"] = LAYOUT
	saved["vehicle_key"] = identifiers[saved.vehicle]
	var progress := {}
	for index in saved.progress:
		if index is int and index >= 0 and index < identifiers.size():
			progress[identifiers[index]] = saved.progress[index]
	saved["progress_keys"] = progress

static func normalize(value: Variant, paths: Array) -> Dictionary:
	if not value is Dictionary or not value.get("vehicle") is int or not value.get("progress") is Dictionary:
		return {}
	var saved: Dictionary = value.duplicate(true)
	var identifiers := keys(paths)
	var progress := {}
	if saved.has("vehicle_layout"):
		if saved.vehicle_layout != LAYOUT or not saved.get("vehicle_key") is String \
				or not saved.get("progress_keys") is Dictionary:
			return {}
		var index := identifiers.find(saved.vehicle_key)
		if index < 0: return {}
		saved.vehicle = index
		for key in saved.progress_keys:
			if not key is String: return {}
			index = identifiers.find(key)
			if index < 0: return {}
			progress[index] = saved.progress_keys[key]
	else:
		var expanded := EXPANDED_MARKERS.any(func(key: String): return saved.has(key))
		if not expanded and (saved.vehicle < 0 or saved.vehicle > 57): return {}
		if not expanded:
			saved.vehicle = PUBLISHED_IDS.get(saved.vehicle, saved.vehicle)
		for index in saved.progress:
			if not index is int or index < 0 or index >= identifiers.size() or (not expanded and index > 57): return {}
			progress[index if expanded else PUBLISHED_IDS.get(index, index)] = saved.progress[index]
	if saved.vehicle < 0 or saved.vehicle >= identifiers.size(): return {}
	saved.progress = progress
	return saved
