extends "res://environment/work_vehicle_yard.gd"
## Published container carrier, isolated from the newer municipal vehicle models.

var container_tire_mesh: ArrayMesh
var container_rim_mesh: ArrayMesh

func _wheel(parent: Node3D, at: Vector3, radius: float, side: float, container_style := false, dual := false) -> void:
	var axle := _pivot(parent, "Wheel axle", at)
	axle.rotate_y(PI)
	var wheel := _pivot(axle, "Wheel", Vector3.ZERO)
	wheel.set_meta("radius", radius)
	wheel.add_to_group("yard_wheels")
	if container_style:
		_fit_container_wheel(wheel, side, dual)
		return
	_cylinder(wheel, "Tire", radius, radius*.54, Vector3.ZERO, TIRE, Vector3.RIGHT)
	_cylinder(wheel, "Pressed rim", radius*.64, .045, Vector3(side*radius*.26,0,0), STEEL, Vector3.RIGHT)
	_cylinder(wheel, "Hub", radius*.26, .075, Vector3(side*radius*.32,0,0), FRAME, Vector3.RIGHT)
	for lug in range(6):
		var angle := TAU*lug/6.0
		_cylinder(wheel, "Lug nut", .026, .035, Vector3(side*radius*.35,cos(angle)*radius*.43,sin(angle)*radius*.43), WHITE, Vector3.RIGHT)

	for part: Node3D in wheel.get_children():
		part.transform = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * part.transform

func _fit_container_wheel(wheel: Node3D, side: float, dual: bool) -> void:
	if not container_tire_mesh:
		container_tire_mesh = _container_wheel_profile(PackedVector2Array([
			Vector2(-.106, .285), Vector2(-.124, .382), Vector2(-.121, .445),
			Vector2(-.112, .469), Vector2(-.093, .488), Vector2(-.071, .499),
			Vector2(-.047, .500), Vector2(-.041, .491), Vector2(-.031, .491),
			Vector2(-.024, .500), Vector2(.024, .500), Vector2(.031, .491),
			Vector2(.041, .491), Vector2(.047, .500), Vector2(.071, .499),
			Vector2(.093, .488), Vector2(.112, .469), Vector2(.121, .445),
			Vector2(.124, .382), Vector2(.106, .285), Vector2(-.106, .285),
		]))
		container_rim_mesh = _container_wheel_profile(PackedVector2Array([
			Vector2(.071, .268), Vector2(.094, .286), Vector2(.095, .304),
			Vector2(.113, .303), Vector2(.116, .281), Vector2(.108, .259),
			Vector2(.060, .218), Vector2(.014, .175), Vector2(.014, .078),
		]))
	var outer := _pivot(wheel, "Outer wheel assembly", Vector3(-side * (.035 if dual else 0.0), 0, 0))
	var rim := MeshInstance3D.new()
	rim.name = "Dished ten-stud steel wheel"
	rim.mesh = container_rim_mesh
	rim.rotation.y = PI if side > 0 else 0.0
	var steel: StandardMaterial3D = city._material(Color("#878781"), .58)
	steel.metallic = .35
	# Draw broad outer faces before the inner twins and chassis in Compatibility.
	var early := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	rim.material_override = steel.duplicate() if early and dual else steel
	if early:
		rim.material_override.render_priority = -1
	outer.add_child(rim)
	var tire_offsets := [0.0, side * .265] if dual else [0.0]
	for offset: float in tire_offsets:
		var tire := MeshInstance3D.new()
		tire.name = "Rounded grooved tire" if offset == 0.0 else "Rounded grooved tire inner"
		tire.mesh = container_tire_mesh
		tire.position.x = offset
		tire.material_override = city._material(Color("#242629"), .93, false, "rubber")
		if early and offset == 0.0:
			tire.material_override.render_priority = -1
		outer.add_child(tire)
	if dual:
		var inner_rim := MeshInstance3D.new()
		inner_rim.name = "Inner pressed steel wheel"
		inner_rim.mesh = container_rim_mesh
		inner_rim.position.x = side * .265
		inner_rim.rotation.y = 0.0 if side > 0 else PI
		inner_rim.material_override = steel
		outer.add_child(inner_rim)
		_cylinder(outer, "Dual wheel spacer", .087, .265, Vector3(side * .1325, 0, 0), FRAME, Vector3.RIGHT)
	if not axle_hubs.has(dual):
		axle_hubs[dual] = _build_axle_hub(dual)
	var hub := MeshInstance3D.new()
	hub.name = "Drive axle cap" if dual else "Steering axle dust cap"
	hub.mesh = axle_hubs[dual]
	hub.rotation.y = rim.rotation.y
	outer.add_child(hub)
	if not rim_hardware:
		rim_hardware = _build_rim_hardware()
	var trim := MeshInstance3D.new()
	trim.name = "Carrier rim hardware"
	trim.mesh = rim_hardware
	trim.rotation.y = rim.rotation.y
	trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	outer.add_child(trim)

static var rim_hardware: ArrayMesh
static var axle_hubs: Dictionary[bool, ArrayMesh] = {}

static func _build_axle_hub(dual: bool) -> ArrayMesh:
	const Rings = preload("res://scripts/refuse_wheel_trim.gd")
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	# Seat the flange through the dish at 14 mm. The lug bases start at 64 mm.
	surface.set_color(Color("#888780"))
	Rings.append_ring(surface, Vector3.ZERO, 24, [Vector2(.009,.131),
		Vector2(.059,.131), Vector2(.066,.124), Vector2(.066,0)])
	surface.set_color(Color("#404449"))
	if dual:
		# Stay inside the lug circle's 95 mm inner radius.
		Rings.append_ring(surface, Vector3.ZERO, 16, [Vector2(.064,.091),
			Vector2(.078,.081), Vector2(.117,.075),
			Vector2(.122,.083), Vector2(.132,.083), Vector2(.136,.078),
			Vector2(.136,0)])
		surface.set_color(Color("#89857c"))
		for i in 8:
			var angle := TAU * i / 8
			Rings.append_ring(surface, Vector3(0,cos(angle),sin(angle)) * .062, 6,
				[Vector2(.135,.009), Vector2(.144,.009), Vector2(.144,0)])
	else:
		Rings.append_ring(surface, Vector3.ZERO, 16, [Vector2(.064,.067),
			Vector2(.073,.067), Vector2(.089,.057),
			Vector2(.096,.045), Vector2(.098,0)])
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.metallic = .48
	finish.roughness = .58
	surface.set_material(finish)
	surface.generate_normals()
	surface.index()
	return surface.commit()


