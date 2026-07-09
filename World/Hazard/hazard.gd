extends Area2D

@export var reload_entire_scene := false
@onready var dust: CPUParticles2D = $Dust
@onready var flash: CPUParticles2D = $Flash
var offset := Vector2.UP * 72.0

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		dust.global_position = body.global_position + offset
		flash.global_position = body.global_position + offset
		dust.restart()
		flash.restart()
		Screenshake.shake_camera(80.0)
		if reload_entire_scene:
			body.hide()
			SceneChanger.transition_out()
			await get_tree().create_timer(SceneChanger.transition_speed).timeout
			get_tree().reload_current_scene()
			SceneChanger.transition_in()
		else:
			SceneChanger.transition_out()
			body.hide()
			await get_tree().create_timer(SceneChanger.transition_speed).timeout
			body.global_position = Flags.player_respawn_pos
			body.reset()
			SceneChanger.transition_in()
			body.show()
