class_name Player
extends CharacterBody2D

const SPEED = 400.0

@export_category("Jump")
var jump_power := -800.0
var jump_cancel_factor := 0.15
var base_gravity := Vector2.DOWN * 980 * 4
var gravity := base_gravity
var coyote_time := 0.1 # Hollow knight only gives 0.04 seconds according to a random reddit guy. Let's be nicer xD
var can_coyote_jump := false
var jump_bumper := false
var jump_bumper2 := false
var jump_bump_power := -300.0
var max_fall_speed := 1300.0
var jump_buffer := 0.1
var will_buffer_jump := false
var mid_jump := false

@export_category("Walljump")
var wall_stick_delay := 0.1
var is_sticking_to_wall := false
var max_wall_slide_speed := 500.0
var is_wall_sliding := false
var walljump_influence := Vector2.ZERO
var walljumping_dir := Vector2.ZERO
var walljumps_done_successively := 0
var wall_jump_lockout_dir := 0.0
@onready var wall_detector: WallDetector = $WallDetector

@export_category("State")
enum {IDLE, RUN, JUMP, FALL, WALLSLIDE, WALLJUMPING}
var state = IDLE
var facing_direction := Vector2.RIGHT
var facing_direction_compass := Vector2.RIGHT

@export_category("Overrides")
var knockback := Vector2.ZERO
var override_controls := false
var override_keep_gravity := false

# TIMERS
var time_airborn := 0.0
var jump_buffer_timer := 1.0 # Starts bigger so we don't buffer jump on loading the scene xD
var time_on_wall := 0.0


func _physics_process(delta: float) -> void:
	if Flags.mid_dialogue or SceneChanger.mid_transition or Cutscene.mid_cam_pan:
		return
	
	handle_jump(delta)
	handle_walljump(delta)
	increment_timers(delta)
	
	if !override_controls and !override_keep_gravity:
		var direction := Input.get_axis("left", "right")
		if direction == wall_jump_lockout_dir:
			direction = 0.0
		
		if direction < 0.0:
			facing_direction = Vector2.LEFT
		elif direction > 0.0:
			facing_direction = Vector2.RIGHT
		
		# For grappling purposes. 
		var up_down := Input.get_axis("up", "down")
		facing_direction_compass = facing_direction
		if up_down < 0.0:
			facing_direction_compass = Vector2.UP
		elif up_down > 0.0:
			facing_direction_compass = Vector2.DOWN
		
		if direction:
			velocity.x = direction * SPEED
			
			if is_on_floor():
				if !$SFX/Footsteps.playing:
					$SFX/Footsteps.pitch_scale = randf_range(1.0, 1.25)
					$SFX/Footsteps.play()
			else:
				$SFX/Footsteps.stop()
			
			
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if !$Abilities.using_an_ability:
		velocity += walljump_influence
		walljump_influence = walljump_influence.lerp(Vector2.ZERO, 15.0*delta)
		
		velocity += knockback
		knockback.x = move_toward(knockback.x, 0.0, SPEED)
		knockback.y = move_toward(knockback.y, 0.0, SPEED)
		knockback = knockback.move_toward(Vector2.ZERO, 70.0 * delta * 60.0)
	
	move_and_slide()


