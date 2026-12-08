extends SceneTree
## Sample a stretched three-section tram envelope on the current routes.
## Pass an exported TramFullLength GLB after -- to also check shell outlines.
## Add a route name (main/return), offset in metres and output PNG to render a pose.
## Append a signed travel distance to move through a sequence of poses.

const TARGET_LENGTH := 30.8
const INNER_BOGIE_SPACING := 5.70
const HINGE_OFFSET := 5.35
const HINGE_TO_OUTER_BOGIE := 4.25
const BOGIE_HALF_WHEELBASE := .90
const FULL_WHEEL_RADIUS := .315
const FULL_BODY_WIDTH := 2.65
const END_BODY_REACH := TARGET_LENGTH*.5-HINGE_OFFSET
const FULL_BODY_LENGTHS := [HINGE_OFFSET*2,END_BODY_REACH,END_BODY_REACH]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var tram = game.tram
	var ratio: float = TARGET_LENGTH/(2.0*(tram.CAR_SPACING+tram.CAB_REACH))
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
	if not args.is_empty():
		var document := GLTFDocument.new()
		var state := GLTFState.new()
		if document.append_from_file(args[0],state) != OK:
			quit(1)
			return
		var model := document.generate_scene(state)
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
			var pose := full_train_pose(route,offset,span)
			var full_footprints: Array[Transform3D] = pose.footprints
			var bogie_centers: Array[Vector3] = pose.bogie_centers
			var body_axes: Array[Vector3] = pose.body_axes
			var middle := full_footprints[0]
			maximum_spacing_error = maxf(maximum_spacing_error,
				absf(bogie_centers[0].distance_to(bogie_centers[1])-INNER_BOGIE_SPACING))
			for end in range(1,3):
				var side := -1.0 if end == 1 else 1.0
				var hinge := middle.origin-middle.basis.z*(side*HINGE_OFFSET)
				maximum_spacing_error = maxf(maximum_spacing_error,
					absf(bogie_centers[end+1].distance_to(hinge)-HINGE_TO_OUTER_BOGIE))
				var full_angle := (-middle.basis.z).angle_to(body_axes[end+1])
				if full_angle > full_joint_angle:
					full_joint_angle = full_angle
					full_joint_location = hinge
			for bogie_index in bogie_centers.size():
				var center := bogie_centers[bogie_index]
				var rail_pose := bogie_pose(route,center,span)
				var forward := -rail_pose.basis.z
				maximum_bogie_shift = maxf(maximum_bogie_shift,center.distance_to(rail_pose.origin))
				maximum_bogie_yaw = maxf(maximum_bogie_yaw,forward.angle_to(body_axes[bogie_index]))
				for side: float in [-1.0,1.0]:
					var axle := rail_pose.origin+forward*(BOGIE_HALF_WHEELBASE*side)
					maximum_axle_error = maxf(maximum_axle_error,axle.distance_to(route.get_closest_point(axle)))
			route_poses.append_array(full_footprints)
			# Include the joint gap in these rectangular envelopes. This
			# deliberately encloses the tapered ends of the actual shells.
			for body in full_footprints.size():
				var reach: float = FULL_BODY_LENGTHS[body]
				for i in platform_poses.size():
					var gap := projected_gap(full_footprints[body],
						Vector2(FULL_BODY_WIDTH,reach),platform_poses[i],platform_sizes[i])
					if gap <= 0.0 and not body_profiles.is_empty():
						var shell_pose := exported_shell_pose(full_footprints[body],body)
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

func full_train_pose(route: Curve3D, offset: float, span: float) -> Dictionary:
	var half_arc := inner_bogie_half_arc(route,offset,span)
	var front := sample_track(route,offset+half_arc,span)
	var rear := sample_track(route,offset-half_arc,span)
	var center := (front+rear)*.5
	var forward := rear.direction_to(front)
	var bogie_centers: Array[Vector3] = [rear,front]
	var body_axes: Array[Vector3] = [forward,forward]
	var footprints: Array[Transform3D] = [Transform3D(Basis.looking_at(forward),center)]
	for side: float in [-1.0,1.0]:
		var hinge := center+forward*(side*HINGE_OFFSET)
		var bogie := outer_bogie_point(route,offset,span,hinge,side)
		var outward := hinge.direction_to(bogie)
		footprints.append(Transform3D(Basis.looking_at(outward),hinge+outward*END_BODY_REACH*.5))
		bogie_centers.append(bogie)
		body_axes.append(outward*side)
	return {"footprints":footprints,"bogie_centers":bogie_centers,"body_axes":body_axes}

