extends SubViewport

# Render offscreen under the splash. Some views need a second draw callback
# after initialization to compile their sampled shaders. The instanced shader
# depends on the sun's cascade mode, even for this small sample.
static func schedule(parent: Node, game: Node) -> void:
	if DisplayServer.get_name() == "headless" or RenderingServer.get_current_rendering_method() != "gl_compatibility":
		return
	if not game.excavator or not game.city_sun:
		return
	var view := new()
	if not view.prepare(game.excavator, game.city_env, game.city_sun):
		view.free()
		return
	# The grab line deforms vertices, so it has its own non-instanced
	# shadow program. Share the actual mesh without moving the quay prop.
	var line := game.get_node_or_null("Marina lifebuoy/Life ring/Grab line") as MeshInstance3D
	if line and line.mesh and game.city_sun.shadow_enabled:
		var sample := MeshInstance3D.new()
		sample.mesh = line.mesh
		sample.position = Vector3(0.85, 0, -3)
		sample.rotation.x = PI * 0.5
		sample.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		view.add_child(sample)
	# The distant police van first needs these two programs during the approach.
	# Use its live finishes so the driver's shader cache matches the current build.
	var street := new()
	street.setup_view(game.city_env, game.city_sun)
	street.add_beam()
	street.sample_platform(game.tram)
	street.sample_road_rail(game.road_rail_job.machine)
	# Only the plain commuter uses the imported finish. The second rider uses dyed knit.
	for actor in game.traffic_data:
		if not actor.get("pedals"):
			continue
		var rider := actor.pedals.rider.find_child("Commuter", true, false) as MeshInstance3D
		if rider and rider.get_active_material(0) is StandardMaterial3D:
			street.sample_surface(rider)
			street.sample_surface(actor.model.find_child("Bicycle rim_001", true, false) as MeshInstance3D)
			break
	# These parked vehicles enter the shopping avenue view outside local light volumes.
	var refuse := game.parked_cars[game.REFUSE] as Node3D
	if refuse:
		street.sample_surface(refuse.find_child("Pressed hopper wear liner", true, false) as MeshInstance3D)
		street.sample_surface(refuse.find_child("Compactor body", true, false) as MeshInstance3D)
	var kitchen := game.parked_cars[game.FOOD_TRUCK] as Node3D
	if kitchen:
		for detail in ["Vent throat", "Rear strap hinge"]:
			street.sample_surface(kitchen.find_child(detail, true, false) as MeshInstance3D)
	var trike := game.parked_cars[game.SHOPPER] as Node3D
	if trike:
		# The ceramic backing is surface zero. Only the printed enamel needs preparation.
		var plate := trike.find_child("Rear registration plate", true, false) as MeshInstance3D
		if plate and plate.mesh and plate.mesh.get_surface_count() > 1:
			street.sample_surface(plate, Vector3(-1.25, 0, -3), plate.get_active_material(1))
	# The Supercar and police indicators share this emissive material variant.
	var car := game.parked_cars[game.AVENTARO] as Node3D
	if car:
		var guide := car.find_child("Continuous headlamp Y light guide", true, false) as MeshInstance3D
		if guide:
			street.sample_surface(guide, Vector3(-1.25, 0, -3), preload("res://scripts/turn_indicators.gd").new().amber)
	var kebab_van := game.get_node_or_null("KebabVan")
	if kebab_van:
		street.sample_surface(kebab_van.find_child("Cab backrest insert", true, false) as MeshInstance3D)
	street.sample_surface(game.get_node_or_null("Surveyed city infill/north_pavilion/Infill pavilion glass") as MeshInstance3D)
	var library := game.get_node_or_null("Biblioteket")
	if library:
		for part in ["Reading room glazing", "Granite lintel"]:
			street.sample_surface(library.find_child(part, true, false) as MeshInstance3D)
	# The rounded hopper and recessed shop panels use different vertex layouts from boxes.
	if game.street_sweeper:
		street.sample_surface(game.street_sweeper.vehicle.get_node_or_null("Tapered collection hopper") as MeshInstance3D)
	var bakery := game.get_node_or_null("Bageriet")
	if bakery:
		street.sample_surface(bakery.find_child("Shop window recess*", true, false) as MeshInstance3D)
	# The west approach sees both crowns outside the reach of local lights.
	street.sample_tree(game.get_node_or_null("StreetTree_00"), 0.8)
	street.sample_tree(game.get_node_or_null("StreetTree_01"), -0.8)
	# The second deciduous mesh first appears on the eastern clinic road.
	street.sample_tree(game.get_node_or_null("StreetTree_02"), 0.0)
	# A headlight reaches the textured apartment windows on the bakery approach.
	for pane in game.apartment_lights:
		if pane.emission_texture == preload("res://environment/apartment_evening.svg"):
			street.sample_batch(pane, Vector3(1.25, 0, -3), false)
			break
	if game.moored_windscreen:
		for x in [-1.25, 1.25]:
			street.sample_material(game.moored_windscreen, Vector3(x, 0, -3))
	var foundation := game.get_node_or_null("Quay stair foundation") as MeshInstance3D
	if foundation and foundation.material_override:
		street.sample_material(foundation.material_override, Vector3(1.25, 0, -3))
	# The eastern approach first sees the telehandler cover outside the spot beam.
	if game.telehandler_job and game.telehandler_job.machine:
		var cover := game.telehandler_job.machine.get_node_or_null("Rounded engine cover") as MeshInstance3D
		street.sample_surface(cover)
	var van := game.get_node_or_null("Polisstationen/PoliceVehicleYard/PoliceMinibus")
	if van:
		# Sample the illuminated yard with and without the nearby spot beam.
		# Use a separate world so the extra lights cannot change equipment variants.
		var yard := new()
		yard.setup_view(game.city_env, game.city_sun)
		var fill := OmniLight3D.new()
		fill.omni_range = 5.0
		yard.add_child(fill)
		yard.add_beam()
		yard.sample_dusk(street)
		yard.sample_approach(game, street)
		# The west approach crosses the truck wheels before the dock lights overlap.
		var truck := game.parked_cars[game.PETERBILD] as Node3D
		if truck:
			var tire := truck.find_child("Road tire", true, false) as MeshInstance3D
			street.sample_surface(tire)
			yard.sample_surface(tire)
			yard.sample_surface(truck.find_child("Riveted cargo box", true, false) as MeshInstance3D)
			yard.sample_surface(truck.find_child("Rear outer corner reflective film", true, false) as MeshInstance3D)
		var overlap := Vector3(1.25, 0, -3)
		if game.soil_finish:
			yard.sample_material(game.soil_finish, overlap)
		if game.warehouse:
			# The standby truck sees the yard lamp alone. The loading truck
			# enters both light volumes as it approaches the dock.
			for truck_name in ["StandbyTruck", "LoadingTruck"]:
				var dock_truck := game.warehouse.get_node_or_null(truck_name) as Node3D
				if dock_truck:
					var window := dock_truck.find_child("Door window", true, false) as MeshInstance3D
					yard.sample_surface(window, overlap if truck_name == "LoadingTruck" else Vector3(-1.25, 0, -3))
			var guide := game.warehouse.find_child("Dock approach guide*", true, false) as MeshInstance3D
			if guide and guide.get_active_material(0):
				yard.sample_material(guide.get_active_material(0), overlap)
		yard.sample_tree(game.get_node_or_null("StreetTree_00"), 0.8)
		yard.sample_tree(game.get_node_or_null("StreetTree_01"), -0.8)
		# The west approach first sees the snow field under a local omni light.
		if game.snow_groomer_job.finish:
			yard.sample_material(game.snow_groomer_job.finish, Vector3(-1.25, 0, -3))
		# Both trailer stripe colours share the same omni-only program.
		yard.sample_material(preload("res://vehicles/trailer_reflective_red.tres"), Vector3(-1.25, 0, -3))
		var sybertrak := game.find_child("teslo_sybertrak", true, false) as Node3D
		var body := sybertrak.find_child("Cab rear bulkhead", true, false) as MeshInstance3D if sybertrak else null
		if body and body.get_active_material(0):
			yard.sample_material(body.get_active_material(0), Vector3(-1.25, 0, -3))
			street.sample_material(body.get_active_material(0), Vector3(1.25, 0, -3))
		var siding := game.get_node_or_null("Kajrestaurangen/Lapped timber cladding") as MultiMeshInstance3D
		if siding and siding.multimesh and siding.multimesh.mesh:
			var wood := siding.multimesh.mesh.surface_get_material(0)
			if wood:
				yard.sample_batch(wood, Vector3(-1.25, 0, -3), siding.multimesh.use_colors)
				street.sample_batch(wood, Vector3(1.25, 0, -3), siding.multimesh.use_colors)
		# The boule balls use a procedural groove shader first seen on this route.
		if not game.boules.is_empty():
			var boule_finish := game.boules[0].material_override as ShaderMaterial
			if boule_finish:
				yard.sample_material(boule_finish, Vector3(-1.25, 0, -3))
				street.sample_material(boule_finish, Vector3(1.25, 0, -3))
		# The seated driver first enters both light volumes during dusk driving.
		# Compile those exact finishes while the splash is still visible.
		var driver := game.road_driver as Node3D
		if driver:
			var reflector := driver.find_child("BackReflector", true, false) as MeshInstance3D
			var source_legs: Array = driver.get_meta("legs", [])
			var source_boot: MeshInstance3D
			if not source_legs.is_empty() and source_legs[0] is Node3D and source_legs[0].get_child_count() > 1:
				source_boot = source_legs[0].get_child(1) as MeshInstance3D
			if reflector and source_boot:
				var finishes: Array[Material] = [
					reflector.get_active_material(0),
					source_boot.get_active_material(0),
					source_boot.get_active_material(1),
				]
				var positions := [Vector3(2.0, -0.85, -3), Vector3(1.5, 0.35, -3), Vector3(1.75, 0.35, -3)]
				for index in finishes.size():
					if not finishes[index]:
						continue
					var sample := MeshInstance3D.new()
					sample.mesh = BoxMesh.new()
					sample.scale = Vector3.ONE * 0.17
					sample.material_override = finishes[index]
					sample.position = positions[index]
					yard.add_child(sample)
		yard.sample_crosswalk(street)
		yard.sample_quay(game, street)
		var buoy := game.find_child("Mooring buoy", true, false) as MeshInstance3D
		if buoy and buoy.material_override:
			yard.sample_material(buoy.material_override, Vector3(-0.45, 0, -2.35))
			yard.sample_material(buoy.material_override, Vector3(1.25, -0.24, -2.65))
			street.sample_material(buoy.material_override, Vector3(1.25, -0.24, -2.65))
		if buoy:
			var zinc_eye := buoy.get_node_or_null("Mooring eye") as MeshInstance3D
			if zinc_eye and zinc_eye.get_active_material(0) is StandardMaterial3D:
				var zinc_finish := zinc_eye.get_active_material(0)
				yard.sample_material(zinc_finish, Vector3(-0.45, 0, -2.35))
				street.sample_material(zinc_finish, Vector3(1.25, -0.24, -2.65))
		var boat_ring := game.get_node_or_null("Kajens passagerarbåt/Lifebuoy -1") as MeshInstance3D
		if boat_ring and boat_ring.mesh:
			var boat_ring_finish := boat_ring.get_active_material(0)
			if boat_ring_finish:
				yard.sample_material(boat_ring_finish, Vector3(-0.15, 0.1, -2.35))
				street.sample_material(boat_ring_finish, Vector3(0.75, 0.1, -2.65))
		var drain_finish: ShaderMaterial
		if game.work_vehicle_yard:
			drain_finish = game.work_vehicle_yard.drain_iron_finish
		if drain_finish:
			yard.sample_material(drain_finish, Vector3(0.45, 0, -2.35))
			yard.sample_material(drain_finish, Vector3(1.25, 0.24, -2.65))
			street.sample_material(drain_finish, Vector3(1.25, 0.24, -2.65))
		var life_ring := game.get_node_or_null("Marina lifebuoy/Life ring") as MeshInstance3D
		var grab_line := game.get_node_or_null("Marina lifebuoy/Life ring/Grab line") as MeshInstance3D
		if life_ring and grab_line:
			var ring_finish := life_ring.get_active_material(0)
			var line_finish := grab_line.get_active_material(0)
			if ring_finish and line_finish:
				yard.sample_material(ring_finish, Vector3(-0.45, 0.7, -2.15))
				yard.sample_material(line_finish, Vector3(0.45, 0.7, -2.15))
				street.sample_material(ring_finish, Vector3(-0.45, 0.7, -2.15))
				street.sample_material(line_finish, Vector3(0.45, 0.7, -2.15))
		yard.sample_tower_offices(game)
		yard.sample_bakery(street, game.water_finish)
		yard.sample_shader(preload("res://environment/library_granite.gdshader"), Vector3(-1.25, 0, -3))
		yard.sample_shader(preload("res://characters/shepherd_coat.gdshader"), Vector3(-1.25, 0, -3))
		for x in [-1.25, 1.25]:
			yard.sample_finish(van, "Headlight projector optic*", Vector3(x, -0.5, -3))
			yard.sample_finish(van, "Rear door reflective panel*", Vector3(x, 0.5, -3))
		yard.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		parent.add_child(yard)
		var defer_release := func() -> void:
			RenderingServer.frame_post_draw.connect(yard.queue_free, CONNECT_ONE_SHOT)
		RenderingServer.frame_post_draw.connect(defer_release, CONNECT_ONE_SHOT)
	# At dusk the facade and reflector also need spot-only and unlit surroundings.
	for x in [-1.25, 1.25]:
		street.sample_shader(preload("res://environment/library_brick.gdshader"), Vector3(x, -0.65, -3))
		street.sample_shader(preload("res://environment/library_granite.gdshader"), Vector3(x, 0, -3))
		street.sample_shader(preload("res://environment/scooter_side_reflector.gdshader"), Vector3(x, 0.65, -3))
	street.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	parent.add_child(street)
	var defer_street_release := func() -> void:
		RenderingServer.frame_post_draw.connect(street.queue_free, CONNECT_ONE_SHOT)
	RenderingServer.frame_post_draw.connect(defer_street_release, CONNECT_ONE_SHOT)
	parent.add_child(view)
	RenderingServer.frame_post_draw.connect(view.queue_free, CONNECT_ONE_SHOT)

