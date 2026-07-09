extends Node2D

@onready var abilities : AbilityManager = get_parent()
@onready var player : Player = get_parent().get_parent()

@export var grapple_projectile : PackedScene
@export var retract_speed := 1600.0
@export var tighten_rope_delay := 0.25
var grapple_ref : Grapple = null

var can_grapple := true

enum {NONE, LAUNCHING, TIGHTENING, RETRACTING, WALLCLINGING}
var state = NONE

func _process(_delta: float) -> void:
	if not abilities.GRAPPLE_UNLOCKED or Flags.mid_dialogue or SceneChanger.mid_transition:
		return
	
	if player.is_on_floor() or player.is_on_wall():
		can_grapple = true
	
	match state:
		NONE:
			if Input.is_action_just_pressed("grapple") and can_grapple and !abilities.using_an_ability:
				#print("Fire the grapple, Kronk!")
				abilities.mid_grapple = true
				player.override_controls = true
				player.velocity = Vector2.ZERO
				$Poufe.restart()
				await get_tree().create_timer(0.2).timeout
				launch_grapple()
		LAUNCHING:
			can_grapple = false
			if grapple_ref.state == grapple_ref.ATTACHED:
				state = TIGHTENING
				tighten_rope()
		TIGHTENING:
			player.time_airborn = 0.0
		RETRACTING:
			if Input.is_action_just_pressed("grapple"):
				grapple_ref.state = grapple_ref.RETRACTING_EMPTY
				return
			can_grapple = false
			player.velocity = global_position.direction_to(grapple_ref.grapple_projectile.global_position) * retract_speed
			var last_motion : Vector2  = player.get_last_motion()
			if last_motion.length() < 0.1 and (player.wall_detector.is_on_wall() or grapple_ref.grapple_projectile.get_overlapping_bodies().has(player)):
				state = WALLCLINGING
			if last_motion.length() < 1.0 and player.time_airborn > 0.5:
				state = WALLCLINGING
			if grapple_ref != null and grapple_ref.direction == Vector2.UP and player.velocity.y > 0.0:
				state = WALLCLINGING
				player.velocity = Vector2.UP * 1000
		WALLCLINGING:
			stop_grappling()
	



func stop_grappling():
	$Poufe.restart()
	if !grapple_ref:
		return
	grapple_ref.queue_free()
	grapple_ref = null
	state = NONE
	await get_tree().create_timer(0.1).timeout
	abilities.mid_grapple = false
	player.override_controls = false


func launch_grapple():
	$GrappleSFX.play()
	var grapple = grapple_projectile.instantiate() as Grapple
	get_tree().root.add_child(grapple)
	grapple.global_position = global_position
	grapple.direction = Vector2.UP #player.facing_direction_compass
	grapple.parent_ref = self
	grapple_ref = grapple
	state = LAUNCHING


func tighten_rope():
	await get_tree().create_timer(tighten_rope_delay).timeout
	can_grapple = false
	state = RETRACTING


func cancel():
	stop_grappling()
