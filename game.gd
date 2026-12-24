extends Node2D
@onready var glace: TileMapLayer = %Glace
@onready var camera_2d: Camera2D = %Camera2D
@onready var position_lbl: Label = %PositionLbl
@onready var toplbl: Label = %Toplbl
@onready var down_lbl: Label = %DownLbl
@onready var righ_lbl: Label = %RighLbl
@onready var left_lbl: Label = %LeftLbl
@onready var ice_cube_solver: IceCubeSolver = %IceCubeSolver
@onready var ice_cube_solver_display: IceCubeSolverDisplay = %IceCubeSolverDisplay

func _ready() -> void:
	pass
	
func _process(_delta: float) -> void:

	var mouse_pos_l := glace.get_local_mouse_position()
	var mouse_pos_t = glace.local_to_map(mouse_pos_l)
	position_lbl.text = str(mouse_pos_t)
	ice_cube_solver_display.display_reachable(mouse_pos_t)
	
	var tile_data : TileData = glace.get_cell_tile_data(mouse_pos_t)
	if tile_data == null:
		toplbl.hide()
		down_lbl.hide()
		righ_lbl.hide()
		left_lbl.hide()
		return
	else:
		toplbl.show()
		down_lbl.show()
		righ_lbl.show()
		left_lbl.show()
	
	toplbl.text = "Top: " + ("true" if tile_data.get_terrain_peering_bit(TileSet.CELL_NEIGHBOR_TOP_SIDE) == 0 else "false")
	down_lbl.text = "Down: " + ("true" if tile_data.get_terrain_peering_bit(TileSet.CELL_NEIGHBOR_BOTTOM_SIDE) == 0 else "false")
	righ_lbl.text = "Right: " + ("true" if tile_data.get_terrain_peering_bit(TileSet.CELL_NEIGHBOR_RIGHT_SIDE) == 0 else "false")
	left_lbl.text = "Left: " + ("true" if tile_data.get_terrain_peering_bit(TileSet.CELL_NEIGHBOR_LEFT_SIDE) == 0 else "false")
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ZoomIn"):
		camera_2d.zoom+=Vector2.ONE*0.1
	elif event.is_action_pressed("ZoomOut"):
		camera_2d.zoom-=Vector2.ONE*0.1
		
