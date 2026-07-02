extends CharacterBody2D

#ready var
@onready var sprite : Sprite2D = $Sprite
@onready var anim : AnimationPlayer = $AnimationPlayer


# export variables
@export var move_speed : float = 100
@export var acceleration : float = 50
@export var braking : float = 20
@export var gravity : float = 500
@export var jump_force : float = 200

# scene variables
var move_input : float


# control animations
func _manage_animation():
	if not is_on_floor():
		if velocity.y < 0:
			anim.play("jump_up")
		if velocity.y > 0:
			anim.play("jump_down")
	elif move_input != 0:
		anim.play("move")
	else:
		anim.play("idle")


# flip sprite
func _process(delta: float) -> void:
	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0
	_manage_animation()




func _physics_process(delta: float) -> void:
	#gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# get input
	move_input = Input.get_axis("move_left", "move_right")
	
	#movement
	# moving and accelerating
	if move_input != 0:
		velocity.x = lerp(
			velocity.x, 
			move_speed * move_input, 
			acceleration * delta
			)
	# stopping
	else:
		velocity.x = lerp(
			velocity.x, 
			0.0, 
			braking * delta
			)
	
	#jumping
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -jump_force
	
	#collision
	move_and_slide()
