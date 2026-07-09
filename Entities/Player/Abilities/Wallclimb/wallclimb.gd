extends Node2D

@export var sprite : AnimatedSprite2D

@onready var abilities : AbilityManager = get_parent()
@onready var player : Player = get_parent().get_parent()

var climb_speed := 450.0

var wall_contact_grace := 0.0
var wall_grace_time := 0.1

#TODO: What's the catch? What if our buddy has a stamina gauge?
# Flutter jumping and hanging onto walls both deplete our stamina.
# So, you have to make sure you don't use too much when chaining together!

# CONCEPT: wallcling button and grapple button are the same.

func _physics_process(delta: float) -> void:
	if not abilities.WALLCLIMB_UNLOCKED or Flags.mid_dialogue or SceneChanger.mid_transition:
		return
	
	if !abilities.mid_flutter and !abilities.mid_dash and !abilities.mid_grapple and (player.wall_detector.is_on_wall() or player.is_wall_sliding):
		
		
		#var input := Input.get_axis("up", "down")
		if Input.is_action_pressed("up"):
			abilities.mid_wallclimb = true
			player.override_controls = true
			
			player.velocity.y = -climb_speed
			player.velocity.x = player.wall_detector.wall_direction.x * 60.0
			var lr := Input.get_axis("left", "right")
			if lr == -player.wall_detector.wall_direction.x or Input.is_action_just_pressed("jump"):
				abilities.mid_wallclimb = false
				player.override_controls = false
				
				player.walljump_influence = (-player.wall_detector.wall_direction * 400)#+ (Vector2.DOWN * (jump_power))
				
				player.walljumping_dir = -player.wall_detector.wall_direction
				player.jump()
	
	if abilities.mid_wallclimb:
		if !player.is_on_wall() or !Input.is_action_pressed("up"):
			wall_contact_grace += delta
			if wall_contact_grace >= wall_grace_time:
				abilities.mid_wallclimb = false
				player.override_controls = false
		else:
			wall_contact_grace = 0.0
	
	#if abilities.mid_wallclimb and (!player.is_on_wall() or !Input.is_action_pressed("up")):
	#	abilities.mid_wallclimb = false
	#	player.override_controls = false