# At dusk a street lamp and a headlight can reach the same surface.
# Sample both mesh modes for the two-sided finishes used in city batches.
func sample_dusk(street) -> void:
	for x in [-1.25, 1.25]:
		sample_shader(preload("res://environment/library_brick.gdshader"), Vector3(x, 0, -3))
	for side in [-1, 1]:
		var finish := StandardMaterial3D.new()
		finish.cull_mode = BaseMaterial3D.CULL_DISABLED
		if side > 0:
			preload("res://art/surfaces/model_finish.gd").apply(finish, "brushed")
		var luminous := StandardMaterial3D.new()
		luminous.emission_enabled = true
		if side > 0:
			luminous.cull_mode = BaseMaterial3D.CULL_DISABLED
		for target in [self, street]:
			for center in [-1.25, 1.25]:
				var x: float = center + 0.45 * side
				target.sample_material(finish, Vector3(x, 0, -3))
				target.sample_batch(finish, Vector3(x, 0.4, -3), true)
				target.sample_material(luminous, Vector3(x, -0.4, -3))
	# Use the same engine-owned shader resources as world signs.
	for target in [self, street]:
		for x in [-1.25, 1.25]:
			for both_sides in [false, true]:
				var sign_sample := Label3D.new()
				sign_sample.text = "A"
				sign_sample.double_sided = both_sides
				sign_sample.position = Vector3(x, 0.2 if both_sides else -0.2, -2.6)
				target.add_child(sign_sample)

