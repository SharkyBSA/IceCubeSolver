extends CharacterBody2D
class_name Penguin

const SPEED = 100.0

func _physics_process(_delta: float) -> void:

	var direction_h := Input.get_axis("go_left","go_right")
	var direction_v := Input.get_axis("go_up","go_down")
	var direction := Vector2(direction_h,direction_v).normalized()
	
	velocity= direction * SPEED
	
	move_and_slide()
