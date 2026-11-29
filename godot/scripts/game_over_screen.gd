class_name GameOverScreen
extends GMScreen
## Shown when an animal dies, or after surviving all three levels.

var score := 0


func _ready() -> void:
	var W := screen_size.x
	var H := screen_size.y
	add_child(Art.cover_sprite(Art.FARM_BG, screen_size, screen_size / 2))
	add_text("Game Over", Vector2(W / 2, H / 2.5 - 60), 72)
	add_text("Your score is %d" % score, Vector2(W / 2, H / 2.25 + 10), 40)
	add_button(GMButton.make("Main Menu", Vector2(W / 2, H / 2 + 40), H), self, "menu")