# The police approach exposes tree cards and batches under overlapping
# lights, then the parked coupe under an omni light alone.
func sample_approach(game: Node, street) -> void:
	var overlap := Vector3(1.25, 0, -3)
	var lamp := Vector3(-1.25, 0, -3)
	for card: QuadMesh in game.distant_tree_meshes.values():
		if card.material:
			sample_material(card.material, overlap)
			break
	sample_shader(preload("res://environment/scooter_side_reflector.gdshader"), overlap)
	sample_batch(StandardMaterial3D.new(), overlap, false)
	# Transparent instances also enter both light volumes on the 100 m approach.
	var alpha := StandardMaterial3D.new()
	alpha.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# Compile the regular mesh variant under both lights before the bakery route.
	sample_material(alpha, overlap)
	sample_batch(alpha, overlap, false)
	var brushed := StandardMaterial3D.new()
	preload("res://art/surfaces/model_finish.gd").apply(brushed, "brushed")
	sample_material(brushed, overlap)
	sample_batch(brushed, overlap, false)
	var translucent := StandardMaterial3D.new()
	translucent.cull_mode = BaseMaterial3D.CULL_DISABLED
	translucent.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	sample_material(translucent, overlap)
	sample_shader(preload("res://environment/kvattro_radiator.gdshader"), lamp)
	if game.rally_coupe_glazing:
		sample_material(game.rally_coupe_glazing, lamp)
	var fabric := StandardMaterial3D.new()
	fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
	fabric.normal_enabled = true
	sample_material(fabric, lamp)
	street.sample_shader(preload("res://environment/bark.gdshader"), lamp)

