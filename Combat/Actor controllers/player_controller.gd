class_name PlayerController extends ActorController

func physics_process(actor: Actor, delta: float) -> void:
	var should_attack = Input.is_action_just_pressed("Right Click")
	var input_x = Input.get_axis("Move Left", "Move Right")
	var input_z = Input.get_axis("Move Up", "Move Down")
	var input_vector = Vector3(input_x, 0, input_z)
	
	if input_vector.length() > 1.0:
		input_vector = input_vector.normalized()
	
	actor.velocity.x = input_vector.x * actor.currentStats.speed
	actor.velocity.z = input_vector.z * actor.currentStats.speed
	actor.velocity.y = -9.8 * delta
	
	
	
	actor.move_and_slide()
	actor.phys_handle_input_vec(input_vector)
