extends SceneTree
const Probe = preload("res://tools/harbor_ladder_wall.gd")

func _initialize() -> void:
	var wall := AABB(Vector3(-.15,-3,-6),Vector3(.3,6,12))
	var part := AABB(-Vector3.ONE,Vector3.ONE*2)
	for side in [-1.0,1.0]:
		var eye := Vector3(12*side,0,0)
		var behind := Transform3D(Basis.IDENTITY,-eye)
		assert(Probe.covered(eye,wall,behind,part))
		assert(not Probe.covered(eye,wall,Transform3D.IDENTITY,part))
		assert(not Probe.covered(eye,wall,Transform3D(Basis.IDENTITY,eye*.5),part))
		assert(not Probe.covered(Vector3.ZERO,wall,behind,part))
		assert(not Probe.covered(eye,wall,behind.translated(Vector3.UP*5),part))
		assert(not Probe.covered(eye,wall,behind.translated(Vector3.BACK*11),part))
		var angled := Transform3D(Basis(Vector3.UP,PI/4),-eye+Vector3.BACK*11.1)
		assert(not Probe.covered(eye,wall,angled,part))
	print("WALL_PROJECTION PASS")
	quit()
