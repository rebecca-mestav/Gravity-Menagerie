class_name MenuScreen
extends GMScreen
## The start screen: swipe sideways through four cards (Level 1, 2, 3 and
## Space Mode) and tap the button on a card. Let go between cards and the
## strip glides to the nearest one.

## 20 px per frame at 60 fps, as in the original.
const SNAP_SPEED := 1200.0
const PAGES := 4

var strip := Node2D.new()
var _grab_x := 0.0


func _ready() -> void:
	var W := screen_size.x
	var H := screen_size.y
	add_child(Art.cover_sprite(Art.FARM_BG, screen_size, screen_size / 2))
	add_child(strip)
	var cards := [Art.CARD_LEVEL_1, Art.CARD_LEVEL_2, Art.CARD_LEVEL_3, Art.CARD_SPACE]
	var names := ["Level 1", "Level 2", "Level 3", "Space Mode"]
	for i in PAGES:
		var card := Art.fit_sprite(cards[i], Vector2(W - 300, H - 100), Vector2(W / 2 + i * W, H / 2))
		strip.add_child(card)
		var b := GMButton.make(names[i], Vector2(W / 3.1 + i * W, H - 250), H)
		if i < 3:
			add_button(b, strip, "level", i + 1)
		else:
			add_button(b, strip, "space")


func _process(delta: float) -> void:
	if pressing:
		return
	var W := screen_size.x
	var target := -roundf(-strip.position.x / W) * W
	strip.position.x = move_toward(strip.position.x, target, SNAP_SPEED * delta)


func on_press(p: Vector2) -> void:
	_grab_x = p.x - strip.position.x


func on_drag(p: Vector2, _delta: Vector2) -> void:
	strip.position.x = clampf(p.x - _grab_x, -(PAGES - 1) * screen_size.x, 0.0)