static func _build_rim_hardware() -> ArrayMesh:
	const Rings = preload("res://scripts/refuse_wheel_trim.gd")
	var result := ArrayMesh.new()
	# Match the pressed dish segment from (14,175) to (60,218) mm.
	var slope := atan2(.046, .043)
	var depth := .014 + (.198 - .175) * .046 / .043
	for steel in [true, false]:
		var vent := SurfaceTool.new()
		vent.begin(Mesh.PRIMITIVE_TRIANGLES)
		vent.set_smooth_group(-1)
		if steel:
			Rings.append_ring(vent, Vector3.ZERO, 12, [Vector2(-.002,.022),
				Vector2(.005,.020), Vector2(.002,.017)])
		else:
			Rings.append_ring(vent, Vector3.ZERO, 12, [Vector2(.002,.017), Vector2(.002,0)])
		vent.generate_normals()
		var insert := vent.commit()
		var ring := SurfaceTool.new()
		ring.begin(Mesh.PRIMITIVE_TRIANGLES)
		ring.set_smooth_group(-1)
		for index in 10:
			var angle := TAU * index / 10
			var spin := Basis(Vector3.RIGHT, angle)
			var pose := Transform3D(spin * Basis(Vector3.BACK, -slope), spin * Vector3(depth,.198,0))
			ring.append_from(insert, 0, pose)
			if steel:
				# Start inside the flange and clear the larger rear axle cap.
				Rings.append_ring(ring, spin * Vector3(0,.111,0), 6, [Vector2(.064,.016),
					Vector2(.091,.016), Vector2(.095,.013), Vector2(.095,0)])
		ring.generate_normals()
		ring.index()
		var finish := StandardMaterial3D.new()
		finish.albedo_color = Color("#a49f97") if steel else Color("#242a2d")
		finish.roughness = .43 if steel else .84
		finish.metallic = .66 if steel else .12
		ring.set_material(finish)
		ring.commit(result)
	return result

func _container_wheel_profile(profile: PackedVector2Array) -> ArrayMesh:
	const SEGMENTS := 48
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for line in range(profile.size() - 1):
		var a := profile[line]
		var b := profile[line + 1]
		var direction := (b - a).normalized()
		for step in SEGMENTS:
			for corner in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1),
					Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var turn := float(step + corner.y) / SEGMENTS
				var angle := turn * TAU
				var radial := Vector3(0, cos(angle), sin(angle))
				var point := a if corner.x == 0 else b
				surface.set_normal(Vector3(-direction.y, 0, 0) + radial * direction.x)
				surface.set_uv(Vector2(turn, (point.x + .124) / .248))
				surface.add_vertex(Vector3(point.x, 0, 0) + radial * point.y)
	surface.index()
	return surface.commit()

func _cab(parent: Node3D, z: float, floor_height: float, width: float, depth: float, tint: Color, lower_edge := 0.0, clear_glass := false, has_interior := false) -> Node3D:
	var cab := _pivot(parent, "Glazed cab", Vector3(0,floor_height,z))
	if has_interior:
		_box(cab, "Cab floor", Vector3(width,.09,depth), Vector3(0,.045,0), FRAME)
		_box(cab, "Lower front cab panel", Vector3(width-.08,.49,.10), Vector3(0,.335,-depth*.5+.06), tint)
		for side in [-1,1]:
			_box(cab, "Lower door panel %s" % side, Vector3(.10,.53,depth), Vector3(side*(width*.5-.05),.315,0), tint)
	else:
		_box(cab, "Lower cab", Vector3(width,.58-lower_edge,depth), Vector3(0,(.58+lower_edge)*.5,0), tint)
	var front := -depth * .5
	var rake := .24
	var sill := .61
	var brow := 1.36
	var windshield := _box(cab, "Raked windshield", Vector3(width-.16,.77,.045),
		Vector3(0,(sill+brow)*.5,front+.10), GLASS)
	windshield.rotation.x = rake
	var glazing: StandardMaterial3D = city._material(GLASS, .23)
	if clear_glass:
		glazing.albedo_color = Color(.25,.43,.48,.33)
		glazing.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	windshield.material_override = glazing
	_box(cab, "Rear cab shell", Vector3(width-.07,.82,.16), Vector3(0,1.00,depth*.5-.08), tint)
	_box(cab, "Roof cap", Vector3(width-.04,.17,depth-.14), Vector3(0,1.445,.075), tint)
	_box(cab, "Windshield brow seal", Vector3(width-.12,.063,.078), Vector3(0,brow,front+.184), FRAME)
	_box(cab, "Windshield lower seal", Vector3(width-.10,.087,.08), Vector3(0,sill,front+.015), FRAME)
	_box(cab, "Front fascia", Vector3(width-.04,.29,.15), Vector3(0,.177,front-.01), FRAME)
	_box(cab, "Lower skid lip", Vector3(width-.18,.06,.14), Vector3(0,.048,front-.012), STEEL)
	_box(cab, "Recessed grille", Vector3(width*.54,.30,.055), Vector3(0,.38,front-.062), FRAME)
	for slot in range(4):
		_box(cab, "Grille slat %s" % slot, Vector3(width*.48,.023,.02), Vector3(0,.27+slot*.068,front-.096), STEEL)
	for side in [-1,1]:
		var x: float = side*width*.5
		var window_x := x*.956
		var pane := PackedVector3Array([
			Vector3(window_x,sill,front+.021), Vector3(window_x,brow,front+.20),
			Vector3(window_x,brow,depth*.5-.14), Vector3(window_x,sill,depth*.5-.14),
		])
		if side > 0:
			pane.reverse()
		var pane_surface := SurfaceTool.new()
		pane_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		pane_surface.add_triangle_fan(pane)
		pane_surface.generate_normals()
		var door_glass := MeshInstance3D.new()
		door_glass.name = "Side door glass %s" % side
		door_glass.mesh = pane_surface.commit()
		door_glass.material_override = glazing
		cab.add_child(door_glass)
		_beam(cab, "Sloped A pillar %s" % side, Vector3(x*.95,sill,front+.012), Vector3(x*.95,brow,front+.195), .09,.09,tint)
		_box(cab, "B pillar %s" % side, Vector3(.085,.83,.09), Vector3(x*.95,.99,depth*.5-.13), tint)
		_box(cab, "Door belt seal", Vector3(.07,.08,depth-.10), Vector3(x*.95,sill,.02), FRAME)
		_box(cab, "Door handle %s" % side, Vector3(.035,.05,.19), Vector3(x,.46,.39), STEEL)
		_box(cab, "Mirror arm %s" % side, Vector3(.22,.045,.06), Vector3(x+side*.10,1.13,front+.22), FRAME)
		_box(cab, "Mirror housing %s" % side, Vector3(.12,.25,.08), Vector3(x+side*.22,1.10,front+.22), FRAME)
		_box(cab, "Headlamp bezel %s" % side, Vector3(.35,.25,.08), Vector3(x*.76,.24,front-.078), FRAME)
		_box(cab, "Headlamp lens %s" % x, Vector3(.255,.10,.04), Vector3(x*.76,.272,front-.131), WHITE)
		_box(cab, "Running light strip %s" % side, Vector3(.225,.028,.025), Vector3(x*.76,.196,front-.127), WHITE)
		_box(cab, "Corner indicator %s" % side, Vector3(.065,.065,.028), Vector3(x*.76+side*.15,.27,front-.12), AMBER)
		var lower := Vector3(x*.21,.65,front-.015)
		var upper := Vector3(x*.46,.95,front+.060)
		_beam(cab, "Wiper %s" % side, lower, upper, .029,.025,FRAME)
	return cab