# On the 130 m bakery route the basket and checker panels enter both
# light volumes. The railing and lit windows use instanced programs.
func sample_bakery(street, water: ShaderMaterial) -> void:
	var distant := Vector3(-1.25, 0, -3)
	var beam := Vector3(1.25, 0, -3)
	# In this viewport the left sample sees a street lamp and the right
	# sees both lights. The street viewport only has the headlight.
	var enamel := StandardMaterial3D.new()
	enamel.cull_mode = BaseMaterial3D.CULL_DISABLED
	enamel.clearcoat_enabled = true
	preload("res://art/surfaces/model_finish.gd").apply(enamel, "paint")
	sample_material(enamel, distant)
	sample_material(enamel, beam)
	street.sample_material(enamel, beam)
	var colors := StandardMaterial3D.new()
	colors.cull_mode = BaseMaterial3D.CULL_DISABLED
	colors.vertex_color_use_as_albedo = true
	colors.vertex_color_is_srgb = true
	sample_material(colors, distant)
	var marks := StandardMaterial3D.new()
	marks.cull_mode = BaseMaterial3D.CULL_DISABLED
	marks.vertex_color_use_as_albedo = true
	marks.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sample_material(marks, beam)
	street.sample_material(water, beam)
	sample_shader(preload("res://environment/basket_perforated_guard.gdshader"), beam)
	sample_shader(preload("res://environment/fire_checker.gdshader"), beam)
	var railing := ShaderMaterial.new()
	railing.shader = preload("res://environment/quay_railing_steel.gdshader")
	var bulbs := StandardMaterial3D.new()
	bulbs.emission_enabled = true
	for at in [distant, beam]:
		street.sample_batch(bulbs, at, false)
		street.sample_batch(railing, at, false)
		street.sample_shader(railing.shader, at)
		street.sample_shader(preload("res://environment/tree_grate.gdshader"), at)
	var lit_glass := StandardMaterial3D.new()
	lit_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lit_glass.emission_enabled = true
	street.sample_batch(lit_glass, distant, false)

