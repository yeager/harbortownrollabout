extends SceneTree

# Check the exported geometry in a dedicated physics world. The margin also
# rejects near contact, rather than accepting a tyre exactly against the liner.
func _initialize() -> void:
 run.call_deferred()

func run() -> void:
 var stage := Node3D.new()
 root.add_child(stage)
 var car := (load("res://vehicles/teslo_sybertrak.glb") as PackedScene).instantiate() as Node3D
 stage.add_child(car)
 # Model coordinates face +Z; after the game's half-turn +X is the left side.
 for name in ["Wiper spindle cap", "Wiper arm heel", "Wiper arm", "Wiper blade backbone", "Wiper rubber lip", "Wiper blade coupling"]:
  var part := car.find_child(name,true,false) as MeshInstance3D
  if not part or car.to_local(part.to_global(part.get_aabb().get_center())).x < .75:
   printerr("Wiper part is missing or on the passenger side: ",name)
   quit(1)
   return
 var fixed_count := 0
 var liner_count := 0
 for part: MeshInstance3D in car.find_children("*", "MeshInstance3D", true, false):
  var liner := part.name.begins_with("Front wheelhouse liner") or part.name.begins_with("Rear wheelhouse liner")
  var fixed := liner or part.name in ["Cab floor", "Front insulation and bonnet structure", "Underfloor battery enclosure", "Front energy absorber", "Stainless front face", "Front suspension crossmember", "Front drive unit", "Bed pan", "Rear suspension crossmember", "Rear drive unit"]
  fixed = fixed or part.name.begins_with("Cut stainless side panel") or part.name.begins_with("Continuous folded arch cladding") or part.name.begins_with("Graphite rocker trim")
  fixed = fixed or part.name.begins_with("Longitudinal bed rib") or part.name.begins_with("Rear subframe mounting tower")
  if not fixed: continue
  var body := StaticBody3D.new()
  body.name = part.name
  body.collision_layer = 2 if liner else 1
  body.collision_mask = 0
  stage.add_child(body)
  body.global_transform = part.global_transform
  var collision := CollisionShape3D.new()
  collision.shape = part.mesh.create_trimesh_shape()
  body.add_child(collision)
  fixed_count += 1
  if liner: liner_count += 1
 if fixed_count < 10 or liner_count != 4:
  printerr("Missing wheelhouse or surrounding body geometry")
  quit(1)
  return
 await physics_frame
 await physics_frame
 var space := stage.get_world_3d().direct_space_state
 var poses := 0
 var queries := 0
 var front_count := 0
 var rear_count := 0
 for pivot: Node3D in car.find_children("Rolling wheel*", "Node3D", true, false):
  # The imported model faces +Z; gameplay turns it to the road's -Z direction.
  var front := car.to_local(pivot.global_position).z > 0
  if front: front_count += 1
  else: rear_count += 1
  var parts: Array[Dictionary] = []
  for part: MeshInstance3D in pivot.find_children("*", "MeshInstance3D", true, false):
   var shape := part.mesh.create_convex_shape()
   shape.margin = .001
   parts.append({"shape":shape,"relative":pivot.global_transform.affine_inverse()*part.global_transform,"name":part.name})
  var steering_samples := range(-33,34,3) if front else [0]
  for steer in steering_samples:
   for roll in range(0,360,45):
    var pose := Transform3D(pivot.global_basis * Basis(Vector3.UP,deg_to_rad(steer)) * Basis(Vector3.RIGHT,deg_to_rad(roll)),pivot.global_position)
    for part in parts:
     var query := PhysicsShapeQueryParameters3D.new()
     query.shape = part.shape
     query.transform = pose * part.relative
     query.collision_mask = 3
     query.margin = .002
     var hits := space.intersect_shape(query,1)
     queries += 1
     if not hits.is_empty():
      printerr("Wheel contact: ",part.name," against ",hits[0].collider.name,"; steering=",steer," roll=",roll)
      quit(1)
      return
    poses += 1
 if front_count != 2 or rear_count != 2:
  printerr("Expected two front and two rear rolling-wheel pivots")
  quit(1)
  return
 for name in ["Brake pedal pad","Accelerator pedal pad"]:
  var pedal := car.find_child(name,true,false) as MeshInstance3D
  if not pedal:
   printerr("Missing pedal: ",name)
   quit(1)
   return
  var query := PhysicsShapeQueryParameters3D.new()
  query.shape = pedal.mesh.create_convex_shape()
  query.transform = pedal.global_transform
  query.collision_mask = 2
  query.margin = .002
  if not space.intersect_shape(query,1).is_empty():
   printerr("Pedal touches a wheelhouse liner: ",name)
   quit(1)
   return
 print("All four wheels cleared the exported liners and surrounding body at ",poses," sampled steering/rolling poses (",queries," convex queries). Both pedal pads cleared the liners.")
 car.queue_free()
 stage.queue_free()
 await process_frame
 quit()