func _carrier(parent: Node3D, tint: Color, axles: Array[float], rear: float, has_interior := false, steering_axles := 1, lift_front := false, container_wheels := false) -> void:
	_cab(parent, -3.5, .82, 2.32, 2.03, tint, .24, has_interior, has_interior)
	for side in [-1,1]:
		_warning_beacon(parent, Vector3(side*.83,2.35,-3.22))
	_box(parent, "Cab mounting cradle", Vector3(1.38,.235,1.67), Vector3(0,.958,-3.45), FRAME)
	for side in [-1, 1]:
		_box(parent,"Chassis rail",Vector3(.17,.33,rear+4.4),Vector3(side*.53,.71,(rear-4.4)*.5),FRAME)
		if lift_front:
			_build_lift_entry_steps(parent, side)
		else:
			_box(parent,"Entry step",Vector3(.40,.11,.73),Vector3(side*.94,.65,-3.22),STEEL)
		if not container_wheels:
			_box(parent,"Tail lamp",Vector3(.25,.13,.06),Vector3(side*.91,.72,rear+.08),RED)
		for axle in axles:
			var wheel_center := Vector3(side*.97,.50,axle)
			if axles.find(axle) < steering_axles:
				var knuckle := _pivot(parent, "Front steering knuckle %s %s" % [side, axle], wheel_center)
				_wheel(knuckle, Vector3.ZERO, .50, side, container_wheels)
			else:
				_wheel(parent, wheel_center, .50, side, container_wheels, container_wheels)
			if lift_front and axle == axles[0]:
				_build_lift_wheel_arch(parent, wheel_center, side)
			else:
				var guard := _container_wheel_guard(parent, wheel_center)
				if container_wheels and axle != axles[0]:
					guard.position.x -= side * .11
					guard.scale.x = 1.65
		_box(parent, "Rear mud flap", Vector3(.35,.39,.032),
			Vector3(side*.97,.32,axles.back()+.56), TIRE)
	if not container_wheels:
		_box(parent,"Underrun bar",Vector3(2.24,.15,.13),Vector3(0,.51,rear+.08),STEEL)
	_build_truck_running_gear(parent, axles)

func _container_wheel_guard(parent: Node3D, hub: Vector3) -> MeshInstance3D:
	if not mudguard_mesh:
		mudguard_mesh = _make_mudguard_mesh()
	var guard := MeshInstance3D.new()
	guard.name = "Formed axle mudguard"
	guard.mesh = mudguard_mesh
	guard.position = hub
	parent.add_child(guard)
	return guard

func _fit_lift_wheel_wells(cab: Node3D, body_color := WHITE) -> void:
	# The cab origin is 820 mm above the road. Retain the same floor height
	# around the pedals and seats while narrowing the slab between the tyres.
	const AXLE_Z := .45
	var stations := PackedFloat32Array([-1.015, -.16, -.135])
	for index in 29:
		stations.append(lerpf(-.13, 1.015, index / 28.0))
	var floor_sections: Array[PackedVector3Array] = []
	var left_door_sections: Array[PackedVector3Array] = []
	var right_door_sections: Array[PackedVector3Array] = []
	var tunnel_sections: Array[PackedVector3Array] = []
	for z in stations:
		var gap := absf(z-AXLE_Z)
		var lower_edge := maxf(.05, _lift_wheel_opening_bottom(z))
		# The front wing transitions outside the tyre's swept length.
		var half_width := lerpf(.616, 1.142, clampf((gap-.58)/.03,0.0,1.0))
		floor_sections.append(_lift_well_section(-half_width,half_width,0,.09,z))
		var fold := smoothstep(-1.015, -.79, z) * (1.0 - smoothstep(.83, 1.015, z))
		var door := PackedVector3Array([
			Vector3(1.06,lower_edge,z), Vector3(1.16,lower_edge,z),
			Vector3(1.16,.33,z), Vector3(1.16 + .012 * fold,.41,z),
			Vector3(1.16 + .015 * fold,.47,z), Vector3(1.16,.58,z),
			Vector3(1.06,.58,z),
		])
		right_door_sections.append(door)
		var left := door.duplicate()
		for vertex in left.size():
			left[vertex].x *= -1.0
		left.reverse()
		left_door_sections.append(left)
		if z >= -.161:
			var crown := maxf(.106, lower_edge + .017)
			tunnel_sections.append(PackedVector3Array([
				Vector3(.596,.065,z), Vector3(.618,.065,z),
				Vector3(.618,crown-.027,z), Vector3(1.081,crown-.027,z),
				Vector3(1.081,crown,z), Vector3(.596,crown,z),
			]))
	var floor := cab.get_node("Cab floor") as MeshInstance3D
	_fit_lift_section_mesh(floor, floor_sections)
	floor.material_override = city._material(Color("#40454a"), .92, false, "rubber")
	_fit_lift_floor_mats(cab)
	var paint: StandardMaterial3D = city._material(body_color, .46, false, "paint")
	for side in [-1,1]:
		var door := cab.get_node("Lower door panel %s" % side) as MeshInstance3D
		_fit_lift_section_mesh(door, left_door_sections if side < 0 else right_door_sections)
		door.material_override = paint
	for side in [-1,1]:
		var sections: Array[PackedVector3Array] = []
		for section in tunnel_sections:
			var mirrored := section.duplicate()
			if side < 0:
				for index in mirrored.size():
					mirrored[index].x = -mirrored[index].x
				mirrored.reverse()
			sections.append(mirrored)
		var tunnel := MeshInstance3D.new()
		tunnel.name = "Cab wheel well %s" % side
		tunnel.material_override = city._material(Color("#424a4d"), .82, false, "rubber")
		cab.add_child(tunnel)
		_fit_lift_section_mesh(tunnel, sections)

