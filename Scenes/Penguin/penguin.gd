extends CharacterBody2D
class_name Penguin

@onready var hit_box: CollisionShape2D = %CollisionShape2D
@onready var sprite: AnimatedSprite2D = %Sprite
@export var terrain : TileMapLayer

const SPEED = 100.0

var is_moving := false
var direction := Vector2.ZERO
var bumping : int = 0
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
	var target_center := _get_closest_cell_center()
	var displacement := global_position - (target_center-scale*hit_box.shape.get_rect().size/2)
	direction = Vector2.ZERO

	await _animate_bump(displacement)
	
	is_moving = false

func _animate_bump(displacement: Vector2) -> void:
	
	match displacement.normalized():
		Vector2.DOWN:
			sprite.play("bump_down")
		Vector2.UP:
			sprite.play("bump_up")
		Vector2.LEFT:
			sprite.play("bump_side")
		Vector2.RIGHT:
			sprite.play("bump_side")
		_: #used at initialisation to center penguin on grid
			global_position -= displacement
			return
	
	var sprite_frames := sprite.sprite_frames
	var anim_duration : float =  sprite_frames.get_frame_duration(sprite.animation,0) \
						 / sprite_frames.get_animation_speed(sprite.animation) \
						 / abs(sprite.get_playing_speed())
	
	hit_box.disabled = true
	var tween := create_tween()
	tween.set_ease(Tween.EASE_IN).set_trans(tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT).set_trans(tween.TRANS_CUBIC)
	tween.tween_property(self,"global_position",global_position-displacement,anim_duration)
	await tween.finished
	hit_box.disabled = false
	
	match displacement.normalized():
		Vector2.DOWN:
			sprite.play("idle_down")
		Vector2.UP:
			sprite.play("idle_up")
		Vector2.LEFT:
			sprite.play("idle_side")
		Vector2.RIGHT:
			sprite.play("idle_side")

func _get_closest_cell_center() -> Vector2:
	if terrain == null:
		return global_position
	
	var center_g := to_global(hit_box.shape.get_rect().get_center())
	var center_t := terrain.local_to_map(terrain.to_local(center_g))
	return terrain.to_global(terrain.map_to_local(center_t))
	
	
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
	

	
