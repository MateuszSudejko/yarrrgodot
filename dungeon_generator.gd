extends Node
class_name DungeonGenerator

## Configuration
@export var num_rooms: int = 10
@export var rooms_container: Node2D
@export var entities_container: Node2D
@export var tile_size: int = 16
@export var room_size_tiles: int = 7

## Room template paths (load your room scenes)
var room_templates: Array[PackedScene] = []
var special_rooms: Dictionary = {
	"start": preload("res://TileMaps/rooms2d/room_normal_02.tscn"),
	"boss": preload("res://TileMaps/rooms2d/room_normal_04.tscn")
}

## Generation data structures
var dungeon_grid: Dictionary = {}  # Vector2i -> RoomData
var placed_rooms: Array[Vector2i] = []

class RoomData:
	var grid_pos: Vector2i
	var doors: Dictionary  # {"north": bool, "south": bool, ...}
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
	"""Load all room variant scenes from res://TileMaps/"""
	var dir = DirAccess.open("res://TileMaps/")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tscn") and file_name.begins_with("room_normal"):
				room_templates.append(load("res://TileMaps/" + file_name))
			file_name = dir.get_next()
		dir.list_dir_end()

func generate_dungeon():
	"""Phase 1: Generate grid positions and door configurations"""
	# Start room at (0, 0)
	var start_doors = {"north": false, "south": false, "east": false, "west": false}
	var start_room = RoomData.new(Vector2i.ZERO, start_doors, special_rooms["start"], "start")
	dungeon_grid[Vector2i.ZERO] = start_room
	placed_rooms.append(Vector2i.ZERO)
	
	# Generate remaining rooms
	for i in range(num_rooms - 1):
		if not try_place_room():
			print("Could not place room ", i, " - stopping generation")
			break
	
	# Assign boss room to furthest room from start
	assign_boss_room()

func try_place_room() -> bool:
	"""Attempts to place a new room adjacent to an existing room"""
	# Shuffle placed rooms for randomness
	var shuffled_rooms = placed_rooms.duplicate()
	shuffled_rooms.shuffle()
	
	for room_pos in shuffled_rooms:
		var room_data = dungeon_grid[room_pos]
		
		# Try each direction
		var directions = ["north", "south", "east", "west"]
		directions.shuffle()
		
		for direction in directions:
			# Skip if this direction already has a connection
			if room_data.doors[direction]:
				continue
			
			var new_pos = get_adjacent_position(room_pos, direction)
			
			# Don't place rooms below starting room (y < 0)
			if new_pos.y > 0:
				continue
			
			# Check if position is already occupied
			if dungeon_grid.has(new_pos):
				continue
			
			# Valid placement found!
			var opposite_dir = get_opposite_direction(direction)
			
			# Create new room with required door
			var new_doors = {
				"north": false,
				"south": false,
				"east": false,
				"west": false
			}
			new_doors[opposite_dir] = true
			
			# Select matching room template
			var selected_template = select_room_template(new_doors)
			var new_room = RoomData.new(new_pos, new_doors, selected_template)
			
			# Update existing room to connect
			room_data.doors[direction] = true
			
			# Add new room to grid
			dungeon_grid[new_pos] = new_room
			placed_rooms.append(new_pos)
			
			return true
	
	return false  # No valid placement found

func get_adjacent_position(pos: Vector2i, direction: String) -> Vector2i:
	"""Returns grid position in given direction"""
	match direction:
		"north": return pos + Vector2i(0, -1)
		"south": return pos + Vector2i(0, 1)
		"east": return pos + Vector2i(1, 0)
		"west": return pos + Vector2i(-1, 0)
	return pos

func get_opposite_direction(direction: String) -> String:
	"""Returns opposite door direction"""
	match direction:
		"north": return "south"
		"south": return "north"
		"east": return "west"
		"west": return "east"
	return ""

func select_room_template(required_doors: Dictionary) -> PackedScene:
	"""Phase 2: Finds room template matching door requirements"""
	var valid_templates: Array[PackedScene] = []
	
	for template in room_templates:
		var test_room = template.instantiate() as Room
		var capabilities = test_room.get_door_capabilities()
		
		# Check if template can support required doors
		var is_valid = true
		for direction in required_doors:
			if required_doors[direction] and not capabilities[direction]:
				is_valid = false
				break
		
		if is_valid:
			valid_templates.append(template)
		
		test_room.queue_free()
	
	# Return random valid template or fallback
	if valid_templates.size() > 0:
		return valid_templates[randi() % valid_templates.size()]
	else:
		return room_templates[0]  # Fallback

