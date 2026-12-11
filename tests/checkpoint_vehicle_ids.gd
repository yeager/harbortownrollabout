extends SceneTree
const Identity := preload("res://scripts/checkpoint_vehicles.gd")
func _initialize() -> void:
	var paths: Array = []
	for index in 64: paths.append("res://vehicles/vehicle_%d.glb" % index)
	var published := {"vehicle": 57, "progress": {55: 1, 56: 2, 57: 3, 0: 1}, "container_job": "delivery"}
	var migrated := Identity.normalize(published, paths)
	assert(migrated.vehicle == 63 and migrated.progress == {58: 1, 61: 2, 63: 3, 0: 1})
	assert(published.vehicle == 57 and published.progress.has(55), "Migration must not mutate its input")
	for marker in Identity.EXPANDED_MARKERS:
		var development := {"vehicle": 57, "progress": {55: 1, 56: 2, 57: 3}, marker: true}
		assert(Identity.normalize(development, paths).vehicle == 57)
		assert(Identity.normalize(development, paths).progress == development.progress)
	Identity.stamp(migrated, paths)
	var reordered := paths.duplicate()
	var swap: String = reordered[1]
	reordered[1] = reordered[0]
	reordered[0] = swap
	var round_trip := Identity.normalize(migrated, reordered)
	assert(round_trip.vehicle == 63 and round_trip.progress[1] == 1 and not round_trip.progress.has(0))
	for invalid in [{}, {"vehicle": 58, "progress": {}}, {"vehicle": 57, "progress": {"55": 1}},
		{"vehicle": 0, "progress": {}, "vehicle_layout": "future"}]:
		assert(Identity.normalize(invalid, paths).is_empty())
	print("Published vehicle IDs, untagged expanded saves, stable-key reordering and invalid identities verified.")
	quit()
