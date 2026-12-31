extends SceneTree

var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: Variant) -> void:
	if not ok:
		printerr("Failure ", message)
		failures += 1

func check_dimensions(body: Node3D, model: Node3D, wheels: Array, city: bool) -> void:
	# Overall width includes both mirrors.
	var inverse := body.global_transform.affine_inverse()
	var bounds := AABB()
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if not part.visible or not part.mesh:
			continue
		for point: Vector3 in (inverse * part.global_transform) * part.mesh.get_faces():
			bounds = bounds.expand(point)
	var size := Vector3(1.882, 1.657, 3.705) if city else Vector3(2.107, 1.849, 4.753)
	var wheelbase := 2.30 if city else 2.975
	check(bounds.size.distance_to(size) < .003, ["envelope", model.name, bounds])
	for wheel: Node3D in wheels:
		var hub := body.to_local(wheel.global_position)
		var track := 1.553 if hub.z < 0 else 1.567
		if city:
			track = 1.403 if hub.z < 0 else 1.406
			check(absf(hub.y - .31075) < .001, ["185/65 R15", hub])
		check(absf(absf(hub.x) * 2 - track) < .001, ["track", model.name, hub])
		check(absf(absf(hub.z) * 2 - wheelbase) < .001, ["axle", model.name, hub])

func check_glass(model: Node3D, id: int) -> void:
	var pane := model.find_child("Safety glazing", true, false) as MeshInstance3D
	var finish := pane.get_active_material(0) as StandardMaterial3D
	check(finish.cull_mode == BaseMaterial3D.CULL_BACK and finish.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS, ["glass", id])
	check(is_equal_approx(finish.albedo_color.a, .26), ["glass opacity", id])
	var centre := pane.get_aabb().get_center() + Vector3(.033,.016,.027)
	var faces := pane.mesh.get_faces()
	for axis: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		var inner := INF
		var outer := -INF
		var inward := false
		var outward := false
		for i in range(0, faces.size(), 3):
			var hit = Geometry3D.ray_intersects_triangle(centre, axis, faces[i], faces[i+1], faces[i+2])
			if hit == null:
				continue
			var distance := centre.distance_to(hit)
			var facing := Plane(faces[i], faces[i+1], faces[i+2]).normal.dot(axis)
			if distance < inner:
				inner = distance
				inward = facing < 0
			if distance > outer:
				outer = distance
				outward = facing > 0
		check(inward and outward and outer > inner, ["missing glass face", id, axis])

# The exterior must cross the housing at its centre and near all four corners.
func check_lenses(model: Node3D, id: int) -> void:
	var frame := model.get_node("Turn indicators")
	check(frame.get_child_count() == 4, ["lens count", id])
	var parts := model.find_children("*", "MeshInstance3D", true, false)
	for lens: MeshInstance3D in frame.get_children():
		var inverse := lens.global_transform.affine_inverse()
		var outward := Vector3.BACK * signf(lens.position.z)
		var samples := [Vector3.ZERO]
		for x in [-.058, .058]:
			for y in [-.018, .018]:
				samples.append(Vector3(x, y, 0))
		var depths := [-INF, -INF, -INF, -INF, -INF]
		for part: MeshInstance3D in parts:
			# The city hatchback signals must sit in the lamps, clear of the painted hatch.
			if id == 66 and lens.position.z > 0 and part.name != "Tail lamp":
				continue
			if not part.mesh or not part.visible or frame.is_ancestor_of(part):
				continue
			var relative := inverse * part.global_transform
			if not (relative * part.get_aabb()).grow(.16).has_point(Vector3.ZERO):
				continue
			var faces: PackedVector3Array = relative * part.mesh.get_faces()
			for i in range(0, faces.size(), 3):
				for j in samples.size():
					var p: Vector3 = samples[j]
					var hit = Geometry3D.segment_intersects_triangle(p + outward * .15,
							p - outward * .15, faces[i], faces[i+1], faces[i+2])
					if hit != null:
						depths[j] = maxf(depths[j], outward.dot(hit))
		for depth in depths:
			check(absf(depth) < lens.mesh.size.z * .5, ["lens fit", id, lens.name, depth])

