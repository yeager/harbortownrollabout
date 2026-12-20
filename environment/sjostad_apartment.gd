extends Node3D

# Local X points inland; the promenade faces the negative X facade.
const Winter := preload("res://environment/winter_facade_lights.gd")
const BAY := preload("res://environment/sjostad_bay.obj")
const STAIR_Z := -2.9
const STAIR_WIDTH := 2.2
var batches := {}
var unit_box := BoxMesh.new()

func _box(finish: Material, pos: Vector3, size: Vector3, angle := 0.0) -> void:
	if not batches.has(finish):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(finish)
		batches[finish] = surface
	var transform := Transform3D(Basis(Vector3.RIGHT,angle).scaled_local(size),pos)
	batches[finish].append_from(unit_box,0,transform)

func _finish(color: String, surface := "mineral", roughness := .80) -> StandardMaterial3D:
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color(color)
	finish.roughness = roughness
	preload("res://art/surfaces/model_finish.gd").apply(finish, surface)
	return finish

func _glaze(glazing: BaseMaterial3D, pos: Vector3, size: Vector3) -> void:
	# Keep transparent surfaces separate so Godot can sort floors by camera distance.
	var panel := MeshInstance3D.new()
	panel.name = "Glass panel"
	panel.mesh = unit_box
	panel.position = pos
	panel.scale = size
	panel.material_override = glazing
	panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(panel)

func _stair(floors: int, glow: Material, rail: Material, glazing: BaseMaterial3D) -> void:
	var floor_finish := _finish("#a99c84")
	for level in floors:
		var base := level*2.8
		_box(floor_finish,Vector3(-6.20,base+.08,STAIR_Z),Vector3(1.62,.16,STAIR_WIDTH))
		# Switchback flights sit behind a transparent curtain wall in a real recess.
		for flight in 2:
			var direction := 1.0 if flight==0 else -1.0
			var flight_x := -6.63+.70*flight
			for step in 8:
				var t := (step+.5)/8.0
				var z := STAIR_Z+direction*(-.90+1.80*t)
				_box(floor_finish,Vector3(flight_x,base+1.40*(flight+t),z),Vector3(.67,.13,.24))
			var rise_angle := -direction*atan2(1.4,1.8)
			_box(rail,Vector3(flight_x-.31,base+1.40*flight+1.42,STAIR_Z),
				Vector3(.031,.038,2.28),rise_angle)
		_box(glow,Vector3(-5.53,base+1.41,STAIR_Z),Vector3(.07,2.51,STAIR_WIDTH-.12))
		_box(glow,Vector3(-6.06,base+2.62,STAIR_Z),Vector3(.96,.045,.085))
		for dz in [-.55,.55]:
			_glaze(glazing,Vector3(-6.99,base+1.42,STAIR_Z+dz),Vector3(.025,2.72,1.08))
		_box(rail,Vector3(-7.005,base+.07,STAIR_Z),Vector3(.073,.085,STAIR_WIDTH))
	_box(rail,Vector3(-7.005,floors*1.4,STAIR_Z),Vector3(.072,floors*2.8,.065))

func _balcony(y: float, bay_z: float, width: float, slab: Material, metal: Material, glazing: BaseMaterial3D) -> void:
	_box(slab,Vector3(-7.59,y,bay_z),Vector3(1.33,.17,width+.14))
	_box(slab,Vector3(-8.20,y-.056,bay_z),Vector3(.14,.072,width+.12))
	var half_width := width*.5
	for panel in [-1,1]:
		_glaze(glazing,Vector3(-8.20,y+.584,bay_z+panel*width*.25),
			Vector3(.031,.906,half_width-.073))
	_box(metal,Vector3(-8.20,y+1.062,bay_z),Vector3(.065,.055,width+.065))
	for post in [-1,0,1]:
		var z: float = bay_z+post*half_width
		_box(metal,Vector3(-8.20,y+.571,z),Vector3(.059,.968,.060))
		_box(metal,Vector3(-8.20,y+.1,z),Vector3(.089,.035,.115))
		for panel_side in [-1,1]:
			if post == panel_side:
				continue
			for height in [.295,.88]:
				_box(metal,Vector3(-8.20,y+height,z+panel_side*.051),Vector3(.052,.073,.064))
	for edge in [-1,1]:
		var z: float = bay_z+edge*half_width
		_glaze(glazing,Vector3(-7.627,y+.584,z),Vector3(1.055,.906,.031))
		_box(metal,Vector3(-7.612,y+1.062,z),Vector3(1.237,.055,.065))
		_box(metal,Vector3(-7.08,y+.571,z),Vector3(.059,.968,.060))
		for x in [-8.144,-7.134]:
			for height in [.295,.88]:
				_box(metal,Vector3(x,y+height,z),Vector3(.064,.073,.052))

