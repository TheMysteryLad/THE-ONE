extends Node2D

@onready var animated_sprite_2d: AnimatedSprite2D = $"../AnimatedSprite2D"
var d := false
@export_file("*.tscn") var where_to

func _process(delta: float) -> void:
	if Flags.sir_hote_slump_ticker == 1 and !d:
		d = true
		animated_sprite_2d.play("Turn")
		await animated_sprite_2d.animation_finished
		animated_sprite_2d.play("End")
		await Dialogic.timeline_ended
		SceneChanger.change_scene(where_to)
