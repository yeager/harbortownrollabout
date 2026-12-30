extends SceneTree

# Run with Compatibility and a fresh user directory, including default shadows.
const Warmup := preload("res://scripts/equipment_warmup.gd")

var sampled_finishes := {}
var tower_mesh_samples := {}
var field_sample := false
var trailer_samples := 0
var tree_samples := {}
var freight_samples := {}
var rail_samples := {}
var approach_samples := {}
var timber_texture := false
var bench_sample := false
var backrest_sample := false
var glass_samples := {}
var boule_views := {}
var body_enamel_views := {}
var boat_lifebuoy_views := 0
var siding_views := {}
var approach := {}
var platform := {}
var plate_views := {}
var projector_sides := {}
var shader_counts := {
	"drain_cast_iron.gdshader": 0,
	"e33_headlamp_glass.gdshader": 0,
	"sweeper_body_finish.gdshader": 0,
	"bakery_backing.gdshader": 0,
	"quay_paving.gdshader": 0,
	"timber_end_grain.gdshader": 0,
	"suv_rear_reflector.gdshader": 0,
	"suv_intake_mesh.gdshader": 0,
	"signal_lens.gdshader": 0,
	"motorboat_deck.gdshader": 0,
	"kvattro_radiator.gdshader": 0,
	"rally_coupe_glazing.gdshader": 0,
	"bark.gdshader": 0,
	"library_brick.gdshader": 0,
	"library_granite.gdshader": 0,
	"scooter_side_reflector.gdshader": 0,
	"shepherd_coat.gdshader": 0,
	"stroller_tyre.gdshader": 0,
	"stroller_basket.gdshader": 0,
	"city_bus_floor.gdshader": 0,
	"motion_trail.gdshader": 0,
}
# Mask bits for distant, beam, lamp and both light sources respectively.
var quay_views := {}
var windscreen_views := {}
var lifebuoy_views := {}

var sampled_line := false
var sampled_equipment := false
var bakery_batches := {}
var apartment_samples := 0
var street_variants := {}
var bakery_views := {}
var dusk_batches := {}
var sign_passes := {}

func _initialize() -> void:
	if DisplayServer.get_name() == "headless" or RenderingServer.get_current_rendering_method() != "gl_compatibility":
		printerr("This test needs a Compatibility window.")
		quit(2)
		return
	node_added.connect(_observe)
	change_scene_to_file("res://branding/splash.tscn")
	_check.call_deferred()

