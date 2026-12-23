extends Node2D
@onready var walls: TileMapLayer = %Murs
@onready var glace: TileMapLayer = %Glace
@onready var position_lbl: Label = %PositionLbl
@onready var idlbl: Label = %Idlbl
@onready var camera_2d: Camera2D = %Camera2D

func _process(_delta: float) -> void:
	var mouse_pos_l := walls.get_local_mouse_position()
	var mouse_pos_t = walls.local_to_map(mouse_pos_l)
	position_lbl.text = str(mouse_pos_t)
	idlbl.text = str(walls.get_cell_atlas_coords(mouse_pos_t))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ZoomIn"):
		camera_2d.zoom+=Vector2.ONE*0.1
	elif event.is_action_pressed("ZoomOut"):
		camera_2d.zoom-=Vector2.ONE*0.1
		
