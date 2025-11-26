extends Area2D

func _ready():
	# Connect signals
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		# Tell camera to lock to this room's center
		var camera = get_tree().get_first_node_in_group("game_camera")
		if camera and camera.has_method("lock_to_room"):
			var room_center = get_parent().global_position + Vector2(56, 56)
			camera.lock_to_room(room_center)
		
		print("Player entered room at: ", get_parent().global_position)
