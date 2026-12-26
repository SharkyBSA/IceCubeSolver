extends Camera2D


var drag_move := false
var origin_mouse_pos : Vector2
var screen_start_pos : Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	global_position = get_screen_center_position()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ZoomIn"):
		zoom+=Vector2.ONE*0.1
	elif event.is_action_pressed("ZoomOut"):
		zoom-=Vector2.ONE*0.1
	elif event.is_action_pressed("drag_move"):
		drag_move = true
		origin_mouse_pos = event.position
		screen_start_pos = position
	elif event.is_action_released("drag_move"):
		drag_move=false
	elif event is InputEventMouseMotion and drag_move:
		position = (origin_mouse_pos - event.position)/zoom + screen_start_pos
		
		
