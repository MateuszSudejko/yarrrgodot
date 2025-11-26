extends Node3D
class_name Room3D

@export var can_have_north_door: bool = true
@export var can_have_south_door: bool = true
@export var can_have_east_door: bool = true
@export var can_have_west_door: bool = true
@export var room_type: String = "normal"

const ROOM_WIDTH = 7
const ROOM_HEIGHT = 7
const TILE_SIZE = 1.28

@onready var floor_gridmap: GridMap = get_node_or_null("FloorGridMap")
@onready var walls_gridmap: GridMap = get_node_or_null("WallsGridMap")
@onready var spawn_points: Node3D = get_node_or_null("EnemySpawnPoints")

func _ready():
	setup_base_floor()
	
	if floor_gridmap == null:
		push_warning("FloorGridMap not found in room: " + name)
	if walls_gridmap == null:
		push_warning("WallsGridMap not found in room: " + name)
	if spawn_points == null:
		push_warning("EnemySpawnPoints not found in room: " + name)

func setup_base_floor():
	var base_floor = MeshInstance3D.new()
	base_floor.name = "BaseFloor"
	
	var quad = QuadMesh.new()
	var room_size = ROOM_WIDTH * TILE_SIZE * 1.2
	quad.size = Vector2(room_size, room_size)
	base_floor.mesh = quad
	
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.1, 0.3, 0.5)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	base_floor.material_override = material
	
	base_floor.position = Vector3(0, -0.01, 0)
	base_floor.rotation.x = -PI / 2
	
	add_child(base_floor)
	move_child(base_floor, 0)

func get_door_capabilities() -> Dictionary:
	return {
		"north": can_have_north_door,
		"south": can_have_south_door,
		"east": can_have_east_door,
		"west": can_have_west_door
	}

func get_enemy_spawn_positions() -> Array[Vector3]:
	var positions: Array[Vector3] = []
	
	if spawn_points == null:
		return positions
	
	for child in spawn_points.get_children():
		if child is Marker3D:
			positions.append(child.global_position)
	
	return positions