func _observe(node: Node) -> void:
	if node is Warmup:
		var lamp := not node.find_children("*", "OmniLight3D", false, false).is_empty()
		var bench := current_scene.game.tram.find_child("Bench seat", true, false) as MeshInstance3D
		var back := current_scene.game.tram.find_child("Bench back slats", true, false) as MultiMeshInstance3D
		var chassis := current_scene.game.road_rail_job.machine.get_node("Road-rail chassis") as Node3D
		var rail_meshes := {}
		for part in chassis.get_children():
			if part is MeshInstance3D and part.mesh is ArrayMesh:
				rail_meshes[part.mesh] = part.get_active_material(0)
		var panes := {}
		for truck_name in ["StandbyTruck", "LoadingTruck"]:
			var dock_truck := current_scene.game.warehouse.get_node(truck_name) as Node3D
			var pane := dock_truck.find_child("Door window", true, false) as MeshInstance3D
			panes[pane.get_active_material(0)] = [truck_name, pane.mesh]
		var truck := current_scene.game.parked_cars[current_scene.game.PETERBILD] as Node3D
		var tire := truck.find_child("Road tire", true, false) as MeshInstance3D
		var box := truck.find_child("Riveted cargo box", true, false) as MeshInstance3D
		var guide := current_scene.game.warehouse.find_child("Dock approach guide*", true, false) as MeshInstance3D
		var car := current_scene.game.parked_cars[current_scene.game.AVENTARO] as Node3D
		var optic := car.find_child("Continuous headlamp Y light guide", true, false) as MeshInstance3D
		var film := truck.find_child("Rear outer corner reflective film", true, false) as MeshInstance3D
		var library := current_scene.game.get_node("Biblioteket") as Node3D
		var refuse := current_scene.game.parked_cars[current_scene.game.REFUSE] as Node3D
		var kitchen := current_scene.game.parked_cars[current_scene.game.FOOD_TRUCK] as Node3D
		var trike := current_scene.game.parked_cars[current_scene.game.SHOPPER] as Node3D
		var approach_parts := [optic, film,
				current_scene.game.telehandler_job.machine.get_node("Rounded engine cover"),
				refuse.find_child("Pressed hopper wear liner", true, false),
				refuse.find_child("Compactor body", true, false),
				current_scene.game.get_node("KebabVan").find_child("Cab backrest insert", true, false),
				current_scene.game.get_node("Surveyed city infill/north_pavilion/Infill pavilion glass"),
				kitchen.find_child("Vent throat", true, false), kitchen.find_child("Rear strap hinge", true, false),
				trike.find_child("Rear registration plate", true, false), library.find_child("Reading room glazing", true, false),
				library.find_child("Granite lintel", true, false)]
		for actor in current_scene.game.traffic_data:
			if actor.get("pedals") and actor.direction > 0:
				var commuter := actor.pedals.rig.get_node("Commuter") as MeshInstance3D
				var rim := actor.model.find_child("Bicycle rim_001", true, false) as MeshInstance3D
				assert(commuter.get_active_material(0) is StandardMaterial3D)
				assert(rim.get_active_material(0).shader == preload("res://environment/bicycle_brake_track.gdshader"))
				approach_parts.append_array([commuter, rim])
				break
		var tree_parts := {}
		for tree_name in ["StreetTree_00", "StreetTree_01", "StreetTree_02"]:
			var tree := current_scene.game.get_node(tree_name) as Node
			for part: MeshInstance3D in tree.find_children("*", "MeshInstance3D", true, false):
				tree_parts[part.mesh] = part
		for sample in node.get_children():
			if sample is MeshInstance3D and tree_parts.has(sample.mesh):
				var source: MeshInstance3D = tree_parts[sample.mesh]
				assert(sample.position.x < 0 and sample.cast_shadow == source.cast_shadow)
				assert(sample.visibility_parent.is_empty())
				for surface in source.mesh.get_surface_count():
					assert(sample.get_active_material(surface) == source.get_active_material(surface))
				# Both deciduous meshes have the same node name.
				var label := source.name
				if source.get_active_material(0) == current_scene.game.oak_bark:
					assert(source.mesh.get_surface_count() == 4)
					label = &"Oak"
				tree_samples[[label, lamp]] = tree_samples.get([label, lamp], 0) + 1
			if sample is MeshInstance3D and sample.material_override:
				for part: MeshInstance3D in approach_parts:
					if sample.mesh != part.mesh:
						continue
					assert(lamp == (part == film))
					assert((sample.transform * sample.get_aabb().get_center()).is_equal_approx(Vector3(-1.25, 0, -3)))
					if part == optic:
						var flash := sample.material_override as StandardMaterial3D
						assert(flash.emission_enabled and flash.emission == preload("res://scripts/turn_indicators.gd").ON_COLOR)
						assert(flash != optic.get_active_material(0))
					elif part.name == "Rear registration plate":
						assert(part.mesh.get_surface_count() == 2)
						assert(sample.material_override == part.get_active_material(1))
						assert(sample.material_override != part.get_active_material(0))
					else:
						assert(sample.material_override == part.get_active_material(0))
					approach_samples[part.name] = approach_samples.get(part.name, 0) + 1
				if rail_meshes.has(sample.mesh):
					assert(sample.material_override == rail_meshes[sample.mesh] and not lamp)
					assert(sample.material_override.detail_normal and sample.material_override.roughness_texture)
					assert((sample.transform * sample.get_aabb().get_center()).is_equal_approx(Vector3(-1.25, 0, -3)))
					var tint: Color = sample.material_override.albedo_color
					rail_samples[tint] = rail_samples.get(tint, 0) + 1
				if panes.has(sample.material_override):
					var pane_data: Array = panes[sample.material_override]
					assert(lamp and sample.mesh == pane_data[1])
					var center: Vector3 = sample.transform * sample.get_aabb().get_center()
					assert(center.is_equal_approx(Vector3(1.25 if pane_data[0] == "LoadingTruck" else -1.25, 0, -3)))
					glass_samples[pane_data[0]] = true
				for source: MeshInstance3D in [tire, box]:
					if sample.mesh == source.mesh:
						assert(sample.material_override == source.get_active_material(0))
						assert((sample.transform * sample.get_aabb().get_center()).x < 0)
						freight_samples[[source.name, lamp]] = true
				if lamp and sample.position.x > 0:
					if sample.material_override == current_scene.game.soil_finish: freight_samples["soil"] = true
					if sample.material_override == guide.get_active_material(0): freight_samples["guide"] = true
				if sample.material_override.resource_name == "Body enamel" and "teslo_sybertrak.glb" in sample.material_override.resource_path:
					body_enamel_views[[lamp, sample.position.x > 0]] = true
				var ring := current_scene.game.get_node("Marina lifebuoy/Life ring") as MeshInstance3D
				var line := current_scene.game.get_node("Marina lifebuoy/Life ring/Grab line") as MeshInstance3D
				var boat_ring := current_scene.game.get_node("Kajens passagerarbåt/Lifebuoy -1") as MeshInstance3D
				if sample.material_override == boat_ring.get_active_material(0):
					boat_lifebuoy_views |= 1 << int(lamp)
				if sample.material_override == ring.get_active_material(0):
					lifebuoy_views["ring"] = lifebuoy_views.get("ring", 0) | (1 << int(lamp))
				if sample.material_override == line.get_active_material(0):
					lifebuoy_views["line"] = lifebuoy_views.get("line", 0) | (1 << int(lamp))
				var light_pair := Vector2i(int(lamp), int(sample.position.x > 0))
				if lamp and sample.position.x < 0 and sample.material_override == preload("res://vehicles/trailer_reflective_red.tres"):
					trailer_samples += 1
				if lamp and sample.position.x < 0 and sample.material_override == current_scene.game.snow_groomer_job.finish:
					field_sample = true
				if not lamp and sample.position.x < 0 and bench and sample.material_override == bench.material_override:
					bench_sample = sample.mesh == bench.mesh
				if sample.material_override == current_scene.game.water_finish:
					bakery_views[["water", light_pair]] = true
				var material := sample.material_override as ShaderMaterial
				if material and material.shader:
					if "varying float latitude" in material.shader.code:
						boule_views[[lamp, sample.position.x > 0]] = true
					if sample.position.x > 0 and "uniform vec2 canal_end_span" in material.shader.code:
						platform["quay wall"] = true
					var file := material.shader.resource_path.get_file()
					if file in ["sweeper_body_finish.gdshader", "bakery_backing.gdshader"]:
						var source := current_scene.game.street_sweeper.vehicle.get_node("Tapered collection hopper") as MeshInstance3D
						if file == "bakery_backing.gdshader":
							source = current_scene.game.get_node("Bageriet").find_child("Shop window recess*", true, false) as MeshInstance3D
						assert(sample.mesh == source.mesh and material == source.get_active_material(0))
						var center: Vector3 = sample.transform * sample.get_aabb().get_center()
						assert(not lamp and center.is_equal_approx(Vector3(-1.25, 0, -3)))
					if file == "timber_end_grain.gdshader":
						timber_texture = material.get_shader_parameter("grain_map") == preload("res://art/surfaces/timber_grain.png")
					var view := (2 if lamp else 0) + int(sample.position.x > 0)
					quay_views[file] = quay_views.get(file, 0) | (1 << view)
					if shader_counts.has(file):
						shader_counts[file] += 1
						continue
				var standard := sample.material_override as StandardMaterial3D
				if standard:
					if standard.cull_mode == BaseMaterial3D.CULL_DISABLED:
						if standard.clearcoat_enabled and standard.detail_enabled and standard.detail_albedo == preload("res://art/surfaces/paint.png"):
							bakery_views[["enamel", light_pair]] = true
						if standard.vertex_color_use_as_albedo and standard.vertex_color_is_srgb:
							bakery_views[["colors", light_pair]] = true
						if standard.vertex_color_use_as_albedo and standard.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
							bakery_views[["marks", light_pair]] = true
					if standard == current_scene.game.moored_windscreen and not lamp:
						windscreen_views[signf(sample.position.x)] = true
					if sample.position.x > 0 and standard.clearcoat_enabled and standard.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and standard.cull_mode == BaseMaterial3D.CULL_DISABLED:
						platform["paint"] = true
					if standard.uv1_triplanar and standard.albedo_texture:
						platform["floor " + str(signf(sample.position.x))] = true
					if standard.clearcoat_enabled and standard.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
						platform[signf(sample.position.x)] = true
					if standard.vertex_color_use_as_albedo and standard.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED and standard.cull_mode == BaseMaterial3D.CULL_DISABLED:
						platform["marks"] = true
					if standard.emission_enabled and standard.detail_enabled:
						approach["luminous detail"] = true
						if sample.position.x > 0:
							plate_views[node.get_instance_id()] = true
					if standard.clearcoat_enabled and standard.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and standard.cull_mode == BaseMaterial3D.CULL_BACK:
						projector_sides[signf(sample.position.x)] = true
					if standard.vertex_color_use_as_albedo and standard.vertex_color_is_srgb and standard.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
						approach["srgb alpha"] = true
					if standard.billboard_mode == BaseMaterial3D.BILLBOARD_FIXED_Y:
						approach["distant tree"] = true
					if standard.normal_enabled:
						approach["normal map"] = true
					if standard.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS:
						approach["depth prepass"] = true
					if standard.detail_enabled and standard.cull_mode == BaseMaterial3D.CULL_BACK:
						approach["detail"] = true
				var van := current_scene.game.get_node("Polisstationen/PoliceVehicleYard/PoliceMinibus") as Node3D
				for pattern in ["Headlight projector optic*", "Rear door reflective panel*"]:
					var part := van.find_child(pattern, true, false) as MeshInstance3D
					if part and part.get_surface_override_material(0) == sample.material_override:
						sampled_finishes[pattern] = true
			if sample is Label3D:
				sign_passes[[node.get_instance_id(), sample.double_sided, signf(sample.position.x)]] = true
			if sample is MultiMeshInstance3D:
				if sample.multimesh == back.multimesh:
					backrest_sample = not lamp and (sample.transform * sample.get_aabb().get_center()).x < 0
				for title in ["Tower office back walls", "Tower office glazing"]:
					var source := current_scene.game.get_node("Sjöstadstornet/" + title) as MultiMeshInstance3D
					if sample.multimesh.mesh == source.multimesh.mesh:
						assert(lamp and sample.position.x < 0 and sample.multimesh.instance_count == 1)
						assert(sample.multimesh.use_colors == source.multimesh.use_colors)
						assert(sample.multimesh.use_custom_data == source.multimesh.use_custom_data)
						assert(sample.material_override == source.material_override and sample.cast_shadow == source.cast_shadow)
						tower_mesh_samples[title] = true
				var restaurant_siding := current_scene.game.get_node("Kajrestaurangen/Lapped timber cladding") as MultiMeshInstance3D
				if sample.material_override == restaurant_siding.multimesh.mesh.surface_get_material(0) and sample.multimesh.use_colors:
					siding_views[[lamp, sample.position.x > 0]] = true
				var finish := sample.material_override as StandardMaterial3D
				if not lamp:
					var side := signf(sample.position.x)
					if finish and finish.emission_texture == preload("res://environment/apartment_evening.svg"):
						assert(finish in current_scene.game.apartment_lights)
						assert(side > 0 and not sample.multimesh.use_colors)
						apartment_samples += 1
					elif finish and finish.emission_enabled:
						bakery_batches[[finish.transparency, side]] = true
					elif finish and finish.vertex_color_use_as_albedo and not finish.vertex_color_is_srgb and sample.multimesh.use_colors:
						street_variants[["vertex", side]] = true
					elif finish and finish.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and not sample.multimesh.use_colors:
						street_variants[["alpha", side]] = true
					elif sample.material_override is ShaderMaterial and sample.material_override.shader == preload("res://environment/quay_railing_steel.gdshader"):
						bakery_batches[["rail", side]] = true
				if sample.material_override and sample.material_override.resource_name == "Brushed equipment metal":
					sampled_equipment = true
				elif finish and finish.cull_mode == BaseMaterial3D.CULL_DISABLED:
					dusk_batches[finish.detail_enabled] = true
				elif finish and finish.cull_mode == BaseMaterial3D.CULL_BACK:
					if finish.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
						approach["alpha batch"] = true
					elif finish.vertex_color_use_as_albedo:
						approach["vertex batch " + str(finish.vertex_color_is_srgb)] = true
					else:
						approach["batch " + str(finish.detail_enabled)] = true
			if sample is MeshInstance3D and sample.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
				var line := current_scene.game.get_node("Marina lifebuoy/Life ring/Grab line") as MeshInstance3D
				sampled_line = sample.mesh == line.mesh and line.is_inside_tree()