# On the 100 m approach the stroller moves from a street lamp into a beam.
# Reuse both existing views so no lights or samples enter the game world.
func sample_crosswalk(street) -> void:
	var lamp := Vector3(-1.25, 0, -3)
	var overlap := Vector3(1.25, 0, -3)
	for at in [lamp, overlap]:
		sample_shader(preload("res://environment/stroller_basket.gdshader"), at)
	sample_shader(preload("res://environment/stroller_tyre.gdshader"), overlap)
	sample_shader(preload("res://environment/city_bus_floor.gdshader"), lamp)
	sample_shader(preload("res://environment/motion_trail.gdshader"), lamp)
	var luminous := StandardMaterial3D.new()
	luminous.cull_mode = BaseMaterial3D.CULL_DISABLED
	luminous.emission_enabled = true
	preload("res://art/surfaces/model_finish.gd").apply(luminous, "brushed")
	sample_material(luminous, overlap)
	sample_material(luminous, lamp)
	street.sample_material(luminous, lamp)
	# The reflective plate leaves the street lamp and enters the headlight alone.
	street.sample_material(luminous, overlap)
	var colors := StandardMaterial3D.new()
	colors.vertex_color_use_as_albedo = true
	sample_batch(colors, overlap, true)
	var srgb := StandardMaterial3D.new()
	srgb.vertex_color_use_as_albedo = true
	srgb.vertex_color_is_srgb = true
	sample_batch(srgb, lamp, true)
	var transparent := srgb.duplicate() as StandardMaterial3D
	transparent.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	street.sample_material(transparent, lamp)