func _fit_lift_glazing(cab: Node3D, body_color := WHITE) -> void:
	var old_glass := cab.get_node("Raked windshield") as MeshInstance3D
	var tint := old_glass.material_override.duplicate() as StandardMaterial3D
	# Keep the shaded cockpit visible through the front and side panes.
	tint.albedo_color = Color(.35, .59, .66, .22)
	tint.roughness = .12
	tint.cull_mode = BaseMaterial3D.CULL_DISABLED
	old_glass.hide()
	cab.get_node("Windshield brow seal").hide()
	cab.get_node("Windshield lower seal").hide()
	var foot := Vector3(1.071,.627,-1.014)
	var crown := Vector3(1.035,1.367,-.833)
	var foot_left := Vector3(-foot.x,foot.y,foot.z)
	var crown_left := Vector3(-crown.x,crown.y,crown.z)
	_lift_glass_pane(cab,"Lift windscreen",PackedVector3Array([foot_left,foot,crown,crown_left]),tint)
	var upper := _beam(cab,"Lift bonded upper seal",crown_left,crown,.074,.073,TIRE)
	_round_lift_panel(upper,.024)
	var lower := _beam(cab,"Lift bonded lower seal",foot_left,foot,.086,.090,TIRE)
	_round_lift_panel(lower,.029)
	var roof := cab.get_node("Roof cap") as MeshInstance3D
	var roof_mesh := roof.mesh.duplicate() as BoxMesh
	roof_mesh.size.z += .10
	roof.mesh = roof_mesh
	roof.position.z -= .05
	var headliner := _box(cab,"Cab fabric headliner",Vector3(2.18,.048,1.72),Vector3(0,1.381,.033),FRAME)
	_round_lift_panel(headliner,.020)
	headliner.material_override = city._material(Color("#9fa4a2"), .96, false, "weave")
	var cowl := _box(cab,"Cab windshield cowl",Vector3(2.14,.074,.208),Vector3(0,.595,-.935),FRAME)
	_round_lift_panel(cowl,.033)
	for side in [-1,1]:
		var suffix := " %s" % side
		cab.get_node("Sloped A pillar" + suffix).hide()
		cab.get_node("Side door glass" + suffix).hide()
		var bottom := foot if side > 0 else foot_left
		var top := crown if side > 0 else crown_left
		var direction := bottom.direction_to(top)
		var outer := _beam(cab,"Formed windscreen pillar"+suffix,bottom-direction*.045,top+direction*.039,.083,.090,body_color)
		_round_lift_panel(outer,.038)
		var liner := Vector3(-side*.029,0,.066)
		var inner := _beam(cab,"Cab pillar trim"+suffix,bottom+liner,top+liner,.055,.035,FRAME)
		_round_lift_panel(inner,.019)
		var behind_bottom := Vector3(side*1.104,.614,.880)
		var behind_top := Vector3(side*1.101,1.353,.880)
		var sides := PackedVector3Array([bottom,top,behind_top,behind_bottom])
		_lift_glass_pane(cab,"Lift cab side window"+suffix,sides,tint)
		var sash := _beam(cab,"Upper side glass sash"+suffix,top,behind_top,.070,.055,TIRE)
		_round_lift_panel(sash,.021)
		var belt := _beam(cab,"Inner window sill"+suffix,bottom,behind_bottom,.074,.059,FRAME)
		_round_lift_panel(belt,.023)
		var corner := _box(cab,"Pillar lower transition"+suffix,
			Vector3(.112,.102,.145),bottom+Vector3(side*.010,-.045,.049),body_color)
		_round_lift_panel(corner,.040)

	for wiper in cab.find_children("Wiper*", "MeshInstance3D", false, false):
		wiper.hide()
	var screen_slope := (crown.z-foot.z)/(crown.y-foot.y)
	for x in [-.83, .20]:
		var root := Vector3(x,.66,foot.z+.033*screen_slope-.018)
		var middle := root + Vector3(.20,.10,.10*screen_slope)
		var blade_half := Vector3(.28,.019,.019*screen_slope)
		_cylinder(cab, "Wiper spindle", .024,.032,root,FRAME,Vector3.FORWARD)
		_beam(cab, "Wiper linkage", root,middle,.022,.021,FRAME)
		_beam(cab, "Parked wiper blade", middle-blade_half,middle+blade_half,.025,.014,TIRE)

func _fit_lift_lower_body(parent: Node3D, cab: Node3D, body_color := WHITE, front_only := false) -> void:
	preload("res://vehicles/carrier_front_mouldings.gd").build(self,parent,cab,body_color,front_only)

