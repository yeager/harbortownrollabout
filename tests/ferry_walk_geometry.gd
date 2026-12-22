extends SceneTree
const Walk = preload("res://scripts/ferry_walk.gd")
class Fixture extends Node3D:
	var ferry := Node3D.new()
	var walker := Node3D.new()
	var ferry_access = null
	var paused := false
	var ctrl_run := false
	var winded := false
	var run_reserve := 60.0
	var run_ready_hint_time := 0.0
func box(parent: Node3D, label: String, size: Vector3, position: Vector3) -> MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.name=label
	var mesh:=BoxMesh.new()
	mesh.size=size
	part.mesh=mesh
	part.position=position
	parent.add_child(part)
	return part
func _initialize(): call_deferred("probe")
func fail(message: String):
	printerr(message)
	quit(1)
func probe():
	var game:=Fixture.new()
	root.add_child(game)
	game.add_child(game.ferry)
	game.add_child(game.walker)
	box(game.walker,"Body",Vector3(.32,1.76,.28),Vector3(0,.88,0))
	game.walker.scale=Vector3.ONE*.95
	box(game.ferry,"Lower floor",Vector3(6,.12,12),Vector3(0,.62,0))
	box(game.ferry,"Upper floor",Vector3(6,.18,9.79),Vector3(0,2.695,-1.105))
	box(game.ferry,"Side wall",Vector3(.10,2,12),Vector3(2.5,1.68,0))
	box(game.ferry,"Low ceiling",Vector3(.8,.10,1),Vector3(-1,2.0,0))
	for step in range(1,12):
		var top:=.68+2.105*step/11.0
		box(game.ferry,"Step%d"%step,Vector3(.82,.1914,1.93/11.0),Vector3(1.135,top-.0957,5.72-1.93*(step-.5)/11.0))
	var gate:=Node3D.new()
	gate.name="Bow gate pivot"
	game.ferry.add_child(gate)
	gate.position=Vector3(-.9,.68,5.9)
	box(gate,"Gate",Vector3(1.8,1.65,.08),Vector3(.9,.825,0))
	for row in [["Lower deck reference",Vector3(0,.68,0)],["Promenade deck reference",Vector3(0,2.785,0)]]:
		var marker:=Node3D.new()
		marker.name=row[0]
		marker.position=row[1]
		game.ferry.add_child(marker)
	var nav:=Walk.new()
	if not nav.build(game): fail("Build failed");return
	print("FERRY_NAV_BUILD triangles=",nav.triangle_count," usec=",nav.build_usec," height=",nav.body_height)
	if not nav.begin(game,Vector3(0,.68,4.0)):fail("Immediate private-space floor query failed");return
	game.ferry.position.z+=.04
	nav.sync(game,.02)
	if absf(nav.world_velocity(game).z-2)>.001:fail("Carrier sync requires a previous advance");return
	nav.sync(game,.02)
	if nav.world_velocity(game)!=Vector3.ZERO:fail("No-motion explicit sync retained old velocity");return
	var scale:Vector3=game.walker.global_basis.get_scale()
	var local:Vector3=nav.local_position
	game.ferry.transform=Transform3D(Basis.from_euler(Vector3(.025,.7,-.018)),Vector3(68,-.95,-40))
	nav.sync(game)
	if game.ferry.to_local(game.walker.global_position).distance_to(local)>absf(nav.foot_offset)+.001 or not game.walker.global_basis.get_scale().is_equal_approx(scale):fail("Moving deck lost local pose or avatar scale");return
	nav.advance(game,.02,Vector2.ZERO)
	var former:Transform3D=game.ferry.global_transform
	game.ferry.position.z+=.04
	game.ferry.rotation.x+=.001
	var expected:Vector3=((game.ferry.global_transform*nav.local_position)-(former*nav.local_position))/.02
	nav.sync(game)
	if nav.world_velocity(game).distance_to(expected)>.001:fail("Carrier linear/angular velocity incorrect");return
	game.paused=true
	game.ferry.position.z+=1
	nav.sync(game)
	if nav.world_velocity(game)!=Vector3.ZERO:fail("Paused carrier has velocity");return
	game.paused=false
	nav.advance(game,.02,Vector2.ZERO)
	game.run_reserve=.01
	Input.action_press("pad_left_shoulder")
	nav.local_heading=0.0
	nav.advance(game,.02,Vector2(0,-1))
	Input.action_release("pad_left_shoulder")
	if not game.winded:fail("Running did not exhaust reserve");return
	game.run_reserve=59.99
	nav.advance(game,.02,Vector2.ZERO)
	if game.winded or game.run_reserve!=60 or game.run_ready_hint_time!=3:fail("Running reserve did not recover");return
	if nav.clear(game,Vector3(-1,.68,0)):fail("Low ceiling allowed avatar clipping");return
	if nav.clear(game,Vector3(2.45,.68,0)):fail("Wall capsule collision failed");return
	if nav.clear(game,Vector3(-2.95,.68,4)):fail("Unsupported edge footprint accepted");return
	var closed:=nav.clear(game,Vector3(0,.68,5.75))
	gate.rotation.y=PI*.5
	var opened:=nav.clear(game,Vector3(0,.68,5.75))
	if closed or not opened:fail("Moving gate private geometry failed");return
	if not nav.begin(game,Vector3(1.135,.68,5.75)):fail("Stair approach rejected");return
	nav.local_heading=0.0
	for frame in 100:
		nav.advance(game,.02,Vector2(0,-1))
		if nav.local_position.y>2.7:break
	if nav.local_position.y<2.7:fail("Stairs blocked: %s"%nav.local_position);return
	var saved:=nav.checkpoint()
	if saved.deck!="promenade":fail("Wrong deck checkpoint");return
	nav.reset()
	if not nav.restore(game,saved):fail("Upper deck checkpoint rejected");return
	var pose:Vector3=nav.local_position
	for malformed in [{},{"version":1,"local_position":Vector3(INF,0,0),"heading":0.0,"deck":"lower"},{"version":1,"local_position":Vector3(0,.68,0),"heading":0.0,"deck":"wheelhouse"}]:
		if nav.restore(game,malformed) or nav.local_position!=pose:fail("Malformed restore mutated local pose");return
	print("FERRY_NAV_GEOMETRY_PASS stair=",nav.local_position," scale=",game.walker.global_basis.get_scale()," queries=",nav.query_count)
	nav.dispose()
	game.queue_free()
	quit()
