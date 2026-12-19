extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var clinic := game.get_node("Vårdcentralen") as Node3D
	var landing := clinic.find_child("Entrance landing", true, false) as MeshInstance3D
	var liner := clinic.get_node("Clinic soffit liner") as MeshInstance3D
	var floor_box := landing.global_transform * landing.get_aabb()
	var ceiling_box := liner.global_transform * liner.get_aabb()
	var posts := clinic.find_children("Canopy post*", "MeshInstance3D", true, false)
	assert(posts.size() == 2 and posts[0].mesh == posts[1].mesh)
	var ribs := clinic.find_children("Clinic post clearance rib*", "MeshInstance3D", false, false)
	assert(ribs.size() == 2)
	for post: MeshInstance3D in posts:
		var bounds := post.global_transform * post.get_aabb()
		assert(absf(bounds.position.y - floor_box.end.y) < .001)
		assert(absf(bounds.end.y - ceiling_box.position.y) < .001)
		assert(bounds.position.x > floor_box.position.x and bounds.end.x < floor_box.end.x)
		assert(bounds.position.z > floor_box.position.z and bounds.end.z < floor_box.end.z)
		for rib: MeshInstance3D in ribs:
			assert(not bounds.intersects(rib.global_transform * rib.get_aabb()))
	print("Clinic posts meet the landing and soffit and clear the canopy ribs.")
	game._finish_quit(false)
