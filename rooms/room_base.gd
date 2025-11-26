# room_base.gd - Attach to root Node2D
extends Node2D
class_name Room

## Door configuration - set in Inspector for each room variant
@export var can_have_north_door: bool = true
@export var can_have_south_door: bool = true
@export var can_have_east_door: bool = true
@export var can_have_west_door: bool = true

@export var room_type: String = "normal"  # "start", "boss", "treasure"

## Room dimensions in tiles
const ROOM_WIDTH = 7
const ROOM_HEIGHT = 7
const TILE_SIZE = 16  # Pixels per tile

## Door positions (in local tile coordinates)
const DOOR_POSITIONS = {
	"north": Vector2i(3, 0),
	"south": Vector2i(3, 6),
	"east": Vector2i(6, 3),
	"west": Vector2i(0, 3)
}

@onready var floor_layer: TileMapLayer = get_node_or_null("Floor")
@onready var walls_layer: TileMapLayer = get_node_or_null("Walls")
@onready var spawn_points: Node2D = get_node_or_null("EnemySpawnPoints")

func _ready():
	if floor_layer == null:
		push_error("Floor TileMapLayer not found in room: " + name)
	if walls_layer == null:
		push_error("Walls TileMapLayer not found in room: " + name)
	if spawn_points == null:
		push_warning("EnemySpawnPoints not found in room: " + name)

func get_door_capabilities() -> Dictionary:
	"""Returns which doors this room template supports"""
	return {
		"north": can_have_north_door,
		"south": can_have_south_door,
		"east": can_have_east_door,
		"west": can_have_west_door
	}

#func activate_doors(required_doors: Dictionary) -> void:
	#"""Places door tiles at edges where connections exist"""
	#for direction in required_doors:
		#if required_doors[direction]:
			#var door_pos = DOOR_POSITIONS[direction]
			#walls_layer.set_cell(door_pos, 0, DOOR_TILE)  # 0 = source_id
			## Remove collision at door position
			#walls_layer.erase_cell(door_pos)

func get_enemy_spawn_positions() -> Array[Vector2]:
	var positions: Array[Vector2] = []
	
	if spawn_points == null:
		push_warning("No spawn points in room: " + name)
		return positions
	
	for child in spawn_points.get_children():
		if child is Marker2D:
			positions.append(child.global_position)
	
	return positions
