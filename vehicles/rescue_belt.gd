extends MultiMeshInstance3D
## Two belts per cabin. Sample the shared closed profile once, then advance by tread pitch.
const COUNT := 48
const STEPS := 32
static var poses: Array[Transform3D] = []
static var strips: Array[PackedFloat32Array] = []
static var perimeter := 0.0
var phases := PackedInt32Array([-1,-1])
var travel := Vector2.ZERO

static func profile() -> Array[Vector2]:
	var path: Array[Vector2] = []
	for i in 18:
		path.append(Vector2(-1.225+2.45*i/18,.64))
	for i in 9:
		var angle := PI*.5 - (PI-.29)*i/8
		path.append(Vector2(1.225,.413)+Vector2.from_angle(angle)*.227)
	for i in 12:
		path.append(Vector2(.735-1.47*i/11,.039))
	for i in 9:
		var angle := -PI*.5-.29-(PI-.29)*i/8
		path.append(Vector2(-1.225,.413)+Vector2.from_angle(angle)*.227)
	return path

static func _sample() -> void:
	var path := profile()
	path.append(path[0])
	var curve := Curve2D.new()
	for point in path:
		curve.add_point(point)
	perimeter = curve.get_baked_length()
	for i in COUNT*STEPS:
		var d := i*perimeter/(COUNT*STEPS)
		var center := curve.sample_baked(d)
		var tangent := curve.sample_baked(fposmod(d+.027,perimeter)) - curve.sample_baked(fposmod(d-.027,perimeter))
		var axis := Basis(Vector3.RIGHT,-tangent.angle())
		var origin := Vector3(0,center.y,center.x)+axis.y*.033
		# Keep the corners of a tilted cleat above the ground at each ramp.
		origin.y = maxf(origin.y,absf(axis.y.y)*.006+absf(axis.z.y)*.024)
		poses.append(Transform3D(axis,origin))

	# MultiMesh stores each 3D transform as three rows of four floats.
	# Share 64 single-side strips across both cabins instead of 1024 pairs.
	for side in 2:
		var x := -.625 if side == 0 else .625
		for phase in STEPS:
			var strip := PackedFloat32Array()
			strip.resize(COUNT*12)
			for j in COUNT:
				var pose := poses[j*STEPS+phase]
				var k := j*12
				# Cleats rotate only about local X.
				strip[k] = 1
				strip[k+3] = x
				strip[k+5] = pose.basis.y.y
				strip[k+6] = pose.basis.z.y
				strip[k+7] = pose.origin.y
				strip[k+9] = pose.basis.y.z
				strip[k+10] = pose.basis.z.z
				strip[k+11] = pose.origin.z
			strips.append(strip)

func _ready() -> void:
	if poses.is_empty(): _sample()
	var tread := BoxMesh.new()
	tread.size = Vector3(.62,.012,.048)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#34393c")
	mat.roughness = .86
	tread.material = mat
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = tread
	multimesh.instance_count = COUNT*2
	multimesh.custom_aabb = AABB(Vector3(-.95,-.01,-1.51),Vector3(1.90,.71,3.02))
	advance(0,0)

func advance(metres: float, yaw: float) -> void:
	var changed := false
	for i in 2:
		var x := -.625 if i == 0 else .625
		travel[i] = fposmod(travel[i]-metres-x*yaw,perimeter)
		var phase := roundi(travel[i]*poses.size()/perimeter)%STEPS
		if phase == phases[i]: continue
		phases[i] = phase
		changed = true
	if changed:
		var buffer := strips[phases[0]].duplicate()
		buffer.append_array(strips[STEPS+phases[1]])
		multimesh.buffer = buffer
