extends Node2D

@onready var player : Player = get_parent().get_parent() 
@onready var abilities: AbilityManager = get_parent()

#TODO: Can only flutter jump on releasing and then re-pressing the jump button 
# 

# For "only on timed landing" variation.
var only_on_double_jump := false
var after_land_grace_period := 0.1
var land_timer := 0.0
var can_start_flutter_jump_chain := true
var mid_flutter_jump := false

# Basic controls.
var can_flutter_jump := false
var max_flutter := 0.5
var flutter_left := max_flutter
var flutter_strength := -50.0 * 60
var flutter_recover := 100.0
var flutter_delay := 0.6

var auto_flutter := true
var released_jump_button := false

var was_on_floor := false
var fell_off_edge := false

func _physics_process(delta: float) -> void:
	if not abilities.FLUTTER_UNLOCKED or Flags.mid_dialogue or SceneChanger.mid_transition:
		return
	
	# Replenish flutter on wall or floor regardless of walljump state
	if player.is_on_floor() and player.walljumps_done_successively < 1:
		flutter_left = max_flutter
	
	if player.walljumps_done_successively > 1:
		return
	
	var on_floor := player.is_on_floor()
	
	if was_on_floor and !on_floor and !player.mid_jump:
		fell_off_edge = true
	elif player.mid_jump:
		fell_off_edge = false
	elif on_floor:
		fell_off_edge = false
	
	was_on_floor = on_floor
	# Much shorter delay if walked off platform
	var active_flutter_delay := flutter_delay if !fell_off_edge else 0.2
	
	# Keep track of if we're fluttering to communicate with other abilities.
	abilities.mid_flutter = false
	
	if !only_on_double_jump:
		if (auto_flutter) and player.time_airborn > active_flutter_delay and flutter_left > 0.0 and !player.override_keep_gravity and abs(player.walljump_influence.x) < 1000.0 and Input.is_action_pressed("jump") and !abilities.mid_dash and !abilities.mid_grapple and !abilities.mid_wallclimb:
			#print("true")
			if !$Flutter.playing:
				$Flutter.play()
			abilities.mid_flutter = true
			if player.velocity.y > flutter_recover:
				player.velocity.y = flutter_recover
			elif flutter_left == max_flutter:
				player.velocity.y = flutter_recover
			flutter_left -= delta
			player.velocity.y += flutter_strength * delta
			if player.wall_detector.is_on_wall():
				abilities.mid_flutter = false
	
