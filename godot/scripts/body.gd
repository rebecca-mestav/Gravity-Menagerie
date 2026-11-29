class_name Body
extends Node2D
## One animal or the black hole. A line-by-line port of Animal.pde.
## The maths (including its quirks) is kept so the game feels the same.
## The only change is that it runs on Godot's fixed 60 Hz physics tick,
## so it no longer speeds up or slows down with the frame rate.

const GRAVITY_CONSTANT := 0.1
const INERTIA := 10000.0
const TIME_STEP := 0.01
const ROTATING_CONS := (2.0 * 3.14159265359) / 360.0
const PREY := ["rabbit", "sheep", "chicken"]

var kind: String
var diameter: float
var mass: float
var speed := Vector2.ZERO
var acc := Vector2.ZERO
var angle := 0.0
var ang_speed := 0.0
var ang_acc := 0.0
var is_dead := false
var is_worried := false
var is_worried2 := false
var is_angry := false

## Set while a finger is holding this body.
var held := false
var finger := Vector2.ZERO
var _prev_finger := Vector2.ZERO

var _tex_normal: Texture2D
var _tex_worried: Texture2D
var _tex_dizzy: Texture2D
var _tex_angry: Texture2D
var _sprite: Sprite2D
var _ears: Array[Node2D] = []


static func make(kind_name: String, pos: Vector2, screen_h: float) -> Body:
	var b := Body.new()
	b.kind = kind_name
	b.position = pos
	b.diameter = Sizes.diameter(kind_name, screen_h)
	b.mass = b.diameter * b.diameter
	b.ang_speed = 0.1 / randf_range(-20.0, 20.0)
	match kind_name:
		"blackhole":
			b.mass = 300000.0
			b.ang_speed = 0.06
			b._set_textures(Art.BLACK_HOLE, Art.BLACK_HOLE, Art.BLACK_HOLE, null)
		"sheep":
			b._set_textures(Art.SHEEP, Art.SHEEP_WORRIED, Art.SHEEP_DIZZY, null)
		"rabbit":
			b._set_textures(Art.RABBIT, Art.RABBIT, Art.RABBIT, null)
		"chicken":
			b._set_textures(Art.CHICKEN, Art.CHICKEN_WORRIED, Art.CHICKEN_DIZZY, null)
		"wolf":
			b._set_textures(Art.WOLF, Art.WOLF_WORRIED, Art.WOLF, Art.WOLF_ANGRY)
	b._build_sprites()
	return b


func _set_textures(normal: Texture2D, worried: Texture2D, dizzy: Texture2D, angry: Texture2D) -> void:
	_tex_normal = normal
	_tex_worried = worried
	_tex_dizzy = dizzy
	_tex_angry = angry


func _build_sprites() -> void:
	if kind == "rabbit":
		# Two ears behind the head, each spinning on its own pivot.
		var w := diameter
		for pivot in [Vector2(-0.2 * w, -0.45 * w), Vector2(0.1 * w, -0.45 * w)]:
			var holder := Node2D.new()
			holder.position = pivot
			var ear := Sprite2D.new()
			ear.texture = Art.RABBIT_EAR
			var ts := Art.RABBIT_EAR.get_size()
			ear.scale = Vector2((w / 3.0) / ts.x, (0.75 * w) / ts.y)
			ear.position = Vector2(0, -0.25 * w)
			holder.add_child(ear)
			add_child(holder)
			_ears.append(holder)
	_sprite = Sprite2D.new()
	_sprite.texture = _tex_normal
	_sprite.scale = Vector2.ONE * (diameter / _tex_normal.get_width())
	add_child(_sprite)


## A finger lands on this body: from now on it sits under the finger.
func grab(p: Vector2) -> void:
	held = true
	finger = p
	_prev_finger = p


func is_prey() -> bool:
	return kind in PREY