func _build_lift_headlamp(cab: Node3D, side: int) -> void:
	var center := Vector3(side * .883,.272,-1.162)
	var gasket := _box(cab, "Headlamp gasket", Vector3(.279,.119,.021), center, TIRE)
	_round_lift_panel(gasket, .009)
	var reflector_finish: StandardMaterial3D = city._material(Color("#9baeb7"), .23)
	reflector_finish.metallic = .88
	for optic: Vector2 in [Vector2(-.052,.043), Vector2(.051,.035)]:
		var at := center + Vector3(side * optic.x,0,-.013)
		var well := _cylinder(cab, "Headlamp reflector", optic.y,.016, at, STEEL, Vector3.FORWARD)
		well.material_override = reflector_finish
		_cylinder(cab, "Headlamp optic seat", optic.y * .73,.008,
			at + Vector3.FORWARD * .008, FRAME, Vector3.FORWARD)
		_cylinder(cab, "Headlamp projector %s %s" % [side, optic.x], optic.y * .50,.008,
			at + Vector3.FORWARD * .014, Color("#d8e6e9"), Vector3.FORWARD)
	var cover := _box(cab, "Clear headlamp cover %s" % side, Vector3(.258,.105,.009),
		center + Vector3.FORWARD * .034, WHITE)
	_round_lift_panel(cover, .004)
	var clear: StandardMaterial3D = city._material(Color(.81,.91,.94,.24), .16)
	clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cover.material_override = clear
	cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var indicator_at := center + Vector3(side * .155,0,.005)
	var indicator := _box(cab, "Front amber indicator %s" % side, Vector3(.053,.074,.025), indicator_at, AMBER)
	_round_lift_panel(indicator, .010)
	for rib in range(-1, 2):
		_box(indicator, "Indicator lens ridge", Vector3(.035,.004,.006), Vector3(0,rib * .017,-.014),
			Color("#e4a857"))

func build_container_truck(parent: Node3D) -> void:
	var cab_blue := Color("#234b73")
	_carrier(parent, cab_blue, [-3.05, 1.57, 2.77], 4.22, true, 1, true, true)
	_build_work_truck_cockpit(parent, true, false)
	_build_container_instruments(parent)
	var cab := parent.get_node("Glazed cab") as Node3D
	_fit_lift_wheel_wells(cab, cab_blue)
	_fit_container_cab_shell(parent, cab, cab_blue)
	_fit_container_front(parent, cab, cab_blue)
	var console := _box(parent, "Angled centre dashboard console", Vector3(.41, .25, .16),
		Vector3(.05, 1.45, -3.94), FRAME)
	_round_lift_panel(console, .037)
	console.rotation.x = -.20
	var fascia := _box(console, "Radio face", Vector3(.27, .075, .017), Vector3(0, .051, .082), Color("#1b2328"))
	_round_lift_panel(fascia, .007)
	_box(fascia, "Radio display", Vector3(.135, .030, .006), Vector3(0, .011, .010), GLASS)
	for side in [-1, 1]:
		_cylinder(fascia, "Radio dial %s" % side, .021, .017,
			Vector3(side * .101, 0, .015), Color("#6a7479"), Vector3.BACK)
	for index in 5:
		_box(fascia, "Radio preset %s" % index, Vector3(.023, .011, .008),
			Vector3((index - 2) * .027, -.018, .011), Color("#42484d"))
	for i in 4:
		_box(console, "Switch rocker", Vector3(.034, .032, .022),
			Vector3(-.087 + i * .058, -.054, .083), TIRE)
	var rail_deck := CONTAINER_ROLLER_CENTER.y + CONTAINER_ROLLER_RADIUS
	var rail_cap_finish: StandardMaterial3D = city._material(Color("#9ba7ad"), .44, false, "brushed")
	rail_cap_finish.metallic = .72
	var chassis_coat: StandardMaterial3D = city._material(Color("#333d43"), .72, false, "paint")
	chassis_coat.metallic = .37
	var guard_finish: StandardMaterial3D = city._material(Color("#b2bac0"), .48, false, "brushed")
	guard_finish.metallic = .61
	_build_container_side_equipment(parent, chassis_coat, guard_finish)
	_fit_container_chassis_oil_lines(parent)
	_build_container_rear(parent, chassis_coat, guard_finish)
	for rail: MeshInstance3D in parent.find_children("Chassis rail*", "MeshInstance3D", false, false):
		rail.material_override = chassis_coat
	for side in [-1, 1]:
		var rail_x: float = side * .53
		var guide := _box(parent, "Container guide rail %s" % side, Vector3(.18, .19, 5.84),
			Vector3(rail_x, rail_deck - .1175, 1.19), FRAME)
		_round_lift_panel(guide, .026)
		guide.material_override = chassis_coat
		var cap := _box(parent, "Polished guide rail cap %s" % side, Vector3(.14, .025, 5.77),
			Vector3(rail_x, rail_deck - .0125, 1.19), STEEL)
		cap.material_override = rail_cap_finish
		var roller_center := CONTAINER_ROLLER_CENTER + Vector3.RIGHT * rail_x
		var roller := _pivot(parent, "Rear guide roller pivot %s" % side, roller_center)
		_cylinder(roller, "Rear guide roller", CONTAINER_ROLLER_RADIUS, .29,
			Vector3.ZERO, FRAME, Vector3.RIGHT).material_override = chassis_coat
		_cylinder(parent, "Guide roller spindle %s" % side, .055, .34,
			roller_center, STEEL, Vector3.RIGHT).material_override = rail_cap_finish

		var lock_x: float = side * .85
		var lock_center := Vector3(lock_x, 1.235, 2.08)
		var bracket := _box(parent, "Transport lock bracket %s" % side,
			Vector3(.29, .16, .25), Vector3(side * .735, 1.14, 2.08), FRAME)
		_round_lift_panel(bracket, .024)
		bracket.material_override = chassis_coat
		var lock := _pivot(parent, "Transport lock pivot %s" % side, lock_center)
		_cylinder(parent, "Transport lock pin %s" % side, .044, .146,
			lock_center - Vector3.UP * .013, STEEL).material_override = rail_cap_finish
		_box(lock, "Forged lock shoulder", Vector3(.093, .101, .12),
			Vector3(-side * .024, .044, 0), FRAME).material_override = chassis_coat
		var jaw := _box(lock, "Forged lock jaw", Vector3(.173, .043, .117),
			Vector3(-side * .126, .099, 0), STEEL)
		_round_lift_panel(jaw, .012)
		jaw.material_override = rail_cap_finish
		lock.rotation.y = side * PI * .5
		var protection_x: float = side * 1.14
		for height in [.50, .78]:
			var guard := _box(parent, "Aluminium side guard %s %s" % [side, height], Vector3(.10, .09, 2.25),
				Vector3(protection_x, height, -.37), STEEL)
			_round_lift_panel(guard, .027)
			guard.material_override = guard_finish
		for z in [-1.34, .62]:
			_box(parent, "Side guard stanchion", Vector3(.10, .42, .102),
				Vector3(protection_x, .64, z), FRAME).material_override = chassis_coat
			_box(parent, "Side guard chassis mount", Vector3(.57, .086, .106),
				Vector3(side * .863, .70, z), FRAME).material_override = chassis_coat
		_box(parent, "Side guard amber marker", Vector3(.025, .062, .135), Vector3(side * 1.20, .79, .58), AMBER)
	var frame := _pivot(parent, "Hooklift rear hinge", Vector3(0, 1.17, 3.78))
	_cylinder(frame, "Hooklift pivot pin", .116, .71, Vector3.ZERO, STEEL, Vector3.RIGHT)
	var arm := _pivot(frame, "Hooklift arm hinge", Vector3(0, .04, -1.62))
	_beam(frame, "Tilting subframe", Vector3.ZERO, arm.position, .38, .20, FRAME)
	_beam(arm, "Sliding hook arm", Vector3.ZERO, Vector3(0, .04, -4.11), .28, .22, FRAME)
	_beam(arm, "Hook upright", Vector3(0, .04, -4.11), Vector3(0, .79, -4.11), .24, .20, FRAME)
	_beam(arm, "Hook nose", Vector3(0, .79, -4.11), Vector3(0, .79, -3.86), .17, .14, YELLOW)
	_beam(arm, "Raised hook tip", Vector3(0, .79, -3.86), Vector3(0, .92, -3.86), .17, .13, YELLOW)
	_pivot(arm, "Hook throat", Vector3(0, .83, -3.94))
	_build_container_hydraulics(parent, frame)
	# The cab/gear are now fully formed. Keep hooklift and transport mechanisms
	# outside these fixed groups, and retain every source node for fit queries.
	_batch_carrier_fixed_parts(parent,true)
	_batch_container_cockpit(parent)

