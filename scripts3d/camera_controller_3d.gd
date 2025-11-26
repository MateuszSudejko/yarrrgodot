@tool
extends Camera3D

@export var camera_angle_degrees: float = -30.0
@export var camera_height: float = 0.5
@export var camera_distance: float = 0.8
@export var zoom_size: float = 1
@export var transition_speed: float = 0.5
@export var enable_room_lock: bool = true
@export var room_size: float = 1.12

var target: Node3D = null
var current_room_center: Vector3
var is_transitioning: bool = false

func _ready():
	add_to_group("game_camera")
	projection = Camera3D.PROJECTION_PERSPECTIVE
	size = zoom_size
	rotation_degrees.x = camera_angle_degrees

func set_target(new_target: Node3D):
	target = new_target
	if target and enable_room_lock:
		lock_to_room(target.global_position)

func _process(delta):
	if not target or enable_room_lock or is_transitioning:
		return
	
	var target_pos = target.global_position
	var desired_pos = calculate_camera_position(target_pos)
	global_position = global_position.lerp(desired_pos, transition_speed * delta)

func calculate_camera_position(target_pos: Vector3) -> Vector3:
	return Vector3(
		target_pos.x + room_size / 2,
		target_pos.y + camera_height,
		target_pos.z + room_size / 2 + camera_distance
	)

func lock_to_room(room_center: Vector3):
	var room_center_2d = Vector3(room_center.x, 0, room_center.z)
	
	if current_room_center == room_center_2d and not is_transitioning:
		return
	
	current_room_center = room_center_2d
	is_transitioning = true
	
	var camera_target_pos = calculate_camera_position(room_center_2d)
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "global_position", camera_target_pos, 0.5)
	tween.finished.connect(func(): is_transitioning = false)
	
	print("Camera locked to room at: ", room_center_2d)
