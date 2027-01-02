extends CharacterBody2D

@onready var coyote_timer: Timer = $CoyoteTimer
@onready var attack_cooldown: Timer = $AttackCooldown
@onready var melee_hitbox: Area2D = $Melee_Hitbox
@onready var melee_shape: CollisionShape2D = $Melee_Hitbox/Melee_Shape
@onready var animation = $AnimatedSprite2D
@onready var punch_offset: float = abs(melee_hitbox.position.x)

const SPEED = 400.0
const ACClELERATION = 3500
const SLOW = 4500
const JUMP_VELOCITY = -800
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
var facing_direction: int = 1

func _physics_process(delta: float) -> void:
	#print("Jumped: ", jumped, " Hold Jump: ", hold_jump, " Hold Jump Buffer: ", hold_jump_BUFFER, "Is On Floor: ", is_on_floor())
	# Add the gravity.
	var direction := Input.get_axis("Left", "Right")
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		jumped = false
		isJumpedAnimationDelay = false

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor():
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
	
	if !coyote_timer.is_stopped() and Input.is_action_pressed("Jump"):
		hold_jump_BUFFER = false
		
	
	#Coyote Jump
	if !is_on_floor() and !jumped:
			coyote_timer.start()
			jumped = true

			
		
		
	if !coyote_timer.is_stopped() and Input.is_action_just_pressed("Jump"):
		velocity.y = JUMP_VELOCITY
		
	#Left and Right movement
	if Input.is_action_pressed("Left"):
		# if !jumped:
		# 	animation.play("run")
		 	
		if Input.is_action_just_pressed("Left"):
			move_left = true
			move_right = false
					
		if move_left:
			if attack_cooldown.is_stopped():
				animation.flip_h = true
			velocity.x = move_toward(velocity.x, -SPEED, ACClELERATION * delta)

	if Input.is_action_pressed("Right"):
		# if !jumped:
		# 	animation.play("run")
		if Input.is_action_just_pressed("Right"):
			move_left = false
			move_right = true
		if move_right:
			if attack_cooldown.is_stopped():
				animation.flip_h = false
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
		
	#How it knows which direction to punch i promise needs to be here
	if Input.is_action_pressed("Left"):
		facing_direction = sign(direction)
	if Input.is_action_pressed("Right"):
		facing_direction = sign(direction)

	if Input.is_action_pressed("Right") and Input.is_action_pressed("Left"):
		if move_right:
			facing_direction = sign(direction) + 1
		if move_left:
			facing_direction = sign(direction) - 1
		
	#Big animation player
	if attack_cooldown.is_stopped():
		if (velocity.y < 0 and !is_on_floor()):
			if !isJumpedAnimationDelay:
				animation.play("jump")
				isJumpedAnimationDelay = true
		if (is_on_floor() and !jumped and velocity.x != 0):
			animation.play("run")
		if (velocity.y == 0 and velocity.x == 0 and is_on_floor() and !jumped):
			animation.play("idle")
		melee_shape.disabled = true

	#Melee Attack mechanism
	if Input.is_action_pressed("Attack") and attack_cooldown.is_stopped():
		attack_cooldown.start()
		animation.play("atk")
		melee_hitbox.position.x = punch_offset * facing_direction
		melee_shape.disabled = false
		
		await get_tree().physics_frame
		await get_tree().physics_frame
		
		for body in melee_hitbox.get_overlapping_areas():
			if body.is_in_group("Enemy"):
				print("ow")
	#all knowing move function
	move_and_slide()