func _entrance(wood: Material, trim: Material, stone: Material, glazing: BaseMaterial3D) -> void:
	var center := -.55
	_box(trim,Vector3(-7.015,1.10,center),Vector3(.095,2.38,1.73))
	_glaze(glazing,Vector3(-7.076,1.11,center-.30),Vector3(.025,2.18,.92))
	_glaze(glazing,Vector3(-7.076,1.11,center+.51),Vector3(.025,2.18,.55))
	for edge in [-.84,.18,.84]:
		_box(wood,Vector3(-7.11,1.10,center+edge),Vector3(.105,2.38,.074))
	for height in [.015,2.24]:
		_box(wood,Vector3(-7.11,height,center),Vector3(.105,.076,1.74))
	_box(trim,Vector3(-7.15,1.07,center+.02),Vector3(.10,.033,.036))
	_box(trim,Vector3(-7.15,.85,center+.02),Vector3(.10,.033,.036))
	_box(wood,Vector3(-7.214,.96,center+.02),Vector3(.035,.25,.036))
	_box(stone,Vector3(-7.19,.004,center),Vector3(.36,.055,1.80))
	_box(trim,Vector3(-7.47,2.43,center),Vector3(1.02,.105,2.04))
	_box(wood,Vector3(-7.48,2.365,center),Vector3(.99,.034,1.94))
	_box(stone,Vector3(-7.40,2.338,center),Vector3(.13,.027,.69))

