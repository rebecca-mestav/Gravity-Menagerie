extends Node
## Switches between screens (the job of UIManager in UI.pde).

var current: GMScreen


func _ready() -> void:
	randomize()
	show_screen("menu", 0)


func show_screen(destination: String, arg: int) -> void:
	var carried := 0.0
	if current:
		if current is LevelScreen:
			carried = current.run_time
		current.queue_free()
	var next: GMScreen
	match destination:
		"menu":
			next = MenuScreen.new()
		"level":
			next = LevelScreen.new()
			next.setup(arg, 0.0)
		"next_level":
			next = LevelScreen.new()
			next.setup(arg, carried)
		"space":
			next = SpaceScreen.new()
		"game_over":
			next = GameOverScreen.new()
			next.score = arg
	current = next
	current.go.connect(show_screen, CONNECT_DEFERRED)
	add_child(current)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_back()
		# Phones send these when the app goes to the background and back.
		NOTIFICATION_APPLICATION_PAUSED:
			get_tree().paused = true
		NOTIFICATION_APPLICATION_RESUMED:
			get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()


## Android back button / Escape: leave to the menu, or quit from the menu.
func _back() -> void:
	if current is MenuScreen:
		get_tree().quit()
	else:
		show_screen("menu", 0)
