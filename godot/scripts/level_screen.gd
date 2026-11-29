class_name LevelScreen
extends GMScreen
## Levels 1 to 3 (Levels.pde + the level parts of Screen.pde).
## Keep every animal alive while the clock runs: each level lasts 20 s.

## How long each level lasts, in seconds.
const LEVEL_SECONDS := 20.0
## How close (in pixels) a finger must land to pick up the black hole.
## The original needed you to hit the black hole itself, which is a small
## target under a fingertip; this makes it easier but it still sits under
## the finger once grabbed.
const GRAB_RADIUS := 90.0

var level: int
var bodies: Array = []
var foods: Array = []
var black_hole: Body
## Seconds survived so far in this run (carried across levels).
var run_time := 0.0
var _level_end := 0.0
var _over := false


func setup(level_number: int, carried_time: float) -> void:
	level = level_number
	run_time = carried_time
	_level_end = carried_time + LEVEL_SECONDS
	var W := screen_size.x
	var H := screen_size.y
	add_child(Art.cover_sprite(Art.FARM_BG, screen_size, screen_size / 2))

	var food_kind := "feed" if level == 1 else "hayBale"
	for p in [Vector2(W / 6, H / 6), Vector2(5 * W / 6, H / 6), Vector2(W / 6, 5 * H / 6), Vector2(5 * W / 6, 5 * H / 6)]:
		var f := Food.make(food_kind, p, H)
		foods.append(f)

	black_hole = Body.make("blackhole", Vector2(W / 2, H / 2), H)
	bodies.append(black_hole)
	var animal := "rabbit" if level == 1 else "sheep"
	for p in [Vector2(W / 4, H / 4), Vector2(3 * W / 4, H / 4), Vector2(W / 4, 3 * H / 4), Vector2(3 * W / 4, 3 * H / 4)]:
		bodies.append(Body.make(animal, p, H))
	if level == 3:
		bodies.append(Body.make("wolf", Vector2(2 * W / 4, 3 * H / 4), H))

	# Original draw order: animals, then food, then spikes on top.
	for b in bodies:
		add_child(b)
	for f in foods:
		add_child(f)
	var spikes := Spikes.new()
	spikes.screen_size = screen_size
	add_child(spikes)
	for b in bodies:
		b.refresh_look()


func _physics_process(delta: float) -> void:
	if _over:
		return
	var bounds := Rect2(Vector2.ZERO, screen_size)
	for b: Body in bodies:
		b.step(bodies, bounds, true)
	for f: Food in foods:
		f.step(bodies)
	for b: Body in bodies:
		b.refresh_look()
	run_time += delta

	for b: Body in bodies:
		if b.is_dead:
			_over = true
			go.emit("game_over", int(run_time))
			return
	if run_time >= _level_end:
		_over = true
		if level < 3:
			go.emit("next_level", level + 1)
		else:
			go.emit("game_over", int(run_time))


func on_press(p: Vector2) -> void:
	if p.distance_to(black_hole.position) < maxf(black_hole.diameter / 2, GRAB_RADIUS):
		black_hole.grab(p)


func on_drag(p: Vector2, _delta: Vector2) -> void:
	if black_hole.held:
		black_hole.finger = p


func on_release(_p: Vector2) -> void:
	black_hole.held = false
