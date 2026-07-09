extends AnimatedSprite2D

@export var abilities : AbilityManager

@onready var player : Player = get_parent()
@onready var og_scale := self.scale
var has_jumped := false
var was_airborn := false
var motion_blur := Vector2(0.0, 0.0)
var squash := 0.4
var stretch := 1.6

@onready var land_poof: CPUParticles2D = $LandPoof

@export var poof : PackedScene

# TODO:
# FlutterJump, Dash, FrogGrapple, WallClimb. And then we're DONE!
# For ability animations... give this node a reference to Abilities.
# Then, just check it as if it were a state!

var started_wc_anim := false


func _physics_process(delta: float) -> void:
	if abilities.using_an_ability:
		if abilities.mid_flutter and !animation == "Flutter":
			scale = og_scale
			play("Flutter")
		if abilities.mid_dash and !animation == "Dash":
			play("Dash")
			flip_h = player.facing_direction == Vector2.LEFT
		if abilities.mid_grapple and !animation == "Grapple":
			scale = og_scale
			play("Grapple")
		if abilities.mid_wallclimb and animation != "StartWallclimb" and animation != "Wallclimb":
			scale = og_scale
			play("StartWallclimb")
			started_wc_anim = true
			flip_h = player.wall_detector.wall_direction == Vector2.LEFT
		return
	started_wc_anim = false
	
	
	
	
	if (Flags.actual_dialogue_on_screen or SceneChanger.state == SceneChanger.FADING_OUT) and animation != "Interact":
		play("Interact")
	if (!Flags.actual_dialogue_on_screen or SceneChanger.state == SceneChanger.FADING_BACK_IN) and animation == "Interact":
		play("StopInteract")
	
	if Flags.mid_dialogue or SceneChanger.mid_transition:
		scale = scale.lerp(og_scale, delta * 15.0)
		motion_blur = motion_blur.lerp(Vector2.ZERO, delta * 15.0)
		material.set_shader_parameter("dir", motion_blur)
		return
	
	if player.is_on_floor():
		has_jumped = false
		if player.facing_direction.x < 0.0 and !flip_h:
			play("Turn")
		elif player.facing_direction.x > 0.0 and flip_h:
			play("Turn")
		if animation != "Turn":
			if Input.get_axis("left", "right") == 0.0:
				play("Idle")
			else:
				play("Run")
		
		if was_airborn:
			pouf()
			# play "Land"
			scale = og_scale * Vector2(stretch, squash)
	elif player.wall_detector.is_on_wall():
		if Input.is_action_just_pressed("jump"):
			play("Jump")
			scale = og_scale * Vector2(squash, stretch)
	else:
		if player.state == player.JUMP and !has_jumped:
			play("Jump")
			land_poof.restart()
			scale = og_scale * Vector2(squash, stretch)
			motion_blur += Vector2(0.0, 0.025)
			has_jumped = true
		
		if animation == "Run" or player.velocity.y > 0.0:
			play("Fall")
		
		if player.facing_direction.x < 0.0 and !flip_h:
			play("Turn")
		elif player.facing_direction.x > 0.0 and flip_h:
			play("Turn")
	
	
	scale = scale.lerp(og_scale, delta * 15.0)
	motion_blur = motion_blur.lerp(Vector2.ZERO, delta * 15.0)
	material.set_shader_parameter("dir", motion_blur)
	
	was_airborn = !player.is_on_floor()





func _on_animation_finished() -> void:
	if animation == "Turn":
		if flip_h:
			flip_h = false
		else:
			flip_h = true
		if player.is_on_floor():
			play("Idle")
		else:
			play("Fall")
	if animation == "StopInteract":
		play("Idle")
	if animation == "StartWallclimb":
		play("Wallclimb")


func pouf():
	var puff = poof.instantiate()
	get_tree().root.add_child(puff)
	puff.global_position = self.global_position
