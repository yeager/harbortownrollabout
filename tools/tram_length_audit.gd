extends SceneTree
## Sample a stretched three-section tram envelope on the current routes.
## Pass an exported TramFullLength GLB or "imported" after -- to select the model.
## Add a route name (main/return), offset in metres and output PNG to render a pose.
## Append a signed travel distance to move through a sequence of poses.

const FullTramGeometry := preload("res://scripts/full_tram_geometry.gd")
const FullTramModel := preload("res://scripts/full_tram_model.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var tram = game.tram
	var ratio: float = FullTramGeometry.TARGET_LENGTH/(2.0*(tram.CAR_SPACING+tram.CAB_REACH))
	var spacing: float = tram.CAR_SPACING*ratio
	var half_wheelbase: float = tram.HALF_WHEELBASE*ratio
	var end_reach: float = tram.CAB_REACH*ratio
	var middle_reach := spacing*.5
	var car_size := Vector2(2.5,end_reach+middle_reach)
	var car_center := Vector3(0,0,(middle_reach-end_reach)*.5)
	var body_profiles: Array[PackedVector2Array] = []
	var shell_bottom := INF
	var preview_model: Node3D
	var args := OS.get_cmdline_user_args()
	var model: Node3D
	if not args.is_empty() and args[0] != "imported":
		var document := GLTFDocument.new()
		var state := GLTFState.new()
		if document.append_from_file(args[0],state) != OK:
			quit(1)
			return
		model = document.generate_scene(state) as Node3D
	else:
		model = FullTramModel.Asset.instantiate() as Node3D
	for body_name in ["Centre body","Trailing cab body","Leading cab body"]:
		var shell := model.find_child(body_name,true,false) as MeshInstance3D
		if shell == null:
			model.free()
			quit(1)
			return
		var points := PackedVector2Array()
		for surface in shell.mesh.get_surface_count():
			for vertex: Vector3 in shell.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
				points.append(Vector2(vertex.x,vertex.z))
				shell_bottom = minf(shell_bottom,vertex.y)
		body_profiles.append(Geometry2D.convex_hull(points))
	if args.size() in [4,5]:
		preview_model = model
	else:
		model.free()
	var platform_poses: Array[Transform3D] = []
	var platform_sizes: Array[Vector2] = []
	var platform_tops: Array[float] = []
	for station: Node3D in tram.stations:
		var deck: MeshInstance3D = station.get_node("Island platform")
		var bounds := deck.get_aabb()
		var pose := deck.global_transform
		pose.origin = pose * bounds.get_center()
		platform_poses.append(pose)
		platform_sizes.append(Vector2(bounds.size.x,bounds.size.z))
		platform_tops.append(pose.origin.y+bounds.size.y*.5)
	var full_route_poses: Array[Array] = []
	for route: Curve3D in [tram.track,tram.return_track]:
		if preview_model != null and (args[1] == "return") != (route == tram.return_track):
			continue
		var route_poses: Array[Transform3D] = []
		full_route_poses.append(route_poses)
		var max_angle := 0.0
		var full_joint_angle := 0.0
		var full_joint_location := Vector3.ZERO
		var maximum_spacing_error := 0.0
		var maximum_axle_error := 0.0
		var maximum_bogie_yaw := 0.0
		var maximum_bogie_shift := 0.0
		var tightest_position := Vector3.ZERO
		var overlapping_stations: Dictionary[String, bool] = {}
		var span := route.get_baked_length()
		var minimum_platform_gap := INF
		var full_platform_gap := INF
		var closest_full_station := ""
		var closest_full_offset := 0.0
		var maximum_outline_overlap := 0.0
		var minimum_vertical_gap := INF
		if preview_model != null:
			var travel := args[4].to_float() if args.size() == 5 else 0.0
			await render_pose(game,preview_model,route,args[2].to_float(),travel,args[3])
			return
		for sample in ceili(span*4):
			var offset := sample*.25
			var first: Transform3D = tram._tram_car_pose(route,offset,half_wheelbase)
			var second: Transform3D = tram._tram_car_pose(route,offset-spacing,half_wheelbase)
			var angle := first.basis.z.angle_to(second.basis.z)
			var pose := FullTramGeometry.full_train_pose(route,offset,span)
			var full_footprints: Array[Transform3D] = pose.footprints
			var bogie_centers: Array[Vector3] = pose.bogie_centers
			var body_axes: Array[Vector3] = pose.body_axes
			var middle := full_footprints[0]
			maximum_spacing_error = maxf(maximum_spacing_error,
				absf(bogie_centers[0].distance_to(bogie_centers[1])-FullTramGeometry.INNER_BOGIE_SPACING))
			for end in range(1,3):
				var side := -1.0 if end == 1 else 1.0
				var hinge := middle.origin-middle.basis.z*(side*FullTramGeometry.HINGE_OFFSET)
				maximum_spacing_error = maxf(maximum_spacing_error,
					absf(bogie_centers[end+1].distance_to(hinge)-FullTramGeometry.HINGE_TO_OUTER_BOGIE))
				var full_angle := (-middle.basis.z).angle_to(body_axes[end+1])
				if full_angle > full_joint_angle:
					full_joint_angle = full_angle
					full_joint_location = hinge
			for bogie_index in bogie_centers.size():
				var center := bogie_centers[bogie_index]
				var rail_pose := FullTramGeometry.bogie_pose(route,center,span)
				var forward := -rail_pose.basis.z
				maximum_bogie_shift = maxf(maximum_bogie_shift,center.distance_to(rail_pose.origin))
				maximum_bogie_yaw = maxf(maximum_bogie_yaw,forward.angle_to(body_axes[bogie_index]))
				for side: float in [-1.0,1.0]:
					var axle := rail_pose.origin+forward*(FullTramGeometry.BOGIE_HALF_WHEELBASE*side)
					maximum_axle_error = maxf(maximum_axle_error,axle.distance_to(route.get_closest_point(axle)))
			route_poses.append_array(full_footprints)
			# Include the joint gap in these rectangular envelopes. This
			# deliberately encloses the tapered ends of the actual shells.
			for body in full_footprints.size():
				var reach: float = FullTramGeometry.FULL_BODY_LENGTHS[body]
				for i in platform_poses.size():
					var gap := projected_gap(full_footprints[body],
						Vector2(FullTramGeometry.FULL_BODY_WIDTH,reach),platform_poses[i],platform_sizes[i])
					if gap <= 0.0 and not body_profiles.is_empty():
						var shell_pose := FullTramGeometry.exported_shell_pose(full_footprints[body],body)
						var area := outline_overlap(body_profiles[body],shell_pose,
							platform_poses[i],platform_sizes[i])
						if area > 0.0:
							maximum_outline_overlap = maxf(area,maximum_outline_overlap)
							minimum_vertical_gap = minf(minimum_vertical_gap,
								shell_pose.origin.y+shell_bottom-platform_tops[i])
					if gap < full_platform_gap:
						full_platform_gap = gap
						closest_full_station = tram.STATION_NAMES[i]
						closest_full_offset = offset
			if angle > max_angle:
				max_angle = angle
				tightest_position = first.origin.lerp(second.origin,.5)
			for end in [-1,1]:
				var footprint := first
				footprint.origin = first * (car_center*end)
				for i in platform_poses.size():
					var gap := projected_gap(footprint,car_size,platform_poses[i],platform_sizes[i])
					minimum_platform_gap = minf(minimum_platform_gap,gap)
					if gap <= 0.0:
						overlapping_stations[tram.STATION_NAMES[i]] = true
		print("%s, %.1f m: joint %.1f degrees near %s; platform clearance %.3f m; overlaps %s" % [
			"Main route" if route == tram.track else "Return route",
			span,rad_to_deg(max_angle),tightest_position,minimum_platform_gap,overlapping_stations.keys()])

		print("Four-bogie layout: joint %.1f degrees near %s; maximum spacing error %.3f mm" % [
			rad_to_deg(full_joint_angle),full_joint_location,maximum_spacing_error*1000])
		print("Four-bogie layout: maximum axle error %.1f mm; maximum bogie yaw %.1f degrees; maximum bogie center shift %.1f mm" % [
			maximum_axle_error*1000,rad_to_deg(maximum_bogie_yaw),maximum_bogie_shift*1000])
		print("Four-bogie platform envelope: %.3f m at %s, route offset %.2f m" % [
			full_platform_gap,closest_full_station,closest_full_offset])
		if not body_profiles.is_empty():
			print("Exported shell outlines: max plan overlap %.3f m²; min shell-to-deck vertical gap on overlap %.3f m" % [
				maximum_outline_overlap,minimum_vertical_gap])
		if maximum_spacing_error > .001:
			push_error("A full-length tram bogie did not reach its fixed mounting distance.")
			quit(1)
			return

	var main_route: Curve3D = tram.track
	var return_route: Curve3D = tram.return_track
	var return_span := return_route.get_baked_length()
	var meeting_gap := INF
	var meeting_location := Vector3.ZERO
	# Both directions can reach a given segment at different times. Compare nearby
	# end-car poses independently instead of assuming they meet only at stations.
	for sample in ceili(main_route.get_baked_length()*4):
		var main_car: Transform3D = tram._tram_car_pose(main_route,sample*.25,half_wheelbase)
		var nearby := return_route.get_closest_offset(main_car.origin)
		for step in range(-64,65):
			var return_offset := fposmod(nearby+step*.25,return_span)
			var return_car: Transform3D = tram._tram_car_pose(return_route,return_offset,half_wheelbase)
			for main_end in [-1,1]:
				for return_end in [-1,1]:
					var main_footprint := main_car
					var return_footprint := return_car
					main_footprint.origin = main_car * (car_center*main_end)
					return_footprint.origin = return_car * (car_center*return_end)
					var gap := projected_gap(main_footprint,car_size,return_footprint,car_size)
					if gap < meeting_gap:
						meeting_gap = gap
						meeting_location = main_footprint.origin.lerp(return_footprint.origin,.5)
	print("Opposing end-car footprints: smallest separating projection %.3f m near %s" % [meeting_gap,meeting_location])
	audit_full_meetings(full_route_poses[0],full_route_poses[1],body_profiles)
	game._finish_quit(false)

func render_pose(game: Node, model: Node3D, route: Curve3D,
		offset: float, travel: float, output: String) -> void:
	var tram = game.tram
	for car: Node3D in tram.sections+tram.return_sections:
		car.hide()
	for joint: Node3D in tram.gangways+tram.return_gangways:
		joint.hide()
	for layer in game.find_children("*","CanvasLayer",true,false):
		layer.hide()
	var train := FullTramModel.new()
	tram.add_child(train)
	if not train.configure(model):
		push_error("Missing car, doors, bogies or axles on the full-length tram.")
		quit(1)
		return

	var displays: Array[Label3D] = []
	for shell in train.cars:
		var name := String(shell.name)
		if name != "Centre body":
			var glass := shell.find_child("Destination display glass*", false, false) as MeshInstance3D
			if glass == null:
				push_error("Missing destination glass on " + name)
				quit(1)
				return
			var bounds := glass.get_aabb()
			var front := -1.0 if name == "Leading cab body" else 1.0
			var center := bounds.get_center()
			center.z = (bounds.position.z if front < 0 else bounds.end.z) - front * .20 * bounds.size.y * .5 + front * .008
			var display: Label3D = tram.sign_at(glass, "", center, PI if front < 0 else 0.0, .0025)
			display.rotation.x = -atan(.20)
			display.modulate = Color("#ffc268")
			display.outline_size = 0
			display.set_meta("design_pixel_size", display.pixel_size)
			display.set_meta("available_width", bounds.size.x * .85)
			displays.append(display)
	var axles := train.axles
	var axle_offsets := PackedFloat32Array()
	var axle_travel := PackedFloat32Array()
	axle_offsets.resize(axles.size())
	axle_travel.resize(axles.size())
	var single_axle: Array[Node3D] = []

	var span := route.get_baked_length()
	var returning: bool = route == tram.return_track
	var stop_offsets: Array[float] = tram.return_stops if returning else tram.stops
	var boarding_deck: MeshInstance3D
	var boarding_offset := 0.0
	if is_zero_approx(travel):
		var boarding_stations: Array = tram.MEETING_STATIONS if returning else range(tram.stations.size())
		for index: int in boarding_stations:
			var deck: MeshInstance3D = tram.stations[index].get_node("Island platform")
			var center: Vector3 = tram.to_local(deck.to_global(deck.get_aabb().get_center()))
			var platform_offset := route.get_closest_offset(center)
			if FullTramGeometry.at_platform_stop(route, offset, platform_offset, 0.0):
				boarding_deck = deck
				boarding_offset = platform_offset
				break
	var steps := ceili(absf(travel)/.30)
	for step in range(steps+1):
		var distance := minf(step*.30,absf(travel))*signf(travel)
		var next := 0
		var nearest := INF
		for i in stop_offsets.size():
			var remaining := fposmod((stop_offsets[i] - offset - distance) * (-1.0 if travel < 0 else 1.0), span)
			if remaining < nearest:
				next = i
				nearest = remaining
		var station_index: int = tram.MEETING_STATIONS[next] if returning else next
		for display in displays:
			display.text = tram.STATION_NAMES[station_index]
			game._fit_world_sign(display)
		var pose := train.place(route, offset + distance, span)
		var footprints: Array[Transform3D] = pose.footprints
		train.doors.pose(route, offset + distance, boarding_offset, absf(travel), boarding_deck, 1.0)
		for index in axles.size():
			var axle := axles[index]
			var rail_offset := route.get_closest_offset(tram.to_local(axle.global_position))
			if step > 0:
				# Use each axle's own path distance, including across the loop seam.
				var advance := wrapf(rail_offset-axle_offsets[index],-span*.5,span*.5)
				axle_travel[index] += advance
				single_axle.assign([axle])
				var bogie := axle.get_parent() as Node3D
				game._roll_wheels(single_axle,advance,-bogie.global_basis.z)
			axle_offsets[index] = rail_offset
		var middle := footprints[0]
		var target: Vector3 = tram.to_global(middle.origin)
		game.camera.global_position = target+Vector3(15,18,14)
		game.camera.look_at(target+Vector3.UP)
		await RenderingServer.frame_post_draw

	for index in axles.size():
		var roll := Vector3.UP.signed_angle_to(axles[index].basis.y,Vector3.RIGHT)
		if absf(wrapf(roll+axle_travel[index]/FullTramGeometry.FULL_WHEEL_RADIUS,-PI,PI)) > .002:
			push_error("A tram wheelset did not roll with its signed track distance.")
			quit(1)
			return
	var result := root.get_texture().get_image().save_png(output)
	if result != OK:
		push_error("Could not save tram preview.")
		quit(1)
		return
	print("Rendered %d full-length tram poses over %.1f m to %s" % [steps+1,travel,output])
	print("Verified signed rotation of all eight wheelsets.")
	game._finish_quit(false)

func audit_full_meetings(main_poses: Array, return_poses: Array,
		profiles: Array[PackedVector2Array]) -> void:
	var minimum_gap := INF
	var max_overlap := 0.0
	var worst_offsets := Vector2.ZERO
	# Try all independently sampled positions on both routes. The middle
	# origins bound each train's entire footprint within 16 m.
	for main_index in range(0,main_poses.size(),3):
		var main_center: Vector3 = main_poses[main_index].origin
		for return_index in range(0,return_poses.size(),3):
			if main_center.distance_squared_to(return_poses[return_index].origin) > 34.0*34.0:
				continue
			for i in 3:
				var first: Transform3D = main_poses[main_index+i]
				for j in 3:
					var second: Transform3D = return_poses[return_index+j]
					if first.origin.distance_squared_to(second.origin) > 13.0*13.0:
						continue
					var gap := projected_gap(first,Vector2(FullTramGeometry.FULL_BODY_WIDTH,FullTramGeometry.FULL_BODY_LENGTHS[i]),
						second,Vector2(FullTramGeometry.FULL_BODY_WIDTH,FullTramGeometry.FULL_BODY_LENGTHS[j]))
					if gap < minimum_gap:
						minimum_gap = gap
						worst_offsets = Vector2(main_index/3.0,return_index/3.0)*.25
					if gap <= 0.0 and not profiles.is_empty():
						var relative := FullTramGeometry.exported_shell_pose(second,j).affine_inverse()*FullTramGeometry.exported_shell_pose(first,i)
						var area := overlap_area(transform_outline(profiles[i],relative),
							transform_outline(profiles[j],Transform3D.IDENTITY))
						max_overlap = maxf(area,max_overlap)
	print("Opposing four-bogie envelopes: minimum projection %.3f m at route offsets %s" % [
		minimum_gap,worst_offsets])
	if not profiles.is_empty():
		print("Opposing exported shell outlines: max plan overlap %.3f m²" % max_overlap)

func outline_overlap(profile: PackedVector2Array, shell_pose: Transform3D,
		platform_pose: Transform3D, size: Vector2) -> float:
	var half := size*.5
	var deck := PackedVector2Array([-half,Vector2(half.x,-half.y),half,Vector2(-half.x,half.y)])
	return overlap_area(transform_outline(profile,platform_pose.affine_inverse()*shell_pose),deck)

func transform_outline(profile: PackedVector2Array, pose: Transform3D) -> PackedVector2Array:
	var outline := PackedVector2Array()
	# convex_hull repeats its first vertex at the end.
	for index in profile.size()-1:
		var point := profile[index]
		var local := pose * Vector3(point.x,0,point.y)
		outline.append(Vector2(local.x,local.z))
	return outline

func overlap_area(first: PackedVector2Array, second: PackedVector2Array) -> float:
	var area := 0.0
	for polygon in Geometry2D.intersect_polygons(first,second):
		for index in polygon.size():
			area += polygon[index].cross(polygon[(index+1)%polygon.size()])*.5
	return absf(area)

func projected_gap(first: Transform3D, first_size: Vector2, second: Transform3D, second_size: Vector2) -> float:
	var offset := second.origin-first.origin
	var gap := -INF
	for axis in [first.basis.x,first.basis.z,second.basis.x,second.basis.z]:
		var first_reach := absf(axis.dot(first.basis.x))*first_size.x + absf(axis.dot(first.basis.z))*first_size.y
		var second_reach := absf(axis.dot(second.basis.x))*second_size.x + absf(axis.dot(second.basis.z))*second_size.y
		gap = maxf(gap,absf(axis.dot(offset))-(first_reach+second_reach)*.5)
	return gap
