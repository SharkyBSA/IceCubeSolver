extends CharacterBody2D
class_name Penguin

@onready var hit_box: CollisionShape2D = %CollisionShape2D
@onready var sprite: AnimatedSprite2D = %Sprite
@export var terrain : TileMapLayer

const SPEED = 100.0

var is_moving := false
var direction := Vector2.ZERO

func _physics_process(_delta: float) -> void:
	
	var collision := get_last_slide_collision()
	if collision != null:
		bump() 
	
	velocity = direction * SPEED
	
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

func bump() -> void:
	_center_on_grid()
	is_moving = false
	direction = Vector2.ZERO

func _center_on_grid() -> void:
	var center_g := to_global(hit_box.shape.get_rect().get_center())
	var center_t := terrain.local_to_map(terrain.to_local(center_g))
	var target_center := terrain.to_global(terrain.map_to_local(center_t))
	
	global_position = target_center-scale*hit_box.shape.get_rect().size/2
	
func go(new_direction : Vector2) -> void:
	if is_moving:
		return
	if new_direction.x != 0 && new_direction.y != 0:
		return
	
	is_moving = true
	direction = new_direction.normalized()
	
	match direction:
		Vector2.UP:
			sprite.play("go_slide_up")
			sprite.flip_h = false
		Vector2.DOWN:
			sprite.play("go_slide_down")
			sprite.flip_h = false
		Vector2.RIGHT:
			sprite.play("go_slide_side")
			sprite.flip_h = false
		Vector2.LEFT:
			sprite.play("go_slide_side")
			sprite.flip_h = true
	

	