# Measure the actual interior surface over a seated head. Roof rails and spoilers
# can make a vehicle's overall height misleading.
func ceiling(body: Node3D, model: Node3D, head: Vector3) -> float:
	var result := INF
	var covered := {}
	for part: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if not part.mesh: continue
		var transform := body.global_transform.affine_inverse() * part.global_transform
		if (transform * part.get_aabb()).end.y < 1.53: continue
		var faces := transform * part.mesh.get_faces()
		for i in range(0,faces.size(),3):
			if maxf(faces[i].y,maxf(faces[i+1].y,faces[i+2].y)) < 1.53: continue
			for dx in [-.12,0.0,.12]:
				for dz in [-.12,0.0,.12]:
					var ray := Vector3(head.x+dx,1.53,head.z+dz)
					var hit = Geometry3D.ray_intersects_triangle(ray,Vector3.UP,faces[i],faces[i+1],faces[i+2])
					if hit != null:
						covered[Vector2(dx,dz)] = true
						result = minf(result,hit.y)
	return result if covered.size()==9 else INF

func run() -> void:
	seed(634)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var paths: Array = game.VEHICLE_SCENES_ALL
	var keys := preload("res://scripts/checkpoint_vehicles.gd").keys(paths)
	var traffic := {}
	for item in game.traffic_data + game.tram.road_cars:
		var id := paths.find(item.model.scene_file_path)
		if id not in game.EVERYDAY: continue
		traffic[id] = item
		check_wheels(item.model, id)
		check_glass(item.model, id)
		if id == 74:
			check_suv_cladding(item.model)
		check(item.front_axle.size() == 2 and item.wheels.size() == 4, ["traffic wheels",id])
		print("Traffic ", id," ",item.width," x ",item.length)
	check(traffic.size()==10, "missing traffic models")
	for id in game.SEAT_ANCHOR_DRIVERS:
		var tile: Button = game.vehicle_selector.get_child(game._road_card(id))
		check(tile.get_meta("road_id")==id, ["card",id])
		for alma in [false,true]:
			game.mode = "menu"
			game.play_as_alma = alma
			game._apply_player_appearance()
			tile.pressed.emit()
			game._start_game()
			game._process(1.0/60)
			if not alma:
				check_lenses(game.vehicle_model, id)
			if not alma and id in game.EVERYDAY:
				check_glass(game.vehicle_model, id)
				if id in [66, 75]:
					check_dimensions(game.ambulance, game.vehicle_model, game.player_wheels, id == 66)
					check(is_equal_approx(game.VEHICLE_WHEELBASES[id], 2.30 if id == 66 else 2.975), ["wheelbase", id])
				if id == 74:
					check_suv_cladding(game.vehicle_model)
				check_wheels(game.vehicle_model, id)
				check_trim(game.vehicle_model, id)
				game._show_mud(true)
				for wheel: MeshInstance3D in game.vehicle_model.find_children("Tire and alloy*", "MeshInstance3D", true, false):
					check(wheel.get_active_material(0).next_pass == game.mud_finish, ["dirty wheel", id])
				game._show_mud(false)
				check_wheels(game.vehicle_model, id)
				check_trim(game.vehicle_model, id)
			check(game.vehicle_index == id and tile.button_pressed, ["menu",id])
			var steering_count := 1 if id == game.TUK_TUK else 2
			check(game.player_wheels.size()==steering_count+2 and game.front_knuckles.size()==steering_count, ["wheels",id])
			var driver: Node3D = game.road_driver
			var stature := .88 if alma else 1.0
			check(driver.visible and is_equal_approx(driver.scale.y, stature), ["stature", id, alma])
			var body: Node3D = game.ambulance
			var seat: Node3D = game.vehicle_model.find_child("Operator seat",true,false)
			var hip := driver.to_global(Vector3.UP*.66)
			check(hip.distance_to(seat.global_position)<.001, ["seat",id])
			if id in game.CAR_SEAT_DRIVERS:
				var pose := "Alma everyday legs" if alma else "Everyday driver legs"
				if id == 66:
					pose = "Alma city legs" if alma else "City driver legs"
				var legs := driver.get_node(pose) as Node3D
				for side in ["Left boot", "Right boot"]:
					var boot := legs.get_node(side) as MeshInstance3D
					var sole := (body.global_transform.affine_inverse() * boot.global_transform * boot.get_aabb()).position.y
					check(boot.is_visible_in_tree() and absf(sole - body.to_local(seat.global_position).y + (.26 if id == 66 else .377)) < .001, ["floor", id, alma, side, sole])
					var footprint := body.global_transform.affine_inverse() * boot.global_transform * boot.get_aabb()
					check(footprint.position.x > -.5925 and footprint.end.x < .5925 and footprint.position.z > (-1.09 if id == game.TUK_TUK else -.815), ["footwell", id, alma, side])
			var crown := 0.0
			var head := Vector3.ZERO
			for mesh: MeshInstance3D in driver.find_children("*","MeshInstance3D",true,false):
				if not mesh.is_visible_in_tree() or not mesh.mesh: continue
				var bounds := body.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
				if bounds.end.y > crown:
					crown = bounds.end.y
					head = bounds.get_center()
			var roof := ceiling(body,game.vehicle_model,head)
			print("Fit ", id," ",alma," seat ",body.to_local(seat.global_position)," crown ",crown," roof ",roof)
			check(is_finite(roof) and crown<roof, ["clearance",id])
			if id in game.DRIVER_VIEW_VEHICLES:
				game._toggle_camera_view()
				game._update_camera(.016, true)
				var eye: Vector3 = driver.get_node("Face").to_global(Vector3(0,.0139,-.1073))
				check(game.cockpit_view and not driver.visible and eye.distance_to(game.camera.global_position) < .001, ["camera",id,alma])
				game._toggle_camera_view()
				check(driver.visible, ["exit camera",id,alma])
			for steer in [-.7,0.0,.7]:
				game.mouse_steering = steer
				game.steering = steer
				game._process(1.0/60)
				for i in 2:
					var arm: Node3D = driver.get_meta("arms")[i]
					var grip: Node3D = game.cabin_wheel.get_node("Left grip" if i==0 else "Right grip")
					check(arm.get_node("Hand").to_global(game.PALM_GRIP).distance_to(grip.global_position)<.002, ["grip",id,i])
			var colour := Color("#6a4896")
			var masks := {}
			for part: MeshInstance3D in game.vehicle_model.find_children("*","MeshInstance3D",true,false):
				var mat := part.get_active_material(0) as StandardMaterial3D
				if mat: masks[part] = mat.albedo_color
			game.saved_vehicle_paint[keys[id]] = colour
			game._apply_workshop_paint()
			game._apply_parked_paint(keys[id])
			check(game.paint_surfaces.size()==1,["mask",id])
			for part: MeshInstance3D in masks:
				var tint: Color = part.get_active_material(0).albedo_color
				check(tint.is_equal_approx(colour if part.name in ["Everyday enamel","Cart enamel","Buggy enamel","Tuk enamel","Front mudguard"] else masks[part]),["paint",id,part.name])
			if id == game.STAINLESS_COUPE:
				var panel := game.vehicle_model.find_child("Everyday enamel",true,false) as MeshInstance3D
				for muddy in [true,false]:
					game._show_mud(muddy)
					var steel := panel.get_active_material(0) as StandardMaterial3D
					check(steel.albedo_color.is_equal_approx(colour) and (steel.next_pass == game.mud_finish) == muddy,
							["steel repaint and mud",alma,muddy])
					check(steel.metallic > .7 and steel.roughness_texture != null and
							steel.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN,
							["brushed steel finish",alma,muddy])
			game.saved_vehicle_paint.erase(keys[id])
			game._apply_workshop_paint()
			game._apply_parked_paint(keys[id])
			game.mouse_steering = 0.0
			game.steering = 0.0
			game.mouse_gas = true
			var spare: MeshInstance3D
			var mount: Transform3D
			if id == game.TRAIL_SUV:
				spare = game.vehicle_model.find_child("Tailgate spare",true,false) as MeshInstance3D
				var wheel := game.vehicle_model.find_child("Tire and alloy*",true,false) as MeshInstance3D
				check(spare and wheel and spare.mesh == wheel.mesh, ["shared spare",id])
				if spare:
					mount = body.global_transform.affine_inverse() * spare.global_transform
			var start := body.position
			for frame in 36: game._process(1.0/60)
			game.mouse_gas = false
			if spare:
				var driven := body.global_transform.affine_inverse() * spare.global_transform
				check(driven.basis.is_equal_approx(mount.basis) and driven.origin.distance_to(mount.origin)<.001,
						["fixed spare",id])
			check(body.position.distance_to(start)>.12, ["movement",id])
			game.speed = 0
			game._save_checkpoint()
			check(game._valid_checkpoint(game.road_checkpoint) and game.road_checkpoint.vehicle_key==keys[id], ["checkpoint",id])
			var expected := body.position
			var copy: Dictionary = game.road_checkpoint.duplicate(true)
			copy.vehicle = 0
			var restored: Dictionary = game.CheckpointVehicles.normalize(copy,paths)
			check(restored.vehicle==id, ["identity",id])
			game.mode = "menu"
			game._on_vehicle_selected(0)
			game.road_checkpoint = restored
			game._resume_road_checkpoint()
			check(game.vehicle_index==id and body.position.distance_to(expected)<.002, ["resume",id])
			game._change_seat()
			check(game.walker.visible,["exit",id])
			var parked: Node3D = game.parked_cars[id]
			var home: Transform3D = game.fleet_home_registry[id].pose
			game._park_at_home(parked,id)
			check(parked.global_transform.is_equal_approx(home),["home",id])
			var approach := parked.to_global(Vector3(-1.72,0,-.16))
			approach.y = game._foot_height(approach.x,approach.z)
			check(game._on_foot_clear(approach),["approach",id,approach])
			game.walker.position = approach
			game._change_seat()
			check(game.vehicle_index==id and not game.walker.visible,["board",id])
	print("Everyday failures ",failures)
	game._finish_quit(false,int(failures>0))