func _batch_container_cockpit(parent:Node3D) -> void:
	var candidates:Array[MeshInstance3D]=[]
	var scopes:Array[Node]=parent.find_children('Lift cab seat*','Node3D',false,false)
	for label in ['Dashboard','Steering column','Container instrument panel','Angled centre dashboard console']:
		scopes.append(parent.get_node(label))
	for scope in scopes:
		var parts:Array[Node]=scope.find_children('*','MeshInstance3D',true,false)
		if scope is MeshInstance3D:parts.append(scope)
		for part:MeshInstance3D in parts:
			var cursor:Node=part;var moving:=false
			while cursor!=parent:
				if String(cursor.name)=='Needle pivot' or cursor.has_meta('moving_instrument'):moving=true
				cursor=cursor.get_parent()
			if not moving:candidates.append(part)
	preload('res://scripts/fixed_vehicle_assembly.gd').build(parent,candidates,'Carrier fixed cockpit trim',2,true)

func _fit_container_chassis_oil_lines(truck: Node3D) -> void:
	# Short, fixed feed and return connections descend from the oil tank behind
	# the side guard. They do not cross the moving container's swept volume.
	for index in 2:
		var z: float = .12 + index * .11
		var port := Vector3(1.055, .65, z)
		var lower := Vector3(1.072, .49, z)
		var inward := Vector3(.963, .49, z + .18)
		_cylinder(truck, "Tank oil outlet ferrule %s" % index, .029, .040,
			port, STEEL, Vector3.RIGHT)
		_shaft(truck, "Tank oil connection %s" % index, port, lower, .020, TIRE)
		_shaft(truck, "Tank oil rail feed %s" % index, lower, inward, .020, TIRE)
		var clip := _box(truck, "Tank oil connection clip %s" % index,
			Vector3(.080, .055, .047), inward, FRAME)
		_round_lift_panel(clip, .008)

func _build_container_side_equipment(truck: Node3D, chassis: StandardMaterial3D,
		aluminium: StandardMaterial3D) -> void:
	var tank := _pivot(truck, "Chassis hydraulic reservoir", Vector3(.84, .662, -.42))
	var shell := _box(tank, "Welded oil tank shell", Vector3(.434, .484, 1.31),
		Vector3.ZERO, STEEL)
	_round_lift_panel(shell, .087)
	shell.material_override = aluminium
	for z in [-.40, .40]:
		var strap := _box(tank, "Rubber lined tank strap", Vector3(.456, .501, .062),
			Vector3(0, 0, z), FRAME)
		_round_lift_panel(strap, .029)
		strap.material_override = chassis
		_box(tank, "Chassis saddle", Vector3(.466, .091, .105),
			Vector3(-.082, -.233, z), FRAME).material_override = chassis
		_box(tank, "Tank saddle rail cleat", Vector3(.105, .238, .106),
			Vector3(-.263, -.131, z), FRAME).material_override = chassis
	var neck := Vector3(.105, .256, -.405)
	_cylinder(tank, "Filler neck", .052, .064, neck, STEEL).material_override = aluminium
	_cylinder(tank, "Knurled filler cap", .062, .032, neck + Vector3.UP * .036, TIRE)
	var sight := _box(tank, "Oil level sight glass", Vector3(.022, .124, .041),
		Vector3(.217, .054, .235), GLASS)
	_round_lift_panel(sight, .010)
	_box(sight, "Oil level indication", Vector3(.007, .063, .023),
		Vector3(.011, -.020, 0), AMBER)
	_cylinder(tank, "Return filter cover", .077, .035, Vector3(-.07, .249, .18), FRAME)
	var locker := _pivot(truck, "Chassis tool locker", Vector3(-.836, .662, -.36))
	var case_shell := _box(locker, "Welded locker case", Vector3(.440, .425, 1.22),
		Vector3.ZERO, FRAME)
	_round_lift_panel(case_shell, .051)
	case_shell.material_override = chassis
	var seal := _box(locker, "Rubber door seal", Vector3(.031, .375, 1.163),
		Vector3(-.209, 0, 0), TIRE)
	_round_lift_panel(seal, .014)
	var door := _box(locker, "Pressed aluminium locker door", Vector3(.046, .350, 1.135),
		Vector3(-.229, 0, 0), STEEL)
	_round_lift_panel(door, .022)
	door.material_override = aluminium
	for z in [-.40, .40]:
		_box(locker, "Locker chassis bracket", Vector3(.426, .091, .102),
			Vector3(.086, -.198, z), FRAME).material_override = chassis
		_box(locker, "Locker bracket rail cleat", Vector3(.104, .202, .106),
			Vector3(.261, -.118, z), FRAME).material_override = chassis
		_cylinder(locker, "Locker hinge barrel", .024, .142,
			Vector3(-.220, -.179, z), STEEL, Vector3.BACK).material_override = aluminium
	for z in [-.32, .32]:
		var latch := _box(locker, "Recessed paddle latch", Vector3(.023, .10, .145),
			Vector3(-.25, .048, z), TIRE)
		_round_lift_panel(latch, .011)
		_box(latch, "Paddle grip", Vector3(.008, .041, .093),
			Vector3(-.012, .008, 0), STEEL).material_override = aluminium

