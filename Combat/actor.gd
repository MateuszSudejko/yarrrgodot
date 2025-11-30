@abstract
class_name Actor extends CharacterBody3D

@abstract
func phys_handle_input_vec(input : Vector3) -> void

enum Team { # exists to remove friendly fire
	PLAYER, # Player and allies
	ENEMY, # Hostiles
	NEUTRAL, # neutral parties
}

func initialize(container_: Node, team_: Team, size_: float = 1.0) -> Actor:
	self.container = container_
	assert(self.container != null)
	self.size = size_
	self.actorTeam = team_
	self.currentStats = self.baseStats.clone()
	assert(self.currentStats != null)
	self.container.add_child(self)
	self.onSpawn()
	return self
	
func spawn(spawner_: Actor, team_: Team, size_: float = 1.0) -> Actor:
	self.spawner = spawner_
	return self.initialize(self.spawner.container, team_, size_)

func _init() -> void:
	pass

func _ready() -> void:
	assert(container != null)
	assert(actor_controller != null)
	assert(baseStats != null)
	assert(currentStats != null)

func _physics_process(delta: float) -> void:
	actor_controller.physics_process(self, delta)

@abstract func attack() -> void
@abstract func hit(attacker: Actor) -> void
@abstract func onSpawn() -> void
@abstract func onDeath(attacker: Actor) -> void
@abstract func onTick() -> void
	
func die(attacker: Actor) -> void:
	self.onDeath(attacker)
	self.queue_free()

var container : Node
var spawner : Actor

var size : float = 1.0

@export var actor_controller : ActorController 
@export var baseStats : ActorData
#@export var isAttack : bool
@export var isIndiscriminate : bool

var actorTeam : Team
var currentStats : ActorData
var invuln : float = 0.0
