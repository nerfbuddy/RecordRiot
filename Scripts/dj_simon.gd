class_name Dj_simon

extends CharacterBody2D


@onready var coyote_timer: Timer = $CoyoteTimer

@onready var animation = $AnimatedSprite2D

const SPEED = 400.0
const ACClELERATION = 3500
const SLOW = 4500
const JUMP_VELOCITY = -625.0
const JUMP_FALL_LIGHT = 105
const JUMP_FALL_MIDDLE = 200
const JUMP_FALL_HEAVY = 285
var hold_jump = false
var hold_jump_BUFFER = false
var move_left = false
var move_right = false
var swap_direction_left = false
var swap_direction_right = false
var jumped = false
var isJumpedAnimationDelay = false

var _path_find_2d: TileMapLayerPathFind
var _path: Array[TileMapLayerPathFind.PointInfo] = []
var _target: TileMapLayerPathFind.PointInfo = null
var _prev_target: TileMapLayerPathFind.PointInfo = null

func _ready() -> void:
	# Called when the node is added to the scene for the first time.
	# Initialization here
	_path_find_2d = get_tree().get_first_node_in_group("TileMapLayerPath") as TileMapLayerPathFind

func _physics_process(delta: float) -> void:
	#print("Jumped: ", jumped, " Hold Jump: ", hold_jump, " Hold Jump Buffer: ", hold_jump_BUFFER, "Is On Floor: ", is_on_floor())
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		jumped = false
		isJumpedAnimationDelay = false

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		
		hold_jump = true
		velocity.y = JUMP_VELOCITY
		jumped = true
	#Variable Jump Height
	if Input.is_action_just_released("Jump"):
		if hold_jump:
			hold_jump = false
			hold_jump_BUFFER = true
		if velocity.y <= -425:
			velocity.y = move_toward(velocity.y, 0, JUMP_FALL_HEAVY)
			#print("low")
		elif velocity.y <= -300 and velocity.y > -425:
			velocity.y = move_toward(velocity.y, 0, JUMP_FALL_MIDDLE)
			#print("mid")
		elif velocity.y <= -100 and velocity.y > -300:
			velocity.y = move_toward(velocity.y, 0, JUMP_FALL_LIGHT)

	#Buffer jump mechanism
	if hold_jump_BUFFER:
		if Input.is_action_pressed("Jump"):
			if is_on_floor():
				hold_jump_BUFFER = false
				hold_jump = true
				jumped = true
				velocity.y = JUMP_VELOCITY

	#Fall and move speed limiter
	if velocity.y > 900:
		velocity.y = 900
		
	#Start hold check sequence for buffer & start animation for jump
	if Input.is_action_just_pressed("Jump"):
		hold_jump = true
	
	
	#Coyote Jump
	if !is_on_floor() and !jumped and coyote_timer.is_stopped():
		coyote_timer.start()
		jumped = true
		
	if !coyote_timer.is_stopped() and Input.is_action_just_pressed("Jump"):
		velocity.y = JUMP_VELOCITY
	#Left and Right movement
	if Input.is_action_pressed("Left"):
		# if !jumped:
		# 	animation.play("run")
		# 	animation.flip_h = true
		if Input.is_action_just_pressed("Left"):
			move_left = true
			move_right = false
					
		if move_left:
			velocity.x = move_toward(velocity.x, -SPEED, ACClELERATION * delta)

	if Input.is_action_pressed("Right"):
		# if !jumped:
		# 	animation.play("run")
		# 	animation.flip_h = false
		if Input.is_action_just_pressed("Right"):
			move_left = false
			move_right = true
		if move_right:
			velocity.x = move_toward(velocity.x, SPEED, ACClELERATION * delta)
			
	#Swaps movement to whatever the last direction pressed was
	if Input.is_action_just_released("Right"):
		swap_direction_left = true
		swap_direction_right = false
		if swap_direction_left:
			if Input.is_action_pressed("Left") and !Input.is_action_pressed("Right"):
				move_left = true
				move_right = false

			if move_left:
				velocity.x = move_toward(velocity.x, -SPEED, ACClELERATION * delta)
							
	if Input.is_action_just_released("Left"):
		
		swap_direction_left = false
		swap_direction_right = true
		if swap_direction_right:
			if Input.is_action_pressed("Right") and !Input.is_action_pressed("Left"):
				move_left = false
				move_right = true

				if move_right:
					velocity.x = move_toward(velocity.x, SPEED, ACClELERATION * delta)	
					
	#Slow down if not moving
	if !Input.is_action_pressed("Left") and !Input.is_action_pressed("Right"):
		velocity.x = move_toward(velocity.x, 0, SLOW * delta)
		# if is_on_floor():
		# 	animation.play("idle")
		# 	animation.flip_h = false
		

	if (velocity.y < 0 and !is_on_floor()):
		if !isJumpedAnimationDelay:
			animation.play("jump")
			isJumpedAnimationDelay = true
	if (is_on_floor() and !jumped and velocity.x != 0):
		animation.play("run")
	if (velocity.y == 0 and velocity.x == 0 and is_on_floor() and !jumped):
		animation.play("idle")
		animation.flip_h = false
	if (velocity.x > 0):
		animation.flip_h = false
	if (velocity.x < 0):
		animation.flip_h = true

		
	

	move_and_slide()
