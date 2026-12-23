extends SceneTree
## Independent controller fixture: never writes a machine pose after boarding.
const Nav=preload("res://environment/rink_navigation.gd")
const Ice=preload("res://environment/rink_ice_coverage.gd")
var game
var rink
var deadzone:=.5
var ticks:=0
var travelled:=0.0
var road:Transform3D
var trace:Array=[]
var requested_curve := 0.0
var requested_velocity := 0.0

func _initialize():run.call_deferred()

func controls(curve:float,velocity:float):
	requested_curve = curve
	requested_velocity = velocity
	Input.action_release("ui_left")
	Input.action_release("ui_right")
	if absf(curve)>.0000001:
		Input.action_press("ui_right" if curve>0 else "ui_left",deadzone+(1-deadzone)*absf(curve)/Nav.MAX_CURVATURE)
	Input.action_release("pad_accelerate")
	Input.action_release("pad_brake")
	if velocity>0:Input.action_press("pad_accelerate",minf(1,velocity/2.8))
	elif velocity<0:Input.action_press("pad_brake",minf(1,-velocity/1.4))

var min_gap:=INF
var worst:=Vector3.ZERO
var worst_tick:=0
var contact_points:=PackedVector3Array()
func tick(delta:float):
	var before:Transform3D=rink.machine.transform
	var previous_curve:float=rink.curvature
	var previous_speed:float=rink.drive_speed
	if "--full-city" in OS.get_cmdline_user_args():
		game._process(delta)
	else:
		rink.advance(Vector2(requested_curve / Nav.MAX_CURVATURE, -requested_velocity / (2.8 if requested_velocity > 0 else 1.4)), delta)
	rink._process(delta)
	ticks+=1
	if ticks in [2594, 50000, 107579]:
		print("ROUTE_RESOURCE ticks=", ticks, " nodes=", get_node_count(), " static_bytes=", OS.get_static_memory_usage(), " objects=", Performance.get_monitor(Performance.OBJECT_COUNT))
	var tool=rink.lift.get_child(0)
	if contact_points.is_empty():
		for p in tool.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if absf(p.x)>1.065 and p.z>1.0:
				contact_points.append(p)
		assert(contact_points.size()>20)
	var pose=rink.machine.transform*rink.lift.transform*tool.transform
	for v in contact_points:
		var p=pose*v
		if p.x>29.9 and absf(p.z-4.)<2.1:continue
		var d=Vector2(maxf(0,absf(p.x)-21.5),maxf(0,absf(p.z)-6.5))
		var limit=8.549355 if d.x>0 and d.y>0 else 8.55
		var gap=limit-d.length()
		if gap<min_gap:
			min_gap=gap
			worst_tick=ticks
			worst=p
	assert(rink.pose_allowed(rink.machine.transform,rink.curvature,rink.visuals.service_open()),"Invalid physical pose or turned tyre")
	assert(absf(rink.curvature)<=Nav.MAX_CURVATURE+.000001)
	assert(absf(rink.curvature-previous_curve)<=.9*delta+.00001)
	assert(absf(rink.drive_speed-previous_speed)<=4*delta+.00001)
	var expected:=Nav.moved_pose(before,rink.drive_speed*delta,rink.curvature)
	assert(expected.origin.distance_to(rink.machine.position)<.00015,"Collision stopped a partial step or controller pose jumped")
	assert(game.ambulance.transform==road)
	travelled+=absf(rink.drive_speed)*delta
	if ticks%20==0:trace.append([ticks,rink.machine.position,rink.machine.rotation.y,rink.curvature,rink.drive_speed,rink.coverage.covered_count])

