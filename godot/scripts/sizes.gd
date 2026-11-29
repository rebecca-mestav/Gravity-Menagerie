class_name Sizes
## Sizes from the original Gravity.pde. Everything scales with the screen
## height, exactly like the Processing version did.

static func screen() -> Vector2:
	return Engine.get_main_loop().root.get_visible_rect().size


static func spike_w(s: Vector2) -> float:
	# Processing did this with ints: (screenW * screenH) / 50000
	return float(int(s.x) * int(s.y) / 50000)


static func spike_h(s: Vector2) -> float:
	return 1.2 * spike_w(s)


static func diameter(kind: String, h: float) -> float:
	match kind:
		"sheep", "wolf":
			return float(int(h / 10.0))
		"chicken", "rabbit", "blackhole":
			return float(int(h / 15.0))
	return float(int(h / 15.0))


static func food_w(h: float) -> float:
	return h / 20.0


static func button_size(h: float) -> Vector2:
	return Vector2(h / 5.0, h / 10.0)
