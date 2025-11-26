extends CharacterBody3D

@export var speed: float = 1

@onready var sprite: Sprite3D = $Sprite3D

func _ready():
	add_to_group("player")
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.transparent = true

func _physics_process(delta):
	var input_x = Input.get_axis("ui_left", "ui_right")
	var input_z = Input.get_axis("ui_up", "ui_down")
	var input_vector = Vector3(input_x, 0, input_z)
	
	if input_vector.length() > 1.0:
		input_vector = input_vector.normalized()
	
	velocity.x = input_vector.x * speed
	velocity.z = input_vector.z * speed
	velocity.y = -9.8 * delta
	
	move_and_slide()
	
	if input_vector.length() > 0:
		sprite.flip_h = input_vector.x < 0
