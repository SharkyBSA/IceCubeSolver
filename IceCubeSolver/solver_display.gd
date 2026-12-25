extends Node2D
class_name IceCubeSolverDisplay

@export var solver : IceCubeSolver = null
@export var head_lenght := 3
@export var line_width := 1.5
@export_range(5,70,1,"radians_as_degrees") var angle := deg_to_rad(30)
@export var line_color : Color = Color.RED

var arrow_coords : Array[PackedVector2Array] = []
var solution_path : PackedVector2Array = []
var last_drawned_cell := Vector2i.MIN

func display_reachable(cell : Vector2i) -> void:
	if cell == last_drawned_cell:
		return
	arrow_coords.clear()
	last_drawned_cell = cell
	queue_redraw()
	if not solver.path_graph.has(cell):
		return
	var graph_node : IceCubeSolver.PathGraphNode = solver.path_graph[cell]
	if solver.terrain.get_cell_source_id(cell) == -1:
		return
	
	var terrain := solver.terrain
	var cell_global_pos = terrain.to_global(terrain.map_to_local(cell))
	for reachable_cell in graph_node.reachable.values():
		var reachable_cell_global_pos := terrain.to_global(terrain.map_to_local(reachable_cell))
		arrow_coords.append([cell_global_pos,reachable_cell_global_pos])

func display_solution(start: Vector2i, finish: Vector2i) ->void:
	solution_path = solver.solve_puzzle(start,finish)
	for i in solution_path.size():
		solution_path[i] = solver.terrain.to_global(solver.terrain.map_to_local(solution_path[i]))
	queue_redraw()
	
func _draw() -> void:
	for arrow_coord in arrow_coords:
		draw_arrow(arrow_coord[0],arrow_coord[1])
		
	if solution_path.size()>=2:
		for i in solution_path.size()-2:
			draw_line(to_local(solution_path[i]),to_local(solution_path[i+1]),line_color,line_width)
		draw_arrow(solution_path[solution_path.size()-2],solution_path[solution_path.size()-1])
		
func draw_arrow(from : Vector2, to: Vector2) -> void:
	if from == to:
		return

	var direction = -(to-from).normalized()
	
	draw_line(to_local(from),to_local(to),line_color,line_width)
	draw_line(to_local(to),to_local(to+direction.rotated(angle)*head_lenght),line_color,line_width)
	draw_line(to_local(to),to_local(to+direction.rotated(-angle)*head_lenght),line_color,line_width)
