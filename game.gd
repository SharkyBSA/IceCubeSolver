extends Node2D
@onready var terrain: TileMapLayer = %Terrain
@onready var position_lbl: Label = %PositionLbl

func _process(_delta: float) -> void:
	var mouse_pos_l := terrain.get_local_mouse_position()
	var mouse_pos_t = terrain.local_to_map(mouse_pos_l)
	position_lbl.text = str(mouse_pos_t)
