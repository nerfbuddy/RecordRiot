extends TileMapLayer

class_name ManualTileMapPathFind

class PointInfo:
	var is_fall_tile: bool
	var is_left_edge: bool
	var is_right_edge: bool
	var is_left_wall: bool
	var is_right_wall: bool
	var is_position_point: bool
	var point_id: int
	var graph_position: Vector2
	
	func _init(id: int, pos: Vector2) -> void:
		point_id = id
		graph_position = pos

class EdgeInfo:
	var id1: int
	var id2: int
	var jump: int

	func _init(idp1: int, idp2: int, jumpgiven: int = 0) -> void:
		id1 = idp1
		id2 = idp2
		jump = jumpgiven

var astar_graph: AStar2D = AStar2D.new()
var point_info_list: Array[PointInfo]
var edge_data: Array[EdgeInfo]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_point(1, 25)
	add_point(17,25)
	add_point(19,23)
	add_point(28,23)
	add_point(30,25)
	add_point(46,25)
	add_point(32,20)
	add_point(38,20)
	add_point(44,19)
	add_point(15,20)
	add_point(9,20)
	add_point(3,19)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_point(tilex, tiley) -> int:
	var pt_id: int = astar_graph.get_available_point_id()
	var tilev: Vector2i = Vector2i(tilex, tiley)
	point_info_list.append(PointInfo.new(pt_id, map_to_local(tilev) as Vector2i))
	astar_graph.add_point(pt_id, map_to_local(tilev) as Vector2i)
	return pt_id

func add_edge(id1, id2, jump) -> void:
	astar_graph.connect_points(id1, id2)
	edge_data.append(EdgeInfo.new(id1, id2, jump))