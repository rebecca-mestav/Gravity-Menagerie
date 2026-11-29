class_name SpaceScreen
extends GMScreen
## Space Mode: a sandbox with two sheep in a bouncy box twice the size of
## the screen. Drag a sheep to fling it, or drag empty space to look around.

const GRAB_RADIUS := 90.0

var world := Node2D.new()
var bodies: Array = []
var _held: Body
var _panning := false
var _pan_grab := Vector2.ZERO


func _ready() -> void:
	var W := screen_size.x
	var H := screen_size.y
	add_child(world)
	world.add_child(Art.cover_sprite(Art.SPACE_BG, screen_size * 2, screen_size / 2))
	for p in [Vector2(W / 3, H / 2), Vector2(2 * W / 3, H / 2)]:
		var b := Body.make("sheep", p, H)
		bodies.append(b)
		world.add_child(b)
		b.refresh_look()
	var bs := Sizes.button_size(H)
	add_button(GMButton.make("Main Menu", bs / 2 + Vector2(20, 20), H), world, "menu")


func _bounds() -> Rect2:
	return Rect2(-screen_size / 2, screen_size * 2)


func _physics_process(_delta: float) -> void:
	for b: Body in bodies:
		b.step(bodies, _bounds(), false)
	for b: Body in bodies:
		b.refresh_look()


func on_press(p: Vector2) -> void:
	var wp := world.to_local(to_global(p))
	for b: Body in bodies:
		if wp.distance_to(b.position) < maxf(b.diameter / 2, GRAB_RADIUS):
			_held = b
			b.grab(wp)
			return
	_panning = true
	_pan_grab = p - world.position


func on_drag(p: Vector2, _delta: Vector2) -> void:
	if _held:
		_held.finger = world.to_local(to_global(p))
	elif _panning:
		var target := p - _pan_grab
		world.position = target.clamp(-screen_size / 2, screen_size / 2)


func on_release(_p: Vector2) -> void:
	if _held:
		_held.held = false
	_held = null
	_panning = false