# The bakery approach reveals the quay both inside and outside the headlight beam.
func sample_quay(game: Node, street) -> void:
	var distant := Vector3(-1.25, 0, -3)
	var beam := Vector3(1.25, 0, -3)
	for shader in [preload("res://environment/quay_rope.gdshader"),
			preload("res://environment/mooring_buoy_shell.gdshader"),
			preload("res://environment/quay_windsock.gdshader"),
			preload("res://environment/deck_planks.gdshader")]:
		street.sample_shader(shader, distant)
		street.sample_shader(shader, beam)
	street.sample_shader(preload("res://environment/patrol_boat_chart.gdshader"), distant)
	var plate := preload("res://environment/workboat_tread_plate.gdshader")
	street.sample_shader(plate, distant)
	street.sample_shader(plate, beam)
	# Sample the live launch and quay-boat finishes before they enter the drive view.
	var launch_screen := game.launch.find_child("Spray screen", true, false) as MeshInstance3D if game.launch else null
	var workboat := game.get_node_or_null("Kajens arbetsbåt") as Node3D
	var hull := workboat.get_node_or_null("Rounded workboat hull") as MeshInstance3D if workboat else null
	var deck := workboat.get_node_or_null("Foredeck nonslip panels") as MeshInstance3D if workboat else null
	for part in [launch_screen, hull, deck]:
		if part and part.material_override is ShaderMaterial:
			street.sample_material(part.material_override, distant)
			street.sample_material(part.material_override, beam)
	var colors := StandardMaterial3D.new()
	colors.vertex_color_use_as_albedo = true
	colors.vertex_color_is_srgb = true
	colors.cull_mode = BaseMaterial3D.CULL_FRONT
	for at in [distant, beam]:
		sample_shader(plate, at)
		sample_material(colors, at)
	var lens := StandardMaterial3D.new()
	lens.cull_mode = BaseMaterial3D.CULL_DISABLED
	lens.emission_enabled = true
	lens.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	street.sample_material(lens, beam)

