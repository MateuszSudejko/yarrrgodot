# camera_controller.gd
extends Camera2D

@export var transition_speed: float = 0.5  # Seconds to transition between rooms
@export var zoom_level: float = 10.0
@export var rotation_angle: float = -15.0

var current_room_center: Vector2
var is_transitioning: bool = false

func _ready():
	add_to_group("game_camera")
	zoom = Vector2(zoom_level, zoom_level)
	rotation_degrees = rotation_angle
	enabled = true
	position_smoothing_enabled = true
	position_smoothing_speed = 3.0

func lock_to_room(room_center: Vector2):
	"""Smoothly transition camera to room center"""
	if current_room_center == room_center:
		return  # Already in this room
	
	current_room_center = room_center
	is_transitioning = true
	
	# Create smooth transition tween
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "global_position", room_center, transition_speed)
	tween.finished.connect(func(): is_transitioning = false)
