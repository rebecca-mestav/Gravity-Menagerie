class_name Body
extends Node2D
## One animal or the black hole: its physical state and its look.
## The physics that moves bodies lives in physics.gd.

const PREY := ["rabbit", "sheep", "chicken"]

## Spin (radians per simulation time unit) above which an animal looks dizzy.
const DIZZY_SPIN := 1.0
## How far a rabbit's ears flop for each unit of spin, and the most they flop.
const EAR_FLOP := 0.08
const EAR_FLOP_MAX := 0.7

var kind: String
var diameter: float
var mass: float
## Moment of inertia of a flat disc: 1/2 m r^2.
var inertia: float
var speed := Vector2.ZERO
var acc := Vector2.ZERO
## Spin, in radians per simulation time unit (see Physics.TIME_STEP).
var spin := 0.0
var is_dead := false
var is_worried := false
var is_worried2 := false
var is_angry := false

## Set while a finger is holding this body.
var held := false
var finger := Vector2.ZERO
var prev_finger := Vector2.ZERO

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
	match kind_name:
		"blackhole":
			b.mass = 300000.0
			b.spin = 2.0
			b._set_textures(Art.BLACK_HOLE, Art.BLACK_HOLE, Art.BLACK_HOLE, null)
		"sheep":
			b._set_textures(Art.SHEEP, Art.SHEEP_WORRIED, Art.SHEEP_DIZZY, null)
		"rabbit":
			b._set_textures(Art.RABBIT, Art.RABBIT, Art.RABBIT, null)
		"chicken":
			b._set_textures(Art.CHICKEN, Art.CHICKEN_WORRIED, Art.CHICKEN_DIZZY, null)
		"wolf":
			b._set_textures(Art.WOLF, Art.WOLF_WORRIED, Art.WOLF, Art.WOLF_ANGRY)
	b.inertia = 0.5 * b.mass * b.radius() * b.radius()
	b._build_sprites()
	return b


func _set_textures(normal: Texture2D, worried: Texture2D, dizzy: Texture2D, angry: Texture2D) -> void:
	_tex_normal = normal
	_tex_worried = worried
	_tex_dizzy = dizzy
	_tex_angry = angry


func _build_sprites() -> void:
	if kind == "rabbit":
		# Two ears behind the head, each hinged at its base.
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


func radius() -> float:
	return diameter / 2.0


func is_prey() -> bool:
	return kind in PREY


## Whether two bodies bounce off each other (rather than one eating the other).
func bounces_off(other: Body) -> bool:
	return (is_prey() and other.is_prey()) or (kind == "wolf" and other.kind == "wolf")


## 1 / mass, or 0 while held: a finger can't be pushed around.
func inv_mass() -> float:
	return 0.0 if held else 1.0 / mass


func inv_inertia() -> float:
	return 0.0 if held else 1.0 / inertia


## A finger lands on this body: from now on it sits under the finger.
func grab(p: Vector2) -> void:
	held = true
	finger = p
	prev_finger = p


## Pick the face, and turn the sprite to match the spin.
func refresh_look() -> void:
	var tex := _tex_normal
	if absf(spin) > DIZZY_SPIN and kind != "blackhole":
		tex = _tex_dizzy
	elif is_worried or is_worried2:
		tex = _tex_worried
	elif is_angry and _tex_angry:
		tex = _tex_angry
	_sprite.texture = tex
	if _ears.size() == 2:
		# Ears flop outwards as the rabbit spins.
		var flop := clampf(-spin * EAR_FLOP, -EAR_FLOP_MAX, EAR_FLOP_MAX)
		_ears[0].rotation = flop
		_ears[1].rotation = flop
