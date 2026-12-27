extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var checked := 0
	for home in game.get_children():
		if home.scene_file_path != "res://environment/bageri.glb":
			continue
		var found := false
		for plate: Node3D in get_nodes_in_group("town_addresses"):
			if plate.get_meta("frontage") != Vector2(home.position.x,0) or signf(plate.position.z) != signf(home.position.z):
				continue
			var backing := plate.get_child(0) as MeshInstance3D
			var local: Transform3D = home.global_transform.affine_inverse()
			var bounds := local * backing.global_transform * backing.get_aabb()
			var trim := home.find_child("Front cladding course*",true,false) as MeshInstance3D
			var wall := local * trim.global_transform * trim.get_aabb()
			if absf(bounds.position.z-wall.end.z) > .001 or bounds.position.x < -2.45 or bounds.end.x > -.85:
				printerr("Address overlaps a window, floats or clips the door at ",home.position)
				quit(1)
				return
			found = true
		if not found:
			printerr("Missing bakery plate at ",home.position)
			quit(1)
			return
		if home.name == "Bageriet":
			for i in 12:
				var p: Vector3 = home.to_global(Vector3(0,-.02,6.99 + i*.075))
				if absf(game._foot_height(p.x,p.z)-p.y) > .001 or not game._on_foot_clear(p):
					printerr("Disconnected scraper grate at ",p)
					quit(1)
					return
			continue
		var stone := home.find_child("Stone foundation",true,false) as MeshInstance3D
		var base := stone.global_transform * stone.get_aabb()
		if base.position.y > -.20 or absf(base.end.y-.68) > .001:
			printerr("Detached bakery foundation at ",home.position)
			quit(1)
			return
		var door := home.find_child("Bakery glazed door",true,false) as MeshInstance3D
		var bottom := (door.global_transform * door.get_aabb()).position.y
		var street := absf(home.position.z) - 7.5
		for lateral in [-.55,0,.55]:
			for i in 51:
				var p: Vector3 = home.to_global(Vector3(lateral,0,lerpf(street,6.38,i/50.0)))
				p.y = game._foot_height(p.x,p.z)
				if absf(p.y-bottom) > .001 or not game._on_foot_clear(p):
					printerr("Broken bakery approach at ",p," door base ",bottom)
					quit(1)
					return
		if not game._building_blocks_walking(home.to_global(Vector3(0,1,6.1))) \
				or not game._building_blocks_walking(home.to_global(Vector3(1.6,1,6.4))):
			printerr("The approach opened the bakery wall at ",home.position)
			quit(1)
			return
		checked += 1
	print("Western bakery doors reached under the awning: ",checked)
	quit(0 if checked == 7 else 1)
