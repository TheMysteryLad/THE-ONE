extends Node2D


@onready var holo_flowers = get_children()
var UNLOCKED := false
@export var thing_to_tween : Node2D
@export var pan_cam_to : Marker2D
@export var offset_to_tween_to : Vector2
@export var tween_type : Tween.TransitionType
@export var dur := 2.0
@export var return_after_delay := 0.0
var triggered_unlock := false
@onready var og_tween_pos := thing_to_tween.global_position

func _process(delta: float) -> void:
	if not UNLOCKED:
		for i in holo_flowers:
			if !i.flipped:
				return
		print("ALl unlocked!")
		UNLOCKED = true
	if triggered_unlock:
		return
	if UNLOCKED and thing_to_tween:
		triggered_unlock = true
		for i in holo_flowers:
			i.PUZZLE_SOLVED = true
			i.poufe.restart()
			Screenshake.shake_camera(80.0)
		var t := create_tween()
		t.tween_property(thing_to_tween, "global_position", thing_to_tween.global_position + offset_to_tween_to, dur).set_trans(tween_type)
		if pan_cam_to:
			Cutscene.pan_to(pan_cam_to.global_position)
			await t.finished
			await get_tree().create_timer(0.3).timeout
			Cutscene.pan_back()
		if return_after_delay > 0.0:
			await get_tree().create_timer(return_after_delay).timeout
			var tt := create_tween()
			tt.tween_property(thing_to_tween, "global_position", og_tween_pos, dur).set_trans(tween_type)
			triggered_unlock = false
			UNLOCKED = false
			for i in holo_flowers:
				i.PUZZLE_SOLVED = false
				Screenshake.shake_camera(80.0)
				i.poufe.restart()
