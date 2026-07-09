extends Node2D

@export var sprite : AnimatedSprite2D
@onready var player : Player = get_parent().get_parent()
@onready var abilities: AbilityManager = get_parent()
@onready var afterimages: CPUParticles2D = $Afterimages
@onready var dash_poof: CPUParticles2D = $DashPoof
var flipped_afterimages := false
var dash_speed := 1600.0
var dash_duration := 0.25
var can_dash := true
var dash_buffer := 0.2
var dash_buffer_timer := 1.0
var will_buffer_dash := false

# TODO: If on wall, dash away from it. player.wall_detector.is_on_wall() / wall_dir
# Particle trail. Can I get the current sprite and make it our particle
# texture? Then put a whitify shader on it?

func _physics_process(_delta: float) -> void:
	if not abilities.DASH_UNLOCKED or Flags.mid_dialogue or SceneChanger.mid_transition:
		return
	
	dash_buffer_timer += _delta
	
	if (player.is_on_floor() or player.is_on_wall()) and !abilities.mid_dash:
		can_dash = true
	
	if Input.is_action_just_pressed("dash"):
		dash_buffer_timer = 0.0
	
	if dash_buffer_timer < dash_buffer:
		will_buffer_dash = true
	else:
		will_buffer_dash = false
	
	if (Input.is_action_just_pressed("dash") or will_buffer_dash) and can_dash and (!abilities.using_an_ability or abilities.mid_wallclimb):
		dash_buffer_timer = 1.0
		if (sprite.flip_h or sprite.animation == "Turn") and !flipped_afterimages:
			flipped_afterimages = true
			var img = afterimages.texture.get_image()
			img.flip_x()
			afterimages.texture = ImageTexture.create_from_image(img) 
		elif (!sprite.flip_h or sprite.animation == "Turn") and flipped_afterimages:
			flipped_afterimages = false
			var img = afterimages.texture.get_image()
			img.flip_x()
			afterimages.texture = ImageTexture.create_from_image(img) 
		afterimages.emitting = true
		dash_poof.restart()
		$Poufe.restart()
		sprite.scale = sprite.og_scale * Vector2(1.5, 0.5)
		#sprite.motion_blur = Vector2(0.1, 0.0)
		can_dash = false
		player.override_controls = true
		if player.facing_direction == player.wall_detector.wall_direction:
			player.velocity = -player.facing_direction * dash_speed
			sprite.flip_h = true
			player.facing_direction = -player.facing_direction
		else:
			player.velocity = player.facing_direction * dash_speed
		abilities.mid_dash = true
		
		$Dash.play()
		await get_tree().create_timer(dash_duration).timeout
		afterimages.emitting = false
		player.override_controls = false
		player.velocity = Vector2.ZERO
		abilities.mid_dash = false
