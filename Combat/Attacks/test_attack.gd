extends Actor

func hit(attacker: Actor): 
	pass

func onSpawn() -> void:
	pass

func onDeath(attacker: Actor) -> void:
	pass

func onTick() -> void:
	pass

func attack() -> void:
	pass
	
func phys_handle_input_vec(_input : Vector3) -> void:
	pass

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