# The platform drive first sees these surfaces beyond local light volumes.
func sample_platform(tram: Node) -> void:
	var distant := Vector3(-1.25, 0, -3)
	sample_shader(preload("res://environment/suv_rear_reflector.gdshader"), distant)
	var logs := ShaderMaterial.new()
	logs.shader = preload("res://environment/timber_end_grain.gdshader")
	logs.set_shader_parameter("grain_map", preload("res://art/surfaces/timber_grain.png"))
	sample_material(logs, distant)
	sample_shader(preload("res://environment/quay_paving.gdshader"), distant)
	# Gauge markings and protective glass share programs across vehicles and pumps.
	var scale_marks := StandardMaterial3D.new()
	scale_marks.cull_mode = BaseMaterial3D.CULL_DISABLED
	scale_marks.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	scale_marks.vertex_color_use_as_albedo = true
	sample_material(scale_marks, distant)
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.clearcoat_enabled = true
	sample_material(glass, distant)
	var beam := Vector3(1.25, 0, -3)
	sample_material(glass, beam)
	var projector := StandardMaterial3D.new()
	projector.clearcoat_enabled = true
	sample_material(projector, distant)
	sample_material(projector, beam)
	var paint := StandardMaterial3D.new()
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.clearcoat_enabled = true
	sample_material(paint, beam)
	for at in [distant, beam]:
		sample_shader(preload("res://environment/signal_lens.gdshader"), at)
	# The canal bridge brings the motorboat and approaching SUV into the headlight beam.
	sample_shader(preload("res://environment/suv_intake_mesh.gdshader"), distant)
	sample_shader(preload("res://environment/suv_intake_mesh.gdshader"), beam)
	sample_shader(preload("res://environment/suv_rear_reflector.gdshader"), beam)
	sample_shader(preload("res://environment/motorboat_deck.gdshader"), beam)
	# The moving headlight alternately illuminates road fittings and parked vehicles.
	for at in [distant, beam]:
		sample_shader(preload("res://environment/drain_cast_iron.gdshader"), at)
		sample_shader(preload("res://environment/e33_headlamp_glass.gdshader"), at)
	if tram:
		# The slats use an instanced program even with the same timber finish.
		var seat := tram.find_child("Bench seat", true, false) as MeshInstance3D
		sample_surface(seat, distant)
		var back := tram.find_child("Bench back slats", true, false) as MultiMeshInstance3D
		if back and back.multimesh:
			var slats := MultiMeshInstance3D.new()
			slats.multimesh = back.multimesh
			slats.scale = Vector3.ONE * .25
			slats.position = distant - back.get_aabb().get_center() * slats.scale
			add_child(slats)
		var floor_panel := tram.find_child("Section floor*", true, false) as MeshInstance3D
		if floor_panel and floor_panel.material_override:
			for at in [distant, beam]:
				sample_material(floor_panel.material_override, at)
	var colored := StandardMaterial3D.new()
	colored.vertex_color_use_as_albedo = true
	sample_batch(colored, distant, true)
	sample_batch(colored, beam, true)
	var alpha := StandardMaterial3D.new()
	alpha.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sample_material(alpha, beam)
	sample_batch(alpha, beam, false)
	sample_batch(alpha, distant, false)

# Keep the live meshes and instancing mode: ordinary mesh samples compile a
# different GLES3 program. This position receives the yard omni but no spot.
func sample_tower_offices(game: Node) -> void:
	var index := 0
	for title in ["Tower office back walls", "Tower office glazing"]:
		var source := game.get_node_or_null("Sjöstadstornet/" + title) as MultiMeshInstance3D
		if not source or not source.multimesh or not source.multimesh.mesh:
			continue
		var batch := MultiMesh.new()
		batch.transform_format = source.multimesh.transform_format
		batch.use_colors = source.multimesh.use_colors
		batch.use_custom_data = source.multimesh.use_custom_data
		batch.mesh = source.multimesh.mesh
		batch.instance_count = 1
		batch.set_instance_transform(0, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.4), Vector3.ZERO))
		if batch.use_colors:
			batch.set_instance_color(0, source.multimesh.get_instance_color(0))
		if batch.use_custom_data:
			batch.set_instance_custom_data(0, source.multimesh.get_instance_custom_data(0))
		var sample := MultiMeshInstance3D.new()
		sample.multimesh = batch
		sample.material_override = source.material_override
		sample.cast_shadow = source.cast_shadow
		sample.position = Vector3(-1.25, -0.5 + float(index), -3)
		add_child(sample)
		index += 1

# The westbound arcade approach first sees these two batches beyond local lights.
func sample_road_rail(machine: Node3D) -> void:
	const RailModel := preload("res://environment/road_rail_model.gd")
	if not machine:
		return
	var chassis := machine.get_node_or_null("Road-rail chassis")
	if not chassis:
		return
	for part in chassis.get_children():
		if part is MeshInstance3D and part.mesh is ArrayMesh:
			var finish := part.material_override as StandardMaterial3D
			if finish and finish.detail_normal and finish.albedo_color in [RailModel.FRAME, RailModel.STEEL]:
				sample_surface(part)

