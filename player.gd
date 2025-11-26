extends CharacterBody2D

@export var speed: float = 60.0

func _ready():
	add_to_group("player")

func _physics_process(delta):
	var input_x = Input.get_axis("ui_left", "ui_right")
	var input_y = Input.get_axis("ui_up", "ui_down")
	var input_vector = Vector2(input_x, input_y)
	
	if input_vector.length() > 1.0:
		input_vector = input_vector.normalized()
	
	velocity = input_vector * speed
	move_and_slide()
