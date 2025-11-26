extends CharacterBody3D

@export var health: int = 3
@export var patrol_speed: float = 2.0

@onready var sprite: Sprite3D = $Sprite3D

func _ready():
	add_to_group("enemies")
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.transparent = true

func _physics_process(delta):
	velocity.y = -9.8 * delta
	move_and_slide()

func take_damage(amount: int):
	health -= amount
	if health <= 0:
		die()

func die():
	queue_free()
