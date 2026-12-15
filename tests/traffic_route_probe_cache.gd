extends SceneTree
func _initialize():run.call_deferred()
func reference(game,item,other,other_half,gap):
	if gap>=3.0:return gap
	var pose:Transform3D=item.actor.transform
	var route:Curve3D=item.route
	var length=route.get_baked_length()
	var distance=fposmod(float(item.distance)+18.0,length)
	var point=route.sample_baked(distance)
	var direction=point.direction_to(route.sample_baked(fposmod(distance+.12,length)))
	if (pose.basis.z+direction).length_squared()<=1e-8:return gap
	var half=Vector2(item.width+.05,item.length+.05)
	for step in 37:
		var travel=step*.5
		distance=fposmod(float(item.distance)+travel,length)
		point=route.sample_baked(distance)
		direction=point.direction_to(route.sample_baked(fposmod(distance+.12,length)))
		var orientation=Basis(Vector3.UP,atan2(-direction.x,-direction.z))
		point+=orientation.x*float(item.get('yield_offset',0.0))
		if game._traffic_footprint_depth(Transform3D(orientation,point),half,other,other_half)>.0001:return maxf(0.0,travel-.5)
	return INF
func run():
	var game=load('res://main.tscn').instantiate()
	root.add_child(game)
	game.set_process(false)
	var actor=Node3D.new()
	game.add_child(actor)
	var checks=0
	var reference_us=0
	var cached_us=0
	for clockwise in [true,false]:
		var route:Curve3D=game._traffic_circuit(Rect2(0,0,48,35),2.35,clockwise)
		for offset in [-1.0,0.0,1.3]:
			for fraction in [0.0,.03,.24,.49,.76,.999]:
				var distance=route.get_baked_length()*fraction
				var point=route.sample_baked(distance)
				var direction=point.direction_to(route.sample_baked(fposmod(distance+.12,route.get_baked_length())))
				actor.transform=Transform3D(Basis(Vector3.UP,atan2(-direction.x,-direction.z)),point)
				var item={'actor':actor,'route':route,'distance':distance,'width':1.15,'length':4.0,'yield_offset':offset}
				var cache={}
				for longitudinal in [-5.0,0.0,3.0,9.0,17.0,25.0]:
					for lateral in [-6.0,-1.0,0.0,1.0,6.0]:
						var other=Transform3D(Basis(Vector3.UP,.7),point+Vector3(lateral,0,longitudinal))
						var extent=Vector2(.95,2.4)
						var stamp=Time.get_ticks_usec()
						var expected=reference(game,item,other,extent,1.0)
						reference_us+=Time.get_ticks_usec()-stamp
						stamp=Time.get_ticks_usec()
						var actual=game._traffic_route_vehicle_gap(item,other,extent,1.0,cache)
						cached_us+=Time.get_ticks_usec()-stamp
						assert(actual==expected)
						assert(game._traffic_route_vehicle_gap(item,other,extent,1.0)==expected)
						checks+=1
				assert(cache.poses.size()<=37)
	print('Route probe equivalence passed ',checks,' obstacle configurations, shared and fresh caches, including bends, wraparound and lateral offsets.')
	print('Focused helper total_us reference=',reference_us,' cached=',cached_us,'; not a whole-game FPS benchmark')
	game._finish_quit(false)
