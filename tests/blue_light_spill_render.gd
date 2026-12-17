extends SceneTree
var output_dir := "res://.cache/vehicle-audio"
func _initialize():
 if DisplayServer.get_name()=="headless":
  printerr("Blue-spill render test requires a display.")
  quit(1)
  return
 create_timer(180).timeout.connect(func():quit(1))
 AudioServer.set_bus_mute(0,true)
 run.call_deferred()
func blue_level(image:Image,p:Vector2)->Vector2:
 p*=Vector2(image.get_width(),image.get_height())/root.get_visible_rect().size
 var value:=Vector2.ZERO
 for y in range(-4,5):
  for x in range(-4,5):
   var c:=image.get_pixel(clampi(int(p.x)+x,0,image.get_width()-1),clampi(int(p.y)+y,0,image.get_height()-1))
   value+=Vector2(c.b,c.r)
 return value/81.0
func run():
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--output-dir="):
   output_dir=arg.trim_prefix("--output-dir=")
   assert(output_dir.is_absolute_path())
 assert(DirAccess.make_dir_recursive_absolute(output_dir)==OK)
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 await game._start_game()
 # The test drives lighting and the camera explicitly. Freeze simulation so
 # desktop focus changes cannot put the pause screen over a sampled image.
 paused = true
 if "--police-boat" in OS.get_cmdline_user_args():
  var passed:bool=await verify_police_boat(game)
  if passed:
   game._finish_quit(false)
  else:
   quit(1)
  return
 if "--traffic" in OS.get_cmdline_user_args():
  if await verify_emergency_traffic(game):
   game._finish_quit(false)
  else:
   quit(1)
  return
 var wall=game._make_box("QA neutral receiving wall",Vector3(.3,2.8,3.8),Vector3(-3.5,1.4,-2.5),Color("#808080"),false,game.ambulance)
 var report:Array=[]
 for index in [0,1,2,12,36]:
  game.paused=true
  game._on_vehicle_selected(index)
  game.paused=false
  game.time_mode=1
  game._update_daylight(0)
  game.camera.global_position=game.ambulance.to_global(Vector3(7,4,-8))
  game.camera.look_at(game.ambulance.to_global(Vector3(-.5,1.6,-1)))
  var probes:Array[Vector2]=[]
  for z in [-3.8,-2.5,-1.0]:
   for y in [.7,1.6,2.4]:
    probes.append(game.camera.unproject_position(game.ambulance.to_global(Vector3(-3.34,y,z))))
  var baseline:Array[Vector2]=[]
  for state in [0,1,2]:
   game.paused=false
   game.lights_on=state>0
   game.light_phase=0.0 if state<2 else .6
   game._update_emergency_lights()
   game.player_high_beams.hide()
   game._refresh_ui()
   for settle in range(4):
    game.paused=false
    await process_frame
    await RenderingServer.frame_post_draw
   var frame=root.get_texture().get_image()
   if state==0: print("RENDER SIZE ",frame.get_size()," logical ",root.get_visible_rect().size," probe ",probes.back())
   frame.save_png(output_dir.path_join("blue-final-%s-%s.png" % [index,state]))
   var gain:=Vector2.ZERO
   for i in probes.size():
    var level=blue_level(frame,probes[i])
    if state==0:
     baseline.append(level)
    else:
     var difference=level-baseline[i]
     if difference.x>gain.x: gain=difference
   if state>0:
    assert(gain.x>.025,"The receiving wall must become visibly bluer")
    assert(gain.x>gain.y*2.0,"Blue spill must increase blue more than red")
   print("BLUE PROBE ",index," state ",state," gain ",gain)
   report.append({"vehicle":index,"state":state,"blue_gain":gain.x,"red_gain":gain.y})
 FileAccess.open(output_dir.path_join("blue-final-probes.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
 print("PASS: five emergency vehicles cast pulsing blue light on a nearby neutral wall in the city")
 game._finish_quit(false)


func verify_police_boat(game: Node3D) -> bool:
 game.set_physics_process(false)
 game.time_mode = 1
 game._update_daylight(0)
 for layer in game.get_children():
  if layer is CanvasLayer:
   layer.hide()
 var boat: Node3D = game.police_boat
 var lamp: Vector3 = boat.to_local(game.police_boat_spills[0].global_position)
 var receiver := Vector3(-3.2, lamp.y, lamp.z)
 game._make_box("QA dock light receiver", Vector3(.20, 1.8, 2.4), receiver,
  Color("#808080"), false, boat)
 game.camera.global_position = boat.to_global(receiver + Vector3(2.35, 1.2, -3.4))
 game.camera.look_at(boat.to_global(receiver))
 var probe: Vector2 = game.camera.unproject_position(boat.to_global(receiver + Vector3(.105, 0, 0)))
 var baseline := Vector2.ZERO
 for state in [0, 1, 2]:
  game.police_boat_lights_on = state > 0
  game.light_phase = .6 if state == 2 else 0.0
  game._update_emergency_lights()
  for settle in 3:
   await process_frame
   await RenderingServer.frame_post_draw
  var frame := root.get_texture().get_image()
  frame.save_png(output_dir.path_join("blue-boat-%d.png" % state))
  var level := blue_level(frame, probe)
  if state == 0:
   baseline = level
  else:
   var gain := level - baseline
   print("BOAT BLUE PROBE ", state, " gain ", gain)
   if gain.x <= .025 or gain.x <= gain.y * 2.0:
    push_error("The police boat must cast visibly blue light on the receiver in both phases.")
    return false
 print("PASS: both police boat blue-light phases illuminate a nearby object at night")
 return true

func verify_emergency_traffic(game: Node3D) -> bool:
 game.set_physics_process(false)
 game.time_mode = 1
 game._update_daylight(0)
 game.paused = false
 game.calm_mode = false
 game.traffic_light_mode = 0
 for layer in game.get_children():
  if layer is CanvasLayer:
   layer.hide()
 var pose: Transform3D = game.ambulance.global_transform
 game.ambulance.hide()
 if game.emergency_traffic.size() != 4:
  push_error("There must be four responding traffic vehicles to render.")
  return false
 for unit in game.emergency_traffic:
  unit.traffic.actor.hide()
 for index in game.emergency_traffic.size():
  var unit: Dictionary = game.emergency_traffic[index]
  var actor: Node3D = unit.traffic.actor
  actor.global_transform = pose
  actor.show()
  var spill: OmniLight3D = unit.spill
  var receiver := Vector3(-3.2, spill.position.y, 0)
  var wall: MeshInstance3D = game._make_box("QA traffic light receiver", Vector3(.20, 2.4, 3.2),
   receiver, Color("#808080"), false, actor)
  game.camera.global_position = actor.to_global(receiver + Vector3(2.4, 1.4, -5))
  game.camera.look_at(actor.to_global(receiver + Vector3(1.0, -.2, 0)))
  var probe: Vector2 = game.camera.unproject_position(actor.to_global(receiver + Vector3(.105, 0, 0)))
  var baseline := Vector2.ZERO
  for phase: float in [.45, .25, .75]:
   unit.phase = phase
   game._update_traffic_signals(0)
   var small_lamps: Array[Node] = actor.find_children("Flash*Module", "MeshInstance3D", true, false)
   for lamp: MeshInstance3D in small_lamps:
    var expected := phase != .45 and lamp.name.begins_with("FlashBlue") == (phase < .5)
    if lamp.is_visible_in_tree() != expected:
     push_error("A small warning lamp on responding traffic did not follow its flash bank: " + String(lamp.name))
     return false
   for settle in 2:
    await process_frame
    await RenderingServer.frame_post_draw
   var frame := root.get_texture().get_image()
   frame.save_png(output_dir.path_join("blue-traffic-%d-%d.png" % [index, roundi(phase * 100)]))
   var level := blue_level(frame, probe)
   if phase == .45:
    baseline = level
   else:
    var gain := level - baseline
    print("TRAFFIC BLUE PROBE ", index, " phase ", phase, " gain ", gain)
    if gain.x <= .025 or gain.x <= gain.y * 2.0:
     push_error("Responding traffic must cast visibly blue light in both phases.")
     return false
  wall.free()
  actor.hide()
 print("PASS: all four traffic responders illuminate a nearby object in both blue-light phases")
 return true