# Preserve the imported vertex format and active finish of a single-surface mesh.
func sample_surface(source: MeshInstance3D, at := Vector3(-1.25, 0, -3), finish: Material = null) -> void:
	if not source or not source.mesh:
		return
	var sample := MeshInstance3D.new()
	sample.mesh = source.mesh
	sample.material_override = finish if finish else source.get_active_material(0)
	var bounds := source.get_aabb()
	sample.scale = Vector3.ONE * (0.6 / bounds.get_longest_axis_size())
	sample.position = at - bounds.get_center() * sample.scale
	add_child(sample)

# Linden and spruce use different vertex layouts for the same shaders.
# Share their live surfaces without copying the distance cards or cone meshes.
func sample_tree(tree: Node, height: float) -> void:
	if not tree:
		return
	for source: MeshInstance3D in tree.find_children("*", "MeshInstance3D", true, false):
		if not source.mesh or not source.mesh.get_surface_count():
			continue
		var finish := source.get_active_material(0) as ShaderMaterial
		if not finish or finish.shader not in [preload("res://environment/bark.gdshader"), preload("res://environment/foliage.gdshader")]:
			continue
		var sample := MeshInstance3D.new()
		sample.mesh = source.mesh
		for surface in source.mesh.get_surface_count():
			sample.set_surface_override_material(surface, source.get_active_material(surface))
		var bounds := source.get_aabb()
		sample.scale = Vector3.ONE * (0.8 / bounds.get_longest_axis_size())
		sample.position = Vector3(-1.25, height, -3) - bounds.get_center() * sample.scale
		add_child(sample)

func sample_batch(finish: Material, at: Vector3, colors: bool) -> void:
	var sample := MultiMeshInstance3D.new()
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = colors
	batch.mesh = BoxMesh.new()
	batch.instance_count = 1
	batch.set_instance_transform(0, Transform3D.IDENTITY)
	sample.multimesh = batch
	sample.material_override = finish
	sample.position = at
	add_child(sample)

func add_beam() -> void:
	var beam := SpotLight3D.new()
	beam.position = Vector3(1.25, 0, -2)
	beam.spot_angle = 30
	beam.spot_range = 1.8
	add_child(beam)

func sample_shader(shader: Shader, at: Vector3) -> void:
	var material := ShaderMaterial.new()
	material.shader = shader
	sample_material(material, at)

func sample_finish(vehicle: Node, pattern: String, at: Vector3) -> void:
	var part := vehicle.find_child(pattern, true, false) as MeshInstance3D
	if not part or not part.get_surface_override_material(0):
		return
	sample_material(part.get_surface_override_material(0), at)

func sample_material(material: Material, at: Vector3) -> void:
	var sample := MeshInstance3D.new()
	sample.mesh = BoxMesh.new()
	sample.scale = Vector3.ONE * 0.6
	sample.material_override = material
	sample.position = at
	add_child(sample)

func prepare(vehicle: Node, environment: Environment, source: DirectionalLight3D) -> bool:
	for part: MultiMeshInstance3D in vehicle.find_children("*", "MultiMeshInstance3D", true, false):
		if not part.multimesh or not part.multimesh.mesh:
			continue
		var finish := part.material_override
		if not finish:
			finish = part.multimesh.mesh.surface_get_material(0)
		if not finish or finish.resource_name != "Brushed equipment metal":
			continue
		setup_view(environment, source)
		sample_batch(finish, Vector3(0, 0, -3), part.multimesh.use_colors)
		return true
	return false

func setup_view(environment: Environment, source: DirectionalLight3D) -> void:
	size = Vector2i(16, 16)
	own_world_3d = true
	render_target_update_mode = SubViewport.UPDATE_ONCE
	var camera := Camera3D.new()
	camera.environment = environment
	add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = source.shadow_enabled
	sun.directional_shadow_mode = source.directional_shadow_mode
	add_child(sun)