func _check() -> void:
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280, 720) if "--capture-menu" in OS.get_cmdline_user_args() else Vector2i(960, 600)
	while not current_scene or current_scene.scene_file_path != "res://main.tscn":
		await process_frame
	node_added.disconnect(_observe)
	await RenderingServer.frame_post_draw
	var remaining := root.find_children("*", "SubViewport", true, false).filter(func(v): return v is Warmup)
	print("Warmup equipment=", sampled_equipment, " line=", sampled_line, " remaining=", remaining.size())
	if "--capture-menu" in OS.get_cmdline_user_args():
		root.get_texture().get_image().save_png("user://warmup-menu.png")
	print("Minibus finishes ", sampled_finishes.keys(), " boule views ", boule_views.keys())
	var passed := windscreen_views.has(-1.0) and windscreen_views.has(1.0)
	print("West approach snow field and bench ", field_sample, " ", bench_sample)
	passed = passed and field_sample and bench_sample and timber_texture
	print("Trailer film omni samples ", trailer_samples)
	passed = passed and trailer_samples == 1
	print("Dock glass and bench slats ", glass_samples, " ", backrest_sample)
	passed = passed and backrest_sample and glass_samples.size() == 2
	const RailModel := preload("res://environment/road_rail_model.gd")
	print("Arcade and shopping avenue samples ", approach_samples)
	passed = passed and approach_samples.size() == 14 and approach_samples.values().all(func(count): return count == 1)
	print("Road-rail samples ", rail_samples)
	passed = passed and rail_samples.size() == 2
	for tint in [RailModel.FRAME, RailModel.STEEL]:
		passed = passed and rail_samples.get(tint, 0) == 1
	print("Freight samples ", freight_samples)
	for key in [[&"Road tire", false], [&"Road tire", true], [&"Riveted cargo box", true], "soil", "guide"]:
		passed = passed and freight_samples.has(key)
	print("Tree street and omni samples ", tree_samples)
	passed = passed and tree_samples.size() == 7 and tree_samples.get([&"Oak", false], 0) == 1
	for part: StringName in [&"Kajträd", &"Avsmalnande granstam", &"Oregelbundna grengrenar"]:
		for lamp in [false, true]:
			passed = passed and tree_samples.get([part, lamp], 0) == 1
	passed = passed and tower_mesh_samples.size() == 2
	print("Tower live instanced samples ", tower_mesh_samples)
	passed = passed and sampled_finishes.size() == 2 and sampled_line and sampled_equipment and remaining.is_empty()
	passed = passed and boule_views.has([true, false]) and boule_views.has([false, true])
	passed = passed and body_enamel_views.has([true, false]) and body_enamel_views.has([false, true])
	passed = passed and siding_views.has([true, false]) and siding_views.has([false, true])
	print("Material warmup coverage ", body_enamel_views, " ", siding_views)
	print("Lifebuoy light coverage ", lifebuoy_views, " boat=", boat_lifebuoy_views)
	passed = passed and boat_lifebuoy_views == 3
	passed = passed and lifebuoy_views.get("ring", 0) == 3 and lifebuoy_views.get("line", 0) == 3
	for file in ["motorboat_windscreen", "quay_hull_paint", "workboat_deck"]:
		if quay_views.get(file + ".gdshader", 0) != 3:
			print("Unexpected launch/quay light combinations for ", file, ": ", quay_views.get(file + ".gdshader"))
			passed = false
	for file in ["quay_rope", "mooring_buoy_shell", "quay_windsock", "deck_planks", "workboat_tread_plate"]:
		var mask := 15 if file in ["workboat_tread_plate", "mooring_buoy_shell"] else 3
		if quay_views.get(file + ".gdshader", 0) != mask:
			print("Unexpected light combinations for ", file, ": ", quay_views.get(file + ".gdshader"))
			passed = false
	var first_buoy := current_scene.find_child("Mooring buoy", true, false) as MeshInstance3D
	var zinc_eye := first_buoy.get_node_or_null("Mooring eye") as MeshInstance3D if first_buoy else null
	var zinc_finish := zinc_eye.get_active_material(0) as StandardMaterial3D if zinc_eye else null
	passed = passed and zinc_finish != null and zinc_finish.albedo_texture != null and zinc_finish.roughness_texture != null
	print("Street samples ", shader_counts)
	print("Platform samples ", platform)
	passed = passed and platform.has("paint") and platform.has("quay wall")
	passed = passed and platform.has("marks") and platform.has(-1.0) and platform.has(1.0)
	for side in [-1.0, 1.0]:
		passed = passed and platform.has("floor " + str(side))
	print("Plate views ", plate_views.size(), " projector sides ", projector_sides)
	passed = passed and plate_views.size() == 2 and projector_sides.has(-1.0) and projector_sides.has(1.0)
	print("Approach samples ", approach)
	passed = passed and approach.size() == 11 and approach.has("alpha batch")
	var expected := {
		"drain_cast_iron.gdshader": 5,
		"e33_headlamp_glass.gdshader": 2,
		"stroller_basket.gdshader": 2,
		"library_brick.gdshader": 4,
		"library_granite.gdshader": 4,
		"suv_rear_reflector.gdshader": 2,
		"suv_intake_mesh.gdshader": 2,
		"signal_lens.gdshader": 2,
		"scooter_side_reflector.gdshader": 3,
	}
	for file in shader_counts:
		passed = passed and shader_counts[file] == expected.get(file, 1)
	for file in ["basket_perforated_guard", "fire_checker"]:
		passed = passed and quay_views.get(file + ".gdshader", 0) == 8
	for file in ["quay_railing_steel", "tree_grate"]:
		passed = passed and quay_views.get(file + ".gdshader", 0) == 3
	passed = passed and quay_views.get("patrol_boat_chart.gdshader", 0) == 1
	for side in [-1.0, 1.0]:
		passed = passed and street_variants.has(["vertex", side]) and street_variants.has(["alpha", side])
		passed = passed and bakery_batches.has(["rail", side])
		passed = passed and bakery_batches.has([BaseMaterial3D.TRANSPARENCY_DISABLED, side])
	passed = passed and bakery_batches.has([BaseMaterial3D.TRANSPARENCY_ALPHA, -1.0])
	passed = passed and apartment_samples == 1
	print("Apartment samples ", apartment_samples)
	print("Bakery light coverage ", bakery_views)
	for pair in [["water", Vector2i(0, 1)], ["enamel", Vector2i(1, 0)], ["enamel", Vector2i(0, 1)],
			["enamel", Vector2i(1, 1)], ["colors", Vector2i(1, 0)], ["marks", Vector2i(1, 1)]]:
		passed = passed and bakery_views.has(pair)
	print("Bakery batches ", bakery_batches)
	print("Dusk batches ", dusk_batches, " sign passes ", sign_passes)
	passed = passed and dusk_batches.size() == 2 and sign_passes.size() == 8
	current_scene._finish_quit(false, 0 if passed else 1)
