extends CharacterBody2D
class_name Penguin

const SPEED = 100.0

var is_moving := false
var direction := Vector2.ZERO

#func _ready() -> void:
#	a

func _physics_process(_delta: float) -> void:	
	velocity= direction * SPEED
	
	move_and_slide()
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("go_down"):
		go(Vector2.DOWN)
	elif event.is_action_pressed("go_up"):
		go(Vector2.UP)
	elif event.is_action_pressed("go_right"):
		go(Vector2.RIGHT)
	elif event.is_action_pressed("go_left"):
		go(Vector2.LEFT)

func go(new_direction : Vector2) -> void:
	if is_moving:
		return
	if new_direction.x != 0 && new_direction.y != 0:
		return
	
	is_moving = true
	direction = new_direction.normalized()
	

	
