class_name Physics
## Moves every body by one 60 Hz tick.
##
## The numbers are the original game's, so it feels the same: G = 0.1,
## mass = diameter^2 (300,000 for the black hole), and each tick advances
## the simulation by TIME_STEP = 0.01 time units. Gravity falls off as 1/r,
## which is what the original's maths actually did (and is how gravity
## behaves in a flat 2D world).
##
## What changed from the original Animal.pde:
## - All forces are worked out from where everything is at the start of the
##   tick, then everything moves together. Before, each animal moved before
##   the next one looked at it, so results depended on list order.
## - Each touching pair is handled once per tick (it used to be twice).
## - Bounces use the standard impulse for spinning discs: momentum is kept,
##   friction at the contact point sets animals spinning, and both animals
##   are pushed apart in proportion to their mass. The old formula could
##   create or lose energy and sometimes launched animals.
## - Gravity is softened very close up, so two bodies passing through each
##   other (the wolf and a sheep) can't get a near-infinite kick.

const G := 0.1
const TIME_STEP := 0.01
## Bounciness: 1 keeps all the energy, as the original did.
const RESTITUTION := 1.0
## How grippy animals are when they rub against each other.
const FRICTION := 0.3
## Spin slowly wears off, so a dizzy animal recovers (about a 4 s half-life).
const SPIN_DAMPING := 0.997
## Below this distance (pixels) gravity stops getting stronger.
const SOFTENING := 20.0


## Advance all bodies one tick. In the levels, touching the edge kills;
## in Space Mode (`deadly_walls` false) the edge of `bounds` bounces.
static func step(bodies: Array, bounds: Rect2, deadly_walls: bool) -> void:
	_gravity(bodies)
	for b: Body in bodies:
		_integrate(b)
	_collide_all(bodies)
	for b: Body in bodies:
		_moods_and_dangers(b, bodies)
		if deadly_walls:
			_deadly_walls(b, bounds)
		else:
			_bouncy_walls(b, bounds)


static func _gravity(bodies: Array) -> void:
	for b: Body in bodies:
		b.acc = Vector2.ZERO
	for i in bodies.size():
		var a: Body = bodies[i]
		for j in range(i + 1, bodies.size()):
			var c: Body = bodies[j]
			var d := c.position - a.position
			var r := d.length()
			# Touching bodies don't pull on each other (as in the original).
			if r == 0.0 or r < a.radius() + c.radius():
				continue
			# a = G * M * d / r^2  (|a| = G M / r)
			var k := G / (r * r + SOFTENING * SOFTENING)
			a.acc += d * (k * c.mass)
			c.acc -= d * (k * a.mass)


static func _integrate(b: Body) -> void:
	if b.held:
		b.position = b.finger
		var moved := b.finger - b.prev_finger
		b.prev_finger = b.finger
		if b.kind == "blackhole":
			# As in the original: let go and the black hole only drifts.
			b.speed = moved
		else:
			# Space Mode: a flung animal keeps the finger's speed.
			b.speed = moved / TIME_STEP
	else:
		b.speed += b.acc * TIME_STEP
		b.position += b.speed * TIME_STEP
	b.spin *= SPIN_DAMPING if b.kind != "blackhole" else 1.0
	b.rotation += b.spin * TIME_STEP


static func _collide_all(bodies: Array) -> void:
	for i in bodies.size():
		var a: Body = bodies[i]
		for j in range(i + 1, bodies.size()):
			var c: Body = bodies[j]
			if a.bounces_off(c):
				collide(a, c)


## Bounce two touching discs off each other. Public so tests can use it.
static func collide(a: Body, b: Body) -> void:
	var d := a.position - b.position
	var r := d.length()
	var overlap := a.radius() + b.radius() - r
	if overlap <= 0.0:
		return
	var n := d / r if r > 0.0 else Vector2.RIGHT  # from b towards a
	var inv_a := a.inv_mass()
	var inv_b := b.inv_mass()
	var inv_sum := inv_a + inv_b
	if inv_sum == 0.0:
		return

	# Push them apart, the lighter one moving further.
	a.position += n * overlap * (inv_a / inv_sum)
	b.position -= n * overlap * (inv_b / inv_sum)

	# Velocity of each surface at the contact point, including spin.
	var ra := -n * a.radius()
	var rb := n * b.radius()
	var va := a.speed + _spin_velocity(a.spin, ra)
	var vb := b.speed + _spin_velocity(b.spin, rb)
	var rel := va - vb
	var closing := rel.dot(n)
	if closing >= 0.0:
		return  # already moving apart

	var jn := -(1.0 + RESTITUTION) * closing / inv_sum
	var impulse := n * jn

	# Friction along the surface, which is what makes animals spin.
	var t := rel - n * closing
	if t.length_squared() > 1e-9:
		t = t.normalized()
		var ia := a.inv_inertia()
		var ib := b.inv_inertia()
		var k_t := inv_sum + pow(_cross(ra, t), 2) * ia + pow(_cross(rb, t), 2) * ib
		var jt := clampf(-rel.dot(t) / k_t, -FRICTION * jn, FRICTION * jn)
		impulse += t * jt

	a.speed += impulse * inv_a
	b.speed -= impulse * inv_b
	a.spin += _cross(ra, impulse) * a.inv_inertia()
	b.spin -= _cross(rb, impulse) * b.inv_inertia()


static func _spin_velocity(spin: float, r: Vector2) -> Vector2:
	return Vector2(-spin * r.y, spin * r.x)


static func _cross(u: Vector2, v: Vector2) -> float:
	return u.x * v.y - u.y * v.x


## Faces and deaths, with the original rules: the wolf kills prey whose
## centre it reaches, and the black hole swallows anything whose centre
## it reaches (touching the wolf's centre swallows the black hole too).
static func _moods_and_dangers(b: Body, bodies: Array) -> void:
	b.is_worried2 = false
	b.is_angry = false
	for other: Body in bodies:
		if other == b:
			continue
		var r := b.position.distance_to(other.position)
		var near := r < 1.5 * b.diameter
		if near and b.kind == "wolf" and other.kind in ["sheep", "chicken"]:
			b.is_angry = true
		if near and other.kind == "wolf" and b.kind in ["sheep", "chicken"]:
			b.is_worried2 = true
		elif near and other.kind == "blackhole":
			b.is_worried2 = true
		if r < other.radius() + b.radius():
			if other.kind == "wolf" and r < other.radius():
				b.is_dead = true
			elif other.kind == "blackhole" and r < b.radius():
				b.is_dead = true


static func _deadly_walls(b: Body, bounds: Rect2) -> void:
	var s := bounds.size
	var p := b.position
	var d := b.diameter
	b.is_worried = p.x < 1.5 * d or p.x > s.x - 1.5 * d or p.y < 1.5 * d or p.y > s.y - 1.5 * d
	if p.x > s.x - d / 2 or p.x < d / 2 or p.y > s.y - d / 2 or p.y < d / 2:
		b.is_dead = true


static func _bouncy_walls(b: Body, bounds: Rect2) -> void:
	var lo := bounds.position + Vector2.ONE * b.radius()
	var hi := bounds.end - Vector2.ONE * b.radius()
	if b.position.x < lo.x:
		b.position.x = lo.x
		b.speed.x = absf(b.speed.x)
	if b.position.x > hi.x:
		b.position.x = hi.x
		b.speed.x = -absf(b.speed.x)
	if b.position.y < lo.y:
		b.position.y = lo.y
		b.speed.y = absf(b.speed.y)
	if b.position.y > hi.y:
		b.position.y = hi.y
		b.speed.y = -absf(b.speed.y)
