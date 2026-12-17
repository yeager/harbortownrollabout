extends RefCounted
## Opt-in review candidate. No production caller until visual/motion/timing gates pass.
const LABEL := "Quay fixed fittings"
const Assembly = preload("res://scripts/fixed_vehicle_assembly.gd")
const PREFIXES := [
	"Bow rail stanchion ", "Bow guardrail ", "Rail mounting pad ",
	"Hanging rubber fender ", "Fender lashing ", "Deck bollard ",
	"Bow fender steel backing ", "Bow fender rubber block ", "Bow fender fastener ",
	"Passenger rail stanchion ", "Passenger guardrail ", "Aft cross rail ",
	"Bow rail deck socket ", "Bow rail upright ", "Bow rail crosspiece ",
	"Passenger mooring bitt baseplate", "Passenger mooring bitt post",
	"Passenger mooring bitt cap", "Passenger mooring bitt crossbar",
]

static func selected(part: MeshInstance3D, vessel: Node3D) -> bool:
	# Native rigid fittings only. Hulls, windows, interiors, lights, rope shaders
	# and any future imported animated/LOD asset must stay outside this candidate.
	if part.get_child_count() != 0 or not (part.mesh is BoxMesh or part.mesh is CylinderMesh):
		return false
	if PREFIXES.any(func(prefix: String) -> bool: return String(part.name).begins_with(prefix)):
		return true
	var ancestor: Node = part.get_parent()
	while ancestor != vessel:
		if ancestor == null: return false
		if String(ancestor.name) == "Workboat stern ladder": return true
		ancestor = ancestor.get_parent()
	return false

static func candidates(vessel: Node3D) -> Array[MeshInstance3D]:
	var parts: Array[MeshInstance3D] = []
	for part: MeshInstance3D in vessel.find_children("*", "MeshInstance3D", true, false):
		if selected(part, vessel): parts.append(part)
	return parts

static func fit(vessel: Node3D) -> int:
	return Assembly.build(vessel, candidates(vessel), LABEL)
