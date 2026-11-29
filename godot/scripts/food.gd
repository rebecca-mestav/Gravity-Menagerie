class_name Food
extends Sprite2D
## Food.pde: disappears once any animal gets within 50 px of it.
## (In the original, eaten food was redrawn in the top-left corner by
## mistake; here it simply disappears.)

var kind: String
var is_collected := false


static func make(kind_name: String, pos: Vector2, screen_h: float) -> Food:
	var f := Food.new()
	f.kind = kind_name
	f.texture = Art.HAY_BALE if kind_name == "hayBale" else Art.FEED
	var w := Sizes.food_w(screen_h)
	var ts := f.texture.get_size()
	f.scale = Vector2.ONE * minf(w / ts.x, w / ts.y)
	f.position = pos
	return f


func step(bodies: Array) -> void:
	for b: Body in bodies:
		if b.kind != "blackhole" and b.position.distance_to(position) < 50.0:
			is_collected = true
	visible = not is_collected