## One frame of Animal.update(). `bodies` includes this body.
## `bounds` is where the body may be; `deadly_walls` is true in the levels
## (touching the edge kills) and false in Space Mode (the edge bounces).
func step(bodies: Array, bounds: Rect2, deadly_walls: bool) -> void:
	speed += acc * TIME_STEP
	position += speed * TIME_STEP
	acc = Vector2.ZERO
	angle += ang_speed * TIME_STEP
	ang_speed += ang_acc
	ang_acc = 0.0
	is_worried2 = false
	is_angry = false

	for other: Body in bodies:
		var r := position.distance_to(other.position)
		if r == 0.0:
			continue
		var near := r < 1.5 * diameter
		if near and kind == "wolf" and other.kind in ["sheep", "chicken"]:
			is_angry = true
		if near and other.kind == "wolf" and kind in ["sheep", "chicken"]:
			is_worried2 = true
		elif near and other.kind == "blackhole":
			is_worried2 = true

		if r < other.diameter / 2.0 + diameter / 2.0:
			if other.kind == "wolf":
				if r < other.diameter / 2.0:
					is_dead = true
			elif other.kind == "blackhole":
				if r < diameter / 2.0:
					is_dead = true
			elif kind == "blackhole":
				if r < other.diameter / 2.0:
					other.is_dead = true
			elif kind == "wolf":
				if r < diameter / 2.0:
					other.is_dead = true
			if (is_prey() and other.is_prey()) or (kind == "wolf" and other.kind == "wolf"):
				_collide(other, r)
		else:
			var force := (GRAVITY_CONSTANT * mass * other.mass) / (r * r)
			# As in the original, the direction vector is not normalised,
			# so the pull actually falls off as 1/r rather than 1/r^2.
			acc += (other.position - position) * (force / mass)

	if deadly_walls:
		var s := bounds.size
		var p := position
		is_worried = p.x < 1.5 * diameter or p.x > s.x - 1.5 * diameter \
				or p.y < 1.5 * diameter or p.y > s.y - 1.5 * diameter
		if p.x > s.x - diameter / 2.0 or p.x < diameter / 2.0 \
				or p.y > s.y - diameter / 2.0 or p.y < diameter / 2.0:
			is_dead = true
	else:
		var lo := bounds.position + Vector2.ONE * diameter / 2.0
		var hi := bounds.end - Vector2.ONE * diameter / 2.0
		if position.x < lo.x:
			position.x = lo.x
			speed.x = -speed.x
		if position.x > hi.x:
			position.x = hi.x
			speed.x = -speed.x
		if position.y < lo.y:
			position.y = lo.y
			speed.y = -speed.y
		if position.y > hi.y:
			position.y = hi.y
			speed.y = -speed.y

	if held:
		position = finger
		speed = finger - _prev_finger
	_prev_finger = finger


## The collision from the original: positional push-out, then the 2D rigid
## body impulse from euclideanspace.com that also sets the spin.
func _collide(other: Body, r: float) -> void:
	var collision := (position - other.position) / r
	position = other.position + collision * (other.diameter / 2.0 + diameter / 2.0)

	var e := 1.0
	var ma := mass
	var mb := other.mass
	var ra := collision * (diameter / 2.0)
	var rb := collision * (-other.diameter / 2.0)
	var vai := speed
	var vbi := other.speed
	var wai := ang_speed
	var wbi := other.ang_speed
	var ia := INERTIA
	var ib := INERTIA
	var k := 1.0 / (ma * ma) + 2.0 / (ma * mb) + 1.0 / (mb * mb) \
			- ra.x * ra.x / (ma * ia) - rb.x * rb.x / (ma * ib) - ra.y * ra.y / (ma * ia) \
			- ra.y * ra.y / (mb * ib) - ra.x * ra.x / (mb * ia) - rb.x * rb.x / (mb * ib) \
			- rb.y * rb.y / (ma * ib) - rb.y * rb.y / (mb * ib) \
			+ ra.y * ra.y * rb.x * rb.x / (ia * ib) + ra.x * ra.x * rb.y * rb.y / (ia * ib) \
			- 2.0 * ra.x * ra.y * rb.x * rb.y / (ia * ib)
	var jx := (e + 1.0) / k * (vai.x - vbi.x) * (1.0 / ma - ra.x * ra.x / ia + 1.0 / mb - rb.x * rb.x / ib) \
			- (e + 1.0) / k * (vai.y - vbi.y) * (ra.x * ra.y / ia + rb.x * rb.y / ib)
	var jy := (e + 1.0) / k * (vai.y - vbi.y) * (1.0 / ma - ra.y * ra.y / ia + 1.0 / mb - rb.y * rb.y / ib) \
			+ (e + 1.0) / k * (vai.x - vbi.x) * (ra.x * ra.y / ia + rb.x * rb.y / ib)
	speed = Vector2(vai.x - jx / ma, vai.y - jy / ma)
	other.speed = Vector2(vbi.x + jx / mb, vbi.y + jy / mb)
	ang_speed = wai - (jx * ra.y - jy * ra.x) / ia
	other.ang_speed = wbi + (jx * rb.y - jy * rb.x) / ib


## Animal.display(): pick the face and apply the rotation.
func refresh_look() -> void:
	var tex := _tex_normal
	if absf(ang_speed) > 0.2 and kind != "blackhole":
		tex = _tex_dizzy
	elif is_worried or is_worried2:
		tex = _tex_worried
	elif is_angry and _tex_angry:
		tex = _tex_angry
	_sprite.texture = tex
	rotation = angle * ROTATING_CONS
	if _ears.size() == 2:
		_ears[0].rotation = 20.0 * angle
		_ears[1].rotation = -20.0 * angle
