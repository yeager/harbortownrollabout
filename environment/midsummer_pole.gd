extends Node3D

# Each half folds toward the midrib. The shallow notches break up the edge.
const LEAF_EDGE := [Vector2(.16,.70), Vector2(.34,1.0), Vector2(.42,.80),
	Vector2(.49,.92), Vector2(.61,.64), Vector2(.67,.72), Vector2(.81,.35)]

# SurfaceTool.index retains one index per emitted vertex in emission order.
var half_indices := (LEAF_EDGE.size() + 1) * 3

var leaf_offsets := PackedInt32Array()
var vertex_count := 0
var foliage := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var obstacle: AABB
var obstacle_index: int
var wreaths: Array[MeshInstance3D] = []
var wreath_wind_time := INF
var wreath_wind_angle := INF

func _ready() -> void:
	hide()
	obstacle = AABB(position - Vector3(.19,0,.19), Vector3(.38,7.4,.38))
	obstacle_index = get_parent().roadside_solids.size()
	get_parent().roadside_solids.append(AABB())
	rng.seed = 624
	foliage.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := Vector3.UP * 7.4
	dress_beam(Vector3.ZERO, top, .09)
	dress_beam(Vector3(-2.35,5.6,0), Vector3(2.35,5.6,0), .07)
	for side: float in [-1,1]:
		var end := Vector3(side*2.15,5.6,0)
		dress_beam(top,end,.036)
	# Narrow blue and yellow bindings wind through the birch leaves.
	for strand in 2:
		var tint := Color("#267bb6") if strand == 0 else Color("#f5c638")
		for step in 224:
			var a := float(step)/224
			var b := float(step+1)/224
			var start := Vector3(cos(a*TAU*14),0,sin(a*TAU*14))*.15 + Vector3.UP*(.14+a*7.08+strand*.035)
			var end := Vector3(cos(b*TAU*14),0,sin(b*TAU*14))*.15 + Vector3.UP*(.14+b*7.08+strand*.035)
			diamond(start,end,end+Vector3.UP*.028,start+Vector3.UP*.028,tint)
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	add_foliage(finish)
	add_child(preload("res://environment/midsummer_frame.glb").instantiate())
	var flag := preload("res://environment/midsummer_flag.glb").instantiate() as Node3D
	flag.name = "Swedish flag"
	flag.position = top + Vector3(.0118, .10, 0)
	add_child(flag)
	for side: float in [-1, 1]:
		foliage.clear()
		foliage.begin(Mesh.PRIMITIVE_TRIANGLES)
		var centre := Vector3.DOWN*.53
		for i in 40:
			var a := TAU*i/40
			var b := TAU*(i+1)/40
			sprigs(centre + Vector3(sin(a),cos(a),0)*.53,centre + Vector3(sin(b),cos(b),0)*.53,.075)
		var wreath := add_foliage(finish)
		wreath.position = Vector3(side*2.15,5.6,0)
		wreaths.append(wreath)

func add_foliage(finish: StandardMaterial3D) -> MeshInstance3D:
	foliage.generate_normals()
	foliage.index()
	var leaves := MeshInstance3D.new()
	var arrays := foliage.commit_to_arrays()
	var full: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {0.032: _distant_indices(full)})
	leaves.mesh = mesh
	leaf_offsets.clear()
	vertex_count = 0
	leaves.material_override = finish
	add_child(leaves)
	return leaves

func _distant_indices(full: PackedInt32Array) -> PackedInt32Array:
	var distant := PackedInt32Array()
	var cursor := 0
	# Keep flowers, stems and ribbons. Trace the broadest points of each
	# folded leaf half with three triangles, preserving its raised midrib.
	for offset in leaf_offsets:
		if offset > cursor:
			distant.append_array(full.slice(cursor, offset))
		for half_index in 2:
			var start := offset + half_index * half_indices
			var first := 1 - half_index
			var last := half_index
			var previous := full[start + first]
			for facet in [1, 5, LEAF_EDGE.size()]:
				var next := full[start + facet * 3 + last]
				distant.append(previous if half_index else next)
				distant.append(next if half_index else previous)
				distant.append(full[start + facet * 3 + 2])
				previous = next
		cursor = offset + 2 * half_indices
	distant.append_array(full.slice(cursor))
	return distant

