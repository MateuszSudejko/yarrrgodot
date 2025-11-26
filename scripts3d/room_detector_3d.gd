extends Area3D

func _ready():
	body_entered.connect(_on_body_entered)
	
	collision_layer = 8
	collision_mask = 1

func _on_body_entered(body: Node3D):
	if body.is_in_group("player"):
		var camera = get_tree().get_first_node_in_group("game_camera")
		if camera and camera.has_method("lock_to_room"):
			var room_center = get_parent().global_position
			room_center.y = 0.5
			camera.lock_to_room(room_center)
		
		print("Player entered room at: ", get_parent().global_position)
