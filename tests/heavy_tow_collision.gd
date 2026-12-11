extends SceneTree
const Recovery := preload("res://environment/heavy_recovery.gd")
const Tow := preload("res://vehicles/heavy_tow.gd")
class Yard extends Node3D:
	const HEAVY_RECOVERY := 0
	var vehicle_index := 0
	var ambulance := Node3D.new()
	var walker := Node3D.new()
	var parked_cars: Array[Node3D] = []
	var traffic_data: Array = []
	var trunks := PackedVector3Array()
	var solids: Array[AABB] = []
	func _surface_height(_x: float,_z: float) -> float: return 0
	func _visible_parked_bounds() -> Array[AABB]: return []
	func _road_obstacles(_parked: Array[AABB]) -> Array[AABB]: return solids.duplicate()

func _initialize() -> void: run.call_deferred()
func run() -> void:
	var city := Yard.new()
	root.add_child(city)
	city.add_child(city.ambulance)
	city.add_child(city.walker)
	city.walker.hide()
	var model := Node3D.new()
	city.ambulance.add_child(model)
	model.rotation.y=PI
	var lift := Node3D.new()
	lift.name="Heavy underlift pivot"
	model.add_child(lift)
	lift.position=Vector3(0,.62,-4.5)
	var recovery := Recovery.new()
	city.add_child(recovery)
	recovery.city=city
	recovery.leg=1
	recovery.lift=lift
	recovery.last_actor=city.ambulance
	recovery.axles=[Vector3(3.03,3.03,.49)]
	var target := Node3D.new()
	city.add_child(target)
	recovery.targets=[target]
	recovery.bounds=[AABB(Vector3(-1.25,0,-6),Vector3(2.5,3.4,12))]
	recovery._pose_lift(3,0)
	target.transform=recovery._tow_pose(recovery._attachment(),0)
	var start := city.ambulance.transform
	var finish := start.translated(Vector3(0,0,-30))
	assert(recovery.convoy_clear(finish,start),"Empty ground should permit a straight tow")
	var wall := AABB(Vector3(-2,-.1,0),Vector3(4,4,.02))
	city.solids.append(wall)
	var local_front: Vector3 = city.ambulance.to_local(recovery._attachment())
	var final_body := recovery._tow_pose(finish*local_front,0)
	assert(not Tow.intersects(target.transform,recovery.bounds[0],wall))
	assert(not Tow.intersects(final_body,recovery.bounds[0],wall))
	assert(not recovery.convoy_clear(finish,start),"Intermediate collision must block even when both endpoints are clear")
	city.solids.clear()
	assert(recovery.convoy_clear(Transform3D(Basis(Vector3.UP,.4),Vector3.ZERO),start),"Clear ground should allow a gentle turn")
	var side := AABB(Vector3(-2,0,(target.transform*recovery.bounds[0]).end.z-.05),Vector3(4,4,4))
	city.solids.append(side)
	assert(Tow.intersects(target.transform,recovery.bounds[0],side,0))
	assert(not recovery.convoy_clear(start.translated(Vector3(0,0,.5)),start),"Existing overlap cannot grow")
	assert(recovery.convoy_clear(start.translated(Vector3(0,0,-.5)),start),"Moving out of existing overlap must remain possible")
	print("PASS: heavy convoy clear travel, swept thin-wall impact, turn and overlap escape")
	city.free()
	quit()
