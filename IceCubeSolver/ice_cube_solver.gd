extends Node
class_name IceCubeSolver

@export var terrain : TileMapLayer

var astar := AStar2D.new()
var path_graph : Dictionary[Vector2i,PathGraphNode] = {}

func _ready() -> void:
	path_graph = compute_path_graph(terrain)

static func compute_path_graph(tile_map : TileMapLayer) -> Dictionary[Vector2i,PathGraphNode]:
	var return_val : Dictionary[Vector2i,PathGraphNode] = {}
	var terrain_cells := tile_map.get_used_cells()
	
	for cell in terrain_cells:
		return_val[cell] = PathGraphNode.new()
		return_val[cell].position = cell
	
	return_val = build_path_graph_direction(return_val,tile_map,Vector2i.RIGHT)
	return_val = build_path_graph_direction(return_val,tile_map,Vector2i.DOWN)
	
	return return_val

static func build_path_graph_direction(	partial_path_graph : Dictionary[Vector2i,PathGraphNode], 
										tile_map : TileMapLayer,
										direction : Vector2i) -> Dictionary[Vector2i,PathGraphNode]:
	var neighbor : TileSet.CellNeighbor
	var terrain_cells := tile_map.get_used_cells()
	match direction:
		Vector2i.RIGHT:
			neighbor = TileSet.CELL_NEIGHBOR_RIGHT_SIDE
		Vector2i.UP:
			neighbor = TileSet.CELL_NEIGHBOR_TOP_SIDE
		Vector2i.LEFT:
			neighbor = TileSet.CELL_NEIGHBOR_LEFT_SIDE
		Vector2i.DOWN:
			neighbor = TileSet.CELL_NEIGHBOR_BOTTOM_SIDE
		_:
			return partial_path_graph
			
	terrain_cells.sort_custom(_is_smaller_direction.bind(direction))
	var start_cell := Vector2i.MIN
	var end_cell_reachable_by : Array[Vector2i] = []
	
	for cell in terrain_cells:
		if start_cell == Vector2i.MIN:
			start_cell = cell
			
		partial_path_graph[cell].reachable[-direction]=start_cell
		if tile_map.get_cell_tile_data(cell).get_terrain_peering_bit(neighbor) == 0:
			end_cell_reachable_by.append(cell)
		else:
			for traversed_cell in end_cell_reachable_by:
				partial_path_graph[traversed_cell].reachable[direction]=cell
			partial_path_graph[cell].reachable[direction] = cell
			end_cell_reachable_by.clear()
			start_cell = Vector2i.MIN
			
	return partial_path_graph

static func _is_smaller_direction(posa : Vector2, posb: Vector2, direction : Vector2) ->bool:
	direction = direction.normalized()
	var ortho_dir_3d := Vector3(direction.x,direction.y,0).cross(Vector3(0,0,-1))
	var ortho_dir = Vector2(ortho_dir_3d.x,ortho_dir_3d.y)
	
	#var scalar_dota := posa.dot(direction)
	#var scalar_dotb := posb.dot(direction)
	#var scalar_dot_otha := posa.dot(ortho_dir)
	#var scalar_dot_othb := posb.dot(ortho_dir)
	
	if posa.dot(ortho_dir) != posb.dot(ortho_dir):
		return posa.dot(ortho_dir) < posb.dot(ortho_dir)
	else :
		return posa.dot(direction) < posb.dot(direction)

class PathGraphNode :
	var position : Vector2i
	var reachable : Dictionary[Vector2i,Vector2i] = {}
	#var reached_by : Dictionary[Vector2i,Array] = {}
	func _to_string() -> String:
		var ret : String = ""
		ret += "Position: %s" % str(position)
		ret += "\nReachable: %s" % str(reachable)
		#ret += "\nReached by: %s" % str(reached_by)
		return ret
	