func build(floors: int, variant: int, window_batches: Array, glazing: BaseMaterial3D, stair_glow: Material) -> void:
	name = "Sjöstadsfasad"
	unit_box.size = Vector3.ONE
	var height := floors*2.8
	var ivory := _finish("#f0eadd")
	var surround := _finish("#c9975b", "wood", .56)
	var accent := _finish(["#bb6549","#4b5355","#cdac77"][variant%3])
	var end_volume := accent if variant%3<2 else ivory
	var rail := _finish("#5c6665", "brushed", .31)
	rail.metallic = .72
	var slab := _finish("#d6d4bf")
	var parapet := _finish("#afb2a9", "brushed", .46)
	parapet.metallic = .55
	# Rear mass and two wings leave a full-height glazed slot at the canal face.
	_box(ivory,Vector3(.76,height*.5-.16,0),Vector3(12.48,height,10))
	# Projecting coloured end wing continues around the corner onto the inland face.
	_box(end_volume,Vector3(4.60,height*.5-.16,0),Vector3(4.77,height,10.03))
	for span in [Vector2(-5,STAIR_Z-STAIR_WIDTH*.5),Vector2(STAIR_Z+STAIR_WIDTH*.5,5)]:
		var width: float = span.y-span.x
		_box(ivory,Vector3(-6.22,height*.5-.16,(span.x+span.y)*.5),Vector3(1.56,height,width))
	_box(accent,Vector3(-6.97,height*.5,-4.48),Vector3(.12,height,1.02))
	for jamb in [-1,1]:
		_box(accent,Vector3(-7.08,height*.5,STAIR_Z+jamb*(STAIR_WIDTH*.5+.105)),Vector3(.22,height,.21))
	_stair(floors,stair_glow,rail,glazing)
	_entrance(surround,rail,slab,glazing)
	# Upper glazed bays and their honey-coloured picture frame alternate with a loggia.
	var bay_z := 2.72
	var bay_width := 3.95
	for side in [-1,1]:
		_box(surround,Vector3(-7.11,height*.5+.04,bay_z+side*bay_width*.5),
			Vector3(.32,height,.26))
	for level in floors:
		var y := level*2.8
		if level>0:
			_box(surround,Vector3(-7.11,y,bay_z),Vector3(.32,.18,bay_width+.24))
		for column in 3:
			var z := bay_z+(column-1)*1.22
			var finish := posmod(level+column+variant,4)
			window_batches[finish].append(Transform3D(Basis.from_scale(Vector3(.065,2.34,1.17)),
				position+Vector3(-7.035,y+1.36,z)))
			if column<2:
				_box(rail,Vector3(-7.09,y+1.36,z+.612),Vector3(.10,2.38,.052))
		_box(rail,Vector3(-7.08,y+1.88,bay_z),Vector3(.085,.052,3.73))
		if level>0:
			var door_finish: Array = window_batches[(level+variant)%4]
			for panel in [Vector2(-1.04,.82),Vector2(-.21,.66)]:
				door_finish.append(Transform3D(Basis.from_scale(Vector3(.06,1.96,panel.y)),
					position+Vector3(-7.035,y+1.16,panel.x)))
			for z in [-1.50,-.59,.16]:
				_box(rail,Vector3(-7.067,y+1.16,z),Vector3(.095,2.09,.064))
			for height_above_deck in [.125,2.184]:
				_box(rail,Vector3(-7.067,y+height_above_deck,-.67),Vector3(.105,.066,1.72))
			_box(parapet,Vector3(-7.105,y+.103,-.67),Vector3(.20,.035,1.71))
			_box(rail,Vector3(-7.123,y+1.10,-.646),Vector3(.04,.137,.040))
			_box(parapet,Vector3(-7.153,y+1.11,-.704),Vector3(.046,.032,.129))
			for hinge_y in [.37,1.99]:
				_box(parapet,Vector3(-7.125,y+hinge_y,-1.47),Vector3(.045,.109,.041))
			_balcony(y,-.58,2.18,slab,rail,glazing)
			if posmod(level+variant,4)!=0:
				Winter.string(self,PackedVector3Array([Vector3(-7.13,y+1.03,-1.715),Vector3(-8.245,y+1.03,-1.715),Vector3(-8.245,y+1.03,.555),Vector3(-7.13,y+1.03,.555)]),level+variant)
				if posmod(level+variant,3)==0:Winter.wreath(self,Transform3D(Basis(Vector3.UP,-PI/2),Vector3(-8.25,y+.58,-.58)))
			if level%3==1:
				var shade_pos := Vector3(-7.60,y+2.28,-.58)
				var shade_basis := Basis(Vector3.BACK,.16).scaled_local(Vector3(1.39,.055,2.19))
				batches[accent].append_from(unit_box,0,Transform3D(shade_basis,shade_pos))
				_box(accent,shade_pos+Vector3(-.65,-.15,0),Vector3(.05,.13,2.19))
		if posmod(level+variant,3)!=1:
			Winter.star(self,Transform3D(Basis(Vector3.UP,-PI/2),Vector3(-7.087,y+2.17,bay_z+(posmod(level+variant,3)-1)*1.22)),.21)
		for face in [-1,1]:
			for bay in [-4.75,-.20,4.24]:
				var wx: float = bay
				for half in [-1,1]:
					var center := position+Vector3(wx+half*.58,y+1.45,face*5.035)
					window_batches[posmod(variant+level+half+roundi(wx),4)].append(
						Transform3D(Basis.from_scale(Vector3(1.10,1.74,.06)),center))
				var frame_z: float = face*5.055
				for jamb in [-1.15,0,1.15]:
					_box(rail,Vector3(wx+jamb,y+1.45,frame_z),Vector3(.073,1.82,.092))
				for frame_y in [.558,2.34]:
					_box(rail,Vector3(wx,y+frame_y,frame_z),Vector3(2.36,.068,.092))
				_box(parapet,Vector3(wx,y+.516,face*5.108),Vector3(2.42,.034,.225),
					face*deg_to_rad(20))
				_box(parapet,Vector3(wx,y+.474,face*5.211),Vector3(2.42,.047,.03))
			if level>0:
				_box(accent,Vector3(.02,y+.42,face*5.52),Vector3(2.94,.72,.10))
				_box(slab,Vector3(.02,y,face*5.27),Vector3(3,.14,.62))
		for bay in [-3.3,0,3.3]:
			var center_z: float = bay
			# Keep the street floor flush below the projecting upper windows.
			if level == 0 and bay == 0:
				# Slatted service screen with a solid mounting band for the address plate.
				_box(rail,Vector3(7.025,1.35,0),Vector3(.07,2.50,2.54))
				for slat in range(-9,10):
					_box(surround,Vector3(7.09,1.35,slat*.13),Vector3(.08,2.42,.09))
				_box(accent,Vector3(7.098,1.85,0),Vector3(.068,.55,2.54))
				continue
			var wall := 7.0
			if level > 0:
				var cladding := accent if bay == 0 else ivory
				batches[cladding].append_from(BAY,0,Transform3D(Basis.IDENTITY,Vector3(wall,y,center_z)))
				wall += .35
			var glass_batch: Array = window_batches[posmod(level+int(bay)+variant,4)]
			for pane in [Vector2(-.37,1.03),Vector2(.54,.70)]:
				glass_batch.append(Transform3D(Basis.from_scale(Vector3(.065,1.69,pane.y)),
					position+Vector3(wall+.032,y+1.39,center_z+pane.x)))
			for jamb in [-.91,.16,.91]:
				_box(rail,Vector3(wall+.044,y+1.39,center_z+jamb),Vector3(.09,1.80,.065))
			for frame_y in [.52,2.26]:
				_box(rail,Vector3(wall+.044,y+frame_y,center_z),Vector3(.09,.066,1.88))
			var sill := Transform3D(Basis(Vector3.BACK,-deg_to_rad(20)).scaled_local(Vector3(.22,.035,1.93)),
				Vector3(wall+.11,y+.477,center_z))
			batches[parapet].append_from(unit_box,0,sill)
			_box(parapet,Vector3(wall+.212,y+.425,center_z),Vector3(.031,.057,1.93))

	_box(surround,Vector3(-7.11,height-.1,bay_z),Vector3(.32,.24,bay_width+.24))
	_box(parapet,Vector3(0,height-.08,0),Vector3(14.35,.17,10.32))
	_box(ivory,Vector3(.95,height+1.04,.20),Vector3(9.5,2.26,6.20))
	_box(parapet,Vector3(.95,height+2.23,.20),Vector3(10.13,.15,6.64))
	for z in [-1.91,.03,1.97]:
		window_batches[posmod(variant+roundi(z),4)].append(Transform3D(Basis.from_scale(Vector3(.07,1.85,1.73)),
			position+Vector3(-3.84,height+.99,z)))
	# A glazed door and fixed sidelight occupy the centre opening.
	for jamb_z in [-.84,.14,.90]:
		_box(surround,Vector3(-3.90,height+1.0,jamb_z),Vector3(.085,1.97,.068))
	for lintel_y in [.086,1.94]:
		_box(surround,Vector3(-3.90,height+lintel_y,.03),Vector3(.085,.085,1.81))
	_box(rail,Vector3(-3.98,height+.045,-.35),Vector3(.25,.07,1.04))
	_box(rail,Vector3(-3.97,height+1.03,.12),Vector3(.12,.07,.07))
	_box(rail,Vector3(-4.03,height+1.03,.055),Vector3(.04,.04,.17))
	if variant % 2 == 0:
		# Keep the route from the glazed door clear, with seating at one end.
		var tabletop := CylinderMesh.new()
		tabletop.radial_segments = 24
		tabletop.rings = 0
		tabletop.top_radius = .36
		tabletop.bottom_radius = .36
		tabletop.height = .045
		batches[surround].append_from(tabletop,0,Transform3D(Basis.IDENTITY,Vector3(-5.42,height+.74,2.62)))
		_box(rail,Vector3(-5.42,height+.37,2.62),Vector3(.055,.74,.055))
		_box(rail,Vector3(-5.42,height+.03,2.62),Vector3(.40,.045,.40))
		for facing in [-1,1]:
			var seat_z: float = 2.62 + facing*.70
			_box(surround,Vector3(-5.42,height+.45,seat_z),Vector3(.43,.055,.40))
			for across in [-1,1]:
				for along in [-1,1]:
					var back: bool = along == facing
					var leg_height := .85 if back else .44
					_box(rail,Vector3(-5.42+across*.18,height+leg_height*.5,seat_z+along*.17),Vector3(.031,leg_height,.031))
			for back_y in [.66,.79]:
				_box(surround,Vector3(-5.42,height+back_y,seat_z+facing*.17),Vector3(.43,.09,.032))
	# Glazing bays share the existing transparent surface, with posts at each joint.
	for joint in range(-4,5):
		_box(rail,Vector3(-6.87,height+.49,joint*1.20),Vector3(.055,.96,.045))
		_box(rail,Vector3(-6.87,height+.025,joint*1.20),Vector3(.14,.055,.15))
	_glaze(glazing,Vector3(-6.87,height+.49,0),Vector3(.035,.94,9.61))
	_box(rail,Vector3(-6.87,height+.99,0),Vector3(.055,.04,9.68))
	for side in [-1,1]:
		for joint in range(1,5):
			var post_x := -6.87 + joint*1.09
			_box(rail,Vector3(post_x,height+.49,side*4.80),Vector3(.045,.96,.055))
			_box(rail,Vector3(post_x,height+.025,side*4.80),Vector3(.15,.055,.14))
		_glaze(glazing,Vector3(-4.68,height+.49,side*4.80),Vector3(4.35,.94,.035))
		_box(rail,Vector3(-4.68,height+.99,side*4.80),Vector3(4.39,.04,.055))
	Winter.string(self,PackedVector3Array([Vector3(-4.3,height+.95,-4.85),Vector3(-6.925,height+.95,-4.85),Vector3(-6.925,height+.95,4.85),Vector3(-4.3,height+.95,4.85)]),variant)
	for finish in batches:
		var part := MeshInstance3D.new()
		part.mesh = batches[finish].commit()
		add_child(part)
	batches.clear()
