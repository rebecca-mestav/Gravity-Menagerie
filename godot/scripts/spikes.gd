class_name Spikes
extends Node2D
## The grey spikes around the edge of each level (from Screen.pde).

var screen_size: Vector2


func _draw() -> void:
	var w := Sizes.spike_w(screen_size)
	var h := Sizes.spike_h(screen_size)
	var W := screen_size.x
	var H := screen_size.y
	var grey := Color8(90, 90, 90)
	var i := 0
	while i < W / w - 1:
		draw_colored_polygon(PackedVector2Array([Vector2(i * w, 0), Vector2(i * w + w / 2, h), Vector2(i * w + w, 0)]), grey)
		draw_colored_polygon(PackedVector2Array([Vector2(i * w, H), Vector2(i * w + w / 2, H - h), Vector2(i * w + w, H)]), grey)
		i += 1
	i = 0
	while i < H / w:
		draw_colored_polygon(PackedVector2Array([Vector2(0, i * w), Vector2(h, i * w + w / 2), Vector2(0, i * w + w)]), grey)
		draw_colored_polygon(PackedVector2Array([Vector2(W, i * w), Vector2(W - h, i * w + w / 2), Vector2(W, i * w + w)]), grey)
		i += 1
