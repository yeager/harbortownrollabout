extends SceneTree
const Tow := preload("res://vehicles/heavy_tow.gd")

func _initialize() -> void:
	var body := AABB(Vector3(-1.25,0,-6),Vector3(2.5,3.4,12))
	# Both a bus and the shorter truck retain rear tyre support at several headings.
	for axles in [Vector3(3.03,3.03,.49), Vector3(3.37,2.8,.51)]:
		for yaw in [0.0,PI*.25,PI*.5,PI,-PI*.5]:
			for road in [0.0,.2]:
				var front := Vector3(12,road+axles.z+.35,-8)
				var pose := Tow.supported_pose(front,yaw,axles.x,axles.y,axles.z,road)
				assert((pose*Vector3(0,axles.z,-axles.x)).distance_to(front)<.00001)
				assert(absf((pose*Vector3(0,axles.z,axles.y)).y-road-axles.z)<.00001)
				var rear: Vector3 = pose*Vector3(0,axles.z,axles.y)
				assert(absf(angle_difference(Tow.following_yaw(front,rear,yaw),yaw))<.00001)
	# A turned convoy must not be blocked by empty space in its enclosing AABB.
	var turn := Transform3D(Basis(Vector3.UP,PI*.25),Vector3.ZERO)
	assert(Tow.intersects(turn,body,AABB(Vector3(-.2,0,-.2),Vector3(.4,2,.4))))
	assert(not Tow.intersects(turn,body,AABB(Vector3(4,0,-4),Vector3(.3,2,.3))))
	assert(not Tow.intersects(turn,body,AABB(Vector3(-.2,8,-.2),Vector3(.4,2,.4))))
	# Building crossing and a near parallel wall are distinguished.
	assert(Tow.intersects(Transform3D.IDENTITY,body,AABB(Vector3(1.2,0,1),Vector3(3,4,2))))
	assert(not Tow.intersects(Transform3D.IDENTITY,body,AABB(Vector3(1.5,0,1),Vector3(3,4,2))))
	var wall := AABB(Vector3(1.2,0,1),Vector3(3,4,2))
	var touching := Tow.overlap_depth(Transform3D.IDENTITY,body,wall,0)
	var deeper := Tow.overlap_depth(Transform3D(Basis.IDENTITY,Vector3(.1,0,0)),body,wall,0)
	assert(deeper>touching and touching>0)
	var raised := Transform3D(Basis(Vector3.RIGHT,.15),Vector3.ZERO)
	var projected := Tow.footprint(raised,body)
	assert(projected.size()>=5)
	# The pitched roof projects beyond the footprint at ground level.
	var rear_limit := -INF
	for point in projected: rear_limit=maxf(rear_limit,point.y)
	assert(rear_limit>6.0)
	print("PASS: heavy tow front attachment, rear wheel support, yaw following and articulated collision footprint")
	quit()
