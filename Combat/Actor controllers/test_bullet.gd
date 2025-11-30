class_name TestBulletController extends ActorController


func physics_process(actor: Actor, _delta: float) -> void:
	actor.move_and_slide()
	for i in actor.get_slide_collision_count():
		var collision := actor.get_slide_collision(i)
		var body := collision.get_collider()
		if body.is_class("GridMap"):
			actor.queue_free()
		print("bullet hit: ", body.name)
	
