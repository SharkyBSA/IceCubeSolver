extends Node
class_name IceCubeSolver

@export var terrain : TileMapLayer

var astar := AStar2D.new()
var path_graph : Dictionary[Vector2i,PathGraphNode] = {}

func _ready() -> void:
	compute_path_graph()

func compute_path_graph() -> void:
	path_graph.clear()
	var terrain_cells := terrain.get_used_cells()
	
	var terrain_size : Vector2i = terrain.get_used_rect().size

	for cell in terrain_cells:
		path_graph[cell] = PathGraphNode.new()
		path_graph[cell].position = cell
		path_graph[cell].graph_id = terrain_size.x*cell.y+cell.x
	
	_build_path_graph_direction(Vector2i.RIGHT)
	_build_path_graph_direction(Vector2i.DOWN)
	_configure_astar()

func solve_puzzle(from: Vector2i, to: Vector2i) -> PackedVector2Array:
	
	if not path_graph.has(from) || not path_graph.has(to):
		return []
	
	return astar.get_point_path(path_graph[from].graph_id,path_graph[to].graph_id)

func _build_path_graph_direction(direction : Vector2i) -> void:
	var neighbor : TileSet.CellNeighbor
	var terrain_cells := terrain.get_used_cells()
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
			return
			
	terrain_cells.sort_custom(_is_smaller_direction.bind(direction))
	var start_cell := Vector2i.MIN
	var end_cell_reachable_by : Array[Vector2i] = []
	
	for cell in terrain_cells:
		if start_cell == Vector2i.MIN:
			start_cell = cell
			
		path_graph[cell].reachable[-direction]=start_cell
		if terrain.get_cell_tile_data(cell).get_terrain_peering_bit(neighbor) == 0:
			end_cell_reachable_by.append(cell)
		else:
			for traversed_cell in end_cell_reachable_by:
				path_graph[traversed_cell].reachable[direction]=cell
			path_graph[cell].reachable[direction] = cell
			end_cell_reachable_by.clear()
			start_cell = Vector2i.MIN

func _configure_astar() -> void:
	for cell in path_graph:
		astar.add_point(path_graph[cell].graph_id,cell)
	
	for cell in path_graph:
		for reachable_cell in path_graph[cell].reachable:
			astar.connect_points(path_graph[cell].graph_id,path_graph[reachable_cell].graph_id,false)
	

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
	var graph_id : int
	var position : Vector2i
	var reachable : Dictionary[Vector2i,Vector2i] = {}
	#var reached_by : Dictionary[Vector2i,Array] = {}
	func _to_string() -> String:
		var ret : String = ""
		ret += "Position: %s" % str(position)
		ret += "\nReachable: %s" % str(reachable)
		#ret += "\nReached by: %s" % str(reached_by)
		return ret
	