func check_wheels(model: Node3D, id: int) -> void:
	var wheels := model.find_children("Tire and alloy*", "MeshInstance3D", true, false)
	check(wheels.size() == 4, ["wheel count", id])
	var shared: Mesh
	for wheel: MeshInstance3D in wheels:
		var finish := wheel.get_active_material(0) as ShaderMaterial
		check(finish and finish.shader == preload("res://art/surfaces/everyday_wheel.gdshader"),
				["wheel finish", id, wheel.name])
		if shared:
			check(wheel.mesh == shared, ["wheel mesh reuse", id])
			continue
		shared = wheel.mesh
		check(shared.get_surface_count() == 1, ["wheel surfaces", id])
		var colours: PackedColorArray = shared.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		var regions := {}
		for colour in colours:
			regions[colour.r8] = true
		check(regions.has(2) and regions.has(3) and regions.has(57) and regions.has(150),
				["barrel, rubber, steel and alloy", id, regions])

func check_trim(model: Node3D, id: int) -> void:
	var fittings := model.find_child("Fittings", true, false) as MeshInstance3D
	check(fittings != null and fittings.mesh.get_surface_count() == 1, ["trim batch", id])
	if not fittings:
		return
	var finish := fittings.get_active_material(0) as ShaderMaterial
	check(finish and finish.shader == preload("res://art/surfaces/everyday_trim.gdshader"),
			["trim finish", id])
	var colours: PackedColorArray = fittings.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var palette := {}
	for colour in colours:
		palette[Vector3i(colour.r8, colour.g8, colour.b8)] = true
	for code in [Vector3i(2, 4, 7), Vector3i(3, 5, 7), Vector3i(9, 14, 22),
			Vector3i(57, 73, 83), Vector3i(150, 173, 188)]:
		check(palette.has(code), ["missing trim colour", id, code])


func check_suv_cladding(model: Node3D) -> void:
	var fittings := model.find_child("Fittings", true, false) as MeshInstance3D
	var panel := TriangleMesh.new()
	if not fittings or not panel.create_from_faces(fittings.mesh.get_faces()):
		check(false, "Missing compact SUV cladding")
		return
	# Below the hubs, the trim must meet the sill and both bumper returns.
	for side in [-1, 1]:
		for z in [-2.16, -2.05, -1.96, -.91, -.69, 0, .69, .91, 1.96, 2.05, 2.16]:
			var hit := panel.intersect_ray(Vector3(1.3 * side, .32, z), Vector3.LEFT * side)
			check(not hit.is_empty() and absf(hit.position.x) > 1.06, ["SUV lower trim", side, z])
