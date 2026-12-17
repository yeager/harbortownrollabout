extends RefCounted
## Shared formed cab roof/back wall, retained from the verified container carrier.

static var cached:ArrayMesh
static var softened_cache:ArrayMesh

static func build(softened:=false) -> ArrayMesh:
	if softened and softened_cache!=null:return softened_cache
	if not softened and cached!=null:return cached
	# A folded cross-section carries the roof around the rear corner into the back wall.
	# Profile coordinates are longitudinal distance and height in cab space.
	var profile := PackedVector2Array([
		Vector2(-.88, 1.409), Vector2(-.85, 1.49), Vector2(-.77, 1.565),
		Vector2(-.63, 1.608), Vector2(-.46, 1.62), Vector2(.51, 1.62),
		Vector2(.68, 1.605), Vector2(.82, 1.561), Vector2(.924, 1.493),
		Vector2(.981, 1.402), Vector2(1.015, 1.274), Vector2(1.015, .57),
		Vector2(.86, .57), Vector2(.86, 1.245), Vector2(.815, 1.323),
		Vector2(.75, 1.36), Vector2(-.76, 1.36), Vector2(-.85, 1.374),
	])
	var widths := [-1.14, -1.11, -1.05, -.96, .96, 1.05, 1.11, 1.14]
	if softened:widths=[-1.14,-1.10,-1.02,-.88,-.65,0,.65,.88,1.02,1.10,1.14]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for strip in range(widths.size() - 1):
		for edge in profile.size():
			var next := (edge + 1) % profile.size()
			for corner in [Vector2i(0, edge), Vector2i(1, edge), Vector2i(1, next),
					Vector2i(0, edge), Vector2i(1, next), Vector2i(0, next)]:
				var x: float = widths[strip + corner.x]
				var point := profile[corner.y]
				surface.set_normal(_normal(x,profile,edge,corner.y,softened))
				surface.set_uv(Vector2(x, point.x + point.y))
				surface.add_vertex(_vertex(x, point,softened))
	var cap := Geometry2D.triangulate_polygon(profile)
	for side in [-1, 1]:
		surface.set_smooth_group(-1)
		for index in range(0, cap.size(), 3):
			for corner in ([0, 1, 2] if side > 0 else [0, 2, 1]):
				var point := profile[cap[index + corner]]
				surface.set_normal(Vector3(side,0,0))
				surface.set_uv(point)
				surface.add_vertex(_vertex(side * 1.14, point,softened))
	surface.index()
	var result:=surface.commit()
	if softened:softened_cache=result
	else:cached=result
	return result

static func _vertex(x: float, point: Vector2, softened:=false) -> Vector3:
	if softened:
		var roll:=smoothstep(.82,1.14,absf(x))
		var weight:=smoothstep(1.42,1.60,point.y)
		return Vector3(x,point.y-.14*roll*weight+.035*(1.0-pow(x/1.14,2))*weight,point.x-.12*smoothstep(.55,1.015,point.x)*roll)
	var edge := smoothstep(.96, 1.14, absf(x))
	var roof := smoothstep(1.36, 1.60, point.y)
	var rear := smoothstep(.70, 1.015, point.x)
	return Vector3(x, point.y - .068 * roof * edge, point.x - .065 * rear * edge)


static func _normal(x:float,profile:PackedVector2Array,edge:int,corner:int,softened:=false) -> Vector3:
	# Differentiate the manufactured surface, independent of quad diagonals.
	# The nearly two-metre centre strip must not borrow a triangle-area bias
	# from a narrow corner strip. Real folds and end caps stay discontinuous.
	var point:=profile[corner]
	var across:=(_vertex(x+.0001,point,softened)-_vertex(x-.0001,point,softened)).normalized()
	var along:=_vertex(x,profile[(edge+1)%profile.size()],softened)-_vertex(x,profile[edge],softened)
	var normal:=-across.cross(along).normalized()
	var adjacent:=(edge+profile.size()-1)%profile.size() if corner==edge else (edge+1)%profile.size()
	var other:=-across.cross(_vertex(x,profile[(adjacent+1)%profile.size()],softened)-_vertex(x,profile[adjacent],softened)).normalized()
	if normal.dot(other)>cos(deg_to_rad(35.0)):normal=(normal+other).normalized()
	return normal