func render_pose(game: Node, model: Node3D, route: Curve3D,
		offset: float, travel: float, output: String) -> void:
	var tram = game.tram
	for car: Node3D in tram.sections+tram.return_sections:
		car.hide()
	for joint: Node3D in tram.gangways+tram.return_gangways:
		joint.hide()
	for layer in game.find_children("*","CanvasLayer",true,false):
		layer.hide()
	tram.add_child(model)

	var shells: Array[Node3D] = []
	var bogies: Array[Node3D] = []
	var bogie_rest: Array[Transform3D] = []
	for name in ["Centre body","Trailing cab body","Leading cab body"]:
		var shell := model.find_child(name,true,false) as Node3D
		shells.append(shell)
		for bogie: Node3D in shell.find_children("*motor bogie","Node3D",true,false):
			bogies.append(bogie)
			bogie_rest.append(bogie.transform)

	var axles: Array[Node3D] = []
	for bogie in bogies:
		for axle: Node3D in bogie.find_children("TramWheelset*","Node3D",true,false):
			axle.set_meta("radius",FULL_WHEEL_RADIUS)
			axles.append(axle)
	if axles.size() != 8:
		push_error("Expected eight wheelsets in the full-length tram.")
		quit(1)
		return
	var axle_offsets := PackedFloat32Array()
	var axle_travel := PackedFloat32Array()
	axle_offsets.resize(axles.size())
	axle_travel.resize(axles.size())
	var single_axle: Array[Node3D] = []

	var passage_parts: Array[MeshInstance3D] = []
	var passage_rest: Array[Transform3D] = []
	var passage_meshes: Array[Mesh] = []
	for part in model.get_children():
		if part.name.begins_with("Inter-car bellows") or part.name.begins_with("Gangway bridge plate"):
			passage_parts.append(part)
			passage_rest.append(part.transform)
			passage_meshes.append(part.mesh)

	var span := route.get_baked_length()
	var steps := ceili(absf(travel)/.30)
	for step in range(steps+1):
		var distance := minf(step*.30,absf(travel))*signf(travel)
		var pose := full_train_pose(route,offset+distance,span)
		var footprints: Array[Transform3D] = pose.footprints
		for body in shells.size():
			shells[body].transform = exported_shell_pose(footprints[body],body)
		for index in bogies.size():
			var bogie := bogies[index]
			bogie.transform = bogie_rest[index]
			var rail_pose := bogie_pose(route,tram.to_local(bogie.global_position),span)
			bogie.global_transform = tram.global_transform*rail_pose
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
		for index in passage_parts.size():
			var part := passage_parts[index]
			var rest := passage_rest[index]
			var side := signf(rest.origin.z)
			var body := 1 if side > 0 else 2
			var outer := exported_shell_pose(footprints[body],body)
			part.transform = middle*rest
			if part.name.begins_with("Inter-car bellows"):
				part.mesh = passage_meshes[index]
				bend_bellows(part,middle.basis,outer.basis,side)
			else:
				part.basis = bridge_plate_basis(middle.basis,outer.basis)
		var target: Vector3 = tram.to_global(middle.origin)
		game.camera.global_position = target+Vector3(15,18,14)
		game.camera.look_at(target+Vector3.UP)
		await RenderingServer.frame_post_draw

	for index in axles.size():
		var roll := Vector3.UP.signed_angle_to(axles[index].basis.y,Vector3.RIGHT)
		if absf(wrapf(roll+axle_travel[index]/FULL_WHEEL_RADIUS,-PI,PI)) > .002:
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

