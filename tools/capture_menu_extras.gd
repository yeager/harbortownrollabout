extends SceneTree

func _initialize() -> void:
    run.call_deferred()

func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    game._start_game()
    game.time_mode = 0
    game._update_daylight(0.0)
    for frame in 10:
        await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.ui.hide()
    var out := OS.get_environment("MENU_EXTRA_CAPTURE_OUT")
    assert(not out.is_empty())
    DirAccess.make_dir_recursive_absolute(out)
    var subjects: Array[Node3D] = [game.excavator, game.tram.sections[0], game.launch]
    for i in 3:
        var subject := subjects[i]
        subject.show()
        var center := subject.global_position + Vector3.UP * (3.4 if i == 0 else 1.5)
        game.camera.global_position = center + [Vector3(-8.5, 4.0, -9.5), Vector3(-6, 2.7, 9), Vector3(-5, 2.5, -5)][i]
        game.camera.look_at(center)
        game.camera.fov = 59.0 if i == 0 else 55.0 if i == 2 else 75.0
        game.camera.current = true
        for frame in 12:
            await RenderingServer.frame_post_draw
        var image := root.get_texture().get_image()
        var crop_width: int = mini(image.get_width(), image.get_height() * 2)
        var crop_height: int = crop_width / 2
        image = image.get_region(Rect2i((image.get_width() - crop_width) / 2, (image.get_height() - crop_height) / 2, crop_width, crop_height))
        image.resize(256,128,Image.INTERPOLATE_LANCZOS)
        assert(image.save_png(out.path_join("%02d.png" % (i+66))) == OK)
        print("EXTRA_CAPTURE ", i+66, " ", subject.global_position)
    quit()