func segment(distance:float,curve:float,label:String):
	controls(curve,0)
	for frame in 40:
		if absf(rink.curvature-curve)<.000001:break
		tick(.05)
	assert(absf(rink.curvature-curve)<.000001)
	var remaining:=absf(distance)
	var limit:=2.8 if distance>0 else 1.4
	for frame in 40000:
		if remaining<.00001:break
		var high:=minf(limit,absf(rink.drive_speed)+.2)
		var low:=0.0
		for search in 28:
			var middle:float=(low+high)*.5
			var steps:=floori(middle/.2)
			var stopping:=.05*(steps*middle-.2*steps*(steps+1)*.5)
			if middle*.05+stopping>remaining:high=middle
			else:low=middle
		controls(curve,signf(distance)*low)
		tick(.05)
		if absf(rink.drive_speed)<.0000001 and remaining>.001:
			printerr("ROUTE_BLOCKED ",label," remaining=",remaining," pose=",rink.machine.transform)
			game._finish_quit(false,1)
			return false
		remaining-=absf(rink.drive_speed)*.05
	controls(curve,0)
	tick(.05)
	assert(remaining<.00001 and is_zero_approx(rink.drive_speed))
	print("CONNECTED_SEGMENT ",label," ticks=",ticks," pivot=",rink.machine.transform*Vector3(0,0,Nav.PIVOT_Z)," heading=",rink.machine.rotation.y," covered=",rink.coverage.covered_count)
	return true

func shift_plan(target:float)->Array:
	# Plan inward from the edge and invert the same reversible commands for
	# approach. Only these private planning transforms are assigned here.
	var pose:Transform3D=rink.machine.transform
	var centre:Vector3=pose*Vector3(0,0,Nav.PIVOT_Z)
	pose.origin.z+=target-centre.z
	var planned:Array=[]
	var radius:=1./Nav.MAX_CURVATURE
	var half_width:=1.066
	var half_length:=2.514
	for cycle in 100:
		var point:Vector3=pose*Vector3(0,0,Nav.PIVOT_Z)
		var remaining:=absf(point.z-centre.z)
		if remaining<.00001:break
		var usable:=15-absf(point.z)-half_width-.02
		assert(usable>0)
		var cap:=.65
		var side:=radius+half_width
		var peak:=sqrt(side*side+half_length*half_length)-side
		if usable<peak:
			cap=asin((side+usable*.75)/sqrt(side*side+half_length*half_length))-atan2(side,half_length)
		var angle:=minf(cap,acos(clampf(1-remaining/(4*radius),-1,1)))
		assert(angle>.00001)
		var forward:Vector3=-pose.basis.z
		var curve:=signf(centre.z-point.z)*signf(forward.x)/radius
		var length:=angle*radius
		for pair in [[length,curve],[length,-curve],[-length,curve],[-length,-curve]]:
			for sample in 8:
				assert(rink.pose_allowed(Nav.moved_pose(pose,pair[0]*(sample+1)/8.,pair[1]),pair[1],true),"Unsafe planned shuffle")
			pose=Nav.moved_pose(pose,pair[0],pair[1])
			planned.append(pair)
	assert(absf((pose*Vector3(0,0,Nav.PIVOT_Z)).z-centre.z)<.0001)
	return planned

func shift(planned:Array,outward:bool,label:String):
	var commands:=planned.duplicate()
	if outward:commands.reverse()
	for pair in commands:
		if not segment(-pair[0] if outward else pair[0],pair[1],label):return false
	return true

func shift_plan_x(target: float) -> Array:
	# Reversible S-turns move sideways while retaining the north heading.
	var pose: Transform3D = rink.machine.transform
	var centre: Vector3 = pose * Vector3(0, 0, Nav.PIVOT_Z)
	pose.origin.x += target - centre.x
	var planned: Array = []
	var radius := 1.0 / Nav.MAX_CURVATURE
	var half_width := 1.066
	var half_length := 2.514
	for cycle in 250:
		var point: Vector3 = pose * Vector3(0, 0, Nav.PIVOT_Z)
		var remaining := absf(point.x - centre.x)
		if remaining < .00001:
			break
		var usable := 30.0 - absf(point.x) - half_width - .02
		assert(usable > 0)
		var side := radius + half_width
		var peak := sqrt(side * side + half_length * half_length) - side
		var cap := .65
		if usable < peak:
			cap = asin((side + usable * .75) / sqrt(side * side + half_length * half_length)) - atan2(side, half_length)
		var angle := minf(cap, acos(clampf(1.0 - remaining / (4.0 * radius), -1.0, 1.0)))
		assert(angle > .00001)
		var forward: Vector3 = -pose.basis.z
		var curve := signf(centre.x - point.x) * -signf(forward.z) / radius
		var length := angle * radius
		for pair in [[length, curve], [length, -curve], [-length, curve], [-length, -curve]]:
			for sample in 8:
				assert(rink.pose_allowed(Nav.moved_pose(pose, pair[0] * (sample + 1) / 8.0, pair[1]), pair[1], true), "Unsafe lateral edge plan")
			pose = Nav.moved_pose(pose, pair[0], pair[1])
			planned.append(pair)
	assert(absf((pose * Vector3(0, 0, Nav.PIVOT_Z)).x - centre.x) < .0001)
	return planned

