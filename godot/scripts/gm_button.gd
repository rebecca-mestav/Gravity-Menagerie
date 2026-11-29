class_name GMButton
extends Node2D
## Button.pde: a white box with black text that turns grey while pressed.
## It fires when the finger is lifted inside it.

signal pressed

const FONT_SIZE := 36

var label: String
var size: Vector2
var is_down := false


static func make(text: String, center: Vector2, screen_h: float) -> GMButton:
	var b := GMButton.new()
	b.label = text
	b.size = Sizes.button_size(screen_h)
	b.position = center
	return b


func contains(global_point: Vector2) -> bool:
	var p := to_local(global_point)
	return absf(p.x) < size.x / 2 and absf(p.y) < size.y / 2


func set_down(down: bool) -> void:
	if down != is_down:
		is_down = down
		queue_redraw()


func _draw() -> void:
	var box := Rect2(-size / 2, size)
	draw_rect(box, Color8(100, 100, 100) if is_down else Color.WHITE)
	draw_rect(box, Color.BLACK, false, 2.0)
	var font := ThemeDB.fallback_font
	var text_w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	var baseline := font.get_ascent(FONT_SIZE) / 2 - font.get_descent(FONT_SIZE) / 2
	draw_string(font, Vector2(-text_w / 2, baseline), label, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE,
			Color.WHITE if is_down else Color.BLACK)
