extends SceneTree
## Smoke test: godot --path godot -s tests/smoke_test.gd [-- --shots=DIR]
## Drives the real game with fake touches and checks the basics work.

var main: Node
var shots_dir := ""
var failures := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.trim_prefix("--shots=")
	# Headless runs start with a tiny window; use a typical phone-landscape size.
	root.size = Vector2i(2340, 1080)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame
	await process_frame


func touch(pressed: bool, p: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = p
	e.global_position = p
	Input.parse_input_event(e)
	await frames(1)


func move(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(e)
	await frames(1)


func shot(name: String) -> void:
	if shots_dir == "":
		return
	await process_frame
	await process_frame
	var img := root.get_texture().get_image()
	img.save_png(shots_dir.path_join(name + ".png"))


func _run() -> void:
	await frames(5)
	var size: Vector2 = root.get_visible_rect().size
	print("screen ", size)
	check(main.current is MenuScreen, "starts on the menu")
	await shot("1_menu")

	# Swipe left a little and let go: it should glide back to card 1.
	var menu: MenuScreen = main.current
	await touch(true, Vector2(1200, 500))
	await move(Vector2(1000, 500))
	await touch(false, Vector2(1000, 500))
	await frames(60)
	check(is_zero_approx(menu.strip.position.x), "menu snaps back to the nearest card")

	# Swipe to card 3 and tap its button.
	for i in 2:
		await touch(true, Vector2(1800, 500))
		for x in range(1800, 199, -100):
			await move(Vector2(x, 500))
		await touch(false, Vector2(200, 500))
		await frames(90)
	check(is_equal_approx(menu.strip.position.x, -2 * size.x), "swipes to Level 3 card")
	await shot("2_menu_level3")
	var btn := Vector2(size.x / 3.1, size.y - 250)
	await touch(true, btn)
	await touch(false, btn)
	await frames(2)
	check(main.current is LevelScreen and main.current.level == 3, "Level 3 button starts level 3")
	await frames(30)
	await shot("3_level3")

	# Grab the black hole and drag it: it should sit right under the finger.
	main.show_screen("level", 1)
	await frames(2)
	var lvl: LevelScreen = main.current
	var bh := lvl.black_hole
	await touch(true, bh.position + Vector2(30, 0))
	var target := Vector2(size.x / 2, size.y / 2 - 120)
	await move(target)
	await frames(2)
	check(bh.position.distance_to(target) < 1.0, "black hole follows the finger (%s vs %s)" % [bh.position, target])
	await touch(false, target)
	await shot("4_level1")

	# Leave the levels alone: sooner or later an animal dies (or all 3 levels end).
	main.show_screen("level", 1)
	await frames(2)
	var t := 0
	while main.current is LevelScreen and t < 60 * 90:
		await frames(1)
		t += 1
	check(main.current is GameOverScreen, "an untouched level ends in game over")
	await shot("5_game_over")

	# Space Mode: throw the sheep into each other and check nothing blows up.
	main.show_screen("space", 0)
	await frames(2)
	var sp: SpaceScreen = main.current
	var a: Body = sp.bodies[0]
	await touch(true, a.position)
	for k in 8:
		await move(a.position + Vector2(40, 0))
	await touch(false, a.position)
	var ok := true
	for k in 600:
		await frames(1)
		for b: Body in sp.bodies:
			if not b.position.is_finite() or not b.speed.is_finite():
				ok = false
	check(ok, "space mode physics stays finite after a throw")
	await shot("6_space")
	await touch(true, Vector2(200, 300))
	await move(Vector2(500, 450))
	await touch(false, Vector2(500, 450))
	check(sp.world.position.length() > 100, "dragging empty space pans the view")

	print("DONE failures=%d" % failures)
	quit(1 if failures else 0)
