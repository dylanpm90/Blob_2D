extends CharacterBody2D

#ready var
@onready var sprite : Sprite2D = $Sprite
@onready var anim : AnimationPlayer = $AnimationPlayer


# export variables
@export var max_speed : float = 500
@export var acceleration : float = 275
@export var braking : float = 1000
@export var gravity : float = 500
@export var dash : float = 1000
@export var jump_force : float = 200

# scene variables
var direction : float
var dashed : bool = false
var camera_limit : float = 80
var camera_speed : float = 50
var camera_zoomed_out : float = 2.75
var camera_zoomed_in : float = 5
var camera_zoom_speed : float = 4
var anim_speed_scale_base : float = 1
var anim_speed_scale_medium : float = 3
var anim_speed_scale_fast : float = 5
var facing : int = -1

# control animations
func _manage_animation():
	if not is_on_floor():
		if velocity.y < 0:
			anim.play("jump_up")
		if velocity.y > 0:
			anim.play("jump_down")
	elif direction != 0:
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
	direction = Input.get_axis("move_left", "move_right")
	
	#movement
	# moving and accelerating
	if direction != 0:
		velocity.x = move_toward(
			velocity.x, 
			max_speed * direction, 
			acceleration * delta
			)
		if sign(direction) != sign(velocity.x):
			velocity.x = move_toward(
			velocity.x, 
			0, 
			braking * delta
			)
	
	elif dashed:
		dashed = false
	# stopping
	else:
		velocity.x = move_toward(
			velocity.x, 
			0.0, 
			braking * delta
			)
	
	# camera offset
	
	if sprite.flip_h:
		facing = -1
	else:
		facing = 1
	
	if abs(velocity.x) == max_speed and is_on_floor():
		$Camera2D.offset.x = move_toward(
			$Camera2D.offset.x, 
			sign(direction) * camera_limit, 
			delta * camera_speed * .75
			)
		$Camera2D.zoom = Vector2(
			move_toward($Camera2D.zoom.x, camera_zoomed_out, delta * camera_zoom_speed * 0.75), 
			move_toward($Camera2D.zoom.y, camera_zoomed_out, delta * camera_zoom_speed * 0.75)
			)
		$AnimationPlayer.speed_scale = anim_speed_scale_fast
		
	elif abs(velocity.x) > max_speed * 0.25:
		$Camera2D.offset.x = move_toward(
			$Camera2D.offset.x, 
			sign(direction) * camera_limit / 2, 
			delta * camera_speed
			)
		$AnimationPlayer.speed_scale = anim_speed_scale_medium
	else:
		$Camera2D.offset.x = move_toward(
			$Camera2D.offset.x, 
			 0 + facing * camera_limit / 6, 
			delta * camera_speed * 3
			)
		$Camera2D.zoom = Vector2(
			move_toward($Camera2D.zoom.x, camera_zoomed_in, delta * camera_zoom_speed), 
			move_toward($Camera2D.zoom.y, camera_zoomed_in, delta * camera_zoom_speed)
			)
		$AnimationPlayer.speed_scale = anim_speed_scale_base
	
	#jumping
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -jump_force
	
	#collision
	move_and_slide()
