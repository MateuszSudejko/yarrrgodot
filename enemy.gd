extends CharacterBody2D

@export var health: int = 3
@export var patrol_speed: float = 100.0

func _ready():
	# Add to group for easy querying
	add_to_group("enemies")

func take_damage(amount: int):
	health -= amount
	if health <= 0:
		die()

func die():
	queue_free()  # Remove from scene

# For now, enemies just stand still
# You can add patrol logic later
func _physics_process(delta):
	pass  # Add AI movement here later
