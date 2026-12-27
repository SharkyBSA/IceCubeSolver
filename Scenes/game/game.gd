extends Node2D
@onready var glace: TileMapLayer = %Glace

@onready var ice_cube_solver: IceCubeSolver = %IceCubeSolver
@onready var ice_cube_solver_display: IceCubeSolverDisplay = %IceCubeSolverDisplay

@onready var show_reachable_btn: Button = %ShowReachableBtn
@onready var solve_btn: Button = %SolveBtn
@onready var position_lbl: Label = %PositionLbl
@onready var toplbl: Label = %Toplbl
@onready var down_lbl: Label = %DownLbl
@onready var righ_lbl: Label = %RighLbl
@onready var left_lbl: Label = %LeftLbl

@onready var show_reachable := show_reachable_btn.button_pressed

var start := Vector2i(5,3)
var finish := Vector2i(10,8)

func _ready() -> void:
	show_reachable_btn.toggled.connect(func(toggled:bool)->void:
		show_reachable = toggled
		ice_cube_solver_display.display_reachable(Vector2i.MIN)
		)
	
	solve_btn.pressed.connect(func()->void:
		var penguin_pos_t := glace.local_to_map(glace.to_local(%Penguin.global_position))
		ice_cube_solver_display.display_solution(penguin_pos_t,finish)
		)
		
	%Penguin.bump()
	
func _process(_delta: float) -> void:
	var mouse_pos_l := glace.get_local_mouse_position()
	var mouse_pos_t = glace.local_to_map(mouse_pos_l)
	if show_reachable:
		ice_cube_solver_display.display_reachable(mouse_pos_t)
	

func _update_labels() -> void:
	var mouse_pos_l := glace.get_local_mouse_position()
	var mouse_pos_t = glace.local_to_map(mouse_pos_l)
	var tile_data : TileData = glace.get_cell_tile_data(mouse_pos_t)
	position_lbl.text = str(mouse_pos_t)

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
	
