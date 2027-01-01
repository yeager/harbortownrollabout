extends SceneTree
## Exact old-function differential; helper timings are not rendered FPS.
const Oracle=preload('res://tests/fixtures/walker_bounds_before.gd')
var checks:=0
func _initialize() -> void: run.call_deferred()
func check(game,oracle) -> Array[Rect2]:
	oracle.parked_cars=game.parked_cars; oracle.parked_footprints=game.parked_footprints
	var expected:Array[Rect2]=oracle._walker_parked_bounds()
	var current:Array[Rect2]=game._walker_parked_bounds()
	assert(current==expected,'Cached bounds differ from the frozen original')
	checks+=current.size()
	return current
func run() -> void:
	var game=preload('res://main.tscn').instantiate();root.add_child(game)
	game.set_process(false);game.set_physics_process(false)
	var oracle=Oracle.new()
	var car:Node3D=game.parked_cars[0]
	var pose:=car.transform;var footprint:Rect2=game.parked_footprints[0]
	var parent_pose:Transform3D=game.transform
	var first:=check(game,oracle);var retained:=first.duplicate()
	for i in 64: assert(check(game,oracle)==retained)
	assert(not is_same(first,game._walker_parked_bounds()))
	first[0]=Rect2(999,999,1,1)
	assert(check(game,oracle)==retained,'Caller mutation leaked into the cache')
	# Each edit must invalidate independently before another frame runs.
	game.parked_footprints[0] = footprint.grow(.35)
	check(game, oracle)
	game.parked_footprints[0] = footprint
	check(game, oracle)
	car.position.z += 3.0
	game._visible_parked_bounds()
	check(game, oracle)
	car.transform = pose
	check(game, oracle)
	var other_parent := Node3D.new()
	root.add_child(other_parent)
	car.reparent(other_parent, false)
	check(game, oracle)
	other_parent.position.x += 8.0
	check(game, oracle)
	car.reparent(game, false)
	other_parent.free()
	check(game, oracle)
	for state in 24:
		car.transform=Transform3D(Basis.from_euler(Vector3(.17 if state%4==1 else 0,state*.29,.11 if state%4==2 else 0)),Vector3(state*7-80,state*.1,state*-3+25))
		car.scale=Vector3(-1.0 if state%5==1 else 1.2,1,.8)
		game.parked_footprints[0]=footprint.grow(state*.017)
		car.visible=state%2==0
		var snapshot:=check(game,oracle);var snapshot_copy:=snapshot.duplicate()
		car.position.x+=1.25;check(game,oracle)
		assert(snapshot==snapshot_copy,'Future update mutated a retained snapshot')
	car.transform=pose;game.parked_footprints[0]=footprint
	for yaw in [0.0,.4,-.7]:
		game.transform=Transform3D(Basis.from_euler(Vector3(0,yaw,0)),Vector3(11,2,-7))
		check(game,oracle)
	game.transform=parent_pose
	var cars=game.parked_cars.duplicate();var footprints=game.parked_footprints.duplicate()
	game.parked_cars.reverse();game.parked_footprints.reverse();check(game,oracle)
	game.parked_cars.pop_back();game.parked_footprints.pop_back();check(game,oracle)
	game.parked_cars.clear();game.parked_footprints.clear();check(game,oracle)
	game.parked_cars.assign(cars);game.parked_footprints.assign(footprints);check(game,oracle)
	var extra:=Node3D.new();root.add_child(extra)
	game.parked_cars.append(extra);game.parked_footprints.append(Rect2(-2,-3,4,6));check(game,oracle)
	extra.position.z += 2.0
	check(game, oracle)
	game.parked_cars.pop_back();game.parked_footprints.pop_back();extra.free();check(game,oracle)
	car.visible=true
	# Within one process, fixed real fleet inputs; ABBA then BAAB, repeated.
	var rows:Array=[]
	for cached in [false,true,true,false,true,false,false,true,false,true,true,false,true,false,false,true]:
		var started:=Time.get_ticks_usec();var total:=0
		for i in 2500:
			var bounds:Array[Rect2]=game._walker_parked_bounds() if cached else oracle._walker_parked_bounds()
			total+=bounds.size()
		assert(total==2500*game.parked_cars.size())
		rows.append({'cached':cached,'microseconds':Time.get_ticks_usec()-started,'calls':2500,'bounds':total})
	print('PASS WALKER_BOUNDS exact_rectangles=',checks,' changed transforms/footprints/parents/visibility/order/count and snapshot isolation')
	print('WALKER_BOUNDS_HELPER_ONLY ',JSON.stringify(rows))
	game._finish_quit(false)
