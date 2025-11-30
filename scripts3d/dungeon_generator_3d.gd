extends Node
class_name DungeonGenerator3D

## Configuration
@export var num_rooms: int = 10
@export var rooms_container: Node3D
@export var entities_container: Node3D
@export var tile_size: float = 0.16
@export var room_size_tiles: int = 7

## Room template paths (load your room scenes)
var room_templates: Array[PackedScene] = []
var special_rooms: Dictionary = {
	"start": preload("res://TileMaps/rooms3d/room_normal02_3d.tscn"),
	"boss": preload("res://TileMaps/rooms3d/room_normal04_3d.tscn")
}

## Generation data structures
var dungeon_grid: Dictionary = {}
var placed_rooms: Array[Vector2i] = []

class RoomData:
	var grid_pos: Vector2i
	var doors: Dictionary
	var room_scene: PackedScene
	var room_type: String
	
	func _init(pos: Vector2i, door_config: Dictionary, scene: PackedScene, type: String = "normal"):
		grid_pos = pos
		doors = door_config
		room_scene = scene
		room_type = type

func _ready():
	load_room_templates()
	generate_dungeon()
	validate_and_fix_doors()
	spawn_rooms()
	spawn_player()
	await get_tree().process_frame
	spawn_enemies()

func load_room_templates():
	var dir = DirAccess.open("res://TileMaps/rooms3d/")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tscn") and file_name.begins_with("room_normal"):
				room_templates.append(load("res://TileMaps/rooms3d/" + file_name))
			file_name = dir.get_next()
		dir.list_dir_end()
	
	if room_templates.is_empty():
		push_error("No room templates found in res://TileMaps/rooms3d/")

func generate_dungeon():
	var start_doors = {"north": false, "south": false, "east": false, "west": false}
	var start_room = RoomData.new(Vector2i.ZERO, start_doors, special_rooms["start"], "start")
	dungeon_grid[Vector2i.ZERO] = start_room
	placed_rooms.append(Vector2i.ZERO)
	
	for i in range(num_rooms - 1):
		if not try_place_room():
			print("Could not place room ", i, " - stopping generation")
			break
	
	assign_boss_room()

func validate_and_fix_doors():
	for grid_pos in dungeon_grid:
		var room_data = dungeon_grid[grid_pos]
		var valid_doors = {
			"north": false,
			"south": false,
			"east": false,
			"west": false
		}
		
		for direction in ["north", "south", "east", "west"]:
			var adjacent_pos = get_adjacent_position(grid_pos, direction)
			if dungeon_grid.has(adjacent_pos):
				valid_doors[direction] = true
		
		if valid_doors != room_data.doors:
			print("Fixing doors for room at: ", grid_pos)
			room_data.doors = valid_doors
			var new_template = select_room_template(valid_doors)
			room_data.room_scene = new_template

func try_place_room() -> bool:
	var shuffled_rooms = placed_rooms.duplicate()
	shuffled_rooms.shuffle()
	
	for room_pos in shuffled_rooms:
		var room_data = dungeon_grid[room_pos]
		var directions = ["north", "south", "east", "west"]
		directions.shuffle()
		
		for direction in directions:
			if room_data.doors[direction]:
				continue
			
			var new_pos = get_adjacent_position(room_pos, direction)
			
			if new_pos.y > 0:
				continue
			
			if dungeon_grid.has(new_pos):
				continue
			
			var opposite_dir = get_opposite_direction(direction)
			var new_doors = {
				"north": false,
				"south": false,
				"east": false,
				"west": false
			}
			new_doors[opposite_dir] = true
			
			var selected_template = select_room_template(new_doors)
			var new_room = RoomData.new(new_pos, new_doors, selected_template)
			room_data.doors[direction] = true
			dungeon_grid[new_pos] = new_room
			placed_rooms.append(new_pos)
			
			return true
	
	return false

func get_adjacent_position(pos: Vector2i, direction: String) -> Vector2i:
	match direction:
		"north": return pos + Vector2i(0, -1)
		"south": return pos + Vector2i(0, 1)
		"east": return pos + Vector2i(1, 0)
		"west": return pos + Vector2i(-1, 0)
	return pos