func move_wreaths(time: float, wind_angle: float) -> void:
	if not visible or (time == wreath_wind_time and wind_angle == wreath_wind_angle):
		return
	wreath_wind_time = time
	wreath_wind_angle = wind_angle
	var side := sin(wind_angle)
	var forward := cos(wind_angle)
	for index in wreaths.size():
		var sway := .065 * sin(time*1.7 + index*.65)
		var wreath := wreaths[index]
		wreath.rotation = Vector3(sway * side, wreath.rotation.y, sway * forward)

func dress_beam(a: Vector3,b: Vector3,radius: float) -> void:
	sprigs(a,b,radius)
	if not is_equal_approx(a.x,b.x):
		var bundles := ceili(a.distance_to(b)*6.5)
		for i in bundles:
			var origin := a.lerp(b,(i+.5)/bundles)
			var back := Vector3.BACK if i%2 == 0 else Vector3.FORWARD
			var end := origin + back*rng.randf_range(.045,.09) + Vector3.DOWN*rng.randf_range(.13,.28)
			end.x += rng.randf_range(-.10,.10)
			var stem_side := Vector3.RIGHT*.007
			diamond(origin-stem_side,origin+stem_side,end+stem_side*.25,end-stem_side*.25,Color("#66743a"))
			for pair in 4:
				var root := origin.lerp(end,.18+pair*.20)
				for direction in [-1,1]:
					var tip := root + Vector3(direction*(.10-.014*pair),-.075,.025*direction)
					var width := Vector3(direction*.018,.023,.017)
					var tint := Color("#436333").lerp(Color("#9ab84d"),rng.randf())
					birch_leaf(root,tip,width,tint)

func sprigs(a: Vector3,b: Vector3,radius: float) -> void:
	var axis := (b-a).normalized()
	var side := axis.cross(Vector3.BACK).normalized()
	var count := ceili(a.distance_to(b)*110)
	for i in count:
		var angle := i*2.4+rng.randf_range(-.4,.4)
		var out := side*cos(angle)+Vector3.BACK*sin(angle)
		var base := a.lerp(b,float(i)/count)+out*radius*.55
		var tip := base + out*rng.randf_range(.09,.16) + axis*rng.randf_range(-.13,.09) - Vector3.UP*.055
		var wing := axis.cross(out)*rng.randf_range(.036,.064)
		var colour := Color("#254c29").lerp(Color("#83ac40"),rng.randf())
		birch_leaf(base,tip,wing,colour)
		if rng.randf() < .035:
			var petal := Color("#fff7dc") if i%2 else Color("#d27dad")
			for j in 5:
				var turn := TAU*j/5
				var ray := axis*cos(turn)+axis.cross(out)*sin(turn)
				var edge := out.cross(ray)*.013
				diamond(tip,tip+ray*.027+edge,tip+ray*.046,tip+ray*.027-edge,petal)

func birch_leaf(base: Vector3, tip: Vector3, wing: Vector3, tint: Color) -> void:
	leaf_offsets.append(vertex_count)
	vertex_count += 2 * half_indices
	var fold := (tip-base).cross(wing).normalized() * wing.length()*.24
	var midrib := base.lerp(tip,.44) + fold
	for side: float in [-1,1]:
		var previous := base
		for point: Vector2 in LEAF_EDGE:
			var edge := base.lerp(tip,point.x) + wing*side*point.y
			leaf_facet(previous,edge,midrib,tint,side)
			previous = edge
		leaf_facet(previous,tip,midrib,tint,side)

func leaf_facet(a: Vector3,b: Vector3,ridge: Vector3,tint: Color,side: float) -> void:
	foliage.set_color(tint)
	foliage.add_vertex(a if side > 0 else b)
	foliage.add_vertex(b if side > 0 else a)
	foliage.set_color(tint.lightened(.10))
	foliage.add_vertex(ridge)

func diamond(a: Vector3,b: Vector3,c: Vector3,d: Vector3,tint: Color) -> void:
	vertex_count += 6
	for vertex in [a,b,c,a,c,d]:
		foliage.set_color(tint)
		foliage.add_vertex(vertex)

func set_summer(active: bool) -> void:
	if visible == active: return
	visible = active
	get_parent().replace_roadside_solid(obstacle_index, obstacle if active else AABB())
