extends Area2D

@export_enum("Horizontal", "Verical") var passage_type : int = 0


@onready var spawn_to_a : Vector2 = $LeftOrTop.global_position
@onready var spawn_to_b : Vector2 = $RightOrBottom.global_position
@onready var door_marker : ColorRect = $DoorMarker

# TODO:
# I need to be able to send you to one of two locations depending on your entry point.

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		SceneChanger.transition_out()
		await get_tree().create_timer(SceneChanger.transition_speed).timeout
		var new_pos : Vector2
		if passage_type == 0: # Horizontal
			if body.global_position.x < $CollisionShape2D.global_position.x:
				new_pos = spawn_to_b
			else:
				new_pos = spawn_to_a
		else: # Vertical
			if body.global_position.y < $CollisionShape2D.global_position.y:
				new_pos = spawn_to_b
			else:
				new_pos = spawn_to_a
		body.global_position = new_pos
		body.reset()
		body.show()
		Flags.player_respawn_pos = new_pos
		SaveDataManager.save()
		Cutscene.update_camera_limits.emit()
		SceneChanger.transition_in()