func _build_container_rear(truck: Node3D, chassis: StandardMaterial3D, steel: StandardMaterial3D) -> void:
	var tail := _pivot(truck, "Container rear protection", Vector3(0, 0, 4.22))
	var beam := _box(tail, "Rear underrun crossmember", Vector3(2.22, .17, .18),
		Vector3(0, .51, .045), FRAME)
	_round_lift_panel(beam, .047)
	beam.material_override = chassis
	_box(tail, "Rear chassis tie member", Vector3(1.20, .14, .16),
		Vector3(0, .825, -.121), FRAME).material_override = chassis
	for side in [-1, 1]:
		var suffix := " %s" % side
		_beam(tail, "Underrun brace" + suffix, Vector3(side * .53, .51, .018),
			Vector3(side * .53, .744, -.31), .135, .125, FRAME).material_override = chassis
		_box(tail, "Rear lamp carrier" + suffix, Vector3(.43, .082, .145),
			Vector3(side * .723, .775, -.097), FRAME).material_override = chassis
		var pod := _pivot(tail, "Rear combination lamp" + suffix, Vector3(side * .880, .75, .04))
		var housing := _box(pod, "Gasketed lamp housing", Vector3(.416, .17, .139),
			Vector3.ZERO, TIRE)
		_round_lift_panel(housing, .031)
		for index in 4:
			var size := Vector3(.073, .097, .019)
			var tint: Color = [Color("#dce6e9"), Color("#921a23"), Color("#a71b20"), Color("#cc7d20")][index]
			var label: String = ["Reversing lens", "Tail lamp brake lens", "Tail lamp position lens", "Rear indicator lens"][index]
			var glass := _box(pod, label, size, Vector3(side * ((index - 1.5) * .083), 0, .072), tint)
			_round_lift_panel(glass, .008)
			var lens: StandardMaterial3D = city._material(tint, .26)
			if index in [1, 2]:
				lens.resource_name = "Tail lamp"
			# Rounded geometry is shared; per-lamp authored surface materials are not.
			glass.mesh=glass.mesh.duplicate()
			glass.mesh.surface_set_material(0, lens)
			glass.material_override = null
		for end in [-1, 1]:
			_cylinder(pod, "Lamp face screw", .010, .013, Vector3(end * .181, 0, .067),
				STEEL, Vector3.BACK).material_override = steel
		var reflector := _box(tail, "Underrun reflector" + suffix, Vector3(.192, .053, .012),
			Vector3(side * .939, .51, .136), RED)
		_round_lift_panel(reflector, .005)

func _fit_container_front(parent: Node3D, cab: Node3D, tint: Color) -> void:
	_fit_lift_lower_body(parent, cab, tint, true)
	for mesh: MeshInstance3D in cab.find_children("*", "MeshInstance3D", false, false):
		var label := String(mesh.name)
		if label.begins_with("Headlamp lens") or label.begins_with("Corner indicator") \
				or label.begins_with("Grille slat") or label.begins_with("Running light strip") or label == "Recessed grille":
			mesh.hide()
	var grille := _pivot(cab, "Container upper grille", Vector3(0, .395, -1.102))
	var surround := _box(grille, "Upper grille surround", Vector3(1.49, .297, .092),
		Vector3(0, 0, -.014), FRAME)
	_round_lift_panel(surround, .038)
	var inlet := _box(grille, "Upper radiator recess", Vector3(1.35, .211, .025),
		Vector3(0, -.005, -.062), Color("#1b2024"))
	_round_lift_panel(inlet, .012)
	for index in 30:
		_box(grille, "Recessed radiator fin", Vector3(.012, .196, .017),
			Vector3((index - 14.5) * .043, -.005, -.078), Color("#323a40"))
	for index in 3:
		var bar := _box(grille, "Swept grille crossbar", Vector3(1.38, .032, .046),
			Vector3(0, (index - 1) * .069, -.104), FRAME)
		_round_lift_panel(bar, .014)
		_box(bar, "Satin leading edge", Vector3(1.277, .008, .004),
			Vector3(0, .005, -.024), Color("#879196"))
	for side in [-1, 1]:
		var bezel := cab.get_node("Headlamp bezel %s" % side) as MeshInstance3D
		_round_lift_panel(bezel, .031)
		_build_lift_headlamp(cab, side)

func _fit_container_cab_shell(parent: Node3D, cab: Node3D, tint: Color) -> void:
	_fit_lift_glazing(cab, tint)
	_fit_lift_door_equipment(cab)
	_fit_container_sunblind(cab)
	var roof := cab.get_node("Roof cap") as MeshInstance3D
	roof.position = Vector3.ZERO
	roof.mesh = _container_cab_crown()
	roof.material_override = city._material(tint, .46, false, "paint")
	cab.get_node("Rear cab shell").free()
	var skirt := _box(cab, "Cab rear lower closure", Vector3(2.24, .51, .143),
		Vector3(0, .35, .944), tint)
	_round_lift_panel(skirt, .061)
	skirt.material_override = roof.material_override
	var liner := _box(cab, "Rear cab fabric trim", Vector3(2.13, 1.14, .046),
		Vector3(0, .686, .841), FRAME)
	_round_lift_panel(liner, .020)
	liner.material_override = city._material(Color("#9fa4a2"), .96, false, "weave")
	_fit_container_visor(cab)
	for side in [-1, 1]:
		var suffix := " %s" % side
		var b_pillar := cab.get_node("B pillar" + suffix) as MeshInstance3D
		_round_lift_panel(b_pillar, .032)
		b_pillar.material_override = roof.material_override
		var bracket := _box(cab, "Visor end mount" + suffix, Vector3(.087, .108, .169),
			Vector3(side * 1.005, 1.42, -.842), tint)
		_round_lift_panel(bracket, .037)
	for beacon: Node3D in parent.find_children("Amber warning beacon*", "Node3D", false, false):
		beacon.position.y = cab.position.y + roof.get_aabb().end.y

