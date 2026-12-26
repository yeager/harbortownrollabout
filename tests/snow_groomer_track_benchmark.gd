extends SceneTree
const Model := preload("res://environment/snow_groomer_model.gd")
func _initialize() -> void:
	var tracks: Array[MultiMeshInstance3D] = []
	for n in 2:
		var track := MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = BoxMesh.new()
		mm.instance_count = Model.CLEATS
		track.multimesh = mm
		tracks.append(track)
	for i in 100:
		Model.pose_tracks(tracks,i*.013,i*.013)
	for trial in 8:
		var fast := trial % 4 == 1 or trial % 4 == 2
		var start := Time.get_ticks_usec()
		for i in 1000:
			var distance := i*.013
			if fast: Model.pose_tracks(tracks,distance,distance)
			else:
				Model._pose_links(tracks[0],distance)
				Model._pose_links(tracks[1],distance)
		print("TRACK_BENCH ", "shared" if fast else "separate", " ",Time.get_ticks_usec()-start)
	for track in tracks: track.free()
	quit()
