extends SceneTree
## Physics checks, no window needed:
##   godot --headless --path godot -s tests/physics_test.gd

var failures := 0
var made: Array[Node] = []


func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		failures += 1


func sheep(pos: Vector2, speed := Vector2.ZERO) -> Body:
	var b := Body.make("sheep", pos, 1080.0)
	b.speed = speed
	made.append(b)
	return b


func momentum(bodies: Array) -> Vector2:
	var p := Vector2.ZERO
	for b: Body in bodies:
		p += b.speed * b.mass
	return p


func energy(bodies: Array) -> float:
	var e := 0.0
	for b: Body in bodies:
		e += 0.5 * b.mass * b.speed.length_squared() + 0.5 * b.inertia * b.spin * b.spin
	for i in bodies.size():
		for j in range(i + 1, bodies.size()):
			var r2: float = bodies[i].position.distance_squared_to(bodies[j].position)
			e += 0.5 * Physics.G * bodies[i].mass * bodies[j].mass * log(r2 + Physics.SOFTENING ** 2)
	return e


func _initialize() -> void:
	# 1. Head-on, equal masses, fully bouncy: they swap speeds.
	var a := sheep(Vector2(0, 0), Vector2(100, 0))
	var b := sheep(Vector2(a.diameter - 2, 0), Vector2(-50, 0))
	var p0 := momentum([a, b])
	Physics.collide(a, b)
	check(a.speed.is_equal_approx(Vector2(-50, 0)) and b.speed.is_equal_approx(Vector2(100, 0)),
			"head-on bounce swaps speeds (%s, %s)" % [a.speed, b.speed])
	check(momentum([a, b]).is_equal_approx(p0), "head-on bounce keeps momentum")
	check(a.position.distance_to(b.position) >= a.diameter - 0.001, "bodies are pushed apart")
	Physics.collide(a, b)
	check(b.speed.is_equal_approx(Vector2(100, 0)), "a pair is only bounced once")

	# 2. Glancing blow: momentum kept, energy not created, both start spinning.
	a = sheep(Vector2(0, 0), Vector2(300, 0))
	b = sheep(Vector2(a.diameter * 0.9, a.diameter * 0.4))
	p0 = momentum([a, b])
	var ke0 := 0.5 * a.mass * a.speed.length_squared()
	Physics.collide(a, b)
	var ke1 := 0.5 * a.mass * a.speed.length_squared() + 0.5 * b.mass * b.speed.length_squared() \
			+ 0.5 * a.inertia * a.spin ** 2 + 0.5 * b.inertia * b.spin ** 2
	check(momentum([a, b]).distance_to(p0) < 1e-3 * p0.length(), "glancing blow keeps momentum")
	check(ke1 <= ke0 * 1.0001, "glancing blow doesn't create energy (%.0f -> %.0f)" % [ke0, ke1])
	check(absf(a.spin) > 0.1 and absf(b.spin) > 0.1, "glancing blow sets both spinning (%.2f, %.2f)" % [a.spin, b.spin])

	# 3. The result doesn't depend on the order of the list.
	var runs := []
	for order in 2:
		seed(7)
		var bodies := [Body.make("blackhole", Vector2(960, 540), 1080.0)]
		made.append(bodies[0])
		for p in [Vector2(480, 270), Vector2(1440, 270), Vector2(480, 810), Vector2(1440, 810), Vector2(900, 560)]:
			bodies.append(sheep(p))
		if order == 1:
			bodies.reverse()
		for t in 120:
			Physics.step(bodies, Rect2(0, 0, 1920, 1080), true)
		var pos := []
		for x: Body in bodies:
			pos.append(x.position)
		pos.sort_custom(func(u, v): return u.x < v.x or (u.x == v.x and u.y < v.y))
		runs.append(pos)
	var same := true
	for i in runs[0].size():
		same = same and runs[0][i].distance_to(runs[1][i]) < 0.01
	check(same, "two seconds give the same result whatever order the animals are listed in")

	# 4. Energy stays put over a long Space Mode run with lots of bounces.
	var box := Rect2(-960, -540, 3840, 2160)
	var flock := []
	for i in 6:
		flock.append(sheep(Vector2(200 + i * 150, 300 + (i % 2) * 60), Vector2(200 - i * 80, 120 * (i % 3 - 1))))
	var e0 := energy(flock)
	var max_spin := 0.0
	for t in 60 * 120:
		Physics.step(flock, box, false)
		for x: Body in flock:
			max_spin = maxf(max_spin, absf(x.spin))
	var e1 := energy(flock)
	var finite := true
	for x: Body in flock:
		finite = finite and x.position.is_finite() and x.speed.is_finite()
	check(finite, "nothing blows up over 2 minutes of bouncing")
	check(e1 <= e0 + absf(e0) * 0.02, "energy doesn't grow over 2 minutes (%.0f -> %.0f)" % [e0, e1])
	print("  biggest spin seen: %.2f (dizzy above %.1f)" % [max_spin, Body.DIZZY_SPIN])

	# 5. Space Mode: a flung sheep keeps the finger's speed.
	var s := sheep(Vector2(0, 0))
	s.grab(Vector2(0, 0))
	for t in 5:
		s.finger += Vector2(10, 0)
		Physics.step([s], box, false)
	s.held = false
	var x0 := s.position.x
	Physics.step([s], box, false)
	check(is_equal_approx(s.position.x - x0, 10.0), "flung sheep keeps moving 10 px per tick (%.2f)" % (s.position.x - x0))

	# 6. The black hole, once let go, only drifts (as in the original).
	var bh := Body.make("blackhole", Vector2(500, 500), 1080.0)
	bh.grab(bh.position)
	bh.finger += Vector2(20, 0)
	Physics.step([bh], Rect2(0, 0, 1920, 1080), true)
	bh.held = false
	x0 = bh.position.x
	Physics.step([bh], Rect2(0, 0, 1920, 1080), true)
	check(bh.position.x - x0 < 0.5, "released black hole drifts slowly")

	for n in made:
		n.free()
	bh.free()
	print("DONE failures=%d" % failures)
	quit(1 if failures else 0)