func _fit_container_visor(cab: Node3D) -> void:
	var visor := MeshInstance3D.new()
	visor.name = "Rounded windscreen visor"
	visor.material_override = city._material(Color("#243640"), .32)
	cab.add_child(visor)
	# Sweep a folded lip back to the mounts, keeping the rear flange at the roof.
	# The section builder extrudes along local Z, so local X points forward.
	var sections: Array[PackedVector3Array] = []
	for x: float in [-1.078, -1.035, -.92, -.66, 0, .66, .92, 1.035, 1.078]:
		var shoulder := smoothstep(.83, 1.10, absf(x))
		var reach := 1.106 - .045 * x * x - .115 * shoulder
		var lip := 1.343 + .043 * shoulder
		sections.append(PackedVector3Array([
			Vector3(.812, 1.416, x), Vector3(reach - .049, lip + .009, x),
			Vector3(reach - .012, lip, x), Vector3(reach, lip + .016, x),
			Vector3(reach - .031, 1.453, x), Vector3(reach - .062, 1.474, x),
			Vector3(.812, 1.489, x),
		]))
	_fit_lift_section_mesh(visor, sections)
	visor.rotation.y = PI / 2

func _fit_container_sunblind(cab: Node3D) -> void:
	# A short integrated blind follows the upper inside edge of the windshield.
	# It stays above the driver sight line and below the pressed roof liner.
	var fabric: StandardMaterial3D = city._material(Color("#444a4a"), .92, false, "weave")
	var housing := _box(cab, "Interior sunblind cassette", Vector3(1.86, .073, .082),
		Vector3(0, 1.328, -.730), FRAME)
	_round_lift_panel(housing, .027)
	var panel := _box(cab, "Interior sunblind fabric", Vector3(1.78, .106, .012),
		Vector3(0, 1.245, -.764), FRAME)
	_round_lift_panel(panel, .006)
	panel.material_override = fabric
	var hem := _box(cab, "Interior sunblind lower hem", Vector3(1.78, .013, .021),
		Vector3(0, 1.190, -.766), TIRE)
	_round_lift_panel(hem, .005)
	for side in [-1, 1]:
		var end_cap := _box(cab, "Sunblind cassette end %s" % side,
			Vector3(.026, .089, .096), Vector3(side * .936, 1.328, -.730), FRAME)
		_round_lift_panel(end_cap, .011)


func _container_cab_crown() -> ArrayMesh:
	return preload("res://vehicles/carrier_roof.gd").build()


func _build_container_instruments(parent: Node3D) -> void:
	var cluster := _pivot(parent, "Container instrument panel", Vector3(-.53, 1.64, -3.99))
	var mount := _box(cluster, "Instrument housing saddle", Vector3(.43, .047, .17),
		Vector3(0, -.111, -.060), FRAME)
	_round_lift_panel(mount, .018)
	var hood := _box(cluster, "Moulded instrument hood", Vector3(.552, .224, .155),
		Vector3(0, .003, -.030), FRAME)
	_round_lift_panel(hood, .047)
	var face := _box(cluster, "Recessed dial panel", Vector3(.492, .177, .031),
		Vector3(0, .006, .043), Color("#1b2328"))
	_round_lift_panel(face, .014)
	_box(cluster, "Speed display glass", Vector3(.143, .057, .008), Vector3(0, .049, .066), Color("#25383c"))
	var readout := Label3D.new()
	readout.name = "Container dashboard speed"
	readout.position = Vector3(0, .049, .071)
	readout.pixel_size = .00105
	readout.font_size = 27
	readout.outline_size = 0
	readout.modulate = Color("#d7f0ed")
	readout.text = city.tr("%d km/h") % 0
	cluster.add_child(readout)
	for side in [-1, 1]:
		var gauge := _pivot(cluster, "Speed gauge" if side < 0 else "Engine gauge",
			Vector3(side * .150, -.004, .064))
		_cylinder(gauge, "Instrument bezel", .067, .015, Vector3.ZERO, Color("#6a7479"), Vector3.BACK)
		_cylinder(gauge, "Matte dial", .061, .016, Vector3(0, 0, .004), Color("#181e23"), Vector3.BACK)
		for index in 11:
			var angle := lerpf(deg_to_rad(126), deg_to_rad(-126), index / 10.0)
			var radial := Vector2.UP.rotated(-angle)
			var tick := _box(gauge, "Dial scale tick", Vector3(.0026, .010 if index % 5 == 0 else .006, .002),
				Vector3(radial.x * .051, -radial.y * .051, .014), Color("#d0dad7"))
			tick.rotation.z = angle
		var pointer := _pivot(gauge, "Needle pivot", Vector3(0, 0, .018))
		pointer.rotation.z = deg_to_rad(126)
		_box(pointer, "Dial needle", Vector3(.0036, .046, .003), Vector3(0, .018, 0), Color("#f27954"))
		_cylinder(gauge, "Needle hub", .007, .005, Vector3(0, 0, .021), FRAME, Vector3.BACK)
	for index in 3:
		_box(cluster, "Recessed status window", Vector3(.018, .008, .004),
			Vector3((index - 1) * .029, -.023, .063), Color("#436760"))

func _build_lift_seats(parent: Node3D) -> void:
	super._build_lift_seats(parent)
	# Both seats share one woven insert finish, distinct from the dark bolsters.
	var cloth := city._material(Color("#8299a9"), .93, false, "weave") as StandardMaterial3D
	for seat in parent.find_children("Lift cab seat *", "Node3D", false, false):
		seat.get_node("Seat fabric cushion").material_override = cloth
		seat.get_node("Reclined upholstered back/Backrest woven centre").material_override = cloth

func _build_work_truck_cockpit(parent: Node3D, lift_seats := false, shared_cluster := true) -> void:
	super._build_work_truck_cockpit(parent,lift_seats,shared_cluster)