func get_opposite_direction(direction: String) -> String:
	match direction:
		"north": return "south"
		"south": return "north"
		"east": return "west"
		"west": return "east"
	return ""

func select_room_template(required_doors: Dictionary) -> PackedScene:
	var valid_templates: Array[PackedScene] = []
	
	for template in room_templates:
		var test_room = template.instantiate()
		if test_room.has_method("get_door_capabilities"):
			var capabilities = test_room.get_door_capabilities()
			var is_valid = true
			
			for direction in required_doors:
				if required_doors[direction] and not capabilities[direction]:
					is_valid = false
					break
			
			if is_valid:
				valid_templates.append(template)
		
		test_room.queue_free()
	
	if valid_templates.size() > 0:
		return valid_templates[randi() % valid_templates.size()]
	else:
		return room_templates[0] if room_templates.size() > 0 else special_rooms["start"]

func assign_boss_room():
	var max_distance = 0
	var boss_pos = Vector2i.ZERO
	
	for pos in placed_rooms:
		var distance = abs(pos.x) + abs(pos.y)
		if distance > max_distance:
			max_distance = distance
			boss_pos = pos
	
	dungeon_grid[boss_pos].room_scene = special_rooms["boss"]
	dungeon_grid[boss_pos].room_type = "boss"

func spawn_rooms():
	for grid_pos in dungeon_grid:
		var room_data = dungeon_grid[grid_pos]
		var room_instance = room_data.room_scene.instantiate()
		
		var world_pos = grid_to_world(grid_pos)
		room_instance.position = world_pos
		
		rooms_container.add_child(room_instance)

func grid_to_world(grid_pos: Vector2i) -> Vector3:
	var room_size_units = room_size_tiles * tile_size
	return Vector3(grid_pos.x * room_size_units, 0, grid_pos.y * room_size_units)

func get_start_room_world_pos() -> Vector3:
	var room_size_units = room_size_tiles * tile_size
	return Vector3(room_size_units / 2.0, 0.5, room_size_units / 2.0)

func spawn_player():
	if not entities_container:
		push_error("EntitiesContainer not assigned in DungeonGenerator3D!")
		return
	
	#var player_scene = preload("res://player_3d.tscn")
	var player_scene = preload("res://Combat/PlayerCharacters/TestPlayer.tscn")
	var player : Actor = player_scene.instantiate()
	player.position = get_start_room_world_pos()
	player.initialize(entities_container, Actor.Team.PLAYER, 1.0)
	#entities_container.add_child(player)
	
	var camera = get_tree().get_first_node_in_group("game_camera")
	if camera and camera.has_method("set_target"):
		camera.set_target(player)
	
	print("Player spawned at: ", player.position)
	return player

func spawn_enemies():
	if not entities_container:
		push_error("EntitiesContainer not assigned!")
		return
	
	print("Starting enemy spawn")
	var enemy_scene = preload("res://enemy_3d.tscn")
	var spawned_count = 0
	
	for grid_pos in dungeon_grid:
		var room_data = dungeon_grid[grid_pos]
		
		if room_data.room_type == "start":
			continue
		
		var room_instance = get_room_instance_at(grid_pos)
		if room_instance and room_instance.has_method("get_enemy_spawn_positions"):
			var spawn_positions = room_instance.get_enemy_spawn_positions()
			
			for spawn_pos in spawn_positions:
				var enemy = enemy_scene.instantiate()
				enemy.global_position = spawn_pos
				entities_container.add_child(enemy)
				spawned_count += 1
	
	print("Total enemies spawned: ", spawned_count)

func get_room_instance_at(grid_pos: Vector2i) -> Node3D:
	for child in rooms_container.get_children():
		var room_grid_pos = world_to_grid(child.position)
		if room_grid_pos == grid_pos:
			return child
	return null

func world_to_grid(world_pos: Vector3) -> Vector2i:
	var room_size_units = room_size_tiles * tile_size
	return Vector2i(
		int(round(world_pos.x / room_size_units)),
		int(round(world_pos.z / room_size_units))
	)
