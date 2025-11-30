extends Actor

const attack_scene = preload("res://Combat/Attacks/TestAttack.tscn")

func attack():
	var a : Actor = attack_scene.instantiate()
	a.initialize(self.container, self.actorTeam, self.size)
	a.position = self.position
	var x = randfn(0.0, 2.0)
	var z = randfn(0.0, 2.0)
	a.velocity = Vector3(x,0,z);

func hit(attacker: Actor):
	pass

func onSpawn() -> void:
	pass
	
func onDeath(attacker: Actor) -> void:
	pass
	
func onTick() -> void:
	pass

func _input(event: InputEvent) -> void:
	if event.is_action("Right Click"):
		attack()

func _ready() -> void:
	add_to_group("player")

func phys_handle_input_vec(input : Vector3) -> void:
	if input.length() > 0:
		$"Main Sprite".flip_h = input.x < 0	
