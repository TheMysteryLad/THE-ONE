extends Node2D

@export var shady_guy : NPC
@export var frog_replacement : PackedScene

var opened_cloak := false

func _process(delta: float) -> void:
	if Flags.shady_ticker == 1 and !opened_cloak:
		opened_cloak = true
		shady_guy.sprite.play("OpenCloak")
		await Dialogic.timeline_ended
		# TODO: SHADY GUY GRAPPLES AWAY ANIM!
		# poof particles
		#play frog anim
		# tween line point up
		# tween whole guy straight up!
		shady_guy.sprite.hide()
		var fr = frog_replacement.instantiate()
		add_child(fr)
		fr.global_position = global_position