func lane(row:float,heading:int):
	var plan:=shift_plan(row)
	assert(shift(plan,true,"outward shuffle"))
	var point:Vector3=rink.machine.transform*Vector3(0,0,Nav.PIVOT_Z)
	var high:=28.0
	var low:=0.0
	for search in 30:
		var extent:float=(low+high)*.5
		var pose:Transform3D=rink.machine.transform
		var mirrored:Transform3D=rink.machine.transform
		pose.origin.x+=heading*extent
		mirrored.origin.x-=heading*extent
		if rink.pose_allowed(pose,0,true) and rink.pose_allowed(mirrored,0,true):low=extent
		else:high=extent
	var extent:=low-.012
	assert(extent>18)
	assert(segment(-extent,0,"reverse to lane start"))
	# The felt lowers while creeping, before its rear edge crosses the first
	# near-board cell. This uses the real deployment controller, not a flag.
	controls(0,.0215)
	for frame in 20:tick(.05)
	assert(is_zero_approx(rink.lift.rotation.x))
	assert(segment(extent*2-.0215,0,"forward lane z="+str(row)))
	assert(segment(-extent,0,"reverse to staging"))
	assert(shift(plan,false,"inward shuffle"))
	print("CONNECTED_LANE heading=",heading," row=",row," coverage=",rink.coverage.covered_count,"/",rink.coverage.eligible_count," ticks=",ticks)

func curved_cells_missing()->int:
	var missing:=0
	for row in Ice.HEIGHT:
		for column in Ice.WIDTH:
			var p:=Ice.cell_centre(column,row)
			var q:=p.abs()-Vector2(21.5,6.5)
			if q.x>0 and q.y>0 and q.length()>=7 and q.length()<=8.5 and rink.coverage.inside[row*Ice.WIDTH+column] and not rink.coverage.pixels[row*Ice.WIDTH+column]:missing+=1
	return missing

func straight_edge_cells_missing() -> int:
	var missing := 0
	for row in Ice.HEIGHT:
		for column: int in [0, Ice.WIDTH - 1]:
			var cell: int = row * Ice.WIDTH + column
			if rink.coverage.inside[cell] and not rink.coverage.pixels[cell]:
				missing += 1
	return missing

func edge_passes() -> void:
	assert(segment(3.5 * PI / 2, 1.0 / 3.5, "north facing turn"))
	var west_north_plan := shift_plan_x(-28.78)
	assert(shift(west_north_plan, true, "west edge lateral approach"))
	assert(segment(-8.2, 0, "west northbound start"))
	assert(segment(9.4, 0, "west northbound pass"))
	assert(segment(-4.7, 0, "west return to center"))
	assert(shift(west_north_plan, false, "west edge return"))
	assert(segment(3.5 * PI, 1.0 / 3.5, "face south"))
	var west_south_plan := shift_plan_x(-28.78)
	assert(shift(west_south_plan, true, "west southbound approach"))
	assert(segment(-4.7, 0, "west southbound start"))
	assert(segment(9.4, 0, "west southbound pass"))
	assert(segment(-4.7, 0, "west southbound return"))
	assert(shift(west_south_plan, false, "west southbound leave"))
	var east_south_plan := shift_plan_x(28.78)
	assert(shift(east_south_plan, true, "east southbound approach"))
	assert(segment(-4.7, 0, "east southbound start"))
	assert(segment(9.4, 0, "east southbound pass"))
	assert(segment(-4.7, 0, "east return to center"))
	assert(shift(east_south_plan, false, "east edge return"))
	assert(segment(3.5 * PI, 1.0 / 3.5, "face north"))
	var east_north_plan := shift_plan_x(28.78)
	assert(shift(east_north_plan, true, "east northbound approach"))
	assert(segment(-4.7, 0, "east northbound start"))
	assert(segment(9.4, 0, "east northbound pass"))
	print("CONNECTED_STRAIGHT_EDGES missing=", straight_edge_cells_missing(), " covered=", rink.coverage.covered_count)

