class_name GMScreen
extends Node2D
## Shared touch handling for every screen. Touches arrive as mouse events
## (Godot turns a single finger into a mouse), so the game also works with
## a mouse on desktop.

## Lets the main scene switch screens: "menu", "level", "space", "game_over".
signal go(destination: String, arg: int)

## A finger that moves further than this is a swipe, not a tap on a button.
const TAP_SLOP := 30.0

var screen_size: Vector2
var buttons: Array[GMButton] = []
var pressing := false
var _press_pos := Vector2.ZERO
var _travel := 0.0
var _last := Vector2.ZERO


func _init() -> void:
	screen_size = Sizes.screen()


func add_button(b: GMButton, parent: Node, destination: String, arg := 0) -> void:
	parent.add_child(b)
	buttons.append(b)
	b.pressed.connect(func(): go.emit(destination, arg))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = make_input_local(event).position
		if event.pressed:
			pressing = true
			_press_pos = p
			_last = p
			_travel = 0.0
			for b in buttons:
				b.set_down(b.contains(to_global(p)))
			on_press(p)
		elif pressing:
			pressing = false
			on_release(p)
			for b in buttons:
				var hit := b.is_down and b.contains(to_global(p)) and _travel < TAP_SLOP
				b.set_down(false)
				if hit:
					b.pressed.emit()
					break
	elif event is InputEventMouseMotion and pressing:
		var p: Vector2 = make_input_local(event).position
		_travel = maxf(_travel, p.distance_to(_press_pos))
		for b in buttons:
			b.set_down(b.contains(to_global(p)) and _travel < TAP_SLOP)
		on_drag(p, p - _last)
		_last = p


## Override these in each screen. Points are in screen pixels.
func on_press(_p: Vector2) -> void:
	pass


func on_drag(_p: Vector2, _delta: Vector2) -> void:
	pass


func on_release(_p: Vector2) -> void:
	pass


func add_text(text: String, center: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color.BLACK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(screen_size.x, font_size * 2)
	l.position = Vector2(0, center.y - font_size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l