func handle_jump(delta : float):
	if override_controls:
		return
	# Add the gravity.
	if not is_on_floor():
		velocity += gravity * delta
	
	if override_keep_gravity:
		return
	
	if (Input.is_action_just_pressed("jump") or will_buffer_jump) and is_on_floor():
		jump()
		# TODO: State currently doesn't work/really do anything. Either fix for easier animation control or remove!
		mid_jump = true
	if Input.is_action_just_released("jump") and velocity.y <= 0.0:
		velocity.y *= jump_cancel_factor
	if time_airborn > 0.075 and velocity.y <= 100.0:
		gravity = base_gravity / 2.0
		#modulate = Color.RED
	elif Input.is_action_pressed("jump"):
		gravity = base_gravity * 0.75
		#modulate = Color.GREEN
	else:
		gravity = base_gravity * 1.25
		state = FALL
		#modulate = Color.PURPLE
	
	if velocity.y > max_fall_speed:
		velocity.y = max_fall_speed
	
	# For that buttery Hollow Knight-like ascension on our jumps...
	# TODO: replace this with an exported curve! sample it based on airborn timer.
	if jump_bumper and time_airborn > 0.1:
		jump_bumper = false
		velocity.y += jump_bump_power
	
	
	
	
	if jump_bumper2 and time_airborn > 0.2:
		jump_bumper2 = false
		velocity.y += jump_bump_power / 2
	
	
	if is_on_floor():
		jump_bumper = false
		jump_bumper2 = false
	
	if is_on_floor() or wall_detector.is_on_wall():
		can_coyote_jump = true
	if is_on_floor():
		mid_jump = false
	
	if time_airborn < coyote_time and can_coyote_jump:
		if Input.is_action_just_pressed("jump"):
			jump()



func jump():
	$SFX/Jump.play()
	velocity.y = jump_power
	can_coyote_jump = false
	jump_bumper = true
	mid_jump = true
	state = JUMP


func handle_walljump(_delta : float):
	if is_sticking_to_wall:
		velocity.y = 0.0
	
	if is_on_floor():
		walljumps_done_successively = 0
	
	var wallcheck := wall_detector.is_on_wall()
	
	if wallcheck and (Input.is_action_just_pressed("jump") or will_buffer_jump) and !is_on_floor():
		walljumps_done_successively += 1
		print(walljumps_done_successively)
		walljump_influence = (-wall_detector.wall_direction * 800)#+ (Vector2.DOWN * (jump_power))
		walljumping_dir = -wall_detector.wall_direction
		if !$Abilities.mid_wallclimb:
			jump()
			wall_jump_lockout_dir = wall_detector.wall_direction.x
			var _scale := 0.75 * (1.0 / walljumps_done_successively)
			velocity.y *= _scale
			jump_bump_power *= _scale
			await get_tree().create_timer(0.3).timeout
			jump_bump_power /= _scale
			wall_jump_lockout_dir = 0.0
		else:
			jump()
		will_buffer_jump = false
		jump_buffer_timer = jump_buffer + 1.0
		
	if wallcheck:
		is_wall_sliding = true
	else:
		is_wall_sliding = false
		
	if velocity.y > max_wall_slide_speed and wallcheck and !override_controls:
		velocity.y = max_wall_slide_speed


func increment_timers(delta : float):
	# Keep track of how long we've been airborn
	if !is_on_floor() and (!wall_detector.is_on_wall() or mid_jump):
		time_airborn += delta
	else:
		time_airborn = 0.0
	
	jump_buffer_timer += delta
	if Input.is_action_just_pressed("jump") and !is_on_floor():
		jump_buffer_timer = 0.0
	if jump_buffer_timer <= jump_buffer:
		will_buffer_jump = true
	else:
		will_buffer_jump = false
	
	
	if wall_detector.is_on_wall():
		if time_on_wall < wall_stick_delay and velocity.y >= 0.0:
			is_sticking_to_wall = true
		else:
			is_sticking_to_wall = false
		time_on_wall += delta
	else:
		time_on_wall = 0.0
		is_sticking_to_wall = false


func reset() -> void:
	# Cancel all abilities
	for ability in $Abilities.get_children():
		if ability.has_method("cancel"):
			ability.cancel()
	
	# Clear player state
	velocity = Vector2.ZERO
	mid_jump = false
	override_controls = false
	override_keep_gravity = false
	walljump_influence = Vector2.ZERO
	walljumping_dir = Vector2.ZERO
	walljumps_done_successively = 0
	time_airborn = 0.0
	can_coyote_jump = false
	will_buffer_jump = false
	jump_bumper = false
	jump_bumper2 = false
	state = IDLE