func assign_boss_room():
	"""Assigns boss room to furthest room from start"""
	var max_distance = 0
	var boss_pos = Vector2i.ZERO
	
	for pos in placed_rooms:
		var distance = abs(pos.x) + abs(pos.y)  # Manhattan distance
		if distance > max_distance:
			max_distance = distance
			boss_pos = pos
	
	# Replace with boss room
	dungeon_grid[boss_pos].room_scene = special_rooms["boss"]
	dungeon_grid[boss_pos].room_type = "boss"

func spawn_rooms():
	"""Phase 3: Instantiates room scenes at world positions"""
	for grid_pos in dungeon_grid:
		var room_data = dungeon_grid[grid_pos]
		var room_instance = room_data.room_scene.instantiate() as Room
		
		# Calculate world position
		var world_pos = grid_to_world(grid_pos)
		room_instance.position = world_pos
		
		# Activate doors
		#room_instance.activate_doors(room_data.doors)
		
		rooms_container.add_child(room_instance)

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
			print("  Old doors: ", room_data.doors)
			print("  New doors: ", valid_doors)
			room_data.doors = valid_doors
			var new_template = select_room_template(valid_doors)
			room_data.room_scene = new_template

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	"""Converts grid coordinates to world pixel coordinates"""
	var room_size_pixels = room_size_tiles * tile_size
	return Vector2(grid_pos.x * room_size_pixels, grid_pos.y * room_size_pixels)

func get_start_room_world_pos() -> Vector2:
	"""Returns center of starting room for player spawn"""
	var room_size_pixels = room_size_tiles * tile_size
	return Vector2(room_size_pixels / 2.0, room_size_pixels / 2.0)

func spawn_player():
	if not entities_container:
		push_error("EntitiesContainer not assigned in DungeonGenerator!")
		return
	
	var player_scene = preload("res://player.tscn")
	var player = player_scene.instantiate()
	player.position = get_start_room_world_pos()
	entities_container.add_child(player)
	
	print("Player spawned at: ", player.position)
	
	await get_tree().process_frame
	var camera = get_tree().get_first_node_in_group("game_camera")
	if camera:
		camera.lock_to_room(player.global_position)
		
	return player


func calculate_dungeon_bounds() -> Dictionary:
	"""Calculates min/max world coordinates of generated dungeon"""
	var room_size_pixels = room_size_tiles * tile_size
	
	var min_grid = Vector2i(0, 0)
	var max_grid = Vector2i(0, 0)
	
	for grid_pos in dungeon_grid:
		min_grid.x = min(min_grid.x, grid_pos.x)
		min_grid.y = min(min_grid.y, grid_pos.y)
		max_grid.x = max(max_grid.x, grid_pos.x)
		max_grid.y = max(max_grid.y, grid_pos.y)
	
	return {
		"min_x": min_grid.x * room_size_pixels,
		"max_x": (max_grid.x + 1) * room_size_pixels,
		"min_y": min_grid.y * room_size_pixels,
		"max_y": (max_grid.y + 1) * room_size_pixels
	}

func spawn_enemies():
	print("=== Starting enemy spawn ===")
	var enemy_scene = preload("res://enemy.tscn")
	print("Enemy scene loaded: ", enemy_scene != null)
	
	var spawned_count = 0
	
	for grid_pos in dungeon_grid:
		var room_data = dungeon_grid[grid_pos]
	
		# Skip start room
		if room_data.room_type == "start":
			print("Skipping start room at: ", grid_pos)
			continue
	
		# Get room instance
		var room_instance = get_room_instance_at(grid_pos)
		if room_instance:
			print("Processing room at: ", grid_pos)
			var spawn_positions = room_instance.get_enemy_spawn_positions()
			print("  Spawn positions found: ", spawn_positions.size())
		
			for spawn_pos in spawn_positions:
				var enemy = enemy_scene.instantiate()
				enemy.global_position = spawn_pos
				entities_container.add_child(enemy)
				spawned_count += 1
				print("  Enemy spawned at: ", spawn_pos)
		else:
			print("WARNING: Could not find room instance at: ", grid_pos)
	
	print("=== Total enemies spawned: ", spawned_count, " ===")

func get_room_instance_at(grid_pos: Vector2i) -> Room:
	"""Finds instantiated room node at grid position"""
	for child in rooms_container.get_children():
		if child is Room:
			var room_grid_pos = world_to_grid(child.position)
			if room_grid_pos == grid_pos:
				return child
	return null

func world_to_grid(world_pos: Vector2) -> Vector2i:
	"""Converts world position back to grid coordinates"""
	var room_size_pixels = room_size_tiles * tile_size
	return Vector2i(
		int(world_pos.x / room_size_pixels),
		int(world_pos.y / room_size_pixels)
	)