func bridge_plate_basis(middle: Basis, outer: Basis) -> Basis:
	var angle := middle.z.angle_to(outer.z)
	# Preview the overlap of a sliding bridge with both saloon floors.
	var extension := 1.27+.45*sin(minf(angle*3.2,PI*.5))
	return middle.slerp(outer,.5).scaled_local(Vector3(1,1,extension))

func bend_bellows(part: MeshInstance3D, middle: Basis, outer: Basis, side: float) -> void:
	var source := part.mesh
	var bent := ArrayMesh.new()
	# Match the flared mounting rings generated by Blender. The middle-side
	# ring stays fixed while the other ring follows the adjacent body.
	var relative := middle.inverse()*outer
	var flare := tan(deg_to_rad(22.5))
	for surface in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for index in vertices.size():
			var point := vertices[index]
			var extent := maxf(.161,absf(point.x)*flare+.035)
			var weight := clampf(.5+side*point.z/(2*extent),0,1)
			vertices[index] = point.lerp(relative*point,weight)
			normals[index] = normals[index].lerp(relative*normals[index],weight).normalized()
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_TANGENT] = null
		bent.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		bent.surface_set_material(surface,source.surface_get_material(surface))
	part.mesh = bent

func bogie_pose(route: Curve3D, center: Vector3, span: float) -> Transform3D:
	var offset := route.get_closest_offset(center)
	var first := sample_track(route,offset-BOGIE_HALF_WHEELBASE,span)
	var last := sample_track(route,offset+BOGIE_HALF_WHEELBASE,span)
	return Transform3D(Basis.looking_at(first.direction_to(last)),(first+last)*.5)

func sample_track(route: Curve3D, offset: float, span: float) -> Vector3:
	return route.sample_baked(fposmod(offset,span))

# Arc distance is longer than the fixed bogie spacing on a bend.
func inner_bogie_half_arc(route: Curve3D, offset: float, span: float) -> float:
	var lower := INNER_BOGIE_SPACING*.5
	var upper := HINGE_OFFSET
	for iteration in 16:
		var step := (lower+upper)*.5
		var forward := sample_track(route,offset+step,span)
		var backward := sample_track(route,offset-step,span)
		if forward.distance_to(backward) < INNER_BOGIE_SPACING:
			lower = step
		else:
			upper = step
	return (lower+upper)*.5

# The end body shares the hinge with the middle body. Place its bogie
# on the rail at the model's fixed hinge-to-bogie distance.
func outer_bogie_point(route: Curve3D, offset: float, span: float,
		hinge: Vector3, direction: float) -> Vector3:
	var lower := HINGE_OFFSET
	var upper := 15.0
	for iteration in 16:
		var step := (lower+upper)*.5
		var point := sample_track(route,offset+direction*step,span)
		if point.distance_to(hinge) < HINGE_TO_OUTER_BOGIE:
			lower = step
		else:
			upper = step
	return sample_track(route,offset+direction*(lower+upper)*.5,span)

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
					var gap := projected_gap(first,Vector2(FULL_BODY_WIDTH,FULL_BODY_LENGTHS[i]),
						second,Vector2(FULL_BODY_WIDTH,FULL_BODY_LENGTHS[j]))
					if gap < minimum_gap:
						minimum_gap = gap
						worst_offsets = Vector2(main_index/3.0,return_index/3.0)*.25
					if gap <= 0.0 and not profiles.is_empty():
						var relative := exported_shell_pose(second,j).affine_inverse()*exported_shell_pose(first,i)
						var area := overlap_area(transform_outline(profiles[i],relative),
							transform_outline(profiles[j],Transform3D.IDENTITY))
						max_overlap = maxf(area,max_overlap)
	print("Opposing four-bogie envelopes: minimum projection %.3f m at route offsets %s" % [
		minimum_gap,worst_offsets])
	if not profiles.is_empty():
		print("Opposing exported shell outlines: max plan overlap %.3f m²" % max_overlap)

func exported_shell_pose(footprint: Transform3D, body: int) -> Transform3D:
	if body > 0:
		var outward := -footprint.basis.z
		# The Blender shell origin is 5.10 m outboard of the hinge.
		footprint.origin += outward*(5.10-END_BODY_REACH*.5)
		if body == 1:
			footprint.basis = Basis.looking_at(-outward)
	return footprint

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