func run():
	seed(74)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._start_game()
	game._change_seat()
	rink=game.hockey_rink
	rink.set_process(false)
	game.walker.global_position=rink.machine.find_child("Boarding point",true,false).global_position
	game._change_seat()
	assert(rink.driving)
	road=game.ambulance.transform
	deadzone=0
	for action in ["ui_left","ui_right","ui_up","ui_down"]:deadzone+=InputMap.action_get_deadzone(action)*.25
	tick(.05)
	assert(segment(18.544,0,"enter gate"))
	assert(segment(3.5*PI/2,1./3.5,"interior north turn"))
	assert(segment(7,0,"east upper circle approach"))
	assert(segment(TAU*7.03,1./7.03,"east upper full circle"))
	assert(segment(-13,0,"reverse to east lower circle"))
	assert(segment(TAU*7.03,1./7.03,"east lower full circle"))
	assert(segment(3,0,"east interior connection"))
	assert(segment(3.5*PI/2,-1./3.5,"west turn"))
	assert(segment(21.94,0,"cross rink interior"))
	assert(segment(3.5*PI/2,-1./3.5,"south turn"))
	assert(segment(3,0,"west lower circle approach"))
	assert(segment(TAU*7.03,1./7.03,"west lower full circle"))
	assert(segment(-13,0,"reverse to west upper circle"))
	assert(segment(TAU*7.03,1./7.03,"west upper full circle"))
	assert(segment(3,0,"west interior connection"))
	assert(segment(3.5*PI/2,-1./3.5,"east turn"))
	assert(segment(10.97,0,"central staging"))
	print("ACTUAL CORNERS MINGAP ",min_gap," ",worst_tick," ",worst)
	print("CONNECTED_CORNERS_PASS missing_curved=",curved_cells_missing()," covered=",rink.coverage.covered_count," eligible=",rink.coverage.eligible_count," distance=",travelled," ticks=",ticks)
	if "--edges-only" in OS.get_cmdline_user_args():
		assert(segment(3.5 * PI, 1.0 / 3.5, "interior heading reversal"))
		assert(shift(shift_plan(0), true, "return to central staging"))
		edge_passes()
		assert(straight_edge_cells_missing() == 0)
	elif "--corners-only" not in OS.get_cmdline_user_args():
		for heading in [1,-1]:
			if heading<0:
				assert(segment(3.5*PI,1./3.5,"interior heading reversal"))
				var plan:=shift_plan(0)
				# Current reference is z+7 after the U-turn. Plan relative to
				# its current staging pose, so reverse/inward roles exchange.
				assert(shift(plan,true,"return to central staging"))
			for row in 15:
				lane(lerpf(-13.78,13.78,row/14.),heading)
		edge_passes()
		print("CONNECTED_WHOLE_RINK_RESULT covered=",rink.coverage.covered_count," eligible=",rink.coverage.eligible_count," completed=",rink.completed," distance=",travelled," ticks=",ticks)
		var missing := PackedVector2Array()
		for row in Ice.HEIGHT:
			for column in Ice.WIDTH:
				var cell := row * Ice.WIDTH + column
				if rink.coverage.inside[cell] and not rink.coverage.pixels[cell]:
					missing.append(Ice.cell_centre(column, row))
		print("CONNECTED_MISSING_CELLS ", missing)
		assert(rink.coverage.covered_count==rink.coverage.eligible_count,"Connected physical route left ice cells")
	print("REAL_WING_GAP ",min_gap," at ",worst_tick," p ",worst)
	print("EXIT_PHASE before_trace")
	var file:=FileAccess.open("user://connected-trace.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(trace));file.close()
	print("EXIT_PHASE after_trace")
	controls(0,0)
	print("EXIT_PHASE before_quit")
	quit(0)
	print("EXIT_PHASE after_quit")
